extends SceneTree
## Headless combat tests. Run:
##   godot --headless --path . --script res://tests/run_tests.gd

var failed := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	print("Super PAC Out — Phase 1 tests")
	_test("determinism", test_determinism)
	_test("5lp connects", test_5lp_connects)
	_test("whiff outside range", test_whiff)
	_test("jump then land", test_jump_land)
	_test("dummy crouch hurtbox", test_dummy_crouch)
	if failed == 0:
		print("ALL PASSED")
		quit(0)
	else:
		print("FAILED: %d" % failed)
		quit(1)


func _test(name: String, fn: Callable) -> void:
	var err: Variant = fn.call()
	if err == null or err == "":
		print("  PASS  %s" % name)
	else:
		failed += 1
		print("  FAIL  %s — %s" % [name, str(err)])


func _fresh_sim() -> MatchSim:
	var sim := MatchSim.new()
	sim.setup(CharacterLibrary.rook(), CharacterLibrary.pawn(), CharacterLibrary.blank_stage())
	sim.infinite_hp = false
	return sim


func _require_sim(sim: MatchSim) -> String:
	if sim.p1_def == null or sim.p2_def == null:
		return "character defs failed to load"
	if sim.stage == null:
		return "stage is null — duplicate class_name StageDef?"
	return ""


func _tick(sim: MatchSim, p1: InputFrame, p2: InputFrame, n: int = 1) -> void:
	for _i in range(n):
		sim.tick(p1, p2)


func test_determinism() -> Variant:
	var a := _fresh_sim()
	var b := _fresh_sim()
	var setup_err := _require_sim(a)
	if setup_err != "":
		return setup_err
	var walk := InputFrame.from_dict({"right": true})
	var idle := InputFrame.blank()
	_tick(a, walk, idle, 40)
	_tick(b, walk, idle, 40)
	var punch := InputFrame.from_dict({"lp": true})
	_tick(a, punch, idle, 12)
	_tick(b, punch, idle, 12)
	if a.state.p1.x != b.state.p1.x or a.state.p2.x != b.state.p2.x:
		return "positions diverged (%d,%d) vs (%d,%d)" % [a.state.p1.x, a.state.p2.x, b.state.p1.x, b.state.p2.x]
	if a.state.p1.hp != b.state.p1.hp or a.state.p2.hp != b.state.p2.hp:
		return "hp diverged"
	if a.state.frame != b.state.frame:
		return "frame count diverged"
	return ""


func test_5lp_connects() -> Variant:
	var sim := _fresh_sim()
	var setup_err := _require_sim(sim)
	if setup_err != "":
		return setup_err
	sim.state.p1.x = Constants.px_to_sub(1000)
	sim.state.p2.x = Constants.px_to_sub(1080)
	sim.state.p1.facing = 1
	sim.state.p2.facing = -1
	var punch := InputFrame.from_dict({"lp": true})
	var idle := InputFrame.blank()
	var start_hp := sim.state.p2.hp
	_tick(sim, punch, idle, 8)
	if sim.state.p2.hp >= start_hp:
		return "expected damage, hp still %d (p1 state=%s move=%s frame=%d)" % [sim.state.p2.hp, sim.state.p1.state_name(), sim.state.p1.move_id, sim.state.p1.state_frame]
	if sim.state.p2.state != FighterState.State.HITSTUN and sim.state.p2.state != FighterState.State.DEAD:
		return "expected hitstun, got %s" % sim.state.p2.state_name()
	if sim.state.hitstop_left <= 0 and sim.state.last_move_id != "5lp":
		return "hitstop/move not recorded"
	var freeze := sim.state.hitstop_left
	var p1_frame := sim.state.p1.state_frame
	_tick(sim, idle, idle, freeze)
	if sim.state.p1.state_frame != p1_frame:
		return "hitstop did not freeze attacker frames (%d -> %d)" % [p1_frame, sim.state.p1.state_frame]
	return ""


func test_whiff() -> Variant:
	var sim := _fresh_sim()
	var setup_err := _require_sim(sim)
	if setup_err != "":
		return setup_err
	sim.state.p1.x = Constants.px_to_sub(1000)
	sim.state.p2.x = Constants.px_to_sub(1400)
	var punch := InputFrame.from_dict({"lp": true})
	var idle := InputFrame.blank()
	var hp := sim.state.p2.hp
	_tick(sim, punch, idle, 20)
	if sim.state.p2.hp != hp:
		return "whiff dealt damage (%d -> %d)" % [hp, sim.state.p2.hp]
	if sim.state.p2.state == FighterState.State.HITSTUN:
		return "whiff applied hitstun"
	return ""


func test_jump_land() -> Variant:
	var sim := _fresh_sim()
	var setup_err := _require_sim(sim)
	if setup_err != "":
		return setup_err
	var jump := InputFrame.from_dict({"up": true})
	var idle := InputFrame.blank()
	_tick(sim, jump, idle, 1)
	if sim.state.p1.y <= 0:
		return "did not leave ground (y=%d)" % sim.state.p1.y
	var left_ground := false
	for _i in range(80):
		sim.tick(idle, idle)
		if sim.state.p1.y > 0:
			left_ground = true
		if left_ground and sim.state.p1.y == 0 and sim.state.p1.state != FighterState.State.JUMP:
			return ""
	return "never landed (y=%d state=%s)" % [sim.state.p1.y, sim.state.p1.state_name()]


func test_dummy_crouch() -> Variant:
	var sim := _fresh_sim()
	var setup_err := _require_sim(sim)
	if setup_err != "":
		return setup_err
	var dummy := DummyController.new()
	dummy.crouch = true
	var idle := InputFrame.blank()
	_tick(sim, idle, dummy.poll(), 5)
	if sim.state.p2.state != FighterState.State.CROUCH:
		return "dummy not crouching (%s)" % sim.state.p2.state_name()
	var hurt := sim.p2_def.current_hurtbox(sim.state.p2.state_name())
	var stand := sim.p2_def.standing_hurt
	if hurt.h >= stand.h:
		return "crouch hurtbox was not shorter (%d vs %d)" % [hurt.h, stand.h]
	return ""
