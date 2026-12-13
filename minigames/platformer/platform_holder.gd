extends Node2D
#always falling
@export var fall_speed : float = 5
@export var x_width : int = 140

const PLATFORM = preload("uid://v14jt5n3p5k8")

func _ready() -> void:
	# why didn't I just use a for loop lul
	add_another_platform(0)
	add_another_platform(1)
	add_another_platform(2)
	add_another_platform(3)
	add_another_platform(4)
	add_another_platform(5)
	add_another_platform(6)
	add_another_platform(7)
	add_another_platform(8)
	
	# makes platforms and forces them to be in the playable area


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta

func add_another_platform(initial_call: int = 15325123) -> void:
	
	var platty = PLATFORM.instantiate()
	@warning_ignore("integer_division")
	platty.position.x = randi_range(x_width / 2, -x_width / 2)
	# camera max height plus platform height / 2
	
	add_child(platty)
	
	if initial_call == 0:
		platty.position.y = -48
	elif initial_call == 1:
		platty.position.y = -96
	elif initial_call == 2:
		platty.position.y = -48 * 3 
	elif initial_call < 15000:
		platty.position.y = -48 * (initial_call + 1)
	else:
		@warning_ignore("integer_division")
		platty.global_position.y = -48 * 10
	# platforms cannot be above other platforms or it would be impossible to get to the next one
	# on second thought no just make them one way platforms


func _on_new_platform_timer_timeout() -> void:
	add_another_platform()
