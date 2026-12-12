extends CharacterBody2D

var dir := -1.0
var kind := 0
var speed := 90.0
var t := randf() * 3.0
var base := Vector2.ZERO

func _physics_process(d: float) -> void:
	t += d * speed / 90.0
	if kind == 1:
		position = base + Vector2(sin(t * 1.2) * 150.0, sin(t * 4.0) * 30.0)
		dir = signf(cos(t * 1.2))
		return
	velocity.y += 2200.0 * d
	if kind == 2 and is_on_floor() and fmod(t, 1.6) < d:
		velocity.y = -650.0
	velocity.x = dir * speed
	move_and_slide()
	var ahead := global_transform.translated(Vector2(dir * 30.0, 0))
	if is_on_wall() or (is_on_floor() and not test_move(ahead, Vector2(0, 8))):
		dir = -dir
