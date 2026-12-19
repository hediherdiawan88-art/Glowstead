extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	# The native boot splash can occupy the whole Android screen even when
	# Godot's game content is letterboxed. Expand instead of preserving a fixed
	# 16:9 rectangle, and check the same controls after the title transition.
	assert(root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_EXPAND)
	var g=load("res://main.tscn").instantiate()
	g.allow_title_headless=true
	root.add_child(g)
	await process_frame
	await process_frame
	for shape in [Vector2i(2400,1080),Vector2i(1280,720),Vector2i(1024,768)]:
		root.size=shape
		await process_frame
		await process_frame
		var area:Vector2=root.get_visible_rect().size
		print("viewport ",shape," -> ",area)
		assert(absf(area.aspect()-Vector2(shape).aspect())<.035)
		assert(g.hud_root.size.distance_to(area)<2)
		if is_instance_valid(g.title_layer):
			assert(g.title_layer.size.distance_to(area)<2)
			g.hide_title()
		await process_frame
		g.apply_hud_folds()
		await process_frame
		var menu_rect:Rect2=g.right_toggle.get_global_rect()
		assert(absf(menu_rect.position.x-(area.x-266))<3)
		var bottom_rect:Rect2=g.bottom_toggle.get_global_rect()
		assert(absf(bottom_rect.position.y-(area.y-145))<3)
		assert(g.farm_footer.get_global_rect().end.y<=area.y)
		g.toggle_hud_fold(2)
		await process_frame
		assert(absf(g.bottom_toggle.get_global_rect().position.y-(area.y-53))<3)
		g.toggle_hud_fold(2)
		assert(g.farm_scroll.get_global_rect().end.x<=area.x)
		var combat_rect:Rect2=g.adventure.combat_panel.get_global_rect()
		assert(absf(combat_rect.position.y-(area.y-100))<3)
		assert(g.adventure.side_scroll.get_global_rect().end.x<=area.x)
	g.queue_free()
	await process_frame
	print("PASS: fullscreen aspect, title transition and responsive HUD across three landscape formats")
	quit(0)
