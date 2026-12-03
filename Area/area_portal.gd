extends Area2D
@export_file("*.tscn") var next_room_path: String
var enabled: bool = false

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and enabled and next_room_path != '':
		enabled = false
		Global.mainNode.call_deferred("change_room", next_room_path)
		
func activate() -> void:
	self.visible = true
	enabled = true
	$AnimatedSprite2D.play()
	
'func _ready() -> void:
	activate()'
