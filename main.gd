extends Node
@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var projGroup: Node = $ProjectileGroup
@onready var itemGroup: Node = $ItemGroup
@onready var enemyGroup: Node = $EnemyGroup
@onready var pauseScreen: MarginContainer = $PauseLayer/PauseMenu
var current_room: Node2D
var gameover_screen: Resource = preload("res://Menu/DeathMenu.tscn")

# Called when the node enters the scene tree for the first time.
func _enter_tree() -> void:
	Global.mainNode = self
	Global.pendNodes = get_node("HUD/PendCardsControl/PendCards").get_children()
	Global.playedNodes = get_node("HUD/UserUIControl/PlayedCards").get_children()
	
func _ready() -> void:
	if Global.load_condition:
		Global.continueGame()
	else:
		change_room("res://Area/TEST/TestArea2.tscn")
	preload("res://Menu/options_menu.gd").loadBindings()
	
func change_room(path: String) -> void:
	freeALLGroups()
	if current_room:
		current_room.call_deferred("remove_child", current_room)
		current_room.call_deferred("queue_free")
	current_room = load(path).instantiate()
	add_child(current_room)
	setCameraLimits(current_room.get_meta("Limits"))
	var spawn: Area2D = current_room.get_node_or_null("PlayerSpawn")
	if spawn:
		player.global_position = spawn.global_position
		player.checkPoint = spawn.global_position
		
func freeGroup(group: Node) -> void:
	for child in group.get_children():
		group.call_deferred('remove_child', child)
		child.call_deferred("queue_free")
		
func freeALLGroups() -> void:
	freeGroup(projGroup)
	freeGroup(itemGroup)
	freeGroup(enemyGroup)
		
func setCameraLimits(limits: Dictionary) -> void:
	camera.limit_bottom = limits.Bottom
	camera.limit_left = limits.Left
	camera.limit_top = limits.Top
	camera.limit_right = limits.Right
	
func switchToMenu(menu: Resource) -> void:
	get_tree().call_deferred('change_scene_to_packed', menu)
	
func loadCheckpoint(checkpoint: Vector2) -> void:
	player.global_position = checkpoint
	player.checkPoint = checkpoint

func pause() -> void:
	pauseScreen.visible = true
	get_tree().paused = true
	
