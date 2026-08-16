class_name DummyController
extends RefCounted
## Training dummy. Emits the same InputFrame the human poller does.

var crouch: bool = false


func poll() -> InputFrame:
	var frame := InputFrame.new()
	frame.down = crouch
	return frame
