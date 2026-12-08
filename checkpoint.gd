extends Area2D

@export_enum("Left", "Right", "Up", "Down") var dir = "Left"
@export var current_room: RoomArea

func _process(_delta: float) -> void:
	if !current_room:
		return
	if current_room == LevelManager.current_room and dir == LevelManager.room_entered_dir:
		LevelManager.checkpoint_pos = position
