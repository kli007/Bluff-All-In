extends MarginContainer
var game_scene := preload("res://main.tscn")

func _on_new_game_pressed() -> void:
	get_tree().change_scene_to_packed(game_scene)
	#call_deferred("queue_free")
