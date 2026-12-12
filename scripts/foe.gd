extends Node2D

var t := randf() * TAU
var dead := false

func _process(d: float) -> void:
	if dead:
		return
	t += d * 9.0
	scale.x = get_parent().dir
	queue_redraw()

func _draw() -> void:
	var up := Vector2(0, sin(t * 2.0) * 2.0)
	var k: int = get_parent().kind
	if k == 1:
		for s in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([up + Vector2(s * 14, 0), up + Vector2(s * 44, -18 + sin(t * 2.0) * 16.0), up + Vector2(s * 30, 8)]), Color.WHITE)
	for s in [-1.0, 1.0]:
		draw_circle(Vector2(s * 11.0 + sin(t) * s * 5.0, 15), 7.0, Color("3d1259"))
	for i in 4:
		var x := -22.0 + i * 11.0
		draw_colored_polygon(PackedVector2Array([up + Vector2(x, -10), up + Vector2(x + 4, -28), up + Vector2(x + 12, -12)]), Color("d35bff"))
	draw_circle(up, 22.0, Color("3d1259"))
	draw_circle(up, 19.0, [Color("8e44ad"), Color("2f7de1"), Color("3fae49")][k])
	for x in [1.0, 13.0]:
		draw_circle(up + Vector2(x, -5), 5.0, Color.WHITE)
		draw_circle(up + Vector2(x + 1.5, -4), 2.5, Color.BLACK)
	draw_line(up + Vector2(-5, -14), up + Vector2(7, -9), Color.BLACK, 3.0)
	draw_line(up + Vector2(8, -9), up + Vector2(19, -14), Color.BLACK, 3.0)
	draw_line(up + Vector2(0, 8), up + Vector2(15, 7), Color.BLACK, 4.0)
	draw_colored_polygon(PackedVector2Array([up + Vector2(3, 8), up + Vector2(6, 13), up + Vector2(9, 8)]), Color.WHITE)
