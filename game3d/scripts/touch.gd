extends CanvasLayer
## Controles táctiles (v0.4a4, para la prueba en Android).
## - Palanca izquierda (flotante, mitad izquierda): moverse; al fondo, correr.
## - Palanca derecha (flotante, mitad derecha): apuntar; pasado el 35 %, dispara.
## - Botones: E (comprar / recoger), R (recargar), arma siguiente y pausa.
## Se lee InputEventScreenTouch/Drag directamente para soportar varios dedos a la vez.

var player                      # player.gd
var main                        # main.gd

const FIRE_AT := 0.35
const SPRINT_AT := 0.92

var _pad: Control
var _left := {"id": -1, "base": Vector2.ZERO, "pos": Vector2.ZERO, "vec": Vector2.ZERO}
var _right := {"id": -1, "base": Vector2.ZERO, "pos": Vector2.ZERO, "vec": Vector2.ZERO}
var _btn_down := {}             # índice de dedo -> nombre de botón
var _font: Font


func _ready() -> void:
	layer = 5
	_font = ThemeDB.fallback_font
	_pad = Control.new()
	_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_on_draw)
	add_child(_pad)
	if player != null:
		player.touch_mode = true


func _vs() -> Vector2:
	return get_viewport().get_visible_rect().size


func _radius() -> float:
	var v := _vs()
	return minf(v.x, v.y) * 0.13


func _buttons() -> Dictionary:
	var v := _vs()
	var r := v.y * 0.07
	return {
		"interact": [Vector2(v.x * 0.70, v.y * 0.42), r * 1.15, "E"],
		"reload": [Vector2(v.x * 0.80, v.y * 0.32), r, "R"],
		"swap": [Vector2(v.x * 0.91, v.y * 0.26), r, "ARMA"],
		"pause": [Vector2(v.x * 0.05, v.y * 0.09), r * 0.75, "II"],
	}


func _active() -> bool:
	return main != null and not main.game_over and not get_tree().paused


func _process(_d: float) -> void:
	var show := _active()
	_pad.visible = show
	if not show:
		_release_all()
	_pad.queue_redraw()


func _input(event: InputEvent) -> void:
	if not _active():
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_touch_down(t.index, t.position)
		else:
			_touch_up(t.index)
	elif event is InputEventScreenDrag:
		var dr := event as InputEventScreenDrag
		if _left["id"] == dr.index:
			_move_stick(_left, dr.position, true)
		elif _right["id"] == dr.index:
			_move_stick(_right, dr.position, false)


func _touch_down(idx: int, p: Vector2) -> void:
	var bs := _buttons()
	for bname in bs:
		var b: Array = bs[bname]
		if p.distance_to(b[0]) <= float(b[1]) * 1.25:
			_btn_down[idx] = bname
			_press_button(bname)
			return
	var v := _vs()
	if p.y < v.y * 0.15:
		return
	if p.x < v.x * 0.5 and _left["id"] < 0:
		_left["id"] = idx
		_left["base"] = p
		_move_stick(_left, p, true)
	elif p.x >= v.x * 0.5 and _right["id"] < 0:
		_right["id"] = idx
		_right["base"] = p
		_move_stick(_right, p, false)


func _touch_up(idx: int) -> void:
	if _btn_down.has(idx):
		_btn_down.erase(idx)
	if _left["id"] == idx:
		_left["id"] = -1
		_left["vec"] = Vector2.ZERO
		_apply_move(Vector2.ZERO)
	if _right["id"] == idx:
		_right["id"] = -1
		_right["vec"] = Vector2.ZERO
		_apply_aim(Vector2.ZERO)


func _move_stick(st: Dictionary, p: Vector2, is_left: bool) -> void:
	var r := _radius()
	var off: Vector2 = p - st["base"]
	if off.length() > r:
		# La base sigue al dedo si se pasa del borde (palanca flotante).
		st["base"] = p - off.normalized() * r
		off = off.normalized() * r
	st["pos"] = st["base"] + off
	st["vec"] = off / r
	if is_left:
		_apply_move(st["vec"])
	else:
		_apply_aim(st["vec"])


func _apply_move(v: Vector2) -> void:
	_set_axis("move_right", maxf(v.x, 0.0))
	_set_axis("move_left", maxf(-v.x, 0.0))
	_set_axis("move_back", maxf(v.y, 0.0))
	_set_axis("move_forward", maxf(-v.y, 0.0))
	if v.length() >= SPRINT_AT:
		Input.action_press("sprint")
	else:
		Input.action_release("sprint")


func _set_axis(action: String, s: float) -> void:
	if s > 0.05:
		Input.action_press(action, clampf(s, 0.0, 1.0))
	else:
		Input.action_release(action)


func _apply_aim(v: Vector2) -> void:
	if player != null:
		player.touch_aim = v
	if v.length() >= FIRE_AT:
		Input.action_press("fire")
	else:
		Input.action_release("fire")


func _press_button(bname: String) -> void:
	match bname:
		"interact":
			_send_action("interact")
		"reload":
			_send_action("reload")
		"swap":
			if player != null:
				player.select_slot(wrapi(player.selected + 1, 0, player.SLOTS))
		"pause":
			if main != null:
				main.set_paused(true)


func _send_action(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)


func _release_all() -> void:
	if _left["id"] >= 0 or _right["id"] >= 0:
		_left["id"] = -1
		_right["id"] = -1
		_left["vec"] = Vector2.ZERO
		_right["vec"] = Vector2.ZERO
		_apply_move(Vector2.ZERO)
		_apply_aim(Vector2.ZERO)
	_btn_down.clear()


func _on_draw() -> void:
	var v := _vs()
	var r := _radius()
	var ring := Color(1, 1, 1, 0.22)
	var knob := Color(1.0, 0.85, 0.6, 0.45)
	# Palancas: en reposo se dibujan en su sitio habitual, tenues.
	var lb: Vector2 = _left["base"] if _left["id"] >= 0 else Vector2(v.x * 0.15, v.y * 0.74)
	var lp: Vector2 = _left["pos"] if _left["id"] >= 0 else lb
	var rb: Vector2 = _right["base"] if _right["id"] >= 0 else Vector2(v.x * 0.84, v.y * 0.62)
	var rp: Vector2 = _right["pos"] if _right["id"] >= 0 else rb
	_pad.draw_arc(lb, r, 0, TAU, 40, ring, 3.0, true)
	_pad.draw_circle(lp, r * 0.42, knob)
	var fire_col := Color(1.0, 0.4, 0.2, 0.5) if (_right["vec"] as Vector2).length() >= FIRE_AT else knob
	_pad.draw_arc(rb, r, 0, TAU, 40, ring, 3.0, true)
	_pad.draw_circle(rp, r * 0.42, fire_col)
	var bs := _buttons()
	var held: Array = _btn_down.values()
	for bname in bs:
		var b: Array = bs[bname]
		var c: Vector2 = b[0]
		var br: float = b[1]
		_pad.draw_circle(c, br, Color(0, 0, 0, 0.45) if not held.has(bname) else Color(1.0, 0.6, 0.2, 0.6))
		_pad.draw_arc(c, br, 0, TAU, 32, Color(1.0, 0.8, 0.5, 0.7), 2.5, true)
		var txt: String = b[2]
		var fs := int(br * (0.8 if txt.length() <= 2 else 0.45))
		var sz := _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
		_pad.draw_string(_font, c + Vector2(-sz.x * 0.5, fs * 0.35), txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs, Color(1, 0.92, 0.8))
