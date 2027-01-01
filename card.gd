extends Node

#logic, probabilities
var target: int = 1000
var chips: int = 100
var bet_count: int = 5
var bets_left: int = bet_count
var HAND_SIZE : int = 8
var discards_left: int = 3
var discards = 3

const ranks: Dictionary = {"2":2, "3": 3, "4": 4, "5": 5, "6": 6, "7": 7, "8": 8, "9": 9, "10": 10, "J": 11, "Q": 12, "K": 13, "A": 14}
var opp_hand: Array = []
enum HT {HIGH, PAIR, THREE, TWO_PAIR, FLUSH, STRAIGHT, FULL_HOUSE, FOUR, STRAIGHT_FLUSH}
var hand_mult = {HT.HIGH: 8, HT.PAIR: 5, HT.THREE: 3.5, HT.TWO_PAIR: 2.5,HT.FLUSH: 2.2, HT.STRAIGHT: 2, HT.FULL_HOUSE: 1.9, HT.FOUR: 1.7, HT.STRAIGHT_FLUSH: 1.5}
var opp_hand_weights: Dictionary = {HT.PAIR: 35, HT.THREE: 30, HT.TWO_PAIR: 25, HT.STRAIGHT: 0, HT.FLUSH: 0, HT.FULL_HOUSE: 3, HT.FOUR: 2, HT.STRAIGHT_FLUSH: 0}
const suits: Array = ["♠", "♣", "♥", "♦"]
const RANKS: Array = ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K']
const STRAIGHTS: Array[Array] = [
[2, 3, 4, 5, 6], 
[3, 4, 5, 6, 7], 
[4, 5, 6, 7, 8], 
[5, 6, 7, 8, 9], 
[6, 7, 8, 9, 10], 
[7, 8, 9, 10, 11], 
[8, 9, 10, 11, 12], 
[9, 10, 11, 12, 13], 
[10, 11, 12, 13, 14], 
[14, 2, 3, 4, 5]
]
#sizes, vectors
var player_scale := Vector2(0.83, 0.83)
var opp_scale = Vector2(0.8, 0.8)
var CARD_SIZE: Vector2 = Vector2(125, 175)
var HOVER_SCALE: float = 1.08
var HOVER_LIFT: float = -5.0
var SELECT_LIFT: float = -20.0
var BASE_SPACING: float = 135.0 * player_scale.x
var CARD_STATES: Dictionary = {}

#hands, decks
var hand: Array[Array] = []
var global_label: Label
var deck: Array[Array] = []
var deckCurrent: Array[Array] = []
var opp_deck: Array[Array] = []
var player_nodes: Array[Panel] = []
var opp_nodes: Array[Panel] = []


var active_buffs: Array = []
var all_buffs: Array = []

# nodes called on _ready()
@onready var card: Panel = $card1
@onready var cards = get_children()
@onready var n2d: Node2D = $".."
@onready var CTR: Control = $"."
@onready var bet_label: Label = $"../UI/BetLabel"
@onready var info_label: Label = $"../UI/InfoLabel"
@onready var result_label: Label = $"../UI/ResultLabel"
@onready var bet_slider: VSlider = $"../UI/BetSlider"
@onready var game_over_screen: Panel = $"../GameOverScreen"
@onready var restart_button: Button = $"../GameOverScreen/Button"
@onready var GOS_label: Label = $"../GameOverScreen/Label"
@onready var discard_button: Button = $"../UI/DiscardButton"
@onready var bet_button: Button = $"../UI/BetButton"



#bools
var busy: bool = false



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

#!!!!!!!!!!!!!!!!!!
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("backspace"):
		discard()
	if Input.is_action_just_pressed("space"):
		play_hand()
#!!!!!!!!!!!!!!!!!!

func play_hand():
	update_ui()
	if busy:
		return
	var cc = take_selected(5, 5)
	if cc.is_empty():
		return
	busy = true
	var bet: int = int(bet_slider.value)
	chips -= bet
	var my_hand = eval_hand(cc)
	var opp_hand_arr = eval_hand(opp_hand)
	var message := ""
	if my_hand > opp_hand_arr:
		message = "Вы победили!"
		chips += int(round(bet * hand_mult[my_hand[0]]))
		print(chips)
	elif my_hand == opp_hand_arr:
		message = "Ничья!"
		chips += bet
	else:
		message = "Вы проиграли!"
		print("Фишки =", chips)
	for i in opp_nodes.size():
		setup_vis(opp_nodes[i], opp_hand[i])
	result_label.text = message
	await get_tree().create_timer(5).timeout
	result_label.text = ''
	message = ''
	update_ui()
	busy = false
	bets_left -= 1
	if chips >= target:
		new_round()
		message = "Вы прошли раунд!"
	elif bets_left == 0 or chips <= 0:
		message = "Игра окончена - ходы закончились" if bets_left == 0 else "Игра окончена - фишки закончились"
		game_over_screen.show()
		GOS_label.text = message
		$"../UI".hide()
		CTR.hide()
		
		busy = true
	else:
		draw_card()
		make_opp(Vector2(100, 50), Vector2(CARD_SIZE.x * opp_scale.x + 10, 0))
	result_label.text = message
	update_ui()
	
func discard():
	if busy or not discards_left:
		return
	var std = take_selected(1, 5)
	if not std:
		return
	else:
		discards_left -= 1
		draw_card()
		update_ui()

func _ready() -> void:
	for s in ["♠", "♣", "♥", "♦"]:
		for d in ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K']:
			deck.append([s, d])
	deckCurrent = deck.duplicate()
	deckCurrent.shuffle()
	opp_deck = deck.duplicate()
	opp_deck.shuffle()
	update_ui()
	draw_card()
	_setup_card_mouse(card)
	make_opp(Vector2(100, 50), Vector2(CARD_SIZE.x * opp_scale.x + 10, 0))
	restart_button.pressed.connect(restart)
	bet_button.pressed.connect(play_hand)
	discard_button.pressed.connect(discard)

func payout(bet: int, my_hand: Array) -> int:
	return int(round(bet * hand_mult[my_hand[0]]))

func player_wins(mine: Array, theirs: Array) -> bool:
	
	var n := 3 if mine[0] in [HT.TWO_PAIR, HT.FULL_HOUSE] else 2
	if "twins" in active_buffs and mine.slice(0, n) == theirs.slice(0, n):
		return true
	return mine > theirs

func new_round():
	discards_left = 3
	update_ui()
	deckCurrent = deck.duplicate()
	deckCurrent.shuffle()
	hand.clear()
	bets_left = bet_count
	draw_card()
	make_opp(Vector2(100, 50), Vector2(CARD_SIZE.x * opp_scale.x + 10, 0))
	busy = false
	

func draw_card() -> void:
	var width = BASE_SPACING * (hand.size() - 1) + CARD_SIZE.x
	var start_x = (CTR.get_viewport_rect().size.x - width) / 2
	while hand.size() < HAND_SIZE and not deckCurrent.is_empty():
		hand.append(deckCurrent.pop_back())
	for n in player_nodes:
		n.queue_free()
	player_nodes.clear()
	for i in hand.size():
		var c := dup_card(card, Vector2(100 + BASE_SPACING * i, 400))
		c.scale = player_scale
		c.set_meta("base_scale", player_scale)
		setup_vis(c, hand[i])
		player_nodes.append(c)

func take_selected(min_count: int, max_count: int) -> Array:
	var picked := player_nodes.filter(func(n): return n.get_meta("selected"))
	if picked.size() < min_count or picked.size() > max_count:
		return []
	var played := []
	for n in picked:
		played.append(n.get_meta("card_data"))
		hand.erase(n.get_meta("card_data"))
	return played

func eval_hand(cards: Array) -> Array:
	var rs: Array[int] = []
	var ss: Array[String] = []
	for c in cards:
		rs.append(ranks[c[1]])
		ss.append(c[0])
	rs.sort()
	rs.reverse()
	var counts := {}
	for r in rs: counts[r] = counts.get(r, 0) + 1
	var groups := {}
	for r in counts:
		var k: int = counts[r]
		if not groups.has(k): groups[k] = []
		groups[k].append(r)
	for k in groups:
		groups[k].sort()
		groups[k].reverse()
	var is_flush: bool = cards.size() == 5 and ss.all(func(x): return x == ss[0])
	var is_straight := false
	var shigh := 0
	var u: Array = counts.keys()
	u.sort()
	u.reverse()
	if u.size() == 5:
		if u[0] - u[4] == 4:
			is_straight = true
			shigh = u[0]
		elif u == [15, 5, 4, 3, 2]:
			is_straight = true
			shigh = 5
	if is_straight and is_flush: return [HT.STRAIGHT_FLUSH, shigh]
	if groups.has(4): return [HT.FOUR, groups[4][0], groups[1][0]]
	if groups.has(3) and groups.has(2): return [HT.FULL_HOUSE, groups[3][0], groups[2][0]]
	if is_flush: return [HT.FLUSH] + rs
	if is_straight: return [HT.STRAIGHT, shigh]
	if groups.has(3): return [HT.THREE, groups[3][0]] + groups[1]
	if groups.has(2) and groups[2].size() == 2: return [HT.TWO_PAIR, groups[2][0], groups[2][1], groups[1][0]]
	if groups.has(2): return [HT.PAIR, groups[2][0]] + groups[1]
	return [HT.HIGH] + rs

func setup_hidden_vis(card: Panel) -> void:
	if card.has_meta("card_data"):
		card.remove_meta("card_data")
		card.get_node("Label").text = "?"
		card.get_node("Lable2").text = "?"
		card.get_node("Control").visible = false
		card.get_node("TextureRect").texture = null

func make_opp(start_pos: Vector2, spacing: Vector2) -> void:
	var width = spacing.x * 4 + CARD_SIZE.x
	start_pos.x = (CTR.get_viewport_rect().size.x - width) / 2
	opp_nodes.clear()
	# дальше всё как было
	opp_nodes.clear()
	for c in get_children():
		if c.has_meta("is_opp"):
			c.queue_free()
	opp_hand = make_opp_combo(roll_opp_combo(), opp_deck.duplicate())
	opp_hand.shuffle()
	var visible_arr = [0, 1, 2, 3, 4]
	visible_arr.shuffle()
	for i in range(5):
		var ith_card = dup_card(card, start_pos + spacing * i)
		ith_card.set_meta("is_opp", true)
		ith_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ith_card.scale = opp_scale
		opp_nodes.append(ith_card)
		if i == visible_arr[0] or i == visible_arr[1]:
			setup_vis(ith_card, opp_hand[i])
		else:
			setup_hidden_vis(ith_card)

func roll_opp_combo() -> int:
	var total = 0
	var r = 0
	for k in opp_hand_weights:
		total += opp_hand_weights[k]
		r = randi_range(1, total)
	for k in opp_hand_weights:
		r -= opp_hand_weights[k]
		if r <= 0:
			return k
	return HT.PAIR

func make_opp_combo(target: int,  pool: Array) -> Array:
	var mixed = RANKS.duplicate()
	mixed.shuffle()
	var opp_combo = []
	if target == HT.PAIR:
		var pair = take_rank(pool, mixed[0], 2)
		var kick1 = take_rank(pool, mixed[1], 1) 
		var kick2 = take_rank(pool, mixed[2], 1) 
		var kick3 = take_rank(pool, mixed[3], 1) 
		opp_combo = pair + kick1 + kick2 + kick3
		return opp_combo
	if target == HT.TWO_PAIR:
		var pair1 = take_rank(pool, mixed[0], 2)
		var pair2 = take_rank(pool, mixed[1], 2)
		var kick = take_rank(pool, mixed[2], 1) 
		opp_combo = pair1 + pair2 + kick
		return opp_combo
	if target == HT.THREE:
		var three = take_rank(pool, mixed[0], 3)
		var kick1 = take_rank(pool, mixed[1], 1) 
		var kick2 = take_rank(pool, mixed[2], 1) 
		opp_combo = three + kick1 + kick2
		return opp_combo
	if target == HT.FOUR:
		var four = take_rank(pool, mixed[0], 4)
		var kick1 = take_rank(pool, mixed[1], 1)
		opp_combo = four + kick1
		return opp_combo
	if target == HT.FULL_HOUSE:
		var FULLHOUSE1 = take_rank(pool, mixed[0], 3)
		var FULLHOUSE2 = take_rank(pool, mixed[1], 2)
		opp_combo = FULLHOUSE1 + FULLHOUSE2
		return opp_combo
	else:
		return []
	
func take_rank(pool: Array, rank_str: String, count: int) -> Array:
	var cand = pool.filter(func(c): return c[1] == rank_str)
	cand.shuffle()
	var out = cand.slice(0, count)
	for c in out:
		pool.erase(c)
	return out

func take_rank_suit(pool: Array, rank_str: String, suit_str: String) -> Array:
	return []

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
	var target_pos: Vector2 = base + Vector2(0.0, SELECT_LIFT if selected else 0.0)
	var base_scale: Vector2 = card.get_meta("base_scale", Vector2.ONE)
	var target_scale: Vector2 = base_scale * (HOVER_SCALE if hovered else 1.0)
	card.z_index = 2 if selected else (1 if hovered else 0)
	if card.has_meta("tween") and card.get_meta("tween") != null:
		card.get_meta("tween").kill()
	var t = card.create_tween().set_parallel(true)
	t.tween_property(card, "position", target_pos, 0.1)
	t.tween_property(card, 'scale', target_scale, 0.1)
	card.set_meta("tween", t)

func setup_vis(card: Panel, card_data: Array) -> void:
	card.set_meta("card_data", card_data)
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

func dup_card(template: Control, pos: Vector2) -> Panel:
	var new_card = template.duplicate()
	add_child(new_card)
	new_card.position = pos
	_setup_card_mouse(new_card)
	return new_card

func hide_card():
	for card in cards:
		var inner_control = card.get_node("Control")
		inner_control.visible = false

func update_ui() -> void:
	bet_slider.max_value = chips
	bet_label.text = "Ставка: %d" % bet_slider.value
	info_label.text = "Фишки: %d   Цель: %d \n Ставок: %d   Сбросов: %d" % [chips, target, bets_left, discards_left]

func restart():
	get_tree().reload_current_scene()

func _process(delta: float) -> void:
	bet_slider.value_changed.connect(func(_v): update_ui())
