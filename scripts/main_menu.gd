extends Control

@onready var safe_margin: MarginContainer = $SafeMargin
@onready var btn_play_ai: Button = $SafeMargin/RootVBox/CenterBox/VBox/ButtonsBox/BtnPlayAI
@onready var btn_play_2p: Button = $SafeMargin/RootVBox/CenterBox/VBox/ButtonsBox/BtnPlay2P
@onready var btn_rules: Button = $SafeMargin/RootVBox/CenterBox/VBox/ButtonsBox/BtnRules
@onready var btn_settings: Button = $SafeMargin/RootVBox/CenterBox/VBox/ButtonsBox/BtnSettings
@onready var btn_sound: Button = $SafeMargin/RootVBox/TopBar/BtnSound
@onready var btn_lang: Button = $SafeMargin/RootVBox/TopBar/BtnLang
@onready var stats_panel: PanelContainer = $SafeMargin/RootVBox/StatsCenter/StatsPanel
@onready var stats_label: Label = $SafeMargin/RootVBox/StatsCenter/StatsPanel/StatsLabel

# Modals
@onready var rules_modal: Control = $RulesModal
@onready var rules_panel: PanelContainer = $RulesModal/Center/Panel
@onready var rules_title: Label = $RulesModal/Center/Panel/VBox/Title
@onready var rules_body: Label = $RulesModal/Center/Panel/VBox/Scroll/Body
@onready var btn_rules_close: Button = $RulesModal/Center/Panel/VBox/BtnClose

@onready var settings_modal: Control = $SettingsModal
@onready var settings_panel: PanelContainer = $SettingsModal/Center/Panel
@onready var settings_title: Label = $SettingsModal/Center/Panel/VBox/Title
@onready var lbl_diff: Label = $SettingsModal/Center/Panel/VBox/RowDiff/Label
@onready var btn_diff: Button = $SettingsModal/Center/Panel/VBox/RowDiff/BtnVal
@onready var lbl_format: Label = $SettingsModal/Center/Panel/VBox/RowFormat/Label
@onready var btn_format: Button = $SettingsModal/Center/Panel/VBox/RowFormat/BtnVal
@onready var lbl_seeds: Label = $SettingsModal/Center/Panel/VBox/RowSeeds/Label
@onready var btn_seeds: Button = $SettingsModal/Center/Panel/VBox/RowSeeds/BtnVal
@onready var lbl_pasu: Label = $SettingsModal/Center/Panel/VBox/RowPasu/Label
@onready var btn_pasu: Button = $SettingsModal/Center/Panel/VBox/RowPasu/BtnVal
@onready var lbl_seed: Label = $SettingsModal/Center/Panel/VBox/RowSeed/Label
@onready var btn_seed: Button = $SettingsModal/Center/Panel/VBox/RowSeed/BtnVal
@onready var lbl_music: Label = $SettingsModal/Center/Panel/VBox/RowMusic/Label
@onready var btn_music: Button = $SettingsModal/Center/Panel/VBox/RowMusic/BtnVal
@onready var lbl_sfx: Label = $SettingsModal/Center/Panel/VBox/RowSfx/Label
@onready var btn_sfx: Button = $SettingsModal/Center/Panel/VBox/RowSfx/BtnVal
@onready var btn_settings_close: Button = $SettingsModal/Center/Panel/VBox/BtnClose

@onready var wifi_modal: Control = $TwoPlayerModal
@onready var wifi_panel: PanelContainer = $TwoPlayerModal/Center/Panel
@onready var wifi_title: Label = $TwoPlayerModal/Center/Panel/VBox/Title
@onready var wifi_sub: Label = $TwoPlayerModal/Center/Panel/VBox/Subtitle
@onready var p1_avatar_frame: PanelContainer = $TwoPlayerModal/Center/Panel/VBox/MatchRow/LeftBox/AvatarFrame
@onready var p2_avatar_frame: PanelContainer = $TwoPlayerModal/Center/Panel/VBox/MatchRow/RightBox/AvatarFrame
@onready var you_lbl: Label = $TwoPlayerModal/Center/Panel/VBox/MatchRow/LeftBox/YouLabel
@onready var searching_lbl: Label = $TwoPlayerModal/Center/Panel/VBox/MatchRow/RightBox/SearchingLabel
@onready var vs_rect: TextureRect = $TwoPlayerModal/Center/Panel/VBox/MatchRow/VsRect
@onready var wifi_status: Label = $TwoPlayerModal/Center/Panel/VBox/Status
@onready var btn_wifi_cancel: Button = $TwoPlayerModal/Center/Panel/VBox/BtnRow/BtnCancel
@onready var btn_pass_play: Button = $TwoPlayerModal/Center/Panel/VBox/BtnRow/BtnPassPlay

var _pulse_t: float = 0.0


func _ready() -> void:
	UITheme.apply_safe_area(safe_margin, 26)
	UITheme.style_plaque_button(btn_play_ai, true, 25)
	UITheme.style_plaque_button(btn_play_2p, false, 20)
	UITheme.style_plaque_button(btn_rules, false, 20)
	UITheme.style_plaque_button(btn_settings, false, 20)
	UITheme.style_circle_button(btn_sound, 20)
	btn_sound.expand_icon = true
	btn_sound.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UITheme.style_pill_button(btn_lang, 17)
	stats_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style(UITheme.COL_BRASS_DARK, 18))

	rules_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style())
	settings_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style())
	wifi_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style(UITheme.COL_BRASS, 16))
	p1_avatar_frame.add_theme_stylebox_override("panel", _make_avatar_ring(UITheme.COL_BRASS_BRIGHT))
	p2_avatar_frame.add_theme_stylebox_override("panel", _make_avatar_ring(UITheme.COL_BRASS))

	UITheme.style_button(btn_rules_close, true, 20)
	UITheme.style_button(btn_settings_close, true, 20)
	UITheme.style_button(btn_wifi_cancel, true, 18)
	UITheme.style_button(btn_pass_play, false, 16)
	for b in [btn_diff, btn_format, btn_seeds, btn_pasu, btn_seed, btn_music, btn_sfx]:
		UITheme.style_button(b, false, 17)

	btn_play_ai.pressed.connect(_on_play_ai)
	btn_play_2p.pressed.connect(_on_play_2p)
	btn_pass_play.pressed.connect(_on_pass_and_play)
	btn_wifi_cancel.pressed.connect(_on_close_modals)
	btn_rules.pressed.connect(_on_open_rules)
	btn_rules_close.pressed.connect(_on_close_modals)
	btn_settings.pressed.connect(_on_open_settings)
	btn_settings_close.pressed.connect(_on_close_modals)
	btn_sound.pressed.connect(_on_toggle_sound)
	btn_lang.pressed.connect(_on_toggle_lang)

	btn_diff.pressed.connect(_on_cycle_diff)
	btn_format.pressed.connect(_on_toggle_format)
	btn_seeds.pressed.connect(_on_toggle_seeds)
	btn_pasu.pressed.connect(_on_toggle_pasu)
	btn_seed.pressed.connect(_on_cycle_seed)
	btn_music.pressed.connect(_on_toggle_music)
	btn_sfx.pressed.connect(_on_toggle_sfx)

	I18n.language_changed.connect(_refresh_texts)
	NetMgr.connection_status_changed.connect(_on_net_status)
	NetMgr.match_started.connect(_on_net_match_started)
	_refresh_texts()


func _process(delta: float) -> void:
	if wifi_modal.visible:
		_pulse_t += delta * 3.2
		var sc := 0.96 + 0.06 * sin(_pulse_t)
		vs_rect.pivot_offset = vs_rect.size * 0.5
		vs_rect.scale = Vector2(sc, sc)


func _make_avatar_ring(border_col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.07, 0.03, 1.0)
	sb.border_color = border_col
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(68)
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	sb.shadow_color = Color(border_col.r, border_col.g, border_col.b, 0.45)
	sb.shadow_size = 12
	return sb


func _refresh_texts(_lang: String = "") -> void:
	btn_play_ai.text = I18n.tr_key("play_ai")
	btn_play_2p.text = I18n.tr_key("play_2p")
	btn_rules.text = I18n.tr_key("how_to_play")
	btn_settings.text = I18n.tr_key("settings")
	btn_lang.text = I18n.tr_key("lang_btn")
	btn_sound.text = ""
	btn_sound.icon = load("res://assets/textures/icon_sound_on.png" if (AudioMgr.music_enabled or AudioMgr.sfx_enabled) else "res://assets/textures/icon_sound_off.png")

	rules_title.text = I18n.tr_key("rules_title")
	rules_body.text = I18n.tr_key("rules_body")
	btn_rules_close.text = I18n.tr_key("close")

	settings_title.text = I18n.tr_key("settings_title")
	lbl_diff.text = I18n.tr_key("ai_difficulty")
	lbl_format.text = I18n.tr_key("match_format")
	lbl_seeds.text = I18n.tr_key("seeds_per_pit")
	lbl_pasu.text = I18n.tr_key("pasu_rule")
	lbl_seed.text = I18n.tr_key("seed_style")
	lbl_music.text = I18n.tr_key("music")
	lbl_sfx.text = I18n.tr_key("sfx")
	btn_settings_close.text = I18n.tr_key("close")

	var diff_keys := ["easy", "medium", "hard"]
	btn_diff.text = I18n.tr_key(diff_keys[int(GameState.difficulty)])
	btn_format.text = I18n.tr_key("multi_round" if GameState.match_format == "multi" else "single_round")
	btn_seeds.text = I18n.tr_key("seeds_5" if GameState.seeds_per_pit == 5 else "seeds_6")
	btn_pasu.text = I18n.tr_key("on" if GameState.pasu_rule_enabled else "off")
	btn_seed.text = I18n.tr_key(GameState.seed_style)
	btn_music.text = I18n.tr_key("on" if AudioMgr.music_enabled else "off")
	btn_sfx.text = I18n.tr_key("on" if AudioMgr.sfx_enabled else "off")

	stats_label.text = "Games: %d   •   Wins: %d" % [GameState.stats["games_played"], GameState.stats["p1_wins"]]

	wifi_title.text = I18n.tr_key("matchmaking_title")
	wifi_sub.text = I18n.tr_key("matchmaking_sub")
	you_lbl.text = I18n.tr_key("you_label")
	searching_lbl.text = I18n.tr_key("searching_lbl")
	btn_pass_play.text = I18n.tr_key("pass_play_btn")
	btn_wifi_cancel.text = I18n.tr_key("cancel")


func _on_play_ai() -> void:
	AudioMgr.play_sfx("click")
	NetMgr.stop_network()
	GameState.game_mode = GameState.GameMode.VS_AI
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")


func _on_play_2p() -> void:
	AudioMgr.play_sfx("click")
	wifi_status.text = I18n.tr_key("waiting_matchmaking")
	wifi_modal.visible = true
	GameState.game_mode = GameState.GameMode.ONLINE_2P
	NetMgr.quick_match_online(GameState.relay_url)


func _on_pass_and_play() -> void:
	AudioMgr.play_sfx("click")
	NetMgr.stop_network()
	GameState.game_mode = GameState.GameMode.PASS_AND_PLAY
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")


func _on_net_status(status_key: String, extra: String) -> void:
	if status_key == "waiting_opponent" or status_key == "connecting" or status_key == "room_created":
		wifi_status.text = I18n.tr_key(status_key) % extra
	else:
		wifi_status.text = I18n.tr_key(status_key)


func _on_net_match_started() -> void:
	GameState.game_mode = GameState.GameMode.ONLINE_2P
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")


func _on_open_rules() -> void:
	AudioMgr.play_sfx("click")
	rules_modal.visible = true


func _on_open_settings() -> void:
	AudioMgr.play_sfx("click")
	_refresh_texts()
	settings_modal.visible = true


func _on_close_modals() -> void:
	AudioMgr.play_sfx("click")
	NetMgr.stop_network()
	rules_modal.visible = false
	settings_modal.visible = false
	wifi_modal.visible = false


func _on_toggle_sound() -> void:
	var any_on := AudioMgr.music_enabled or AudioMgr.sfx_enabled
	AudioMgr.set_music_enabled(not any_on)
	AudioMgr.set_sfx_enabled(not any_on)
	AudioMgr.play_sfx("click")
	_refresh_texts()


func _on_toggle_lang() -> void:
	AudioMgr.play_sfx("click")
	I18n.toggle_language()


func _on_cycle_diff() -> void:
	AudioMgr.play_sfx("click")
	GameState.difficulty = ((int(GameState.difficulty) + 1) % 3) as GameState.Difficulty
	GameState.save_settings()
	_refresh_texts()


func _on_toggle_format() -> void:
	AudioMgr.play_sfx("click")
	GameState.match_format = "single" if GameState.match_format == "multi" else "multi"
	GameState.save_settings()
	_refresh_texts()


func _on_toggle_seeds() -> void:
	AudioMgr.play_sfx("click")
	GameState.seeds_per_pit = 6 if GameState.seeds_per_pit == 5 else 5
	GameState.save_settings()
	_refresh_texts()


func _on_toggle_pasu() -> void:
	AudioMgr.play_sfx("click")
	GameState.pasu_rule_enabled = not GameState.pasu_rule_enabled
	GameState.save_settings()
	_refresh_texts()


func _on_cycle_seed() -> void:
	AudioMgr.play_sfx("click")
	GameState.seed_style = "tamarind" if GameState.seed_style == "cowrie" else "cowrie"
	GameState.save_settings()
	_refresh_texts()


func _on_toggle_music() -> void:
	AudioMgr.set_music_enabled(not AudioMgr.music_enabled)
	AudioMgr.play_sfx("click")
	_refresh_texts()


func _on_toggle_sfx() -> void:
	AudioMgr.set_sfx_enabled(not AudioMgr.sfx_enabled)
	AudioMgr.play_sfx("click")
	_refresh_texts()
