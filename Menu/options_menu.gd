extends MarginContainer

const SAVE_PATH := "user://controls.cfg"
@onready var row1: VBoxContainer = $VBoxContainer/HBoxContainer/Row1
@onready var row2: VBoxContainer = $VBoxContainer/HBoxContainer/Row2
var waiting: Button
var combinedRows: Array

func _ready() -> void:
	combinedRows += row1.get_children()
	combinedRows += row2.get_children()
	for row in combinedRows:
			var button: Button = row.get_node("Key")
			button.pressed.connect(func(): waiting = button; button.text = "...")
			refresh(button)
	row1.get_child(0).get_node("Key").grab_focus()

func isPad(event: InputEvent) -> bool:
	return event is InputEventJoypadButton or event is InputEventJoypadMotion

func refresh(button: Button) -> void:
	var names: PackedStringArray = []
	for event in InputMap.action_get_events(button.get_parent().name):
		names.append(event.as_text().get_slice(" (", 0).get_slice(" - ", 0))
	button.text = ", ".join(names)

func _input(event: InputEvent) -> void:
	if waiting == null or not event.is_pressed() or event.is_echo():
		return
	var cancel: bool = event is InputEventKey and event.physical_keycode == KEY_ESCAPE
	if not cancel:
		var action: StringName = waiting.get_parent().name
		for old in InputMap.action_get_events(action):
			if isPad(old) == isPad(event):
				InputMap.action_erase_event(action, old)
		event.device = -1
		if event is InputEventJoypadMotion:
			event.axis_value = signf(event.axis_value)
		InputMap.action_add_event(action, event)
		save()
	refresh(waiting)
	waiting = null
	get_viewport().set_input_as_handled()

func save() -> void:
	var config := ConfigFile.new()
	for row in combinedRows:
		config.set_value("controls", row.name, InputMap.action_get_events(row.name))
	config.save(SAVE_PATH)

static func loadBindings() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	for action in config.get_section_keys("controls"):
		InputMap.action_erase_events(action)
		for event in config.get_value("controls", action):
			InputMap.action_add_event(action, event)

func _on_reset_pressed() -> void:
	InputMap.load_from_project_settings()
	DirAccess.remove_absolute(SAVE_PATH)
	get_tree().reload_current_scene()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(Global.prev_option_menu)
	#find a way to do this in paused
