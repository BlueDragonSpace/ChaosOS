extends CharacterBody2D

#ugly path
@onready var jump: AudioStreamPlayer = $"../../Jump"

@onready var art: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 150.0
const JUMP_VELOCITY = -450
const GRAVITY_MULT = 1
@export var DEACCEL : float = 0.8 # halves speed every frame when not pressing a key at 0.5

## falling after losing a life is much slower
#var grace_fall = false

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		#if not grace_fall:
			velocity += get_gravity() * delta * GRAVITY_MULT
	else:
		art.play('idle')
		#else:
			#velocity.y = 0
			#velocity += get_gravity() * delta * GRAVITY_MULT
	#else:
		#grace_fall = false

	## Handle jump.
	#if Input.is_key_just_pressed("ui_accept") and is_on_floor():
		#velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x *= DEACCEL
		if abs(velocity.x) < 10: 
			velocity.x = 0

	move_and_slide()

func _input(event):
	
	if event is InputEventKey:
		if event.is_pressed():
			match(event.keycode):
				KEY_W: 
					#thankful I don't have to use floorboxes again but missing the precise movement i used to have
					if is_on_floor():
						velocity.y = JUMP_VELOCITY
						art.call_deferred("play", "jump")
						
						jump.play_rpitch(0.9, 1.1)
