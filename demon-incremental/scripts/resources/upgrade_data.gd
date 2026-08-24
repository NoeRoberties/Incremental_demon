# res://scripts/resources/upgrade_data.gd
class_name UpgradeData
extends Resource

@export var id: String
@export var display_name: String
@export var description: String
@export var cost: float = 50.0
@export var currency_type: String = "demon_power" # "demon_power" or "blood"
@export var is_purchased: bool = false
@export var prerequisite_upgrade: UpgradeData # For the skill tree hierarchy
