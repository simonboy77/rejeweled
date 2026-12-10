extends Control

var refreshAnim = false;
var refreshAnimTime = 0.0

var Board = null
var ScoreBar = null
var RefreshLabel = null

func _init() -> void:
	# NOTE: important for consistent ui behaviour between editor and build
	hide()

func _ready() -> void:
	Board = $vcon/BoardRect/Board
	ScoreBar = $vcon/Bar_Score
	RefreshLabel = $vcon/BoardRect/Lbl_Refresh
	
	RefreshLabel.hide()
	
	ScoreBar.set_min(0)
	ScoreBar.set_max(200)
	
	Board.score_changed.connect(_on_score_changed)
	Board.move_count_changed.connect(_on_move_count_changed)
	Board.refreshing_board.connect(_on_refreshing_board)

func _on_score_changed(_oldScore, newScore):
	ScoreBar.set_value(newScore)

func _on_move_count_changed(_oldCount, newCount):
	print("moves: %d" % newCount)

func _on_refreshing_board():
	start_refresh_anim()

func _on_btn_clear_pressed():
	Board.soft_clear()

func _on_btn_shuffle_pressed():
	Board.shuffle()

func _process(delta) -> void:
	progress_refresh_anim(delta)

func start_refresh_anim():
	RefreshLabel.set_scale(Vector2(0.0, 0.0))
	RefreshLabel.set_rotation(0); RefreshLabel.set_visible(true)
	refreshAnim = true; refreshAnimTime = 0.0

func progress_refresh_anim(delta):
	if refreshAnim:
		refreshAnimTime = clamp(refreshAnimTime + delta, 0.0, Globals.REFRESH_ANIM_TIME)
		RefreshLabel.set_rotation(sin(refreshAnimTime * 30.0) / 6.0)
		
		var halfwayTime = Globals.REFRESH_ANIM_TIME / 2.0
		if refreshAnimTime < halfwayTime:
			var t = refreshAnimTime / halfwayTime
			RefreshLabel.set_scale(Vector2(0, 0).lerp(Vector2(1, 1), t))
		elif refreshAnimTime < Globals.REFRESH_ANIM_TIME:
			var t = (refreshAnimTime - halfwayTime) / halfwayTime
			RefreshLabel.set_scale(Vector2(1, 1).lerp(Vector2(0, 0), t))
		else:
			RefreshLabel.set_visible(false)
			refreshAnim = false
