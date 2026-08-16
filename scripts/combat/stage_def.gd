class_name StageDef
extends Resource
## Flat training stage. Gimmicks are Phase 3.

@export var id: String = "blank"
@export var display_name: String = "Blank Stage"
@export var width: int = 2400
@export var ground_y: int = 0
@export var wall_inset: int = 40
@export var spawn_left: int = 600
@export var spawn_right: int = 1800


func left_wall_sub() -> int:
	return Constants.px_to_sub(wall_inset)


func right_wall_sub() -> int:
	return Constants.px_to_sub(width - wall_inset)


func ground_sub() -> int:
	return Constants.px_to_sub(ground_y)


func spawn_left_sub() -> int:
	return Constants.px_to_sub(spawn_left)


func spawn_right_sub() -> int:
	return Constants.px_to_sub(spawn_right)
