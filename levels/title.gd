class_name TitleScreen
extends Node2D

signal start_new_game()

@export var dance_velocity: float = 1.0 ## Complete hops per second before random variation.
@export var dance_velocity_range: Vector2 = Vector2(0.0, 100.0) ## Min/max additive speed offsets, sampled once per sprite.
@export var dance_amplitude: float = 1.0 ## Hop height in pixels above the editor position.
@export var dance_amplitude_range: Vector2 = Vector2(0.0, 100.0) ## Min/max additive height offsets, sampled once per sprite.

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready():
	animation_player.play("idle")
	_start_character_dances()


func _start_character_dances() -> void:
	var characters := get_node_or_null("%Characters")
	if characters == null:
		return
	if not characters is CanvasLayer:
		push_error("Title screen Characters must be a CanvasLayer.")
		return
	if not _valid_dance_settings():
		push_error("Title dance requires finite, ordered ranges, positive effective speed, and nonnegative effective height.")
		return

	for character: Sprite2D in characters.get_children():
		var velocity := dance_velocity + randf_range(dance_velocity_range.x, dance_velocity_range.y)
		var amplitude := dance_amplitude + randf_range(dance_amplitude_range.x, dance_amplitude_range.y)
		var startup := character.create_tween()
		startup.tween_callback(_dance_character.bind(character, character.position.y, velocity, amplitude)).set_delay(randf_range(0.0, 1.0 / velocity))


func _valid_dance_settings() -> bool:
	var velocities := dance_velocity_range + Vector2.ONE * dance_velocity
	var amplitudes := dance_amplitude_range + Vector2.ONE * dance_amplitude
	return (
		is_finite(dance_velocity) and is_finite(dance_amplitude)
		and dance_velocity_range.is_finite() and dance_amplitude_range.is_finite()
		and velocities.is_finite() and amplitudes.is_finite()
		and dance_velocity_range.x <= dance_velocity_range.y
		and dance_amplitude_range.x <= dance_amplitude_range.y
		and velocities.x > 0.0 and amplitudes.x >= 0.0
	)


func _dance_character(character: Sprite2D, baseline: float, velocity: float, amplitude: float) -> void:
	var half_period := 0.5 / velocity
	var tween := character.create_tween().set_loops().set_trans(Tween.TRANS_QUAD)
	tween.tween_property(character, "position:y", baseline - amplitude, half_period).set_ease(Tween.EASE_OUT)
	tween.tween_property(character, "position:y", baseline, half_period).set_ease(Tween.EASE_IN)


func _on_start_button_pressed():
	SoundEffectsService.play_success()
	start_new_game.emit()
