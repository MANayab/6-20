extends AnimatableBody2D

var base := Vector2.ZERO
var t := 0.0

func _physics_process(d: float) -> void:
	t += d
	position = base + Vector2(sin(t * 1.4) * 90.0, 0)

func _draw() -> void:
	draw_rect(Rect2(-64, -16, 128, 32), Color("5a3b1c"))
	draw_rect(Rect2(-60, -14, 120, 10), Color("f0b04a"))
