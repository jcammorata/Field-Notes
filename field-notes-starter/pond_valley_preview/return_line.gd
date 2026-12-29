extends Zipline
## Return the empty handle if the player explores again after riding down.
func _ready() -> void:
	super()
	ridden.connect(_send_back)

func _send_back() -> void:
	var tween := create_tween()
	tween.tween_interval(1.0)
	tween.tween_property(self, "_at", ride_from, 2.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
