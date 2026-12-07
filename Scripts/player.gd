extends CharacterBody2D
class_name Player

var dir: float = 0
var facing: float = 1

var walk_speed: float = 110
var run_speed: float = 140
var gravity: float = 10
var jump_height: float = 185

var current_state = "idle"
var current_effect = "none"

var jumped: bool = false

func _ready() -> void:
	LevelManager.checkpoint_pos = position
	for i in CollectableManager.player_last_pos_size:
		CollectableManager.player_last_position.append(position)

func _physics_process(delta: float) -> void:
	if LevelManager.level_transition:
		return
	
	print(LevelManager.room_entered_dir)
	
	if !is_on_floor() or dir != 0:
		if CollectableManager.player_last_position.size() == CollectableManager.player_last_pos_size:
			for i in CollectableManager.player_last_pos_size - 1:
				CollectableManager.player_last_position[i] = CollectableManager.player_last_position[i + 1]
			CollectableManager.player_last_position[CollectableManager.player_last_pos_size - 1] = position
		else:
			CollectableManager.player_last_position.append(position)
	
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
	
	if is_on_floor() and CollectableManager.collectables.size() > 0:
		if CollectableManager.orange_collect_cooldown < 0:
			if CollectableManager.collectables[0] is Orange:
				CollectableManager.orange_collect_cooldown = CollectableManager.max_orange_collect_cooldown
				CollectableManager.collectables[0].queue_free()
				CollectableManager.collectables.remove_at(0)
		else:
			CollectableManager.orange_collect_cooldown -= delta
	if !is_on_floor():
		CollectableManager.orange_collect_cooldown = CollectableManager.max_orange_collect_cooldown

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
	if Input.is_action_just_released("Jump") and jumped and velocity.y < 0:
		jumped = false
		velocity.y /= 2
	if Input.is_action_just_pressed("Jump") and CollectableManager.collectables.size() > 0:
		if CollectableManager.collectables[0] is Banana:
			CollectableManager.collectables.remove_at(0)
			current_state = "jump"
			current_effect = "banana"

func jump():
	if current_effect == "banana":
		velocity.y = -jump_height * 1.5
		current_effect = "none"
	else:
		velocity.y = -jump_height
	move_and_slide()
	jumped = true
	current_state = "fall"

func dead():
	await get_tree().create_timer(0.5).timeout
	LevelManager.player_dead = true
	current_state = "idle"
	position = LevelManager.checkpoint_pos

func _on_player_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("Spike"):
		current_state = "dead"
		dead()
	if area.is_in_group("SpringPad"):
		velocity.y = -jump_height * 1.5

func _on_player_area_area_exited(area: Area2D) -> void:
	if area is RoomArea:
		if position.y > LevelManager.room_bounds[3]:
			current_state = "dead"
			dead()
