# res://scripts/night_phase/altar_pentacle.gd
extends Area2D

signal clicked

var current_building: BuildingData = null

func _ready() -> void:
	input_pickable = true
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		# Search and store the pentacles building data
		for b in game_state.buildings:
			if b.id == "pentacles":
				current_building = b
				break

func _input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked.emit()

func sync_adepts(target_count: int) -> void:
	if not current_building:
		# Remove all physical adepts
		for child in get_children():
			if child.name.begins_with("Adept_"):
				child.queue_free()
		return
		
	# Find current physical adepts
	var current_adepts = []
	for child in get_children():
		if child.name.begins_with("Adept_"):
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
		adept.set_meta("building_id", current_building.id)
		
		var sprite = Sprite2D.new()
		sprite.name = "Sprite"
		sprite.texture = load("res://icon.svg")
		sprite.scale = Vector2(0.15, 0.15)
		# Hooded cultist dark purple tint
		sprite.self_modulate = Color(0.25, 0.15, 0.35)
		adept.add_child(sprite)
		
		# Offset position around the Pentacle Altar
		adept.position = Vector2(randf_range(-55.0, 55.0), randf_range(15.0, 35.0))
		add_child(adept)
		current_adepts.append(adept)
