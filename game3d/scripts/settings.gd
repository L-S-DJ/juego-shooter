extends RefCounted
## Opciones del jugador guardadas en user://ajustes.cfg.
## Uso: Settings.load_all() · Settings.value("calidad") · Settings.set_value("volumen", 0.8)

const PATH := "user://ajustes.cfg"
const DEFAULTS := {"volumen": 0.8, "calidad": "alta", "pantalla_completa": false}

static var _data: Dictionary = {}


static func load_all() -> void:
	_data = DEFAULTS.duplicate()
	var cf := ConfigFile.new()
	if cf.load(PATH) == OK:
		for k in DEFAULTS:
			_data[k] = cf.get_value("opciones", k, DEFAULTS[k])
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


static func apply() -> void:
	var vol: float = clampf(float(_data.get("volumen", 0.8)), 0.0, 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(vol, 0.0001)))
	AudioServer.set_bus_mute(0, vol <= 0.001)
	if DisplayServer.get_name() == "headless":
		return
	var fs: bool = _data.get("pantalla_completa", false)
	var mode := DisplayServer.window_get_mode()
	if fs and mode != DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not fs and mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
