extends Node2D

var parts: Array = []

func burst(pos: Vector2, c: Color, n := 10, speed := 220.0, size := 5.0, grav := 600.0) -> void:
	for i in n:
		parts.append([pos, Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.0) * speed, 0.5, c, size, grav])

func _process(d: float) -> void:
	for p in parts:
		p[2] -= d
		p[1].y += p[5] * d
		p[0] += p[1] * d
	parts = parts.filter(func(p): return p[2] > 0.0)
	queue_redraw()

func _draw() -> void:
	for p in parts:
		var c: Color = p[3]
		c.a *= minf(p[2] * 2.0, 1.0)
		draw_circle(p[0], p[4] * (0.5 + p[2]), c)
