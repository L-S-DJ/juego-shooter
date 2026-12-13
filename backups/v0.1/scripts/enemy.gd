class_name Enemy
extends CharacterBody2D

# Enemigo perseguidor: persigue al jugador y hace daño por contacto.

signal damaged(amount: int, world_pos: Vector2)
signal died(world_pos: Vector2)

const SPEED := 120.0
const MAX_HP := 30
const CONTACT_DAMAGE := 15
const CONTACT_RANGE := 30.0
const CONTACT_PUSH := 80.0
const HIT_KNOCK := 180.0
const KNOCK_DECAY := 900.0
const RADIUS := 14.0

var hp := MAX_HP
var dead := false
var _knock := Vector2.ZERO
var _flash := 0.0
var _player: Player
var _shape: CollisionShape2D


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 4
	collision_mask = 5  # paredes (1) y otros enemigos (4)
	_shape = CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = RADIUS
	_shape.shape = circle
	add_child(_shape)
	_player = get_tree().get_first_node_in_group("player") as Player


func _physics_process(delta: float) -> void:
	if dead:
		return
	_knock = _knock.move_toward(Vector2.ZERO, KNOCK_DECAY * delta)
	var dir := Vector2.ZERO
	if is_instance_valid(_player) and not _player.dead:
		var to_player := _player.global_position - global_position
		dir = to_player.normalized()
		if to_player.length() < CONTACT_RANGE:
			_player.take_damage(CONTACT_DAMAGE, global_position)
			_knock = -dir * CONTACT_PUSH  # pequeño empuje al contacto
	velocity = dir * SPEED + _knock
	move_and_slide()


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
		queue_redraw()


func take_damage(amount: int, push_dir: Vector2) -> void:
	if dead:
		return
	hp -= amount
	_knock = push_dir.normalized() * HIT_KNOCK  # retroceso
	_flash = 0.1  # flash blanco
	queue_redraw()
	damaged.emit(amount, global_position)
	if hp <= 0:
		_die()


func _die() -> void:
	dead = true
	_knock = Vector2.ZERO
	_flash = 0.1
	# Diferido: no se puede cambiar la física dentro de un callback de colisión.
	set_deferred("collision_layer", 0)
	_shape.set_deferred("disabled", true)
	died.emit(global_position)
	# Destello: crece y se desvanece antes de desaparecer.
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.8, 1.8), 0.15)
	tw.tween_property(self, "modulate:a", 0.0, 0.15)
	tw.finished.connect(queue_free)


func _draw() -> void:
	var col := Color.WHITE if _flash > 0.0 else Color(0.85, 0.2, 0.2)
	draw_circle(Vector2.ZERO, RADIUS, col)
	draw_circle(Vector2.ZERO, RADIUS * 0.45, col.darkened(0.3))
