class_name MatchSim
extends RefCounted
## Pure match step: InputFrame in, CombatState out. Drawing must not call this
## except through CombatLoop. Phase 4 rollback attaches here — not before.

var p1_def: CharacterDef
var p2_def: CharacterDef
var stage: StageDef
var fighter_sim := FighterSim.new()
var state := CombatState.new()
var infinite_hp: bool = true


func setup(p1: CharacterDef, p2: CharacterDef, stage_def: StageDef) -> void:
	if p1 == null or p2 == null or stage_def == null:
		push_error("MatchSim.setup needs CharacterDef x2 and StageDef; got null (duplicate class_name scripts?)")
		return
	p1_def = p1
	p2_def = p2
	stage = stage_def
	reset()


func reset() -> void:
	fighter_sim = FighterSim.new()
	state = CombatState.new()
	state.p1.hp = p1_def.max_hp
	state.p2.hp = p2_def.max_hp
	state.p1.x = stage.spawn_left_sub()
	state.p2.x = stage.spawn_right_sub()
	state.p1.y = stage.ground_sub()
	state.p2.y = stage.ground_sub()
	state.p1.facing = 1
	state.p2.facing = -1


func tick(p1_input: InputFrame, p2_input: InputFrame) -> CombatState:
	fighter_sim.update_buffer(state.p1, p1_input)
	fighter_sim.update_buffer(state.p2, p2_input)
	state.frame += 1
	if state.frozen:
		return state
	if state.hitstop_left > 0:
		state.hitstop_left -= 1
		return state
	fighter_sim.tick(state.p1, p1_def, p1_input, state.p2.x)
	fighter_sim.tick(state.p2, p2_def, p2_input, state.p1.x)
	_push()
	_clamp_walls()
	HitResolver.resolve(state, p1_def, p2_def, infinite_hp)
	return state


func _push() -> void:
	var a := p1_def.current_pushbox(state.p1.state_name()).world_aabb(state.p1.x, state.p1.y, state.p1.facing)
	var b := p2_def.current_pushbox(state.p2.state_name()).world_aabb(state.p2.x, state.p2.y, state.p2.facing)
	if not BoxDef.overlaps(a, b):
		return
	var overlap: int = mini(int(a["right"]), int(b["right"])) - maxi(int(a["left"]), int(b["left"]))
	var half: int = overlap / 2
	if state.p1.x <= state.p2.x:
		state.p1.x -= half
		state.p2.x += overlap - half
	else:
		state.p2.x -= half
		state.p1.x += overlap - half


func _clamp_walls() -> void:
	if stage == null:
		return
	var left := stage.left_wall_sub()
	var right := stage.right_wall_sub()
	state.p1.x = clampi(state.p1.x, left, right)
	state.p2.x = clampi(state.p2.x, left, right)
