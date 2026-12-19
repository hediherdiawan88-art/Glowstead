extends SceneTree
func _initialize():call_deferred("run")
func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.close_menu()
	g.ai=false
	assert(g.has_node("FarmRiver") and g.has_node("RiverBanks"))
	assert(g.pond_fish.size()==7)
	assert(g.get_node("FarmRiver").mesh.get_surface_count()==1)
	for z in range(-8,9):
		assert(not g.pathfinder.is_point_solid(Vector2i(8 if z>=6 else 7,z)))
	assert(not g.pathfinder.is_point_solid(Vector2i(10,4)))
	g.player.position=Vector3(7.35,0,-1)
	g.start_fishing()
	assert(g.fishing_state==1 and is_instance_valid(g.bobber))
	g.cancel_fishing()
	g.crystals=12;g.hatch_dragon()
	assert(is_instance_valid(g.dragon))
	g.select_companion(1)
	assert(g.companion_kind==1 and not g.companion_rig.is_empty())
	g.save_game()
	var save=JSON.parse_string(FileAccess.get_file_as_string("user://glowstead.json"))
	assert(save.companion_kind==1)
	var a=g.adventure
	g.level=40
	a.travel(0)
	assert(g.dragon.visible)
	g.dragon.position=g.player.position
	var pos:Vector3=g.player.position+Vector3(1.0,0,0)
	a.spawn_creature(444,pos,false,6)
	var c:Dictionary=a.creatures.back()
	var before:int=c.hp
	g.dragon_clock=3
	g.update_companion(.01,a)
	assert(c.hp<before)
	g.select_companion(2)
	g.hp=50;g.companion_support=13;g.update_companion(.01,a)
	assert(g.hp>=58)
	a.go_home()
	assert(g.dragon.visible and g.dragon.position.distance_to(g.player.position)<2)
	print("PASS farm river, bank path, fishing, companion selection, persistence, combat and heal")
	g.queue_free()
	await process_frame
	quit()
