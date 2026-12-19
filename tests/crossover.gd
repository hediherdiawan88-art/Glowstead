extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var original_coins: int = game.coins
	var original_plots: int = game.plots.size()
	game.choose_hero(7)
	assert(game.hero_index == 7 and is_instance_valid(game.hero_model))
	assert(game.weapon_mount is BoneAttachment3D and game.weapon_mount.bone_name=="RightHand")
	assert(is_instance_valid(game.animator) and game.animator.is_playing())
	print("Hunter clip: ",game.animator.current_animation)
	game.play_anim("Running_A")
	assert("run" in game.animator.current_animation.to_lower())
	game.choose_hero(6)
	assert(game.hero_index == 6 and game.plots.size()==original_plots)
	game.choose_hero(7)
	var a=game.adventure
	var d=a.dungeon
	d.start_at(4)
	assert(d.active and d.floor_no == 4)
	var c=a.creatures[-1]
	assert(c.boss and c.dragon and is_instance_valid(c.dragon_anim))
	assert("idle" in c.dragon_anim.current_animation.to_lower())
	game.player.position=c.node.position+Vector3(.65,0,.65)
	d.tick(.1)
	assert(game.dragon_music_active)
	game.mix_dragon_audio(1.3)
	assert(game.dragon_music.playing and game.dragon_music_mix>.95)
	var track=game.dragon_music.stream
	c.hp=int(c.max*.30)
	d.tick(.1)
	assert(d.phase==2 and game.dragon_music.stream==track and game.dragon_music.playing)
	c.hp=1
	var boss_idx: int=a.creatures.find(c)
	a.attack_creature(boss_idx)
	assert(d.boss_slain and not game.dragon_music_active and game.coins>original_coins)
	game.mix_dragon_audio(1.3)
	assert(not game.dragon_music.playing)
	a.go_home()
	assert(not d.active and game.plots.size()==original_plots)
	game.save_game()
	game.queue_free()
	await process_frame
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	assert(game.hero_index==7 and game.adventure.dungeon.best>=4)
	assert(game.plots.size()==original_plots)
	game.queue_free()
	await process_frame
	print("PASS: Hunter rig/animation/save, dragon model/phase/audio, boss reward, farm preserved")
	quit()
