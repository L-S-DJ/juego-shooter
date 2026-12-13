class_name HUD
extends CanvasLayer

# Interfaz: vida, oleada, bajas, cronómetro, arma activa, tipo de daño y pantalla final.
# Nodo con process_mode ALWAYS para responder a R con el juego pausado.

signal restart_requested

var _health_bar: ProgressBar
var _wave_label: Label
var _kills_label: Label
var _time_label: Label
var _weapon_label: Label
var _damage_label: Label
var _overlay: ColorRect
var _overlay_label: Label


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_health_bar = ProgressBar.new()
	_health_bar.position = Vector2(20, 20)
	_health_bar.size = Vector2(260, 22)
	_health_bar.show_percentage = false
	root.add_child(_health_bar)

	_wave_label = _make_label(root, Vector2(20, 52))
	_kills_label = _make_label(root, Vector2(20, 78))
	_time_label = _make_label(root, Vector2(20, 104))
	_weapon_label = _make_label(root, Vector2(20, 130))
	_damage_label = _make_label(root, Vector2(20, 156))

	_overlay = ColorRect.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.color = Color(0, 0, 0, 0.6)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.visible = false
	root.add_child(_overlay)

	_overlay_label = Label.new()
	_overlay_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_overlay_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_label.add_theme_font_size_override("font_size", 40)
	_overlay.add_child(_overlay_label)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_R and _overlay.visible:
		restart_requested.emit()


func set_health(hp: int, max_hp: int) -> void:
	_health_bar.max_value = max_hp
	_health_bar.value = hp


func set_wave(wave_num: int, total: int) -> void:
	_wave_label.text = "Oleada %d / %d" % [wave_num, total]


func set_kills(kills: int) -> void:
	_kills_label.text = "Bajas: %d" % kills


func set_time(seconds: float) -> void:
	var secs := int(seconds)
	_time_label.text = "Tiempo: %d:%02d" % [floori(secs / 60.0), secs % 60]


# Arma activa: nombre y tecla. Tipo de daño con su color.
func set_weapon(data: WeaponData) -> void:
	_weapon_label.text = "Arma: %s [%s]" % [data.display_name, data.key_label]
	_damage_label.text = "Daño: %s" % Damage.name_of(data.damage_type)
	_damage_label.add_theme_color_override("font_color", Damage.color_of(data.damage_type))


func show_game_over() -> void:
	_show_overlay("GAME OVER\n\nPresiona R para reiniciar")


func show_victory() -> void:
	_show_overlay("OLEADAS SUPERADAS\n\nPresiona R para reiniciar")


func _show_overlay(text: String) -> void:
	_overlay_label.text = text
	_overlay.visible = true


func _make_label(parent: Control, pos: Vector2) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", 18)
	parent.add_child(label)
	return label
