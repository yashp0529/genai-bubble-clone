## Menu screen — fully built in code for precise visual control.
extends CanvasLayer

signal start_requested

var _prompt_label: Label
var _blink_t: float = 0.0
var _blink_visible: bool = true

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	# ── Background ──────────────────────────────────────────
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.05, 0.14, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# ── Decorative top bar ──────────────────────────────────
	var top_bar := ColorRect.new()
	top_bar.color = Color(0.07, 0.15, 0.35, 1.0)
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.custom_minimum_size = Vector2(0, 3)
	add_child(top_bar)

	var bottom_bar := ColorRect.new()
	bottom_bar.color = Color(0.07, 0.15, 0.35, 1.0)
	bottom_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_bar.custom_minimum_size = Vector2(0, 3)
	add_child(bottom_bar)

	# ── Center VBox ─────────────────────────────────────────
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.offset_left  = -220.0
	vbox.offset_right =  220.0
	vbox.offset_top   = -130.0
	vbox.offset_bottom = 130.0
	add_child(vbox)

	# Title
	var title := Label.new()
	title.text = "BUBBLE  BOBBLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", Color(0.15, 0.95, 1.0, 1.0))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.5, 0.9, 0.7))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	vbox.add_child(title)

	_add_spacer(vbox, 4)

	var subtitle := Label.new()
	subtitle.text = "~ Ocean Edition ~"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.55, 0.80, 0.95, 1.0))
	vbox.add_child(subtitle)

	_add_spacer(vbox, 28)

	# Controls hint box
	var hint_bg := ColorRect.new()
	hint_bg.color = Color(0.08, 0.12, 0.25, 1.0)
	hint_bg.custom_minimum_size = Vector2(340, 52)
	vbox.add_child(hint_bg)

	var hint := Label.new()
	hint.text = "Move: A / D      Jump: W / ↑      Shoot: SPACE"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.set_anchors_preset(Control.PRESET_FULL_RECT)
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.6, 0.8, 0.9, 1.0))
	hint_bg.add_child(hint)

	_add_spacer(vbox, 20)

	# Objective line
	var obj := Label.new()
	obj.text = "Trap enemies in bubbles — pop them for points!"
	obj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	obj.add_theme_font_size_override("font_size", 11)
	obj.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75, 1.0))
	vbox.add_child(obj)

	_add_spacer(vbox, 22)

	# Blinking start prompt
	_prompt_label = Label.new()
	_prompt_label.text = "▶  Press FIRE / ENTER to Start"
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 14)
	_prompt_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.2, 1.0))
	vbox.add_child(_prompt_label)

func _add_spacer(parent: Control, height: int) -> void:
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, height)
	parent.add_child(sp)

func _process(delta: float) -> void:
	_blink_t += delta
	if _blink_t >= 0.55:
		_blink_t = 0.0
		_blink_visible = not _blink_visible
		_prompt_label.visible = _blink_visible
	if Input.is_action_just_pressed("start") or Input.is_action_just_pressed("fire"):
		start_requested.emit()
