extends Node2D

var zombie_scene: PackedScene = preload("res://zombie.tscn")
var health_pack_scene: PackedScene = preload("res://health_pack.tscn")
var nuke_scene: PackedScene = preload("res://nuke_pickup.tscn")

@onready var spawn_timer: Timer = $SpawnTimer
@onready var wave_timer: Timer = $WaveTimer
@onready var health_spawn_timer: Timer = $HealthSpawnTimer
@onready var nuke_spawn_timer: Timer = $NukeSpawnTimer
@onready var wave_label: Label = $CanvasLayer/WaveLabel
@onready var health_label: Label = $CanvasLayer/HealthLabel
@onready var kills_label: Label = $CanvasLayer/KillsLabel
@onready var nuke_flash: ColorRect = $CanvasLayer/NukeFlash
@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	wave_timer.timeout.connect(_on_wave_timer_timeout)
	health_spawn_timer.timeout.connect(_on_health_spawn_timer_timeout)
	nuke_spawn_timer.timeout.connect(_on_nuke_spawn_timer_timeout)
	player.health_changed.connect(_on_player_health_changed)
	GameManager.score_updated.connect(_on_score_updated)

	health_label.text = "HP: " + str(player.max_health)
	update_wave_ui()
	update_kills_ui()
	apply_wave_difficulty()

func apply_wave_difficulty() -> void:
	if GameManager.is_horde_wave():
		# Slower spawn intervals on horde waves to keep crowds manageable
		spawn_timer.wait_time = 0.9
	else:
		# Standard waves: starts at 1.8s delay and gently scales down
		spawn_timer.wait_time = max(1.0, 1.8 - (GameManager.current_wave * 0.08))

func _on_spawn_timer_timeout() -> void:
	spawn_zombie()

func spawn_zombie() -> void:
	GameManager.total_zombies_spawned += 1
	var zombie = zombie_scene.instantiate()

	# Every 10th zombie spawned is a Tank
	if GameManager.total_zombies_spawned % 10 == 0:
		zombie.setup_as_tank()

	# Random placement outside screen borders
	var screen_size = get_viewport_rect().size
	var spawn_pos = Vector2.ZERO
	var edge = randi() % 4
	match edge:
		0: spawn_pos = Vector2(randf_range(0, screen_size.x), -40)
		1: spawn_pos = Vector2(randf_range(0, screen_size.x), screen_size.y + 40)
		2: spawn_pos = Vector2(-40, randf_range(0, screen_size.y))
		3: spawn_pos = Vector2(screen_size.x + 40, randf_range(0, screen_size.y))

	zombie.global_position = spawn_pos
	add_child(zombie)

func _on_health_spawn_timer_timeout() -> void:
	spawn_health_pack()

func spawn_health_pack() -> void:
	var pack = health_pack_scene.instantiate()
	var screen_size = get_viewport_rect().size
	
	# Spawn within safe bounds inside arena padding
	var padding = 80.0
	pack.global_position = Vector2(
		randf_range(padding, screen_size.x - padding),
		randf_range(padding, screen_size.y - padding)
	)
	add_child(pack)

func _on_nuke_spawn_timer_timeout() -> void:
	spawn_nuke()

func spawn_nuke() -> void:
	var nuke = nuke_scene.instantiate()
	var screen_size = get_viewport_rect().size
	var padding = 80.0
	nuke.global_position = Vector2(
		randf_range(padding, screen_size.x - padding),
		randf_range(padding, screen_size.y - padding)
	)
	add_child(nuke)

func flash_screen() -> void:
	if not nuke_flash:
		return
	nuke_flash.modulate.a = 0.85
	var tween = create_tween()
	tween.tween_property(nuke_flash, "modulate:a", 0.0, 0.45)

func _on_wave_timer_timeout() -> void:
	GameManager.current_wave += 1
	update_wave_ui()
	apply_wave_difficulty()

func _on_player_health_changed(new_hp: int) -> void:
	health_label.text = "HP: " + str(new_hp)

func _on_score_updated(_new_score: int) -> void:
	update_kills_ui()

func update_wave_ui() -> void:
	if GameManager.is_horde_wave():
		wave_label.text = "WAVE " + str(GameManager.current_wave) + " - HORDE INCOMING!"
		wave_label.modulate = Color.RED
	else:
		wave_label.text = "Wave: " + str(GameManager.current_wave)
		wave_label.modulate = Color.WHITE

func update_kills_ui() -> void:
	kills_label.text = "Kills: " + str(GameManager.kills)
