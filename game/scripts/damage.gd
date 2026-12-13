class_name Damage
extends RefCounted

# Tipos de daño y sus colores. Las resistencias viven en EnemyData, no aquí.

enum Type { CORTANTE, CONTUNDENTE, PERFORANTE, FUEGO, HIELO }


static func color_of(dmg_type: Type) -> Color:
	match dmg_type:
		Type.CORTANTE:
			return Color(0.9, 0.2, 0.2)
		Type.CONTUNDENTE:
			return Color(1.0, 0.85, 0.2)
		Type.PERFORANTE:
			return Color(1.0, 1.0, 1.0)
		Type.FUEGO:
			return Color(1.0, 0.5, 0.1)
		Type.HIELO:
			return Color(0.4, 0.9, 1.0)
	return Color.WHITE


static func name_of(dmg_type: Type) -> String:
	match dmg_type:
		Type.CORTANTE:
			return "Cortante"
		Type.CONTUNDENTE:
			return "Contundente"
		Type.PERFORANTE:
			return "Perforante"
		Type.FUEGO:
			return "Fuego"
		Type.HIELO:
			return "Hielo"
	return "?"
