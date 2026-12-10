extends Node2D
@onready var door: TileMapLayer = $Doors
@onready var marker: Node2D = $Marker2D
@onready var detector: Area2D = $PlayerDetect
@onready var threshold: Area2D = $PlayerPass
@onready var creditTimer: Timer = $CreditTimer

var chargerBoss: Resource = preload("res://Enemy/Boss/chargerBoss.tscn")
var credits: Resource = preload("res://Menu/Credits.tscn")
var cameraLimits: Dictionary = {'Bottom': -1350, 'Left': -550 , 'Top': - 1750, 'Right': 550}

func  _ready() -> void:
	door.enabled = false
	door.visible = false

		
func spawnBoss() -> void:
	var group: Node = Global.mainNode.get_node("EnemyGroup")
	var boss: Node = chargerBoss.instantiate()
	Global.mainNode.freeGroup(group)
	boss.position = marker.global_position
	boss.boss_defeat.connect(creditTimer.start, CONNECT_ONE_SHOT)
	group.call_deferred("add_child", boss)
	
	
func endDEMO() -> void:
	get_tree().call_deferred('change_scene_to_packed', credits)

func _on_player_pass_body_exited(body: Node2D) -> void:
	if body.name == "Player" and body in detector.get_overlapping_bodies():
		door.enabled = true
		door.visible = true
		spawnBoss()
		Global.mainNode.setCameraLimits(cameraLimits)
		detector.set_deferred('monitoring', false)
		threshold.set_deferred('monitoring', false)
		


func _on_credit_timer_timeout() -> void:
	endDEMO()
