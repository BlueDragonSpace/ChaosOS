extends Control

const CONTROLS = "P for Pizza!"

@onready var Root = get_tree().get_first_node_in_group("Root")

@onready var steam: TextureRect = $Steam
@onready var smoke: TextureRect = $Smoke
@onready var yaypizza: TextureRect = $YAYPIZZA
@onready var burntpizza: TextureRect = $Burntpizza

@onready var its_pizza_time: Timer = $ItsPizzaTime
@onready var sustain_pizza_visible: Timer = $SustainPizzaVisible

@onready var offline_pizza_particles: CPUParticles2D = $Center/OfflinePizzaParticles
@onready var not_ready: Label = $NotReady
@onready var animation_player: AnimationPlayer = $NotReady/AnimationPlayer

@onready var pizza_ready_ding: AudioStreamPlayer = $PizzaReadyDing
@onready var pizza_ready_ding_faster: AudioStreamPlayer = $PizzaReadyDingFaster
@onready var pizza_yayyy: AudioStreamPlayer = $PizzaYayyy
@onready var pizza_not_ready: AudioStreamPlayer = $PizzaNotReady


func _process(_delta: float) -> void:
	
	$TimerDebug.text = str(its_pizza_time.time_left)
	
	if its_pizza_time.time_left < 2:
		# TAKE IT OUT NOW
		steam.visible = false
		smoke.visible = true
		pizza_ready_ding.play()
	elif its_pizza_time.time_left < 6:
		# pizza is ready! you can take out now
		steam.visible = true
		# technically an audio bug but it actually works well lol
		pizza_ready_ding_faster.play()

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_released():
			match(event.keycode):
				KEY_P:
					if its_pizza_time.time_left < 6 and not yaypizza.visible and not burntpizza.visible:
						yaypizza.visible = true
						its_pizza_time.stop()
						sustain_pizza_visible.start()
						pizza_yayyy.play() # no need for randompitching
					else:
						offline_pizza_particles.emitting = true
						animation_player.play("flash_pizza")
						pizza_not_ready.play_rpitch()

func reset_pizza_stuff() -> void:
	steam.visible = false
	smoke.visible = false
	yaypizza.visible = false
	burntpizza.visible = false
	
	# first timer is very short as a tutorial
	its_pizza_time.stop()
	its_pizza_time.wait_time = randi_range(17, 28)
	its_pizza_time.start()
	
	pizza_yayyy.stop()

func _on_its_pizza_time_timeout() -> void:
	
	burntpizza.visible = true
	get_parent().get_parent().get_parent().get_parent().glitch_out()
	
	sustain_pizza_visible.start()


func _on_sustain_pizza_visible_timeout() -> void:
	reset_pizza_stuff()
