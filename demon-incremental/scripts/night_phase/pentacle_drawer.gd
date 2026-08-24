# res://scripts/night_phase/pentacle_drawer.gd
extends Node2D

## Base drawing speed or sensitivity
@export var base_draw_speed: float = 100.0

func _process(delta: float) -> void:
	if GameState.fingers_count <= 0:
		# Disable drawing inputs entirely if player has no fingers left
		set_process_input(false)
		return
		
	# Adjust active drawing efficiency by the ratio of remaining fingers
	var finger_modifier: float = GameState.fingers_count / 10.0
	var active_draw_speed = base_draw_speed * finger_modifier
	
	# Drawing implementation using active_draw_speed...
