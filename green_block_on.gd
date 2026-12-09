extends StaticBody2D

@export var start_on: bool = true

func _process(_delta: float) -> void:
	if start_on:
		set_collision_layer_value(6, !LevelManager.green_blocks_on)
	else:
		set_collision_layer_value(6, LevelManager.green_blocks_on)
	if get_collision_layer_value(6):
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		modulate = Color(0.401, 0.401, 0.401, 1.0)
