extends CharacterBody2D
## Top-down movement with an optional attached camera. Works without an autoload.
signal zoom_changed(level: float)

@export_range(40.0, 640.0, 1.0) var speed := 245.0
@export_range(60.0, 4000.0, 1.0) var acceleration := 1500.0
@export_range(60.0, 4000.0, 1.0) var deceleration := 1900.0
@export var left_action: StringName = &"ui_left"
@export var right_action: StringName = &"ui_right"
@export var up_action: StringName = &"ui_up"
@export var down_action: StringName = &"ui_down"
@export var read_input := true
@export var allow_zoom_key := true
var facing := Vector2.DOWN
var walk_phase := 0.0
var travel_bounds := Rect2i(-100000, -100000, 200000, 200000)

func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	configure_camera(travel_bounds)

func configure_camera(bounds: Rect2i) -> void:
	if bounds.size.x <= 0 or bounds.size.y <= 0:
		return
	travel_bounds = bounds
	var camera: Camera2D = $Camera
	camera.limit_left = bounds.position.x
	camera.limit_top = bounds.position.y
	camera.limit_right = bounds.end.x
	camera.limit_bottom = bounds.end.y

func _physics_process(delta: float) -> void:
	if read_input:
		steer(Input.get_vector(left_action, right_action, up_action, down_action), delta)

func steer(direction: Vector2, delta: float) -> void:
	var intent := direction.limit_length(1.0)
	var rate := deceleration if intent.is_zero_approx() else acceleration
	velocity = velocity.move_toward(intent * speed, rate * delta)
	move_and_slide()
	var actual := get_real_velocity()
	if actual.length_squared() > 4.0:
		facing = actual.normalized()
		walk_phase += actual.length() * delta * 0.070
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if allow_zoom_key and event is InputEventKey and event.keycode == KEY_Z and event.pressed and not event.echo:
		switch_zoom()
		get_viewport().set_input_as_handled()

func switch_zoom() -> void:
	var camera: Camera2D = $Camera
	camera.zoom = Vector2.ONE * (1.4 if camera.zoom.x < 1.2 else 1.0)
	zoom_changed.emit(camera.zoom.x)

func _draw() -> void:
	var bob := sin(walk_phase) * 2.0 if velocity.length() > 2.0 else 0.0
	draw_set_transform(Vector2(0.0, 3.0), 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 18.0, Color("#122f31a8"), true, -1.0, true)
	draw_set_transform(Vector2(0.0, bob - 12.0), 0.0, Vector2.ONE)
	draw_circle(Vector2.ZERO, 15.0, Color("#fff5d7"), true, -1.0, true)
	draw_circle(Vector2.ZERO, 11.0, Color("#bd5738"), true, -1.0, true)
	draw_line(Vector2.ZERO, facing * 18.0, Color("#163839"), 4.0, true)
