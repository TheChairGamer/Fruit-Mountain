extends StaticBody2D

var touching_area: bool = false

func _process(_delta: float) -> void:
	if touching_area:
		if LevelManager.can_break_blocks:
			queue_free()

func _on_block_area_body_entered(_body: Node2D) -> void:
	touching_area = true

func _on_block_area_body_exited(_body: Node2D) -> void:
	touching_area = false
