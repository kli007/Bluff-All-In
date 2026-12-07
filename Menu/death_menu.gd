extends MarginContainer
@onready var firstButton: Button = $VBoxContainer/Restart

func _ready() -> void:
	firstButton.grab_focus()

func _on_restart_pressed() -> void:
	Global.load_condition = true
	get_tree().change_scene_to_file("res://main.tscn")
	
func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file("res://Menu/MainMenu.tscn")
