class_name Spawner
extends Node2D

# Oleadas: 3, 5 y 8 enemigos. La siguiente empieza al morir todos los de la anterior.

signal enemy_spawned(enemy: Enemy)
signal wave_started(wave_num: int, total: int)
signal all_waves_cleared

const WAVE_COUNTS := [3, 5, 8]
# Borde interior de la arena de 1600x1000.
const EDGE_RECT := Rect2(30, 30, 1540, 940)
const MIN_DIST_TO_PLAYER := 250.0

var _wave_index := -1
var _alive: Array[Enemy] = []
var _player: Player


func start() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	_start_next_wave()


func _start_next_wave() -> void:
	_wave_index += 1
	if _wave_index >= WAVE_COUNTS.size():
		all_waves_cleared.emit()
		return
	wave_started.emit(_wave_index + 1, WAVE_COUNTS.size())
	for _i in WAVE_COUNTS[_wave_index]:
		_spawn_enemy()


func _spawn_enemy() -> void:
	var enemy := Enemy.new()
	enemy.position = _edge_position()
	add_child(enemy)
	_alive.append(enemy)
	enemy.died.connect(_on_enemy_died.bind(enemy))
	enemy_spawned.emit(enemy)


func _on_enemy_died(_pos: Vector2, enemy: Enemy) -> void:
	_alive.erase(enemy)
	if _alive.is_empty():
		_start_next_wave.call_deferred()


# Punto en los bordes, lejos del jugador (hasta 20 intentos).
func _edge_position() -> Vector2:
	var r := EDGE_RECT
	var pos := Vector2.ZERO
	for _i in 20:
		match randi() % 4:
			0:
				pos = Vector2(randf_range(r.position.x, r.end.x), r.position.y)
			1:
				pos = Vector2(randf_range(r.position.x, r.end.x), r.end.y)
			2:
				pos = Vector2(r.position.x, randf_range(r.position.y, r.end.y))
			_:
				pos = Vector2(r.end.x, randf_range(r.position.y, r.end.y))
		if _player == null or pos.distance_to(_player.global_position) >= MIN_DIST_TO_PLAYER:
			break
	return pos
