extends Node3D

const SEEDS = ["Sunroot", "Moonberry", "Crystal Bloom", "Starfruit", "Aurora Lily"]
const PRICE = [3, 7, 15, 27, 45]
const VALUE = [13, 25, 49, 85, 145]
const GROW = [9.0, 14.0, 19.0, 25.0, 32.0]
const BIOMES = ["Green Valley","Golden Meadow","Whispering Forest","Crystal Lake","Frozen Highlands","Crimson Desert","Mystic Swamp","Enchanted Village","Celestial Garden","Eternal Farm"]
const COLORS = [Color("#ffb647"),Color("#d98bff"),Color("#5ae9ff"),Color("#ff6ca0"),Color("#c6ff92")]
var plots: Array = []
var enemies: Array = []
var particles: Array = []
var coins = 80
var level = 1
var xp = 0
var harvests = 0
var tool_grade = 1
var barn = 1
var land = 1
var selected = 0
var inventory: Array = [0,0,0,0,0]
var stamina = 100.0
var player: Node3D
var body: Node3D
var animator: AnimationPlayer
var pathfinder = AStarGrid2D.new()
var waypoints: Array[Vector2i] = []
var camera: Camera3D
const MIN_ZOOM = 1.0
const MAX_ZOOM = 4.5
var zoom_factor = 1.0
var base_camera_size = 22.7
var camera_origin = Vector3(16,23,22)
var camera_focus = Vector3(0,0,-0.6)
var zoom_label: Label
var touch_points: Dictionary = {}
var touch_starts: Dictionary = {}
var touch_pinched = false
var pinch_distance = 0.0
var sun: DirectionalLight3D
var moon: DirectionalLight3D
var env: Environment
var glow_light: OmniLight3D
var destination = Vector3.ZERO
var moving = false
var action = ""
var target = -1
var clock = 0.0
var enemy_clock = 0.0
var save_clock = 0.0
var ai = false
var unlocked = false
var taps = 0
var ai_mode = 0
var quality = 2
var auto_sell = false
var pause_game = false
var music_on = true
var sfx_on = true
var bloom_on = true
var bloom_intensity = 1.5
var hud: Label
var objective: Label
var status: Label
var seed_label: Label
var panel: PanelContainer
var menu: VBoxContainer
var music: AudioStreamPlayer
var sound: AudioStreamPlayer
var rng = RandomNumberGenerator.new()
var material_cache = {}
var storage = "user://glowstead.json"

func _ready():
	rng.seed = 9128
	load_game()
	make_world()
	setup_navigation()
	make_ui()
	update_quality()
	update_hud()
	get_viewport().size_changed.connect(update_camera)
	update_camera()
	if music_on: music.play()

func mat(col: Color, emission: float = 0.0) -> StandardMaterial3D:
	var key = str(col) + str(emission)
	if material_cache.has(key): return material_cache[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.77
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emission
	material_cache[key] = m
	return m

func mesh(parent: Node3D, shape: Mesh, pos: Vector3, color: Color, scale_v: Vector3 = Vector3.ONE, em: float = 0.0) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	n.mesh = shape
	n.material_override = mat(color, em)
	n.position = pos
	n.scale = scale_v
	parent.add_child(n)
	return n

func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, em: float = 0.0) -> MeshInstance3D:
	var m = BoxMesh.new()
	m.size = size
	return mesh(parent,m,pos,color,Vector3.ONE,em)

func ball(parent: Node3D,pos: Vector3,size: Vector3,color: Color,em: float = 0.0) -> MeshInstance3D:
	var m = SphereMesh.new()
	m.radius = 0.5
	m.height = 1
	m.radial_segments = 16
	m.rings = 8
	return mesh(parent,m,pos,color,size,em)

func tube(parent: Node3D,pos: Vector3,top: float,bottom: float,height: float,color: Color,em: float = 0.0) -> MeshInstance3D:
	var m = CylinderMesh.new()
	m.top_radius=top
	m.bottom_radius=bottom
	m.height=height
	m.radial_segments=12
	return mesh(parent,m,pos,color,Vector3.ONE,em)

func light(parent: Node3D, pos: Vector3, color: Color, power: float, radius: float) -> OmniLight3D:
	var l = OmniLight3D.new()
	l.position=pos
	l.light_color=color
	l.light_energy=power
	l.omni_range=radius
	parent.add_child(l)
	return l

func update_camera():
	if not is_instance_valid(camera): return
	base_camera_size = 22.7 if get_viewport().get_visible_rect().size.aspect() >= 1.5 else 30.0
	camera.size = base_camera_size / zoom_factor

func set_zoom(value: float):
	zoom_factor = clampf(value, MIN_ZOOM, MAX_ZOOM)
	if is_instance_valid(zoom_label):
		zoom_label.text = "%.1fx" % zoom_factor

func update_zoom_camera(delta: float):
	if not is_instance_valid(camera) or not is_instance_valid(player): return
	var blend = 1.0 - exp(-delta * 8.0)
	camera.size = lerpf(camera.size, base_camera_size / zoom_factor, blend)
	var follow = smoothstep(1.0, 2.4, zoom_factor)
	var desired_focus = Vector3(0,0,-0.6).lerp(player.position + Vector3(0,0.8,0), follow)
	camera_focus = camera_focus.lerp(desired_focus, blend)
	camera.position = camera_origin + camera_focus - Vector3(0,0,-0.6)
	camera.look_at(camera_focus)

func clear_touch(index: int):
	touch_points.erase(index)
	touch_starts.erase(index)
	if touch_points.is_empty():
		touch_pinched = false
		pinch_distance = 0.0

func _input(event):
	# Release over a HUD control may be consumed; clean up after normal input dispatch.
	if event is InputEventScreenTouch and not event.pressed:
		clear_touch.call_deferred(event.index)


func make_world():
	var world=WorldEnvironment.new()
	env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#182642")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#a8bfea")
	env.ambient_light_energy=0.65
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.glow_enabled=true
	env.glow_bloom=0.15
	env.glow_intensity=1.5
	env.glow_hdr_threshold=0.8
	world.environment=env
	add_child(world)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-49,-38,0)
	sun.light_color=Color("#ffd099")
	sun.light_energy=2.1
	sun.shadow_enabled=true
	add_child(sun)
	moon=DirectionalLight3D.new()
	moon.rotation_degrees=Vector3(-40,132,0)
	moon.light_color=Color("#84aaff")
	moon.light_energy=0.7
	add_child(moon)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.position=Vector3(16,23,22)
	add_child(camera)
	camera.look_at(Vector3(0,0,-0.6))
	camera.current=true
	box(self,Vector3(0,-0.7,0),Vector3(24,1.2,23),Color("#274d45"))
	box(self,Vector3(0,-0.1,0),Vector3(23,0.25,22),Color("#50865b"))
	box(self,Vector3(0,0.04,0),Vector3(1.7,0.12,20),Color("#c2a47c"))
	box(self,Vector3(0,0.04,3.8),Vector3(20,0.12,1.6),Color("#c2a47c"))
	for i in range(52):
		var x=rng.randf_range(-11,11)
		var z=rng.randf_range(-10.5,10.5)
		if abs(x)<9.4 and abs(z)<8.5: continue
		tree(Vector3(x,0,z),rng.randf_range(0.7,1.35))
	for i in range(95):
		var x=rng.randf_range(-10.6,10.6)
		var z=rng.randf_range(-10,10)
		if abs(x)<7.4 and z<3.5 and z>-6.5: continue
		if abs(x)<1 or abs(z-3.8)<1: continue
		tube(self,Vector3(x,0.09,z),0.025,0.06,0.18,Color("#89bc83"))
		ball(self,Vector3(x,0.22,z),Vector3(0.14,0.16,0.14),Color("#ffccd1"),0.12)
	for x in [-7.6,7.6]:
		for z in [-7.4,4.6]:
			tube(self,Vector3(x,0.6,z),0.075,0.10,1.2,Color("#5d3c35"))
			box(self,Vector3(x,1.3,z),Vector3(.26,.34,.26),Color("#ffcf79"),2.2)
			light(self,Vector3(x,1.3,z),Color("#ffad5b"),2.0,5.5)
	house(Vector3(-5,0,7.1),false)
	house(Vector3(5,0,7.1),true)
	box(self,Vector3(9.3,-0.01,-1),Vector3(2.3,.15,7),Color("#226e9b"),.45)
	for i in range(9):
		box(self,Vector3(9.3,.09,-4+i*.74),Vector3(1.75,.015,.04),Color("#a4e7ef"),.7)
	for r in range(5):
		for c in range(6):
			var x = (c-2.5)*2.05
			if c<3: x-=.48
			else: x+=.48
			var pos = Vector3(x,0,-5.4+r*1.8)
			var node=Node3D.new()
			add_child(node)
			node.position=pos
			var base=box(node,Vector3(0,.13,0),Vector3(1.72,.25,1.48),Color("#774b3b"))
			for k in range(3):
				box(node,Vector3(-.52+k*.52,.27,0),Vector3(.14,.08,1.3),Color("#a96e4e"))
			var p={"node":node,"base":base,"plant":null,"seed":-1,"age":0.0,"water":false,"wet":null}
			plots.append(p)
	load_plots()
	refresh_land()
	player=Node3D.new()
	add_child(player)
	player.position=Vector3(0,0,3.8)
	destination=player.position
	body=Node3D.new()
	player.add_child(body)
	create_chibi()
	glow_light=light(player,Vector3(0,1.8,0),Color("#ffc377"),1.4,5.0)
	for i in range(48):
		var p=ball(self,Vector3(rng.randf_range(-10,10),rng.randf_range(.5,3),rng.randf_range(-9,9)),Vector3(.045,.045,.045),Color("#ffe69b"),3.0)
		particles.append([p,p.position,rng.randf()*6.28])

func tree(pos: Vector3,s: float):
	tube(self,pos+Vector3(0,.7*s,0),.14*s,.22*s,1.4*s,Color("#644b45"))
	ball(self,pos+Vector3(0,1.55*s,0),Vector3(1.7,1.6,1.65)*s,Color("#225b50"))
	ball(self,pos+Vector3(.45*s,1.85*s,.08),Vector3(1.15,1.35,1.1)*s,Color("#478d68"))
	ball(self,pos+Vector3(-.35*s,2.1*s,.02),Vector3(.9,1.15,.9)*s,Color("#76bb79"))

func house(pos: Vector3,is_barn: bool):
	var n=Node3D.new()
	add_child(n)
	n.position=pos
	var col=Color("#a55b46") if is_barn else Color("#e4ba87")
	box(n,Vector3(0,1,0),Vector3(3.2,2,2.7),col)
	for side in [-1,1]:
		var roof=box(n,Vector3(side*.84,2.34,0),Vector3(2.0,.24,3.2),Color("#563b62") if is_barn else Color("#326e78"))
		roof.rotation_degrees.z=side*-29
	box(n,Vector3(0,.75,1.37),Vector3(.95,1.5,.1),Color("#583c36"))
	for x in [-1,1]:
		box(n,Vector3(x,1.27,1.39),Vector3(.58,.62,.09),Color("#ffd999"),1.8)
		box(n,Vector3(x,1.27,1.45),Vector3(.06,.65,.07),Color("#664c4c"))
	light(n,Vector3(0,1.5,2.0),Color("#ffbd69"),2.1,5)
	var label=Label3D.new()
	label.text="LUMBUNG" if is_barn else "RUMAH"
	label.position=Vector3(0,3.3,0)
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size=40
	label.pixel_size=.012
	n.add_child(label)

func create_chibi():
	# Custom stylized farmer with oversized head, overalls and wide straw hat.
	ball(body,Vector3(0,.20,0),Vector3(.73,.06,.62),Color("#253933"))
	ball(body,Vector3(0,.72,0),Vector3(.62,.68,.48),Color("#457d83"))
	ball(body,Vector3(0,1.24,0),Vector3(.85,.79,.78),Color("#ffd2a5"))
	for x in [-.16,.16]:
		ball(body,Vector3(x,1.27,.36),Vector3(.087,.13,.065),Color("#352a3c"))
		ball(body,Vector3(x*1.68,1.12,.31),Vector3(.12,.055,.05),Color("#e79990"))
		ball(body,Vector3(x,.24,.08),Vector3(.29,.27,.36),Color("#744a38"))
		ball(body,Vector3(x*2.1,.72,.02),Vector3(.23,.41,.24),Color("#ffd2a5"))
	tube(body,Vector3(0,1.60,0),.55,.55,.10,Color("#edbb62"))
	tube(body,Vector3(0,1.76,0),.29,.39,.25,Color("#e9a848"))
	tube(body,Vector3(0,1.66,0),.385,.4,.08,Color("#865037"))
	ball(body,Vector3(0,.72,.25),Vector3(.20,.24,.06),Color("#ffd07b"))
	if ResourceLoader.exists("res://assets/player.glb"):
		var model=load("res://assets/player.glb")
		if model is PackedScene:
			var custom=model.instantiate()
			for child in body.get_children(): child.visible=false
			body.add_child(custom)
			custom.scale=Vector3.ONE*.82
			custom.rotation_degrees.y=0
			animator=custom.find_child("AnimationPlayer",true,false) as AnimationPlayer
			if animator:
				for anim in ["Idle","Running_A","Walking_A"]:
					if animator.has_animation(anim): animator.get_animation(anim).loop_mode=Animation.LOOP_LINEAR
				play_anim("Idle")

func play_anim(name: String):
	if is_instance_valid(animator) and animator.has_animation(name) and animator.current_animation!=name:
		animator.play(name,0.15)

func setup_navigation():
	pathfinder.region=Rect2i(-10,-9,21,19)
	pathfinder.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	pathfinder.update()
	for x in range(-10,11):
		for z in range(-9,10):
			if (z>=6 and abs(abs(x)-5)<=2) or (x>=9 and z>=-4 and z<=2):
				pathfinder.set_point_solid(Vector2i(x,z))

func refresh_land():
	for i in range(plots.size()):
		plots[i].base.material_override=mat(Color("#774b3b") if allowed(i) else Color("#485b51"))

func allowed(i: int) -> bool:
	return i < min(30,12+(land-1)*6)

func plant_visual(i: int):
	var p=plots[i]
	if is_instance_valid(p.plant): p.plant.queue_free()
	p.plant=null
	if p.seed<0:return
	var n=Node3D.new()
	p.node.add_child(n)
	p.plant=n
	var col=COLORS[p.seed]
	tube(n,Vector3(0,.36,0),.045,.055,.72,Color("#78c975"))
	for side in [-1,1]:
		var leaf=ball(n,Vector3(side*.22,.48,0),Vector3(.48,.14,.25),Color("#58be7c"))
		leaf.rotation_degrees.z=side*35
	ball(n,Vector3(0,.82,0),Vector3(.48,.53,.48),col,1.1 if p.seed>0 else .15)
	if p.seed>1:
		for k in range(5):
			var a=k*TAU/5
			ball(n,Vector3(cos(a)*.23,.83,sin(a)*.23),Vector3(.27,.19,.27),col,1.6)
	n.scale=Vector3.ONE*max(.18,min(1.0,p.age/GROW[p.seed]))
	n.position.y=.24

func make_ui():
	var canvas=CanvasLayer.new()
	add_child(canvas)
	var root=Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root)
	var theme=Theme.new()
	theme.default_font_size=19
	root.theme=theme
	var header=PanelContainer.new()
	header.position=Vector2(20,16)
	header.custom_minimum_size=Vector2(670,74)
	header.add_theme_stylebox_override("panel",style(Color("#172c36e8")))
	root.add_child(header)
	var v=VBoxContainer.new()
	header.add_child(v)
	hud=Label.new()
	hud.add_theme_font_size_override("font_size",24)
	v.add_child(hud)
	objective=Label.new()
	objective.modulate=Color("#bfe6b9")
	v.add_child(objective)
	status=Label.new()
	status.position=Vector2(24,100)
	status.add_theme_font_size_override("font_size",19)
	status.modulate=Color("#fff1c4")
	root.add_child(status)
	var right=VBoxContainer.new()
	right.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	right.position=Vector2(-218,18)
	right.custom_minimum_size=Vector2(198,0)
	root.add_child(right)
	button(right,"PENGATURAN",show_settings)
	button(right,"TOKO & UPGRADE",show_shop)
	button(right,"JUAL PANEN",sell_all)
	var zoom_bar = HBoxContainer.new()
	zoom_bar.add_theme_constant_override("separation", 6)
	right.add_child(zoom_bar)
	var minus = Button.new()
	minus.text = "−"
	minus.tooltip_text = "Zoom out"
	minus.custom_minimum_size = Vector2(52,48)
	minus.add_theme_stylebox_override("normal",style(Color("#315e5b")))
	minus.pressed.connect(func(): set_zoom(zoom_factor / 1.3))
	zoom_bar.add_child(minus)
	var reset = Button.new()
	reset.tooltip_text = "Reset zoom"
	reset.custom_minimum_size = Vector2(70,48)
	reset.add_theme_stylebox_override("normal",style(Color("#315e5b")))
	reset.pressed.connect(func(): set_zoom(1.0))
	zoom_bar.add_child(reset)
	zoom_label = Label.new()
	zoom_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zoom_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	zoom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	zoom_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reset.add_child(zoom_label)
	set_zoom(zoom_factor)
	var plus = Button.new()
	plus.text = "+"
	plus.tooltip_text = "Zoom in"
	plus.custom_minimum_size = Vector2(52,48)
	plus.add_theme_stylebox_override("normal",style(Color("#315e5b")))
	plus.pressed.connect(func(): set_zoom(zoom_factor * 1.3))
	zoom_bar.add_child(plus)
	var footer=PanelContainer.new()
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_left=20
	footer.offset_right=-20
	footer.offset_top=-98
	footer.offset_bottom=-16
	footer.add_theme_stylebox_override("panel",style(Color("#162b35ed")))
	root.add_child(footer)
	var row=HBoxContainer.new()
	footer.add_child(row)
	seed_label=Label.new()
	seed_label.custom_minimum_size=Vector2(220,0)
	row.add_child(seed_label)
	button(row,"Ganti Benih",next_seed)
	button(row,"Istirahat",rest)
	button(row,"Simpan",func(): save_game(); say("Progres tersimpan"))
	var help=Label.new()
	help.text="Tap petak: tanam → siram → panen  •  Tap musuh: serang"
	help.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	help.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(help)
	panel=PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left=-250
	panel.offset_right=250
	panel.offset_top=-260
	panel.offset_bottom=260
	panel.add_theme_stylebox_override("panel",style(Color("#193341fa")))
	root.add_child(panel)
	menu=VBoxContainer.new()
	panel.add_child(menu)
	panel.hide()
	music=AudioStreamPlayer.new()
	add_child(music)
	music.stream=load("res://assets/music.wav")
	music.volume_db=-19
	music.finished.connect(func():
		if music_on: music.play())
	sound=AudioStreamPlayer.new()
	add_child(sound)
	sound.stream=load("res://assets/chime.wav")
	sound.volume_db=-13

func style(c: Color) -> StyleBoxFlat:
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(16)
	s.set_border_width_all(1)
	s.border_color=Color("#81b8a36f")
	s.content_margin_left=14
	s.content_margin_right=14
	s.content_margin_top=10
	s.content_margin_bottom=10
	return s

func button(parent: Node,text: String,cb: Callable):
	var b=Button.new()
	b.text=text
	b.custom_minimum_size=Vector2(128,43)
	b.add_theme_stylebox_override("normal",style(Color("#315e5b")))
	b.add_theme_stylebox_override("hover",style(Color("#487e70")))
	b.add_theme_stylebox_override("pressed",style(Color("#b08242")))
	b.pressed.connect(cb)
	parent.add_child(b)

func open_menu(title: String):
	for n in menu.get_children():
		menu.remove_child(n)
		n.queue_free()
	var l=Label.new()
	l.text=title
	l.add_theme_font_size_override("font_size",28)
	menu.add_child(l)
	panel.show()
	pause_game=true

func close_menu():
	panel.hide()
	pause_game=false

func show_settings():
	open_menu("PENGATURAN")
	button(menu,"Grafis: "+["Low","Medium","High","Ultra"][quality],func(): quality=(quality+1)%4; update_quality(); show_settings())
	button(menu,"Bloom: "+("ON" if bloom_on else "OFF"),func(): bloom_on=not bloom_on; update_quality(); show_settings())
	button(menu,"Intensitas glow: %.1f"%bloom_intensity,func(): bloom_intensity=1.0 if bloom_intensity>=2.5 else bloom_intensity+.5; update_quality(); show_settings())
	button(menu,"Musik: "+("ON" if music_on else "OFF"),toggle_music)
	button(menu,"Efek suara: "+("ON" if sfx_on else "OFF"),func(): sfx_on=not sfx_on; show_settings())
	button(menu,"Versi 1.1.0",tap_version)
	if unlocked:
		button(menu,"AI Autopilot: "+("ON" if ai else "OFF"),func(): ai=not ai; show_settings())
		button(menu,"Strategi AI: "+["Seimbang","Profit","Panen","Guardian","Progress"][ai_mode],func(): ai_mode=(ai_mode+1)%5; show_settings())
	button(menu,"Kembali",close_menu)

func toggle_music():
	music_on=not music_on
	if music_on: music.play()
	else: music.stop()
	show_settings()

func tap_version():
	taps+=1
	if taps>=7: unlocked=true
	show_settings()

func show_shop():
	open_menu("TOKO & UPGRADE")
	button(menu,"Alat Lv.%d → %d  |  %d koin"%[tool_grade,tool_grade+1,tool_grade*65],func(): upgrade("tool"); show_shop())
	button(menu,"Lumbung Lv.%d → %d  |  %d koin"%[barn,barn+1,barn*80],func(): upgrade("barn"); show_shop())
	button(menu,"Lahan Lv.%d  |  %d koin"%[land,land*110],func(): upgrade("land"); show_shop())
	button(menu,"Jual otomatis: "+("ON" if auto_sell else "OFF"),func(): auto_sell=not auto_sell; show_shop())
	button(menu,"Kembali",close_menu)

func upgrade(what: String):
	var cost=0
	if what=="tool":cost=tool_grade*65
	if what=="barn":cost=barn*80
	if what=="land":
		if land>=4: say("Lahan sudah maksimal"); return
		cost=land*110
	if coins<cost: say("Koin belum cukup"); return
	coins-=cost
	if what=="tool":tool_grade+=1
	if what=="barn":barn+=1
	if what=="land":
		land+=1
		refresh_land()
	award(8)
	say("Upgrade berhasil")

func update_quality():
	env.glow_enabled=bloom_on
	env.glow_intensity=bloom_intensity
	env.glow_bloom=[.06,.11,.20,.33][quality]
	sun.shadow_enabled=quality>0
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][quality]
	for i in range(particles.size()):
		particles[i][0].visible=i < [8,20,35,48][quality]
	glow_light.light_energy=[.8,1.2,1.6,2.0][quality]
	Engine.max_fps=[30,45,60,120][quality]

func say(s: String):
	if is_instance_valid(status): status.text=s

func next_seed():
	selected=(selected+1)%min(5,1+int((level-1)/3))
	update_hud()

func rest():
	stamina=100
	say("Energi pulih!")

func count_stock() -> int:
	var n=0
	for v in inventory:n+=int(v)
	return n

func sell_all():
	var total=0
	for i in range(5):
		total+=inventory[i]*VALUE[i]
		inventory[i]=0
	coins+=total
	if total>0: say("Panen terjual +%d koin"%total); chime()
	else: say("Lumbung kosong")

func award(n: int):
	xp+=n
	while xp>=goal():
		xp-=goal()
		level+=1
		coins+=25+level*5
		say("LEVEL %d! %s"%[level,biome()])
		chime()

func goal()->int: return 25+level*9
func biome()->String: return BIOMES[min(9,int((level-1)/10))] if level<=100 else "Endless Farm"
func chime():
	if sfx_on and is_instance_valid(sound):sound.play()

func update_hud():
	if not is_instance_valid(hud):return
	hud.text="GLOWSTEAD   •   Lv.%d   |   %d koin   |   Energi %d%%"%[level,coins,int(stamina)]
	objective.text="%s  •  XP %d/%d   •   Lumbung %d/%d   •   %s"%[biome(),xp,goal(),count_stock(),barn*12,"AI AKTIF" if ai else ("Malam" if sun.light_energy<.8 else "Siang")]
	seed_label.text="%s\n%d koin / benih"%[SEEDS[selected],PRICE[selected]]

func _unhandled_input(event):
	if pause_game:return
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_points[event.index] = event.position
			touch_starts[event.index] = event.position
			if touch_points.size() >= 2:
				touch_pinched = true
				var keys = touch_points.keys()
				pinch_distance = touch_points[keys[0]].distance_to(touch_points[keys[1]])
		else:
			if touch_points.has(event.index) and not touch_pinched and event.position.distance_to(touch_starts[event.index]) < 20.0:
				world_tap(event.position)
			clear_touch(event.index)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenDrag and touch_points.has(event.index):
		touch_points[event.index] = event.position
		if touch_points.size() >= 2:
			var keys = touch_points.keys()
			var distance: float = touch_points[keys[0]].distance_to(touch_points[keys[1]])
			if pinch_distance > 5.0: set_zoom(zoom_factor * distance / pinch_distance)
			pinch_distance = distance
			touch_pinched = true
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: set_zoom(zoom_factor * 1.15)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN: set_zoom(zoom_factor / 1.15)
		elif event.button_index == MOUSE_BUTTON_LEFT: world_tap(event.position)
		get_viewport().set_input_as_handled()

func world_tap(pos: Vector2):
	var from=camera.project_ray_origin(pos)
	var direction=camera.project_ray_normal(pos)
	if abs(direction.y)<.001:return
	var hit=from+direction*(-from.y/direction.y)
	var best=1.28
	var id=-1
	for i in range(enemies.size()):
		var d=hit.distance_to(enemies[i].node.position)
		if d<best:best=d;id=i
	if id>=0:
		order("enemy",id,enemies[id].node.position)
		return
	best=1.1
	id=-1
	for i in range(plots.size()):
		var d=hit.distance_to(plots[i].node.position)
		if d<best:best=d;id=i
	if id>=0:
		if not allowed(id):say("Upgrade lahan untuk membuka petak ini");return
		order("plot",id,plots[id].node.position)
	else:order("walk",-1,Vector3(clamp(hit.x,-10,10),0,clamp(hit.z,-9,9)))

func order(kind: String,i: int,p: Vector3):
	action=kind
	target=i
	destination=p
	moving=true
	waypoints.clear()
	var start=Vector2i(roundi(player.position.x),roundi(player.position.z))
	var end=Vector2i(roundi(p.x),roundi(p.z))
	if pathfinder.is_in_boundsv(start) and pathfinder.is_in_boundsv(end) and not pathfinder.is_point_solid(start) and not pathfinder.is_point_solid(end):
		waypoints.assign(pathfinder.get_id_path(start,end,true))
		if not waypoints.is_empty(): waypoints.pop_front()
	play_anim("Running_A")

func do_action():
	play_anim("Interact" if action=="plot" else "1H_Melee_Attack_Chop" if action=="enemy" else "Idle")
	if action=="plot" and target>=0 and target<plots.size():
		var p=plots[target]
		if stamina<3:say("Energi habis. Istirahat dulu.");return
		if p.seed<0:
			if coins<PRICE[selected]:say("Koin tidak cukup");return
			coins-=PRICE[selected];p.seed=selected;p.age=0.0;p.water=false
			plant_visual(target);say("Menanam "+SEEDS[selected]);award(1)
		elif not p.water:
			p.water=true;say("Disiram! Tanaman mulai tumbuh")
		elif p.age>=GROW[p.seed]:
			if count_stock()>=barn*12:say("Lumbung penuh. Jual hasil panen.");return
			inventory[p.seed]+=1; harvests+=1;award(7+p.seed*3)
			say("Panen "+SEEDS[p.seed]);p.seed=-1;p.age=0.0;p.water=false;plant_visual(target)
			if auto_sell:sell_all()
		else:say("Tumbuh %d%%"%int(100*p.age/GROW[p.seed]));return
		stamina=max(0,stamina-max(1,5-tool_grade));chime()
	elif action=="enemy" and target>=0 and target<enemies.size():
		var e=enemies[target]
		e.hp-=tool_grade
		if e.hp<=0:
			e.node.queue_free();enemies.remove_at(target);coins+=12+level;award(8);say("Monster diusir!");chime()
		else:say("Serang lagi!")
	action=""

func spawn_enemy():
	if enemies.size()>=min(5,1+int(level/6)):return
	var n=Node3D.new()
	add_child(n)
	n.position=Vector3(rng.randf_range(-8,8),0,-7.7)
	ball(n,Vector3(0,.38,0),Vector3(.78,.72,.75),Color("#9558ae"),.20)
	for x in [-.15,.15]:
		ball(n,Vector3(x,.48,.34),Vector3(.11,.13,.08),Color("#fff0a0"),1.7)
	tube(n,Vector3(0,.88,0),0,.21,.35,Color("#d68bd7"))
	enemies.append({"node":n,"hp":1+int(level/10),"timer":0.0})

func ai_decide():
	if stamina<15:rest();return
	if count_stock()>=barn*10:sell_all();return
	if enemies.size()>0 and (ai_mode==3 or ai_mode==0 or enemies[0].timer>7):
		order("enemy",0,enemies[0].node.position);return
	if ai_mode==1 and count_stock()>3:sell_all();return
	if ai_mode==4 and coins>tool_grade*65+20 and tool_grade<5:upgrade("tool");return
	if land<4 and coins>land*110+60 and level>=land*3:upgrade("land");return
	var best=-1
	var best_score=-10000.0
	for i in range(plots.size()):
		if not allowed(i):continue
		var p=plots[i]
		var s=-1000.0
		if p.seed>=0:
			if not p.water:s=65.0
			elif p.age>=GROW[p.seed]:s=100.0
		elif coins>=PRICE[selected]:s=35.0
		s-=player.position.distance_to(p.node.position)*1.5
		if s>best_score:best_score=s;best=i
	if best>=0 and best_score>0:
		if plots[best].seed<0 and ai_mode==1:
			selected=min(4, int((level-1)/3))
			while selected>0 and coins<PRICE[selected]*3:selected-=1
		order("plot",best,plots[best].node.position)
	elif count_stock()>0:sell_all()
	elif enemies.size()>0:order("enemy",0,enemies[0].node.position)

func _process(delta):
	update_zoom_camera(delta)
	if pause_game:return
	clock+=delta
	var daylight=(sin(clock*.035-0.9)+1.0)*.5
	sun.light_energy=.18+daylight*2.15
	moon.light_energy=.35+(1-daylight)*.9
	env.ambient_light_energy=.33+daylight*.36
	env.background_color=Color("#111a38").lerp(Color("#759c9c"),daylight*.65)
	for p in plots:
		if p.seed>=0 and p.water:
			p.age=min(GROW[p.seed],p.age+delta*(1.0+tool_grade*.10))
			if is_instance_valid(p.plant):p.plant.scale=Vector3.ONE*max(.18,p.age/GROW[p.seed])
	for i in range(particles.size()):
		var f=particles[i]
		f[0].position=f[1]+Vector3(sin(clock*.8+f[2])*.45,cos(clock*.7+f[2])*.3,sin(clock*.63+f[2])*.4)
	enemy_clock+=delta
	if enemy_clock>max(8,24-level*.17):
		enemy_clock=0
		spawn_enemy()
	for e in enemies:
		e.timer+=delta
		var n=e.node
		var dest=Vector3(0,0,-2)
		n.position=n.position.move_toward(dest,delta*.4)
		n.position.y=abs(sin(clock*4+e.timer))*.12
		if e.timer>13:
			e.timer=0
			for p in plots:
				if p.seed>=0 and p.water and p.age<GROW[p.seed]:
					p.age=max(0.0,p.age-3.0);say("Monster merusak tanaman!");break
	if moving:
		if action=="enemy" and target>=0 and target<enemies.size():destination=enemies[target].node.position
		var flat=Vector3(destination.x,0,destination.z)
		if not waypoints.is_empty() and action!="enemy":
			var wp=waypoints[0]
			var next=Vector3(wp.x,0,wp.y)
			if next.distance_to(player.position)<.35: waypoints.pop_front()
			else: flat=next
		var diff=flat-player.position
		if diff.length()<.56 and waypoints.is_empty():
			moving=false;body.position.y=0;do_action()
		else:
			player.position=player.position.move_toward(flat,delta*(3.6+tool_grade*.17))
			body.rotation.y=atan2(diff.x,diff.z)
			body.position.y=abs(sin(clock*12))*.10
	else:
		if not is_instance_valid(animator) or not animator.is_playing(): play_anim("Idle")
		body.position.y=sin(clock*2)*.025
		if ai:ai_decide()
	save_clock+=delta
	if save_clock>12:save_clock=0;save_game()
	update_hud()

func save_game():
	var a=[]
	for p in plots:a.append([p.seed,p.age,p.water])
	var f=FileAccess.open(storage,FileAccess.WRITE)
	if f:f.store_string(JSON.stringify({"coins":coins,"level":level,"xp":xp,"harvests":harvests,"tool":tool_grade,"barn":barn,"land":land,"inventory":inventory,"quality":quality,"ai":ai,"unlocked":unlocked,"mode":ai_mode,"bloom":bloom_on,"intensity":bloom_intensity,"music":music_on,"sfx":sfx_on,"auto_sell":auto_sell,"zoom":zoom_factor,"plots":a}))

var saved_plots: Array=[]
func load_game():
	if not FileAccess.file_exists(storage):return
	var f=FileAccess.open(storage,FileAccess.READ)
	var d=JSON.parse_string(f.get_as_text())
	if not d is Dictionary:return
	coins=int(d.get("coins",80));level=int(d.get("level",1));xp=int(d.get("xp",0));harvests=int(d.get("harvests",0))
	tool_grade=int(d.get("tool",1));barn=int(d.get("barn",1));land=int(d.get("land",1))
	inventory=d.get("inventory",[0,0,0,0,0]);quality=int(d.get("quality",2));ai=d.get("ai",false);unlocked=d.get("unlocked",false);ai_mode=int(d.get("mode",0))
	bloom_on=d.get("bloom",true);bloom_intensity=float(d.get("intensity",1.5));music_on=d.get("music",true);sfx_on=d.get("sfx",true);auto_sell=d.get("auto_sell",false)
	zoom_factor=clampf(float(d.get("zoom",1.0)), MIN_ZOOM, MAX_ZOOM)
	saved_plots=d.get("plots",[])

func load_plots():
	for i in range(min(plots.size(),saved_plots.size())):
		var a=saved_plots[i]
		plots[i].seed=int(a[0]);plots[i].age=float(a[1]);plots[i].water=a[2];plant_visual(i)
