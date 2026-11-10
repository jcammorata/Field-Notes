class_name JournalPage
extends Control
## The field journal page. Each creature the kid has met gets a heading, its
## open question (such as "What does it eat?"), its hint once one appears,
## and every idea tested on it with its stamp; ruled-out ideas stay on the
## page, crossed out. It opens from the journal button, from tapping a
## creature's "?", by itself after the very first stamp, and with the journal
## key (J), which also closes it, as does Esc. Opening it pauses the game.

## The question each kind of idea answers.
const QUESTIONS := {&"eats": "What does it eat?"}
## How each kind of idea reads on the page.
const IDEAS := {&"eats": "Eats %s"}

@export var confirmed_color := Color(0.85, 0.45, 0.1)
@export var ruled_out_color := Color(0.2, 0.42, 0.75)
## The journal button, which stops showing its dot once the page is open.
@export var button: JournalButton

## Whether the kid has opened the journal at least once.
var opened_once := false

@onready var _rows: VBoxContainer = $Paper/Margin/Column/Rows
@onready var _heading: Label = $Paper/Margin/Column/Rows/HeadingTemplate
@onready var _question: Label = $Paper/Margin/Column/Rows/QuestionTemplate
@onready var _hint: Label = $Paper/Margin/Column/Rows/HintTemplate
@onready var _row: Control = $Paper/Margin/Column/Rows/RowTemplate
@onready var _empty: Control = $Paper/Margin/Column/Rows/Empty


func _ready() -> void:
	hide()
	($Paper/Margin/Column/Top/Close as Button).pressed.connect(close)
	Journal.page_requested.connect(func(_creature: String) -> void: open())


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


func open() -> void:
	_fill()
	opened_once = true
	Journal.mark_read()
	button.seen()
	show()
	get_tree().paused = true


func close() -> void:
	hide()
	get_tree().paused = false


## Rebuilds the page from the journal.
func _fill() -> void:
	for child in _rows.get_children():
		if not [_heading, _question, _hint, _row, _empty].has(child):
			child.free()
	_empty.visible = Journal.pages.is_empty()
	for creature: String in Journal.pages:
		_add(_heading, creature)
		for fact: StringName in Journal.questions.get(creature, []):
			_add(_question, QUESTIONS.get(fact, String(fact)))
		if Journal.hints.has(creature):
			_add(_hint, "Hint: " + String(Journal.hints[creature]))
		for entry in Journal.entries:
			if entry.creature == creature:
				_rows.add_child(_make_row(entry))


func _add(template: Label, text: String) -> void:
	var line := template.duplicate() as Label
	line.text = text
	line.show()
	_rows.add_child(line)


func _make_row(entry: JournalEntry) -> Control:
	var row := _row.duplicate() as Control
	(row.get_node("Icon") as TextureRect).texture = entry.item.icon
	var idea: String = IDEAS.get(entry.fact, "%s") % entry.item.display_name
	(row.get_node("Idea") as RichTextLabel).text = idea if entry.confirmed else "[s]%s[/s]" % idea
	var stamp := row.get_node("Stamp") as Label
	stamp.text = "Confirmed" if entry.confirmed else "Ruled out"
	stamp.modulate = confirmed_color if entry.confirmed else ruled_out_color
	row.show()
	return row
