class_name WeaponData
extends Resource

# Datos de un arma. Cada arma es un .tres en resources/.

@export var display_name := ""
@export var key_label := ""  # tecla de cambio mostrada en el HUD: "1", "2" o "3"
@export var damage_type: Damage.Type = Damage.Type.PERFORANTE
# Daño base a corta distancia y daño a larga distancia.
# Si son iguales, no hay caída por distancia.
@export var damage := 8.0
@export var damage_far := 2.0
@export var falloff_start := 150.0
@export var falloff_end := 300.0
@export var pellets := 1
@export var spread_deg := 0.0  # cono total en grados
@export var cooldown := 0.5
@export var projectile_speed := 600.0
@export var range_px := 600.0
@export var projectile_radius := 3.0
@export var spin_speed := 0.0  # rad/s, solo visual
@export var burn_dps := 0.0  # quemadura: daño por segundo (antes de resistencias)
@export var burn_duration := 0.0
