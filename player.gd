extends CharacterBody2D

@export var move_speed: float = 220.0
@export var max_health: int = 5
var current_health: int

# Cooldown delay in seconds between consecutive shots
@export var fire_rate: float = 0.05
var can_shoot: bool = true

var bullet_scene: PackedScene = preload("res://bullet.tscn")
@onready var muzzle: Marker2D = $Muzzle

var can_take_damage: bool = true

signal health_changed(new_health: int)

func _ready() -> void:
	current_health = max_health

func _physics_process(_delta: float) -> void:
	look_at(get_global_mouse_position())

	var input_direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_direction * move_speed
	move_and_slide()

	# Clamp player position within the game window boundaries
	var screen_size = get_viewport_rect().size
	var padding = 18.0 # Prevents the player sprite from clipping into the screen border
	global_position.x = clampf(global_position.x, padding, screen_size.x - padding)
	global_position.y = clampf(global_position.y, padding, screen_size.y - padding)

	# Fire when clicked/held down and off cooldown
	if (Input.is_action_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) and can_shoot:
		shoot()

func shoot() -> void:
	can_shoot = false

	var bullet = bullet_scene.instantiate()
	bullet.global_position = muzzle.global_position
	bullet.rotation = rotation
	bullet.direction = Vector2.RIGHT.rotated(rotation)
	get_tree().root.add_child(bullet)

	# Play gunshot sound if the node exists
	if has_node("ShootSound"):
		var shoot_sound = $ShootSound
		shoot_sound.pitch_scale = randf_range(0.9, 1.1)
		shoot_sound.play()

	# Cooldown timer to prevent bullet spam
	var timer = get_tree().create_timer(fire_rate)
	timer.timeout.connect(func(): can_shoot = true)

func heal(amount: int) -> void:
	current_health = mini(current_health + amount, max_health)
	health_changed.emit(current_health)

func take_damage(amount: int) -> void:
	if not can_take_damage:
		return

	current_health -= amount
	health_changed.emit(current_health)

	if current_health <= 0:
		die()
	else:
		# Brief invulnerability window on hit
		can_take_damage = false
		var timer = get_tree().create_timer(0.6)
		timer.timeout.connect(func(): can_take_damage = true)

func die() -> void:
	get_tree().change_scene_to_file("res://game_over.tscn")
