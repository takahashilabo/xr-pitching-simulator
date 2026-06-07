extends Node3D


## Single numbered panel for the "Strike Out" (ストラックアウト) target.
##
## Stands upright until a thrown ball flies through its sensor area, at
## which point it tips backward like the panels on the real arcade game
## and stays down until reset_panel() is called (e.g. when the player
## presses the controller's A/X button to bring everything back up).


## Number painted on the panel's face (1-9 in the standard layout)
@export var panel_number: int = 1:
	set(value):
		panel_number = value
		if _label:
			_label.text = str(value)

## Width/height of the panel, in meters
@export var panel_size: Vector2 = Vector2(0.5, 0.5)

## Local X rotation the panel falls to when knocked down. Negative tips
## the top of the panel away from the thrower (backward and down).
@export var fallen_rotation_degrees: float = -100.0

@export var fall_duration: float = 0.12
@export var reset_duration: float = 0.45

## Emitted the instant this panel is knocked down
signal knocked_down(panel_number: int)


var _is_down: bool = false
var _label: Label3D
var _area: Area3D
var _tween: Tween


func _ready() -> void:
	_build_visuals()


func _build_visuals() -> void:
	var half_height := panel_size.y * 0.5

	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(panel_size.x, panel_size.y, 0.05)
	mesh_instance.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.95, 0.95, 1.0)
	mat.roughness = 0.7
	mesh_instance.set_surface_override_material(0, mat)
	mesh_instance.position = Vector3(0.0, half_height, 0.0)
	add_child(mesh_instance)

	_label = Label3D.new()
	_label.text = str(panel_number)
	_label.font_size = 160
	_label.outline_size = 24
	_label.modulate = Color(0.1, 0.1, 0.12, 1.0)
	# No billboard: the label must be a rigid part of the panel so the
	# number tips over together with it instead of staying upright and
	# always facing the player.
	_label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	_label.position = Vector3(0.0, half_height, 0.05)
	add_child(_label)

	_area = Area3D.new()
	_area.collision_layer = 0
	_area.collision_mask = 4 # matches Ball.collision_layer so thrown balls are detected
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(panel_size.x, panel_size.y, 0.3)
	shape.shape = box_shape
	shape.position = Vector3(0.0, half_height, 0.0)
	_area.add_child(shape)
	add_child(_area)
	_area.body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node3D) -> void:
	knock_down()


## Tips the panel over. No-op if it's already down.
func knock_down() -> void:
	if _is_down:
		return
	_is_down = true
	knocked_down.emit(panel_number)
	_animate_to(fallen_rotation_degrees, fall_duration)


## Brings the panel back upright. No-op if it's already standing.
func reset_panel() -> void:
	if not _is_down:
		return
	_is_down = false
	_animate_to(0.0, reset_duration)


func _animate_to(target_degrees: float, duration: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_QUAD)
	_tween.set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "rotation_degrees:x", target_degrees, duration)
