# res://scripts/night_phase/sheep_pasture.gd
extends Node2D

@export var base_spawn_interval: float = 5.0
@export var base_rare_spawn_chance: float = 0.05

# Modifier set from Day Phase skill tree
var rare_spawn_chance_modifier: float = 0.0

var spawn_timer: Timer

func _ready() -> void:
	# Set up spawn timer
	spawn_timer = Timer.new()
	spawn_timer.wait_time = base_spawn_interval
	spawn_timer.autostart = true
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)

func _on_spawn_timer_timeout() -> void:
	var total_rare_chance = base_rare_spawn_chance + rare_spawn_chance_modifier
	var is_rare = randf() < total_rare_chance
	_spawn_sheep(is_rare)

func _spawn_sheep(is_rare: bool) -> void:
	# Spawns a sheep inside the pasture
	# (Visual spawning details would go here)
	pass
