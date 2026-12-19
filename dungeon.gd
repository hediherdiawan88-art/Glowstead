extends RefCounted

# Original modular dungeon geometry and procedural connected rooms.
var a
var g
var active:bool=false
var floor_no:int=1
var best:int=0
var runs:int=0
var completed:int=0
var relics:int=0
var perk:Array=[0,0,0,0]
var element:int=0
var tiles:Dictionary={}
var centers:Array[Vector2i]=[]
var traps:Array=[]
var chests:Array=[]
var exit_portal:Node3D
var exit_label:Label3D
var boss_slain:bool=false
var floor_kills:int=0
var phase:int=0
var boss_pulse:float=6.0
var boss_warning:MeshInstance3D
var boss_target:Vector3
var combo:int=0
var combo_time:float=0
var rng=RandomNumberGenerator.new()
const NAMES=["Mossvault","Sarang Laba-laba","Ember Forge","Obsidian Sanctum"]
const TINTS=[Color("#5bdcb2"),Color("#66caff"),Color("#ff783c"),Color("#d284ff")]
const PERKS=["Flame Fury","Frost Ward","Storm Chain","Verdant Heart"]
const LOOT=["Rune of Growth","Storm Sigil","Ember Crown","Ancient Seed","Moon Relic"]

func setup(adventure,game,old:Dictionary):
	a=adventure;g=game
	best=int(old.get("best",0));runs=int(old.get("runs",0));completed=int(old.get("completed",0));relics=int(old.get("relics",0))
	var ranks=old.get("perk",[0,0,0,0])
	for i in range(mini(4,ranks.size())):perk[i]=clampi(int(ranks[i]),0,5)
	element=clampi(int(old.get("element",0)),0,3)
	rng.randomize()

func data()->Dictionary:
	return {"best":best,"runs":runs,"completed":completed,"relics":relics,"perk":perk,"element":element}

func show_menu():
	g.open_menu("THE FORGOTTEN DEPTHS")
	var l=Label.new()
	l.text="Rekor lantai %d • Relik %d • Ekspedisi %d\nPoin skill %d • Elemen %s"%[best,relics,runs,g.skill_points,PERKS[element]]
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;g.menu.add_child(l)
	if active:
		g.button(g.menu,"Turun ke lantai berikutnya" if ready() else "Segel terkunci • kalahkan boss + 6 musuh",descend)
	else:
		g.button(g.menu,"MASUK DUNGEON · LANTAI 1",start)
		if best>=1:
			g.button(g.menu,"SARANG LABA-LABA · LANTAI 2",func():start_at(2))
		if best>=3:
			g.button(g.menu,"CHECKPOINT · LANTAI %d"%maxi(1,best-1),func():start_at(maxi(1,best-1)))
			g.button(g.menu,"SARANG NAGA · LANTAI 4",func():start_at(4))
	for i in range(4):
		var idx=i
		g.button(g.menu,("%s %d/5 · Latih (1 poin)"%[PERKS[idx],perk[idx]]),func():train(idx);show_menu())
		g.button(g.menu,("✓ " if element==idx else "")+"Pakai "+PERKS[idx],func():element=idx;g.save_game();show_menu())
	g.button(g.menu,"Kembali",g.close_menu)

func train(i:int):
	if g.skill_points<1 or perk[i]>=5:g.say("Butuh poin skill atau rank sudah maksimal");return
	g.skill_points-=1;perk[i]+=1;g.save_game()

func start():
	start_at(1)

func start_at(n:int):
	floor_no=maxi(1,n);runs+=1
	a.travel(4,true)

func ready()->bool:return active and boss_slain and floor_kills>=6

func descend():
	if not ready():g.say("Kalahkan boss dan minimal 6 musuh!");return
	floor_no+=1
	a.travel(4,true)

func reset():
	g.set_dragon_music(false)
	tiles.clear();centers.clear();traps.clear();chests.clear()
	exit_portal=null;exit_label=null;boss_warning=null;active=false

func rect_cells(cx:int,cz:int,w:int,h:int):
	for x in range(cx-w,cx+w+1):
		for z in range(cz-h,cz+h+1):tiles[Vector2i(x,z)]=true

func connect_cells(p:Vector2i,q:Vector2i):
	# L-shaped corridors, wide enough for giant monsters.
	var corner=Vector2i(q.x,p.y) if rng.randf()<.5 else Vector2i(p.x,q.y)
	for segment in [[p,corner],[corner,q]]:
		var u:Vector2i=segment[0];var v:Vector2i=segment[1]
		for x in range(mini(u.x,v.x)-2,maxi(u.x,v.x)+3):
			for z in range(mini(u.y,v.y)-2,maxi(u.y,v.y)+3):
				tiles[Vector2i(x,z)]=true

func build():
	active=true;boss_slain=false;floor_kills=0;phase=0;combo=0;combo_time=0;boss_pulse=6.0
	tiles.clear();centers.clear();traps.clear();chests.clear()
	var tint:Color = TINTS[(floor_no-1)%4]
	# 3x3 randomly varied chambers + randomized spanning tree, always connected.
	for row in range(3):
		for col in range(3):
			var p=Vector2i(-20+col*20,-20+row*20)
			if row!=2 or col!=0:p+=Vector2i(rng.randi_range(-2,2),rng.randi_range(-2,2))
			centers.append(p);rect_cells(p.x,p.y,rng.randi_range(5,7),rng.randi_range(5,7))
	var connected:Array[int]=[6]
	while connected.size()<9:
		var edges:Array=[]
		for i in connected:
			for j in range(9):
				if not connected.has(j) and absi(int(i/3)-int(j/3))+abs(i%3-j%3)==1:edges.append([i,j])
		if edges.is_empty():
			for j in range(9):
				if not connected.has(j):edges.append([connected[0],j]);break
		var edge=edges[rng.randi_range(0,edges.size()-1)]
		connect_cells(centers[edge[0]],centers[edge[1]]);connected.append(edge[1])
	for i in range(3):
		var x=rng.randi_range(0,7)
		if x%3!=2:connect_cells(centers[x],centers[x+1])
	a.nav.region=Rect2i(-30,-30,61,61)
	a.nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	a.nav.update()
	for x in range(-30,31):
		for z in range(-30,31):a.nav.set_point_solid(Vector2i(x,z),not tiles.has(Vector2i(x,z)))
	# Single instanced floor, alternating stone shades; no hundreds of draw calls.
	var mult=MultiMesh.new();mult.transform_format=MultiMesh.TRANSFORM_3D;mult.use_colors=true
	var slab=BoxMesh.new();slab.size=Vector3(.985,.24,.985);mult.mesh=slab;mult.instance_count=tiles.size()
	var m=MultiMeshInstance3D.new();m.multimesh=mult
	var material=StandardMaterial3D.new();material.vertex_color_use_as_albedo=true;material.roughness=.9
	m.material_override=material;a.root.add_child(m)
	var idx=0
	for cell in tiles.keys():
		mult.set_instance_transform(idx,Transform3D(Basis.IDENTITY,Vector3(cell.x,-.14,cell.y)))
		mult.set_instance_color(idx,Color("#424557").lerp(tint,.10+rng.randf()*.18).darkened(rng.randf()*.17));idx+=1
	# Build merged wall strips along solid boundaries.
	for direction in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
		for fixed in range(-29,30):
			var run_start=-999
			for v in range(-29,31):
				var cell=Vector2i(fixed,v) if direction.x!=0 else Vector2i(v,fixed)
				var boundary=v<30 and tiles.has(cell) and not tiles.has(cell+direction)
				if boundary and run_start==-999:run_start=v
				if not boundary and run_start!=-999:
					var length=float(v-run_start);var center=float(run_start+v-1)*.5
					var p=Vector3(fixed+direction.x*.51,.85,center) if direction.x!=0 else Vector3(center,.85,fixed+direction.y*.51)
					var size=Vector3(.42,1.7,length+.05) if direction.x!=0 else Vector3(length+.05,1.7,.42)
					g.box(a.root,p,size,Color("#343342").lerp(tint,.12))
					var trim=size;trim.y=.13;g.box(a.root,p+Vector3(0,.89,0),trim,Color("#777287").lerp(tint,.35))
					run_start=-999
	for j in range(9):
		var cell=centers[j];var p=Vector3(cell.x,0,cell.y)
		# Pillars and luminous crystals create each original room's silhouette.
		for off in [Vector3(-3.8,0,-3.8),Vector3(3.8,0,3.8)]:
			g.box(a.root,p+off+Vector3(0,.85,0),Vector3(.65,1.7,.65),Color("#5a596a"))
			var stone=g.tube(a.root,p+off+Vector3(0,2.02,0),0,.37,.7,tint,2.4)
			stone.rotation.z=.22
			if g.quality>=2 and j%2==0:g.light(a.root,p+off+Vector3(0,1.9,0),tint,1.45,5.2)
		if j==6:continue
		var trap_pos=p+Vector3(-2,0,2)
		var mark=a.ring(a.root,trap_pos+Vector3(0,.06,0),1.35,Color("#ff514e"),2.0)
		traps.append({"pos":trap_pos,"node":mark,"clock":rng.randf_range(1,4),"warning":false})
		if j%2==1:
			var chest=Node3D.new();a.root.add_child(chest);chest.position=p+Vector3(3,0,-2)
			g.box(chest,Vector3(0,.48,0),Vector3(1.25,.88,.9),Color("#825632"))
			g.box(chest,Vector3(0,.95,0),Vector3(1.3,.23,.94),Color("#e4ac53"),.7)
			g.box(chest,Vector3(0,.57,.48),Vector3(.24,.3,.12),tint,2)
			chests.append({"node":chest,"claimed":false})
		if j!=2:
			a.spawn_creature(400+j,p+Vector3(1,0,0),false,6 if floor_no%4==2 and j%2==1 else rng.randi_range(0,a.ENEMY_NAMES.size()-1))
			if g.quality>=2 and j%2==0:a.spawn_creature(450+j,p+Vector3(-2,0,-1),false,6 if floor_no%4==2 and j%2==1 else rng.randi_range(0,a.ENEMY_NAMES.size()-1))
	var goal=centers[2]
	a.spawn_creature(999,Vector3(goal.x,0,goal.y),true,6 if floor_no%4==2 else (4 if floor_no%2==1 else 11))
	var boss=a.creatures[-1]
	boss.max=int(boss.max*(1.25+mini(floor_no,30)*.14));boss.hp=boss.max;a.refresh_hp(boss)
	var startpos=centers[6]
	a.portal=Node3D.new();a.root.add_child(a.portal);a.portal.position=Vector3(startpos.x,0,startpos.y+3)
	g.ball(a.portal,Vector3(0,1.2,0),Vector3(1.6,2.4,.3),Color("#a47bff"),3)
	g.make_label(a.portal,"PULANG",Vector3(0,2.7,0),Color.WHITE,32)
	exit_portal=Node3D.new();a.root.add_child(exit_portal);exit_portal.position=Vector3(goal.x+3,0,goal.y+3)
	g.ball(exit_portal,Vector3(0,1.15,0),Vector3(1.6,2.35,.24),tint,2)
	exit_label=g.make_label(exit_portal,"SEGEL TERKUNCI",Vector3(0,2.7,0),Color("#ff9b92"),32)
	g.player.position=Vector3(startpos.x,0,startpos.y)

func walkable(x:float,z:float)->bool:return tiles.has(Vector2i(roundi(x),roundi(z)))

func line_clear(p:Vector3,q:Vector3)->bool:
	var steps=clampi(ceili(p.distance_to(q)*2),1,100)
	for j in range(steps+1):
		var v=p.lerp(q,float(j)/steps)
		if not walkable(v.x,v.z):return false
	return true

func on_hit(c:Dictionary,dmg:int,powered:bool)->int:
	if not active:return dmg
	combo+=1;combo_time=4.0
	var rank:int=int(perk[element])
	var extra:int=rank*5
	if combo%4==0:
		var tint:Color=[Color("#ff702e"),Color("#7de4ff"),Color("#d496ff"),Color("#7bff9a")][element]
		a.combat_fx(c.node.position,tint,true);g.play_sfx(g.spell_sound)
		extra+=int(dmg*.55)+rank*9
		match element:
			0:extra+=12+rank*6
			1:c.speed=maxf(.35,c.speed*.76);g.hp=minf(100,g.hp+2+rank)
			2:c.hit=maxf(c.hit,1.0);extra+=8+rank*4
			3:g.hp=minf(100,g.hp+5+rank*3)
		g.say("COMBO %d • %s!"%[combo,PERKS[element]])
	return dmg+extra

func on_kill(c:Dictionary):
	floor_kills+=1
	if c.boss:
		g.set_dragon_music(false)
		if is_instance_valid(boss_warning):boss_warning.queue_free();boss_warning=null
		boss_slain=true;best=maxi(best,floor_no);completed+=1;relics+=1
		g.crystals+=4+floor_no;g.skill_points+=1
		g.coins+=150+floor_no*75
		# Earn actual permanent farm seed inventory rewards.
		var seed=mini(g.inventory.size()-1,4+floor_no%maxi(1,g.inventory.size()-4))
		if seed>=0 and not a.seeds.has(seed):a.seeds.append(seed)
		if seed>=0:g.inventory[seed]=int(g.inventory[seed])+2
		g.say("BOSS DUNGEON KALAH • hadiah langka + relik!")
		if is_instance_valid(exit_label):exit_label.text="TURUN ↓" if ready() else "Kalahkan 6 musuh"
	else:
		if rng.randf()<.14:
			relics+=1;g.crystals+=1
			g.say("LOOT LANGKA • "+LOOT[rng.randi_range(0,4)])
	if ready() and is_instance_valid(exit_label):exit_label.text="TURUN ↓"

func damage_player(amount:int):
	if a.invincible>0 or a.hit_lock>0:return
	g.hp=maxf(0,g.hp-amount);a.hit_lock=.85
	g.play_sfx(g.enemy_sound);a.combat_fx(g.player.position,Color("#ff514e"),true)
	if g.hp<=0:
		g.hp=50;a.go_home();g.say("Kembali ke kebun • hadiah yang diperoleh tetap aman")

func tick(dt:float):
	if not active:return
	combo_time=maxf(0,combo_time-dt)
	if combo_time<=0:combo=0
	for t in traps:
		t.clock-=dt
		if t.clock<=0:
			if t.warning:
				t.warning=false;t.clock=rng.randf_range(3.6,6.0)
				if g.player.position.distance_to(t.pos)<12:a.combat_fx(t.pos,Color("#ff5c3d"),true)
				if g.player.position.distance_to(t.pos)<1.65:damage_player(mini(16,6+floor_no))
				if not active:return
			else:t.warning=true;t.clock=.75
		t.node.visible=t.warning or sin(a.world_time*3)>0
		t.node.scale=Vector3.ONE*(1.15 if t.warning else .75)
	for chest in chests:
		if not chest.claimed and g.player.position.distance_to(chest.node.position)<2.0:
			chest.claimed=true;chest.node.hide()
			var amount=45+floor_no*15
			g.coins+=amount;g.crystals+=1;a.coin_fx(chest.node.position,amount);g.chime();g.save_game()
			g.say("PETI RAHASIA • +%d koin, +1 kristal"%amount)
	for c in a.creatures:
		if not c.boss:continue
		if g.player.position.distance_to(c.node.position)<12:
			if c.get("dragon",false) and not g.dragon_music_active and line_clear(g.player.position,c.node.position):
				g.set_dragon_music(true)
				a.CROSSOVER.clip(c.dragon_anim,"Roar")
				g.say("FIRE DRAGON • SANG PENJAGA BARA")
			boss_pulse-=dt
			if boss_pulse<=1.0 and not is_instance_valid(boss_warning):
				boss_target=g.player.position
				var dragon:bool=c.get("dragon",false)
				var radius:=2.6+(.30*phase if dragon else 0.0)
				boss_warning=a.ring(a.root,boss_target+Vector3(0,.06,0),radius,Color("#ff652e") if dragon else Color("#ff3344"),4.0)
				if dragon:a.CROSSOVER.clip(c.dragon_anim,"Attack")
				g.say("AWAS • semburan api naga!" if dragon else "AWAS • serangan area boss!")
			if boss_pulse<=0:
				if is_instance_valid(boss_warning):boss_warning.queue_free();boss_warning=null
				a.combat_fx(boss_target,TINTS[(floor_no-1)%4],true)
				boss_pulse=5.7-phase*.8
				if g.player.position.distance_to(boss_target)<2.6+(.30*phase if c.get("dragon",false) else 0.0):damage_player(mini(28,14+floor_no))
				if not active:return
		var ratio=float(c.hp)/float(c.max)
		var next_phase=2 if ratio<=.35 else (1 if ratio<=.70 else 0)
		if next_phase>phase:
			phase=next_phase;c.speed+=.25;c.hit=0
			if c.get("dragon",false):a.CROSSOVER.clip(c.dragon_anim,"Roar")
			a.combat_fx(c.node.position,TINTS[(floor_no-1)%4],true)
			a.spawn_wave_enemy();a.spawn_wave_enemy()
			g.say("BOSS PHASE %d • BERSERK!"%(phase+1))
			break

func label()->String:
	return "%s • Lt.%d • Combo %d • %s"%[NAMES[(floor_no-1)%4],floor_no,combo,"PORTAL TERBUKA" if ready() else "%d/6 + boss"%mini(floor_kills,6)]
