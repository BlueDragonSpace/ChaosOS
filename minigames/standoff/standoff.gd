## literally copypasted pizza_oven for this haha
extends Control

const CONTROLS = "S to Shoot"

@onready var Root = get_tree().get_first_node_in_group("Root")

@onready var guns: Control = $Guns

@onready var steam: TextureRect = $Steam
@onready var smoke: TextureRect = $Smoke
@onready var yaypizza: TextureRect = $YAYPIZZA
@onready var burntpizza: Label = $Burntpizza

@onready var its_pizza_time: Timer = $ItsPizzaTime
@onready var sustain_pizza_visible: Timer = $SustainPizzaVisible

@onready var ahh_1: AudioStreamPlayer = $Sounds/Ahh1
@onready var ahh_2: AudioStreamPlayer = $Sounds/Ahh2
@onready var ahh_3: AudioStreamPlayer = $Sounds/Ahh3
@onready var gun_1: AudioStreamPlayer = $Sounds/Gun1
@onready var gun_2: AudioStreamPlayer = $Sounds/Gun2
@onready var DRAW: AudioStreamPlayer = $Sounds/DRAW

func _process(_delta: float) -> void:
	
	#gun_pew_pew_visible()
	
	$TimerDebug.text = str(its_pizza_time.time_left)
	
	if its_pizza_time.time_left < 2 and not yaypizza.visible and not burntpizza.visible and not steam.visible:
		# TAKE IT OUT NOW
		steam.visible = true
		smoke.visible = true
		DRAW.play()

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_released():
			match(event.keycode):
				KEY_S:
					
					#pew pew pew
					call_deferred("gun_pew_pew_visible")
					
					if its_pizza_time.time_left < 2 and not burntpizza.visible and not yaypizza.visible:
						
						smoke.visible = false
						steam.visible = false
						
						match(randi_range(0, 4)):
							0, 1:
								ahh_1.play_rpitch(1.2, 1.5)
							2:
								ahh_2.play_rpitch(0.75, 0.85)
							3, 4:
								ahh_3.play_rpitch(0.95, 1.05)
						
						yaypizza.visible = true
						its_pizza_time.stop()
						sustain_pizza_visible.start()

func reset_pizza_stuff() -> void:
	steam.visible = false
	smoke.visible = false
	yaypizza.visible = false
	burntpizza.visible = false
	
	# first timer is very short as a tutorial
	its_pizza_time.stop()
	its_pizza_time.wait_time = randi_range(22, 33)
	its_pizza_time.start()

func _on_its_pizza_time_timeout() -> void:
	
	burntpizza.visible = true
	smoke.visible = false
	steam.visible = false
	get_parent().get_parent().get_parent().get_parent().glitch_out()
	
	sustain_pizza_visible.start()


func _on_sustain_pizza_visible_timeout() -> void:
	reset_pizza_stuff()


func gun_pew_pew_visible() -> void:
	
	var random_number = 0
	
	if $Guns/Awfulgun2.visible:
		random_number = randi_range(2, 3)
	elif $Guns/Awfulgun3.visible:
		var arraything = [1, 3]
		random_number = arraything[randi_range(0, 1)]
	elif $Guns/Awfulgun4.visible:
		var arraything = [1, 2]
		random_number = arraything[randi_range(0, 1)]
	else:
		random_number = randi_range(1, 3)
	
	$Guns/Awfulgun1.visible = false
	$Guns/Awfulgun2.visible = false
	$Guns/Awfulgun3.visible = false
	$Guns/Awfulgun4.visible = false
	
	guns.get_child(random_number).visible = true
	
	$Offgun.start()
	
	if randi_range(0, 1) == 0:
		gun_1.play()
	else:
		gun_2.play()
	


func _on_offgun_timeout() -> void:
	$Guns/Awfulgun1.visible = true
	
	$Guns/Awfulgun2.visible = false
	$Guns/Awfulgun3.visible = false
	$Guns/Awfulgun4.visible = false
