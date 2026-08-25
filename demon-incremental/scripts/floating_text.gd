# res://scripts/floating_text.gd
extends Label

static func create(parent: Node, text_content: String, pos: Vector2, color: Color = Color.WHITE, is_global: bool = false) -> Label:
	var ft = load("res://scripts/floating_text.gd").new()
	ft.text = text_content
	
	# Configure high-visibility label settings
	var settings = LabelSettings.new()
	settings.font_size = 18
	settings.font_color = color
	settings.outline_size = 5
	settings.outline_color = Color.BLACK
	ft.label_settings = settings
	
	# Center aligned within its bounds
	ft.custom_minimum_size = Vector2(200, 30)
	ft.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ft.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	parent.add_child(ft)
	
	# Position center offset
	var start_pos = pos - Vector2(randi() % 100, randi() % 30)
	if is_global:
		ft.global_position = start_pos
	else:
		ft.position = start_pos
		
	# Setup visual animation
	var tween = ft.create_tween()
	tween.set_parallel(true)
	var target_pos = ft.position + Vector2.UP * 50.0
	tween.tween_property(ft, "position", target_pos, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(ft, "modulate:a", 0.0, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(ft.queue_free)
	
	return ft
