extends Node2D

@onready var door: TileMapLayer = $Doors
@onready var markers: Node2D = $Markers
@onready var detector: Area2D = $PlayerDetect
@onready var portal: Area2D = $AreaPortal


var enemies_remaining: int

var chargers := preload("res://Enemy/chargerEnemy.tscn")

func  _ready() -> void:
	door.enabled = false
	door.visible = false

func _on_player_detect_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		door.enabled = true
		door.visible = true
		spawnEnemies()
		detector.set_deferred('monitoring', false)
		
func spawnEnemies() -> void:
	var group: Node = Global.mainNode.get_node("EnemyGroup")
	for marker in markers.get_children():
		var newEnemy := chargers.instantiate()
		newEnemy.position = marker.global_position
		newEnemy.get_node("HealthManager").health_empty.connect(decreaseCount, CONNECT_ONE_SHOT)
		group.call_deferred("add_child", newEnemy)
		enemies_remaining += 1
	
func decreaseCount() -> void:
	enemies_remaining -= 1
	if enemies_remaining <= 0:
		portal.activate()
