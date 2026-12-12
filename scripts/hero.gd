extends Node2D

const SKINS := [["PIP", Color("22c9a8"), 0, "all-rounder"], ["BLAZE", Color("ff7a2f"), 4, "fast"], ["MOCHI", Color("ff7eb6"), 9, "high jump"], ["BOLT", Color("8fa6bf"), 15, "magnet"], ["SHADE", Color("8a6cf0"), 21, "double jump"]]
static var skin := 0
var t := 0.0
var clock := 0.0
var face := 1.0
var size := 1.0
var sq := Vector2.ONE
var was_air := false
var air := false
var run := 1.0

func _process(d: float) -> void:
	var b = get_parent()
	var v := Vector2(380, 0)
	if b is CharacterBody2D:
		v = b.velocity
		face = b.face
		air = not b.is_on_floor()
		if air and not was_air and v.y < -100.0:
			sq = Vector2(0.75, 1.3)
		elif was_air and not air:
			sq = Vector2(1.35, 0.7)
		was_air = air
	run = clampf(absf(v.x) / 380.0, 0.0, 1.0)
	clock += d
	t += d * (3.0 + run * 14.0)
	sq = sq.lerp(Vector2.ONE, minf(d * 10.0, 1.0))
	scale = Vector2(face * sq.x, sq.y) * size
	if b is CharacterBody2D:
		position.y = 28.0 * (1.0 - sq.y)
	queue_redraw()

func _leg(side: float, phase: float, c: Color) -> void:
	var foot := Vector2(side + sin(phase) * 15.0 * run, 25.0 - maxf(0.0, cos(phase)) * 10.0 * run)
	if air:
		foot = Vector2(side * 2.0, 20.0 + side * 0.6)
	draw_line(Vector2(side, 10), foot, c, 7.0)
	draw_circle(foot + Vector2(3, 0), 6.0, Color("e8452c"))

func _ball(p: Vector2, r: float, c: Color) -> void:
	draw_circle(p, r + 3.0, Color("0b3d33"))
	draw_circle(p, r, c)

func _draw() -> void:
	var p = get_parent()
	if p is CharacterBody2D and p.shield:
		draw_arc(Vector2.ZERO, 46.0, 0, TAU, 32, Color(0.3, 0.8, 1.0, 0.8), 4.0)
	var bob := sin(t * 2.0) * 2.0 * run + sin(clock * 3.0) * (1.0 - run)
	var scarf := PackedVector2Array()
	for i in 6:
		scarf.append(Vector2(-4 - i * (4.0 + run * 5.0), bob - 1 + sin(t - i * 0.9) * i * 1.3 + i * (1.0 - run) * 3.0))
	draw_polyline(scarf, Color("ff8c1a"), 8.0)
	_leg(-6.0, t + PI, Color("0b3d33"))
	_leg(6.0, t, Color("12705c"))
	var up := Vector2(0, bob)
	_ball(up + Vector2(0, 6), 14.0, SKINS[skin][1].darkened(0.15))
	draw_circle(up + Vector2(4, 8), 8.0, Color("c8fff0"))
	_ball(up + Vector2(2, -13), 17.0, SKINS[skin][1])
	var sway := sin(t) * 3.0 - run * 6.0
	_top(up, sway)
	for x in [6.0, 15.0]:
		if fmod(clock, 3.0) < 0.12:
			draw_line(up + Vector2(x - 4, -15), up + Vector2(x + 4, -15), Color.BLACK, 2.0)
		else:
			draw_circle(up + Vector2(x, -16), 5.0, Color.WHITE)
			draw_circle(up + Vector2(x + 1.5, -15), 2.8, Color.BLACK)
	draw_arc(up + Vector2(10, -8), 4.0, 0.2, PI - 0.2, 8, Color.BLACK, 2.0)
	var hand := Vector2(-16, -8) if air else Vector2(-sin(t) * 13.0 * run - 2, 15)
	draw_line(up + Vector2(0, 2), up + hand, Color("12705c"), 6.0)
	draw_circle(up + hand, 4.5, Color("c8fff0"))

func _tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([a, b, c]), col)

func _top(up: Vector2, sway: float) -> void:
	var col: Color = SKINS[skin][1]
	if skin == 0:
		_tri(up + Vector2(0, -30), up + Vector2(-13 + sway, -42), up + Vector2(3 + sway, -41), Color("9be83f"))
	elif skin == 1:
		for k in 3:
			_tri(up + Vector2(-10 + k * 9, -27), up + Vector2(-20 + k * 10 + sway, -48), up + Vector2(1 + k * 9, -29), Color("ffd23f"))
	elif skin == 2:
		for x in [-9.0, 13.0]:
			_tri(up + Vector2(x - 8, -25), up + Vector2(x, -45), up + Vector2(x + 8, -26), col)
	elif skin == 3:
		draw_line(up + Vector2(2, -30), up + Vector2(2 + sway, -45), Color("333b47"), 4.0)
		draw_circle(up + Vector2(2 + sway, -46), 6.0, Color("ff3b3b"))
	else:
		for x in [-10.0, 14.0]:
			_tri(up + Vector2(x - 5, -26), up + Vector2(x * 1.7, -46), up + Vector2(x + 5, -27), Color("2b1b55"))
