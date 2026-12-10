extends Control
var burnInput: String
var secondInput: String

@export var SecondButton: String = ""
@onready var label: Label = $Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	burnInput = refresh("Burn")
	secondInput = refresh(SecondButton)
	label.text = ("Hold [Burn]: " + burnInput + 
	"\nand press [" + SecondButton + "]: " + secondInput + 
	"\nwith at least one card in hand")
	
	
func refresh(input: String) -> String:
	var names: PackedStringArray = []
	for event in InputMap.action_get_events(input):
		names.append(event.as_text().get_slice(" (", 0).get_slice(" - ", 0))
	return ", ".join(names)
