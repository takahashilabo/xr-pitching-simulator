extends Node3D


## "Strike Out" (ストラックアウト) target manager.
##
## Builds a 3x3 grid of numbered panels (1-9) in front of the backstop.
## Each panel tips over when a thrown ball passes through it, and every
## panel can be brought back upright at once by pressing the A/X button
## on either hand controller - so both right- and left-handed players
## can reset the board themselves mid-game.


const PanelScript := preload("res://scripts/strike_out_panel.gd")


@export var columns: int = 3
@export var rows: int = 3
@export var panel_size: Vector2 = Vector2(0.5, 0.5)
@export var panel_gap: Vector2 = Vector2(0.15, 0.15)

## Center of the 3x3 grid, in this node's local space. The panels now
## stand on their own (no backstop wall behind them), so the grid just
## floats in place at a comfortable height.
@export var grid_center: Vector3 = Vector3(0.0, 1.25, 0.0)

## Action that resets every knocked-down panel when newly pressed.
## Checked on every XR controller in the scene so whichever hand the
## player throws with, the same button brings the board back up.
@export var reset_action: String = "ax_button"


var _panels: Array = []
var _controllers: Array = []
var _reset_was_down: bool = false


func _ready() -> void:
	_build_grid()
	_collect_controllers(get_tree().root)


func _build_grid() -> void:
	var step := panel_size + panel_gap
	var total_width := step.x * float(columns - 1)
	var total_height := step.y * float(rows - 1)
	var number := 1

	for row in range(rows):
		for col in range(columns):
			var panel := Node3D.new()
			panel.set_script(PanelScript)
			panel.panel_number = number
			panel.panel_size = panel_size
			add_child(panel)

			var x := grid_center.x - total_width * 0.5 + float(col) * step.x
			var y := grid_center.y + total_height * 0.5 - float(row) * step.y
			panel.position = Vector3(x, y, grid_center.z)

			_panels.append(panel)
			number += 1


func _collect_controllers(node: Node) -> void:
	if node is XRController3D:
		_controllers.append(node)
	for child in node.get_children():
		_collect_controllers(child)


func _physics_process(_delta: float) -> void:
	if _controllers.is_empty():
		return

	var reset_down := false
	for controller in _controllers:
		if controller.is_button_pressed(reset_action):
			reset_down = true
			break

	if reset_down and not _reset_was_down:
		reset_all()
	_reset_was_down = reset_down


## Brings every knocked-down panel back upright.
func reset_all() -> void:
	for panel in _panels:
		panel.reset_panel()
