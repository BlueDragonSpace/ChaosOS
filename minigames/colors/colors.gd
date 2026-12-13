extends Control

@onready var plate: TextureRect = $Plate
@onready var animate: AnimationPlayer = $Plate/Animate

@onready var win: AudioStreamPlayer = $Win

const CONTROLS = "RGBYO"

# same order as controls
# these colors fix with the pallete but I think they aren't all that clear
var COLORS = [Color.hex(0x730b14ff), Color.hex(0x50b347ff), Color.hex(0x463e99ff), Color.hex(0xbfa860ff), Color.hex(0xb37447ff)]

# also I'm gonna need to add a colorblind mode haha

var time = 0

var current_color = randi_range(0, 4)
var reversing = false

func _ready() -> void:
	choose_color(1283951324, true)

func _process(_delta: float) -> void:
	plate.offset_transform_scale = Vector2(sin(time * 0.01), cos(time * 0.01))
	
	time += 1

func choose_color(chosen_color: int, ignore_failure: bool = false) -> void:
	if chosen_color == current_color or ignore_failure:
		win.play() # yay 
	else:
		get_parent().get_parent().get_parent().get_parent().glitch_out()
	
	current_color = randi_range(0, 4)
	plate.modulate = COLORS[current_color]
	
	animate.stop()
	plate.self_modulate = Color.WHITE
	animate.play("smallerDuller", 1, -16, true) # reverse play
	reversing = true
	animate.queue("smallerDuller")

func _input(event: InputEvent) -> void:
	# im pretty sure there's a more optimal way for this but we're in a game jam here
	if event is InputEventKey and event.is_released():
		match(event.keycode):
			KEY_R:
				choose_color(0)
			KEY_G:
				choose_color(1)
			KEY_B:
				choose_color(2)
			KEY_Y:
				choose_color(3)
			KEY_O:
				choose_color(4)

func _on_animate_animation_finished(_anim_name: StringName) -> void:
	if not reversing:
	# took too long
		choose_color(1513259)
	
	reversing = false
