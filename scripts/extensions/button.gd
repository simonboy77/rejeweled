@tool
class_name ReButton extends BaseButton

# TODO: either implement a hover, or disable redraw on hover

enum Scheme { Basic, Confirm, Cancel }
enum Icon { None, Next, Redo, Back, Exit }

@export var text:String = ""
@export var icon:Icon   = Icon.None
@export var colourScheme:Scheme = Scheme.Basic

@export_group("Text & Icon Properties")
@export var colour:Color = Color(1.0, 1.0, 1.0, 1.0)
@export_range(0.1, 1.0, 0.05) var ratio: float = 0.6
@export_range(0.04, 0.2, 0.02) var iconWeight:float = 0.12
@export var border:int = 10
@export var borderColour:Color = Color(0.0, 0.0, 0.0, 1.0)

@export_group("Visual")
@export_range(4, 40, 1) var widthBorder:float = 10.0
@export_range(4, 40, 1) var widthSlant:float  = 20.0
@export_range(4, 20, 1) var widthSeam:float   =  8.0

const CLR_BASE   = 0; const CLR_TOP    = 1; const CLR_SIDES = 2
const CLR_BOTTOM = 3; const CLR_BORDER = 4; const CLR_SEAM  = 5

var coloursBasic   = [ 0x1ea7e1ff, 0x62d0ffff, 0x2db5eeff, 0x1c82adff, 0x14516bff, 0x00000064 ]
var coloursConfirm = [ 0x80be1fff, 0xaadb5cff, 0x8cc92cff, 0x6da615ff, 0x44690bff, 0x00000064 ]
var coloursCancel  = [ 0xc83e3eff, 0xee6b6bff, 0xd44c4cff, 0xaa3030ff, 0x932828ff, 0x00000064 ]

const colourTextDisabled = 0xC0C0C0FF

var textNode:Label = null

func _ready() -> void:
	for child in get_children(): # NOTE: remove all children (peacefully)
		remove_child(child); child.queue_free()
	
	textNode = Label.new()
	textNode.set_horizontal_alignment(HORIZONTAL_ALIGNMENT_CENTER)
	textNode.set_vertical_alignment(VERTICAL_ALIGNMENT_CENTER)
	textNode.set_resize_font_to_fit(true)
	textNode.set_maximum_font_size(1000)
	textNode.add_theme_color_override("font_outline_color", borderColour)
	add_child(textNode)
	
	# NOTE: this is needed to allow edits to the exported values to be reflected in the editor ui
	if Engine.is_editor_hint():
		# NOTE: due to https://github.com/godotengine/godot/issues/91713 EditorInterface can't be used directly
		var editorInterface = Engine.get_singleton("EditorInterface")
		if editorInterface:
			editorInterface.get_inspector().property_edited.connect(on_editor_property_changed)

func on_editor_property_changed(_property):
	queue_redraw()

func _draw() -> void:
	var coloursRef = coloursBasic.duplicate()
	if(colourScheme == Scheme.Confirm): coloursRef = coloursConfirm
	if(colourScheme == Scheme.Cancel):  coloursRef = coloursCancel
	var colours = coloursRef.duplicate()
	
	if is_disabled(): # NOTE: turn colours to grayscale if button is disabled
		for colourIndex in colours.size():
			colours[colourIndex] = Globals.hex_colour_to_grayscale(colours[colourIndex])
	
	var rect = Rect2(Vector2(0, 0), size)
	var base = rect.grow(-widthBorder)
	
	# draw border
	draw_rect(rect, colours[CLR_BORDER])
	
	if is_pressed() && !is_disabled(): # draw seam and shrink base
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
	
	base = base.grow(-widthSlant)
	var contentRect = Globals.rect_from_center(base.get_center(), base.size * ratio)
	
	# populate textNode
	var textNodeColour:Color = colour if !is_disabled() else Color(colourTextDisabled)
	textNode.add_theme_color_override("font_color", textNodeColour)
	textNode.add_theme_constant_override("outline_size", border)
	
	textNode.set_size(contentRect.size)
	textNode.set_position(contentRect.position)
	textNode.set_text(text) # if text is empty, the textNode gets emptied
	
	# draw icon
	match(icon):
		Icon.Next: Drawing.draw_icon_next(self, contentRect, iconWeight, colour, border, borderColour)
		Icon.Redo: Drawing.draw_icon_redo(self, contentRect, iconWeight, colour, border, borderColour)
		Icon.Back: Drawing.draw_icon_back(self, contentRect, iconWeight, colour, border, borderColour)
		Icon.Exit: Drawing.draw_icon_exit(self, contentRect, iconWeight, colour, border, borderColour)

func set_text(newText:String):
	text = newText
	queue_redraw()

func _get_minimum_size():
	var minSize = ( (widthBorder * 2) + (widthSeam * 2) + (widthSlant * 2) ) * 2
	return Vector2(minSize, minSize)
