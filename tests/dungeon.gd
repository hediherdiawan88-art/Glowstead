extends SceneTree
func _initialize():call_deferred("run")
func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var a=game.adventure
	var d=a.dungeon
	game.skill_points=5
	d.train(0)
	assert(d.perk[0]==1 and game.skill_points==4)
	d.start()
	assert(d.active and d.floor_no==1 and d.tiles.size()>900)
	assert(a.nav.get_id_path(d.centers[6],d.centers[2]).size()>10)
	assert(a.creatures.size()>=8)
	var before=d.tiles.duplicate()
	var boss=a.creatures[-1]
	for i in range(4):a.attack_creature(a.creatures.size()-1)
	assert(d.combo==4)
	boss.hp=1
	a.attack_creature(a.creatures.size()-1)
	while not d.ready():
		assert(a.creatures.size()>0)
		a.creatures[0].hp=1
		a.attack_creature(0)
	assert(d.best==1 and d.relics>=1)
	d.descend()
	assert(d.floor_no==2 and d.active and d.tiles!=before)
	await process_frame
	a.go_home()
	assert(not d.active and game.farm_right.visible)
	assert(a.data().dungeon.best==1)
	game.queue_free()
	await process_frame
	print("PASS: procedural connected dungeon, combat combo, boss rewards, floor progression, farm return")
	quit()
