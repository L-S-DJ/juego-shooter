extends Node3D
## Mapa 1 · Bosque tenebroso. Se construye por código al iniciar.
## v0.4a: 5 zonas separadas por empalizadas; las puertas se abren con Brasas.

const Mats := preload("res://scripts/materials.gd")
const Settings := preload("res://scripts/settings.gd")
const Items := preload("res://scripts/items.gd")

const HALF := 60.0           # media anchura del área jugable
const POND_POS := Vector3(40, 0, 4)
const POND_R := 9.0
const EDGE := 20.0           # el claro central va de -EDGE a +EDGE en X y Z
const DOOR_W := 5.0

## Zonas: 0 claro (centro), 1 oeste, 2 este, 3 norte (z<0), 4 sur (z>0).
## "dir" apunta del claro hacia la zona; la puerta está en dir * EDGE.
const ZONES := [
	{"name": "Claro inicial", "price": 0, "dir": Vector3.ZERO},
	{"name": "Sendero de troncos", "price": 750, "dir": Vector3(-1, 0, 0)},
	{"name": "Orilla del estanque", "price": 1000, "dir": Vector3(1, 0, 0)},
	{"name": "Cabaña del leñador", "price": 1250, "dir": Vector3(0, 0, -1)},
	{"name": "Cementerio de raíces", "price": 1500, "dir": Vector3(0, 0, 1)},
]

## Armas de pared: arma, precio, posición (pegada a la empalizada) y hacia dónde mira el cartel.
const WALL_BUYS := [
	{"weapon": "shotgun", "price": 500, "pos": Vector3(-9, 0, -19.4), "face": Vector3(0, 0, 1)},
	{"weapon": "smg", "price": 1000, "pos": Vector3(9, 0, 19.4), "face": Vector3(0, 0, -1)},
	{"weapon": "rifle", "price": 1200, "pos": Vector3(20.6, 0, -11), "face": Vector3(1, 0, 0)},
]

var rng := RandomNumberGenerator.new()
var fire_lights: Array[OmniLight3D] = []
var fire_base: Array[float] = []
var fog_volumes: Array[FogVolume] = []
var fog_origins: Array[Vector3] = []
var loot_points: Array[Vector3] = []
var spawn_points: Array[Vector3] = []
var spawn_zones: Array[int] = []
var zone_open: Array[bool] = [true, false, false, false, false]
## Compras en el mapa: {"type": "door"|"wall", "pos", "price", "zone" | "weapon", "node"}
var buyables: Array[Dictionary] = []
var _gates: Dictionary = {}  # zona -> StaticBody3D de la puerta
var _blocked: Array = []     # [Vector3 pos, float radio] para no solapar objetos
var _t := 0.0
var _flicker := FastNoiseLite.new()


func build() -> void:
	rng.seed = 20261213
	_flicker.frequency = 2.5
	_environment()
	_moon()
	_ground()
	_bounds()
	_spawns()
	_palisades()
	_wall_buys()
	_pond()
	_block(Vector3.ZERO, 7.0)
	_cabin(Vector3(0, 0, -44))
	_graves(Vector3(0, 0, 42))
	_burning_trees(14)
	_trees(120, 6.0, HALF - 3.0, true)
	_trees(80, HALF - 1.0, HALF + 10.0, false)
	_rocks(34)
	_logs(10)
	_logs_in_west(7)
	_fog_volumes()
	_points()


func _process(delta: float) -> void:
	_t += delta
	for i in fire_lights.size():
		var l := fire_lights[i]
		var n := _flicker.get_noise_2d(_t * 3.0, float(i) * 17.0)
		l.light_energy = fire_base[i] * (0.8 + n * 0.45)
	for i in fog_volumes.size():
		var o := fog_origins[i]
		fog_volumes[i].position = o + Vector3(sin(_t * 0.05 + i) * 6.0, 0, cos(_t * 0.04 + i * 1.7) * 6.0)


# ------------------------------------------------------------------ entorno
func _environment() -> void:
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.01, 0.015, 0.03)
	sky_mat.sky_horizon_color = Color(0.04, 0.05, 0.05)
	sky_mat.ground_bottom_color = Color(0.0, 0.0, 0.0)
	sky_mat.ground_horizon_color = Color(0.03, 0.035, 0.035)
	sky_mat.sky_energy_multiplier = 0.6
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.09, 0.12, 0.14)
	env.ambient_light_energy = 0.35
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.1

	# Reflejos en tiempo real
	env.ssr_enabled = true
	env.ssr_max_steps = 64
	env.ssr_fade_in = 0.15
	env.ssr_fade_out = 2.0
	env.ssr_depth_tolerance = 0.3

	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.0
	env.ssil_enabled = true

	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 0.9

	# Niebla volumétrica
	env.volumetric_fog_enabled = true
	if not Settings.high_quality():
		env.ssr_enabled = false
		env.ssil_enabled = false
		env.ssao_enabled = false
		env.volumetric_fog_enabled = false
		env.fog_enabled = true
		env.fog_light_color = Color(0.08, 0.1, 0.11)
		env.fog_density = 0.02
	env.volumetric_fog_density = 0.022
	env.volumetric_fog_albedo = Color(0.55, 0.6, 0.6)
	env.volumetric_fog_emission = Color(0.012, 0.016, 0.018)
	env.volumetric_fog_emission_energy = 1.0
	env.volumetric_fog_anisotropy = 0.45
	env.volumetric_fog_length = 80.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_ambient_inject = 0.3
	env.volumetric_fog_temporal_reprojection_enabled = true

	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.85

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _moon() -> void:
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.55, 0.65, 0.85)
	moon.light_energy = 0.35
	moon.light_volumetric_fog_energy = 2.5
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 70.0
	moon.shadow_normal_bias = 1.5
	add_child(moon)
	moon.rotation_degrees = Vector3(-52, 35, 0)


func _ground() -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(HALF * 2.0 + 60.0, HALF * 2.0 + 60.0)
	pm.subdivide_width = 4
	pm.subdivide_depth = 4
	mi.mesh = pm
	mi.material_override = Mats.ground()
	add_child(mi)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var ws := WorldBoundaryShape3D.new()
	cs.shape = ws
	body.add_child(cs)
	add_child(body)


func _bounds() -> void:
	for side in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var b := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(2, 6, HALF * 2.0 + 4.0) if side.x != 0 else Vector3(HALF * 2.0 + 4.0, 6, 2)
		cs.shape = box
		b.add_child(cs)
		add_child(b)
		b.position = side * (HALF + 1.0) + Vector3(0, 3, 0)


func _pond() -> void:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = POND_R
	cyl.bottom_radius = POND_R
	cyl.height = 0.05
	cyl.radial_segments = 48
	mi.mesh = cyl
	mi.material_override = Mats.water()
	add_child(mi)
	mi.position = POND_POS + Vector3(0, 0.03, 0)
	_block(POND_POS, POND_R + 1.0)

	var probe := ReflectionProbe.new()
	probe.size = Vector3(POND_R * 2.0 + 16.0, 14.0, POND_R * 2.0 + 16.0)
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.box_projection = true
	probe.interior = false
	add_child(probe)
	probe.position = POND_POS + Vector3(0, 4, 0)

	# Rocas de borde
	for i in 14:
		var a := TAU * float(i) / 14.0 + rng.randf_range(-0.1, 0.1)
		var p := POND_POS + Vector3(cos(a), 0, sin(a)) * (POND_R + rng.randf_range(0.0, 0.8))
		_rock_at(p, rng.randf_range(0.5, 1.1))


# ------------------------------------------------------------------ árboles
func _block(pos: Vector3, r: float) -> void:
	_blocked.append([pos, r])


func _free_at(pos: Vector3, r: float) -> bool:
	for b in _blocked:
		if pos.distance_to(b[0]) < r + float(b[1]):
			return false
	return true


func _random_point(rmin: float, rmax: float, clearance: float, square: bool = true) -> Variant:
	for attempt in 40:
		var p: Vector3
		if square:
			p = Vector3(rng.randf_range(-rmax, rmax), 0, rng.randf_range(-rmax, rmax))
			if absf(p.x) < rmin and absf(p.z) < rmin:
				continue
		else:
			var a := rng.randf() * TAU
			var d := rng.randf_range(rmin, rmax)
			p = Vector3(cos(a) * d, 0, sin(a) * d)
		if _free_at(p, clearance):
			return p
	return null


func _trees(count: int, rmin: float, rmax: float, interior: bool) -> void:
	for i in count:
		var p: Variant
		if interior:
			p = _random_point(rmin, rmax, 2.2, false)
		else:
			p = _random_point(rmin, rmax, 1.6, true)
		if p == null:
			continue
		if rng.randf() < 0.72:
			_conifer(p, rng.randf_range(0.8, 1.35), 0.0)
		else:
			_dead_tree(p, rng.randf_range(0.8, 1.3), 0.0)


func _set_inst(mi: MeshInstance3D, burn: float) -> void:
	mi.set_instance_shader_parameter("burn", burn)
	mi.set_instance_shader_parameter("seed", rng.randf_range(0.0, 50.0))


func _trunk_body(pos: Vector3, radius: float, height: float) -> StaticBody3D:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	body.add_child(cs)
	cs.position = Vector3(0, height * 0.5, 0)
	add_child(body)
	body.position = pos
	_block(pos, radius + 0.6)
	return body


func _conifer(pos: Vector3, s: float, burn: float) -> Node3D:
	var h := 8.0 * s
	var body := _trunk_body(pos, 0.38 * s, h)
	body.rotation.y = rng.randf() * TAU
	var trunk := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.12 * s
	tm.bottom_radius = 0.4 * s
	tm.height = h
	tm.radial_segments = 10
	trunk.mesh = tm
	trunk.material_override = Mats.bark()
	body.add_child(trunk)
	trunk.position = Vector3(0, h * 0.5, 0)
	_set_inst(trunk, burn)
	var layers := 3 + (1 if s > 1.1 else 0)
	for k in layers:
		var cone := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		var f := 1.0 - float(k) / float(layers)
		cm.top_radius = 0.05
		cm.bottom_radius = (1.0 + 1.5 * f) * s
		cm.height = 2.6 * s
		cm.radial_segments = 9
		cm.rings = 2
		cone.mesh = cm
		cone.material_override = Mats.foliage()
		body.add_child(cone)
		cone.position = Vector3(rng.randf_range(-0.1, 0.1), h * 0.32 + k * 1.45 * s, rng.randf_range(-0.1, 0.1))
		cone.rotation.y = rng.randf() * TAU
		_set_inst(cone, burn)
	return body


func _dead_tree(pos: Vector3, s: float, burn: float) -> Node3D:
	var h := 6.5 * s
	var body := _trunk_body(pos, 0.35 * s, h)
	body.rotation.y = rng.randf() * TAU
	var trunk := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.08 * s
	tm.bottom_radius = 0.42 * s
	tm.height = h
	tm.radial_segments = 8
	trunk.mesh = tm
	trunk.material_override = Mats.bark()
	body.add_child(trunk)
	trunk.position = Vector3(0, h * 0.5, 0)
	trunk.rotation.z = rng.randf_range(-0.08, 0.08)
	_set_inst(trunk, burn)
	for k in rng.randi_range(3, 5):
		var br := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		var bl := rng.randf_range(1.5, 3.0) * s
		bm.top_radius = 0.03 * s
		bm.bottom_radius = 0.12 * s
		bm.height = bl
		bm.radial_segments = 6
		br.mesh = bm
		br.material_override = Mats.bark()
		var pivot := Node3D.new()
		body.add_child(pivot)
		pivot.position = Vector3(0, h * rng.randf_range(0.45, 0.9), 0)
		pivot.rotation = Vector3(0, rng.randf() * TAU, rng.randf_range(0.6, 1.2))
		pivot.add_child(br)
		br.position = Vector3(0, bl * 0.5, 0)
		_set_inst(br, burn)
	return body


func _burning_trees(count: int) -> void:
	var placed := 0
	var tries := 0
	while placed < count and tries < 200:
		tries += 1
		var p: Variant = _random_point(12.0, HALF - 6.0, 6.0, false)
		if p == null:
			continue
		var s := rng.randf_range(0.9, 1.3)
		var tree: Node3D
		if rng.randf() < 0.5:
			tree = _conifer(p, s, 1.0)
		else:
			tree = _dead_tree(p, s, 1.0)
		_block(p, 5.0)
		var fire := Node3D.new()
		tree.add_child(fire)
		Mats.make_fire(fire, 0.9 * s, 5.5 * s, 1.0)
		var base_fire := Node3D.new()
		tree.add_child(base_fire)
		Mats.make_fire(base_fire, 0.6 * s, 1.0, 0.5)
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.45, 0.15)
		light.light_energy = 4.0
		light.omni_range = 16.0
		light.omni_attenuation = 1.4
		light.light_volumetric_fog_energy = 3.0
		light.shadow_enabled = placed < 6 and Settings.high_quality()
		tree.add_child(light)
		light.position = Vector3(0, 3.5 * s, 0)
		fire_lights.append(light)
		fire_base.append(light.light_energy)
		Sfx.loop_3d("fire", tree, -2.0, 26.0)
		placed += 1


# ------------------------------------------------------------------ rocas y troncos
func _rock_at(p: Vector3, s: float) -> void:
	var body := StaticBody3D.new()
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 1.6
	sm.radial_segments = 9
	sm.rings = 5
	mi.mesh = sm
	mi.material_override = Mats.rock()
	mi.scale = Vector3(s * rng.randf_range(0.9, 1.4), s * rng.randf_range(0.6, 1.0), s * rng.randf_range(0.9, 1.3))
	mi.rotation = Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3))
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = s * 1.05
	shape.height = s * 1.4
	cs.shape = shape
	body.add_child(cs)
	add_child(body)
	body.position = p
	_block(p, s * 1.2)


func _rocks(count: int) -> void:
	for i in count:
		var p: Variant = _random_point(8.0, HALF - 2.0, 2.0, true)
		if p != null:
			_rock_at(p, rng.randf_range(0.6, 1.8))


func _logs(count: int) -> void:
	for i in count:
		var p: Variant = _random_point(9.0, HALF - 4.0, 3.5, false)
		if p == null:
			continue
		_one_log(p)


func _one_log(p: Vector3) -> void:
	var length := rng.randf_range(4.0, 7.0)
	var r := rng.randf_range(0.3, 0.5)
	var body := StaticBody3D.new()
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r * 1.1
	cm.height = length
	cm.radial_segments = 10
	mi.mesh = cm
	mi.material_override = Mats.bark()
	body.add_child(mi)
	mi.rotation.z = PI * 0.5
	var smoldering := rng.randf() < 0.4
	_set_inst(mi, 0.7 if smoldering else 0.0)
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(length, r * 2.0, r * 2.0)
	cs.shape = box
	body.add_child(cs)
	add_child(body)
	body.position = p + Vector3(0, r, 0)
	body.rotation.y = rng.randf() * TAU
	_block(p, length * 0.5)
	if smoldering:
		var f := Node3D.new()
		body.add_child(f)
		Mats.make_fire(f, 0.5, 0.4, 0.35)


func _fog_volumes() -> void:
	var n3 := NoiseTexture3D.new()
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.04
	n3.noise = noise
	n3.width = 64
	n3.height = 32
	n3.depth = 64
	n3.seamless = true
	var fm := FogMaterial.new()
	fm.density = 0.35
	fm.albedo = Color(0.7, 0.75, 0.75)
	fm.height_falloff = 1.6
	fm.edge_fade = 0.6
	fm.density_texture = n3
	for gx in range(-2, 3):
		for gz in range(-2, 3):
			var fv := FogVolume.new()
			fv.size = Vector3(32, 3.5, 32)
			fv.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
			fv.material = fm
			add_child(fv)
			var o := Vector3(gx * 26.0 + rng.randf_range(-4, 4), 0.9, gz * 26.0 + rng.randf_range(-4, 4))
			fv.position = o
			fog_volumes.append(fv)
			fog_origins.append(o)


func _points() -> void:
	for i in 30:
		var p: Variant = _random_point(5.0, HALF - 5.0, 1.0, true)
		if p != null:
			loot_points.append(p)
			_block(p, 1.5)


# ------------------------------------------------------------------ zonas
static func zone_of(p: Vector3) -> int:
	if p.z < -EDGE:
		return 3
	if p.z > EDGE:
		return 4
	if p.x < -EDGE:
		return 1
	if p.x > EDGE:
		return 2
	return 0


func is_open_at(p: Vector3) -> bool:
	return zone_open[zone_of(p)]


## Punto hacia el que debe caminar un enemigo en `from` para llegar a `to`.
## Todas las zonas conectan con el claro, así que la ruta pasa por una sola puerta o por dos.
func route(from: Vector3, to: Vector3) -> Vector3:
	var zf := zone_of(from)
	var zt := zone_of(to)
	if zf == zt:
		return to
	var k := zf if zf != 0 else zt
	var d: Vector3 = ZONES[k]["dir"]
	var door := d * EDGE
	var outside := 1.0 if zf != 0 else -1.0   # lado de la puerta donde está el enemigo
	if Vector2(from.x - door.x, from.z - door.z).length() > 2.2:
		return door + d * 1.6 * outside
	return door - d * 3.0 * outside


func open_zone(k: int) -> void:
	if zone_open[k]:
		return
	zone_open[k] = true
	var gate: StaticBody3D = _gates.get(k)
	if gate != null:
		gate.collision_layer = 0
		var tw := gate.create_tween()
		tw.tween_property(gate, "position:y", -4.5, 1.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
		tw.tween_callback(gate.queue_free)
	for b in buyables:
		if b["type"] == "door" and b["zone"] == k:
			buyables.erase(b)
			break


func _spawns() -> void:
	var pts := [
		[Vector3(-15, 0, -15), 0], [Vector3(15, 0, -15), 0], [Vector3(-15, 0, 15), 0], [Vector3(15, 0, 15), 0],
		[Vector3(-55, 0, -14), 1], [Vector3(-55, 0, 2), 1], [Vector3(-55, 0, 15), 1],
		[Vector3(55, 0, -15), 2], [Vector3(55, 0, 16), 2], [Vector3(30, 0, -16), 2],
		[Vector3(-40, 0, -55), 3], [Vector3(0, 0, -56), 3], [Vector3(42, 0, -54), 3],
		[Vector3(-42, 0, 55), 4], [Vector3(0, 0, 56), 4], [Vector3(40, 0, 54), 4],
	]
	for e in pts:
		spawn_points.append(e[0])
		spawn_zones.append(e[1])
		_block(e[0], 3.0)
		_spawn_mark(e[0])


func _spawn_mark(p: Vector3) -> void:
	# Tierra removida: de aquí salen las criaturas.
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.6
	cm.bottom_radius = 1.9
	cm.height = 0.12
	cm.radial_segments = 12
	mi.mesh = cm
	mi.material_override = Mats.flat("spawn_dirt", Color(0.07, 0.05, 0.04), 0.95, 0.0, Color(0.3, 0.08, 0.02), 0.25)
	add_child(mi)
	mi.position = p + Vector3(0, 0.04, 0)


func _palisades() -> void:
	var segs := [
		[Vector3(-HALF, 0, -EDGE), Vector3(HALF, 0, -EDGE)],
		[Vector3(-HALF, 0, EDGE), Vector3(HALF, 0, EDGE)],
		[Vector3(-EDGE, 0, -EDGE), Vector3(-EDGE, 0, EDGE)],
		[Vector3(EDGE, 0, -EDGE), Vector3(EDGE, 0, EDGE)],
	]
	var stakes: Array[Transform3D] = []
	for sg in segs:
		var a: Vector3 = sg[0]
		var b: Vector3 = sg[1]
		var mid := (a + b) * 0.5
		var axis := (b - a).normalized()
		var half_len := a.distance_to(b) * 0.5
		# Dos tramos, uno a cada lado del hueco de la puerta (en el centro del segmento).
		for side in [-1.0, 1.0]:
			var s0 := DOOR_W * 0.5
			var s1 := half_len
			var c: Vector3 = mid + axis * side * (s0 + s1) * 0.5
			var length := s1 - s0
			var body := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(length, 4.0, 0.9) if absf(axis.x) > 0.5 else Vector3(0.9, 4.0, length)
			cs.shape = box
			body.add_child(cs)
			add_child(body)
			body.position = c + Vector3(0, 2.0, 0)
			var n := int(length / 0.55)
			for i in n:
				var p: Vector3 = c + axis * (-length * 0.5 + (float(i) + 0.5) * length / n)
				var h := rng.randf_range(2.6, 3.4)
				var bas := Basis(Vector3(1, 0, 0), rng.randf_range(-0.06, 0.06)) * Basis(Vector3(0, 0, 1), rng.randf_range(-0.06, 0.06))
				bas = bas.scaled(Vector3(1, h, 1))
				stakes.append(Transform3D(bas, p + Vector3(0, h * 0.5, 0)))
			var steps := int(length / 2.0) + 1
			for i in steps:
				_block(c + axis * (-length * 0.5 + float(i) * length / maxf(steps - 1, 1)), 1.6)
		_door(mid)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.12
	cyl.bottom_radius = 0.24
	cyl.height = 1.0
	cyl.radial_segments = 7
	mm.mesh = cyl
	mm.instance_count = stakes.size()
	for i in stakes.size():
		mm.set_instance_transform(i, stakes[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = Mats.bark()
	add_child(mmi)


func _door(pos: Vector3) -> void:
	var k := zone_of(pos + (pos.normalized() * 1.0 if pos.length() > 0.1 else Vector3.ZERO))
	var d: Vector3 = ZONES[k]["dir"]
	_block(pos, 4.0)
	var gate := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(DOOR_W, 4.0, 0.9)
	cs.shape = box
	cs.position = Vector3(0, 2.0, 0)
	gate.add_child(cs)
	var wood := Mats.bark()
	for i in 4:
		var log_mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.22
		cm.bottom_radius = 0.24
		cm.height = DOOR_W + 0.4
		cm.radial_segments = 8
		log_mi.mesh = cm
		log_mi.material_override = wood
		gate.add_child(log_mi)
		log_mi.rotation.z = PI * 0.5
		log_mi.position = Vector3(0, 0.45 + i * 0.85, 0)
	for x in [-DOOR_W * 0.5, DOOR_W * 0.5]:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.2
		pm.bottom_radius = 0.3
		pm.height = 3.8
		post.mesh = pm
		post.material_override = wood
		gate.add_child(post)
		post.position = Vector3(x, 1.9, 0)
	# Runa que brilla: indica que se puede abrir
	var rune := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(0.7, 0.7, 1.0)
	rune.mesh = rm
	rune.material_override = Mats.flat("rune", Color(0.3, 0.1, 0.02), 0.5, 0.0, Color(1.0, 0.45, 0.1), 3.0)
	gate.add_child(rune)
	rune.position = Vector3(0, 2.1, 0)
	rune.rotation.z = PI * 0.25
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.5, 0.2)
	glow.light_energy = 1.6
	glow.omni_range = 6.0
	glow.light_volumetric_fog_energy = 0.8
	gate.add_child(glow)
	glow.position = Vector3(0, 2.4, 1.5)
	var lbl := _price_label("%s\n%d Brasas" % [ZONES[k]["name"], ZONES[k]["price"]])
	gate.add_child(lbl)
	lbl.position = Vector3(0, 4.4, 0)
	add_child(gate)
	gate.position = pos
	gate.basis = Basis.looking_at(d, Vector3.UP)   # los troncos quedan a lo ancho del hueco
	_gates[k] = gate
	buyables.append({"type": "door", "zone": k, "pos": pos, "price": ZONES[k]["price"], "node": gate})


func _price_label(text: String) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 40
	l.outline_size = 10
	l.pixel_size = 0.012
	l.modulate = Color(1.0, 0.8, 0.45)
	l.outline_modulate = Color(0.05, 0.02, 0.0)
	return l


func _wall_buys() -> void:
	for wb in WALL_BUYS:
		var w: Dictionary = Items.WEAPONS[wb["weapon"]]
		var root := Node3D.new()
		add_child(root)
		root.position = wb["pos"]
		var face: Vector3 = wb["face"]
		root.basis = Basis.looking_at(-face, Vector3.UP)
		# Tabla de madera clavada en la empalizada con la silueta del arma tallada.
		var board := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.9, 1.0, 0.12)
		board.mesh = bm
		board.material_override = Mats.flat("wall_board", Color(0.22, 0.15, 0.09), 0.85, 0.0)
		root.add_child(board)
		board.position = Vector3(0, 1.5, 0)
		var sil := MeshInstance3D.new()
		var sm := BoxMesh.new()
		var sz: Vector3 = w["size"]
		sm.size = Vector3(sz.z * 1.6, sz.y * 1.8, 0.04)
		sil.mesh = sm
		sil.material_override = Mats.flat("wall_chalk", Color(0.9, 0.85, 0.7), 0.6, 0.0, Color(1.0, 0.75, 0.4), 1.6)
		root.add_child(sil)
		sil.position = Vector3(0, 1.5, 0.08)
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.7, 0.4)
		light.light_energy = 1.2
		light.omni_range = 4.0
		root.add_child(light)
		light.position = Vector3(0, 1.6, 0.8)
		var lbl := _price_label("%s · %d" % [w["name"], wb["price"]])
		root.add_child(lbl)
		lbl.position = Vector3(0, 2.4, 0.1)
		var p: Vector3 = wb["pos"] + face * 0.8
		_block(p, 2.0)
		buyables.append({"type": "wall", "weapon": wb["weapon"], "pos": p, "price": wb["price"], "node": root})


func _cabin(c: Vector3) -> void:
	_block(c, 7.0)
	var wood := Mats.bark()
	var walls := [
		[Vector3(0, 1.4, -3.0), Vector3(8.0, 2.8, 0.4)],
		[Vector3(-4.0, 1.4, 0), Vector3(0.4, 2.8, 6.0)],
		[Vector3(4.0, 1.4, 0), Vector3(0.4, 2.8, 6.0)],
		[Vector3(-2.6, 1.4, 3.0), Vector3(2.8, 2.8, 0.4)],
		[Vector3(2.6, 1.4, 3.0), Vector3(2.8, 2.8, 0.4)],
	]
	for wdef in walls:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = wdef[1]
		cs.shape = box
		body.add_child(cs)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = wdef[1]
		mi.mesh = bm
		mi.material_override = wood
		body.add_child(mi)
		add_child(body)
		body.position = c + wdef[0]
	var roof := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(9.0, 2.2, 7.0)
	roof.mesh = pm
	roof.material_override = Mats.flat("roof", Color(0.12, 0.09, 0.07), 0.9, 0.0)
	add_child(roof)
	roof.position = c + Vector3(0, 3.9, 0)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.6, 0.25)
	lamp.light_energy = 2.0
	lamp.omni_range = 7.0
	add_child(lamp)
	lamp.position = c + Vector3(0, 2.2, 0)


func _graves(c: Vector3) -> void:
	var stone := Mats.rock()
	for i in 14:
		var p := c + Vector3(rng.randf_range(-22, 22), 0, rng.randf_range(-9, 9))
		if not _free_at(p, 1.0):
			continue
		_block(p, 1.2)
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.9, 1.2, 0.3)
		cs.shape = box
		cs.position = Vector3(0, 0.6, 0)
		body.add_child(cs)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = box.size
		mi.mesh = bm
		mi.material_override = stone
		mi.position = Vector3(0, 0.6, 0)
		body.add_child(mi)
		add_child(body)
		body.position = p
		body.rotation = Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.4, 0.4), rng.randf_range(-0.12, 0.12))


func _logs_in_west(count: int) -> void:
	# Sendero de troncos: troncos caídos extra en la zona oeste (en 0.4b serán saltables).
	for i in count:
		var p := Vector3(rng.randf_range(-HALF + 5, -EDGE - 4), 0, rng.randf_range(-EDGE + 3, EDGE - 3))
		if not _free_at(p, 3.0):
			continue
		_one_log(p)
