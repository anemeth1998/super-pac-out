class_name CharacterDef
extends Resource
## Data for one fighter. A new character is a CharacterDef plus later sprites —
## not a fork of FighterSim. See scripts/characters/character_library.gd.

@export var id: String = ""
@export var display_name: String = ""
@export var initials: String = ""
@export var color: Color = Color.WHITE
@export var max_hp: int = Constants.DEFAULT_HP
@export var walk_speed: int = 0
@export var jump_velocity: int = 0
@export var gravity: int = 0
@export var standing_hurt: BoxDef
@export var crouch_hurt: BoxDef
@export var air_hurt: BoxDef
@export var standing_push: BoxDef
@export var crouch_push: BoxDef
@export var moves: Array[MoveDef] = []


func move_by_id(move_id: String) -> MoveDef:
	for move in moves:
		if move.id == move_id:
			return move
	return null


func current_hurtbox(state_name: String) -> BoxDef:
	if state_name == "CROUCH":
		return crouch_hurt
	if state_name == "JUMP" or state_name == "ATTACK_AIR":
		return air_hurt
	return standing_hurt


func current_pushbox(state_name: String) -> BoxDef:
	if state_name == "CROUCH":
		return crouch_push
	return standing_push
