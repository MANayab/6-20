extends CharacterBody2D

var hp := 3
var full := 3
var dir := -1.0
var home := 0.0
var t := 0.0
var stun := 0.0

func _physics_process(d: float) -> void:
	t += d
	stun -= d
	velocity.y += 2200.0 * d
	if is_on_floor() and fmod(t, 2.4) < d:
		velocity.y = -800.0
	velocity.x = dir * (110.0 + (full - hp) * 60.0)
	move_and_slide()
	if position.x < home - 420.0:
		dir = 1.0
	elif position.x > home + 160.0:
		dir = -1.0
	modulate.a = 0.4 if stun > 0.0 and fmod(t, 0.2) < 0.1 else 1.0
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 58.0, Color("3b0a24"))
	draw_circle(Vector2.ZERO, 52.0, Color("c0245a"))
	draw_colored_polygon(PackedVector2Array([Vector2(-32, -44), Vector2(-36, -86), Vector2(-14, -66), Vector2(0, -92), Vector2(14, -66), Vector2(36, -86), Vector2(32, -44)]), Color("f9d342"))
	for s in [-1.0, 1.0]:
		var e := Vector2(s * 18.0 + dir * 10.0, -10)
		draw_circle(e, 12.0, Color.WHITE)
		draw_circle(e + Vector2(dir * 4.0, 2), 6.0, Color.BLACK)
		draw_line(e + Vector2(s * 14.0, -20), e + Vector2(-s * 12.0, -10), Color.BLACK, 6.0)
		draw_circle(Vector2(s * 28.0 + sin(t * 9.0) * 6.0, 50), 14.0, Color("3b0a24"))
	draw_rect(Rect2(-24, 18, 48, 12), Color("3b0a24"))
	for i in hp:
		draw_circle(Vector2(-28 + i * 28, -112), 10.0, Color("ff3b3b"))
