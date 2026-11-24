extends Node2D

func _ready() -> void:
	%DebugModeCheckbox.button_pressed = SettingsService.debug
	%FlavorSelector.selected = SettingsService.flavor


func _on_debug_mode_checkbox_toggled(toggled_on: bool):
	SettingsService.set_debug(toggled_on)


func _on_option_button_item_selected(index: int):
	SettingsService.set_flavor(index)
