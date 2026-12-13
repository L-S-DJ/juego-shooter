class_name Weapon
extends Node

# Arma genérica. Sus valores vienen de un WeaponData (.tres).
# Solo el arma activa del jugador dispara.

signal fired

@export var data: WeaponData

var _cooldown_left := 0.0


func _process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)


# origin: punto de salida del disparo. aim: dirección hacia el cursor.
func try_fire(origin: Vector2, aim: Vector2) -> bool:
	if _cooldown_left > 0.0:
		return false
	_cooldown_left = data.cooldown
	var base := aim.angle()
	var half := deg_to_rad(data.spread_deg * 0.5)
	var scene := get_tree().current_scene
	for i in data.pellets:
		var t := 0.0
		if data.pellets > 1:
			t = float(i) / float(data.pellets - 1)
		var dir := Vector2.from_angle(base + lerpf(-half, half, t))
		var bullet := Bullet.new()
		bullet.setup(origin, dir, data)
		scene.add_child(bullet)
	fired.emit()
	return true
