extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.choose_hero(6)
	assert(game.CHAR_NAMES.slice(0,7)==["Celeste","Kael","Arlo","Finn","Aurora","Luna","Bramble"] and game.hero_model.scale.x>.6)
	assert(is_instance_valid(game.animator) and game.animator.has_animation("Run") and game.animator.has_animation("Punch"))
	assert(game.animator.has_animation("Idle") and game.animator.has_animation("Duck"))
	game.play_anim("Running_A")
	assert(game.animator.current_animation=="Run")
	game.stride(Vector3.RIGHT,.05,4.0)
	assert(game.stride_speed>0 and game.stride_speed<4.0)
	game.stop_stride()
	assert(game.stride_speed==0.0 and game.animator.current_animation=="Idle")
	assert(game.scenery_cache.has("Tree") or game.scenery_cache.has("Tree_Fruit"))
	game.play_anim("Interact")
	assert(game.animator.current_animation=="Duck")
	game.adventure.travel(0)
	assert(game.adventure.active() and game.zoom_factor>1.5)
	game.adventure.move_to(Vector3(-20,0,21),"walk",-1)
	for j in range(120):
		game.adventure.tick(1.0/60.0)
	assert(game.player.position.distance_to(Vector3(-23,game.adventure.walk_height(-23,24),24))>1.0)
	game.adventure.go_home()
	game.save_game()
	game.queue_free()
	await process_frame
	print("PASS: CC0 guardian rig/animations, movement acceleration, scenery, closer camera, exploration movement and return")
	quit()
