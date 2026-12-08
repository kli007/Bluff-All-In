class_name CopyData
extends Resource

#player
@export var player_health: float = 100.0
@export var player_location: Vector2 = Vector2.ZERO
@export var player_projectiles: int = 0
@export var current_deck: Array = []
@export var pend_cards: Array = []
@export var played_cards: Array = []

#main
@export var itemGroup: Array = []
@export var enemyGroup: Array = []
@export var current_room: String = ""
