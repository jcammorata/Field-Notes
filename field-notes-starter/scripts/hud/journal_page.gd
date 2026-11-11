class_name JournalPage
extends Control
## The field journal, open on one creature's two-page spread, like a
## naturalist's field notebook.
##
## The left page is the kid's own: the creature's field-guide name, a line to
## write their own name for it, and a box to draw it in. The right page holds
## its questions (such as "What does it eat?"), each with a card for every
## kind of thing the kid has found. Tapping a card marks it as the kid's
## guess, and when it's tested its stamp lands on it, so the page shows what
## the kid predicted and what happened. Under them come the hint, once one
## appears, and lines for notes. Kids draw and write with a finger, using the
## tools along the bottom (JournalTools). The arrows turn to other creatures'
## pages.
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

var _shown := ""   # the creature whose spread is open, or "" before any

@onready var _pages: Control = %Pages
@onready var _empty: Control = %Empty
@onready var _title: Label = %Title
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


func _ready() -> void:
	hide()
	(%Close as Button).pressed.connect(close)
	_back.pressed.connect(_turn.bind(-1))
	_next.pressed.connect(_turn.bind(1))
	for pad in _pads:
		pad.tools = _tools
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


## Opens the journal at a creature's spread: the one asked for, else the one
## open last time, else the newest.
func open(creature := "") -> void:
	if creature == "" or not Journal.pages.has(creature):
		creature = _shown if Journal.pages.has(_shown) else ("" if Journal.pages.is_empty() else Journal.pages.back())
	_show(creature)
	opened_once = true
	Journal.mark_read()
	button.seen()
	show()
	get_tree().paused = true


func close() -> void:
	hide()
	get_tree().paused = false


## Turns to the previous (-1) or next (1) creature's spread.
func _turn(step: int) -> void:
	if Journal.pages.size() > 1:
		_show(Journal.pages[wrapi(Journal.pages.find(_shown) + step, 0, Journal.pages.size())])


## Fills the spread with a creature's page.
func _show(creature: String) -> void:
	_shown = creature
	_tools.forget()
	_pages.visible = creature != ""
	_empty.visible = creature == ""
	(%Tray as Control).visible = creature != ""   # nothing to draw on before any page
	_back.visible = Journal.pages.size() > 1
	_next.visible = Journal.pages.size() > 1
	if creature == "":
		return
	_title.text = creature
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
		_add_label(_tip_template, "Things you pick up show up here.")
		return
	var untested := Journal.found.any(func(item: ItemData) -> bool: return Journal.result_of(creature, fact, item) == null)
	if untested:
		_add_label(_tip_template, "Tap what you think, then try it out.")
	var cards := _cards_template.duplicate() as HFlowContainer
	_questions.add_child(cards)
	cards.show()
	for item in Journal.found:
		var card := _card_template.duplicate() as GuessCard
		cards.add_child(card)
		card.show()
		card.show_item(item, Journal.is_guessed(creature, fact, item), Journal.result_of(creature, fact, item))
		card.pressed.connect(_on_card_pressed.bind(card, creature, fact))


func _add_label(template: Label, text: String) -> void:
	var line := template.duplicate() as Label
	line.text = text
	_questions.add_child(line)
	line.show()


## Marks a card as the kid's guess, or takes the guess back, until it's been tested.
func _on_card_pressed(card: GuessCard, creature: String, fact: StringName) -> void:
	if card.result:
		return
	var guessed := not card.guessed
	Journal.set_guess(creature, fact, card.item, guessed)
	card.show_item(card.item, guessed, null)
	card.pop()
