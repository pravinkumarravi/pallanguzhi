extends Node

signal hosts_updated(hosts: Array[Dictionary])
signal connection_status_changed(status_key: String, extra: String)
signal online_room_created(code: String)
signal match_started()
signal remote_move_received(pit_idx: int)
signal remote_next_round_received()
signal remote_restart_received()
signal opponent_disconnected()

const GAME_PORT := 7450
const DISCOVERY_PORT := 7451
const DISCOVERY_MAGIC := "PALLANGUZHI_V1"

var is_networked: bool = false
var is_online: bool = false
var is_host: bool = false
var local_player_id: int = 1 # 1 = Host, 2 = Guest

var _peer: ENetMultiplayerPeer
var _udp_broadcaster: PacketPeerUDP
var _udp_listener: PacketPeerUDP
var _broadcast_timer: float = 0.0
var _discovered_hosts: Dictionary = {} # ip -> {name, ip, seeds, format, pasu, last_seen}

# Online WebSocket Relay state
var _ws: WebSocketPeer
var _ws_pending_action: String = "" # "create" or "join"
var _ws_pending_code: String = ""
var _ws_was_open: bool = false
var _ws_ping_timer: float = 0.0


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func _process(delta: float) -> void:
	if _udp_broadcaster != null and is_host and is_networked and not is_online:
		_broadcast_timer += delta
		if _broadcast_timer >= 0.8:
			_broadcast_timer = 0.0
			_send_discovery_broadcast()

	if _udp_listener != null:
		while _udp_listener.get_available_packet_count() > 0:
			var pkt := _udp_listener.get_packet().get_string_from_utf8()
			var sender_ip := _udp_listener.get_packet_ip()
			var parts := pkt.split("|")
			if parts.size() >= 5 and parts[0] == DISCOVERY_MAGIC:
				_discovered_hosts[sender_ip] = {
					"ip": sender_ip,
					"name": parts[1],
					"seeds": int(parts[2]),
					"format": parts[3],
					"pasu": parts[4] == "1",
					"last_seen": Time.get_ticks_msec(),
				}
				_emit_clean_hosts()

	if _ws != null:
		_poll_websocket(delta)


func _poll_websocket(delta: float) -> void:
	_ws.poll()
	var st := _ws.get_ready_state()

	if st == WebSocketPeer.STATE_OPEN:
		if not _ws_was_open:
			_ws_was_open = true
			if _ws_pending_action == "quick_match":
				_ws_send_json({
					"type": "quick_match",
					"seeds": GameState.seeds_per_pit,
					"format": GameState.match_format,
					"pasu": GameState.pasu_rule_enabled,
				})
			elif _ws_pending_action == "create":
				_ws_send_json({
					"type": "create",
					"seeds": GameState.seeds_per_pit,
					"format": GameState.match_format,
					"pasu": GameState.pasu_rule_enabled,
				})
			elif _ws_pending_action == "join":
				_ws_send_json({"type": "join", "code": _ws_pending_code})
			_ws_pending_action = ""

		_ws_ping_timer += delta
		if _ws_ping_timer >= 20.0:
			_ws_ping_timer = 0.0
			_ws_send_json({"type": "ping"})

		while _ws != null and _ws.get_available_packet_count() > 0:
			var raw := _ws.get_packet().get_string_from_utf8()
			var parsed: Variant = JSON.parse_string(raw)
			if parsed is Dictionary:
				_handle_ws_message(parsed)

	elif st == WebSocketPeer.STATE_CLOSED:
		var was_active := is_networked and is_online
		var was_open := _ws_was_open
		stop_network()
		if was_active:
			if was_open:
				opponent_disconnected.emit()
			else:
				connection_status_changed.emit("conn_failed", "")


func _handle_ws_message(msg: Dictionary) -> void:
	var mtype := str(msg.get("type", ""))
	match mtype:
		"waiting":
			connection_status_changed.emit("waiting_matchmaking", "")
		"created":
			var code := str(msg.get("code", ""))
			online_room_created.emit(code)
			connection_status_changed.emit("room_created", code)
		"start":
			local_player_id = int(msg.get("role", 1))
			is_host = (local_player_id == 1)
			GameState.seeds_per_pit = int(msg.get("seeds", GameState.seeds_per_pit))
			GameState.match_format = str(msg.get("format", GameState.match_format))
			GameState.pasu_rule_enabled = bool(msg.get("pasu", GameState.pasu_rule_enabled))
			GameState.game_mode = GameState.GameMode.ONLINE_2P
			match_started.emit()
		"move":
			remote_move_received.emit(int(msg.get("pit", -1)))
		"next_round":
			remote_next_round_received.emit()
		"restart":
			remote_restart_received.emit()
		"opponent_left":
			stop_network()
			opponent_disconnected.emit()
		"error":
			var reason := str(msg.get("reason", "conn_failed"))
			stop_network()
			connection_status_changed.emit(reason, "")


func _ws_send_json(obj: Dictionary) -> void:
	if _ws != null and _ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		_ws.send_text(JSON.stringify(obj))


func _normalize_ws_url(url: String) -> String:
	var u := url.strip_edges()
	if u.begins_with("https://"):
		u = "wss://" + u.substr(8)
	elif u.begins_with("http://"):
		u = "ws://" + u.substr(7)
	elif not u.begins_with("wss://") and not u.begins_with("ws://"):
		u = "wss://" + u
	return u


func quick_match_online(url: String) -> bool:
	stop_network()
	var ws_url := _normalize_ws_url(url)
	_ws = WebSocketPeer.new()
	if _ws.connect_to_url(ws_url) != OK:
		_ws = null
		connection_status_changed.emit("conn_failed", "")
		return false
	is_networked = true
	is_online = true
	is_host = false
	local_player_id = 1
	_ws_was_open = false
	_ws_ping_timer = 0.0
	_ws_pending_action = "quick_match"
	connection_status_changed.emit("waiting_matchmaking", "")
	return true


func host_online(url: String) -> bool:
	stop_network()
	var ws_url := _normalize_ws_url(url)
	_ws = WebSocketPeer.new()
	if _ws.connect_to_url(ws_url) != OK:
		_ws = null
		connection_status_changed.emit("conn_failed", "")
		return false
	is_networked = true
	is_online = true
	is_host = true
	local_player_id = 1
	_ws_was_open = false
	_ws_ping_timer = 0.0
	_ws_pending_action = "create"
	connection_status_changed.emit("connecting", ws_url)
	return true


func join_online(url: String, code: String) -> bool:
	stop_network()
	var ws_url := _normalize_ws_url(url)
	_ws = WebSocketPeer.new()
	if _ws.connect_to_url(ws_url) != OK:
		_ws = null
		connection_status_changed.emit("conn_failed", "")
		return false
	is_networked = true
	is_online = true
	is_host = false
	local_player_id = 2
	_ws_was_open = false
	_ws_ping_timer = 0.0
	_ws_pending_action = "join"
	_ws_pending_code = code.strip_edges().to_upper()
	connection_status_changed.emit("connecting", _ws_pending_code)
	return true


func _emit_clean_hosts() -> void:
	var now := Time.get_ticks_msec()
	var list: Array[Dictionary] = []
	var to_remove: Array[String] = []
	for ip in _discovered_hosts.keys():
		if now - int(_discovered_hosts[ip]["last_seen"]) > 4000:
			to_remove.append(ip)
		else:
			list.append(_discovered_hosts[ip])
	for ip in to_remove:
		_discovered_hosts.erase(ip)
	hosts_updated.emit(list)


func get_local_ip() -> String:
	for addr in IP.get_local_addresses():
		if addr.begins_with("192.168.") or addr.begins_with("10.") or addr.begins_with("172."):
			return addr
	return "127.0.0.1"


func host_game() -> bool:
	stop_network()
	_peer = ENetMultiplayerPeer.new()
	var err := _peer.create_server(GAME_PORT, 1)
	if err != OK:
		connection_status_changed.emit("net_error", str(err))
		return false

	multiplayer.multiplayer_peer = _peer
	is_networked = true
	is_online = false
	is_host = true
	local_player_id = 1

	_udp_broadcaster = PacketPeerUDP.new()
	_udp_broadcaster.set_broadcast_enabled(true)
	_udp_broadcaster.set_dest_address("255.255.255.255", DISCOVERY_PORT)
	_broadcast_timer = 0.8
	connection_status_changed.emit("waiting_opponent", get_local_ip())
	return true


func start_discovery() -> void:
	stop_discovery()
	_discovered_hosts.clear()
	_udp_listener = PacketPeerUDP.new()
	_udp_listener.bind(DISCOVERY_PORT)


func stop_discovery() -> void:
	if _udp_listener != null:
		_udp_listener.close()
		_udp_listener = null


func join_game(ip: String) -> bool:
	stop_network()
	_peer = ENetMultiplayerPeer.new()
	var err := _peer.create_client(ip.strip_edges(), GAME_PORT)
	if err != OK:
		connection_status_changed.emit("net_error", str(err))
		return false

	multiplayer.multiplayer_peer = _peer
	is_networked = true
	is_online = false
	is_host = false
	local_player_id = 2
	connection_status_changed.emit("connecting", ip)
	return true


func stop_network() -> void:
	stop_discovery()
	if _udp_broadcaster != null:
		_udp_broadcaster.close()
		_udp_broadcaster = null
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	if _ws != null:
		_ws.close()
		_ws = null
	_peer = null
	_ws_was_open = false
	_ws_pending_action = ""
	_ws_pending_code = ""
	is_networked = false
	is_online = false
	is_host = false
	local_player_id = 1


func _send_discovery_broadcast() -> void:
	if _udp_broadcaster == null:
		return
	var msg := "%s|%s|%d|%s|%s" % [
		DISCOVERY_MAGIC,
		get_local_ip(),
		GameState.seeds_per_pit,
		GameState.match_format,
		"1" if GameState.pasu_rule_enabled else "0",
	]
	_udp_broadcaster.put_packet(msg.to_utf8_buffer())


func _on_peer_connected(id: int) -> void:
	if is_host and not is_online:
		if _udp_broadcaster != null:
			_udp_broadcaster.close()
			_udp_broadcaster = null
		_rpc_start_match.rpc_id(id, GameState.seeds_per_pit, GameState.match_format, GameState.pasu_rule_enabled)
		match_started.emit()


func _on_connected_to_server() -> void:
	stop_discovery()
	connection_status_changed.emit("connected", "")


func _on_connection_failed() -> void:
	stop_network()
	connection_status_changed.emit("conn_failed", "")


func _on_peer_disconnected(_id: int) -> void:
	if is_networked and not is_online:
		stop_network()
		opponent_disconnected.emit()


func _on_server_disconnected() -> void:
	if is_networked and not is_online:
		stop_network()
		opponent_disconnected.emit()


func send_move(pit_idx: int) -> void:
	if not is_networked:
		return
	if is_online:
		_ws_send_json({"type": "move", "pit": pit_idx})
	elif is_host:
		_rpc_apply_move.rpc(pit_idx)
	else:
		_rpc_request_move.rpc_id(1, pit_idx)


func send_next_round() -> void:
	if not is_networked:
		return
	if is_online:
		_ws_send_json({"type": "next_round"})
	else:
		_rpc_next_round.rpc()


func send_restart() -> void:
	if not is_networked:
		return
	if is_online:
		_ws_send_json({"type": "restart"})
	else:
		_rpc_restart.rpc()


@rpc("any_peer", "call_remote", "reliable")
func _rpc_start_match(seeds: int, fmt: String, pasu: bool) -> void:
	GameState.seeds_per_pit = seeds
	GameState.match_format = fmt
	GameState.pasu_rule_enabled = pasu
	GameState.game_mode = GameState.GameMode.WIFI_2P
	match_started.emit()


@rpc("any_peer", "call_remote", "reliable")
func _rpc_request_move(pit_idx: int) -> void:
	if not is_host:
		return
	_rpc_apply_move.rpc(pit_idx)


@rpc("authority", "call_local", "reliable")
func _rpc_apply_move(pit_idx: int) -> void:
	remote_move_received.emit(pit_idx)


@rpc("any_peer", "call_local", "reliable")
func _rpc_next_round() -> void:
	remote_next_round_received.emit()


@rpc("any_peer", "call_local", "reliable")
func _rpc_restart() -> void:
	remote_restart_received.emit()
