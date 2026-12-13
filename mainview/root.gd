extends Control

const PLATFORMER_GAME = preload("uid://cyff5tvtsb55o")

const NUMBER_ADDING = preload("uid://bnu5ejoyybh5g")
const PIZZA_OVEN = preload("uid://dolbx65fpqd2u")
const STANDOFF = preload("uid://dfhslv33fwii8")
const ANTI_GRAV_BIRD = preload("uid://dc0hlwahxx7my")
const NO_PRESS = preload("uid://gtj22i427rtr")
const NO_DUMB_QUESTIONS = preload("uid://bgcx2m85paw2m")
const JUMP_ROPE = preload("uid://cjsmjmkp8fti4")
const COLORS = preload("uid://beslex8ecn1e2")
const KEYBOARD = preload("uid://brnv51215r2mi")

const CLICK_OR_DIE = preload("uid://b5y1cvlhw68us")

# Platformer is always first, clicker is always last

const DUMMY_GAME = preload("uid://ciaef74wdghgv")

# dynamic list that takes out the games that are already there
var game_list = [] #doesn't actually matter what gets put in here, gets redefined in start_game()

const GAME_VIEW = preload("uid://drm4frgsgu0s0")

@onready var bg: TextureRect = $WorldMachineBg
@export var bg_speed : Vector3 = Vector3(0, 0.5, 3)

@onready var level_timer: Timer = $LevelTimer

@onready var clock_visual: TextureProgressBar = $MainGrid/HBoxContainer/SubViewportContainer/SubViewport/MainClock/VBoxContainer/ClockVisual
@onready var level_visual: Label = $MainGrid/HBoxContainer/SubViewportContainer/SubViewport/MainClock/VBoxContainer/ClockVisual/LevelVisual
#@onready var true_grid: GridContainer = $TrueGrid
@onready var main_grid: VBoxContainer = $MainGrid

@onready var screencrack: Control = $Screencrack

@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var level_time : float = 30 # or 15? how long each level is, ignores time_scale

#antivirus
@onready var timer_visual: TextureProgressBar = $MainGrid/HBoxContainer/SubViewportContainer/SubViewport/MainClock/MainClockV2/NinePatchRect/VBoxContainer/HBoxContainer/VBoxContainer/TextureRect3/HBoxContainer/TimerVisual
@onready var number: Label = $MainGrid/HBoxContainer/SubViewportContainer/SubViewport/MainClock/MainClockV2/NinePatchRect/VBoxContainer/HBoxContainer/VBoxContainer/TextureRect3/HBoxContainer/TimerVisual/Number
@onready var random_number: Label = $MainGrid/HBoxContainer/SubViewportContainer/SubViewport/MainClock/MainClockV2/NinePatchRect/VBoxContainer/HBoxContainer/VBoxContainer/TextureRect5/HBoxContainer/RandomNumber
@onready var decimals_time: Label = $MainGrid/HBoxContainer/SubViewportContainer/SubViewport/MainClock/MainClockV2/NinePatchRect/VBoxContainer/HBoxContainer/VBoxContainer/TextureRect5/HBoxContainer/HBoxContainer/DecimalsTime
@onready var inputs: Label = $MainGrid/HBoxContainer/SubViewportContainer/SubViewport/MainClock/MainClockV2/NinePatchRect/VBoxContainer/HBoxContainer/VBoxContainer/TextureRect5/HBoxContainer/Inputs

#blowing up a clock
@onready var fracture_clock: ColorRect = $MainGrid/HBoxContainer/SubViewportContainer/SubViewport/MainClock/FractureClock
@onready var glass_clock: ColorRect = $MainGrid/HBoxContainer/SubViewportContainer/SubViewport/MainClock/FractureClock/GlassClock

@onready var music: Node = $Music

@onready var new_game: AudioStreamPlayer = $Sfx/NewGame
@onready var glass_1: AudioStreamPlayer = $Sfx/Glass1

var level_num : int = 0 # 0 is unstarted or loss, 12 is win
var life_count : int = 5

var you_won : bool = false
var you_lost : bool = false

const ELEVEN_ROOT_TWO = 1.065041089 # this number to the eleventh power makes 2
var world_machine_bg_colors = PackedColorArray([Color(0.149, 0.0, 0.137, 1.0), Color(0.247, 0.071, 0.302, 1.0), Color(0.231, 0.016, 0.302, 1.0)])
var fail_bg_colors = PackedColorArray([Color(0.0, 0.0, 0.0, 1.0), Color(0.129, 0.129, 0.129, 1.0), Color(0.2, 0.2, 0.2, 1.0)])
var win_bg_colors = PackedColorArray([Color(0.702, 0.455, 0.278, 1.0), Color(0.749, 0.659, 0.376, 1.0), Color(0.749, 0.62, 0.224, 1.0)])

func lose_hp() -> void:
	life_count -= 1
	
	# sound of losing hp
	glass_1.play_rpitch()
	
	if life_count >= 0 and life_count < 5:
		screencrack.get_child(4 - life_count).visible = true
	
	if life_count == 0 and you_won == false:
		you_lost = true
		# break into a million little pieces
		animation_player.play("shatterscreen")
		
		var timescale_tween = get_tree().create_tween()
		timescale_tween.tween_property(Engine, "time_scale", 1, 3)
		
		var bg_color_tween = get_tree().create_tween()
		bg_color_tween.tween_property(bg.texture.color_ramp, "colors", fail_bg_colors, 2.5)
		
		# music distortion
		var pitchshift = AudioServer.get_bus_effect(1,0)
		var distortshift = AudioServer.get_bus_effect(1,1)
		
		var pitch_tween = get_tree().create_tween()
		pitch_tween.tween_property(pitchshift, "pitch_scale", 0.33, 5)
		var distort_tween = get_tree().create_tween()
		distort_tween.tween_property(distortshift, "pre_gain", 10, 5)
		

func _ready() -> void:
	# remove this and replace with a start screen to start game
	start_game()

var bad_time = 0
func _process(delta: float) -> void:
	if self.is_node_ready():
		clock_visual.value = (level_timer.time_left / level_timer.wait_time) * 100
		timer_visual.value = 100 - clock_visual.value
		
		# the world machine
		bg.texture.noise.offset += bg_speed * delta
	
	bad_time += 1
	decimals_time.text = str(bad_time)

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("restart"):
		Engine.time_scale = 1
		get_tree().reload_current_scene()
	if Input.is_action_just_pressed("level_up"):
		level_up()
	if Input.is_action_just_pressed("never_die"):
		life_count = 99999
		print('great job cheater')

func start_game() -> void:
	level_timer.wait_time = level_time
	level_timer.start()
	Engine.time_scale = 1
	level_num = 0 # level up puts it at 1 by the end of this
	
	$MainGrid/HBoxContainer.size_flags_stretch_ratio = 1
	$MainGrid/HBoxContainer2.size_flags_stretch_ratio = 0
	$MainGrid/HBoxContainer.size_flags_stretch_ratio = 0
	
	var bg_color_tween = get_tree().create_tween()
	bg_color_tween.tween_property(bg.texture.color_ramp, "colors", world_machine_bg_colors, 2.5)
	
	game_list = [NUMBER_ADDING, PIZZA_OVEN, STANDOFF, ANTI_GRAV_BIRD, NO_PRESS, NO_DUMB_QUESTIONS, JUMP_ROPE, COLORS, KEYBOARD]
	
	level_visual.text = str(clamp(level_num,0, 11))
	number.text = level_visual.text
	
	level_up()
	
	# music
	AudioServer.playback_speed_scale = 1.0
	
	for child in music.get_children():
		child.volume_db = -60
	
	# anti-music distortion
		var pitchshift = AudioServer.get_bus_effect(1,0)
		var distortshift = AudioServer.get_bus_effect(1,1)
		
		var pitch_tween = get_tree().create_tween()
		pitch_tween.tween_property(pitchshift, "pitch_scale", 1, 5)
		var distort_tween = get_tree().create_tween()
		distort_tween.tween_property(distortshift, "pre_gain", 0, 5)


func level_up() -> void:
	Engine.time_scale *= ELEVEN_ROOT_TWO
	level_timer.wait_time *= ELEVEN_ROOT_TWO
	level_timer.start()
	
	level_num += 1
	level_visual.text = str(level_num)
	number.text = level_visual.text
	
	#if level_num < 3 and level_num >= 1:
		#true_grid.columns = level_num + 1 # plus one for the timer
	#else:
		#true_grid.columns = 4
	
	# on levels 4 and 8 there needs to be animated in a new layer of games first
	$MainGrid/HBoxContainer.size_flags_stretch_ratio = 1
	if level_num == 4:
		var stretch_tween = get_tree().create_tween()
		stretch_tween.tween_property($MainGrid/HBoxContainer2, "size_flags_stretch_ratio", 1, 1)
	elif level_num == 8:
		var stretch_tween = get_tree().create_tween()
		stretch_tween.tween_property($MainGrid/HBoxContainer3, "size_flags_stretch_ratio", 1, 1)
	
	if level_num == 12 and not you_lost:
		you_won = true # i do not want to have to deal with losing after winning
		
		var bg_color_tween = get_tree().create_tween()
		bg_color_tween.tween_property(bg.texture.color_ramp, "colors", win_bg_colors, 5)
		
		var glitch_tween = get_tree().create_tween()
		glitch_tween.tween_property(fracture_clock.material, "shader_parameter/shake_rate", 1.0, 1)
		
		var glass_glow_tween = get_tree().create_tween()
		glass_glow_tween.tween_property(glass_clock.material, "shader_parameter/edge_brightness", 0.35, 1)
		
		var glass_break_tween = get_tree().create_tween()
		glass_break_tween.tween_property(glass_clock.material, "shader_parameter/fall_progress", 1.0, 3)
		
		var amplifiy_tween = get_tree().create_tween()
		amplifiy_tween.tween_property(AudioServer.get_bus_effect(1,3), "volume_db", -30, 4)
		amplifiy_tween.tween_callback(AudioServer.set_bus_effect_enabled.bind(1, 2, true))
		amplifiy_tween.tween_property(AudioServer.get_bus_effect(1, 3), "volume_db", 0, 6)
		# deamplify, EQ filter, reamplify
		
		#AudioServer.set_bus_effect_enabled(1, 2, true) #enables EQ filtering
		
		# mutes regualar audio since all the games are still technically running lol
		var deamplify_tween = get_tree().create_tween()
		deamplify_tween.tween_property(AudioServer.get_bus_effect(2,0), "volume_db", -60, 4)
		
		
		animation_player.play("clockbreak")
	
	# pop game in
	if level_num >= 12:
		print('no more games needed to add')
	else:
		var game_view_instance = GAME_VIEW.instantiate()
		
		var game_instance
		
		if level_num == 1:
			game_instance = PLATFORMER_GAME.instantiate()
		elif level_num == 11:
			game_instance = CLICK_OR_DIE.instantiate()
		elif game_list.size() == 0:
			print('out of valid games')
			game_instance = DUMMY_GAME.instantiate()
		else:
			game_instance = game_list.pop_at(randi_range(0, game_list.size() - 1)).instantiate()
		
		game_view_instance.visible = true
		
		match(level_num):
			1, 2, 3:
				main_grid.get_child(0).add_child(game_view_instance)
			4, 5, 6, 7:
				main_grid.get_child(1).add_child(game_view_instance)
			8, 9, 10, 11:
				main_grid.get_child(2).add_child(game_view_instance)
		
		#inserts the child inside the viewport
		game_view_instance.child_dropoff.add_child(game_instance)
		game_view_instance.tutorial_label.text = game_instance.CONTROLS
		
		# animation
		var scale_tween = get_tree().create_tween()
		scale_tween.tween_property(game_view_instance, "offset_transform_scale", Vector2(1.0, 1.0), 3)
		var rot_tween = get_tree().create_tween()
		rot_tween.tween_property(game_view_instance, "offset_transform_rotation", 2 * PI, 2)
		# tween for layout sizing
		var stretch_tween = get_tree().create_tween()
		stretch_tween.tween_property(game_view_instance, "size_flags_stretch_ratio", 1, 2)
		#true_grid.add_child(game_view_instance)
		
	
	# music
	var music_tween = get_tree().create_tween()
	if level_num == 1 or level_num == 3:
		music_tween.tween_property(music.get_child(level_num - 1), "volume_db", 24, 2)
	else:
		music_tween.tween_property(music.get_child(level_num - 1), "volume_db", 14, 2)
	
	new_game.play_rpitch(Engine.time_scale, Engine.time_scale)


var input_count = 0
func _input(_event: InputEvent) -> void:
	input_count += 1
	inputs.text = str(input_count)


func _on_level_timer_timeout() -> void:
	if life_count > 0:
		level_up()


func _on_try_again_button_pressed() -> void:
	Engine.time_scale = 1
	
	animation_player.play("game_reset")
	
	var end_tween = get_tree().create_tween()
	# shut off music... then reset game
	end_tween.tween_property(AudioServer, "playback_speed_scale", 0, 2)
	
	end_tween.tween_callback(get_tree().reload_current_scene)


func _on_change_random_number_timeout() -> void:
	random_number.text = str(randi_range(-13501, 139850127357123))
