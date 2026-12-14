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

const AMMO_NAMES := {"ligera": "Ligera", "media": "Media", "cartuchos": "Cartuchos", "energia": "Energía"}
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
	# --- v0.4a7: armas nuevas (se compran en las micro secciones; los jefes también las sueltan)
	"revolver": {
		"name": "Revólver", "ammo": "ligera", "mag": 6, "damage": 55.0, "pellets": 1,
		"rate": 0.42, "spread": 1.0, "range": 45.0, "reload": 2.0, "sound": "rifle",
		"auto": false, "kick": 0.18, "size": Vector3(0.1, 0.16, 0.42),
	},
	"lmg": {
		"name": "Ametralladora", "ammo": "media", "mag": 80, "damage": 20.0, "pellets": 1,
		"rate": 0.085, "spread": 4.5, "range": 55.0, "reload": 4.0, "sound": "rifle",
		"auto": true, "kick": 0.07, "size": Vector3(0.16, 0.2, 1.0),
	},
	"auto_shotgun": {
		"name": "Escopeta automática", "ammo": "cartuchos", "mag": 10, "damage": 11.0, "pellets": 8,
		"rate": 0.3, "spread": 11.0, "range": 18.0, "reload": 3.0, "sound": "shotgun",
		"auto": true, "kick": 0.18, "size": Vector3(0.16, 0.2, 0.8),
	},
	## pierce: atraviesa hasta N criaturas más.
	"sniper": {
		"name": "Francotirador", "ammo": "media", "mag": 5, "damage": 140.0, "pellets": 1,
		"rate": 1.1, "spread": 0.3, "range": 90.0, "reload": 3.0, "sound": "rifle",
		"auto": false, "kick": 0.35, "size": Vector3(0.1, 0.14, 1.2), "pierce": 3,
	},
	## explode: radio de la explosión al impactar (o al final del alcance).
	"grenade": {
		"name": "Lanzagranadas", "ammo": "cartuchos", "mag": 4, "damage": 90.0, "pellets": 1,
		"rate": 0.9, "spread": 1.5, "range": 30.0, "reload": 3.2, "sound": "shotgun",
		"auto": false, "kick": 0.3, "size": Vector3(0.2, 0.22, 0.7), "explode": 3.5,
	},
	"desintegrador": {
		"name": "Desintegrador", "ammo": "energia", "mag": 20, "damage": 120.0, "pellets": 1,
		"rate": 0.33, "spread": 0.6, "range": 45.0, "reload": 2.4, "sound": "zap",
		"auto": false, "kick": 0.15, "size": Vector3(0.18, 0.24, 0.62), "explode": 3.0,
		"tracer": Color(0.3, 1.0, 0.45),
	},
}

## v0.4d · Arma final del Cofre del núcleo (todo abierto y con energía): proyectiles de energía que estallan.
const CORE_WEAPON := "desintegrador"
const CORE_PRICE := 5000

## Armas de las micro secciones, de menor a mayor poder.
const MICRO_WEAPONS := ["revolver", "auto_shotgun", "lmg", "sniper", "grenade"]
const MICRO_WEAPON_PRICES := {"revolver": 1250, "auto_shotgun": 2500, "lmg": 3000, "sniper": 3500, "grenade": 4500}

## v0.4c1 · Mesa de armero: mejoras por arma (cada nivel sube 1 el nivel del arma).
const MODS := {
	"mag": {"name": "Cargador ampliado", "desc": "+20 % de capacidad", "prices": [500, 1000, 1500]},
	"reload": {"name": "Recarga rápida", "desc": "−15 % de tiempo de recarga", "prices": [500, 1000, 1500]},
	"laser": {"name": "Mira láser", "desc": "línea de mira y −30 % de dispersión", "prices": [1000]},
	"rate": {"name": "Cadencia", "desc": "+10 % de velocidad de disparo", "prices": [750, 1500, 2250]},
	"dmg": {"name": "Calibre", "desc": "+10 % de daño", "prices": [750, 1500, 2250]},
}
## v0.4d · Mesa de armaduras (requiere energía): mejoras del personaje.
const ARMOR := {
	"vida": {"name": "Placas de vida", "desc": "+25 de vida máxima", "prices": [1000, 2000, 3000]},
	"escudo": {"name": "Capa de escudo", "desc": "+25 de escudo máximo", "prices": [1000, 2000]},
	"velocidad": {"name": "Servomotores", "desc": "+6 % de velocidad", "prices": [1000, 2000, 3000]},
	"resistencia": {"name": "Blindaje", "desc": "−8 % de daño recibido", "prices": [1500, 3000, 4500]},
	"regeneracion": {"name": "Nanorreparación", "desc": "+3 de vida por segundo tras 4 s sin daño", "prices": [3000]},
}

## v0.4c2 · Munición especial (una por arma; comprar otra la reemplaza).
const SPECIALS := {
	"fuego": {"name": "Incendiaria", "desc": "quema 3 s (8 % del daño por segundo)", "price": 3000, "color": Color(1.0, 0.45, 0.1)},
	"hielo": {"name": "Hielo", "desc": "frena −40 % 2 s; la 4.ª bala seguida congela 1 s", "price": 3500, "color": Color(0.45, 0.8, 1.0)},
	"perforante": {"name": "Perforante", "desc": "atraviesa 2 criaturas más y +15 % contra jefes", "price": 4000, "color": Color(0.85, 0.85, 0.95)},
}


static func mod_level(it: Dictionary, key: String) -> int:
	return int((it.get("mods", {}) as Dictionary).get(key, 0))


## Nivel del arma = mejoras compradas en la mesa de armero.
static func weapon_level(it: Dictionary) -> int:
	var n := 0
	for k in (it.get("mods", {}) as Dictionary):
		n += int(it["mods"][k])
	return n


## Datos del arma con sus mejoras y munición especial aplicadas (copia).
static func wstats(it: Dictionary) -> Dictionary:
	var w: Dictionary = (WEAPONS[it["id"]] as Dictionary).duplicate()
	w["mag"] = int(round(float(w["mag"]) * (1.0 + 0.2 * mod_level(it, "mag"))))
	w["reload"] = float(w["reload"]) * pow(0.85, mod_level(it, "reload"))
	w["rate"] = float(w["rate"]) / (1.0 + 0.1 * mod_level(it, "rate"))
	w["damage"] = float(w["damage"]) * (1.0 + 0.1 * mod_level(it, "dmg"))
	if mod_level(it, "laser") > 0:
		w["spread"] = float(w["spread"]) * 0.7
		w["laser"] = true
	var sp: String = it.get("special", "")
	w["special"] = sp
	if sp == "perforante":
		w["pierce"] = int(w.get("pierce", 0)) + 2
	return w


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
