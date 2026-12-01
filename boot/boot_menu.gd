extends Node2D

@onready var debug_mode_checkbox: CheckBox = %DebugModeCheckbox
@onready var flavor_selector: OptionButton = %FlavorSelector

func _ready() -> void:
	# Set the debug mode checkbox to the current value as provided by the settings
	# service.
	debug_mode_checkbox.button_pressed = DebugService.active
	
	# Clear the flavor selector, then populate it with the list of flavors
	# provided by the flavor service. Select the flavor that is the current
	# flavor.
	flavor_selector.clear()
	for i in FlavorService.flavors.size():
		var flavor := FlavorService.flavors[i]
		flavor_selector.add_item(flavor.display_name, i)
		if flavor == FlavorService.game_flavor:
			flavor_selector.select(i)



func _on_debug_mode_checkbox_toggled(toggled_on: bool):
	DebugService.set_debug(toggled_on)


func _on_option_button_item_selected(index: int):
	FlavorService.set_flavor(FlavorService.flavors[index])


func _on_start_button_pressed() -> void:
	var result := get_tree().change_scene_to_file("res://GameManager.tscn")
	if result != OK:
		push_error("Could not load game manager: %s" % result)


func _on_export_log_button_pressed():
	GameRecordService.export()
