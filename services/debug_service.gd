extends Node

var active: bool


func _ready() -> void:
	active = SettingsService.debug

func set_debug(value: bool):
	active = value
	SettingsService.set_debug(value)