extends Node

var CARD_SIZE: Vector2 = Vector2(125, 175)
var HOVER_SCALE: float = 1.08
var HOVER_LIFT: float = -5.0
var SELECT_LIFT: float = -20.0
var CARD_STATES: Dictionary = {}

var hand: Array[Array] = []
var global_label: Label
var deck: Array[Array] = []
var deckCurrent: Array[Array] = []

@onready var card: Panel = $card1
@onready var cards = get_children()
@onready var n2d: Node2D = $".."
@onready var CTR: Control = $"."


var suit_layouts: Dictionary = {
	"A": [
		Vector2(63, 88)
	],
	"2": [
		Vector2(63, 36), Vector2(63, 140)
	],
	"3": [
		Vector2(63, 36), Vector2(63, 88), Vector2(63, 140)
	],
	"4": [
		Vector2(41, 36), Vector2(85, 36),
		Vector2(41, 140), Vector2(85, 140)
	],
	"5": [
		Vector2(41, 36), Vector2(85, 36),
		Vector2(63, 88),
		Vector2(41, 140), Vector2(85, 140)
	],
	"6": [
		Vector2(41, 36), Vector2(85, 36),
		Vector2(41, 88), Vector2(85, 88),
		Vector2(41, 140), Vector2(85, 140)
	],
	"7": [
		Vector2(41, 36), Vector2(85, 36),
		Vector2(63, 62),
		Vector2(41, 88), Vector2(85, 88),
		Vector2(41, 140), Vector2(85, 140)
	],
	"8": [
		Vector2(41, 36), Vector2(85, 36),
		Vector2(63, 62),
		Vector2(41, 88), Vector2(85, 88),
		Vector2(63, 114),
		Vector2(41, 140), Vector2(85, 140)
	],
	"9": [
		Vector2(41, 36), Vector2(85, 36),
		Vector2(41, 70), Vector2(85, 70),
		Vector2(63, 88),
		Vector2(41, 106), Vector2(85, 106),
		Vector2(41, 140), Vector2(85, 140)
	],
	"10": [
		Vector2(41, 36), Vector2(85, 36),
		Vector2(63, 53),
		Vector2(41, 70), Vector2(85, 70),
		Vector2(41, 106), Vector2(85, 106),
		Vector2(63, 123),
		Vector2(41, 140), Vector2(85, 140)
	],
	"J": [],
	"Q": [],
	"K": []
}
var ccolor

func _on_card_enter(card: Panel) -> void:
	card.set_meta("hovered", true)
	_update_card_visual(card)

func _on_card_exit(card: Panel) -> void:
	card.set_meta("hovered", false)
	_update_card_visual(card)
	
func _on_card_gui_input(event: InputEvent, card: Panel) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		card.set_meta("selected", not card.get_meta("selected"))
		_update_card_visual(card)
		card.accept_event()

func _setup_card_mouse(card: Panel) -> void:
	for a in [card.mouse_entered, card.mouse_exited, card.gui_input]:
		for b in a.get_connections():
			a.disconnect(b["callable"])
	card.set_meta("base_pos", card.position)
	card.set_meta("hovered", false)
	card.set_meta("selected", false)
	card.set_meta("tween", null)
	card.pivot_offset = card.size / 2.0
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	for child in card.find_children("*", "Control", true, false):
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.mouse_entered.connect(_on_card_enter.bind(card))
	card.mouse_exited.connect(_on_card_exit.bind(card))
	card.gui_input.connect(_on_card_gui_input.bind(card))

func _update_card_visual(card: Panel) -> void:
	var base: Vector2 = card.get_meta("base_pos")
	var hovered: bool = card.get_meta("hovered")
	var selected: bool = card.get_meta("selected")
	var target_pos: Vector2 = base + Vector2(0.0, -30.0 if selected else 0.0)
	var target_scale: Vector2 = Vector2.ONE * (1.08 if hovered else 1)
	card.z_index = 2 if selected else (1 if hovered else 0)
	if card.has_meta("tween") and card.get_meta("tween") != null:
		card.get_meta("tween").kill()
	var t = card.create_tween().set_parallel(true)
	t.tween_property(card, "position", target_pos, 0.1)
	t.tween_property(card, 'scale', target_scale, 0.1)
	card.set_meta("tween", t)
	
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("enter"):
		make_card(8, Vector2(135, 0), Vector2(50, 200))
		_setup_card_mouse(card)

func setup_vis(card: Panel, card_data: Array) -> void:
	var suit1: String = card_data[0]
	var rank1: String = card_data[1]
	var settings: LabelSettings = card.get_node("Label").label_settings.duplicate()
	var ccolor = Color8(255 * int(suit1 in ["♥", "♦"]), 0, 0)
	card.get_node("Label").text = rank1 + "\n" + suit1
	card.get_node("Label").label_settings = settings
	card.get_node("Label").label_settings.font_color = ccolor
	card.get_node("Label2").text = rank1 + "\n" + suit1
	card.get_node("Label2").label_settings = settings
	card.get_node("Label").label_settings.font_color = ccolor
	card.get_node("Control").visible = true
	var inner_control = card.get_node("Control")
	var card_image = card.get_node("TextureRect")
	for child in inner_control.get_children():
		child.queue_free()
	card_image.texture = null
	if card_data[1] not in ['J', 'Q', 'K']:
		var positions = suit_layouts.get(card_data[1], [])
		var box_size = Vector2(32, 32)
		for pos in positions:
			var label := Label.new()
			global_label = label
			label.text = card_data[0]
			label.size = box_size
			label.position = pos - (box_size / 2.0) - Vector2(0, 16)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			label.add_theme_font_size_override("font_size", 48)
			label.add_theme_color_override("font_color", ccolor)
			inner_control.add_child(label)
	else:
		var suit = ["♠", "♣", "♥", "♦"].find(card_data[0])
		var rank = card_data[1]
		card_image.texture = load("res://images/" + rank + str(suit) + ".png")
	
func make_card(card_amount: int, spacing: Vector2, first_card_pos: Vector2):
	for i in range(card_amount):
		var card_data = deckCurrent[i]
		setup_vis(dup_card(card, first_card_pos + spacing*i), card_data)
		deckCurrent.shuffle()

func dup_card(template: Control, pos: Vector2) -> Node:
	var new_card = template.duplicate()
	add_child(new_card)
	new_card.position = pos
	_setup_card_mouse(new_card)
	return new_card

func hide_card():
	for card in cards:
		var inner_control = card.get_node("Control")
		inner_control.visible = false

func _ready() -> void:
	for s in ["♠", "♣", "♥", "♦"]:
		for d in ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K']:
			deck.append([s, d])
	deckCurrent = deck.duplicate()
	deckCurrent.shuffle()
