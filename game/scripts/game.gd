class_name Game
extends Node2D

# Máquina de estados y reinicio. Conecta jugador, oleadas, feedback y HUD.

enum State { PLAYING, GAME_OVER, VICTORY }

var state := State.PLAYING
var kills := 0
var elapsed := 0.0

@onready var player: Player = $Player
@onready var spawner: Spawner = $Spawner
@onready var feedback: Feedback = $Feedback
@onready var hud: HUD = $HUD


func _ready() -> void:
	player.damaged.connect(_on_player_damaged)
	player.died.connect(_on_player_died)
	player.weapon_changed.connect(hud.set_weapon)
	for w in player.weapons:
		w.fired.connect(_on_weapon_fired)
	spawner.enemy_spawned.connect(_on_enemy_spawned)
	spawner.wave_started.connect(hud.set_wave)
	spawner.all_waves_cleared.connect(_on_victory)
	hud.restart_requested.connect(restart)
	hud.set_health(player.hp, Player.MAX_HP)
	hud.set_kills(0)
	hud.set_weapon(player.weapons[player.active].data)
	spawner.start()


func _process(delta: float) -> void:
	if state != State.PLAYING:
		return
	elapsed += delta
	hud.set_time(elapsed)


func _on_weapon_fired() -> void:
	feedback.shake(1.5, 0.06)


func _on_player_damaged(_amount: int) -> void:
	feedback.shake(6.0, 0.25)
	hud.set_health(player.hp, Player.MAX_HP)


func _on_player_died() -> void:
	state = State.GAME_OVER
	feedback.stop_shake()
	hud.show_game_over()
	get_tree().paused = true


func _on_enemy_spawned(enemy: Enemy) -> void:
	enemy.damaged.connect(feedback.damage_number)
	enemy.died.connect(_on_enemy_died)


func _on_enemy_died(_pos: Vector2) -> void:
	kills += 1
	hud.set_kills(kills)
	feedback.hitstop(0.05)


func _on_victory() -> void:
	state = State.VICTORY
	feedback.stop_shake()
	hud.show_victory()
	get_tree().paused = true


func restart() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	get_tree().reload_current_scene()
