class_name FighterSim
extends RefCounted
## Per-fighter 60Hz step. No drawing, no Godot physics, no delta.

var hit_id_counter: int = 1


func update_buffer(fighter: FighterState, input: InputFrame) -> void:
	for button in FighterState.BUTTONS:
		var held: bool = input.button_held(button)
		if held and not fighter.prev_buttons[button]:
			fighter.button_buffer[button] = Constants.INPUT_BUFFER_FRAMES
		else:
			fighter.button_buffer[button] = maxi(0, int(fighter.button_buffer[button]) - 1)
		fighter.prev_buttons[button] = held


func tick(fighter: FighterState, def: CharacterDef, input: InputFrame, opponent_x: int) -> void:
	if fighter.state == FighterState.State.DEAD:
		fighter.vx = 0
		fighter.vy = 0
		return

	match fighter.state:
		FighterState.State.HITSTUN:
			_tick_hitstun(fighter)
		FighterState.State.KNOCKDOWN:
			_tick_knockdown(fighter)
		FighterState.State.ATTACK:
			_tick_attack(fighter, def, input, opponent_x)
		FighterState.State.JUMP:
			_tick_air_neutral(fighter, def, input, opponent_x)
		_:
			_tick_ground_neutral(fighter, def, input, opponent_x)

	_integrate(fighter, def)
	_land(fighter, def)


func consume_button(fighter: FighterState) -> String:
	var best := ""
	var best_left := 0
	for button in ["hp", "hk", "mp", "mk", "lp", "lk"]:
		var left: int = int(fighter.button_buffer[button])
		if left > best_left:
			best_left = left
			best = button
	if best_left > 0:
		fighter.button_buffer[best] = 0
		return best
	return ""


func start_attack(fighter: FighterState, move_id: String) -> void:
	fighter.state = FighterState.State.ATTACK
	fighter.state_frame = 0
	fighter.move_id = move_id
	fighter.has_hit = false
	fighter.hit_id = hit_id_counter
	hit_id_counter += 1
	if not fighter.is_airborne():
		fighter.vx = 0


func _tick_ground_neutral(fighter: FighterState, def: CharacterDef, input: InputFrame, opponent_x: int) -> void:
	if fighter.landing_recovery > 0:
		fighter.landing_recovery -= 1
		fighter.vx = 0
		return

	_auto_turn(fighter, opponent_x)
	var button := consume_button(fighter)
	if button != "":
		start_attack(fighter, _ground_move_id(input, button))
		return
	if input.dir_y() > 0:
		_start_jump(fighter, def, input)
		return
	if input.dir_y() < 0:
		fighter.state = FighterState.State.CROUCH
		fighter.vx = 0
		fighter.state_frame += 1
		return
	if input.dir_x() != 0:
		fighter.state = FighterState.State.WALK
		fighter.vx = input.dir_x() * def.walk_speed
		fighter.state_frame += 1
		return
	fighter.state = FighterState.State.IDLE
	fighter.vx = 0
	fighter.state_frame += 1


func _tick_air_neutral(fighter: FighterState, def: CharacterDef, input: InputFrame, _opponent_x: int) -> void:
	var button := consume_button(fighter)
	if button != "":
		start_attack(fighter, "j" + button)
		return
	if input.dir_x() != 0:
		fighter.vx = input.dir_x() * def.walk_speed
	fighter.state_frame += 1


func _tick_attack(fighter: FighterState, def: CharacterDef, input: InputFrame, opponent_x: int) -> void:
	var move := def.move_by_id(fighter.move_id)
	if move == null:
		fighter.state = FighterState.State.IDLE
		fighter.move_id = ""
		return
	if fighter.has_hit:
		var button := consume_button(fighter)
		if button != "":
			var next_id := "j" + button if fighter.is_airborne() else _ground_move_id(input, button)
			var next_move := def.move_by_id(next_id)
			if next_move != null and move.can_gatling_into(next_move):
				if not fighter.is_airborne():
					_auto_turn(fighter, opponent_x)
				start_attack(fighter, next_id)
				return
	fighter.state_frame += 1
	if fighter.state_frame >= move.total_frames():
		fighter.move_id = ""
		fighter.has_hit = false
		if fighter.is_airborne():
			fighter.state = FighterState.State.JUMP
		else:
			fighter.state = FighterState.State.IDLE
		fighter.state_frame = 0


func _tick_hitstun(fighter: FighterState) -> void:
	fighter.hitstun_left -= 1
	if not fighter.is_airborne():
		fighter.vx = fighter.vx * 80 / 100
	fighter.state_frame += 1
	if fighter.hitstun_left <= 0:
		if fighter.hp <= 0:
			fighter.state = FighterState.State.DEAD
		elif fighter.is_airborne():
			fighter.state = FighterState.State.JUMP
		else:
			fighter.state = FighterState.State.IDLE
			fighter.combo_received = 0
		fighter.state_frame = 0
		fighter.vx = 0 if not fighter.is_airborne() else fighter.vx


func _tick_knockdown(fighter: FighterState) -> void:
	fighter.knockdown_left -= 1
	fighter.vx = 0
	fighter.vy = 0
	fighter.y = 0
	fighter.state_frame += 1
	if fighter.knockdown_left <= 0:
		fighter.state = FighterState.State.IDLE
		fighter.combo_received = 0
		fighter.state_frame = 0


func _start_jump(fighter: FighterState, def: CharacterDef, input: InputFrame) -> void:
	fighter.state = FighterState.State.JUMP
	fighter.state_frame = 0
	fighter.vy = def.jump_velocity
	fighter.y = maxi(fighter.y, 1)
	fighter.vx = input.dir_x() * def.walk_speed


func _integrate(fighter: FighterState, def: CharacterDef) -> void:
	if fighter.state == FighterState.State.DEAD:
		return
	if fighter.is_airborne() or fighter.vy != 0 or fighter.state == FighterState.State.JUMP:
		fighter.vy -= def.gravity
		fighter.y += fighter.vy
	fighter.x += fighter.vx


func _land(fighter: FighterState, def: CharacterDef) -> void:
	if fighter.y > 0:
		return
	var was_attacking_air := fighter.state == FighterState.State.ATTACK and def.move_by_id(fighter.move_id) != null and def.move_by_id(fighter.move_id).airborne
	fighter.y = 0
	fighter.vy = 0
	if fighter.state == FighterState.State.JUMP or was_attacking_air:
		fighter.state = FighterState.State.IDLE
		fighter.move_id = ""
		fighter.has_hit = false
		fighter.state_frame = 0
		fighter.landing_recovery = Constants.LANDING_RECOVERY_FRAMES
		fighter.vx = 0
	elif fighter.state == FighterState.State.HITSTUN:
		fighter.vx = fighter.vx * 50 / 100


func _auto_turn(fighter: FighterState, opponent_x: int) -> void:
	if opponent_x == fighter.x:
		return
	fighter.facing = 1 if opponent_x > fighter.x else -1


func _ground_move_id(input: InputFrame, button: String) -> String:
	if input.dir_y() < 0:
		return "2" + button
	return "5" + button
