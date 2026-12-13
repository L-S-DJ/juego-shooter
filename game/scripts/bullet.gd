class_name Bullet
extends Area2D

# Proyectil genérico (perdigón, hacha o bala ígnea). Configurado por WeaponData.
# Daño con caída por distancia si damage_far es distinto de damage.

var direction := Vector2.RIGHT
var origin := Vector2.ZERO
var _data: WeaponData
var _age := 0.0
var _lifetime := 0.5
var _spent := false


# Se llama antes de añadir el nodo a la escena.
func setup(pos: Vector2, dir: Vector2, data: WeaponData) -> void:
	position = pos
	origin = pos
	direction = dir.normalized()
	_data = data
	_lifetime = data.range_px / data.projectile_speed


func _ready() -> void:
	collision_layer = 0
	collision_mask = 5  # paredes (1) y enemigos (4)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = _data.projectile_radius
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += direction * _data.projectile_speed * delta
	rotation += _data.spin_speed * delta
	_age += delta
	if _age >= _lifetime:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _spent:
		return
	_spent = true
	var enemy := body as Enemy
	if enemy != null:
		var dist := origin.distance_to(global_position)
		enemy.take_damage(_damage_at(dist), direction, _data.damage_type)
		if _data.burn_dps > 0.0:
			enemy.apply_burn(_data.burn_dps, _data.burn_duration)
	queue_free()


# Daño base según distancia recorrida: lineal entre damage y damage_far.
func _damage_at(dist: float) -> float:
	var span := _data.falloff_end - _data.falloff_start
	var t := 1.0 if span <= 0.0 else clampf((dist - _data.falloff_start) / span, 0.0, 1.0)
	return lerpf(_data.damage, _data.damage_far, t)


func _draw() -> void:
	var col := Damage.color_of(_data.damage_type)
	var r := _data.projectile_radius
	draw_circle(Vector2.ZERO, r, col)
	if _data.spin_speed > 0.0:
		# Hoja del hacha: barra que gira con el proyectil.
		draw_line(Vector2(-r * 2.0, 0), Vector2(r * 2.0, 0), col, 3.0)
