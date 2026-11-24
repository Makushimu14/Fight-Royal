extends "res://tests/test_case.gd"
# Sons et musique synthétisés : banque complète, volumes, sauvegarde des réglages, écran de réglages.

var _saved_path: String
var _saved_music: float
var _saved_sfx: float


func before_each() -> void:
	_saved_path = Sfx.save_path
	_saved_music = Sfx.music_volume
	_saved_sfx = Sfx.sfx_volume
	Sfx.save_path = "user://test_settings.json"
	DirAccess.remove_absolute(Sfx.save_path)


func after_each() -> void:
	DirAccess.remove_absolute(Sfx.save_path)
	Sfx.save_path = _saved_path
	Sfx.set_music_volume(_saved_music)
	Sfx.set_sfx_volume(_saved_sfx)


func test_every_sound_is_synthesized_and_not_silent() -> void:
	for n in Sfx.SOUND_DB:
		var w: AudioStreamWAV = Sfx.sound(n)
		check(w != null and w.data.size() > 200, "son « %s » non vide" % n)
		var peak := 0
		for i in range(0, w.data.size(), 2):
			peak = maxi(peak, absi(w.data.decode_s16(i)))
		check(peak > 3000, "son « %s » audible (pic %d)" % [n, peak])
		check(peak <= 32000, "son « %s » sans écrêtage" % n)


func test_sounds_are_short_enough() -> void:
	for n in Sfx.SOUND_DB:
		var w: AudioStreamWAV = Sfx.sound(n)
		var secs := float(w.data.size()) / 2.0 / float(w.mix_rate)
		check(secs < 2.0, "son « %s » : %.2f s" % [n, secs])


func test_sounds_are_cached() -> void:
	check(Sfx.sound("click") == Sfx.sound("click"), "même ressource réutilisée")


func test_music_tracks_loop() -> void:
	for n in ["menu", "battle"]:
		var w: AudioStreamWAV = Sfx.music_track(n)
		eq(w.loop_mode, AudioStreamWAV.LOOP_FORWARD, "piste « %s » en boucle" % n)
		var secs := float(w.data.size()) / 2.0 / float(w.mix_rate)
		check(secs > 10.0 and secs < 40.0, "piste « %s » : %.1f s" % [n, secs])
	check(Sfx.music_track("menu").data != Sfx.music_track("battle").data, "deux musiques différentes")


func test_music_is_deterministic() -> void:
	eq(Sfx._compose("battle"), Sfx._compose("battle"), "même composition à chaque lancement")


func test_play_unknown_sound_is_harmless() -> void:
	Sfx.play("inexistant")
	Sfx.play("click")
	check(true)


func test_volumes_are_clamped() -> void:
	Sfx.set_music_volume(3.0)
	eq(Sfx.music_volume, 1.0)
	Sfx.set_sfx_volume(-2.0)
	eq(Sfx.sfx_volume, 0.0)


func test_buses_follow_volumes() -> void:
	Sfx.set_music_volume(0.0)
	Sfx.set_sfx_volume(1.0)
	var m := AudioServer.get_bus_index("Musique")
	var e := AudioServer.get_bus_index("Effets")
	check(m >= 0 and e >= 0, "bus créés")
	check(AudioServer.get_bus_volume_db(m) <= -60.0, "musique coupée")
	near(AudioServer.get_bus_volume_db(e), 0.0, 0.01, "effets à fond")


func test_settings_roundtrip() -> void:
	Sfx.set_music_volume(0.25)
	Sfx.set_sfx_volume(0.7)
	Sfx.save_settings()
	Sfx.music_volume = 0.9
	Sfx.sfx_volume = 0.1
	Sfx.load_settings()
	near(Sfx.music_volume, 0.25, 0.001)
	near(Sfx.sfx_volume, 0.7, 0.001)


func test_corrupted_settings_are_ignored() -> void:
	var f := FileAccess.open(Sfx.save_path, FileAccess.WRITE)
	f.store_string("pas du json {{")
	f.close()
	Sfx.set_music_volume(0.4)
	Sfx.load_settings()
	near(Sfx.music_volume, 0.4, 0.001, "valeurs conservées")


func test_settings_screen_changes_volume() -> void:
	var menu: Control = load("res://scenes/menu.tscn").instantiate()
	host.add_child(menu)
	menu.show_settings()
	var sliders: Array = []
	var stack: Array = [menu.content]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is HSlider:
			sliders.append(node)
		stack.append_array(node.get_children())
	sliders.reverse()  # la pile parcourt les nœuds à l'envers
	eq(sliders.size(), 2, "deux curseurs : musique et effets")
	sliders[0].value = 0.35
	sliders[1].value = 0.15
	near(Sfx.music_volume, 0.35, 0.001)
	near(Sfx.sfx_volume, 0.15, 0.001)
	host.remove_child(menu)
	menu.free()
