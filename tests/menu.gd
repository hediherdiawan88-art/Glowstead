extends SceneTree

func _initialize():
	call_deferred("run")

func count_type(n: Node,type_name: String) -> int:
	var c=1 if n.get_class()==type_name else 0
	for ch in n.get_children():c+=count_type(ch,type_name)
	return c

func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	# Tema, font, ikon
	assert(game.ui_font(500)!=null)
	var t=game.hud_root.theme
	assert(t.default_font!=null and t.has_stylebox("normal","Button") and t.has_stylebox("slider","HSlider"))
	for k in game.UI_ICONS:
		assert(ResourceLoader.exists("res://assets/ui/icons/%s.svg"%game.UI_ICONS[k]),"ikon hilang: "+k)
	var b=game.button(game.menu,"PENGATURAN",func():pass)
	assert(b.icon!=null and b.focus_mode==Control.FOCUS_NONE)
	# Pengaturan, slider volume, simpan-muat
	game.show_settings()
	assert(game.panel.visible and game.pause_game and game.menu_dim.visible)
	assert(count_type(game.menu,"HSlider")==2)
	var slider:HSlider
	for child in game.menu.get_children():
		if child is HSlider:slider=child;break
	await process_frame
	await process_frame
	var rect=slider.get_global_rect()
	game.menu_scroll.scroll_vertical=int(slider.position.y)-60
	await process_frame
	rect=slider.get_global_rect()
	var p=Vector2(rect.position.x+rect.size.x*.35,rect.get_center().y)
	var e=InputEventScreenTouch.new()
	e.pressed=true;e.position=p
	game._input(e)
	e=InputEventScreenTouch.new()
	e.pressed=false;e.position=p
	game._input(e)
	assert(absf(game.music_vol-.35)<.1,"Touch slider not applied")
	game.music_vol=.35
	game.sfx_vol=.6
	game.apply_volumes()
	assert(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))-linear_to_db(.35))<.01)
	assert(AudioServer.get_bus_index("SFX")>=0)
	game.save_game()
	game.music_vol=1.0
	game.sfx_vol=1.0
	game.load_game()
	assert(absf(game.music_vol-.35)<.001 and absf(game.sfx_vol-.6)<.001)
	game.show_credits()
	assert(count_type(game.menu,"Label")>=6)
	game.close_menu()
	assert(not game.panel.visible and not game.pause_game)
	# Layar judul: sembunyikan HUD lalu pulihkan persis
	var before={"right":game.farm_right.visible,"footer":game.farm_footer.visible,"header":game.hud_header.visible}
	game.allow_title_headless=true
	game.show_title()
	assert(is_instance_valid(game.title_layer) and game.title_active and game.pause_game)
	assert(not game.farm_right.is_visible_in_tree() and not game.farm_footer.visible and not game.hud_header.visible)
	game.show_settings()
	game.close_menu()
	assert(game.pause_game,"jeda harus tetap aktif selama layar judul tampil")
	game.hide_title()
	assert(not game.title_active and not game.pause_game)
	assert(game.farm_right.visible==before.right and game.farm_footer.visible==before.footer and game.hud_header.visible==before.header)
	print("PASS: tema/font/ikon, slider volume + simpan, kredit, layar judul")
	quit()
