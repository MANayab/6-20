extends Node

const RATE := 11025
const SFX := {"jump": [300, 700, .14], "coin": [990, 1320, .1], "stomp": [260, 60, .18], "hurt": [400, 80, .4], "power": [440, 1400, .35], "spring": [200, 900, .25], "check": [660, 990, .25], "win": [520, 1040, .6], "boss": [160, 40, .5]}
const SONGS := [
	[.16, 262.0, [0, 4, 7, 12, 7, 4, 9, 7, 5, 9, 12, 9, 7, 4, 2, 4]],
	[.18, 220.0, [0, 3, 7, 3, 10, 7, 3, 5, 8, 7, 5, 3, 2, 3, 7, 2]],
	[.2, 196.0, [0, 7, 10, 12, 10, 7, 3, 5, 0, 7, 8, 7, 5, 3, 2, -2]],
	[.11, 147.0, [0, 0, 12, 0, 1, 0, 12, 0, 6, 0, 12, 0, 7, 6, 3, 1]]]
var music := AudioStreamPlayer.new()
var voices: Array = []
var bank := {}
var songs := {}
var n := 0
var current := -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music.volume_db = -9.0
	add_child(music)
	for i in 4:
		var p := AudioStreamPlayer.new()
		add_child(p)
		voices.append(p)
	for k in SFX:
		var f: Array = SFX[k]
		var data := PackedByteArray()
		var count := int(RATE * f[2])
		var ph := 0.0
		for i in count:
			var x := float(i) / count
			ph += lerpf(f[0], f[1], x) / RATE
			data.append(int((36.0 if fmod(ph, 1.0) < 0.5 else -36.0) * (1.0 - x)) & 0xFF)
		bank[k] = _wav(data)

func _wav(data: PackedByteArray) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.mix_rate = RATE
	s.data = data
	return s

func play(k: String) -> void:
	voices[n % 4].stream = bank[k]
	voices[n % 4].play()
	n += 1

func track(i: int) -> void:
	if i == current:
		return
	current = i
	if not songs.has(i):
		var song: Array = SONGS[i]
		var data := PackedByteArray()
		var len_step := int(RATE * song[0])
		for step in 32:
			var note: int = song[2][step % 16] + (5 if step >= 16 and step < 24 else 0)
			var f: float = song[1] * pow(2.0, note / 12.0)
			var bass: float = song[1] * pow(2.0, song[2][(step / 4 * 4) % 16] / 12.0) / 2.0
			for k in len_step:
				var time := float(k) / RATE
				var lead := (16.0 if fmod(time * f, 1.0) < 0.5 else -16.0) * (1.0 - float(k) / len_step)
				var low := (absf(fmod(time * bass, 1.0) - 0.5) * 4.0 - 1.0) * 24.0
				data.append(int(lead + low) & 0xFF)
		var s := _wav(data)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = data.size()
		songs[i] = s
	music.stream = songs[i]
	music.play()
