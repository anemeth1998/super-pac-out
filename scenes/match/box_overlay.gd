class_name BoxOverlay
extends Node2D
## Debug AABB overlay. Red hit, green hurt, blue push.

var match_sim: MatchSim


func _draw() -> void:
	if match_sim == null or not DebugFlags.show_boxes:
		return
	_draw_fighter(match_sim.state.p1, match_sim.p1_def)
	_draw_fighter(match_sim.state.p2, match_sim.p2_def)


func _draw_fighter(fighter: FighterState, def: CharacterDef) -> void:
	_draw_aabb(def.current_pushbox(fighter.state_name()).world_aabb(fighter.x, fighter.y, fighter.facing), Color(0.3, 0.5, 1.0, 0.35))
	_draw_aabb(def.current_hurtbox(fighter.state_name()).world_aabb(fighter.x, fighter.y, fighter.facing), Color(0.2, 0.9, 0.3, 0.4))
	if fighter.state != FighterState.State.ATTACK:
		return
	var move := def.move_by_id(fighter.move_id)
	if move == null or not move.is_active_frame(fighter.state_frame):
		return
	for box in move.hitboxes:
		_draw_aabb(box.world_aabb(fighter.x, fighter.y, fighter.facing), Color(0.95, 0.2, 0.2, 0.55))


func _draw_aabb(aabb: Dictionary, color: Color) -> void:
	var left := Constants.sub_to_px(aabb["left"])
	var bottom := Constants.sub_to_px(aabb["bottom"])
	var right := Constants.sub_to_px(aabb["right"])
	var top := Constants.sub_to_px(aabb["top"])
	var rect := Rect2(left, Constants.FLOOR_SCREEN_Y - top, right - left, top - bottom)
	draw_rect(rect, color)
	draw_rect(rect, Color(color.r, color.g, color.b, 0.9), false, 1.0)
