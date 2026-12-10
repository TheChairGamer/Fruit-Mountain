extends Node2D

var speed = 5000

var outro_velocity: float = -16

func _physics_process(delta: float) -> void:
	if LevelManager.intro_cutscene_done:
		outro()
	else:
		movement(delta)

func movement(delta):
	var player_dir = Vector2(Input.get_axis("Left", "Right"), Input.get_axis("Up", "Down"))
	$CutscenePlayer.velocity = player_dir * speed * delta
	$CutscenePlayer.move_and_slide()
	$CutscenePlayer.position.x = clamp($CutscenePlayer.position.x, -144, 144)
	$CutscenePlayer.position.y = clamp($CutscenePlayer.position.y, -81, 81)

func outro():
	var player_dir = Input.get_axis("Up", "Down")
	$CutscenePlayer.velocity.x = outro_velocity
	outro_velocity += 2
	$CutscenePlayer.velocity.y = player_dir * speed * (1.0 / 60.0)
	$CutscenePlayer.move_and_slide()
	$CutscenePlayer.position.y = clamp($CutscenePlayer.position.y, -81, 81)
	if $CutscenePlayer.position.x > 300:
		get_tree().change_scene_to_file("uid://26rhxx5wj3l1")
