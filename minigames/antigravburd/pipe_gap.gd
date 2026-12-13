extends Node3D

@export var pipe_speed = 2.5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position.y = randf_range(-4, 4)

func _process(delta: float) -> void:
	position.z -= pipe_speed * delta

func _on_visible_on_screen_notifier_3d_screen_exited() -> void:
	queue_free()

func _on_pipe_body_entered(_body: Node3D) -> void:
	#terrible code
	get_parent().get_parent().player_got_hit()
	
	# blow up the pipe
