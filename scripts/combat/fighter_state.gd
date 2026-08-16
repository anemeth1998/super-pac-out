class_name FighterState
extends RefCounted
## Integer fighter snapshot. Phase 4 can copy these fields; do not put Nodes here.

enum State {
	IDLE,
	WALK,
	CROUCH,
	JUMP,
	ATTACK,
	HITSTUN,
	KNOCKDOWN,
	DEAD,
}

const BUTTONS := ["lp", "mp", "hp", "lk", "mk", "hk"]

var x: int = 0
var y: int = 0
var vx: int = 0
var vy: int = 0
var facing: int = 1
var hp: int = Constants.DEFAULT_HP
var state: int = State.IDLE
var state_frame: int = 0
var move_id: String = ""
var hit_id: int = 0
var has_hit: bool = false
var hitstun_left: int = 0
var knockdown_left: int = 0
var landing_recovery: int = 0
var combo_received: int = 0
var button_buffer: Dictionary = {}
var prev_buttons: Dictionary = {}


func _init() -> void:
	for button in BUTTONS:
		button_buffer[button] = 0
		prev_buttons[button] = false


func is_airborne() -> bool:
	return y > 0


func is_dead() -> bool:
	return state == State.DEAD


func state_name() -> String:
	if state == State.ATTACK:
		if is_airborne() or move_id.begins_with("j"):
			return "ATTACK_AIR"
		if move_id.begins_with("2"):
			return "CROUCH"
		return "ATTACK"
	match state:
		State.IDLE:
			return "IDLE"
		State.WALK:
			return "WALK"
		State.CROUCH:
			return "CROUCH"
		State.JUMP:
			return "JUMP"
		State.ATTACK:
			return "ATTACK"
		State.HITSTUN:
			return "HITSTUN"
		State.KNOCKDOWN:
			return "KNOCKDOWN"
		State.DEAD:
			return "DEAD"
	return "IDLE"


func copy_from(other: FighterState) -> void:
	x = other.x
	y = other.y
	vx = other.vx
	vy = other.vy
	facing = other.facing
	hp = other.hp
	state = other.state
	state_frame = other.state_frame
	move_id = other.move_id
	hit_id = other.hit_id
	has_hit = other.has_hit
	hitstun_left = other.hitstun_left
	knockdown_left = other.knockdown_left
	landing_recovery = other.landing_recovery
	combo_received = other.combo_received
	button_buffer = other.button_buffer.duplicate()
	prev_buttons = other.prev_buttons.duplicate()
