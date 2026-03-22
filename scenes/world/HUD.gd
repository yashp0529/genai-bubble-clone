## HUD — professional styled heads-up display built entirely in code.
## Score panel in top-left, lives in top-right, wave banner in centre.
extends CanvasLayer

const HEART_TEX := preload("res://assets_ai/processed/ui_heart.png")

var _score_val_label: Label
var _lives_row: HBoxContainer
var _heart_nodes: Array[TextureRect] = []
var _wave_label: Label
var _wave_timer: float = 0.0

func _ready() -> void:
	_build_hud()
	GameManager.score_changed.connect(_on_score)
	GameManager.lives_changed.connect(_on_lives)

# ── Build ────────────────────────────────────────────────────────────────────

func _build_hud() -> void:
	# ── Score panel (top-left) ──────────────────────────────
	var score_bg := PanelContainer.new()
	score_bg.set_anchors_preset(Control.PRESET_TOP_LEFT)
	score_bg.offset_left  = 8
	score_bg.offset_top   = 8
	score_bg.offset_right = 160
	score_bg.offset_bottom= 38
	score_bg.add_theme_stylebox_override("panel", _make_panel(Color(0.04, 0.04, 0.15, 0.85), Color(0.2, 0.5, 0.9, 0.9)))
	add_child(score_bg)

	var score_hbox := HBoxContainer.new()
	score_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	score_bg.add_child(score_hbox)

	var score_icon := Label.new()
	score_icon.text = "★ "
	score_icon.add_theme_font_size_override("font_size", 13)
	score_icon.add_theme_color_override("font_color", Color(1.0, 0.85, 0.1))
	score_hbox.add_child(score_icon)

	_score_val_label = Label.new()
	_score_val_label.text = "0"
	_score_val_label.add_theme_font_size_override("font_size", 14)
	_score_val_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.6))
	score_hbox.add_child(_score_val_label)

	# ── Lives panel (top-right) ──────────────────────────────
	var lives_bg := PanelContainer.new()
	lives_bg.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	lives_bg.offset_left  = -108
	lives_bg.offset_top   = 8
	lives_bg.offset_right = -8
	lives_bg.offset_bottom= 38
	lives_bg.add_theme_stylebox_override("panel", _make_panel(Color(0.15, 0.03, 0.03, 0.85), Color(0.9, 0.2, 0.2, 0.9)))
	add_child(lives_bg)

	_lives_row = HBoxContainer.new()
	_lives_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_lives_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lives_row.add_theme_constant_override("separation", 4)
	lives_bg.add_child(_lives_row)

	_rebuild_hearts(GameManager.lives)

	# ── Wave / level clear popup (centre, hidden by default) ──
	var wave_popup := PanelContainer.new()
	wave_popup.name = "WaveClearPopup"
	wave_popup.set_anchors_preset(Control.PRESET_CENTER)
	wave_popup.offset_left  = -175.0
	wave_popup.offset_right =  175.0
	wave_popup.offset_top   = -40.0
	wave_popup.offset_bottom =  40.0
	wave_popup.modulate.a   = 0.0
	var wave_style := StyleBoxFlat.new()
	wave_style.bg_color = Color(0.04, 0.15, 0.06, 0.92)
	wave_style.border_color = Color(0.2, 0.9, 0.4, 1.0)
	wave_style.border_width_left = 2; wave_style.border_width_right = 2
	wave_style.border_width_top  = 2; wave_style.border_width_bottom = 2
	wave_style.corner_radius_top_left     = 8; wave_style.corner_radius_top_right    = 8
	wave_style.corner_radius_bottom_left  = 8; wave_style.corner_radius_bottom_right = 8
	wave_style.content_margin_left   = 16.0; wave_style.content_margin_right  = 16.0
	wave_style.content_margin_top    = 10.0; wave_style.content_margin_bottom = 10.0
	wave_popup.add_theme_stylebox_override("panel", wave_style)
	add_child(wave_popup)

	var wave_vbox := VBoxContainer.new()
	wave_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	wave_popup.add_child(wave_vbox)

	_wave_label = Label.new()
	_wave_label.text = "★  WAVE CLEAR!  ★"
	_wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wave_label.add_theme_font_size_override("font_size", 17)
	_wave_label.add_theme_color_override("font_color", Color(0.25, 1.0, 0.5, 1.0))
	_wave_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_wave_label.add_theme_constant_override("shadow_offset_x", 1)
	_wave_label.add_theme_constant_override("shadow_offset_y", 1)
	wave_vbox.add_child(_wave_label)

	var wave_sub := Label.new()
	wave_sub.name = "WaveSub"
	wave_sub.text = "+500  BONUS"
	wave_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wave_sub.add_theme_font_size_override("font_size", 12)
	wave_sub.add_theme_color_override("font_color", Color(0.9, 1.0, 0.5, 1.0))
	wave_vbox.add_child(wave_sub)

# ── Helpers ──────────────────────────────────────────────────────────────────

func _make_panel(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left   = 1
	s.border_width_right  = 1
	s.border_width_top    = 1
	s.border_width_bottom = 1
	s.corner_radius_top_left     = 5
	s.corner_radius_top_right    = 5
	s.corner_radius_bottom_left  = 5
	s.corner_radius_bottom_right = 5
	s.content_margin_left   = 8.0
	s.content_margin_right  = 8.0
	s.content_margin_top    = 4.0
	s.content_margin_bottom = 4.0
	return s

func _rebuild_hearts(count: int) -> void:
	for n in _heart_nodes: n.queue_free()
	_heart_nodes.clear()
	for _i in range(maxi(count, 0)):
		var tr := TextureRect.new()
		tr.texture = HEART_TEX
		tr.custom_minimum_size = Vector2(20, 20)
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_lives_row.add_child(tr)
		_heart_nodes.append(tr)

# ── Signal handlers ──────────────────────────────────────────────────────────

func _on_score(val: int) -> void:
	_score_val_label.text = str(val)

func _on_lives(val: int) -> void:
	_rebuild_hearts(val)

# ── Wave clear banner (called from Level01) ──────────────────────────────────

func show_wave_clear() -> void:
	var popup := get_node_or_null("WaveClearPopup")
	if popup:
		popup.modulate.a = 1.0
	_wave_timer = 2.5

func _process(delta: float) -> void:
	if _wave_timer > 0.0:
		_wave_timer -= delta
		var popup := get_node_or_null("WaveClearPopup")
		if popup:
			# Fade out in the last 0.5 s
			if _wave_timer < 0.5:
				popup.modulate.a = _wave_timer / 0.5
			else:
				popup.modulate.a = 1.0
		if _wave_timer <= 0.0:
			if popup:
				popup.modulate.a = 0.0
