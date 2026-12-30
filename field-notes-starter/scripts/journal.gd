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
## Sent the first time the kid taps a creature's "?": its page starts, and
## the HUD shows its name off (NameReveal) before opening the page.
signal met(creature: Creature)
## Sent when the kid stamps a creature's page "Discovered".
signal discovered(creature: String)
## Sent when a creature's hint appears on its page, after four wrong offers.
signal hint_unlocked(creature: String)
## Sent when a new kind of thing gets a card. from is where on screen the kid
## met it (a glowmoth they tapped), for its card's flight into the journal
## button, or Vector2.INF for an item picked up (that goes into the pack).
signal found_new(thing: ItemData, from: Vector2)

## How many scratch pages the scratch tab has, each a two-page spread.
const SCRATCH_PAGES := 5
## How much ink a name or a picture needs to count toward discovering a
## creature: the total length of its strokes, in px. Any real try counts, and
## what it looks like is never judged.
const NAME_INK := 40.0
const PICTURE_INK := 150.0

## Every result so far, oldest first.
var entries: Array[JournalEntry] = []
## The creatures with a page, in the order the kid met them.
var pages: Array[String] = []
## Each creature's open questions, such as [&"eats"].
var questions := {}
## Each creature's sign in the ancients' writing, from the creature, for its page.
var symbols := {}
## Each creature's hint, once it has appeared.
var hints := {}
## Results the kid hasn't looked at yet; the journal button shows a dot.
var unread := 0
## The kid's own marks on each page, as SketchPad strokes:
## creature -> area (&"drawing", &"name" or &"notes") -> its strokes.
var marks := {}
## The kid's scratch pages, free for anything: page (0 to SCRATCH_PAGES - 1)
## -> side (&"left" or &"right") -> its strokes.
var scratch := {}
## The kid's own name, written by finger on the journal's first page ("This
## journal belongs to"), as strokes; the ThoughtBox shows it above thoughts.
var owner_name: Array = []
## Creatures whose name has been shown off: the reveal when the kid first
## taps their "?", or their page's title writing itself in.
var introduced: Array[String] = []
## Creatures the kid has stamped "Discovered", in order.
var discoveries: Array[String] = []
## The kid's guesses: creature -> fact -> the items they think are right.
var guesses := {}
## Every kind of thing the kid has found, in the order found: items picked
## up, and small creatures the kid has met that others might eat (glowmoths,
## once the kid taps one or they follow the lantern). Each becomes a card the
## kid can guess with on a creature's page.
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


## The strokes on one side of a scratch page, as marks_for() gives a creature's.
func scratch_for(page: int, side: StringName) -> Array:
	var sheet: Dictionary = scratch.get_or_add(page, {})
	return sheet.get_or_add(side, [])


## The steps to discovering a creature, each done or not: a name for it
## (&"name"), a picture of it (&"picture"), and every question on its page
## answered (&"facts": for the Bubble Toad, what it eats).
func discovery_steps(creature: String) -> Dictionary:
	var answered: bool = questions.get(creature, []).all(func(fact: StringName) -> bool:
		return entries.any(func(entry: JournalEntry) -> bool:
			return entry.creature == creature and entry.fact == fact and entry.confirmed))
	return {
		&"name": ink(creature, &"name") >= NAME_INK,
		&"picture": ink(creature, &"drawing") >= PICTURE_INK,
		&"facts": answered,
	}


## Whether every step is done, so the kid can stamp the page "Discovered".
func can_discover(creature: String) -> bool:
	if not pages.has(creature) or discoveries.has(creature):
		return false
	return discovery_steps(creature).values().all(func(done: bool) -> bool: return done)


## The kid stamps a creature's page "Discovered", once every step is done.
func discover(creature: String) -> void:
	if can_discover(creature):
		discoveries.append(creature)
		discovered.emit(creature)


## How much the kid has drawn or written in one area of a creature's page:
## the total length of its strokes, in px.
func ink(creature: String, area: StringName) -> float:
	var total := 0.0
	for stroke: Dictionary in marks_for(creature, area):
		var points: PackedVector2Array = stroke.points
		for i in points.size() - 1:
			total += points[i].distance_to(points[i + 1])
	return total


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


## Adds a kind of thing to the cards, once: an item picked up, or a creature
## the kid has met that others might eat, such as a glowmoth. from: where on
## screen the kid met it, if it wasn't picked up.
func find(thing: ItemData, from := Vector2.INF) -> void:
	if thing and not found.has(thing):
		found.append(thing)
		found_new.emit(thing, from)


func _on_backpack_changed() -> void:
	for item in Backpack.items:
		find(item)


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
	if _add_page(creature):
		met.emit(creature)   # the HUD shows its name off, then opens the page
	else:
		page_requested.emit(creature.display_name)


## Starts a creature's page, unless it has one. Returns true if it's new.
func _add_page(creature: Creature) -> bool:
	if pages.has(creature.display_name):
		return false
	pages.append(creature.display_name)
	questions[creature.display_name] = creature.facts()
	symbols[creature.display_name] = creature.symbol
	return true


func _on_guess_tested(creature: Creature, fact: StringName, item: ItemData, confirmed: bool) -> void:
	_add_page(creature)
	find(item)   # whatever was tested has a card for its stamp to land on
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
