extends CharacterBody3D

const WALK_SPEED := 4.0
const MOUSE_SENSITIVITY := 0.0025
const MAX_LOOK_ANGLE := deg_to_rad(85.0)

@onready var camera: Camera3D = $Camera3D
@onready var spawn_position: Vector3 = global_position


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event.is_action_pressed("ui_cancel"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseMotion:
			rotate_y(-event.screen_relative.x * MOUSE_SENSITIVITY)
			camera.rotation.x = clampf(
				camera.rotation.x - event.screen_relative.y * MOUSE_SENSITIVITY,
				-MAX_LOOK_ANGLE, MAX_LOOK_ANGLE
			)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := basis * Vector3(keys.x, 0.0, keys.y)
	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED
	move_and_slide()

	if global_position.y < -8.0:
		global_position = spawn_position
		velocity = Vector3.ZERO
