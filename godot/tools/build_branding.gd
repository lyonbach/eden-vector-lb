extends SceneTree
# Deterministic platform packaging of the selected artwork; no new design or retouching.
const FOLDER="res://assets/branding/"
func _initialize():
	var icon=Image.load_from_file(FOLDER+"galaxy-miner-app-icon-v1.png")
	icon.resize(1024,1024,Image.INTERPOLATE_LANCZOS);icon.convert(Image.FORMAT_RGB8)
	icon.save_png(FOLDER+"galaxy-miner-app-icon-v1.png")
	var foreground=Image.create(432,432,false,Image.FORMAT_RGBA8);foreground.fill(Color.TRANSPARENT)
	var emblem=Image.load_from_file(FOLDER+"galaxy-miner-emblem-v1.png")
	var height=roundi(248.0*emblem.get_height()/emblem.get_width())
	emblem.resize(248,height,Image.INTERPOLATE_LANCZOS);emblem.convert(Image.FORMAT_RGBA8)
	foreground.blend_rect(emblem,Rect2i(Vector2i.ZERO,emblem.get_size()),Vector2i(92,(432-height)/2))
	foreground.save_png(FOLDER+"android-foreground-v1.png")
	var monochrome=foreground.duplicate()
	for y in monochrome.get_height():
		for x in monochrome.get_width():
			monochrome.set_pixel(x,y,Color(1,1,1,foreground.get_pixel(x,y).a))
	monochrome.save_png(FOLDER+"android-monochrome-v1.png")
	var background=Image.create(432,432,false,Image.FORMAT_RGB8);background.fill(Color("061321"))
	background.save_png(FOLDER+"android-background-v1.png")
	var splash=Image.create(1600,900,false,Image.FORMAT_RGBA8);splash.fill(Color("061321"))
	var title=Image.load_from_file(FOLDER+"galaxy-miner-logo-v1.png")
	title.resize(900,roundi(900.0*title.get_height()/title.get_width()),Image.INTERPOLATE_LANCZOS)
	title.convert(Image.FORMAT_RGBA8);splash.blend_rect(title,Rect2i(Vector2i.ZERO,title.get_size()),(Vector2i(1600,900)-title.get_size())/2)
	splash.convert(Image.FORMAT_RGB8);splash.save_png(FOLDER+"galaxy-miner-splash-v1.png")
	print("Branding: opaque1024 icon, safe432 Android color/monochrome layers and1600x900 landscape splash packaged")
	quit()
