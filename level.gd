extends Node

const SPAWN_RANDOM := 5.0

func _ready():

	# Only the server manages players
	if not multiplayer.is_server():
		return

	# Listen for joins/leaves
	multiplayer.peer_connected.connect(add_player)
	multiplayer.peer_disconnected.connect(del_player)

	# Spawn already connected players
	for id in multiplayer.get_peers():
		add_player(id)

	# Spawn host player if not dedicated server
	if not OS.has_feature("dedicated_server"):
		add_player(1)


func _exit_tree():

	if not multiplayer.is_server():
		return

	multiplayer.peer_connected.disconnect(add_player)
	multiplayer.peer_disconnected.disconnect(del_player)


func add_player(id: int):

	print("Adding player ", id)

	var character = preload("res://player2d.tscn").instantiate()

	# Assign ownership
	character.player = id

	# Random spawn position
	var pos := Vector2.from_angle(randf() * TAU)

#	character.position = Vector3(
#		pos.x * SPAWN_RANDOM * randf(),
#		0,
#		pos.y * SPAWN_RANDOM * randf()
#	)

	character.position = Vector2(
		pos.x * SPAWN_RANDOM * randf(),
		pos.y * SPAWN_RANDOM * randf()
	)

	# Node name must match peer id
	character.name = str(id)

	# Replicate to all clients
	$Players.add_child(character, true)

func del_player(id: int):
	print("Removing player ", id)
	if not $Players.has_node(str(id)):
		return
	$Players.get_node(str(id)).queue_free()
