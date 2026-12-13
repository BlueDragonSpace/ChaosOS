extends Node3D

const CONTROLS = 'SPACEBAR'

# why is it so far away from origin? needs to not intersect with anti-grav-bird

# no, not jump rope, it's too difficutl
# instead, jump correct amount of times heard / displayed on screen after it flashes

# every 20 or so seconds

@onready var wait: Timer = $Wait
@onready var need_to_jump: Timer = $NeedToJump

@onready var potato: RigidBody3D = $Offset/Potato
@onready var can_jump_area: Area3D = $Offset/CanJumpArea

@onready var labels: VBoxContainer = $UI/Labels
@onready var jumps_needed_visual: Label = $UI/Labels/JumpsNeededVisual

@export var random_jump = 0.8
@export var rotate_offset = 0.5
@export var jump_height = 5

@onready var need_attention: AudioStreamPlayer = $NeedAttention
@onready var chicken_jump: AudioStreamPlayer = $ChickenJump
@onready var chicken_jump_2: AudioStreamPlayer = $ChickenJump2
@onready var chicken_jumpscare: AudioStreamPlayer = $ChickenJumpscare

# can_jump is now (does game track those jumps) so player can see spacebar activates that node (plus funi boredom)
var can_jump = false
var jumps_needed = randi_range(2, 4)
var jump_count = 0

func _process(_delta: float) -> void:
	jumps_needed_visual.offset_transform_position = Vector2(randf_range(0, 2), randf_range(0, 2))

func _input(event: InputEvent) -> void:
	# im pretty sure there's a more optimal way for this but we're in a game jam here
	# haha i love repeating myself
	if event is InputEventKey and event.is_released()and can_jump_area.has_overlapping_bodies():
		match(event.keycode):
			KEY_SPACE:
				potato.apply_impulse(Vector3(randf_range(-random_jump, random_jump), jump_height, randf_range(-random_jump, random_jump)), \
					Vector3(randf_range(-rotate_offset, rotate_offset), 0, randf_range(-rotate_offset, rotate_offset)))
				
				# chicken
				match(randi_range(0, 9)):
					0, 1, 2:
						chicken_jump.play_rpitch(0.95, 1.1)
					3, 4, 5, 6, 7, 8:
						chicken_jump_2.play_rpitch(0.95, 1.1)
					9:
						chicken_jumpscare.play()
				
				if can_jump:
					jump_count += 1
					
					jumps_needed_visual.text = str(jumps_needed - jump_count)
					if jumps_needed - jump_count == 1:
						$UI/Labels/Jumps.text = "Jump"
					else:
						$UI/Labels/Jumps.text = "Jumps"
					
					if jump_count > jumps_needed:
						# why would you go over dingbat? now you autofail
						finish_need_to_jump()
						need_to_jump.stop()


func _on_wait_timeout() -> void:
	jumps_needed = randi_range(2, 4)
	jumps_needed_visual.text = str(jumps_needed)
	labels.visible = true
	can_jump = true
	
	need_to_jump.start()
	
	need_attention.play()

func finish_need_to_jump() -> void:
	can_jump = false
	
	if jump_count == jumps_needed:
		pass # yay!!
	else:
		get_parent().get_parent().get_parent().get_parent().glitch_out()
	
	jump_count = 0
	labels.visible = false
	
	wait.wait_time = randi_range(27, 38)
	wait.start()

func _on_need_to_jump_timeout() -> void:
	finish_need_to_jump()
