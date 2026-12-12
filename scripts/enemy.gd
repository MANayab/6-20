extends CharacterBody2D

var dir := -1.0

func _physics_process(d: float) -> void:
	velocity.y += 2200.0 * d
	velocity.x = dir * 90.0
	move_and_slide()
	var ahead := global_transform.translated(Vector2(dir * 30.0, 0))
	if is_on_wall() or (is_on_floor() and not test_move(ahead, Vector2(0, 8))):
		dir = -dir
