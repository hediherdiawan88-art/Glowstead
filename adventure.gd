extends Node

# Region streaming: build one original heightfield scene at a time. Farm data/nodes remain intact.
const REGION_NAMES=["Whispering Forest","Crystal Cavern","Frozen Highlands","Mystic Island","Forgotten Ruins","Celestial Kingdom"]
const REGION_DESC=["Hutan perbukitan, sungai dan air terjun","Lembah kristal dengan lorong batu","Puncak bersalju dan sungai es","Pantai, laguna dan pohon tropis","Reruntuhan kuno dan teka-teki rune","Dataran tinggi bercahaya dan guardian"]
const REGION_COLORS=[Color("#477d59"),Color("#514b78"),Color("#afcbd9"),Color("#69ad84"),Color("#a08b62"),Color("#8a91bd")]
const ACCENT=[Color("#b7ffab"),Color("#c18cff"),Color("#b5eaff"),Color("#ffe09a"),Color("#ffc890"),Color("#f4aaff")]
const RESOURCE_NAMES=["Kayu","Bijih","Benih liar","Ikan sungai","Peti","Hewan liar","Rune"]
const MOUNTS=["Baby Dragon","Mystic Deer","Spirit Fox"]
const LIMIT=30.0
var g
var region=-1
var root: Node3D
var nav=AStarGrid2D.new()
var hidden: Array=[]
var resources: Array=[]
var creatures: Array=[]
var effects: Array=[]
var river_fx: Array=[]
var seen: Dictionary={}
var taken: Dictionary={}
var discovered: Array=[0]
var seeds: Array=[]
var supplies: Dictionary={"wood":0,"ore":0,"relic":0,"food":3}
var mounts: Array=[]
var mount=-1
var mount_model: Node3D
var return_point=Vector3(0,0,3.8)
var old_zoom=1.0
var old_free=false
var old_focus=Vector3.ZERO
var side: VBoxContainer
var bottom: PanelContainer
var mini: TextureRect
var mini_label: Label
var mini_tex: ImageTexture
var map_timer=0.0
var adventure_timer=0.0
var home_cooldown=0.0
var path: Array[Vector2i]=[]
var destination=Vector3.ZERO
var task=""
var index=-1
var camera_angle=0.0
var old_camera_origin=Vector3(16,23,22)
var rune_progress=0
var boss_done: Dictionary={}
var total_trips=0
var region_random=RandomNumberGenerator.new()
var home_particle_clock=0.0
var river_material: ShaderMaterial
var portal: Node3D
var world_time=0.0
var ai_departed=false

func setup(game,old:Dictionary):
	g=game
	discovered=old.get("discovered",[0])
	seeds=old.get("seeds",[])
	supplies.merge(old.get("supplies",{}),true)
	mounts=old.get("mounts",[])
	for i in range(discovered.size()):discovered[i]=int(discovered[i])
	for i in range(seeds.size()):seeds[i]=int(seeds[i])
	for i in range(mounts.size()):mounts[i]=int(mounts[i])
	seen=old.get("seen",{})
	taken=old.get("taken",{})
	boss_done=old.get("boss_done",{})
	total_trips=int(old.get("trips",0))
	mount=clampi(int(old.get("mount",-1)),-1,2)
	side=VBoxContainer.new()
	side.position=Vector2(1062,16)
	side.custom_minimum_size=Vector2(198,0)
	g.hud_root.add_child(side)
	g.button(side,"PETA DUNIA",show_map)
	g.button(side,"PULANG KE KEBUN",go_home)
	g.button(side,"TAS & BEKAL",show_pack)
	g.button(side,"TUNGGANGAN",show_mounts)
	g.button(side,"KEMAH",camp)
	g.button(side,"PUTAR KAMERA ↻",rotate_camera)
	g.button(side,"ZOOM +",func():g.set_zoom(g.zoom_factor*1.3))
	g.button(side,"ZOOM −",func():g.set_zoom(g.zoom_factor/1.3))
	g.button(side,"IKUTI CHIBI",func():g.camera_free=false)
	g.button(side,"DRAG GERAK/KAMERA",g.toggle_drag)
	g.button(side,"PENGATURAN",g.show_settings)
	side.hide()
	bottom=PanelContainer.new()
	bottom.position=Vector2(20,250)
	bottom.add_theme_stylebox_override("panel",g.style(Color("#182e39ee")))
	g.hud_root.add_child(bottom)
	var v=VBoxContainer.new();bottom.add_child(v)
	mini=TextureRect.new()
	mini.custom_minimum_size=Vector2(137,137)
	mini.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	mini.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.add_child(mini)
	mini_label=Label.new()
	mini_label.add_theme_font_size_override("font_size",13)
	v.add_child(mini_label)
	bottom.hide()

func data()->Dictionary:
	return {"discovered":discovered,"seeds":seeds,"supplies":supplies,"mounts":mounts,"mount":mount,"seen":seen,"taken":taken,"boss_done":boss_done,"trips":total_trips}

func active()->bool:return region>=0
func has_seed(i:int)->bool:return seeds.has(i)

func show_map():
	g.open_menu("BEYOND THE VALLEY")
	var l=Label.new()
	l.text="Pilih wilayah • petualangan Lv."+str(g.level)+"\nKebun tetap tumbuh ketika kamu menjelajah."
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;g.menu.add_child(l)
	for i in range(6):
		var unlocked=discovered.has(i) or i<=int(g.level/7)
		g.button(g.menu,REGION_NAMES[i]+(" ✓" if discovered.has(i) else (" • Jelajah" if unlocked else " • Lv."+str(i*7))),func():travel(i))
	g.button(g.menu,"Pulang ke kebun",go_home)
	g.button(g.menu,"Tas petualangan",show_pack)
	g.button(g.menu,"Kembali",g.close_menu)

func travel(i:int):
	if i<0 or i>=6:return
	if not discovered.has(i) and i>int(g.level/7):
		g.say("Kalahkan guardian wilayah sebelumnya atau capai Lv."+str(i*7));return
	g.close_menu()
	if active():clear_region()
	else:
		return_point=g.player.position
		old_zoom=g.zoom_factor
		old_free=g.camera_free
		old_focus=g.free_focus
		old_camera_origin=g.camera_origin
		hidden.clear()
		for n in g.get_children():
			if n is Node3D and n!=g.player and n!=g.camera and n!=g.sun and n!=g.moon and n.visible:
				hidden.append(n);n.hide()
		g.farm_right.hide();g.farm_footer.hide()
		side.show();bottom.show()
		g.end_build()
	region=i
	if not discovered.has(i):discovered.append(i)
	total_trips+=1
	root=Node3D.new();g.add_child(root)
	root.name="ExpeditionRegion"
	region_random.seed=9000+region*919
	rune_progress=0
	for j in range(3):
		if taken.has(resource_key(40+j)):rune_progress+=1
	build_terrain()
	build_navigation()
	build_scenery()
	g.player.position=Vector3(-23,walk_height(-23,24),24)
	destination=g.player.position
	g.moving=false;g.action="";g.target=-1;g.waypoints.clear();path.clear()
	task="";index=-1;adventure_timer=0
	g.camera_free=false;camera_angle=0.0
	g.set_zoom(1.85)
	g.camera_focus=g.player.position+Vector3(0,.8,0)
	g.play_anim("Idle")
	refresh_mount()
	update_map()
	g.say(REGION_NAMES[i]+" • "+REGION_DESC[i])
	g.save_game()

func clear_region():
	if is_instance_valid(root):
		root.hide()
		root.queue_free()
	if is_instance_valid(mount_model):mount_model.queue_free();mount_model=null
	resources.clear();creatures.clear();effects.clear();river_fx.clear()
	path.clear();task="";index=-1;g.moving=false;g.action=""
	g.stop_stride()

func go_home():
	g.close_menu()
	if not active():return
	clear_region()
	region=-1
	for n in hidden:
		if is_instance_valid(n):n.show()
	hidden.clear()
	g.refresh_land();g.refresh_expansion()
	g.player.position=return_point
	g.destination=return_point
	g.moving=false;g.action="";g.target=-1
	g.camera_origin=old_camera_origin
	g.camera_free=old_free;g.free_focus=old_focus
	g.set_zoom(old_zoom)
	g.farm_right.show();g.farm_footer.show();side.hide();bottom.hide()
	g.play_anim("Idle")
	home_cooldown=0
	home_particle_clock=g.clock
	g.say("Pulang ke kebun! Hasil jelajah tersimpan.")
	g.save_game()

func river_x(z:float)->float:return 2.5*sin(z*.17)+2.0*sin(z*.075+region*.7)
func river_width(z:float)->float:return 2.7+.55*sin(z*.14+region)
func bridge_at(z:float)->bool:return absf(z-9)<2.15 or absf(z+13)<2.15
func is_water(x:float,z:float)->bool:return absf(x-river_x(z))<river_width(z)*.75
func height_at(x:float,z:float)->float:
	var raw=1.10+sin(x*.15+region)*.85+cos(z*.18+region*.8)*.75+sin((x+z)*.21)*.52
	raw+=3.6*exp(-((x+20)*(x+20)+(z+18)*(z+18))/140.0)
	raw+=3.0*exp(-((x-21)*(x-21)+(z-20)*(z-20))/165.0)
	if region==2 or region==5:raw+=2.1*exp(-((x-20)*(x-20)+(z+21)*(z+21))/150.0)
	if region==3:raw*=.65
	var river_dist=absf(x-river_x(z))
	var blend=smoothstep(river_width(z)*.45,river_width(z)+2.7,river_dist)
	return lerpf(-.85,maxf(.1,raw),blend)

func walk_height(x:float,z:float)->float:
	var dist=absf(x-river_x(z))
	if bridge_at(z) and dist<river_width(z)+1.1:return maxf(height_at(x,z),.43)
	return height_at(x,z)

func surface_color(x:float,z:float,h:float)->Color:
	var col=REGION_COLORS[region]
	var variation=sin(x*.53+z*.21)*.045+sin(z*.68-x*.13)*.03
	if absf(x-river_x(z))<river_width(z)+1.2:col=Color("#b7a88a") if region!=2 else Color("#c8e7ed")
	elif region==3 and (absf(x)>26 or absf(z)>26):col=Color("#d0bd8b")
	elif h>3.5:col=col.lerp(Color("#9da6a1") if region!=2 else Color("#f5faff"),.5)
	return col.lightened(variation) if variation>0 else col.darkened(-variation)

func build_terrain():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(-32,32):
		for z in range(-32,32):
			for q in [Vector2(x,z),Vector2(x,z+1),Vector2(x+1,z),Vector2(x+1,z),Vector2(x,z+1),Vector2(x+1,z+1)]:
				var h=height_at(q.x,q.y)
				st.set_color(surface_color(q.x,q.y,h))
				st.add_vertex(Vector3(q.x,h,q.y))
	st.generate_normals()
	var land=MeshInstance3D.new()
	land.mesh=st.commit()
	var material=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.roughness=.92
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	land.material_override=material
	root.add_child(land)
	var ws=SurfaceTool.new()
	ws.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(-32,32):
		var a=river_x(z);var b=river_x(z+1)
		var w=river_width(z)*.94;var v=river_width(z+1)*.94
		for p in [Vector3(a-w,-.18,z),Vector3(b-v,-.18,z+1),Vector3(a+w,-.18,z),Vector3(a+w,-.18,z),Vector3(b-v,-.18,z+1),Vector3(b+v,-.18,z+1)]:
			ws.set_uv(Vector2(p.x*.2,p.z*.22));ws.add_vertex(p)
	ws.generate_normals()
	var water=MeshInstance3D.new();water.mesh=ws.commit()
	var shader=Shader.new()
	shader.code="""shader_type spatial;
render_mode cull_disabled;
void fragment(){
 float s=sin(UV.y*18.0-TIME*2.5+sin(UV.x*11.0))*0.5+0.5;
 float r=sin(UV.x*27.0+UV.y*12.0-TIME*1.6)*0.5+0.5;
 float ripple=pow(s*r,4.0);
 ALBEDO=mix(vec3(0.025,0.26,0.32),vec3(0.26,0.76,0.70),s*r);
 ALBEDO=mix(ALBEDO,vec3(0.80,0.95,0.90),ripple*.72);
 ROUGHNESS=mix(0.20,0.37,ripple); METALLIC=0.16; EMISSION=vec3(0.012,0.045,0.06)*s;
}"""
	river_material=ShaderMaterial.new();river_material.shader=shader
	water.material_override=river_material
	root.add_child(water)
	for z in [9.0,-13.0]:
		var center=river_x(z)
		for i in range(12):
			var x=center-5.4+i*.98
			var h=maxf(.43,height_at(x,z)+.08)
			g.box(root,Vector3(x,h,z),Vector3(1.0,.2,3.3),Color("#b7895b"))
		for x in [-4.2,0,4.2]:
			for side1 in [-1,1]:
				g.tube(root,Vector3(center+x,.86,z+side1*1.55),.07,.10,.85,Color("#6d5844"))
		for side1 in [-1,1]:
			g.box(root,Vector3(center,1.25,z+side1*1.55),Vector3(9.8,.10,.12),Color("#9c7453"))
		g.make_label(root,"JEMBATAN",Vector3(center,2.4,z),Color("#ffe6bf"),28)
	# Upstream waterfall, flowing down a stone cliff to the river.
	var wx=river_x(-30)
	for k in range(6):
		g.ball(root,Vector3(wx-4+k*1.5,1.25,-31),Vector3(2.1,4.0,2.2),Color("#647c83"))
	var falls=g.box(root,Vector3(wx,1.75,-29.8),Vector3(4.5,3.8,.23),Color("#83dfee"),.32)
	falls.material_override=river_material
	for j in range(13):
		var foam=g.ball(root,Vector3(wx+region_random.randf_range(-2,2),.07,-28.5+region_random.randf_range(-.5,.5)),Vector3(.30,.14,.30),Color("#d4faff"),.65)
		river_fx.append([foam,foam.position,j*.7])

func build_navigation():
	nav.region=Rect2i(-30,-30,61,61)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	for x in range(-30,31):
		for z in range(-30,31):
			if is_water(x,z) and not bridge_at(z):nav.set_point_solid(Vector2i(x,z))

func ground(x:float,z:float)->Vector3:return Vector3(x,walk_height(x,z),z)
func safe_cell(x:float,z:float)->Vector2i:
	var q=Vector2i(clampi(roundi(x),-29,29),clampi(roundi(z),-29,29))
	if not nav.is_point_solid(q):return q
	for r in range(1,7):
		for dx in range(-r,r+1):
			for dz in range(-r,r+1):
				var n=q+Vector2i(dx,dz)
				if nav.is_in_boundsv(n) and not nav.is_point_solid(n):return n
	return Vector2i(-23,24)

func build_scenery():
	var theme=ACCENT[region]
	for j in range(66):
		var x=region_random.randf_range(-29,29)
		var z=region_random.randf_range(-29,29)
		if absf(x-river_x(z))<5.5 or (x< -18 and z>19):continue
		if region in [1,4,5]:
			var h=region_random.randf_range(.7,2.5)
			var n=Node3D.new();root.add_child(n);n.position=ground(x,z)
			if region==4:
				g.box(n,Vector3(0,h*.5,0),Vector3(.75,h,.75),Color("#b4a38e"))
				g.box(n,Vector3(0,h+.05,0),Vector3(1,.18,1),Color("#d3c1a8"))
			else:
				g.tube(n,Vector3(0,h*.5,0),0,.40,h,theme,.75)
				g.ball(n,Vector3(0,.16,0),Vector3(.95,.44,.8),Color("#60627e"))
		else:
			make_tree(ground(x,z),region_random.randf_range(.65,1.25))
	# Pebbles and wildflowers along the river banks, small enough for mobile.
	for j in range(42):
		var z=region_random.randf_range(-27,27)
		var x=river_x(z)+(-1 if j%2==0 else 1)*region_random.randf_range(3.8,6.0)
		var p=ground(x,z)
		g.ball(root,p+Vector3(0,.13,0),Vector3(.5,.34,.46),Color("#99a298"))
		if j%3==0:g.ball(root,p+Vector3(.3,.25,.2),Vector3(.18,.22,.18),theme,.4)
	# Independent CC0 foliage, placed away from the bridge approaches and portal.
	for j in range(54):
		var z=region_random.randf_range(-28,28)
		var x=region_random.randf_range(-28,28)
		if absf(x-river_x(z))<4.6 or (x< -18 and z>19):continue
		var kind="Rock_1" if region in [1,2,4,5] or j%5==0 else ("Bush" if j%4==0 else "Grass_2")
		g.nature(root,kind,ground(x,z),.17 if kind!="Grass_2" else .38,region_random.randf()*TAU)
	# Distinct regional landmark.
	var landmark=Node3D.new();root.add_child(landmark)
	landmark.position=ground(22,-22)
	if region in [1,4,5]:
		for x in [-2.7,2.7]:
			g.box(landmark,Vector3(x,2.1,0),Vector3(1.3,4.2,1.45),Color("#77748e") if region!=4 else Color("#b3a48d"))
			g.tube(landmark,Vector3(x,4.5,0),0,.76,.8,theme,1.0)
		g.box(landmark,Vector3(0,4.05,0),Vector3(6.1,.75,1.5),Color("#77748e"))
		g.ball(landmark,Vector3(0,2.0,.15),Vector3(3.7,3.6,.24),theme,.85)
	else:
		g.tube(landmark,Vector3(0,1.0,0),.4,2.1,2.0,Color("#6c7780"))
		g.tube(landmark,Vector3(0,2.9,0),0,1.1,2.0,theme,1.2)
	g.make_label(landmark,"ANCIENT GUARDIAN",Vector3(0,5.3,0),theme,38)
	# Fixed safe placement and daily resource IDs.
	for j in range(30):
		var cell=safe_cell(region_random.randf_range(-26,27),region_random.randf_range(-26,27))
		var p=ground(cell.x,cell.y)
		if p.distance_to(ground(-23,24))<4:continue
		var typ=j%7
		if typ==3:
			var zz=region_random.randf_range(-25,25)
			var bank=safe_cell(river_x(zz)+4.1,zz)
			p=ground(bank.x,bank.y)
		spawn_resource(j,typ,p)
	for j in range(3):
		var p=ground(-19+j*3, -23+j*3)
		spawn_resource(40+j,6,p)
	# Camp and portal near the entry.
	portal=Node3D.new();root.add_child(portal);portal.position=ground(-25,25)
	for a in range(12):
		var ang=a*TAU/12
		g.ball(portal,Vector3(cos(ang)*1.23,1.53+sin(ang)*1.23,0),Vector3(.38,.43,.40),Color("#b8e8ff"),1.4)
	g.ball(portal,Vector3(0,1.5,0),Vector3(2.2,2.4,.14),Color("#9774ef"),.85)
	g.light(portal,Vector3(0,1.4,0),theme,1.8,5)
	g.make_label(portal,"PORTAL PULANG",Vector3(0,3.3,0),Color("#f4eaff"),35)
	var campsite=Node3D.new();root.add_child(campsite);campsite.position=ground(-19,24)
	for j in range(8):
		var a=j*TAU/8
		g.ball(campsite,Vector3(cos(a)*.65,.15,sin(a)*.65),Vector3(.32,.28,.32),Color("#777a80"))
	g.tube(campsite,Vector3(0,.55,0),0,.30,1.0,Color("#ffbe68"),2.2)
	g.light(campsite,Vector3(0,.7,0),Color("#ffc36f"),2.0,5.5)
	g.make_label(campsite,"KEMAH",Vector3(0,1.75,0),Color("#ffdca7"),28)
	for j in range(5):
		var c=safe_cell(region_random.randf_range(-25,26),region_random.randf_range(-25,18))
		spawn_creature(j,ground(c.x,c.y),false)
	var boss_key=str(region)+":"+str(g.village_day)
	if not boss_done.has(boss_key):spawn_creature(5,ground(23,-19),true)

func make_tree(pos:Vector3,s:float):
	if region in [0,3] and g.nature(root,"Tree_Fruit" if region_random.randf()<.24 else "Tree",pos,.47*s,region_random.randf()*TAU,REGION_COLORS[region].lightened(.18)):
		return
	var trunk=Color("#785b48")
	var leaf=REGION_COLORS[region].lightened(.15)
	g.tube(root,pos+Vector3(0,.85*s,0),.11*s,.23*s,1.7*s,trunk)
	if region==2:
		for j in range(3):g.tube(root,pos+Vector3(0,(1.1+j*.53)*s,0),0,(1.05-j*.18)*s,1.4*s,Color("#d6e8eb") if j%2==0 else Color("#7498a3"))
	elif region==3:
		for j in range(5):
			var a=j*TAU/5
			var frond=g.ball(root,pos+Vector3(cos(a)*.65*s,1.9*s,sin(a)*.65*s),Vector3(1.6,.24,.53)*s,Color("#4a995e"))
			frond.rotation.y=-a
	else:
		for p in [Vector3(0,1.9,0),Vector3(.42,1.65,.18),Vector3(-.46,1.58,-.12)]:
			g.ball(root,pos+p*s,Vector3(1.32,1.3,1.2)*s,leaf)

func resource_key(id:int)->String:return str(region)+":"+str(g.village_day)+":"+str(id)

func spawn_resource(id:int,typ:int,p:Vector3):
	if taken.has(resource_key(id)):return
	var n=Node3D.new();root.add_child(n);n.position=p
	var c=ACCENT[region]
	match typ:
		0:
			g.tube(n,Vector3(0,.55,0),.16,.25,1.1,Color("#8e654e"))
			g.ball(n,Vector3(0,1.30,0),Vector3(1.4,1.3,1.35),Color("#66b17a"))
		1:
			g.ball(n,Vector3(0,.30,0),Vector3(1.1,.66,.85),Color("#79828d"))
			for x in [-.24,.24]:g.tube(n,Vector3(x,.78,0),0,.23,.84,c,1.25)
		2:
			for j in range(3):
				g.tube(n,Vector3(j*.26-.25,.27,0),.035,.06,.54,Color("#60a767"))
				g.ball(n,Vector3(j*.26-.25,.62,0),Vector3(.31,.26,.31),c,1.2)
		3:
			g.ball(n,Vector3(0,.2,0),Vector3(.65,.28,.55),Color("#83d7ef"),.65)
			g.tube(n,Vector3(.25,.66,0),.025,.035,1.30,Color("#b58a60"))
		4:
			g.box(n,Vector3(0,.30,0),Vector3(.94,.60,.64),Color("#93654c"))
			g.box(n,Vector3(0,.64,0),Vector3(1.0,.17,.70),c,.8)
			g.box(n,Vector3(0,.40,.35),Vector3(.24,.20,.09),Color("#ffe298"),1.4)
		5:
			g.ball(n,Vector3(0,.46,0),Vector3(.90,.67,1.0),c.darkened(.13))
			g.ball(n,Vector3(0,.85,.36),Vector3(.67,.64,.62),c)
			for x in [-.19,.19]:
				g.tube(n,Vector3(x,1.25,.34),0,.14,.37,c.darkened(.15))
				g.ball(n,Vector3(x,.90,.65),Vector3(.09,.13,.08),Color("#393244"))
		6:
			g.tube(n,Vector3(0,.48,0),.34,.42,.96,Color("#756883"))
			g.ball(n,Vector3(0,1.15,0),Vector3(.45,.50,.40),c,1.6)
	g.make_label(n,RESOURCE_NAMES[typ]+(" "+str(id-39) if id>=40 else ""),Vector3(0,1.8,0),Color("#fff4cf"),25)
	resources.append({"id":id,"type":typ,"node":n})

func spawn_creature(id:int,pos:Vector3,boss:bool):
	var n=Node3D.new();root.add_child(n);n.position=pos
	var body=Node3D.new();n.add_child(body)
	var c=ACCENT[region].darkened(.12)
	var scale1=1.75 if boss else .95
	g.ball(body,Vector3(0,.48,0),Vector3(1.00,.90,.95),c,.28)
	for x in [-.27,.27]:
		g.ball(body,Vector3(x,.27,.34),Vector3(.35,.31,.40),c.darkened(.20))
		g.tube(body,Vector3(x,.98,0),0,.15,.4,c.lightened(.12),.7)
		g.ball(body,Vector3(x*.66,.58,.44),Vector3(.13,.17,.11),Color("#ffe7b3"),1.3)
	if boss:
		for a in range(5):g.tube(body,Vector3(cos(a*TAU/5)*.44,1.2,sin(a*TAU/5)*.44),0,.20,.7,c,1.7)
	body.scale=Vector3.ONE*scale1
	var h=60+region*35+mini(g.level,100)*2
	if boss:h*=3
	g.make_label(n,("GUARDIAN " if boss else "")+["Forest Sprite","Crystal Imp","Frost Wisp","Lagoon Slime","Rune Golem","Astral Spirit"][region],Vector3(0,1.8*scale1,0),Color("#ffdda6"),29)
	var bar=g.make_label(n,"HP %d/%d"%[h,h],Vector3(0,1.5*scale1,0),Color("#8effae"),26)
	creatures.append({"id":id,"node":n,"model":body,"hp":h,"max":h,"boss":boss,"bar":bar,"hit":0.0,"home":pos})

func rotate_camera():
	camera_angle+=PI/4
	g.camera_free=false

func camera_tick(delta:float):
	if not is_instance_valid(g.camera):return
	var blend=1.0-exp(-delta*7)
	var focus=g.free_focus if g.camera_free else g.player.position+Vector3(0,1.0,0)+(Vector3(sin(g.body.rotation.y),0,cos(g.body.rotation.y))*.75 if g.moving else Vector3.ZERO)
	g.camera_focus=g.camera_focus.lerp(focus,1.0-exp(-delta*5.0))
	var offset=Vector3(16,15,23).rotated(Vector3.UP,camera_angle)
	g.camera.position=g.camera.position.lerp(g.camera_focus+offset,blend)
	g.camera.look_at(g.camera_focus)
	g.camera.size=lerpf(g.camera.size,g.base_camera_size/g.zoom_factor,blend)

func ray_ground(pos:Vector2)->Vector3:
	var a=g.camera.project_ray_origin(pos)
	var d=g.camera.project_ray_normal(pos)
	for i in range(150):
		var p=a+d*(i*.6)
		if p.y<=walk_height(p.x,p.z):
			return Vector3(clampf(p.x,-29,29),walk_height(p.x,p.z),clampf(p.z,-29,29))
	return g.player.position

func pan(previous:Vector2,current:Vector2):
	if not g.camera_free:g.free_focus=g.camera_focus;g.camera_free=true
	var shift=ray_ground(previous)-ray_ground(current)
	g.free_focus=ground(clampf(g.free_focus.x+shift.x,-30,30),clampf(g.free_focus.z+shift.z,-30,30))

func drag(previous:Vector2,current:Vector2):
	if g.drag_player:
		var dv=ray_ground(current)-ray_ground(previous)
		dv.y=0
		if dv.length()>.04:move_to(g.player.position+dv.normalized()*3,"walk",-1)
	else:pan(previous,current)

func tap(pos:Vector2):
	if pos.distance_to(g.camera.unproject_position(portal.position+Vector3(0,1.4,0)))<58:
		go_home();return
	var closest=999.0;var chosen=-1;var kind=""
	for i in range(creatures.size()):
		var c=creatures[i]
		var d=pos.distance_to(g.camera.unproject_position(c.node.position+Vector3(0,.8,0)))
		if d<47 and d<closest:closest=d;chosen=i;kind="fight"
	for i in range(resources.size()):
		var r=resources[i]
		var d=pos.distance_to(g.camera.unproject_position(r.node.position+Vector3(0,.45,0)))
		if d<45 and d<closest:closest=d;chosen=i;kind="gather"
	if kind=="fight":move_to(creatures[chosen].node.position,kind,chosen)
	elif kind=="gather":move_to(resources[chosen].node.position,kind,chosen)
	else:move_to(ray_ground(pos),"walk",-1)

func move_to(p:Vector3,kind:String,id:int):
	var a=safe_cell(g.player.position.x,g.player.position.z)
	var b=safe_cell(p.x,p.z)
	path.assign(nav.get_id_path(a,b,true))
	if path.is_empty():g.say("Jalur terhalang. Cari jembatan!");return
	if path.size()>1:path.pop_front()
	destination=ground(b.x,b.y)
	task=kind;index=id
	g.action="enemy" if kind=="fight" else "walk"
	g.moving=true;g.play_anim("Running_A")

func gather(i:int):
	if i<0 or i>=resources.size():return
	var r=resources[i]
	var typ=int(r.type)
	if g.stamina<4:g.say("Energi rendah. Kemah atau pulang.");return
	if typ==5 and supplies.food<1:g.say("Butuh 1 bekal untuk menjinakkan.");return
	if typ==5 and mounts.has(region%3) and g.animals.size()>=18:g.say("Kandang penuh.");return
	if typ==6 and int(r.id)>=40 and int(r.id)-40!=rune_progress:
		g.say("Urutan rune: "+str(rune_progress+1)+" dahulu.");return
	taken[resource_key(int(r.id))]=true
	r.node.queue_free();resources.remove_at(i)
	g.stamina=maxf(0,g.stamina-3)
	match typ:
		0:supplies.wood+=3;g.say("Kayu +3")
		1:supplies.ore+=2;g.crystals+=1;g.say("Bijih +2 • Kristal +1")
		2:
			var name_id=5+region*5+region_random.randi_range(0,4)
			name_id=mini(39,name_id)
			if not seeds.has(name_id):seeds.append(name_id)
			g.say("Benih ditemukan: "+g.SEEDS[name_id]+" • terbuka di katalog")
		3:
			var fish_name=g.FISH_NAMES[30+(region%4)*2+region_random.randi_range(0,1)]
			g.fish+=1;g.fish_collection[fish_name]=int(g.fish_collection.get(fish_name,0))+1;g.coins+=15
			g.say("Ikan sungai: "+fish_name)
		4:g.coins+=45+region*20;g.crystals+=2;g.say("Peti rahasia ditemukan!")
		5:
			supplies.food-=1
			var m=region%3
			if not mounts.has(m):mounts.append(m);g.say(MOUNTS[m]+" berhasil dijinakkan!")
			else:
				if g.animals.size()>=18:g.say("Kandang penuh.");return
				g.adopt_animal(9+region,0)
				# Adoption creates a farm node during exploration; keep it hidden until return.
				var animal=g.animals[-1].node
				if animal.visible:hidden.append(animal);animal.hide()
				g.say("Hewan liar dibawa pulang.")
		6:
			supplies.relic+=1
			if int(r.id)>=40:
				rune_progress+=1
				if rune_progress==3:g.coins+=150;supplies.relic+=2;g.say("Teka-teki rune selesai!")
				else:g.say("Rune "+str(rune_progress)+"/3 aktif.")
			else:g.say("Artefak +1")
	g.award(8+region*2);g.chime();burst(g.player.position+Vector3(0,1,0),ACCENT[region]);g.save_game()

func burst(pos:Vector3,c:Color):
	for j in range(7):
		var n=g.ball(root,pos,Vector3(.11,.11,.11),c,2)
		effects.append({"node":n,"left":.55,"vel":Vector3(region_random.randf_range(-1.8,1.8),region_random.randf_range(.8,2.3),region_random.randf_range(-1.8,1.8))})

func attack_creature(i:int):
	if i<0 or i>=creatures.size():return
	var c=creatures[i]
	var dmg=g.WEAPON_DAMAGE[g.weapon_index]+int(g.weapon_levels[g.weapon_index])*5+g.combat_skill*3
	if g.weapon_element>0:dmg+=6
	if region_random.randf()<g.crit_chance:dmg*=2
	c.hp-=dmg
	c.bar.text="HP %d/%d"%[maxi(0,c.hp),c.max]
	c.bar.modulate=Color("#ffae9a") if c.hp<c.max*.4 else Color("#8dffae")
	g.attack_cooldown=g.WEAPON_SPEED[g.weapon_index]
	g.stamina=maxf(0,g.stamina-1)
	g.play_anim("1H_Melee_Attack_Chop");g.play_sfx(g.attack_sound)
	burst(c.node.position+Vector3(0,.8,0),g.weapon_color())
	if c.hp<=0:
		g.kills+=1;g.coins+=25+region*15+(120 if c.boss else 0)
		g.award(18+region*4+(40 if c.boss else 0));g.play_sfx(g.death_sound)
		if c.boss:
			boss_done[str(region)+":"+str(g.village_day)]=true
			supplies.relic+=3;g.crystals+=4
			if region<5 and not discovered.has(region+1):discovered.append(region+1)
			g.say("GUARDIAN kalah! Wilayah berikutnya terbuka.")
		else:g.say("Monster kalah • loot diterima")
		c.node.queue_free();creatures.remove_at(i);task="";index=-1;g.moving=false;g.action="";g.save_game()

func tick(delta:float):
	if g.pause_game:
		g.update_portrait(delta);return
	g.clock+=delta
	world_time+=delta;adventure_timer+=delta
	g.attack_cooldown=maxf(0,g.attack_cooldown-delta)
	g.update_portrait(delta);g.update_village_audio(delta)
	# Crop growth, queued production and the village calendar keep running offscreen.
	g.day_elapsed+=delta
	if g.day_elapsed>=180:g.next_village_day()
	for p in g.plots:
		if p.seed>=0 and p.water:
			p.age=minf(g.GROW[p.seed],p.age+delta*(1+g.tool_grade*.1+g.farm_skill*.06))
			if is_instance_valid(p.plant):p.plant.scale=Vector3.ONE*maxf(.18,p.age/g.GROW[p.seed])
	for j in range(g.production.size()-1,-1,-1):
		var job=g.production[j];job.left-=delta
		if job.left<=0:g.goods_stock[int(job.id)]+=int(job.qty);g.production.remove_at(j)
	var daylight=(sin(g.clock*.035-.9)+1)*.5
	g.sun.light_energy=.35+daylight*2.0
	g.sun.light_color=ACCENT[region].lerp(Color("#fff1cc"),.72)
	g.moon.light_energy=.45+(1-daylight)*.9
	g.env.background_color=Color("#1c2e49").lerp(REGION_COLORS[region],daylight*.55)
	g.env.ambient_light_energy=.47+daylight*.3
	g.env.fog_enabled=g.quality>=2
	g.env.fog_density=.008 if region in [1,2,5] else .003
	for f in river_fx:
		f[0].position=f[1]+Vector3(sin(world_time*3+f[2])*.35,absf(sin(world_time*4+f[2]))*.2,cos(world_time*2+f[2])*.28)
	for j in range(effects.size()-1,-1,-1):
		var e=effects[j];e.left-=delta
		if e.left<=0:e.node.queue_free();effects.remove_at(j)
		else:e.node.position+=e.vel*delta
	for c in creatures:
		c.hit=maxf(0,c.hit-delta)
		var dist=Vector2(c.node.position.x-g.player.position.x,c.node.position.z-g.player.position.z).length()
		if dist<4.5 and dist>1.3:
			var goal=Vector3(g.player.position.x,c.node.position.y,g.player.position.z)
			var n=c.node.position.move_toward(goal,delta*.72)
			if not is_water(n.x,n.z) or bridge_at(n.z):
				c.model.rotation.y=atan2(goal.x-n.x,goal.z-n.z)
				c.node.position=ground(n.x,n.z)
		c.model.position.y=absf(sin(world_time*4+c.id))*.14
		if dist<1.6 and c.hit<=0:
			c.hit=2.0;g.hp=maxf(0,g.hp-(5+region*2+(5 if c.boss else 0)))
			g.set_mood("surprise",.7)
			if g.hp<=0:
				g.hp=50;g.coins=maxi(0,g.coins-10);go_home();g.say("Pingsan di petualangan, kembali ke kebun.");return
	if g.moving:
		var follow=destination
		if task=="fight" and index>=0 and index<creatures.size():
			var c=creatures[index]
			if g.player.position.distance_to(c.node.position)<=float(g.WEAPON_RANGE[g.weapon_index])+0.65:
				g.body.rotation.y=lerp_angle(g.body.rotation.y,atan2(c.node.position.x-g.player.position.x,c.node.position.z-g.player.position.z),1.0-exp(-delta*14.0))
				if g.attack_cooldown<=0:attack_creature(index)
				path.clear()
				g.stop_stride(.65 if is_instance_valid(mount_model) else 0.0)
				follow=g.player.position
			elif path.is_empty():move_to(c.node.position,"fight",index)
		if not path.is_empty():
			var q=path[0]
			follow=ground(q.x,q.y)
			if Vector2(g.player.position.x-follow.x,g.player.position.z-follow.z).length()<.26:path.pop_front()
			var v=Vector3(follow.x-g.player.position.x,0,follow.z-g.player.position.z)
			if v.length()>.05:
				var speed=3.9+g.tool_grade*.12+(2.8 if is_instance_valid(mount_model) else 0.0)
				var next=g.player.position+v.normalized()*minf(v.length(),g.stride(v,delta,speed,.65 if is_instance_valid(mount_model) else 0.0)*delta)
				g.player.position=ground(next.x,next.z)
				if is_instance_valid(mount_model):mount_model.rotation.y=g.body.rotation.y
		elif task!="fight":
			g.moving=false;g.action="";g.play_anim("Idle")
			if task=="gather":gather(index)
			task="";index=-1
	else:
		g.stop_stride(.65 if is_instance_valid(mount_model) else 0.0)
		if g.ai:explorer_ai()
	if is_instance_valid(mount_model):mount_model.position.y=sin(world_time*6)*.055
	map_timer+=delta
	if map_timer>.55:
		map_timer=0;update_map()
	g.save_clock+=delta
	if g.save_clock>=12:g.save_clock=0;g.save_game()
	g.update_hud()
	g.objective.text=REGION_NAMES[region]+" • Kayu %d | Bijih %d | Artefak %d"%[supplies.wood,supplies.ore,supplies.relic]

func update_map():
	if not active():return
	var cell=Vector2i(roundi(g.player.position.x/8.0),roundi(g.player.position.z/8.0))
	var key=str(region)
	var cells=seen.get(key,[])
	for a in range(-1,2):
		for b in range(-1,2):
			var id=str(cell.x+a)+":"+str(cell.y+b)
			if not cells.has(id):cells.append(id)
	seen[key]=cells
	var im=Image.create(64,64,false,Image.FORMAT_RGBA8)
	for x in range(64):
		for z in range(64):
			var wx=x-32;var wz=z-32
			var ck=str(roundi(wx/8.0))+":"+str(roundi(wz/8.0))
			var c=Color("#152334")
			if cells.has(ck):
				c=surface_color(wx,wz,height_at(wx,wz))
				if is_water(wx,wz):c=Color("#4ab1d6")
				if is_water(wx,wz) and bridge_at(wz):c=Color("#e6ae6a")
			im.set_pixel(x,z,c)
	for p in [Vector2i(7,57)]:
		im.fill_rect(Rect2i(p-Vector2i(1,1),Vector2i(3,3)),Color("#e5a2ff"))
	for r in resources:
		var p=Vector2i(roundi(r.node.position.x)+32,roundi(r.node.position.z)+32)
		var ck=str(roundi(r.node.position.x/8.0))+":"+str(roundi(r.node.position.z/8.0))
		if cells.has(ck):im.set_pixel(p.x,p.y,Color("#ffe19b"))
	var player_cell=Vector2i(clampi(roundi(g.player.position.x)+32,1,62),clampi(roundi(g.player.position.z)+32,1,62))
	im.fill_rect(Rect2i(player_cell-Vector2i(1,1),Vector2i(3,3)),Color.WHITE)
	if mini_tex==null:mini_tex=ImageTexture.create_from_image(im);mini.texture=mini_tex
	else:mini_tex.update(im)
	mini_label.text="● Kamu  ◆ Portal\nJelajah %d%%"%mini(100,int(cells.size()*100.0/81))

func show_pack():
	g.open_menu("TAS PETUALANGAN")
	var l=Label.new();l.text="Kayu %d • Bijih %d • Artefak %d\nBekal %d • Benih ditemukan %d\nPerjalanan %d"%[supplies.wood,supplies.ore,supplies.relic,supplies.food,seeds.size(),total_trips]
	g.menu.add_child(l)
	g.button(g.menu,"Masak 2 bekal • 1 hasil panen",func():cook();show_pack())
	g.button(g.menu,"Beli 3 bekal • 20 koin",func():buy_food();show_pack())
	g.button(g.menu,"Tukar 3 bijih → 2 kristal",func():trade_ore();show_pack())
	g.button(g.menu,"Tukar 5 kayu → 40 koin",func():sell_wood();show_pack())
	g.button(g.menu,"Tukar 3 artefak → 1 level senjata",func():forge_relic();show_pack())
	if active():g.button(g.menu,"Kemah • 1 bekal + 1 kayu",func():camp();show_pack())
	g.button(g.menu,"Kembali",g.close_menu)

func cook():
	for i in range(g.inventory.size()):
		if g.inventory[i]>0:g.inventory[i]-=1;supplies.food+=2;g.save_game();g.say("Bekal dimasak");return
	g.say("Butuh hasil panen dari kebun")
func buy_food():
	if g.coins<20:g.say("Koin kurang");return
	g.coins-=20;supplies.food+=3;g.save_game()
func trade_ore():
	if supplies.ore<3:g.say("Bijih kurang");return
	supplies.ore-=3;g.crystals+=2;g.save_game()
func sell_wood():
	if supplies.wood<5:g.say("Kayu kurang");return
	supplies.wood-=5;g.coins+=40;g.save_game()
func forge_relic():
	if supplies.relic<3:g.say("Artefak kurang");return
	if g.weapon_levels[g.weapon_index]>=15:g.say("Senjata sudah maksimal");return
	supplies.relic-=3;g.weapon_levels[g.weapon_index]+=1;g.make_weapon();g.save_game()
func camp():
	if not active():return
	if supplies.food<1 or supplies.wood<1:g.say("Butuh 1 bekal dan 1 kayu.");return
	supplies.food-=1;supplies.wood-=1;g.hp=minf(100,g.hp+45);g.stamina=minf(100,g.stamina+60)
	g.say("Beristirahat di kemah • HP dan energi pulih");g.chime();g.save_game()

func show_mounts():
	g.open_menu("TUNGGANGAN")
	for i in range(3):
		g.button(g.menu,MOUNTS[i]+(" ✓" if mount==i else (" • Milikmu" if mounts.has(i) else " • Jinakkan di alam")),func():select_mount(i);show_mounts())
	g.button(g.menu,"Turun dari tunggangan",func():mount=-1;refresh_mount();g.save_game();show_mounts())
	g.button(g.menu,"Kembali",g.close_menu)
func select_mount(i:int):
	if not mounts.has(i):g.say("Cari hewan liar di wilayah jelajah");return
	mount=i;refresh_mount();g.save_game()
func refresh_mount():
	if is_instance_valid(mount_model):mount_model.queue_free();mount_model=null
	if not active() or mount<0 or not mounts.has(mount):return
	mount_model=Node3D.new();g.player.add_child(mount_model)
	var c=[Color("#87c7ac"),Color("#d3ae80"),Color("#e1a0c1")][mount]
	g.ball(mount_model,Vector3(0,.32,-.05),Vector3(.88,.63,1.2),c)
	g.ball(mount_model,Vector3(0,.61,.55),Vector3(.65,.60,.63),c)
	for x in [-.29,.29]:
		for z in [-.35,.30]:g.ball(mount_model,Vector3(x,.13,z),Vector3(.25,.29,.26),c.darkened(.16))
		g.ball(mount_model,Vector3(x*.62,.67,.81),Vector3(.10,.12,.07),Color("#393747"))
		if mount==0:
			var wing=g.ball(mount_model,Vector3(x*1.65,.55,-.13),Vector3(.65,.16,.48),Color("#b9e5f0"),.2);wing.rotation.z=x
		else:g.tube(mount_model,Vector3(x,.96,.52),0,.11,.35,c.darkened(.18))
	g.ball(mount_model,Vector3(0,.35,-.78),Vector3(.32,.32,.65),c)

func explorer_ai():
	if g.hp<32 or g.stamina<14 or adventure_timer>120:
		if g.hp<45 and supplies.food>0 and supplies.wood>0 and adventure_timer<100:camp()
		else:go_home()
		return
	var best=-1;var score=9999.0
	for i in range(resources.size()):
		var r=resources[i]
		if r.type==5 and supplies.food<1:continue
		if r.type==6 and r.id>=40 and r.id-40!=rune_progress:continue
		var d=g.player.position.distance_to(r.node.position)
		if d<score:score=d;best=i
	if best>=0:move_to(resources[best].node.position,"gather",best);return
	if g.hp>75 and creatures.size()>0 and g.weapon_levels[g.weapon_index]>=2:
		move_to(creatures[0].node.position,"fight",0);return
	go_home()

func maybe_depart()->bool:
	if active() or not g.ai or g.ai_mode not in [7,8]:return false
	# A dedicated interval avoids abandoning the main farm continuously.
	if g.clock-home_particle_clock<110:return false
	home_particle_clock=g.clock
	if g.stamina<60 or g.hp<65:return false
	travel(int(discovered[region_random.randi_range(0,discovered.size()-1)]))
	return true
