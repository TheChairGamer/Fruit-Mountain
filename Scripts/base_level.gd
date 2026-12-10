extends Node2D

#Left, Right, Up, Down
var float_limits: Array = []

func _ready() -> void:
	$Player.visible = false
	while LevelManager.room_bounds == []:
		await get_tree().create_timer(0.01).timeout
	$Player/Camera2D.limit_left = LevelManager.room_bounds[0]
	$Player/Camera2D.limit_right = LevelManager.room_bounds[1]
	$Player/Camera2D.limit_top = LevelManager.room_bounds[2]
	$Player/Camera2D.limit_bottom = LevelManager.room_bounds[3]
	for i in 4:
		float_limits.append(LevelManager.room_bounds[i])
	await get_tree().create_timer(0.5).timeout
	$Intro.play("intro")

func _process(_delta: float) -> void:
	if LevelManager.level_transition:
		for i in 4:
			float_limits[i] = lerpf(float_limits[i], LevelManager.room_bounds[i], 0.2)
		$Player/Camera2D.limit_left = roundi(float_limits[0])
		$Player/Camera2D.limit_right = roundi(float_limits[1])
		$Player/Camera2D.limit_top = roundi(float_limits[2])
		$Player/Camera2D.limit_bottom = roundi(float_limits[3])
		if check_camera_limit($Player/Camera2D.limit_left, 0) \
		and check_camera_limit($Player/Camera2D.limit_right, 1) \
		and check_camera_limit($Player/Camera2D.limit_top, 2) \
		and check_camera_limit($Player/Camera2D.limit_bottom, 3):
			LevelManager.level_transition = false
			$Player/Camera2D.limit_left = LevelManager.room_bounds[0]
			$Player/Camera2D.limit_right = LevelManager.room_bounds[1]
			$Player/Camera2D.limit_top = LevelManager.room_bounds[2]
			$Player/Camera2D.limit_bottom = LevelManager.room_bounds[3]
		return
	if LevelManager.room_bounds != []:
		if $Player/Camera2D.limit_left != LevelManager.room_bounds[0] \
		or $Player/Camera2D.limit_right != LevelManager.room_bounds[1] \
		or $Player/Camera2D.limit_top != LevelManager.room_bounds[2] \
		or $Player/Camera2D.limit_bottom != LevelManager.room_bounds[3]:
			LevelManager.level_transition = true
			if !float_limits.is_empty():
				if LevelManager.player_dead:
					LevelManager.player_dead = false
					return
				if LevelManager.room_entered_dir == "Left":
					float_limits[1] = round($Player.position.x) + 200
				if LevelManager.room_entered_dir == "Right":
					float_limits[0] = round($Player.position.x) - 200
				#float_limits[2] = round($Player.position.y) - 115
				#float_limits[3] = round($Player.position.y) + 115

func check_camera_limit(limit, room_bound_id):
	return limit == LevelManager.room_bounds[room_bound_id]
