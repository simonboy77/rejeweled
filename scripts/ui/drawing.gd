# NOTE: this script is a Project Global
@tool
extends Node2D

# TODO: draw_arrow_internal function

# TODO: this isn't actually calculated properly, if it's changed you'll see
const ARROW_ANGLE:float = 45.0

func draw_icon_next(canvas:CanvasItem, rect:Rect2, thicknessRatio:float, colour:Color, borderThickness:float = 0.0, borderColour:Color = Color(0, 0, 0, 1)):
	var sideLength = min(rect.size.x, rect.size.y)
	var lineThickness = sideLength * thicknessRatio
	
	# NOTE: compensate for outwards expsansion
	sideLength -= lineThickness + (borderThickness * 2.0)
	var drawRect = Globals.rect_square_from_center(rect.get_center(), sideLength)
	
	var arrowLength = sideLength * 0.5
	var arrowTail    = Vector2(drawRect.position.x, drawRect.get_center().y)
	var arrowTip   = Vector2(drawRect.end.x, drawRect.get_center().y)
	var arrowRadian = deg_to_rad(ARROW_ANGLE)
	var arrowTop    = arrowTip - (Vector2(-sin(-arrowRadian), cos(-arrowRadian)) * arrowLength)
	var arrowBottom = arrowTip - (Vector2(-sin(-arrowRadian), -cos(arrowRadian)) * arrowLength)
	
	if borderThickness > 0.0:
		var borderLineThickness = lineThickness + (borderThickness * 2.0)
		draw_icon_back_internal(canvas, borderColour, borderLineThickness, arrowTail, arrowTip, arrowTop, arrowBottom)
	
	draw_icon_back_internal(canvas, colour, lineThickness, arrowTail, arrowTip, arrowTop, arrowBottom)

func draw_icon_redo(canvas:CanvasItem, rect:Rect2, thicknessRatio:float, colour:Color, borderThickness:float = 0.0, borderColour:Color = Color(0, 0, 0, 1)):
	var sideLength = min(rect.size.x, rect.size.y)
	var lineThickness = sideLength * thicknessRatio
	
	# NOTE: compensate for outwards expsansion
	sideLength -= lineThickness + (borderThickness * 2.0)
	var drawRect = Globals.rect_square_from_center(rect.get_center(), sideLength)
	
	var arcCenter = drawRect.get_center()
	var arcStart  = Vector2(arcCenter.x, drawRect.end.y)
	var arcEnd    = Vector2(drawRect.end.x, arcCenter.y)
	var arcRadius = sideLength / 2.0
	
	var arrowLength = sideLength * 0.25
	var arrowTip    = arcEnd + Vector2(0.0, arrowLength)
	var arrowRadian = deg_to_rad(ARROW_ANGLE)
	var arrowLeft   = arrowTip - (Vector2(sin( arrowRadian), cos( arrowRadian)) * arrowLength)
	var arrowRight  = arrowTip - (Vector2(sin(-arrowRadian), cos(-arrowRadian)) * arrowLength)
	
	if borderThickness > 0.0:
		var borderLineThickness = lineThickness + (borderThickness * 2.0)
		draw_icon_redo_internal(canvas, borderColour, borderLineThickness, arcCenter, arcStart, arcEnd, arcRadius, arrowTip, arrowLeft, arrowRight)
	
	draw_icon_redo_internal(canvas, colour, lineThickness, arcCenter, arcStart, arcEnd, arcRadius, arrowTip, arrowLeft, arrowRight)

func draw_icon_back(canvas:CanvasItem, rect:Rect2, thicknessRatio:float, colour:Color, borderThickness:float = 0.0, borderColour:Color = Color(0, 0, 0, 1)):
	var sideLength = min(rect.size.x, rect.size.y)
	var lineThickness = sideLength * thicknessRatio
	
	# NOTE: compensate for outwards expsansion
	sideLength -= lineThickness + (borderThickness * 2.0)
	var drawRect = Globals.rect_square_from_center(rect.get_center(), sideLength)
	
	var arrowLength = sideLength * 0.5
	var arrowTail   = Vector2(drawRect.end.x, drawRect.get_center().y)
	var arrowTip    = Vector2(drawRect.position.x, drawRect.get_center().y)
	var arrowRadian = deg_to_rad(ARROW_ANGLE)
	var arrowTop    = arrowTip - (Vector2(sin(-arrowRadian), cos(-arrowRadian)) * arrowLength)
	var arrowBottom = arrowTip - (Vector2(sin(-arrowRadian), -cos(arrowRadian)) * arrowLength)
	
	if borderThickness > 0.0:
		var borderLineThickness = lineThickness + (borderThickness * 2.0)
		draw_icon_back_internal(canvas, borderColour, borderLineThickness, arrowTail, arrowTip, arrowTop, arrowBottom)
	
	draw_icon_back_internal(canvas, colour, lineThickness, arrowTail, arrowTip, arrowTop, arrowBottom)

func draw_icon_exit(canvas:CanvasItem, rect:Rect2, thicknessRatio:float, colour:Color, borderThickness:float = 0.0, borderColour:Color = Color(0, 0, 0, 1)):
	var sideLength = min(rect.size.x, rect.size.y)
	var lineThickness = sideLength * thicknessRatio
	
	# NOTE: compensate for outwards expsansion
	sideLength -= lineThickness + (borderThickness * 2.0)
	var drawRect = Globals.rect_square_from_center(rect.get_center(), sideLength)
	
	var topLeft  = drawRect.position
	var topRight = Vector2(drawRect.end.x, drawRect.position.y)
	var botLeft  = Vector2(drawRect.position.x, drawRect.end.y)
	var botRight = drawRect.end
	
	if borderThickness > 0.0:
		var borderLineThickness = lineThickness + (borderThickness * 2.0)
		draw_icon_exit_internal(canvas, borderColour, borderLineThickness, topLeft, topRight, botLeft, botRight)
	
	draw_icon_exit_internal(canvas, colour, lineThickness, topLeft, topRight, botLeft, botRight)

func draw_icon_redo_internal(canvas:CanvasItem, colour:Color, thickness:float, arcCenter:Vector2, arcStart:Vector2, arcEnd:Vector2, arcRadius:float, arrowTip:Vector2, arrowLeft:Vector2, arrowRight:Vector2, antialiasing:bool = true):
	var startAngle = deg_to_rad(90.0); var endAngle = deg_to_rad(360.0); var segments = 50
	
	canvas.draw_arc(arcCenter, arcRadius, startAngle, endAngle, segments, colour, thickness, antialiasing)
	canvas.draw_circle(arcStart, (thickness / 2.0), colour, true, -1.0, antialiasing)
	canvas.draw_circle(arcEnd,   (thickness / 2.0), colour, true, -1.0, antialiasing) # to fill small gap
	
	canvas.draw_line(arcEnd, arrowTip, colour, thickness, antialiasing)
	canvas.draw_circle(arrowTip, (thickness / 2.0), colour, true, -1.0, antialiasing)
	
	canvas.draw_line(arrowTip, arrowLeft, colour, thickness, antialiasing)
	canvas.draw_circle(arrowLeft, (thickness / 2.0), colour, true, -1.0, antialiasing)
	
	canvas.draw_line(arrowTip, arrowRight, colour, thickness, antialiasing)
	canvas.draw_circle(arrowRight, (thickness / 2.0), colour, true, -1.0, antialiasing)

func draw_icon_back_internal(canvas:CanvasItem, colour:Color, thickness:float, arrowTail:Vector2, arrowTip:Vector2, arrowTop:Vector2, arrowBottom:Vector2, antialiasing:bool = true):
	canvas.draw_line(arrowTail, arrowTip, colour, thickness, antialiasing)
	canvas.draw_circle(arrowTail, (thickness / 2.0), colour, true, -1.0, antialiasing)
	canvas.draw_circle(arrowTip,  (thickness / 2.0), colour, true, -1.0, antialiasing)
	
	canvas.draw_line(arrowTip, arrowTop, colour, thickness, antialiasing)
	canvas.draw_circle(arrowTop, (thickness / 2.0), colour, true, -1.0, antialiasing)
	
	canvas.draw_line(arrowTip, arrowBottom, colour, thickness, antialiasing)
	canvas.draw_circle(arrowBottom, (thickness / 2.0), colour, true, -1.0, antialiasing)

func draw_icon_exit_internal(canvas:CanvasItem, colour:Color, thickness:float, topLeft:Vector2, topRight:Vector2, botLeft:Vector2, botRight:Vector2, antialiasing:bool = true):
	canvas.draw_line(topLeft, botRight, colour, thickness, antialiasing)
	canvas.draw_circle(topLeft,  (thickness / 2.0), colour, true, -1.0, antialiasing)
	canvas.draw_circle(botRight, (thickness / 2.0), colour, true, -1.0, antialiasing)
	
	canvas.draw_line(botLeft, topRight, colour, thickness, antialiasing)
	canvas.draw_circle(botLeft,  (thickness / 2.0), colour, true, -1.0, antialiasing)
	canvas.draw_circle(topRight, (thickness / 2.0), colour, true, -1.0, antialiasing)
