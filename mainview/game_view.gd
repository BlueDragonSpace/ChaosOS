extends Control

@onready var Root = get_tree().get_first_node_in_group("Root")

@onready var child_dropoff: SubViewport = $ClipCrop/GameView/SubViewport
@onready var tutorial_label: Label = $Tutorial2

@onready var glitch_overlay: ColorRect = $GlitchOverlay
@onready var glitchmanager: AnimationPlayer = $GlitchOverlay/glitchmanager


func glitch_out() -> void:
	Root.lose_hp()
	glitchmanager.play("glitchout")
