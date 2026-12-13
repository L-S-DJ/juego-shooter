class_name Enemy
extends CharacterBody2D

# Enemigo perseguidor: persigue al jugador y hace daño por contacto.
# Vida, velocidad, color y resistencias vienen de un EnemyData (.tres).

signal damaged(amount: int, world_pos: Vector2, dmg_type: Damage.Type)
signal died(world_pos: Vector2)

const CONTACT_DAMAGE := 15
const CONTACT_RANGE := 30.0
const CONTACT_PUSH := 80.0
const HIT_KNOCK := 180.0
const KNOCK_DECAY := 900.0
const RADIUS := 14.0
const BAR_WIDTH := 28.0

var data: EnemyData
var hp := 0
var max_hp := 0
var dead := false
var _knock := Vector2.ZERO
var _flash := 0.0
var _burn_dps := 0.0
var _burn_left := 0.0
var _burn_acc := 0.0
var _player: Player
var _shape: CollisionShape2D


# Llamar antes de añadir el nodo a la escena.
func setup(enemy_data: EnemyData, hp_multiplier: float = 1.0) -> void:
	data = enemy_data
	max_hp = roundi(data.max_hp * hp_multiplier)
	hp = max_hp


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
	# Quemadura: daño por tiempo afectado por la resistencia a fuego.
	if _burn_left > 0.0:
		_burn_left = maxf(_burn_left - delta, 0.0)
		_burn_acc += _burn_dps * data.multiplier(Damage.Type.FUEGO) * delta
		if _burn_acc >= 1.0:
			var ticks := floori(_burn_acc)
			_burn_acc -= ticks
			_receive(ticks, Vector2.ZERO, Damage.Type.FUEGO)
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
	velocity = dir * data.speed + _knock
	move_and_slide()


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
		queue_redraw()


# Daño de un golpe. base_damage se multiplica por la resistencia del tipo y se redondea.
func take_damage(base_damage: float, push_dir: Vector2, dmg_type: Damage.Type) -> void:
	_receive(roundi(base_damage * data.multiplier(dmg_type)), push_dir, dmg_type)


# Aplica quemadura: 'dps' de daño por segundo durante 'duration' segundos.
func apply_burn(dps: float, duration: float) -> void:
	if dead:
		return
	_burn_dps = dps
	_burn_left = duration


# Daño ya calculado (con resistencias). push_dir cero = sin retroceso.
func _receive(amount: int, push_dir: Vector2, dmg_type: Damage.Type) -> void:
	if dead:
		return
	if push_dir != Vector2.ZERO:
		_knock = push_dir.normalized() * HIT_KNOCK  # retroceso
	_flash = 0.1  # flash blanco
	queue_redraw()
	if amount <= 0:
		return
	hp -= amount
	damaged.emit(amount, global_position, dmg_type)
	if hp <= 0:
		_die()


func _die() -> void:
	dead = true
	_knock = Vector2.ZERO
	_burn_left = 0.0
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
	if data == null:
		return
	var col := Color.WHITE if _flash > 0.0 else data.color
	draw_circle(Vector2.ZERO, RADIUS, col)
	draw_circle(Vector2.ZERO, RADIUS * 0.45, col.darkened(0.3))
	if dead:
		return
	# Barra de vida: su color es el del tipo al que es más débil.
	var y := -RADIUS - 8.0
	var ratio := clampf(float(hp) / float(max_hp), 0.0, 1.0)
	draw_rect(Rect2(-BAR_WIDTH * 0.5, y, BAR_WIDTH, 4.0), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(-BAR_WIDTH * 0.5, y, BAR_WIDTH * ratio, 4.0), Damage.color_of(data.weakness_type()))
