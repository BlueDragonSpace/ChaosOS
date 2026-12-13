extends Control

# you can also see in advance when eye is about to open (how?)
# what about it pauses the rest of the games too? interesting, interesting

const CONTROLS = "..."

@onready var nonanimated_eye: TextureRect = $TextureRect
@onready var eye_progress_visual: TextureProgressBar = $TextureRect/EyeProgressVisual
@onready var animated_eye: TextureRect = $AnimatedEye

@onready var dontpress: Label = $DONTPRESS
@onready var theyhunger: Label = $theyhunger


@onready var press_timer: Timer = $PressTimer
@onready var dont_press_timer: Timer = $DontPressTimer
@onready var growl: AudioStreamPlayer = $DontPressTimer/Growl

var allowed_to_press = true

func _on_press_timer_timeout() -> void:
	allowed_to_press = false
	dont_press_timer.start()
	
	growl.play_rpitch()
	
	nonanimated_eye.visible = false
	animated_eye.visible = true ## ??? how does AnimatedTexture work and why is it depreciated??
	dontpress.visible = true
	theyhunger.visible = false

func _on_dont_press_timer_timeout() -> void:
	allowed_to_press = true
	press_timer.wait_time = randi_range(22, 33)
	press_timer.start()
	
	nonanimated_eye.visible = true
	animated_eye.visible = false
	dontpress.visible = false
	theyhunger.visible = true
	

func _process(_delta: float) -> void:
	$DONTPRESS.offset_transform_position = Vector2(randf_range(0, 5), randf_range(0, 5))
	eye_progress_visual.value = 100 * (1 - press_timer.time_left / press_timer.wait_time)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_released() and not allowed_to_press:
			get_parent().get_parent().get_parent().get_parent().glitch_out()
