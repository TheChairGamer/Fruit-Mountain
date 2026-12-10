extends CharacterBody2D
class_name Player

var dir: float = 0
var facing: float = 1

var walk_speed: float = 6600
var run_speed: float = 8400
var gravity: float = 600
var jump_height: float = 11100

var max_coyote_jump = 8
var coyote_jump = 0
var max_buffer_jump = 8
var buffer_jump = 0

var current_state = "idle"
var current_effect = "none"

var jumped: bool = false

var idle_time: float = 0

var outside_delta: float

var after_image_counter: int = 0

func _ready() -> void:
	LevelManager.checkpoint_pos = position
	set_collectable_length()

func _process(delta: float) -> void:
	outside_delta = delta

func _physics_process(delta: float) -> void:
	if coyote_jump > 0:
		coyote_jump -= 1
	if buffer_jump > 0:
		buffer_jump -= 1
	
	if LevelManager.level_cutscene > 0 and !LevelManager.debug:
		current_state = "fall"
		LevelManager.level_cutscene -= delta
		return
	if LevelManager.debug:
		visible = true
	
	if LevelManager.level_transition:
		$Animation.pause()
		if LevelManager.room_entered_dir == "Up":
			current_state = "jump"
		return
	else:
		$Animation.play()
	
	if current_effect == "tomato":
		create_afterimage(Color(0.969, 0.297, 0.0, 1.0), 5)
		LevelManager.can_break_blocks = true
		if is_on_floor():
			LevelManager.can_break_blocks = false
			gravity = 600
			current_effect = "none"
	if current_effect == "kiwi":
		create_afterimage(Color(0.0, 0.312, 0.024, 1.0), 5)
		LevelManager.can_break_blocks = true
		if is_on_floor():
			LevelManager.can_break_blocks = false
			gravity = 600
			current_effect = "none"
	if current_effect == "starfruit":
		create_afterimage(Color(1.0, 1.0, 0.42, 1.0), 5)
		LevelManager.can_break_blocks = true
		if !Input.is_action_pressed("Run") and is_on_floor():
			LevelManager.can_break_blocks = false
			current_effect = "none"
	
	set_collision_mask_value(4, !LevelManager.can_break_blocks)
	
	if !is_on_floor() or dir != 0:
		if CollectableManager.player_last_position.size() == CollectableManager.player_last_pos_size:
			for i in CollectableManager.player_last_pos_size - 1:
				CollectableManager.player_last_position[i] = CollectableManager.player_last_position[i + 1]
			CollectableManager.player_last_position[CollectableManager.player_last_pos_size - 1] = position
		else:
			CollectableManager.player_last_position.append(position)
	
	dir = Input.get_axis("Left", "Right")
	if dir == 0 and current_effect == "starfruit":
		idle_time += delta
		if idle_time > 0.25:
			LevelManager.can_break_blocks = false
			current_effect = "none"
	else:
		idle_time = 0
	if dir != 0:
		$Animation.flip_h = dir == -1
		facing = dir
	
	match current_state:
		"idle":
			idle()
		"walk":
			walk(delta)
		"fall":
			fall(delta)
		"jump":
			jump(delta)
		"super_springed":
			super_springed(delta)
	
	after_image_counter += 1
	
	if is_on_floor() and CollectableManager.collectables.size() > 0:
		if CollectableManager.orange_collect_cooldown < 0:
			if CollectableManager.collectables[0] is Orange:
				CollectableManager.orange_collect_cooldown = CollectableManager.max_orange_collect_cooldown
				CollectableManager.level_oranges += 1
				CollectableManager.collectables[0].queue_free()
				CollectableManager.collectables.remove_at(0)
		else:
			CollectableManager.orange_collect_cooldown -= delta
	if !is_on_floor():
		CollectableManager.orange_collect_cooldown = CollectableManager.max_orange_collect_cooldown

func idle():
	play_animation("idle")
	velocity.x = lerp(velocity.x, 0.0, 0.75)
	move_and_slide()
	if dir != 0:
		current_state = "walk"
	if !is_on_floor():
		coyote_jump = max_coyote_jump
		current_state = "fall"
	if Input.is_action_just_pressed("Jump"):
		current_state = "jump"

func walk(delta):
	play_animation("walk")
	$Animation.speed_scale = abs(velocity.x / (walk_speed / 1.5 * delta))
	if Input.is_action_pressed("Run"):
		if current_effect == "starfruit":
			velocity.x = lerp(velocity.x, run_speed * facing * 1.3 * delta, 0.75)
		else:
			velocity.x = lerp(velocity.x, run_speed * facing * delta, 0.75)
	else:
		velocity.x = lerp(velocity.x, walk_speed * facing * delta, 0.75)
	move_and_slide()
	if dir == 0:
		current_state = "idle"
	if !is_on_floor():
		coyote_jump = max_coyote_jump
		current_state = "fall"
	if Input.is_action_just_pressed("Jump"):
		current_state = "jump"

func fall(delta):
	if velocity.y < 0:
		play_animation("jump")
	else:
		play_animation("fall")
	if Input.is_action_pressed("Run"):
		if current_effect == "starfruit":
			velocity.x = lerp(velocity.x, run_speed * dir * 1.3 * delta, 0.75)
		else:
			velocity.x = lerp(velocity.x, run_speed * dir * delta, 0.75)
	else:
		velocity.x = lerp(velocity.x, walk_speed * dir * delta, 0.75)
	velocity.y += gravity * delta
	move_and_slide()
	if is_on_floor():
		if dir == 0:
			current_state = "idle"
		else:
			current_state = "walk"
		if buffer_jump > 0:
			current_state = "jump"
	if Input.is_action_just_released("Jump") and jumped and velocity.y < 0:
		jumped = false
		velocity.y /= 2
	if Input.is_action_just_pressed("Jump"):
		if coyote_jump > 0:
			current_state = "jump"
			return
		if CollectableManager.collectables.size() > 0 and CollectableManager.collectables[0] is Banana:
			CollectableManager.collectables.remove_at(0)
			current_state = "jump"
			current_effect = "banana"
			return
		if CollectableManager.collectables.size() > 0 and CollectableManager.collectables[0] is Pear:
			CollectableManager.collectables.remove_at(0)
			current_state = "dash"
			dash()
			return
		if CollectableManager.collectables.size() > 0 and CollectableManager.collectables[0] is Tomato:
			CollectableManager.collectables.remove_at(0)
			current_state = "ground_pound"
			current_effect = "tomato"
			ground_pound()
			return
		if CollectableManager.collectables.size() > 0 and CollectableManager.collectables[0] is Kiwi:
			CollectableManager.collectables.remove_at(0)
			current_state = "jump"
			current_effect = "kiwi"
			return
		if !$ColorBlockArea.has_overlapping_bodies():
			if CollectableManager.collectables.size() > 0 and CollectableManager.collectables[0] is RedApple:
				CollectableManager.collectables.remove_at(0)
				LevelManager.red_blocks_on = !LevelManager.red_blocks_on
				current_state = "jump"
				return
			if CollectableManager.collectables.size() > 0 and CollectableManager.collectables[0] is GreenApple:
				CollectableManager.collectables.remove_at(0)
				LevelManager.green_blocks_on = !LevelManager.green_blocks_on
				current_state = "jump"
				return
		if CollectableManager.collectables.size() > 0 and CollectableManager.collectables[0] is StarFruit:
			CollectableManager.collectables.remove_at(0)
			current_state = "star_dash"
			current_effect = "starfruit"
			star_dash(delta)
			return
		buffer_jump = max_buffer_jump

func jump(delta):
	if current_effect == "banana":
		velocity.y = -jump_height * 1.5 * delta
		current_effect = "none"
		LevelManager.can_break_blocks = false
	elif current_effect == "kiwi":
		gravity = 180
		velocity.y = -jump_height * 0.75 * delta
	else:
		velocity.y = -jump_height * delta
	
	if CollectableManager.collectables.size() > 0 and CollectableManager.collectables[0] is Lemon:
		CollectableManager.collectables.remove_at(0)
	else:
		if CollectableManager.collectables.size() > 0 and CollectableManager.collectables[0] is BlueBerry:
			CollectableManager.collectables.remove_at(0)
	
	move_and_slide()
	jumped = true
	current_state = "fall"

func dead():
	current_effect = "none"
	velocity = Vector2.ZERO
	coyote_jump = 0
	buffer_jump = 0
	LevelManager.red_blocks_on = true
	LevelManager.green_blocks_on = true
	set_collectable_length()
	CollectableManager.collectables.clear()
	await get_tree().create_timer(0.5).timeout
	LevelManager.player_dead = true
	current_state = "idle"
	position = LevelManager.checkpoint_pos

func dash():
	LevelManager.can_break_blocks = true
	velocity = Vector2.ZERO
	move_and_slide()
	await get_tree().create_timer(0.25).timeout
	if Input.get_axis("Up", "Down") == -1:
		velocity.x = 0
		velocity.y = -150
	else:
		velocity.x = facing * 150
		velocity.y = 0
	for i in 30 * (Engine.get_frames_per_second() / 60):
		create_afterimage(Color(0.42, 1.0, 0.42, 1.0), 5)
		if LevelManager.level_transition:
			break
		move_and_slide()
		await get_tree().create_timer(0.01).timeout
	velocity /= 2
	current_state = "fall"
	LevelManager.can_break_blocks = false

func ground_pound():
	velocity = Vector2.ZERO
	move_and_slide()
	await get_tree().create_timer(0.25).timeout
	velocity.y = 25
	gravity = 900
	current_state = "fall"

func star_dash(delta):
	gravity = 600
	await get_tree().create_timer(0.5).timeout
	velocity.x = facing * 200
	velocity.y = 0
	for i in 30 * (Engine.get_frames_per_second() / 60):
		if LevelManager.level_transition:
			break
		move_and_slide()
		await get_tree().create_timer(0.01).timeout
	velocity.y = (-jump_height * delta) / 1.5
	current_state = "fall"

func super_springed(delta):
	current_effect = "none"
	LevelManager.can_break_blocks = true
	velocity.x = 0
	velocity.y = -jump_height * 1.5 * delta
	create_afterimage(Color(0.633, 0.523, 1.0, 1.0), 5)
	if LevelManager.level_transition or is_on_ceiling():
		LevelManager.can_break_blocks = false
		current_state = "fall"
	move_and_slide()

func play_animation(animation):
	if animation != $Animation.animation:
		$Animation.play(animation)

func set_collectable_length():
	CollectableManager.player_last_position.clear()
	for i in CollectableManager.player_last_pos_size:
		CollectableManager.player_last_position.append(position)

func create_afterimage(color: Color, every_frame: int):
	if after_image_counter % every_frame == 0:
		var after_image = $Animation.duplicate()
		after_image.position = position
		after_image.modulate = color
		after_image.z_index -= 10
		get_tree().current_scene.add_child(after_image)
		await get_tree().create_timer(0.1).timeout
		after_image.queue_free()

func _on_player_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("Spike"):
		current_state = "dead"
		dead()
	if area.is_in_group("SpringPad"):
		jumped = false
		velocity.y = -jump_height * 1.5 * (1.0 / 60.0)
	if area.is_in_group("SuperSpring"):
		jumped = false
		current_state = "super_springed"

func _on_player_area_area_exited(area: Area2D) -> void:
	if area is RoomArea:
		if position.y > LevelManager.room_bounds[3] and LevelManager.level_cutscene <= 0:
			current_state = "dead"
			dead()

func _on_player_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("TileMapSecret"):
		body.modulate.a = 0.5

func _on_player_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("TileMapSecret"):
		body.modulate.a = 1
