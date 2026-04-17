extends Node2D

var zoom_speed = 0.1
var min_zoom = 0.1
var max_zoom = 5.0

func _unhandled_input(event):
	# Panning: Middle mouse button
	if event is InputEventMouseMotion and event.button_mask == MOUSE_BUTTON_MASK_MIDDLE:
		$Camera2D.position -= event.relative * $Camera2D.zoom
	
	# Zooming: Mouse wheel
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			$Camera2D.zoom += Vector2(zoom_speed, zoom_speed)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			$Camera2D.zoom -= Vector2(zoom_speed, zoom_speed)
		$Camera2D.zoom = $Camera2D.zoom.clamp(Vector2(min_zoom, min_zoom), Vector2(max_zoom, max_zoom))
