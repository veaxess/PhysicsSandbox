extends Node3D

const METRES_PER_NEWTON := 0.09
const VELOCITY_ARROW_SECONDS := 0.12
const MIN_ARROW_LENGTH := 0.16
const MAX_ARROW_LENGTH := 2.0

var ball_radius_m := 0.0

@onready var gravity_arrow: Node3D = $Gravity
@onready var drag_arrow: Node3D = $Drag
@onready var push_arrow: Node3D = $Push
@onready var velocity_arrow: Node3D = $Velocity


func set_forces(gravity_y_n: float, drag_n: Vector3) -> void:
	_update_arrow(gravity_arrow, Vector3.UP * gravity_y_n)
	# The windward point is one radius from the centre, opposite the drag direction.
	drag_arrow.position = -drag_n.normalized() * ball_radius_m
	_update_arrow(drag_arrow, drag_n)


func set_push(force_n: Vector3) -> void:
	_update_arrow(push_arrow, force_n)


func set_velocity(velocity_m_s: Vector3) -> void:
	_update_arrow(velocity_arrow, velocity_m_s, VELOCITY_ARROW_SECONDS)
	if velocity_arrow.visible:
		velocity_arrow.position = velocity_m_s.normalized() * ball_radius_m


func _update_arrow(arrow: Node3D, value: Vector3, draw_scale: float = METRES_PER_NEWTON) -> void:
	var magnitude := value.length()
	arrow.visible = not is_zero_approx(magnitude)
	if not arrow.visible:
		return

	var direction := value / magnitude
	var up := Vector3.FORWARD if absf(direction.y) > 0.99 else Vector3.UP
	# Looking_at points local -Z forward; the arrow mesh points along local +Y.
	arrow.basis = Basis.looking_at(direction, up) * Basis(Vector3.RIGHT, -PI / 2.0)
	arrow.scale.y = clampf(magnitude * draw_scale, MIN_ARROW_LENGTH, MAX_ARROW_LENGTH)
