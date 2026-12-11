class_name PitWidget
extends Control

signal pit_tapped(pit_index: int)

var pit_index: int = 0
var seed_count: int = 5
var is_closed: bool = false
var is_interactable: bool = false
var is_highlighted: bool = false
var is_hinted: bool = false
var is_hovered: bool = false
var badge_on_top: bool = false

var _pulse_time: float = 0.0
var _seed_offsets: Array[Vector2] = []
var _seed_angles: Array[float] = []


func _ready() -> void:
	custom_minimum_size = Vector2(96, 96)
	size = Vector2(96, 96)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_precompute_seed_layout()


func _precompute_seed_layout() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1000 + pit_index * 73
	_seed_offsets.clear()
	_seed_angles.clear()
	for i in range(28):
		var angle := rng.randf_range(0.0, TAU)
		var dist := rng.randf_range(4.0, 22.0) if i > 0 else 0.0
		_seed_offsets.append(Vector2(cos(angle), sin(angle)) * dist)
		_seed_angles.append(rng.randf_range(-1.2, 1.2))


func set_state(count: int, interactable: bool, highlighted: bool = false, hinted: bool = false, closed: bool = false) -> void:
	seed_count = count
	is_closed = closed
	is_interactable = interactable and not closed
	is_highlighted = highlighted
	is_hinted = hinted
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if is_interactable else Control.CURSOR_ARROW
	queue_redraw()


func _process(delta: float) -> void:
	if is_highlighted or is_hinted or (is_interactable and is_hovered):
		_pulse_time += delta * 4.5
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not is_interactable:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pit_tapped.emit(pit_index)
		accept_event()
	elif event is InputEventScreenTouch and event.pressed:
		pit_tapped.emit(pit_index)
		accept_event()


func _on_mouse_entered() -> void:
	is_hovered = true
	queue_redraw()


func _on_mouse_exited() -> void:
	is_hovered = false
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := 46.5
	var font := ThemeDB.fallback_font

	if is_closed:
		# Kattai (burnt / locked pit) dark overlay + X lock emblem
		draw_circle(center, radius - 2.0, Color(0.05, 0.02, 0.01, 0.72))
		var d := 16.0
		var lock_col := Color(0.92, 0.42, 0.36, 0.55)
		draw_line(center + Vector2(-d, -d), center + Vector2(d, d), lock_col, 2.5, true)
		draw_line(center + Vector2(d, -d), center + Vector2(-d, d), lock_col, 2.5, true)

		var badge_y := -12.0 if badge_on_top else size.y + 10.0
		var badge_pos := Vector2(center.x, badge_y)
		var k_txt := "KATTAI"
		var k_sz := font.get_string_size(k_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 11)
		draw_rect(Rect2(badge_pos - Vector2(28, 10), Vector2(56, 20)), Color(0.18, 0.06, 0.04, 0.92), true)
		draw_string(font, badge_pos + Vector2(-k_sz.x * 0.5, k_sz.y * 0.32), k_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.96, 0.65, 0.60, 0.9))
		return

	# Subtle warm glow or active ring over the real carved wooden pit
	if is_highlighted or is_hinted or (is_interactable and is_hovered):
		var pulse := 0.72 + 0.28 * sin(_pulse_time)
		var ring_col := Color(1.0, 0.85, 0.36, pulse) if not is_hinted else Color(0.45, 0.96, 0.55, pulse)
		draw_arc(center, radius + 3.0, 0.0, TAU, 48, Color(ring_col.r, ring_col.g, ring_col.b, pulse * 0.28), 8.0, true)
		draw_arc(center, radius, 0.0, TAU, 48, ring_col, 3.2, true)
	elif is_interactable:
		draw_arc(center, radius, 0.0, TAU, 40, Color(0.95, 0.78, 0.35, 0.35), 1.6, true)

	# Draw seeds inside the carved wooden pit
	var style := GameState.seed_style if has_node("/root/GameState") else "cowrie"
	var is_cowrie := (style != "tamarind")
	var visible_seeds := mini(seed_count, 18)
	for i in range(visible_seeds):
		var pos := center + _seed_offsets[i]
		var rot := _seed_angles[i]
		_draw_seed(pos, rot, is_cowrie)

	# Draw circular brass-rimmed count badge outside the pit rim
	# Highlight in bright yellow when seed_count == 3 (Pasu alert!)
	var badge_y := -12.0 if badge_on_top else size.y + 10.0
	var badge_pos := Vector2(center.x, badge_y)
	var badge_r := 18.0
	var is_pasu_ready := (seed_count == 3 and (not has_node("/root/GameState") or GameState.pasu_rule_enabled))
	var rim_col := Color(1.0, 0.90, 0.25, 1.0) if is_pasu_ready else Color(0.83, 0.65, 0.28, 1.0)
	var txt_col := Color(1.0, 0.92, 0.32, 1.0) if is_pasu_ready else Color(0.98, 0.93, 0.82, 1.0)

	draw_circle(badge_pos + Vector2(0, 2), badge_r + 2.0, Color(0, 0, 0, 0.45))
	draw_circle(badge_pos, badge_r + 2.0, rim_col)
	draw_circle(badge_pos, badge_r, Color(0.17, 0.09, 0.05, 0.98))
	if is_highlighted or (is_interactable and is_hovered):
		draw_arc(badge_pos, badge_r + 2.5, 0.0, TAU, 32, Color(1.0, 0.85, 0.38, 0.95), 2.0, true)

	var text := str(seed_count)
	var font_size := 17
	var t_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	draw_string(
		font,
		badge_pos + Vector2(-t_size.x * 0.5, t_size.y * 0.32),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		txt_col
	)


func _draw_seed(pos: Vector2, rot: float, is_cowrie: bool) -> void:
	draw_set_transform(pos, rot, Vector2.ONE)
	if is_cowrie:
		draw_circle(Vector2(1.5, 2.5), 8.2, Color(0, 0, 0, 0.42))
		draw_scaled_ellipse(Vector2.ZERO, Vector2(9.2, 6.4), Color(0.96, 0.92, 0.84, 1.0))
		draw_scaled_ellipse(Vector2(-1.0, -1.2), Vector2(6.5, 3.8), Color(1.0, 0.98, 0.94, 0.65))
		draw_line(Vector2(-5.8, 0.0), Vector2(5.8, 0.0), Color(0.32, 0.19, 0.10, 0.9), 1.8)
	else:
		draw_circle(Vector2(1.5, 2.5), 7.2, Color(0, 0, 0, 0.42))
		draw_scaled_ellipse(Vector2.ZERO, Vector2(7.6, 5.8), Color(0.46, 0.18, 0.08, 1.0))
		draw_circle(Vector2(-2.0, -1.8), 2.0, Color(0.84, 0.52, 0.36, 0.72))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func draw_scaled_ellipse(center: Vector2, radii: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(14):
		var a := (float(i) / 14.0) * TAU
		pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(pts, col)
