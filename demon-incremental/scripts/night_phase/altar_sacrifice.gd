# res://scripts/night_phase/altar_sacrifice.gd
extends Area2D

signal clicked_finger_sacrifice

# Blood yields for sacrifices
@export var base_sheep_blood_yield: float = 50.0
@export var rare_sheep_multiplier: float = 2.5
@export var base_animal_blood_yield: float = 25.0
@export var finger_blood_yield: float = 500.0

@onready var game_state = get_node("/root/GameState")

func _ready() -> void:
	input_pickable = true
	area_entered.connect(_on_area_entered)

func _input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked_finger_sacrifice.emit()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("sacrifices"):
		var is_rare = area.get("is_rare") if "is_rare" in area else false
		var is_wild = area.get("is_wild") if "is_wild" in area else false
		
		if is_wild:
			game_state.blood += base_animal_blood_yield
		else:
			var multiplier = 2.5 if is_rare else 1.0
			game_state.blood += base_sheep_blood_yield * multiplier
			
		# Free the sacrifice node
		area.queue_free()

func sacrifice_finger() -> void:
	if game_state.fingers_count > 0:
		game_state.fingers_count -= 1
		game_state.blood += finger_blood_yield
