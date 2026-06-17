@icon("res://art/graphics/2d/engine/crosshair.png")

class_name CameraTarget
extends Node3D

@export var player : PlayerContainer
@export_range (0, 1) var distance = 0.5

var target = Vector3(0,0,0)

@export var auto_offset: bool
@export var camera_offset = Vector3(0,12,12)

@export var cam : Camera3D

# NOTE: Set this to a small fraction (e.g., 0.1) in the inspector since delta is no longer used!
@export var cam_smoothness: float = 5.0

@export_flags_3d_physics var mask

@export_group("Dynamic FOV")
@export var min_fov: float = 60.0
@export var max_fov: float = 65.0
@export var fov_smoothness: float = 2.0

@export_group("Camera Constraints")
@export var camera_deadzone: float = 2.5 # Distance before camera/FOV starts moving
@export var max_follow_distance: float = 10.0 # Maximum distance for both camera follow AND reaching max FOV

func _ready():
	cam = get_viewport().get_camera_3d()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	
	if auto_offset: camera_offset = cam.position

func _process(delta):
	target = mouse_position()
	global_position = target # The actual crosshair node stays at the mouse location
	
	var player_position = player.controller.global_position
	
	# --- CALCULATE CONSTRAINED DISTANCE ---
	var player_to_target = target - player_position
	var raw_distance = player_to_target.length()
	
	var active_distance = 0.0
	
	# A. Apply Deadzone
	if raw_distance > camera_deadzone:
		# Subtract deadzone so the camera doesn't violently snap when crossing the threshold
		active_distance = raw_distance - camera_deadzone 
		
	# B. Apply Max Follow Distance Limit
	active_distance = min(active_distance, max_follow_distance)
	
	# Determine the "fake" target the camera will actually look at
	var effective_target = player_position
	if raw_distance > 0.001: # Prevent division by zero
		effective_target = player_position + (player_to_target.normalized() * active_distance)

	# --- FIXED CAMERA MOVEMENT ---
	# 1. Find the point between the player and the effective target
	var focus_point = player_position.lerp(effective_target, distance)
	
	# 2. Add the camera offset so it hovers above that focus point
	var ideal_camera_pos = focus_point + camera_offset
	
	# 3. Smoothly move the camera
	cam.global_position = cam.global_position.lerp(ideal_camera_pos, cam_smoothness * delta)

	# --- DYNAMIC FOV LOGIC ---
	# Use the constrained distance so FOV stays at min_fov inside the deadzone
	var fov_ratio = clamp(active_distance / max_follow_distance, 0.0, 1.0)
	
	var target_fov = lerp(min_fov, max_fov, fov_ratio)
	
	# Smoothly apply the new FOV (Multiplied by delta so fov_smoothness works correctly)
	cam.fov = lerp(cam.fov, target_fov, fov_smoothness * delta)

func mouse_position() -> Vector3:
	var mouse_pos = get_viewport().get_mouse_position()
	var from = cam.project_ray_origin(mouse_pos)
	var dir = cam.project_ray_normal(mouse_pos)
	var plane = Plane(Vector3.UP, 0)
	var result = plane.intersects_ray(from, dir)
	return result if result else global_position
