extends Node2D

var t := 0.0

func _process(d: float) -> void:
	t += d * 6.0
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 8, 256), Color.WHITE)
	draw_circle(Vector2(4, 0), 11.0, Color("f9d342"))
	var top := PackedVector2Array()
	var bot := PackedVector2Array()
	for i in 7:
		var p := Vector2(8 + i * 14, sin(t - i * 0.8) * i * 1.5)
		top.append(p + Vector2(0, 8))
		bot.append(p + Vector2(0, 62))
	bot.reverse()
	draw_colored_polygon(top + bot, Color("e74c3c"))
