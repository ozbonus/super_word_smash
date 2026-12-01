class_name GUI
extends CanvasLayer

signal start_new_game(player_count: int)
signal next_level
signal restart

@onready var toggle_gui_button: Button = $%ToggleGuiButton
@onready var player_count_buttons: HFlowContainer = %PlayerCountButtons
@onready var operator_controls: HFlowContainer = %OperatorControls
@onready var title_screen_button: Button = %TitleScreenButton
@onready var boot_screen_button: Button = %BootScreenButton
@onready var next_level_button: Button = %NextLevelButton

func _ready():
	GameStateService.game_state.connect(_on_game_state_change)
	_create_player_count_buttons()
	next_level_button.pressed.connect(_on_next_level_button_pressed)
	title_screen_button.pressed.connect(_on_title_screen_button_pressed)
	boot_screen_button.pressed.connect(_on_boot_screen_button_pressed)
	_reset()


## Populate a list of buttons to start the game with a certain number of
## players.
func _create_player_count_buttons() -> void:
	for count in range(1, 11):
		var button := Button.new()
		button.text = str(count)
		button.custom_minimum_size = Vector2(50, 50)
		button.pressed.connect(_on_player_count_button_pressed.bind(count))
		player_count_buttons.add_child(button)



## Emit the signal to begin a game with the declared number of players.
func _on_player_count_button_pressed(player_count: int) -> void:
	SoundEffectsService.play_success()
	start_new_game.emit(player_count)
	print_debug("Emit start new game with %s player(s)." % player_count)


## Show or hide GUI elements that operators use to control game states.
func _on_toggle_gui_button_toggled(toggled_on: bool):
	toggle_gui_button.release_focus()

	if !toggled_on:
		_reset()

	match GameStateService.current_state:
		Constants.GameState.TITLE:
			player_count_buttons.visible = toggled_on
			title_screen_button.visible = toggled_on
			boot_screen_button.visible = toggled_on
		Constants.GameState.COUNTING:
			title_screen_button.visible = toggled_on
			next_level_button.visible = toggled_on
			if DebugService.active:
				boot_screen_button.visible = toggled_on
		Constants.GameState.PLAYING:
			title_screen_button.visible = toggled_on
			next_level_button.visible = toggled_on
			if DebugService.active:
				boot_screen_button.visible = toggled_on
		Constants.GameState.SUCCESS:
			title_screen_button.visible = toggled_on
			next_level_button.visible = toggled_on
			if DebugService.active:
				boot_screen_button.visible = toggled_on
		Constants.GameState.PERFECT:
			title_screen_button.visible = toggled_on
			next_level_button.visible = toggled_on
			if DebugService.active:
				boot_screen_button.visible = toggled_on
		Constants.GameState.FINISHED:
			title_screen_button.visible = toggled_on
			next_level_button.visible = toggled_on
			if DebugService.active:
				boot_screen_button.visible = toggled_on


func _on_game_state_change(game_state: Constants.GameState):
	match game_state:
		_:
			_reset()


## Sets the visibility of all GUI elements to `false`, aside from the toggle.
func _reset() -> void:
	toggle_gui_button.set_pressed_no_signal(false)
	player_count_buttons.visible = false
	for child in operator_controls.get_children():
		if child is CanvasItem:
			child.visible = false
	

## Signal the game manager to skip to the next level, if possible. In practice
## this is done only in the unlikely event that the ball gets stuck on level
## geometry and the operator needs that game to progress.
func _on_next_level_button_pressed():
	next_level.emit()


## Signal the game manager to end the current game and return to the title.
func _on_title_screen_button_pressed():
	restart.emit()


## Immediately stop the current game and return to the boot menu. Note that this
## will not write to the game record, because returning to the boot menu should
## never be done in the middle of an actual game.
func _on_boot_screen_button_pressed():
	MusicService.stop()
	var result := get_tree().change_scene_to_file("res://boot/boot_menu.tscn")
	if result != OK:
		push_error("Could not load boot menu: %s" % result)