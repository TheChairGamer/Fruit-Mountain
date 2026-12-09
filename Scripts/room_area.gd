@tool
extends Area2D
class_name RoomArea

@export var width: int = 48
@export var height: int = 27

func _process(_delta: float) -> void:
	%RoomCollision.shape.size = Vector2(width * 8, height * 8)
	%RoomCollision.position = Vector2(width * 8, height * 8) / 2

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		LevelManager.current_room = self
		if body.position.y - (body.velocity.y / 10) < position.y:
			LevelManager.room_entered_dir = "Down"
		elif body.position.y + 8 > position.y + (height * 8):
			LevelManager.room_entered_dir = "Up"
		elif body.position.x + 2 > position.x + (width * 8):
			LevelManager.room_entered_dir = "Left"
		elif body.position.x - 2 < position.x:
			LevelManager.room_entered_dir = "Right"
		LevelManager.room_bounds = [position.x, position.x + (width * 8), position.y, position.y + (height * 8)]
