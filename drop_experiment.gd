extends Node3D

var drop: Node

@onready var sphere: MeshInstance3D = $Sphere


func _ready() -> void:
	if not ClassDB.class_exists(&"DropProbe"):
		push_warning("Drop experiment is unavailable in this build. Use sandbox.tscn to spawn balls.")
		set_physics_process(false)
		return

	drop = ClassDB.instantiate(&"DropProbe") as Node
	drop.name = &"DropProbe"
	add_child(drop)
	var diameter_m: float = drop.call(&"get_diameter_m")
	var sphere_mesh := sphere.mesh.duplicate() as SphereMesh
	sphere_mesh.radius = diameter_m / 2.0
	sphere_mesh.height = diameter_m
	sphere.mesh = sphere_mesh
	sphere.position.y = drop.call(&"get_height_m")


func _physics_process(delta: float) -> void:
	drop.call(&"advance", delta)
	sphere.position.y = drop.call(&"get_height_m")
