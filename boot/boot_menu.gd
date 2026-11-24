extends Node2D

## An array of every flavor that the operator can select.
@export var flavors: Array[GameFlavor]
@onready var debug_mode_checkbox: CheckBox = %DebugModeCheckbox
@onready var flavor_selector: OptionButton = %FlavorSelector

func _ready() -> void:
	debug_mode_checkbox.button_pressed = SettingsService.debug
	
	flavor_selector.clear()
	for i in flavors.size():
		flavor_selector.add_item(flavors[i].display_name, i)
		if flavors[i].id == SettingsService.flavor:
			flavor_selector.selected = i


func _on_debug_mode_checkbox_toggled(toggled_on: bool):
	SettingsService.set_debug(toggled_on)


func _on_option_button_item_selected(index: int):
	SettingsService.set_flavor(flavors[index].id)
