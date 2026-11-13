class_name JournalPage
extends Control
## The field journal, open on one creature's two-page spread, like a
## naturalist's field notebook.
##
## The left page is the kid's own. At the top, the creature's sign in the
## ancients' writing (CreatureSign), sketched in pencil: the sign is its name,
## which the kid can't read until the creature is discovered, when the name
## writes itself in beside it (CreatureTitle). Below come a line to
## write the kid's own name for it, and a box to draw it in. The right page holds its questions (such
## as "What does it eat?"), each with a card for every kind of thing the kid
## has found (items picked up, and glowmoths once the kid has met one).
## Tapping a card marks it as the kid's guess, and when it's tested its stamp
## lands on it, so the page shows what the kid predicted and what happened.
## Under them come the hint, once one appears, and lines for notes. At the
## foot (DiscoveryRow), a badge for each step to discovering the creature (a
## name, a picture, what it eats) fills in as the kid does it, and once all
## three are done the kid presses the stamp to seal the page "Discovered":
## then the sign glows and the creature's name writes itself in beside it
## ("Now you can read its name!"). Once what it eats is confirmed, the other
## cards close: the question is answered.
## Kids draw and write with a finger, using the tools along the bottom
## (JournalTools). The arrows turn the page (PageTurn) to other creatures.
##
## Two tabs on the book's edge switch between the creature pages and the
## scratch pages: five spreads of lined paper, free for anything the kid wants
## to write or draw, there from the very start (the first one opens with
## "This journal belongs to", where the kid writes their name); the arrows turn through them,
## and dots show which is open. The open tab sticks out further. Like
## everything in the journal, the scratch pages live only while the game runs.
##
## It opens from the journal button, from tapping a creature's "?", by itself
## after the very first stamp, and with the journal key (J), which also closes
## it, as does Esc. Opening it pauses the game.

## The question each kind of idea answers.
const QUESTIONS := {&"eats": "What does it eat?"}

## The journal button, which stops showing its dot once the page is open.
@export var button: JournalButton

## Whether the kid has opened the journal at least once.
var opened_once := false

var _shown := ""          # the creature whose spread is open, or "" before any
var _on_scratch := false  # the scratch pages are open rather than a creature's
var _scratch_page := 0    # the scratch page open, or last open
var _turning := false     # a page is turning

## How much further the open tab sticks out than the other, in px.
const TAB_OUT := 14.0

@onready var _pages: Control = %Pages
@onready var _empty: Control = %Empty
@onready var _title: CreatureTitle = %Title
@onready var _sign: CreatureSign = %Sign
@onready var _pads: Array[SketchPad] = [%NamePad, %DrawingPad, %NotesPad]
@onready var _questions: VBoxContainer = %Questions
@onready var _question_template := _questions.get_node(^"QuestionTemplate") as Label
@onready var _tip_template := _questions.get_node(^"TipTemplate") as Label
@onready var _cards_template := _questions.get_node(^"CardsTemplate") as HFlowContainer
@onready var _card_template := _questions.get_node(^"CardTemplate") as GuessCard
@onready var _hint: Label = %Hint
@onready var _tools: JournalTools = %Tools
@onready var _back: Button = %Back
@onready var _next: Button = %Next
@onready var _scratch: Control = %Scratch
@onready var _scratch_pads: Array[SketchPad] = [%ScratchLeft, %ScratchRight]
@onready var _creatures_tab: Button = %CreaturesTab
@onready var _scratch_tab: Button = %ScratchTab
@onready var _tab_x: float = _creatures_tab.position.x   # where a tab sits tucked in
@onready var _discovery: DiscoveryRow = %Discovery
@onready var _page_turn: PageTurn = %PageTurn
@onready var _dots: PageDots = %ScratchDots
@onready var _owner_row: Control = %OwnerRow
@onready var _owner_pad: SketchPad = %OwnerPad


func _ready() -> void:
	hide()
	(%Close as Button).pressed.connect(close)
	_back.pressed.connect(_turn.bind(-1))
	_next.pressed.connect(_turn.bind(1))
	for pad in _pads + _scratch_pads + [_owner_pad]:
		pad.tools = _tools
	_creatures_tab.pressed.connect(_switch.bind(false))
	_scratch_tab.pressed.connect(_switch.bind(true))
	_tools.changed.connect(_show_discovery)
	_discovery.stamp_pressed.connect(_on_stamp_pressed)
	_dots.count = Journal.SCRATCH_PAGES
	Journal.page_requested.connect(func(creature: String) -> void: open(creature))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(&"journal"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Opens the journal: at a creature's spread if one is asked for (its "?"
## was tapped), else where the kid left it: the scratch pages, or the
## creature open last time, else the newest.
func open(creature := "") -> void:
	if creature != "":
		_on_scratch = false
	if _on_scratch:
		_show_scratch()
	else:
		_show(_creature_to_show(creature))
	opened_once = true
	Journal.mark_read()
	button.seen()
	show()
	get_tree().paused = true


func close() -> void:
	if _turning:
		return
	hide()
	get_tree().paused = false


## Where the page's sign is on screen, for the NameReveal's sign to land on.
func sign_rect() -> Rect2:
	return _sign.get_global_rect()


## The pencil the page's sign is drawn in.
func sign_ink() -> Color:
	return _sign.ink


## Hides the page's sign while the NameReveal's flies onto it.
func hide_sign() -> void:
	_sign.modulate.a = 0.0


func show_sign() -> void:
	_sign.modulate.a = 1.0


## The creature to show: the one asked for, else the one open last time, else
## the newest, or "" before any.
func _creature_to_show(creature := "") -> String:
	if Journal.pages.has(creature):
		return creature
	if Journal.pages.has(_shown):
		return _shown
	return "" if Journal.pages.is_empty() else Journal.pages.back()


## A tab was tapped: the scratch pages, or back to the creatures.
func _switch(to_scratch: bool) -> void:
	if to_scratch == _on_scratch:
		return
	_on_scratch = to_scratch
	if to_scratch:
		_show_scratch()
	else:
		_show(_creature_to_show())


## Opens the scratch pages, at the one open last.
func _show_scratch() -> void:
	_tools.forget()
	_pages.hide()
	_empty.hide()
	_scratch.show()
	_dots.show()
	_dots.current = _scratch_page
	(%Tray as Control).show()
	for arrow: Button in [_back, _next]:
		arrow.visible = true
	_set_arrow(_back, _scratch_page > 0)
	_set_arrow(_next, _scratch_page < Journal.SCRATCH_PAGES - 1)
	for pad in _scratch_pads:
		pad.show_marks(Journal.scratch_for(_scratch_page, pad.area))
	# The first page is the journal's own: "This journal belongs to", and the
	# kid's name, which their thoughts show.
	_owner_row.visible = _scratch_page == 0
	_owner_pad.show_marks(Journal.owner_name)
	_mark_tabs()


## An arrow that can't turn any further fades and stops working.
func _set_arrow(arrow: Button, works: bool) -> void:
	arrow.disabled = not works
	arrow.modulate.a = 1.0 if works else 0.3


## The open tab sticks out further and shows its full color; the other tucks
## in, a little darker.
func _mark_tabs() -> void:
	for tab: Button in [_creatures_tab, _scratch_tab]:
		var open_one: bool = (tab == _scratch_tab) == _on_scratch
		tab.position.x = _tab_x + (TAB_OUT if open_one else 0.0)
		tab.modulate = Color.WHITE if open_one else Color(0.78, 0.76, 0.74)


## Turns the page back (-1) or on (1): through the scratch pages, or to the
## previous or next creature's spread.
func _turn(step: int) -> void:
	if _turning:
		return
	var swap: Callable
	if _on_scratch:
		var to := clampi(_scratch_page + step, 0, Journal.SCRATCH_PAGES - 1)
		if to == _scratch_page:
			return
		swap = func() -> void:
			_scratch_page = to
			_show_scratch()
	elif Journal.pages.size() > 1:
		var creature := Journal.pages[wrapi(Journal.pages.find(_shown) + step, 0, Journal.pages.size())]
		swap = func() -> void: _show(creature)
	else:
		return
	var spread := (%Spread as Control).get_global_rect().grow(-6.0)   # inside its border
	var half := spread.size.x / 2.0
	var left := Rect2(spread.position, Vector2(half, spread.size.y))
	var right := Rect2(spread.position + Vector2(half, 0.0), Vector2(half, spread.size.y))
	# The close button and the page dots sit over the pages: out of the way for
	# a frame, so the picture of the turning page doesn't carry them along.
	var close_button := %Close as Control
	var dots_shown := _dots.visible
	_turning = true
	close_button.hide()
	_dots.hide()
	await RenderingServer.frame_post_draw
	await _page_turn.turn(step > 0, left, right, swap)
	close_button.show()
	_dots.visible = dots_shown and _on_scratch
	_turning = false


## Fills the spread with a creature's page.
func _show(creature: String) -> void:
	_shown = creature
	_tools.forget()
	_scratch.hide()
	_dots.hide()
	_mark_tabs()
	_set_arrow(_back, true)
	_set_arrow(_next, true)
	_pages.visible = creature != ""
	_empty.visible = creature == ""
	(%Tray as Control).visible = creature != ""   # nothing to draw on before any page
	_back.visible = Journal.pages.size() > 1
	_next.visible = Journal.pages.size() > 1
	if creature == "":
		return
	var symbol: Texture2D = Journal.symbols.get(creature)
	if Journal.discoveries.has(creature):
		_title.show_name(creature)
	else:
		_title.show_unread()
	if Journal.introduced.has(creature):
		_sign.show_sign(symbol)
	else:   # the first time its page shows (the NameReveal didn't bring it): its sign sketches itself in
		Journal.introduced.append(creature)
		_sign.show_sign(symbol, false)
		_sign.draw_in()
	_show_discovery()
	for pad in _pads:
		pad.show_marks(Journal.marks_for(creature, pad.area))
	for child in _questions.get_children():
		if not [_question_template, _tip_template, _cards_template, _card_template].has(child):
			child.free()
	for fact: StringName in Journal.questions.get(creature, []):
		_add_question(creature, fact)
	_hint.visible = Journal.hints.has(creature)
	_hint.text = "Hint: %s" % Journal.hints.get(creature, "")


## One question with a card for everything the kid has found.
func _add_question(creature: String, fact: StringName) -> void:
	_add_label(_question_template, QUESTIONS.get(fact, String(fact)))
	if Journal.found.is_empty():
		_add_label(_tip_template, "Things you find show up here.")
		return
	var untested := Journal.found.any(func(item: ItemData) -> bool: return Journal.result_of(creature, fact, item) == null)
	var answered := Journal.found.any(func(item: ItemData) -> bool:
		var result := Journal.result_of(creature, fact, item)
		return result != null and result.confirmed)
	if answered:
		pass   # no more guessing: the other cards close
	elif untested:
		_add_label(_tip_template, "Tap what you think, then try it out.")
	else:
		_add_label(_tip_template, "Look around for more things to try.")
	var cards := _cards_template.duplicate() as HFlowContainer
	_questions.add_child(cards)
	cards.show()
	for item in Journal.found:
		var card := _card_template.duplicate() as GuessCard
		cards.add_child(card)
		card.show()
		var result := Journal.result_of(creature, fact, item)
		card.show_item(item, Journal.is_guessed(creature, fact, item), result)
		card.close_guessing(answered and result == null)
		card.pressed.connect(_on_card_pressed.bind(card, creature, fact))


func _add_label(template: Label, text: String) -> void:
	var line := template.duplicate() as Label
	line.text = text
	_questions.add_child(line)
	line.show()


## The steps to discovering the open creature, and its seal.
func _show_discovery() -> void:
	if _shown != "" and not _on_scratch:
		_discovery.show_steps(Journal.discovery_steps(_shown), Journal.can_discover(_shown), Journal.discoveries.has(_shown))


## The kid pressed the stamp: the page is sealed "Discovered", and now the
## kid can read the creature's sign: it glows, and its name writes itself in.
func _on_stamp_pressed() -> void:
	var creature := _shown
	Journal.discover(creature)
	if not Journal.discoveries.has(creature):
		return
	await _discovery.slam()
	await get_tree().create_timer(0.3).timeout
	if _shown != creature:
		return   # the kid turned away; the page shows the name next time
	_sign.pulse()
	_title.say("Now you can read its name!", 2.8)
	await _title.write_name(creature)


## Marks a card as the kid's guess, or takes the guess back, until it's been tested.
func _on_card_pressed(card: GuessCard, creature: String, fact: StringName) -> void:
	if card.result:
		return
	var guessed := not card.guessed
	Journal.set_guess(creature, fact, card.item, guessed)
	card.show_item(card.item, guessed, null)
	card.pop()
