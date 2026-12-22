extends Camera2D

var shake_strength: float = 0.0
@export var decay_rate: float = 5.0

func add_shake(strength: float = 8.0) -> void:
	shake_strength = strength

func _process(delta: float) -> void:
	if shake_strength > 0.0:
		shake_strength = move_toward(shake_strength, 0.0, decay_rate * 10.0 * delta)
		offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	else:
		offset = Vector2.ZERO
