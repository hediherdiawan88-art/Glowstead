extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for i in range(3):game.toggle_hud_fold(i)
	assert(game.hud_header.visible and game.portrait.is_visible_in_tree() and not game.hud_details.visible and not game.farm_right.visible and not game.farm_footer.visible and game.compact_hp.visible)
	for i in range(3):game.toggle_hud_fold(i)
	assert(game.hud_header.visible and game.farm_right.visible and game.farm_footer.visible)
	var a=game.adventure
	a.travel(0)
	assert(a.creatures.size()>=8 and a.combat_panel.visible and not game.farm_right.visible)
	game.toggle_hud_fold(1);game.toggle_hud_fold(2)
	assert(not a.side.visible and not a.bottom.visible and not a.combat_panel.visible)
	game.toggle_hud_fold(1);game.toggle_hud_fold(2)
	assert(a.side.visible and a.bottom.visible and a.combat_panel.visible)
	for kind in range(12):
		a.spawn_creature(200+kind,a.ground(-19,20),false,kind)
		var c=a.creatures[-1]
		assert(c.kind==kind and c.hp>0 and c.size>=2.5 and c.bar.text.contains("/"))
	var enemy=a.creatures[-1]
	var before=enemy.hp
	a.attack_creature(a.creatures.size()-1)
	assert(enemy.hp<before and a.effects.size()>0)
	enemy.hp=1
	var wallet=game.coins
	a.attack_creature(a.creatures.size()-1)
	assert(game.coins>wallet and game.scenery_cache.has("Coin"))
	game.hp=50
	var food=a.supplies.food
	a.heal()
	assert(game.hp==88 and a.supplies.food==food-1)
	a.dodge()
	assert(a.invincible>0 and a.dodge_timer>0)
	a.go_home()
	assert(game.farm_right.visible and game.farm_footer.visible and not a.combat_panel.visible)
	game.queue_free()
	await process_frame
	print("PASS: independent HUD collapse, 12 enemy kinds, HP bars, damage, glow, CC0 coins, healing, dodge, farm return")
	quit()
