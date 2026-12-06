extends Node2D
@onready var door: TileMapLayer = $Doors
@onready var marker: Node2D = $Marker2D
@onready var detector: Area2D = $PlayerDetect
@onready var threshold: Area2D = $PlayerPass

var chargerBoss := preload("res://Enemy/Boss/chargerBoss.tscn")

func  _ready() -> void:
	door.enabled = false
	door.visible = false

		
func spawnBoss() -> void:
	var group: Node = Global.mainNode.get_node("EnemyGroup")
	var boss := chargerBoss.instantiate()
	Global.mainNode.freeGroup(group)
	boss.position = marker.global_position
	boss.get_node("HealthManager").health_empty.connect(endDEMO, CONNECT_ONE_SHOT)
	group.call_deferred("add_child", boss)
	
	
func endDEMO() -> void:
	pass

func _on_player_pass_body_exited(body: Node2D) -> void:
	if body.name == "Player" and body in detector.get_overlapping_bodies():
		door.enabled = true
		door.visible = true
		spawnBoss()
		detector.set_deferred('monitoring', false)
		threshold.set_deferred('monitoring', false)
