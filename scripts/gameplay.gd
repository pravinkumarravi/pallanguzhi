extends Control

@onready var safe_margin: MarginContainer = $SafeMargin

# Top HUD
@onready var p2_frame: PanelContainer = $SafeMargin/RootVBox/TopHUD/P2Row/P2AvatarFrame
@onready var p2_card: PanelContainer = $SafeMargin/RootVBox/TopHUD/P2Row/P2Card
@onready var p2_name_lbl: Label = $SafeMargin/RootVBox/TopHUD/P2Row/P2Card/VBox/Name
@onready var p2_score_lbl: Label = $SafeMargin/RootVBox/TopHUD/P2Row/P2Card/VBox/Score
@onready var round_badge_panel: PanelContainer = $SafeMargin/RootVBox/TopHUD/CenterPills/RoundBadge
@onready var round_badge_lbl: Label = $SafeMargin/RootVBox/TopHUD/CenterPills/RoundBadge/Label
@onready var hand_badge_panel: PanelContainer = $SafeMargin/RootVBox/TopHUD/CenterPills/HandBadge
@onready var hand_badge_lbl: Label = $SafeMargin/RootVBox/TopHUD/CenterPills/HandBadge/Label
@onready var btn_speed: Button = $SafeMargin/RootVBox/TopHUD/TopButtons/BtnSpeed
@onready var btn_sound: Button = $SafeMargin/RootVBox/TopHUD/TopButtons/BtnSound
@onready var btn_lang: Button = $SafeMargin/RootVBox/TopHUD/TopButtons/BtnLang
@onready var btn_rules: Button = $SafeMargin/RootVBox/TopHUD/TopButtons/BtnRules
@onready var btn_pause: Button = $SafeMargin/RootVBox/TopHUD/TopButtons/BtnPause

# Board
@onready var board_holder: Control = $SafeMargin/RootVBox/BoardCenter/BoardHolder
@onready var pits_overlay: Control = $SafeMargin/RootVBox/BoardCenter/BoardHolder/PitsOverlay
@onready var left_tray_lbl: Label = $SafeMargin/RootVBox/BoardCenter/BoardHolder/PitsOverlay/LeftTrayCount
@onready var right_tray_lbl: Label = $SafeMargin/RootVBox/BoardCenter/BoardHolder/PitsOverlay/RightTrayCount
@onready var board_fx: BoardFX = $SafeMargin/RootVBox/BoardCenter/BoardHolder/BoardFX

# Bottom HUD
@onready var p1_frame: PanelContainer = $SafeMargin/RootVBox/BottomHUD/P1Row/P1AvatarFrame
@onready var p1_card: PanelContainer = $SafeMargin/RootVBox/BottomHUD/P1Row/P1Card
@onready var p1_name_lbl: Label = $SafeMargin/RootVBox/BottomHUD/P1Row/P1Card/VBox/Name
@onready var p1_score_lbl: Label = $SafeMargin/RootVBox/BottomHUD/P1Row/P1Card/VBox/Score
@onready var status_banner: PanelContainer = $SafeMargin/RootVBox/BottomHUD/StatusBanner
@onready var status_lbl: Label = $SafeMargin/RootVBox/BottomHUD/StatusBanner/StatusLabel
@onready var btn_undo: Button = $SafeMargin/RootVBox/BottomHUD/BottomButtons/BtnUndo
@onready var btn_hint: Button = $SafeMargin/RootVBox/BottomHUD/BottomButtons/BtnHint

# Modals
@onready var pause_modal: Control = $PauseModal
@onready var pause_panel: PanelContainer = $PauseModal/Center/Panel
@onready var pause_title: Label = $PauseModal/Center/Panel/VBox/Title
@onready var btn_resume: Button = $PauseModal/Center/Panel/VBox/BtnResume
@onready var btn_restart: Button = $PauseModal/Center/Panel/VBox/BtnRestart
@onready var btn_pause_menu: Button = $PauseModal/Center/Panel/VBox/BtnMenu

@onready var rules_modal: Control = $RulesModal
@onready var rules_panel: PanelContainer = $RulesModal/Center/Panel
@onready var rules_title: Label = $RulesModal/Center/Panel/VBox/Title
@onready var rules_body: Label = $RulesModal/Center/Panel/VBox/Scroll/Body
@onready var btn_rules_close: Button = $RulesModal/Center/Panel/VBox/BtnClose

@onready var gameover_modal: Control = $GameOverModal
@onready var gameover_panel: PanelContainer = $GameOverModal/Center/Panel
@onready var gameover_title: Label = $GameOverModal/Center/Panel/VBox/Title
@onready var gameover_winner: Label = $GameOverModal/Center/Panel/VBox/Winner
@onready var gameover_desc: Label = $GameOverModal/Center/Panel/VBox/Desc
@onready var gameover_score: Label = $GameOverModal/Center/Panel/VBox/Score
@onready var btn_play_again: Button = $GameOverModal/Center/Panel/VBox/BtnPlayAgain
@onready var btn_gameover_menu: Button = $GameOverModal/Center/Panel/VBox/BtnMenu

const PIT_COL_NORMS := [0.198, 0.299, 0.400, 0.502, 0.603, 0.704, 0.806]
const TOP_ROW_Y_NORM := 0.248
const BOT_ROW_Y_NORM := 0.720

var engine: PallanguzhiEngine
var pit_widgets: Array[PitWidget] = [] # indexed 0..13
var pit_centers: Array[Vector2] = []
var is_animating: bool = false
var hinted_pit: int = -1
var _custom_status: String = ""
var _hand_count: int = 0


func _ready() -> void:
	UITheme.apply_safe_area(safe_margin, 14)

	status_banner.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style(UITheme.COL_BRASS, 12))
	round_badge_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style(UITheme.COL_BRASS_DARK, 16))
	hand_badge_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style(Color(0.28, 0.78, 0.48, 0.9), 16))
	pause_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style())
	rules_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style())
	gameover_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style())

	for b in [btn_sound, btn_rules, btn_pause, btn_undo, btn_hint]:
		UITheme.style_circle_button(b, 20)
	btn_sound.expand_icon = true
	btn_sound.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.style_pill_button(btn_speed, 16)
	UITheme.style_pill_button(btn_lang, 16)
	UITheme.style_button(btn_resume, true, 20)
	UITheme.style_button(btn_restart, false, 19)
	UITheme.style_button(btn_pause_menu, false, 19)
	UITheme.style_button(btn_rules_close, true, 20)
	UITheme.style_button(btn_play_again, true, 22)
	UITheme.style_button(btn_gameover_menu, false, 19)

	btn_speed.pressed.connect(_on_toggle_speed)
	btn_sound.pressed.connect(_on_toggle_sound)
	btn_lang.pressed.connect(_on_toggle_lang)
	btn_rules.pressed.connect(_on_open_rules)
	btn_rules_close.pressed.connect(_on_close_rules)
	btn_pause.pressed.connect(_on_open_pause)
	btn_resume.pressed.connect(_on_close_pause)
	btn_restart.pressed.connect(_on_restart)
	btn_pause_menu.pressed.connect(_on_go_menu)
	btn_play_again.pressed.connect(_on_overlay_action)
	btn_gameover_menu.pressed.connect(_on_go_menu)
	btn_undo.pressed.connect(_on_undo)
	btn_hint.pressed.connect(_on_hint)

	I18n.language_changed.connect(_refresh_texts)
	NetMgr.remote_move_received.connect(_on_remote_move)
	NetMgr.remote_next_round_received.connect(_on_remote_next_round)
	NetMgr.remote_restart_received.connect(_on_remote_restart)
	NetMgr.opponent_disconnected.connect(_on_opponent_disconnected)

	_build_pits()
	_layout_pits_for_perspective(1)
	_start_new_game()


func _make_avatar_frame(border_col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.07, 0.03, 1.0)
	sb.border_color = border_col
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(42)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	sb.shadow_color = Color(border_col.r, border_col.g, border_col.b, 0.45)
	sb.shadow_size = 10
	return sb


func _build_pits() -> void:
	pit_widgets.resize(PallanguzhiEngine.NUM_PITS)
	pit_centers.resize(PallanguzhiEngine.NUM_PITS)
	for i in range(PallanguzhiEngine.NUM_PITS):
		var pw := PitWidget.new()
		pw.pit_index = i
		pw.badge_on_top = (i >= PallanguzhiEngine.PITS_PER_PLAYER)
		pw.pit_tapped.connect(_on_pit_tapped)
		pits_overlay.add_child(pw)
		pit_widgets[i] = pw


func _get_view_player() -> int:
	if GameState.game_mode == GameState.GameMode.WIFI_2P:
		return NetMgr.local_player_id
	elif GameState.game_mode == GameState.GameMode.PASS_AND_PLAY and engine != null:
		return engine.current_player
	return 1


func _layout_pits_for_perspective(view_player: int) -> void:
	var bw := board_holder.custom_minimum_size.x
	var bh := board_holder.custom_minimum_size.y
	var pw_size := Vector2(96, 96)

	var top_indices := [13, 12, 11, 10, 9, 8, 7] if view_player == 1 else [6, 5, 4, 3, 2, 1, 0]
	var bot_indices := [0, 1, 2, 3, 4, 5, 6] if view_player == 1 else [7, 8, 9, 10, 11, 12, 13]

	for col in range(7):
		var idx: int = top_indices[col]
		var center := Vector2(PIT_COL_NORMS[col] * bw, TOP_ROW_Y_NORM * bh)
		pit_centers[idx] = center
		pit_widgets[idx].badge_on_top = true
		pit_widgets[idx].position = center - pw_size * 0.5
		pit_widgets[idx].size = pw_size

	for col in range(7):
		var idx: int = bot_indices[col]
		var center := Vector2(PIT_COL_NORMS[col] * bw, BOT_ROW_Y_NORM * bh)
		pit_centers[idx] = center
		pit_widgets[idx].badge_on_top = false
		pit_widgets[idx].position = center - pw_size * 0.5
		pit_widgets[idx].size = pw_size

	board_fx.p2_store_center = Vector2(102.0, bh * 0.5)
	board_fx.p1_store_center = Vector2(956.0, bh * 0.5)


func _start_new_game() -> void:
	engine = PallanguzhiEngine.new(GameState.pasu_rule_enabled, GameState.seeds_per_pit, GameState.match_format)
	is_animating = false
	hinted_pit = -1
	_custom_status = ""
	_hand_count = 0
	board_fx.clear_all()
	pause_modal.visible = false
	rules_modal.visible = false
	gameover_modal.visible = false
	_layout_pits_for_perspective(_get_view_player())
	_sync_board_visuals(engine.pits, engine.scores, -1)
	_refresh_texts()


func _sync_board_visuals(board: Array[int], scores: Array[int], active_pit: int) -> void:
	var view_p := _get_view_player()
	var opp_p := 2 if view_p == 1 else 1
	var can_tap := (not is_animating) and (not engine.game_over)
	if GameState.game_mode == GameState.GameMode.VS_AI:
		can_tap = can_tap and (engine.current_player == 1)
	elif GameState.game_mode == GameState.GameMode.WIFI_2P:
		can_tap = can_tap and (engine.current_player == NetMgr.local_player_id) and NetMgr.is_networked

	for i in range(PallanguzhiEngine.NUM_PITS):
		var owner := engine.owner_of_pit(i)
		var is_closed := engine.closed_pits[i]
		var interactable := can_tap and (not is_closed) and (board[i] > 0) and (owner == engine.current_player)
		pit_widgets[i].set_state(board[i], interactable, i == active_pit, i == hinted_pit, is_closed)

	var bot_score := scores[view_p - 1]
	var top_score := scores[opp_p - 1]
	p1_score_lbl.text = "🌰 " + str(bot_score)
	p2_score_lbl.text = "🌰 " + str(top_score)
	right_tray_lbl.text = str(bot_score)
	left_tray_lbl.text = str(top_score)
	board_fx.set_store_counts(bot_score, top_score)

	hand_badge_panel.visible = true
	hand_badge_lbl.text = I18n.tr_key("in_hand") % _hand_count
	if _hand_count > 0:
		hand_badge_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style(Color(0.28, 0.82, 0.50, 0.95), 16))
		hand_badge_lbl.add_theme_color_override("font_color", Color(0.45, 0.96, 0.65, 1.0))
	else:
		hand_badge_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style(UITheme.COL_BRASS_DARK, 16))
		hand_badge_lbl.add_theme_color_override("font_color", Color(0.85, 0.78, 0.65, 0.85))

	var bot_active := (engine.current_player == view_p) and not engine.game_over
	var top_active := (engine.current_player == opp_p) and not engine.game_over
	var p1_glow := UITheme.COL_BRASS_BRIGHT if bot_active else UITheme.COL_BRASS_DARK
	var p2_glow := UITheme.COL_BRASS_BRIGHT if top_active else UITheme.COL_BRASS_DARK
	p1_card.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style(p1_glow, 12))
	p2_card.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style(p2_glow, 12))
	p1_frame.add_theme_stylebox_override("panel", _make_avatar_frame(p1_glow))
	p2_frame.add_theme_stylebox_override("panel", _make_avatar_frame(p2_glow))

	var is_wifi := (GameState.game_mode == GameState.GameMode.WIFI_2P)
	btn_undo.disabled = is_wifi or is_animating or not engine.can_undo()
	btn_hint.disabled = is_wifi or is_animating or engine.game_over or (engine.current_player == 2 and GameState.game_mode == GameState.GameMode.VS_AI)


func _refresh_texts(_lang: String = "") -> void:
	var view_p := _get_view_player()
	if GameState.game_mode == GameState.GameMode.WIFI_2P:
		p1_name_lbl.text = I18n.tr_key("you_label")
		p2_name_lbl.text = I18n.tr_key("opp_label")
	elif GameState.game_mode == GameState.GameMode.PASS_AND_PLAY:
		p1_name_lbl.text = I18n.tr_key("player_1" if view_p == 1 else "player_2")
		p2_name_lbl.text = I18n.tr_key("player_2" if view_p == 1 else "player_1")
	else:
		p1_name_lbl.text = I18n.tr_key("player_1")
		p2_name_lbl.text = I18n.tr_key("ai_name")
	round_badge_lbl.text = (I18n.tr_key("round_badge") % engine.round_num) if engine.match_format == "multi" else I18n.tr_key("single_round_badge")
	btn_speed.text = I18n.tr_key("speed_2x" if GameState.speed_multiplier > 1.5 else "speed_1x")
	btn_lang.text = I18n.tr_key("lang_btn")
	btn_sound.text = ""
	btn_sound.icon = load("res://assets/textures/icon_sound_on.png" if (AudioMgr.music_enabled or AudioMgr.sfx_enabled) else "res://assets/textures/icon_sound_off.png")
	btn_undo.text = "↩"
	btn_hint.text = "💡"

	pause_title.text = I18n.tr_key("paused")
	btn_resume.text = I18n.tr_key("resume")
	btn_restart.text = I18n.tr_key("restart")
	btn_pause_menu.text = I18n.tr_key("main_menu")

	rules_title.text = I18n.tr_key("rules_title")
	rules_body.text = I18n.tr_key("rules_body")
	btn_rules_close.text = I18n.tr_key("close")

	btn_gameover_menu.text = I18n.tr_key("main_menu")
	hand_badge_lbl.text = I18n.tr_key("in_hand") % _hand_count

	_update_status_text()


func _update_status_text() -> void:
	if _custom_status != "":
		status_lbl.text = _custom_status
		return
	if engine.game_over:
		status_lbl.text = I18n.tr_key("round_over") % engine.round_num
		return
	if is_animating:
		status_lbl.text = I18n.tr_key("sowing")
		return
	if GameState.game_mode == GameState.GameMode.WIFI_2P:
		if engine.current_player == NetMgr.local_player_id:
			status_lbl.text = I18n.tr_key("your_turn")
		else:
			status_lbl.text = I18n.tr_key("opp_turn")
	elif engine.current_player == 1:
		status_lbl.text = I18n.tr_key("your_turn") if GameState.game_mode == GameState.GameMode.VS_AI else I18n.tr_key("p1_turn")
	else:
		status_lbl.text = I18n.tr_key("ai_thinking") if GameState.game_mode == GameState.GameMode.VS_AI else I18n.tr_key("p2_turn")


func _on_pit_tapped(pit_idx: int) -> void:
	if is_animating or engine.game_over:
		return
	hinted_pit = -1
	if GameState.game_mode == GameState.GameMode.WIFI_2P:
		if not NetMgr.is_networked or engine.current_player != NetMgr.local_player_id:
			return
		NetMgr.send_move(pit_idx)
	else:
		_play_move(pit_idx)


func _on_remote_move(pit_idx: int) -> void:
	if not is_animating and not engine.game_over:
		_play_move(pit_idx)


func _on_remote_next_round() -> void:
	gameover_modal.visible = false
	if engine.setup_next_kattai_round():
		_layout_pits_for_perspective(_get_view_player())
		_sync_board_visuals(engine.pits, engine.scores, -1)
		_refresh_texts()
	else:
		_show_game_over()


func _on_remote_restart() -> void:
	_start_new_game()


func _on_opponent_disconnected() -> void:
	_custom_status = I18n.tr_key("opp_disconnected")
	_update_status_text()
	_sync_board_visuals(engine.pits, engine.scores, -1)


func _play_move(pit_idx: int) -> void:
	var events := engine.execute_move_with_events(pit_idx)
	if events.is_empty():
		return

	is_animating = true
	_custom_status = ""
	_update_status_text()
	var spd := GameState.speed_multiplier

	for ev in events:
		if not is_inside_tree():
			return
		var ev_type: String = str(ev["type"])
		var b: Array[int] = []
		b.assign(ev["pits"])
		var s: Array[int] = []
		s.assign(ev["scores"])
		_hand_count = int(ev.get("hand_left", 0))

		match ev_type:
			"pickup":
				AudioMgr.play_sfx("pickup")
				_sync_board_visuals(b, s, int(ev["pit"]))
				await get_tree().create_timer(0.36 / spd).timeout
			"drop":
				var from_p: int = int(ev.get("from_pit", -1))
				var to_p: int = int(ev["pit"])
				if from_p >= 0:
					board_fx.spawn_flying_seed(pit_centers[from_p], pit_centers[to_p], 0.24 / spd)
					await get_tree().create_timer(0.23 / spd).timeout
				AudioMgr.play_sfx("drop")
				_sync_board_visuals(b, s, to_p)
				await get_tree().create_timer(0.08 / spd).timeout
			"pasu":
				AudioMgr.play_sfx("capture")
				var p_idx: int = int(ev["pit"])
				var p_owner: int = int(ev["owner"])
				var owner_name := p1_name_lbl.text if p_owner == 1 else p2_name_lbl.text
				_custom_status = I18n.tr_key("pasu_bonus") % owner_name
				_update_status_text()
				var p_pos := pit_centers[p_idx]
				var view_p := _get_view_player()
				var store_pos := board_fx.p1_store_center if p_owner == view_p else board_fx.p2_store_center
				board_fx.spawn_capture_burst(p_pos, Color(0.99, 0.88, 0.28))
				board_fx.spawn_floating_text(p_pos, "+4 PASU!", Color(0.99, 0.88, 0.28))
				for k in range(4):
					board_fx.spawn_flying_seed(p_pos, store_pos, 0.36 / spd)
				_sync_board_visuals(b, s, p_idx)
				await get_tree().create_timer(0.52 / spd).timeout
			"capture":
				AudioMgr.play_sfx("capture")
				var c_idx: int = int(ev["pit"])
				var cap_player: int = int(ev["player"])
				var cap_amt: int = int(ev["amount"])
				_custom_status = I18n.tr_key("captured") % cap_amt
				_update_status_text()
				var c_pos := pit_centers[c_idx]
				var view_p2 := _get_view_player()
				var st_pos := board_fx.p1_store_center if cap_player == view_p2 else board_fx.p2_store_center
				board_fx.spawn_capture_burst(c_pos, Color(0.20, 0.83, 0.60))
				board_fx.spawn_floating_text(c_pos, "+%d CAPTURE!" % cap_amt, Color(0.43, 0.91, 0.72))
				for k in range(mini(cap_amt, 8)):
					board_fx.spawn_flying_seed(c_pos, st_pos, 0.38 / spd)
				_sync_board_visuals(b, s, c_idx)
				await get_tree().create_timer(0.58 / spd).timeout
			"round_end":
				_hand_count = 0
				_sync_board_visuals(b, s, -1)
				AudioMgr.play_sfx("win")
				_show_game_over()

	is_animating = false
	_hand_count = 0
	_custom_status = ""
	_layout_pits_for_perspective(_get_view_player())
	_sync_board_visuals(engine.pits, engine.scores, -1)
	_refresh_texts()

	if not engine.game_over and GameState.game_mode == GameState.GameMode.VS_AI and engine.current_player == 2:
		await get_tree().create_timer(0.75 / spd).timeout
		if not is_inside_tree() or engine.game_over:
			return
		var ai_pit := engine.get_best_move(2, int(GameState.difficulty))
		if ai_pit >= 0:
			_play_move(ai_pit)


func _show_game_over() -> void:
	var view_p := _get_view_player()
	var opp_p := 2 if view_p == 1 else 1
	var opp_name := p2_name_lbl.text
	var bot_sc := engine.scores[view_p - 1]
	var top_sc := engine.scores[opp_p - 1]

	if engine.match_over:
		GameState.record_result(engine.winner)
		gameover_title.text = I18n.tr_key("match_over")
		if engine.winner == 0:
			gameover_winner.text = I18n.tr_key("draw")
		elif GameState.game_mode == GameState.GameMode.WIFI_2P:
			gameover_winner.text = (I18n.tr_key("you_label") + " Win!") if engine.winner == view_p else (I18n.tr_key("opp_label") + " Wins!")
		elif engine.winner == 1:
			gameover_winner.text = I18n.tr_key("p1_wins")
		else:
			gameover_winner.text = I18n.tr_key("ai_wins") if GameState.game_mode == GameState.GameMode.VS_AI else I18n.tr_key("p2_wins")
		gameover_desc.text = ""
		btn_play_again.text = I18n.tr_key("play_again")
	else:
		gameover_title.text = I18n.tr_key("round_over") % engine.round_num
		if bot_sc == top_sc:
			gameover_winner.text = I18n.tr_key("round_tied")
		elif GameState.game_mode == GameState.GameMode.WIFI_2P:
			gameover_winner.text = (I18n.tr_key("you_label") + " Lead!") if bot_sc > top_sc else (I18n.tr_key("opp_label") + " Leads!")
		elif engine.scores[0] > engine.scores[1]:
			gameover_winner.text = I18n.tr_key("p1_wins")
		else:
			gameover_winner.text = I18n.tr_key("ai_leads") if GameState.game_mode == GameState.GameMode.VS_AI else I18n.tr_key("p2_leads")
		var bot_open := mini(7, int(bot_sc / engine.seeds_per_pit))
		var top_open := mini(7, int(top_sc / engine.seeds_per_pit))
		gameover_desc.text = I18n.tr_key("kattai_desc") % [bot_open, opp_name, top_open]
		btn_play_again.text = I18n.tr_key("start_next_round") % (engine.round_num + 1)

	gameover_score.text = "%s: %d   •   %s: %d" % [p1_name_lbl.text, bot_sc, opp_name, top_sc]
	gameover_modal.visible = true


func _on_overlay_action() -> void:
	AudioMgr.play_sfx("click")
	if GameState.game_mode == GameState.GameMode.WIFI_2P and NetMgr.is_networked:
		if engine.match_over:
			NetMgr.send_restart()
		else:
			NetMgr.send_next_round()
		return
	if engine.match_over:
		_start_new_game()
	else:
		gameover_modal.visible = false
		if engine.setup_next_kattai_round():
			_layout_pits_for_perspective(_get_view_player())
			_sync_board_visuals(engine.pits, engine.scores, -1)
			_refresh_texts()
		else:
			_show_game_over()


func _on_toggle_speed() -> void:
	AudioMgr.play_sfx("click")
	GameState.speed_multiplier = 2.0 if GameState.speed_multiplier < 1.5 else 1.0
	GameState.save_settings()
	_refresh_texts()


func _on_undo() -> void:
	if is_animating:
		return
	AudioMgr.play_sfx("click")
	if engine.pop_undo_snapshot():
		if GameState.game_mode == GameState.GameMode.VS_AI and engine.current_player == 2 and engine.can_undo():
			engine.pop_undo_snapshot()
		hinted_pit = -1
		_hand_count = 0
		_custom_status = ""
		gameover_modal.visible = false
		_sync_board_visuals(engine.pits, engine.scores, -1)
		_update_status_text()


func _on_hint() -> void:
	if is_animating or engine.game_over:
		return
	AudioMgr.play_sfx("click")
	hinted_pit = engine.get_best_move(engine.current_player, 2)
	_sync_board_visuals(engine.pits, engine.scores, -1)


func _on_toggle_sound() -> void:
	var any_on := AudioMgr.music_enabled or AudioMgr.sfx_enabled
	AudioMgr.set_music_enabled(not any_on)
	AudioMgr.set_sfx_enabled(not any_on)
	AudioMgr.play_sfx("click")
	_refresh_texts()


func _on_toggle_lang() -> void:
	AudioMgr.play_sfx("click")
	I18n.toggle_language()


func _on_open_rules() -> void:
	AudioMgr.play_sfx("click")
	rules_modal.visible = true


func _on_close_rules() -> void:
	AudioMgr.play_sfx("click")
	rules_modal.visible = false


func _on_open_pause() -> void:
	AudioMgr.play_sfx("click")
	pause_modal.visible = true


func _on_close_pause() -> void:
	AudioMgr.play_sfx("click")
	pause_modal.visible = false


func _on_restart() -> void:
	AudioMgr.play_sfx("click")
	if GameState.game_mode == GameState.GameMode.WIFI_2P and NetMgr.is_networked:
		NetMgr.send_restart()
	else:
		_start_new_game()


func _on_go_menu() -> void:
	AudioMgr.play_sfx("click")
	NetMgr.stop_network()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
