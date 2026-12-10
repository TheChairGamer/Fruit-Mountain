extends Control

var current_selected_level: int = 0
var level_names = ["Green Grass Pasture", "WIP", "WIP"]

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Up") and !$LabelMove.is_playing() and current_selected_level < level_names.size() - 1:
		$LabelMove.play("label_move")
		await get_tree().create_timer(0.5).timeout
		current_selected_level += 1
	if Input.is_action_just_pressed("Down") and !$LabelMove.is_playing() and current_selected_level > 0:
		$LabelMove.play("label_move")
		await get_tree().create_timer(0.5).timeout
		current_selected_level -= 1
	current_selected_level = clampi(current_selected_level, 0, level_names.size() - 1)
	$LevelName.text = level_names[current_selected_level]

func _on_enter_button_pressed() -> void:
	if current_selected_level == 0:
		get_tree().change_scene_to_file("uid://c180rnrnq26n2")
	if current_selected_level == 1:
		get_tree().change_scene_to_file("uid://4jvubwhws1ux")
	if current_selected_level == 2:
		get_tree().change_scene_to_file("uid://drrncxhofxhc6")
