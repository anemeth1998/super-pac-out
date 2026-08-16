class_name BoxDef
extends Resource
## Axis-aligned box in fighter space, authored in pixels.
## Origin is feet-center. x is the left edge when facing right; facing left mirrors around the origin.

@export var x: int = 0
@export var y: int = 0
@export var w: int = 10
@export var h: int = 10


func world_aabb(origin_x: int, origin_y: int, facing: int) -> Dictionary:
	var left: int
	if facing >= 0:
		left = origin_x + Constants.px_to_sub(x)
	else:
		left = origin_x - Constants.px_to_sub(x + w)
	var bottom: int = origin_y + Constants.px_to_sub(y)
	return {
		"left": left,
		"right": left + Constants.px_to_sub(w),
		"bottom": bottom,
		"top": bottom + Constants.px_to_sub(h),
	}


static func overlaps(a: Dictionary, b: Dictionary) -> bool:
	return a["left"] < b["right"] and a["right"] > b["left"] and a["bottom"] < b["top"] and a["top"] > b["bottom"]


static func make(px: int, py: int, width: int, height: int) -> BoxDef:
	var box := BoxDef.new()
	box.x = px
	box.y = py
	box.w = width
	box.h = height
	return box
