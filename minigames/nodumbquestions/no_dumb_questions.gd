extends Control

const CONTROLS = "UJM"

# question, correct, wrong1, wrong2
const full_list = [['Sky Color?', 'Blue', 'Red', 'Green'], \
['Most Retro Award?','RetroCrow','idk bro','ur mom'], \
['What does a cow say?','Moo','Meow','Bark'], \
['Which is a planet?', 'Jupiter', 'Frosty', 'Zeta'], \
['Do you want to win?', 'Yes', 'No', 'ehhh not really'], \
['Speak in Alien.', 'Glorp Zorp Zeep', 'man wut', "i can't rn"], \
['Simon says say Up', 'Up', 'Down', 'LeftRightLeft'], \
['Are you a robot?', 'Nah bro', 'Beep Boop', '01001000'], \
['Count Dracula.', 'One', 'four', 'like two million'], \
#['What time is it?', 'Time to get a watch', 'idk', 'afternoon maybe?'], \
['Can you read?', 'Yea', 'words are too small', 'books are for chumps'], \
['Where are we?', 'The Internet', 'underwater', 'wuh'], \
#['Video game?', 'Yes.', 'thats lame', 'no way'], \
#['Polly want a cracker', 'We got oreos', ''], \
['Who are you?', 'The Player', 'im you', 'sandwich'], \
['Count to 3.', '1 2 3', '5', 'Mayonnaise'], \
['[QUESTION]', '[RIGHT ANSWER]', '[WRONG ANSWER]', '[WRONG ANSWER 2]'], \
['Which is liquid?', 'Water', 'cat', 'tungsten cube'], \
]
# the impossible quiz but it's stupid easy

# current reference of the list to avoid doing repeats if possible
var current_list = full_list.duplicate_deep()

# you don't wanna be the guy
# (casual reference to I wanna be the guy)
# (casualties:unknown)
# (causally)
@onready var the_guy: TextureRect = $HBoxContainer/VBoxContainer/HBoxContainer/TheGuy
const MATPATCONTRASTNOBG = preload("uid://d0ayciaacqgg6")
const NERDCONTASTNOBG = preload("uid://dks41xx0blbu")


# animate these with code
@onready var question_rect: TextureRect = $HBoxContainer/VBoxContainer/QuestionRect
@onready var bubble_1: TextureRect = $HBoxContainer/VBoxContainer/HBoxContainer/VBoxContainer/Bubble1
@onready var bubble_2: TextureRect = $HBoxContainer/VBoxContainer/HBoxContainer/VBoxContainer2/Bubble2
@onready var bubble_3: TextureRect = $HBoxContainer/VBoxContainer/HBoxContainer/VBoxContainer3/Bubble3

var anim = [question_rect, bubble_1, bubble_2, bubble_3]
@export var anim2: Array[NodePath]

@onready var angry_sparkles: TextureRect = $HBoxContainer/VBoxContainer/HBoxContainer/TheGuy/AngrySparkles

@onready var question: Label = $HBoxContainer/VBoxContainer/QuestionRect/Question
@onready var answer_1: Label = $HBoxContainer/VBoxContainer/TextureRect/Answer1
@onready var answer_2: Label = $HBoxContainer/VBoxContainer/TextureRect2/Answer2
@onready var answer_3: Label = $HBoxContainer/VBoxContainer/TextureRect3/Answer3

@export var answers2 : Array[NodePath]
#var answers = [answer_1, answer_2, answer_3]
var current_answers = answers2.duplicate(true) # basically the same as above (list of questions current thign)

@onready var answer_in_time: Timer = $AnswerInTime
@onready var thinking_of_question: Timer = $ThinkingOfQuestion

@onready var erm_actshually: AudioStreamPlayer = $Sound/ErmActshually
@onready var eyehave_a_questin: AudioStreamPlayer = $Sound/EyehaveAQuestin
@onready var hmmm: AudioStreamPlayer = $Sound/Hmmm
@onready var lool: AudioStreamPlayer = $Sound/Lool
@onready var whats_this: AudioStreamPlayer = $Sound/WhatsThis
@onready var yay: AudioStreamPlayer = $Sound/Yay

var which_one_correct = 1 # set later always randomized

var asking_question = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	call_deferred("ask_question")
	pass

func _process(_delta: float) -> void:
	if answer_in_time.time_left < 2.5 and asking_question:
		angry_sparkles.visible = true
	else:
		angry_sparkles.visible = false

func ask_question() -> void:
	# show visuals
	for node in anim2:
		var stretch_tween = get_tree().create_tween()
		stretch_tween.tween_property(get_node(node), "size_flags_stretch_ratio", 1.0, 1)
	
	the_guy.texture = NERDCONTASTNOBG
	
	# input question
	
	if current_list.size() == 0:
		current_list = full_list.duplicate(true)
	
	var text_array = current_list.pop_at(randi_range(0, current_list.size() - 1))
	
	question.text = text_array[0]
	
	current_answers = answers2.duplicate_deep()
	which_one_correct = randi_range(0, 2)
	
	
	get_node(current_answers[which_one_correct]).text = text_array[1]
	current_answers.pop_at(which_one_correct)
	
	var first_wrong = randi_range(0, 1)
	get_node(current_answers[first_wrong]).text = text_array[2]
	current_answers.pop_at(first_wrong)
	
	get_node(current_answers[0]).text = text_array[3]
	# no longer worried about current answers lol this line is longer than the actual code muahhahahaha
	# im crazy 
	
	asking_question = true
	
	answer_in_time.start()
	
	match(randi_range(0, 2)):
		0:
			eyehave_a_questin.play()
		1:
			whats_this.play()
		2:
			erm_actshually.play()

# angry sparkles when taking too long

func answer_question(which_one: int) -> void:
	
	if which_one == which_one_correct:
		pass #good sparkles,
	else:
		get_parent().get_parent().get_parent().get_parent().glitch_out()
	
	#hide visuals
	for node in anim2:
		var stretch_tween = get_tree().create_tween()
		stretch_tween.tween_property(get_node(node), "size_flags_stretch_ratio", 0.0, 1)
	
	the_guy.texture = MATPATCONTRASTNOBG
	
	asking_question = false
	
	answer_in_time.stop()
	thinking_of_question.start()
	
	match(randi_range(0, 2)):
		0:
			hmmm.play()
		1:
			yay.play()
		2:
			lool.play()

func _input(event: InputEvent) -> void:
	# im pretty sure there's a more optimal way for this but we're in a game jam here
	if event is InputEventKey and event.is_released() and asking_question:
		match(event.keycode):
			KEY_U:
				answer_question(0)
			KEY_J:
				answer_question(1)
			KEY_M:
				answer_question(2)


func _on_answer_in_time_timeout() -> void:
	answer_question(125312351235) #yeah no that's wrong
	


func _on_thinking_of_question_timeout() -> void:
	ask_question()
	answer_in_time.start()
