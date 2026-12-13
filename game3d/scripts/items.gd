extends RefCounted
## Datos de armas, rarezas, munición y consumibles.

const RARITY_NAMES := ["Común", "Poco común", "Raro", "Épico", "Legendario"]
const RARITY_COLORS := [
	Color(0.55, 0.57, 0.6),
	Color(0.25, 0.75, 0.25),
	Color(0.2, 0.5, 1.0),
	Color(0.7, 0.3, 1.0),
	Color(1.0, 0.65, 0.1),
]
const RARITY_DAMAGE := [1.0, 1.08, 1.16, 1.25, 1.35]
## Golpe crítico: probabilidad = base + por nivel de rareza; daño × CRIT_MULT. Una tirada por disparo.
const CRIT_BASE := 0.08
const CRIT_PER_RARITY := 0.02
const CRIT_MULT := 2.0


static func crit_chance(rarity: int) -> float:
	return CRIT_BASE + CRIT_PER_RARITY * rarity

const AMMO_NAMES := {"ligera": "Ligera", "media": "Media", "cartuchos": "Cartuchos"}
const AMMO_MAX := 999

## "infinite": la reserva no se gasta (pistola inicial).
const WEAPONS := {
	"pistol": {
		"name": "Pistola", "ammo": "ligera", "mag": 12, "damage": 22.0, "pellets": 1,
		"rate": 0.16, "spread": 1.5, "range": 40.0, "reload": 1.3, "sound": "rifle",
		"auto": false, "kick": 0.05, "size": Vector3(0.1, 0.14, 0.34), "infinite": true,
	},
	"smg": {
		"name": "Subfusil", "ammo": "ligera", "mag": 35, "damage": 13.0, "pellets": 1,
		"rate": 0.07, "spread": 5.0, "range": 40.0, "reload": 1.8, "sound": "smg",
		"auto": true, "kick": 0.05, "size": Vector3(0.12, 0.14, 0.55),
	},
	"rifle": {
		"name": "Rifle de asalto", "ammo": "media", "mag": 30, "damage": 24.0, "pellets": 1,
		"rate": 0.12, "spread": 2.2, "range": 60.0, "reload": 2.2, "sound": "rifle",
		"auto": true, "kick": 0.08, "size": Vector3(0.12, 0.16, 0.85),
	},
	"shotgun": {
		"name": "Escopeta", "ammo": "cartuchos", "mag": 6, "damage": 13.0, "pellets": 9,
		"rate": 0.85, "spread": 10.0, "range": 20.0, "reload": 2.6, "sound": "shotgun",
		"auto": false, "kick": 0.25, "size": Vector3(0.14, 0.16, 0.75),
	},
}

## heal = salud, shield = escudo; cap = tope al que llega ese consumible.
const CONSUMABLES := {
	"venda": {"name": "Vendas", "heal": 15, "shield": 0, "cap": 75, "time": 2.0, "stack": 15, "pick": 5, "color": Color(0.9, 0.9, 0.85)},
	"botiquin": {"name": "Botiquín", "heal": 100, "shield": 0, "cap": 100, "time": 6.0, "stack": 3, "pick": 1, "color": Color(0.95, 0.2, 0.2)},
	"pocion_peq": {"name": "Poción pequeña", "heal": 0, "shield": 25, "cap": 50, "time": 1.5, "stack": 6, "pick": 3, "color": Color(0.3, 0.7, 1.0)},
	"pocion": {"name": "Poción de escudo", "heal": 0, "shield": 50, "cap": 100, "time": 4.0, "stack": 3, "pick": 1, "color": Color(0.15, 0.45, 1.0)},
}


static func weapon_item(id: String, rarity: int) -> Dictionary:
	return {"kind": "weapon", "id": id, "rarity": rarity, "mag": WEAPONS[id]["mag"]}


static func consumable_item(id: String, count: int) -> Dictionary:
	return {"kind": "consumable", "id": id, "count": count}


static func item_name(item: Dictionary) -> String:
	if item.is_empty():
		return ""
	if item["kind"] == "weapon":
		return WEAPONS[item["id"]]["name"]
	if item["kind"] == "consumable":
		return CONSUMABLES[item["id"]]["name"]
	return AMMO_NAMES.get(item["id"], "Munición")


static func item_color(item: Dictionary) -> Color:
	if item.is_empty():
		return Color(0.1, 0.1, 0.12)
	if item["kind"] == "weapon":
		return RARITY_COLORS[item["rarity"]]
	if item["kind"] == "consumable":
		return CONSUMABLES[item["id"]]["color"]
	return Color(0.5, 0.8, 0.4)
