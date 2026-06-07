extends XRController3D


## Throwing Hand Controller
##
## Attach to the XRController3D used to throw. While the trigger is held,
## a ball is grabbed and rigidly follows the hand. On release, the ball is
## launched with the hand's recent average velocity - i.e. the tangential
## velocity of the arc the hand was swinging through at the moment of
## release - plus the hand's spin, so the throw direction and speed come
## directly from how the player swung the controller.


## Ball scene to instantiate when the trigger is squeezed
@export var ball_scene: PackedScene

## Node that thrown (released) balls are reparented under
@export var throw_root_path: NodePath

## Offset from the controller's aim pose to where the ball is held in the hand
@export var hold_offset: Vector3 = Vector3(0.0, -0.02, -0.07)

## Number of recent physics frames averaged to determine release velocity
@export var velocity_sample_count: int = 6

## Multiplier applied to the measured linear velocity at release.
## Slightly above 1.0 compensates for the hand decelerating just before
## the trigger fully releases. Bumped by roughly another 1.5x (1.15 -> 1.725)
## so thrown balls actually reach the target downrange.
@export var throw_power: float = 1.725

## Action name for the analog/click trigger
@export var trigger_action: String = "trigger_click"


var _held_ball: RigidBody3D = null
var _trigger_was_down: bool = false
var _velocity_averager: XRToolsVelocityAverager
var _throw_root: Node3D


func _ready() -> void:
	_velocity_averager = XRToolsVelocityAverager.new(velocity_sample_count)

	_throw_root = get_node_or_null(throw_root_path)
	if not _throw_root:
		_throw_root = get_tree().current_scene


func _physics_process(delta: float) -> void:
	var trigger_down := is_button_pressed(trigger_action)

	if trigger_down and not _trigger_was_down:
		_grab_new_ball()
	elif _trigger_was_down and not trigger_down:
		_release_ball()

	_trigger_was_down = trigger_down

	if _held_ball:
		_velocity_averager.add_transform(delta, _held_ball.global_transform)


func _grab_new_ball() -> void:
	if _held_ball or not ball_scene:
		return

	var ball: RigidBody3D = ball_scene.instantiate()
	add_child(ball)
	ball.transform = Transform3D(Basis(), hold_offset)
	ball.freeze = true
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO

	_held_ball = ball
	_velocity_averager.clear()


func _release_ball() -> void:
	if not _held_ball:
		return

	var ball := _held_ball
	_held_ball = null

	# The averaged velocity of the ball's own grip point is the tangential
	# velocity of the swing's arc at the instant of release - exactly the
	# direction and speed the ball should be thrown with.
	var release_linear_velocity := _velocity_averager.linear_velocity() * throw_power
	var release_angular_velocity := _velocity_averager.angular_velocity()
	var release_transform := ball.global_transform

	remove_child(ball)
	_throw_root.add_child(ball)
	ball.global_transform = release_transform
	ball.freeze = false
	ball.linear_velocity = release_linear_velocity
	ball.angular_velocity = release_angular_velocity
	ball.start_lifetime()
