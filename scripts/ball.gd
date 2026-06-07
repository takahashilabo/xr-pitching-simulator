extends RigidBody3D


## Seconds to wait after being thrown before the ball removes itself.
@export var lifetime: float = 15.0

## How often (in seconds) a fading afterimage is dropped along the
## ball's flight path. Smaller values make a denser, smoother-looking trail.
@export var trail_spawn_interval: float = 0.025

## How long each afterimage takes to shrink away after being dropped.
@export var trail_fade_time: float = 0.35

## Color (and alpha) of the trail's afterimages.
@export var trail_color: Color = Color(1.0, 0.92, 0.5, 0.55)


var _in_flight: bool = false
var _trail_timer: float = 0.0
var _trail_mesh: SphereMesh
var _trail_material: StandardMaterial3D


func _ready() -> void:
	# Built once and shared by every afterimage copy - cheap and avoids
	# allocating a new mesh/material each time one is dropped.
	_trail_mesh = SphereMesh.new()
	_trail_mesh.radius = 0.026
	_trail_mesh.height = 0.052

	_trail_material = StandardMaterial3D.new()
	_trail_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_trail_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_trail_material.albedo_color = trail_color


func _physics_process(delta: float) -> void:
	if not _in_flight:
		return

	_trail_timer += delta
	if _trail_timer >= trail_spawn_interval:
		_trail_timer = 0.0
		_spawn_afterimage()


## Drops a small fading copy of the ball at its current world position.
## Unlike a mesh rigidly attached to the ball, these are independent
## nodes left behind in the world, so they trace the actual flight path
## instead of looking like something stuck to the ball.
func _spawn_afterimage() -> void:
	var parent := get_parent()
	if not parent:
		return

	var afterimage := MeshInstance3D.new()
	afterimage.mesh = _trail_mesh
	afterimage.set_surface_override_material(0, _trail_material)
	afterimage.top_level = true
	parent.add_child(afterimage)
	afterimage.global_transform = Transform3D(Basis(), global_position)

	var tween := afterimage.create_tween()
	tween.tween_property(afterimage, "scale", Vector3.ZERO, trail_fade_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(afterimage.queue_free)


## Called by the throwing hand right after release so balls that roll away
## or get stuck eventually clean themselves up, and so the flight trail
## starts appearing.
func start_lifetime() -> void:
	_in_flight = true
	_trail_timer = 0.0
	get_tree().create_timer(lifetime).timeout.connect(_on_lifetime_expired)


func _on_lifetime_expired() -> void:
	_in_flight = false
	queue_free()
