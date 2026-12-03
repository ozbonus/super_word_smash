class_name TitleScreen
extends Node2D

signal start_new_game()

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready():
	animation_player.play("idle")


func _on_start_button_pressed():
	SoundEffectsService.play_success()
	start_new_game.emit()
