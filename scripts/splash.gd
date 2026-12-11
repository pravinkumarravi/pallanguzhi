extends Control

@onready var bg_rect: TextureRect = $Background
@onready var logo_rect: TextureRect = $Center/VBox/LogoRect
@onready var tagline_lbl: Label = $Center/VBox/Tagline
@onready var shimmer_bar: ColorRect = $Center/VBox/LogoRect/Shimmer
@onready var fade_overlay: ColorRect = $FadeOverlay

var _done: bool = false
var _motes: Array[Dictionary] = []


func _ready() -> void:
	logo_rect.pivot_offset = logo_rect.custom_minimum_size * 0.5
	logo_rect.scale = Vector2(0.84, 0.84)
	logo_rect.modulate.a = 0.0
	tagline_lbl.modulate.a = 0.0
	fade_overlay.modulate.a = 1.0
	shimmer_bar.position.x = -120.0

	for i in range(22):
		_motes.append({
			"pos": Vector2(randf_range(80.0, 1200.0), randf_range(80.0, 680.0)),
			"spd": randf_range(12.0, 32.0),
			"r": randf_range(1.5, 3.6),
			"a": randf_range(0.25, 0.75),
		})

	_play_splash_sequence()


func _process(delta: float) -> void:
	for m in _motes:
		m["pos"].y -= float(m["spd"]) * delta
		if m["pos"].y < 20.0:
			m["pos"].y = 700.0
	queue_redraw()


func _draw() -> void:
	for m in _motes:
		draw_circle(m["pos"], float(m["r"]), Color(0.98, 0.82, 0.38, float(m["a"]) * 0.6))


func _play_splash_sequence() -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(fade_overlay, "modulate:a", 0.0, 0.45)
	tw.tween_property(logo_rect, "modulate:a", 1.0, 0.75).set_delay(0.15)
	tw.tween_property(logo_rect, "scale", Vector2.ONE, 0.95).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(0.15)
	tw.tween_property(tagline_lbl, "modulate:a", 1.0, 0.65).set_delay(0.65)
	tw.tween_property(shimmer_bar, "position:x", 720.0, 0.95).set_delay(0.85)

	await tw.finished
	if _done or not is_inside_tree():
		return
	await get_tree().create_timer(0.85).timeout
	_go_to_menu()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_go_to_menu()
	elif event is InputEventScreenTouch and event.pressed:
		_go_to_menu()


func _go_to_menu() -> void:
	if _done:
		return
	_done = true
	var tw := create_tween()
	tw.tween_property(fade_overlay, "modulate:a", 1.0, 0.35)
	await tw.finished
	if is_inside_tree():
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
