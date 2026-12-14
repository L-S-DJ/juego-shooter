extends Node3D
## v0.4a · Modo supervivencia: rondas, Brasas (dinero), zonas que se compran, armas de pared y HUD.
## v0.4a5: tres mapas (world.gd map_id): Bosque tenebroso, Aldea anegada y Minas de ceniza.
## v0.4a7: dificultad (Fácil, Normal, Extremo), botín que caduca a las 2 rondas y fango de la Madre.
## v0.4c: mesa de armero, munición especial, aliados (tras cada jefe y en la baliza, tope 5).
## v0.4d: energía en los 3 mapas, cercas eléctricas, Cofre del núcleo, mesa de armaduras y modo de prueba.

const WorldScript := preload("res://scripts/world.gd")
const PlayerScript := preload("res://scripts/player.gd")
const EnemyScript := preload("res://scripts/enemy.gd")
const PickupScript := preload("res://scripts/pickup.gd")
const HudScript := preload("res://scripts/hud.gd")
const TouchScript := preload("res://scripts/touch.gd")
const AllyScript := preload("res://scripts/ally.gd")
const InkShader := preload("res://shaders/ink.gdshader")
const Items := preload("res://scripts/items.gd")
const Mats := preload("res://scripts/materials.gd")
const Settings := preload("res://scripts/settings.gd")
const MENU_SCENE := "res://scenes/menu.tscn"

const CAM_OFFSET := Vector3(0, 19, 12)
const MAX_ALIVE := 24
const START_MONEY := 500
## Todas las ganancias de Brasas se multiplican por esto (−12 % pedido por Leonardo, v0.4a3).
const MONEY_RATE := 0.88
## Multiplicador de velocidad de los enemigos por ronda (índice = ronda - 1); desde la 6, 100 %.
const SPEED_CURVE := [0.55, 0.65, 0.75, 0.85, 0.93, 1.0]
const REST_TIME := 10.0

var game: Node3D            # todo lo que se pausa
var world                   # world.gd
var player                  # player.gd
var camera: Camera3D
var hud                     # hud.gd
var touch                   # touch.gd (solo con controles táctiles)
var ink: ShaderMaterial     # pase de pantalla «dibujado»
var _tint := Color(1, 1, 1)

var wave := 0
var intermission := 6.0
var to_spawn := 0
var kills := 0
var score := 0              # Brasas ganadas en total
var money := START_MONEY    # Brasas disponibles
var game_over := false
var _spawn_cd := 0.0
var _hp_mult := 1.0
var _cam_pos := Vector3.ZERO
var boss = null             # jefe vivo (la barra del HUD lo lee)
## Jefe de cada mapa (ronda 10 y cada 10). El del mapa 1 llega en 0.4e.
const BOSSES := ["", "madre", "capataz"]
## Dificultad (Settings «dificultad»): vida y cantidad de criaturas, daño que recibe el jugador,
## velocidad de las criaturas y Brasas ganadas.
const DIFFS := {
	"facil": {"name": "Fácil", "hp": 0.7, "count": 0.75, "dmg": 0.6, "speed": 0.92, "money": 1.15},
	"normal": {"name": "Normal", "hp": 1.0, "count": 1.0, "dmg": 1.0, "speed": 1.0, "money": 1.0},
	"extremo": {"name": "Extremo", "hp": 1.5, "count": 1.3, "dmg": 1.5, "speed": 1.12, "money": 0.9},
}
## El botín del suelo desaparece al empezar la ronda `born + LOOT_LIFE` (venda de la ronda 1 → se va en la 3).
const LOOT_LIFE := 2
var diff: Dictionary = DIFFS["normal"]
## Aliados (v0.4c3/c4)
const ALLY_MAX := 5
const BEACON_PRICE := 4000
const BEACON_STEP := 1000
var allies: Array = []
var beacon_bought := 0
var _shop := ""             # tienda abierta: "armory" | "bench" | "armor" | "test" | ""
## Modo de prueba (se elige en el menú): inmortal, Brasas infinitas y panel para saltar rondas.
static var test_mode := false
const TEST_MONEY := 999999
var mud_spots: Array = []   # [posición, radio, segundos restantes, nodo] · fango de la Madre del pantano


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.load_all()
	diff = DIFFS.get(String(Settings.value("dificultad")), DIFFS["normal"])
	get_tree().paused = false
	randomize()
	_setup_input()

	game = Node3D.new()
	game.name = "Partida"
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(game)

	if Settings.is_mobile():
		# Teléfono: el 3D se dibuja al 75 % y se escala (la interfaz sigue nítida).
		get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		get_viewport().scaling_3d_scale = 0.75

	world = Node3D.new()
	world.set_script(WorldScript)
	game.add_child(world)
	world.build()

	player = CharacterBody3D.new()
	player.set_script(PlayerScript)
	game.add_child(player)
	player.global_position = Vector3(0, 0.1, 0)
	player.main = self
	world.flow_target = player

	camera = Camera3D.new()
	camera.fov = 50.0
	camera.far = 200.0
	add_child(camera)
	camera.current = true
	_cam_pos = player.global_position + CAM_OFFSET
	camera.global_position = _cam_pos
	camera.look_at(player.global_position, Vector3.UP)
	player.camera = camera
	_setup_ink()

	hud = CanvasLayer.new()
	hud.set_script(HudScript)
	add_child(hud)
	hud.player = player
	hud.main = self

	player.hurt.connect(func(_a: float) -> void: hud.flash_damage())
	player.player_died.connect(_on_player_died)
	player.message.connect(func(t: String) -> void: hud.toast(t))

	Sfx.loop_2d("wind", game, -6.0)
	Sfx.loop_2d("drone", game, -14.0)

	if Settings.touch_controls():
		touch = CanvasLayer.new()
		touch.set_script(TouchScript)
		touch.player = player   # antes de add_child: _ready() los necesita
		touch.main = self
		add_child(touch)
		hud.set_touch_layout()

	_initial_loot()
	if not Settings.touch_controls():
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
	hud.banner(["El bosque arde. Sobreviva a las hordas.", "La aldea se hunde. El agua frena a todos.",
		"Mina a oscuras. Encienda el generador."][WorldScript.map_id] + "\nDificultad: %s" % diff["name"], 4.0)
	hud.toast("Gane Brasas con cada impacto y baja. Abra zonas y compre armas con E.")
	if test_mode:
		hud.banner("MODO DE PRUEBA · F1 o PRUEBA abre el panel", 4.0)


# ------------------------------------------------------------------ entrada
func _add_action(action: String, keys: Array, mouse_button: int = 0) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)
	if mouse_button != 0:
		var mb := InputEventMouseButton.new()
		mb.button_index = mouse_button
		InputMap.action_add_event(action, mb)


func _setup_input() -> void:
	_add_action("move_forward", [KEY_W, KEY_UP])
	_add_action("move_back", [KEY_S, KEY_DOWN])
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("sprint", [KEY_SHIFT])
	_add_action("reload", [KEY_R])
	_add_action("interact", [KEY_E])
	_add_action("drop", [KEY_G])
	_add_action("inventory", [KEY_TAB])
	_add_action("pause", [KEY_ESCAPE])
	_add_action("restart", [KEY_ENTER, KEY_KP_ENTER])
	_add_action("skip_rest", [KEY_BACKSPACE])
	_add_action("quit", [KEY_Q])
	_add_action("test_menu", [KEY_F1])
	# Con controles táctiles el disparo va en la palanca derecha (el toque no debe disparar).
	_add_action("fire", [], 0 if Settings.touch_controls() else MOUSE_BUTTON_LEFT)
	for i in 5:
		_add_action("slot_%d" % (i + 1), [KEY_1 + i])


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		hud.toggle_inventory(true)
	elif event.is_action_released("inventory"):
		hud.toggle_inventory(false)
	if game_over:
		if event.is_action_pressed("restart"):
			_restart()
		return
	if test_mode and event.is_action_pressed("test_menu"):
		if _shop == "test":
			close_shop()
		elif _shop == "" and not get_tree().paused:
			open_shop("test")
		return
	if _shop != "" and event.is_action_pressed("pause"):
		close_shop()
		return
	if event.is_action_pressed("pause"):
		set_paused(not get_tree().paused)
	elif get_tree().paused and event.is_action_pressed("quit"):
		get_tree().quit()
	elif not get_tree().paused and event.is_action_pressed("skip_rest") and intermission > 0.5 and wave > 0:
		intermission = 0.5


func set_paused(p: bool) -> void:
	get_tree().paused = p
	hud.show_pause(p)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if p else Input.MOUSE_MODE_CONFINED_HIDDEN


func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func go_to_menu() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(MENU_SCENE)


# ------------------------------------------------------------------ Brasas
## Suma Brasas ganadas (aplica MONEY_RATE) y devuelve lo que se sumó de verdad.
func add_money(n: int) -> int:
	var got := maxi(int(round(n * MONEY_RATE * float(diff["money"]))), 1)
	money += got
	score += got
	hud.money_pop(got)
	return got


func try_buy(b: Dictionary) -> void:
	if game_over:
		return
	var price: int = b["price"]
	if b.has("used") and b["used"] == wave:
		hud.toast("Ya se usó en esta ronda; vuelva en la siguiente")
		return
	if b["type"] == "search":
		player.start_search(b)
		return
	if b.get("power", false) and not world.powered:
		Sfx.play("empty", null, -2.0, 0.0)
		hud.toast("Sin energía: encienda el generador (%s)" % world.generator_zone_name)
		return
	if b["type"] == "armory":
		open_shop("armory")
		return
	if b["type"] == "armor":
		open_shop("armor")
		return
	if b["type"] == "fence":
		var f: Dictionary = world.fence_state(b["fence"])
		if f["on"] > 0.0 or f["cd"] > 0.0:
			hud.toast("La cerca no está lista")
			return
		if money < price:
			_no_money(price)
			return
		money -= price
		hud.money_pop(-price)
		world.fence_on(b["fence"])
		hud.toast("Cerca eléctrica encendida %d s" % int(world.FENCE_ON))
		return
	if b["type"] == "core_box":
		if not world.all_open():
			hud.toast("Abra todas las zonas primero (%d/%d)" % [world.open_count(), world.zone_open.size()])
			return
		var owned: int = player.has_weapon(Items.CORE_WEAPON)
		var cprice: int = price / 2 if owned >= 0 else price
		if money < cprice:
			_no_money(cprice)
			return
		money -= cprice
		hud.money_pop(-cprice)
		if owned >= 0:
			player.refill_weapon(owned)
			hud.toast("Energía del Desintegrador recargada")
		else:
			player.give_weapon(Items.CORE_WEAPON)
			player.slots[player.selected]["rarity"] = 4
			player._refresh_gun()
			hud.banner("¡DESINTEGRADOR!", 2.5)
		Sfx.play("zap", null, 4.0, 0.0)
		return
	if b["type"] == "bench":
		open_shop("bench")
		return
	if b["type"] == "ally":
		var al = b["ally"]
		if not is_instance_valid(al):
			return
		if al.downed:
			player.start_search(b)
			return
		var it: Dictionary = player.current_item()
		var n: int = al.give(it)
		if n <= 0:
			hud.toast("%s no tiene sitio para eso" % al.role_name())
			return
		it["count"] -= n
		if it["count"] <= 0:
			player.slots[player.selected] = {}
			player._refresh_gun()
		Sfx.play("pickup", null, -3.0, 0.0)
		hud.toast("Le dio %d %s a %s" % [n, Items.item_name({"kind": "consumable", "id": it["id"]}).to_lower(), al.role_name()])
		return
	if b["type"] == "beacon":
		if allies.size() >= ALLY_MAX:
			hud.toast("Ya tiene el máximo de %d aliados" % ALLY_MAX)
			return
		var bp := BEACON_PRICE + BEACON_STEP * beacon_bought
		if money < bp:
			_no_money(bp)
			return
		money -= bp
		hud.money_pop(-bp)
		beacon_bought += 1
		spawn_ally("", b["pos"] + Vector3(1.0, 0, 1.0))
		return
	if b.get("power", false) and not world.powered:
		Sfx.play("empty", null, -2.0, 0.0)
		hud.toast("Sin energía: encienda el generador (%s)" % world.generator_zone_name)
		return
	if b["type"] == "bridge":
		if world.bridge_cut(b["bridge"]):
			hud.toast("El puente ya está cortado (se repara en la próxima ronda)")
			return
		if money < price:
			_no_money(price)
			return
		money -= price
		hud.money_pop(-price)
		world.cut_bridge(b["bridge"])
		Sfx.play("door", b["pos"], 0.0, 0.0)
		hud.toast("Puente cortado: las criaturas no cruzan en esta ronda")
		return
	if b["type"] == "generator":
		if money < price:
			_no_money(price)
			return
		money -= price
		hud.money_pop(-price)
		world.power_on()
		Sfx.play("door", b["pos"], 2.0, 0.0)
		hud.banner("Generador encendido: hay energía en todo el mapa", 3.0)
		return
	if b["type"] == "heal" and player.health >= player.max_health:
		hud.toast("Su salud ya está al máximo")
		return
	if b["type"] in ["trunk", "ammo", "heal"]:
		if money < price:
			_no_money(price)
			return
		if b["type"] == "ammo" and not player.refill_all():
			hud.toast("Munición completa")
			return
		money -= price
		hud.money_pop(-price)
		Sfx.play("buy", null, -2.0, 0.0)
		if b["type"] == "trunk":
			b["used"] = wave
			_drop(_random_loot(), b["pos"] + Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4)))
			hud.toast("Maletero abierto")
		elif b["type"] == "ammo":
			hud.toast("Munición recargada")
		else:
			b["used"] = wave
			player.health = player.max_health
			Sfx.play("heal", null, -2.0, 0.0)
			hud.toast("Salud restablecida")
		return
	if b["type"] == "door":
		if money < price:
			_no_money(price)
			return
		money -= price
		hud.money_pop(-price)
		world.open_zone(b["zone"])
		Sfx.play("door", b["pos"], 2.0, 0.0)
		hud.banner("Zona abierta: %s" % world.ZONES[b["zone"]]["name"], 2.5)
	elif b["type"] == "wall":
		var id: String = b["weapon"]
		var slot: int = player.has_weapon(id)
		if slot >= 0:
			price = price / 2
			var w: Dictionary = Items.wstats(player.slots[slot])
			if player.slots[slot]["mag"] >= w["mag"] and player.ammo[w["ammo"]] >= Items.AMMO_MAX:
				hud.toast("Munición completa")
				return
			if money < price:
				_no_money(price)
				return
			money -= price
			hud.money_pop(-price)
			player.refill_weapon(slot)
			Sfx.play("buy", null, -2.0, 0.0)
			hud.toast("Munición: %s" % w["name"])
		else:
			if money < price:
				_no_money(price)
				return
			money -= price
			hud.money_pop(-price)
			player.give_weapon(id)
			Sfx.play("buy", null, -2.0, 0.0)
			hud.toast("Comprado: %s" % Items.WEAPONS[id]["name"])


## Caja registrada: Brasas o munición. Se repone en la ronda siguiente.
func finish_search(b: Dictionary) -> void:
	if b["type"] == "ally":
		if is_instance_valid(b["ally"]):
			b["ally"].revive()
		return
	b["used"] = wave
	Sfx.play("pickup", null, -3.0, 0.0)
	if randf() < 0.6:
		var n := add_money(randi_range(2, 6) * 10)
		hud.toast("Encontró %d Brasas" % n)
	else:
		_drop(_random_ammo(), b["pos"] + Vector3(0.8, 0, 0.8))
		hud.toast("Encontró munición")


func _no_money(price: int) -> void:
	Sfx.play("empty", null, -2.0, 0.0)
	hud.toast("Faltan %d Brasas" % (price - money))


## Precio que se muestra en el aviso de compra (la munición cuesta la mitad).
func buy_label(b: Dictionary) -> String:
	var used: bool = b.has("used") and b["used"] == wave
	if b["type"] == "generator":
		return "[E] Encender el generador · %d Brasas" % b["price"]
	if b.get("power", false) and not world.powered and b["type"] != "generator":
		return "Sin energía · encienda el generador (%s)" % world.generator_zone_name
	if b["type"] == "armory":
		return "[E] Mesa de armero: mejorar el arma en la mano"
	if b["type"] == "armor":
		return "[E] Mesa de armaduras: mejoras del personaje"
	if b["type"] == "fence":
		var f: Dictionary = world.fence_state(b["fence"])
		if f["on"] > 0.0:
			return "Cerca eléctrica encendida (%d s)" % ceili(f["on"])
		if f["cd"] > 0.0:
			return "Cerca eléctrica recargando (%d s)" % ceili(f["cd"])
		return "[E] Encender la cerca eléctrica %d s · %d Brasas" % [int(world.FENCE_ON), b["price"]]
	if b["type"] == "core_box":
		if not world.all_open():
			return "Cofre del núcleo · abra todas las zonas (%d/%d)" % [world.open_count(), world.zone_open.size()]
		if player.has_weapon(Items.CORE_WEAPON) >= 0:
			return "[E] Recargar el Desintegrador · %d Brasas" % (int(b["price"]) / 2)
		return "[E] Cofre del núcleo: Desintegrador · %d Brasas" % b["price"]
	if b["type"] == "bench":
		return "[E] Munición especial para el arma en la mano"
	if b["type"] == "beacon":
		if allies.size() >= ALLY_MAX:
			return "Baliza de refuerzo · máximo de %d aliados" % ALLY_MAX
		return "[E] Llamar a un aliado · %d Brasas  (%d/%d)" % [BEACON_PRICE + BEACON_STEP * beacon_bought, allies.size(), ALLY_MAX]
	if b["type"] == "ally":
		var al = b["ally"]
		if not is_instance_valid(al):
			return ""
		if al.downed:
			return "[E] Levantar a %s (mantenga cerca 3 s)" % al.role_name()
		return "[E] Dar %s a %s" % [Items.item_name(player.current_item()), al.role_name()]
	if b["type"] == "bridge":
		return "Puente cortado (se repara en la próxima ronda)" if world.bridge_cut(b["bridge"]) else "[E] Cortar el puente · %d Brasas" % b["price"]
	if b.get("power", false) and not world.powered:
		return "Sin energía · encienda el generador"
	match b["type"]:
		"search":
			return "Caja registrada (se repone en la próxima ronda)" if used else "[E] Registrar caja"
		"trunk":
			return "Maletero vacío (próxima ronda)" if used else "[E] Abrir maletero · 250 Brasas"
		"ammo":
			return "[E] Cajón de munición (todas sus armas) · 600 Brasas"
		"heal":
			return "Curación agotada (próxima ronda)" if used else "[E] Curación completa · 500 Brasas"
	if b["type"] == "door":
		return "[E] Abrir %s · %d Brasas" % [world.ZONES[b["zone"]]["name"], b["price"]]
	var w: Dictionary = Items.WEAPONS[b["weapon"]]
	if player.has_weapon(b["weapon"]) >= 0:
		return "[E] Munición de %s · %d Brasas" % [w["name"], int(b["price"]) / 2]
	return "[E] Comprar %s · %d Brasas" % [w["name"], b["price"]]


# ------------------------------------------------------------------ ciclo
func _process(delta: float) -> void:
	if test_mode:
		money = TEST_MONEY
	if get_tree().paused:
		return
	_update_camera(delta)
	if game_over:
		return
	_update_waves(delta)
	_update_mud(delta)


func _update_camera(delta: float) -> void:
	var focus: Vector3 = player.global_position.lerp(player.aim_point, 0.22)
	focus.y = 0.0
	_cam_pos = _cam_pos.lerp(focus + CAM_OFFSET, clampf(delta * 6.0, 0.0, 1.0))
	var shake: float = player.take_shake()
	var off := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * shake * 0.6
	camera.global_position = _cam_pos + off
	RenderingServer.global_shader_parameter_set("player_pos", player.global_position)
	# Tinte de la zona en la que está el jugador (transición suave).
	var z: int = world.zone_of(player.global_position)
	if z >= 0 and ink != null:
		_tint = _tint.lerp(world.ZONE_TINTS[z], clampf(delta * 1.5, 0.0, 1.0))
		ink.set_shader_parameter("tint", _tint)
	camera.look_at(_cam_pos - CAM_OFFSET + off * 0.5, Vector3.UP)


## Pase de pantalla «dibujado»: un cuadro a pantalla completa delante de la cámara.
## render_priority muy baja: el fuego, las partículas y los carteles se dibujan encima.
func _setup_ink() -> void:
	ink = ShaderMaterial.new()
	ink.shader = InkShader
	ink.render_priority = -100
	if Settings.is_mobile():
		ink.set_shader_parameter("thickness", 1.8)
	var quad := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(2, 2)
	quad.mesh = qm
	quad.material_override = ink
	quad.extra_cull_margin = 16384.0
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	quad.name = "PaseTinta"
	camera.add_child(quad)
	quad.position = Vector3(0, 0, -1)


func remaining() -> int:
	return to_spawn + get_tree().get_nodes_in_group("enemies").size()


func _update_waves(delta: float) -> void:
	if intermission > 0.0:
		intermission -= delta
		if intermission <= 0.0:
			_start_wave()
		return
	if to_spawn > 0:
		_spawn_cd -= delta
		if _spawn_cd <= 0.0 and get_tree().get_nodes_in_group("enemies").size() < MAX_ALIVE:
			_spawn_cd = maxf(0.25, 0.9 - wave * 0.05)
			_spawn_enemy()
	elif get_tree().get_nodes_in_group("enemies").is_empty():
		_wave_cleared()


func _start_wave() -> void:
	wave += 1
	to_spawn = maxi(int(round(enemies_for_round(wave) * float(diff["count"]))), 3)
	_hp_mult = hp_mult_for_round(wave) * float(diff["hp"])
	world.restore_bridges()
	_expire_loot()
	var bk: String = BOSSES[world.map_id]
	if bk != "" and wave % 10 == 0:
		to_spawn = to_spawn / 2
		boss = _make_enemy(bk, _spawn_pos())
		hud.banner("RONDA %d · ¡%s!" % [wave, boss.boss_name], 3.5)
		Sfx.play("wave_start", null, 2.0, 0.0)
		return
	hud.banner("RONDA %d" % wave, 2.5)
	Sfx.play("wave_start", null, -2.0, 0.0)


func _wave_cleared() -> void:
	intermission = REST_TIME
	var bonus := add_money(wave * 50)
	hud.banner("Ronda %d superada  ·  +%d Brasas" % [wave, bonus], 2.5)
	Sfx.play("wave_clear", null, -3.0, 0.0)
	_spawn_loot(5 + wave)


static func enemies_for_round(n: int) -> int:
	if n <= 10:
		return 6 + 3 * n
	return mini(36 + 5 * (n - 10), 120)


static func hp_mult_for_round(n: int) -> float:
	if n <= 9:
		return 1.0 + (n - 1) * 0.12
	return (1.0 + 8 * 0.12) * pow(1.08, n - 9)


static func speed_mult_for_round(n: int) -> float:
	return SPEED_CURVE[clampi(n - 1, 0, SPEED_CURVE.size() - 1)]


func _spawn_enemy() -> void:
	var kind := "hueco"
	var r := randf()
	if wave >= 6 and r < 0.06 + 0.01 * wave:
		kind = "coloso"
	elif wave >= 3 and r < 0.38:
		kind = "brasa"
	elif world.map_id == 1 and wave >= 2 and r < 0.72:
		kind = "ahogado"      # mapa 2: el agua no lo frena
	elif world.map_id == 2 and wave >= 2 and r < 0.6:
		kind = "carbonero"    # mapa 3: corre y estalla
	_make_enemy(kind, _spawn_pos())
	to_spawn -= 1


## Punto de aparición: solo en zonas abiertas y, si se puede, a más de 15 m del jugador.
func _spawn_pos() -> Vector3:
	var open_pts: Array[Vector3] = []
	var far_pts: Array[Vector3] = []
	for i in world.spawn_points.size():
		if not world.zone_open[world.spawn_zones[i]]:
			continue
		var sp: Vector3 = world.spawn_points[i]
		open_pts.append(sp)
		if sp.distance_to(player.global_position) > 15.0:
			far_pts.append(sp)
	var pts: Array[Vector3] = far_pts if not far_pts.is_empty() else open_pts
	var pos: Vector3 = pts[randi() % pts.size()]
	# Un poco de dispersión, pero nunca dentro del bosque ni de un objeto.
	var jit := pos + Vector3(randf_range(-1.2, 1.2), 0.0, randf_range(-1.2, 1.2))
	if world.passable(world.cell_of(jit)) and world._edge_depth_inside(world.cell_of(jit)) == 2:
		pos = jit
	pos.y = 0.2
	return pos


func _make_enemy(kind: String, pos: Vector3):
	var e = CharacterBody3D.new()
	e.set_script(EnemyScript)
	game.add_child(e)
	e.global_position = pos
	e.main = self
	e.setup(kind, player, _hp_mult, speed_mult_for_round(wave) * float(diff["speed"]), world)
	e.died.connect(_on_enemy_died)
	return e


## Refuerzos de un jefe: `count` criaturas en celdas libres alrededor de `pos`.
func summon_near(pos: Vector3, kind: String, count: int) -> void:
	if get_tree().get_nodes_in_group("enemies").size() >= MAX_ALIVE + 6:
		return
	for i in count:
		var a := TAU * float(i) / float(count) + randf() * 0.5
		var p := pos + Vector3(cos(a), 0, sin(a)) * 3.5
		if not world.passable(world.cell_of(p)):
			p = pos
		p.y = 0.2
		_make_enemy(kind, p)


func _on_enemy_died(e: Node3D) -> void:
	kills += 1
	if e.get("is_boss") == true:
		var got := add_money(500)
		hud.banner("¡%s derrotado!  ·  +%d Brasas" % [e.boss_name, got], 3.5)
		for i in 3:
			_drop(_random_ammo(), e.global_position + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5)))
		_drop(_random_consumable(), e.global_position)
		var wpn := _random_weapon(Items.MICRO_WEAPONS)
		wpn["rarity"] = maxi(int(wpn["rarity"]), 2)
		_drop(wpn, e.global_position + Vector3(1.2, 0, 0))
		boss = null
		var al = spawn_ally("", player.global_position + Vector3(1.5, 0, 1.5))
		if al != null:
			hud.toast("Un aliado se une: %s (%s)" % [al.role_name(), AllyScript.ROLES[al.role]["desc"]])
		return
	if e.get("exploded") == true:
		return   # el carbonero estalló solo: no paga
	add_money(60)
	if e.get("last_crit") == true:
		add_money(20)   # baja con golpe crítico
	# Las armas ya no salen de los enemigos: se compran (pared y, en 0.4c, Relicario).
	var r := randf()
	if r < 0.30:
		_drop(_random_ammo(), e.global_position)
	elif r < 0.40:
		_drop(_random_consumable(), e.global_position)


func _on_player_died() -> void:
	game_over = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.show_end(["HA CAÍDO EN EL BOSQUE", "HA CAÍDO EN LA ALDEA", "HA CAÍDO EN LA MINA"][world.map_id] + "\n\nDificultad: %s\nRonda alcanzada: %d\nBajas: %d\nBrasas ganadas: %d" % [diff["name"], wave, kills, score])


# ------------------------------------------------------------------ botín
func _drop(item: Dictionary, pos: Vector3) -> Area3D:
	var pk = Area3D.new()
	pk.set_script(PickupScript)
	game.add_child(pk)
	pk.global_position = Vector3(pos.x, 0.0, pos.z)
	pk.setup(item)
	pk.born = maxi(wave, 1)
	return pk


func _random_ammo() -> Dictionary:
	var r := randf()
	if r < 0.4:
		return {"kind": "ammo", "id": "ligera", "count": 30}
	if r < 0.75:
		return {"kind": "ammo", "id": "media", "count": 20}
	return {"kind": "ammo", "id": "cartuchos", "count": 6}


func _random_consumable() -> Dictionary:
	var r := randf()
	if r < 0.4:
		return Items.consumable_item("venda", 5)
	if r < 0.68:
		return Items.consumable_item("pocion_peq", 3)
	if r < 0.85:
		return Items.consumable_item("botiquin", 1)
	return Items.consumable_item("pocion", 1)


func _random_weapon(ids: Array = Items.WEAPONS.keys()) -> Dictionary:
	var id: String = ids[randi() % ids.size()]
	var roll := randf() + wave * 0.04
	var rarity := 0
	if roll > 1.15:
		rarity = 4
	elif roll > 0.95:
		rarity = 3
	elif roll > 0.75:
		rarity = 2
	elif roll > 0.45:
		rarity = 1
	return Items.weapon_item(id, rarity)


func _random_loot() -> Dictionary:
	if randf() < 0.55:
		return _random_ammo()
	return _random_consumable()


func _spawn_loot(count: int) -> void:
	var pts: Array = world.loot_points.duplicate()
	pts.shuffle()
	var placed := 0
	for p in pts:
		if placed >= count:
			break
		if not world.is_open_at(p):
			continue
		var taken := false
		for pk in get_tree().get_nodes_in_group("pickups"):
			if (pk as Node3D).global_position.distance_to(p) < 1.5:
				taken = true
				break
		if taken:
			continue
		_drop(_random_loot(), p)
		placed += 1


func _initial_loot() -> void:
	_drop(Items.consumable_item("pocion_peq", 3), Vector3(0, 0, 4))
	_spawn_loot(8)


## Al empezar cada ronda: retira el botín de hace LOOT_LIFE rondas y hace parpadear el que se irá en la siguiente.
func _expire_loot() -> void:
	for pk in get_tree().get_nodes_in_group("pickups"):
		var age: int = wave - int(pk.get("born"))
		if age >= LOOT_LIFE:
			pk.vanish()
		elif age == LOOT_LIFE - 1:
			pk.expiring = true


func diff_value(key: String) -> float:
	return float(diff.get(key, 1.0))


# ------------------------------------------------------------------ aliados (v0.4c3/c4)
## Crea un aliado. Sin `role`, elige al azar entre los papeles que aún no tiene (si ya tiene
## todos, cualquiera). Devuelve null si ya hay ALLY_MAX.
func spawn_ally(role: String, pos: Vector3):
	if allies.size() >= ALLY_MAX:
		hud.toast("Máximo de %d aliados" % ALLY_MAX)
		return null
	if role == "":
		var have: Array = []
		for a in allies:
			have.append(a.role)
		var free: Array = []
		for r in AllyScript.ROLES:
			if not have.has(r):
				free.append(r)
		if free.is_empty():
			free = AllyScript.ROLES.keys()
		role = free[randi() % free.size()]
	if not world.passable(world.cell_of(pos)):
		pos = player.global_position
	var al = CharacterBody3D.new()
	al.set_script(AllyScript)
	game.add_child(al)
	al.global_position = Vector3(pos.x, 0.2, pos.z)
	al.setup(role, self, player, world)
	allies.append(al)
	Sfx.play("wave_clear", null, -4.0, 0.0)
	Mats.burst(game, al.global_position + Vector3(0, 1, 0), AllyScript.ROLES[role]["color"], 30, 5.0, 0.25)
	hud.banner("Aliado: %s" % al.role_name(), 2.5)
	return al


# ------------------------------------------------------------------ tiendas (v0.4c1/c2)
## Abre la mesa de armero o el banco de munición especial. La partida se pausa mientras tanto.
func open_shop(kind: String) -> void:
	_shop = kind
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	refresh_shop()


func close_shop() -> void:
	_shop = ""
	hud.hide_shop()
	get_tree().paused = false
	if not Settings.touch_controls():
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN


func refresh_shop() -> void:
	var it: Dictionary = player.current_weapon()
	var rows: Array = []
	var title := "Mesa de armero" if _shop == "armory" else "Munición especial"
	var sub := "Lleve un arma en la mano (elija su ranura) para mejorarla."
	if not it.is_empty():
		var wn: String = Items.WEAPONS[it["id"]]["name"]
		sub = "%s · nivel %d%s" % [wn, Items.weapon_level(it), (" · " + Items.SPECIALS[it["special"]]["name"]) if it.get("special", "") != "" else ""]
		if _shop == "armory":
			for k in Items.MODS:
				var md: Dictionary = Items.MODS[k]
				var lv := Items.mod_level(it, k)
				var mx: int = (md["prices"] as Array).size()
				var price: int = md["prices"][lv] if lv < mx else 0
				rows.append({"text": "%s · %d/%d\n%s" % [md["name"], lv, mx, md["desc"]], "button": ("%d Brasas" % price) if lv < mx else "Máximo",
					"enabled": lv < mx and money >= price, "cb": buy_mod.bind(k)})
		else:
			for k in Items.SPECIALS:
				var sp: Dictionary = Items.SPECIALS[k]
				var cur: bool = it.get("special", "") == k
				rows.append({"text": "%s\n%s" % [sp["name"], sp["desc"]], "button": "Cargada" if cur else ("%d Brasas" % sp["price"]),
					"enabled": not cur and money >= int(sp["price"]), "cb": buy_special.bind(k), "color": sp["color"]})
	if _shop == "armor":
		title = "Mesa de armaduras"
		sub = "Vida %d · escudo %d" % [int(player.max_health), int(player.max_shield)]
		rows.clear()
		for k in Items.ARMOR:
			var ad: Dictionary = Items.ARMOR[k]
			var alv: int = player.armor_level(k)
			var amx: int = (ad["prices"] as Array).size()
			var ap: int = ad["prices"][alv] if alv < amx else 0
			rows.append({"text": "%s · %d/%d\n%s" % [ad["name"], alv, amx, ad["desc"]], "button": ("%d Brasas" % ap) if alv < amx else "Máximo",
				"enabled": alv < amx and money >= ap, "cb": buy_armor.bind(k)})
	if _shop == "test":
		hud.show_shop("Modo de prueba", "Inmortal · Brasas infinitas · F1 o PRUEBA abre este panel", _test_rows(), true)
		return
	hud.show_shop(title, sub + "   ·   Brasas: %d" % money, rows)


func buy_armor(key: String) -> void:
	var alv: int = player.armor_level(key)
	var prices: Array = Items.ARMOR[key]["prices"]
	if alv >= prices.size() or money < int(prices[alv]):
		return
	money -= int(prices[alv])
	hud.money_pop(-int(prices[alv]))
	player.add_armor(key)
	Sfx.play("shield", null, -2.0, 0.0)
	refresh_shop()


# ------------------------------------------------------------------ modo de prueba (v0.4d)
func _test_rows() -> Array:
	var r: Array = []
	var acts := [
		["Saltar esta ronda", func() -> void: _test_skip(0)],
		["Avanzar 5 rondas", func() -> void: _test_skip(5)],
		["Ir a la ronda del jefe", func() -> void: _test_skip(maxi(9 - wave, 0))],
		["Aparecer jefe aquí", _test_boss],
		["Abrir todas las zonas", func() -> void:
			for k in world.ZONES.size():
				world.open_zone(k)],
		["Encender la energía", func() -> void: world.power_on()],
		["Llamar un aliado", func() -> void: spawn_ally("", player.global_position + Vector3(1.5, 0, 1.5))],
		["Munición llena", func() -> void:
			for k in player.ammo:
				player.ammo[k] = Items.AMMO_MAX
			player.refill_all()],
		["Dar el Desintegrador", func() -> void:
			player.give_weapon(Items.CORE_WEAPON)
			player.ammo["energia"] = Items.AMMO_MAX],
		["Matar a las criaturas", func() -> void:
			for e in get_tree().get_nodes_in_group("enemies"):
				e.take_damage(1e9, e.global_position)],
	]
	for a in acts:
		r.append({"text": "", "button": a[0], "enabled": true, "cb": (func(cb: Callable) -> void:
			cb.call()
			Sfx.play("buy", null, -4.0, 0.0)
			hud.toast(a[0])).bind(a[1])})
	return r


## Termina la ronda actual (y salta `extra` rondas más): la siguiente empieza en 1 s.
func _test_skip(extra: int) -> void:
	to_spawn = 0
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	boss = null
	wave += extra
	intermission = 1.0
	close_shop()


func _test_boss() -> void:
	var bk: String = BOSSES[world.map_id]
	if bk == "":
		bk = "madre"
	var a := randf() * TAU
	boss = _make_enemy(bk, player.global_position + Vector3(cos(a), 0, sin(a)) * 12.0)
	if not world.passable(world.cell_of(boss.global_position)):
		boss.global_position = _spawn_pos()
	close_shop()


func buy_mod(key: String) -> void:
	var it: Dictionary = player.current_weapon()
	if it.is_empty():
		return
	var lv := Items.mod_level(it, key)
	var prices: Array = Items.MODS[key]["prices"]
	if lv >= prices.size() or money < int(prices[lv]):
		return
	money -= int(prices[lv])
	hud.money_pop(-int(prices[lv]))
	if not it.has("mods"):
		it["mods"] = {}
	it["mods"][key] = lv + 1
	Sfx.play("buy", null, -2.0, 0.0)
	refresh_shop()


func buy_special(key: String) -> void:
	var it: Dictionary = player.current_weapon()
	if it.is_empty():
		return
	var price: int = Items.SPECIALS[key]["price"]
	if money < price or it.get("special", "") == key:
		return
	money -= price
	hud.money_pop(-price)
	it["special"] = key
	Sfx.play("buy", null, -2.0, 0.0)
	refresh_shop()


# ------------------------------------------------------------------ fango (Madre del pantano)
## Lanza una bola de fango en parábola de `from` a `to`. Al caer daña (radio 2,6 m) y deja
## un charco 5 s que frena al jugador a la mitad.
func throw_mud(from: Vector3, to: Vector3) -> void:
	var ball := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.45
	sm.height = 0.9
	sm.radial_segments = 10
	sm.rings = 6
	ball.mesh = sm
	ball.material_override = _mud_mat()
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.add_child(ball)
	var a := from + Vector3(0, 3.0, 0)
	var b := Vector3(to.x, 0.3, to.z)
	ball.global_position = a
	var tw := ball.create_tween()
	tw.tween_method(func(t: float) -> void:
		if is_instance_valid(ball):
			ball.global_position = a.lerp(b, t) + Vector3(0, sin(t * PI) * 5.0, 0), 0.0, 1.0, 1.0)
	tw.tween_callback(func() -> void:
		_mud_land(b)
		ball.queue_free())
	# Sombra en el suelo: avisa dónde caerá.
	var mark := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 2.6
	cm.bottom_radius = 2.6
	cm.height = 0.03
	cm.radial_segments = 20
	mark.mesh = cm
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.albedo_color = Color(0.9, 0.5, 0.1, 0.3)
	mark.material_override = mm
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.add_child(mark)
	mark.global_position = Vector3(to.x, 0.06, to.z)
	var mt := mark.create_tween()
	mt.tween_interval(1.0)
	mt.tween_callback(mark.queue_free)


## v0.5a1: el Coloso lanza una roca en arco; aviso en el suelo; 20 de daño a menos de 1,8 m.
const ROCK_DAMAGE := 20.0
const ROCK_RADIUS := 1.8
var _rock_material: StandardMaterial3D


func throw_rock(from: Vector3, to: Vector3) -> void:
	if _rock_material == null:
		_rock_material = StandardMaterial3D.new()
		_rock_material.albedo_color = Color(0.3, 0.28, 0.26)
		_rock_material.roughness = 0.95
	var rock := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 0.8
	sm.radial_segments = 7
	sm.rings = 4
	rock.mesh = sm
	rock.material_override = _rock_material
	rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.add_child(rock)
	var a := from
	var b := Vector3(to.x, 0.3, to.z)
	rock.global_position = a
	var tw := rock.create_tween()
	tw.tween_method(func(t: float) -> void:
		if is_instance_valid(rock):
			rock.global_position = a.lerp(b, t) + Vector3(0, sin(t * PI) * 4.0, 0)
			rock.rotation = Vector3(t * 9.0, t * 5.0, 0), 0.0, 1.0, 1.1)
	tw.tween_callback(func() -> void:
		_rock_land(b)
		rock.queue_free())
	var mark := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = ROCK_RADIUS
	cm.bottom_radius = ROCK_RADIUS
	cm.height = 0.03
	cm.radial_segments = 18
	mark.mesh = cm
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.albedo_color = Color(1.0, 0.2, 0.1, 0.32)
	mark.material_override = mm
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.add_child(mark)
	mark.global_position = Vector3(to.x, 0.06, to.z)
	var mt := mark.create_tween()
	mt.tween_interval(1.1)
	mt.tween_callback(mark.queue_free)


func _rock_land(p: Vector3) -> void:
	Sfx.play("door", p, 3.0, 0.2)
	Mats.burst(game, p + Vector3(0, 0.4, 0), Color(0.35, 0.32, 0.3), 26, 6.0, 0.3, false)
	var victims: Array = [player]
	victims.append_array(allies)
	for v in victims:
		if is_instance_valid(v) and v.get("dead") != true:
			if Vector2(v.global_position.x - p.x, v.global_position.z - p.z).length() < ROCK_RADIUS:
				v.take_damage(ROCK_DAMAGE, p)


var _mud_material: StandardMaterial3D


func _mud_mat() -> StandardMaterial3D:
	if _mud_material == null:
		_mud_material = StandardMaterial3D.new()
		_mud_material.albedo_color = Color(0.09, 0.07, 0.04)
		_mud_material.roughness = 0.12
		_mud_material.metallic_specular = 0.8
	return _mud_material


func _mud_land(p: Vector3) -> void:
	Sfx.play("hit", p, 2.0, 0.2)
	Mats.burst(game, p + Vector3(0, 0.4, 0), Color(0.25, 0.18, 0.08), 24, 5.0, 0.3, false)
	if not player.dead and Vector2(player.global_position.x - p.x, player.global_position.z - p.z).length() < 2.6:
		player.take_damage(14.0, p)
	var puddle := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 2.6
	cm.bottom_radius = 2.8
	cm.height = 0.06
	cm.radial_segments = 20
	puddle.mesh = cm
	puddle.material_override = _mud_mat()
	puddle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.add_child(puddle)
	puddle.global_position = Vector3(p.x, 0.04, p.z)
	mud_spots.append([Vector3(p.x, 0, p.z), 2.7, 5.0, puddle])


func _update_mud(delta: float) -> void:
	for i in range(mud_spots.size() - 1, -1, -1):
		var m: Array = mud_spots[i]
		m[2] = float(m[2]) - delta
		if m[2] <= 0.0:
			if is_instance_valid(m[3]):
				var pd: Node3D = m[3]
				var tw := pd.create_tween()
				tw.tween_property(pd, "scale", Vector3(0.01, 1, 0.01), 0.5)
				tw.tween_callback(pd.queue_free)
			mud_spots.remove_at(i)


## Multiplicador de velocidad del jugador por el fango (×0,5 dentro de un charco).
func mud_factor(p: Vector3) -> float:
	for m in mud_spots:
		var c: Vector3 = m[0]
		if Vector2(p.x - c.x, p.z - c.z).length() < float(m[1]):
			return 0.5
	return 1.0


# ------------------------------------------------------------------ efectos
func damage_number(pos: Vector3, dmg: float, crit: bool = false) -> void:
	var l := Label3D.new()
	l.text = ("¡CRÍTICO! %d" % int(round(dmg))) if crit else str(int(round(dmg)))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = 48
	l.outline_size = 10
	l.modulate = Color(1.0, 0.9, 0.4) if dmg < 30.0 else Color(1.0, 0.45, 0.2)
	if crit:
		l.font_size = 72
		l.modulate = Color(1.0, 0.35, 0.05)
	l.pixel_size = 0.01
	game.add_child(l)
	l.global_position = pos + Vector3(randf_range(-0.3, 0.3), 0.6, randf_range(-0.3, 0.3))
	var tw := l.create_tween()
	tw.tween_property(l, "global_position:y", l.global_position.y + 1.4, 0.6).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.2)
	tw.tween_callback(l.queue_free)
