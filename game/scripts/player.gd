class_name Player
extends CharacterBody2D

# Jugador: movimiento WASD, apuntado con el ratón, vida e invulnerabilidad.
# Tres armas (teclas 1/2/3); solo la activa dispara.

signal damaged(amount: int)
signal died
signal weapon_changed(data: WeaponData)

const SPEED := 300.0
const MAX_HP := 100
const INVULN_TIME := 0.8
const KNOCK_SPEED := 350.0
const KNOCK_DECAY := 1800.0

var hp := MAX_HP
var dead := false
var weapons: Array[Weapon] = []
var active := 0
var _invuln := 0.0
var _knock := Vector2.ZERO
var _aim := Vector2.RIGHT


func _ready() -> void:
	add_to_group("player")
	for child in $Weapons.get_children():
		if child is Weapon:
			weapons.append(child as Weapon)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or dead:
		return
	match key.physical_keycode:
		KEY_1:
			_select_weapon(0)
		KEY_2:
			_select_weapon(1)
		KEY_3:
			_select_weapon(2)


func _select_weapon(index: int) -> void:
	if index < 0 or index >= weapons.size() or index == active:
		return
	active = index
	weapon_changed.emit(weapons[active].data)


func _physics_process(delta: float) -> void:
	if dead:
		return

	# Apuntado hacia el cursor (el cuerpo no rota, para que la cámara no gire).
	var to_mouse := get_global_mouse_position() - global_position
	_aim = to_mouse.normalized() if to_mouse.length() > 1.0 else Vector2.RIGHT
	queue_redraw()

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not weapons.is_empty():
		weapons[active].try_fire(global_position + _aim * 18.0, _aim)

	var input_dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_D):
		input_dir.x += 1.0
	if Input.is_physical_key_pressed(KEY_A):
		input_dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		input_dir.y += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		input_dir.y -= 1.0

	_knock = _knock.move_toward(Vector2.ZERO, KNOCK_DECAY * delta)
	velocity = input_dir.normalized() * SPEED + _knock
	move_and_slide()

	_update_invuln(delta)


func take_damage(amount: int, from_pos: Vector2) -> void:
	if dead or _invuln > 0.0:
		return
	hp = maxi(hp - amount, 0)
	_invuln = INVULN_TIME
	_knock = (global_position - from_pos).normalized() * KNOCK_SPEED
	damaged.emit(amount)
	if hp <= 0:
		dead = true
		velocity = Vector2.ZERO
		_knock = Vector2.ZERO
		died.emit()


func _update_invuln(delta: float) -> void:
	if _invuln > 0.0:
		_invuln = maxf(_invuln - delta, 0.0)
		# Parpadeo mientras dura la invulnerabilidad.
		modulate.a = 0.35 if int(_invuln * 20.0) % 2 == 0 else 1.0
	elif modulate.a != 1.0:
		modulate.a = 1.0


func _draw() -> void:
	draw_circle(Vector2.ZERO, 16.0, Color(0.3, 0.8, 1.0))
	# Cañón hacia el cursor.
	draw_line(_aim * 8.0, _aim * 24.0, Color.WHITE, 5.0)
