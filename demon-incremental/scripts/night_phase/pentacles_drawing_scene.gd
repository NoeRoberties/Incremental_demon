# res://scripts/night_phase/pentacles_drawing_scene.gd
extends Control

signal exit_pressed

var Center: Vector2 = Vector2(200, 140)
var Radius: float = 110.0
var is_drawing: bool = false
var is_completing: bool = false
var completion_timer: float = 0.0
var completion_duration: float = 0.4
var finger_count: int = 0

# Array of Arrays of Dictionaries: {"pos": Vector2, "drawn": bool}
var current_shape_points: Array = []

func _ready() -> void:
	# Enable processing for the completion timer
	set_process(true)
	
	# Connect to GameState's fingers_changed signal
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.fingers_changed.connect(_on_fingers_changed)
		finger_count = game_state.fingers_count
	
	# Initial positioning
	Center = size / 2.0
	# Shift slightly up to leave room for labels/buttons if needed
	Center.y -= 10.0
	generate_shape()
	queue_redraw()
	
func _on_fingers_changed(count: int) -> void:
	finger_count = count

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		Center = size / 2.0
		Center.y -= 10.0
		generate_shape()
		queue_redraw()

func generate_shape() -> void:
	current_shape_points.clear()
	
	var phase = 1
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		phase = game_state.demon_evolution_phase
		
	var segments = []
	var rand_rot = randf_range(0.0, TAU)
	
	if phase == 1:
		# Equilateral Triangle
		var v0 = Center + Vector2.UP.rotated(rand_rot + deg_to_rad(0)) * Radius
		var v1 = Center + Vector2.UP.rotated(rand_rot + deg_to_rad(120)) * Radius
		var v2 = Center + Vector2.UP.rotated(rand_rot + deg_to_rad(240)) * Radius
		segments = [
			[v0, v1],
			[v1, v2],
			[v2, v0]
		]
	elif phase == 2:
		# Inverted Diamond/Square
		var v0 = Center + Vector2.UP.rotated(rand_rot + deg_to_rad(0)) * Radius
		var v1 = Center + Vector2.UP.rotated(rand_rot + deg_to_rad(90)) * Radius
		var v2 = Center + Vector2.UP.rotated(rand_rot + deg_to_rad(180)) * Radius
		var v3 = Center + Vector2.UP.rotated(rand_rot + deg_to_rad(270)) * Radius
		segments = [
			[v0, v1],
			[v1, v2],
			[v2, v3],
			[v3, v0]
		]
	else:
		# Pentagram Star (5 points)
		var v = []
		for i in range(5):
			v.append(Center + Vector2.UP.rotated(rand_rot + deg_to_rad(i * 72)) * Radius)
		segments = [
			[v[0], v[2]],
			[v[2], v[4]],
			[v[4], v[1]],
			[v[1], v[3]],
			[v[3], v[0]]
		]
		
	# Slice each segment into check dots
	var steps = 14
	for seg in segments:
		var A = seg[0]
		var B = seg[1]
		var segment_points = []
		for step in range(steps):
			var t = float(step) / (steps - 1)
			var p = A.lerp(B, t)
			segment_points.append({"pos": p, "drawn": false})
		current_shape_points.append(segment_points)

func _gui_input(event: InputEvent) -> void:
	if is_completing:
		return
		
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			is_drawing = event.pressed
			if is_drawing:
				check_draw_at(event.position)
	elif event is InputEventMouseMotion:
		if is_drawing:
			check_draw_at(event.position)

func check_draw_at(pos: Vector2) -> void:
	var made_progress = false
	var tolerance = finger_count * 6
	
	for segment in current_shape_points:
		for dot in segment:
			if not dot.drawn:
				if pos.distance_to(dot.pos) <= tolerance:
					dot.drawn = true
					made_progress = true
					
	if made_progress:
		queue_redraw()
		# Check if shape is fully drawn
		var all_drawn = true
		for segment in current_shape_points:
			for dot in segment:
				if not dot.drawn:
					all_drawn = false
					break
			if not all_drawn:
				break
				
		if all_drawn:
			start_completion()

func start_completion() -> void:
	is_completing = true
	is_drawing = false
	completion_timer = completion_duration

func _process(delta: float) -> void:
	if is_completing:
		completion_timer -= delta
		queue_redraw()
		if completion_timer <= 0.0:
			is_completing = false
			give_reward()
			generate_shape()
			queue_redraw()

func give_reward() -> void:
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		var phase = game_state.demon_evolution_phase
		var fingers = game_state.fingers_count
		var speed_modifier = fingers / 10.0
		
		# Base drawing reward scales with phase and pentacles income upgrade
		var pentacle_mult = 1.0 + game_state.upgrade_pentacles_income_tier * 0.25
		var reward = 75.0 * phase * speed_modifier * pentacle_mult
		game_state.demon_power += reward
		game_state.demon_progress += reward
		
		# Spawn floating reward text at the center of the drawing canvas
		var FloatingText = load("res://scripts/floating_text.gd")
		if FloatingText:
			FloatingText.create(self, "+%d Power" % int(reward), Center, Color(0.95, 0.75, 0.15), false)

func _draw() -> void:
	# 1. Draw outer circle
	draw_arc(Center, Radius, 0, TAU, 64, Color.BLACK, 4.0)
	
	# 2. Draw guide lines (thick semi-transparent grey)
	for segment in current_shape_points:
		if segment.size() < 2: continue
		var p_start = segment[0].pos
		var p_end = segment[-1].pos
		
		var guide_color = Color(0.6, 0.6, 0.6, 0.2)
		if is_completing:
			# Flash golden yellow
			var ratio = completion_timer / completion_duration
			guide_color = Color.GOLD.lerp(Color.BLACK, 1.0 - ratio)
			guide_color.a = ratio
			
		draw_line(p_start, p_end, guide_color, 14.0)
		
	# 3. Draw active drawing strokes (red connecting adjacent completed dots)
	for segment in current_shape_points:
		for i in range(segment.size() - 1):
			var dot_a = segment[i]
			var dot_b = segment[i + 1]
			if dot_a.drawn and dot_b.drawn:
				var line_color = Color.DARK_RED
				var line_width = 6.0
				if is_completing:
					# Fade out glowing gold
					var ratio = completion_timer / completion_duration
					line_color = Color.GOLD.lerp(Color.DARK_RED, 1.0 - ratio)
					line_width = 6.0 + (1.0 - ratio) * 8.0
					
				draw_line(dot_a.pos, dot_b.pos, line_color, line_width)
				
	# 4. Draw endpoints/vertices for visual alignment
	for segment in current_shape_points:
		if segment.size() < 2: continue
		draw_circle(segment[0].pos, 5.0, Color.BLACK)
		draw_circle(segment[-1].pos, 5.0, Color.BLACK)
