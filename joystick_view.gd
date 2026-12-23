extends Control
var game: Node
var last_pos = Vector2.INF
var last_axis = Vector2.INF
func _process(_delta):
	if not is_instance_valid(game): return
	var center = game.move_origin if game.move_id>=0 else Vector2(125,565)
	if center!=last_pos or game.move_axis!=last_axis:
		last_pos=center
		last_axis=game.move_axis
		queue_redraw()
func _draw():
	if not is_instance_valid(game): return
	var center = game.move_origin if game.move_id>=0 else Vector2(125,565)
	draw_circle(center,85,Color(.03,.04,.06,.40))
	draw_arc(center,85,0,TAU,48,Color(.85,.78,.65,.65),2.0,true)
	draw_circle(center+game.move_axis*62,28,Color(.85,.78,.65,.55))
