extends Control

const CONTROLS = '???'

var all_keys = [KEY_Q, KEY_E, KEY_Y, KEY_H, KEY_L, KEY_Z, KEY_X, KEY_C, KEY_N, KEY_T, KEY_F, KEY_V]

#var possible_keys = 'QEYHLZXCNTFV'
# weird how you can interact with a string as if it was an array
# can't find this in the documentation either
# think I figured this out through other programming languages having similar traits??
var current_key = all_keys[randi_range(0, all_keys.size() - 1)]

@onready var key_to_press: Label = $KeyToPress
@onready var bottom_text: Label = $HBoxContainer/VBoxContainer/BottomText

# timerssss
@onready var warning_to_hold_soon: Timer = $WarningToHoldSoon
@onready var hold: Timer = $Hold
@onready var release: Timer = $Release

@onready var prepare_to_hold_sound: AudioStreamPlayer = $PrepareToHoldSound
@onready var release_sound: AudioStreamPlayer = $ReleaseSound

# should really use a state machine haha
var shake_key_to_press = false

var waiting_for_input = false
var hold_key = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_warning_sequence()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	if shake_key_to_press:
		key_to_press.offset_transform_position = Vector2(randf_range(-3, 3), randf_range(-3, 3))
	

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		match(event.keycode):
			current_key:
				if event.is_released() and hold_key:
					start_release_sequence()
					get_parent().get_parent().get_parent().get_parent().glitch_out()
				elif event.is_pressed() and waiting_for_input:
					start_hold_sequence()

func start_warning_sequence() -> void:
	release.stop()
	hold.stop()
	
	warning_to_hold_soon.start()
	
	var scale_tween = get_tree().create_tween()
	scale_tween.tween_property(key_to_press,"offset_transform_scale", Vector2(1.0 ,1.0), 2)
	
	#key_to_press.visible = true
	
	key_to_press.self_modulate = Color.hex(0xffffff)
	bottom_text.text = 'HOLD'
	
	waiting_for_input = true
	hold_key = false
	shake_key_to_press = true
	
	current_key = all_keys[randi_range(0, all_keys.size() - 1)]
	key_to_press.text = char(current_key)
	
	prepare_to_hold_sound.play()

func start_hold_sequence() -> void:
	warning_to_hold_soon.stop()
	release.stop()
	
	hold.start()
	
	var scale_tween = get_tree().create_tween()
	scale_tween.tween_property(key_to_press,"offset_transform_scale", Vector2(1.0, 1.0), 2)
	
	#key_to_press.visible = true
	
	key_to_press.self_modulate = Color.hex(0x730b14ff)
	bottom_text.text = 'HOLD'
	
	shake_key_to_press = false
	hold_key = true
	waiting_for_input = false
	
	prepare_to_hold_sound.stop()

func start_release_sequence() -> void:
	warning_to_hold_soon.stop()
	hold.stop()
	
	release.start()
	
	var scale_tween = get_tree().create_tween()
	scale_tween.tween_property(key_to_press,"offset_transform_scale", Vector2(0.0, 0.0), 2)
	
	#key_to_press.visible = false
	
	key_to_press.self_modulate = Color.hex(0xffffff)
	bottom_text.text = 'WAIT'
	
	shake_key_to_press = false
	hold_key = false
	waiting_for_input = false
	
	release_sound.play()


func _on_warning_to_hold_soon_timeout() -> void:
	# player took too long to respond, go to straight release wait, no need for hold
	get_parent().get_parent().get_parent().get_parent().glitch_out()
	start_release_sequence()

func _on_hold_timeout() -> void:
	start_release_sequence()

func _on_release_timeout() -> void:
	start_warning_sequence()
	
