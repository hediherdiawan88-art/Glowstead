extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var f=FileAccess.open("user://glowstead.json",FileAccess.WRITE)
	var old_plots=[]
	for i in range(54):old_plots.append([-1,0,false])
	old_plots[1]=[2,1,true]
	f.store_string(JSON.stringify({"coins":777,"level":40,"xp":5,"tool":3,"barn":4,"land":4,"inventory":[3,2,4,0,1],"hero":2,"weapon":3,"weapon_levels":[2,1,1,5,1,1],"estate":2,"friendship":[23,0,0,0,0,0,0,0,0,0,0,0],"decor_data":[{"type":1,"style":2,"x":16,"z":1,"rot":0}],"plots":old_plots}))
	f.close()
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var a=game.adventure
	assert(is_instance_valid(a) and game.coins==777 and game.friendship[0]==23 and game.decor_data.size()==1 and game.weapon_levels[3]==5)
	a.show_map()
	a.travel(0)
	assert(a.active() and a.region==0 and not game.farm_right.visible and game.player.position.y!=0)
	assert(absf(a.height_at(-24,-18)-a.height_at(-2,0))>1.0)
	assert(a.nav.is_point_solid(Vector2i(roundi(a.river_x(0)),0)))
	assert(not a.nav.is_point_solid(Vector2i(roundi(a.river_x(9)),9)))
	var path=a.nav.get_id_path(Vector2i(-15,0),Vector2i(15,0))
	assert(path.size()>30)
	var was=game.plots[1].age
	a.tick(0.3)
	assert(game.plots[1].age>was)
	var wood=a.supplies.wood
	for i in range(a.resources.size()):
		if a.resources[i].type==0:a.gather(i);break
	assert(a.supplies.wood==wood+3)
	for i in range(a.resources.size()):
		if a.resources[i].type==2:a.gather(i);break
	assert(a.seeds.size()==1 and game.seed_available(int(a.seeds[0])))
	for i in range(a.resources.size()):
		if a.resources[i].type==5:a.gather(i);break
	assert(a.mounts.size()==1)
	a.select_mount(0)
	assert(is_instance_valid(a.mount_model))
	a.rotate_camera()
	assert(a.camera_angle>0)
	for i in range(a.creatures.size()):
		if a.creatures[i].boss:
			a.creatures[i].hp=1;a.attack_creature(i);break
	assert(a.discovered.has(1))
	for j in range(1,6):
		a.travel(j)
		assert(a.region==j and a.resources.size()>5)
		a.tick(.05)
	a.go_home()
	assert(not a.active() and game.farm_right.visible and game.friendship[0]==23 and game.decor_data.size()==1)
	game.save_game()
	game.queue_free()
	await process_frame
	var restored=load("res://main.tscn").instantiate()
	root.add_child(restored)
	await process_frame
	assert(restored.adventure.mounts.has(0) and restored.adventure.supplies.wood>=3 and restored.adventure.seeds.size()==1 and restored.adventure.discovered.size()==6)
	assert(restored.friendship[0]==23 and restored.decor_data.size()==1 and restored.plots[1].seed==2)
	print("PASS: v1.4 migration, six streamed regions, heightfield, bridge navigation, farm growth, resources, mounts, boss unlock, save reload")
	restored.queue_free()
	await process_frame
	quit()
