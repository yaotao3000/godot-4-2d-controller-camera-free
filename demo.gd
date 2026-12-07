extends Node2D

const WALKER = preload("res://wayfinder/walker.tscn")
const AREA := Rect2i(0,0,1720,1020)
const STOPS := [Vector2(285,330),Vector2(1020,354),Vector2(1440,744)]
const NAMES := ["Ticket office","Fish market","Beacon stairs"]
const SHEDS := [Rect2(375,372,165,123),Rect2(720,470,202,120),Rect2(1120,228,208,184),Rect2(1095,630,194,150),Rect2(475,680,125,128),Rect2(883,755,126,125)]
const INK := Color("#173c47")
const PAPER := Color("#fff0ca")
var walker = WALKER.instantiate()
var delivered := 0
var instruction: Label
var status: Label
var zoom_button: Button
var completed := false

func _ready() -> void:
	for rect in SHEDS:
		wall(rect)
	for rect in [Rect2(-30,-30,1780,30),Rect2(-30,1020,1780,30),Rect2(-30,0,30,1020),Rect2(1720,0,30,1020)]:
		wall(rect)
	walker.position = Vector2(205,358)
	walker.configure_camera(AREA)
	add_child(walker)
	walker.zoom_changed.connect(func(level): zoom_button.text = "Zoom  %.1f×  [Z]" % level)
	var hud := CanvasLayer.new()
	add_child(hud)
	var paper := ColorRect.new()
	paper.color = INK
	paper.size = Vector2(960,86)
	hud.add_child(paper)
	var title := caption(paper,Vector2(22,7),"Breakwater Wayfinder",32,PAPER)
	title.add_theme_font_size_override("font_size",32)
	instruction = caption(paper,Vector2(23,52),"Arrows · Walk       Enter · Stamp       Z · Zoom",17,Color("#bcd7ce"))
	status = caption(paper,Vector2(550,23),"",19,PAPER)
	zoom_button = Button.new()
	zoom_button.position = Vector2(794,19)
	zoom_button.size = Vector2(148,48)
	zoom_button.text = "Zoom  1.0×  [Z]"
	zoom_button.focus_mode = Control.FOCUS_NONE
	zoom_button.pressed.connect(walker.switch_zoom)
	paper.add_child(zoom_button)
	announce()

func caption(parent: Node, at: Vector2, value: String, points: int, color: Color) -> Label:
	var label := Label.new()
	label.position = at
	label.text = value
	label.add_theme_color_override("font_color",color)
	label.add_theme_font_size_override("font_size",points)
	parent.add_child(label)
	return label

func wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		stamp()
		get_viewport().set_input_as_handled()

func stamp() -> void:
	if completed:
		walker.position = Vector2(205,358)
		walker.velocity = Vector2.ZERO
		walker.get_node("Camera").reset_smoothing()
		delivered = 0
		completed = false
	elif walker.position.distance_to(STOPS[delivered]) <= 65:
		delivered += 1
		completed = delivered == STOPS.size()
	else:
		instruction.text = "Step beside the numbered post at the " + NAMES[delivered].to_lower() + "."
		return
	announce()
	queue_redraw()

func announce() -> void:
	instruction.text = "Route complete · Press Enter to restart." if completed else "Arrows · Walk       Enter · Stamp       Z · Zoom"
	status.text = "3 of 3 stamped" if completed else "%d/3  →  %s" % [delivered,NAMES[delivered]]

func _draw() -> void:
	draw_rect(Rect2(AREA), Color("#e9dbb4"))
	for x in range(40, AREA.size.x, 56):
		draw_line(Vector2(x, 0), Vector2(x, AREA.size.y), Color("#ded0a6"), 1.0)
	for y in range(40, AREA.size.y, 56):
		draw_line(Vector2(0, y), Vector2(AREA.size.x, y), Color("#ded0a6"), 1.0)

	var water := PackedVector2Array([Vector2.ZERO, Vector2(1720, 0), Vector2(1720, 129), Vector2(1380, 155), Vector2(1070, 110), Vector2(716, 175), Vector2(334, 180), Vector2(0, 222)])
	draw_colored_polygon(water, Color("#336f71"))
	for x in range(30, 1710, 56):
		var y := 106.0 + float(x % 39)
		draw_line(Vector2(x, y), Vector2(x + 18, y), Color("#8db7a8"), 2.0, true)
	draw_string(ThemeDB.fallback_font, Vector2(74, 177), "NORTH BREAKWATER", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, PAPER)

	var route := PackedVector2Array([Vector2(110, 329), STOPS[0], Vector2(637, 328), STOPS[1], Vector2(1060, 576), Vector2(1489, 574), STOPS[2]])
	draw_polyline(route, Color("#f4eccf"), 18.0, true)
	for index in range(1, route.size()):
		draw_dashed_line(route[index - 1], route[index], Color("#ad7d43"), 3.0, 18.0, true)

	for rect in SHEDS:
		draw_rect(Rect2(rect.position + Vector2(6, 8), rect.size), Color("#8e8d6e"))
		draw_rect(rect, Color("#233d40"))
		draw_rect(rect.grow(-7), Color("#4d7372"))
		draw_line(rect.position + Vector2(12, rect.size.y / 2.0), rect.end - Vector2(12, rect.size.y / 2.0), Color("#a1b1a0"), 2.0, true)
		draw_rect(Rect2(rect.position + Vector2(10, 10), Vector2(12, 12)), Color("#ecc779"))

	var font := ThemeDB.fallback_font
	for i in STOPS.size():
		var position: Vector2 = STOPS[i]
		draw_circle(position, 26.0, INK, true, -1.0, true)
		draw_circle(position, 21.0, Color("#efbf63") if i == delivered else Color("#d4e0bd"), true, -1.0, true)
		draw_string(font, position + Vector2(-8, 8), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 23, INK)
		draw_string(font, position + Vector2(-45, -35), NAMES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, INK)
