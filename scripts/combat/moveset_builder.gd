class_name MovesetBuilder
extends RefCounted
## Builds the 18 placeholder normals. Custom characters can ignore this and
## attach their own Array[MoveDef] on CharacterDef.

static func build(range_scale: float, startup_add: int) -> Array[MoveDef]:
	var moves: Array[MoveDef] = []
	var templates: Array = [
		{"btn": "lp", "str": MoveDef.Strength.LIGHT, "st": 4, "ac": 2, "rec": 7, "dmg": 300, "stun": 12, "stop": 8, "kb": 2, "w": 42, "h": 24, "x": 18, "y": 72},
		{"btn": "mp", "str": MoveDef.Strength.MEDIUM, "st": 6, "ac": 3, "rec": 12, "dmg": 550, "stun": 16, "stop": 10, "kb": 4, "w": 52, "h": 28, "x": 20, "y": 70},
		{"btn": "hp", "str": MoveDef.Strength.HEAVY, "st": 8, "ac": 4, "rec": 18, "dmg": 800, "stun": 22, "stop": 12, "kb": 8, "w": 58, "h": 32, "x": 22, "y": 68},
		{"btn": "lk", "str": MoveDef.Strength.LIGHT, "st": 5, "ac": 3, "rec": 8, "dmg": 350, "stun": 12, "stop": 8, "kb": 3, "w": 46, "h": 22, "x": 16, "y": 20},
		{"btn": "mk", "str": MoveDef.Strength.MEDIUM, "st": 7, "ac": 3, "rec": 14, "dmg": 600, "stun": 18, "stop": 10, "kb": 5, "w": 56, "h": 24, "x": 18, "y": 18},
		{"btn": "hk", "str": MoveDef.Strength.HEAVY, "st": 10, "ac": 4, "rec": 20, "dmg": 900, "stun": 24, "stop": 12, "kb": 10, "w": 64, "h": 26, "x": 20, "y": 16},
	]
	for row_variant in templates:
		var row: Dictionary = row_variant
		var btn: String = str(row["btn"])
		moves.append(_make_move("5" + btn, row, range_scale, startup_add, 0, false, false))
		var crouch_row: Dictionary = row.duplicate()
		crouch_row["y"] = mini(int(row["y"]), 36)
		crouch_row["h"] = mini(int(row["h"]), 28)
		var sweep: bool = btn == "hk"
		if sweep:
			crouch_row["stun"] = 8
		moves.append(_make_move("2" + btn, crouch_row, range_scale, startup_add, 1, sweep, false))
		var jump_row: Dictionary = row.duplicate()
		jump_row["y"] = 40
		jump_row["x"] = int(row["x"]) + 4
		jump_row["rec"] = maxi(int(row["rec"]) - 4, 4)
		moves.append(_make_move("j" + btn, jump_row, range_scale, startup_add, 0, false, true))
	return moves


static func _make_move(id: String, row: Dictionary, range_scale: float, startup_add: int, extra_startup: int, knocks_down: bool, airborne: bool) -> MoveDef:
	var move := MoveDef.new()
	move.id = id
	move.sprite_key = id
	move.startup = int(row["st"]) + startup_add + extra_startup
	move.active = int(row["ac"])
	move.recovery = int(row["rec"])
	move.damage = int(row["dmg"])
	move.hitstun = int(row["stun"])
	move.hitstop = int(row["stop"])
	move.knockback = int(row["kb"])
	move.knocks_down = knocks_down
	move.strength = row["str"] as MoveDef.Strength
	move.airborne = airborne
	var width := int(round(float(row["w"]) * range_scale))
	var x := int(round(float(row["x"]) * range_scale))
	move.hitboxes = [BoxDef.make(x, int(row["y"]), width, int(row["h"]))]
	return move
