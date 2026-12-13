extends Node3D

const CONTROLS = "I Up, K Down"

@onready var Root = get_tree().get_first_node_in_group("Root")

@onready var burd: CharacterBody3D = $Burd

@export var burd_speed = 10

@onready var pipe_gap_spawn_timer: Timer = $PipeGapSpawnTimer
@onready var bird_flap: AudioStreamPlayer = $BirdFlap

const PIPE_GAP = preload("uid://duj6aglqpcoak")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_pipe(40)
	spawn_pipe(80)
	spawn_pipe(120)

func _process(delta: float) -> void:
	if Input.is_action_pressed("flappy_up"):
		burd.position.y += burd_speed * delta
		if not bird_flap.playing:
			bird_flap.play_rpitch(1.0, 1.2)
	elif Input.is_action_pressed('flappy_down'):
		burd.position.y -= burd_speed * delta
		if not bird_flap.playing:
			bird_flap.play_rpitch(0.8, 1.0)
		
	burd.position.y = clamp(burd.position.y, -4, 4)
	
func player_got_hit() -> void:
	get_parent().get_parent().get_parent().get_parent().glitch_out()
	# should probably like blow something up or something

func spawn_pipe(z_pos: int = 100) -> void:
	var second_pipe_child = PIPE_GAP.instantiate()
	second_pipe_child.position.z = z_pos
	
	$PipeHolder.add_child(second_pipe_child)

func _on_pipe_gap_spawn_timer_timeout() -> void:
	pipe_gap_spawn_timer.wait_time = randi_range(8, 11)
	spawn_pipe()

#
#func _input(event: InputEvent) -> void:
	#if event is InputEventKey:
		#if event.is_pressed():
			#match(event.keycode):
				#KEY_T:
					#burd.position.y += burd_speed
				#KEY_B:
					#burd.position.y -= burd_speed
		#
		#burd.position.y = clamp(burd.position.y, -4, 4)
