extends Node

var hand: Array[Array] = []
@onready var cards = get_children()

var global_label: Label
var deck: Array[Array] = []
var deckCurrent: Array[Array] = []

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

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("enter"):
		make_card()
		
func make_card():
	if deckCurrent.size() < 5:
		deckCurrent = deck.duplicate()
		deckCurrent.shuffle()
		print("peremeshka")
		
	hand = deckCurrent.slice(0, 5)
	deckCurrent = deckCurrent.slice(5)

	for _i in range(5):

		ccolor = Color8(255 * int(hand[_i][0] in ["♥", "♦"]), 0, 0)
		
		cards[_i].get_node("Label").text = hand[_i][1] + "\n" + hand[_i][0]
		cards[_i].get_node("Label").label_settings.font_color = ccolor
		cards[_i].get_node("Label2").text = hand[_i][1] + "\n" + hand[_i][0]
		cards[_i].get_node("Label2").label_settings.font_color = ccolor
		var inner_control = cards[_i].get_node("Control")
		var card_image = cards[_i].get_node("TextureRect")
		for child in inner_control.get_children():
			child.queue_free()
		card_image.texture = null
		if hand[_i][1] not in ['J', 'Q', 'K']:
			var positions = suit_layouts.get(hand[_i][1], [])
			var box_size = Vector2(32, 32)
			for pos in positions:
				var label := Label.new()
				global_label = label
				label.text = hand[_i][0]
				label.size = box_size
				label.position = pos - (box_size / 2.0) - Vector2(0, 16)
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				label.add_theme_font_size_override("font_size", 48)
				label.add_theme_color_override("font_color", ccolor)
				inner_control.add_child(label)
		else:
			var suit = ["♠", "♣", "♥", "♦"].find(hand[_i][0])
			var rank = hand[_i][1]
			card_image.texture = load("res://images/" + rank + str(suit) + ".png")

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
