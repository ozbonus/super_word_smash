class_name GameOverMessage
extends Control

const PERFECT_MESSAGE = "PERFECT!"

@onready var label: RichTextLabel = $RichTextLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func show_perfect() -> void:
	label.text = PERFECT_MESSAGE
	SoundEffectsService.play_applause()
	_appear()


func _appear() -> void:
	visible = true
	animation_player.speed_scale = 1 / Engine.time_scale
	animation_player.play("appear")