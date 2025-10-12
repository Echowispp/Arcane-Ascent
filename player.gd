extends CharacterBody2D

@export var speed = 300
@export var gravity_strength = 980
@export var terminal_velocity = 5000
@export var teleport_distance = 150
@export var max_hover_time = 3.0
@export var teleport_cooldown = 0.5
@export var step_height = 4
@export var hover_bob = 20
@export var hover_tilt = 0.4
@export var hover_tilt_speed = 3.0
@export var hover_effect_time_offset = 0.1

var hover_timer = 0.0
var hover_effect_time = hover_timer
var target_pos = Vector2 (0,0)


var is_hovering = false
var can_teleport = true
var teleport_timer = 0.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D

func is_position_safe(check_pos: Vector2) -> bool:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = check_pos
	query.collide_with_areas = false
	query.collide_with_bodies = true

	var result = space_state.intersect_point(query, 1)
	return result.is_empty()

func _ready():
	animated_sprite.sprite_frames.set_animation_loop ("walk", true)
	hover_timer = max_hover_time

func _physics_process(delta):
	if is_on_floor ():
		hover_timer = max_hover_time     
	if not can_teleport:
		teleport_timer += delta
	if teleport_timer >= teleport_cooldown and is_on_floor():
		teleport_timer = 0.0
		can_teleport = true

	is_hovering = Input.is_action_pressed("hover")

	if Input.is_action_just_pressed("teleport") and Input.is_action_pressed ("move_up") and can_teleport:
		target_pos =position + Vector2 (0, -teleport_distance)
		if is_position_safe (target_pos):
			position.y -= teleport_distance
			velocity.y = 0
			can_teleport = false

	elif Input.is_action_just_pressed("teleport") and Input.is_action_pressed ("move_right") and can_teleport:
		target_pos = position + Vector2 (teleport_distance, 0)
		if is_position_safe (target_pos):
			position.x += teleport_distance
			velocity.y = 0
			can_teleport = false
	elif Input.is_action_just_pressed("teleport") and Input.is_action_pressed ("move_left") and can_teleport:
		target_pos = position + Vector2 (-teleport_distance, 0)
		if is_position_safe (target_pos):
			position.x -= teleport_distance
			velocity.y = 0
			can_teleport = false

	if not is_on_floor():
		velocity.y += gravity_strength * delta
		if velocity.y > terminal_velocity:
			velocity.y = terminal_velocity
	if is_hovering and hover_timer > 0:
		velocity.y = 0
		hover_timer -= delta
		# The "visual" changes
		collision_shape.position = Vector2 (0, -10)
		hover_effect_time += delta * hover_effect_time_offset
		animated_sprite.offset.y = -50 + sin (50 * hover_effect_time) * hover_bob
		animated_sprite.rotation = sin (hover_effect_time * hover_tilt_speed) * hover_tilt
	else:
		hover_effect_time = 0.0
		animated_sprite.offset.y = 0
		animated_sprite.rotation = 0
		collision_shape.position = Vector2 (0, 0)


	var direction = 0
	if Input.is_action_pressed("move_right"):
		direction += 1
	if Input.is_action_pressed("move_left"):
		direction -= 1

	if direction != 0:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide ()
	
	if is_on_wall() and is_on_floor():
		var old_position = position
		position.y -= step_height
		move_and_slide()
		if is_on_wall():
			position = old_position

	var is_airborne = not is_on_floor()

	if is_airborne:
		if is_hovering:
			animated_sprite.play ("jump")
		else:
			animated_sprite.play ("jump")
		if direction != 0:
			animated_sprite.flip_h = direction < 0
	else: 
		if direction != 0:
			animated_sprite.play("walk")
			animated_sprite.flip_h = direction < 0
		else:
				animated_sprite.play("idle")
