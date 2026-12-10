extends Area2D
class_name BaseFruit

@export var needs_water: bool = false

var time = randf_range(0, 3)
var start_pos: Vector2
var real_start_pos: Vector2

var target_position: Vector2 = Vector2.ZERO

func _ready() -> void:

	start_pos = position
	real_start_pos = position
	connect("body_entered", on_body_entered)

func _process(delta: float) -> void:
	if needs_water:
		modulate = Color(0.416, 0.416, 0.416, 1.0)
	else:
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	time += delta
	position.x = start_pos.x + sin(time * 1.2) * 2
	position.y = start_pos.y + sin(time * 3) * 2
	for i in 10:
		if CollectableManager.detect_collectable_place(i, self):
			target_position = CollectableManager.player_last_position[100 - (10 * (i + 1))]
	if CollectableManager.collectables.has(self):
		start_pos.x = lerp(start_pos.x, target_position.x, 0.4)
		start_pos.y = lerp(start_pos.y, target_position.y, 0.4)
	else:
		start_pos.x = lerp(start_pos.x, real_start_pos.x, 0.2)
		start_pos.y = lerp(start_pos.y, real_start_pos.y, 0.2)
		if is_equal_approx(start_pos.x, real_start_pos.x) and is_equal_approx(start_pos.y, real_start_pos.y):
			set_collision_mask_value(1, true)

func on_body_entered(body: Node2D) -> void:
	if body is Player:
		if !CollectableManager.collectables.is_empty() and needs_water and CollectableManager.collectables[0] is WateringCan:
			CollectableManager.collectables[0].queue_free()
			CollectableManager.collectables.remove_at(0)
			needs_water = false
			return
		if needs_water:
			return
		if self is Orange:
			CollectableManager.collectables.append(self)
		else:
			CollectableManager.collectables.insert(0, self)
		set_collision_mask_value(1, false)
