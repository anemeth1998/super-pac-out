extends Node2D
## Training / local 1v1 view. Reads CombatState; never writes fighter numbers.

var match_sim := MatchSim.new()
var loop: CombatLoop
var poller := LocalPoller.new()
var dummy := DummyController.new()
var p1_view: FighterView
var p2_view: FighterView
var overlay: BoxOverlay
var hud: TrainingHud
var camera: Camera2D
var stage: StageDef


func _ready() -> void:
	stage = CharacterLibrary.blank_stage()
	match_sim.setup(CharacterLibrary.rook(), CharacterLibrary.pawn(), stage)
	match_sim.infinite_hp = DebugFlags.infinite_hp
	loop = CombatLoop.new(match_sim)
	_build_stage()
	p1_view = _make_fighter_view(match_sim.p1_def)
	p2_view = _make_fighter_view(match_sim.p2_def)
	overlay = BoxOverlay.new()
	overlay.match_sim = match_sim
	add_child(overlay)
	hud = TrainingHud.new()
	add_child(hud)
	hud.setup(match_sim.p1_def, match_sim.p2_def)
	camera = Camera2D.new()
	camera.enabled = true
	add_child(camera)
	camera.make_current()
	_present()


func _process(delta: float) -> void:
	dummy.crouch = DebugFlags.dummy_crouch
	match_sim.infinite_hp = DebugFlags.infinite_hp
	var p1 := poller.poll(1)
	var p2 := poller.poll(2) if DebugFlags.p2_human else dummy.poll()
	loop.advance(delta, p1, p2)
	_present()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_F1:
			DebugFlags.show_boxes = not DebugFlags.show_boxes
		KEY_F2, KEY_R:
			_reset()
		KEY_F3:
			DebugFlags.infinite_hp = not DebugFlags.infinite_hp
			match_sim.infinite_hp = DebugFlags.infinite_hp
		KEY_F5:
			DebugFlags.p2_human = not DebugFlags.p2_human
		KEY_F6:
			DebugFlags.dummy_crouch = not DebugFlags.dummy_crouch


func _reset() -> void:
	match_sim.reset()
	match_sim.infinite_hp = DebugFlags.infinite_hp
	loop.accumulator = 0.0
	loop.last_state = match_sim.state


func _present() -> void:
	var state := match_sim.state
	p1_view.present(state.p1)
	p2_view.present(state.p2)
	overlay.queue_redraw()
	hud.present(state)
	var mid := (Constants.sub_to_px(state.p1.x) + Constants.sub_to_px(state.p2.x)) * 0.5
	var min_x := float(Constants.CAMERA_WIDTH) * 0.5
	var max_x := float(stage.width) - min_x
	camera.position = Vector2(clampf(mid, min_x, max_x), Constants.FLOOR_SCREEN_Y - 280.0)


func _make_fighter_view(def: CharacterDef) -> FighterView:
	var view := FighterView.new()
	add_child(view)
	view.setup(def)
	return view


func _build_stage() -> void:
	var bg := ColorRect.new()
	bg.color = Color("2a2a32")
	bg.position = Vector2(0, 0)
	bg.size = Vector2(stage.width, Constants.CAMERA_HEIGHT + 200)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var floor := ColorRect.new()
	floor.color = Color("3a3a44")
	floor.position = Vector2(0, Constants.FLOOR_SCREEN_Y)
	floor.size = Vector2(stage.width, 220)
	floor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(floor)
	var line := ColorRect.new()
	line.color = Color("5a5a66")
	line.position = Vector2(0, Constants.FLOOR_SCREEN_Y)
	line.size = Vector2(stage.width, 4)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
