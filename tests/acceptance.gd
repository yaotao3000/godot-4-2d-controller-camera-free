extends SceneTree

const EPSILON := 2.0
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func frames(count: int) -> void:
	for step in count:
		await physics_frame


func check(label: String, valid: bool) -> void:
	if valid:
		print("PASS ", label)
	else:
		push_error(label)
		failures += 1


func run() -> void:
	change_scene_to_file("res://demo.tscn")
	await scene_changed
	var level = current_scene
	var walker = level.walker
	var camera: Camera2D = walker.get_node("Camera")
	await frames(10)

	walker.position = Vector2(170, 320)
	var before: Vector2 = walker.position
	Input.action_press("ui_right")
	await frames(34)
	Input.action_release("ui_right")
	await frames(18)
	check("right input moves and then decelerates to rest", walker.position.x > before.x + 80.0 and walker.velocity.is_zero_approx())

	walker.position = Vector2(160, 230)
	Input.action_press("ui_right")
	Input.action_press("ui_down")
	await frames(21)
	check("diagonal intent reaches the same speed as a cardinal direction", absf(walker.velocity.length() - walker.speed) < EPSILON and walker.velocity.y > 100.0)
	Input.action_release("ui_right")
	Input.action_release("ui_down")
	await frames(16)

	walker.position = Vector2(320, 408)
	Input.action_press("ui_right")
	await frames(32)
	check("wall stops normal movement at the circle radius", absf(walker.position.x - 365.0) < EPSILON and walker.get_slide_collision_count() > 0)
	var y_at_wall: float = walker.position.y
	Input.action_press("ui_down")
	await frames(16)
	check("diagonal input slides along the wall", walker.position.y > y_at_wall + 8.0 and absf(walker.position.x - 365.0) < EPSILON)
	Input.action_release("ui_down")
	Input.action_release("ui_right")
	await frames(18)

	walker.position = Vector2(800, 314)
	camera.reset_smoothing()
	await frames(4)
	var old_center := camera.get_screen_center_position()
	Input.action_press("ui_right")
	await frames(30)
	Input.action_release("ui_right")
	var new_center := camera.get_screen_center_position()
	check("camera follows while position smoothing leaves a visible lag", new_center.x > old_center.x + 15 and new_center.x < walker.position.x)
	await frames(40)
	check("camera settles near a stopped player away from edges", absf(camera.get_screen_center_position().x - walker.position.x) < EPSILON)

	walker.position = Vector2(1670, 940)
	camera.reset_smoothing()
	await frames(4)
	var visible_half := root.get_visible_rect().size * 0.5 / camera.zoom
	var center := camera.get_screen_center_position()
	check("right and bottom limits keep the view within the map", absf(center.x + visible_half.x - level.AREA.end.x) < EPSILON and absf(center.y + visible_half.y - level.AREA.end.y) < EPSILON)
	walker.switch_zoom()
	await frames(12)
	center = camera.get_screen_center_position()
	visible_half = root.get_visible_rect().size * 0.5 / camera.zoom
	check("1.4x zoom still respects the right and bottom edges", is_equal_approx(camera.zoom.x, 1.4) and center.x + visible_half.x <= level.AREA.end.x + EPSILON and center.y + visible_half.y <= level.AREA.end.y + EPSILON)

	for position in level.STOPS:
		walker.position = position
		level.stamp()
	check("three numbered stamps complete the route", level.completed)
	level.stamp()
	check("restart resets motion, route and position", not level.completed and level.delivered == 0 and walker.velocity.is_zero_approx() and walker.position == Vector2(205, 358))
	quit(1 if failures else 0)
