extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		body.checkPoint = global_position
		Global.saveGame(Global.mainNode.player)
