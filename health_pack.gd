extends Area2D

@export var heal_amount: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	# Optional: Gentle floating/pulsing animation
	var tween = create_tween().set_loops()
	tween.tween_property(self, "scale", Vector2(1.15, 1.15), 0.5)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.5)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("heal"):
		if body.current_health <= body.max_health:
			body.heal(heal_amount)
			queue_free()
