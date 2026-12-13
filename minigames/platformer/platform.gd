extends StaticBody2D

@onready var arts: Node2D = $Arts

func _ready() -> void:
	
	arts.get_child(randi_range(0, arts.get_child_count() - 1)).visible = true


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	
	# tell mom to replace you
	#get_parent().add_another_platform()
	
	if position.y < 0:
		pass
	else:
		queue_free()
	
