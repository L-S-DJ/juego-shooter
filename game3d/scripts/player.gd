extends CharacterBody3D
## Jugador: WASD, apuntar con ratón, clic izq. disparar/usar, R recargar,
## 1-5 o rueda = ranura, E recoger o comprar, G soltar, Shift correr.
## v0.4a7: francotirador (atraviesa), lanzagranadas (explota), dificultad y fango de la Madre.

signal hurt(amount: float)
signal player_died
signal message(text: String)

const Mats := preload("res://scripts/materials.gd")
const Items := preload("res://scripts/items.gd")
const Settings := preload("res://scripts/settings.gd")
const PickupScript := preload("res://scripts/pickup.gd")

const SPEED := 6.5
const SPRINT := 9.5
const SLOTS := 5

var max_health := 100.0
var health := 100.0
var max_shield := 100.0
var shield := 0.0
var dead := false

var slots: Array = []                    # 5 diccionarios (vacío = {})
var selected := 0
var ammo := {"ligera": 60, "media": 30, "cartuchos": 8, "energia": 0}
## v0.4d · Mejoras de la mesa de armaduras: clave de Items.ARMOR -> nivel.
var armor := {}
var _since_hurt := 99.0

var reloading := false
var reload_t := 0.0
var reload_total := 1.0
var using := false
var use_t := 0.0
var use_total := 1.0
var nearest_pickup = null              # pickup.gd
var nearest_buy: Dictionary = {}       # compra del mapa más cercana (world.buyables)
var searching := false                 # registrando una caja (E, 1,5 s)
var search_t := 0.0
var search_total := 1.5
var _search_b: Dictionary = {}
var aim_point := Vector3.ZERO
var touch_mode := false                 # controles táctiles (touch.gd fija touch_aim)
var touch_aim := Vector2.ZERO           # dirección de la palanca derecha (x, z)
var auto_fire := false                  # táctil: dispara solo al objetivo fijado (sin palanca)
var auto_target = null                  # táctil: criatura fijada por la ayuda de puntería
var _assist_t := 0.0

var camera: Camera3D
var main                               # main.gd
var _fire_cd := 0.0
var _step_t := 0.0
var _model: Node3D
var _gun: MeshInstance3D
var _r_arm_l: Node3D
var _r_arm_r: Node3D
var _r_leg_l: Node3D
var _r_leg_r: Node3D
var _walk_t := 0.0
var _muzzle: Node3D
var _flashlight: SpotLight3D
var _muzzle_light: OmniLight3D
var _cam_shake := 0.0
var _trigger_held := false


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	add_to_group("player")
	for i in SLOTS:
		slots.append({})
	slots[0] = Items.weapon_item("pistol", 0)
	slots[3] = Items.consumable_item("venda", 5)
	_build()
	_refresh_gun()


func _build() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	add_child(cs)

	_model = Node3D.new()
	add_child(_model)
	# v0.5a3 · Robot humanoide propio: placas blancas, uniones negras, visor negro liso y luces en el pecho.
	var white := Mats.flat("robot_white", Color(0.86, 0.87, 0.88), 0.35, 0.1)
	var joint := Mats.flat("robot_joint", Color(0.05, 0.05, 0.06), 0.4, 0.5)
	var visor_m := Mats.flat("robot_visor", Color(0.01, 0.01, 0.02), 0.05, 0.8)
	var accent := Mats.flat("accent", Color(0.05, 0.3, 0.35), 0.3, 0.2, Color(0.1, 0.9, 1.0), 2.5)
	_rpart(_model, _rbox(Vector3(0.36, 0.18, 0.24)), joint, Vector3(0, 0.95, 0))
	_rpart(_model, _rcap(0.16, 0.45), joint, Vector3(0, 1.12, 0))
	var chest := _rpart(_model, _rbox(Vector3(0.5, 0.38, 0.3)), white, Vector3(0, 1.38, 0))
	for x in [-0.1, 0.1]:
		_rpart(chest, _rbox(Vector3(0.08, 0.05, 0.02)), accent, Vector3(x, 0.06, -0.16))
	_rpart(chest, _rbox(Vector3(0.36, 0.4, 0.14)), white, Vector3(0, -0.02, 0.2))
	_rpart(chest, _rbox(Vector3(0.05, 0.3, 0.02)), accent, Vector3(0, -0.02, 0.28))
	_rpart(_model, _rcap(0.06, 0.16), joint, Vector3(0, 1.62, 0))
	var head := _rpart(_model, _rsph(0.2, 0.46), white, Vector3(0, 1.8, 0))
	var face := _rpart(head, _rsph(0.17, 0.34), visor_m, Vector3(0, 0.0, -0.08))
	face.scale = Vector3(1.0, 0.9, 0.7)
	for x in [-0.3, 0.3]:
		_rpart(_model, _rsph(0.1, 0.2), joint, Vector3(x, 1.5, 0))
	var arm := [[_rcap(0.075, 0.38), white, -0.18], [_rsph(0.07, 0.14), joint, -0.38], [_rcap(0.07, 0.36), white, -0.56]]
	var leg := [[_rcap(0.09, 0.45), white, -0.2], [_rsph(0.075, 0.15), joint, -0.43], [_rcap(0.08, 0.45), white, -0.65], [_rbox(Vector3(0.14, 0.08, 0.24)), joint, -0.88]]
	_r_arm_l = _rlimb(Vector3(-0.3, 1.5, 0), arm)
	_r_arm_r = _rlimb(Vector3(0.3, 1.5, 0), arm)
	_r_leg_l = _rlimb(Vector3(-0.12, 0.9, 0), leg)
	_r_leg_r = _rlimb(Vector3(0.12, 0.9, 0), leg)
	_r_arm_r.rotation.x = -1.05
	_r_arm_l.rotation = Vector3(-1.0, 0, -0.35)

	_gun = MeshInstance3D.new()
	_model.add_child(_gun)
	_gun.position = Vector3(0.25, 1.15, -0.45)
	_muzzle = Node3D.new()
	_gun.add_child(_muzzle)

	_flashlight = SpotLight3D.new()
	_flashlight.light_color = Color(0.85, 0.92, 1.0)
	_flashlight.light_energy = 6.0
	_flashlight.spot_range = 26.0
	_flashlight.spot_angle = 24.0
	_flashlight.spot_attenuation = 0.8
	_flashlight.shadow_enabled = true
	_flashlight.light_volumetric_fog_energy = 1.2
	_model.add_child(_flashlight)
	_flashlight.position = Vector3(0.0, 1.5, -0.35)
	_flashlight.rotation.x = deg_to_rad(-12)

	var aura := OmniLight3D.new()
	aura.light_color = Color(0.6, 0.75, 0.9)
	aura.light_energy = 0.5
	aura.omni_range = 5.0
	aura.light_volumetric_fog_energy = 0.2
	add_child(aura)
	aura.position = Vector3(0, 2.2, 0)

	_muzzle_light = OmniLight3D.new()
	_muzzle_light.light_color = Color(1.0, 0.75, 0.4)
	_muzzle_light.light_energy = 0.0
	_muzzle_light.omni_range = 7.0
	_muzzle_light.light_volumetric_fog_energy = 2.0
	_muzzle.add_child(_muzzle_light)


func _rpart(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	parent.add_child(mi)
	mi.position = pos
	return mi


func _rlimb(at: Vector3, parts: Array) -> Node3D:
	var pivot := Node3D.new()
	_model.add_child(pivot)
	pivot.position = at
	for pt in parts:
		_rpart(pivot, pt[0], pt[1], Vector3(0, pt[2], 0))
	return pivot


func _rcap(r: float, h: float) -> Mesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = maxf(h, r * 2.0)
	return m


func _rsph(r: float, h: float) -> Mesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = h
	return m


func _rbox(sz: Vector3) -> Mesh:
	var m := BoxMesh.new()
	m.size = sz
	return m


func current_item() -> Dictionary:
	return slots[selected]


func current_weapon() -> Dictionary:
	var it: Dictionary = slots[selected]
	if not it.is_empty() and it["kind"] == "weapon":
		return it
	return {}


func _refresh_gun() -> void:
	var it := current_item()
	if it.is_empty():
		_gun.visible = false
		return
	_gun.visible = true
	var bm := BoxMesh.new()
	if it["kind"] == "weapon":
		var w: Dictionary = Items.WEAPONS[it["id"]]
		var size: Vector3 = w["size"]
		bm.size = size
		_gun.material_override = Mats.flat("held_r%d" % it["rarity"], Items.RARITY_COLORS[it["rarity"]].darkened(0.55), 0.35, 0.7, Items.RARITY_COLORS[it["rarity"]], 0.4)
		_muzzle.position = Vector3(0, 0, -size.z * 0.5 - 0.05)
	else:
		bm.size = Vector3(0.25, 0.18, 0.2)
		_gun.material_override = Mats.flat("cons_%s" % it["id"], Items.item_color(it), 0.4, 0.0, Items.item_color(it), 1.0)
		_muzzle.position = Vector3(0, 0, -0.15)
	_gun.mesh = bm


# ------------------------------------------------------------------ entrada
func _unhandled_input(event: InputEvent) -> void:
	if dead:
		return
	if event is InputEventMouseButton and event.is_pressed():
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			select_slot(wrapi(selected - 1, 0, SLOTS))
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			select_slot(wrapi(selected + 1, 0, SLOTS))
	for i in SLOTS:
		if event.is_action_pressed("slot_%d" % (i + 1)):
			select_slot(i)
	if event.is_action_pressed("reload"):
		start_reload()
	if event.is_action_pressed("interact"):
		if not nearest_buy.is_empty() and (nearest_pickup == null or not is_instance_valid(nearest_pickup) 				or nearest_pickup.global_position.distance_to(global_position) > (nearest_buy["pos"] as Vector3).distance_to(global_position)):
			if main != null:
				main.try_buy(nearest_buy)
		else:
			try_pickup()
	if event.is_action_pressed("drop"):
		drop_selected()


func select_slot(i: int) -> void:
	if i == selected:
		return
	selected = i
	_cancel_actions()
	_fire_cd = maxf(_fire_cd, 0.2)
	Sfx.play("swap", null, -6.0)
	_refresh_gun()


func _cancel_actions() -> void:
	reloading = false
	using = false
	searching = false


## Registrar una caja: barra de 1,5 s; se cancela si se aleja.
func start_search(b: Dictionary) -> void:
	_cancel_actions()
	searching = true
	search_t = 0.0
	search_total = float(b.get("time", 1.5))
	_search_b = b


func _update_search(delta: float) -> void:
	if not searching:
		return
	if (_search_b["pos"] as Vector3).distance_to(global_position) > 2.8:
		searching = false
		return
	search_t += delta
	if search_t >= search_total:
		searching = false
		if main != null:
			main.finish_search(_search_b)


# ------------------------------------------------------------------ ciclo
func _physics_process(delta: float) -> void:
	if dead:
		return
	_fire_cd -= delta
	_update_aim()

	var input := _move_input()
	if input.length() > 1.0:
		input = input.normalized()
	var spd := SPRINT if Input.is_action_pressed("sprint") and not using else SPEED
	spd *= 1.0 + 0.06 * armor_level("velocidad")
	if using:
		spd *= 0.45
	if main != null and main.world != null:
		spd *= main.world.slow_factor(global_position)
		spd *= main.mud_factor(global_position)
	var target_v := Vector3(input.x, 0, input.y) * spd
	velocity.x = move_toward(velocity.x, target_v.x, delta * 60.0)
	velocity.z = move_toward(velocity.z, target_v.z, delta * 60.0)
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	# Pasos
	var hv := Vector2(velocity.x, velocity.z).length()
	if hv > 1.0:
		_step_t -= delta * hv / SPEED
		if _step_t <= 0.0:
			_step_t = 0.38
			Sfx.play("step", global_position, -10.0, 0.2)
		_model.position.y = absf(sin(Time.get_ticks_msec() * 0.012)) * 0.05
		_walk_t += delta * hv * 1.6
	else:
		_model.position.y = 0.0
		_walk_t = lerpf(_walk_t, roundf(_walk_t / PI) * PI, delta * 10.0)
	var sw := sin(_walk_t) * 0.6
	_r_leg_l.rotation.x = sw
	_r_leg_r.rotation.x = -sw
	_r_arm_l.rotation.x = (-0.4 if reloading else -1.0) + sw * 0.1

	# Orientación hacia el ratón
	var look := aim_point - global_position
	look.y = 0
	if look.length() > 0.2:
		_model.rotation.y = lerp_angle(_model.rotation.y, atan2(-look.x, -look.z), delta * 18.0)

	_update_reload(delta)
	_update_regen(delta)
	_update_use(delta)
	_update_search(delta)
	_update_fire()
	_update_nearest_pickup()
	_update_laser()
	_muzzle_light.light_energy = maxf(_muzzle_light.light_energy - delta * 60.0, 0.0)


func _update_aim() -> void:
	if camera == null:
		return
	if touch_mode:
		_update_touch_aim()
		return
	var mp := get_viewport().get_mouse_position()
	var from := camera.project_ray_origin(mp)
	var dir := camera.project_ray_normal(mp)
	var plane := Plane(Vector3.UP, 1.15)
	var hit: Variant = plane.intersects_ray(from, dir)
	if hit != null:
		aim_point = hit


## Táctil (v0.4a5): ayuda de puntería. Con la palanca derecha, fija la criatura más cercana
## dentro de un cono de 40°; sin palanca, fija la más cercana a menos de 11 m y dispara sola
## (opción «Disparo automático»). Solo criaturas a la vista (sin muro en medio).
func _update_touch_aim() -> void:
	var stick := touch_aim
	var held := stick.length() >= 0.15
	_assist_t -= get_physics_process_delta_time()
	if _assist_t <= 0.0 or (auto_target != null and not _target_ok(auto_target)):
		_assist_t = 0.1
		auto_target = _pick_target(stick.normalized() if held else Vector2.ZERO)
	auto_fire = false
	if auto_target != null and _target_ok(auto_target):
		var tp: Vector3 = auto_target.global_position
		aim_point = Vector3(tp.x, 1.15, tp.z)
		# v0.4a7: el disparo automático solo actúa mientras se mueve la palanca izquierda.
		auto_fire = not held and bool(Settings.value("auto_disparo")) and _move_input().length() > 0.1
	elif held:
		var d := stick.normalized()
		aim_point = Vector3(global_position.x + d.x * 8.0, 1.15, global_position.z + d.y * 8.0)
	else:
		auto_target = null
		var mv := Vector2(velocity.x, velocity.z)
		if mv.length() > 0.5:
			mv = mv.normalized()
			aim_point = Vector3(global_position.x + mv.x * 8.0, 1.15, global_position.z + mv.y * 8.0)


func _target_ok(e) -> bool:
	return is_instance_valid(e) and e.get("dead") == false and e.global_position.distance_to(global_position) < 20.0


func _pick_target(dir: Vector2) -> Variant:
	if main == null or main.world == null:
		return null
	var best = null
	var best_score := INF
	var max_d := 18.0 if dir != Vector2.ZERO else 11.0
	for e in main.world.enemy_list():
		if not is_instance_valid(e) or e.get("dead") != false:
			continue
		var to: Vector3 = e.global_position - global_position
		to.y = 0.0
		var dist := to.length()
		if dist > max_d or dist < 0.1:
			continue
		var score := dist
		if dir != Vector2.ZERO:
			var ang := absf(Vector2(to.x, to.z).angle_to(dir))
			if ang > deg_to_rad(40.0):
				continue
			score = dist * (1.0 + ang * 2.5)
		if score < best_score and _in_sight(e):
			best_score = score
			best = e
	return best


func _in_sight(e) -> bool:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1.1, 0), e.global_position + Vector3(0, 1.0, 0), 1, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## Dirección de la palanca izquierda / WASD (x, z).
func _move_input() -> Vector2:
	return Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward"))


func _update_fire() -> void:
	var pressed: bool = Input.is_action_pressed("fire") or (auto_fire and current_item().get("kind", "") != "consumable")
	var just: bool = pressed and not _trigger_held
	_trigger_held = pressed
	if not pressed:
		return
	var it := current_item()
	if it.is_empty():
		return
	if it["kind"] == "consumable":
		if just:
			start_use()
		return
	var w: Dictionary = Items.wstats(it)
	# En táctil, mantener el dedo repite el disparo también con armas semiautomáticas.
	if not w["auto"] and not just and not touch_mode:
		return
	if _fire_cd > 0.0 or reloading:
		return
	if it["mag"] <= 0:
		if just:
			Sfx.play("empty", null, -4.0)
			start_reload()
		return
	_shoot(it, w)


func _shoot(it: Dictionary, w: Dictionary) -> void:
	_fire_cd = w["rate"]
	it["mag"] -= 1
	Sfx.play(w["sound"], _muzzle.global_position, 0.0, 0.06)
	_muzzle_light.light_energy = 5.0
	_cam_shake = minf(_cam_shake + w["kick"], 0.5)
	var origin := _muzzle.global_position
	var aim_dir := aim_point - origin
	aim_dir.y = 0
	aim_dir = aim_dir.normalized() if aim_dir.length() > 0.01 else -_model.global_transform.basis.z
	var space := get_world_3d().direct_space_state
	var dmg: float = w["damage"] * Items.RARITY_DAMAGE[it["rarity"]]
	var crit := randf() < Items.crit_chance(it["rarity"])
	if crit:
		dmg *= Items.CRIT_MULT
	var crit_hit := false
	var moving_pen := 1.6 if Vector2(velocity.x, velocity.z).length() > 1.0 else 1.0
	var excl: Array[RID] = [get_rid()]
	var hit_enemies: Array = []
	var pierce: int = int(w.get("pierce", 0))
	var blast: float = float(w.get("explode", 0.0))
	var special: String = w.get("special", "")
	for p in int(w["pellets"]):
		var spread := deg_to_rad(randf_range(-w["spread"], w["spread"]) * moving_pen)
		var d := aim_dir.rotated(Vector3.UP, spread)
		var to := origin + d * float(w["range"])
		var from := origin
		var ex: Array[RID] = excl.duplicate()
		var end := to
		# Francotirador: el rayo sigue tras cada criatura (hasta `pierce` más).
		for k in pierce + 1:
			var q := PhysicsRayQueryParameters3D.create(from, to, 1 | 4, ex)
			var res := space.intersect_ray(q)
			end = to
			if res.is_empty():
				break
			end = res["position"]
			var col = res["collider"]
			if col != null and col.has_method("take_damage"):
				if blast > 0.0:
					break   # la granada estalla al tocar
				if col.get("last_crit") != null:
					col.set("last_crit", crit)
					crit_hit = crit_hit or crit
				var hd := dmg * (1.15 if special == "perforante" and col.get("is_boss") == true else 1.0)
				if col.has_method("limb_hit"):
					col.limb_hit(end, hd)
				col.take_damage(hd, global_position)
				if special != "" and col.has_method("apply_status"):
					col.apply_status(special, hd)
				if not hit_enemies.has(col):
					hit_enemies.append(col)
				Sfx.play("hit", end, -6.0, 0.2)
				Mats.burst(get_parent(), end, Color(0.5, 1.0, 0.5), 8, 4.0, 0.15)
				if main != null:
					main.damage_number(end, dmg, crit)
				ex.append((col as CollisionObject3D).get_rid())
				from = end
			else:
				if blast <= 0.0:
					Mats.burst(get_parent(), end, Color(1.0, 0.7, 0.3), 6, 3.0, 0.1)
				break
		if blast > 0.0:
			_explode_at(end - d * 0.3, dmg, blast, crit, hit_enemies, special)
		_tracer(origin, end, w.get("tracer", Color(1.0, 0.7, 0.3)))
	if crit_hit:
		Sfx.play("crit", null, -3.0, 0.05)
	# Brasas: +10 por disparo que impacta sin matar (una vez por criatura); la baja paga aparte.
	if main != null:
		for e in hit_enemies:
			if is_instance_valid(e) and e.is_in_group("enemies") and e.get("dead") == false:
				main.add_money(10)
	if it["mag"] <= 0 and (ammo[w["ammo"]] > 0 or w.get("infinite", false)):
		start_reload()


## Lanzagranadas: daña a todas las criaturas dentro del radio (no al jugador).
func _explode_at(pos: Vector3, dmg: float, radius: float, crit: bool, hit_enemies: Array, special: String = "") -> void:
	Sfx.play("shotgun", pos, 4.0, 0.1)
	Mats.burst(get_parent(), pos + Vector3(0, 0.5, 0), Color(1.0, 0.55, 0.15), 40, 8.0, 0.3)
	Mats.burst(get_parent(), pos + Vector3(0, 0.5, 0), Color(0.15, 0.12, 0.1), 20, 3.0, 0.5, false)
	_cam_shake = minf(_cam_shake + 0.2, 0.6)
	if main == null or main.world == null:
		return
	for e in main.world.enemy_list():
		if not is_instance_valid(e) or e.get("dead") != false:
			continue
		var dd: float = Vector2(e.global_position.x - pos.x, e.global_position.z - pos.z).length()
		if dd > radius:
			continue
		var f := 1.0 if dd < radius * 0.5 else 0.6
		if e.get("last_crit") != null:
			e.set("last_crit", crit)
		if e.has_method("limb_hit"):
			e.limb_hit(pos, dmg * f)
		e.take_damage(dmg * f, pos)
		if special != "" and e.has_method("apply_status"):
			e.apply_status(special, dmg * f)
		main.damage_number(e.global_position + Vector3(0, 1.2, 0), dmg * f, crit)
		if not hit_enemies.has(e):
			hit_enemies.append(e)


## v0.4c1 · Mira láser (mejora de la mesa de armero): línea fina verde del arma hasta el primer obstáculo.
var _laser: MeshInstance3D


func _update_laser() -> void:
	var it := current_weapon()
	var on := not it.is_empty() and Items.mod_level(it, "laser") > 0 and not dead
	if _laser == null:
		if not on:
			return
		_laser = MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.025, 0.025, 1.0)
		_laser.mesh = bm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(0.3, 1.0, 0.45, 0.55)
		_laser.material_override = m
		_laser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_laser.top_level = true
		add_child(_laser)
	_laser.visible = on
	if not on:
		return
	var a := _muzzle.global_position
	var d := aim_point - a
	d.y = 0.0
	if d.length() < 0.05:
		_laser.visible = false
		return
	d = d.normalized()
	var b := a + d * 22.0
	var q := PhysicsRayQueryParameters3D.create(a, b, 1 | 4, [get_rid()])
	var res := get_world_3d().direct_space_state.intersect_ray(q)
	if not res.is_empty():
		b = res["position"]
	var ln := maxf(a.distance_to(b), 0.05)
	_laser.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP) * Basis.from_scale(Vector3(1, 1, ln)), a + d * ln * 0.5)


func _tracer(a: Vector3, b: Vector3, col: Color = Color(1.0, 0.7, 0.3)) -> void:
	var seg := a.distance_to(b)
	if seg < 0.1:
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.03, 0.03, seg)
	mi.mesh = bm
	mi.material_override = Mats.flat("tracer_%s" % col.to_html(false), col.lightened(0.2), 0.5, 0.0, col, 6.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_parent().add_child(mi)
	mi.global_position = (a + b) * 0.5
	mi.look_at(b, Vector3.UP)
	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3(0.1, 0.1, 1.0), 0.06)
	tw.tween_callback(mi.queue_free)


func start_reload() -> void:
	var it := current_weapon()
	if it.is_empty() or reloading:
		return
	var w: Dictionary = Items.wstats(it)
	if it["mag"] >= w["mag"]:
		return
	if ammo[w["ammo"]] <= 0 and not w.get("infinite", false):
		message.emit("Sin munición %s" % Items.AMMO_NAMES[w["ammo"]].to_lower())
		return
	using = false
	reloading = true
	reload_total = w["reload"]
	reload_t = 0.0
	Sfx.play("reload", global_position, -2.0, 0.03)


func _update_reload(delta: float) -> void:
	if not reloading:
		return
	reload_t += delta
	if reload_t >= reload_total:
		reloading = false
		var it := current_weapon()
		if it.is_empty():
			return
		var w: Dictionary = Items.wstats(it)
		var need: int = w["mag"] - it["mag"]
		if w.get("infinite", false):
			it["mag"] += need
			return
		var take: int = mini(need, ammo[w["ammo"]])
		it["mag"] += take
		ammo[w["ammo"]] -= take


func start_use() -> void:
	var it := current_item()
	if it.is_empty() or it["kind"] != "consumable" or using:
		return
	var c: Dictionary = Items.CONSUMABLES[it["id"]]
	if c["heal"] > 0 and health >= c["cap"]:
		message.emit("La salud ya está al máximo para %s" % c["name"].to_lower())
		return
	if c["shield"] > 0 and shield >= c["cap"]:
		message.emit("El escudo ya está al máximo para %s" % c["name"].to_lower())
		return
	reloading = false
	using = true
	use_t = 0.0
	use_total = c["time"]


func _update_use(delta: float) -> void:
	if not using:
		return
	use_t += delta
	if use_t < use_total:
		return
	using = false
	var it := current_item()
	if it.is_empty() or it["kind"] != "consumable":
		return
	var c: Dictionary = Items.CONSUMABLES[it["id"]]
	if c["heal"] > 0:
		health = minf(maxf(health, minf(health + c["heal"], c["cap"])), max_health)
		Sfx.play("heal", null, -2.0, 0.0)
		Mats.burst(get_parent(), global_position + Vector3(0, 1, 0), Color(0.4, 1.0, 0.4), 16, 3.0, 0.2)
	if c["shield"] > 0:
		shield = minf(maxf(shield, minf(shield + c["shield"], c["cap"])), max_shield)
		Sfx.play("shield", null, -2.0, 0.0)
		Mats.burst(get_parent(), global_position + Vector3(0, 1, 0), Color(0.3, 0.6, 1.0), 16, 3.0, 0.2)
	it["count"] -= 1
	if it["count"] <= 0:
		slots[selected] = {}
		_refresh_gun()


# ------------------------------------------------------------------ objetos
func _update_nearest_pickup() -> void:
	nearest_pickup = null
	var best := 2.2
	for pk in get_tree().get_nodes_in_group("pickups"):
		var d: float = pk.global_position.distance_to(global_position)
		if pk.item["kind"] == "ammo":
			if d < 1.8:
				_collect_ammo(pk)
			continue
		if d < best:
			best = d
			nearest_pickup = pk
	nearest_buy = {}
	if main != null and main.world != null:
		var bbest := 2.6
		for b in main.world.buyables:
			if not b.get("active", true):
				continue
			var db: float = (b["pos"] as Vector3).distance_to(global_position)
			if db < bbest:
				bbest = db
				nearest_buy = b


func has_weapon(id: String) -> int:
	for i in SLOTS:
		var s: Dictionary = slots[i]
		if not s.is_empty() and s["kind"] == "weapon" and s["id"] == id:
			return i
	return -1


## Arma comprada en la pared: ranura libre o, si no hay, reemplaza la ranura activa.
func give_weapon(id: String) -> void:
	var it := Items.weapon_item(id, 0)
	var w: Dictionary = Items.WEAPONS[id]
	ammo[w["ammo"]] = mini(ammo[w["ammo"]] + int(w["mag"]) * 3, Items.AMMO_MAX)
	var free_i := -1
	for i in SLOTS:
		if slots[i].is_empty():
			free_i = i
			break
	if free_i < 0:
		free_i = selected
		_spawn_drop(slots[selected])
	slots[free_i] = it
	_cancel_actions()
	selected = free_i
	_refresh_gun()


## Cajón de munición: llena cargadores y suma 6 cargadores de reserva a cada arma que lleva.
## Devuelve false si no había nada que llenar.
func refill_all() -> bool:
	var did := false
	for s in slots:
		if s.is_empty() or s["kind"] != "weapon":
			continue
		var w: Dictionary = Items.wstats(s)
		if w.get("infinite", false):
			continue
		if s["mag"] < w["mag"] or ammo[w["ammo"]] < Items.AMMO_MAX:
			did = true
		s["mag"] = w["mag"]
		ammo[w["ammo"]] = mini(ammo[w["ammo"]] + int(w["mag"]) * 6, Items.AMMO_MAX)
	return did


## Munición de pared: llena el cargador y suma 4 cargadores a la reserva.
func refill_weapon(slot_i: int) -> void:
	var it: Dictionary = slots[slot_i]
	var w: Dictionary = Items.wstats(it)
	it["mag"] = w["mag"]
	ammo[w["ammo"]] = mini(ammo[w["ammo"]] + int(w["mag"]) * 4, Items.AMMO_MAX)


func _collect_ammo(pk) -> void:
	var id: String = pk.item["id"]
	ammo[id] = mini(ammo[id] + int(pk.item["count"]), Items.AMMO_MAX)
	Sfx.play("ammo", null, -4.0, 0.05)
	message.emit("+%d munición %s" % [pk.item["count"], Items.AMMO_NAMES[id].to_lower()])
	pk.remove_from_group("pickups")
	pk.queue_free()


func try_pickup() -> void:
	if nearest_pickup == null or not is_instance_valid(nearest_pickup):
		return
	var it: Dictionary = nearest_pickup.item.duplicate(true)
	if it["kind"] == "consumable":
		var c: Dictionary = Items.CONSUMABLES[it["id"]]
		for s in slots:
			if not s.is_empty() and s["kind"] == "consumable" and s["id"] == it["id"] and s["count"] < c["stack"]:
				var add: int = mini(c["stack"] - s["count"], it["count"])
				s["count"] += add
				it["count"] -= add
				if it["count"] <= 0:
					break
		if it["count"] <= 0:
			_consume_pickup(it)
			return
	var free_i := -1
	for i in SLOTS:
		if slots[i].is_empty():
			free_i = i
			break
	if free_i >= 0:
		slots[free_i] = it
		if free_i == selected:
			_refresh_gun()
	else:
		# Inventario lleno: intercambia con la ranura activa
		var old: Dictionary = slots[selected]
		slots[selected] = it
		_spawn_drop(old)
		_cancel_actions()
		_refresh_gun()
	_consume_pickup(it)


func _consume_pickup(it: Dictionary) -> void:
	Sfx.play("pickup", null, -3.0, 0.0)
	message.emit("Recogido: %s" % Items.item_name(it))
	nearest_pickup.remove_from_group("pickups")
	nearest_pickup.queue_free()
	nearest_pickup = null


func drop_selected() -> void:
	var it := current_item()
	if it.is_empty():
		return
	slots[selected] = {}
	_cancel_actions()
	_spawn_drop(it)
	_refresh_gun()


func _spawn_drop(it: Dictionary) -> void:
	if it.is_empty():
		return
	var pk = Area3D.new()
	pk.set_script(PickupScript)
	get_parent().add_child(pk)
	var fwd := -_model.global_transform.basis.z
	pk.global_position = global_position + fwd * 1.5
	pk.setup(it)
	if main != null:
		pk.born = maxi(main.wave, 1)


# ------------------------------------------------------------------ armadura (v0.4d)
func armor_level(key: String) -> int:
	return int(armor.get(key, 0))


## Sube una mejora de armadura y aplica su efecto (vida y escudo máximos al momento).
func add_armor(key: String) -> void:
	armor[key] = armor_level(key) + 1
	match key:
		"vida":
			max_health += 25.0
			health += 25.0
		"escudo":
			max_shield += 25.0


func _update_regen(delta: float) -> void:
	_since_hurt += delta
	if armor_level("regeneracion") > 0 and _since_hurt > 4.0 and health < max_health:
		health = minf(health + 3.0 * delta, max_health)


# ------------------------------------------------------------------ daño
func take_damage(amount: float, from: Vector3) -> void:
	if dead:
		return
	_since_hurt = 0.0
	if main != null and main.test_mode:
		hurt.emit(0.0)   # modo de prueba: inmortal
		return
	if main != null:
		amount *= main.diff_value("dmg")
	amount *= pow(0.92, armor_level("resistencia"))
	var rest := amount
	if shield > 0.0:
		var absorbed := minf(shield, rest)
		shield -= absorbed
		rest -= absorbed
	health -= rest
	_cam_shake = minf(_cam_shake + 0.35, 0.6)
	Sfx.play("hurt", null, -2.0, 0.1)
	var push := global_position - from
	push.y = 0
	if push.length() > 0.01:
		velocity += push.normalized() * 6.0
	hurt.emit(amount)
	if health <= 0.0:
		health = 0.0
		dead = true
		_cancel_actions()
		var tw := create_tween()
		tw.tween_property(_model, "rotation:x", PI * 0.5, 0.5)
		player_died.emit()


func take_shake() -> float:
	var s := _cam_shake
	_cam_shake = maxf(_cam_shake - 0.06, 0.0) * 0.9
	return s
