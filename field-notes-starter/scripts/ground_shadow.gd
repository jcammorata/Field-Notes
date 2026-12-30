class_name GroundShadow
extends Sprite2D
## A soft shadow on the ground under a creature that floats off it, such as the
## Bubble Toad once it's full. It stays on the ground and shows only once the
## creature is up: none while it sits (the kid has no shadow either), fading in
## as it rises, then a little smaller and fainter the higher it goes.
##
## Its picture, size, place and darkness (the opacity of its Modulate) are set
## on the node, and the editor shows it that way so it can be tuned. While the
## game runs, this scales those down.

## The bone whose height it follows, such as the toad's Body bone (which its
## Float bone carries up, and which dips when the kid lands on it).
@export var follow: Bone2D
## How far up the creature must be, in this node's parent's px, for the shadow
## to show in full.
@export var show_by := 6.0
## How far up it must be for the shadow to be at its smallest and faintest...
@export var high := 30.0
## ...and how big and how dark it is then, as shares of its size and darkness.
@export_range(0.0, 1.0) var smallest := 0.8
@export_range(0.0, 1.0) var faintest := 0.7

var _size := Vector2.ONE   # its size and darkness as set on the node
var _darkness := 1.0


func _ready() -> void:
	process_priority = 10   # after the AnimationPlayer has moved the bone this frame
	_size = scale
	_darkness = modulate.a
	_update()


func _process(_delta: float) -> void:
	_update()


func _update() -> void:
	if follow == null:
		return
	var lift := _lift()
	var up := clampf(lift / high, 0.0, 1.0)
	scale = _size * lerpf(1.0, smallest, up)
	modulate.a = _darkness * smoothstep(0.0, show_by, lift) * lerpf(1.0, faintest, up)


## How far `follow` is above its rest place (where it is with every bone at
## rest), in this node's parent's px.
func _lift() -> float:
	var rest := Transform2D.IDENTITY
	var node: Node = follow
	while node is Bone2D:
		rest = (node as Bone2D).rest * rest
		node = node.get_parent()
	var parent := get_parent() as Node2D
	var at_rest := parent.to_local((node as Node2D).to_global(rest.origin))
	return at_rest.y - parent.to_local(follow.global_position).y
