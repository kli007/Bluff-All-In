extends Node
var mainNode: Node
var pendNodes: Array = []
var playedNodes: Array = []
var default_air_friction: float = 10.0
var default_ground_friction: float = 50.0

const COPY_PATH := "res://Save/copygame.tres"
const SAVE_PATH := "res://Save/savegame.tres"

var load_condition: bool = false
var prev_option_menu: String

func saveGame(player: CharacterBody2D) -> void:
	var newData := SaveData.new()
	on_save_capture(newData, player)
	ResourceSaver.save(newData, SAVE_PATH)
	
func loadGame() -> Dictionary:
	var returnDict: Dictionary
	if not hasSave(SAVE_PATH):
		push_warning('No save file found.')
		return returnDict
	var loadedData := ResourceLoader.load(SAVE_PATH) as SaveData
	if loadedData == null:
		push_error('Save file corrupted or invalid.')
		return returnDict
	returnDict["Room"] = loadedData.current_room
	returnDict["Checkpoint"] = loadedData.player_checkpoint
	return returnDict
	
func copyGame(player: CharacterBody2D) -> void:
	var newData := CopyData.new()
	on_copy_capture(newData, player)
	ResourceSaver.save(newData, COPY_PATH)
	print('Copied Game')

func pasteGame(player: CharacterBody2D) -> void:
	if not hasSave(COPY_PATH):
		push_warning('No save file found.')
		return
	var pastedData := ResourceLoader.load(COPY_PATH) as CopyData
	if pastedData == null:
		push_error('Save file corrupted or invalid.')
		return
	on_copy_dispense(pastedData, player)
	print('Pasted Game')

func hasSave(Path: String) -> bool:
	return FileAccess.file_exists(Path)
	
func on_save_capture(data: SaveData, player: CharacterBody2D) -> void:
	data.current_room = mainNode.current_room.scene_file_path
	data.player_checkpoint = player.checkPoint
	
func on_copy_capture(data: CopyData, player: CharacterBody2D) -> void:
	data.current_room = mainNode.current_room.scene_file_path
	data.player_health = player.healthNode.health
	data.player_location = player.global_position
	data.player_projectiles = player.projNode.projectileLanded
	data.current_deck = player.deckNode.activeArray
	data.pend_cards = CardData.exportCardList(Global.pendNodes)
	data.played_cards = CardData.exportCardList(Global.playedNodes)
	data.itemGroup = save_groups(mainNode.itemGroup)
	data.enemyGroup = save_groups(mainNode.enemyGroup)
	
	
func on_copy_dispense(data: CopyData, player: CharacterBody2D) -> void:
	load_room(data.current_room)
	player.healthNode.setHealth(data.player_health)
	player.global_position = data.player_location
	player.projNode.setProjectiles(data.player_projectiles)
	player.deckNode.activeArray = data.current_deck
	load_cards(data.pend_cards, Global.pendNodes)
	load_cards(data.played_cards, Global.playedNodes)
	load_groups(data.itemGroup, mainNode.itemGroup)
	load_groups(data.enemyGroup, mainNode.enemyGroup)
	
func load_cards(cardArray: Array, cardNodes: Array) -> void:
	CardData.removeCards(cardNodes)
	for card in cardArray:
		if card['rank'] != '' and card['suit'] != '':
			CardData.setCards(card, cardNodes)
			
func load_groups(children: Array, groupNode: Node) -> void:
	for child in children:
		var node: Node = load(child["scene"]).instantiate()
		node.position = child["position"]
		groupNode.add_child(node)
		'if child.has("data") and node.has_method("load_save_data"):
			node.load_save_data(child["data"])' # optional as well see below
		
func save_groups(groupNode: Node) -> Array:
	var returnArray: Array = []
	for child in groupNode.get_children():
		if child.scene_file_path == "":
			continue
		var entry := {"scene": child.scene_file_path, "position": child.global_position}
		'if child.has_method("get_save_data"):
			entry["data"] = child.get_save_data()' #optional stuff to add to entities
		returnArray.append(entry)
	return returnArray
	
func load_room(saved_room: String) -> void:
	var mainRoom: Node2D = mainNode.current_room
	if mainRoom:
		mainNode.call_deferred("remove_child", mainRoom)
		mainRoom.call_deferred("queue_free")
	mainNode.current_room = load(saved_room).instantiate()
	var newRoom: Node2D = mainNode.current_room
	var enemies: Node = newRoom.get_node_or_null("Enemies")
	if enemies:
		newRoom.remove_child(enemies)
		enemies.free()
	mainNode.freeALLGroups()
	mainNode.add_child(mainNode.current_room)
	mainNode.setCameraLimits(mainNode.current_room.get_meta("Limits"))
	
func continueGame() -> void:
	var loadData: Dictionary = loadGame()
	if loadData.has("Room") and loadData.has("Checkpoint"):
		mainNode.change_room(loadData["Room"])
		mainNode.loadCheckpoint(loadData["Checkpoint"])
		load_condition = false
