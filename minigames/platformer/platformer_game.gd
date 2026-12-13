extends Node2D

const CONTROLS = "WAD"

@onready var Root = get_tree().get_first_node_in_group("Root")

# kill the floor, make floor position = platform holder

@onready var the_floor: AnimatableBody2D = $Node2D/Floor
@onready var killzone: Area2D = $Node2D/Killzone
@onready var platform_holder: Node2D = $Node2D/PlatformHolder
@onready var cloud_walls: Sprite2D = $Node2D/CloudWalls
@onready var cloud_walls_2: Sprite2D = $Node2D/CloudWalls2

func _physics_process(_delta: float) -> void:
	if the_floor:
		the_floor.position.y = platform_holder.position.y
	
	
	# if floor exists, make the floor fall out
	
	#and the walls
	# I sure hope nobody plays long enough to discover they aren't infinite
	cloud_walls.position.y = platform_holder.position.y
	cloud_walls_2.position.y = platform_holder.position.y


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	the_floor.queue_free()
	killzone.monitoring = true


func _on_killzone_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		
		# im a little peeved with how high it puts the player after this
		# but the first screen is so high up...
		
		# puts player above screen on top of the top-most platform
		body.position = Vector2(platform_holder.get_child(platform_holder.get_child_count() - 1).position.x, -600)
		
		get_parent().get_parent().get_parent().get_parent().glitch_out()
		
