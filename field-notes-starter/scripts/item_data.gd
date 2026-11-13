class_name ItemData
extends Resource
## Something the kid can carry in the backpack, such as a leaf or a rope. A
## small creature that others eat, such as a glowmoth, has one too: it can't
## be carried, but it gets a card on journal pages by its name and picture.
## Make one per kind of item (in the FileSystem dock: right-click › New
## Resource › ItemData) and set its name and picture in the Inspector.

## Its name in the journal, such as "Leaf".
@export var display_name := ""
## Its picture: in the world, in the backpack and in the kid's hand.
@export var icon: Texture2D
