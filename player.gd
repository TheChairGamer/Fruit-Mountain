extends CharacterBody2D
class_name Player

var dir: float = 0
var facing: float = 1

var walk_speed: float = 110
var run_speed: float = 140
var gravity: float = 10
var jump_height: float = 185

var current_state = "idle"

func _physics_process(_delta: float) -> void:
	if LevelManager.level_transition:
		return
	
	dir = Input.get_axis("Left", "Right")
	if dir != 0:
		facing = dir
	
	match current_state:
		"idle":
			idle()
		"walk":
			walk()
		"fall":
			fall()
		"jump":
			jump()

func idle():
	velocity.x = lerp(velocity.x, 0.0, 0.75)
	move_and_slide()
	if dir != 0:
		current_state = "walk"
	if !is_on_floor():
		current_state = "fall"
	if Input.is_action_just_pressed("Jump"):
		current_state = "jump"

func walk():
	if Input.is_action_pressed("Run"):
		velocity.x = lerp(velocity.x, run_speed * facing, 0.75)
	else:
		velocity.x = lerp(velocity.x, walk_speed * facing, 0.75)
	move_and_slide()
	if dir == 0:
		current_state = "idle"
	if !is_on_floor():
		current_state = "fall"
	if Input.is_action_just_pressed("Jump"):
		current_state = "jump"

func fall():
	if Input.is_action_pressed("Run"):
		velocity.x = lerp(velocity.x, run_speed * dir, 0.75)
	else:
		velocity.x = lerp(velocity.x, walk_speed * dir, 0.75)
	velocity.y += gravity
	move_and_slide()
	if is_on_floor():
		if dir == 0:
			current_state = "idle"
		else:
			current_state = "walk"

func jump():
	velocity.y = -jump_height
	move_and_slide()
	current_state = "fall"
