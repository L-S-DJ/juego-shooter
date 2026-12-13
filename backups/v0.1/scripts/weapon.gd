class_name Weapon
extends Node

# Escopeta corta: 5 perdigones en un cono de 20° total, cooldown de 0.45 s.

signal fired

const COOLDOWN := 0.45
const PELLETS := 5
const SPREAD_DEG := 20.0

var _cooldown_left := 0.0


func _process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)


# origin: punto de salida del disparo. aim: dirección hacia el cursor.
func try_fire(origin: Vector2, aim: Vector2) -> bool:
	if _cooldown_left > 0.0:
		return false
	_cooldown_left = COOLDOWN
	var base := aim.angle()
	var half := deg_to_rad(SPREAD_DEG * 0.5)
	var scene := get_tree().current_scene
	for i in PELLETS:
		var t := float(i) / float(PELLETS - 1)
		var dir := Vector2.from_angle(base + lerpf(-half, half, t))
		var bullet := Bullet.new()
		bullet.setup(origin, dir)
		scene.add_child(bullet)
	fired.emit()
	return true
