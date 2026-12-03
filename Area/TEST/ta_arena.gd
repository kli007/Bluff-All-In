extends Node2D
@onready var doors: TileMapLayer = $Doors
var enemies_remaining: int

var chargers := preload("res://Enemy/chargerEnemy.tscn")

func  _ready() -> void:
	doors.enabled = false
	doors.visible = false

func _on_player_detect_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		doors.enabled = true
		doors.visible = true
		
func spawnEnemies() -> void:
	pass
	
func decreaseCount() -> void:
	pass
