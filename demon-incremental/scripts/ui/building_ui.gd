# res://scripts/ui/building_ui.gd
class_name BuildingUI
extends Control

@export var building_data: BuildingData

# UI Node paths (can be configured in inspector)
@export var name_label_path: NodePath
@export var cost_label_path: NodePath
@export var buy_button_path: NodePath

var name_label: Label
var cost_label: Label
var buy_button: Button

func _ready() -> void:
	if name_label_path:
		name_label = get_node(name_label_path) as Label
	if cost_label_path:
		cost_label = get_node(cost_label_path) as Label
	if buy_button_path:
		buy_button = get_node(buy_button_path) as Button
		buy_button.pressed.connect(_on_buy_button_pressed)
		
	_update_ui()

func _on_buy_button_pressed() -> void:
	if building_data and GameState.buy_building(building_data):
		_update_ui()

func _update_ui() -> void:
	if not building_data:
		return
		
	if name_label:
		name_label.text = "%s (x%d)" % [building_data.display_name, building_data.count]
	if cost_label:
		cost_label.text = "Cost: %.0f" % building_data.get_current_cost()
