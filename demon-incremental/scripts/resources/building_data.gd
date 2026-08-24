# res://scripts/resources/building_data.gd
class_name BuildingData
extends Resource

@export var id: String
@export var display_name: String
@export var base_cost: float = 10.0
@export var cost_multiplier: float = 1.15

# Passive Generation
@export var base_power_income: float = 1.0
@export var count: int = 0

# Adept details
@export var adept_count: int = 0
@export var base_adept_cost: float = 15.0
@export var adept_efficiency: float = 1.0 # Multiplier for adept output

func get_current_cost() -> float:
	return base_cost * pow(cost_multiplier, count)

func get_adept_cost() -> float:
	return base_adept_cost * pow(1.2, adept_count)

func get_passive_income() -> float:
	return base_power_income * adept_count * adept_efficiency
