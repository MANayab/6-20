extends Node2D

const Player := preload("res://scripts/player.gd")
const Enemy := preload("res://scripts/enemy.gd")
const T := 64
const SAVE := "user://save.cfg"
# len: width in tiles; gaps: [x, width]; plats: [x, row, width]; foes: x
const LEVELS := [
	{"len": 60, "gaps": [[18, 2], [36, 2]], "plats": [[10, 7, 4], [25, 7, 3], [30, 5, 3], [46, 7, 4]], "foes": [15, 28, 43, 52]},
	{"len": 75, "gaps": [[14, 3], [30, 2], [48, 3]], "plats": [[8, 7, 3], [20, 7, 4], [26, 5, 3], [40, 7, 3], [56, 7, 3], [61, 5, 4]], "foes": [11, 23, 36, 43, 58, 66]},
	{"len": 90, "gaps": [[12, 3], [24, 3], [40, 4], [58, 3], [72, 4]], "plats": [[18, 7, 3], [33, 7, 4], [38, 5, 2], [50, 7, 3], [54, 5, 3], [66, 7, 3], [80, 7, 3]], "foes": [9, 20, 31, 36, 47, 53, 64, 69, 82]},
]

var world: Node2D
var player: CharacterBody2D
var ui: CanvasLayer
var pads: Node2D
var panel: Control
var hud: Label
var sfx: AudioStreamPlayer
var coins: Array = []
var foes: Array = []
var level := 0
var lives := 3
var score := 0
var start_score := 0
var high := 0
var goal_x := 0.0
var playing := false

func _ready() -> void:
	var keys := {"left": KEY_LEFT, "right": KEY_RIGHT, "jump": KEY_SPACE, "dash": KEY_SHIFT, "pause": KEY_ESCAPE}
	for a in keys:
		InputMap.add_action(a)
		var ev := InputEventKey.new()
		ev.physical_keycode = keys[a]
		InputMap.action_add_event(a, ev)
	var cfg := ConfigFile.new()
	if cfg.load(SAVE) == OK:
		high = cfg.get_value("game", "high", 0)
	sfx = AudioStreamPlayer.new()
	add_child(sfx)
	ui = CanvasLayer.new()
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)
	hud = _label("", 32, ui)
	hud.position = Vector2(20, 16)
	pads = Node2D.new()
	ui.add_child(pads)
	_pad("left", "<", Vector2(30, 540))
	_pad("right", ">", Vector2(210, 540))
	_pad("jump", "JUMP", Vector2(1100, 540))
	_pad("dash", "DASH", Vector2(920, 560))
	_pad("pause", "II", Vector2(1120, 20))
	_menu()

func _label(text: String, size: int, parent: Node) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	parent.add_child(l)
	return l

func _tex(w: int, h: int, c: Color, top: Color) -> ImageTexture:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(c)
	img.fill_rect(Rect2i(0, 0, w, 12), top)
	return ImageTexture.create_from_image(img)

func _pad(action: String, text: String, pos: Vector2) -> void:
	var b := TouchScreenButton.new()
	var c := Color(0, 0, 0, 0.35)
	b.texture_normal = _tex(140, 140, c, c)
	b.action = action
	b.position = pos
	pads.add_child(b)
	var l := _label(text, 36, b)
	l.size = Vector2(140, 140)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _screen(title: String, buttons: Array) -> void:
	_close()
	pads.visible = false
	panel = ColorRect.new()
	panel.color = Color(0.05, 0.05, 0.15, 0.8)
	panel.size = Vector2(1280, 720)
	ui.add_child(panel)
	var box := VBoxContainer.new()
	box.position = Vector2(390, 180)
	box.size = Vector2(500, 400)
	box.add_theme_constant_override("separation", 24)
	panel.add_child(box)
	_label(title, 56, box).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for pair in buttons:
		var b := Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(500, 90)
		b.add_theme_font_size_override("font_size", 36)
		b.pressed.connect(pair[1])
		box.add_child(b)

func _close() -> void:
	if panel:
		panel.queue_free()
		panel = null

func _menu() -> void:
	get_tree().paused = false
	playing = false
	if world:
		world.queue_free()
		world = null
	hud.text = ""
	_screen("6-20\nBest: %d" % high, [["PLAY", _new_game]])

func _new_game() -> void:
	level = 0
	lives = 3
	score = 0
	start_score = 0
	_load_level()

func _resume() -> void:
	get_tree().paused = false
	_close()
	pads.visible = true

func _poly(parent: Node, pts: Array, c: Color, pos := Vector2.ZERO) -> Polygon2D:
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array(pts)
	p.color = c
	p.position = pos
	parent.add_child(p)
	return p

func _box(parent: Node, r: Rect2, c: Color) -> void:
	_poly(parent, [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)], c)

func _body(script: Script, size: Vector2, c: Color, layer: int, pos: Vector2) -> CharacterBody2D:
	var b: CharacterBody2D = script.new()
	b.position = pos
	b.collision_layer = layer
	b.collision_mask = 1
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	s.shape = r
	b.add_child(s)
	_box(b, Rect2(-size / 2, size), c)
	for x in [-10, 6]:
		_box(b, Rect2(x, -size.y / 2 + 8, 8, 10), Color.WHITE)
		_box(b, Rect2(x + 3, -size.y / 2 + 12, 4, 6), Color.BLACK)
	world.add_child(b)
	return b

func _load_level() -> void:
	get_tree().paused = false
	_close()
	if world:
		world.queue_free()
	world = Node2D.new()
	add_child(world)
	coins = []
	foes = []
	var data: Dictionary = LEVELS[level]
	var map := _tilemap()
	for x in data.len:
		var gap := false
		for g in data.gaps:
			if x >= g[0] and x < g[0] + g[1]:
				gap = true
				_coin(x, 6)
		if not gap:
			map.set_cell(Vector2i(x, 9), 0, Vector2i.ZERO)
			map.set_cell(Vector2i(x, 10), 0, Vector2i.ZERO)
	for p in data.plats:
		for i in p[2]:
			map.set_cell(Vector2i(p[0] + i, p[1]), 0, Vector2i.ZERO)
			_coin(p[0] + i, p[1] - 1)
	for x in data.foes:
		foes.append(_body(Enemy, Vector2(48, 40), Color("8e44ad"), 4, Vector2(x * T, 550)))
	goal_x = (data.len - 3) * T
	_box(world, Rect2(goal_x, 320, 8, 256), Color.WHITE)
	_poly(world, [Vector2(8, 0), Vector2(90, 30), Vector2(8, 60)], Color("e74c3c"), Vector2(goal_x, 320))
	player = _body(Player, Vector2(40, 56), Color("16a085"), 2, Vector2(128, 540))
	player.jumped.connect(_beep.bind(440.0))
	var cam := Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_bottom = 720
	cam.limit_right = data.len * T
	player.add_child(cam)
	cam.make_current()
	pads.visible = true
	playing = true
	_hud()

func _tilemap() -> TileMapLayer:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	var src := TileSetAtlasSource.new()
	src.texture = _tex(T, T, Color("8d5a2b"), Color("4caf50"))
	src.texture_region_size = Vector2i(T, T)
	src.create_tile(Vector2i.ZERO)
	ts.add_source(src, 0)
	var td := src.get_tile_data(Vector2i.ZERO, 0)
	td.add_collision_polygon(0)
	td.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-32, -32), Vector2(32, -32), Vector2(32, 32), Vector2(-32, 32)]))
	var map := TileMapLayer.new()
	map.tile_set = ts
	world.add_child(map)
	return map

func _coin(x: int, y: int) -> void:
	var pts := [Vector2(0, -16), Vector2(12, 0), Vector2(0, 16), Vector2(-12, 0)]
	coins.append(_poly(world, pts, Color("f1c40f"), Vector2(x * T + 32, y * T + 32)))

func _beep(freq: float) -> void:
	var s := AudioStreamWAV.new()
	s.mix_rate = 22050
	var data := PackedByteArray()
	for i in 1500:
		data.append((30 if int(i * freq * 2.0 / 22050.0) % 2 == 0 else -30) & 0xFF)
	s.data = data
	sfx.stream = s
	sfx.play()

func _hud() -> void:
	hud.text = "Level %d   Lives %d   Score %d   Best %d" % [level + 1, lives, score, high]

func _save() -> void:
	if score > high:
		high = score
		var cfg := ConfigFile.new()
		cfg.set_value("game", "high", high)
		cfg.save(SAVE)

func _end(title: String) -> void:
	playing = false
	world.process_mode = Node.PROCESS_MODE_DISABLED
	_save()
	_screen("%s\nScore: %d" % [title, score], [["PLAY AGAIN", _new_game], ["MENU", _menu]])

func _die() -> void:
	lives -= 1
	_beep(110.0)
	if lives <= 0:
		_end("GAME OVER")
	else:
		score = start_score
		_load_level()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_save()

func _process(_d: float) -> void:
	if playing and not get_tree().paused and Input.is_action_just_pressed("pause"):
		get_tree().paused = true
		_screen("PAUSED", [["RESUME", _resume], ["MENU", _menu]])

func _physics_process(_d: float) -> void:
	if not playing:
		return
	var pos := player.position
	for c in coins.duplicate():
		if pos.distance_to(c.position) < 40.0:
			coins.erase(c)
			c.queue_free()
			score += 10
			_beep(990.0)
			_hud()
	for e in foes.duplicate():
		if absf(pos.x - e.position.x) < 42.0 and absf(pos.y - e.position.y) < 48.0:
			if player.velocity.y > 0.0 and pos.y < e.position.y - 16.0:
				foes.erase(e)
				e.queue_free()
				player.velocity.y = -550.0
				score += 50
				_beep(220.0)
				_hud()
			else:
				_die()
				return
	if pos.y > 780.0:
		_die()
	elif pos.x >= goal_x:
		score += 100
		start_score = score
		_beep(660.0)
		level += 1
		if level >= LEVELS.size():
			_end("YOU WIN!")
		else:
			_save()
			_load_level()
