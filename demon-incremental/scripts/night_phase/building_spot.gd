# res://scripts/night_phase/building_spot.gd
extends Area2D

signal clicked(spot)

@export var spot_id: String

# The current building built on this spot
var current_building: BuildingData = null
var building_instance: Node2D = null

func _ready() -> void:
	input_pickable = true

func _input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked.emit(self)

func build_building(building_data: BuildingData) -> void:
	current_building = building_data
	
	# Disable picking so it cannot be clicked anymore
	input_pickable = false
	
	# Hide the build spot placeholder visuals
	if has_node("Label"):
		get_node("Label").hide()
	if has_node("BaseLine"):
		get_node("BaseLine").hide()
	
	if building_instance:
		building_instance.queue_free()
		
	building_instance = Node2D.new()
	building_instance.name = "BuildingVisuals"
	if building_data.id == "sheep_pasture":
		building_instance.set_script(load("res://scripts/night_phase/sheep_pasture.gd"))
	add_child(building_instance)
	
	# Draw simple geometric shapes representing the built building
	var poly = Polygon2D.new()
	if building_data.id == "pentacles":
		# Draw a triangle for pentacles
		poly.polygon = PackedVector2Array([Vector2(0, -30), Vector2(-20, 0), Vector2(20, 0)])
		poly.color = Color.DARK_RED
		building_instance.add_child(poly)
	elif building_data.id == "sheep_pasture":
		# Draw a transparent, long rectangle for the fence
		poly.polygon = PackedVector2Array([Vector2(-70, -35), Vector2(-70, 0), Vector2(70, 0), Vector2(70, -35)])
		poly.color = Color(0.5, 0.4, 0.3, 0.35)
		building_instance.add_child(poly)
		
		# Draw a fence border outline
		var border = Line2D.new()
		border.points = PackedVector2Array([Vector2(-70, -35), Vector2(-70, 0), Vector2(70, 0), Vector2(70, -35), Vector2(-70, -35)])
		border.width = 3.0
		border.default_color = Color(0.4, 0.3, 0.2, 0.7)
		building_instance.add_child(border)
	else:
		poly.polygon = PackedVector2Array([Vector2(0, -20), Vector2(-20, -10), Vector2(-10, 10), Vector2(10, 10), Vector2(20, -10)])
		poly.color = Color.GRAY
		building_instance.add_child(poly)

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
		
		# Offset position around the building spot
		adept.position = Vector2(randf_range(-55.0, 55.0), randf_range(15.0, 35.0))
		add_child(adept)
		current_adepts.append(adept)
