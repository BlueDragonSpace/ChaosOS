extends Control

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("screenshot"):
		print("Click...")
		get_viewport().get_texture().get_image().save_png("D:/Downloads/chaosOSThumbnail.png")
