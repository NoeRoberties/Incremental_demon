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
	add_child(building_instance)
	
	# Draw simple geometric shapes representing the built building
	var poly = Polygon2D.new()
	if building_data.id == "pentacles":
		# Draw a triangle for pentacles
		poly.polygon = PackedVector2Array([Vector2(0, -30), Vector2(-20, 0), Vector2(20, 0)])
		poly.color = Color.DARK_RED
	elif building_data.id == "sheep_pasture":
		# Draw a square for sheep pasture
		poly.polygon = PackedVector2Array([Vector2(-25, -25), Vector2(-25, 0), Vector2(25, 0), Vector2(25, -25)])
		poly.color = Color.DARK_GREEN
	else:
		poly.polygon = PackedVector2Array([Vector2(0, -20), Vector2(-20, -10), Vector2(-10, 10), Vector2(10, 10), Vector2(20, -10)])
		poly.color = Color.GRAY
		
	building_instance.add_child(poly)
