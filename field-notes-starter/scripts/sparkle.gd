extends CPUParticles2D
## A one-shot burst of little lights, such as when an item goes into the pack.
## It frees itself when it's done.


func _ready() -> void:
	finished.connect(queue_free)
	emitting = true
