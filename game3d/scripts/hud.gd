extends CanvasLayer
## HUD: oleada y enemigos, salud/escudo, barra de 5 ranuras, munición,
## reservas, mira, barra de acción, avisos, viñeta de daño, inventario (Tab).

const Items := preload("res://scripts/items.gd")
const Settings := preload("res://scripts/settings.gd")
const CONTROLS_TEXT := "WASD mover · Shift correr · Ratón apuntar\nClic disparar / usar · R recargar · 1-5 o rueda ranura\nE recoger, comprar o abrir · G tirar · Tab inventario\nRetroceso salta el descanso · Esc pausa"

var player                  # player.gd
var main                    # main.gd

var _wave_lbl: Label
var _wave_sub: Label
var _score_lbl: Label
var _hp_bar: ProgressBar
var _sh_bar: ProgressBar
var _hp_lbl: Label
var _sh_lbl: Label
var _ammo_lbl: Label
var _ammo_type: Label
var _reserve_lbl: Label
var _slot_panels: Array[Panel] = []
var _slot_names: Array[Label] = []
var _slot_counts: Array[Label] = []
var _slot_keys: Array[Label] = []
var _prompt: Label
var _banner: Label
var _toast: Label
var _vignette: ColorRect
var _action_bar: ProgressBar
var _action_lbl: Label
var _cross: Control
var _inv_panel: PanelContainer
var _inv_text: RichTextLabel
var _end_panel: PanelContainer
var _end_text: Label
var _pause_panel: PanelContainer
var _money_lbl: Label
var _root: Control
var _toast_t := 0.0
var _banner_t := 0.0
var _vitals: Control
var _boss_box: VBoxContainer
var _boss_lbl: Label
var _boss_bar: ProgressBar
var _right_box: Control
var _shop_panel: PanelContainer
var _shop_title: Label
var _shop_sub: Label
var _shop_rows: VBoxContainer
var _ally_box: VBoxContainer
var _ally_n := -1


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_root = root

	_vignette = ColorRect.new()
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vs := Shader.new()
	vs.code = "shader_type canvas_item;\nuniform float amount = 0.0;\nvoid fragment(){ float d = distance(UV, vec2(0.5)); COLOR = vec4(0.6, 0.0, 0.0, smoothstep(0.35, 0.75, d) * amount); }"
	var vm := ShaderMaterial.new()
	vm.shader = vs
	vm.set_shader_parameter("amount", 0.0)
	_vignette.material = vm
	root.add_child(_vignette)

	# --- Arriba al centro: oleada
	var top := VBoxContainer.new()
	_place(top, 0.5, 0.0, -200, 14, 400, 120)
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top)
	_wave_lbl = _label(30, Color(0.95, 0.85, 0.7))
	_wave_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(_wave_lbl)
	_wave_sub = _label(18, Color(0.85, 0.85, 0.85))
	_wave_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(_wave_sub)
	# Barra del jefe (v0.4a6)
	_boss_box = VBoxContainer.new()
	_boss_box.visible = false
	top.add_child(_boss_box)
	_boss_lbl = _label(18, Color(1.0, 0.6, 0.35))
	_boss_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_box.add_child(_boss_lbl)
	_boss_bar = ProgressBar.new()
	_boss_bar.custom_minimum_size = Vector2(380, 14)
	_boss_bar.show_percentage = false
	_boss_bar.add_theme_stylebox_override("background", _flat(Color(0.05, 0.02, 0.02, 0.8), Color(0, 0, 0, 0.9), 1))
	_boss_bar.add_theme_stylebox_override("fill", _flat(Color(0.85, 0.2, 0.1)))
	_boss_box.add_child(_boss_bar)

	# --- Arriba a la derecha: Brasas (dinero) y puntuación
	_money_lbl = _label(34, Color(1.0, 0.72, 0.3))
	_place(_money_lbl, 1.0, 0.0, -320, 10, 300, 44)
	_money_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(_money_lbl)
	_score_lbl = _label(15, Color(0.8, 0.8, 0.8))
	_place(_score_lbl, 1.0, 0.0, -260, 58, 240, 70)
	_score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(_score_lbl)

	# --- Abajo a la izquierda: escudo y salud
	var vitals := VBoxContainer.new()
	_place(vitals, 0.0, 1.0, 24, -90, 360, 70)
	_vitals = vitals
	vitals.add_theme_constant_override("separation", 6)
	root.add_child(vitals)
	var sh_row := _bar_row(Color(0.25, 0.6, 1.0))
	_sh_bar = sh_row[0]
	_sh_lbl = sh_row[1]
	vitals.add_child(sh_row[2])
	var hp_row := _bar_row(Color(0.3, 0.85, 0.35))
	_hp_bar = hp_row[0]
	_hp_lbl = hp_row[1]
	vitals.add_child(hp_row[2])

	# --- Abajo a la derecha: munición + ranuras
	var right := VBoxContainer.new()
	_place(right, 1.0, 1.0, -460, -175, 440, 155)
	_right_box = right
	right.alignment = BoxContainer.ALIGNMENT_END
	right.add_theme_constant_override("separation", 4)
	root.add_child(right)

	var ammo_row := HBoxContainer.new()
	ammo_row.alignment = BoxContainer.ALIGNMENT_END
	right.add_child(ammo_row)
	_reserve_lbl = _label(13, Color(0.75, 0.75, 0.75))
	_reserve_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ammo_row.add_child(_reserve_lbl)
	var ammo_col := VBoxContainer.new()
	ammo_row.add_child(ammo_col)
	_ammo_lbl = _label(34, Color.WHITE)
	_ammo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_col.add_child(_ammo_lbl)
	_ammo_type = _label(13, Color(0.8, 0.8, 0.8))
	_ammo_type.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_col.add_child(_ammo_type)

	var bar := HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_END
	bar.add_theme_constant_override("separation", 6)
	right.add_child(bar)
	for i in 5:
		var p := Panel.new()
		p.custom_minimum_size = Vector2(80, 80)
		bar.add_child(p)
		var key := _label(12, Color(1, 1, 1, 0.7))
		key.text = str(i + 1)
		key.position = Vector2(5, 2)
		p.add_child(key)
		var nm := _label(11, Color.WHITE)
		nm.position = Vector2(4, 54)
		nm.size = Vector2(72, 22)
		nm.clip_text = true
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.add_child(nm)
		var ct := _label(16, Color.WHITE)
		ct.position = Vector2(4, 22)
		ct.size = Vector2(72, 28)
		ct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.add_child(ct)
		_slot_panels.append(p)
		_slot_names.append(nm)
		_slot_counts.append(ct)
		_slot_keys.append(key)

	# --- Centro: mira y barra de acción
	_cross = Control.new()
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cross.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cross.draw.connect(_draw_cross)
	root.add_child(_cross)

	var center := VBoxContainer.new()
	_place(center, 0.5, 0.5, -130, 70, 260, 50)
	root.add_child(center)
	_action_lbl = _label(14, Color.WHITE)
	_action_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(_action_lbl)
	_action_bar = ProgressBar.new()
	_action_bar.custom_minimum_size = Vector2(260, 10)
	_action_bar.show_percentage = false
	_action_bar.add_theme_stylebox_override("fill", _flat(Color(0.95, 0.8, 0.3)))
	_action_bar.add_theme_stylebox_override("background", _flat(Color(0, 0, 0, 0.6)))
	center.add_child(_action_bar)

	_prompt = _label(18, Color(1, 0.95, 0.8))
	_place(_prompt, 0.5, 1.0, -300, -230, 600, 30)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_prompt)

	_toast = _label(16, Color(0.9, 0.9, 0.9))
	_place(_toast, 0.5, 1.0, -300, -270, 600, 30)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_toast)

	_banner = _label(44, Color(1.0, 0.75, 0.45))
	_place(_banner, 0.5, 0.5, -400, -160, 800, 60)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.modulate.a = 0.0
	root.add_child(_banner)

	# --- Inventario (Tab)
	_inv_panel = _overlay_panel(root, Vector2(560, 420))
	_inv_text = RichTextLabel.new()
	_inv_text.bbcode_enabled = true
	_inv_text.fit_content = true
	_inv_text.custom_minimum_size = Vector2(520, 380)
	_inv_text.add_theme_font_size_override("normal_font_size", 16)
	_inv_panel.add_child(_inv_text)
	_inv_panel.visible = false

	_end_panel = _overlay_panel(root, Vector2(520, 330))
	var end_box := VBoxContainer.new()
	end_box.add_theme_constant_override("separation", 10)
	_end_panel.add_child(end_box)
	_end_text = _label(22, Color.WHITE)
	_end_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	end_box.add_child(_end_text)
	end_box.add_child(_button("Reintentar (Enter)", func() -> void: main._restart()))
	end_box.add_child(_button("Menú principal", func() -> void: main.go_to_menu()))
	_end_panel.visible = false

	_pause_panel = _overlay_panel(root, Vector2(480, 440))
	var pbox := VBoxContainer.new()
	pbox.add_theme_constant_override("separation", 10)
	_pause_panel.add_child(pbox)
	var pt := _label(30, Color(1.0, 0.75, 0.45))
	pt.text = "PAUSA"
	pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pbox.add_child(pt)
	pbox.add_child(_button("Continuar (Esc)", func() -> void: main.set_paused(false)))
	# Brillo (v0.4a7): se ajusta en la pausa y se guarda.
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 12)
	var bl := _label(18, Color(0.9, 0.9, 0.9))
	bl.text = "Brillo"
	brow.add_child(bl)
	var bs := HSlider.new()
	bs.min_value = 0.6
	bs.max_value = 1.8
	bs.step = 0.05
	bs.value = float(Settings.value("brillo"))
	bs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bs.custom_minimum_size = Vector2(0, 36)
	bs.value_changed.connect(func(v: float) -> void:
		Settings.set_value("brillo", v)
		main.world.apply_brightness())
	brow.add_child(bs)
	pbox.add_child(brow)
	pbox.add_child(_button("Reiniciar partida", func() -> void: main._restart()))
	pbox.add_child(_button("Menú principal", func() -> void: main.go_to_menu()))
	pbox.add_child(_button("Salir del juego", func() -> void: get_tree().quit()))
	var pl := _label(14, Color(0.8, 0.8, 0.8))
	pl.text = CONTROLS_TEXT
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pbox.add_child(pl)
	_pause_panel.visible = false

	# --- Tienda: mesa de armero y munición especial (v0.4c)
	_shop_panel = _overlay_panel(root, Vector2(620, 520))
	var sbox := VBoxContainer.new()
	sbox.add_theme_constant_override("separation", 8)
	_shop_panel.add_child(sbox)
	_shop_title = _label(28, Color(1.0, 0.75, 0.45))
	_shop_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sbox.add_child(_shop_title)
	_shop_sub = _label(16, Color(0.85, 0.85, 0.85))
	_shop_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sbox.add_child(_shop_sub)
	_shop_rows = VBoxContainer.new()
	_shop_rows.add_theme_constant_override("separation", 6)
	sbox.add_child(_shop_rows)
	sbox.add_child(_button("Cerrar (Esc)", func() -> void: main.close_shop()))
	_shop_panel.visible = false

	# --- Aliados: fichas bajo la salud (v0.4c3)
	_ally_box = VBoxContainer.new()
	_ally_box.add_theme_constant_override("separation", 3)
	_ally_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_ally_box, 0.0, 1.0, 24, -300, 260, 200)
	_ally_box.alignment = BoxContainer.ALIGNMENT_END
	root.add_child(_ally_box)


## Táctil (v0.4a5): las esquinas de abajo quedan libres para las palancas. Salud y escudo
## suben arriba a la izquierda (junto a la pausa) y munición y ranuras van abajo al centro.
func set_touch_layout() -> void:
	_place(_vitals, 0.0, 0.0, 96, 14, 300, 70)
	_place(_ally_box, 0.0, 0.0, 96, 90, 240, 200)
	_ally_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	_place(_right_box, 0.5, 1.0, -230, -172, 460, 162)


# ------------------------------------------------------------------ utilidades
## Ancla el control a un punto relativo de la pantalla (ax, ay en 0..1) con desplazamiento en píxeles.
func _place(c: Control, ax: float, ay: float, x: float, y: float, w: float, h: float) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = x
	c.offset_top = y
	c.offset_right = x + w
	c.offset_bottom = y + h

func _label(size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _flat(c: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, radius: int = 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	return s


func _bar_row(color: Color) -> Array:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(280, 22)
	bar.max_value = 100
	bar.show_percentage = false
	bar.add_theme_stylebox_override("fill", _flat(color))
	bar.add_theme_stylebox_override("background", _flat(Color(0, 0, 0, 0.55), Color(1, 1, 1, 0.15), 1))
	row.add_child(bar)
	var lbl := _label(18, Color.WHITE)
	lbl.custom_minimum_size = Vector2(60, 0)
	row.add_child(lbl)
	return [bar, lbl, row]


func _overlay_panel(root: Control, size: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	_place(p, 0.5, 0.5, -size.x * 0.5, -size.y * 0.5, size.x, size.y)
	var sb := _flat(Color(0.03, 0.04, 0.05, 0.88), Color(0.9, 0.6, 0.3, 0.6), 2, 8)
	sb.set_content_margin_all(20)
	p.add_theme_stylebox_override("panel", sb)
	root.add_child(p)
	return p


func _draw_cross() -> void:
	var m := _cross.get_local_mouse_position()
	var c := Color(1, 1, 1, 0.9)
	var gap := 6.0
	if player != null and Vector2(player.velocity.x, player.velocity.z).length() > 1.0:
		gap = 11.0
	_cross.draw_line(m + Vector2(-gap - 8, 0), m + Vector2(-gap, 0), c, 2.0)
	_cross.draw_line(m + Vector2(gap, 0), m + Vector2(gap + 8, 0), c, 2.0)
	_cross.draw_line(m + Vector2(0, -gap - 8), m + Vector2(0, -gap), c, 2.0)
	_cross.draw_line(m + Vector2(0, gap), m + Vector2(0, gap + 8), c, 2.0)
	_cross.draw_circle(m, 1.5, c)


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 42)
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_stylebox_override("normal", _flat(Color(0.12, 0.08, 0.05, 0.9), Color(0.9, 0.6, 0.3, 0.5), 1, 6))
	b.add_theme_stylebox_override("hover", _flat(Color(0.35, 0.18, 0.06, 0.95), Color(1.0, 0.7, 0.3), 2, 6))
	b.add_theme_stylebox_override("pressed", _flat(Color(0.5, 0.25, 0.08, 1.0), Color(1.0, 0.8, 0.4), 2, 6))
	b.add_theme_stylebox_override("focus", _flat(Color(0, 0, 0, 0), Color(1.0, 0.8, 0.4, 0.6), 1, 6))
	b.pressed.connect(cb)
	return b


# ------------------------------------------------------------------ API
## «+60» o «-750» que sube junto al contador de Brasas y se desvanece.
func money_pop(n: int) -> void:
	if n == 0 or _root == null:
		return
	var l := _label(22, Color(1.0, 0.85, 0.35) if n > 0 else Color(1.0, 0.4, 0.3))
	l.text = ("+%d" % n) if n > 0 else str(n)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_place(l, 1.0, 0.0, -420, 16 + randf_range(-4, 4), 90, 30)
	_root.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 26.0, 0.8).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tw.tween_callback(l.queue_free)


func toast(text: String) -> void:
	_toast.text = text
	_toast_t = 2.2


func banner(text: String, dur: float = 2.5) -> void:
	_banner.text = text
	_banner_t = dur


func flash_damage() -> void:
	(_vignette.material as ShaderMaterial).set_shader_parameter("amount", 0.9)


func toggle_inventory(on: bool) -> void:
	_inv_panel.visible = on


func show_pause(on: bool) -> void:
	_pause_panel.visible = on


func show_end(text: String) -> void:
	_end_text.text = text
	_end_panel.visible = true


# ------------------------------------------------------------------ refresco
func _process(delta: float) -> void:
	_cross.queue_redraw()
	var vm := _vignette.material as ShaderMaterial
	var amt: float = vm.get_shader_parameter("amount")
	var low := 0.0
	if player != null and player.health < 35.0 and not player.dead:
		low = 0.35 + 0.15 * sin(Time.get_ticks_msec() * 0.006)
	vm.set_shader_parameter("amount", maxf(amt - delta * 1.8, low))

	_toast_t -= delta
	_toast.modulate.a = clampf(_toast_t, 0.0, 1.0)
	_banner_t -= delta
	_banner.modulate.a = clampf(_banner_t * 2.0, 0.0, 1.0)

	if main != null:
		_wave_lbl.text = "RONDA %d" % main.wave
		_money_lbl.text = "◆ %d Brasas" % main.money
		if main.intermission > 0.0:
			_wave_sub.text = "Siguiente ronda en %d s%s" % [ceili(main.intermission), "  ·  Retroceso para empezar" if main.wave > 0 else ""]
		else:
			_wave_sub.text = "Enemigos restantes: %d" % main.remaining()
		_score_lbl.text = "Bajas: %d\nPuntos: %d\nFPS: %d" % [main.kills, main.score, Engine.get_frames_per_second()]
		_update_allies()
		var bs = main.boss
		var show_boss: bool = bs != null and is_instance_valid(bs) and not bs.dead
		_boss_box.visible = show_boss
		if show_boss:
			_boss_lbl.text = bs.boss_name
			_boss_bar.max_value = bs.max_hp
			_boss_bar.value = maxf(bs.hp, 0.0)

	if player == null:
		return
	_hp_bar.max_value = player.max_health
	_sh_bar.max_value = player.max_shield
	_hp_bar.value = player.health
	_sh_bar.value = player.shield
	_hp_lbl.text = str(ceili(player.health))
	_sh_lbl.text = str(ceili(player.shield))

	var it: Dictionary = player.current_item()
	var reserves := ""
	for k in Items.AMMO_NAMES:
		reserves += "%s: %d\n" % [Items.AMMO_NAMES[k], player.ammo[k]]
	_reserve_lbl.text = reserves
	if not it.is_empty() and it["kind"] == "weapon":
		var w: Dictionary = Items.wstats(it)
		_ammo_lbl.text = ("%d / ∞" % it["mag"]) if w.get("infinite", false) else ("%d / %d" % [it["mag"], player.ammo[w["ammo"]]])
		_ammo_lbl.add_theme_color_override("font_color", Color(1, 0.35, 0.3) if it["mag"] == 0 else Color.WHITE)
		var extra := ""
		if Items.weapon_level(it) > 0:
			extra += " · Nv %d" % Items.weapon_level(it)
		if it.get("special", "") != "":
			extra += " · " + Items.SPECIALS[it["special"]]["name"]
		_ammo_type.text = "%s · %s%s · Munición %s" % [w["name"], Items.RARITY_NAMES[it["rarity"]], extra, Items.AMMO_NAMES[w["ammo"]].to_lower()]
	elif not it.is_empty():
		_ammo_lbl.text = "x%d" % it["count"]
		_ammo_lbl.add_theme_color_override("font_color", Color.WHITE)
		_ammo_type.text = Items.item_name(it)
	else:
		_ammo_lbl.text = "—"
		_ammo_type.text = "Ranura vacía"

	for i in 5:
		var s: Dictionary = player.slots[i]
		var col := Items.item_color(s)
		var sel: bool = i == player.selected
		var bg := Color(col.r * 0.35, col.g * 0.35, col.b * 0.35, 0.85) if not s.is_empty() else Color(0.05, 0.05, 0.07, 0.6)
		_slot_panels[i].add_theme_stylebox_override("panel", _flat(bg, Color.WHITE if sel else col.darkened(0.2), 3 if sel else 1, 6))
		_slot_panels[i].scale = Vector2.ONE * (1.08 if sel else 1.0)
		_slot_panels[i].pivot_offset = Vector2(40, 80)
		_slot_names[i].text = Items.item_name(s) + ((" Nv%d" % Items.weapon_level(s)) if not s.is_empty() and s["kind"] == "weapon" and Items.weapon_level(s) > 0 else "")
		if s.is_empty():
			_slot_counts[i].text = ""
		elif s["kind"] == "weapon":
			_slot_counts[i].text = str(s["mag"])
		else:
			_slot_counts[i].text = "x%d" % s["count"]

	if player.reloading:
		_action_lbl.text = "Recargando…"
		_action_bar.max_value = player.reload_total
		_action_bar.value = player.reload_t
		_action_bar.visible = true
	elif player.searching:
		_action_lbl.text = "Levantando aliado…" if player.get("_search_b").get("type", "") == "ally" else "Registrando…"
		_action_bar.max_value = player.search_total
		_action_bar.value = player.search_t
		_action_bar.visible = true
	elif player.using:
		_action_lbl.text = "Usando %s…" % Items.item_name(it)
		_action_bar.max_value = player.use_total
		_action_bar.value = player.use_t
		_action_bar.visible = true
	else:
		_action_lbl.text = ""
		_action_bar.visible = false

	var pk = player.nearest_pickup
	if not player.nearest_buy.is_empty() and main != null:
		_prompt.text = main.buy_label(player.nearest_buy)
		var nb: Dictionary = player.nearest_buy
		var cost: int = int(nb.get("price", 0))
		if nb["type"] == "wall" and player.has_weapon(nb["weapon"]) >= 0:
			cost = cost / 2
		_prompt.add_theme_color_override("font_color", Color(1, 0.95, 0.8) if main.money >= cost else Color(1.0, 0.5, 0.4))
	elif pk != null and is_instance_valid(pk):
		_prompt.add_theme_color_override("font_color", Color(1, 0.95, 0.8))
		var full := true
		for s in player.slots:
			if s.is_empty():
				full = false
		_prompt.text = "[E] Recoger %s%s" % [pk.label(), "  (cambia por la ranura activa)" if full and pk.item["kind"] == "weapon" else ""]
	else:
		_prompt.text = ""

	if _inv_panel.visible:
		_inv_text.text = _inventory_text()


## Tienda (v0.4c): filas {text, button, enabled, cb, color?}.
func show_shop(title: String, sub: String, rows: Array, grid: bool = false) -> void:
	_shop_title.text = title
	_shop_sub.text = sub
	for c in _shop_rows.get_children():
		c.queue_free()
	if grid:
		# Modo de prueba: solo botones, en dos columnas (cabe en el teléfono).
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", 8)
		g.add_theme_constant_override("v_separation", 6)
		for r in rows:
			var gb := _button(r["button"], r["cb"])
			gb.custom_minimum_size = Vector2(280, 46)
			gb.disabled = not r["enabled"]
			g.add_child(gb)
		_shop_rows.add_child(g)
		_shop_panel.visible = true
		return
	for r in rows:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		var l := _label(16, r.get("color", Color(0.95, 0.92, 0.85)))
		l.text = r["text"]
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(l)
		var b := _button(r["button"], r["cb"])
		b.custom_minimum_size = Vector2(170, 52)
		b.disabled = not r["enabled"]
		hb.add_child(b)
		_shop_rows.add_child(hb)
	_shop_panel.visible = true


func hide_shop() -> void:
	_shop_panel.visible = false


func _update_allies() -> void:
	var list: Array = main.allies
	if list.size() != _ally_n:
		_ally_n = list.size()
		for c in _ally_box.get_children():
			c.queue_free()
		for a in list:
			var card := VBoxContainer.new()
			card.add_theme_constant_override("separation", 1)
			var nm := _label(13, a.ROLES[a.role]["color"])
			card.add_child(nm)
			for col in [Color(0.25, 0.6, 1.0), Color(0.3, 0.85, 0.35)]:
				var pb := ProgressBar.new()
				pb.custom_minimum_size = Vector2(200, 6)
				pb.show_percentage = false
				pb.add_theme_stylebox_override("background", _flat(Color(0, 0, 0, 0.6)))
				pb.add_theme_stylebox_override("fill", _flat(col))
				card.add_child(pb)
			_ally_box.add_child(card)
	var cards := _ally_box.get_children()
	for i in mini(cards.size(), list.size()):
		var a = list[i]
		if not is_instance_valid(a):
			continue
		var card: Node = cards[i]
		if card.is_queued_for_deletion():
			continue
		var nm: Label = card.get_child(0)
		var inv_n := 0
		for s in a.inv:
			if not (s as Dictionary).is_empty():
				inv_n += int(s["count"])
		nm.text = ("%s · DERRIBADO %d s" % [a.role_name(), ceili(a.down_t)]) if a.downed else ("%s · objetos: %d" % [a.role_name(), inv_n])
		var sb: ProgressBar = card.get_child(1)
		var hb: ProgressBar = card.get_child(2)
		sb.max_value = a.max_shield
		sb.value = a.shield
		hb.max_value = a.max_hp
		hb.value = a.hp


func _inventory_text() -> String:
	var t := "[center][b][font_size=24]INVENTARIO[/font_size][/b][/center]\n\n"
	for i in 5:
		var s: Dictionary = player.slots[i]
		var mark := "▶ " if i == player.selected else "   "
		if s.is_empty():
			t += "%s[color=#777]%d · vacío[/color]\n" % [mark, i + 1]
			continue
		var col := Items.item_color(s).to_html(false)
		if s["kind"] == "weapon":
			var w: Dictionary = Items.wstats(s)
			var dmg: float = w["damage"] * Items.RARITY_DAMAGE[s["rarity"]]
			t += "%s%d · [color=#%s]%s (%s)[/color] — daño %d%s · crítico %d %% · cargador %d/%d\n" % [mark, i + 1, col, w["name"], Items.RARITY_NAMES[s["rarity"]], int(dmg), (" x%d" % w["pellets"]) if w["pellets"] > 1 else "", int(round(Items.crit_chance(s["rarity"]) * 100.0)), s["mag"], w["mag"]]
		else:
			var c: Dictionary = Items.CONSUMABLES[s["id"]]
			var eff := ("+%d salud (hasta %d)" % [c["heal"], c["cap"]]) if c["heal"] > 0 else ("+%d escudo (hasta %d)" % [c["shield"], c["cap"]])
			t += "%s%d · [color=#%s]%s[/color] x%d — %s · %.1f s\n" % [mark, i + 1, col, c["name"], s["count"], eff, c["time"]]
	t += "\n[b]Munición en reserva[/b]\n"
	for k in Items.AMMO_NAMES:
		t += "   %s: %d\n" % [Items.AMMO_NAMES[k], player.ammo[k]]
	t += "\n[color=#aaa]G suelta el objeto de la ranura activa · E recoge · con inventario lleno, el arma recogida reemplaza la ranura activa[/color]"
	return t
