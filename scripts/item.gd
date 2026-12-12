extends Node2D

var kind := "spike"
var on := false
var t := 0.0

func _process(d: float) -> void:
	t += d
	queue_redraw()

func _draw() -> void:
	if kind == "spike":
		for i in 3:
			var x := -30.0 + i * 20.0
			draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 10, -30), Vector2(x + 20, 0)]), Color("d7dde8"))
	elif kind == "spring":
		var h := 24.0 if not on else 40.0
		draw_polyline(PackedVector2Array([Vector2(-18, 0), Vector2(18, -h * 0.3), Vector2(-18, -h * 0.6), Vector2(18, -h)]), Color("cfd8e3"), 6.0)
		draw_rect(Rect2(-28, -h - 10, 56, 10), Color("ff3b6b"))
	elif kind == "check":
		draw_rect(Rect2(-3, -110, 6, 110), Color.WHITE)
		draw_colored_polygon(PackedVector2Array([Vector2(3, -110), Vector2(46, -95), Vector2(3, -78)]), Color("39e05a") if on else Color("777f8c"))
	else:
		var p := Vector2(0, sin(t * 4.0) * 6.0)
		var c: Color = {"shield": Color("38b6ff"), "jump": Color("7ed957"), "magnet": Color("ff5757")}[kind]
		draw_circle(p, 26.0, Color(c, 0.35))
		draw_circle(p, 19.0, c)
		if kind == "shield":
			draw_arc(p, 10.0, 0, TAU, 20, Color.WHITE, 4.0)
		elif kind == "jump":
			for y in [-4.0, 6.0]:
				draw_polyline(PackedVector2Array([p + Vector2(-9, y + 5), p + Vector2(0, y - 4), p + Vector2(9, y + 5)]), Color.WHITE, 4.0)
		else:
			draw_arc(p, 9.0, 0, PI, 12, Color.WHITE, 6.0)
			for x in [-9.0, 9.0]:
				draw_line(p + Vector2(x, 0), p + Vector2(x, -10), Color.WHITE, 6.0)
