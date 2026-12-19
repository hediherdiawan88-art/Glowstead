extends SceneTree

func _initialize():call_deferred("run")

func tap(game,p:Vector2,finger:int=0):
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=finger
		e.pressed=down
		e.position=p
		game._input(e)

func swipe(game,sc:ScrollContainer):
	var rect:=sc.get_global_rect()
	var p:=Vector2(rect.get_center().x,rect.end.y-30.0)
	var e:=InputEventScreenTouch.new()
	e.pressed=true;e.position=p
	game._input(e)
	var d:=InputEventScreenDrag.new()
	d.position=p-Vector2(0,230);d.relative=Vector2(0,-230)
	game._input(d)
	e=InputEventScreenTouch.new()
	e.pressed=false;e.position=d.position
	game._input(e)

func run():
	root.size=Vector2i(1280,720)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.toggle_hud_fold(0)
	await process_frame
	assert(game.hud_header.visible and game.portrait.is_visible_in_tree() and not game.hud_details.visible)
	assert(game.hud_header.size.x<175.0)
	game.toggle_hud_fold(0)
	assert(game.hud_details.visible)
	game.show_seed_catalog()
	await process_frame
	await process_frame
	var before:int=game.selected
	swipe(game,game.menu_scroll)
	assert(game.menu_scroll.scroll_vertical>100 and game.selected==before)
	game.show_characters()
	await process_frame
	await process_frame
	assert(game.menu_scroll.scroll_vertical==0)
	var hunter:Button=game.menu.get_child(1)
	assert("Dragon Hunter" in hunter.text)
	tap(game,hunter.get_global_rect().get_center())
	await process_frame
	assert(game.hero_index==7 and is_instance_valid(game.animator) and game.portrait.texture!=null)
	assert(game.portrait.texture.resource_path.ends_with("hunter-badge.svg"))
	swipe(game,game.menu_scroll)
	assert(game.menu_scroll.scroll_vertical>0 and game.hero_index==7)
	for i in range(3): swipe(game,game.menu_scroll)
	await process_frame
	await process_frame
	assert(game.menu.get_child(game.menu.get_child_count()-1).get_global_rect().end.y<=game.menu_scroll.get_global_rect().end.y+2)
	game.close_menu()
	await process_frame
	swipe(game,game.farm_scroll)
	assert(game.farm_scroll.scroll_vertical>0 and not game.pause_game)
	game.adventure.travel(0)
	await process_frame
	assert(game.adventure.side_scroll.visible and not game.farm_scroll.visible)
	swipe(game,game.adventure.side_scroll)
	assert(game.adventure.side_scroll.scroll_vertical>0)
	game.adventure.go_home()
	await process_frame
	assert(game.farm_scroll.visible and not game.adventure.side_scroll.visible)
	game.queue_free()
	await process_frame
	print("PASS: status portrait survives fold; native drags and taps; bottom rows; Hunter; sidebar switching")
	quit()
