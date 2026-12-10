extends StaticBody2D

@export var needed_blueberries: int = 2
var blueberry_count: int = 0

func _process(_delta: float) -> void:
	blueberry_count = 0
	for i in CollectableManager.collectables:
		if i is BlueBerry:
			blueberry_count += 1
	set_collision_layer_value(8, blueberry_count < needed_blueberries)
	$Label.text = str(needed_blueberries)

func _on_block_area_body_entered(body: Node2D) -> void:
	if body is Player and blueberry_count >= needed_blueberries:
		for i in CollectableManager.collectables.size():
			print(i)
			if CollectableManager.collectables[i - 1] is BlueBerry:
				CollectableManager.collectables[i - 1].queue_free()
				CollectableManager.collectables.remove_at(i - 1)
				i -= 1
			
		queue_free()
