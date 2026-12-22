extends Control

@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var restart_button: Button = $VBoxContainer/RestartButton

func _ready() -> void:
	score_label.text = "Kills: " + str(GameManager.kills) + " | Survived to Wave: " + str(GameManager.current_wave)
	restart_button.pressed.connect(_on_restart_pressed)

func _on_restart_pressed() -> void:
	GameManager.reset_game()
	get_tree().change_scene_to_file("res://main.tscn")
