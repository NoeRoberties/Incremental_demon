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
		cooldown_timer = get_cooldown_duration()
		_perform_ritual(sprite)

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
