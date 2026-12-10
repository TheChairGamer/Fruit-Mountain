extends Node

var current_level_scene: Node2D
var current_room: RoomArea

var red_blocks_on: bool = true
var green_blocks_on: bool = true

var level_transition: bool = false

var level_cutscene: float = 3
var intro_cutscene_done: bool = false
var debug: bool = true

var checkpoint_pos: Vector2

var player_dead: bool = false

var room_entered_dir: String = "Left"

var can_break_blocks: bool = false

#Left, Right, Up, Down
var room_bounds: Array = []

func _process(_delta: float) -> void:
	if get_tree().current_scene is Node2D:
		current_level_scene = get_tree().current_scene
