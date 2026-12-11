class_name UITheme
extends RefCounted

const COL_WOOD_DARK := Color(0.16, 0.09, 0.05, 0.96)
const COL_WOOD_MID := Color(0.28, 0.16, 0.09, 0.96)
const COL_WOOD_LIGHT := Color(0.40, 0.24, 0.14, 1.0)
const COL_BRASS := Color(0.83, 0.65, 0.28, 1.0)
const COL_BRASS_BRIGHT := Color(0.98, 0.83, 0.42, 1.0)
const COL_BRASS_DARK := Color(0.50, 0.36, 0.14, 1.0)
const COL_IVORY := Color(0.97, 0.93, 0.84, 1.0)
const COL_CREAM_TEXT := Color(0.97, 0.92, 0.82, 1.0)
const COL_DARK_TEXT := Color(0.16, 0.08, 0.03, 1.0)


static func make_wood_panel_style(border_color: Color = COL_BRASS, radius: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.15, 0.08, 0.04, 0.94)
	sb.border_color = border_color
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 4)
	return sb


static func style_button(btn: Button, primary: bool = false, font_size: int = 22) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_size_override("font_size", font_size)

	var normal := StyleBoxFlat.new()
	normal.set_corner_radius_all(10)
	normal.set_border_width_all(3)
	normal.content_margin_left = 22
	normal.content_margin_right = 22
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	normal.shadow_color = Color(0, 0, 0, 0.55)
	normal.shadow_size = 8
	normal.shadow_offset = Vector2(0, 4)

	if primary:
		normal.bg_color = Color(0.84, 0.65, 0.27, 1.0)
		normal.border_color = COL_BRASS_BRIGHT
		btn.add_theme_color_override("font_color", COL_DARK_TEXT)
		btn.add_theme_color_override("font_hover_color", COL_DARK_TEXT)
		btn.add_theme_color_override("font_pressed_color", COL_DARK_TEXT)
	else:
		normal.bg_color = Color(0.22, 0.11, 0.06, 0.96)
		normal.border_color = COL_BRASS
		btn.add_theme_color_override("font_color", COL_CREAM_TEXT)
		btn.add_theme_color_override("font_hover_color", COL_BRASS_BRIGHT)
		btn.add_theme_color_override("font_pressed_color", COL_IVORY)

	var hover := normal.duplicate()
	hover.bg_color = normal.bg_color.lightened(0.12)
	hover.border_color = COL_BRASS_BRIGHT

	var pressed := normal.duplicate()
	pressed.bg_color = normal.bg_color.darkened(0.15)
	pressed.shadow_size = 2

	var disabled := normal.duplicate()
	disabled.bg_color = Color(0.16, 0.09, 0.05, 0.6)
	disabled.border_color = Color(0.45, 0.34, 0.16, 0.5)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)


static func style_plaque_button(btn: Button, primary: bool = false, font_size: int = 24) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_size_override("font_size", font_size)

	var tex_normal_path := "res://assets/textures/btn_gold.png" if primary else "res://assets/textures/btn_wood.png"
	var tex_pressed_path := "res://assets/textures/btn_gold_pressed.png" if primary else "res://assets/textures/btn_wood_pressed.png"

	var normal := StyleBoxTexture.new()
	normal.texture = load(tex_normal_path)
	normal.content_margin_left = 48
	normal.content_margin_right = 48
	normal.content_margin_top = 12
	normal.content_margin_bottom = 12

	var hover := normal.duplicate()
	hover.modulate_color = Color(1.12, 1.08, 1.02, 1.0)

	var pressed := normal.duplicate()
	pressed.texture = load(tex_pressed_path)

	if primary:
		btn.add_theme_color_override("font_color", COL_DARK_TEXT)
		btn.add_theme_color_override("font_hover_color", COL_DARK_TEXT)
		btn.add_theme_color_override("font_pressed_color", COL_DARK_TEXT)
		btn.add_theme_color_override("font_outline_color", Color(1.0, 0.90, 0.58, 0.5))
		btn.add_theme_constant_override("outline_size", 1)
	else:
		btn.add_theme_color_override("font_color", COL_CREAM_TEXT)
		btn.add_theme_color_override("font_hover_color", COL_BRASS_BRIGHT)
		btn.add_theme_color_override("font_pressed_color", COL_IVORY)
		btn.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.01, 0.9))
		btn.add_theme_constant_override("outline_size", 2)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", normal.duplicate())


static func style_circle_button(btn: Button, font_size: int = 20) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_size_override("font_size", font_size)

	var normal := StyleBoxTexture.new()
	normal.texture = load("res://assets/textures/btn_circle_normal.png")
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10

	var hover := normal.duplicate()
	hover.modulate_color = Color(1.12, 1.08, 1.02, 1.0)

	var pressed := normal.duplicate()
	pressed.texture = load("res://assets/textures/btn_circle_pressed.png")

	var disabled := normal.duplicate()
	disabled.modulate_color = Color(0.65, 0.65, 0.65, 0.7)

	btn.add_theme_color_override("font_color", COL_BRASS_BRIGHT)
	btn.add_theme_color_override("font_hover_color", COL_IVORY)
	btn.add_theme_color_override("font_pressed_color", COL_IVORY)
	btn.add_theme_color_override("font_disabled_color", Color(0.6, 0.5, 0.35, 0.5))
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)


static func style_pill_button(btn: Button, font_size: int = 17) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_size_override("font_size", font_size)

	var normal := StyleBoxTexture.new()
	normal.texture = load("res://assets/textures/btn_pill_normal.png")
	normal.content_margin_left = 20
	normal.content_margin_right = 20
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8

	var hover := normal.duplicate()
	hover.modulate_color = Color(1.12, 1.08, 1.02, 1.0)

	var pressed := normal.duplicate()
	pressed.texture = load("res://assets/textures/btn_pill_pressed.png")

	btn.add_theme_color_override("font_color", COL_CREAM_TEXT)
	btn.add_theme_color_override("font_hover_color", COL_BRASS_BRIGHT)
	btn.add_theme_color_override("font_pressed_color", COL_IVORY)
	btn.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.01, 0.9))
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", normal.duplicate())


static func apply_safe_area(margin: MarginContainer, base_pad: int = 16) -> void:
	var safe := DisplayServer.get_display_safe_area()
	var win_size := DisplayServer.window_get_size()
	if win_size.x <= 0 or win_size.y <= 0:
		return
	var left: int = maxi(base_pad, safe.position.x)
	var top: int = maxi(base_pad, safe.position.y)
	var right: int = maxi(base_pad, win_size.x - (safe.position.x + safe.size.x))
	var bottom: int = maxi(base_pad, win_size.y - (safe.position.y + safe.size.y))
	margin.add_theme_constant_override("margin_left", left)
	margin.add_theme_constant_override("margin_top", top)
	margin.add_theme_constant_override("margin_right", right)
	margin.add_theme_constant_override("margin_bottom", bottom)
