extends SceneTree


func _init() -> void:
	# 1. Test 5-seed single round + undo + conservation
	var engine := PallanguzhiEngine.new(true, 5, "single")
	assert(_sum(engine.pits) + engine.scores[0] + engine.scores[1] == 70, "Initial 5-seed total must be 70")

	var events := engine.execute_move_with_events(0)
	assert(not events.is_empty(), "Move 0 must produce events")
	assert(_sum(engine.pits) + engine.scores[0] + engine.scores[1] == 70, "Post-move total must be 70")

	assert(engine.pop_undo_snapshot(), "Undo must succeed")
	assert(engine.current_player == 1 and _sum(engine.pits) == 70, "Undo must restore initial board")

	# 2. Test 6-seed multi-round Kattai
	var k_engine := PallanguzhiEngine.new(true, 6, "multi")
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
		var cont := k_engine.setup_next_kattai_round()
		if cont:
			assert(k_engine.round_num == 2, "Round num must advance to 2")
			assert(_sum(k_engine.pits) + k_engine.scores[0] + k_engine.scores[1] == 84, "Round 2 Kattai refill conservation failed")

	print("ALL PALLANGUZHI + KATTAI TESTS PASSED! R1_Turns=%d, Final=%d:%d" % [turns, k_engine.scores[0], k_engine.scores[1]])
	quit(0)


func _sum(arr: Array[int]) -> int:
	var s := 0
	for v in arr:
		s += v
	return s
