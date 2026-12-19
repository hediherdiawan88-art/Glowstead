extends SceneTree
const MONSTERS=preload("res://monsters.gd")
func _initialize():call_deferred("run")
func check(ok:bool,label:String)->bool:
	if not ok:push_error(label)
	return ok
func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.level=40
	game.quality=1
	var a=game.adventure
	a.travel(0)
	var ok:=true
	for shader in ["terrain","water","waterfall"]:
		ok=check(load("res://assets/shaders/"+shader+".gdshader")!=null,shader) and ok
	for key in ["Grass_1","Grass_3","Rock_2","Plant_Large"]:
		ok=check(ResourceLoader.exists("res://assets/quaternius/"+key+".gltf"),key) and ok
	ok=check(a.root.has_node("Terrain") and a.root.has_node("River"),"terrain/river") and ok
	for kind in MONSTERS.MODELS:
		a.spawn_creature(200+kind,Vector3(12,0,9),false,kind)
		var c:Dictionary=a.creatures[-1]
		ok=check(is_instance_valid(c.rig) and is_instance_valid(c.anim),"model and rig %d"%kind) and ok
		if not is_instance_valid(c.anim):continue
		var idle:String=c.anim.current_animation
		c.moving=true
		MONSTERS.animate(c,0,0.1)
		var walk:String=c.anim.current_animation
		c.windup=.9
		MONSTERS.animate(c,0,0.1)
		var attack:String=c.anim.current_animation
		print("Model ",kind,": ",idle," -> ",walk," -> ",attack)
		ok=check(not idle.is_empty() and not walk.is_empty() and not attack.is_empty() and attack!=idle,"clips %d"%kind) and ok
	game.adventure.dungeon.start_at(2)
	var queen:Dictionary=a.creatures[-1]
	ok=check(queen.boss and queen.kind==6 and not queen.dragon and is_instance_valid(queen.rig),"queen") and ok
	ok=check(queen.anim.has_animation("queen_actions/idle") and queen.anim.has_animation("queen_actions/attack"),"queen clips") and ok
	game.adventure.dungeon.start_at(4)
	ok=check(a.creatures[-1].dragon,"fire dragon remains") and ok
	a.go_home()
	ok=check(not a.active() and game.farm_right.visible,"return to farm") and ok
	game.queue_free()
	await process_frame
	if ok:print("PASS bestiary models, clips, terrain, queen, dragon, farm return")
	quit(0 if ok else 1)
