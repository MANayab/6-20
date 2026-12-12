extends Node2D

const ACTIONS := ["left", "right", "jump", "dash", "pause"]
var size_i := 1
var flip := false
var fingers := {}

func _ready() -> void:
	visibility_changed.connect(func():
		fingers.clear()
		_apply())

func _spots() -> Dictionary:
	var r: float = [78.0, 94.0, 112.0][size_i]
	var y := 690.0 - r
	var a := 30.0 + r
	var b := a + r * 2.0 + 24.0
	var p := {"left": Vector2(a, y), "right": Vector2(b, y), "jump": Vector2(1280.0 - a, y), "dash": Vector2(1280.0 - b, y + r * 0.25)}
	if flip:
		p = {"left": Vector2(1280.0 - b, y), "right": Vector2(1280.0 - a, y), "jump": Vector2(a, y), "dash": Vector2(b, y + r * 0.25)}
	p["pause"] = Vector2(1220, 60)
	p["r"] = r
	return p

func _pick(at: Vector2) -> String:
	var s := _spots()
	if at.y < 140.0:
		return "pause" if at.x > 1140.0 else ""
	if (at.x < 640.0) != flip:
		return "left" if at.x < (s.left.x + s.right.x) / 2.0 else "right"
	return "dash" if at.distance_to(s.dash) < s.r * 0.85 else "jump"

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			fingers[e.index] = _pick(e.position)
		else:
			fingers.erase(e.index)
	elif e is InputEventScreenDrag and fingers.has(e.index):
		fingers[e.index] = _pick(e.position)
	else:
		return
	_apply()

func _apply() -> void:
	for a in ACTIONS:
		var want: bool = a in fingers.values()
		if want and not Input.is_action_pressed(a):
			Input.action_press(a)
		elif not want and Input.is_action_pressed(a):
			Input.action_release(a)
	queue_redraw()

func _chevron(c: Vector2, dir: Vector2, k: float) -> void:
	var side := dir.orthogonal()
	draw_polyline(PackedVector2Array([c - dir * k * 0.5 + side * k, c + dir * k * 0.5, c - dir * k * 0.5 - side * k]), Color.WHITE, 12.0)

func _draw() -> void:
	var s := _spots()
	for a in ACTIONS:
		var c: Vector2 = s[a]
		var r: float = 44.0 if a == "pause" else s.r * (0.72 if a == "dash" else 1.0)
		draw_circle(c, r, Color(1, 1, 1, 0.45) if a in fingers.values() else Color(0, 0, 0, 0.28))
		draw_arc(c, r, 0, TAU, 48, Color(1, 1, 1, 0.7), 5.0)
		if a == "left":
			_chevron(c, Vector2.LEFT, r * 0.4)
		elif a == "right":
			_chevron(c, Vector2.RIGHT, r * 0.4)
		elif a == "jump":
			_chevron(c, Vector2.UP, r * 0.4)
		elif a == "dash":
			_chevron(c + Vector2(-14, 0), Vector2.RIGHT, r * 0.35)
			_chevron(c + Vector2(16, 0), Vector2.RIGHT, r * 0.35)
		else:
			draw_rect(Rect2(c + Vector2(-16, -20), Vector2(10, 40)), Color.WHITE)
			draw_rect(Rect2(c + Vector2(6, -20), Vector2(10, 40)), Color.WHITE)
