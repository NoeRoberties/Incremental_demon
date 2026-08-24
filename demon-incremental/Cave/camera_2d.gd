extends Camera2D

## Speed of the camera movement in pixels per second.
@export var speed: float = 500.0

## Speed of the zoom change.
@export var zoom_speed: float = 0.3

## Minimum zoom level (prevents zooming out too far).
@export var min_zoom: float = 0.25

## Maximum zoom level (prevents zooming in too close).
@export var max_zoom: float = 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var game_state = get_node_or_null("/root/GameState")
	if game_state and game_state.is_menu_open:
		return
		
	# Camera horizontal movement
	var move_direction := 0.0
	if Input.is_action_pressed("camera_left"):
		move_direction -= 1.0
	if Input.is_action_pressed("camera_right"):
		move_direction += 1.0
		
	position.x += move_direction * speed * delta

	# Camera zoom
	var zoom_change := 0.0
	if Input.is_action_pressed("camera_front"):
		zoom_change += zoom_speed * delta
	if Input.is_action_pressed("camera_back"):
		zoom_change -= zoom_speed * delta
		
	if zoom_change != 0.0:
		var new_zoom_val = clamp(zoom.x + zoom_change, min_zoom, max_zoom)
		zoom = Vector2(new_zoom_val, new_zoom_val)
