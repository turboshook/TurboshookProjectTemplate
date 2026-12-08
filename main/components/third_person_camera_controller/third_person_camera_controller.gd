extends Node3D
class_name ThirdPersonCameraController

@export_category("Dependencies")
## [CharacterBody3D] scene that this controller will assist in managing (most likely a first-person player controller).
@export var parent_controller: CharacterBody3D
## Some [Node3D] child scene of [param parent_controller] that is used to fix the spatial offset of this scene in relation to it.
@export var camera_physics_origin: Node3D

@export_category("Configuration")
@export_range(0.001, 0.1, 0.0005) var mouse_sensitivity: float = 0.0025
@export_range(-4.0, 4.0, 0.05) var x_offset: float = 1.0
@export_range(-4.0, 4.0, 0.05) var y_offset: float = 0.0
@export_range(0.0, 4.0, 0.05) var z_offset: float = 2.0
@export_range(1.0, 32.0, 0.1) var obstruction_position_correction_rate: float = 8.0

@onready var camera: Camera3D = $Camera3D
@onready var camera_obstruction_check: ShapeCast3D = $CameraObstructionCheck

var _input_rotation: Vector3
var _mouse_input: Vector2
var _frozen: bool = false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera.position = Vector3(x_offset, y_offset, z_offset)
	camera.reset_physics_interpolation()
	camera_obstruction_check.target_position = camera.position

func _input(event: InputEvent) -> void:
	if _frozen: return
	if event is InputEventMouseMotion:
		_mouse_input -= event.screen_relative * mouse_sensitivity

func _physics_process(delta: float) -> void:
	
	_input_rotation.x = clampf(_input_rotation.x + _mouse_input.y, deg_to_rad(-89.0), deg_to_rad(89.0))
	_input_rotation.y += _mouse_input.x
	camera_physics_origin.basis = Basis.from_euler(Vector3(_input_rotation.x, 0.0, 0.0))
	parent_controller.global_basis = Basis.from_euler(Vector3(0.0, _input_rotation.y, 0.0))
	global_transform = camera_physics_origin.get_global_transform_interpolated()
	_mouse_input = Vector2.ZERO
	
	if camera_obstruction_check.is_colliding():
		var sphere: SphereShape3D = camera_obstruction_check.shape
		camera.global_position = camera.global_position.lerp(
			camera_obstruction_check.get_collision_point(0) + \
			(camera_obstruction_check.get_collision_normal(0) * sphere.radius), 
			(delta * obstruction_position_correction_rate)
		)
	else: camera.position = camera.position.lerp(
		Vector3(x_offset, y_offset, z_offset), (delta * obstruction_position_correction_rate * 2.0)
	)

func get_aim_vector() -> Vector3:
	return camera.project_ray_normal(
		get_viewport().get_visible_rect().size * 0.5
	)

func set_frozen(set_value: bool) -> void:
	_frozen = set_value

func is_frozen() -> bool:
	return _frozen

