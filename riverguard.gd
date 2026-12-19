extends RefCounted
const C = preload("res://crossover.gd")
const BLUE := Color("#54d7ff")
const PINK := Color("#ff66ce")
const PATH := "res://assets/riverguard/"
const TARGETS := [Vector3(-4.0,0,-4.6),Vector3(0,0,-4.6),Vector3(4.0,0,-4.6)]
var g: Node3D
var arena: Node3D
var active := false
var wave := 0
var left := 0.0
var pillars: Array[Dictionary] = []
var intermission := 0.0
var bolts: Array[Dictionary] = []
var last_result := ""

func _init(farm:Node3D)->void:
	g=farm

func count_raiders()->int:
	var count:=0
	for e in g.enemies:
		if e.get("raider",false):count+=1
	return count

func start()->void:
	if active or (is_instance_valid(g.adventure) and g.adventure.active()):return
	g.end_build()
	if g.fishing_state>0:g.cancel_fishing()
	g.close_menu()
	active=true
	wave=0
	left=95.0
	intermission=2.5
	arena=Node3D.new()
	arena.name="RiverguardArena"
	g.add_child(arena)
	for i in range(TARGETS.size()):
		var p:=Node3D.new()
		arena.add_child(p);p.position=TARGETS[i]
		if not C.fit(p,PATH+"pillar.glb",2.15,1.12):
			g.tube(p,Vector3(0,1.0,0),.26,.32,2.0,Color("#9aa8aa"))
		var orb:MeshInstance3D=g.ball(p,Vector3(0,2.28,0),Vector3.ONE*.31,BLUE,3.5)
		var label:Label3D=g.make_label(p,"",Vector3(0,2.85,0),BLUE,30)
		pillars.append({"node":p,"orb":orb,"label":label,"hp":3})
		_update_pillar(pillars[-1])
	g.say("BENCANA • lindungi tiga pilar. Penyusup datang!")

func _update_pillar(p:Dictionary)->void:
	p.label.text="PILAR  "+("◆".repeat(p.hp)+"◇".repeat(3-p.hp)) if p.hp>0 else "PILAR PADAM"
	p.label.modulate=BLUE if p.hp>1 else PINK
	p.orb.visible=p.hp>0
	p.node.rotation.z=.16 if p.hp==0 else 0.0

func choose_target(pos:Vector3)->int:
	var best:=-1
	var dist:=INF
	for i in range(pillars.size()):
		if pillars[i].hp<=0:continue
		var d:float=pillars[i].node.position.distance_squared_to(pos)
		if d<dist:best=i;dist=d
	return best

func spawn_wave()->void:
	wave+=1
	var count:=2 if wave<3 else 3
	for i in range(count):
		var n:=Node3D.new()
		g.add_child(n)
		n.position=Vector3((i-1)*3.9+wave*.45,0,-8.7+float(i%2)*.6)
		var body:=Node3D.new()
		n.add_child(body)
		var rig:=C.fit(body,C.HUNTER if wave==3 and i==count-1 else "res://assets/rogue.glb",1.85,1.2)
		if not rig:
			g.ball(body,Vector3(0,1,0),Vector3(.7,1,.65),PINK)
		var anim:=C.player(rig)
		C.clip(anim,"Idle",true)
		var name_text:="Pemburu Bayangan" if wave==3 and i==count-1 else "Penyusup AI"
		g.make_label(n,name_text,Vector3(0,2.35,0),PINK,28)
		var bar:Label3D=g.make_label(n,"",Vector3(0,2.08,0),BLUE,24)
		var health:=clampi(23+g.level+wave*9,34,125)
		var e={"node":n,"model":body,"name":name_text,"hp":health,"max_hp":health,"timer":0.0,"attack":1.0+.36*i,"speed":1.16+wave*.22,"bar":bar,"elite":false,"boss":false,"kind":0,"raider":true,"anim":anim}
		g.enemies.append(e)
		g.refresh_enemy(e)
	g.say("Gelombang %d/3 • usir penyusup sebelum pilar padam"%wave)

func enemy_tick(e:Dictionary,delta:float)->void:
	if not active:return
	var pos:Vector3=e.node.position
	var i:=choose_target(pos)
	if i<0:return
	var goal:Vector3=pillars[i].node.position
	var dir:=goal-pos
	if dir.length_squared()>.01:e.model.rotation.y=atan2(dir.x,dir.z)
	if dir.length()>1.95:
		e.node.position=pos.move_toward(goal,delta*e.speed)
		C.clip(e.anim,"Run" if e.name=="Pemburu Bayangan" else "Running_A",true)
		return
	C.clip(e.anim,"Sword idle (guard)" if e.name=="Pemburu Bayangan" else "Idle",true)
	e.attack-=delta
	if e.attack<=0.0:
		e.attack=3.4
		trail(pos+Vector3(0,1.05,0),goal+Vector3(0,1.2,0),PINK,i)

func trail(from:Vector3,to:Vector3,tint:Color,pillar:=-1)->void:
	if bolts.size()>=18 or from.distance_squared_to(to)<.002:return
	var root:=Node3D.new()
	g.add_child(root)
	root.position=from
	root.look_at(to,Vector3.UP)
	var length:=clampf(from.distance_to(to)*.31,.31,1.62)
	var hot:=SphereMesh.new()
	hot.radial_segments=8;hot.rings=4
	g.mesh(root,hot,Vector3(0,0,-.11),Color("#edfdff"),Vector3(.095,.095,.19),4.0)
	var soft:=CylinderMesh.new()
	soft.radial_segments=7;soft.rings=0
	var ribbon:MeshInstance3D=g.mesh(root,soft,Vector3(0,0,length*.42),tint,Vector3(.13,length,.13),3.6)
	ribbon.rotation.x=PI/2.0
	if g.quality>=2:
		var tail:MeshInstance3D=g.mesh(root,soft,Vector3(0,0,length*.72),tint.darkened(.27),Vector3(.19,length*.48,.19),1.5)
		tail.rotation.x=PI/2.0
	var duration:=clampf(from.distance_to(to)/14.0,.12,.42)
	bolts.append({"node":root,"from":from,"to":to,"t":0.0,"duration":duration,"pillar":pillar})

func tick(delta:float)->void:
	for i in range(bolts.size()-1,-1,-1):
		var b:Dictionary=bolts[i]
		b.t+=delta
		if b.t>=b.duration:
			b.node.queue_free()
			bolts.remove_at(i)
			if active and b.pillar>=0:damage_pillar(b.pillar)
		else:b.node.position=b.from.lerp(b.to,b.t/b.duration)
	if not active:return
	if choose_target(Vector3.ZERO)<0:
		finish("Pilar padam. Mode bencana berakhir.",false)
		return
	left-=delta
	if left<=0:
		finish("Waktu habis. Kebun dan panen tetap utuh.",false)
		return
	if count_raiders()==0:
		intermission-=delta
		if intermission<=0:
			if wave<3:
				intermission=2.1
				spawn_wave()
			else:
				finish("Kebun selamat! +45 koin, +2 kristal.",true)

func damage_pillar(i:int)->void:
	if not active or i<0 or i>=pillars.size() or pillars[i].hp<=0:return
	var p:=pillars[i]
	p.hp-=1
	_update_pillar(p)
	g.flash(p.node.position+Vector3(0,1.25,0),PINK,8)
	g.floating_damage(p.node.position+Vector3(0,1.9,0),"PILAR RETAK" if p.hp>0 else "PADAM",PINK)

func finish(message:String,won:bool)->void:
	if not active:return
	active=false
	last_result=message
	for i in range(g.enemies.size()-1,-1,-1):
		if not g.enemies[i].get("raider",false):continue
		g.enemies[i].node.hide()
		g.enemies[i].node.queue_free()
		g.enemies.remove_at(i)
	for b in bolts:
		b.node.hide();b.node.queue_free()
	bolts.clear()
	if is_instance_valid(arena):
		arena.hide();arena.queue_free()
	pillars.clear()
	if g.action=="enemy":
		g.action="";g.target=-1;g.moving=false
	if won:
		g.coins+=45;g.crystals+=2;g.save_game()
	g.say(message)
