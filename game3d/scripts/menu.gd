extends Control
## Menú principal del modo supervivencia: Jugar (elegir mapa), Opciones, Controles, Salir.
## Todo se construye por código. Las opciones se guardan con settings.gd.

const Settings := preload("res://scripts/settings.gd")
const GAME_SCENE := "res://scenes/main.tscn"
const VERSION := "v0.4a4 · prototipo"
const CONTROLS := "WASD · mover\nShift · correr\nRatón · apuntar\nClic izquierdo · disparar o usar\nR · recargar\n1-5 o rueda · elegir ranura\nE · recoger, comprar o abrir zonas\nG · soltar · Tab · inventario\nRetroceso · saltar el descanso\nEsc · pausa"

## Mapas del modo supervivencia; los que no tienen escena aún aparecen como «Próximamente».
const MAPS := [
	{"name": "Bosque tenebroso", "desc": "Niebla, árboles en llamas y ocho zonas que se abren con Brasas.", "ready": true},
	{"name": "Aldea anegada", "desc": "Casas sobre pilotes, agua y lluvia. (v0.5)", "ready": false},
	{"name": "Minas de ceniza", "desc": "Túneles, vagonetas y un generador de luz. (v0.6)", "ready": false},
]

var _pages: Dictionary = {}


func _ready() -> void:
	Settings.load_all()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_background()
	_title()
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


func _title() -> void:
	var box := VBoxContainer.new()
	box.position = Vector2(90, 70)
	add_child(box)
	var t := _label(64, Color(1.0, 0.72, 0.4))
	t.text = "SUPERVIVENCIA"
	box.add_child(t)
	var sub := _label(20, Color(0.75, 0.8, 0.8))
	sub.text = "Resista las rondas. Gane Brasas. Abra el bosque."
	box.add_child(sub)
	var v := _label(13, Color(0.5, 0.5, 0.5))
	v.text = VERSION
	v.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	v.position = Vector2(-200, -34)
	v.size = Vector2(180, 24)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(v)


# ------------------------------------------------------------------ páginas
func _page(width: float = 420.0) -> VBoxContainer:
	var p := VBoxContainer.new()
	p.position = Vector2(90, 260)
	p.custom_minimum_size = Vector2(width, 0)
	p.add_theme_constant_override("separation", 12)
	add_child(p)
	return p


func _page_main() -> Control:
	var p := _page()
	p.add_child(_button("Jugar", func() -> void: show_page("maps")))
	p.add_child(_button("Opciones", func() -> void: show_page("options")))
	p.add_child(_button("Controles", func() -> void: show_page("controls")))
	p.add_child(_button("Salir", func() -> void: get_tree().quit()))
	return p


func _page_maps() -> Control:
	var p := _page(560.0)
	var h := _label(28, Color(1.0, 0.8, 0.55))
	h.text = "Elija un mapa"
	p.add_child(h)
	for m in MAPS:
		var b := _button(m["name"] if m["ready"] else "%s · Próximamente" % m["name"], start_game if m["ready"] else func() -> void: pass)
		b.disabled = not m["ready"]
		p.add_child(b)
		var d := _label(14, Color(0.7, 0.72, 0.72) if m["ready"] else Color(0.45, 0.45, 0.45))
		d.text = m["desc"]
		p.add_child(d)
	p.add_child(_button("Volver", func() -> void: show_page("main")))
	return p


func _page_options() -> Control:
	var p := _page(520.0)
	var h := _label(28, Color(1.0, 0.8, 0.55))
	h.text = "Opciones"
	p.add_child(h)

	var vl := _label(18, Color.WHITE)
	vl.text = "Volumen general"
	p.add_child(vl)
	var vol := HSlider.new()
	vol.min_value = 0.0
	vol.max_value = 1.0
	vol.step = 0.05
	vol.value = float(Settings.value("volumen"))
	vol.custom_minimum_size = Vector2(400, 28)
	vol.value_changed.connect(func(v: float) -> void: Settings.set_value("volumen", v))
	p.add_child(vol)

	var ql := _label(18, Color.WHITE)
	ql.text = "Calidad gráfica"
	p.add_child(ql)
	var q := OptionButton.new()
	q.add_item("Alta (niebla volumétrica, reflejos, sombras de fuego)")
	q.add_item("Baja (para equipos modestos)")
	q.selected = 0 if Settings.high_quality() else 1
	q.add_theme_font_size_override("font_size", 16)
	q.item_selected.connect(func(i: int) -> void: Settings.set_value("calidad", "alta" if i == 0 else "baja"))
	p.add_child(q)

	var fs := CheckBox.new()
	fs.text = "Pantalla completa"
	fs.add_theme_font_size_override("font_size", 18)
	fs.button_pressed = bool(Settings.value("pantalla_completa"))
	fs.toggled.connect(func(on: bool) -> void: Settings.set_value("pantalla_completa", on))
	p.add_child(fs)

	p.add_child(_button("Volver", func() -> void: show_page("main")))
	return p


func _page_controls() -> Control:
	var p := _page(520.0)
	var h := _label(28, Color(1.0, 0.8, 0.55))
	h.text = "Controles"
	p.add_child(h)
	var c := _label(18, Color(0.85, 0.85, 0.85))
	c.text = CONTROLS
	p.add_child(c)
	p.add_child(_button("Volver", func() -> void: show_page("main")))
	return p


func start_game() -> void:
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
	s.set_corner_radius_all(6)
	s.set_content_margin_all(10)
	return s


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 52)
	b.add_theme_font_size_override("font_size", 24)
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
