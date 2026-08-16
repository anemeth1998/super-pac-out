class_name Constants
extends Object
## Shared combat units. Positions live in integer subpixels so Phase 4 can
## roll this same sim back without rewriting movement or collision.

const SUBPIXELS := 65536
const FPS := 60
const FRAME_DURATION := 1.0 / 60.0
const MAX_CATCHUP_TICKS := 4

const DEFAULT_HP := 10000
const DAMAGE_SCALE_PER_HIT := 0.9
const INPUT_BUFFER_FRAMES := 8
const LANDING_RECOVERY_FRAMES := 2
const KNOCKDOWN_FRAMES := 30

const CAMERA_WIDTH := 1280
const CAMERA_HEIGHT := 720
const FLOOR_SCREEN_Y := 560

static func px_to_sub(pixels: int) -> int:
	return pixels * SUBPIXELS


static func sub_to_px(subpixels: int) -> float:
	return float(subpixels) / float(SUBPIXELS)


static func scaled_damage(base: int, combo_hits: int) -> int:
	var scale := 1.0
	for _i in range(maxi(combo_hits - 1, 0)):
		scale *= DAMAGE_SCALE_PER_HIT
	return maxi(1, int(round(float(base) * scale)))
