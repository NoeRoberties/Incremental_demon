# res://scripts/night_phase/sheep_pasture.gd
extends Node2D

var game_state: Node = null
var spawn_timer: float = 0.0
var base_spawn_interval: float = 4.0

# Track spawned sheep nodes
var spawned_sheeps: Array[Sprite2D] = []

func _ready() -> void:
	game_state = get_node("/root/GameState")
	# Randomize initial timer offset so multiple pastures don't spawn sheeps at the exact same frame
	spawn_timer = randf_range(1.0, base_spawn_interval)

func _process(delta: float) -> void:
	if not game_state: return
	
	# Clean up any freed sheep nodes
	spawned_sheeps = spawned_sheeps.filter(func(s): return is_instance_valid(s))
	
	# Handle spawning timer
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = base_spawn_interval + randf_range(-1.0, 1.0)
		_spawn_sheep()
		
	# Apply asynchronous wiggling animation to all stuck sheeps
	var time_ms = Time.get_ticks_msec()
	for s in spawned_sheeps:
		if s.has_method("is_currently_dragging") and s.is_currently_dragging():
			continue
		# Use node instance ID to offset sine wave phase
		s.rotation = sin(time_ms * 0.008 + s.get_instance_id()) * 0.15

func _spawn_sheep() -> void:
	if spawned_sheeps.size() >= 5:
		return # Limit to max 5 stuck sheeps per pasture
		
	var sheep = Sprite2D.new()
	sheep.set_script(load("res://scripts/night_phase/sheep.gd"))
	sheep.texture = load("res://icon.svg")
	sheep.scale = Vector2(0.2, 0.2)
	
	# Position inside pasture fences: x between -60 and 60, y between -30 and -5
	sheep.position = Vector2(randf_range(-60.0, 60.0), randf_range(-30.0, -5.0))
	
	# Special sheep chance increases with upgrade tier
	var special_chance = 0.05 + game_state.upgrade_special_sheep_spawn_tier * 0.15
	if randf() < special_chance:
		# Gold tint for special sheep
		sheep.self_modulate = Color(1.0, 0.85, 0.2)
		sheep.set_meta("is_special", true)
	else:
		# Default white tint for normal sheep
		sheep.self_modulate = Color.WHITE
		sheep.set_meta("is_special", false)
		
	add_child(sheep)
	spawned_sheeps.append(sheep)
