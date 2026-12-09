extends Area2D
@onready var animNode: AnimationPlayer = $AnimationPlayer
@onready var audioPlayer: AudioStreamPlayer2D = $AudioPlayer

var cardList: Array

func setCardList(newList: Array) -> void:
	cardList = newList
	
func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		print('New Cards: ', cardList)
		body.deckNode.addCards(cardList)
		body.setPendCard()
		animNode.play("Pickup")
		
func _on_countdown_timeout() -> void:
	animNode.play("Blink")
