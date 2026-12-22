extends Node

var current_wave: int = 1
var kills: int = 0
var total_zombies_spawned: int = 0

# Base speeds
var base_bullet_speed: float = 600.0
var base_zombie_speed: float = 120.0

var bullet_speed_gain_per_wave: float = 50.0
var zombie_speed_gain_per_wave: float = 25.0

signal score_updated(new_score: int)

func get_bullet_speed() -> float:
	return base_bullet_speed + ((current_wave - 1) * bullet_speed_gain_per_wave)

func get_zombie_speed() -> float:
	var base = base_zombie_speed + ((current_wave - 1) * zombie_speed_gain_per_wave)
	# Reduce zombie movement speed by 40% during horde waves
	if is_horde_wave():
		return base * 0.5
	return base

func is_horde_wave() -> bool:
	return current_wave % 5 == 0

func add_kill() -> void:
	kills += 1
	score_updated.emit(kills)

func reset_game() -> void:
	current_wave = 1
	kills = 0
	total_zombies_spawned = 0
