@tool
class_name ReButton
extends BaseButton

# NOTE: when changing @tool nodes, remember to reload the scene
const CLR_BASE   = 0; const CLR_TOP    = 1; const CLR_SIDES = 2
const CLR_BOTTOM = 3; const CLR_BORDER = 4; const CLR_SEAM  = 5

var coloursBasic   = [ 0x1ea7e1ff, 0x62d0ffff, 0x2db5eeff, 0x1c82adff, 0x14516bff, 0x00000064 ]
var coloursConfirm = [ 0x80be1fff, 0xaadb5cff, 0x8cc92cff, 0x6da615ff, 0x44690bff, 0x00000064 ]
var coloursCancel  = [ 0xc83e3eff, 0xee6b6bff, 0xd44c4cff, 0xaa3030ff, 0x932828ff, 0x00000064 ]

@export var text: String = "Click Me"
@export_range(0.1, 1.0, 0.05) var textScale: float = 0.6

@export_range(4, 40, 1) var widthBorder: float = 10.0
@export_range(4, 40, 1) var widthSlant:  float = 20.0
@export_range(4, 20, 1) var widthSeam:   float =  8.0

enum Style { Basic, Confirm, Cancel }
@export var style: Style = Style.Basic

func _ready() -> void:
	# NOTE: this is needed to allow edits to the exported values to be reflected in the editor ui
	if Engine.is_editor_hint():
		# NOTE: due to https://github.com/godotengine/godot/issues/91713 EditorInterface can't be used directly
		var editorInterface = Engine.get_singleton("EditorInterface")
		if editorInterface:
			editorInterface.get_inspector().property_edited.connect(on_editor_property_changed)

func on_editor_property_changed(_property):
	queue_redraw()

func _draw() -> void:
	var colours = coloursBasic
	if(style == Style.Confirm): colours = coloursConfirm
	if(style == Style.Cancel):  colours = coloursCancel
	
	var rect = Rect2(Vector2(0, 0), size)
	var base = rect.grow(-widthBorder)
	
	# draw border
	draw_rect(rect, colours[CLR_BORDER])
	
	if button_pressed: # draw seam and shrink base
		draw_rect(base, colours[CLR_SEAM])
		base = base.grow(-widthSeam)
	
	# draw base
	draw_rect(base, colours[CLR_BASE])
	
	# calc and draw the inside of the button (for readability i've decided to recalc every frame)
	var left  = base.position.x; var top    = base.position.y
	var right = base.end.x;      var bottom = base.end.y
	
	var topLeft  = Vector2(left,  top); var bottomLeft  = Vector2(left,  bottom)
	var topRight = Vector2(right, top); var bottomRight = Vector2(right, bottom)
	
	var innerTopLeft     = Vector2(left  + widthSlant, top    + widthSlant)
	var innerTopRight    = Vector2(right - widthSlant, top    + widthSlant)
	var innerBottomLeft  = Vector2(left  + widthSlant, bottom - widthSlant)
	var innerBottomRight = Vector2(right - widthSlant, bottom - widthSlant)
	
	var polyTop    = PackedVector2Array([ topLeft,     topRight,    innerTopRight,    innerTopLeft     ])
	var polyRight  = PackedVector2Array([ topRight,    bottomRight, innerBottomRight, innerTopRight    ])
	var polyBottom = PackedVector2Array([ bottomRight, bottomLeft,  innerBottomLeft,  innerBottomRight ])
	var polyLeft   = PackedVector2Array([ topLeft,     bottomLeft,  innerBottomLeft,  innerTopLeft     ])
	
	draw_polygon(polyTop,    [ colours[CLR_TOP   ] ])
	draw_polygon(polyRight,  [ colours[CLR_SIDES ] ])
	draw_polygon(polyBottom, [ colours[CLR_BOTTOM] ])
	draw_polygon(polyLeft,   [ colours[CLR_SIDES ] ])
	
	# draw text
	if !text.is_empty():
		var textSize = base.size.y * textScale
		
		var font = get_theme_default_font();
		var textDim  = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, textSize)
		textDim.y = -(font.get_ascent(textSize) - font.get_descent(textSize))
		# NOTE: for nicer vertical alignment
		
		var textPos  = base.get_center() - (textDim / 2)
		draw_string(font, textPos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, textSize, Color(1, 1, 1))

func set_text(newText:String):
	text = newText
	queue_redraw()

func _get_minimum_size():
	var minSize = ( (widthBorder * 2) + (widthSeam * 2) + (widthSlant * 2) ) * 2
	return Vector2(minSize, minSize)

func _process(_delta: float) -> void:
	pass
