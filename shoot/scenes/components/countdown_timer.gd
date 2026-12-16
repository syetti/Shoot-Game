extends Timer

signal countdown_timeout

func _ready() -> void:
	%msg.text = "READY"
	wait_time = 3

func _process(delta: float) -> void:
	%time.text = str(ceili(time_left))
	if ceili(time_left) == 2:
		%msg.text = "SET"

func reset():
	%msg.text = "READY"
	wait_time = 3

func _on_timeout() -> void:
	%msg.text = "SHOOT"
	emit_signal("countdown_timeout")
