extends Node

const PORT = 4433

func _ready():
	# Start paused
	get_tree().paused = true
	# Optional bandwidth optimization
	multiplayer.server_relay = false

	# Auto-start dedicated server
	if DisplayServer.get_name() == "headless":
		print("Automatically starting dedicated server")
		_on_host_pressed.call_deferred()


func _on_host_pressed():
	# Start WebSocket server
	var peer = WebSocketMultiplayerPeer.new()

	var err = peer.create_server(PORT)

	if err != OK:
		OS.alert("Failed to start WebSocket server")
		return

	multiplayer.multiplayer_peer = peer

	print("Server started on port ", PORT)

	start_game()


func _on_connect_pressed():
	# Get server address
	var txt : String = $UI/Net/Options/Remote.text

	if txt == "":
		OS.alert("Need a remote to connect to.")
		return

	# Create client
	var peer = WebSocketMultiplayerPeer.new()

	# IMPORTANT:
	# WebSockets use ws:// or wss://
	var url = "ws://" + txt + ":" + str(PORT)

	var err = peer.create_client(url)

	if err != OK:
		OS.alert("Failed to connect to server")
		return

	multiplayer.multiplayer_peer = peer

	print("Connecting to ", url)

	start_game()


func start_game():
	# Hide UI and start game
	$UI.hide()
	get_tree().paused = false

	# Only server changes level
	if multiplayer.is_server():
		change_level.call_deferred(load("res://level.tscn"))


func change_level(scene: PackedScene):
	# Remove old level
	var level = $Level

	for c in level.get_children():
		level.remove_child(c)
		c.queue_free()

	# Add new level
	level.add_child(scene.instantiate())


func _input(event):
	if not multiplayer.is_server():
		return
	if event.is_action("ui_home") and Input.is_action_just_pressed("ui_home"):
		change_level.call_deferred(load("res://level.tscn"))
