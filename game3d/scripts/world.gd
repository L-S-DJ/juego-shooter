extends Node3D
## Mapa 1 · Bosque tenebroso. Se construye por código al iniciar.
## v0.4a2: claros irregulares unidos por senderos curvos (ramificaciones), bosque cerrado
## entre ellos, puertas de pago, estructuras con compras y navegación por campo de flujo.
##
## Rejilla: celdas de CELL m sobre [-60, 60]. walk = transitable por trazado, blocked = ocupada
## por un objeto, cell_zone = zona de la celda. El campo de flujo se recalcula desde el jugador
## cada FLOW_EVERY s y los enemigos bajan por él (flow_dir).

const Mats := preload("res://scripts/materials.gd")
const Settings := preload("res://scripts/settings.gd")
const Items := preload("res://scripts/items.gd")

## Escala del trazado: 1,75 por lado ≈ 3 veces el área de v0.4a2 (las estructuras no cambian de tamaño).
const S := 1.75
const HALF := 105.0                   # 60 × S
const CELL := 1.5
const N := 140                        # celdas por lado (140 × 1,5 = 210 m)
const FLOW_EVERY := 0.2
const POND_POS := Vector3(40, 0, 2) * S
const POND_R := 6.5 * S
const FOREST_CHUNK := 35.0            # bloques del bosque (cada uno se recorta si no se ve)
## v0.4a7: senderos (pasillos) más anchos en los tres mapas.
const PATH_WIDEN := 1.4
## v0.4a7: micro secciones. Una por claro comprable, unida a él por un pasillo corto con puerta.
## Precio de la puerta de MICRO_PRICE_MIN a MICRO_PRICE_MAX, según lo cara que sea la zona de al lado.
const MICRO_R := 6.0                  # radio del claro (diseño)
const MICRO_GAP := 9.0                # largo del pasillo entre los dos claros (diseño)
const MICRO_PATH_W := 6.0             # ancho del pasillo (diseño, antes de PATH_WIDEN)
const MICRO_PRICE_MIN := 2000
const MICRO_PRICE_MAX := 10000
const MICRO_LIMIT := 52.0             # el centro no pasa de aquí (el borde del mapa está en 60)

## Mapa elegido en el menú (0 Bosque tenebroso, 1 Aldea anegada, 2 Minas de ceniza).
static var map_id := 0

## Zonas compradas con Brasas. La 0 es gratis.
const M1_ZONES := [
	{"name": "Claro inicial", "price": 0},
	{"name": "Sendero de troncos", "price": 750},
	{"name": "Campamento de leñadores", "price": 1000},
	{"name": "Orilla del estanque", "price": 1000},
	{"name": "Carretera vieja", "price": 1250},
	{"name": "Cabaña del leñador", "price": 1500},
	{"name": "Cementerio de raíces", "price": 1500},
	{"name": "Atajo del bosque", "price": 750},
]

## Claros: [centro, radio, zona] en unidades de diseño (se multiplican por S en `clearings`).
const M1_CLEARINGS := [
	[Vector2(0, 0), 13.0, 0],
	[Vector2(-27, 8), 6.0, 1],
	[Vector2(-44, -12), 12.0, 2],
	[Vector2(36, 0), 13.0, 3],
	[Vector2(50, -24), 8.0, 5],
	[Vector2(-2, 40), 14.0, 6],
]

## Senderos: [zona, ancho, puntos] en unidades de diseño (×S en `paths`). El orden importa: una celda toma la zona del primer
## elemento que la contiene (claros primero, luego senderos en este orden).
const M1_PATHS := [
	[1, 7.0, [Vector2(-12, 2), Vector2(-20, 7), Vector2(-27, 8), Vector2(-35, 2), Vector2(-40, -4)]],
	[3, 7.0, [Vector2(12, -1), Vector2(20, -5), Vector2(24, -3)]],
	[4, 11.0, [Vector2(-32, -41), Vector2(-10, -44), Vector2(10, -41), Vector2(30, -43), Vector2(42, -40)]],
	[4, 7.0, [Vector2(1, -12), Vector2(5, -24), Vector2(3, -34), Vector2(4, -41)]],
	[5, 6.0, [Vector2(42, -40), Vector2(47, -31)]],
	[6, 7.0, [Vector2(0, 12), Vector2(-5, 22), Vector2(-3, 28)]],
	[7, 6.0, [Vector2(-42, -22), Vector2(-38, -32), Vector2(-33, -37)]],
]

## Puertas: [sendero, desde el final, zona que abre]
const M1_GATES := [
	[0, false, 1], [0, true, 2], [1, false, 3], [3, false, 4],
	[4, false, 5], [5, false, 6], [6, false, 7], [6, true, 7],
]

## --- Mapa 2 · Aldea anegada (v0.4a5): agua que frena a todos, lluvia, casas sobre pilotes.
const M2_ZONES := [
	{"name": "Plaza de la aldea", "price": 0},
	{"name": "Arrozal inundado", "price": 750},
	{"name": "Molino anegado", "price": 1000},
	{"name": "Muelle de pescadores", "price": 1250},
	{"name": "Iglesia hundida", "price": 1500},
]
const M2_CLEARINGS := [
	[Vector2(0, 0), 13.0, 0],
	[Vector2(-37, -5), 11.0, 1],
	[Vector2(-5, -38), 12.0, 2],
	[Vector2(38, 5), 13.0, 3],
	[Vector2(6, 40), 13.0, 4],
]
const M2_PATHS := [
	[1, 7.0, [Vector2(-12, -1), Vector2(-20, -4), Vector2(-28, -5)]],
	[2, 7.0, [Vector2(-1, -12), Vector2(-4, -20), Vector2(-5, -28)]],
	[3, 7.0, [Vector2(12, 1), Vector2(20, 3), Vector2(27, 4)]],
	[4, 7.0, [Vector2(1, 12), Vector2(3, 20), Vector2(5, 29)]],
	[4, 6.0, [Vector2(36, 17), Vector2(30, 29), Vector2(17, 38)]],
	[2, 6.0, [Vector2(-37, -15), Vector2(-30, -27), Vector2(-16, -36)]],
]
const M2_GATES := [[0, false, 1], [1, false, 2], [2, false, 3], [3, false, 4], [4, false, 4], [5, false, 2]]
## Agua: [centro (diseño), radio (diseño), profunda]. La profunda bloquea; la poco honda frena (×0,6).
const M2_WATERS := [
	[Vector2(52, 5), 8.0, true],
	[Vector2(-37, -5), 8.0, false],
	[Vector2(-10, -40), 5.5, false],
	[Vector2(6, 45), 6.0, false],
	[Vector2(27, 31), 4.5, false],
	[Vector2(6, -5), 3.0, false],
]

## --- Mapa 3 · Minas de ceniza (v0.4a5): túneles entre roca, vagonetas y generador de luz.
const M3_ZONES := [
	{"name": "Boca de la mina", "price": 0},
	{"name": "Galería de vagonetas", "price": 750},
	{"name": "Sala del generador", "price": 1000},
	{"name": "Pozo de ceniza", "price": 1250},
	{"name": "Veta profunda", "price": 1500},
]
const M3_CLEARINGS := [
	[Vector2(0, 0), 12.0, 0],
	[Vector2(-38, 4), 10.0, 1],
	[Vector2(4, -36), 11.0, 2],
	[Vector2(38, -6), 12.0, 3],
	[Vector2(22, 36), 12.0, 4],
]
const M3_PATHS := [
	[1, 6.0, [Vector2(-11, 0), Vector2(-20, 3), Vector2(-29, 4)]],
	[2, 6.0, [Vector2(1, -11), Vector2(6, -20), Vector2(4, -26)]],
	[3, 6.0, [Vector2(11, -2), Vector2(20, -6), Vector2(27, -6)]],
	[4, 6.0, [Vector2(7, 8), Vector2(14, 19), Vector2(17, 26)]],
	[4, 5.5, [Vector2(40, 5), Vector2(38, 20), Vector2(31, 30)]],
	[2, 5.5, [Vector2(-38, -5), Vector2(-30, -22), Vector2(-14, -32), Vector2(-6, -35)]],
]
const M3_GATES := [[0, false, 1], [1, false, 2], [2, false, 3], [3, false, 4], [4, false, 4], [5, false, 2]]
const M3_PIT := Vector2(40, -8)

const MAP_TINTS := [
	[Color(1.0, 0.86, 0.62), Color(0.92, 0.95, 0.7), Color(1.0, 0.8, 0.55), Color(0.62, 0.82, 1.0),
		Color(0.85, 0.8, 0.75), Color(1.0, 0.75, 0.55), Color(0.65, 1.0, 0.75), Color(0.9, 0.9, 0.75)],
	[Color(0.8, 0.9, 1.0), Color(0.8, 1.0, 0.8), Color(0.85, 0.85, 1.0), Color(0.65, 0.85, 1.0), Color(0.75, 1.0, 0.9)],
	[Color(1.0, 0.9, 0.78), Color(0.95, 0.92, 0.85), Color(1.0, 0.97, 0.85), Color(1.0, 0.75, 0.6), Color(0.92, 0.82, 0.95)],
]
const MAP_SPAWNS := [[6, 3, 5, 5, 6, 3, 5, 2], [6, 4, 5, 5, 6], [6, 4, 5, 5, 6]]

## Datos del mapa activo (se copian de M1_/M2_/M3_ en _select_map).
var ZONES: Array = []
var CLEARINGS: Array = []
var PATHS: Array = []
var GATES: Array = []
var ZONE_TINTS: Array = []
var waters: Array = []                # [Vector3 centro, radio, profunda] ya escalados
var wet := PackedByteArray()          # celdas con agua poco honda (frena ×0,6)
var powered := true                   # mapa 3: el generador enciende luces, curación y munición
var _power_lights: Array[Light3D] = []
var _power_mats: Array[GeometryInstance3D] = []
var _follow: Array[Node3D] = []       # lluvia y ceniza: siguen al jugador
var _spinners: Array[Node3D] = []     # rueda del molino
var _env: Environment
var _bridge_list: Array[Dictionary] = []   # mapa 2: puentes que se pueden cortar
var spawn_want: Array = []                 # puntos de aparición por zona
## Micro secciones: {"zone", "center" (escalado), "dir" (del claro padre hacia ella), "weapon", "price"}
var micro: Array[Dictionary] = []
var armory_pos := Vector3.INF               # mesa de armero (v0.4c1)
var _mr := MICRO_R                         # radio de la micro sección que se está probando

var rng := RandomNumberGenerator.new()
var fire_lights: Array[OmniLight3D] = []
var fire_base: Array[float] = []
var fog_volumes: Array[FogVolume] = []
var fog_origins: Array[Vector3] = []
var loot_points: Array[Vector3] = []
var spawn_points: Array[Vector3] = []
var spawn_zones: Array[int] = []
var zone_open: Array[bool] = []
## Compras del mapa: {"type": "door"|"wall"|"trunk"|"ammo"|"heal"|"search", "pos", "price", ...}
var buyables: Array[Dictionary] = []
var gate_points: Array[Vector3] = []
var flow_target: Node3D = null        # el jugador (lo asigna main.gd)

var walk := PackedByteArray()
var blocked := PackedByteArray()
var cell_zone := PackedInt32Array()
var flow := PackedInt32Array()
var _gates: Dictionary = {}           # zona -> Array de StaticBody3D
var _flow_t := 0.0
var _t := 0.0
var _flicker := FastNoiseLite.new()
var _tree_xf: Array[Transform3D] = []
var _labels: Array[Label3D] = []      # carteles de precio: solo se ven cerca del jugador
var _label_t := 0.0
var _bush_xf: Array[Transform3D] = []
var clearings: Array = []             # CLEARINGS ya escalados
var paths: Array = []                 # PATHS ya escalados
var _flow_cell := -2                  # celda del jugador en el último cálculo del flujo
var _flow_dirty := true
var _enemies: Array = []              # caché de enemigos vivos (una consulta por cuadro)
var _enemies_frame := -1


func build() -> void:
	rng.seed = 20261213 + map_id * 101
	_flicker.frequency = 2.5
	_select_map()
	_scale_layout()
	_environment()
	_moon()
	_ground()
	_bounds()
	_layout()
	_boundary_collision()
	_gates_build()
	match map_id:
		0:
			_pond()
			_road_surface()
		1:
			_waters()
	_decorate()
	_decorate_micro()
	_armory_place()
	_power_setup()
	if map_id == 2:
		_rock_walls()
		_pit()
	else:
		_forest()
	if map_id == 0:
		_burning_trees(20)
	elif map_id == 2:
		_fire_barrels(16)
	_scatter_rocks_and_logs()
	if map_id != 2:
		_fog_volumes()   # en la mina la niebla densa a ras de suelo apagaba todo
	_clearing_lights()
	_ground_layout()
	_details()
	if map_id == 2:
		_supports()
	else:
		_lanterns()
	match map_id:
		0:
			_fireflies()
		2:
			_falling("ash")   # mapa 2: sin lluvia desde v0.4a7 (más FPS)
	_reachable_from_start()
	_spawns()
	_points()
	flow.fill(-1)
	if map_id == 2:
		_set_power(false)


func _select_map() -> void:
	map_id = clampi(map_id, 0, 2)
	match map_id:
		0:
			ZONES = M1_ZONES
			CLEARINGS = M1_CLEARINGS
			PATHS = M1_PATHS
			GATES = M1_GATES
		1:
			ZONES = M2_ZONES
			CLEARINGS = M2_CLEARINGS
			PATHS = M2_PATHS
			GATES = M2_GATES
		2:
			ZONES = M3_ZONES
			CLEARINGS = M3_CLEARINGS
			PATHS = M3_PATHS
			GATES = M3_GATES
	ZONES = ZONES.duplicate(true)
	CLEARINGS = CLEARINGS.duplicate(true)
	PATHS = PATHS.duplicate(true)
	GATES = GATES.duplicate(true)
	ZONE_TINTS = (MAP_TINTS[map_id] as Array).duplicate()
	spawn_want = (MAP_SPAWNS[map_id] as Array).duplicate()
	_add_micro_zones()
	zone_open.clear()
	for k in ZONES.size():
		zone_open.append(k == 0)
	powered = false   # v0.4d: los tres mapas empiezan sin energía
	_tune_materials()


## v0.4a7: busca, junto a cada claro comprable, un hueco en el bosque para una micro sección
## (claro pequeño + pasillo + puerta). Trabaja en unidades de diseño, antes de escalar.
func _add_micro_zones() -> void:
	micro.clear()
	var parents: Array = []
	for cl in CLEARINGS:
		if int(cl[2]) > 0:
			parents.append(cl)
	parents.sort_custom(func(a, b) -> bool: return int(ZONES[a[2]]["price"]) < int(ZONES[b[2]]["price"]))
	for cl in parents:
		var c: Vector2 = cl[0]
		var r: float = cl[1]
		var best_score := -INF
		var best_center := Vector2.ZERO
		var best_dir := Vector2.ZERO
		var best_ok := false
		var best_r := MICRO_R
		# Claro de 6 (o 4,5 si no cabe) y pasillo de 9, 14 o 19 de diseño; se prefiere lo más grande y corto.
		for mr in [MICRO_R, MICRO_R * 0.75]:
			if best_ok:
				break
			_mr = mr
			for gap in [MICRO_GAP, MICRO_GAP + 5.0, MICRO_GAP + 10.0]:
				for ai in 48:
					var ang := TAU * float(ai) / 48.0
					var d := Vector2(cos(ang), sin(ang))
					var center: Vector2 = c + d * (r + gap + mr)
					if absf(center.x) > MICRO_LIMIT or absf(center.y) > MICRO_LIMIT:
						continue
					var sc := _micro_clearance(center, c, d, r, int(cl[2]))
					if sc < 0.0:
						continue
					sc -= (gap - MICRO_GAP) * 0.5
					if not best_ok or sc > best_score:
						best_ok = true
						best_score = sc
						best_center = center
						best_dir = d
						best_r = mr
		if not best_ok:
			continue
		# Se añade ya, para que la siguiente micro sección no lo pise.
		var k := ZONES.size()
		CLEARINGS.append([best_center, best_r, k])
		PATHS.append([k, MICRO_PATH_W, [c + best_dir * (r - 1.0), best_center - best_dir * (best_r - 1.0)]])
		GATES.append([PATHS.size() - 1, false, k])
		ZONES.append({"name": "Anexo: %s" % ZONES[cl[2]]["name"], "price": 0, "micro": true})
		ZONE_TINTS.append(ZONE_TINTS[cl[2]])
		spawn_want.append(2)
		micro.append({"zone": k, "center": Vector3(best_center.x * S, 0, best_center.y * S),
			"dir": Vector3(best_dir.x, 0, best_dir.y), "r": best_r * S})
	# Precios de MICRO_PRICE_MIN a MICRO_PRICE_MAX (de 500 en 500) y arma de cada una.
	var n := micro.size()
	for i in n:
		var t := float(i) / float(maxi(n - 1, 1))
		var price := int(round(lerpf(MICRO_PRICE_MIN, MICRO_PRICE_MAX, t) / 500.0)) * 500
		ZONES[micro[i]["zone"]]["price"] = price
		var wi := int(round(t * float(Items.MICRO_WEAPONS.size() - 1)))
		micro[i]["weapon"] = Items.MICRO_WEAPONS[wi]
		micro[i]["price"] = price


## Margen libre (diseño) de una micro sección candidata; negativo si choca con algo.
func _micro_clearance(center: Vector2, parent_c: Vector2, d: Vector2, parent_r: float, parent_z: int) -> float:
	var worst := INF
	for cl in CLEARINGS:
		var cc: Vector2 = cl[0]
		worst = minf(worst, center.distance_to(cc) - float(cl[1]) - _mr - 3.0)
	for pa in PATHS:
		worst = minf(worst, _dist_poly(center, pa[2]) - float(pa[1]) * PATH_WIDEN * 0.5 - _mr - 3.0)
	# El pasillo no puede tocar otros claros ni senderos (empieza un poco fuera del claro padre).
	var a := parent_c + d * (parent_r + 2.0)
	var b := center - d * _mr
	for si in 6:
		var q := a.lerp(b, float(si) / 5.0)
		for cl in CLEARINGS:
			if (cl[0] as Vector2) == parent_c:
				continue
			worst = minf(worst, q.distance_to(cl[0]) - float(cl[1]) - MICRO_PATH_W * PATH_WIDEN * 0.5 - 2.5)
		for pa in PATHS:
			if int(pa[0]) == parent_z and si == 0:
				continue   # el arranque del pasillo puede tocar los senderos de su propia zona
			worst = minf(worst, _dist_poly(q, pa[2]) - float(pa[1]) * PATH_WIDEN * 0.5 - MICRO_PATH_W * PATH_WIDEN * 0.5 - 2.5)
	if map_id == 1:
		for wt in M2_WATERS:
			worst = minf(worst, center.distance_to(wt[0]) - float(wt[1]) - _mr - 2.0)
	if map_id == 0:
		var pond := Vector2(POND_POS.x, POND_POS.z) / S
		worst = minf(worst, center.distance_to(pond) - POND_R / S - _mr - 2.0)
	return worst


## Contenido de cada micro sección: tablón con un arma nueva, caja para registrar y farol;
## las más caras traen también cajón de munición (desde 6000) y curación (desde 9000).
func _decorate_micro() -> void:
	for m in micro:
		var c: Vector3 = m["center"]
		var R: float = m["r"]
		var d: Vector3 = m["dir"]
		var side := d.cross(Vector3.UP)
		var wpos := c + d * (R * 0.55)
		var weapon: String = m["weapon"]
		_weapon_board(wpos, atan2(-d.x, -d.z), weapon, Items.MICRO_WEAPON_PRICES[weapon], true)
		if int(m["price"]) >= 7000 and weapon != "lmg":
			# Las caras traen además la ametralladora (así todas las armas nuevas están a la venta).
			_weapon_board(wpos + side * (R * 0.45), atan2(-d.x, -d.z), "lmg", Items.MICRO_WEAPON_PRICES["lmg"], true)
		_search_crate(c + side * (R * 0.5))
		if int(m["price"]) >= 6000:
			var ap := c - side * (R * 0.5)
			_ammo_crate(ap, _face(ap, c))
		if int(m["price"]) >= 9000:
			var hp := c - d * (R * 0.1) - side * (R * 0.1)
			_heal_station(hp, _face(hp, c - d * 5.0))
		if int(m["price"]) >= 6000:
			# v0.4c2: banco de munición especial
			var bp := wpos - side * (R * 0.45)
			_special_bench(bp, atan2(-d.x, -d.z))
		if int(m["price"]) >= 7500:
			# v0.4c4: baliza para comprar aliados
			_beacon(c - d * (R * 0.1) + side * (R * 0.22))
		var r := _root(c, 0.0)
		_lamp(r, Vector3(0, 3.0, 0), 1.6, 9.0)


# ------------------------------------------------------------------ v0.4d · energía, cercas, cofre y armaduras
## Zona del generador en cada mapa (el del mapa 3 ya existía en la Sala del generador).
const GEN_ZONE := [2, 2, 2]
const FENCE_PRICE := 750
const FENCE_ON := 25.0
const FENCE_CD := 30.0
var generator_zone_name := ""
var fences: Array[Dictionary] = []
var _fence_tick := 0.0


## Hueco libre en el claro de la zona `z` (anillos alrededor del centro). Vector3.INF si no hay.
func _free_spot(z: int, r_need: float, rings: Array = [0.5, 0.65, 0.35, 0.2], phase: float = 0.4) -> Vector3:
	for cl in clearings:
		if int(cl[2]) != z:
			continue
		var c: Vector2 = cl[0]
		var r: float = cl[1]
		for ring in rings:
			for i in 16:
				var a := TAU * float(i) / 16.0 + phase
				var pos := Vector3(c.x + cos(a) * r * ring, 0, c.y + sin(a) * r * ring)
				if (z != 0 or pos.length() > 6.0) and _free_at(pos, r_need):
					return pos
	return Vector3.INF


func _zone_center(z: int) -> Vector3:
	for cl in clearings:
		if int(cl[2]) == z:
			return Vector3((cl[0] as Vector2).x, 0, (cl[0] as Vector2).y)
	return Vector3.ZERO


## Pone generador (mapas 1 y 2), mesa de armaduras, Cofre del núcleo y cercas; marca qué necesita energía.
func _power_setup() -> void:
	var gz: int = GEN_ZONE[map_id]
	generator_zone_name = ZONES[gz]["name"]
	if map_id != 2:
		var gp := _free_spot(gz, 2.8)
		if gp != Vector3.INF:
			_generator(gp, _face(gp, _zone_center(gz)))
	var ap := _free_spot(gz, 2.2, [0.45, 0.6, 0.3], 2.0)
	if ap != Vector3.INF:
		_armor_table(ap, _face(ap, _zone_center(gz)))
	var cp := _free_spot(0, 2.0, [0.6, 0.45, 0.75], 3.3)
	if cp != Vector3.INF:
		_core_box(cp, _face(cp, Vector3.ZERO))
	_fences_build()
	# Armas de pared fuera de la zona inicial: solo con energía (como en los modos zombis).
	for b in buyables:
		if b["type"] == "wall" and zone_of(b["pos"]) != 0:
			b["power"] = true
	_refresh_power_labels()


## Carteles: «(requiere energía)» mientras el mapa esté apagado.
func _refresh_power_labels() -> void:
	for b in buyables:
		if not b.get("power", false) or not b.has("label"):
			continue
		var l: Label3D = b["label"]
		if not is_instance_valid(l):
			continue
		if not b.has("base_text"):
			b["base_text"] = l.text
		l.text = b["base_text"] if powered else (b["base_text"] + "\n(requiere energía)")
		l.modulate = Color(1.0, 0.8, 0.45) if powered else Color(0.65, 0.6, 0.55)


func _armor_table(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	var metal := Mats.flat("armor_metal", Color(0.3, 0.32, 0.36), 0.4, 0.75)
	_bx(r, Vector3(2.0, 0.14, 1.0), metal, Vector3(0, 0.95, 0))
	_bx(r, Vector3(1.9, 0.85, 0.9), Mats.flat("armor_base", Color(0.1, 0.1, 0.12), 0.6, 0.4), Vector3(0, 0.45, 0))
	# Maniquí con placas
	_cy(r, 0.05, 0.05, 1.0, metal, Vector3(0, 1.5, -0.3))
	_bx(r, Vector3(0.6, 0.7, 0.3), Mats.flat("armor_plate", Color(0.75, 0.77, 0.8), 0.3, 0.5, Color(0.3, 0.7, 1.0), 0.6), Vector3(0, 2.0, -0.3))
	_bx(r, Vector3(0.3, 0.06, 0.05), Mats.flat("armor_glow", Color(0.1, 0.3, 0.5), 0.3, 0.0, Color(0.3, 0.8, 1.0), 3.0), Vector3(0, 2.1, -0.14))
	_lamp(r, Vector3(0, 2.8, 0.2), 1.4, 6.0)
	var lbl := _price_label("Mesa de armaduras\nmejoras del personaje")
	r.add_child(lbl)
	lbl.position = Vector3(0, 3.2, 0)
	_solid(r, Vector3(2.0, 1.0, 1.0), Vector3(0, 0.5, 0))
	_block_box(pos, Vector2(1.0, 0.6), rot_y)
	var face := Vector3(sin(rot_y), 0, cos(rot_y))
	buyables.append({"type": "armor", "pos": pos + face * 1.3, "price": 0, "power": true, "label": lbl})


## Cofre del núcleo: el arma final. Requiere todas las zonas abiertas y energía.
func _core_box(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	var dark := Mats.flat("core_dark", Color(0.06, 0.06, 0.08), 0.4, 0.7)
	var glow := Mats.flat("core_glow", Color(0.1, 0.4, 0.15), 0.3, 0.0, Color(0.3, 1.0, 0.45), 3.5)
	_bx(r, Vector3(1.6, 0.8, 0.9), dark, Vector3(0, 0.4, 0))
	_bx(r, Vector3(1.65, 0.12, 0.95), glow, Vector3(0, 0.82, 0))
	_bx(r, Vector3(0.4, 0.4, 0.05), glow, Vector3(0, 0.45, 0.46))
	var l := OmniLight3D.new()
	l.light_color = Color(0.3, 1.0, 0.45)
	l.light_energy = 1.6
	l.omni_range = 5.0
	r.add_child(l)
	l.position = Vector3(0, 1.4, 0.6)
	var lbl := _price_label("Cofre del núcleo · %d\nrequiere todo abierto y energía" % Items.CORE_PRICE)
	r.add_child(lbl)
	lbl.position = Vector3(0, 2.2, 0)
	_solid(r, Vector3(1.6, 0.8, 0.9), Vector3(0, 0.4, 0))
	_block(pos, 0.8)
	var face := Vector3(sin(rot_y), 0, cos(rot_y))
	buyables.append({"type": "core_box", "pos": pos + face * 1.2, "price": Items.CORE_PRICE, "label": lbl})


## Todas las zonas compradas (incluidas las micro secciones).
func all_open() -> bool:
	for o in zone_open:
		if not o:
			return false
	return true


func open_count() -> int:
	var n := 0
	for o in zone_open:
		if o:
			n += 1
	return n


## Cercas eléctricas: 2 por mapa, en los senderos más largos (sin puentes ni puertas cerca).
func _fences_build() -> void:
	var base_paths := PATHS.size() - micro.size()
	var cands: Array = []
	for i in base_paths:
		if map_id == 1 and (i == 4 or i == 5):
			continue   # senderos con puente
		var pts: Array = paths[i][2]
		var ln := 0.0
		for k in pts.size() - 1:
			ln += (pts[k] as Vector2).distance_to(pts[k + 1])
		cands.append([ln, i])
	cands.sort_custom(func(a, b) -> bool: return a[0] > b[0])
	for cnd in cands:
		if fences.size() >= 2:
			break
		var i: int = cnd[1]
		for frac in [0.4, 0.55, 0.3, 0.65]:
			var pd := _path_point(i, frac)
			var pos := Vector3(pd[0].x, 0, pd[0].y)
			var ok := walk[cell_of(pos)] == 1 if cell_of(pos) >= 0 else false
			for g in gate_points:
				if pos.distance_to(g) < 7.0:
					ok = false
			for f in fences:
				if pos.distance_to(f["pos"]) < 15.0:
					ok = false
			if ok:
				_fence(pos, Vector3(pd[1].x, 0, pd[1].y), float(paths[i][1]) * 0.5)
				break


## Punto y dirección a una fracción del largo de un sendero.
func _path_point(i: int, frac: float) -> Array:
	var pts: Array = paths[i][2]
	var total := 0.0
	for k in pts.size() - 1:
		total += (pts[k] as Vector2).distance_to(pts[k + 1])
	var want := total * frac
	for k in pts.size() - 1:
		var a: Vector2 = pts[k]
		var b: Vector2 = pts[k + 1]
		var ln := a.distance_to(b)
		if want <= ln:
			var d := (b - a) / ln
			return [a + d * want, d]
		want -= ln
	return [pts[pts.size() - 1], Vector2.RIGHT]


func _fence(pos: Vector3, dir: Vector3, half_w: float) -> void:
	var r := _root(pos, atan2(dir.x, dir.z))
	var metal := Mats.flat("fence_metal", Color(0.22, 0.22, 0.24), 0.5, 0.6)
	var wires: Array[MeshInstance3D] = []
	for x in [-half_w - 0.3, half_w + 0.3]:
		_cy(r, 0.12, 0.15, 2.6, metal, Vector3(x, 1.3, 0))
		_solid(r, Vector3(0.35, 2.6, 0.35), Vector3(x, 1.3, 0))
		_bx(r, Vector3(0.3, 0.4, 0.3), Mats.flat("fence_box", Color(0.5, 0.45, 0.1), 0.6, 0.3), Vector3(x, 2.5, 0))
	for h in [0.5, 1.1, 1.7]:
		var wmi := _bx(r, Vector3(half_w * 2.0 + 0.6, 0.04, 0.04), _fence_mat(false), Vector3(0, h, 0))
		wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wires.append(wmi)
	var l := OmniLight3D.new()
	l.light_color = Color(0.4, 0.7, 1.0)
	l.light_energy = 0.0
	l.omni_range = half_w + 5.0
	r.add_child(l)
	l.position = Vector3(0, 1.4, 0)
	var side := dir.cross(Vector3.UP).normalized()
	var sw := pos + side * (half_w - 0.6) - dir * 1.6
	var lbl := _price_label("Cerca eléctrica · %d" % FENCE_PRICE)
	add_child(lbl)
	lbl.position = sw + Vector3(0, 2.2, 0)
	var sbx := _root(sw, atan2(dir.x, dir.z))
	_bx(sbx, Vector3(0.4, 0.6, 0.2), Mats.flat("fence_switch", Color(0.15, 0.15, 0.15), 0.5, 0.4, Color(1.0, 0.3, 0.1), 1.5), Vector3(0, 1.2, 0))
	var f := {"pos": pos, "dir": dir, "half": half_w, "on": 0.0, "cd": 0.0, "wires": wires, "light": l}
	fences.append(f)
	buyables.append({"type": "fence", "fence": fences.size() - 1, "pos": sw, "price": FENCE_PRICE, "power": true, "label": lbl})


func _fence_mat(on: bool) -> Material:
	if on:
		return Mats.flat("wire_on", Color(0.5, 0.8, 1.0), 0.3, 0.0, Color(0.5, 0.85, 1.0), 6.0)
	return Mats.flat("wire_off", Color(0.35, 0.35, 0.35), 0.5, 0.6)


func fence_on(i: int) -> void:
	var f: Dictionary = fences[i]
	f["on"] = FENCE_ON
	for w in f["wires"]:
		(w as MeshInstance3D).material_override = _fence_mat(true)
	Sfx.play("zap", f["pos"], 4.0, 0.0)


## Daña a lo que cruce la cerca encendida: 150 por cada 0,25 s (jefes un 25 %); al jugador 8.
func _update_fences(delta: float) -> void:
	if fences.is_empty():
		return
	_fence_tick -= delta
	var tick := _fence_tick <= 0.0
	if tick:
		_fence_tick = 0.25
	for f in fences:
		var l: OmniLight3D = f["light"]
		if f["on"] > 0.0:
			f["on"] = float(f["on"]) - delta
			l.light_energy = 2.0 + randf() * 2.5
			if f["on"] <= 0.0:
				f["cd"] = FENCE_CD
				l.light_energy = 0.0
				for w in f["wires"]:
					(w as MeshInstance3D).material_override = _fence_mat(false)
			elif tick:
				_fence_hit(f)
		elif f["cd"] > 0.0:
			f["cd"] = maxf(float(f["cd"]) - delta, 0.0)


func _fence_hit(f: Dictionary) -> void:
	var pos: Vector3 = f["pos"]
	var dir: Vector3 = f["dir"]
	var half: float = f["half"]
	var side := dir.cross(Vector3.UP).normalized()
	var any := false
	for e in enemy_list():
		if not is_instance_valid(e) or e.get("dead") != false:
			continue
		var off: Vector3 = (e as Node3D).global_position - pos
		if absf(off.dot(dir)) < 1.3 and absf(off.dot(side)) < half + 0.4:
			e.take_damage(150.0 * (0.25 if e.get("is_boss") == true else 1.0), pos)
			Mats.burst(get_parent(), (e as Node3D).global_position + Vector3(0, 1.0, 0), Color(0.5, 0.85, 1.0), 8, 4.0, 0.12)
			any = true
	if flow_target != null and is_instance_valid(flow_target):
		var po: Vector3 = flow_target.global_position - pos
		if absf(po.dot(dir)) < 1.0 and absf(po.dot(side)) < half + 0.3:
			flow_target.take_damage(8.0, pos)
			any = true
	if any:
		Sfx.play("zap", pos, 0.0, 0.2)


func fence_state(i: int) -> Dictionary:
	return fences[i]


## v0.4c1 · Mesa de armero en el claro inicial: primer hueco libre en anillos alrededor del centro.
func _armory_place() -> void:
	var cl: Array = clearings[0]
	var c: Vector2 = cl[0]
	var r: float = cl[1]
	for ring in [0.5, 0.65, 0.35]:
		for i in 16:
			var a := TAU * float(i) / 16.0 + 0.4
			var pos := Vector3(c.x + cos(a) * r * ring, 0, c.y + sin(a) * r * ring)
			if pos.length() > 6.0 and _free_at(pos, 2.4):
				_armory(pos, _face(pos, Vector3(c.x, 0, c.y)))
				return
	push_warning("Sin sitio para la mesa de armero")


func _armory(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	var w := _wood()
	var metal := Mats.flat("armory_metal", Color(0.25, 0.26, 0.28), 0.45, 0.7)
	_bx(r, Vector3(2.2, 0.14, 1.0), w, Vector3(0, 0.95, 0))
	for x in [-0.95, 0.95]:
		for z in [-0.4, 0.4]:
			_bx(r, Vector3(0.12, 0.9, 0.12), w, Vector3(x, 0.45, z))
	_bx(r, Vector3(2.2, 1.3, 0.08), Mats.flat("toolboard", Color(0.12, 0.1, 0.08), 0.9, 0.0), Vector3(0, 1.75, -0.5))
	_bx(r, Vector3(0.3, 0.25, 0.3), metal, Vector3(-0.7, 1.15, 0.1))          # tornillo de banco
	_bx(r, Vector3(0.9, 0.08, 0.12), metal, Vector3(0.3, 1.06, 0.15), Vector3(0, 0.3, 0))   # cañón
	for i in 5:
		_bx(r, Vector3(0.06, 0.4 + 0.1 * (i % 2), 0.05), metal, Vector3(-0.8 + i * 0.4, 1.8, -0.44))
	_lamp(r, Vector3(0, 2.6, -0.3), 1.6, 6.0)
	var lbl := _price_label("Mesa de armero
mejoras de armas")
	r.add_child(lbl)
	lbl.position = Vector3(0, 3.1, 0)
	_solid(r, Vector3(2.2, 1.0, 1.0), Vector3(0, 0.5, 0))
	_block_box(pos, Vector2(1.1, 0.6), rot_y)
	var face := Vector3(sin(rot_y), 0, cos(rot_y))
	buyables.append({"type": "armory", "pos": pos + face * 1.3, "price": 0})
	armory_pos = pos


## v0.4c2 · Banco de munición especial (micro secciones de 6000 o más).
func _special_bench(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	_bx(r, Vector3(1.4, 0.8, 0.7), Mats.flat("bench_box", Color(0.14, 0.15, 0.17), 0.6, 0.5), Vector3(0, 0.4, 0))
	var cols := [Color(1.0, 0.45, 0.1), Color(0.45, 0.8, 1.0), Color(0.85, 0.85, 0.95)]
	for i in 3:
		var c: Color = cols[i]
		_cy(r, 0.13, 0.13, 0.45, Mats.flat("canister_%d" % i, c.darkened(0.5), 0.4, 0.3, c, 2.0), Vector3(-0.42 + i * 0.42, 1.03, 0))
	var l := OmniLight3D.new()
	l.light_color = Color(0.8, 0.7, 1.0)
	l.light_energy = 1.0
	l.omni_range = 4.0
	r.add_child(l)
	l.position = Vector3(0, 1.6, 0.6)
	var lbl := _price_label("Munición especial")
	r.add_child(lbl)
	lbl.position = Vector3(0, 2.0, 0)
	_solid(r, Vector3(1.4, 0.8, 0.7), Vector3(0, 0.4, 0))
	_block(pos, 0.7)
	var face := Vector3(sin(rot_y), 0, cos(rot_y))
	buyables.append({"type": "bench", "pos": pos + face * 1.1, "price": 0, "power": true, "label": lbl})


## v0.4c4 · Baliza de refuerzo: compra un aliado (tope de 5).
func _beacon(pos: Vector3) -> void:
	var r := _root(pos, 0.0)
	var metal := Mats.flat("beacon_metal", Color(0.2, 0.21, 0.23), 0.5, 0.6)
	_cy(r, 0.35, 0.45, 0.3, metal, Vector3(0, 0.15, 0))
	_cy(r, 0.08, 0.1, 2.0, metal, Vector3(0, 1.3, 0))
	var bulb := _bx(r, Vector3(0.3, 0.3, 0.3), Mats.flat("beacon_light", Color(0.1, 0.3, 0.35), 0.3, 0.0, Color(0.2, 0.95, 1.0), 4.0), Vector3(0, 2.45, 0))
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := OmniLight3D.new()
	l.light_color = Color(0.3, 0.9, 1.0)
	l.light_energy = 1.5
	l.omni_range = 6.0
	r.add_child(l)
	l.position = Vector3(0, 2.5, 0)
	_spinners.append(bulb)
	var lbl := _price_label("Baliza de refuerzo
aliado")
	r.add_child(lbl)
	lbl.position = Vector3(0, 3.2, 0)
	_solid(r, Vector3(0.8, 2.4, 0.8), Vector3(0, 1.2, 0))
	_block(pos, 0.5)
	buyables.append({"type": "beacon", "pos": pos + Vector3(1.1, 0, 0), "price": 0, "power": true, "label": lbl})


## Colores de los materiales compartidos según el mapa (Mats guarda un único material por tipo).
func _tune_materials() -> void:
	var g := Mats.ground()
	var f := Mats.foliage()
	var pal := {
		0: {"col_grass": Color(0.12, 0.20, 0.07), "col_grass_hi": Color(0.24, 0.30, 0.09), "col_dirt": Color(0.33, 0.22, 0.12),
			"col_dirt_dark": Color(0.20, 0.13, 0.07), "col_litter": Color(0.22, 0.11, 0.045), "col_litter_dark": Color(0.09, 0.06, 0.04),
			"col_gravel": Color(0.17, 0.16, 0.15), "col_mud": Color(0.11, 0.08, 0.05), "puddle_amount": 0.26},
		1: {"col_grass": Color(0.09, 0.15, 0.07), "col_grass_hi": Color(0.18, 0.25, 0.1), "col_dirt": Color(0.24, 0.17, 0.1),
			"col_dirt_dark": Color(0.13, 0.09, 0.06), "col_litter": Color(0.14, 0.11, 0.06), "col_litter_dark": Color(0.06, 0.05, 0.04),
			"col_gravel": Color(0.15, 0.15, 0.15), "col_mud": Color(0.09, 0.07, 0.05), "puddle_amount": 0.34},
		2: {"col_grass": Color(0.2, 0.19, 0.18), "col_grass_hi": Color(0.28, 0.26, 0.24), "col_dirt": Color(0.3, 0.22, 0.15),
			"col_dirt_dark": Color(0.17, 0.13, 0.1), "col_litter": Color(0.11, 0.1, 0.09), "col_litter_dark": Color(0.04, 0.035, 0.03),
			"col_gravel": Color(0.24, 0.22, 0.2), "col_mud": Color(0.08, 0.06, 0.05), "puddle_amount": 0.12},
	}
	var pg: Dictionary = pal[map_id]
	for k in pg:
		g.set_shader_parameter(k, pg[k])
	var tones := [
		[Color(0.03, 0.075, 0.045), Color(0.085, 0.12, 0.035), Color(0.13, 0.075, 0.025)],
		[Color(0.04, 0.07, 0.05), Color(0.07, 0.095, 0.04), Color(0.09, 0.08, 0.04)],
		[Color(0.06, 0.05, 0.04), Color(0.08, 0.06, 0.04), Color(0.12, 0.06, 0.03)],
	]
	f.set_shader_parameter("tone_a", tones[map_id][0])
	f.set_shader_parameter("tone_b", tones[map_id][1])
	f.set_shader_parameter("tone_c", tones[map_id][2])


func _process(delta: float) -> void:
	_t += delta
	_update_fences(delta)
	for i in fire_lights.size():
		var l := fire_lights[i]
		var n := _flicker.get_noise_2d(_t * 3.0, float(i) * 17.0)
		l.light_energy = fire_base[i] * (0.8 + n * 0.45)
	for i in fog_volumes.size():
		var o := fog_origins[i]
		fog_volumes[i].position = o + Vector3(sin(_t * 0.05 + i) * 6.0, 0, cos(_t * 0.04 + i * 1.7) * 6.0)
	if flow_target != null and is_instance_valid(flow_target):
		for n in _follow:
			n.global_position = flow_target.global_position + Vector3(0, 9.0, -3.0)
	for sp in _spinners:
		sp.rotate_object_local(Vector3.FORWARD, delta * 0.6)


## Brillo elegido en Opciones (v0.4a7): 0,6 a 1,8.
func apply_brightness() -> void:
	if _env != null:
		_env.adjustment_brightness = clampf(float(Settings.value("brillo")), 0.5, 2.0)


## Multiplicador de velocidad por el suelo (mapa 2: agua poco honda ×0,6).
func slow_factor(p: Vector3) -> float:
	if wet.is_empty():
		return 1.0
	var c := cell_of(p)
	return 0.6 if c >= 0 and wet[c] == 1 else 1.0


func _physics_process(delta: float) -> void:
	_label_t -= delta
	if _label_t <= 0.0 and flow_target != null and is_instance_valid(flow_target):
		_label_t = 0.25
		var pp := flow_target.global_position
		for l in _labels:
			if is_instance_valid(l):
				l.visible = l.global_position.distance_to(pp) < 16.0
	_flow_t -= delta
	if _flow_t <= 0.0 and flow_target != null and is_instance_valid(flow_target):
		_flow_t = FLOW_EVERY
		# Solo se recalcula si el jugador cambió de celda o se abrió una zona.
		var pc := cell_of(flow_target.global_position)
		if _flow_dirty or pc != _flow_cell:
			_flow_dirty = false
			_flow_cell = pc
			compute_flow(flow_target.global_position)


func _scale_layout() -> void:
	clearings.clear()
	for cl in CLEARINGS:
		clearings.append([(cl[0] as Vector2) * S, float(cl[1]) * S, cl[2]])
	paths.clear()
	for pa in PATHS:
		var pts: Array = []
		for q in pa[2]:
			pts.append((q as Vector2) * S)
		paths.append([pa[0], float(pa[1]) * S * PATH_WIDEN, pts])


## Posición del diseño original (x, z) escalada al mapa actual.
static func _p(x: float, z: float) -> Vector3:
	return Vector3(x * S, 0.0, z * S)


## Enemigos vivos; la lista se pide al árbol una vez por cuadro de física.
func enemy_list() -> Array:
	var f := Engine.get_physics_frames()
	if f != _enemies_frame:
		_enemies_frame = f
		_enemies = get_tree().get_nodes_in_group("enemies")
	return _enemies


## Lugar seguro para una criatura atascada: la celda con ruta más cercana (hasta ~12 m)
## o, si no hay, un punto de aparición abierto. Devuelve Vector3.INF si no hay nada.
func rescue_point(pos: Vector3) -> Vector3:
	var cx := int(floor((pos.x + HALF) / CELL))
	var cz := int(floor((pos.z + HALF) / CELL))
	for r in range(0, 9):
		var best := -1
		var bd := INF
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				var x := cx + dx
				var z := cz + dz
				if x < 0 or z < 0 or x >= N or z >= N:
					continue
				var c := z * N + x
				if flow[c] >= 0 and _edge_depth_inside(c) == 2:
					var dd := cell_center(c).distance_squared_to(Vector3(pos.x, 0, pos.z))
					if dd < bd:
						bd = dd
						best = c
		if best >= 0:
			return cell_center(best)
	var open: Array[Vector3] = []
	for i in spawn_points.size():
		if zone_open[spawn_zones[i]]:
			open.append(spawn_points[i])
	if open.is_empty():
		return Vector3.INF
	return open[randi() % open.size()]


# ------------------------------------------------------------------ rejilla
func cell_of(p: Vector3) -> int:
	var x := int(floor((p.x + HALF) / CELL))
	var z := int(floor((p.z + HALF) / CELL))
	if x < 0 or z < 0 or x >= N or z >= N:
		return -1
	return z * N + x


func cell_center(c: int) -> Vector3:
	return Vector3(-HALF + (float(c % N) + 0.5) * CELL, 0.0, -HALF + (float(c / N) + 0.5) * CELL)


func passable(c: int) -> bool:
	return c >= 0 and walk[c] == 1 and blocked[c] == 0 and zone_open[cell_zone[c]]


func zone_of(p: Vector3) -> int:
	var c := cell_of(p)
	if c < 0 or walk[c] == 0:
		return -1
	return cell_zone[c]


func is_open_at(p: Vector3) -> bool:
	var z := zone_of(p)
	return z >= 0 and zone_open[z]


static func _dist_poly(p: Vector2, pts: Array) -> float:
	var best := INF
	for i in pts.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])
		best = minf(best, p.distance_to(q))
	return best


## Zona del trazado en p (o -1 si es bosque). skip_path ignora un sendero (para ubicar puertas).
func _region_zone(p: Vector2, skip_path: int = -1) -> int:
	for cl in clearings:
		if p.distance_to(cl[0]) < float(cl[1]):
			return cl[2]
	for i in paths.size():
		if i == skip_path:
			continue
		if _dist_poly(p, paths[i][2]) < float(paths[i][1]) * 0.5:
			return paths[i][0]
	return -1


func _layout() -> void:
	walk.resize(N * N)
	blocked.resize(N * N)
	cell_zone.resize(N * N)
	flow.resize(N * N)
	for c in N * N:
		var cc := cell_center(c)
		var z := _region_zone(Vector2(cc.x, cc.z))
		walk[c] = 1 if z >= 0 else 0
		blocked[c] = 0
		cell_zone[c] = maxi(z, 0)
		flow[c] = -1


## Marca celdas ocupadas en un círculo (los enemigos rodean el objeto).
func _block(pos: Vector3, r: float) -> void:
	var rr := r + 0.35
	var c0 := cell_of(pos)
	if c0 < 0:
		return
	var span := int(ceil(rr / CELL)) + 1
	var cx := c0 % N
	var cz := c0 / N
	for dz in range(-span, span + 1):
		for dx in range(-span, span + 1):
			var x := cx + dx
			var z := cz + dz
			if x < 0 or z < 0 or x >= N or z >= N:
				continue
			var c := z * N + x
			var cc := cell_center(c)
			if Vector2(cc.x - pos.x, cc.z - pos.z).length() < rr:
				blocked[c] = 1


## Marca celdas ocupadas por una caja girada (half = media anchura en X y Z locales).
func _block_box(center: Vector3, half: Vector2, rot_y: float) -> void:
	var r := half.length() + 0.5
	var c0 := cell_of(center)
	if c0 < 0:
		return
	var span := int(ceil(r / CELL)) + 1
	var cx := c0 % N
	var cz := c0 / N
	var basis := Basis(Vector3.UP, rot_y).inverse()
	for dz in range(-span, span + 1):
		for dx in range(-span, span + 1):
			var x := cx + dx
			var z := cz + dz
			if x < 0 or z < 0 or x >= N or z >= N:
				continue
			var c := z * N + x
			var local: Vector3 = basis * (cell_center(c) - center)
			if absf(local.x) < half.x + 0.35 and absf(local.z) < half.y + 0.35:
				blocked[c] = 1


func _free_at(pos: Vector3, r: float) -> bool:
	var c0 := cell_of(pos)
	if c0 < 0 or not (walk[c0] == 1 and blocked[c0] == 0):
		return false
	for g in gate_points:
		if pos.distance_to(g) < 5.0:
			return false
	var span := int(ceil(r / CELL))
	var cx := c0 % N
	var cz := c0 / N
	for dz in range(-span, span + 1):
		for dx in range(-span, span + 1):
			var x := cx + dx
			var z := cz + dz
			if x < 0 or z < 0 or x >= N or z >= N:
				return false
			var c := z * N + x
			if walk[c] == 0 or blocked[c] == 1:
				return false
	return true


## Celdas de bosque pegadas a una celda transitable (hasta `depth` celdas).
func _edge_depth(c: int, depth: int) -> int:
	var cx := c % N
	var cz := c / N
	for d in range(1, depth + 1):
		for dz in range(-d, d + 1):
			for dx in range(-d, d + 1):
				var x := cx + dx
				var z := cz + dz
				if x < 0 or z < 0 or x >= N or z >= N:
					continue
				if walk[z * N + x] == 1:
					return d
	return 99


# ------------------------------------------------------------------ campo de flujo
func compute_flow(target: Vector3) -> void:
	flow.fill(-1)
	var start := cell_of(target)
	if start < 0 or not passable(start):
		start = _nearest_passable(start, target)
		if start < 0:
			return
	var queue := PackedInt32Array()
	queue.resize(N * N)
	var head := 0
	var tail := 0
	queue[tail] = start
	tail += 1
	flow[start] = 0
	while head < tail:
		var c := queue[head]
		head += 1
		var cx := c % N
		var cz := c / N
		var d := flow[c] + 1
		if cx > 0 and flow[c - 1] < 0 and passable(c - 1):
			flow[c - 1] = d
			queue[tail] = c - 1
			tail += 1
		if cx < N - 1 and flow[c + 1] < 0 and passable(c + 1):
			flow[c + 1] = d
			queue[tail] = c + 1
			tail += 1
		if cz > 0 and flow[c - N] < 0 and passable(c - N):
			flow[c - N] = d
			queue[tail] = c - N
			tail += 1
		if cz < N - 1 and flow[c + N] < 0 and passable(c + N):
			flow[c + N] = d
			queue[tail] = c + N
			tail += 1


func _nearest_passable(c0: int, p: Vector3) -> int:
	var cx := int(floor((p.x + HALF) / CELL))
	var cz := int(floor((p.z + HALF) / CELL))
	for r in range(1, 5):
		var best := -1
		var bd := INF
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var x := cx + dx
				var z := cz + dz
				if x < 0 or z < 0 or x >= N or z >= N:
					continue
				var c := z * N + x
				if passable(c):
					var dd := cell_center(c).distance_squared_to(Vector3(p.x, 0, p.z))
					if dd < bd:
						bd = dd
						best = c
		if best >= 0:
			return best
	return -1


## Dirección que debe seguir un enemigo en `pos` para llegar al jugador (Vector3.ZERO si no hay ruta).
func flow_dir(pos: Vector3) -> Vector3:
	var c := cell_of(pos)
	if c < 0:
		return Vector3.ZERO
	if flow[c] < 0:
		var nc := _nearest_flow(c)
		if nc < 0:
			return Vector3.ZERO
		var v := cell_center(nc) - Vector3(pos.x, 0, pos.z)
		return v.normalized() if v.length() > 0.01 else Vector3.ZERO
	if flow[c] == 0:
		return Vector3.ZERO
	var cx := c % N
	var cz := c / N
	var best := c
	var bd := flow[c]
	for dz in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			if dx == 0 and dz == 0:
				continue
			var x: int = cx + dx
			var z: int = cz + dz
			if x < 0 or z < 0 or x >= N or z >= N:
				continue
			var nc2: int = z * N + x
			if flow[nc2] < 0:
				continue
			if dx != 0 and dz != 0 and (flow[cz * N + x] < 0 or flow[z * N + cx] < 0):
				continue   # no cortar esquinas
			if flow[nc2] < bd:
				bd = flow[nc2]
				best = nc2
	if best == c:
		return Vector3.ZERO
	var v2 := cell_center(best) - Vector3(pos.x, 0, pos.z)
	return v2.normalized()


## Centro de la celda a `steps` pasos cuesta abajo en el campo de flujo (Vector3.INF si no hay ruta).
func flow_step(pos: Vector3, steps: int) -> Vector3:
	var c := cell_of(pos)
	if c < 0 or flow[c] < 0:
		return Vector3.INF
	for i in steps:
		var cx := c % N
		var cz := c / N
		var best := c
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var x: int = cx + dx
				var z: int = cz + dz
				if (dx == 0 and dz == 0) or x < 0 or z < 0 or x >= N or z >= N:
					continue
				var nc: int = z * N + x
				if flow[nc] >= 0 and flow[nc] < flow[best]:
					best = nc
		if best == c:
			break
		c = best
	return cell_center(c)


func _nearest_flow(c0: int) -> int:
	var cx := c0 % N
	var cz := c0 / N
	for r in range(1, 3):
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var x := cx + dx
				var z := cz + dz
				if x < 0 or z < 0 or x >= N or z >= N:
					continue
				if flow[z * N + x] >= 0:
					return z * N + x
	return -1


# ------------------------------------------------------------------ bosque cerrado
func _boundary_collision() -> void:
	# Cada fila de celdas de bosque se une en una caja: así nadie atraviesa el bosque.
	var body := StaticBody3D.new()
	body.name = "BosqueCerrado"
	add_child(body)
	for z in N:
		var x := 0
		while x < N:
			if walk[z * N + x] == 1:
				x += 1
				continue
			var x0 := x
			while x < N and walk[z * N + x] == 0:
				x += 1
			var cs := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(float(x - x0) * CELL, 4.0, CELL)
			cs.shape = box
			cs.position = Vector3(-HALF + (float(x0 + x) * 0.5) * CELL, 2.0, -HALF + (float(z) + 0.5) * CELL)
			body.add_child(cs)


func _forest() -> void:
	# Árboles y arbustos con MultiMesh: muchos árboles con pocas llamadas de dibujo.
	for c in N * N:
		if walk[c] == 1:
			continue
		var d := _edge_depth(c, 3)
		var prob := 0.45 if d == 1 else (0.32 if d <= 3 else 0.07)
		var cc := cell_center(c) + Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6))
		if d == 1 and rng.randf() < 0.9:
			var bs := rng.randf_range(0.9, 1.6)
			_bush_xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(bs, bs * 0.7, bs)), cc + Vector3(0, 0.35 * bs, 0)))
		if rng.randf() < prob:
			_tree_xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.35)), cc))
	# Anillo exterior fuera de los límites
	for i in 240:
		var side := rng.randi() % 4
		var t := rng.randf_range(-HALF - 10.0, HALF + 10.0)
		var o := rng.randf_range(HALF + 1.0, HALF + 10.0)
		var p := Vector3(t, 0, o) if side == 0 else (Vector3(t, 0, -o) if side == 1 else (Vector3(o, 0, t) if side == 2 else Vector3(-o, 0, t)))
		_tree_xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.35)), p))

	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.12
	trunk.bottom_radius = 0.4
	trunk.height = 8.0
	trunk.radial_segments = 8
	var cones: Array[Mesh] = []
	for k in 3:
		var f := 1.0 - float(k) / 3.0
		var cone := CylinderMesh.new()
		cone.top_radius = 0.05
		cone.bottom_radius = 1.0 + 1.5 * f
		cone.height = 2.6
		cone.radial_segments = 9
		cone.rings = 2
		cones.append(cone)
	var bush := SphereMesh.new()
	bush.radius = 1.0
	bush.height = 1.4
	bush.radial_segments = 8
	bush.rings = 4
	# Un MultiMesh por bloque: la cámara solo dibuja (y sombrea) los bloques que ve.
	# v0.4a4: tres siluetas de árbol (pino alto, pino ancho y árbol seco) para romper la repetición.
	var pines: Array[Transform3D] = []
	var broad: Array[Transform3D] = []
	var dead: Array[Transform3D] = []
	var mix: Array = [[0.62, 0.88], [0.25, 0.6]][mini(map_id, 1)]   # mapa 2: más sauces y árboles secos
	for xf in _tree_xf:
		var roll := rng.randf()
		if roll < mix[0]:
			pines.append(xf)
		elif roll < mix[1]:
			broad.append(xf)
		else:
			dead.append(xf)
	var tree_chunks := _chunk(pines)
	for key in tree_chunks:
		var xfs: Array[Transform3D] = tree_chunks[key]
		_multimesh(trunk, Mats.bark(), xfs, Vector3(0, 4.0, 0), 1.0)
		for k in 3:
			_multimesh(cones[k], Mats.foliage(), xfs, Vector3(0, 2.56 + k * 1.45, 0), 1.0)
	var broad_cones: Array[Mesh] = []
	for k in 5:
		var bc := CylinderMesh.new()
		bc.top_radius = 0.05
		bc.bottom_radius = 2.9 - k * 0.5
		bc.height = 1.9
		bc.radial_segments = 10
		bc.rings = 1
		broad_cones.append(bc)
	var broad_chunks := _chunk(broad)
	for key in broad_chunks:
		var bxs: Array[Transform3D] = broad_chunks[key]
		_multimesh(trunk, Mats.bark(), bxs, Vector3(0, 3.0, 0), 1.0)
		for k in 5:
			_multimesh(broad_cones[k], Mats.foliage(), bxs, Vector3(0, 1.7 + k * 1.05, 0), 1.0)
	var dead_trunk := CylinderMesh.new()
	dead_trunk.top_radius = 0.06
	dead_trunk.bottom_radius = 0.36
	dead_trunk.height = 6.5
	dead_trunk.radial_segments = 7
	var branch := CylinderMesh.new()
	branch.top_radius = 0.02
	branch.bottom_radius = 0.09
	branch.height = 2.2
	branch.radial_segments = 5
	var dead_chunks := _chunk(dead)
	for key in dead_chunks:
		var dxs: Array[Transform3D] = dead_chunks[key]
		_multimesh(dead_trunk, Mats.bark(), dxs, Vector3(0, 3.25, 0), 1.0)
		for k in 4:
			var ang := float(k) * 1.7
			var tilt := 0.75 + 0.15 * float(k % 2)
			var br_basis := Basis(Vector3.UP, ang) * Basis(Vector3(0, 0, 1), tilt)
			var local := Transform3D(br_basis, Vector3(0, 2.8 + k * 0.85, 0) + br_basis * Vector3(0, 1.1, 0))
			_multimesh_xf(branch, Mats.bark(), dxs, local, true)
	var bush_chunks := _chunk(_bush_xf)
	for key in bush_chunks:
		var bxfs: Array[Transform3D] = bush_chunks[key]
		_multimesh(bush, Mats.foliage(), bxfs, Vector3.ZERO, 1.0, false)


## Como _multimesh, pero cada instancia lleva además una transformación local (ramas giradas).
func _multimesh_xf(mesh: Mesh, mat: Material, xfs: Array[Transform3D], local: Transform3D, shadows: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i] * local)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	if not shadows:
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _chunk(xfs: Array[Transform3D], size: float = FOREST_CHUNK) -> Dictionary:
	var out := {}
	for xf in xfs:
		var key := Vector2i(int(floor(xf.origin.x / size)), int(floor(xf.origin.z / size)))
		if not out.has(key):
			var arr: Array[Transform3D] = []
			out[key] = arr
		(out[key] as Array[Transform3D]).append(xf)
	return out


func _multimesh(mesh: Mesh, mat: Material, xfs: Array[Transform3D], offset: Vector3, _s: float, shadows: bool = true) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in xfs.size():
		var xf: Transform3D = xfs[i]
		mm.set_instance_transform(i, Transform3D(xf.basis, xf.origin + xf.basis * offset))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	if not shadows:
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _burning_trees(count: int) -> void:
	# Árboles en llamas al borde de los caminos, separados entre sí.
	var cands: Array[int] = []
	for c in N * N:
		if walk[c] == 0 and _edge_depth(c, 2) == 2:
			cands.append(c)
	var placed: Array[Vector3] = []
	var tries := 0
	while placed.size() < count and tries < 600 and not cands.is_empty():
		tries += 1
		var p: Vector3 = cell_center(cands[rng.randi() % cands.size()])
		var ok := true
		for q in placed:
			if p.distance_to(q) < 16.0:
				ok = false
		for g in gate_points:
			if p.distance_to(g) < 7.0:
				ok = false
		if not ok:
			continue
		var s := rng.randf_range(0.9, 1.3)
		var tree: Node3D = _conifer(p, s, 1.0) if rng.randf() < 0.5 else _dead_tree(p, s, 1.0)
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
		light.shadow_enabled = placed.size() < 4 and Settings.high_quality()
		tree.add_child(light)
		light.position = Vector3(0, 3.5 * s, 0)
		fire_lights.append(light)
		fire_base.append(light.light_energy)
		Sfx.loop_3d("fire", tree, -2.0, 26.0)
		placed.append(p)


func _scatter_rocks_and_logs() -> void:
	# Rocas y troncos en el borde de los caminos (no tapan el paso: solo celdas pegadas al bosque).
	var edge: Array[int] = []
	for c in N * N:
		if walk[c] == 1 and blocked[c] == 0 and _edge_depth_inside(c) == 1:
			edge.append(c)
	for i in (90 if map_id == 2 else 60):
		var c: int = edge[rng.randi() % edge.size()]
		var p := cell_center(c)
		if _free_at(p, 0.0):
			_rock_at(p, rng.randf_range(0.5, 1.2))
	# Troncos caídos en el Sendero de troncos (serán saltables en 0.4b)
	if map_id != 0:
		return
	for i in 10:
		var t := rng.randf_range(0.15, 0.85)
		var pts: Array = paths[0][2]
		var seg := int(t * (pts.size() - 1))
		var a: Vector2 = pts[seg]
		var b: Vector2 = pts[seg + 1]
		var m := a.lerp(b, rng.randf())
		var side := (b - a).normalized().orthogonal() * (2.4 * S if rng.randf() < 0.5 else -2.4 * S)
		var p2 := Vector3(m.x + side.x, 0, m.y + side.y)
		var dd := (b - a).normalized()
		if _free_at(p2, 0.0):
			_one_log(p2, atan2(-dd.y, dd.x))   # a lo largo del sendero, sin cerrarlo


func _edge_depth_inside(c: int) -> int:
	var cx := c % N
	var cz := c / N
	for dz in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var x: int = cx + dx
			var z: int = cz + dz
			if x < 0 or z < 0 or x >= N or z >= N:
				return 1
			if walk[z * N + x] == 0:
				return 1
	return 2


# ------------------------------------------------------------------ puertas
func _gate_place(path_i: int, from_end: bool) -> Array:
	var pts: Array = (paths[path_i][2] as Array).duplicate()
	if from_end:
		pts.reverse()
	var d := Vector2.RIGHT
	for seg in pts.size() - 1:
		var a: Vector2 = pts[seg]
		var b: Vector2 = pts[seg + 1]
		var length := a.distance_to(b)
		d = (b - a) / length
		var t := 0.0
		while t <= length:
			var p := a + d * t
			if _region_zone(p, path_i) == -1:
				return [p + d * 0.9, d]
			t += 0.25
	return [pts[pts.size() - 1], d]


func _gates_build() -> void:
	for g in GATES:
		var res := _gate_place(g[0], g[1])
		var p2: Vector2 = res[0]
		var d2: Vector2 = res[1]
		var k: int = g[2]
		var width: float = float(paths[g[0]][1]) + 1.6
		var pos := Vector3(p2.x, 0, p2.y)
		gate_points.append(pos)
		_door(pos, Vector3(d2.x, 0, d2.y), width, k)


func _door(pos: Vector3, dir: Vector3, width: float, k: int) -> void:
	var gate := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width, 4.0, 0.9)
	cs.shape = box
	cs.position = Vector3(0, 2.0, 0)
	gate.add_child(cs)
	var wood := Mats.bark()
	for i in 4:
		var log_mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.22
		cm.bottom_radius = 0.24
		cm.height = width + 0.4
		cm.radial_segments = 8
		log_mi.mesh = cm
		log_mi.material_override = wood
		gate.add_child(log_mi)
		log_mi.rotation.z = PI * 0.5
		log_mi.position = Vector3(0, 0.45 + i * 0.85, 0)
	for x in [-width * 0.5, width * 0.5]:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.2
		pm.bottom_radius = 0.3
		pm.height = 3.8
		post.mesh = pm
		post.material_override = wood
		gate.add_child(post)
		post.position = Vector3(x, 1.9, 0)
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
	glow.position = Vector3(0, 2.4, 0)
	var lbl := _price_label("%s\n%d Brasas" % [ZONES[k]["name"], ZONES[k]["price"]])
	gate.add_child(lbl)
	lbl.position = Vector3(0, 4.4, 0)
	add_child(gate)
	gate.position = pos
	gate.basis = Basis.looking_at(dir, Vector3.UP)
	if not _gates.has(k):
		_gates[k] = []
	_gates[k].append(gate)
	# Se compra desde cualquiera de los dos lados de la puerta.
	buyables.append({"type": "door", "zone": k, "pos": pos - dir * 1.4, "price": ZONES[k]["price"]})
	buyables.append({"type": "door", "zone": k, "pos": pos + dir * 1.4, "price": ZONES[k]["price"]})


func open_zone(k: int) -> void:
	if zone_open[k]:
		return
	zone_open[k] = true
	for gate in _gates.get(k, []):
		var g: StaticBody3D = gate
		g.collision_layer = 0
		var tw := g.create_tween()
		tw.tween_property(g, "position:y", -4.5, 1.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
		tw.tween_callback(g.queue_free)
	var keep: Array[Dictionary] = []
	for b in buyables:
		if not (b["type"] == "door" and b["zone"] == k):
			keep.append(b)
	buyables = keep
	_flow_t = 0.0
	_flow_dirty = true


# ------------------------------------------------------------------ puntos
## Con todas las zonas abiertas, marca en `flow` lo alcanzable desde el claro. Así los puntos de
## aparición y de botín nunca caen en un rincón encerrado por objetos.
func _reachable_from_start() -> void:
	var saved := zone_open.duplicate()
	for k in zone_open.size():
		zone_open[k] = true
	compute_flow(Vector3.ZERO)
	zone_open = saved


func _spawns() -> void:
	# De 1 a 4 puntos de aparición por zona, en el borde del bosque y lejos de las puertas.
	var want: Array = spawn_want
	for k in ZONES.size():
		var cands: Array[int] = []
		for c in N * N:
			# Segunda fila desde el borde: la criatura nunca nace pegada al muro del bosque.
			if walk[c] == 1 and blocked[c] == 0 and flow[c] >= 0 and cell_zone[c] == k and _second_row(c) and not _on_bridge(c):
				cands.append(c)
		cands.shuffle()
		var got: Array[Vector3] = []
		for c in cands:
			if got.size() >= want[k]:
				break
			var p := cell_center(c)
			var ok := true
			for q in got:
				if p.distance_to(q) < 9.0:
					ok = false
			for g in gate_points:
				if p.distance_to(g) < 7.0:
					ok = false
			if k == 0 and p.length() < 8.0 * S:
				ok = false
			if ok:
				got.append(p)
		for p in got:
			spawn_points.append(p)
			spawn_zones.append(k)
			_spawn_mark(p)


## Celda libre que no toca el bosque pero tiene al lado una que sí (a 1,5 m del borde).
func _second_row(c: int) -> bool:
	if _edge_depth_inside(c) != 2:
		return false
	var cx := c % N
	var cz := c / N
	for dz in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var x: int = cx + dx
			var z: int = cz + dz
			if x >= 0 and z >= 0 and x < N and z < N and _edge_depth_inside(z * N + x) == 1:
				return true
	return false


func _points() -> void:
	var tries := 0
	while loot_points.size() < 80 and tries < 4000:
		tries += 1
		var c := rng.randi() % (N * N)
		if walk[c] == 0 or blocked[c] == 1 or flow[c] < 0:
			continue
		var p := cell_center(c)
		var ok := true
		for q in loot_points:
			if p.distance_to(q) < 5.0:
				ok = false
				break
		if ok:
			loot_points.append(p)


## Luz de luna suave en cada claro para que las estructuras se lean desde la cámara.
func _clearing_lights() -> void:
	for cl in clearings:
		var c: Vector2 = cl[0]
		var l := OmniLight3D.new()
		l.light_color = [Color(0.55, 0.65, 0.85), Color(0.5, 0.62, 0.9), Color(1.0, 0.6, 0.35)][map_id]
		l.light_energy = [1.7, 2.6, 1.4][map_id]
		l.omni_range = float(cl[1]) + (8.0 if map_id == 0 else 12.0)
		l.omni_attenuation = 0.5
		l.light_volumetric_fog_energy = 0.3
		add_child(l)
		l.position = Vector3(c.x, 11.0, c.y)


# ------------------------------------------------------------------ carretera
func _road_surface() -> void:
	var asphalt := Mats.flat("asphalt", Color(0.07, 0.07, 0.075), 0.75, 0.05)
	var paint := Mats.flat("road_paint", Color(0.55, 0.5, 0.3), 0.8, 0.0)
	var pts: Array = paths[2][2]
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var mid := (a + b) * 0.5
		var length := a.distance_to(b)
		var ang := atan2(b.x - a.x, b.y - a.y)
		var strip := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(8.0 * S, 0.04, length + 1.5)
		strip.mesh = bm
		strip.material_override = asphalt
		add_child(strip)
		strip.position = Vector3(mid.x, 0.02, mid.y)
		strip.rotation.y = ang
		var dashes := int(length / 4.0)
		for k in dashes:
			if rng.randf() < 0.3:
				continue   # pintura gastada
			var dash := MeshInstance3D.new()
			var dm := BoxMesh.new()
			dm.size = Vector3(0.18, 0.05, 1.6)
			dash.mesh = dm
			dash.material_override = paint
			add_child(dash)
			var t := (float(k) + 0.5) / float(dashes)
			var dp := a.lerp(b, t)
			dash.position = Vector3(dp.x, 0.03, dp.y)
			dash.rotation.y = ang


# ------------------------------------------------------------------ entorno, árboles sueltos, rocas, troncos, niebla (de v0.3/v0.4a)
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
	env.ambient_light_energy = 0.85
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.1

	# Reflejos en tiempo real
	env.ssr_enabled = true
	env.ssr_max_steps = 32
	env.ssr_fade_in = 0.15
	env.ssr_fade_out = 2.0
	env.ssr_depth_tolerance = 0.3

	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.0
	env.ssil_enabled = false   # caro y casi invisible con cámara cenital y luz de noche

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
	env.volumetric_fog_length = 50.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_ambient_inject = 0.3
	env.volumetric_fog_temporal_reprojection_enabled = true

	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.85

	if map_id == 1:
		# Aldea anegada: noche de lluvia, azul grisáceo
		sky_mat.sky_top_color = Color(0.02, 0.03, 0.045)
		sky_mat.sky_horizon_color = Color(0.06, 0.075, 0.09)
		env.ambient_light_color = Color(0.1, 0.13, 0.18)
		env.ambient_light_energy = 1.7
		env.volumetric_fog_density = 0.03
		env.volumetric_fog_albedo = Color(0.55, 0.62, 0.7)
		env.fog_light_color = Color(0.08, 0.1, 0.13)
		env.fog_density = 0.025
		env.adjustment_saturation = 0.8
	elif map_id == 2:
		# Minas de ceniza: negro con resplandor de brasas
		sky_mat.sky_top_color = Color(0.0, 0.0, 0.0)
		sky_mat.sky_horizon_color = Color(0.08, 0.03, 0.015)
		env.ambient_light_color = Color(0.16, 0.145, 0.13)
		env.ambient_light_energy = 2.5
		env.volumetric_fog_density = 0.014
		env.volumetric_fog_albedo = Color(0.6, 0.52, 0.46)
		env.volumetric_fog_emission = Color(0.01, 0.006, 0.004)
		env.fog_light_color = Color(0.1, 0.06, 0.04)
		env.fog_density = 0.022
		env.adjustment_saturation = 0.9
	if not Settings.high_quality():
		# Sin niebla volumétrica la escena queda más oscura: menos niebla plana y más luz ambiente.
		env.fog_density *= 0.55
		env.ambient_light_energy *= 1.15
		env.tonemap_exposure = 1.5
	_env = env
	apply_brightness()
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _moon() -> void:
	var moon := DirectionalLight3D.new()
	moon.light_color = [Color(0.55, 0.65, 0.85), Color(0.5, 0.6, 0.8), Color(0.8, 0.55, 0.4)][map_id]
	moon.light_energy = [0.5, 0.7, 0.45][map_id]
	moon.light_volumetric_fog_energy = 2.5
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 45.0
	if not Settings.high_quality():
		# Calidad baja (teléfono): una sola cascada de sombra y más corta.
		moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		moon.directional_shadow_max_distance = 32.0
	moon.shadow_normal_bias = 1.5
	add_child(moon)
	moon.rotation_degrees = Vector3(-52, 35, 0)


func _ground() -> void:
	# v0.4a5: el suelo va en losas de 45 m. Cada losa se recorta si no se ve y, en el teléfono
	# (renderizador «mobile», máx. 8 luces por objeto), cada losa recibe solo las luces cercanas.
	var total := HALF * 2.0 + 60.0
	var tiles := 6
	var ts := total / float(tiles)
	var pm := PlaneMesh.new()
	pm.size = Vector2(ts, ts)
	pm.subdivide_width = 2
	pm.subdivide_depth = 2
	for ix in tiles:
		for iz in tiles:
			var mi := MeshInstance3D.new()
			mi.mesh = pm
			mi.material_override = Mats.ground()
			add_child(mi)
			mi.position = Vector3(-total * 0.5 + (ix + 0.5) * ts, 0, -total * 0.5 + (iz + 0.5) * ts)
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


func _one_log(p: Vector3, rot_y: float = INF) -> void:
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
	body.rotation.y = rng.randf() * TAU if rot_y == INF else rot_y
	_block_box(p, Vector2(length * 0.5, r), body.rotation.y)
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
	fm.albedo = [Color(0.7, 0.75, 0.75), Color(0.62, 0.68, 0.75), Color(0.4, 0.36, 0.33)][map_id]
	fm.height_falloff = 1.6
	fm.edge_fade = 0.6
	fm.density_texture = n3
	for gx in range(-2, 3):
		for gz in range(-2, 3):
			var fv := FogVolume.new()
			fv.size = Vector3(32 * S, 3.5, 32 * S)
			fv.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
			fv.material = fm
			add_child(fv)
			var o := Vector3(gx * 26.0 * S + rng.randf_range(-4, 4), 0.9, gz * 26.0 * S + rng.randf_range(-4, 4))
			fv.position = o
			fog_volumes.append(fv)
			fog_origins.append(o)


func _price_label(text: String) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 40
	l.outline_size = 10
	l.pixel_size = 0.012
	l.modulate = Color(1.0, 0.8, 0.45)
	l.outline_modulate = Color(0.05, 0.02, 0.0)
	l.no_depth_test = true
	l.render_priority = 10
	l.outline_render_priority = 9
	_labels.append(l)
	return l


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




# ------------------------------------------------------------------ estructuras
func _decorate() -> void:
	match map_id:
		0:
			_decorate_m1()
		1:
			_decorate_m2()
		2:
			_decorate_m3()


func _decorate_m1() -> void:
	# --- Claro inicial
	var hut_a := _hut(_p(-8, -8))
	_weapon_board(hut_a.to_global(Vector3(1.35, 0, 2.08)), hut_a.rotation.y, "shotgun", 500, false)
	var hut_b := _hut(_p(8, 8))
	_ammo_crate(hut_b.to_global(Vector3(-1.4, 0, 2.9)), hut_b.rotation.y)
	_campfire(_p(4, -5))
	_search_crate(_p(-7, 8))
	_shed(_p(-10, 2), Vector3.ZERO)
	_cart(_p(9, -7), 2.0)

	# --- Sendero de troncos
	_cart(_p(-28, 10.5), 0.7)
	_search_crate(_p(-25, 11))

	# --- Campamento de leñadores
	var hut_c := _hut(_p(-52, -8), _p(-44, -12))
	_weapon_board(hut_c.to_global(Vector3(1.35, 0, 2.08)), hut_c.rotation.y, "smg", 1000, false)
	var hut_d := _hut(_p(-50, -20), _p(-44, -12))
	_heal_station(hut_d.to_global(Vector3(-1.5, 0, 2.8)), hut_d.rotation.y)
	_hut(_p(-35.5, -17), _p(-44, -12))
	_sawmill(_p(-47, -4), 1.2)
	_watchtower(_p(-40, -11))
	_search_crate(_p(-48, -14))
	_search_crate(_p(-43, -21))

	# --- Orilla del estanque
	_dock(_p(34.5, 2), PI * 0.5)
	_weapon_board(_p(30.4, 2), -PI * 0.5, "rifle", 1200, true)
	var sunk := _car(_p(44, -10), atan2(0.62, -0.78), Color(0.22, 0.28, 0.32), false, Vector3(0.06, 0, -0.1), -0.25)
	_trunk_buy(sunk)
	_boat(_p(27.5, -8), 0.4)
	_search_crate(_p(28, 8))

	# --- Carretera vieja
	var car1 := _car(_p(-20, -41.5), 1.35, Color(0.35, 0.08, 0.06))
	_trunk_buy(car1)
	_car(_p(12, -38.5), 1.95, Color(0.1, 0.1, 0.1), false, Vector3(0, 0, 0.05), 0.0, true)
	var pickup := _car(_p(24, -44.5), -1.5, Color(0.18, 0.24, 0.14), true)
	_trunk_buy(pickup)
	_car(_p(35, -44), 2.6, Color(0.45, 0.4, 0.3), false, Vector3(0.0, 0, 0.12))
	_gas_station(_p(-12, -51.5))
	_ammo_crate(_p(-7.5, -47.5), 0.0)
	_search_crate(_p(5, -46))

	# --- Cabaña del leñador
	_cabin(_p(52.5, -19.5), PI + 0.35)
	_shed(_p(44.5, -21), _p(50, -24))
	_search_crate(_p(49, -29.5))

	# --- Cementerio de raíces
	_chapel(_p(-2, 48.5), PI)
	_graves(_p(-2, 40))
	_search_crate(_p(7, 43))


## Raíz de una estructura. Si `face_to` no es nulo, el frente (+Z local) mira hacia ese punto.
func _root(pos: Vector3, rot_y: float) -> Node3D:
	var r := Node3D.new()
	add_child(r)
	r.position = pos
	r.rotation.y = rot_y
	return r


func _face(from: Vector3, to: Vector3) -> float:
	var d := to - from
	return atan2(d.x, d.z)


func _bx(root: Node3D, size: Vector3, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	root.add_child(mi)
	mi.position = pos
	mi.rotation = rot
	return mi


func _cy(root: Node3D, r_top: float, r_bot: float, h: float, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO, seg: int = 10) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = seg
	mi.mesh = cm
	mi.material_override = mat
	root.add_child(mi)
	mi.position = pos
	mi.rotation = rot
	return mi


func _solid(root: Node3D, size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	body.add_child(cs)
	root.add_child(body)
	body.position = pos
	body.rotation = rot


func _lamp(root: Node3D, pos: Vector3, energy: float = 1.3, rng_m: float = 6.0) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.62, 0.28)
	l.light_energy = energy
	l.omni_range = rng_m
	l.light_volumetric_fog_energy = 0.6
	root.add_child(l)
	l.position = pos
	var bulb := _bx(root, Vector3(0.18, 0.25, 0.18), Mats.flat("lamp", Color(0.3, 0.2, 0.1), 0.5, 0.0, Color(1.0, 0.6, 0.25), 4.0), pos)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _wood() -> Material:
	return Mats.flat("wood_planks", Color(0.17, 0.12, 0.08), 0.85, 0.0)


func _hut(pos: Vector3, face_to: Vector3 = Vector3.ZERO) -> Node3D:
	var r := _root(pos, _face(pos, face_to))
	var w := _wood()
	_bx(r, Vector3(4, 2.6, 0.25), w, Vector3(0, 1.3, -1.9))
	_bx(r, Vector3(0.25, 2.6, 4), w, Vector3(-1.9, 1.3, 0))
	_bx(r, Vector3(0.25, 2.6, 4), w, Vector3(1.9, 1.3, 0))
	_bx(r, Vector3(1.3, 2.6, 0.25), w, Vector3(-1.35, 1.3, 1.9))
	_bx(r, Vector3(1.3, 2.6, 0.25), w, Vector3(1.35, 1.3, 1.9))
	_bx(r, Vector3(1.4, 0.6, 0.25), w, Vector3(0, 2.3, 1.9))
	_bx(r, Vector3(1.4, 2.0, 0.1), Mats.flat("hole", Color(0.01, 0.01, 0.01), 1.0), Vector3(0, 1.0, 1.75))
	var roof := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(4.9, 1.6, 4.9)
	roof.mesh = pm
	roof.material_override = Mats.flat("thatch", Color(0.16, 0.12, 0.06), 0.95, 0.0)
	r.add_child(roof)
	roof.position = Vector3(0, 3.4, 0)
	_lamp(r, Vector3(-0.9, 2.2, 2.2))
	_solid(r, Vector3(4, 3, 4), Vector3(0, 1.5, 0))
	_block_box(pos, Vector2(2.0, 2.0), r.rotation.y)
	return r


func _weapon_board(pos: Vector3, rot_y: float, weapon: String, price: int, with_post: bool) -> void:
	var w: Dictionary = Items.WEAPONS[weapon]
	var r := _root(pos, rot_y)
	if with_post:
		_cy(r, 0.12, 0.15, 2.2, Mats.bark(), Vector3(0, 1.1, -0.15))
		_solid(r, Vector3(0.4, 2.2, 0.4), Vector3(0, 1.1, -0.15))
		_block(pos, 0.3)
	_bx(r, Vector3(1.25, 0.8, 0.1), Mats.flat("wall_board", Color(0.22, 0.15, 0.09), 0.85, 0.0), Vector3(0, 1.6, 0.0))
	var sz: Vector3 = w["size"]
	_bx(r, Vector3(minf(sz.z * 1.4, 1.1), sz.y * 1.8, 0.04), Mats.flat("wall_chalk", Color(0.9, 0.85, 0.7), 0.6, 0.0, Color(1.0, 0.75, 0.4), 1.6), Vector3(0, 1.6, 0.07))
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.7, 0.4)
	light.light_energy = 1.2
	light.omni_range = 4.0
	r.add_child(light)
	light.position = Vector3(0, 1.6, 0.8)
	var lbl := _price_label("%s · %d" % [w["name"], price])
	r.add_child(lbl)
	lbl.position = Vector3(0, 2.4, 0.1)
	var face := Vector3(sin(rot_y), 0, cos(rot_y))
	buyables.append({"type": "wall", "weapon": weapon, "pos": pos + face * 0.9, "price": price, "label": lbl})


func _ammo_crate(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	_bx(r, Vector3(1.3, 0.7, 0.8), Mats.flat("ammo_crate", Color(0.16, 0.2, 0.1), 0.7, 0.2), Vector3(0, 0.35, 0))
	_bx(r, Vector3(1.32, 0.12, 0.82), Mats.flat("ammo_stripe", Color(0.6, 0.5, 0.1), 0.6, 0.1, Color(0.6, 0.45, 0.05), 0.4), Vector3(0, 0.55, 0))
	_lamp(r, Vector3(0, 1.3, 0.2), 0.8, 4.0)
	var lbl := _price_label("Cajón de munición · 600")
	r.add_child(lbl)
	lbl.position = Vector3(0, 1.8, 0)
	_solid(r, Vector3(1.3, 0.7, 0.8), Vector3(0, 0.35, 0))
	_block(pos, 0.6)
	var face := Vector3(sin(rot_y), 0, cos(rot_y))
	buyables.append({"type": "ammo", "pos": pos + face * 1.1, "price": 600, "used": -1})


func _heal_station(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	_bx(r, Vector3(1.0, 1.6, 0.5), Mats.flat("heal_box", Color(0.75, 0.75, 0.7), 0.5, 0.1), Vector3(0, 0.8, 0))
	var red := Mats.flat("heal_cross", Color(0.6, 0.05, 0.05), 0.5, 0.0, Color(1.0, 0.1, 0.1), 2.5)
	_bx(r, Vector3(0.5, 0.14, 0.05), red, Vector3(0, 1.1, 0.26))
	_bx(r, Vector3(0.14, 0.5, 0.05), red, Vector3(0, 1.1, 0.26))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.3, 0.3)
	l.light_energy = 1.0
	l.omni_range = 4.0
	r.add_child(l)
	l.position = Vector3(0, 1.2, 0.8)
	var lbl := _price_label("Curación · 500")
	r.add_child(lbl)
	lbl.position = Vector3(0, 2.2, 0)
	_solid(r, Vector3(1.0, 1.6, 0.5), Vector3(0, 0.8, 0))
	_block(pos, 0.5)
	var face := Vector3(sin(rot_y), 0, cos(rot_y))
	buyables.append({"type": "heal", "pos": pos + face * 1.0, "price": 500, "used": -1})


func _search_crate(pos: Vector3) -> void:
	var r := _root(pos, rng.randf() * TAU)
	_bx(r, Vector3(0.9, 0.6, 0.7), Mats.flat("crate", Color(0.3, 0.2, 0.11), 0.85, 0.0), Vector3(0, 0.3, 0))
	_bx(r, Vector3(0.95, 0.08, 0.1), Mats.flat("crate_band", Color(0.12, 0.1, 0.08), 0.6, 0.4), Vector3(0, 0.45, 0))
	var lbl := _price_label("Caja · registrar")
	lbl.font_size = 30
	lbl.modulate = Color(0.8, 0.75, 0.6)
	r.add_child(lbl)
	lbl.position = Vector3(0, 1.3, 0)
	_solid(r, Vector3(0.9, 0.6, 0.7), Vector3(0, 0.3, 0))
	_block(pos, 0.5)
	buyables.append({"type": "search", "pos": pos, "price": 0, "used": -1, "node": r})


func _car(pos: Vector3, rot_y: float, paint: Color, pickup: bool = false, tilt: Vector3 = Vector3.ZERO, sink: float = 0.0, burned: bool = false) -> Node3D:
	var r := _root(pos + Vector3(0, sink, 0), rot_y)
	r.rotation.x = tilt.x
	r.rotation.z = tilt.z
	var key := "car_%s" % paint.to_html(false)
	var body_mat := Mats.flat(key, paint, 0.55, 0.45) if not burned else Mats.flat("car_burned", Color(0.05, 0.045, 0.04), 0.95, 0.3)
	var glass := Mats.flat("car_glass", Color(0.015, 0.02, 0.025), 0.06, 0.85)
	var tire := Mats.flat("tire", Color(0.025, 0.025, 0.025), 0.92, 0.0)
	var rust := Mats.flat("rust", Color(0.28, 0.13, 0.06), 0.9, 0.35)
	_bx(r, Vector3(1.8, 0.7, 4.2), body_mat, Vector3(0, 0.65, 0))
	_bx(r, Vector3(1.82, 0.12, 4.22), rust, Vector3(0, 0.33, 0))
	if pickup:
		_bx(r, Vector3(1.66, 0.6, 1.5), glass, Vector3(0, 1.28, 0.9))
		_bx(r, Vector3(1.7, 0.1, 1.55), body_mat, Vector3(0, 1.62, 0.9))
		_bx(r, Vector3(0.1, 0.45, 2.0), body_mat, Vector3(-0.85, 1.2, -1.05))
		_bx(r, Vector3(0.1, 0.45, 2.0), body_mat, Vector3(0.85, 1.2, -1.05))
		_bx(r, Vector3(1.8, 0.45, 0.1), body_mat, Vector3(0, 1.2, -2.05))
	else:
		_bx(r, Vector3(1.62, 0.55, 2.1), glass, Vector3(0, 1.27, -0.1))
		_bx(r, Vector3(1.66, 0.1, 2.15), body_mat, Vector3(0, 1.6, -0.1))
	for x in [-0.88, 0.88]:
		for z in [-1.35, 1.35]:
			_cy(r, 0.38, 0.38, 0.3, tire, Vector3(x, 0.38, z), Vector3(0, 0, PI * 0.5), 12)
	if not burned:
		var lamp_mat := Mats.flat("car_lamp", Color(0.4, 0.38, 0.3), 0.3, 0.2, Color(1.0, 0.85, 0.55), 0.6 if rng.randf() < 0.5 else 0.0)
		_bx(r, Vector3(0.35, 0.18, 0.05), lamp_mat, Vector3(-0.6, 0.78, 2.11))
		_bx(r, Vector3(0.35, 0.18, 0.05), lamp_mat, Vector3(0.6, 0.78, 2.11))
	else:
		var smoke := Node3D.new()
		r.add_child(smoke)
		smoke.position = Vector3(0, 1.0, 1.4)
		Mats.make_fire(smoke, 0.35, 0.5, 0.3)
	_solid(r, Vector3(1.9, 1.7, 4.4), Vector3(0, 0.85, 0))
	_block_box(pos, Vector2(0.95, 2.2), rot_y)
	return r


func _trunk_buy(car: Node3D) -> void:
	var back := car.to_global(Vector3(0, 0, -3.0))
	back.y = 0.0
	var lbl := _price_label("Maletero · 250")
	car.add_child(lbl)
	lbl.position = Vector3(0, 2.2, -1.6)
	buyables.append({"type": "trunk", "pos": back, "price": 250, "used": -1})


func _watchtower(pos: Vector3) -> void:
	var r := _root(pos, rng.randf() * TAU)
	var w := _wood()
	for x in [-1.1, 1.1]:
		for z in [-1.1, 1.1]:
			_cy(r, 0.12, 0.15, 5.0, Mats.bark(), Vector3(x, 2.5, z))
			_solid(r, Vector3(0.35, 5.0, 0.35), Vector3(x, 2.5, z))
			var leg := r.to_global(Vector3(x, 0, z))
			_block(Vector3(leg.x, 0, leg.z), 0.25)
	_bx(r, Vector3(3.0, 0.2, 3.0), w, Vector3(0, 5.0, 0))
	for i in 4:
		var a := float(i) * PI * 0.5
		_bx(r, Vector3(3.0, 0.6, 0.1), w, Vector3(sin(a) * 1.45, 5.4, cos(a) * 1.45), Vector3(0, a, 0))
	var roof := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(3.6, 1.2, 3.6)
	roof.mesh = pm
	roof.material_override = Mats.flat("thatch", Color(0.16, 0.12, 0.06), 0.95, 0.0)
	r.add_child(roof)
	roof.position = Vector3(0, 6.7, 0)
	_bx(r, Vector3(0.6, 5.0, 0.08), w, Vector3(0, 2.5, 1.35), Vector3(0.15, 0, 0))
	_lamp(r, Vector3(0, 5.6, 0), 2.0, 11.0)


func _sawmill(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	_bx(r, Vector3(1.6, 0.9, 4.0), _wood(), Vector3(0, 0.45, 0))
	_cy(r, 0.45, 0.48, 3.6, Mats.bark(), Vector3(0, 1.35, 0.2), Vector3(PI * 0.5, 0, 0))
	_cy(r, 0.7, 0.7, 0.05, Mats.flat("blade", Color(0.4, 0.4, 0.42), 0.3, 0.9), Vector3(0, 1.15, -1.3), Vector3(0, 0, PI * 0.5), 24)
	var dust := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.9
	sm.height = 0.5
	dust.mesh = sm
	dust.material_override = Mats.flat("sawdust", Color(0.42, 0.33, 0.2), 0.95, 0.0)
	r.add_child(dust)
	dust.position = Vector3(1.4, 0.1, -1.2)
	_solid(r, Vector3(1.7, 1.6, 4.1), Vector3(0, 0.8, 0))
	_block_box(pos, Vector2(0.85, 2.05), rot_y)


func _gas_station(pos: Vector3) -> void:
	var r := _root(pos, 0.0)
	var wall := Mats.flat("gas_wall", Color(0.45, 0.44, 0.4), 0.8, 0.05)
	var red := Mats.flat("gas_red", Color(0.45, 0.06, 0.05), 0.6, 0.3)
	_bx(r, Vector3(3.0, 2.6, 2.4), wall, Vector3(0, 1.3, 0))
	_bx(r, Vector3(1.6, 0.8, 0.05), Mats.flat("car_glass", Color(0.015, 0.02, 0.025), 0.06, 0.85), Vector3(-0.5, 1.6, 1.22))
	_bx(r, Vector3(0.8, 1.9, 0.05), Mats.flat("hole", Color(0.01, 0.01, 0.01), 1.0), Vector3(0.9, 0.95, 1.22))
	_bx(r, Vector3(3.3, 0.15, 2.7), red, Vector3(0, 2.68, 0))
	for x in [-2.6, 2.6]:
		_cy(r, 0.16, 0.16, 3.5, Mats.flat("pillar", Color(0.5, 0.5, 0.5), 0.6, 0.5), Vector3(x, 1.75, 4.0))
		_solid(r, Vector3(0.4, 3.5, 0.4), Vector3(x, 1.75, 4.0))
		_block(pos + Vector3(x, 0, 4.0), 0.25)
	_bx(r, Vector3(6.6, 0.3, 3.4), wall, Vector3(0, 3.6, 4.0))
	_bx(r, Vector3(6.62, 0.14, 3.42), red, Vector3(0, 3.42, 4.0))
	for x in [-1.1, 1.1]:
		_bx(r, Vector3(0.6, 1.4, 0.5), red, Vector3(x, 0.7, 4.0))
		_bx(r, Vector3(0.4, 0.25, 0.05), Mats.flat("pump_screen", Color(0.1, 0.12, 0.1), 0.4, 0.0, Color(0.3, 0.9, 0.4), 0.3 if x < 0 else 0.0), Vector3(x, 1.15, 4.26))
		_solid(r, Vector3(0.6, 1.4, 0.5), Vector3(x, 0.7, 4.0))
		_block(pos + Vector3(x, 0, 4.0), 0.4)
	var sign := _price_label("GASOLINA")
	sign.modulate = Color(0.8, 0.3, 0.2, 0.8)
	sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	r.add_child(sign)
	sign.position = Vector3(0, 3.6, 5.75)
	_lamp(r, Vector3(0, 3.3, 4.0), 2.2, 10.0)
	_solid(r, Vector3(3.0, 2.6, 2.4), Vector3(0, 1.3, 0))
	_block_box(pos, Vector2(1.5, 1.2), 0.0)


func _dock(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	_bx(r, Vector3(1.8, 0.1, 6.0), _wood(), Vector3(0, 0.28, 0))
	for x in [-0.85, 0.85]:
		for z in [-2.7, 0.0, 2.7]:
			_cy(r, 0.09, 0.1, 1.2, Mats.bark(), Vector3(x, 0.0, z))
	_block_box(pos, Vector2(0.9, 3.0), rot_y)


func _boat(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.is_hemisphere = true
	mi.mesh = sm
	mi.material_override = _wood()
	r.add_child(mi)
	mi.scale = Vector3(0.85, 0.5, 2.2)
	mi.position = Vector3(0, 0.0, 0)
	_solid(r, Vector3(1.7, 0.6, 4.2), Vector3(0, 0.3, 0))
	_block_box(pos, Vector2(0.85, 2.1), rot_y)


func _cart(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	_bx(r, Vector3(1.0, 0.4, 1.4), _wood(), Vector3(0, 0.6, 0), Vector3(0.2, 0, 0))
	_cy(r, 0.32, 0.32, 0.12, Mats.flat("tire", Color(0.025, 0.025, 0.025), 0.92, 0.0), Vector3(0, 0.32, 0.8), Vector3(0, 0, PI * 0.5), 12)
	_bx(r, Vector3(0.06, 0.06, 1.2), Mats.bark(), Vector3(-0.4, 0.55, -1.1), Vector3(-0.3, 0, 0))
	_bx(r, Vector3(0.06, 0.06, 1.2), Mats.bark(), Vector3(0.4, 0.55, -1.1), Vector3(-0.3, 0, 0))
	_solid(r, Vector3(1.0, 0.9, 1.6), Vector3(0, 0.45, 0))
	_block(pos, 0.9)


func _campfire(pos: Vector3) -> void:
	var r := _root(pos, 0.0)
	for i in 8:
		var a := TAU * float(i) / 8.0
		var st := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.22
		sm.height = 0.3
		st.mesh = sm
		st.material_override = Mats.rock()
		r.add_child(st)
		st.position = Vector3(cos(a) * 0.7, 0.1, sin(a) * 0.7)
	var f := Node3D.new()
	r.add_child(f)
	Mats.make_fire(f, 0.45, 1.1, 0.7)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.5, 0.2)
	l.light_energy = 2.4
	l.omni_range = 10.0
	l.light_volumetric_fog_energy = 1.5
	r.add_child(l)
	l.position = Vector3(0, 1.2, 0)
	fire_lights.append(l)
	fire_base.append(l.light_energy)
	Sfx.loop_3d("fire", r, -8.0, 16.0)
	_solid(r, Vector3(1.6, 0.6, 1.6), Vector3(0, 0.3, 0))
	_block(pos, 0.9)


func _shed(pos: Vector3, face_to: Vector3) -> void:
	var r := _root(pos, _face(pos, face_to))
	for x in [-1.4, 1.4]:
		_cy(r, 0.1, 0.12, 2.4, Mats.bark(), Vector3(x, 1.2, 0.9))
		_cy(r, 0.1, 0.12, 2.0, Mats.bark(), Vector3(x, 1.0, -0.9))
	_bx(r, Vector3(3.3, 0.1, 2.4), Mats.flat("thatch", Color(0.16, 0.12, 0.06), 0.95, 0.0), Vector3(0, 2.25, 0), Vector3(-0.2, 0, 0))
	for i in 5:
		_cy(r, 0.18, 0.2, 2.6, Mats.bark(), Vector3(-0.9 + (i % 3) * 0.4, 0.2 + int(i / 3) * 0.36, -0.4 + (i % 2) * 0.1), Vector3(0, 0, PI * 0.5), 8)
	_solid(r, Vector3(3.0, 2.3, 2.0), Vector3(0, 1.15, 0))
	_block_box(pos, Vector2(1.5, 1.0), r.rotation.y)


func _cabin(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	var wood := Mats.bark()
	var walls := [
		[Vector3(0, 1.4, -3.0), Vector3(8.0, 2.8, 0.4)],
		[Vector3(-4.0, 1.4, 0), Vector3(0.4, 2.8, 6.0)],
		[Vector3(4.0, 1.4, 0), Vector3(0.4, 2.8, 6.0)],
		[Vector3(-2.6, 1.4, 3.0), Vector3(2.8, 2.8, 0.4)],
		[Vector3(2.6, 1.4, 3.0), Vector3(2.8, 2.8, 0.4)],
	]
	for wdef in walls:
		_bx(r, wdef[1], wood, wdef[0])
		_solid(r, wdef[1], wdef[0])
		_block_wall(r, wdef[0], wdef[1])
	var roof := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(9.0, 2.2, 7.0)
	roof.mesh = pm
	roof.material_override = Mats.flat("roof", Color(0.12, 0.09, 0.07), 0.9, 0.0)
	r.add_child(roof)
	roof.position = Vector3(0, 3.9, 0)
	_lamp(r, Vector3(0, 2.2, 0), 2.0, 7.0)
	_lamp(r, Vector3(1.6, 2.3, 3.4), 1.2, 5.0)


func _chapel(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	var stone := Mats.rock()
	var parts := [
		[Vector3(7.0, 4.0, 0.5), Vector3(0, 2.0, -4.0)],
		[Vector3(0.5, 3.2, 8.0), Vector3(-3.5, 1.6, 0)],
		[Vector3(0.5, 2.0, 5.0), Vector3(3.5, 1.0, -1.5)],
		[Vector3(1.2, 4.5, 0.6), Vector3(-2.6, 2.25, 4.0)],
		[Vector3(1.2, 3.0, 0.6), Vector3(2.6, 1.5, 4.0)],
	]
	for p in parts:
		_bx(r, p[0], stone, p[1])
		_solid(r, p[0], p[1])
		_block_wall(r, p[1], p[0])
	_bx(r, Vector3(3.6, 0.7, 0.6), stone, Vector3(-0.9, 4.3, 4.0), Vector3(0, 0, 0.12))
	for i in 3:
		_cy(r, 0.14, 0.16, 7.6, Mats.bark(), Vector3(0, 4.1, -2.5 + i * 2.2), Vector3(0, 0, PI * 0.5), 8)
	_cy(r, 0.14, 0.16, 6.0, Mats.bark(), Vector3(1.0, 1.4, 1.5), Vector3(0.3, 0.4, 1.0), 8)
	for i in 6:
		var rub := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.4
		sm.height = 0.5
		rub.mesh = sm
		rub.material_override = stone
		r.add_child(rub)
		rub.position = Vector3(rng.randf_range(2.0, 4.2), 0.15, rng.randf_range(0.0, 3.5))
	var l := OmniLight3D.new()
	l.light_color = Color(0.5, 0.7, 1.0)
	l.light_energy = 1.4
	l.omni_range = 9.0
	l.light_volumetric_fog_energy = 2.0
	r.add_child(l)
	l.position = Vector3(0, 3.0, 0)


## Bloquea en la rejilla solo un muro (posición y tamaño locales a `root`). Las estructuras
## huecas quedan transitables por dentro: una criatura que entra puede salir por la puerta.
func _block_wall(root: Node3D, local_pos: Vector3, size: Vector3) -> void:
	var g := root.to_global(Vector3(local_pos.x, 0, local_pos.z))
	_block_box(Vector3(g.x, 0, g.z), Vector2(size.x * 0.5, size.z * 0.5), root.rotation.y)


func _graves(c: Vector3) -> void:
	var stone := Mats.rock()
	var placed := 0
	var tries := 0
	while placed < 28 and tries < 400:
		tries += 1
		var p := c + Vector3(rng.randf_range(-12, 12) * S, 0, rng.randf_range(-11, 6) * S)
		if absf(p.x - c.x) < 2.5 or not _free_at(p, 1.0):
			continue   # deja libre el pasillo central
		_block(p, 0.6)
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
		placed += 1


# ------------------------------------------------------------------ v0.4a4: estilo «pintado + realista»


## Pinta el suelo según el trazado: tierra en senderos, hierba en claros, hojarasca en el bosque
## y grava en la carretera. Se guarda en una textura de N×N que lee ground.gdshader.
func _ground_layout() -> void:
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var road: Array = paths[2][2] if map_id == 0 else []
	var road_half: float = float(paths[2][1]) * 0.5
	for c in N * N:
		var cc := cell_center(c)
		var p := Vector2(cc.x, cc.z)
		var r := 0.0
		var g := 0.0
		var b := 0.0
		var a := 0.0
		if walk[c] == 0:
			b = 1.0
		else:
			var in_clear := false
			for cl in clearings:
				var dd: float = p.distance_to(cl[0]) / float(cl[1])
				if dd < 1.0:
					in_clear = true
					g = 1.0
					r = maxf(r, (1.0 - smoothstep(0.15, 0.45, dd)) * 0.75)   # centro pisoteado
			if not in_clear:
				r = 1.0
				if map_id == 2:
					a = 0.7   # suelo de mina: grava y tierra
					r = 0.6
				elif not road.is_empty() and _dist_poly(p, road) < road_half:
					a = 1.0
					r = 0.25
			if _edge_depth_inside(c) == 1:
				b = 0.6
				g *= 0.7
		img.set_pixel(c % N, c / N, Color(r, g, b, a))
	img.resize(N * 2, N * 2, Image.INTERPOLATE_BILINEAR)
	var m := Mats.ground()
	m.set_shader_parameter("layout_tex", ImageTexture.create_from_image(img))
	m.set_shader_parameter("map_half", HALF)
	var pp := Vector3(9999, 0, 9999)
	var pr := 0.0
	if map_id == 0:
		pp = POND_POS
		pr = POND_R
	elif map_id == 1:
		pp = waters[0][0]
		pr = waters[0][1]
	m.set_shader_parameter("pond_pos", pp)
	m.set_shader_parameter("pond_r", pr)


func _veg_mat() -> StandardMaterial3D:
	var m := Mats.flat("veg", Color(1, 1, 1), 0.85, 0.0)
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.backlight_enabled = true
	m.backlight = Color(0.12, 0.16, 0.05)
	return m


## Mata de hierba: hojas finas en abanico, base oscura y punta clara (degradado pintado).
func _tuft_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var a := TAU * float(i) / 7.0 + rng.randf_range(-0.3, 0.3)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a)) * 0.045
		var h := rng.randf_range(0.3, 0.55)
		var base := out * 0.05
		st.set_normal(Vector3.UP)
		st.set_color(Color(0.04, 0.07, 0.025))
		st.add_vertex(base - side)
		st.set_color(Color(0.04, 0.07, 0.025))
		st.add_vertex(base + side)
		st.set_color(Color(0.36, 0.46, 0.13))
		st.add_vertex(base + out * rng.randf_range(0.08, 0.22) + Vector3(0, h, 0))
	return st.commit()


## Helecho: frondas en forma de rombo que se curvan hacia fuera.
func _fern_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var a := TAU * float(i) / 8.0 + rng.randf_range(-0.2, 0.2)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a))
		var ln := rng.randf_range(0.7, 1.1)
		var base := Vector3(0, 0.05, 0)
		var mid := out * ln * 0.5 + Vector3(0, 0.42, 0)
		var tip := out * ln + Vector3(0, 0.18, 0)
		var dark := Color(0.03, 0.06, 0.025)
		var light := Color(0.2, 0.32, 0.08)
		for tri in [[base, mid - side * 0.16, tip], [base, tip, mid + side * 0.16]]:
			for k in 3:
				st.set_normal(Vector3.UP)
				st.set_color(dark if k == 0 else light)
				st.add_vertex(tri[k])
	return st.commit()


## Detalle pequeño repartido por el mapa (sin colisión): hierba, helechos, setas que brillan,
## tocones, ramas y piedras. En calidad baja hay menos y sin sombras.
func _details() -> void:
	var hq := Settings.high_quality()
	var amount := 1.0 if hq else 0.4
	var tufts: Array[Transform3D] = []
	var ferns: Array[Transform3D] = []
	var stems: Array[Transform3D] = []
	var caps_a: Array[Transform3D] = []
	var caps_b: Array[Transform3D] = []
	var stumps: Array[Transform3D] = []
	var twigs: Array[Transform3D] = []
	var pebbles: Array[Transform3D] = []
	var grassy := map_id != 2          # mapa 3: roca y ceniza, sin hierba ni helechos
	var reeds: Array[Transform3D] = []
	for c in N * N:
		var cc := cell_center(c)
		if map_id == 1 and not wet.is_empty() and wet[c] == 1 and rng.randf() < 0.25 * amount:
			# juncos en el agua poco honda
			for i in 2:
				var rs := rng.randf_range(0.9, 1.4)
				reeds.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(rs * 0.6, rs * 2.6, rs * 0.6)), cc + Vector3(rng.randf_range(-0.7, 0.7), 0.02, rng.randf_range(-0.7, 0.7))))
		if walk[c] == 1:
			if blocked[c] == 1:
				continue
			if not grassy:
				if rng.randf() < 0.35 * amount:
					var ps2 := rng.randf_range(0.08, 0.26)
					pebbles.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(ps2 * 1.3, ps2 * 0.6, ps2)), cc + Vector3(rng.randf_range(-0.7, 0.7), 0.02, rng.randf_range(-0.7, 0.7))))
				continue
			var edge := _edge_depth_inside(c) == 1
			var z := cell_zone[c]
			var in_clear := false
			for cl in clearings:
				if Vector2(cc.x, cc.z).distance_to(cl[0]) < float(cl[1]) * 0.85:
					in_clear = true
			# hierba: mucha en los bordes y en los claros, poca en los senderos
			var tp := (0.9 if edge else (0.45 if in_clear else 0.12)) * amount
			if z == 4 and not edge:
				tp = 0.0   # carretera
			var n_t := int(tp * 3.0 + rng.randf())
			for i in n_t:
				var p := cc + Vector3(rng.randf_range(-0.75, 0.75), 0, rng.randf_range(-0.75, 0.75))
				var s := rng.randf_range(0.7, 1.4)
				tufts.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.3), s)), p))
			if not edge and not in_clear and rng.randf() < 0.18 * amount:
				var ps := rng.randf_range(0.08, 0.2)
				pebbles.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(ps * 1.3, ps * 0.6, ps)), cc + Vector3(rng.randf_range(-0.7, 0.7), 0.02, rng.randf_range(-0.7, 0.7))))
			if rng.randf() < 0.05 * amount:
				var tl := rng.randf_range(0.6, 1.4)
				twigs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.FORWARD, PI * 0.5).scaled(Vector3(1, tl, 1)), cc + Vector3(rng.randf_range(-0.6, 0.6), 0.04, rng.randf_range(-0.6, 0.6))))
		else:
			var d := _edge_depth(c, 2)
			if d > 2 or not grassy:
				continue
			if rng.randf() < (0.55 if d == 1 else 0.3) * amount:
				var fs := rng.randf_range(0.8, 1.5)
				ferns.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * fs), cc + Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6))))
			if d == 1 and rng.randf() < 0.05:
				var ss := rng.randf_range(0.7, 1.3)
				stumps.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(ss, ss * rng.randf_range(0.6, 1.2), ss)), cc + Vector3(0, 0.3 * ss, 0)))
			if d == 1 and rng.randf() < (0.07 if map_id == 0 else 0.03) * amount:
				# grupo de 2-4 setas luminosas
				var glow_a := rng.randf() < 0.65
				for k in rng.randi_range(2, 4):
					var ms := rng.randf_range(0.6, 1.4)
					var mp := cc + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))
					stems.append(Transform3D(Basis().scaled(Vector3(ms, ms, ms)), mp + Vector3(0, 0.09 * ms, 0)))
					var cap_xf := Transform3D(Basis(Vector3(1, 0, 0), rng.randf_range(-0.2, 0.2)).scaled(Vector3(ms, ms, ms)), mp + Vector3(0, 0.18 * ms, 0))
					if glow_a:
						caps_a.append(cap_xf)
					else:
						caps_b.append(cap_xf)

	var veg := _veg_mat()
	_detail_mm(_tuft_mesh(), veg, tufts, false)
	_detail_mm(_tuft_mesh(), veg, reeds, false)
	_detail_mm(_fern_mesh(), veg, ferns, hq)
	var stem := CylinderMesh.new()
	stem.top_radius = 0.025
	stem.bottom_radius = 0.035
	stem.height = 0.18
	stem.radial_segments = 6
	_detail_mm(stem, Mats.flat("mush_stem", Color(0.75, 0.72, 0.62), 0.7, 0.0), stems, false)
	var cap := SphereMesh.new()
	cap.radius = 0.1
	cap.height = 0.1
	cap.is_hemisphere = true
	cap.radial_segments = 10
	cap.rings = 3
	_detail_mm(cap, Mats.flat("mush_cyan", Color(0.1, 0.5, 0.5), 0.5, 0.0, Color(0.2, 1.0, 0.85), 2.2), caps_a, false)
	_detail_mm(cap, Mats.flat("mush_orange", Color(0.6, 0.25, 0.05), 0.5, 0.0, Color(1.0, 0.45, 0.1), 2.0), caps_b, false)
	var stump := CylinderMesh.new()
	stump.top_radius = 0.38
	stump.bottom_radius = 0.48
	stump.height = 0.6
	stump.radial_segments = 9
	_detail_mm(stump, Mats.bark(), stumps, hq)
	var twig := CylinderMesh.new()
	twig.top_radius = 0.02
	twig.bottom_radius = 0.04
	twig.height = 1.0
	twig.radial_segments = 5
	_detail_mm(twig, Mats.bark(), twigs, false)
	var pebble := SphereMesh.new()
	pebble.radius = 1.0
	pebble.height = 2.0
	pebble.radial_segments = 7
	pebble.rings = 4
	_detail_mm(pebble, Mats.rock(), pebbles, false)


func _detail_mm(mesh: Mesh, mat: Material, xfs: Array[Transform3D], shadows: bool) -> void:
	if xfs.is_empty():
		return
	# Bloques de 70 m: menos llamadas de dibujo (importante en el teléfono).
	var chunks := _chunk(xfs, FOREST_CHUNK * 2.0)
	for key in chunks:
		var arr: Array[Transform3D] = chunks[key]
		_multimesh(mesh, mat, arr, Vector3.ZERO, 1.0, shadows)


## Faroles de aceite a lo largo de los senderos (cada ~14 m, alternando lados).
func _lanterns() -> void:
	var hq := Settings.high_quality()
	var wood := Mats.bark()
	var glass := Mats.flat("lantern", Color(0.9, 0.6, 0.25), 0.4, 0.0, Color(1.0, 0.62, 0.25), 4.0)
	var metal := Mats.flat("lantern_metal", Color(0.08, 0.07, 0.06), 0.5, 0.7)
	var count := 0
	for pi in paths.size():
		var pts: Array = paths[pi][2]
		var half: float = float(paths[pi][1]) * 0.5
		var side := 1.0
		var carry := 7.0
		for seg in pts.size() - 1:
			var a: Vector2 = pts[seg]
			var b: Vector2 = pts[seg + 1]
			var length := a.distance_to(b)
			var dir := (b - a) / length
			var t := carry
			while t < length:
				var m := a + dir * t
				var off := dir.orthogonal() * (half - 0.9) * side
				var p := Vector3(m.x + off.x, 0, m.y + off.y)
				side = -side
				t += 14.0
				if not _free_at(p, 0.0):
					continue
				var r := _root(p, rng.randf() * TAU)
				_cy(r, 0.07, 0.09, 2.3, wood, Vector3(0, 1.15, 0))
				_bx(r, Vector3(0.6, 0.06, 0.06), wood, Vector3(0.25, 2.2, 0))
				_bx(r, Vector3(0.22, 0.3, 0.22), glass, Vector3(0.48, 1.95, 0))
				_bx(r, Vector3(0.28, 0.05, 0.28), metal, Vector3(0.48, 2.12, 0))
				_solid(r, Vector3(0.2, 2.3, 0.2), Vector3(0, 1.15, 0))
				_block(p, 0.2)
				if hq:
					var l := OmniLight3D.new()
					l.light_color = Color(1.0, 0.6, 0.28)
					l.light_energy = 1.1
					l.omni_range = 7.0
					l.light_volumetric_fog_energy = 0.8
					r.add_child(l)
					l.position = Vector3(0.48, 1.9, 0)
				count += 1
			carry = t - length


## Luciérnagas sobre cada claro (solo calidad alta).
func _fireflies() -> void:
	if not Settings.high_quality():
		return
	for cl in clearings:
		var c: Vector2 = cl[0]
		var rad: float = cl[1]
		var p := GPUParticles3D.new()
		p.amount = int(rad * 2.5)
		p.lifetime = 7.0
		p.preprocess = 7.0
		p.visibility_aabb = AABB(Vector3(-rad, -1, -rad), Vector3(rad * 2.0, 6, rad * 2.0))
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(rad * 0.8, 1.0, rad * 0.8)
		pm.direction = Vector3(0, 1, 0)
		pm.spread = 180.0
		pm.initial_velocity_min = 0.1
		pm.initial_velocity_max = 0.5
		pm.gravity = Vector3(0, 0.03, 0)
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 0.6
		pm.turbulence_noise_scale = 3.0
		pm.color = Color(2.2, 2.6, 0.7)
		pm.alpha_curve = Mats._curve([Vector2(0, 0), Vector2(0.2, 1), Vector2(0.5, 0.2), Vector2(0.7, 1), Vector2(1, 0)])
		p.process_material = pm
		p.draw_pass_1 = Mats.particle_draw("firefly", true, 0.12)
		add_child(p)
		p.position = Vector3(c.x, 1.6, c.y)


# ================================================================== v0.4a5: mapas 2 y 3
## Frente de una estructura en `pos` mirando hacia `to` (en unidades de diseño).
func _toward(pos: Vector3, x: float, z: float) -> float:
	return _face(pos, _p(x, z))


# ------------------------------------------------------------------ mapa 2 · Aldea anegada
func _decorate_m2() -> void:
	# --- Plaza de la aldea
	var h1 := _stilt_house(_p(-8, -8), _p(0, 0))
	_weapon_board(h1.to_global(Vector3(1.6, 0, 2.7)), h1.rotation.y, "shotgun", 500, true)
	var h2 := _stilt_house(_p(9, 8), _p(0, 0))
	_ammo_crate(h2.to_global(Vector3(-1.2, 0, 3.4)), h2.rotation.y)
	_stilt_house(_p(-9, 8), _p(0, 0))
	_rack(_p(-2, -10), 0.3)
	_search_crate(_p(8, -11))
	_cart(_p(-11, 0), 1.3)

	# --- Arrozal inundado
	var h3 := _stilt_house(_p(-45, -13), _p(-37, -5))
	_weapon_board(h3.to_global(Vector3(1.6, 0, 2.7)), h3.rotation.y, "smg", 1000, true)
	_rack(_p(-29, -12), 1.2)
	_rack(_p(-44, 3), 0.4)
	_search_crate(_p(-31, 3))

	# --- Molino anegado
	_mill(_p(2, -44), _p(-8, -40))
	var heal := _p(-12, -31)
	_heal_station(heal, _toward(heal, -5, -38))
	_stilt_house(_p(-14, -44), _p(-5, -38))
	_search_crate(_p(3, -32))

	# --- Muelle de pescadores
	_dock(_p(44.5, 0), PI * 0.5)
	_dock(_p(44.5, 10), PI * 0.5)
	_boat(_p(49, 5), 0.2)
	_boat(_p(52, -2), -0.5)
	var rb := _p(32, 12)
	_weapon_board(rb, _toward(rb, 38, 5), "rifle", 1200, true)
	_stilt_house(_p(33, -5), _p(38, 5))
	_rack(_p(40, 14), 2.6)
	_ammo_crate(_p(29, 1), PI * 0.5)
	_search_crate(_p(37, -5))

	# --- Iglesia hundida
	_chapel(_p(6, 49), PI)
	_graves(_p(6, 37))
	_search_crate(_p(16, 40))
	_search_crate(_p(-4, 36))

	# --- Puentes que se pueden cortar (en los dos senderos que hacen de atajo)
	_bridge(4)
	_bridge(5)


## Casa sobre pilotes: plataforma a 1,3 m, paredes de tablas, tejado de paja, escalera y farol.
func _stilt_house(pos: Vector3, face_to: Vector3) -> Node3D:
	var r := _root(pos, _face(pos, face_to))
	var w := _wood()
	var lift := 1.3
	for x in [-1.9, 1.9]:
		for z in [-1.9, 0.0, 1.9]:
			_cy(r, 0.12, 0.15, lift + 0.3, Mats.bark(), Vector3(x, (lift + 0.3) * 0.5 - 0.2, z), Vector3.ZERO, 7)
	_bx(r, Vector3(4.6, 0.2, 5.2), w, Vector3(0, lift, 0.3))
	_bx(r, Vector3(4.0, 2.3, 0.2), w, Vector3(0, lift + 1.25, -1.9))
	_bx(r, Vector3(0.2, 2.3, 4.0), w, Vector3(-1.9, lift + 1.25, 0))
	_bx(r, Vector3(0.2, 2.3, 4.0), w, Vector3(1.9, lift + 1.25, 0))
	_bx(r, Vector3(1.3, 2.3, 0.2), w, Vector3(-1.35, lift + 1.25, 1.9))
	_bx(r, Vector3(1.3, 2.3, 0.2), w, Vector3(1.35, lift + 1.25, 1.9))
	_bx(r, Vector3(1.4, 1.8, 0.1), Mats.flat("hole", Color(0.01, 0.01, 0.01), 1.0), Vector3(0, lift + 0.95, 1.85))
	# escalera
	for i in 4:
		_bx(r, Vector3(1.1, 0.08, 0.35), w, Vector3(0, lift - 0.3 - i * 0.3, 2.75 + i * 0.3))
	var roof := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(5.2, 1.7, 5.4)
	roof.mesh = pm
	roof.material_override = Mats.flat("thatch_wet", Color(0.12, 0.1, 0.06), 0.6, 0.0)
	r.add_child(roof)
	roof.position = Vector3(0, lift + 3.2, 0)
	_lamp(r, Vector3(1.0, lift + 2.0, 2.3), 2.4, 10.0)
	_solid(r, Vector3(4.2, 4.5, 4.2), Vector3(0, 2.25, 0))
	_block_box(pos, Vector2(2.1, 2.1), r.rotation.y)
	return r


## Molino de agua: torre de piedra, tejado cónico y rueda que gira hacia `wheel_to`.
func _mill(pos: Vector3, wheel_to: Vector3) -> void:
	var r := _root(pos, _face(pos, wheel_to))
	var stone := Mats.rock()
	_cy(r, 2.6, 3.0, 6.0, stone, Vector3(0, 3.0, 0), Vector3.ZERO, 12)
	_cy(r, 0.1, 3.6, 2.6, Mats.flat("roof", Color(0.12, 0.09, 0.07), 0.9, 0.0), Vector3(0, 7.3, 0), Vector3.ZERO, 12)
	_bx(r, Vector3(1.2, 2.0, 0.2), Mats.flat("hole", Color(0.01, 0.01, 0.01), 1.0), Vector3(0, 1.0, -2.75), Vector3(0, PI, 0))
	_lamp(r, Vector3(0, 4.6, 3.0), 1.6, 8.0)
	var wheel := Node3D.new()
	r.add_child(wheel)
	wheel.position = Vector3(0, 2.4, 3.6)
	wheel.rotation.y = PI * 0.5
	var w := _wood()
	_cy(wheel, 2.3, 2.3, 0.15, w, Vector3(0, 0, -0.45), Vector3(PI * 0.5, 0, 0), 16)
	_cy(wheel, 2.3, 2.3, 0.15, w, Vector3(0, 0, 0.45), Vector3(PI * 0.5, 0, 0), 16)
	for i in 8:
		var a := TAU * float(i) / 8.0
		_bx(wheel, Vector3(0.12, 2.3, 1.0), w, Vector3(cos(a) * 1.2, sin(a) * 1.2, 0), Vector3(0, 0, a + PI * 0.5))
	_spinners.append(wheel)
	_solid(r, Vector3(5.6, 6, 5.6), Vector3(0, 3, 0))
	_block(pos, 3.0)
	_block(r.to_global(Vector3(0, 0, 3.6)), 1.4)


## Secadero de redes: dos postes, travesaño y red colgando.
func _rack(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	for x in [-1.6, 1.6]:
		_cy(r, 0.08, 0.1, 2.4, Mats.bark(), Vector3(x, 1.2, 0), Vector3.ZERO, 6)
	_cy(r, 0.06, 0.06, 3.6, Mats.bark(), Vector3(0, 2.3, 0), Vector3(0, 0, PI * 0.5), 6)
	var net := Mats.flat("net", Color(0.3, 0.28, 0.2), 0.9, 0.0)
	net.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	net.albedo_color = Color(0.3, 0.28, 0.2, 0.75)
	_bx(r, Vector3(3.0, 1.5, 0.03), net, Vector3(0, 1.5, 0), Vector3(0.08, 0, 0))
	_solid(r, Vector3(3.4, 2.4, 0.3), Vector3(0, 1.2, 0))
	_block_box(pos, Vector2(1.7, 0.3), rot_y)


## Agua: la profunda bloquea el paso; la poco honda es transitable pero frena (×0,6).
func _waters() -> void:
	waters.clear()
	for wd in M2_WATERS:
		waters.append([_p(wd[0].x, wd[0].y), float(wd[1]) * S, wd[2]])
	wet.resize(N * N)
	wet.fill(0)
	# Agua poco honda: color turbio (se ve el fondo); en calidad baja no hay reflejos en tiempo real.
	var shallow_mat := Mats.water().duplicate() as ShaderMaterial
	shallow_mat.set_shader_parameter("deep_color", Color(0.07, 0.09, 0.1))
	var deep_mat: Material = Mats.water()
	if not Settings.high_quality():
		deep_mat = Mats.water().duplicate()
		(deep_mat as ShaderMaterial).set_shader_parameter("deep_color", Color(0.03, 0.045, 0.055))
	for wa in waters:
		var c: Vector3 = wa[0]
		var rad: float = wa[1]
		var mi := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = rad
		cyl.bottom_radius = rad
		cyl.height = 0.05
		cyl.radial_segments = 40
		mi.mesh = cyl
		mi.material_override = deep_mat if wa[2] else shallow_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mi.position = c + Vector3(0, 0.05 if wa[2] else 0.07, 0)
		if wa[2]:
			_block(c, rad + 0.6)
			for i in 12:
				var a := TAU * float(i) / 12.0 + rng.randf_range(-0.1, 0.1)
				var rp := c + Vector3(cos(a), 0, sin(a)) * (rad + rng.randf_range(0.0, 0.8))
				if _free_at(rp, 0.0):
					_rock_at(rp, rng.randf_range(0.5, 1.0))
			continue
		for cc in N * N:
			if cell_center(cc).distance_to(c) < rad - 0.3:
				wet[cc] = 1
	if Settings.high_quality():
		var probe := ReflectionProbe.new()
		probe.size = Vector3(HALF * 2.0, 20.0, HALF * 2.0)
		probe.update_mode = ReflectionProbe.UPDATE_ONCE
		probe.interior = false
		add_child(probe)
		probe.position = Vector3(0, 6, 0)


## Lluvia (mapa 2) o ceniza que cae (mapa 3). Sigue al jugador; menos partículas en calidad baja.
func _falling(kind: String) -> void:
	var hq := Settings.high_quality()
	var p := GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(24, 0.5, 18)
	if kind == "rain":
		p.amount = 900 if hq else 300
		p.lifetime = 0.5
		pm.direction = Vector3(0.12, -1, 0)
		pm.spread = 3.0
		pm.initial_velocity_min = 20.0
		pm.initial_velocity_max = 24.0
		pm.gravity = Vector3(0, -9.8, 0)
		var q := QuadMesh.new()
		q.size = Vector2(0.03, 0.5)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		m.billboard_keep_scale = true
		m.albedo_color = Color(0.7, 0.8, 1.0, 0.16)
		m.disable_receive_shadows = true
		q.material = m
		p.draw_pass_1 = q
		Sfx.loop_2d("rain", self, -9.0)
	else:
		p.amount = 500 if hq else 180
		p.lifetime = 6.0
		p.preprocess = 6.0
		pm.direction = Vector3(0.2, -1, 0.1)
		pm.spread = 30.0
		pm.initial_velocity_min = 0.6
		pm.initial_velocity_max = 1.6
		pm.gravity = Vector3(0, -0.5, 0)
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 0.4
		pm.color = Color(0.7, 0.66, 0.62, 0.8)
		p.draw_pass_1 = Mats.particle_draw("ash", false, 0.09)
		# brasas sueltas entre la ceniza
		var em := GPUParticles3D.new()
		var epm := ParticleProcessMaterial.new()
		epm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		epm.emission_box_extents = Vector3(24, 0.5, 18)
		epm.direction = Vector3(0, -1, 0)
		epm.spread = 40.0
		epm.initial_velocity_min = 0.5
		epm.initial_velocity_max = 1.2
		epm.gravity = Vector3(0, -0.3, 0)
		epm.color = Color(2.5, 0.9, 0.3)
		em.process_material = epm
		em.amount = 60 if hq else 25
		em.lifetime = 7.0
		em.preprocess = 7.0
		em.draw_pass_1 = Mats.particle_draw("ember_fall", true, 0.07)
		em.visibility_aabb = AABB(Vector3(-30, -20, -30), Vector3(60, 25, 60))
		add_child(em)
		_follow.append(em)
	p.process_material = pm
	p.visibility_aabb = AABB(Vector3(-30, -20, -30), Vector3(60, 25, 60))
	add_child(p)
	_follow.append(p)


# ------------------------------------------------------------------ mapa 3 · Minas de ceniza
func _decorate_m3() -> void:
	# --- Boca de la mina
	var hut := _hut(_p(-7, -7), _p(0, 0))
	_weapon_board(hut.to_global(Vector3(1.35, 0, 2.08)), hut.rotation.y, "shotgun", 500, false)
	var ac := _p(8, -6)
	_ammo_crate(ac, _toward(ac, 0, 0))
	buyables.back()["power"] = true
	_minecart(_p(-6, 6), 0.4, true)
	_minecart(_p(8, 5), 1.9, false)
	_search_crate(_p(3, 9))
	_shed(_p(-10, 2), Vector3.ZERO)

	# --- Galería de vagonetas
	_minecart(_p(-42, 0), 0.2, true)
	_minecart(_p(-34, 9), 2.4, true)
	_minecart(_p(-45, 8), 1.1, false)
	var sb := _p(-38, -4)
	_weapon_board(sb, _toward(sb, -38, 4), "smg", 1000, true)
	_search_crate(_p(-31, 1))

	# --- Sala del generador
	_generator(_p(4, -40), PI * 0.0)
	var hs := _p(11, -33)
	_heal_station(hs, _toward(hs, 4, -36))
	buyables.back()["power"] = true
	_search_crate(_p(-3, -32))

	# --- Pozo de ceniza
	var rb := _p(30, -13)
	_weapon_board(rb, _toward(rb, 38, -6), "rifle", 1200, true)
	_minecart(_p(31, 0), 0.9, true)
	_search_crate(_p(46, 0))

	# --- Veta profunda
	_crystals(_p(22, 38), 2.6)
	_crystals(_p(28, 31), 1.6)
	_crystals(_p(15, 40), 1.4)
	var a2 := _p(14, 32)
	_ammo_crate(a2, _toward(a2, 22, 36))
	buyables.back()["power"] = true
	_search_crate(_p(28, 42))


## Paredes de roca en lugar de bosque: bloques bajos en el borde (no tapan) y altos detrás.
func _rock_walls() -> void:
	var low: Array[Transform3D] = []
	var high: Array[Transform3D] = []
	for c in N * N:
		if walk[c] == 1:
			continue
		var d := _edge_depth(c, 4)
		var cc := cell_center(c) + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))
		var rot := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.25, 0.25))
		if d == 1:
			if rng.randf() < 0.75:
				var sc := Vector3(rng.randf_range(1.0, 1.7), rng.randf_range(0.9, 1.9), rng.randf_range(1.0, 1.7))
				low.append(Transform3D(rot.scaled(sc), cc + Vector3(0, sc.y * 0.3, 0)))
		elif d <= 3:
			if rng.randf() < 0.45:
				var sc2 := Vector3(rng.randf_range(1.4, 2.3), rng.randf_range(2.0, 3.6), rng.randf_range(1.4, 2.3))
				high.append(Transform3D(rot.scaled(sc2), cc + Vector3(0, sc2.y * 0.35, 0)))
		elif rng.randf() < 0.06:
			var sc3 := Vector3.ONE * rng.randf_range(2.0, 3.0)
			high.append(Transform3D(rot.scaled(sc3), cc + Vector3(0, sc3.y * 0.3, 0)))
	var rock := SphereMesh.new()
	rock.radius = 1.0
	rock.height = 1.6
	rock.radial_segments = 9
	rock.rings = 5
	var lc := _chunk(low)
	for key in lc:
		_multimesh(rock, Mats.rock(), lc[key], Vector3.ZERO, 1.0, false)
	var hc := _chunk(high)
	for key in hc:
		_multimesh(rock, Mats.rock(), hc[key], Vector3.ZERO, 1.0, Settings.high_quality())


## Pozo de ceniza: agujero oscuro con resplandor de brasas en el fondo.
func _pit() -> void:
	var c := _p(M3_PIT.x, M3_PIT.y)
	var rad := 4.0 * S
	var r := _root(c, 0.0)
	_cy(r, rad, rad, 0.04, Mats.flat("pit", Color(0.0, 0.0, 0.0), 1.0, 0.0, Color(0.5, 0.1, 0.02), 0.6), Vector3(0, 0.03, 0), Vector3.ZERO, 32)
	_cy(r, rad * 0.55, rad * 0.55, 0.05, Mats.flat("pit_core", Color(0.0, 0.0, 0.0), 1.0, 0.0, Color(1.0, 0.3, 0.05), 1.6), Vector3(0, 0.04, 0), Vector3.ZERO, 24)
	var f := Node3D.new()
	r.add_child(f)
	Mats.make_fire(f, rad * 0.35, 1.6, 0.5)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.4, 0.12)
	l.light_energy = 3.0
	l.omni_range = rad + 9.0
	l.light_volumetric_fog_energy = 2.5
	r.add_child(l)
	l.position = Vector3(0, 1.5, 0)
	fire_lights.append(l)
	fire_base.append(l.light_energy)
	Sfx.loop_3d("fire", r, -6.0, 22.0)
	_block(c, rad + 0.5)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = rad
	cyl.height = 3.0
	cs.shape = cyl
	body.add_child(cs)
	r.add_child(body)
	body.position = Vector3(0, 1.5, 0)
	for i in 16:
		var a := TAU * float(i) / 16.0 + rng.randf_range(-0.1, 0.1)
		_rock_at(c + Vector3(cos(a), 0, sin(a)) * (rad + rng.randf_range(0.2, 0.9)), rng.randf_range(0.5, 1.0))


## Bidones con fuego al borde de los túneles (luz parpadeante).
func _fire_barrels(count: int) -> void:
	var cands: Array[int] = []
	for c in N * N:
		if walk[c] == 1 and blocked[c] == 0 and _edge_depth_inside(c) == 1:
			cands.append(c)
	var placed: Array[Vector3] = []
	var tries := 0
	var rust := Mats.flat("rust", Color(0.28, 0.13, 0.06), 0.9, 0.35)
	while placed.size() < count and tries < 800 and not cands.is_empty():
		tries += 1
		var p := cell_center(cands[rng.randi() % cands.size()])
		var ok := _free_at(p, 0.6)
		for q in placed:
			if p.distance_to(q) < 18.0:
				ok = false
		for g in gate_points:
			if p.distance_to(g) < 6.0:
				ok = false
		if not ok:
			continue
		var r := _root(p, 0.0)
		_cy(r, 0.38, 0.36, 1.0, rust, Vector3(0, 0.5, 0), Vector3.ZERO, 10)
		var f := Node3D.new()
		r.add_child(f)
		f.position = Vector3(0, 1.0, 0)
		Mats.make_fire(f, 0.3, 0.9, 0.6)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.5, 0.2)
		l.light_energy = 2.2
		l.omni_range = 10.0
		l.light_volumetric_fog_energy = 1.2
		r.add_child(l)
		l.position = Vector3(0, 1.8, 0)
		fire_lights.append(l)
		fire_base.append(l.light_energy)
		_solid(r, Vector3(0.8, 1.0, 0.8), Vector3(0, 0.5, 0))
		_block(p, 0.45)
		placed.append(p)


## Entibado de los túneles: dos postes y una viga cada ~7 m, con bombilla que se enciende con el
## generador. Vías con traviesas en los túneles de vagonetas. Todo con MultiMesh (pocas llamadas).
func _supports() -> void:
	var hq := Settings.high_quality()
	var posts: Array[Transform3D] = []
	var beams: Array[Transform3D] = []
	var bulbs: Array[Transform3D] = []
	var rails: Array[Transform3D] = []
	var sleepers: Array[Transform3D] = []
	var count := 0
	for pi in paths.size():
		var pts: Array = paths[pi][2]
		var half: float = float(paths[pi][1]) * 0.5
		var with_rails := pi in [0, 3, 5]
		var carry := 3.0
		for seg in pts.size() - 1:
			var a: Vector2 = pts[seg]
			var b: Vector2 = pts[seg + 1]
			var length := a.distance_to(b)
			var dir := (b - a) / length
			var side := dir.orthogonal()
			var ang := atan2(dir.x, dir.y)
			var bs := Basis(Vector3.UP, ang)
			if with_rails:
				var mid := (a + b) * 0.5
				for o in [-0.55, 0.55]:
					var rp: Vector2 = mid + side * o
					rails.append(Transform3D(bs * Basis.from_scale(Vector3(1, 1, length + 0.6)), Vector3(rp.x, 0.07, rp.y)))
				var t2 := 0.4
				while t2 < length:
					var sp := a + dir * t2
					sleepers.append(Transform3D(bs, Vector3(sp.x, 0.03, sp.y)))
					t2 += 1.1
			var t := carry
			while t < length:
				var m := a + dir * t
				t += 7.0
				if _region_zone(m) == -1:
					continue
				var in_clear := false
				for cl in clearings:
					if m.distance_to(cl[0]) < float(cl[1]) - 1.0:
						in_clear = true
				if in_clear:
					continue
				for o in [-1.0, 1.0]:
					var pp: Vector2 = m + side * (half + 0.25) * o
					posts.append(Transform3D(bs, Vector3(pp.x, 1.75, pp.y)))
				beams.append(Transform3D(bs * Basis.from_scale(Vector3(half * 2.0 + 1.2, 1, 1)), Vector3(m.x, 3.55, m.y)))
				bulbs.append(Transform3D(bs, Vector3(m.x, 3.15, m.y)))
				if count % (2 if hq else 4) == 0:
					var l := OmniLight3D.new()
					l.light_color = Color(1.0, 0.75, 0.45)
					l.light_energy = 1.8
					l.omni_range = 9.0
					l.light_volumetric_fog_energy = 0.8
					add_child(l)
					l.position = Vector3(m.x, 3.0, m.y)
					_power_lights.append(l)
				count += 1
			carry = t - length
	var post := BoxMesh.new()
	post.size = Vector3(0.3, 3.5, 0.3)
	var beam := BoxMesh.new()
	beam.size = Vector3(1.0, 0.3, 0.32)
	var bulb := BoxMesh.new()
	bulb.size = Vector3(0.2, 0.3, 0.2)
	var rail := BoxMesh.new()
	rail.size = Vector3(0.08, 0.08, 1.0)
	var sleeper := BoxMesh.new()
	sleeper.size = Vector3(1.6, 0.06, 0.22)
	_detail_mm(post, Mats.bark(), posts, hq)
	_detail_mm(beam, Mats.bark(), beams, hq)
	_detail_mm(rail, Mats.flat("rail", Color(0.2, 0.18, 0.16), 0.4, 0.8), rails, false)
	_detail_mm(sleeper, _wood(), sleepers, false)
	var before := get_child_count()
	_detail_mm(bulb, _bulb_mat(false), bulbs, false)
	for i in range(before, get_child_count()):
		_power_mats.append(get_child(i) as GeometryInstance3D)
	# En las salas, una luz grande por sala (también depende del generador).
	for cl in clearings:
		var c: Vector2 = cl[0]
		var l2 := OmniLight3D.new()
		l2.light_color = Color(1.0, 0.8, 0.55)
		l2.light_energy = 3.0
		l2.omni_range = float(cl[1]) + 10.0
		l2.omni_attenuation = 0.7
		add_child(l2)
		l2.position = Vector3(c.x, 7.0, c.y)
		_power_lights.append(l2)


func _bulb_mat(on: bool) -> Material:
	if on:
		return Mats.flat("bulb_on", Color(1.0, 0.85, 0.6), 0.4, 0.0, Color(1.0, 0.75, 0.4), 5.0)
	return Mats.flat("bulb_off", Color(0.08, 0.07, 0.06), 0.4, 0.2)


func _set_power(on: bool) -> void:
	powered = on
	if _env != null and map_id == 2:
		_env.ambient_light_energy = (3.0 if on else 2.5) * (1.0 if Settings.high_quality() else 1.15)
	for l in _power_lights:
		l.visible = on
	for g in _power_mats:
		g.material_override = _bulb_mat(on)


## Enciende el generador (main.gd lo llama al pagar). Quita la compra y cambia el cartel.
func power_on() -> void:
	if powered:
		return
	_set_power(true)
	_refresh_power_labels()
	var keep: Array[Dictionary] = []
	for b in buyables:
		if b["type"] == "generator":
			var n: Node3D = b["node"]
			n.get_meta("label").text = "Generador encendido"
			(n.get_meta("light") as OmniLight3D).light_color = Color(0.4, 1.0, 0.4)
			Sfx.loop_3d("generator", n, -4.0, 20.0)
		else:
			keep.append(b)
	buyables = keep


## Vagoneta de mina sobre ruedas; `full` = cargada de carbón con brasas.
func _minecart(pos: Vector3, rot_y: float, full: bool) -> void:
	var r := _root(pos, rot_y)
	var metal := Mats.flat("cart_metal", Color(0.16, 0.13, 0.11), 0.5, 0.7)
	var rust := Mats.flat("rust", Color(0.28, 0.13, 0.06), 0.9, 0.35)
	_bx(r, Vector3(1.2, 0.08, 1.8), metal, Vector3(0, 0.5, 0))
	_bx(r, Vector3(1.2, 0.7, 0.08), rust, Vector3(0, 0.85, 0.88))
	_bx(r, Vector3(1.2, 0.7, 0.08), rust, Vector3(0, 0.85, -0.88))
	_bx(r, Vector3(0.08, 0.7, 1.8), rust, Vector3(0.58, 0.85, 0))
	_bx(r, Vector3(0.08, 0.7, 1.8), rust, Vector3(-0.58, 0.85, 0))
	for x in [-0.62, 0.62]:
		for z in [-0.6, 0.6]:
			_cy(r, 0.22, 0.22, 0.1, metal, Vector3(x, 0.25, z), Vector3(0, 0, PI * 0.5), 10)
	if full:
		var coal := Mats.flat("coal", Color(0.03, 0.03, 0.03), 0.8, 0.0, Color(1.0, 0.3, 0.05), 0.35)
		for i in 5:
			var lump := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.3
			sm.height = 0.45
			sm.radial_segments = 6
			sm.rings = 3
			lump.mesh = sm
			lump.material_override = coal
			r.add_child(lump)
			lump.position = Vector3(rng.randf_range(-0.3, 0.3), 1.1, rng.randf_range(-0.55, 0.55))
	_solid(r, Vector3(1.3, 1.2, 1.9), Vector3(0, 0.6, 0))
	_block_box(pos, Vector2(0.7, 1.0), rot_y)


## Generador de luz: motor, depósito, volante y luz de aviso roja (verde al encenderlo).
func _generator(pos: Vector3, rot_y: float) -> void:
	var r := _root(pos, rot_y)
	var metal := Mats.flat("gen_metal", Color(0.18, 0.2, 0.16), 0.45, 0.7)
	var rust := Mats.flat("rust", Color(0.28, 0.13, 0.06), 0.9, 0.35)
	_bx(r, Vector3(3.0, 0.3, 1.8), rust, Vector3(0, 0.15, 0))
	_bx(r, Vector3(1.8, 1.3, 1.2), metal, Vector3(-0.3, 0.95, 0))
	_cy(r, 0.45, 0.45, 1.6, rust, Vector3(1.0, 0.8, 0), Vector3(PI * 0.5, 0, 0), 12)
	var fly := Node3D.new()
	r.add_child(fly)
	fly.position = Vector3(-1.35, 1.0, 0)
	_cy(fly, 0.6, 0.6, 0.12, metal, Vector3.ZERO, Vector3(0, 0, PI * 0.5), 14)
	_cy(r, 0.1, 0.12, 2.4, metal, Vector3(-0.6, 2.4, -0.3), Vector3.ZERO, 8)
	_bx(r, Vector3(0.5, 0.5, 0.1), Mats.flat("gen_panel", Color(0.05, 0.05, 0.05), 0.5, 0.2, Color(1.0, 0.6, 0.1), 1.2), Vector3(-0.3, 1.1, 0.62))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.2, 0.1)
	l.light_energy = 2.0
	l.omni_range = 6.0
	r.add_child(l)
	l.position = Vector3(0, 2.2, 0.8)
	var lbl := _price_label("Generador · 1000\nda energía al mapa")
	r.add_child(lbl)
	lbl.position = Vector3(0, 3.2, 0)
	r.set_meta("label", lbl)
	r.set_meta("light", l)
	_solid(r, Vector3(3.0, 1.8, 1.8), Vector3(0, 0.9, 0))
	_block_box(pos, Vector2(1.6, 1.0), rot_y)
	var face := Vector3(sin(rot_y), 0, cos(rot_y))
	buyables.append({"type": "generator", "pos": pos + face * 1.8, "price": 1000, "node": r})


## Cristales de ceniza: prismas que brillan en naranja (decoración, con luz suave).
func _crystals(pos: Vector3, size: float) -> void:
	var r := _root(pos, rng.randf() * TAU)
	var mat := Mats.flat("ash_crystal", Color(0.25, 0.08, 0.03), 0.2, 0.1, Color(1.0, 0.4, 0.1), 2.4)
	for i in 6:
		var pr := PrismMesh.new()
		var h := size * rng.randf_range(0.5, 1.0)
		pr.size = Vector3(size * 0.35, h, size * 0.35)
		var mi := MeshInstance3D.new()
		mi.mesh = pr
		mi.material_override = mat
		r.add_child(mi)
		var a := TAU * float(i) / 6.0
		mi.position = Vector3(cos(a), 0, sin(a)) * size * 0.25 + Vector3(0, h * 0.5, 0)
		mi.rotation = Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.45, 0.15)
	l.light_energy = 1.5
	l.omni_range = size * 4.0
	r.add_child(l)
	l.position = Vector3(0, size, 0)
	_solid(r, Vector3(size, size, size), Vector3(0, size * 0.5, 0))
	_block(pos, size * 0.6)


# ------------------------------------------------------------------ v0.4a6: puentes del mapa 2
## Puente de tablas sobre un canal, a mitad del sendero `pi`. Se corta desde cualquiera de sus
## dos extremos (300 Brasas): las tablas caen, el paso queda cerrado para todos durante la ronda
## y se repara solo al empezar la siguiente (main._start_wave → restore_bridges).
func _bridge(pi: int) -> void:
	var pts: Array = paths[pi][2]
	var width: float = float(paths[pi][1])
	var total := 0.0
	for i in pts.size() - 1:
		total += (pts[i] as Vector2).distance_to(pts[i + 1])
	var half := total * 0.5
	var mid := Vector2.ZERO
	var dir := Vector2.RIGHT
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var ln := a.distance_to(b)
		if half <= ln:
			dir = (b - a) / ln
			mid = a + dir * half
			break
		half -= ln
	var length := 6.0
	var pos := Vector3(mid.x, 0, mid.y)
	var rot := atan2(dir.x, dir.y)
	var r := _root(pos, rot)
	# canal de agua oscura bajo el puente
	var canal := _bx(r, Vector3(width + 14.0, 0.04, length - 1.0), Mats.water(), Vector3(0, 0.03, 0))
	canal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var deck := Node3D.new()
	r.add_child(deck)
	var w := _wood()
	var n := 9
	for i in n:
		var z := -length * 0.5 + (float(i) + 0.5) * length / float(n)
		_bx(deck, Vector3(width - 0.6, 0.12, length / float(n) - 0.08), w, Vector3(0, 0.22, z), Vector3(0, 0, rng.randf_range(-0.03, 0.03)))
	for x in [-width * 0.5 + 0.2, width * 0.5 - 0.2]:
		for z in [-length * 0.5, 0.0, length * 0.5]:
			_cy(r, 0.12, 0.14, 1.4, Mats.bark(), Vector3(x, 0.5, z), Vector3.ZERO, 7)
		_bx(r, Vector3(0.12, 0.12, length), Mats.bark(), Vector3(x, 1.1, 0))
	_lamp(r, Vector3(width * 0.5 - 0.2, 1.6, length * 0.5), 1.8, 8.0)
	_lamp(r, Vector3(-width * 0.5 + 0.2, 1.6, -length * 0.5), 1.8, 8.0)
	# cuerpo que cierra el paso cuando el puente está cortado
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width + 2.0, 4.0, length - 1.6)
	cs.shape = box
	cs.disabled = true
	body.add_child(cs)
	r.add_child(body)
	body.position = Vector3(0, 2.0, 0)
	# celdas del hueco (para el campo de flujo)
	var cells: Array[int] = []
	var basis_inv := Basis(Vector3.UP, rot).inverse()
	for c in N * N:
		var local: Vector3 = basis_inv * (cell_center(c) - pos)
		if absf(local.x) < width * 0.5 + 1.0 and absf(local.z) < (length - 1.6) * 0.5 and walk[c] == 1 and blocked[c] == 0:
			cells.append(c)
	var idx := _bridge_list.size()
	var lbl := _price_label("Puente · cortar 300")
	r.add_child(lbl)
	lbl.position = Vector3(0, 2.6, 0)
	_bridge_list.append({"deck": deck, "shape": cs, "cells": cells, "cut": false})
	var fwd := Vector3(dir.x, 0, dir.y)
	for sgn in [-1.0, 1.0]:
		buyables.append({"type": "bridge", "bridge": idx, "price": 300, "pos": pos + fwd * sgn * (length * 0.5 + 1.2)})


func bridge_cut(i: int) -> bool:
	return i >= 0 and i < _bridge_list.size() and _bridge_list[i]["cut"]


func cut_bridge(i: int) -> void:
	var br: Dictionary = _bridge_list[i]
	if br["cut"]:
		return
	br["cut"] = true
	(br["shape"] as CollisionShape3D).set_deferred("disabled", false)
	for c in br["cells"]:
		blocked[c] = 1
	var deck: Node3D = br["deck"]
	var tw := deck.create_tween()
	tw.tween_property(deck, "position:y", -1.2, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(deck, "rotation:z", 0.35, 0.7)
	tw.tween_callback(func() -> void: deck.visible = false)
	Mats.burst(self, deck.global_position + Vector3(0, 0.5, 0), Color(0.6, 0.75, 0.9), 30, 5.0, 0.25, false)
	_flow_dirty = true
	_flow_t = 0.0


func restore_bridges() -> void:
	for br in _bridge_list:
		if not br["cut"]:
			continue
		br["cut"] = false
		(br["shape"] as CollisionShape3D).set_deferred("disabled", true)
		for c in br["cells"]:
			blocked[c] = 0
		var deck: Node3D = br["deck"]
		deck.visible = true
		deck.position.y = 0.0
		deck.rotation.z = 0.0
		_flow_dirty = true
		_flow_t = 0.0


func _on_bridge(c: int) -> bool:
	for br in _bridge_list:
		if (br["cells"] as Array).has(c):
			return true
	return false
