class_name TrainingHud
extends CanvasLayer
## Training HUD. Built in code so the scene file stays a thin wrapper.

var p1_def: CharacterDef
var p2_def: CharacterDef
var p1_fill: ColorRect
var p2_fill: ColorRect
var p1_name: Label
var p2_name: Label
var p1_hp: Label
var p2_hp: Label
var combo: Label
var frame_data: Label
var help: Label


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	p1_name = _label(root, Vector2(40, 16), Vector2(300, 24), "P1")
	p2_name = _label(root, Vector2(940, 16), Vector2(300, 24), "P2")
	p2_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var p1_back := _bar_back(root, Vector2(40, 44))
	p1_fill = ColorRect.new()
	p1_fill.color = Color("c43c3c")
	p1_fill.position = Vector2.ZERO
	p1_fill.size = Vector2(420, 22)
	p1_back.add_child(p1_fill)

	var p2_back := _bar_back(root, Vector2(820, 44))
	p2_fill = ColorRect.new()
	p2_fill.color = Color("3c6cc4")
	p2_fill.position = Vector2.ZERO
	p2_fill.size = Vector2(420, 22)
	p2_back.add_child(p2_fill)

	p1_hp = _label(root, Vector2(40, 70), Vector2(200, 20), "10000")
	p2_hp = _label(root, Vector2(1040, 70), Vector2(200, 20), "10000")
	p2_hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	combo = _label(root, Vector2(490, 80), Vector2(300, 36), "")
	combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	frame_data = _label(root, Vector2(40, 640), Vector2(800, 24), "last move: —")
	help = _label(root, Vector2(40, 668), Vector2(1200, 24), "")
	help.add_theme_font_size_override("font_size", 14)


func setup(a: CharacterDef, b: CharacterDef) -> void:
	p1_def = a
	p2_def = b
	p1_name.text = "%s  %s" % [a.initials, a.display_name]
	p2_name.text = "%s  %s" % [b.display_name, b.initials]


func present(state: CombatState) -> void:
	if p1_def == null or p1_fill == null:
		return
	_fill(p1_fill, state.p1.hp, p1_def.max_hp, false)
	_fill(p2_fill, state.p2.hp, p2_def.max_hp, true)
	p1_hp.text = str(state.p1.hp)
	p2_hp.text = str(state.p2.hp)
	combo.text = "%d HIT" % state.combo if state.combo >= 2 else ""
	frame_data.text = _move_line(state)
	help.text = _help_text()


func _fill(bar: ColorRect, hp: int, max_hp: int, from_right: bool) -> void:
	var ratio := clampf(float(hp) / float(max_hp), 0.0, 1.0)
	var width := 420.0 * ratio
	bar.size = Vector2(width, 22)
	bar.position.x = 420.0 - width if from_right else 0.0


func _move_line(state: CombatState) -> String:
	if state.last_move_id == "":
		return "last move: —"
	var def := p1_def if state.combo_side != 2 else p2_def
	var move := def.move_by_id(state.last_move_id)
	if move == null:
		return "last move: %s" % state.last_move_id
	return "last move: %s  %d/%d/%d  dmg %d  stun %d  stop %d" % [
		move.id, move.startup, move.active, move.recovery, move.damage, move.hitstun, move.hitstop
	]


func _help_text() -> String:
	var p2 := "HUMAN" if DebugFlags.p2_human else "DUMMY"
	var dummy := "CROUCH" if DebugFlags.dummy_crouch else "STAND"
	var boxes := "ON" if DebugFlags.show_boxes else "OFF"
	var hp := "INF" if DebugFlags.infinite_hp else "ON"
	return "F5 P2:%s   F6 dummy:%s   F1 boxes:%s   F3 HP:%s   F2/R reset   P1 WASD+UIO/JKL   P2 arrows+numpad" % [p2, dummy, boxes, hp]


func _bar_back(parent: Control, pos: Vector2) -> ColorRect:
	var back := ColorRect.new()
	back.color = Color(0.08, 0.08, 0.1, 0.9)
	back.position = pos
	back.size = Vector2(420, 22)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(back)
	return back


func _label(parent: Control, pos: Vector2, size: Vector2, text: String) -> Label:
	var label := Label.new()
	label.position = pos
	label.size = size
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label
