class_name Feedback
extends Node2D

# Feedback visual: sacudida de cámara, hitstop y números de daño (color por tipo).

@export var camera: Camera2D

var _shake_strength := 0.0
var _shake_time := 0.0
var _hitstop_active := false


func _process(delta: float) -> void:
	if camera == null:
		return
	if _shake_time > 0.0:
		_shake_time -= delta
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength
	elif camera.offset != Vector2.ZERO:
		camera.offset = Vector2.ZERO


func shake(strength: float, duration: float) -> void:
	_shake_strength = maxf(_shake_strength, strength) if _shake_time > 0.0 else strength
	_shake_time = maxf(_shake_time, duration)


func stop_shake() -> void:
	_shake_time = 0.0
	if camera != null:
		camera.offset = Vector2.ZERO


# Congela el juego unos milisegundos reales (ignora time_scale del timer).
func hitstop(duration: float) -> void:
	if _hitstop_active:
		return
	_hitstop_active = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
	_hitstop_active = false


# Número de daño que sube y se desvanece. Color según el tipo de daño.
func damage_number(amount: int, world_pos: Vector2, dmg_type: Damage.Type) -> void:
	var label := Label.new()
	label.text = str(amount)
	label.position = world_pos + Vector2(-8, -36)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Damage.color_of(dmg_type))
	add_child(label)
	var tw := label.create_tween().set_parallel(true)
	tw.tween_property(label, "position:y", label.position.y - 30.0, 0.6)
	tw.tween_property(label, "modulate:a", 0.0, 0.6)
	tw.finished.connect(label.queue_free)
