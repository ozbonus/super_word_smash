extends Node

const DEFAULTS_PATH = "res://default_settings.ini"
const USER_SETTINGS_PATH = "user://settings.ini"
const LENGTH_MIN = 10.0
const LENGTH_MAX = 300.0
const LENGTH_STEP = 10.0

@export_group("Default settings")
@export var mute_audio := false
@export_range(LENGTH_MIN, LENGTH_MAX, LENGTH_STEP, "suffix:seconds") var game_length := 300.0

var config := ConfigFile.new()
var debug: bool
var game_flavor_id: StringName


func _ready() -> void:
  var defaults_error := config.load(DEFAULTS_PATH)
  if defaults_error != OK:
    push_error("Could not load %s: %s" % [DEFAULTS_PATH, defaults_error])

  # User settings override defaults when the file exists.
  var user_error := config.load(USER_SETTINGS_PATH)
  if user_error != OK and user_error != ERR_FILE_NOT_FOUND:
    push_error("Could not load %s: %s" % [USER_SETTINGS_PATH, user_error])

  debug = config.get_value("debug", "enabled", false)
  game_flavor_id = config.get_value("flavor", "flavor_id")

func set_debug(value: bool) -> void:
  debug = value
  config.set_value("debug", "enabled", value)
  var result := config.save(USER_SETTINGS_PATH)
  if result == OK:
    print_debug("Debug mode toggled to %s." % value)
  else:
    push_error("Failed to save debug value at %s: %s" % [USER_SETTINGS_PATH, result])


func set_flavor(flavor: GameFlavor) -> void:
  game_flavor_id = flavor.id
  config.set_value("flavor", "flavor_id", flavor.id)
  var result := config.save(USER_SETTINGS_PATH)
  if result == OK:
    print_debug("[Settings Service] '%s' (ID: %s) set as flavor." % [flavor.display_name, flavor.id])
  else:
    push_error("Failed to save flavor value at %s: %s" % [USER_SETTINGS_PATH, result])
