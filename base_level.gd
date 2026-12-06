extends Node2D

#Left, Right, Up, Down
var float_limits: Array = []

func _ready() -> void:
	while LevelManager.room_bounds == []:
		await get_tree().create_timer(0.01).timeout
	$Player/Camera2D.limit_left = LevelManager.room_bounds[0]
	$Player/Camera2D.limit_right = LevelManager.room_bounds[1]
	$Player/Camera2D.limit_top = LevelManager.room_bounds[2]
	$Player/Camera2D.limit_bottom = LevelManager.room_bounds[3]
	for i in 4:
		float_limits.append(LevelManager.room_bounds[i])

func _process(_delta: float) -> void:
	if LevelManager.level_transition:
		float_limits[0] = lerpf(float_limits[0], LevelManager.room_bounds[0], 0.2)
		float_limits[1] = lerpf(float_limits[1], LevelManager.room_bounds[1], 0.2)
		float_limits[2] = lerpf(float_limits[2], LevelManager.room_bounds[2], 0.2)
		float_limits[3] = lerpf(float_limits[3], LevelManager.room_bounds[3], 0.2)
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

func check_camera_limit(limit, room_bound_id):
	return limit == LevelManager.room_bounds[room_bound_id]
