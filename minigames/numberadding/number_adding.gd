extends Control

const CONTROLS = "1234567890"

@onready var Root = get_tree().get_first_node_in_group("Root")

@onready var fail_timer_visual: TextureProgressBar = $FailTimerVisual
@onready var checkmark: TextureRect = $Checkmark
@onready var not_checkmark: TextureRect = $NotCheckmark

@onready var fail_timer: Timer = $FailTimerVisual/FailTimer
@onready var checkmark_visible_timer: Timer = $CheckmarkVisibleTimer

@onready var number_1: Label = $HBoxContainer/Number1
@onready var the_sign: Label = $HBoxContainer/Sign
@onready var number_2: Label = $HBoxContainer/Number2

@onready var win: AudioStreamPlayer = $Win

var correct_number : int # loaded later

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_math()
	checkmark.visible = false
	not_checkmark.visible = false

func _process(_delta: float) -> void:
	fail_timer_visual.value = 100 - fail_timer.time_left / fail_timer.wait_time * 100

func load_math() -> void:
	correct_number = randi_range(0, 9)
	
	# 0 for add, 1 for subtract
	var temp_sign = randi_range(0, 1)
	
	var temp_num1
	var temp_num2
	
	if temp_sign == 0:
		temp_num1 = randi_range(0, correct_number)
		temp_num2 = correct_number - temp_num1
		the_sign.text = "+"
	else:
		temp_num2 = randi_range(0, 9)
		temp_num1 = correct_number + temp_num2
		the_sign.text = "-"
	
	number_1.text = str(temp_num1)
	number_2.text = str(temp_num2)



func check_math(number_checked: int) -> void:
	
	# false = 0
	# i think this is funny and is now a feature rather than a bug
	
	fail_timer.stop()
	
	if checkmark_visible_timer.is_stopped():
		if number_checked == correct_number:
			checkmark.visible = true
			win.play_rpitch(0.9, 1.25)
		else:
			not_checkmark.visible = true
			
			# uhhhhhgghghgh i should really make this thing a virtual class already this is awful
			get_parent().get_parent().get_parent().get_parent().glitch_out()
			#Root.lose_hp()
		
		checkmark_visible_timer.start()

	

func _input(event: InputEvent) -> void:
	# im pretty sure there's a more optimal way for this but we're in a game jam here
	if event is InputEventKey and event.is_released():
		match(event.keycode):
			KEY_0:
				check_math(0)
			KEY_1:
				check_math(1)
			KEY_2:
				check_math(2)
			KEY_3:
				check_math(3)
			KEY_4:
				check_math(4)
			KEY_5:
				check_math(5)
			KEY_6:
				check_math(6)
			KEY_7:
				check_math(7)
			KEY_8:
				check_math(8)
			KEY_9:
				check_math(9)

func _on_checkmark_visible_timer_timeout() -> void:
	checkmark.visible = false
	not_checkmark.visible = false
	load_math()
	fail_timer.start()

func _on_fail_timer_timeout() -> void:
	check_math(false)
