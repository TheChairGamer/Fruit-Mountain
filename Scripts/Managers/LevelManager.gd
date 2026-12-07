extends Node

var current_level_scene: Node2D

var level_transition: bool = false

var checkpoint_pos: Vector2

#Left, Right, Up, Down
var room_bounds: Array = []

func _process(_delta: float) -> void:
	if get_tree().current_scene is Node2D:
		current_level_scene = get_tree().current_scene
