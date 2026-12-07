extends MarginContainer
var game_scene := preload("res://main.tscn")
@onready var firstButton: Button = $HBoxContainer/VBoxContainer/Continue

func _ready() -> void:
	firstButton.grab_focus()

func _on_new_game_pressed() -> void:
	get_tree().change_scene_to_packed(game_scene)

func _on_continue_pressed() -> void:
	var check: Dictionary = Global.loadGame()
	if !check.is_empty():
		Global.load_condition = true
		get_tree().change_scene_to_packed(game_scene)

func _on_exit_pressed() -> void:
	get_tree().quit()
