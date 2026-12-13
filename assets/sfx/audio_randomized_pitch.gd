extends AudioStreamPlayer

func play_rpitch(min: float = 0.75, max: float = 1.25) -> void:
	pitch_scale = randf_range(min, max)
	play()
