@tool
extends Node

## A list of every flavor that the operator can select.
@export var flavors: Array[GameFlavor]:
	set(value):
		flavors = value
		update_configuration_warnings()
## The default flavor in case one is not found in the settings.
@export var default_flavor: GameFlavor:
	set(value):
		default_flavor = value
		update_configuration_warnings()

## The currently selected game flavor. Aside from the settings service, all other
## parts of the game that need to know the current game service should call this
## property.
var game_flavor: GameFlavor

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	game_flavor = default_flavor
	var saved_game_flavor_id := SettingsService.game_flavor_id
	for flavor in flavors:
		if flavor.id == saved_game_flavor_id:
			game_flavor = flavor
			break

func _get_configuration_warnings() -> PackedStringArray:
	if flavors.is_empty():
		return ["The flavors list must contain at least one flavor."]
	if flavors.has(null):
		return ["The flavors array cannot contain null values."]
	if default_flavor == null:
		return ["There must be a default flavor."]
	if default_flavor not in flavors:
		return ["The default flavor must be a part of the flavors array."]
	return []

func set_flavor(flavor: GameFlavor) -> void:
	game_flavor = flavor
	SettingsService.set_flavor(flavor)
