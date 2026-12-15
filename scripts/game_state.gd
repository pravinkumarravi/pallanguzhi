extends Node

enum GameMode { VS_AI, PASS_AND_PLAY, WIFI_2P, ONLINE_2P }
enum Difficulty { EASY, MEDIUM, HARD }

var game_mode: GameMode = GameMode.VS_AI
var difficulty: Difficulty = Difficulty.MEDIUM
var pasu_rule_enabled: bool = false
var seed_style: String = "cowrie" # "cowrie" or "tamarind"
var match_format: String = "multi" # "multi" (Kattai) or "single"
var seeds_per_pit: int = 5 # 5 or 6
var speed_multiplier: float = 1.0 # 1.0 or 2.0
var relay_url: String = "wss://pallanguzhi-relay-913217804399.us-central1.run.app"

# Persistent stats
var stats := {
	"games_played": 0,
	"p1_wins": 0,
	"ai_wins": 0,
	"draws": 0,
}

const SAVE_PATH := "user://pallanguzhi_save.cfg"


func _ready() -> void:
	load_settings()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "difficulty", difficulty)
	cfg.set_value("settings", "pasu_rule", pasu_rule_enabled)
	cfg.set_value("settings", "seed_style", seed_style)
	cfg.set_value("settings", "match_format", match_format)
	cfg.set_value("settings", "seeds_per_pit", seeds_per_pit)
	cfg.set_value("settings", "speed_multiplier", speed_multiplier)
	cfg.set_value("settings", "relay_url", relay_url)
	cfg.set_value("settings", "language", I18n.current_lang)
	cfg.set_value("audio", "music_enabled", AudioMgr.music_enabled)
	cfg.set_value("audio", "sfx_enabled", AudioMgr.sfx_enabled)
	cfg.set_value("stats", "games_played", stats["games_played"])
	cfg.set_value("stats", "p1_wins", stats["p1_wins"])
	cfg.set_value("stats", "ai_wins", stats["ai_wins"])
	cfg.set_value("stats", "draws", stats["draws"])
	cfg.save(SAVE_PATH)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	difficulty = int(cfg.get_value("settings", "difficulty", Difficulty.MEDIUM)) as Difficulty
	pasu_rule_enabled = bool(cfg.get_value("settings", "pasu_rule", false))
	seed_style = str(cfg.get_value("settings", "seed_style", "cowrie"))
	if seed_style != "cowrie" and seed_style != "tamarind":
		seed_style = "cowrie"
	match_format = str(cfg.get_value("settings", "match_format", "multi"))
	if match_format != "multi" and match_format != "single":
		match_format = "multi"
	seeds_per_pit = int(cfg.get_value("settings", "seeds_per_pit", 5))
	if seeds_per_pit != 5 and seeds_per_pit != 6:
		seeds_per_pit = 5
	speed_multiplier = float(cfg.get_value("settings", "speed_multiplier", 1.0))
	if speed_multiplier != 1.0 and speed_multiplier != 2.0:
		speed_multiplier = 1.0
	relay_url = str(cfg.get_value("settings", "relay_url", relay_url))
	I18n.set_language(str(cfg.get_value("settings", "language", "en")), false)
	AudioMgr.set_music_enabled(bool(cfg.get_value("audio", "music_enabled", true)), false)
	AudioMgr.set_sfx_enabled(bool(cfg.get_value("audio", "sfx_enabled", true)), false)
	stats["games_played"] = int(cfg.get_value("stats", "games_played", 0))
	stats["p1_wins"] = int(cfg.get_value("stats", "p1_wins", 0))
	stats["ai_wins"] = int(cfg.get_value("stats", "ai_wins", 0))
	stats["draws"] = int(cfg.get_value("stats", "draws", 0))


func record_result(winner: int) -> void:
	stats["games_played"] += 1
	if winner == 1:
		stats["p1_wins"] += 1
	elif winner == 2 and game_mode == GameMode.VS_AI:
		stats["ai_wins"] += 1
	elif winner == 0:
		stats["draws"] += 1
	save_settings()
