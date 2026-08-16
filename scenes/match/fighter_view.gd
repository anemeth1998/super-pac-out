class_name FighterView
extends Node2D
## Placeholder body. Swap this ColorRect for a Sprite2D keyed by MoveDef.sprite_key
## under assets/characters/<id>/.

var def: CharacterDef
var body := ColorRect.new()
var initials := Label.new()


func _ready() -> void:
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	initials.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	initials.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	initials.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)
	add_child(initials)


func setup(character: CharacterDef) -> void:
	def = character
	body.color = character.color
	initials.text = character.initials


func present(fighter: FighterState) -> void:
	if def == null:
		return
	var hurt := def.current_hurtbox(fighter.state_name())
	var px := Constants.sub_to_px(fighter.x)
	var py := Constants.sub_to_px(fighter.y)
	position = Vector2(px, Constants.FLOOR_SCREEN_Y - py)
	var aabb := hurt.world_aabb(fighter.x, fighter.y, fighter.facing)
	body.position = Vector2(Constants.sub_to_px(aabb["left"]) - px, -float(hurt.h))
	body.size = Vector2(hurt.w, hurt.h)
	initials.position = body.position
	initials.size = body.size
	modulate = Color(1, 1, 1, 1)
	if fighter.state == FighterState.State.HITSTUN:
		modulate = Color(1.0, 0.75, 0.75)
	elif fighter.state == FighterState.State.DEAD:
		modulate = Color(0.4, 0.4, 0.4)
	elif fighter.has_hit:
		modulate = Color(1.0, 1.0, 0.7)
