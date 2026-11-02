extends SceneTree
func _initialize():
	SaveStore.directory_override="res://tests/.tmp/branding-preview"
	call_deferred("preview")
func preview():
	SaveStore.write("preferences",{});SaveStore.write("profile",{})
	var main=load("res://scenes/main.tscn").instantiate();root.add_child(main);current_scene=main
	await process_frame;await process_frame
	for language in Loc.LANGUAGES:
		main.set_phase("menu");main._on_action("language",language);main.ui.screens.settings.hide();main.ui.localize_visible()
		await process_frame;await RenderingServer.frame_post_draw
		var folder=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts")
		root.get_texture().get_image().save_png(folder.path_join("branding-menu-"+language+("-phone" if ViewportLayout.phone_mode() else "-desktop")+".png"))
	main.request_quit()
