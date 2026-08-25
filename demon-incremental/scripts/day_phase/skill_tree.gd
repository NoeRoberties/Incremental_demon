# res://scripts/day_phase/skill_tree.gd
extends Panel

var game_state: Node = null

# Hover state
var hovered_type: String = ""

# Core nodes
@onready var tree_root = $TreeRoot
@onready var center_node = $TreeRoot/CenterNode

# Left Branch (Pentacles)
@onready var pentacle_income = $TreeRoot/PentacleIncome
@onready var adept_pentacle = $TreeRoot/AdeptPentacle
@onready var pentacle_adept_eff = $TreeRoot/PentacleAdeptEff

# Right Branch (Sheep)
@onready var sheep_building = $TreeRoot/SheepBuilding
@onready var adept_sheep = $TreeRoot/AdeptSheep
@onready var sheep_adept_eff = $TreeRoot/SheepAdeptEff
@onready var sheep_income = $TreeRoot/SheepIncome
@onready var special_sheep = $TreeRoot/SpecialSheep

# Info Panel Nodes
@onready var info_title = $InfoPanel/Margin/VBox/InfoTitle
@onready var info_desc = $InfoPanel/Margin/VBox/InfoDesc
@onready var info_cost = $InfoPanel/Margin/VBox/InfoCost

func _ready() -> void:
	game_state = get_node("/root/GameState")
	
	# Connect to currency change to live-update button states and cost colors
	game_state.currency_changed.connect(func(_type, _amount): update_ui())
	
	# Connect buttons
	center_node.pressed.connect(func():
		game_state.is_tree_started = true
		update_ui()
	)
	
	pentacle_income.pressed.connect(func(): _buy_upgrade("pentacles_income"))
	pentacle_adept_eff.pressed.connect(func(): _buy_upgrade("pentacle_adept_efficiency"))
	
	sheep_building.pressed.connect(_buy_sheep_pasture_building)
	adept_sheep.pressed.connect(func(): _buy_building_adept("sheep_pasture"))
	sheep_adept_eff.pressed.connect(func(): _buy_upgrade("sheep_adept_efficiency"))
	
	sheep_income.pressed.connect(func(): _buy_upgrade("sheep_income"))
	special_sheep.pressed.connect(func(): _buy_upgrade("special_sheep"))
	
	adept_pentacle.pressed.connect(func(): _buy_building_adept("pentacles"))
	
	# Color filter modulations
	center_node.self_modulate = Color(1.0, 0.75, 0.15)
	
	# Left Branch (Pentacles) -> Purple
	pentacle_income.self_modulate = Color(0.75, 0.35, 0.95)
	adept_pentacle.self_modulate = Color(0.75, 0.35, 0.95)
	pentacle_adept_eff.self_modulate = Color(0.75, 0.35, 0.95)
	
	# Right Branch (Sheep) -> Cyan
	sheep_building.self_modulate = Color(0.25, 0.8, 0.8)
	adept_sheep.self_modulate = Color(0.25, 0.8, 0.8)
	sheep_adept_eff.self_modulate = Color(0.25, 0.8, 0.8)
	sheep_income.self_modulate = Color(0.25, 0.8, 0.8)
	special_sheep.self_modulate = Color(0.25, 0.8, 0.8)
	
	# Setup hover events
	_setup_hover(center_node, "center")
	_setup_hover(pentacle_income, "pentacles_income")
	_setup_hover(adept_pentacle, "adept_pentacle")
	_setup_hover(pentacle_adept_eff, "pentacle_adept_efficiency")
	
	_setup_hover(sheep_building, "sheep_building")
	_setup_hover(adept_sheep, "adept_sheep")
	_setup_hover(sheep_adept_eff, "sheep_adept_efficiency")
	_setup_hover(sheep_income, "sheep_income")
	_setup_hover(special_sheep, "special_sheep")
	
	# Initial draw
	update_ui()

func _setup_hover(button: Button, type_name: String) -> void:
	button.mouse_entered.connect(func():
		hovered_type = type_name
		update_ui()
	)
	button.mouse_exited.connect(func():
		if hovered_type == type_name:
			hovered_type = ""
			update_ui()
	)

func update_ui() -> void:
	if not game_state: return
	
	# Get current buildings
	var b_pentacles: BuildingData = null
	var b_sheep: BuildingData = null
	for b in game_state.buildings:
		if b.id == "pentacles":
			b_pentacles = b
		elif b.id == "sheep_pasture":
			b_sheep = b
			
	var main_scene = get_tree().current_scene
	var has_sheep_building = b_sheep != null and b_sheep.count >= 1
	var has_pentacle_adept = b_pentacles != null and b_pentacles.adept_count >= 1
	var has_sheep_adept = b_sheep != null and b_sheep.adept_count >= 1
	
	# 1. Progressive visibility checks based on unlock dependencies
	if not game_state.is_tree_started:
		pentacle_income.visible = false
		adept_pentacle.visible = false
		pentacle_adept_eff.visible = false
		sheep_building.visible = false
		adept_sheep.visible = false
		sheep_adept_eff.visible = false
		sheep_income.visible = false
		special_sheep.visible = false
		center_node.text = "START\nCOVEN"
	else:
		center_node.text = "COVEN\nACTIVE"
		# Tier 1 visible immediately
		pentacle_income.visible = true
		adept_pentacle.visible = true
		sheep_building.visible = true
		
		# Tier 2 dependencies
		pentacle_adept_eff.visible = has_pentacle_adept
		
		adept_sheep.visible = has_sheep_building
		sheep_income.visible = has_sheep_building
		special_sheep.visible = has_sheep_building
		
		# Tier 3 dependencies
		sheep_adept_eff.visible = has_sheep_building and has_sheep_adept
		
	# 2. Update button disable/enable states based on affordances
	var has_empty_spot = main_scene != null and main_scene.has_method("get_first_empty_spot") and main_scene.get_first_empty_spot() != null
	
	if pentacle_income.visible:
		var cost = game_state.get_upgrade_cost("pentacles_income")
		pentacle_income.disabled = game_state.demon_power < cost
		
	if adept_pentacle.visible and b_pentacles:
		var cost = b_pentacles.get_adept_cost()
		adept_pentacle.disabled = game_state.blood < cost
		
	if pentacle_adept_eff.visible:
		var cost = game_state.get_upgrade_cost("pentacle_adept_efficiency")
		pentacle_adept_eff.disabled = game_state.demon_power < cost
		
	if sheep_building.visible and b_sheep:
		var cost = b_sheep.get_current_cost()
		sheep_building.disabled = game_state.demon_power < cost or not has_empty_spot
		
	if adept_sheep.visible and b_sheep:
		var cost = b_sheep.get_adept_cost()
		adept_sheep.disabled = game_state.blood < cost
		
	if sheep_adept_eff.visible:
		var cost = game_state.get_upgrade_cost("sheep_adept_efficiency")
		sheep_adept_eff.disabled = game_state.demon_power < cost
		
	if sheep_income.visible:
		var cost = game_state.get_upgrade_cost("sheep_income")
		sheep_income.disabled = game_state.demon_power < cost
		
	if special_sheep.visible:
		var cost = game_state.get_upgrade_cost("special_sheep")
		special_sheep.disabled = game_state.demon_power < cost

	# 3. Update Hover Info Panel text
	var green_color = Color(0.3, 0.85, 0.3)
	var red_color = Color(0.95, 0.35, 0.35)
	
	info_cost.remove_theme_color_override("font_color")
	
	match hovered_type:
		"center":
			info_title.text = "Coven Center"
			info_desc.text = "The center of your ritualistic coven. Unlock to begin researching coven upgrades."
			info_cost.text = ""
			
		"pentacles_income":
			var tier = game_state.upgrade_pentacles_income_tier
			var cost = game_state.get_upgrade_cost("pentacles_income")
			info_title.text = "Pentacle Income (Tier %d)" % tier
			info_desc.text = "Ritualistic speed-up. Increases power gained from active pentacle drawing rituals by +25%."
			info_cost.text = "Cost: %d Power" % int(cost)
			info_cost.add_theme_color_override("font_color", green_color if game_state.demon_power >= cost else red_color)
			
		"adept_pentacle":
			if b_pentacles:
				var count = b_pentacles.adept_count
				var cost = b_pentacles.get_adept_cost()
				info_title.text = "Pentacle Adepts (Count: %d)" % count
				info_desc.text = "Recruits dark adepts to draw pentacles continuously, producing passive power generation."
				info_cost.text = "Cost: %d Blood" % int(cost)
				info_cost.add_theme_color_override("font_color", green_color if game_state.blood >= cost else red_color)
			
		"pentacle_adept_efficiency":
			var tier = game_state.upgrade_pentacle_adepts_efficiency_tier
			var cost = game_state.get_upgrade_cost("pentacle_adept_efficiency")
			info_title.text = "Pentacle Adept Efficiency (Tier %d)" % tier
			info_desc.text = "Enhances dark training. Increases all pentacle coven passive power generation by +20%."
			info_cost.text = "Cost: %d Power" % int(cost)
			info_cost.add_theme_color_override("font_color", green_color if game_state.demon_power >= cost else red_color)
			
		"sheep_building":
			if b_sheep:
				var count = b_sheep.count
				var cost = b_sheep.get_current_cost()
				info_title.text = "Buy Sheep Pasture (Count: %d)" % count
				info_desc.text = "Constructs a new sheep pasture on one of your empty cave building spots."
				if not has_empty_spot:
					info_cost.text = "Cost: %d Power (No empty cave spots!)" % int(cost)
					info_cost.add_theme_color_override("font_color", red_color)
				else:
					info_cost.text = "Cost: %d Power" % int(cost)
					info_cost.add_theme_color_override("font_color", green_color if game_state.demon_power >= cost else red_color)
			
		"adept_sheep":
			if b_sheep:
				var count = b_sheep.adept_count
				var cost = b_sheep.get_adept_cost()
				info_title.text = "Sheep Adepts (Count: %d)" % count
				info_desc.text = "Hires sheep caretakers to sacrifice sheeps to the altar, producing passive power generation."
				info_cost.text = "Cost: %d Blood" % int(cost)
				info_cost.add_theme_color_override("font_color", green_color if game_state.blood >= cost else red_color)
				
		"sheep_adept_efficiency":
			var tier = game_state.upgrade_sheep_adepts_efficiency_tier
			var cost = game_state.get_upgrade_cost("sheep_adept_efficiency")
			info_title.text = "Sheep Adept Efficiency (Tier %d)" % tier
			info_desc.text = "Improves shearing rituals. Increases sheep coven passive power generation by +20%."
			info_cost.text = "Cost: %d Power" % int(cost)
			info_cost.add_theme_color_override("font_color", green_color if game_state.demon_power >= cost else red_color)
			
		"sheep_income":
			var tier = game_state.upgrade_sheep_income_tier
			var cost = game_state.get_upgrade_cost("sheep_income")
			info_title.text = "Sheep Income (Tier %d)" % tier
			info_desc.text = "Enhances sheep value. Increases passive power generated from sheep coven by +25%."
			info_cost.text = "Cost: %d Power" % int(cost)
			info_cost.add_theme_color_override("font_color", green_color if game_state.demon_power >= cost else red_color)
			
		"special_sheep":
			var tier = game_state.upgrade_special_sheep_spawn_tier
			var cost = game_state.get_upgrade_cost("special_sheep")
			info_title.text = "Special Sheep (Tier %d)" % tier
			info_desc.text = "Mutates coven herds. Increases spawn rate of special sheep by +15%."
			info_cost.text = "Cost: %d Power" % int(cost)
			info_cost.add_theme_color_override("font_color", green_color if game_state.demon_power >= cost else red_color)
			
		_:
			info_title.text = "COVEN UPGRADES"
			info_desc.text = "Hover over an icon to see coven upgrade details"
			info_cost.text = ""

	queue_redraw()

func _buy_upgrade(upgrade_type: String) -> void:
	if game_state.buy_upgrade(upgrade_type):
		update_ui()

func _buy_building_adept(building_id: String) -> void:
	var target: BuildingData = null
	for b in game_state.buildings:
		if b.id == building_id:
			target = b
			break
	if target and game_state.buy_adept(target):
		update_ui()

func _buy_sheep_pasture_building() -> void:
	var main_scene = get_tree().current_scene
	if not main_scene or not main_scene.has_method("get_first_empty_spot"): return
	
	var spot = main_scene.get_first_empty_spot()
	if not spot: return
	
	var target_building: BuildingData = null
	for b in game_state.buildings:
		if b.id == "sheep_pasture":
			target_building = b
			break
			
	if target_building and game_state.buy_building(target_building):
		spot.build_building(target_building)
		update_ui()

func _draw() -> void:
	if not game_state: return
	
	# Node center relative helper
	var get_node_center = func(node: Control) -> Vector2:
		return tree_root.position + node.position + node.size / 2.0
		
	# Connections definition: [parent_node, child_node]
	var connections = [
		[center_node, pentacle_income],
		[center_node, adept_pentacle],
		[center_node, sheep_building],
		[adept_pentacle, pentacle_adept_eff],
		[sheep_building, adept_sheep],
		[sheep_building, sheep_income],
		[sheep_building, special_sheep],
		[adept_sheep, sheep_adept_eff]
	]
	
	# Draw active lines
	for conn in connections:
		var parent: Control = conn[0]
		var child: Control = conn[1]
		if parent.visible and child.visible:
			var p1 = get_node_center.call(parent)
			var p2 = get_node_center.call(child)
			
			# Golden glow active coven line
			draw_line(p1, p2, Color(0.85, 0.65, 0.15), 4.0)
			draw_circle(p1, 5.0, Color(0.85, 0.65, 0.15))
			draw_circle(p2, 5.0, Color(0.85, 0.65, 0.15))
