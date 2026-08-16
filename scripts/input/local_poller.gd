class_name LocalPoller
extends RefCounted
## Maps keyboard + gamepad into InputFrame. Device 0 is P1, device 1 is P2.
## The sim never calls this.

func poll(player: int) -> InputFrame:
	var frame := InputFrame.new()
	if player == 1:
		frame.left = Input.is_physical_key_pressed(KEY_A)
		frame.right = Input.is_physical_key_pressed(KEY_D)
		frame.down = Input.is_physical_key_pressed(KEY_S)
		frame.up = Input.is_physical_key_pressed(KEY_W)
		frame.lp = Input.is_physical_key_pressed(KEY_U)
		frame.mp = Input.is_physical_key_pressed(KEY_I)
		frame.hp = Input.is_physical_key_pressed(KEY_O)
		frame.lk = Input.is_physical_key_pressed(KEY_J)
		frame.mk = Input.is_physical_key_pressed(KEY_K)
		frame.hk = Input.is_physical_key_pressed(KEY_L)
		_apply_joypad(frame, 0)
	else:
		frame.left = Input.is_physical_key_pressed(KEY_LEFT)
		frame.right = Input.is_physical_key_pressed(KEY_RIGHT)
		frame.down = Input.is_physical_key_pressed(KEY_DOWN)
		frame.up = Input.is_physical_key_pressed(KEY_UP)
		frame.lp = Input.is_physical_key_pressed(KEY_KP_7)
		frame.mp = Input.is_physical_key_pressed(KEY_KP_8)
		frame.hp = Input.is_physical_key_pressed(KEY_KP_9)
		frame.lk = Input.is_physical_key_pressed(KEY_KP_4)
		frame.mk = Input.is_physical_key_pressed(KEY_KP_5)
		frame.hk = Input.is_physical_key_pressed(KEY_KP_6)
		_apply_joypad(frame, 1)
	return frame


func _apply_joypad(frame: InputFrame, device: int) -> void:
	if not (device in Input.get_connected_joypads()):
		return
	var stick_x := Input.get_joy_axis(device, JOY_AXIS_LEFT_X)
	var stick_y := Input.get_joy_axis(device, JOY_AXIS_LEFT_Y)
	frame.left = frame.left or Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_LEFT) or stick_x < -0.5
	frame.right = frame.right or Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_RIGHT) or stick_x > 0.5
	frame.down = frame.down or Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_DOWN) or stick_y > 0.5
	frame.up = frame.up or Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_UP) or stick_y < -0.5
	frame.lp = frame.lp or Input.is_joy_button_pressed(device, JOY_BUTTON_X)
	frame.mp = frame.mp or Input.is_joy_button_pressed(device, JOY_BUTTON_Y)
	frame.hp = frame.hp or Input.is_joy_button_pressed(device, JOY_BUTTON_LEFT_SHOULDER)
	frame.lk = frame.lk or Input.is_joy_button_pressed(device, JOY_BUTTON_A)
	frame.hk = frame.hk or Input.is_joy_button_pressed(device, JOY_BUTTON_RIGHT_SHOULDER)
	frame.mk = frame.mk or Input.is_joy_button_pressed(device, JOY_BUTTON_B)
