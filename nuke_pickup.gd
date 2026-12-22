extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

	# Gentle pulsing animation
	var tween = create_tween().set_loops()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.4)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.4)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		detonate_nuke()
		queue_free()

func detonate_nuke() -> void:
	# Trigger the white screen flash
	var main_scene = get_tree().current_scene
	if main_scene and main_scene.has_method("flash_screen"):
		main_scene.flash_screen()

	# Kill every zombie
	var zombies = get_tree().get_nodes_in_group("zombies")
	for zombie in zombies:
		if is_instance_valid(zombie) and zombie.has_method("die"):
			zombie.die()
	# Optional: Trigger camera screen shake if you have a camera in the scene
	var camera = get_viewport().get_camera_2d()
	if camera and camera.has_method("apply_shake"):
		camera.apply_shake(15.0)
