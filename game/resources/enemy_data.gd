class_name EnemyData
extends Resource

# Datos de una variante de enemigo. Cada variante es un .tres en resources/.

@export var display_name := ""
@export var color := Color(0.85, 0.2, 0.2)
@export var max_hp := 40
@export var speed := 120.0
# Multiplicador de daño por tipo. Clave: Damage.Type (int). Tipo no listado = 1.0.
@export var resistances: Dictionary = {}


func multiplier(dmg_type: Damage.Type) -> float:
	return float(resistances.get(dmg_type, 1.0))


# Tipo al que es más vulnerable (multiplicador más alto). Define el color de la barra de vida.
func weakness_type() -> Damage.Type:
	var best := Damage.Type.CONTUNDENTE
	var best_mult := 1.0
	for key in resistances:
		var mult := float(resistances[key])
		if mult > best_mult:
			best_mult = mult
			best = key as Damage.Type
	return best
