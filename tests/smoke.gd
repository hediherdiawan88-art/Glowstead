extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.coins=1000
	scene.target=0
	scene.action="plot"
	scene.do_action()
	assert(scene.plots[0].seed>=0)
	scene.action="plot"
	scene.do_action()
	assert(scene.plots[0].water)
	scene.plots[0].age=100
	scene.action="plot"
	scene.do_action()
	assert(scene.inventory[0]>=1)
	var balance=scene.coins
	scene.sell_all()
	assert(scene.coins>balance)
	var old_barn=scene.barn
	scene.upgrade("barn")
	assert(scene.barn==old_barn+1)
	scene.show_settings()
	for i in range(7):scene.tap_version()
	assert(scene.unlocked)
	scene.close_menu()
	scene.ai=true
	scene.ai_decide()
	assert(scene.moving)
	scene.ai=false
	scene.quality=3
	scene.update_quality()
	assert(scene.env.glow_enabled)
	scene.level=100
	scene.xp=scene.goal()
	scene.award(1)
	assert(scene.level==101)
	print("PASS: farming, sales, upgrade, hidden AI, Ultra, endless level")
	scene.queue_free()
	await process_frame
	quit()
