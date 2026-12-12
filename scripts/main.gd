extends Node2D

const Player := preload("res://scripts/player.gd")
const Enemy := preload("res://scripts/enemy.gd")
const Hero := preload("res://scripts/hero.gd")
const Foe := preload("res://scripts/foe.gd")
const Coin := preload("res://scripts/coin.gd")
const Flag := preload("res://scripts/flag.gd")
const Fx := preload("res://scripts/fx.gd")
const Bg := preload("res://scripts/bg.gd")
const Audio := preload("res://scripts/audio.gd")
const Boss := preload("res://scripts/boss.gd")
const Item := preload("res://scripts/item.gd")
const Mover := preload("res://scripts/mover.gd")
var EXTRA := [
	{"fly": [33], "hop": [], "spike": [22], "spring": [41], "check": [31], "power": [[12, "shield"]], "move": []},
	{"fly": [33], "hop": [53], "spike": [18, 45], "spring": [59], "check": [38], "power": [[21, "jump"]], "move": [49]},
	{"fly": [28, 67], "hop": [50, 78], "spike": [17, 56, 70], "spring": [29], "check": [45, 86], "power": [[7, "magnet"], [51, "shield"], [84, "jump"]], "move": [41, 73]},
	{"fly": [23, 66], "hop": [34, 52], "spike": [17, 49, 76], "spring": [68], "check": [43], "power": [[10, "shield"], [55, "magnet"]], "move": [29, 64]},
	{"fly": [25, 54, 82], "hop": [48, 77], "spike": [16, 42, 63], "spring": [29], "check": [36, 66], "power": [[18, "jump"], [61, "shield"]], "move": [24, 53, 81]},
	{"fly": [28, 59, 92], "hop": [36, 70, 96], "spike": [17, 47, 62, 86], "spring": [31], "check": [53, 100], "power": [[8, "magnet"], [51, "jump"], [101, "shield"]], "move": [13, 43, 75]},
]
const Touch := preload("res://scripts/touch.gd")
const T := 64
const SAVE := "user://save.cfg"
# len: width in tiles; gaps: [x, width]; plats: [x, row, width]; foes: x
var LEVELS := [
	{"len": 60, "gaps": [[18, 2], [36, 2]], "plats": [[10, 7, 4], [25, 7, 3], [30, 5, 3], [46, 7, 4]], "foes": [15, 28, 43, 52]},
	{"len": 75, "gaps": [[14, 3], [30, 2], [48, 3]], "plats": [[8, 7, 3], [20, 7, 4], [26, 5, 3], [40, 7, 3], [56, 7, 3], [61, 5, 4]], "foes": [11, 23, 36, 43, 58, 66]},
	{"len": 105, "gaps": [[12, 3], [24, 3], [40, 4], [58, 3], [72, 4]], "plats": [[18, 7, 3], [33, 7, 4], [38, 5, 2], [50, 7, 3], [54, 5, 3], [66, 7, 3], [80, 7, 3]], "foes": [9, 20, 31, 36, 47, 53, 64, 69, 82]},
	{"len": 85, "gaps": [[13, 3], [27, 4], [45, 3], [62, 4]], "plats": [[9, 7, 3], [21, 7, 3], [35, 7, 4], [40, 5, 3], [54, 7, 3], [70, 5, 3]], "foes": [19, 38, 50, 58, 74]},
	{"len": 95, "gaps": [[11, 3], [23, 4], [38, 3], [52, 4], [68, 3], [80, 4]], "plats": [[17, 7, 4], [31, 7, 3], [33, 5, 3], [45, 7, 4], [60, 7, 3], [64, 5, 3], [74, 7, 3]], "foes": [9, 20, 34, 43, 58, 72, 88]},
	{"len": 120, "gaps": [[12, 4], [26, 3], [42, 4], [57, 3], [74, 4], [90, 3]], "plats": [[19, 7, 3], [34, 7, 4], [37, 5, 2], [50, 7, 3], [66, 7, 3], [69, 5, 3], [83, 7, 3]], "foes": [9, 22, 32, 48, 55, 64, 80, 88, 98]},
]

var world: Node2D
var au: Node
var boss: CharacterBody2D
var items: Array = []
var stars := [0, 0, 0, 0, 0, 0]
var daily := false
var mode := 1
var theme := 0
var combo := 0
const MODES := ["EASY", "MEDIUM", "HARD"]
const THEMES := ["AUTO", "DAY", "SUNSET", "NIGHT", "SNOW", "DESERT", "LAVA", "CANDY", "OCEAN"]
const GRASS := ["3f9e45", "a8552f", "3b3f8f", "cfe6f7", "d99a3c", "7a1f16", "e86bb5", "12807a"]
var daily_done := ""
var muted := false
var check_x := 0.0
var total := 0
var got := 0
var died := false
var bg: Node2D
var fx: Node2D
var cam: Camera2D
var shake := 0.0
var air := false
var trail := 0.0
var player: CharacterBody2D
var ui: CanvasLayer
var pads: Node2D
var panel: Control
var hud: Label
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
		stars = cfg.get_value("game", "stars", stars)
		muted = cfg.get_value("game", "muted", false)
	AudioServer.set_bus_mute(0, muted)
	for i in 6:
		_make(i)
	while stars.size() < LEVELS.size():
		stars.append(0)
	mode = cfg.get_value("game", "mode", 1)
	theme = cfg.get_value("game", "theme", 0)
	daily_done = cfg.get_value("game", "daily", "")
	Hero.skin = cfg.get_value("game", "skin", 0)
	get_tree().quit_on_go_back = false
	au = Audio.new()
	add_child(au)
	var back := CanvasLayer.new()
	back.layer = -10
	add_child(back)
	bg = Bg.new()
	back.add_child(bg)
	ui = CanvasLayer.new()
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)
	hud = _label("", 32, ui)
	hud.position = Vector2(20, 16)
	pads = Touch.new()
	pads.size_i = cfg.get_value("game", "size", 1)
	pads.flip = cfg.get_value("game", "flip", false)
	pads.alpha = cfg.get_value("game", "alpha", 1.0)
	pads.dash_on = cfg.get_value("game", "dash", true)
	pads.custom = cfg.get_value("game", "custom", {})
	ui.add_child(pads)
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

func _screen(title: String, buttons: Array) -> void:
	_close()
	pads.visible = false
	panel = ColorRect.new()
	panel.color = Color(0.05, 0.05, 0.15, 0.55)
	panel.size = Vector2(1280, 720)
	ui.add_child(panel)
	var head := _label(title, 52, panel)
	head.size = Vector2(1280, 160)
	head.position.y = 30
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var box := GridContainer.new()
	box.columns = 3 if buttons.size() > 8 else (2 if buttons.size() > 4 else 1)
	box.position = Vector2([390, 132, 54][box.columns - 1], 190)
	box.add_theme_constant_override("h_separation", 16)
	box.add_theme_constant_override("v_separation", 16)
	panel.add_child(box)
	if box.columns == 1:
		var mascot := Hero.new()
		mascot.size = 4.0
		mascot.position = Vector2(200, 440)
		panel.add_child(mascot)
	for pair in buttons:
		var b := Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(380 if box.columns == 3 else 500, 80 if box.columns == 3 else 96)
		b.add_theme_font_size_override("font_size", 30)
		if pair[1] is Callable:
			b.pressed.connect(pair[1])
		else:
			b.disabled = true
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
	au.track(0)
	var done := daily_done == Time.get_date_string_from_system()
	_screen("6-20\nBest: %d" % high, [["PLAY", _select], ["DAILY: DONE" if done else "DAILY CHALLENGE", _daily], ["HEROES", _heroes], ["MODE: " + MODES[mode], _option.bind("mode", false)], ["SETTINGS", _settings.bind(false)]])

func _settings(in_game: bool) -> void:
	var o := func(text: String, kind: String): return [text, _option.bind(kind, in_game)]
	_screen("SETTINGS", [o.call("SIZE: " + ["SMALL", "MEDIUM", "LARGE"][pads.size_i], "size"), o.call("VISIBILITY: %d%%" % roundi(pads.alpha * 100.0), "alpha"), o.call("DASH BUTTON: " + ("ON" if pads.dash_on else "OFF"), "dash"), ["MOVE BUTTONS", _edit.bind(in_game)], o.call("JUMP ON " + ("LEFT" if pads.flip else "RIGHT"), "flip"), o.call("THEME: " + THEMES[theme], "theme"), o.call("SOUND: " + ("OFF" if muted else "ON"), "sound"), ["BACK", _paused_screen if in_game else _menu]])

func _option(kind: String, in_game: bool) -> void:
	if kind == "size":
		pads.size_i = (pads.size_i + 1) % 3
	elif kind == "alpha":
		pads.alpha = 1.0 if pads.alpha < 0.3 else pads.alpha - 0.25
	elif kind == "dash":
		pads.dash_on = not pads.dash_on
	elif kind == "flip":
		pads.flip = not pads.flip
		pads.custom = {}
	elif kind == "theme":
		theme = (theme + 1) % THEMES.size()
		bg.level = _look()
	elif kind == "mode":
		mode = (mode + 1) % 3
	else:
		muted = not muted
		AudioServer.set_bus_mute(0, muted)
	pads.queue_redraw()
	_save()
	if kind == "mode":
		_menu()
	else:
		_settings(in_game)

func _edit(in_game: bool) -> void:
	_close()
	pads.editing = true
	pads.visible = true
	pads.queue_redraw()
	panel = HBoxContainer.new()
	panel.position = Vector2(340, 40)
	ui.add_child(panel)
	_label("Drag buttons  ", 32, panel)
	for pair in [["RESET", _reset_layout], ["DONE", _done_layout.bind(in_game)]]:
		var b := Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(180, 80)
		b.pressed.connect(pair[1])
		panel.add_child(b)

func _reset_layout() -> void:
	pads.custom = {}
	pads.queue_redraw()

func _done_layout(in_game: bool) -> void:
	pads.editing = false
	_save()
	_settings(in_game)

func _look() -> int:
	return level % 8 if theme == 0 else theme - 1

func _make(i: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 500 + i
	var n := 8 + i
	var a := {"len": n * 12 + 30, "gaps": [], "plats": [], "foes": []}
	var b := {"fly": [], "hop": [], "spike": [], "spring": [], "check": [], "power": [], "move": []}
	for k in n:
		var x := 12 + k * 12
		match rng.randi_range(0, 4):
			0:
				a.gaps.append([x + 4, rng.randi_range(2, 3)])
				a.foes.append(x + 10)
			1:
				a.plats.append_array([[x + 3, 7, 3], [x + 7, 5, 3]])
				a.foes.append(x + 9)
			2:
				b.spike.append(x + 5)
				b.fly.append(x + 8)
			3:
				a.gaps.append([x + 3, 4])
				b.move.append(x + 4)
				b.hop.append(x + 10)
			4:
				b.spring.append(x + 4)
				a.plats.append([x + 7, 5, 3])
				a.foes.append(x + 10)
		if k % 4 == 2:
			b.check.append(x + 1)
		if k % 4 == 0:
			b.power.append([x + 1, ["shield", "jump", "magnet"][rng.randi_range(0, 2)]])
	LEVELS.append(a)
	EXTRA.append(b)

func _heroes() -> void:
	var have := 0
	for n in stars:
		have += n
	var list := []
	for i in Hero.SKINS.size():
		var k: Array = Hero.SKINS[i]
		var text: String = "%s - %s%s" % [k[0], k[3], "  *" if Hero.skin == i else ""]
		if have < k[2]:
			text = "%s  needs %d stars" % [k[0], k[2]]
		list.append([text, _pick_hero.bind(i) if have >= k[2] else null])
	list.append(["BACK", _menu])
	_screen("HEROES   Stars: %d" % have, list)

func _pick_hero(i: int) -> void:
	Hero.skin = i
	_save()
	_heroes()

func _select() -> void:
	var list := []
	for i in LEVELS.size():
		var open: bool = i == 0 or stars[i - 1] > 0
		list.append(["LEVEL %d   %s" % [i + 1, "* ".repeat(stars[i]) + "- ".repeat(3 - stars[i]) if open else "LOCKED"], _start.bind(i) if open else null])
	list.append(["BACK", _menu])
	_screen("SELECT LEVEL", list)

func _daily() -> void:
	_start(absi(Time.get_date_string_from_system().hash()) % LEVELS.size())
	daily = true
	lives = 1
	_hud()

func _start(i: int) -> void:
	daily = false
	level = i
	lives = [5, 3, 2][mode]
	score = 0
	start_score = 0
	check_x = 0.0
	died = false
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

func _body(script: Script, size: Vector2, art: Script, layer: int, pos: Vector2) -> CharacterBody2D:
	var b: CharacterBody2D = script.new()
	b.position = pos
	b.collision_layer = layer
	b.collision_mask = 1
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	s.shape = r
	b.add_child(s)
	b.add_child(art.new())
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
			map.set_cell(Vector2i(x, 10), 0, Vector2i(1, 0))
	for p in data.plats:
		for i in p[2]:
			map.set_cell(Vector2i(p[0] + i, p[1]), 0, Vector2i.ZERO)
			_coin(p[0] + i, p[1] - 1)
	for x in data.foes:
		foes.append(_body(Enemy, Vector2(48, 40), Foe, 4, Vector2(x * T, 550)))
	goal_x = (data.len - 3) * T
	var flag := Flag.new()
	flag.position = Vector2(goal_x, 320)
	world.add_child(flag)
	var ex: Dictionary = EXTRA[level]
	items = []
	for k in ["spike", "spring", "check"]:
		for x in ex[k]:
			_item(k, Vector2(x * T + 32, 9 * T))
	for q in ex.power:
		_item(q[1], Vector2(q[0] * T + 32, 8 * T))
	for x in ex.move:
		var m := Mover.new()
		m.base = Vector2(x * T + 32, 7 * T + 16)
		m.position = m.base
		var cs := CollisionShape2D.new()
		var rs := RectangleShape2D.new()
		rs.size = Vector2(128, 32)
		cs.shape = rs
		m.add_child(cs)
		world.add_child(m)
	for x in ex.fly:
		var e = _body(Enemy, Vector2(48, 40), Foe, 4, Vector2(x * T, 430))
		e.kind = 1
		e.base = e.position
		foes.append(e)
	for x in ex.hop:
		var e = _body(Enemy, Vector2(48, 40), Foe, 4, Vector2(x * T, 540))
		e.kind = 2
		foes.append(e)
	boss = null
	if level % 3 == 2:
		boss = Boss.new()
		boss.home = (data.len - 8) * T
		boss.position = Vector2(boss.home, 500)
		boss.collision_layer = 4
		var cs := CollisionShape2D.new()
		var rs := RectangleShape2D.new()
		rs.size = Vector2(100, 112)
		cs.shape = rs
		boss.add_child(cs)
		world.add_child(boss)
	for e in foes:
		e.speed = 90.0 * [0.75, 1.0, 1.45][mode]
	if boss:
		boss.full = [2, 3, 5][mode]
		boss.hp = boss.full
	total = coins.size()
	got = 0
	au.track(level % 3)
	player = _body(Player, Vector2(40, 56), Hero, 2, Vector2(128, 540))
	combo = 0
	player.speed = 430.0 if Hero.skin == 1 else 380.0
	player.jump = 920.0 if Hero.skin == 2 else 820.0
	player.magnet = Hero.skin == 3
	player.double = Hero.skin == 4
	player.shield = mode == 0
	player.jumped.connect(au.play.bind("jump"))
	if check_x > 0.0:
		player.position.x = check_x
	cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_bottom = 720
	cam.limit_right = data.len * T
	player.add_child(cam)
	cam.make_current()
	fx = Fx.new()
	world.add_child(fx)
	bg.level = _look()
	air = false
	_banner("LEVEL %d" % (level + 1))
	pads.visible = true
	playing = true
	_hud()

func _tilemap() -> TileMapLayer:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	var src := TileSetAtlasSource.new()
	src.texture = _ground()
	src.texture_region_size = Vector2i(T, T)
	src.create_tile(Vector2i.ZERO)
	ts.add_source(src, 0)
	src.create_tile(Vector2i(1, 0))
	for i in 2:
		var td := src.get_tile_data(Vector2i(i, 0), 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-32, -32), Vector2(32, -32), Vector2(32, 32), Vector2(-32, 32)]))
	var map := TileMapLayer.new()
	map.tile_set = ts
	world.add_child(map)
	return map

func _ground() -> ImageTexture:
	var img := Image.create(128, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color("8d5a2b"))
	for i in 90:
		img.fill_rect(Rect2i((i * 37) % 122, (i * 23 + i / 5) % 58, 6, 6), Color("a86f38") if i % 2 == 0 else Color("6e4420"))
	img.fill_rect(Rect2i(0, 0, 64, 15), Color(GRASS[_look()]))
	img.fill_rect(Rect2i(0, 0, 64, 6), Color(GRASS[_look()]).lightened(0.4))
	for x in range(0, 64, 8):
		img.fill_rect(Rect2i(x, 15, 4, 3 + (x * 3) % 9), Color(GRASS[_look()]))
	return ImageTexture.create_from_image(img)

func _coin(x: int, y: int) -> void:
	var c := Coin.new()
	c.position = Vector2(x * T + 32, y * T + 32)
	c.t = x * 0.5
	world.add_child(c)
	coins.append(c)

func _banner(text: String) -> void:
	var l := _label(text, 80, ui)
	l.size = Vector2(1280, 100)
	l.position = Vector2(0, -100)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", 220.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.7)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)

func _popup(text: String, pos: Vector2) -> void:
	var l := _label(text, 30, world)
	l.position = pos + Vector2(-20, -50)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 60.0, 0.6)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)

func _item(kind: String, pos: Vector2) -> void:
	var i := Item.new()
	i.kind = kind
	i.position = pos
	world.add_child(i)
	items.append(i)

func _hud() -> void:
	hud.text = MODES[mode] + "   Level %d   Lives %d   Score %d   Coins %d/%d" % [level + 1, lives, score, got, total]

func _save() -> void:
	high = maxi(high, score)
	var cfg := ConfigFile.new()
	cfg.set_value("game", "high", high)
	cfg.set_value("game", "stars", stars)
	cfg.set_value("game", "muted", muted)
	for pair in [["mode", mode], ["theme", theme], ["alpha", pads.alpha], ["dash", pads.dash_on], ["custom", pads.custom]]:
		cfg.set_value("game", pair[0], pair[1])
	cfg.set_value("game", "size", pads.size_i)
	cfg.set_value("game", "flip", pads.flip)
	cfg.set_value("game", "skin", Hero.skin)
	cfg.set_value("game", "daily", daily_done)
	cfg.save(SAVE)

func _end(title: String, next := false) -> void:
	playing = false
	world.process_mode = Node.PROCESS_MODE_DISABLED
	_save()
	var list := []
	if next:
		list.append(["NEXT LEVEL", _start.bind(level + 1)])
	list.append(["LEVELS", _select])
	list.append(["MENU", _menu])
	_screen("%s\nScore: %d" % [title, score], list)

func _hurt() -> void:
	if player.safe > 0.0:
		return
	if player.shield:
		player.shield = false
		player.safe = 1.5
		player.velocity.y = -500.0
		au.play("hurt")
		shake = 8.0
	else:
		_die()

func _die() -> void:
	playing = false
	died = true
	lives -= 1
	Input.vibrate_handheld(120)
	shake = 16.0
	au.play("hurt")
	fx.burst(player.position, Color("ff5a3c"), 24, 350.0, 7.0)
	_hud()
	player.set_physics_process(false)
	var tw := player.create_tween()
	tw.tween_property(player, "position:y", player.position.y - 150.0, 0.35)
	tw.parallel().tween_property(player, "rotation", TAU, 0.8)
	tw.tween_property(player, "position:y", 900.0, 0.45)
	tw.tween_callback(_after_die)

func _after_die() -> void:
	if lives <= 0:
		_end("GAME OVER")
	else:
		score = start_score
		_load_level()

func _win() -> void:
	var rating := 1
	if got * 10 >= total * 7:
		rating = 3 if not died else 2
	au.play("win")
	score += 100 * (mode + 1)
	if daily:
		daily_done = Time.get_date_string_from_system()
		score += 500
		_end("DAILY COMPLETE!")
		return
	stars[level] = maxi(stars[level], rating)
	var last := level == LEVELS.size() - 1
	_end("%s\nStars: %d / 3" % ["YOU WIN!" if last else "LEVEL CLEAR", rating], not last)

func _pause() -> void:
	if playing and not get_tree().paused:
		get_tree().paused = true
		_paused_screen()

func _paused_screen() -> void:
	_screen("PAUSED", [["RESUME", _resume], ["SETTINGS", _settings.bind(true)], ["MENU", _menu]])

func _notification(what: int) -> void:
	if not au or (pads and pads.editing):
		return
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_save()
		_pause()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if playing:
			_pause()
		elif world:
			_menu()
		else:
			get_tree().quit()

func _process(d: float) -> void:
	if world and is_instance_valid(cam):
		shake = move_toward(shake, 0.0, d * 50.0)
		cam.offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	if Input.is_action_just_pressed("pause"):
		_pause()

func _physics_process(d: float) -> void:
	if not playing:
		return
	var pos := player.position
	var feet := pos + Vector2(0, 28)
	if air and player.is_on_floor():
		fx.burst(feet, Color("e8d8b0"), 10, 120.0, 5.0, 100.0)
	air = not player.is_on_floor()
	if not air:
		combo = 0
	trail -= d
	if trail <= 0.0 and player.dash > 0.0:
		trail = 0.02
		fx.burst(pos, Color(0.2, 1.0, 0.85, 0.5), 2, 30.0, 14.0, 0.0)
	for c in coins.duplicate():
		if player.magnet and pos.distance_to(c.position) < 230.0:
			c.position = c.position.move_toward(pos, 700.0 * d)
		if pos.distance_to(c.position) < 40.0:
			fx.burst(c.position, Color("ffe866"), 10)
			_popup("+10", c.position)
			coins.erase(c)
			c.queue_free()
			score += 10
			got += 1
			au.play("coin")
			_hud()
	for i in items.duplicate():
		var dx := absf(pos.x - i.position.x)
		if i.kind == "spike":
			if dx < 44.0 and feet.y > i.position.y - 22.0 and feet.y < i.position.y + 20.0:
				_hurt()
		elif i.kind == "spring":
			i.on = dx < 40.0 and absf(feet.y - i.position.y) < 36.0 and player.velocity.y >= 0.0
			if i.on:
				player.velocity.y = -1250.0
				au.play("spring")
		elif i.kind == "check":
			if not i.on and pos.x >= i.position.x:
				i.on = true
				check_x = i.position.x
				au.play("check")
				_popup("CHECKPOINT", i.position + Vector2(-60, -100))
		elif pos.distance_to(i.position) < 48.0:
			if i.kind == "shield":
				player.shield = true
			elif i.kind == "jump":
				player.double = true
			else:
				player.magnet = true
			au.play("power")
			_popup({"shield": "SHIELD", "jump": "DOUBLE JUMP", "magnet": "MAGNET"}[i.kind], i.position)
			items.erase(i)
			i.queue_free()
		if not playing:
			return
	for e in foes.duplicate():
		if absf(pos.x - e.position.x) < 42.0 and absf(pos.y - e.position.y) < 48.0:
			if player.velocity.y > 0.0 and pos.y < e.position.y - 12.0:
				foes.erase(e)
				var art: Node2D = e.get_child(1)
				art.dead = true
				art.reparent(world)
				var tw := art.create_tween()
				tw.tween_property(art, "scale", Vector2(1.6, 0.2), 0.12)
				tw.tween_property(art, "modulate:a", 0.0, 0.4)
				tw.tween_callback(art.queue_free)
				e.queue_free()
				fx.burst(e.position, Color("d35bff"), 18, 300.0)
				combo += 1
				_popup("+%d  x%d" % [50 * combo, combo], e.position)
				player.velocity.y = -550.0
				score += 50 * combo
				shake = 9.0
				au.play("stomp")
				_hud()
			else:
				_hurt()
			if not playing:
				return
	if boss:
		if pos.x > boss.home - 700.0:
			au.track(3)
		if boss.stun <= 0.0 and absf(pos.x - boss.position.x) < 70.0 and absf(pos.y - boss.position.y) < 86.0:
			if player.velocity.y > 0.0 and pos.y < boss.position.y - 40.0:
				boss.hp -= 1
				boss.stun = 1.2
				player.velocity.y = -850.0
				shake = 18.0
				au.play("boss")
				fx.burst(boss.position, Color("ffcc33"), 30, 420.0, 8.0)
				if boss.hp <= 0:
					_popup("+500", boss.position)
					score += 500
					boss.queue_free()
					boss = null
					au.track(level % 3)
				_hud()
			else:
				_hurt()
			if not playing:
				return
	if pos.y > 780.0:
		_die()
	elif pos.x >= goal_x:
		if boss:
			player.position.x = goal_x - 1.0
		else:
			_win()
