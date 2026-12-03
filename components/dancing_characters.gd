extends CanvasLayer

@export var dance_velocity: Vector2 = Vector2(2.0, 3.0) ## Min/max complete hops per second, sampled once per sprite.
@export var dance_amplitude: Vector2 = Vector2(16.0, 64.0) ## Min/max hop height in pixels above the editor position, sampled once per sprite.


func _ready() -> void:
	if not _valid_dance_settings():
		push_error("Dancing characters require finite, ordered ranges, positive speed, and nonnegative height.")
		return

	for character: Sprite2D in get_children():
		var velocity := randf_range(dance_velocity.x, dance_velocity.y)
		var amplitude := randf_range(dance_amplitude.x, dance_amplitude.y)
		var startup := character.create_tween()
		startup.tween_callback(_dance_character.bind(character, character.position.y, velocity, amplitude)).set_delay(randf_range(0.0, 1.0 / velocity))


func _valid_dance_settings() -> bool:
	return (
		dance_velocity.is_finite() and dance_amplitude.is_finite()
		and dance_velocity.x <= dance_velocity.y
		and dance_amplitude.x <= dance_amplitude.y
		and dance_velocity.x > 0.0 and dance_amplitude.x >= 0.0
	)


func _dance_character(character: Sprite2D, baseline: float, velocity: float, amplitude: float) -> void:
	var half_period := 0.5 / velocity
	var tween := character.create_tween().set_loops().set_trans(Tween.TRANS_QUAD)
	tween.tween_property(character, "position:y", baseline - amplitude, half_period).set_ease(Tween.EASE_OUT)
	tween.tween_property(character, "position:y", baseline, half_period).set_ease(Tween.EASE_IN)
