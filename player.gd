extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

# Assigned by the server
@export var player := 1:
	set(id):
		player = id
		# Give input authority to correct peer
		$PlayerInput.set_multiplayer_authority(id)

# Synced input node
@onready var input = $PlayerInput

func _ready():
	# Local player gets camera control
	if player == multiplayer.get_unique_id():
		$Camera3D.current = true

func _physics_process(delta):
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	# Jump
	if input.jumping and is_on_floor():
		velocity.y = JUMP_VELOCITY
	# Reset jump state after processing
	input.jumping = false

	# Movement
	var move_dir = Vector3(
		input.direction.x,
		0,
		input.direction.y
	)

	move_dir = (transform.basis * move_dir).normalized()

	if move_dir:
		velocity.x = move_dir.x * SPEED
		velocity.z = move_dir.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
