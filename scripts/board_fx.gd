class_name BoardFX
extends Control

var flying_seeds: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var floating_texts: Array[Dictionary] = []

var p1_store_count: int = 0
var p2_store_count: int = 0
var p1_store_center: Vector2 = Vector2(956, 154)
var p2_store_center: Vector2 = Vector2(102, 154)

var _store_offsets: Array[Vector2] = []
var _store_angles: Array[float] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 9001
	for i in range(48):
		var a := i * 2.39996
		var r := minf(1.0, 0.15 + sqrt(float(i)) * 0.13)
		_store_offsets.append(Vector2(cos(a) * r * 18.0, sin(a) * r * 54.0))
		_store_angles.append(rng.randf_range(0.0, TAU))


func set_store_counts(p1_count: int, p2_count: int) -> void:
	p1_store_count = p1_count
	p2_store_count = p2_count
	queue_redraw()


func spawn_flying_seed(from_pos: Vector2, to_pos: Vector2, duration_sec: float = 0.17) -> void:
	flying_seeds.append({
		"from": from_pos,
		"to": to_pos,
		"t": 0.0,
		"dur": maxf(0.05, duration_sec),
	})


func spawn_capture_burst(pos: Vector2, col: Color) -> void:
	for i in range(18):
		var angle := (TAU * float(i) / 18.0) + randf_range(-0.18, 0.18)
		var spd := randf_range(65.0, 145.0)
		particles.append({
			"pos": pos,
			"vel": Vector2(cos(angle), sin(angle)) * spd,
			"life": 1.0,
			"decay": randf_range(1.4, 2.2),
			"size": randf_range(2.5, 5.0),
			"col": col,
		})


func spawn_floating_text(pos: Vector2, txt: String, col: Color) -> void:
	floating_texts.append({
		"pos": pos + Vector2(0, -14),
		"text": txt,
		"col": col,
		"life": 1.0,
	})


func clear_all() -> void:
	flying_seeds.clear()
	particles.clear()
	floating_texts.clear()
	queue_redraw()


func _process(delta: float) -> void:
	var dirty := false

	for i in range(flying_seeds.size() - 1, -1, -1):
		flying_seeds[i]["t"] += delta / float(flying_seeds[i]["dur"])
		dirty = true
		if float(flying_seeds[i]["t"]) >= 1.0:
			flying_seeds.remove_at(i)

	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p["pos"] += p["vel"] * delta
		p["vel"] += Vector2(0, 140.0 * delta)
		p["life"] -= float(p["decay"]) * delta
		dirty = true
		if float(p["life"]) <= 0.0:
			particles.remove_at(i)

	for i in range(floating_texts.size() - 1, -1, -1):
		var ft: Dictionary = floating_texts[i]
		ft["pos"] += Vector2(0, -44.0 * delta)
		ft["life"] -= 0.95 * delta
		dirty = true
		if float(ft["life"]) <= 0.0:
			floating_texts.remove_at(i)

	if dirty:
		queue_redraw()


func _draw() -> void:
	var is_cowrie := (GameState.seed_style != "tamarind") if has_node("/root/GameState") else true

	# 1. Visual shells inside Left (P2) & Right (P1) D-shaped store trays
	var p2_vis := mini(p2_store_count, 32)
	for i in range(p2_vis):
		_draw_seed(p2_store_center + _store_offsets[i], _store_angles[i], is_cowrie, 0.85)

	var p1_vis := mini(p1_store_count, 32)
	for i in range(p1_vis):
		_draw_seed(p1_store_center + _store_offsets[i], _store_angles[i], is_cowrie, 0.85)

	# 1b. Crisp brass-rimmed count badges right on the Left (P2) & Right (P1) store trays
	var font := ThemeDB.fallback_font
	for pair in [[p2_store_center + Vector2(0, -82), p2_store_count], [p1_store_center + Vector2(0, -82), p1_store_count]]:
		var b_pos: Vector2 = pair[0]
		var b_cnt: int = pair[1]
		draw_circle(b_pos + Vector2(0, 2), 19.0, Color(0, 0, 0, 0.5))
		draw_circle(b_pos, 19.0, Color(0.83, 0.65, 0.28, 1.0))
		draw_circle(b_pos, 17.0, Color(0.16, 0.08, 0.04, 0.98))
		var s_txt := str(b_cnt)
		var s_sz := font.get_string_size(s_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 16)
		draw_string(font, b_pos + Vector2(-s_sz.x * 0.5, s_sz.y * 0.32), s_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.98, 0.93, 0.82, 1.0))

	# 2. Subtle inlaid brass counter-clockwise sowing arrows on the board
	var arrow_col := Color(0.98, 0.85, 0.42, 0.34)
	var top_txt := "←   Counter-Clockwise Sowing   ←"
	var bot_txt := "→   Counter-Clockwise Sowing   →"
	var fs := 12
	var t_size := font.get_string_size(top_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
	draw_string(font, Vector2(size.x * 0.5 - t_size.x * 0.5, 148.0), top_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, arrow_col)
	draw_string(font, Vector2(size.x * 0.5 - t_size.x * 0.5, 166.0), bot_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, arrow_col)

	# 3. Flying shell arcs
	for fs_item in flying_seeds:
		var t: float = clampf(float(fs_item["t"]), 0.0, 1.0)
		var ease_t: float = 1.0 - pow(1.0 - t, 2.0)
		var p1: Vector2 = fs_item["from"]
		var p2: Vector2 = fs_item["to"]
		var lift := sin(t * PI) * 34.0
		var pos := p1.lerp(p2, ease_t) - Vector2(0, lift)
		var scale_f := 1.05 + sin(t * PI) * 0.25
		_draw_seed(pos, t * TAU, is_cowrie, scale_f)

	# 4. Sparkle particles
	for p in particles:
		var c: Color = p["col"]
		c.a = clampf(float(p["life"]), 0.0, 1.0)
		draw_circle(p["pos"], float(p["size"]), c)

	# 5. Floating callout texts (+4 PASU!, +6 CAPTURE!)
	for ft in floating_texts:
		var c: Color = ft["col"]
		var alpha := clampf(float(ft["life"]) * 1.4, 0.0, 1.0)
		c.a = alpha
		var txt: String = str(ft["text"])
		var pos: Vector2 = ft["pos"]
		var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 18)
		var draw_pos := pos - Vector2(sz.x * 0.5, 0)
		draw_string_outline(font, draw_pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color(0.08, 0.03, 0.01, alpha))
		draw_string(font, draw_pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, c)


func _draw_seed(pos: Vector2, rot: float, is_cowrie: bool, sc: float = 1.0) -> void:
	draw_set_transform(pos, rot, Vector2(sc, sc))
	if is_cowrie:
		draw_circle(Vector2(1.5, 2.5), 7.8, Color(0, 0, 0, 0.4))
		_draw_ellipse(Vector2.ZERO, Vector2(8.8, 6.0), Color(0.96, 0.92, 0.84, 1.0))
		draw_line(Vector2(-5.4, 0.0), Vector2(5.4, 0.0), Color(0.32, 0.19, 0.10, 0.9), 1.7)
	else:
		draw_circle(Vector2(1.5, 2.5), 6.8, Color(0, 0, 0, 0.4))
		_draw_ellipse(Vector2.ZERO, Vector2(7.2, 5.4), Color(0.46, 0.18, 0.08, 1.0))
		draw_circle(Vector2(-1.8, -1.5), 1.8, Color(0.84, 0.52, 0.36, 0.72))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_ellipse(center: Vector2, radii: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(12):
		var a := (float(i) / 12.0) * TAU
		pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(pts, col)
