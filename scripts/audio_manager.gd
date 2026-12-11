extends Node

var music_enabled: bool = true
var sfx_enabled: bool = true

var _bgm_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_streams := {}


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Master"
	_bgm_player.volume_db = -8.0
	add_child(_bgm_player)

	var bgm_stream := load("res://assets/audio/bgm_loop.wav")
	if bgm_stream is AudioStreamWAV:
		bgm_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		bgm_stream.loop_begin = 0
		bgm_stream.loop_end = int(bgm_stream.get_length() * bgm_stream.mix_rate)
	_bgm_player.stream = bgm_stream

	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		p.volume_db = -3.0
		add_child(p)
		_sfx_players.append(p)

	_sfx_streams["drop"] = load("res://assets/audio/sfx_drop.wav")
	_sfx_streams["pickup"] = load("res://assets/audio/sfx_pickup.wav")
	_sfx_streams["capture"] = load("res://assets/audio/sfx_capture.wav")
	_sfx_streams["click"] = load("res://assets/audio/sfx_click.wav")
	_sfx_streams["win"] = load("res://assets/audio/sfx_win.wav")

	if music_enabled and _bgm_player.stream != null:
		_bgm_player.play()


func set_music_enabled(enabled: bool, save: bool = true) -> void:
	music_enabled = enabled
	if _bgm_player != null:
		if enabled and not _bgm_player.playing and _bgm_player.stream != null:
			_bgm_player.play()
		elif not enabled and _bgm_player.playing:
			_bgm_player.stop()
	if save and has_node("/root/GameState"):
		get_node("/root/GameState").save_settings()


func set_sfx_enabled(enabled: bool, save: bool = true) -> void:
	sfx_enabled = enabled
	if save and has_node("/root/GameState"):
		get_node("/root/GameState").save_settings()


func play_sfx(key: String, pitch_variance: float = 0.06) -> void:
	if not sfx_enabled:
		return
	var stream = _sfx_streams.get(key, null)
	if stream == null:
		return
	for p in _sfx_players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
			p.play()
			return
	# Fallback: reuse first player
	_sfx_players[0].stream = stream
	_sfx_players[0].pitch_scale = 1.0
	_sfx_players[0].play()
