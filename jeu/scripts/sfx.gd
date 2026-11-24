extends Node
# Sons et musique du jeu (autoload « Sfx »).
# Aucun fichier audio : tout est synthétisé au lancement (formes d'onde, bruits, enveloppes), donc 100 % original.
# Deux bus (« Musique » et « Effets ») dont le volume est réglable ; réglages sauvegardés dans user://settings.json.

const RATE := 22050
const MUSIC_RATE := 16000
const POOL := 14
const MIN_GAP := 0.05  # un même son ne se rejoue pas avant 50 ms (évite la saturation en pleine mêlée)

var enabled: bool = true  # faux sans carte son (mode headless) : on ne joue rien mais tout reste testable
var music_volume: float = 0.6
var sfx_volume: float = 0.8
var save_path: String = "user://settings.json"
var current_music: String = ""
var _thread: Thread
var _thread_name := ""
var _wanted_music := ""

var _sounds: Dictionary = {}  # nom -> AudioStreamWAV
var _music: Dictionary = {}
var _players: Array = []
var _music_player: AudioStreamPlayer
var _next := 0
var _last: Dictionary = {}
var _clock := 0.0

# nom -> [volume en dB]
const SOUND_DB := {
	"click": -8.0, "deploy": -4.0, "hit": -12.0, "shoot": -14.0, "tower_shoot": -10.0, "die": -9.0, "tower_fall": -3.0,
	"spell": -6.0, "bolt": -7.0, "hero": -5.0, "evo": -5.0, "win": -3.0, "lose": -3.0, "draw": -3.0,
	"chest": -5.0, "error": -10.0, "upgrade": -6.0,
}


func _ready() -> void:
	enabled = DisplayServer.get_name() != "headless"
	_setup_buses()
	load_settings()
	if not enabled:
		return
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "Effets"
		add_child(p)
		_players.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Musique"
	add_child(_music_player)
	for n in SOUND_DB:
		sound(n)


func _exit_tree() -> void:
	if _thread != null:
		_thread.wait_to_finish()
		_thread = null


func _process(delta: float) -> void:
	_clock += delta
	if _thread != null and not _thread.is_alive():
		_finish_composer()


func _setup_buses() -> void:
	for n in ["Musique", "Effets"]:
		if AudioServer.get_bus_index(n) < 0:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, n)
			AudioServer.set_bus_send(idx, "Master")
	_apply_volumes()


func _apply_volumes() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musique"), _to_db(music_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Effets"), _to_db(sfx_volume))


static func _to_db(v: float) -> float:
	return -80.0 if v <= 0.001 else linear_to_db(clampf(v, 0.0, 1.0))


func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	_apply_volumes()


func set_sfx_volume(v: float) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	_apply_volumes()


func save_settings() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"music": music_volume, "sfx": sfx_volume}))


func load_settings() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var json := JSON.new()
	var parsed: Variant = json.data if json.parse(FileAccess.get_file_as_string(save_path)) == OK else null
	if parsed is Dictionary:
		music_volume = clampf(float(parsed.get("music", music_volume)), 0.0, 1.0)
		sfx_volume = clampf(float(parsed.get("sfx", sfx_volume)), 0.0, 1.0)
	_apply_volumes()


# ---------- Lecture ----------

func play(name: String) -> void:
	if not enabled or not SOUND_DB.has(name):
		return
	if _clock - float(_last.get(name, -1.0)) < MIN_GAP:
		return
	_last[name] = _clock
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = sound(name)
	p.volume_db = SOUND_DB[name]
	p.pitch_scale = randf_range(0.94, 1.06)
	p.play()


func play_music(name: String) -> void:
	if name == current_music:
		return
	current_music = name
	if not enabled:
		return
	_music_player.stop()
	_music_player.volume_db = -6.0
	if _music.has(name):
		_music_player.stream = _music[name]
		_music_player.play()
		return
	# La composition prend un moment : elle se fait dans un fil d'exécution, la musique démarre dès qu'elle est prête.
	_wanted_music = name
	if _thread == null:
		_start_composer(name)


func _start_composer(name: String) -> void:
	_thread = Thread.new()
	_thread_name = name
	_thread.start(func(): return _make_wav(_compose(name), MUSIC_RATE, true))


func _finish_composer() -> void:
	var w: AudioStreamWAV = _thread.wait_to_finish()
	_thread = null
	_music[_thread_name] = w
	if _wanted_music == _thread_name and current_music == _thread_name:
		_music_player.stream = w
		_music_player.play()
	elif current_music != "" and not _music.has(current_music):
		_start_composer(current_music)


func stop_music() -> void:
	current_music = ""
	if enabled:
		_music_player.stop()


# ---------- Banque de sons (synthèse paresseuse, mise en cache) ----------

func sound(name: String) -> AudioStreamWAV:
	if not _sounds.has(name):
		_sounds[name] = _make_wav(_synth(name), RATE, false)
	return _sounds[name]


func music_track(name: String) -> AudioStreamWAV:
	if not _music.has(name):
		_music[name] = _make_wav(_compose(name), MUSIC_RATE, true)
	return _music[name]


static func _make_wav(data: PackedFloat32Array, rate: int, loop: bool) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(data.size() * 2)
	for i in data.size():
		bytes.encode_s16(i * 2, int(clampf(data[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = data.size()
	return w


# ---------- Briques de synthèse ----------

static func _wave(kind: String, phase: float) -> float:
	var p := fposmod(phase, 1.0)
	match kind:
		"square":
			return 1.0 if p < 0.5 else -1.0
		"saw":
			return 2.0 * p - 1.0
		"tri":
			return 4.0 * absf(p - 0.5) - 1.0
	return sin(TAU * p)


# Note avec enveloppe (attaque courte, décroissance), ajoutée au tampon à partir de `start` (secondes).
static func _note(buf: PackedFloat32Array, rate: int, start: float, dur: float, f0: float, f1: float, kind: String, vol: float, decay: float = 4.0) -> void:
	var s0 := int(start * rate)
	var n := int(dur * rate)
	var phase := 0.0
	for i in n:
		var idx := s0 + i
		if idx >= buf.size():
			break
		var t := float(i) / float(n)
		var f := lerpf(f0, f1, t)
		phase += f / float(rate)
		var env := minf(1.0, float(i) / (rate * 0.004)) * exp(-decay * t)
		buf[idx] += _wave(kind, phase) * env * vol


# Bruit filtré (passe-bas simple) : `smooth` proche de 1 = grave et sourd.
static func _noise(buf: PackedFloat32Array, rate: int, start: float, dur: float, vol: float, smooth: float, decay: float = 5.0, seed_value: int = 1) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var s0 := int(start * rate)
	var n := int(dur * rate)
	var last := 0.0
	for i in n:
		var idx := s0 + i
		if idx >= buf.size():
			break
		last = last * smooth + rng.randf_range(-1.0, 1.0) * (1.0 - smooth)
		var t := float(i) / float(n)
		buf[idx] += last * exp(-decay * t) * vol * 2.5


static func _blank(seconds: float, rate: int) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(seconds * rate))
	return b


static func _freq(semitones_from_a4: float) -> float:
	return 440.0 * pow(2.0, semitones_from_a4 / 12.0)


func _synth(name: String) -> PackedFloat32Array:
	var b: PackedFloat32Array
	match name:
		"click":
			b = _blank(0.07, RATE)
			_note(b, RATE, 0.0, 0.07, 900.0, 1300.0, "square", 0.25, 6.0)
		"deploy":
			b = _blank(0.25, RATE)
			_note(b, RATE, 0.0, 0.25, 140.0, 60.0, "sine", 0.7, 5.0)
			_note(b, RATE, 0.02, 0.18, 300.0, 600.0, "tri", 0.3, 6.0)
			_noise(b, RATE, 0.0, 0.1, 0.25, 0.8, 8.0, 3)
		"hit":
			b = _blank(0.12, RATE)
			_noise(b, RATE, 0.0, 0.1, 0.9, 0.55, 9.0, 5)
			_note(b, RATE, 0.0, 0.1, 220.0, 110.0, "sine", 0.6, 8.0)
		"shoot":
			b = _blank(0.12, RATE)
			_note(b, RATE, 0.0, 0.11, 1100.0, 400.0, "saw", 0.35, 7.0)
		"tower_shoot":
			b = _blank(0.2, RATE)
			_note(b, RATE, 0.0, 0.18, 500.0, 120.0, "saw", 0.5, 6.0)
			_noise(b, RATE, 0.0, 0.08, 0.3, 0.7, 9.0, 8)
		"die":
			b = _blank(0.3, RATE)
			_note(b, RATE, 0.0, 0.28, 420.0, 90.0, "tri", 0.5, 4.0)
			_noise(b, RATE, 0.0, 0.2, 0.35, 0.6, 6.0, 11)
		"tower_fall":
			b = _blank(1.0, RATE)
			_noise(b, RATE, 0.0, 1.0, 0.9, 0.93, 3.0, 13)
			_note(b, RATE, 0.0, 0.9, 120.0, 35.0, "sine", 0.9, 3.0)
			_noise(b, RATE, 0.0, 0.15, 0.6, 0.4, 10.0, 17)
		"spell":
			b = _blank(0.5, RATE)
			_note(b, RATE, 0.0, 0.45, 300.0, 1200.0, "sine", 0.4, 3.0)
			_note(b, RATE, 0.05, 0.4, 450.0, 1800.0, "tri", 0.2, 3.5)
			_noise(b, RATE, 0.0, 0.3, 0.15, 0.3, 5.0, 19)
		"bolt":
			b = _blank(0.35, RATE)
			_noise(b, RATE, 0.0, 0.3, 0.7, 0.25, 6.0, 23)
			_note(b, RATE, 0.0, 0.3, 1500.0, 200.0, "saw", 0.3, 5.0)
		"hero":
			b = _blank(0.45, RATE)
			for k in 4:
				_note(b, RATE, 0.06 * k, 0.3, _freq([0, 4, 7, 12][k]), _freq([0, 4, 7, 12][k]), "square", 0.2, 5.0)
		"evo":
			b = _blank(0.55, RATE)
			for k in 5:
				_note(b, RATE, 0.07 * k, 0.35, _freq([-3, 0, 4, 7, 12][k]), _freq([-3, 0, 4, 7, 12][k]) * 1.01, "tri", 0.35, 4.0)
		"win":
			b = _blank(1.6, RATE)
			for k in 4:
				_note(b, RATE, 0.18 * k, 0.5, _freq([-9, -5, -2, 3][k]), _freq([-9, -5, -2, 3][k]), "square", 0.2, 2.5)
			for n in [-9, -5, 0]:
				_note(b, RATE, 0.75, 0.85, _freq(n), _freq(n), "tri", 0.3, 2.0)
		"lose":
			b = _blank(1.6, RATE)
			for k in 4:
				_note(b, RATE, 0.25 * k, 0.6, _freq([-2, -4, -7, -12][k]), _freq([-2, -4, -7, -12][k]) * 0.98, "tri", 0.4, 2.5)
		"draw":
			b = _blank(1.0, RATE)
			for k in 2:
				_note(b, RATE, 0.3 * k, 0.5, _freq([-5, -5][k]), _freq([-5, -5][k]), "tri", 0.4, 3.0)
		"chest":
			b = _blank(0.7, RATE)
			for k in 6:
				_note(b, RATE, 0.05 * k, 0.3, _freq(12 + 2 * k), _freq(12 + 2 * k), "sine", 0.3, 4.0)
			_noise(b, RATE, 0.0, 0.15, 0.2, 0.5, 8.0, 29)
		"error":
			b = _blank(0.18, RATE)
			_note(b, RATE, 0.0, 0.16, 150.0, 120.0, "square", 0.3, 5.0)
		"upgrade":
			b = _blank(0.4, RATE)
			for k in 3:
				_note(b, RATE, 0.08 * k, 0.25, _freq([0, 4, 9][k]), _freq([0, 4, 9][k]), "square", 0.22, 4.0)
		_:
			b = _blank(0.05, RATE)
	_normalize(b, 0.9)
	return b


static func _normalize(b: PackedFloat32Array, peak: float) -> void:
	var m := 0.0
	for v in b:
		m = maxf(m, absf(v))
	if m <= 0.0001:
		return
	var g := peak / m
	for i in b.size():
		b[i] *= g


# ---------- Musique (boucles composées par code) ----------

# Gammes en demi-tons au-dessus de la tonique (La mineur pentatonique), tonique = La3.
const SCALE := [0, 3, 5, 7, 10, 12, 15, 17, 19]


func _compose(name: String) -> PackedFloat32Array:
	var bpm := 84.0 if name == "menu" else 132.0
	var beat := 60.0 / bpm
	var bars := 8
	var b := _blank(beat * 4.0 * bars, MUSIC_RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 if name == "menu" else 91
	# progression d'accords (tonique en demi-tons depuis La3) : Am - F - C - G
	var roots := [0, -4, 3, -2]
	for bar in bars:
		var root: int = roots[bar % 4]
		var t0 := beat * 4.0 * bar
		if name == "menu":
			# nappes douces + arpège lent
			for n in [0, 7, 15 if root != 3 else 12]:
				_note(b, MUSIC_RATE, t0, beat * 4.0, _freq(-12.0 + root + n), _freq(-12.0 + root + n), "tri", 0.18, 0.8)
			for k in 8:
				var step: int = [0, 7, 12, 15, 12, 7, 10, 7][k]
				_note(b, MUSIC_RATE, t0 + beat * 0.5 * k, beat * 0.9, _freq(root + step), _freq(root + step), "sine", 0.22, 3.0)
		else:
			# combat : basse pulsée, grosse caisse, mélodie rythmée
			for k in 8:
				_note(b, MUSIC_RATE, t0 + beat * 0.5 * k, beat * 0.45, _freq(-24.0 + root), _freq(-24.0 + root), "saw", 0.22, 5.0)
			for k in 4:
				_note(b, MUSIC_RATE, t0 + beat * k, 0.18, 120.0, 45.0, "sine", 0.6, 7.0)
				_noise(b, MUSIC_RATE, t0 + beat * k + beat * 0.5, 0.05, 0.12, 0.2, 10.0, 31 + k)
			var degs: Array = []
			for k in 8:
				degs.append(SCALE[rng.randi() % SCALE.size()])
			for k in 8:
				if rng.randf() < 0.75:
					_note(b, MUSIC_RATE, t0 + beat * 0.5 * k, beat * 0.4, _freq(root + degs[k]), _freq(root + degs[k]), "square", 0.1, 4.0)
	_normalize(b, 0.8)
	return b
