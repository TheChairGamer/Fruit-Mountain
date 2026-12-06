@tool
extends Area2D

@export var width: int = 48
@export var height: int = 27

func _process(_delta: float) -> void:
	$RoomCollision.shape.size = Vector2(width * 8, height * 8)
	$RoomCollision.position = $RoomCollision.shape.size / 2

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		LevelManager.room_bounds = [position.x, position.x + (width * 8), position.y, position.y + (height * 8)]
