extends Control
## Menú principal del modo supervivencia: Jugar (elegir mapa), Opciones, Controles, Salir.
## Todo se construye por código. Las opciones se guardan con settings.gd.
## v0.4a5: dos columnas (título | tarjeta con la página), botones más grandes y proporcionados;
## en el teléfono toda la interfaz se agranda (Settings.ui_scale) y los controles se explican táctiles.

const Settings := preload("res://scripts/settings.gd")
const WorldScript := preload("res://scripts/world.gd")
const MainScript := preload("res://scripts/main.gd")
const GAME_SCENE := "res://scenes/main.tscn"
const VERSION := "v0.5a1 · prototipo"
const CONTROLS := "WASD · mover\nShift · correr\nRatón · apuntar\nClic izquierdo · disparar o usar\nR · recargar\n1-5 o rueda · elegir ranura\nE · recoger, comprar o abrir zonas\nG · tirar el objeto de la ranura · Tab · inventario\nRetroceso · saltar el descanso\nEsc · pausa"
const CONTROLS_TOUCH := "Palanca izquierda · moverse (al fondo, correr)\nPalanca derecha · apuntar y disparar\nDisparo automático: solo mientras se mueve\ncon la palanca izquierda (se puede apagar)\nE · recoger, comprar · R · recargar\nToque una ranura para elegirla · TIRAR · soltarla\nARMA · siguiente ranura · II · pausa"

## Mapas del modo supervivencia (el índice es world.gd map_id).
const MAPS := [
	{"name": "Bosque tenebroso", "desc": "Niebla, árboles en llamas y ocho zonas que se abren con Brasas.", "color": Color(1.0, 0.55, 0.2)},
	{"name": "Aldea anegada", "desc": "Agua que frena, puentes que se cortan, ahogados y La Madre del pantano (ronda 10).", "color": Color(0.4, 0.7, 1.0)},
	{"name": "Minas de ceniza", "desc": "Túneles, carboneros que estallan, generador de luz y El Capataz de ceniza (ronda 10).", "color": Color(1.0, 0.35, 0.15)},
]

const DIFF_IDS := ["facil", "normal", "extremo"]

var _pages: Dictionary = {}
var _card: PanelContainer


func _ready() -> void:
	Settings.load_all()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_background()
	_layout()
	_pages["main"] = _page_main()
	_pages["maps"] = _page_maps()
	_pages["options"] = _page_options()
	_pages["controls"] = _page_controls()
	show_page("main")
	Sfx.loop_2d("wind", self, -10.0)
	Sfx.loop_2d("drone", self, -16.0)


func show_page(id: String) -> void:
	for k in _pages:
		_pages[k].visible = k == id
	_card.reset_size()
	var first := _first_button(_pages[id])
	if first != null:
		first.grab_focus()


func _first_button(n: Node) -> Button:
	for c in n.get_children():
		if c is Button and not (c as Button).disabled:
			return c
		var b := _first_button(c)
		if b != null:
			return b
	return null


# ------------------------------------------------------------------ fondo
func _background() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
// Niebla de bosque que deriva y resplandor de fuego abajo.
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p){ vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p){ float v = 0.0; float a = 0.5; for (int i = 0; i < 5; i++){ v += a * n(p); p *= 2.03; a *= 0.5; } return v; }
void fragment(){
	vec2 uv = UV * vec2(1.8, 1.0);
	float t = TIME * 0.03;
	float fog = fbm(uv * 3.0 + vec2(t, t * 0.4)) * fbm(uv * 1.5 - vec2(t * 0.7, 0.0));
	vec3 col = mix(vec3(0.01, 0.015, 0.02), vec3(0.12, 0.15, 0.15), fog);
	float fire = smoothstep(0.55, 1.0, UV.y) * (0.6 + 0.4 * fbm(vec2(UV.x * 6.0, TIME * 0.5)));
	col += vec3(0.55, 0.18, 0.04) * fire * 0.6;
	float vig = smoothstep(1.1, 0.35, distance(UV, vec2(0.5)));
	COLOR = vec4(col * vig, 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	bg.material = mat
	add_child(bg)

	# Brasas que suben
	var em := CPUParticles2D.new()
	em.amount = 90
	em.lifetime = 6.0
	em.preprocess = 6.0
	em.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	em.emission_rect_extents = Vector2(900, 10)
	em.direction = Vector2(0, -1)
	em.spread = 25.0
	em.gravity = Vector2(8, -6)
	em.initial_velocity_min = 30.0
	em.initial_velocity_max = 90.0
	em.scale_amount_min = 1.5
	em.scale_amount_max = 4.0
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.6, 0.2, 1.0))
	grad.set_color(1, Color(1.0, 0.2, 0.05, 0.0))
	em.color_ramp = grad
	add_child(em)
	em.position = Vector2(800, 940)
	resized.connect(func() -> void: em.position = Vector2(size.x * 0.5, size.y + 40.0))


func _layout() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 56 if side in ["left", "right"] else 36)
	add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	margin.add_child(row)

	# Columna izquierda: título
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.9
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(left)
	var t := _label(80, Color(1.0, 0.72, 0.4))
	t.text = "SUPERVIVENCIA"
	t.add_theme_constant_override("shadow_offset_y", 5)
	t.clip_text = true   # sin ancho mínimo: el tamaño de letra se ajusta a la columna
	left.add_child(t)
	left.resized.connect(func() -> void:
		t.add_theme_font_size_override("font_size", clampi(int(left.size.x / 8.4), 34, 80)))
	var line := ColorRect.new()
	line.color = Color(1.0, 0.55, 0.2, 0.7)
	line.custom_minimum_size = Vector2(0, 4)
	left.add_child(line)
	var sub := _label(24, Color(0.8, 0.84, 0.84))
	sub.text = "Resista las rondas. Gane Brasas.\nAbra el mapa zona por zona."
	left.add_child(sub)
	var v := _label(16, Color(0.55, 0.55, 0.55))
	v.text = VERSION
	left.add_child(v)

	# Columna derecha: tarjeta con la página actual
	var right := CenterContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.1
	row.add_child(right)
	_card = PanelContainer.new()
	var st := _flat(Color(0.03, 0.025, 0.02, 0.78), Color(1.0, 0.6, 0.3, 0.35), 2)
	st.set_corner_radius_all(14)
	st.set_content_margin_all(26)
	_card.add_theme_stylebox_override("panel", st)
	right.add_child(_card)


# ------------------------------------------------------------------ páginas
func _page(width: float = 520.0) -> VBoxContainer:
	var p := VBoxContainer.new()
	# En el teléfono (interfaz ×1,3) la tarjeta es más estrecha para que quepa al lado del título.
	p.custom_minimum_size = Vector2(width * (0.78 if Settings.touch_controls() else 1.0), 0)
	p.add_theme_constant_override("separation", 14)
	_card.add_child(p)
	return p


func _header(p: VBoxContainer, text: String) -> void:
	var h := _label(34, Color(1.0, 0.8, 0.55))
	h.text = text
	p.add_child(h)


func _page_main() -> Control:
	var p := _page()
	p.add_child(_button("Jugar", func() -> void:
		MainScript.test_mode = false
		show_page("maps"), true))
	# v0.4d · Modo de prueba: inmortal, Brasas infinitas y panel para saltar rondas.
	p.add_child(_button("Modo de prueba", func() -> void:
		MainScript.test_mode = true
		show_page("maps")))
	p.add_child(_button("Opciones", func() -> void: show_page("options")))
	p.add_child(_button("Controles", func() -> void: show_page("controls")))
	if not Settings.is_mobile():
		p.add_child(_button("Salir", func() -> void: get_tree().quit()))
	return p


func _page_maps() -> Control:
	var p := _page(640.0)
	var hr := HBoxContainer.new()
	hr.add_theme_constant_override("separation", 12)
	p.add_child(hr)
	var h := _label(34, Color(1.0, 0.8, 0.55))
	h.text = "Elija un mapa"
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hr.add_child(h)
	# Dificultad (v0.4a7)
	var dif := OptionButton.new()
	for t in ["Dificultad: Fácil", "Dificultad: Normal", "Dificultad: Extremo"]:
		dif.add_item(t)
	dif.selected = maxi(DIFF_IDS.find(String(Settings.value("dificultad"))), 0)
	dif.custom_minimum_size = Vector2(250, 52)
	dif.add_theme_font_size_override("font_size", 22)
	dif.tooltip_text = "Fácil: criaturas con menos vida y daño · Extremo: más vida, daño, número y velocidad"
	dif.item_selected.connect(func(i: int) -> void: Settings.set_value("dificultad", DIFF_IDS[i]))
	hr.add_child(dif)
	for i in MAPS.size():
		p.add_child(_map_card(i))
	p.add_child(_button("Volver", func() -> void: show_page("main")))
	return p


## Tarjeta de mapa: franja de color, nombre grande y descripción. Se toca entera.
func _map_card(i: int) -> Button:
	var m: Dictionary = MAPS[i]
	var b := _button("", func() -> void: start_game(i))
	b.custom_minimum_size = Vector2(0, 106 if Settings.touch_controls() else 100)
	var hb := HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 14
	hb.offset_right = -14
	hb.add_theme_constant_override("separation", 16)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(hb)
	var sw := ColorRect.new()
	sw.color = m["color"]
	sw.custom_minimum_size = Vector2(8, 0)
	sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(sw)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(vb)
	var n := _label(28, Color(0.95, 0.9, 0.82))
	n.text = "%d · %s" % [i + 1, m["name"]]
	vb.add_child(n)
	var d := _label(17, Color(0.7, 0.72, 0.72))
	d.text = m["desc"]
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(d)
	return b


func _page_options() -> Control:
	var p := _page(560.0)
	_header(p, "Opciones")

	p.add_child(_slider_row("Volumen", "volumen", 0.0, 1.0))
	p.add_child(_slider_row("Brillo", "brillo", 0.6, 1.8))

	var ql := _label(22, Color.WHITE)
	ql.text = "Calidad gráfica"
	p.add_child(ql)
	var q := OptionButton.new()
	q.add_item("Alta (niebla volumétrica, reflejos, sombras de fuego)")
	q.add_item("Baja (teléfonos y equipos modestos)")
	q.selected = 0 if Settings.high_quality() else 1
	q.custom_minimum_size = Vector2(0, 52)
	q.add_theme_font_size_override("font_size", 20)
	q.item_selected.connect(func(i: int) -> void: Settings.set_value("calidad", "alta" if i == 0 else "baja"))
	p.add_child(q)

	var af := _check("Disparo automático al moverse (táctil)", bool(Settings.value("auto_disparo")))
	af.toggled.connect(func(on: bool) -> void: Settings.set_value("auto_disparo", on))
	var bl := _check("Sangre reducida", Settings.value("sangre") == "reducida")
	bl.toggled.connect(func(on: bool) -> void: Settings.set_value("sangre", "reducida" if on else "normal"))
	p.add_child(af)

	if not Settings.is_mobile():
		var fs := _check("Pantalla completa", bool(Settings.value("pantalla_completa")))
		fs.toggled.connect(func(on: bool) -> void: Settings.set_value("pantalla_completa", on))
		p.add_child(fs)

	p.add_child(_button("Volver", func() -> void: show_page("main")))
	return p


func _page_controls() -> Control:
	var p := _page(600.0)
	_header(p, "Controles")
	var c := _label(21, Color(0.85, 0.85, 0.85))
	c.text = CONTROLS_TOUCH if Settings.touch_controls() else CONTROLS
	p.add_child(c)
	p.add_child(_button("Volver", func() -> void: show_page("main")))
	return p


func start_game(i: int = 0) -> void:
	WorldScript.map_id = i
	get_tree().change_scene_to_file(GAME_SCENE)


# ------------------------------------------------------------------ utilidades
func _label(sz: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _flat(c: Color, border: Color, bw: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(10)
	s.set_content_margin_all(12)
	return s


## Fila «nombre | deslizador» (ocupa una sola línea para que la página quepa en el teléfono).
func _slider_row(text: String, key: String, lo: float, hi: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var l := _label(22, Color.WHITE)
	l.text = text
	l.custom_minimum_size = Vector2(120, 0)
	row.add_child(l)
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = 0.05
	sl.value = float(Settings.value(key))
	sl.custom_minimum_size = Vector2(260, 44)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sl.value_changed.connect(func(v: float) -> void: Settings.set_value(key, v))
	row.add_child(sl)
	return row


func _check(text: String, on: bool) -> CheckBox:
	var cb := CheckBox.new()
	cb.text = text
	cb.add_theme_font_size_override("font_size", 20)
	cb.custom_minimum_size = Vector2(0, 48)
	cb.button_pressed = on
	return cb


func _button(text: String, cb: Callable, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(0, 68 if primary else 60)
	b.add_theme_font_size_override("font_size", 30 if primary else 26)
	b.add_theme_color_override("font_color", Color(0.92, 0.88, 0.8))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.55))
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.45, 0.45))
	b.add_theme_stylebox_override("normal", _flat(Color(0.08, 0.06, 0.05, 0.75), Color(0.9, 0.6, 0.3, 0.35), 1))
	b.add_theme_stylebox_override("hover", _flat(Color(0.3, 0.14, 0.05, 0.9), Color(1.0, 0.7, 0.3), 2))
	b.add_theme_stylebox_override("pressed", _flat(Color(0.45, 0.22, 0.07, 1.0), Color(1.0, 0.8, 0.4), 2))
	b.add_theme_stylebox_override("focus", _flat(Color(0.3, 0.14, 0.05, 0.6), Color(1.0, 0.8, 0.4, 0.8), 2))
	b.add_theme_stylebox_override("disabled", _flat(Color(0.05, 0.05, 0.05, 0.6), Color(0.3, 0.3, 0.3, 0.3), 1))
	b.pressed.connect(func() -> void:
		Sfx.play("swap", null, -6.0, 0.0)
		cb.call())
	return b
