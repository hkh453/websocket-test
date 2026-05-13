extends Camera2D

@export var default_zoom: Vector2 = Vector2(1, 1)
@export var zoom_speed: float = 0.1
@export var min_zoom: float = 0.5
@export var max_zoom: float = 2.0

var target_zoom := Vector2(1, 1)

func _ready():
	target_zoom = default_zoom
	zoom = default_zoom

func _process(delta):
	if Input.is_action_just_pressed("scroll_down"):
		target_zoom -= Vector2(zoom_speed, zoom_speed)

	if Input.is_action_just_pressed("scroll_up"):
		target_zoom += Vector2(zoom_speed, zoom_speed)

	# Clamp zoom so it stays in bounds
	zoom.x = clamp(zoom.x, min_zoom, max_zoom)
	zoom.y = clamp(zoom.y, min_zoom, max_zoom)
	
	if Input.is_action_just_pressed("zoom_reset"):
		target_zoom = default_zoom
		
	target_zoom.x = clamp(target_zoom.x, min_zoom, max_zoom)
	target_zoom.y = clamp(target_zoom.y, min_zoom, max_zoom)
	
	zoom = zoom.lerp(target_zoom, 10 * delta)
