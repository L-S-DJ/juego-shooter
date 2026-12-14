extends Node
## Audio nativo: todos los sonidos se sintetizan al iniciar (sin archivos externos).
## Uso: Sfx.play("rifle", posicion_global)  ·  Sfx.play("pickup")  ·  Sfx.loop_3d("fire", nodo)

const RATE := 22050

var streams: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.seed = 7331
	_setup_buses()
	_build_all()


# ---------------------------------------------------------------- buses
func _setup_buses() -> void:
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, "SFX")
		AudioServer.set_bus_send(i, "Master")
		var rev := AudioEffectReverb.new()
		rev.room_size = 0.75
		rev.damping = 0.55
		rev.wet = 0.18
		rev.dry = 1.0
		AudioServer.add_bus_effect(i, rev)
	if AudioServer.get_bus_index("Ambiente") == -1:
		AudioServer.add_bus()
		var j := AudioServer.bus_count - 1
		AudioServer.set_bus_name(j, "Ambiente")
		AudioServer.set_bus_send(j, "Master")
		AudioServer.set_bus_volume_db(j, -4.0)
	var lim := AudioEffectHardLimiter.new()
	AudioServer.add_bus_effect(0, lim)


# ---------------------------------------------------------------- reproducción
func play(sname: String, pos: Variant = null, vol_db: float = 0.0, pitch_var: float = 0.08) -> void:
	if not streams.has(sname):
		return
	var pitch := 1.0 + _rng.randf_range(-pitch_var, pitch_var)
	if pos is Vector3:
		var scene := get_tree().current_scene
		if scene == null:
			return
		var p := AudioStreamPlayer3D.new()
		p.stream = streams[sname]
		p.bus = "SFX"
		p.volume_db = vol_db
		p.pitch_scale = pitch
		p.unit_size = 12.0
		p.max_distance = 70.0
		p.attenuation_filter_cutoff_hz = 6000.0
		scene.add_child(p)
		p.global_position = pos
		p.finished.connect(p.queue_free)
		p.play()
	else:
		var p2 := AudioStreamPlayer.new()
		p2.stream = streams[sname]
		p2.bus = "SFX"
		p2.volume_db = vol_db
		p2.pitch_scale = pitch
		add_child(p2)
		p2.finished.connect(p2.queue_free)
		p2.play()


func loop_3d(sname: String, parent: Node3D, vol_db: float = 0.0, max_dist: float = 30.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = streams.get(sname)
	p.bus = "Ambiente"
	p.volume_db = vol_db
	p.unit_size = 6.0
	p.max_distance = max_dist
	p.autoplay = true
	parent.add_child(p)
	return p


func loop_2d(sname: String, parent: Node, vol_db: float = 0.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = streams.get(sname)
	p.bus = "Ambiente"
	p.volume_db = vol_db
	p.autoplay = true
	parent.add_child(p)
	return p


# ---------------------------------------------------------------- síntesis
func _to_stream(buf: PackedFloat32Array, looped: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		var v := clampf(buf[i], -1.0, 1.0)
		bytes.encode_s16(i * 2, int(v * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	if looped:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = buf.size()
	return s


func _buf(seconds: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(seconds * RATE))
	return b


func _n() -> float:
	return _rng.randf() * 2.0 - 1.0


## Disparo: ráfaga de ruido filtrado + golpe grave.
func _gunshot(dur: float, decay: float, thump_hz: float, cutoff: float, gain: float) -> PackedFloat32Array:
	var b := _buf(dur)
	var lp := 0.0
	var a := clampf(cutoff / RATE * 6.28, 0.01, 1.0)
	for i in b.size():
		var t := float(i) / RATE
		var env := exp(-t / decay)
		lp += a * (_n() - lp)
		var crack := _n() * exp(-t / 0.008)
		var thump := sin(TAU * thump_hz * t * (1.0 - t * 1.5)) * exp(-t / (decay * 1.4))
		b[i] = (lp * env * 0.9 + crack * 0.6 + thump * 0.8) * gain
	return b


func _click(b: PackedFloat32Array, at: float, hz: float, gain: float) -> void:
	var start := int(at * RATE)
	for k in int(0.05 * RATE):
		var i := start + k
		if i >= b.size():
			return
		var t := float(k) / RATE
		b[i] += (sin(TAU * hz * t) * 0.6 + _n() * 0.4) * exp(-t / 0.006) * gain


func _tone(dur: float, freqs: Array, attack: float, release: float, wave_kind: int, gain: float, slide: float = 0.0) -> PackedFloat32Array:
	var b := _buf(dur)
	var phases := []
	for f in freqs:
		phases.append(0.0)
	for i in b.size():
		var t := float(i) / RATE
		var env := minf(t / maxf(attack, 0.001), 1.0) * clampf((dur - t) / maxf(release, 0.001), 0.0, 1.0)
		var v := 0.0
		for k in freqs.size():
			var f: float = freqs[k] * (1.0 + slide * t)
			phases[k] = fmod(phases[k] + f / RATE, 1.0)
			var ph: float = phases[k]
			match wave_kind:
				0: v += sin(TAU * ph)
				1: v += ph * 2.0 - 1.0
				_: v += (1.0 if ph < 0.5 else -1.0) * 0.5
		b[i] = v / freqs.size() * env * gain
	return b


func _build_all() -> void:
	streams["rifle"] = _to_stream(_gunshot(0.32, 0.055, 95.0, 3800.0, 0.9))
	streams["shotgun"] = _to_stream(_gunshot(0.55, 0.11, 62.0, 2200.0, 1.0))
	streams["smg"] = _to_stream(_gunshot(0.16, 0.03, 140.0, 5200.0, 0.7))

	var rel := _buf(0.6)
	_click(rel, 0.02, 1800.0, 0.7)
	_click(rel, 0.30, 900.0, 0.8)
	_click(rel, 0.46, 2400.0, 0.6)
	streams["reload"] = _to_stream(rel)

	var empty := _buf(0.08)
	_click(empty, 0.0, 3000.0, 0.5)
	streams["empty"] = _to_stream(empty)

	# Paso sobre hojarasca
	var step := _buf(0.12)
	var lp := 0.0
	for i in step.size():
		var t := float(i) / RATE
		lp += 0.25 * (_n() - lp)
		step[i] = (lp * 0.8 + _n() * 0.15 * exp(-t / 0.01)) * exp(-t / 0.035) * 0.6
	streams["step"] = _to_stream(step)

	# Gruñido de criatura
	var growl := _buf(0.8)
	var ph := 0.0
	lp = 0.0
	for i in growl.size():
		var t := float(i) / RATE
		var f := 62.0 + 18.0 * sin(TAU * 5.0 * t) + _n() * 6.0
		ph = fmod(ph + f / RATE, 1.0)
		lp += 0.08 * ((ph * 2.0 - 1.0) + _n() * 0.6 - lp)
		var env := minf(t / 0.08, 1.0) * clampf((0.8 - t) / 0.3, 0.0, 1.0)
		growl[i] = lp * env * 1.6
	streams["growl"] = _to_stream(growl)

	# Muerte de criatura
	var death := _buf(0.7)
	ph = 0.0
	lp = 0.0
	for i in death.size():
		var t := float(i) / RATE
		var f := 180.0 * exp(-t * 3.0) + 40.0
		ph = fmod(ph + f / RATE, 1.0)
		lp += 0.12 * (sin(TAU * ph) * 0.7 + _n() * 0.5 - lp)
		death[i] = lp * exp(-t / 0.25) * 1.4
	streams["death"] = _to_stream(death)

	# Impacto en carne
	var hit := _buf(0.1)
	lp = 0.0
	for i in hit.size():
		var t := float(i) / RATE
		lp += 0.3 * (_n() - lp)
		hit[i] = (lp + sin(TAU * 110.0 * t) * 0.6) * exp(-t / 0.025) * 0.8
	streams["hit"] = _to_stream(hit)

	# v0.4a: compra (moneda) y puerta de troncos que se hunde
	streams["buy"] = _to_stream(_tone(0.35, [1046.5, 1568.0], 0.003, 0.25, 0, 0.4, 0.0))
	streams["door"] = _to_stream(_tone(1.1, [55.0, 82.0, 110.0], 0.02, 0.6, 1, 0.55, -0.35))
	streams["crit"] = _to_stream(_tone(0.22, [1760.0, 2637.0], 0.002, 0.18, 2, 0.35, -0.6))
	streams["pickup"] = _to_stream(_tone(0.28, [880.0, 1320.0], 0.005, 0.15, 0, 0.45, 0.8))
	streams["ammo"] = _to_stream(_tone(0.18, [520.0, 780.0], 0.003, 0.1, 2, 0.35, 0.3))
	streams["heal"] = _to_stream(_tone(0.9, [440.0, 554.4, 659.3], 0.2, 0.4, 0, 0.4, 0.35))
	streams["shield"] = _to_stream(_tone(0.9, [330.0, 495.0, 742.5], 0.15, 0.4, 0, 0.4, 0.5))
	streams["wave_start"] = _to_stream(_tone(2.0, [55.0, 82.4, 110.0], 0.5, 0.9, 1, 0.55, 0.0))
	streams["wave_clear"] = _to_stream(_tone(1.4, [261.6, 329.6, 392.0, 523.3], 0.05, 0.8, 0, 0.45, 0.0))
	streams["swap"] = _to_stream(_tone(0.08, [1200.0], 0.002, 0.05, 2, 0.25, -2.0))

	# Jugador herido
	var hurt := _buf(0.3)
	ph = 0.0
	lp = 0.0
	for i in hurt.size():
		var t := float(i) / RATE
		ph = fmod(ph + (160.0 - t * 200.0) / RATE, 1.0)
		lp += 0.15 * ((ph * 2.0 - 1.0) * 0.6 + _n() * 0.4 - lp)
		hurt[i] = lp * minf(t / 0.02, 1.0) * exp(-t / 0.12) * 1.5
	streams["hurt"] = _to_stream(hurt)

	# Fuego crepitante (bucle)
	var fire := _buf(3.0)
	lp = 0.0
	for i in fire.size():
		lp += 0.04 * (_n() - lp)
		fire[i] = lp * 1.8
	for k in 140:
		var at := _rng.randf_range(0.0, 2.95)
		var start := int(at * RATE)
		var g := _rng.randf_range(0.15, 0.7)
		for j in int(0.012 * RATE):
			var t := float(j) / RATE
			fire[start + j] += _n() * exp(-t / 0.002) * g
	streams["fire"] = _to_stream(fire, true)

	# Viento entre árboles (bucle, envolvente periódica para cerrar sin corte)
	var wind := _buf(6.0)
	lp = 0.0
	var lp2 := 0.0
	for i in wind.size():
		var t := float(i) / RATE
		lp += 0.02 * (_n() - lp)
		lp2 += 0.05 * (lp - lp2)
		var swell := 0.55 + 0.45 * sin(TAU * t / 6.0) * sin(TAU * t / 3.0)
		wind[i] = lp2 * swell * 5.0
	streams["wind"] = _to_stream(wind, true)

	# Drone tenebroso (bucle)
	var drone := _buf(8.0)
	for i in drone.size():
		var t := float(i) / RATE
		var v := sin(TAU * 55.0 * t) * 0.5 + sin(TAU * 55.25 * t) * 0.5 + sin(TAU * 82.5 * t) * 0.25 + sin(TAU * 110.125 * t) * 0.12
		drone[i] = v * (0.6 + 0.4 * sin(TAU * t / 8.0)) * 0.35
	streams["drone"] = _to_stream(drone, true)

	# Lluvia (bucle): ruido claro con gotas sueltas (v0.4a5, mapa 2)
	var rain := _buf(4.0)
	var hp := 0.0
	var prev := 0.0
	for i in rain.size():
		var nn := _n()
		hp = 0.6 * (hp + nn - prev)
		prev = nn
		var drop := 0.0
		if _rng.randf() < 0.0009:
			drop = _rng.randf_range(0.3, 0.8)
		rain[i] = hp * 0.16 + drop * (1.0 if _rng.randf() < 0.5 else -1.0)
	streams["rain"] = _to_stream(rain, true)

	# Generador (bucle): zumbido grave con golpeteo del motor (mapa 3)
	var gen := _buf(2.0)
	for i in gen.size():
		var t := float(i) / RATE
		var thump := pow(maxf(sin(TAU * 8.0 * t), 0.0), 6.0)
		gen[i] = (sin(TAU * 50.0 * t) * 0.35 + sin(TAU * 100.0 * t) * 0.15 + _n() * 0.05) * (0.6 + 0.4 * thump)
	streams["generator"] = _to_stream(gen, true)

	# Chispazo eléctrico (v0.4d): zumbido cuadrado con ruido que se apaga (cerca y Desintegrador)
	var zap := _buf(0.3)
	for i in zap.size():
		var t := float(i) / RATE
		var env := exp(-t * 14.0)
		var sq := 1.0 if sin(TAU * (140.0 + 900.0 * exp(-t * 30.0)) * t) > 0.0 else -1.0
		zap[i] = (sq * 0.35 + _n() * 0.45) * env
	streams["zap"] = _to_stream(zap)
	streams["beep"] = _to_stream(_tone(0.09, [1900.0], 0.002, 0.06, 2, 0.4, 0.0))
