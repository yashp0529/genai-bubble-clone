## Game Over screen — fully built in code for a polished look.
extends CanvasLayer

signal restart_requested

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	# Dark semi-transparent overlay
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.02, 0.10, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Centred panel
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left  = -200.0
	panel.offset_right =  200.0
	panel.offset_top   = -130.0
	panel.offset_bottom = 130.0
	add_child(panel)

	var style := StyleBoxFlat.new()
	style.bg_color        = Color(0.08, 0.05, 0.20, 1.0)
	style.border_color    = Color(0.25, 0.10, 0.55, 1.0)
	style.border_width_left   = 2
	style.border_width_right  = 2
	style.border_width_top    = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left     = 8
	style.corner_radius_top_right    = 8
	style.corner_radius_bottom_left  = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left   = 20.0
	style.content_margin_right  = 20.0
	style.content_margin_top    = 20.0
	style.content_margin_bottom = 20.0
	panel.add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	# "GAME OVER" title
	var title := Label.new()
	title.text = "GAME  OVER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(1.0, 0.22, 0.22, 1.0))
	title.add_theme_color_override("font_shadow_color", Color(0.6, 0.0, 0.0, 0.8))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	vbox.add_child(title)

	_spacer(vbox, 6)

	# Divider line
	var line := ColorRect.new()
	line.color = Color(0.35, 0.15, 0.60, 1.0)
	line.custom_minimum_size = Vector2(300, 2)
	vbox.add_child(line)

	_spacer(vbox, 14)

	# Score
	var score_label := Label.new()
	score_label.text = "Score     %d" % GameManager.score
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 18)
	score_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.30, 1.0))
	vbox.add_child(score_label)

	_spacer(vbox, 6)

	# High score
	var best_label := Label.new()
	best_label.text = "Best       %d" % GameManager.high_score
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best_label.add_theme_font_size_override("font_size", 14)
	var best_color := Color(0.35, 1.0, 0.55, 1.0) if GameManager.score >= GameManager.high_score else Color(0.70, 0.80, 0.70, 1.0)
	best_label.add_theme_color_override("font_color", best_color)
	vbox.add_child(best_label)

	# "NEW BEST!" badge
	if GameManager.score > 0 and GameManager.score >= GameManager.high_score:
		_spacer(vbox, 4)
		var badge := Label.new()
		badge.text = "★  NEW BEST!  ★"
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.add_theme_font_size_override("font_size", 12)
		badge.add_theme_color_override("font_color", Color(1.0, 0.8, 0.0, 1.0))
		vbox.add_child(badge)

	_spacer(vbox, 18)

	# Divider line
	var line2 := ColorRect.new()
	line2.color = Color(0.35, 0.15, 0.60, 1.0)
	line2.custom_minimum_size = Vector2(300, 2)
	vbox.add_child(line2)

	_spacer(vbox, 14)

	# Restart prompt
	var prompt := Label.new()
	prompt.text = "Press  R / ENTER  to Restart"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 12)
	prompt.add_theme_color_override("font_color", Color(0.70, 0.85, 1.0, 1.0))
	vbox.add_child(prompt)

func _spacer(parent: Control, h: int) -> void:
	var s := Control.new()
	s.custom_minimum_size = Vector2(0, h)
	parent.add_child(s)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart") or Input.is_action_just_pressed("start"):
		restart_requested.emit()
