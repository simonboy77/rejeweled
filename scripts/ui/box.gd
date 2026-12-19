@tool
class_name ReBox extends Control

@export var background:Color = Color(0.5, 0.5, 0.5, 1.0)
@export var border:int = 10
@export var borderColour:Color = Color(0.0, 0.0, 0.0, 1.0)

func _ready():
	# NOTE: this is needed to allow edits to the exported values to be reflected in the editor ui
	if Engine.is_editor_hint():
		# NOTE: due to https://github.com/godotengine/godot/issues/91713 EditorInterface can't be used directly
		var editorInterface = Engine.get_singleton("EditorInterface")
		if editorInterface:
			editorInterface.get_inspector().property_edited.connect(on_editor_property_changed)

func on_editor_property_changed(_property):
	queue_redraw()

func _draw():
	var rect = Rect2(Vector2(0, 0), size)
	
	if border > 0.0: # NOTE: border is draw outward
		draw_rect(rect.grow(border), borderColour)
		
	draw_rect(rect, background)
