extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if g.title_active:g.hide_title()
	g.set_process(false)
	g.level=32
	g.coins=700
	g.show_activities()
	g.show_riverguard()
	assert(g.raid != null and not g.raid.active)
	var expected_seeds: Array=[]
	for p in g.plots:expected_seeds.append(p.seed)
	g.raid.start()
	assert(g.raid.active and g.raid.pillars.size()==3 and not g.pause_game)
	g.raid.tick(3.0)
	assert(g.raid.wave==1 and g.raid.count_raiders()==2)
	var e:Dictionary=g.enemies[-1]
	var target:int=g.raid.choose_target(e.node.position)
	var tower:Dictionary=g.raid.pillars[target]
	e.node.position=tower.node.position+Vector3(1.3,0,0)
	e.attack=0
	g.raid.enemy_tick(e,.01)
	assert(g.raid.bolts.size()==1)
	g.raid.tick(.45)
	assert(tower.hp==2)
	g.raid.damage_pillar(target);g.raid.damage_pillar(target)
	assert(tower.hp==0 and not tower.orb.visible and g.raid.choose_target(e.node.position)!=target)
	var gold:int=g.coins
	for round_i in range(3):
		for i in range(g.enemies.size()-1,-1,-1):
			if g.enemies[i].get("raider",false):
				g.enemies[i].hp=1
				g.strike(i)
		g.raid.tick(3.0)
	assert(not g.raid.active and g.raid.count_raiders()==0 and g.coins==gold+45)
	for i in range(g.plots.size()):assert(g.plots[i].seed==expected_seeds[i])
	g.raid.start()
	g.raid.tick(3)
	for i in range(3):
		for step in range(3):g.raid.damage_pillar(i)
	g.raid.tick(.1)
	assert(not g.raid.active and "padam" in g.raid.last_result and g.coins==gold+45)
	assert(g.find_child("RiverLodge",true,false)!=null and g.find_child("SpringCliff",true,false)!=null)
	assert(is_instance_valid(g.mill_blades))
	g.decor_data.append({"type":1,"style":0,"x":14,"z":-2,"rot":0})
	g.decor_nodes.append(g.make_decor(1,0,Vector3(14,0,-2),0))
	g.begin_build(2)
	g.update_zoom_camera(1.0)
	var first:Vector2=g.camera.unproject_position(Vector3(14,.65,-2))
	var new_pos:Vector2=g.camera.unproject_position(Vector3(17,0,-1))
	g.decor_drag_select(first,3)
	assert(g.decor_pointer>=0 and g.decor_drag_step(new_pos))
	g.decor_drag_finish(new_pos)
	assert(g.decor_nodes[-1].position.is_equal_approx(Vector3(17,0,-1)) and g.decor_data[-1].x==17)
	g.begin_build(2)
	var select:Vector2=g.camera.unproject_position(Vector3(17,.65,-1))
	var invalid:Vector2=g.camera.unproject_position(Vector3(8,0,-1))
	g.decor_drag_select(select,-1)
	assert(g.decor_drag_step(invalid))
	g.decor_drag_finish(invalid)
	assert(g.decor_nodes[-1].position.is_equal_approx(Vector3(17,0,-1)))
	g.queue_free()
	await process_frame
	print("PASS Riverguard: three waves, AI selects live pilar, projectile damage, win/lose, unchanged plots, assets, accepted/rejected drag")
	quit()
