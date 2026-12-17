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
	scene.moving=false
	var t1=InputEventScreenTouch.new()
	t1.index=0
	t1.position=Vector2(400,300)
	t1.pressed=true
	scene._unhandled_input(t1)
	var t2=InputEventScreenTouch.new()
	t2.index=1
	t2.position=Vector2(500,300)
	t2.pressed=true
	scene._unhandled_input(t2)
	var drag=InputEventScreenDrag.new()
	drag.index=1
	drag.position=Vector2(600,300)
	scene._unhandled_input(drag)
	assert(scene.zoom_factor>=1.9)
	t2.pressed=false
	scene._unhandled_input(t2)
	t1.pressed=false
	scene._unhandled_input(t1)
	assert(not scene.moving)
	scene.set_zoom(9.0)
	assert(scene.zoom_factor==4.5)
	scene.update_zoom_camera(1.0)
	assert(scene.camera.size<scene.base_camera_size/4.0)
	scene.set_zoom(0.1)
	assert(scene.zoom_factor==1.0)
	scene.update_zoom_camera(1.0)
	assert(abs(scene.camera.size-scene.base_camera_size)<0.1)
	scene.pan_camera(Vector2(400,300),Vector2(500,340))
	assert(scene.camera_free)
	assert(scene.free_focus.distance_to(scene.camera_focus)>.1)
	scene.follow_player()
	assert(not scene.camera_free)
	scene.level=1
	scene.spawn_enemy(4)
	assert(scene.enemies.size()==1)
	var enemy=scene.enemies[0]
	assert(enemy.hp>0 and enemy.bar.text.length()>0)
	scene.tool_grade=4
	scene.attack_cooldown=0
	var old_kills=scene.kills
	while scene.enemies.size()>0: scene.strike(0)
	assert(scene.kills==old_kills+1)
	scene.spawn_crate(Vector3(1,0,2),4)
	var gold=scene.coins
	scene.open_crate(scene.crates.size()-1)
	assert(scene.coins>gold and scene.dragon_owned and is_instance_valid(scene.dragon))
	assert(scene.animals.size()==5)
	scene.animals[0].ready=12
	var products=scene.farm_products
	scene.care_animal(0)
	assert(scene.farm_products==products+1)
	scene.rain_time=10
	scene._process(.1)
	assert(scene.rain_drops[0].visible)
	assert(scene.attack_sound.stream!=null and scene.death_sound.stream!=null)
	scene.toggle_photo()
	assert(not scene.hud_root.visible)
	scene.toggle_photo()
	assert(scene.hud_root.visible)
	print("PASS: drag, zoom, combat damage/death, health, loot, dragon, animals, rain, audio, photo, farming, upgrades, AI, endless levels")
	scene.queue_free()
	await process_frame
	quit()
