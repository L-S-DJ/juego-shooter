extends RefCounted
## Fábrica de texturas y materiales procedurales (PBR). Todo se genera en el motor.

const GROUND_SHADER := preload("res://shaders/ground.gdshader")
const BARK_SHADER := preload("res://shaders/bark.gdshader")
const FOLIAGE_SHADER := preload("res://shaders/foliage.gdshader")
const WATER_SHADER := preload("res://shaders/water.gdshader")

static var _cache: Dictionary = {}


static func noise_tex(key: String, ntype: int, freq: float, size: int, normal: bool = false,
		bump: float = 8.0, octaves: int = 5, fractal: int = FastNoiseLite.FRACTAL_FBM, nseed: int = 1) -> NoiseTexture2D:
	var k := "noise_%s" % key
	if _cache.has(k):
		return _cache[k]
	var n := FastNoiseLite.new()
	n.noise_type = ntype
	n.frequency = freq
	n.seed = nseed
	n.fractal_type = fractal
	n.fractal_octaves = octaves
	var t := NoiseTexture2D.new()
	t.noise = n
	t.width = size
	t.height = size
	t.seamless = true
	t.generate_mipmaps = true
	if normal:
		t.as_normal_map = true
		t.bump_strength = bump
	_cache[k] = t
	return t


static func ground() -> ShaderMaterial:
	if _cache.has("ground"):
		return _cache["ground"]
	var m := ShaderMaterial.new()
	m.shader = GROUND_SHADER
	m.set_shader_parameter("noise_large", noise_tex("g_large", FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.006, 512, false, 0, 4, FastNoiseLite.FRACTAL_FBM, 11))
	m.set_shader_parameter("noise_detail", noise_tex("g_det", FastNoiseLite.TYPE_CELLULAR, 0.02, 512, false, 0, 3, FastNoiseLite.FRACTAL_FBM, 12))
	m.set_shader_parameter("normal_detail", noise_tex("g_nrm", FastNoiseLite.TYPE_CELLULAR, 0.02, 512, true, 10.0, 3, FastNoiseLite.FRACTAL_FBM, 12))
	m.set_shader_parameter("normal_ripple", noise_tex("ripple", FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.012, 256, true, 4.0, 3, FastNoiseLite.FRACTAL_FBM, 21))
	_cache["ground"] = m
	return m


## Material compartido; quemado y variación van por instancia (set_instance_shader_parameter).
static func bark() -> ShaderMaterial:
	if _cache.has("bark_m"):
		return _cache["bark_m"]
	var m := ShaderMaterial.new()
	m.shader = BARK_SHADER
	m.set_shader_parameter("bark_noise", noise_tex("bark", FastNoiseLite.TYPE_CELLULAR, 0.03, 256, false, 0, 3, FastNoiseLite.FRACTAL_RIDGED, 5))
	m.set_shader_parameter("bark_normal", noise_tex("bark_n", FastNoiseLite.TYPE_CELLULAR, 0.03, 256, true, 14.0, 3, FastNoiseLite.FRACTAL_RIDGED, 5))
	_cache["bark_m"] = m
	return m


static func foliage() -> ShaderMaterial:
	if _cache.has("foliage_m"):
		return _cache["foliage_m"]
	var m := ShaderMaterial.new()
	m.shader = FOLIAGE_SHADER
	m.set_shader_parameter("leaf_noise", noise_tex("leaf", FastNoiseLite.TYPE_CELLULAR, 0.05, 256, false, 0, 4, FastNoiseLite.FRACTAL_FBM, 8))
	m.set_shader_parameter("leaf_normal", noise_tex("leaf_n", FastNoiseLite.TYPE_CELLULAR, 0.05, 256, true, 12.0, 4, FastNoiseLite.FRACTAL_FBM, 8))
	_cache["foliage_m"] = m
	return m


static func water() -> ShaderMaterial:
	if _cache.has("water"):
		return _cache["water"]
	var m := ShaderMaterial.new()
	m.shader = WATER_SHADER
	m.set_shader_parameter("normal_a", noise_tex("ripple", FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.012, 256, true, 4.0, 3, FastNoiseLite.FRACTAL_FBM, 21))
	m.set_shader_parameter("normal_b", noise_tex("ripple2", FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.02, 256, true, 3.0, 3, FastNoiseLite.FRACTAL_FBM, 22))
	_cache["water"] = m
	return m


static func rock() -> StandardMaterial3D:
	if _cache.has("rock"):
		return _cache["rock"]
	var m := StandardMaterial3D.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.05, 0.05, 0.05))
	g.set_color(1, Color(0.24, 0.23, 0.21))
	var alb := NoiseTexture2D.new()
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = 0.03
	n.fractal_octaves = 6
	alb.noise = n
	alb.color_ramp = g
	alb.seamless = true
	m.albedo_texture = alb
	m.normal_enabled = true
	m.normal_texture = noise_tex("rock_n", FastNoiseLite.TYPE_SIMPLEX, 0.03, 512, true, 12.0, 6)
	m.roughness = 0.9
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.4, 0.4, 0.4)
	_cache["rock"] = m
	return m


static func flat(key: String, color: Color, rough: float = 0.6, metal: float = 0.0,
		emission: Color = Color.BLACK, energy: float = 0.0) -> StandardMaterial3D:
	var k := "flat_%s" % key
	if _cache.has(k):
		return _cache[k]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = energy
	_cache[k] = m
	return m


static func soft_dot() -> GradientTexture2D:
	if _cache.has("dot"):
		return _cache["dot"]
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	_cache["dot"] = t
	return t


static func particle_draw(key: String, additive: bool, size: float) -> QuadMesh:
	var k := "pd_%s" % key
	if _cache.has(k):
		return _cache[k]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = soft_dot()
	mat.no_depth_test = false
	mat.disable_receive_shadows = true
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.material = mat
	_cache[k] = q
	return q


static func _ramp(colors: Array, offsets: Array) -> GradientTexture1D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offsets)
	g.colors = PackedColorArray(colors)
	var t := GradientTexture1D.new()
	t.gradient = g
	return t


static func _curve(points: Array) -> CurveTexture:
	var c := Curve.new()
	for p in points:
		c.add_point(p)
	var t := CurveTexture.new()
	t.curve = c
	return t


## Fuego (llamas aditivas), humo y brasas.
static func make_fire(parent: Node3D, radius: float, height: float, intensity: float = 1.0) -> void:
	var flames := GPUParticles3D.new()
	flames.amount = int(70 * intensity)
	flames.lifetime = 0.9
	flames.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(radius, height * 0.5, radius)
	pm.direction = Vector3.UP
	pm.spread = 12.0
	pm.initial_velocity_min = 1.5
	pm.initial_velocity_max = 3.0
	pm.gravity = Vector3(0, 2.0, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.4
	pm.scale_curve = _curve([Vector2(0, 0.4), Vector2(0.25, 1.0), Vector2(1, 0.0)])
	pm.color_ramp = _ramp([Color(1, 0.9, 0.5, 1), Color(1, 0.45, 0.08, 0.9), Color(0.6, 0.08, 0.02, 0.5), Color(0.1, 0.02, 0.0, 0)], [0.0, 0.3, 0.7, 1.0])
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 1.5
	pm.turbulence_noise_scale = 3.0
	flames.process_material = pm
	flames.draw_pass_1 = particle_draw("flame", true, 1.6)
	flames.visibility_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 12, 8))
	parent.add_child(flames)
	flames.position = Vector3(0, height * 0.5, 0)

	var smoke := GPUParticles3D.new()
	smoke.amount = int(26 * intensity)
	smoke.lifetime = 4.5
	smoke.local_coords = false
	var sm := ParticleProcessMaterial.new()
	sm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	sm.emission_sphere_radius = radius
	sm.direction = Vector3.UP
	sm.spread = 20.0
	sm.initial_velocity_min = 1.0
	sm.initial_velocity_max = 2.0
	sm.gravity = Vector3(0.6, 0.6, 0.2)
	sm.scale_min = 1.5
	sm.scale_max = 3.0
	sm.scale_curve = _curve([Vector2(0, 0.3), Vector2(1, 1.0)])
	sm.color_ramp = _ramp([Color(0.05, 0.04, 0.035, 0), Color(0.06, 0.05, 0.045, 0.55), Color(0.08, 0.08, 0.08, 0)], [0.0, 0.2, 1.0])
	smoke.process_material = sm
	smoke.draw_pass_1 = particle_draw("smoke", false, 2.5)
	smoke.visibility_aabb = AABB(Vector3(-8, -2, -8), Vector3(16, 24, 16))
	parent.add_child(smoke)
	smoke.position = Vector3(0, height, 0)

	var embers := GPUParticles3D.new()
	embers.amount = int(40 * intensity)
	embers.lifetime = 3.0
	embers.local_coords = false
	var em := ParticleProcessMaterial.new()
	em.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	em.emission_box_extents = Vector3(radius, height * 0.5, radius)
	em.direction = Vector3.UP
	em.spread = 35.0
	em.initial_velocity_min = 2.0
	em.initial_velocity_max = 5.0
	em.gravity = Vector3(0, 0.5, 0)
	em.turbulence_enabled = true
	em.turbulence_noise_strength = 3.0
	em.scale_min = 0.5
	em.scale_max = 1.0
	em.color_ramp = _ramp([Color(1, 0.8, 0.3, 1), Color(1, 0.3, 0.05, 1), Color(0.5, 0.05, 0, 0)], [0.0, 0.6, 1.0])
	embers.process_material = em
	embers.draw_pass_1 = particle_draw("ember", true, 0.12)
	embers.visibility_aabb = AABB(Vector3(-8, -2, -8), Vector3(16, 24, 16))
	parent.add_child(embers)
	embers.position = Vector3(0, height * 0.5, 0)


## Ráfaga corta de partículas (impacto, sangre, curación). Se autodestruye.
static func burst(parent: Node, pos: Vector3, color: Color, count: int = 14, speed: float = 5.0, size: float = 0.25, additive: bool = true) -> void:
	var p := GPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = count
	p.lifetime = 0.6
	p.local_coords = false
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3.UP
	m.spread = 180.0
	m.initial_velocity_min = speed * 0.4
	m.initial_velocity_max = speed
	m.gravity = Vector3(0, -9.0, 0)
	m.scale_curve = _curve([Vector2(0, 1.0), Vector2(1, 0.0)])
	m.color = color
	p.process_material = m
	p.draw_pass_1 = particle_draw("burst_%s" % ("a" if additive else "m"), additive, size)
	parent.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.finished.connect(p.queue_free)
