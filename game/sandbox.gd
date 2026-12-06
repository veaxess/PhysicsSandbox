extends Node3D

signal ball_spawn_requested(position_m: Vector3, mass_kg: float, diameter_m: float)

const ForceVectors = preload("res://game/force_vectors.gd")
const FORCE_VECTORS_SCENE = preload("res://game/force_vectors.tscn")
const SIMULATION_SPEEDS: Array[float] = [1.0, 0.25, 0.1]
const CM_PER_METRE := 100.0

@export var ball_mesh: SphereMesh
@export var ball_material: Material

# The C++ list is append-only, so each mesh keeps the same index as its ball.
var ball_views: Array[MeshInstance3D] = []
var force_views: Array[ForceVectors] = []
var simulation_paused := false
var speed_index := 0
var inspected_index := -1
var active_push_ball := -1
var active_push_id := -1
var active_push_n := Vector3.ZERO
var initial_world_settings: Dictionary

@onready var simulation: SandboxBridge = $SandboxBridge
@onready var camera: Camera3D = $Player/Camera3D
@onready var preview: MeshInstance3D = $Player/Camera3D/SpawnPreview
@onready var balls: Node3D = $Balls
@onready var force_overlays: Node3D = $ForceOverlays
@onready var inspect_marker: Label3D = $InspectMarker
@onready var force_legend: Label = $HUD/LabPanel/Readouts/ForceLegend
@onready var mass_selector: SpinBox = $HUD/LabPanel/Readouts/MassSelector/Mass
@onready var diameter_selector: SpinBox = $HUD/LabPanel/Readouts/MassSelector/Diameter
@onready var push_strength: SpinBox = $HUD/LabPanel/Readouts/ForceTool/Strength
@onready var simulation_status: Label = $HUD/LabPanel/Readouts/SimulationStatus
@onready var inspector: Label = $HUD/LabPanel/Readouts/Inspector
@onready var world_settings: VBoxContainer = $HUD/LabPanel/Readouts/WorldSettings
@onready var world_toggle: Button = $HUD/LabPanel/Readouts/ForceTool/WorldToggle
@onready var gravity_input: SpinBox = $HUD/LabPanel/Readouts/WorldSettings/Fields/Gravity
@onready var air_density_input: SpinBox = $HUD/LabPanel/Readouts/WorldSettings/Fields/AirDensity
@onready var drag_coefficient_input: SpinBox = $HUD/LabPanel/Readouts/WorldSettings/Fields/DragCoefficient
@onready var reset_world_settings: Button = $HUD/LabPanel/Readouts/WorldSettings/Reset


func _ready() -> void:
	ball_spawn_requested.connect(_on_ball_spawn_requested)
	diameter_selector.set_value_no_signal(simulation.get_default_ball_diameter_m() * CM_PER_METRE)
	diameter_selector.value_changed.connect(_update_preview_diameter)
	_update_preview_diameter(diameter_selector.value)
	get_window().focus_exited.connect(_stop_push)
	initial_world_settings = simulation.get_world_settings()
	_load_world_settings(initial_world_settings)
	world_toggle.toggled.connect(_set_world_settings_visible)
	reset_world_settings.pressed.connect(_on_reset_world_settings)
	for field in [gravity_input, air_density_input, drag_coefficient_input]:
		field.value_changed.connect(_on_world_setting_changed)
	_update_simulation_status()
	_update_force_legend()
	_update_inspector()


func _physics_process(delta: float) -> void:
	if not simulation_paused:
		_advance_simulation(delta * SIMULATION_SPEEDS[speed_index])


func _advance_simulation(delta_s: float) -> void:
	if ball_views.is_empty():
		return

	simulation.advance(delta_s)
	for index in range(ball_views.size()):
		ball_views[index].global_position = simulation.get_ball_center_m(index)
	_update_force_overlay()
	_update_inspector()


func _input(event: InputEvent) -> void:
	if active_push_id < 0:
		return
	# Release even if a HUD field now handles keyboard input.
	if event.is_action_released("sandbox_push"):
		_stop_push()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_stop_push()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_forces"):
		force_overlays.visible = not force_overlays.visible
		_update_force_legend()
		_update_force_overlay()
	elif event.is_action_pressed("spawn_ball"):
		ball_spawn_requested.emit(preview.global_position, mass_selector.value, diameter_selector.value / CM_PER_METRE)
	elif event.is_action_pressed("sandbox_push"):
		_start_push()
	elif event.is_action_pressed("sandbox_pause"):
		simulation_paused = not simulation_paused
		_update_simulation_status()
	elif event.is_action_pressed("sandbox_step"):
		if simulation_paused:
			_advance_simulation(1.0 / Engine.physics_ticks_per_second)
	elif event.is_action_pressed("sandbox_change_speed"):
		speed_index = (speed_index + 1) % SIMULATION_SPEEDS.size()
		_update_simulation_status()
	elif event.is_action_pressed("sandbox_inspect_next"):
		if not ball_views.is_empty():
			_inspect_ball((inspected_index + 1) % ball_views.size())
	elif event.is_action_pressed("sandbox_clear"):
		_clear_balls()
	elif event.is_action_pressed("sandbox_world_settings"):
		_set_world_settings_visible(not world_settings.visible)
	else:
		return
	get_viewport().set_input_as_handled()


func _start_push() -> void:
	if inspected_index < 0 or active_push_id >= 0:
		return

	var force_n := -camera.global_basis.z.normalized() * push_strength.value
	var force_id := simulation.add_ball_force(inspected_index, force_n)
	if force_id < 0:
		return

	active_push_ball = inspected_index
	active_push_id = force_id
	active_push_n = force_n
	_update_force_overlay()
	_update_inspector()


func _stop_push() -> void:
	if active_push_id < 0:
		return

	simulation.remove_ball_force(active_push_ball, active_push_id)
	active_push_ball = -1
	active_push_id = -1
	active_push_n = Vector3.ZERO
	_update_force_overlay()
	_update_inspector()


func _inspect_ball(index: int) -> void:
	if index != inspected_index:
		_stop_push()
		inspected_index = index
	_update_inspector()


func _set_world_settings_visible(open: bool) -> void:
	world_settings.visible = open
	world_toggle.set_pressed_no_signal(open)
	if open:
		_stop_push()
		_load_world_settings(simulation.get_world_settings())
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _load_world_settings(settings: Dictionary) -> void:
	gravity_input.set_value_no_signal(settings["gravity_m_s2"])
	air_density_input.set_value_no_signal(settings["air_density_kg_m3"])
	drag_coefficient_input.set_value_no_signal(settings["drag_coefficient"])


func _on_world_setting_changed(_value: float) -> void:
	if not simulation.set_world_settings(gravity_input.value, air_density_input.value, drag_coefficient_input.value):
		_load_world_settings(simulation.get_world_settings())
	_update_force_overlay()
	_update_inspector()


func _on_reset_world_settings() -> void:
	simulation.set_world_settings(
		initial_world_settings["gravity_m_s2"],
		initial_world_settings["air_density_kg_m3"],
		initial_world_settings["drag_coefficient"]
	)
	_load_world_settings(simulation.get_world_settings())
	_update_force_overlay()
	_update_inspector()


func _update_preview_diameter(diameter_cm: float) -> void:
	preview.scale = Vector3.ONE * (diameter_cm / CM_PER_METRE)


func _on_ball_spawn_requested(position_m: Vector3, mass_kg: float, requested_diameter_m: float) -> void:
	var index := simulation.add_ball_at(position_m, mass_kg, requested_diameter_m)
	if index < 0:
		push_warning("Ball mass and diameter must be finite and greater than zero.")
		return

	var center_m := simulation.get_ball_center_m(index)
	var diameter_m := simulation.get_ball_diameter_m(index)
	var view := MeshInstance3D.new()
	view.mesh = ball_mesh
	view.material_override = ball_material
	view.scale = Vector3.ONE * diameter_m # The source mesh is one metre across.
	balls.add_child(view)
	view.global_position = center_m
	ball_views.append(view)
	var force_view := FORCE_VECTORS_SCENE.instantiate() as ForceVectors
	force_view.ball_radius_m = diameter_m * 0.5
	force_overlays.add_child(force_view)
	force_views.append(force_view)
	_inspect_ball(index)
	_update_force_overlay()
	_update_simulation_status()



func _update_force_legend() -> void:
	if force_overlays.visible:
		force_legend.text = "V Arrows · Red gravity · Cyan drag · Green push · Striped velocity"
	else:
		force_legend.text = "V Arrows: off"


func _update_force_overlay() -> void:
	if not force_overlays.visible:
		return

	for index in range(force_views.size()):
		var gravity_y_n := simulation.get_ball_gravity_y_n(index)
		var drag_n := simulation.get_ball_drag_force_n(index)
		force_views[index].global_position = ball_views[index].global_position
		force_views[index].set_forces(gravity_y_n, drag_n)
		force_views[index].set_push(active_push_n if index == active_push_ball else Vector3.ZERO)
		force_views[index].set_velocity(simulation.get_ball_velocity_m_s(index))


func _update_simulation_status() -> void:
	var mode := "Paused" if simulation_paused else "Running"
	simulation_status.text = "%s · %s× · %d balls" % [
		mode, str(SIMULATION_SPEEDS[speed_index]), ball_views.size()
	]


func _update_inspector() -> void:
	if inspected_index < 0:
		inspect_marker.hide()
		inspector.hide()
		return

	var center_m := ball_views[inspected_index].global_position
	var mass_kg := simulation.get_ball_mass_kg(inspected_index)
	var diameter_cm := simulation.get_ball_diameter_m(inspected_index) * CM_PER_METRE
	var velocity_m_s := simulation.get_ball_velocity_m_s(inspected_index)
	var gravity_y_n := simulation.get_ball_gravity_y_n(inspected_index)
	var drag_strength_n := simulation.get_ball_drag_force_n(inspected_index).length()
	inspect_marker.text = "Ball %d" % (inspected_index + 1)
	inspect_marker.global_position = center_m + Vector3.UP * (force_views[inspected_index].ball_radius_m + 0.24)
	inspect_marker.show()
	inspector.text = "Ball %d · %.2f kg · Ø %.1f cm · Height %.3f m\nVelocity (%.3f, %.3f, %.3f) m/s · Speed %.3f m/s\nGravity %.3f N · Drag %.3f N" % [
		inspected_index + 1, mass_kg, diameter_cm, center_m.y,
		velocity_m_s.x, velocity_m_s.y, velocity_m_s.z, velocity_m_s.length(),
		snappedf(gravity_y_n, 0.001), drag_strength_n
	]
	if inspected_index == active_push_ball:
		inspector.text += " · Push %.1f N" % active_push_n.length()
	inspector.show()


func _clear_balls() -> void:
	_stop_push()
	simulation.reset_world()
	for view in ball_views:
		balls.remove_child(view)
		view.queue_free()
	for force_view in force_views:
		force_overlays.remove_child(force_view)
		force_view.queue_free()
	ball_views.clear()
	force_views.clear()
	inspected_index = -1
	_update_inspector()
	_update_simulation_status()

