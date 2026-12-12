extends Node2D

const SKY := [[Color("3b9dff"), Color("cdefff")], [Color("ff6f61"), Color("ffd27f")], [Color("10173d"), Color("52459c")], [Color("7fb8e8"), Color("f4fbff")], [Color("f5a623"), Color("ffe9a8")], [Color("2a0a12"), Color("b3361f")], [Color("ff9ad5"), Color("fff0c9")], [Color("04506e"), Color("39c0c8")]]
const HILLS := [[Color("8fd08a"), Color("5cb569")], [Color("c9736b"), Color("9c4f62")], [Color("322c6e"), Color("211d4d")], [Color("dcecf7"), Color("a9c9e3")], [Color("e0a458"), Color("bd7b36")], [Color("5a1a1a"), Color("33090d")], [Color("f7b5df"), Color("c58be8")], [Color("12808a"), Color("0a4f63")]]
var level := 0
var t := 0.0

func _process(d: float) -> void:
	t += d
	queue_redraw()

func _draw() -> void:
	var s: Array = SKY[level]
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(1280, 0), Vector2(1280, 720), Vector2(0, 720)]), PackedColorArray([s[0], s[0], s[1], s[1]]))
	var cam := get_viewport().get_camera_2d()
	var x := cam.get_screen_center_position().x - 640.0 if cam else t * 60.0
	if level == 2:
		for i in 60:
			draw_circle(Vector2(fposmod(i * 197.0, 1280.0), fposmod(i * 89.0, 420.0)), 2.0, Color(1, 1, 1, 0.5 + 0.5 * sin(t * 3.0 + i)))
	for r in [90.0, 72.0, 55.0]:
		draw_circle(Vector2(1020, 140), r, Color(1, 0.95, 0.7, 0.25 if r > 60.0 else 1.0))
	for i in 5:
		var c := Vector2(fposmod(i * 310.0 - x * 0.15 - t * 12.0, 1550.0) - 130.0, 90 + (i * 67) % 170)
		for k in 3:
			draw_circle(c + Vector2(k * 40, -18 if k == 1 else 0), 34.0, Color(1, 1, 1, 0.2 if level == 2 else 0.85))
	for layer in 2:
		for i in 7:
			var cx := fposmod(i * 280.0 - x * (0.25 + 0.25 * layer), 1960.0) - 300.0
			draw_circle(Vector2(cx, 640 + layer * 80 + (i % 2) * 30), 210.0 - layer * 60.0, HILLS[level][layer])
