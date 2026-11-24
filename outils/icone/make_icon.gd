extends SceneTree
# Génère l'icône du jeu : jeu/art/ui/icon.png (256x256) et jeu/art/ui/icon.ico (PNG dans un conteneur ICO).
# Usage : Godot --headless --path jeu --script ../outils/icone/make_icon.gd  (voir EXPORT.md)

const SIZE := 256


func _init() -> void:
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := Vector2(SIZE / 2.0, SIZE / 2.0)
	for y in SIZE:
		for x in SIZE:
			# carré arrondi : distance au rectangle intérieur
			var dx := maxf(absf(x - c.x) - (SIZE / 2.0 - 34.0), 0.0)
			var dy := maxf(absf(y - c.y) - (SIZE / 2.0 - 34.0), 0.0)
			var d := sqrt(dx * dx + dy * dy)
			if d > 32.0:
				continue
			var t := float(y) / SIZE
			var col := Color(0.16, 0.20, 0.45).lerp(Color(0.42, 0.18, 0.50), t)
			if d > 25.0:
				col = Color(0.93, 0.76, 0.22)  # liseré doré
			elif d > 22.0:
				col = Color(0.20, 0.12, 0.25)
			img.set_pixel(x, y, col)
	var card := Image.load_from_file("res://art/cards/brute.png")
	card.convert(Image.FORMAT_RGBA8)
	card.resize(228, 228, Image.INTERPOLATE_LANCZOS)
	img.blend_rect(card, Rect2i(0, 0, 228, 228), Vector2i(14, 20))
	img.save_png("res://art/ui/icon.png")
	# ICO : en-tête (6 octets) + une entrée (16 octets) + données PNG
	var png := img.save_png_to_buffer()
	var f := FileAccess.open("res://art/ui/icon.ico", FileAccess.WRITE)
	f.store_16(0)
	f.store_16(1)
	f.store_16(1)
	f.store_8(0)  # 0 = 256
	f.store_8(0)
	f.store_8(0)
	f.store_8(0)
	f.store_16(1)
	f.store_16(32)
	f.store_32(png.size())
	f.store_32(22)
	f.store_buffer(png)
	f.close()
	print("icône générée")
	quit()
