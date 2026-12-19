extends Node

const CROSSOVER = preload("res://crossover.gd")
const MONSTERS = preload("res://monsters.gd")
const WATER_Y=-0.18

# Region streaming: build one original heightfield scene at a time. Farm data/nodes remain intact.
const REGION_NAMES=["Whispering Forest","Crystal Cavern","Frozen Highlands","Mystic Island","Forgotten Ruins","Celestial Kingdom"]
const REGION_DESC=["Hutan perbukitan, sungai dan air terjun","Lembah kristal dengan lorong batu","Puncak bersalju dan sungai es","Pantai, laguna dan pohon tropis","Reruntuhan kuno dan teka-teki rune","Dataran tinggi bercahaya dan guardian"]
const REGION_COLORS=[Color("#477d59"),Color("#514b78"),Color("#afcbd9"),Color("#69ad84"),Color("#a08b62"),Color("#8a91bd")]
const ACCENT=[Color("#b7ffab"),Color("#c18cff"),Color("#b5eaff"),Color("#ffe09a"),Color("#ffc890"),Color("#f4aaff")]
const RESOURCE_NAMES=["Kayu","Bijih","Benih liar","Ikan sungai","Peti","Hewan liar","Rune"]
const MOUNTS=["Baby Dragon","Mystic Deer","Spirit Fox"]
const LIMIT=30.0
var g
var dungeon
var region=-1
var root: Node3D
var nav=AStarGrid2D.new()
var hidden: Array=[]
var encounter_timer:float=32.0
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
var fall_material: ShaderMaterial
var terrain_noise: FastNoiseLite
var noise_region=-99
var portal: Node3D
var world_time=0.0
var ai_departed=false
var combat_panel: PanelContainer
var combat_status: Label
var spawn_timer: float=0.0
var next_enemy_id: int=100
var wave: int=1
var expedition_kills: int=0
var dodge_timer: float=0.0
var invincible: float=0.0
var burst_timer: float=0.0
var heal_timer: float=0.0
var hit_lock: float=0.0
var fight_rng=RandomNumberGenerator.new()
const ENEMY_NAMES=["Rage Rooster","Demon Goat","Crimson Boar","Thunder Wolf","Stone Colossus","Inferno Slime","Venom Spider","Rogue Bee","Frost Wraith","Void Hornet","Dire Ram","Ember Drake","Mushnub","Penjaga Tulang","Pemburu Tulang","Kalajengking Bara","Mimic Peti"]


var side_scroll: ScrollContainer

func setup(game,old:Dictionary):
	g=game
	dungeon=load("res://dungeon.gd").new();dungeon.setup(self,g,old.get("dungeon",{}))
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
	side_scroll=g.make_side_scroll(g.hud_root,side)
	side_scroll.hide()
	side.add_theme_constant_override("separation",3)
	g.button(side,"PETA DUNIA",show_map)
	g.button(side,"DUNGEON",dungeon.show_menu)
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
	combat_panel=PanelContainer.new()
	combat_panel.position=Vector2(20,620)
	combat_panel.custom_minimum_size=Vector2(770,70)
	combat_panel.add_theme_stylebox_override("panel",g.style(Color("#172b3bec")))
	g.hud_root.add_child(combat_panel)
	combat_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	combat_panel.offset_left=20
	combat_panel.offset_right=790
	combat_panel.offset_top=-100
	combat_panel.offset_bottom=-30
	var row=HBoxContainer.new();combat_panel.add_child(row)
	combat_status=Label.new();combat_status.custom_minimum_size=Vector2(180,0);row.add_child(combat_status)
	g.button(row,"⚔ SERANG",attack_nearest)
	g.button(row,"✦ LEDAKAN",power_burst)
	g.button(row,"➜ HINDAR",dodge)
	g.button(row,"♥ PULIH",heal)
	combat_panel.hide()
	fight_rng.randomize()

func data()->Dictionary:
	return {"discovered":discovered,"seeds":seeds,"supplies":supplies,"mounts":mounts,"mount":mount,"seen":seen,"taken":taken,"boss_done":boss_done,"trips":total_trips,"dungeon":dungeon.data()}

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
	g.button(g.menu,"THE FORGOTTEN DEPTHS",dungeon.show_menu)
	g.button(g.menu,"Pulang ke kebun",go_home)
	g.button(g.menu,"Tas petualangan",show_pack)
	g.button(g.menu,"Kembali",g.close_menu)

func travel(i:int,underground:bool=false):
	if i<0 or i>=6:return
	if not underground and not discovered.has(i) and i>int(g.level/7):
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
			if n is Node3D and n!=g.player and n!=g.camera and n!=g.sun and n!=g.moon and n!=g.dragon and n.visible:
				hidden.append(n);n.hide()
		g.farm_right.hide();g.farm_footer.hide()
		side.show();bottom.show()
		g.end_build()
	region=i
	encounter_timer=32.0;spawn_timer=4.0;next_enemy_id=100;wave=1;expedition_kills=0
	dodge_timer=0;burst_timer=0;heal_timer=0;invincible=0;hit_lock=0
	if not underground and not discovered.has(i):discovered.append(i)
	total_trips+=1
	root=Node3D.new();g.add_child(root)
	root.name="ExpeditionRegion"
	region_random.seed=9000+region*919
	rune_progress=0
	for j in range(3):
		if taken.has(resource_key(40+j)):rune_progress+=1
	if underground:dungeon.build()
	else:
		build_terrain()
		build_navigation()
		build_scenery()
		g.player.position=Vector3(-23,walk_height(-23,24),24)
	destination=g.player.position
	g.moving=false;g.action="";g.target=-1;g.waypoints.clear();path.clear()
	task="";index=-1;adventure_timer=0
	g.camera_free=false;camera_angle=0.0
	g.set_zoom(1.65)
	g.camera_focus=g.player.position+Vector3(0,.8,0)
	g.play_anim("Idle")
	if not underground:refresh_mount()
	update_map()
	g.apply_hud_folds()
	g.say(dungeon.label() if underground else REGION_NAMES[i]+" • Tap monster atau tekan SERANG!")
	g.save_game()

func clear_region():
	dungeon.reset()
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
	if is_instance_valid(g.dragon):g.dragon.position=return_point+Vector3(1,.4,0)
	g.destination=return_point
	g.moving=false;g.action="";g.target=-1
	g.camera_origin=old_camera_origin
	g.camera_free=old_free;g.free_focus=old_focus
	g.set_zoom(old_zoom)
	g.farm_right.show();g.farm_footer.show();side.hide();bottom.hide()
	g.apply_hud_folds()
	g.play_anim("Idle")
	home_cooldown=0
	home_particle_clock=g.clock
	g.say("Pulang ke kebun! Hasil jelajah tersimpan.")
	g.save_game()

func river_x(z:float)->float:return 2.5*sin(z*.17)+2.0*sin(z*.075+region*.7)
func river_width(z:float)->float:return 2.7+.55*sin(z*.14+region)
func bridge_at(z:float)->bool:return not dungeon.active and (absf(z-9)<2.15 or absf(z+13)<2.15)
func is_water(x:float,z:float)->bool:return not dungeon.walkable(x,z) if dungeon.active else absf(x-river_x(z))<river_width(z)*.75
func height_at(x:float,z:float)->float:
	if dungeon.active:return 0.0
	var raw=1.10+sin(x*.15+region)*.85+cos(z*.18+region*.8)*.75+sin((x+z)*.21)*.52
	raw+=3.6*exp(-((x+20)*(x+20)+(z+18)*(z+18))/140.0)
	raw+=3.0*exp(-((x-21)*(x-21)+(z-20)*(z-20))/165.0)
	if region==2 or region==5:raw+=2.1*exp(-((x-20)*(x-20)+(z+21)*(z+21))/150.0)
	if region==3:raw*=.65
	if terrain_noise==null or noise_region!=region:setup_noise()
	var camp_flat=smoothstep(4.0,11.0,Vector2(x+22.0,z-23.0).length())
	raw+=terrain_noise.get_noise_2d(x,z)*.85*camp_flat
	var river_dist=absf(x-river_x(z))
	var blend=smoothstep(river_width(z)*.45,river_width(z)+2.7,river_dist)
	return lerpf(-.85,maxf(.1,raw),blend)

func walk_height(x:float,z:float)->float:
	var dist=absf(x-river_x(z))
	if bridge_at(z) and dist<river_width(z)+1.1:return maxf(height_at(x,z),.43)
	return height_at(x,z)

func setup_noise():
	terrain_noise=FastNoiseLite.new()
	terrain_noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	terrain_noise.seed=1337+region*71
	terrain_noise.frequency=.05
	terrain_noise.fractal_type=FastNoiseLite.FRACTAL_FBM
	terrain_noise.fractal_octaves=4
	terrain_noise.fractal_lacunarity=2.2
	terrain_noise.fractal_gain=.5
	noise_region=region

func surface_color(x:float,z:float,h:float)->Color:
	var col=REGION_COLORS[region]
	var variation=sin(x*.53+z*.21)*.045+sin(z*.68-x*.13)*.03
	var dist=absf(x-river_x(z))
	var sand=Color("#b7a88a") if region!=2 else Color("#c8e7ed")
	if region==3 and (absf(x)>26 or absf(z)>26):col=Color("#d0bd8b")
	elif h>3.5:col=col.lerp(Color("#9da6a1") if region!=2 else Color("#f5faff"),.5)
	elif h<.9 and region!=2:col=col.lerp(col.darkened(.18),clampf((.9-h)/.9,0.0,1.0)*.6)
	# smooth beach band instead of a hard edge along the river
	var beach=smoothstep(river_width(z)+1.7,river_width(z)+.5,dist)
	col=col.lerp(sand,beach)
	var wet=clampf(1.0-(h-WATER_Y)/.5,0.0,1.0)
	col=col.lightened(variation) if variation>0 else col.darkened(-variation)
	return Color(col.r,col.g,col.b,wet)

func build_terrain():
	var step:float=.5 if g.quality>=2 else .8
	var n:int=int(ceil(64.0/step))
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n+1):
		for j in range(n+1):
			var x:float=-32.0+i*step
			var z:float=-32.0+j*step
			var h:float=height_at(x,z)
			st.set_color(surface_color(x,z,h))
			st.add_vertex(Vector3(x,h,z))
	for i in range(n):
		for j in range(n):
			var a:int=i*(n+1)+j
			var b:int=a+1
			var c2:int=a+(n+1)
			var d:int=c2+1
			st.add_index(a);st.add_index(c2);st.add_index(b)
			st.add_index(c2);st.add_index(d);st.add_index(b)
	st.generate_normals()
	var land=MeshInstance3D.new()
	land.mesh=st.commit()
	land.name="Terrain"
	var tm=ShaderMaterial.new()
	tm.shader=load("res://assets/shaders/terrain.gdshader")
	tm.set_shader_parameter("rock_amount",.3 if region==2 else 1.0)
	land.material_override=tm
	root.add_child(land)
	# River surface: ribbon with depth stored in vertex colour (0 = shoreline, 1 = deep).
	var ws=SurfaceTool.new()
	ws.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols:int=12
	var zstep:float=.5
	var rows:int=int(64.0/zstep)
	for r in range(rows+1):
		var z:float=-32.0+r*zstep
		var cx:float=river_x(z)
		var w:float=river_width(z)*1.32
		for k in range(cols+1):
			var x:float=cx+lerpf(-w,w,float(k)/cols)
			var depth:float=clampf((WATER_Y-height_at(x,z))/.7,0.0,1.0)
			ws.set_color(Color(depth,0,0,1))
			ws.set_uv(Vector2(float(k)/cols,z*.1))
			ws.add_vertex(Vector3(x,WATER_Y,z))
	for r in range(rows):
		for k in range(cols):
			var a:int=r*(cols+1)+k
			var b:int=a+1
			var c2:int=a+(cols+1)
			var d:int=c2+1
			ws.add_index(a);ws.add_index(c2);ws.add_index(b)
			ws.add_index(c2);ws.add_index(d);ws.add_index(b)
	ws.generate_normals()
	var water=MeshInstance3D.new();water.mesh=ws.commit()
	water.name="River"
	water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	river_material=ShaderMaterial.new()
	river_material.shader=load("res://assets/shaders/water.gdshader")
	match region:
		1:
			river_material.set_shader_parameter("shallow_color",Color("#4d7fb0"))
			river_material.set_shader_parameter("deep_color",Color("#1a1f5a"))
		2:
			river_material.set_shader_parameter("shallow_color",Color("#9fd8e6"))
			river_material.set_shader_parameter("deep_color",Color("#1f5f86"))
		3:
			river_material.set_shader_parameter("shallow_color",Color("#3fd0c4"))
			river_material.set_shader_parameter("deep_color",Color("#07526e"))
		4:
			river_material.set_shader_parameter("shallow_color",Color("#6f9a70"))
			river_material.set_shader_parameter("deep_color",Color("#143a3a"))
		5:
			river_material.set_shader_parameter("shallow_color",Color("#a5a8e8"))
			river_material.set_shader_parameter("deep_color",Color("#3a2f86"))
	water.material_override=river_material
	root.add_child(water)
	fall_material=ShaderMaterial.new()
	fall_material.shader=load("res://assets/shaders/waterfall.gdshader")
	for z in [9.0,-13.0]:
		var center=river_x(z)
		for i in range(12):
			var x=center-5.4+i*.98
			var h=maxf(.43,height_at(x,z)+.08)
			var plank=g.box(root,Vector3(x,h,z),Vector3(1.0,.2,3.3),Color("#b7895b").lightened(region_random.randf_range(-.08,.08)))
			plank.rotation.y=region_random.randf_range(-.015,.015)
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
	falls.material_override=fall_material
	falls.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.ball(root,Vector3(wx,.12,-28.7),Vector3(4.2,.5,1.7),Color("#eefcff"),.3)
	for j in range(26):
		var foam=g.ball(root,Vector3(wx+region_random.randf_range(-2.2,2.2),.1,-28.5+region_random.randf_range(-.7,.7)),Vector3(.34,.18,.34),Color("#e4fbff"),.6)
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
	return dungeon.centers[6] if dungeon.active else Vector2i(-23,24)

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
	# Independent CC0 foliage (Quaternius), placed away from the bridge approaches and portal.
	var foliage:int=150 if g.quality>=2 else 75
	for j in range(foliage):
		var z=region_random.randf_range(-28,28)
		var x=region_random.randf_range(-28,28)
		if absf(x-river_x(z))<4.4 or (x< -18 and z>19):continue
		var r:int=j%7
		var kind:String
		var sc:float
		if region in [1,2,4,5]:
			kind="Rock_1" if r<4 else "Rock_2"
			sc=region_random.randf_range(.11,.26)
		elif r==0:
			kind="Rock_2";sc=region_random.randf_range(.1,.2)
		elif r==1:
			kind="Bush";sc=region_random.randf_range(.14,.21)
		elif r==2:
			kind="Plant_Large";sc=region_random.randf_range(.16,.24)
		else:
			kind="Grass_"+str(1+j%3);sc=region_random.randf_range(.3,.46)
		g.nature(root,kind,ground(x,z),sc,region_random.randf()*TAU)
	# Reeds and tall grass hugging both banks, rocks scattered in the shallows.
	var reeds:int=70 if g.quality>=2 else 34
	for j in range(reeds):
		var z=region_random.randf_range(-27,27)
		if absf(z-9)<3.0 or absf(z+13)<3.0:continue
		var bank=river_x(z)+(-1 if j%2==0 else 1)*river_width(z)*region_random.randf_range(.98,1.5)
		g.nature(root,"Grass_"+str(1+j%3),Vector3(bank,height_at(bank,z),z),region_random.randf_range(.34,.52),region_random.randf()*TAU)
	for j in range(30):
		var z=region_random.randf_range(-27,27)
		if absf(z-9)<3.0 or absf(z+13)<3.0:continue
		var x=river_x(z)+region_random.randf_range(-1.0,1.0)*river_width(z)*1.15
		g.nature(root,"Rock_2" if j%2==0 else "Rock_1",Vector3(x,height_at(x,z)-.03,z),region_random.randf_range(.08,.2),region_random.randf()*TAU)
	# Wildflower patches.
	if not region in [1,2,4,5]:
		var palette=[Color("#ffd35e"),Color("#ff8fb8"),Color("#f4f4ff"),Color("#b79bff"),Color("#ff9a62")]
		for j in range(34 if g.quality>=2 else 14):
			var cz=region_random.randf_range(-27,27)
			var cx=region_random.randf_range(-27,27)
			if absf(cx-river_x(cz))<5.0 or (cx< -18 and cz>19):continue
			var pc=palette[j%palette.size()]
			for q in range(4):
				var fx=cx+region_random.randf_range(-.8,.8)
				var fz=cz+region_random.randf_range(-.8,.8)
				var fp=Vector3(fx,height_at(fx,fz),fz)
				g.tube(root,fp+Vector3(0,.16,0),.012,.02,.32,Color("#5d9c58"))
				g.ball(root,fp+Vector3(0,.35,0),Vector3(.15,.10,.15),pc,.25)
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
	# A small glowing grotto with a daily hidden treasure, distinct from the dungeon.
	var cave=Node3D.new();root.add_child(cave);cave.name="CrystalGrotto";cave.position=ground(-24,-24)
	for j in range(7):
		var angle:float=float(j)*PI/6.0
		g.ball(cave,Vector3(cos(angle)*1.65,sin(angle)*2.2+.65,0),Vector3(1.05,1.12,1.1),Color("#5c7182"))
	g.ball(cave,Vector3(0,1.15,-.35),Vector3(2.45,2.2,.26),Color("#293349"))
	for j in range(5):
		g.tube(cave,Vector3(-1.4+j*.7,.54,.62),0,.16,.92,theme,2.0)
	g.make_label(cave,"GUA KRISTAL",Vector3(0,3.6,0),theme,27)
	spawn_resource(73,4,ground(-24,-22))
	# Scattered bioluminescent plants and motes, bounded for mobile.
	if region in [0,2,3,5]:
		for j in range(14 if g.quality>=2 else 6):
			var z:float=region_random.randf_range(-25,20)
			var x:float=river_x(z)+(-1 if j%2==0 else 1)*region_random.randf_range(5.8,11.0)
			var pos:Vector3=ground(x,z)
			g.tube(root,pos+Vector3(0,.28,0),.045,.08,.56,Color("#7d9c8b"))
			g.ball(root,pos+Vector3(0,.59,0),Vector3(.45,.23,.45),theme,1.6)
			var mote=g.ball(root,pos+Vector3(.3,1.05,.3),Vector3.ONE*.095,theme,2.5)
			river_fx.append([mote,mote.position,j*.83])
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
	for j in range(10 if g.quality>=2 else 7):
		var c=safe_cell(region_random.randf_range(-25,26),region_random.randf_range(-25,18))
		spawn_creature(j,ground(c.x,c.y),false)
	var boss_key=str(region)+":"+str(g.village_day)
	if not boss_done.has(boss_key):spawn_creature(90,ground(23,-19),true)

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

func spawn_creature(id:int,pos:Vector3,boss:bool,forced:int=-1):
	var n=Node3D.new();root.add_child(n);n.position=pos
	var body=Node3D.new();n.add_child(body)
	var kind:int=clampi(forced,0,ENEMY_NAMES.size()-1) if forced>=0 else fight_rng.randi_range(0,ENEMY_NAMES.size()-1)
	var elite:bool=not boss and fight_rng.randf()<.22
	var c:Color=ACCENT[region].darkened(.36).lerp(Color("#833e55"),.25)
	var size:float=4.8 if boss else (3.8 if elite else fight_rng.randf_range(2.5,3.15))
	var eye=Color("#ff233b")
	var dragon_rig: Node3D
	if boss and dungeon.active and dungeon.floor_no%4==0:
		dragon_rig=CROSSOVER.fit(body,CROSSOVER.DRAGON,1.0,1.65)
	var dragon_anim := CROSSOVER.player(dragon_rig)
	var rig_data:Dictionary=MONSTERS.build(g,body,kind,boss) if not dragon_rig else {}
	if dragon_rig:
		CROSSOVER.clip(dragon_anim,"Idle",true)
	elif not rig_data.is_empty():
		pass
	elif kind==0:
		# Original gigantic rooster, with sweeping wings and scarlet comb.
		g.ball(body,Vector3(0,.47,-.1),Vector3(.88,.85,1.12),Color("#e5c8a1"))
		g.ball(body,Vector3(0,.89,.36),Vector3(.50,.54,.58),Color("#fff0cd"))
		g.tube(body,Vector3(0,1.24,.31),0,.19,.37,eye,2)
		g.ball(body,Vector3(0,.87,.69),Vector3(.32,.18,.25),Color("#ffb43b"))
		for x in [-1,1]:
			var wing=g.ball(body,Vector3(x*.46,.55,-.11),Vector3(.24,.45,.86),c)
			wing.rotation.z=x*.55
			g.tube(body,Vector3(x*.23,.16,0),.065,.095,.32,Color("#ce8c43"))
			g.ball(body,Vector3(x*.16,.96,.61),Vector3(.12,.15,.08),eye,4.5)
		for j in range(4):
			var tail=g.ball(body,Vector3((j-1.5)*.15,.84,-.66),Vector3(.25,.94,.36),c,0.5)
			tail.rotation.x=-.65
	elif kind in [1,2,3,10,11]:
		g.ball(body,Vector3(0,.53,-.1),Vector3(1.0,.9,1.50),c)
		g.ball(body,Vector3(0,.92,.54),Vector3(.8,.70,.74),c.lightened(.18))
		g.ball(body,Vector3(0,.79,.92),Vector3(.58,.32,.40),c.darkened(.22))
		for x in [-1,1]:
			for z in [-.5,.4]:
				g.tube(body,Vector3(x*.34,.22,z),.12,.17,.44,c.darkened(.22))
			var horn=g.tube(body,Vector3(x*.34,1.36,.51),0,.19,.72,Color("#e2c5ad"),.25)
			horn.rotation.z=x*-.55
			g.ball(body,Vector3(x*.26,.98,.87),Vector3(.15,.18,.09),eye,5.0)
			if kind==11:
				var wing=g.ball(body,Vector3(x*.7,.95,-.25),Vector3(1.05,.12,.65),Color("#ee774c"),.5)
				wing.rotation.z=x*.25
		if kind==2:
			for x in [-.31,.31]:g.tube(body,Vector3(x,.73,1.0),0,.10,.43,Color("#fff1cb"))
		if kind==3:
			g.tube(body,Vector3(0,.75,-1.0),0,.22,.62,c)
	elif kind in [7,9]:
		var bee=g.nature(body,"Bee",Vector3(0,.10,0),.8,0.0)
		if not bee:
			g.ball(body,Vector3(0,.75,0),Vector3(.9,.8,1.3),Color("#daa443"))
			for x in [-1,1]:g.ball(body,Vector3(x*.6,1.05,0),Vector3(.9,.14,.45),Color("#b0eaff"))
		for x in [-.2,.2]:g.ball(body,Vector3(x,.58,.59),Vector3(.13,.17,.10),eye,5)
	elif kind==4:
		g.box(body,Vector3(0,.67,0),Vector3(.94,.94,.72),c)
		g.ball(body,Vector3(0,1.35,0),Vector3(.78,.65,.7),c.lightened(.2))
		for x in [-1,1]:
			g.box(body,Vector3(x*.66,.71,0),Vector3(.39,.91,.48),c.darkened(.16))
			g.box(body,Vector3(x*.28,.13,0),Vector3(.37,.26,.5),c)
			g.ball(body,Vector3(x*.19,1.37,.34),Vector3(.14,.18,.09),eye,5)
	elif kind==6:
		g.ball(body,Vector3(0,.48,-.08),Vector3(.9,.8,1.28),c)
		g.ball(body,Vector3(0,.52,.59),Vector3(.65,.52,.65),c.darkened(.2))
		for x in [-1,1]:
			for j in range(4):
				var leg=g.tube(body,Vector3(x*.64,.34,(j-1.5)*.31),.04,.09,.69,c)
				leg.rotation.z=x*1.12
			g.ball(body,Vector3(x*.15,.62,.88),Vector3(.14,.12,.09),eye,5)
	else:
		g.ball(body,Vector3(0,.59,0),Vector3(1.13,1.15,1.05),c,.7)
		for x in [-1,1]:
			g.tube(body,Vector3(x*.42,1.23,0),0,.18,.62,c.lightened(.25),1.0)
			g.ball(body,Vector3(x*.22,.76,.51),Vector3(.14,.20,.1),eye,5)
	body.scale=Vector3.ONE*size
	var h:int=int((75+region*22+mini(g.level,150)*2+wave*8)*(3.1 if boss else (1.65 if elite else 1.0)))
	if dungeon.active and not boss:h=int(h*(1.0+mini(dungeon.floor_no,25)*.105))
	var height:float=size*(1.6 if dragon_rig else float(rig_data.get("height", 1.25)))
	var name_text:String=("BOSS " if boss else ("ELITE " if elite else ""))+ENEMY_NAMES[kind]
	var affix=0
	if dungeon.active and not boss and fight_rng.randf()<.45:
		affix=fight_rng.randi_range(1,4)
		name_text=["","FRENZY ","ARMORED ","VAMPIRIC ","VOLATILE "][affix]+name_text
		if affix==2:h=int(h*1.4)
	if boss and kind==6: name_text="RATU LABA-LABA • PENJAGA SARANG"
	if dragon_rig:name_text="FIRE DRAGON • PENJAGA BARA"
	g.make_label(n,name_text,Vector3(0,height+.66,0),Color("#ff9b91") if boss else Color("#ffe8bf"),32)
	var bar=g.make_label(n,"",Vector3(0,height+.27,0),Color("#8effae"),32)
	bar.no_depth_test=true
	var tele=ring(n,Vector3(0,.15,0),1.4+size*.18,Color("#ff4739"),2.8)
	tele.hide()
	var item={"id":id,"node":n,"model":body,"hp":h,"max":h,"boss":boss,"elite":elite,"bar":bar,"hit":fight_rng.randf_range(.4,1.7),"home":pos,"kind":kind,"size":size,"height":height,"windup":0.0,"tele":tele,"flash":0.0,"affix":affix,"dragon":dragon_rig!=null,"rig":rig_data.get("rig",null),"anim":rig_data.get("anim",null),"state":"","moving":false,"mv":0.0,"dragon_anim":dragon_anim,"speed":fight_rng.randf_range(.9,1.65)*(1.6 if affix==1 else 1.0)}
	creatures.append(item);refresh_hp(item)

func refresh_hp(c:Dictionary):
	var filled:int=clampi(ceili(float(c.hp)/float(c.max)*12),0,12)
	c.bar.text="━".repeat(filled)+"─".repeat(12-filled)+"  %d/%d"%[maxi(0,c.hp),c.max]
	c.bar.modulate=Color("#77ff9b") if filled>7 else (Color("#ffd35e") if filled>3 else Color("#ff6974"))

func ring(parent:Node3D,pos:Vector3,radius:float,col:Color,glow:float)->MeshInstance3D:
	var m=TorusMesh.new();m.inner_radius=radius*.88;m.outer_radius=radius;m.rings=24;m.ring_segments=8
	return g.mesh(parent,m,pos,col,Vector3.ONE,glow)

func combat_fx(pos:Vector3,col:Color,strong:bool):
	if effects.size()>110:return
	var n=Node3D.new();root.add_child(n);n.position=pos
	var duration:float=.52 if strong else .34
	var shock=ring(n,Vector3(0,.13,0),.72,col,5.5 if strong else 3.5)
	var arc=ring(n,Vector3(0,1.0,0),.92,col,6.0 if strong else 3.8)
	arc.rotation.z=.85
	arc.rotation.x=.6
	if g.quality>=2:
		var glow=g.light(n,Vector3(0,1.0,0),col,5.0 if strong else 2.5,5.0)
		var tw=n.create_tween();tw.tween_property(glow,"light_energy",0.0,duration)
	var anim=n.create_tween().set_parallel(true)
	anim.tween_property(shock,"scale",Vector3.ONE*(3.6 if strong else 2.3),duration)
	anim.tween_property(arc,"scale",Vector3.ONE*2.2,duration)
	anim.tween_property(arc,"rotation:y",TAU,duration)
	effects.append({"node":n,"left":duration,"vel":Vector3.ZERO})
	var amount:int=(18 if strong else 8) if g.quality>=2 else 5
	for j in range(amount):
		var angle:float=TAU*j/amount
		var ray=g.ball(root,pos+Vector3(0,.8,0),Vector3(.10,.10,.40),col,5.5)
		ray.rotation.y=-angle
		effects.append({"node":ray,"left":duration,"vel":Vector3(cos(angle)*5.5,2.3,sin(angle)*5.5)})

func coin_fx(pos:Vector3,count:int):
	var visible_count:int=mini(count,8 if g.quality>=2 else 4)
	for j in range(visible_count):
		var coin=g.nature(root,"Coin",pos+Vector3(0,.8,0),.40)
		if not coin:coin=g.ball(root,pos+Vector3(0,.8,0),Vector3(.35,.35,.10),Color("#ffcc3a"),2.5)
		var angle:float=TAU*j/visible_count
		var target:Vector3=pos+Vector3(cos(angle)*1.2,1.8,sin(angle)*1.2)
		var tw=coin.create_tween()
		tw.tween_property(coin,"position",target,.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(coin,"rotation:y",TAU,.26)
		tw.tween_property(coin,"position",g.player.position+Vector3(0,1,0),.42)
		tw.tween_callback(coin.queue_free)
	g.play_sfx(g.loot_sound)

func attack_nearest():
	if not active() or creatures.is_empty():return
	var best:int=-1;var score:float=INF
	for i in range(creatures.size()):
		var d:float=g.player.position.distance_to(creatures[i].node.position)
		if d<score:score=d;best=i
	if best>=0:move_to(creatures[best].node.position,"fight",best)

func power_burst():
	if not active() or burst_timer>0 or g.stamina<12:return
	var hits:Array=[]
	for i in range(creatures.size()):
		if g.player.position.distance_to(creatures[i].node.position)<6.0 and (not dungeon.active or dungeon.line_clear(g.player.position,creatures[i].node.position)):hits.append(i)
	if hits.is_empty():g.say("Dekati musuh dulu!");return
	burst_timer=8.0;g.stamina-=12;invincible=.55
	combat_fx(g.player.position,g.weapon_color(),true);g.play_sfx(g.spell_sound)
	for j in range(hits.size()-1,-1,-1):attack_creature(hits[j],true)

func dodge():
	if not active() or dodge_timer>0 or g.stamina<4:return
	dodge_timer=2.2;invincible=.95;g.stamina-=4
	var dir=Vector3(sin(g.body.rotation.y),0,cos(g.body.rotation.y))
	var p:Vector3=g.player.position-dir*2.8
	var q=safe_cell(p.x,p.z)
	if not is_water(p.x,p.z) or bridge_at(p.z):
		var a=safe_cell(g.player.position.x,g.player.position.z)
		var route=nav.get_id_path(a,q)
		if route.size()<=5 and not route.is_empty():g.player.position=ground(q.x,q.y)
	path.clear();g.moving=false;task="";index=-1;g.stop_stride()
	combat_fx(g.player.position,Color("#96f7ff"),false)
	g.say("Hindar! Kebal sejenak")

func heal():
	if not active() or heal_timer>0 or g.hp>=100:return
	if supplies.food<1:g.say("Bekal habis • kemah atau beli bekal");return
	supplies.food-=1;heal_timer=8.0;g.hp=minf(100,g.hp+38);g.stamina=minf(100,g.stamina+20)
	combat_fx(g.player.position,Color("#6eff9a"),true);g.chime();g.save_game()

func spawn_wave_enemy(rare:bool=false):
	var cap:int=(15 if g.quality>=2 else 10) if dungeon.active else (12 if g.quality>=2 else 8)
	if creatures.size()>=cap:return
	for j in range(12):
		var angle:float=fight_rng.randf()*TAU
		var r:float=fight_rng.randf_range(7.0,13.0)
		var q=safe_cell(g.player.position.x+cos(angle)*r,g.player.position.z+sin(angle)*r)
		var p=ground(q.x,q.y)
		if p.distance_to(g.player.position)<5 or p.distance_to(portal.position)<5:continue
		var route=nav.get_id_path(safe_cell(g.player.position.x,g.player.position.z),q)
		if route.is_empty() or route.size()>19:continue
		spawn_creature(next_enemy_id,p,false, fight_rng.randi_range(12,16) if rare else -1)
		if rare:
			var c=creatures.back()
			c.elite=true;c["rare"]=true;c.hp=int(c.max*1.65);c.max=c.hp;c.speed*=1.13
			refresh_hp(c)
			g.make_label(c.node,"RARE ENCOUNTER",Vector3(0,c.height+1.15,0),Color("#ffcf77"),32)
			ring(c.node,Vector3(0,.10,0),1.4,Color("#c174ff"),3.0)
			g.say("Monster langka muncul! Bonus kristal & koin")
		next_enemy_id+=1;return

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
	if g.shake_time>0:g.camera.position+=Vector3(sin(world_time*90)*.12,cos(world_time*75)*.08,0)*minf(1,g.shake_time*7)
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
	if dungeon.active and pos.distance_to(g.camera.unproject_position(dungeon.exit_portal.position+Vector3(0,1.3,0)))<58:
		dungeon.descend();return
	if pos.distance_to(g.camera.unproject_position(portal.position+Vector3(0,1.4,0)))<58:
		go_home();return
	var closest=999.0;var chosen=-1;var kind=""
	for i in range(creatures.size()):
		var c=creatures[i]
		var d=pos.distance_to(g.camera.unproject_position(c.node.position+Vector3(0,c.height*.48,0)))
		if d<62+c.size*10 and d<closest:closest=d;chosen=i;kind="fight"
	for i in range(resources.size()):
		var r=resources[i]
		var d=pos.distance_to(g.camera.unproject_position(r.node.position+Vector3(0,.45,0)))
		if kind!="fight" and d<45 and d<closest:closest=d;chosen=i;kind="gather"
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

func attack_creature(i:int,powered:bool=false,pet:bool=false):
	if i<0 or i>=creatures.size():return
	var c=creatures[i]
	var dmg:int=g.WEAPON_DAMAGE[g.weapon_index]+int(g.weapon_levels[g.weapon_index])*5+g.combat_skill*3
	if g.weapon_element>0:dmg+=6+int(g.weapon_levels[g.weapon_index])
	var critical:bool=not pet and (powered or fight_rng.randf()<g.crit_chance+.08)
	if critical:dmg*=2
	if powered:dmg=int(dmg*1.6)
	if pet:
		dmg=8+g.combat_skill*2+(5 if g.companion_kind==0 else 0)
		if g.companion_kind==1:
			c.hit=maxf(c.hit,1.2)
			c.speed=maxf(.45,c.speed*.88)
	elif dungeon.active:dmg=dungeon.on_hit(c,dmg,powered)
	c.hp-=dmg;c.flash=.20
	refresh_hp(c)
	var col:Color=g.COMPANION_COLORS[g.companion_kind] if pet else (g.weapon_color() if not critical else Color("#fff08a"))
	var hitpos:Vector3=c.node.position+Vector3(0,c.height*.45,0)
	var number=g.combat_text(root,hitpos+Vector3(0,.6,0),("CRIT %d!" if critical else "%d")%dmg,col)
	effects.append({"node":number,"left":.72,"vel":Vector3(0,2.0,0)})
	combat_fx(c.node.position,col,critical)
	if not pet:g.attack_cooldown=g.WEAPON_SPEED[g.weapon_index]
	if not powered and not pet:
		g.stamina=maxf(0,g.stamina-1)
		g.play_anim("1H_Ranged_Shoot" if g.weapon_index==3 else ("Spellcast_Shoot" if g.weapon_index==2 else "1H_Melee_Attack_Chop"))
		g.play_sfx(g.attack_sound)
	g.play_sfx(g.crit_sound if critical else g.hit_sound)
	g.shake_time=.16 if critical else .06
	if c.hp<=0:
		g.kills+=1;expedition_kills+=1;wave=1+int(expedition_kills/5)
		var reward:int=26+region*15+wave*4+(120 if c.boss else (45 if c.elite else 0))
		if c.get("rare",false):reward+=85;g.crystals+=2
		g.coins+=reward
		g.award(18+region*4+(40 if c.boss else 0));g.play_sfx(g.death_sound)
		coin_fx(c.node.position,reward)
		g.hp=minf(100,g.hp+(16 if c.boss else 6))
		g.stamina=minf(100,g.stamina+7)
		if dungeon.active:
			dungeon.on_kill(c)
			if c.affix==4:
				combat_fx(c.node.position,Color("#ff652e"),true)
				if g.player.position.distance_to(c.node.position)<2.5 and g.hp>12:dungeon.damage_player(8)
		elif c.boss:
			boss_done[str(region)+":"+str(g.village_day)]=true
			supplies.relic+=3;g.crystals+=4
			if region<5 and not discovered.has(region+1):discovered.append(region+1)
			g.say("GUARDIAN kalah! +%d koin • wilayah berikutnya terbuka"%reward)
		else:
			if fight_rng.randf()<.20:supplies.food+=1
			if c.elite:supplies.ore+=2
			g.say("%s kalah! +%d koin"%[ENEMY_NAMES[c.kind],reward])
		c.node.queue_free();creatures.remove_at(i)
		if index==i:task="";index=-1;g.moving=false;g.action="";path.clear()
		elif task=="fight" and index>i:index-=1
		g.save_game()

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
	if dungeon.active:
		g.sun.light_energy=.28;g.moon.light_energy=.25;g.env.ambient_light_energy=.44
		g.env.background_color=Color("#151323");g.env.fog_density=.012
	for f in river_fx:
		f[0].position=f[1]+Vector3(sin(world_time*3+f[2])*.35,absf(sin(world_time*4+f[2]))*.2,cos(world_time*2+f[2])*.28)
	for j in range(effects.size()-1,-1,-1):
		var e=effects[j];e.left-=delta
		if e.left<=0:e.node.queue_free();effects.remove_at(j)
		else:e.node.position+=e.vel*delta
	dodge_timer=maxf(0,dodge_timer-delta);invincible=maxf(0,invincible-delta)
	burst_timer=maxf(0,burst_timer-delta);heal_timer=maxf(0,heal_timer-delta);hit_lock=maxf(0,hit_lock-delta)
	g.shake_time=maxf(0,g.shake_time-delta)
	if dungeon.active:
		dungeon.tick(delta)
		if not active():return
	spawn_timer-=delta
	if spawn_timer<=0:
		spawn_timer=maxf(2.8,6.0-wave*.25);spawn_wave_enemy()
	if not dungeon.active:
		encounter_timer-=delta
		if encounter_timer<=0:
			encounter_timer=fight_rng.randf_range(30,48)
			spawn_wave_enemy(true)
	g.update_companion(delta,self)
	var engaged:int=0
	for c in creatures:
		c.hit=maxf(0,c.hit-delta);c.flash=maxf(0,c.flash-delta)
		var dist:float=Vector2(c.node.position.x-g.player.position.x,c.node.position.z-g.player.position.z).length()
		var reach:float=1.25+c.size*.25
		c.model.scale=Vector3.ONE*c.size*(1.06 if c.flash>0 else 1.0)
		if c.rig!=null:MONSTERS.animate(c,world_time,delta)
		c.moving=false
		if c.windup>0:
			c.windup=maxf(0,c.windup-delta)
			if c.windup==0:
				c.tele.hide();c.hit=2.1 if c.boss else 2.7
				var special:bool=c.kind in [6,8,13,14,15] or c.boss
				var phase:bool=c.boss and c.hp<c.max*.5
				var tint:Color=Color("#a9f75e") if c.kind in [6,15] else (Color("#a4a3ff") if c.kind==8 else Color("#ff7754"))
				combat_fx(c.node.position,tint,c.boss or special)
				if phase:combat_fx(c.node.position+Vector3(1.3,0,0),Color("#ed83ff"),true)
				if dist<reach+(.95 if special else .6)+(.5 if phase else 0.0) and invincible<=0 and hit_lock<=0 and (not dungeon.active or dungeon.line_clear(c.node.position,g.player.position)):
					var damage:int=mini(19,5+region+wave+(5 if c.boss else 0))
					if phase:damage+=3
					if dungeon.active:damage+=mini(8,int(dungeon.floor_no/2))
					if c.affix==3:c.hp=mini(c.max,c.hp+damage*2);refresh_hp(c)
					g.hp=maxf(0,g.hp-damage);hit_lock=.85;g.shake_time=.14
					g.set_mood("surprise",.7);g.play_sfx(g.enemy_sound)
					var label=g.combat_text(root,g.player.position+Vector3(0,2.5,0),"-%d HP"%damage,Color("#ff6878"))
					effects.append({"node":label,"left":.8,"vel":Vector3(0,1.4,0)})
					if g.hp<=0:
						g.hp=50;g.coins=maxi(0,g.coins-10);go_home();g.say("Pingsan di petualangan, kembali ke kebun.");return
			continue
		if dist<9.5 and engaged<(5 if dungeon.active else 3):
			engaged+=1
			if dist>reach:
				var goal=Vector3(g.player.position.x,c.node.position.y,g.player.position.z)
				if dungeon.active and not dungeon.line_clear(c.node.position,goal):
					var route=nav.get_id_path(safe_cell(c.node.position.x,c.node.position.z),safe_cell(goal.x,goal.z))
					if route.size()>1:goal=ground(route[1].x,route[1].y)
				var next_pos:Vector3=c.node.position.move_toward(goal,delta*c.speed)
				if not is_water(next_pos.x,next_pos.z) or bridge_at(next_pos.z):
					c.model.rotation.y=lerp_angle(c.model.rotation.y,atan2(goal.x-c.node.position.x,goal.z-c.node.position.z),1.0-exp(-delta*6))
					c.node.position=ground(next_pos.x,next_pos.z)
					c.moving=true
					c.model.position.y=0.0 if c.rig!=null else absf(sin(world_time*7+c.id))*.13
			elif c.hit<=0 and g.player.position.distance_to(portal.position)>4 and (not dungeon.active or dungeon.line_clear(c.node.position,g.player.position)):
				c.windup=1.1 if c.kind in [6,15] else (1.0 if c.boss else (.95 if c.kind in [8,13,14] else .62))
				if c.rig!=null: MONSTERS.animate(c,world_time,0.0)
				if c.dragon:CROSSOVER.clip(c.dragon_anim,"Attack")
				c.tele.show()
	if g.moving:
		var follow=destination
		if task=="fight" and index>=0 and index<creatures.size():
			var c=creatures[index]
			if g.player.position.distance_to(c.node.position)<=float(g.WEAPON_RANGE[g.weapon_index])+c.size*.40 and (not dungeon.active or dungeon.line_clear(c.node.position,g.player.position)):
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
	g.objective.text=dungeon.label() if dungeon.active else REGION_NAMES[region]+" • Gelombang %d | Kalah %d | Musuh %d"%[wave,expedition_kills,creatures.size()]
	combat_status.text="HP %d • Wave %d\n✦ %.0fs  ➜ %.0fs  ♥ %.0fs"%[g.hp,wave,burst_timer,dodge_timer,heal_timer]

func update_map():
	if not active():return
	var cell=Vector2i(roundi(g.player.position.x/8.0),roundi(g.player.position.z/8.0))
	var key="dungeon" if dungeon.active else str(region)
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
			if dungeon.active:
				c=Color("#59647b") if dungeon.walkable(wx,wz) else Color("#171626")
			elif cells.has(ck):
				c=surface_color(wx,wz,height_at(wx,wz))
				if is_water(wx,wz):c=Color("#4ab1d6")
				if is_water(wx,wz) and bridge_at(wz):c=Color("#e6ae6a")
			im.set_pixel(x,z,c)
	var portals=[Vector2i(7,57)]
	if dungeon.active:portals=[Vector2i(roundi(portal.position.x)+32,roundi(portal.position.z)+32),Vector2i(roundi(dungeon.exit_portal.position.x)+32,roundi(dungeon.exit_portal.position.z)+32)]
	for p in portals:
		im.fill_rect(Rect2i(p-Vector2i(1,1),Vector2i(3,3)),Color("#e5a2ff"))
	for r in resources:
		var p=Vector2i(roundi(r.node.position.x)+32,roundi(r.node.position.z)+32)
		var ck=str(roundi(r.node.position.x/8.0))+":"+str(roundi(r.node.position.z/8.0))
		if cells.has(ck):im.set_pixel(p.x,p.y,Color("#ffe19b"))
	for c in creatures:
		var marker=Vector2i(clampi(roundi(c.node.position.x)+32,0,63),clampi(roundi(c.node.position.z)+32,0,63))
		if c.node.position.distance_to(g.player.position)<17:im.set_pixel(marker.x,marker.y,Color("#ff4a5b"))
	var player_cell=Vector2i(clampi(roundi(g.player.position.x)+32,1,62),clampi(roundi(g.player.position.z)+32,1,62))
	im.fill_rect(Rect2i(player_cell-Vector2i(1,1),Vector2i(3,3)),Color.WHITE)
	if mini_tex==null:mini_tex=ImageTexture.create_from_image(im);mini.texture=mini_tex
	else:mini_tex.update(im)
	mini_label.text=dungeon.label() if dungeon.active else "● Kamu  ◆ Portal\nJelajah %d%%"%mini(100,int(cells.size()*100.0/81))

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
	if dungeon.active:return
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
	if dungeon.active and dungeon.ready():dungeon.descend();return
	if g.hp<32 or g.stamina<14 or adventure_timer>120:
		if g.hp<45 and supplies.food>0 and supplies.wood>0 and adventure_timer<100:camp()
		else:go_home()
		return
	if creatures.size()>0:
		attack_nearest();return
	go_home()

func maybe_depart()->bool:
	if active() or not g.ai or g.ai_mode not in [7,8]:return false
	# A dedicated interval avoids abandoning the main farm continuously.
	if g.clock-home_particle_clock<110:return false
	home_particle_clock=g.clock
	if g.stamina<60 or g.hp<65:return false
	travel(int(discovered[region_random.randi_range(0,discovered.size()-1)]))
	return true
