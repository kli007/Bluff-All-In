extends Node
@onready var player: CharacterBody2D = $Player
@onready var projGroup: Node = $ProjectileGroup
@onready var itemGroup: Node = $ItemGroup
@onready var enemyGroup: Node = $EnemyGroup
var current_room: Node2D

# Called when the node enters the scene tree for the first time.
func _enter_tree() -> void:
	current_room = $TestArea
	Global.mainNode = self
	Global.pendNodes = get_node("HUD/PendCardsControl/PendCards").get_children()
	Global.playedNodes = get_node("HUD/UserUIControl/PlayedCards").get_children()
	
func change_room(path: String) -> void:
	freeGroup(projGroup)
	freeGroup(itemGroup)
	freeGroup(enemyGroup)
	if current_room:
		current_room.call_deferred("remove_child", current_room)
		current_room.call_deferred("queue_free")
	current_room = load(path).instantiate()
	add_child(current_room)
	var spawn: Area2D = current_room.get_node_or_null("PlayerSpawn")
	if spawn:
		player.global_position = spawn.global_position
		player.spawnLocation = spawn.global_position
		
func freeGroup(group: Node) -> void:
	for child in group.get_children():
		child.call_deferred("queue_free")
