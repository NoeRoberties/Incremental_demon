# res://Cave/cave_scene.gd
extends Node2D

@onready var demon_power_label: Label = $HUD/TopBar/HBox/PowerLabel
@onready var blood_label: Label = $HUD/TopBar/HBox/BloodLabel
@onready var phase_label: Label = $HUD/TopBar/HBox/PhaseLabel
@onready var timer_progress: ProgressBar = $HUD/TopBar/HBox/TimerProgress
@onready var start_night_button: Button = $HUD/TopBar/HBox/StartNightButton
@onready var demon_progress_bar: ProgressBar = $HUD/TopBar/HBox/DemonProgressBar
@onready var demon_phase_label: Label = $HUD/TopBar/HBox/DemonPhaseLabel

# Popups
@onready var build_menu: Panel = $HUD/BuildMenu
@onready var finger_menu: Panel = $HUD/FingerMenu
@onready var drawing_menu: Panel = $HUD/DrawingMenu
@onready var skill_tree_menu: Panel = $HUD/SkillTreeMenu

# Build options buttons
@onready var build_pentacles_btn: Button = $HUD/BuildMenu/VBox/BuildPentaclesButton
@onready var build_sheep_btn: Button = $HUD/BuildMenu/VBox/BuildSheepButton
@onready var close_build_btn: Button = $HUD/BuildMenu/VBox/CloseBuildButton

# Finger sacrifice buttons
@onready var sacrifice_finger_btn: Button = $HUD/FingerMenu/VBox/SacrificeFingerButton
@onready var close_finger_btn: Button = $HUD/FingerMenu/VBox/CloseFingerButton
@onready var finger_warning_label: Label = $HUD/FingerMenu/VBox/WarningLabel

# Drawing canvas overlay buttons
@onready var close_drawing_btn: Button = $HUD/DrawingMenu/CloseDrawingButton

# Track currently selected building spot
var active_spot: Area2D = null
var spots: Array[Area2D] = []

# Resolve GameState dynamically at runtime
var game_state: Node = null

func _ready() -> void:
	game_state = get_node("/root/GameState")
	
	# Connect GameState signals
	game_state.currency_changed.connect(_on_currency_changed)
	game_state.phase_changed.connect(_on_phase_changed)
	game_state.night_timer_updated.connect(_on_night_timer_updated)
	game_state.fingers_changed.connect(_on_fingers_changed)
	game_state.demon_phase_progressed.connect(_on_demon_phase_progressed)
	
	# Connect UI buttons
	start_night_button.pressed.connect(_on_start_night_pressed)
	
	build_pentacles_btn.pressed.connect(func(): _on_build_selected("pentacles"))
	build_sheep_btn.pressed.connect(func(): _on_build_selected("sheep_pasture"))
	close_build_btn.pressed.connect(func(): build_menu.hide())
	
	sacrifice_finger_btn.pressed.connect(_on_sacrifice_finger_pressed)
	close_finger_btn.pressed.connect(func(): finger_menu.hide())
	
	close_drawing_btn.pressed.connect(func(): drawing_menu.hide())
	
	# Connect visibility changes to automatically update menu open state
	build_menu.visibility_changed.connect(_update_menu_open_state)
	finger_menu.visibility_changed.connect(_update_menu_open_state)
	drawing_menu.visibility_changed.connect(_update_menu_open_state)
	skill_tree_menu.visibility_changed.connect(_update_menu_open_state)
	
	# Connect World Nodes
	$PentacleAltar.clicked.connect(_on_pentacle_altar_clicked)
	$SacrificeAltar.clicked_finger_sacrifice.connect(_on_sacrifice_altar_clicked)
			
	# Instantiating 10 building spots programmatically under the BuildingSpots container
	var spots_container = get_node_or_null("BuildingSpots")
	if not spots_container:
		spots_container = Node2D.new()
		spots_container.name = "BuildingSpots"
		add_child(spots_container)
		
	print("[DEBUG] BuildingSpots container found: ", spots_container)
	if spots_container:
		for i in range(10):
			var spot = load("res://building_spot.tscn").instantiate()
			spot.name = "Spot_" + str(i)
			spot.position = Vector2((i - 4.5) * 300.0, 450)
			spot.clicked.connect(_on_building_spot_clicked)
			spots_container.add_child(spot)
			spots.append(spot)
			print("[DEBUG] Programmatically spawned spot: ", spot.name, " at position: ", spot.position)
		
	# Initial UI update
	_update_labels()
	_on_phase_changed("NIGHT" if game_state.current_phase == game_state.GamePhase.NIGHT else "DAY")

func _update_labels() -> void:
	if not game_state: return
	demon_power_label.text = "Power: %.1f" % game_state.demon_power
	blood_label.text = "Blood: %.1f" % game_state.blood
	
func _on_currency_changed(type: String, amount: float) -> void:
	_update_labels()

func _on_phase_changed(phase_name: String) -> void:
	phase_label.text = "Phase: " + phase_name
	if phase_name == "DAY":
		start_night_button.show()
		timer_progress.hide()
		# Kick the player out of any open panels when day starts
		drawing_menu.hide()
		finger_menu.hide()
		build_menu.hide()
		skill_tree_menu.show()
	else:
		start_night_button.hide()
		timer_progress.show()
		build_menu.hide()
		finger_menu.hide()
		skill_tree_menu.hide()
		
	for spot in spots:
		spot.show()

func _on_night_timer_updated(time_left: float, total_duration: float) -> void:
	timer_progress.max_value = total_duration
	timer_progress.value = time_left

func _on_fingers_changed(count: int) -> void:
	finger_warning_label.text = "Fingers Left: %d" % count
	if count == 1:
		finger_warning_label.text += ", mandatory to draw"

func _on_start_night_pressed() -> void:
	game_state.start_night()

func _on_building_spot_clicked(spot: Area2D) -> void:
	if game_state.is_menu_open: return
	if game_state.current_phase == game_state.GamePhase.DAY:
		active_spot = spot
		if spot.current_building == null:
			build_menu.show()
		else:
			print("Already built: ", spot.current_building.display_name)

func _on_build_selected(building_id: String) -> void:
	if not active_spot: return
	
	var target_building: BuildingData = null
	for b in game_state.buildings:
		if b.id == building_id:
			target_building = b
			break
			
	if target_building:
		if game_state.buy_building(target_building):
			active_spot.build_building(target_building)
			build_menu.hide()
		else:
			print("Not enough power to build!")

func _on_pentacle_altar_clicked() -> void:
	if game_state.is_menu_open: return
	if game_state.current_phase == game_state.GamePhase.NIGHT:
		drawing_menu.show()

func _on_sacrifice_altar_clicked() -> void:
	if game_state.is_menu_open: return
	if game_state.current_phase == game_state.GamePhase.NIGHT:
		_on_fingers_changed(game_state.fingers_count)
		finger_menu.show()

func _on_sacrifice_finger_pressed() -> void:
	if game_state.fingers_count > 1:
		$SacrificeAltar.sacrifice_finger()
		finger_menu.hide()

func _on_demon_phase_progressed(current_phase: int, progress_ratio: float) -> void:
	demon_progress_bar.max_value = 100.0
	demon_progress_bar.value = progress_ratio * 100.0
	demon_phase_label.text = "Demon Evolving (Phase %d):" % current_phase

func _update_menu_open_state() -> void:
	if game_state:
		game_state.is_menu_open = build_menu.visible or finger_menu.visible or drawing_menu.visible or skill_tree_menu.visible

func get_first_empty_spot() -> Area2D:
	for spot in spots:
		if spot.current_building == null:
			return spot
	return null

func _process(delta: float) -> void:
	_update_labels()
	_update_adepts()

func _update_adepts() -> void:
	if not game_state: return
	
	# 1. Update Pentacle Adepts (distributed on Altar and built spots)
	var pentacle_spots = [$PentacleAltar]
	for spot in spots:
		if spot.current_building and spot.current_building.id == "pentacles":
			pentacle_spots.append(spot)
		else:
			if not spot.current_building or spot.current_building.id != "pentacles":
				spot.sync_adepts(0)
				
	var b_pentacles = null
	for b in game_state.buildings:
		if b.id == "pentacles":
			b_pentacles = b
			break
			
	if b_pentacles:
		var total_p_adepts = b_pentacles.adept_count
		for i in range(pentacle_spots.size()):
			var spot = pentacle_spots[i]
			var target_count = total_p_adepts / pentacle_spots.size()
			if i < total_p_adepts % pentacle_spots.size():
				target_count += 1
			spot.sync_adepts(target_count)
			
	# 2. Update Sheep Adepts (placed in center of cave below floor, spreading out)
	var b_sheep = null
	for b in game_state.buildings:
		if b.id == "sheep_pasture":
			b_sheep = b
			break
			
	if b_sheep:
		var total_s_adepts = b_sheep.adept_count
		_sync_central_sheep_adepts(total_s_adepts)

func _sync_central_sheep_adepts(target_count: int) -> void:
	# Check if container node "SheepAdepts" exists, if not create it
	var container = get_node_or_null("SheepAdepts")
	if not container:
		container = Node2D.new()
		container.name = "SheepAdepts"
		add_child(container)
		
	var current_adepts = []
	for child in container.get_children():
		current_adepts.append(child)
		
	# Remove excess
	while current_adepts.size() > target_count:
		var a = current_adepts.pop_back()
		a.queue_free()
		
	# Spawn missing
	while current_adepts.size() < target_count:
		var adept = Node2D.new()
		adept.name = "Adept_" + str(current_adepts.size())
		adept.set_script(load("res://scripts/night_phase/adept.gd"))
		adept.set_meta("building_id", "sheep_pasture")
		
		var sprite = Sprite2D.new()
		sprite.name = "Sprite"
		sprite.texture = load("res://icon.svg")
		sprite.scale = Vector2(0.15, 0.15)
		# Hooded cultist dark purple tint
		sprite.self_modulate = Color(0.25, 0.15, 0.35)
		adept.add_child(sprite)
		
		container.add_child(adept)
		current_adepts.append(adept)
		
	# Distribute positions (horizontal line below floor, centered at x=0)
	var N = current_adepts.size()
	for i in range(N):
		var adept = current_adepts[i]
		var target_x = (i - (N - 1) / 2.0) * 25.0
		# Place them at y=525 (which is 75px below ground line y=450)
		adept.position = Vector2(target_x, 525)
		adept.set_meta("adept_index", i)
