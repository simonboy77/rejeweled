extends Label

const FADE_IN_TIME = 0.1
const FADE_OUT_TIME = 1.0

var timePassed:float
var started:bool

func _init():
	started = false
	hide()

func start(_position:Vector2, _size:Vector2, _text:String):
	set_scale(Vector2(0.0, 0.0))
	set_position(_position - (_size / 2.0))
	set_size(_size)
	set_text(_text)
	
	timePassed = 0.0
	started = true
	show()

func _process(delta: float) -> void:
	if started:
		timePassed += delta
		if timePassed <= FADE_IN_TIME:
			var newScale = remap(timePassed, 0.0, FADE_IN_TIME, 0.0, 1.0)
			set_scale(Vector2(newScale, newScale))
		elif timePassed <= (FADE_IN_TIME + FADE_OUT_TIME):
			var newScale = remap(timePassed, FADE_IN_TIME, FADE_OUT_TIME, 1.0, 0.2)
			set_scale(Vector2(newScale, newScale))
			
			var newAlpha = remap(timePassed, FADE_IN_TIME, FADE_OUT_TIME, 1.0, 0.0)
			#theme.font_color.a = newAlpha
			var colour = get_theme_color("font_color"); colour.a = newAlpha
			add_theme_color_override("font_color", colour)
		else:
			queue_free()
