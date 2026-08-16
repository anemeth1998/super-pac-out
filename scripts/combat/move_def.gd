class_name MoveDef
extends Resource
## One attack. Frame data is integers at 60fps. sprite_key is unused until Imagine art lands.

enum Strength { LIGHT, MEDIUM, HEAVY }

@export var id: String = ""
@export var sprite_key: String = ""
@export var startup: int = 4
@export var active: int = 2
@export var recovery: int = 8
@export var damage: int = 300
@export var hitstun: int = 12
@export var hitstop: int = 8
@export var knockback: int = 2
@export var knocks_down: bool = false
@export var strength: Strength = Strength.LIGHT
@export var airborne: bool = false
@export var hitboxes: Array[BoxDef] = []


func total_frames() -> int:
	return startup + active + recovery


func is_active_frame(state_frame: int) -> bool:
	return state_frame >= startup and state_frame < startup + active


func can_gatling_into(other: MoveDef) -> bool:
	return other.strength > strength
