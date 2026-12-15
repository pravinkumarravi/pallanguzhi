extends SceneTree


func _init() -> void:
	# 1. Test classic next-pit relay & capture (Pasu OFF, 5 seeds/pit)
	var e := PallanguzhiEngine.new(false, 5, "single")
	assert(_sum(e.pits) == 70, "Initial 5-seed total must be 70")

	# On fresh board, picking pit 0 (5 seeds) drops into 1..5, then relays from pit 6 (next pit = 5 seeds), etc.
	var evs := e.execute_move_with_events(0)
	assert(not evs.is_empty(), "Move 0 must produce events")
	assert(_sum(e.pits) + e.scores[0] + e.scores[1] == 70, "Post-move total must be 70")
	assert(e.scores[0] > 0, "First move with next-pit relay should capture seeds")

	assert(e.pop_undo_snapshot(), "Undo must succeed")
	assert(e.current_player == 1 and _sum(e.pits) == 70 and e.scores[0] == 0, "Undo must restore initial board")

	# 2. Test explicit clockwise empty-next-pit capture:
	# Pit 3 has 1 seed -> drops in 2, next pit 1 is 0, pit 0 has 6 -> captures 6!
	e.pits = [6, 0, 0, 1, 0, 0, 0, 5, 5, 5, 5, 5, 5, 5]
	e.scores = [0, 0]
	e.current_player = 1
	e.execute_move_with_events(3)
	assert(e.scores[0] == 6 and e.pits[0] == 0 and e.pits[2] == 1, "Must capture pit 0 when pit 1 is empty (clockwise)")

	# 3. Test 6-seed multi-round Kattai
	var k_engine := PallanguzhiEngine.new(false, 6, "multi")
	assert(_sum(k_engine.pits) == 84, "Initial 6-seed total must be 84")
	var turns := 0
	while not k_engine.game_over and turns < 200:
		turns += 1
		var m := k_engine.get_best_move(k_engine.current_player, 1)
		assert(m >= 0, "Valid move must exist")
		k_engine.execute_move_with_events(m)
		assert(_sum(k_engine.pits) + k_engine.scores[0] + k_engine.scores[1] == 84, "84-seed conservation failed")

	assert(k_engine.game_over, "Round 1 must finish")
	if not k_engine.match_over:
		if k_engine.setup_next_kattai_round():
			assert(k_engine.round_num == 2 and k_engine.current_player == 2, "Even round 2 must start with Player 2")
	print("ALL CLASSIC TAMIL PALLANGUZHI TESTS PASSED! R1_Turns=%d, Final=%d:%d" % [turns, k_engine.scores[0], k_engine.scores[1]])
	quit(0)


func _sum(arr: Array[int]) -> int:
	var s := 0
	for v in arr:
		s += v
	return s
