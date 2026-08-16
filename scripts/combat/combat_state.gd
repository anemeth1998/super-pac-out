class_name CombatState
extends RefCounted
## Whole-match snapshot the view reads. Simulation writes; drawing never writes.

var frame: int = 0
var hitstop_left: int = 0
var combo: int = 0
var combo_side: int = 0
var last_move_id: String = ""
var frozen: bool = false
var p1: FighterState = FighterState.new()
var p2: FighterState = FighterState.new()


func fighter(side: int) -> FighterState:
	return p1 if side == 1 else p2


func opponent(side: int) -> FighterState:
	return p2 if side == 1 else p1
