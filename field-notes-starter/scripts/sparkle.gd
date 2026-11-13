extends CPUParticles2D
## A one-shot burst of little lights, such as when an item goes into the pack.
## It frees itself when it's done.


func _ready() -> void:
	finished.connect(queue_free)
	# Start at the end of the frame: whoever adds it moves it into place first,
	# so the burst doesn't flash where it was added (the parent's corner).
	set_deferred(&"emitting", true)
