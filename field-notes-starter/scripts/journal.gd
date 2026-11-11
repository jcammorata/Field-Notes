extends Node
## The field journal (an autoload, so the whole game shares it). Each
## creature the kid meets gets a page with its open questions (such as "What
## does it eat?") and every idea tested on it, confirmed or ruled out. That's
## the game layer. The kid's own layer sits beside it: a drawing of the
## creature, a name for it and notes, all by hand, and the guesses the kid
## marks before testing. Creatures announce what happens with their signals;
## the journal listens to every creature that enters the game, and the HUD
## listens to the journal.
##
## Everything here lives only while the game runs: nothing is saved or sent.

## Sent when a new result is written down.
signal stamped(entry: JournalEntry)
## Sent when a page should open, such as after the kid taps a creature's "?".
signal page_requested(creature: String)
## Sent when a creature's hint appears on its page, after four wrong offers.
signal hint_unlocked(creature: String)

## Every result so far, oldest first.
var entries: Array[JournalEntry] = []
## The creatures with a page, in the order the kid met them.
var pages: Array[String] = []
## Each creature's open questions, such as [&"eats"].
var questions := {}
## Each creature's hint, once it has appeared.
var hints := {}
## Results the kid hasn't looked at yet; the journal button shows a dot.
var unread := 0
## The kid's own marks on each page, as SketchPad strokes:
## creature -> area (&"drawing", &"name" or &"notes") -> its strokes.
var marks := {}
## The kid's guesses: creature -> fact -> the items they think are right.
var guesses := {}
## Every kind of item the kid has found, in the order found. Each becomes a
## card the kid can guess with on a creature's page.
var found: Array[ItemData] = []


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	# When the game starts, the first scene enters before this runs, so its
	# creatures have already been added: look through what's there too.
	_watch_tree(get_tree().root)
	Backpack.changed.connect(_on_backpack_changed)
	_on_backpack_changed()   # anything already carried counts as found


## Marks everything as seen, when the kid opens the journal.
func mark_read() -> void:
	unread = 0


## The strokes the kid has drawn in one area of a creature's page. The array
## is the journal's own, so a sketch pad can add to it and take from it.
func marks_for(creature: String, area: StringName) -> Array:
	var page: Dictionary = marks.get_or_add(creature, {})
	return page.get_or_add(area, [])


## Whether the kid has marked this item as a guess for one of a creature's questions.
func is_guessed(creature: String, fact: StringName, item: ItemData) -> bool:
	return (guesses.get(creature, {}) as Dictionary).get(fact, []).has(item)


## Marks or unmarks an item as the kid's guess.
func set_guess(creature: String, fact: StringName, item: ItemData, guessed: bool) -> void:
	var page: Dictionary = guesses.get_or_add(creature, {})
	var picked: Array = page.get_or_add(fact, [])
	if guessed and not picked.has(item):
		picked.append(item)
	elif not guessed:
		picked.erase(item)


## What testing an item on a creature showed: the entry, or null if it's untested.
func result_of(creature: String, fact: StringName, item: ItemData) -> JournalEntry:
	for entry in entries:
		if entry.creature == creature and entry.fact == fact and entry.item == item:
			return entry
	return null


func _on_backpack_changed() -> void:
	for item in Backpack.items:
		if not found.has(item):
			found.append(item)


func _watch_tree(node: Node) -> void:
	_on_node_added(node)
	for child in node.get_children():
		_watch_tree(child)


func _on_node_added(node: Node) -> void:
	var creature := node as Creature
	if creature and not creature.guess_tested.is_connected(_on_guess_tested):
		creature.guess_tested.connect(_on_guess_tested)
		creature.spotted.connect(_on_spotted)


func _on_spotted(creature: Creature) -> void:
	_add_page(creature)
	page_requested.emit(creature.display_name)


func _add_page(creature: Creature) -> void:
	if not pages.has(creature.display_name):
		pages.append(creature.display_name)
		questions[creature.display_name] = creature.facts()


func _on_guess_tested(creature: Creature, fact: StringName, item: ItemData, confirmed: bool) -> void:
	_add_page(creature)
	var name := creature.display_name
	# After four wrong offers, the page gets the creature's hint.
	if not confirmed and creature.misses >= 4 and creature.journal_hint != "" and not hints.has(name):
		hints[name] = creature.journal_hint
		hint_unlocked.emit(name)
	# The same idea tried twice is written down once.
	for old in entries:
		if old.creature == name and old.fact == fact and old.item == item:
			return
	var entry := JournalEntry.new()
	entry.creature = name
	entry.fact = fact
	entry.item = item
	entry.confirmed = confirmed
	entries.append(entry)
	unread += 1
	stamped.emit(entry)
