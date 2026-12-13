class_name Bullet
extends Area2D

# Perdigón de escopeta: daño con caída por distancia y vida de 0.6 s.

const SPEED := 1000.0
const LIFETIME := 0.6
const DAMAGE_NEAR := 8.0
const DAMAGE_FAR := 2.0  # 25% del daño base
const FALLOFF_START := 150.0
const FALLOFF_END := 300.0

var direction := Vector2.RIGHT
var origin := Vector2.ZERO
var _age := 0.0
var _spent := false


# Se llama antes de añadir el nodo a la escena.
func setup(pos: Vector2, dir: Vector2) -> void:
	position = pos
	origin = pos
	direction = dir.normalized()


func _ready() -> void:
	collision_layer = 0
	collision_mask = 5  # paredes (1) y enemigos (4)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 3.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += direction * SPEED * delta
	_age += delta
	if _age >= LIFETIME:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _spent:
		return
	_spent = true
	if body.has_method("take_damage"):
		var dist := origin.distance_to(global_position)
		body.call("take_damage", _damage_at(dist), direction)
	queue_free()


# Daño completo hasta 150 px, cae linealmente hasta 25% a 300 px.
func _damage_at(dist: float) -> int:
	var t := clampf((dist - FALLOFF_START) / (FALLOFF_END - FALLOFF_START), 0.0, 1.0)
	return roundi(lerpf(DAMAGE_NEAR, DAMAGE_FAR, t))


func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.0, Color(1.0, 0.95, 0.6))
