extends CharacterBody3D
## Criatura del bosque. Tipos: hueco (básico), brasa (rápido), coloso (tanque).

signal died(enemy: Node3D)

const Mats := preload("res://scripts/materials.gd")

const TYPES := {
	"hueco": {"hp": 60.0, "speed": 3.8, "damage": 12.0, "range": 1.7, "cooldown": 1.0, "scale": 1.0,
		"skin": Color(0.32, 0.33, 0.3), "eyes": Color(0.6, 1.0, 0.7), "score": 10},
	"brasa": {"hp": 35.0, "speed": 6.4, "damage": 8.0, "range": 1.4, "cooldown": 0.7, "scale": 0.75,
		"skin": Color(0.15, 0.05, 0.02), "eyes": Color(1.0, 0.5, 0.1), "score": 15},
	"coloso": {"hp": 280.0, "speed": 2.3, "damage": 28.0, "range": 2.6, "cooldown": 1.6, "scale": 1.7,
		"skin": Color(0.2, 0.18, 0.2), "eyes": Color(1.0, 0.15, 0.1), "score": 40},
}

var kind := "hueco"
var hp := 60.0
var max_hp := 60.0
var speed := 3.8
var damage := 12.0
var attack_range := 1.7
var cooldown := 1.0
var score := 10
var target                              # player.gd
var nav                                 # world.gd (campo de flujo)
var last_crit := false                  # el último golpe recibido fue crítico (paga Brasas extra)
var dead := false

var _cd := 0.0
var _t := 0.0
var _growl_t := 0.0
var _stuck_t := 0.0
var _lost_t := 0.0                      # tiempo sin ruta (celda sin flujo: dentro de un objeto o del bosque)
var _prog_t := 0.0                      # tiempo sin moverse de `_anchor`
var _anchor := Vector3.INF
var unstuck_count := 0                  # veces que se recolocó (para pruebas)
var _side := 1.0
var _mat: StandardMaterial3D
var _model: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _flash := 0.0
var _base_emission := Color.BLACK


## speed_mult: curva de velocidad por ronda (0.55 en la ronda 1 → 1.0 desde la 6).
func setup(k: String, tgt, hp_mult: float, speed_mult: float = 1.0, world_nav = null) -> void:
	kind = k
	target = tgt
	nav = world_nav
	var d: Dictionary = TYPES[k]
	max_hp = d["hp"] * hp_mult
	hp = max_hp
	speed = d["speed"] * speed_mult * randf_range(0.9, 1.1)
	damage = d["damage"]
	attack_range = d["range"]
	cooldown = d["cooldown"]
	score = d["score"]
	_side = 1.0 if randf() < 0.5 else -1.0
	_growl_t = randf_range(2.0, 6.0)
	collision_layer = 4
	collision_mask = 1 | 4
	add_to_group("enemies")
	_build(d)


func _build(d: Dictionary) -> void:
	var s: float = d["scale"]
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45 * s
	cap.height = 1.8 * s
	cs.shape = cap
	cs.position = Vector3(0, 0.9 * s, 0)
	add_child(cs)

	_mat = StandardMaterial3D.new()
	_mat.albedo_color = d["skin"]
	_mat.roughness = 0.7
	_mat.normal_enabled = true
	_mat.normal_texture = Mats.noise_tex("skin_n", FastNoiseLite.TYPE_CELLULAR, 0.08, 128, true, 6.0, 3)
	_mat.emission_enabled = true
	_base_emission = Color(0.4, 0.1, 0.02) if kind == "brasa" else Color.BLACK
	_mat.emission = _base_emission
	_mat.emission_energy_multiplier = 2.0
	_mat.rim_enabled = true
	_mat.rim = 0.4

	_model = Node3D.new()
	add_child(_model)
	_model.scale = Vector3.ONE * s

	var body := MeshInstance3D.new()
	var bm := CapsuleMesh.new()
	bm.radius = 0.38
	bm.height = 1.3
	body.mesh = bm
	body.material_override = _mat
	_model.add_child(body)
	body.position = Vector3(0, 0.95, 0)
	body.rotation.x = 0.25

	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.26
	hm.height = 0.5
	head.mesh = hm
	head.material_override = _mat
	_model.add_child(head)
	head.position = Vector3(0, 1.62, -0.18)

	var eye_mat := Mats.flat("eye_%s" % kind, d["eyes"], 0.3, 0.0, d["eyes"], 8.0)
	for x in [-0.1, 0.1]:
		var eye := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.05
		em.height = 0.1
		eye.mesh = em
		eye.material_override = eye_mat
		head.add_child(eye)
		eye.position = Vector3(x, 0.03, -0.22)

	_arm_l = _make_arm(-0.45)
	_arm_r = _make_arm(0.45)


func _make_arm(x: float) -> Node3D:
	var pivot := Node3D.new()
	_model.add_child(pivot)
	pivot.position = Vector3(x, 1.35, -0.05)
	var arm := MeshInstance3D.new()
	var am := CapsuleMesh.new()
	am.radius = 0.09
	am.height = 1.0
	arm.mesh = am
	arm.material_override = _mat
	pivot.add_child(arm)
	arm.position = Vector3(0, -0.45, -0.1)
	pivot.rotation.x = -1.0
	return pivot


func _physics_process(delta: float) -> void:
	if dead:
		return
	_t += delta
	_cd -= delta
	_flash = maxf(_flash - delta * 5.0, 0.0)
	_mat.emission = _base_emission.lerp(Color(1, 0.9, 0.8), _flash)

	_growl_t -= delta
	if _growl_t <= 0.0:
		_growl_t = randf_range(4.0, 9.0)
		Sfx.play("growl", global_position, -4.0 if kind != "coloso" else 2.0, 0.2)

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0

	if target == null or not is_instance_valid(target) or target.get("dead") == true:
		velocity.x = move_toward(velocity.x, 0, delta * 10.0)
		velocity.z = move_toward(velocity.z, 0, delta * 10.0)
		move_and_slide()
		return

	var to: Vector3 = target.global_position - global_position
	to.y = 0
	var dist := to.length()
	var dir := to / maxf(dist, 0.001)
	if nav != null and dist > 2.5:
		# Bajar por el campo de flujo: rodea obstáculos y sigue los senderos y puertas.
		var fd: Vector3 = nav.flow_dir(global_position)
		if fd != Vector3.ZERO:
			dir = fd

	if nav != null and dist > 3.0 and _t > 2.0:
		_watch_stuck(delta)

	# Separación entre criaturas
	var sep := Vector3.ZERO
	var others: Array = nav.enemy_list() if nav != null else get_tree().get_nodes_in_group("enemies")
	for e in others:
		if e == self or not is_instance_valid(e):
			continue
		var off: Vector3 = global_position - (e as Node3D).global_position
		off.y = 0
		var dl := off.length()
		if dl < 1.6 and dl > 0.001:
			sep += off / dl * (1.6 - dl)

	var move := dir + sep * 0.8
	if _stuck_t > 0.0:
		_stuck_t -= delta
		move += dir.cross(Vector3.UP) * _side * 1.4
	move.y = 0
	move = move.normalized()

	# «Despertar»: los primeros 2 s tras salir de la tierra caminan al 70 %.
	var spd := speed * (0.7 if _t < 2.0 else 1.0)
	if nav != null:
		spd *= nav.slow_factor(global_position)
	var reach := dist <= attack_range and _clear_to_target()
	if not reach:
		velocity.x = move.x * spd
		velocity.z = move.z * spd
	else:
		velocity.x = move_toward(velocity.x, 0, delta * 20.0)
		velocity.z = move_toward(velocity.z, 0, delta * 20.0)
		if _cd <= 0.0:
			_cd = cooldown
			_attack()

	var before := global_position
	move_and_slide()
	if not reach and before.distance_to(global_position) < spd * delta * 0.25 and _stuck_t <= 0.0:
		_stuck_t = 0.8
		_side = -_side

	if dir.length() > 0.1:
		var target_yaw := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, delta * 8.0)

	# Animación procedural
	var walk := sin(_t * speed * 2.2)
	_model.position.y = absf(walk) * 0.06
	_arm_l.rotation.x = -1.1 + walk * 0.35
	_arm_r.rotation.x = -1.1 - walk * 0.35


## Vigila si la criatura quedó atrapada y la recoloca:
## - sin ruta 1,5 s (dentro de un objeto o del bosque) → sitio libre más cercano o punto de aparición;
## - con ruta pero sin moverse 1,5 m en 4 s (trabada contra algo) → dos celdas más adelante en la ruta.
func _watch_stuck(delta: float) -> void:
	var c: int = nav.cell_of(global_position)
	var f: int = nav.flow[c] if c >= 0 else -1
	_lost_t = _lost_t + delta if f < 0 else 0.0
	var here := Vector3(global_position.x, 0, global_position.z)
	if here.distance_to(_anchor) > 1.5:
		_anchor = here
		_prog_t = 0.0
	else:
		_prog_t += delta
	var p := Vector3.INF
	if _lost_t > 1.5:
		p = nav.rescue_point(global_position)
	elif _prog_t > 4.0:
		p = nav.flow_step(global_position, 2)
	else:
		return
	_lost_t = 0.0
	_prog_t = 0.0
	if p != Vector3.INF:
		global_position = p + Vector3(0, 0.2, 0)
		velocity = Vector3.ZERO
		_anchor = Vector3(p.x, 0, p.z)
		unstuck_count += 1


## Sin empalizada ni puerta entre la criatura y el jugador (no golpea a través de muros).
func _clear_to_target() -> bool:
	var from := global_position + Vector3(0, 1.0, 0)
	var to: Vector3 = target.global_position + Vector3(0, 1.0, 0)
	var q := PhysicsRayQueryParameters3D.create(from, to, 1, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _attack() -> void:
	var tw := create_tween()
	tw.tween_property(_arm_r, "rotation:x", -2.2, 0.08)
	tw.tween_property(_arm_r, "rotation:x", -0.4, 0.12)
	Sfx.play("growl", global_position, -6.0, 0.3)
	if target.global_position.distance_to(global_position) <= attack_range + 0.6 and target.has_method("take_damage"):
		target.take_damage(damage, global_position)


func take_damage(amount: float, from: Vector3) -> void:
	if dead:
		return
	hp -= amount
	_flash = 1.0
	var push := global_position - from
	push.y = 0
	if push.length() > 0.01:
		velocity += push.normalized() * (2.5 if kind != "coloso" else 0.6)
	if hp <= 0.0:
		_die()


func _die() -> void:
	dead = true
	collision_layer = 0
	remove_from_group("enemies")
	Sfx.play("death", global_position, 0.0, 0.15)
	Mats.burst(get_parent(), global_position + Vector3(0, 1.0, 0), Color(0.4, 1.0, 0.6) if kind == "hueco" else Color(1.0, 0.4, 0.1), 24, 6.0, 0.3)
	died.emit(self)
	var tw := create_tween()
	tw.tween_property(_model, "rotation:x", -PI * 0.5, 0.35).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_model, "position:y", -0.3, 0.35)
	tw.tween_interval(0.8)
	tw.tween_property(_model, "scale", Vector3.ONE * 0.01, 0.4)
	tw.tween_callback(queue_free)
