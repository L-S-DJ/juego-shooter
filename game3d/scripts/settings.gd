extends RefCounted
## Opciones del jugador guardadas en user://ajustes.cfg.
## Uso: Settings.load_all() · Settings.value("calidad") · Settings.set_value("volumen", 0.8)

const PATH := "user://ajustes.cfg"
const DEFAULTS := {"volumen": 0.8, "calidad": "alta", "pantalla_completa": false, "auto_disparo": true,
	"brillo": 1.0, "dificultad": "normal", "sangre": "normal"}
## En el teléfono la interfaz se agranda (botones y textos legibles con el dedo).
const MOBILE_UI_SCALE := 1.3

static var _data: Dictionary = {}


static func load_all() -> void:
	_data = DEFAULTS.duplicate()
	if is_mobile():
		_data["calidad"] = "baja"
	var cf := ConfigFile.new()
	if cf.load(PATH) == OK:
		for k in DEFAULTS:
			_data[k] = cf.get_value("opciones", k, DEFAULTS[k])
	if OS.get_cmdline_user_args().has("--baja"):
		_data["calidad"] = "baja"   # para probar en PC la calidad del teléfono
	apply()


static func value(key: String) -> Variant:
	if _data.is_empty():
		load_all()
	return _data.get(key, DEFAULTS.get(key))


static func set_value(key: String, v: Variant) -> void:
	if _data.is_empty():
		load_all()
	_data[key] = v
	var cf := ConfigFile.new()
	for k in _data:
		cf.set_value("opciones", k, _data[k])
	cf.save(PATH)
	apply()


static func high_quality() -> bool:
	return value("calidad") != "baja"


## Teléfono o tableta: controles táctiles en pantalla y calidad baja por defecto.
static func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("android")


## Controles táctiles: en móvil, o en PC con el argumento de usuario «-- --tactil» (para probar).
static func touch_controls() -> bool:
	return is_mobile() or OS.get_cmdline_user_args().has("--tactil")


## Escala de la interfaz: 1,3 en el teléfono (o en PC con «-- --tactil»), 1 en PC.
static func ui_scale() -> float:
	return MOBILE_UI_SCALE if touch_controls() else 1.0


static func apply() -> void:
	var vol: float = clampf(float(_data.get("volumen", 0.8)), 0.0, 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(vol, 0.0001)))
	AudioServer.set_bus_mute(0, vol <= 0.001)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null:
		tree.root.content_scale_factor = ui_scale()
	if DisplayServer.get_name() == "headless" or is_mobile():
		return
	var fs: bool = _data.get("pantalla_completa", false)
	var mode := DisplayServer.window_get_mode()
	if fs and mode != DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not fs and mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
