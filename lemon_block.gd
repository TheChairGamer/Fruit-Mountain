extends StaticBody2D

@export var needed_lemons: int = 2
var lemon_count: int = 0

func _process(_delta: float) -> void:
	lemon_count = 0
	for i in CollectableManager.collectables:
		if i is BlueBerry:
			lemon_count += 1
	set_collision_layer_value(9, lemon_count < needed_lemons)
	$Label.text = str(needed_lemons)

func _on_block_area_body_entered(body: Node2D) -> void:
	if body is Player and lemon_count >= needed_lemons:
		for i in range(CollectableManager.collectables.size() - 1, -1, -1):
			if CollectableManager.collectables[i] is Lemon:
				CollectableManager.collectables[i].queue_free()
				CollectableManager.collectables.remove_at(i)
			
		queue_free()
