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
@onready var wifi_hint: Label = $TwoPlayerModal/Center/Panel/VBox/Hint
@onready var btn_pass_play: Button = $TwoPlayerModal/Center/Panel/VBox/BtnPassPlay
@onready var btn_online_1v1: Button = $TwoPlayerModal/Center/Panel/VBox/BtnOnline
@onready var btn_host_wifi: Button = $TwoPlayerModal/Center/Panel/VBox/BtnHostWifi
@onready var btn_join_wifi: Button = $TwoPlayerModal/Center/Panel/VBox/BtnJoinWifi
@onready var wifi_status: Label = $TwoPlayerModal/Center/Panel/VBox/Status
@onready var online_box: VBoxContainer = $TwoPlayerModal/Center/Panel/VBox/OnlineBox
@onready var relay_input: LineEdit = $TwoPlayerModal/Center/Panel/VBox/OnlineBox/RelayInput
@onready var btn_create_room: Button = $TwoPlayerModal/Center/Panel/VBox/OnlineBox/OnlineRow/BtnCreateRoom
@onready var code_input: LineEdit = $TwoPlayerModal/Center/Panel/VBox/OnlineBox/OnlineRow/CodeInput
@onready var btn_join_room: Button = $TwoPlayerModal/Center/Panel/VBox/OnlineBox/OnlineRow/BtnJoinRoom
@onready var join_box: VBoxContainer = $TwoPlayerModal/Center/Panel/VBox/JoinBox
@onready var hosts_list: VBoxContainer = $TwoPlayerModal/Center/Panel/VBox/JoinBox/HostsScroll/HostsList
@onready var ip_input: LineEdit = $TwoPlayerModal/Center/Panel/VBox/JoinBox/IpRow/IpInput
@onready var btn_join_ip: Button = $TwoPlayerModal/Center/Panel/VBox/JoinBox/IpRow/BtnJoinIp
@onready var btn_wifi_cancel: Button = $TwoPlayerModal/Center/Panel/VBox/BtnCancel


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
	wifi_panel.add_theme_stylebox_override("panel", UITheme.make_wood_panel_style())
	UITheme.style_button(btn_rules_close, true, 20)
	UITheme.style_button(btn_settings_close, true, 20)
	UITheme.style_button(btn_pass_play, true, 18)
	UITheme.style_button(btn_online_1v1, true, 18)
	UITheme.style_button(btn_create_room, true, 16)
	UITheme.style_button(btn_join_room, false, 16)
	UITheme.style_button(btn_host_wifi, false, 17)
	UITheme.style_button(btn_join_wifi, false, 17)
	UITheme.style_button(btn_join_ip, true, 16)
	UITheme.style_button(btn_wifi_cancel, false, 18)
	for b in [btn_diff, btn_format, btn_seeds, btn_pasu, btn_seed, btn_music, btn_sfx]:
		UITheme.style_button(b, false, 17)

	btn_play_ai.pressed.connect(_on_play_ai)
	btn_play_2p.pressed.connect(_on_play_2p)
	btn_pass_play.pressed.connect(_on_pass_and_play)
	btn_online_1v1.pressed.connect(_on_open_online)
	btn_create_room.pressed.connect(_on_create_online_room)
	btn_join_room.pressed.connect(_on_join_online_room)
	btn_host_wifi.pressed.connect(_on_host_wifi)
	btn_join_wifi.pressed.connect(_on_join_wifi)
	btn_join_ip.pressed.connect(_on_join_ip)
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
	NetMgr.hosts_updated.connect(_on_hosts_updated)
	NetMgr.connection_status_changed.connect(_on_net_status)
	NetMgr.match_started.connect(_on_net_match_started)
	_refresh_texts()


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

	wifi_title.text = I18n.tr_key("wifi_title")
	wifi_hint.text = I18n.tr_key("wifi_hint")
	btn_pass_play.text = I18n.tr_key("pass_play_btn")
	btn_online_1v1.text = I18n.tr_key("online_btn")
	btn_create_room.text = I18n.tr_key("create_room")
	btn_join_room.text = I18n.tr_key("join_room")
	btn_host_wifi.text = I18n.tr_key("host_wifi_btn")
	btn_join_wifi.text = I18n.tr_key("join_wifi_btn")
	btn_join_ip.text = I18n.tr_key("join_ip_btn")
	btn_wifi_cancel.text = I18n.tr_key("cancel")


func _on_play_ai() -> void:
	AudioMgr.play_sfx("click")
	NetMgr.stop_network()
	GameState.game_mode = GameState.GameMode.VS_AI
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")


func _on_play_2p() -> void:
	AudioMgr.play_sfx("click")
	wifi_status.text = ""
	join_box.visible = false
	online_box.visible = false
	relay_input.text = GameState.relay_url
	wifi_modal.visible = true


func _on_open_online() -> void:
	AudioMgr.play_sfx("click")
	join_box.visible = false
	online_box.visible = true
	wifi_status.text = ""


func _on_create_online_room() -> void:
	AudioMgr.play_sfx("click")
	var url := relay_input.text.strip_edges()
	if url == "":
		return
	GameState.relay_url = url
	GameState.save_settings()
	GameState.game_mode = GameState.GameMode.ONLINE_2P
	NetMgr.host_online(url)


func _on_join_online_room() -> void:
	AudioMgr.play_sfx("click")
	var url := relay_input.text.strip_edges()
	var code := code_input.text.strip_edges()
	if url == "" or code == "":
		return
	GameState.relay_url = url
	GameState.save_settings()
	GameState.game_mode = GameState.GameMode.ONLINE_2P
	NetMgr.join_online(url, code)


func _on_pass_and_play() -> void:
	AudioMgr.play_sfx("click")
	NetMgr.stop_network()
	GameState.game_mode = GameState.GameMode.PASS_AND_PLAY
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")


func _on_host_wifi() -> void:
	AudioMgr.play_sfx("click")
	join_box.visible = false
	online_box.visible = false
	GameState.game_mode = GameState.GameMode.WIFI_2P
	NetMgr.host_game()


func _on_join_wifi() -> void:
	AudioMgr.play_sfx("click")
	online_box.visible = false
	join_box.visible = true
	wifi_status.text = I18n.tr_key("searching_hosts")
	for c in hosts_list.get_children():
		c.queue_free()
	NetMgr.start_discovery()


func _on_join_ip() -> void:
	AudioMgr.play_sfx("click")
	var ip := ip_input.text.strip_edges()
	if ip == "":
		return
	GameState.game_mode = GameState.GameMode.WIFI_2P
	NetMgr.join_game(ip)


func _on_hosts_updated(hosts: Array[Dictionary]) -> void:
	for c in hosts_list.get_children():
		c.queue_free()
	for h in hosts:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 42)
		var fmt_str := I18n.tr_key("multi_round" if str(h["format"]) == "multi" else "single_round")
		btn.text = "Host: %s  (%d seeds • %s)" % [str(h["ip"]), int(h["seeds"]), fmt_str]
		UITheme.style_button(btn, false, 15)
		var target_ip := str(h["ip"])
		btn.pressed.connect(func():
			AudioMgr.play_sfx("click")
			GameState.game_mode = GameState.GameMode.WIFI_2P
			NetMgr.join_game(target_ip)
		)
		hosts_list.add_child(btn)


func _on_net_status(status_key: String, extra: String) -> void:
	if status_key == "waiting_opponent" or status_key == "connecting" or status_key == "room_created":
		wifi_status.text = I18n.tr_key(status_key) % extra
	else:
		wifi_status.text = I18n.tr_key(status_key)


func _on_net_match_started() -> void:
	if GameState.game_mode != GameState.GameMode.ONLINE_2P:
		GameState.game_mode = GameState.GameMode.WIFI_2P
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
