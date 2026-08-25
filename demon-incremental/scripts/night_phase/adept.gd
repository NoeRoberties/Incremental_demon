# res://scripts/night_phase/adept.gd
extends Node2D

var game_state: Node = null
var building_id: String = ""
var cooldown_timer: float = 0.0
var base_cooldown: float = 8.0

func _ready() -> void:
	game_state = get_node("/root/GameState")
	if has_meta("building_id"):
		building_id = get_meta("building_id")
		
	# Randomize initial timer offset so adepts do not align on the same frame
	cooldown_timer = randf_range(1.0, get_cooldown_duration())

func _process(delta: float) -> void:
	if not game_state: return
	
	# Only operate during the Night phase
	if game_state.current_phase != game_state.GamePhase.NIGHT:
		return
		
	# Idle bobbing animation
	var sprite = get_node_or_null("Sprite")
	if sprite:
		sprite.position.y = sin(Time.get_ticks_msec() * 0.005 + get_instance_id()) * 2.0
		
	# Cooldown handling
	cooldown_timer -= delta
	if cooldown_timer <= 0.0:
		if building_id == "sheep_pasture":
			var targeted_sheep = _find_stuck_sheep()
			if targeted_sheep:
				targeted_sheep.set_meta("carried", true)
				cooldown_timer = get_cooldown_duration()
				_carry_sheep_to_altar(targeted_sheep, sprite)
			else:
				# Keep cooldown at 0.0 to immediately grab a sheep once one spawns
				cooldown_timer = 0.0
		else:
			cooldown_timer = get_cooldown_duration()
			_perform_ritual(sprite)

func _find_stuck_sheep() -> Sprite2D:
	var main_scene = get_tree().current_scene
	if not main_scene: return null
	
	var pastures = []
	var spots_container = main_scene.get_node_or_null("BuildingSpots")
	if spots_container:
		for spot in spots_container.get_children():
			if spot and spot.current_building and spot.current_building.id == "sheep_pasture":
				var inst = spot.get_node_or_null("BuildingVisuals")
				if inst:
					pastures.append(inst)
				
	if pastures.size() == 0:
		return null
		
	var idx = get_meta("adept_index") if has_meta("adept_index") else 0
	var target_pasture = pastures[idx % pastures.size()]
	
	var sheeps = get_tree().get_nodes_in_group("sheeps")
	for s in sheeps:
		if is_instance_valid(s) and s is Sprite2D:
			if s.get_parent() == target_pasture:
				var is_dragged = s.has_method("is_currently_dragging") and s.is_currently_dragging()
				var is_carried = s.has_meta("carried") and s.get_meta("carried")
				if not is_dragged and not is_carried:
					return s
	return null

func _carry_sheep_to_altar(sheep: Sprite2D, sprite: Sprite2D) -> void:
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "position:y", -12.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(sprite, "position:y", 0.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		
	var main_scene = get_tree().current_scene
	var altar = main_scene.get_node_or_null("SacrificeAltar")
	if altar and is_instance_valid(sheep):
		var tween = create_tween()
		# Telekinetic float to the Sacrifice Altar
		tween.tween_property(sheep, "global_position", altar.global_position + Vector2(0, -25), 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		# Add a float wiggle
		tween.parallel().tween_property(sheep, "rotation", 0.5, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(sheep, "rotation", -0.5, 0.75).set_delay(0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		
		# When sheep arrives, sacrifice it
		tween.chain().tween_callback(func():
			if is_instance_valid(sheep) and is_instance_valid(altar):
				sheep._on_dropped()
		)

func get_cooldown_duration() -> float:
	if not game_state: return base_cooldown
	
	# Efficiency upgrades decrease cooldown delay
	if building_id == "pentacles":
		return base_cooldown / (1.0 + game_state.upgrade_pentacle_adepts_efficiency_tier * 0.25)
	elif building_id == "sheep_pasture":
		return base_cooldown / (1.0 + game_state.upgrade_sheep_adepts_efficiency_tier * 0.25)
		
	return base_cooldown

func _perform_ritual(sprite: Sprite2D) -> void:
	# Quick jump tween
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "position:y", -12.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(sprite, "position:y", 0.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		
	# Fetch building data
	var b_data: BuildingData = null
	for b in game_state.buildings:
		if b.id == building_id:
			b_data = b
			break
			
	if not b_data: return
	
	# Calculate payout (normalized with base cooldown duration)
	var payout = b_data.base_power_income * base_cooldown
	
	# Apply sheep income upgrade modifiers
	if building_id == "sheep_pasture":
		payout *= (1.0 + game_state.upgrade_sheep_income_tier * 0.25)
		
	# Add rewards
	game_state.demon_power += payout
	game_state.demon_progress += payout
	
	# Spawn floating text popup above the adept character
	var FloatingText = load("res://scripts/floating_text.gd")
	if FloatingText:
		FloatingText.create(get_parent(), "+%d Power" % int(payout), global_position + Vector2(0, -25), Color(0.95, 0.75, 0.15), true)
