extends CharacterBody2D

# Tank texture reference (ensure this matches the filename in your FileSystem)
const TANK_TEXTURE = preload("res://zombietank (2).png")

var speed: float = 120.0
var health: int = 1
var max_health: int = 1
var is_tank: bool = false
var player: Node2D = null

var splatter_scene: PackedScene = preload("res://blood_splatter.tscn")

@onready var sprite: Sprite2D = $Sprite
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func setup_as_tank() -> void:
	is_tank = true
	# Takes just 4 shots initially, gaining only 1 extra hit point every 2 waves
	max_health = 4 + int(GameManager.current_wave * 0.5)
	health = max_health
	
	if is_inside_tree() or is_node_ready():
		apply_tank_visuals()
func _ready() -> void:
	speed = GameManager.get_zombie_speed()
	if is_tank:
		speed *= 0.6
		apply_tank_visuals()
		
	player = get_tree().get_first_node_in_group("player")

func apply_tank_visuals() -> void:
	if sprite:
		sprite.texture = TANK_TEXTURE
		scale = Vector2(1.2, 1.2)
		modulate = Color.WHITE
	if collision_shape:
		collision_shape.scale = Vector2(1.5, 1.5)

func _physics_process(_delta: float) -> void:
	if player:
		look_at(player.global_position)
		var dir = (player.global_position - global_position).normalized()
		velocity = dir * speed
		move_and_slide()

		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var collider = collision.get_collider()
			if collider and collider.is_in_group("player"):
				collider.take_damage(2 if is_tank else 1)
				return

func take_damage(amount: int) -> void:
	health -= amount

	# Flash white briefly on hit
	var tween = create_tween()
	tween.tween_property(self, "modulate:v", 1.8, 0.05)
	tween.tween_property(self, "modulate:v", 1.0, 0.05)

	if health <= 0:
		die()

func die() -> void:
	var splatter = splatter_scene.instantiate()
	splatter.global_position = global_position
	if is_tank:
		splatter.scale = Vector2(1.8, 1.8)
	get_tree().root.add_child(splatter)

	var cam = get_viewport().get_camera_2d()
	if cam and cam.has_method("add_shake"):
		cam.add_shake(12.0 if is_tank else 6.0)

	GameManager.add_kill()
	queue_free()
