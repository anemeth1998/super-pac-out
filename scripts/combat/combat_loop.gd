class_name CombatLoop
extends RefCounted
## Fixed 60fps combat clock. Rendering may run at any rate; simulation does not.
## Do not put combat logic in _physics_process. Do not start netcode here.

var accumulator: float = 0.0
var match_sim: MatchSim
var last_state: CombatState


func _init(sim: MatchSim) -> void:
	match_sim = sim
	last_state = sim.state


func advance(delta: float, p1: InputFrame, p2: InputFrame) -> CombatState:
	accumulator += delta
	var steps := 0
	while accumulator >= Constants.FRAME_DURATION and steps < Constants.MAX_CATCHUP_TICKS:
		last_state = match_sim.tick(p1, p2)
		accumulator -= Constants.FRAME_DURATION
		steps += 1
	if steps >= Constants.MAX_CATCHUP_TICKS:
		accumulator = 0.0
	return last_state
