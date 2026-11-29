class_name TitleScreen
extends Node2D

signal start_new_game()

@onready var mute_toggle: CheckButton = %MuteToggle
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready():
	mute_toggle.button_pressed = SettingsService.mute_audio
	animation_player.play("idle")


func _on_mute_toggle_toggled(toggled_on: bool):
	SettingsService.mute_audio = toggled_on
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), toggled_on)


func _on_start_button_pressed():
	SoundEffectsService.play_success()
	start_new_game.emit()
