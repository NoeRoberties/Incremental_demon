# res://scripts/night_phase/sacrifice_altar.gd
extends Area2D

# Blood yields for sacrifices
@export var base_sheep_blood_yield: float = 50.0
@export var rare_sheep_multiplier: float = 2.5
@export var base_animal_blood_yield: float = 25.0
@export var finger_blood_yield: float = 500.0

func sacrifice_sheep(is_rare: bool) -> void:
	var yield_amount = base_sheep_blood_yield
	if is_rare:
		yield_amount *= rare_sheep_multiplier
	GameState.blood += yield_amount

func sacrifice_wild_animal() -> void:
	GameState.blood += base_animal_blood_yield

func sacrifice_finger() -> void:
	if GameState.fingers_count > 0:
		GameState.fingers_count -= 1
		GameState.blood += finger_blood_yield
