extends Area2D

var speed: float = 600.0
var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	speed = GameManager.get_bullet_speed()
	var timer = get_tree().create_timer(3.0)
	timer.timeout.connect(queue_free)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("zombies") and body.has_method("take_damage"):
		body.take_damage(1)
		queue_free()
