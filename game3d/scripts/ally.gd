extends CharacterBody3D
## v0.4c3 · Aliado. Sigue al jugador, dispara solo a la criatura visible más cercana y cada
## cierto tiempo usa su habilidad de papel (médico, intendente, guardián o artillero).
## Tiene vida, escudo y 2 ranuras de objetos: se cura solo con vendas o pociones que lleve
## (el jugador se las da con E). Con 0 de vida queda derribado 30 s: el jugador lo levanta con E (3 s).

const Mats := preload("res://scripts/materials.gd")
const Items := preload("res://scripts/items.gd")

const ROLES := {
	"medico": {"name": "Médico", "color": Color(0.3, 1.0, 0.5), "weapon": "smg", "cd": 22.0,
		"desc": "lo cura +40 si su salud baja del 60 %"},
	"intendente": {"name": "Intendente", "color": Color(1.0, 0.85, 0.3), "weapon": "rifle", "cd": 25.0,
		"desc": "rellena el cargador y suma munición a su arma"},
	"guardian": {"name": "Guardián", "color": Color(0.35, 0.6, 1.0), "weapon": "shotgun", "cd": 25.0,
		"desc": "le da +50 de escudo"},
	"artillero": {"name": "Artillero", "color": Color(1.0, 0.45, 0.2), "weapon": "lmg", "cd": 12.0,
		"desc": "más daño y una ráfaga en área"},
}
const FOLLOW_NEAR := 4.0
const FOLLOW_FAR := 6.0
const SPEED := 8.0
const RANGE := 15.0
const DOWN_TIME := 30.0
const REVIVE_TIME := 3.0

var role := "medico"
var main                      # main.gd
var player                    # player.gd
var nav                       # world.gd
var max_hp := 150.0
var hp := 150.0
var max_shield := 50.0
var shield := 50.0
var inv: Array = [{"kind": "consumable", "id": "venda", "count": 3}, {}]
var dead := false             # derribado o muerto (las criaturas lo ignoran)
var downed := false
var down_t := 0.0
var gone := false
## Compra dinámica (world.buyables): levantar o dar objetos. Solo activa cuando sirve.
var buy: Dictionary = {}

var _fire_cd := 0.0
var _ability_t := 6.0
var _target = null
var _target_t := 0.0
var _use_t := -1.0            # usando un consumible
var _use_slot := -1
var _model: Node3D
var _gun: MeshInstance3D
var _muzzle: Node3D
var _label: Label3D
var _side := 1.0


func setup(r: String, m, p, w) -> void:
	role = r
	main = m
	player = p
	nav = w
	collision_layer = 16
	collision_mask = 1
	add_to_group("allies")
	_side = -1.0 if randf() < 0.5 else 1.0
	_ability_t = 6.0
	_build()
	buy = {"type": "ally", "ally": self, "pos": global_position, "price": 0, "active": false, "time": REVIVE_TIME}
	if nav != null:
		nav.buyables.append(buy)


func role_name() -> String:
	return ROLES[role]["name"]


func _build() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	add_child(cs)
	var col: Color = ROLES[role]["color"]
	_model = Node3D.new()
	add_child(_model)
	var plate := Mats.flat("ally_plate", Color(0.78, 0.8, 0.82), 0.35, 0.4)
	var joint := Mats.flat("ally_joint", Color(0.06, 0.06, 0.07), 0.5, 0.3)
	var glow := Mats.flat("ally_glow_" + role, col.darkened(0.5), 0.3, 0.0, col, 3.0)
	var body := MeshInstance3D.new()
	var bm := CapsuleMesh.new()
	bm.radius = 0.33
	bm.height = 1.35
	body.mesh = bm
	body.material_override = plate
	_model.add_child(body)
	body.position = Vector3(0, 0.85, 0)
	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.22
	hm.height = 0.44
	head.mesh = hm
	head.material_override = joint
	_model.add_child(head)
	head.position = Vector3(0, 1.66, 0)
	var visor := MeshInstance3D.new()
	var vm := BoxMesh.new()
	vm.size = Vector3(0.3, 0.07, 0.1)
	visor.mesh = vm
	visor.material_override = glow
	head.add_child(visor)
	visor.position = Vector3(0, 0.02, -0.19)
	var chest := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(0.36, 0.08, 0.05)
	chest.mesh = cm
	chest.material_override = glow
	_model.add_child(chest)
	chest.position = Vector3(0, 1.15, -0.32)
	_gun = MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = (Items.WEAPONS[ROLES[role]["weapon"]]["size"] as Vector3)
	_gun.mesh = gm
	_gun.material_override = joint
	_model.add_child(_gun)
	_gun.position = Vector3(0.25, 1.1, -0.45)
	_muzzle = Node3D.new()
	_gun.add_child(_muzzle)
	_muzzle.position = Vector3(0, 0, -gm.size.z * 0.5 - 0.05)
	_label = Label3D.new()
	_label.text = role_name()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 30
	_label.outline_size = 8
	_label.pixel_size = 0.01
	_label.modulate = col
	_label.no_depth_test = true
	add_child(_label)
	_label.position = Vector3(0, 2.35, 0)


# ------------------------------------------------------------------ ciclo
func _physics_process(delta: float) -> void:
	if gone:
		return
	buy["pos"] = global_position
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
	if downed:
		down_t -= delta
		buy["active"] = true
		_label.text = "%s · DERRIBADO %d s" % [role_name(), ceili(down_t)]
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		if down_t <= 0.0:
			_die_for_good()
		return
	# Activo para «dar objeto» solo si el jugador lleva un consumible en la mano.
	var held: Dictionary = player.current_item() if player != null else {}
	buy["active"] = not held.is_empty() and held["kind"] == "consumable"
	_label.text = role_name()
	_update_use(delta)
	_update_target(delta)
	_move(delta)
	_fire(delta)
	_ability(delta)


func _move(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	var to: Vector3 = player.global_position - global_position
	to.y = 0.0
	var dist := to.length()
	if dist > 30.0:
		# Se quedó muy atrás: reaparece junto al jugador.
		global_position = player.global_position + Vector3(_side * 1.5, 0.2, 1.5)
		return
	var dir := Vector3.ZERO
	if dist > FOLLOW_FAR or (dist > FOLLOW_NEAR and velocity.length() > 0.5):
		dir = to / dist
		if nav != null and dist > 3.0:
			var fd: Vector3 = nav.flow_dir(global_position)
			if fd != Vector3.ZERO:
				dir = fd
	# Separación de otros aliados y del jugador
	var sep := Vector3.ZERO
	for a in get_tree().get_nodes_in_group("allies"):
		if a == self:
			continue
		var off: Vector3 = global_position - (a as Node3D).global_position
		off.y = 0.0
		if off.length() < 1.6 and off.length() > 0.01:
			sep += off.normalized() * (1.6 - off.length())
	if dist < 1.5 and dist > 0.01:
		sep -= to / dist * (1.5 - dist)
	var mv := dir + sep
	mv.y = 0.0
	if mv.length() > 1.0:
		mv = mv.normalized()
	var spd: float = SPEED * (nav.slow_factor(global_position) if nav != null else 1.0)
	velocity.x = move_toward(velocity.x, mv.x * spd, delta * 40.0)
	velocity.z = move_toward(velocity.z, mv.z * spd, delta * 40.0)
	move_and_slide()
	var look := Vector3.ZERO
	if _target != null and is_instance_valid(_target):
		look = (_target as Node3D).global_position - global_position
	elif Vector2(velocity.x, velocity.z).length() > 0.5:
		look = Vector3(velocity.x, 0, velocity.z)
	look.y = 0.0
	if look.length() > 0.1:
		_model.rotation.y = lerp_angle(_model.rotation.y, atan2(-look.x, -look.z), delta * 12.0)


func _update_target(delta: float) -> void:
	_target_t -= delta
	if _target != null and (not is_instance_valid(_target) or _target.get("dead") != false):
		_target = null
	if _target_t > 0.0:
		return
	_target_t = 0.25
	_target = null
	if nav == null:
		return
	var best_d := RANGE
	for e in nav.enemy_list():
		if not is_instance_valid(e) or e.get("dead") != false:
			continue
		var d: float = (e as Node3D).global_position.distance_to(global_position)
		if d < best_d and _sees(e):
			best_d = d
			_target = e


func _sees(e) -> bool:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1.1, 0), (e as Node3D).global_position + Vector3(0, 1.0, 0), 1, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## Arma del papel: 70 % del daño del arma (el artillero 100 %), un poco más lenta que la del jugador.
func _fire(delta: float) -> void:
	_fire_cd -= delta
	if _target == null or _fire_cd > 0.0 or _use_t >= 0.0:
		return
	var w: Dictionary = Items.WEAPONS[ROLES[role]["weapon"]]
	_fire_cd = float(w["rate"]) * 1.3
	var origin := _muzzle.global_position
	var aim: Vector3 = (_target as Node3D).global_position + Vector3(0, 1.0, 0) - origin
	aim.y = 0.0
	aim = aim.normalized()
	var dmg: float = float(w["damage"]) * (1.0 if role == "artillero" else 0.7)
	var space := get_world_3d().direct_space_state
	Sfx.play(w["sound"], origin, -8.0, 0.08)
	for i in int(w["pellets"]):
		var d := aim.rotated(Vector3.UP, deg_to_rad(randf_range(-w["spread"], w["spread"])))
		var to := origin + d * float(w["range"])
		var q := PhysicsRayQueryParameters3D.create(origin, to, 1 | 4, [get_rid()])
		var res := space.intersect_ray(q)
		var end := to
		if not res.is_empty():
			end = res["position"]
			var col = res["collider"]
			if col != null and col.is_in_group("enemies") and col.has_method("take_damage"):
				if col.has_method("limb_hit"):
					col.limb_hit(end, dmg)
				col.take_damage(dmg, global_position)
		_tracer(origin, end)


func _tracer(a: Vector3, b: Vector3) -> void:
	var seg := a.distance_to(b)
	if seg < 0.1:
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.025, 0.025, seg)
	mi.mesh = bm
	mi.material_override = Mats.flat("tracer_ally", Color(0.7, 0.9, 1.0), 0.5, 0.0, Color(0.6, 0.85, 1.0), 5.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_parent().add_child(mi)
	mi.global_position = (a + b) * 0.5
	mi.look_at(b, Vector3.UP)
	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3(0.1, 0.1, 1.0), 0.06)
	tw.tween_callback(mi.queue_free)


## Habilidad de papel. Si no hace falta todavía, lo vuelve a intentar en 1 s.
func _ability(delta: float) -> void:
	_ability_t -= delta
	if _ability_t > 0.0 or player == null or player.dead:
		return
	var done := false
	match role:
		"medico":
			if player.health < player.max_health * 0.6:
				player.health = minf(player.health + 40.0, player.max_health)
				Sfx.play("heal", null, -4.0, 0.0)
				_fx_to_player(Color(0.4, 1.0, 0.5))
				main.hud.toast("El médico lo curó +40")
				done = true
		"intendente":
			var it: Dictionary = player.current_weapon()
			if not it.is_empty():
				var w: Dictionary = Items.wstats(it)
				if not w.get("infinite", false) and (it["mag"] < w["mag"] or player.ammo[w["ammo"]] < Items.AMMO_MAX):
					it["mag"] = w["mag"]
					player.ammo[w["ammo"]] = mini(player.ammo[w["ammo"]] + int(w["mag"]) * 2, Items.AMMO_MAX)
					Sfx.play("ammo", null, -3.0, 0.0)
					_fx_to_player(Color(1.0, 0.85, 0.3))
					main.hud.toast("El intendente le dio munición")
					done = true
		"guardian":
			if player.shield < player.max_shield:
				player.shield = minf(player.shield + 50.0, player.max_shield)
				Sfx.play("shield", null, -4.0, 0.0)
				_fx_to_player(Color(0.35, 0.6, 1.0))
				main.hud.toast("El guardián le dio +50 de escudo")
				done = true
		"artillero":
			if _target != null and is_instance_valid(_target):
				_barrage((_target as Node3D).global_position)
				done = true
	_ability_t = float(ROLES[role]["cd"]) if done else 1.0


func _fx_to_player(c: Color) -> void:
	Mats.burst(get_parent(), player.global_position + Vector3(0, 1.0, 0), c, 18, 3.0, 0.2)


## Artillero: ráfaga en área (radio 3,5 m); el daño crece con la vida de las criaturas de la ronda.
func _barrage(p: Vector3) -> void:
	var dmg := 70.0 * sqrt(maxf(float(main.get("_hp_mult")), 1.0))
	Sfx.play("shotgun", p, 2.0, 0.1)
	Mats.burst(get_parent(), p + Vector3(0, 0.5, 0), Color(1.0, 0.55, 0.15), 36, 7.0, 0.3)
	for e in nav.enemy_list():
		if not is_instance_valid(e) or e.get("dead") != false:
			continue
		if (e as Node3D).global_position.distance_to(p) < 3.5:
			e.take_damage(dmg, p)


# ------------------------------------------------------------------ objetos
## Se cura solo: venda/botiquín si la salud baja de la mitad, poción si el escudo está vacío.
func _update_use(delta: float) -> void:
	if _use_t >= 0.0:
		_use_t -= delta
		if _use_t < 0.0:
			_finish_use()
		return
	for i in inv.size():
		var s: Dictionary = inv[i]
		if s.is_empty():
			continue
		var c: Dictionary = Items.CONSUMABLES[s["id"]]
		if (c["heal"] > 0 and hp < max_hp * 0.5) or (c["shield"] > 0 and shield < max_shield * 0.3):
			_use_slot = i
			_use_t = float(c["time"])
			return


func _finish_use() -> void:
	if _use_slot < 0 or _use_slot >= inv.size() or (inv[_use_slot] as Dictionary).is_empty():
		return
	var s: Dictionary = inv[_use_slot]
	var c: Dictionary = Items.CONSUMABLES[s["id"]]
	hp = minf(hp + float(c["heal"]) * 2.0, max_hp)          # su vida es 1,5 veces la del jugador
	shield = minf(shield + float(c["shield"]), max_shield)
	Mats.burst(get_parent(), global_position + Vector3(0, 1, 0), Color(0.4, 1.0, 0.5) if c["heal"] > 0 else Color(0.3, 0.6, 1.0), 12, 3.0, 0.2)
	s["count"] -= 1
	if s["count"] <= 0:
		inv[_use_slot] = {}
	_use_slot = -1


## El jugador le da el consumible que lleva en la mano. Devuelve cuántos aceptó.
func give(item: Dictionary) -> int:
	if item.is_empty() or item["kind"] != "consumable":
		return 0
	var stack: int = Items.CONSUMABLES[item["id"]]["stack"]
	for i in inv.size():
		var s: Dictionary = inv[i]
		if not s.is_empty() and s["id"] == item["id"] and s["count"] < stack:
			var n: int = mini(stack - s["count"], item["count"])
			s["count"] += n
			return n
	for i in inv.size():
		if (inv[i] as Dictionary).is_empty():
			inv[i] = {"kind": "consumable", "id": item["id"], "count": item["count"]}
			return int(item["count"])
	return 0


# ------------------------------------------------------------------ daño
func take_damage(amount: float, from: Vector3) -> void:
	if dead or gone:
		return
	if main != null:
		amount *= main.diff_value("dmg")
	var rest := amount
	if shield > 0.0:
		var ab := minf(shield, rest)
		shield -= ab
		rest -= ab
	hp -= rest
	Mats.burst(get_parent(), global_position + Vector3(0, 1.2, 0), Color(0.9, 0.9, 1.0), 4, 2.0, 0.1)
	var push := global_position - from
	push.y = 0.0
	if push.length() > 0.01:
		velocity += push.normalized() * 4.0
	if hp <= 0.0:
		hp = 0.0
		_fall()


func _fall() -> void:
	downed = true
	dead = true
	down_t = DOWN_TIME
	buy["active"] = true
	_use_t = -1.0
	_target = null
	var tw := create_tween()
	tw.tween_property(_model, "rotation:x", PI * 0.5, 0.4)
	Sfx.play("hurt", global_position, 0.0, 0.1)
	if main != null:
		main.hud.toast("%s derribado: acérquese y mantenga E para levantarlo (30 s)" % role_name())


## Levantado por el jugador: vuelve con la mitad de la vida.
func revive() -> void:
	if not downed or gone:
		return
	downed = false
	dead = false
	hp = max_hp * 0.5
	buy["active"] = false
	var tw := create_tween()
	tw.tween_property(_model, "rotation:x", 0.0, 0.3)
	Sfx.play("heal", global_position, -2.0, 0.0)
	if main != null:
		main.hud.toast("%s de nuevo en pie" % role_name())


func _die_for_good() -> void:
	gone = true
	dead = true
	remove_from_group("allies")
	if nav != null:
		nav.buyables.erase(buy)
	if main != null:
		main.allies.erase(self)
		main.hud.toast("%s cayó para siempre" % role_name())
	Mats.burst(get_parent(), global_position + Vector3(0, 0.8, 0), Color(0.8, 0.8, 0.9), 30, 5.0, 0.25)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3.ONE * 0.01, 0.5)
	tw.tween_callback(queue_free)
