class_name PallanguzhiEngine
extends RefCounted

const NUM_PITS := 14
const PITS_PER_PLAYER := 7

var pits: Array[int] = []
var closed_pits: Array[bool] = [] # Kattai (burnt/locked pits in multi-round)
var scores: Array[int] = [0, 0] # [p1_score, p2_score]
var current_player: int = 1 # 1 or 2
var pasu_rule: bool = true
var seeds_per_pit: int = 5
var match_format: String = "multi" # "multi" or "single"
var round_num: int = 1
var game_over: bool = false # Round over
var match_over: bool = false # Entire match over
var winner: int = 0 # 0 = draw, 1 = P1, 2 = P2

var _undo_stack: Array[Dictionary] = []


func _init(use_pasu: bool = true, start_seeds: int = 5, format_str: String = "multi") -> void:
	pasu_rule = use_pasu
	seeds_per_pit = start_seeds if (start_seeds == 5 or start_seeds == 6) else 5
	match_format = format_str if (format_str == "multi" or format_str == "single") else "multi"
	reset()


func reset() -> void:
	pits.clear()
	closed_pits.clear()
	for i in range(NUM_PITS):
		pits.append(seeds_per_pit)
		closed_pits.append(false)
	scores = [0, 0]
	current_player = 1
	round_num = 1
	game_over = false
	match_over = false
	winner = 0
	_undo_stack.clear()


func owner_of_pit(pit_idx: int) -> int:
	return 1 if pit_idx < PITS_PER_PLAYER else 2


func next_active_pit(idx: int, closed: Array[bool] = closed_pits) -> int:
	var nxt := (idx - 1 + NUM_PITS) % NUM_PITS
	var guard := 0
	while closed[nxt] and guard < NUM_PITS:
		nxt = (nxt - 1 + NUM_PITS) % NUM_PITS
		guard += 1
	return nxt


func get_valid_moves(player: int, board: Array[int] = pits, closed: Array[bool] = closed_pits) -> Array[int]:
	var moves: Array[int] = []
	var start := 0 if player == 1 else PITS_PER_PLAYER
	for i in range(start, start + PITS_PER_PLAYER):
		if not closed[i] and board[i] > 0:
			moves.append(i)
	return moves


func can_undo() -> bool:
	return not _undo_stack.is_empty()


func push_undo_snapshot() -> void:
	_undo_stack.append({
		"pits": pits.duplicate(),
		"closed_pits": closed_pits.duplicate(),
		"scores": scores.duplicate(),
		"current_player": current_player,
		"round_num": round_num,
		"game_over": game_over,
		"match_over": match_over,
		"winner": winner,
	})


func pop_undo_snapshot() -> bool:
	if _undo_stack.is_empty():
		return false
	var snap: Dictionary = _undo_stack.pop_back()
	pits.assign(snap["pits"])
	closed_pits.assign(snap["closed_pits"])
	scores.assign(snap["scores"])
	current_player = int(snap["current_player"])
	round_num = int(snap["round_num"])
	game_over = bool(snap["game_over"])
	match_over = bool(snap["match_over"])
	winner = int(snap["winner"])
	return true


func execute_move_with_events(pit_idx: int) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if game_over:
		return events
	if owner_of_pit(pit_idx) != current_player or closed_pits[pit_idx] or pits[pit_idx] <= 0:
		return events

	push_undo_snapshot()

	var player := current_player
	var hand := pits[pit_idx]
	pits[pit_idx] = 0
	events.append({
		"type": "pickup",
		"pit": pit_idx,
		"count": hand,
		"hand_left": hand,
		"pits": pits.duplicate(),
		"scores": scores.duplicate(),
	})

	var idx := pit_idx
	var safety := 0
	while hand > 0 and safety < 500:
		safety += 1
		var prev_idx := idx
		idx = next_active_pit(idx)
		pits[idx] += 1
		hand -= 1

		events.append({
			"type": "drop",
			"from_pit": prev_idx,
			"pit": idx,
			"hand_left": hand,
			"pits": pits.duplicate(),
			"scores": scores.duplicate(),
		})

		if pasu_rule and pits[idx] == 4:
			var pit_owner := owner_of_pit(idx)
			pits[idx] = 0
			scores[pit_owner - 1] += 4
			events.append({
				"type": "pasu",
				"pit": idx,
				"owner": pit_owner,
				"amount": 4,
				"hand_left": hand,
				"pits": pits.duplicate(),
				"scores": scores.duplicate(),
			})

		if hand == 0:
			var next_idx := next_active_pit(idx)
			if pits[next_idx] > 0:
				# Relay (தொடர் நகர்வு): pick up all seeds from the NEXT pit and continue sowing
				hand = pits[next_idx]
				pits[next_idx] = 0
				idx = next_idx
				events.append({
					"type": "pickup",
					"pit": next_idx,
					"count": hand,
					"hand_left": hand,
					"pits": pits.duplicate(),
					"scores": scores.duplicate(),
				})
			else:
				# Next pit is empty -> Capture (காய் எடுத்தல்) all seeds from the pit AFTER that!
				var cap_idx := next_active_pit(next_idx)
				if cap_idx != next_idx and pits[cap_idx] > 0:
					var cap := pits[cap_idx]
					pits[cap_idx] = 0
					scores[player - 1] += cap
					events.append({
						"type": "capture",
						"pit": cap_idx,
						"player": player,
						"amount": cap,
						"hand_left": 0,
						"pits": pits.duplicate(),
						"scores": scores.duplicate(),
					})

	current_player = 2 if player == 1 else 1

	if get_valid_moves(current_player).is_empty():
		_finish_round(events)
	elif get_valid_moves(1).is_empty() and get_valid_moves(2).is_empty():
		_finish_round(events)

	return events


func _finish_round(events: Array[Dictionary]) -> void:
	for p in [1, 2]:
		var start := 0 if p == 1 else PITS_PER_PLAYER
		var rem := 0
		for i in range(start, start + PITS_PER_PLAYER):
			rem += pits[i]
			pits[i] = 0
		scores[p - 1] += rem

	game_over = true
	if match_format == "single" or scores[0] < seeds_per_pit or scores[1] < seeds_per_pit:
		match_over = true
	else:
		match_over = false

	if scores[0] > scores[1]:
		winner = 1
	elif scores[1] > scores[0]:
		winner = 2
	else:
		winner = 0

	events.append({
		"type": "round_end",
		"winner": winner,
		"match_over": match_over,
		"pits": pits.duplicate(),
		"scores": scores.duplicate(),
	})


func setup_next_kattai_round() -> bool:
	round_num += 1
	game_over = false
	_undo_stack.clear()

	var p1_open := 0
	for i in range(0, PITS_PER_PLAYER):
		if scores[0] >= seeds_per_pit:
			pits[i] = seeds_per_pit
			closed_pits[i] = false
			scores[0] -= seeds_per_pit
			p1_open += 1
		else:
			pits[i] = 0
			closed_pits[i] = true

	var p2_open := 0
	for i in range(PITS_PER_PLAYER, NUM_PITS):
		if scores[1] >= seeds_per_pit:
			pits[i] = seeds_per_pit
			closed_pits[i] = false
			scores[1] -= seeds_per_pit
			p2_open += 1
		else:
			pits[i] = 0
			closed_pits[i] = true

	if p1_open == 0 or p2_open == 0:
		game_over = true
		match_over = true
		winner = 2 if p1_open == 0 else 1
		return false

	current_player = 1 if (round_num % 2 == 1) else 2
	return true


# --- Fast Simulation & AI Search ---

func _simulate_fast(board_in: Array[int], scores_in: Array[int], player: int, pit_idx: int) -> Dictionary:
	var b: Array[int] = board_in.duplicate()
	var s: Array[int] = scores_in.duplicate()
	var hand: int = b[pit_idx]
	b[pit_idx] = 0
	var idx := pit_idx
	var safety := 0

	while hand > 0 and safety < 350:
		safety += 1
		idx = next_active_pit(idx)
		b[idx] += 1
		hand -= 1

		if pasu_rule and b[idx] == 4:
			var o := 1 if idx < PITS_PER_PLAYER else 2
			b[idx] = 0
			s[o - 1] += 4

		if hand == 0:
			var next_idx := next_active_pit(idx)
			if b[next_idx] > 0:
				hand = b[next_idx]
				b[next_idx] = 0
				idx = next_idx
			else:
				var cap_idx := next_active_pit(next_idx)
				if cap_idx != next_idx and b[cap_idx] > 0:
					s[player - 1] += b[cap_idx]
					b[cap_idx] = 0

	return {"pits": b, "scores": s}


func _evaluate(board: Array[int], s: Array[int], ai_player: int) -> float:
	var opp := 2 if ai_player == 1 else 1
	var score_diff := float(s[ai_player - 1] - s[opp - 1])
	var ai_seeds := 0
	var opp_seeds := 0
	for i in range(NUM_PITS):
		if closed_pits[i]:
			continue
		if (i < PITS_PER_PLAYER and ai_player == 1) or (i >= PITS_PER_PLAYER and ai_player == 2):
			ai_seeds += board[i]
		else:
			opp_seeds += board[i]
	return score_diff * 2.0 + float(ai_seeds - opp_seeds) * 0.25


func _minimax(board: Array[int], s: Array[int], turn: int, ai_player: int, depth: int, alpha: float, beta: float) -> float:
	var moves := get_valid_moves(turn, board, closed_pits)
	if depth == 0 or moves.is_empty():
		return _evaluate(board, s, ai_player)

	var opp := 2 if turn == 1 else 1
	if turn == ai_player:
		var best := -99999.0
		for m in moves:
			var res := _simulate_fast(board, s, turn, m)
			var val := _minimax(res["pits"], res["scores"], opp, ai_player, depth - 1, alpha, beta)
			best = max(best, val)
			alpha = max(alpha, best)
			if beta <= alpha:
				break
		return best
	else:
		var best := 99999.0
		for m in moves:
			var res := _simulate_fast(board, s, turn, m)
			var val := _minimax(res["pits"], res["scores"], opp, ai_player, depth - 1, alpha, beta)
			best = min(best, val)
			beta = min(beta, best)
			if beta <= alpha:
				break
		return best


func get_best_move(player: int, difficulty: int = 1) -> int:
	var moves := get_valid_moves(player)
	if moves.is_empty():
		return -1
	if difficulty == 0:
		return moves[randi() % moves.size()]

	var depth := 2 if difficulty == 1 else 4
	var opp := 2 if player == 1 else 1
	var best_move := moves[0]
	var best_val := -99999.0

	for m in moves:
		var res := _simulate_fast(pits, scores, player, m)
		var val := _minimax(res["pits"], res["scores"], opp, player, depth - 1, -99999.0, 99999.0)
		if val > best_val:
			best_val = val
			best_move = m

	return best_move
