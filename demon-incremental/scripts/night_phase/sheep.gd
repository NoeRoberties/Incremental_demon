# res://scripts/night_phase/sheep.gd
extends Sprite2D

var game_state: Node = null
var is_dragging: bool = false
var drag_offset: Vector2 = Vector2()
var original_global_position: Vector2 = Vector2()

func _ready() -> void:
	game_state = get_node("/root/GameState")
	add_to_group("sheeps")

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree(): return
	if has_meta("carried") and get_meta("carried"): return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				# Prevent dragging multiple sheeps simultaneously
				if game_state.has_meta("active_dragged_sheep") and game_state.get_meta("active_dragged_sheep") != null:
					return
					
				# Check if click is inside the sheep bounding box
				var mouse_pos = get_global_mouse_position()
				var local_mouse = to_local(mouse_pos)
				var tex_size = texture.get_size() if texture else Vector2(128, 128)
				var rect = Rect2(-tex_size / 2.0, tex_size)
				
				if rect.has_point(local_mouse):
					is_dragging = true
					drag_offset = global_position - mouse_pos
					original_global_position = global_position
					game_state.set_meta("active_dragged_sheep", self)
					get_viewport().set_input_as_handled()
			else:
				if is_dragging:
					is_dragging = false
					_on_dropped()
					
	elif event is InputEventMouseMotion and is_dragging:
		global_position = get_global_mouse_position() + drag_offset

func is_currently_dragging() -> bool:
	return is_dragging

func _on_dropped() -> void:
	if game_state.has_meta("active_dragged_sheep") and game_state.get_meta("active_dragged_sheep") == self:
		game_state.set_meta("active_dragged_sheep", null)
		
	var main_scene = get_tree().current_scene
	var altar = main_scene.get_node_or_null("SacrificeAltar")
	
	# Drop detection (distance threshold of 120 pixels from altar center)
	if altar and global_position.distance_to(altar.global_position) < 120.0:
		var is_special = get_meta("is_special") if has_meta("is_special") else false
		var base_reward = 100.0 if is_special else 20.0
		var mult = 1.0 + game_state.upgrade_sheep_income_tier * 0.25
		var reward = base_reward * mult
		
		# Add reward to both blood and demon power!
		game_state.blood += reward
		game_state.demon_power += reward
		
		# Spawn floating reward texts in the main cave scene
		var FloatingText = load("res://scripts/floating_text.gd")
		if FloatingText:
			FloatingText.create(main_scene, "+%d Blood" % int(reward), altar.global_position + Vector2(-40, -20), Color(0.95, 0.25, 0.25), true)
			FloatingText.create(main_scene, "+%d Power" % int(reward), altar.global_position + Vector2(40, -20), Color(0.95, 0.75, 0.15), true)
		
		queue_free()
	else:
		# Smooth slide back to the original position
		var tween = create_tween()
		tween.tween_property(self, "global_position", original_global_position, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
