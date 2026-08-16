class_name InputFrame
extends RefCounted
## One frame of held directions and buttons. The sim never reads Godot Input.

var left: bool = false
var right: bool = false
var down: bool = false
var up: bool = false
var lp: bool = false
var mp: bool = false
var hp: bool = false
var lk: bool = false
var mk: bool = false
var hk: bool = false


func dir_x() -> int:
	if left and not right:
		return -1
	if right and not left:
		return 1
	return 0


func dir_y() -> int:
	if down and not up:
		return -1
	if up and not down:
		return 1
	return 0


func button_held(name: String) -> bool:
	match name:
		"lp":
			return lp
		"mp":
			return mp
		"hp":
			return hp
		"lk":
			return lk
		"mk":
			return mk
		"hk":
			return hk
	return false


static func blank() -> InputFrame:
	return InputFrame.new()


static func from_dict(data: Dictionary) -> InputFrame:
	var frame := InputFrame.new()
	frame.left = data.get("left", false)
	frame.right = data.get("right", false)
	frame.down = data.get("down", false)
	frame.up = data.get("up", false)
	frame.lp = data.get("lp", false)
	frame.mp = data.get("mp", false)
	frame.hp = data.get("hp", false)
	frame.lk = data.get("lk", false)
	frame.mk = data.get("mk", false)
	frame.hk = data.get("hk", false)
	return frame
