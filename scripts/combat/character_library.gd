class_name CharacterLibrary
extends RefCounted
## Placeholder roster. Duplicate a builder method, point MatchSim at the new
## CharacterDef, and later swap ColorRects for sprites via sprite_key.
## Frame data lands in data/characters/<id>/; art in assets/characters/<id>/.

static func rook() -> CharacterDef:
	var character := CharacterDef.new()
	character.id = "rook"
	character.display_name = "Rook"
	character.initials = "RK"
	character.color = Color("c43c3c")
	character.max_hp = Constants.DEFAULT_HP
	character.walk_speed = Constants.px_to_sub(4)
	character.jump_velocity = Constants.px_to_sub(13)
	character.gravity = int(Constants.SUBPIXELS * 0.65)
	character.standing_hurt = BoxDef.make(-22, 0, 44, 100)
	character.crouch_hurt = BoxDef.make(-22, 0, 44, 62)
	character.air_hurt = BoxDef.make(-20, 8, 40, 84)
	character.standing_push = BoxDef.make(-16, 0, 32, 100)
	character.crouch_push = BoxDef.make(-16, 0, 32, 62)
	character.moves = MovesetBuilder.build(1.0, 0)
	return character


static func pawn() -> CharacterDef:
	var character := CharacterDef.new()
	character.id = "pawn"
	character.display_name = "Pawn"
	character.initials = "PN"
	character.color = Color("3c6cc4")
	character.max_hp = Constants.DEFAULT_HP
	character.walk_speed = Constants.px_to_sub(3)
	character.jump_velocity = Constants.px_to_sub(12)
	character.gravity = int(Constants.SUBPIXELS * 0.7)
	character.standing_hurt = BoxDef.make(-24, 0, 48, 104)
	character.crouch_hurt = BoxDef.make(-24, 0, 48, 64)
	character.air_hurt = BoxDef.make(-22, 8, 44, 88)
	character.standing_push = BoxDef.make(-18, 0, 36, 104)
	character.crouch_push = BoxDef.make(-18, 0, 36, 64)
	character.moves = MovesetBuilder.build(1.28, 1)
	return character


static func blank_stage() -> StageDef:
	var stage := StageDef.new()
	stage.id = "blank"
	stage.display_name = "Blank Stage"
	stage.width = 2400
	stage.ground_y = 0
	stage.wall_inset = 40
	stage.spawn_left = 700
	stage.spawn_right = 1700
	return stage
