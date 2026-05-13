extends MultiplayerSynchronizer

@export var jumping := false
@export var direction := Vector2()

@export var jump_pressed := false

func _ready():
	set_process(
		get_multiplayer_authority() == multiplayer.get_unique_id()
	)


@rpc("any_peer", "reliable")
func request_jump():
	jumping = true

@rpc("any_peer", "call_local", "reliable")
func jump():
	jumping = true


func _process(delta):
	var input_vector = Vector2.ZERO
	
	input_vector.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	input_vector.y = Input.get_action_strength("back") - Input.get_action_strength("forward")
	
	if input_vector.length() > 0:
		input_vector = input_vector.normalized()
	
	var f = Input.is_action_pressed("forward")
	var b = Input.is_action_pressed("back")
	var l = Input.is_action_pressed("left")
	var r = Input.is_action_pressed("right")
	
	var iso_vector = Vector2.ZERO
	
	if f and l:
		iso_vector = Vector2(-1, -0.5)
	elif f and r:
		iso_vector = Vector2(1, -0.5)
	elif b and l:
		iso_vector = Vector2(-1, 0.5)
	elif b and r:
		iso_vector = Vector2(1, 0.5)
	else:
		iso_vector = input_vector
	
	if iso_vector != Vector2.ZERO:
		iso_vector = iso_vector.normalized()
	
	direction = iso_vector

	if Input.is_action_just_pressed("ui_accept"):
		jump_pressed = true
#		rpc_id(1, "request_jump") # assuming server is ID 1
		
