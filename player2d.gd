extends CharacterBody2D

const SPEED = 200.0
const JUMP_HEIGHT = -120.0

#@@
var jump_force := 240.0
var gravity := 800.0
var max_jumps := 2
#A
@export var is_jumping := false

@export var z_position := 0.0
@export var z_velocity := 0.0
var jump_count := 0

# Assigned by server
@export var player := 1:
	set(id):
		player = id
		$PlayerInput.set_multiplayer_authority(id)

@onready var input = $PlayerInput
@onready var sprite = $Sprite2D

var jump_offset := 0.0


@rpc("any_peer", "unreliable")
func sync_state(z_pos: float, z_vel: float, vel: Vector2):
	if is_multiplayer_authority():
		return # IMPORTANT: don't overwrite yourself
	z_position = z_pos
	z_velocity = z_vel
	velocity = vel

@rpc("any_peer", "unreliable")
func sync_z_state(z_pos: float, z_vel: float, _facing: int):
	z_position = z_pos
	z_velocity = z_vel
	facing = _facing

@export var facing := 1 # -1 left, 1 right


@rpc("any_peer", "unreliable")
func sync_animation(play_anim: bool, flip: bool):
	$AnimatedSprite2D.visible = play_anim
	if play_anim:
		if !$AnimatedSprite2D.is_playing():
			$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
	$Sprite2D.flip_h = flip

func _ready():
	var facing = 1 if velocity.x < 0 else -1
	rpc("sync_z_state", z_position, z_velocity, facing)
	$AnimatedSprite2D.visible = false
	
	if multiplayer.get_unique_id() == player:
		$Camera2D.make_current()
	else:
		$Camera2D.enabled = false


var sync_timer := 0.0
func _process(delta: float) -> void:
	if is_multiplayer_authority():
		sync_timer += delta
		if sync_timer >= 0.1: # 10 updates/sec (important!)
			sync_timer = 0
			rpc("sync_state", z_position, z_velocity, velocity)
	


func _physics_process(delta):
	#rpc("sync_state", z_position, z_velocity, velocity)
	
	#if !is_multiplayer_authority():
	#	rpc("sync_z_state", z_position, z_velocity, facing)
	
	
	
	# 4-direction movement
	velocity = input.direction.normalized() * SPEED
	move_and_slide()
	# Fake jump animation
	if input.jump_pressed and jump_count < max_jumps:
		z_velocity = jump_force
		jump_count += 1
		input.jump_pressed = false
	
	# Apply gravity
	z_velocity -= gravity * delta
	z_position += z_velocity * delta
	# Ground check
	if z_position < 0:
		z_position = 0
		z_velocity = 0
		jump_count = 0
	# Apply visual offset (IMPORTANT: minus for upward movement)
	sprite.offset.y = -z_position * 5
	
	

	if velocity.x < 0:
		$Sprite2D.flip_h = false
		$AnimatedSprite2D.visible = false
		rpc("sync_animation", false, false)
	elif velocity.x > 0:
		$Sprite2D.flip_h = true
		$AnimatedSprite2D.visible = true
		$AnimatedSprite2D.play()
		rpc("sync_animation", true, true)
	
	if velocity.x < 0:
		facing = 1
	elif velocity.x > 0:
		facing = -1
	rpc("sync_z_state", z_position, z_velocity, facing)
	sprite.flip_h = facing < 0
	
	#print(jump_count)
