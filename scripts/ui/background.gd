@tool
extends ColorRect

var rect: Rect2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rect = Rect2(Vector2(0, 0), size)
	rect = rect.grow(-40.0)

func _draw() -> void:
	#draw_rect(rect, Color())
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass # TODO: do some testing here
