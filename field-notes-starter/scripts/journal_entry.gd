class_name JournalEntry
extends RefCounted
## One idea the kid tested on a creature, such as "the Bubble Toad eats a
## leaf: ruled out". The journal keeps a list of these.

var creature := ""            # the creature's journal name, such as "Bubble Toad"
var fact: StringName = &""    # what kind of idea, such as &"eats"
var item: ItemData            # what the kid tried
var confirmed := false        # true for "Confirmed", false for "Ruled out"
