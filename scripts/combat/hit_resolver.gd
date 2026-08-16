class_name HitResolver
extends RefCounted
## AABB hitbox vs hurtbox. One connected attack cannot hit again until a new move starts.

static func resolve(state: CombatState, p1_def: CharacterDef, p2_def: CharacterDef, infinite_hp: bool) -> void:
	_try_hit(state.p1, p1_def, state.p2, p2_def, state, 1, infinite_hp)
	_try_hit(state.p2, p2_def, state.p1, p1_def, state, 2, infinite_hp)
	if state.p1.state != FighterState.State.HITSTUN and state.p1.state != FighterState.State.KNOCKDOWN:
		if state.combo_side == 2:
			state.combo = 0
	if state.p2.state != FighterState.State.HITSTUN and state.p2.state != FighterState.State.KNOCKDOWN:
		if state.combo_side == 1:
			state.combo = 0


static func _try_hit(attacker: FighterState, atk_def: CharacterDef, defender: FighterState, def_def: CharacterDef, state: CombatState, side: int, infinite_hp: bool) -> void:
	if attacker.state != FighterState.State.ATTACK or attacker.has_hit:
		return
	if defender.state == FighterState.State.DEAD:
		return
	var move := atk_def.move_by_id(attacker.move_id)
	if move == null or not move.is_active_frame(attacker.state_frame):
		return
	var hurt := def_def.current_hurtbox(defender.state_name()).world_aabb(defender.x, defender.y, defender.facing)
	for box in move.hitboxes:
		var hit := box.world_aabb(attacker.x, attacker.y, attacker.facing)
		if BoxDef.overlaps(hit, hurt):
			_apply(attacker, move, defender, state, side, infinite_hp)
			return


static func _apply(attacker: FighterState, move: MoveDef, defender: FighterState, state: CombatState, side: int, infinite_hp: bool) -> void:
	attacker.has_hit = true
	defender.combo_received += 1
	var damage := Constants.scaled_damage(move.damage, defender.combo_received)
	if not infinite_hp:
		defender.hp = maxi(0, defender.hp - damage)
	state.combo = defender.combo_received
	state.combo_side = side
	state.last_move_id = move.id
	state.hitstop_left = maxi(state.hitstop_left, move.hitstop)
	defender.vx = attacker.facing * Constants.px_to_sub(move.knockback)
	defender.vy = 0
	defender.facing = -attacker.facing
	defender.move_id = ""
	defender.has_hit = false
	defender.state_frame = 0
	if defender.hp <= 0:
		defender.state = FighterState.State.DEAD
		defender.hitstun_left = 0
		state.frozen = true
	elif move.knocks_down and not defender.is_airborne():
		defender.state = FighterState.State.KNOCKDOWN
		defender.knockdown_left = Constants.KNOCKDOWN_FRAMES
		defender.y = 0
		defender.vy = 0
		defender.vx = attacker.facing * Constants.px_to_sub(move.knockback)
	else:
		defender.state = FighterState.State.HITSTUN
		defender.hitstun_left = move.hitstun
