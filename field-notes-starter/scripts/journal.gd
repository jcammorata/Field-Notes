extends Node
## The game layer of the field journal (an autoload, so the whole game
## shares it). Each creature the kid meets gets a page with its open
## questions (such as "What does it eat?") and every idea tested on it,
## confirmed or ruled out. Creatures announce what happens with their
## signals; the journal listens to every creature that enters the game, and
## the HUD listens to the journal.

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


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	# When the game starts, the first scene enters before this runs, so its
	# creatures have already been added: look through what's there too.
	_watch_tree(get_tree().root)


## Marks everything as seen, when the kid opens the journal.
func mark_read() -> void:
	unread = 0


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
