extends CharacterBody2D

signal jumped

var coyote := 0.0
var buffer := 0.0
var dash := 0.0
var cool := 0.0
var face := 1.0
var speed := 380.0
var jump := 820.0
var double := false
var used := false
var shield := false
var magnet := false
var safe := 0.0

func _physics_process(d: float) -> void:
	var dir := Input.get_axis("left", "right")
	if dir != 0.0:
		face = signf(dir)
	coyote = 0.1 if is_on_floor() else coyote - d
	buffer = 0.1 if Input.is_action_just_pressed("jump") else buffer - d
	cool -= d
	safe -= d
	if is_on_floor():
		used = false
	dash -= d
	if Input.is_action_just_pressed("dash") and cool <= 0.0:
		dash = 0.2
		cool = 0.8
	if buffer > 0.0 and (coyote > 0.0 or (double and not used)):
		if coyote <= 0.0:
			used = true
		velocity.y = -jump
		buffer = 0.0
		coyote = 0.0
		dash = 0.0
		jumped.emit()
	if dash > 0.0:
		velocity = Vector2(face * 800.0, 0.0)
	else:
		velocity.x = move_toward(velocity.x, dir * speed, (1300.0 if dir != 0.0 else 1800.0) * d)
		velocity.y = minf(velocity.y + 2200.0 * d, 1200.0)
	if Input.is_action_just_released("jump") and velocity.y < -300.0:
		velocity.y = -300.0
	move_and_slide()
	position.x = maxf(position.x, 20.0)
