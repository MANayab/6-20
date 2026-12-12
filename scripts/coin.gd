extends Node2D

var t := 0.0

func _process(d: float) -> void:
	t += d * 4.0
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(0, sin(t * 0.7) * 5.0), 0.0, Vector2(maxf(absf(cos(t)), 0.15), 1.0))
	draw_circle(Vector2.ZERO, 17.0, Color("b9770e"))
	draw_circle(Vector2.ZERO, 14.0, Color("f9d342"))
	draw_rect(Rect2(-3, -8, 6, 16), Color("fff3b0"))
