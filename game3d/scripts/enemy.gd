extends CharacterBody3D
## Criatura. Tipos: hueco (básico), brasa (rápido), coloso (tanque).
## v0.4a6: ahogado (mapa 2, el agua no lo frena), carbonero (mapa 3, explota al llegar) y jefes:
## madre (mapa 2, invoca ahogados) y capataz (mapa 3, embiste).
## v0.4a7: la Madre lanza fango (daña y frena) y el Capataz da un pisotón de ceniza en área.
## v0.4c: estados por munición especial (quemadura, frío, congelación) y ataque a los aliados cercanos.

signal died(enemy: Node3D)

const Mats := preload("res://scripts/materials.gd")

const TYPES := {
	"hueco": {"hp": 60.0, "speed": 3.8, "damage": 12.0, "range": 1.7, "cooldown": 1.0, "scale": 1.0,
		"skin": Color(0.32, 0.33, 0.3), "eyes": Color(0.6, 1.0, 0.7), "score": 10},
	"brasa": {"hp": 35.0, "speed": 6.4, "damage": 8.0, "range": 1.4, "cooldown": 0.7, "scale": 0.75,
		"skin": Color(0.15, 0.05, 0.02), "eyes": Color(1.0, 0.5, 0.1), "score": 15},
	"coloso": {"hp": 280.0, "speed": 2.3, "damage": 28.0, "range": 2.6, "cooldown": 1.6, "scale": 1.7,
		"skin": Color(0.2, 0.18, 0.2), "eyes": Color(1.0, 0.15, 0.1), "score": 40},
	"ahogado": {"hp": 80.0, "speed": 3.6, "damage": 14.0, "range": 1.7, "cooldown": 1.1, "scale": 1.05,
		"skin": Color(0.16, 0.25, 0.27), "eyes": Color(0.4, 0.9, 1.0), "score": 15, "water_immune": true},
	"carbonero": {"hp": 45.0, "speed": 5.2, "damage": 30.0, "range": 2.0, "cooldown": 99.0, "scale": 0.9,
		"skin": Color(0.07, 0.06, 0.05), "eyes": Color(1.0, 0.55, 0.15), "score": 20, "explode": true},
	"madre": {"hp": 1800.0, "speed": 2.7, "damage": 30.0, "range": 3.2, "cooldown": 1.5, "scale": 2.6,
		"skin": Color(0.2, 0.32, 0.29), "eyes": Color(0.3, 1.0, 0.85), "score": 0, "water_immune": true,
		"boss": "La Madre del pantano"},
	"capataz": {"hp": 2000.0, "speed": 2.9, "damage": 32.0, "range": 3.0, "cooldown": 1.4, "scale": 2.5,
		"skin": Color(0.12, 0.08, 0.06), "eyes": Color(1.0, 0.4, 0.05), "score": 0, "boss": "El Capataz de ceniza"},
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
var main                                # main.gd (los jefes piden refuerzos)
var is_boss := false
var boss_name := ""
var exploded := false                   # el carbonero estalló (no paga baja)
var water_immune := false
var _explode := false
var _fuse_t := -1.0                     # carbonero: mecha encendida
var _ability_t := 6.0                   # jefes: tiempo hasta la habilidad
var _charge_t := 0.0                    # capataz: embestida en curso
var _windup_t := 0.0                    # capataz: aviso antes de embestir
var _charge_dir := Vector3.ZERO
var _charge_hit := false
var _mud_t := 3.0                       # madre: próximo lanzamiento de fango
var _slam_t := 3.0                      # capataz: próximo pisotón
var _slam_wind := 0.0                   # capataz: aviso del pisotón
var _burn_t := 0.0                      # munición incendiaria: segundos de quemadura
var _burn_dps := 0.0
var _burn_tick := 0.0
var _slow_t := 0.0                      # munición de hielo: frenado
var _freeze_t := 0.0                    # munición de hielo: congelado
var _ice_hits := 0
var _ice_last := -10.0
var _player                             # el jugador (target vuelve a él)
var _retarget_t := 0.0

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
	_player = tgt
	nav = world_nav
	var d: Dictionary = TYPES[k]
	max_hp = d["hp"] * hp_mult
	hp = max_hp
	speed = d["speed"] * speed_mult * randf_range(0.9, 1.1)
	damage = d["damage"]
	attack_range = d["range"]
	cooldown = d["cooldown"]
	score = d["score"]
	water_immune = d.get("water_immune", false)
	_explode = d.get("explode", false)
	boss_name = d.get("boss", "")
	is_boss = boss_name != ""
	_ability_t = 2.5 if kind == "capataz" else 6.0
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
	_base_emission = Color(0.4, 0.1, 0.02) if kind in ["brasa", "carbonero"] else Color.BLACK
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

	if is_boss:
		# Luz propia: el jefe se ve aunque esté lejos de las luces del mapa.
		var glow := OmniLight3D.new()
		glow.light_color = d["eyes"]
		glow.light_energy = 2.2
		glow.omni_range = 9.0
		add_child(glow)
		glow.position = Vector3(0, 5.0, 0)
		# Cuernos de jefe
		var horn_mat := Mats.flat("boss_horn", Color(0.08, 0.07, 0.06), 0.5, 0.0, d["eyes"], 0.6)
		for x in [-0.16, 0.16]:
			var horn := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.0
			cm.bottom_radius = 0.07
			cm.height = 0.45
			cm.radial_segments = 6
			horn.mesh = cm
			horn.material_override = horn_mat
			head.add_child(horn)
			horn.position = Vector3(x, 0.25, 0.0)
			horn.rotation.z = -x * 2.5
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
		Sfx.play("growl", global_position, -4.0 if kind != "coloso" and not is_boss else 2.0, 0.2)

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0

	_update_status(delta)
	if dead:
		return
	_retarget_t -= delta
	if _retarget_t <= 0.0 or not is_instance_valid(target) or target.get("dead") == true:
		_retarget_t = 0.4
		_retarget()
	if target == null or not is_instance_valid(target) or target.get("dead") == true:
		velocity.x = move_toward(velocity.x, 0, delta * 10.0)
		velocity.z = move_toward(velocity.z, 0, delta * 10.0)
		move_and_slide()
		return

	var to: Vector3 = target.global_position - global_position
	to.y = 0
	var dist := to.length()
	if _freeze_t > 0.0:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return
	if _special(delta, to, dist):
		return
	var dir := to / maxf(dist, 0.001)
	if nav != null and dist > 2.5 and target == _player:
		# Bajar por el campo de flujo: rodea obstáculos y sigue los senderos y puertas.
		var fd: Vector3 = nav.flow_dir(global_position)
		if fd != Vector3.ZERO:
			dir = fd

	if nav != null and dist > 3.0 and _t > 2.0 and target == _player:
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
	if _slow_t > 0.0:
		spd *= 0.6
	if nav != null and not water_immune:
		spd *= nav.slow_factor(global_position)
	var reach := dist <= attack_range and _clear_to_target()
	if not reach:
		velocity.x = move.x * spd
		velocity.z = move.z * spd
	else:
		velocity.x = move_toward(velocity.x, 0, delta * 20.0)
		velocity.z = move_toward(velocity.z, 0, delta * 20.0)
		if _explode:
			if _fuse_t < 0.0:
				_fuse_t = 0.7
				Sfx.play("empty", global_position, 2.0, 0.0)
		elif _cd <= 0.0:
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
		velocity += push.normalized() * (0.0 if is_boss else (2.5 if kind != "coloso" else 0.6))
	if hp <= 0.0:
		_die()


func _die() -> void:
	dead = true
	collision_layer = 0
	remove_from_group("enemies")
	Sfx.play("death", global_position, 0.0, 0.15)
	Mats.burst(get_parent(), global_position + Vector3(0, 1.0, 0), Color(0.4, 1.0, 0.6) if kind == "hueco" else Color(1.0, 0.4, 0.1), 60 if is_boss else 24, 9.0 if is_boss else 6.0, 0.3)
	died.emit(self)
	var tw := create_tween()
	tw.tween_property(_model, "rotation:x", -PI * 0.5, 0.35).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_model, "position:y", -0.3, 0.35)
	tw.tween_interval(0.8)
	tw.tween_property(_model, "scale", Vector3.ONE * 0.01, 0.4)
	tw.tween_callback(queue_free)


# ------------------------------------------------------------------ v0.4c: estados y aliados
## Munición especial: "fuego" (quema 3 s, 8 % del daño por segundo), "hielo" (−40 % 2 s; la
## 4.ª bala seguida congela 1 s, salvo jefes) y "perforante" (sin estado; lo aplica el arma).
func apply_status(kind_s: String, dmg: float) -> void:
	if dead:
		return
	match kind_s:
		"fuego":
			_burn_t = 3.0
			_burn_dps = maxf(_burn_dps, dmg * 0.08)
		"hielo":
			_slow_t = 2.0
			_ice_hits = _ice_hits + 1 if _t - _ice_last < 1.5 else 1
			_ice_last = _t
			if _ice_hits >= 4 and not is_boss:
				_ice_hits = 0
				_freeze_t = 1.0


func _update_status(delta: float) -> void:
	_slow_t = maxf(_slow_t - delta, 0.0)
	_freeze_t = maxf(_freeze_t - delta, 0.0)
	var tint := Color.BLACK
	if _freeze_t > 0.0:
		tint = Color(0.3, 0.7, 1.0) * 1.5
	elif _slow_t > 0.0:
		tint = Color(0.2, 0.45, 0.8)
	if _burn_t > 0.0:
		_burn_t -= delta
		_burn_tick -= delta
		tint = Color(1.0, 0.4, 0.05) * (0.8 + 0.4 * sin(_t * 18.0))
		if _burn_tick <= 0.0:
			_burn_tick = 0.5
			Mats.burst(get_parent(), global_position + Vector3(0, 1.2, 0), Color(1.0, 0.5, 0.1), 4, 2.0, 0.15)
			hp -= _burn_dps * 0.5
			if main != null:
				main.damage_number(global_position + Vector3(0, 1.4, 0), _burn_dps * 0.5)
			if hp <= 0.0:
				_die()
				return
		if _burn_t <= 0.0:
			_burn_dps = 0.0
	if tint != Color.BLACK:
		_mat.emission = _mat.emission.lerp(tint, 0.6)


## Cambia de objetivo: un aliado de pie a menos de 6 m (y más cerca que el jugador) o el jugador.
func _retarget() -> void:
	var best = _player
	var best_d := INF
	if _player != null and is_instance_valid(_player):
		best_d = (_player as Node3D).global_position.distance_to(global_position)
	if main != null and main.get("allies") != null:
		for a in main.allies:
			if not is_instance_valid(a) or a.get("dead") == true:
				continue
			var d: float = (a as Node3D).global_position.distance_to(global_position)
			if d < 6.0 and d < best_d:
				best_d = d
				best = a
	target = best


# ------------------------------------------------------------------ v0.4a6: carbonero y jefes
## Comportamientos propios. Devuelve true si ya movió a la criatura este cuadro.
func _special(delta: float, to: Vector3, dist: float) -> bool:
	if _explode and _fuse_t >= 0.0:
		# Mecha encendida: se queda quieto, brilla y estalla.
		_fuse_t -= delta
		_flash = 0.5 + 0.5 * sin(_t * 40.0)
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		if _fuse_t <= 0.0:
			_blow_up()
		return true
	if kind == "madre":
		_ability_t -= delta
		if _ability_t <= 0.0:
			_ability_t = 8.0
			if main != null and main.has_method("summon_near"):
				Sfx.play("wave_start", global_position, -4.0, 0.1)
				Mats.burst(get_parent(), global_position + Vector3(0, 1.5, 0), Color(0.3, 1.0, 0.85), 30, 5.0, 0.25)
				main.summon_near(global_position, "ahogado", 3)
		_mud_t -= delta
		if _mud_t <= 0.0 and dist > 3.0 and dist < 22.0 and main != null and main.has_method("throw_mud"):
			_mud_t = 3.2
			# Tres bolas: una donde estará el jugador y dos a los lados.
			var lead: Vector3 = target.global_position + Vector3(target.velocity.x, 0, target.velocity.z) * 0.8
			var side := (to / maxf(dist, 0.01)).cross(Vector3.UP)
			main.throw_mud(global_position, lead)
			main.throw_mud(global_position, lead + side * 3.5)
			main.throw_mud(global_position, lead - side * 3.5)
			Sfx.play("growl", global_position, 2.0, 0.2)
			var tw := create_tween()
			tw.tween_property(_arm_r, "rotation:x", -2.6, 0.15)
			tw.tween_property(_arm_r, "rotation:x", -0.6, 0.2)
	elif kind == "capataz":
		if _slam_wind > 0.0:
			_slam_wind -= delta
			_flash = 0.8
			velocity.x = 0.0
			velocity.z = 0.0
			move_and_slide()
			_arm_l.rotation.x = -2.8
			_arm_r.rotation.x = -2.8
			if _slam_wind <= 0.0:
				_slam()
			return true
		_slam_t -= delta
		if _slam_t <= 0.0 and dist < 5.0 and _windup_t <= 0.0 and _charge_t <= 0.0:
			_slam_t = 5.0
			_slam_wind = 0.7
			Sfx.play("growl", global_position, 5.0, 0.0)
			_slam_ring(0.7)
			return true
		if _windup_t > 0.0:
			_windup_t -= delta
			_flash = 0.6
			velocity.x = 0.0
			velocity.z = 0.0
			move_and_slide()
			if _windup_t <= 0.0:
				_charge_t = 0.9
				_charge_hit = false
				Sfx.play("door", global_position, 0.0, 0.1)
			return true
		if _charge_t > 0.0:
			_charge_t -= delta
			velocity.x = _charge_dir.x * 13.0
			velocity.z = _charge_dir.z * 13.0
			move_and_slide()
			Mats.burst(get_parent(), global_position + Vector3(0, 0.3, 0), Color(1.0, 0.45, 0.1), 2, 2.0, 0.2)
			if not _charge_hit and target.global_position.distance_to(global_position) < 2.8:
				_charge_hit = true
				target.take_damage(25.0, global_position)
			return true
		_ability_t -= delta
		if _ability_t <= 0.0 and dist > 4.0 and dist < 18.0 and _clear_to_target():
			_ability_t = 6.5
			_windup_t = 0.6
			_charge_dir = to / dist
			rotation.y = atan2(-_charge_dir.x, -_charge_dir.z)
			Sfx.play("growl", global_position, 4.0, 0.0)
			return true
	return false


## Capataz: pisotón de ceniza; daña a menos de 5,5 m.
func _slam() -> void:
	var pos := global_position
	Sfx.play("door", pos, 4.0, 0.1)
	Mats.burst(get_parent(), pos + Vector3(0, 0.4, 0), Color(1.0, 0.45, 0.1), 50, 10.0, 0.3)
	Mats.burst(get_parent(), pos + Vector3(0, 0.4, 0), Color(0.2, 0.17, 0.15), 30, 6.0, 0.5, false)
	if target != null and is_instance_valid(target) and target.global_position.distance_to(pos) < 5.5:
		target.take_damage(22.0, pos)


## Anillo en el suelo que marca el área del pisotón durante el aviso.
func _slam_ring(dur: float) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 5.5
	cm.bottom_radius = 5.5
	cm.height = 0.03
	cm.radial_segments = 28
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.35, 0.05, 0.28)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_parent().add_child(mi)
	mi.global_position = Vector3(global_position.x, 0.06, global_position.z)
	mi.scale = Vector3(0.2, 1, 0.2)
	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3.ONE, dur)
	tw.tween_callback(mi.queue_free)


## Carbonero: estalla y daña al jugador a menos de 3,2 m (no a través de muros).
func _blow_up() -> void:
	exploded = true
	var pos := global_position + Vector3(0, 0.8, 0)
	Sfx.play("shotgun", pos, 4.0, 0.1)
	Mats.burst(get_parent(), pos, Color(1.0, 0.5, 0.1), 50, 9.0, 0.35)
	Mats.burst(get_parent(), pos, Color(0.15, 0.12, 0.1), 30, 4.0, 0.5, false)
	if target != null and is_instance_valid(target) and target.global_position.distance_to(global_position) < 3.2 and _clear_to_target():
		target.take_damage(damage, global_position)
	_die()
