extends Node3D

const SEEDS = ["Sunroot", "Moonberry", "Crystal Bloom", "Starfruit", "Aurora Lily"]
const PRICE = [3, 7, 15, 27, 45]
const VALUE = [13, 25, 49, 85, 145]
const GROW = [9.0, 14.0, 19.0, 25.0, 32.0]
const BIOMES = ["Green Valley","Golden Meadow","Whispering Forest","Crystal Lake","Frozen Highlands","Crimson Desert","Mystic Swamp","Enchanted Village","Celestial Garden","Eternal Farm"]
const COLORS = [Color("#ffb647"),Color("#d98bff"),Color("#5ae9ff"),Color("#ff6ca0"),Color("#c6ff92")]
const CHAR_NAMES=["Celeste","Kael","Arlo","Finn","Aurora","Luna"]
const CHAR_ROLES=["Penyihir","Ksatria","Petualang","Pemburu","Penjelajah","Petani"]
const CHAR_ASSETS=["player","knight","barbarian","rogue","hooded",""]
const WEAPONS=["Pedang","Kapak","Tongkat Sihir","Busur","Palu","Belati"]
const WEAPON_DAMAGE=[16,22,13,12,27,10]
const WEAPON_RANGE=[1.35,1.5,3.9,4.8,1.65,1.15]
const WEAPON_SPEED=[.63,.85,.8,.72,1.05,.36]
const ELEMENTS=["Normal","Api","Es","Petir","Racun"]
const FISH_NAMES=["Sunfish","Silver Minnow","Pink Koi","River Perch","Golden Carp","Blue Tang","Pearl Guppy","Amber Trout","Coral Bream","Rain Bass","Jade Catfish","Moon Koi","Cloud Eel","Frost Salmon","Ruby Betta","Firefin","Mint Angelfish","Shadow Pike","Crystal Chub","Lotus Carp","Thunderfin","Starlight Koi","Aurora Trout","Dream Eel","Glitter Ray","Prism Bass","Ghostfish","Dragon Koi","Astral Carp","Celestial Leviathan"]
var hero_index=0
var weapon_index=0
var weapon_levels: Array=[1,1,1,1,1,1]
var weapon_element=0
var weapon_node: Node3D
var weapon_mount: Node3D
var hero_model: Node3D
var face_eyes: Array=[]
var face_mouth: MeshInstance3D
var portrait: TextureRect
var mood_label: Label
var mood="normal"
var mood_time=0.0
var blink_clock=0.0
var last_portrait=""
var estate=0
var expansion_nodes: Array=[]
var rod_level=1
var fish_collection: Dictionary={}
var fishing_state=0
var fishing_timer=0.0
var fishing_wait=0.0
var bobber: Node3D
var fish_panel: PanelContainer
var fish_prompt: Label
var fish_button: Button
var fish_meter: ProgressBar
var pond_fish: Array=[]
var wild_animals: Array=[]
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
var camera_free = false
var free_focus = Vector3.ZERO
var drag_player = false
var drag_button: Button
var touch_dragged = false
var mouse_down = false
var mouse_dragged = false
var mouse_start = Vector2.ZERO
var last_tap_time = -10.0
var last_tap_pos = Vector2.ZERO
var hp = 100.0
var attack_cooldown = 0.0
var shake_time=0.0
var lightning_time=0.0
var crit_chance = 0.2
var kills = 0
var crystals = 0
var fertilizer = 0
var crate_clock = 0.0
var crates: Array = []
var animals: Array = []
var monster_serial = 0
var boss_spawned = 0
var dragon_owned = false
var dragon: Node3D
var dragon_clock = 0.0
var animal_clock = 0.0
var event_clock = 0.0
var event_name = ""
var rain_time = 0.0
var rain_drops: Array = []
var water_ripples: Array = []
var effects: Array = []
var attack_sound: AudioStreamPlayer
var death_sound: AudioStreamPlayer
var loot_sound: AudioStreamPlayer
var hud_root: Control
var photo_button: Button
var photo_mode = false
var fish = 0
var farm_products = 0
var skill_points = 0
var combat_skill = 0
var farm_skill = 0
var merchant_timer = 0.0
var merchant: Node3D
var decorated = false
var offline_seconds = 0.0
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
	rng.randomize()
	setup_living_farm()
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
	var desired_focus = free_focus if camera_free else Vector3(0,0,-0.6).lerp(player.position + Vector3(0,0.8,0), follow)
	camera_focus = camera_focus.lerp(desired_focus, blend)
	camera.position = camera_origin + camera_focus - Vector3(0,0,-0.6)
	if shake_time>0:
		camera.position+=Vector3(sin(clock*90)*.045,cos(clock*77)*.035,0)*minf(1,shake_time*10)
	camera.look_at(camera_focus)

func clear_touch(index: int):
	touch_points.erase(index)
	touch_starts.erase(index)
	if touch_points.is_empty():
		touch_pinched = false
		touch_dragged = false
		pinch_distance = 0.0

func ground_at(pos: Vector2) -> Vector3:
	var origin = camera.project_ray_origin(pos)
	var direction = camera.project_ray_normal(pos)
	if abs(direction.y)<.001: return Vector3.ZERO
	return origin+direction*(-origin.y/direction.y)

func pan_camera(previous: Vector2, current: Vector2):
	if not camera_free:
		free_focus=camera_focus
		camera_free=true
	var shift=ground_at(previous)-ground_at(current)
	free_focus.x=clampf(free_focus.x+shift.x,-24 if estate>=1 else -13,13)
	free_focus.z=clampf(free_focus.z+shift.z,-24 if estate>=2 else -12,12)

func follow_player():
	camera_free=false
	say("Kamera mengikuti karakter")

func drag_motion(previous: Vector2,current: Vector2):
	if drag_player:
		var shift=ground_at(current)-ground_at(previous)
		if shift.length()>.01:
			var dest=player.position+shift.normalized()*2.0
			order("walk",-1,clamp_world(dest))
	else: pan_camera(previous,current)

func toggle_drag():
	drag_player=not drag_player
	drag_button.text="Drag: GERAK" if drag_player else "Drag: KAMERA"
	if drag_player:follow_player()

func toggle_photo():
	photo_mode=not photo_mode
	hud_root.visible=not photo_mode
	photo_button.text="Kembali" if photo_mode else "Foto"

func _input(event):
	# Release over a HUD control may be consumed; clean up after normal input dispatch.
	if event is InputEventScreenTouch and not event.pressed:
		clear_touch.call_deferred(event.index)
	if event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		clear_mouse.call_deferred()


func clear_mouse():
	mouse_down=false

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
	make_pond()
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
	build_expansion(0,Vector3(-17,0,-1))
	build_expansion(1,Vector3(-1,0,-17))
	load_plots()
	refresh_land()
	refresh_expansion()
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
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	animator=null
	weapon_node=null
	weapon_mount=null
	face_eyes.clear()
	face_mouth=null
	if hero_index<5:
		var path="res://assets/"+CHAR_ASSETS[hero_index]+".glb"
		if ResourceLoader.exists(path):
			var model=load(path)
			if model is PackedScene:
				hero_model=model.instantiate()
				body.add_child(hero_model)
				hero_model.scale=Vector3.ONE*.82
				animator=hero_model.find_child("AnimationPlayer",true,false) as AnimationPlayer
				if animator:
					for anim in ["Idle","Running_A","Walking_A"]:
						if animator.has_animation(anim): animator.get_animation(anim).loop_mode=Animation.LOOP_LINEAR
					play_anim("Idle")
				var skeleton=find_skeleton(hero_model)
				if skeleton:
					var attach=BoneAttachment3D.new()
					skeleton.add_child(attach)
					attach.bone_name="hand.r" if skeleton.find_bone("hand.r")>=0 else "handslot.r"
					weapon_mount=attach
				hide_equipment(hero_model)
	else:
		# Original chibi Luna: soft rounded proportions, eyes, blush and flower hair clip.
		hero_model=Node3D.new()
		body.add_child(hero_model)
		var skin=Color("#ffd4b8")
		var hair=Color("#9d604a")
		var cloth=Color("#74b399")
		ball(hero_model,Vector3(0,.72,0),Vector3(.63,.69,.48),cloth)
		tube(hero_model,Vector3(0,.42,0),.24,.42,.35,Color("#6c977e"))
		ball(hero_model,Vector3(0,1.28,-.02),Vector3(.91,.86,.85),hair)
		ball(hero_model,Vector3(0,1.23,.10),Vector3(.79,.69,.69),skin)
		for x in [-.16,.16]:
			face_eyes.append(ball(hero_model,Vector3(x,1.27,.413),Vector3(.115,.152,.045),Color("#493543")))
			ball(hero_model,Vector3(x-.024,1.30,.439),Vector3(.039,.047,.018),Color.WHITE,.12)
			ball(hero_model,Vector3(x*1.65,1.13,.36),Vector3(.13,.055,.035),Color("#f69a9e"))
			ball(hero_model,Vector3(x,.20,.08),Vector3(.29,.22,.36),Color("#8f6247"))
			ball(hero_model,Vector3(x*2.1,.68,.05),Vector3(.22,.41,.23),skin)
			ball(hero_model,Vector3(x*2.4,1.04,-.17),Vector3(.35,.75,.40),hair)
		face_mouth=ball(hero_model,Vector3(0,1.13,.442),Vector3(.11,.034,.018),Color("#b96576"))
		for i in range(5):
			var a=i*TAU/5
			ball(hero_model,Vector3(.30+cos(a)*.08,1.57+sin(a)*.08,.26),Vector3(.13,.13,.08),Color("#ffb6c9"),.3)
		ball(hero_model,Vector3(.30,1.57,.32),Vector3(.085,.085,.06),Color("#ffdf86"),.5)
	if not is_instance_valid(weapon_mount):
		weapon_mount=Node3D.new()
		body.add_child(weapon_mount)
		weapon_mount.position=Vector3(.43,.73,.25)
	make_weapon()

func find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:return n
	for c in n.get_children():
		var found=find_skeleton(c)
		if found:return found
	return null

func hide_equipment(n: Node):
	var low=str(n.name).to_lower()
	for word in ["wand","staff","spellbook","sword","shield","axe","dagger","crossbow","hammer"]:
		if word in low and n is MeshInstance3D:n.visible=false
	for c in n.get_children():hide_equipment(c)

func choose_hero(i: int):
	hero_index=clampi(i,0,5)
	create_chibi()
	set_mood("happy",2)
	save_game()
	say(CHAR_NAMES[hero_index]+" siap bertualang!")

func play_anim(name: String):
	if is_instance_valid(animator) and animator.has_animation(name) and animator.current_animation!=name:
		animator.play(name,0.15)

func setup_navigation():
	pathfinder.region=Rect2i(-23,-23,35,33)
	pathfinder.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	pathfinder.update()
	for x in range(-23,12):
		for z in range(-23,10):
			if (z>=6 and abs(abs(x)-5)<=2) or (x>=9 and z>=-4 and z<=2):
				pathfinder.set_point_solid(Vector2i(x,z))

func refresh_land():
	for i in range(plots.size()):
		plots[i].base.material_override=mat(Color("#774b3b") if allowed(i) else Color("#485b51"))

func allowed(i: int) -> bool:
	return i < min(30,12+(land-1)*6) if i<30 else i < 30+estate*12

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
	hud_root=root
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
	var headrow=HBoxContainer.new()
	header.add_child(headrow)
	portrait=TextureRect.new()
	portrait.custom_minimum_size=Vector2(84,84)
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	headrow.add_child(portrait)
	var v=VBoxContainer.new()
	headrow.add_child(v)
	mood_label=Label.new()
	mood_label.add_theme_font_size_override("font_size",16)
	mood_label.modulate=Color("#ffd5a6")
	v.add_child(mood_label)
	hud=Label.new()
	hud.add_theme_font_size_override("font_size",24)
	v.add_child(hud)
	objective=Label.new()
	objective.modulate=Color("#bfe6b9")
	v.add_child(objective)
	status=Label.new()
	status.position=Vector2(24,128)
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
	reset.pressed.connect(func(): set_zoom(1.0); follow_player())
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
	drag_button=Button.new()
	drag_button.text="Drag: KAMERA"
	drag_button.custom_minimum_size=Vector2(198,43)
	drag_button.add_theme_stylebox_override("normal",style(Color("#315e5b")))
	drag_button.pressed.connect(toggle_drag)
	right.add_child(drag_button)
	button(right,"IKUTI CHIBI",follow_player)
	button(right,"AKTIVITAS",show_activities)
	button(right,"KARAKTER",show_characters)
	button(right,"BENGKEL",show_weapons)
	button(right,"EKSPANSI",show_expansions)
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
	photo_button=Button.new()
	photo_button.text="Foto"
	photo_button.position=Vector2(20,162)
	photo_button.custom_minimum_size=Vector2(90,40)
	photo_button.add_theme_stylebox_override("normal",style(Color("#315e5b")))
	photo_button.pressed.connect(toggle_photo)
	canvas.add_child(photo_button)
	menu=VBoxContainer.new()
	panel.add_child(menu)
	panel.hide()
	make_fishing_ui(root)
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
	attack_sound=make_audio("res://assets/attack.wav",-10)
	death_sound=make_audio("res://assets/defeat.wav",-10)
	loot_sound=make_audio("res://assets/loot.wav",-12)

func make_audio(path: String,volume: float) -> AudioStreamPlayer:
	var a=AudioStreamPlayer.new()
	add_child(a)
	a.stream=load(path)
	a.volume_db=volume
	return a

func play_sfx(a: AudioStreamPlayer):
	if sfx_on and is_instance_valid(a):a.play()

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
	button(menu,"Versi 1.3.0",tap_version)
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
	var low=s.to_lower()
	if "dikalahkan" in low or "panen " in low or "berhasil" in low or "tertangkap" in low or "menetas" in low:set_mood("happy",2.1)
	elif "peti" in low or "meteor" in low:set_mood("surprise",1.7)
	elif "pingsan" in low or "merusak" in low:set_mood("sad",2.7)
	elif "energi habis" in low:set_mood("tired",2)

func next_seed():
	selected=(selected+1)%min(5,1+int((level-1)/3))
	update_hud()

func rest():
	stamina=100
	hp=100
	say("Energi dan HP pulih!")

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
		skill_points+=1
		coins+=25+level*5
		say("LEVEL %d! %s"%[level,biome()])
		chime()

func goal()->int: return 25+level*9
func biome()->String: return BIOMES[min(9,int((level-1)/10))] if level<=100 else "Endless Farm"
func chime():
	if sfx_on and is_instance_valid(sound):sound.play()

func update_hud():
	update_portrait(0.0)
	if not is_instance_valid(hud):return
	hud.text="GLOWSTEAD   •   Lv.%d   |   %d koin   |   Energi %d%%  |  HP %d"%[level,coins,int(stamina),int(hp)]
	objective.text="%s  •  XP %d/%d   •   Lumbung %d/%d   •   %s"%[biome(),xp,goal(),count_stock(),barn*12,"AI AKTIF" if ai else ("Malam" if sun.light_energy<.8 else "Siang")]
	seed_label.text="%s | Kristal %d\n%d koin / benih"%[SEEDS[selected],crystals,PRICE[selected]]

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
			if touch_points.has(event.index) and not touch_pinched and not touch_dragged and event.position.distance_to(touch_starts[event.index]) < 20.0:
				handle_tap(event.position)
			clear_touch(event.index)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenDrag and touch_points.has(event.index):
		var previous: Vector2 = touch_points[event.index]
		touch_points[event.index] = event.position
		if touch_points.size() >= 2:
			var keys = touch_points.keys()
			var distance: float = touch_points[keys[0]].distance_to(touch_points[keys[1]])
			if pinch_distance > 5.0: set_zoom(zoom_factor * distance / pinch_distance)
			pinch_distance = distance
			touch_pinched = true
		elif not touch_pinched and (touch_dragged or event.position.distance_to(touch_starts[event.index])>12):
			touch_dragged=true
			drag_motion(previous,event.position)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP: set_zoom(zoom_factor * 1.15)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN: set_zoom(zoom_factor / 1.15)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				mouse_down=true
				mouse_dragged=false
				mouse_start=event.position
			else:
				if mouse_down and not mouse_dragged:handle_tap(event.position)
				mouse_down=false
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and mouse_down and event.device != InputEvent.DEVICE_ID_EMULATION:
		if mouse_dragged or event.position.distance_to(mouse_start)>12:
			mouse_dragged=true
			drag_motion(event.position-event.relative,event.position)
		get_viewport().set_input_as_handled()

func handle_tap(pos: Vector2):
	if clock-last_tap_time<.35 and last_tap_pos.distance_to(pos)<35 and camera.unproject_position(player.position+Vector3(0,1,0)).distance_to(pos)<100:
		follow_player()
		last_tap_time=-10
		return
	last_tap_time=clock
	last_tap_pos=pos
	world_tap(pos)

func world_tap(pos: Vector2):
	# Use projected model center as well as ground point so tapping the face or bar works at close zoom.
	var closest=-1
	var screen_dist=38.0+zoom_factor*16
	for i in range(enemies.size()):
		var e=enemies[i]
		var center=camera.unproject_position(e.node.position+Vector3(0,.65,0))
		var d=pos.distance_to(center)
		if d<screen_dist:
			closest=i
			screen_dist=d
	if closest>=0:
		order("enemy",closest,enemies[closest].node.position)
		return
	var from=camera.project_ray_origin(pos)
	var direction=camera.project_ray_normal(pos)
	if abs(direction.y)<.001:return
	var hit=from+direction*(-from.y/direction.y)
	var best=1.28
	var id=-1
	for i in range(crates.size()):
		if hit.distance_to(crates[i].node.position)<1.25:
			order("crate",i,crates[i].node.position)
			return
	for i in range(animals.size()):
		if hit.distance_to(animals[i].node.position)<1.1:
			order("animal",i,animals[i].node.position)
			return
	if is_instance_valid(merchant) and hit.distance_to(merchant.position)<1.3:
		show_merchant()
		return
	if hit.x>7.9 and hit.x<11.3 and hit.z>-4.8 and hit.z<2.8:
		order("fish",-1,Vector3(8,0,hit.z))
		return
	for i in range(enemies.size()):
		var d=hit.distance_to(enemies[i].node.position)
		if d<best:best=d;id=i
	if id>=0:
		order("enemy",id,enemies[id].node.position)
		return
	best=1.1
	id=-1
	for i in range(plots.size()):
		if i>=30 and not allowed(i):continue
		var d=hit.distance_to(plots[i].node.position)
		if d<best:best=d;id=i
	if id>=0:
		if not allowed(id):say("Upgrade lahan untuk membuka petak ini");return
		order("plot",id,plots[id].node.position)
	else:order("walk",-1,clamp_world(hit))

func order(kind: String,i: int,p: Vector3):
	if fishing_state>0:cancel_fishing()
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
	play_anim("Interact" if action=="plot" else "Idle")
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
		if attack_cooldown>0:
			moving=true
			return
		strike(target)
		return
	elif action=="crate" and target>=0 and target<crates.size():open_crate(target)
	elif action=="animal" and target>=0 and target<animals.size():care_animal(target)
	elif action=="fish":start_fishing()
	action=""

func make_label(parent: Node3D,txt: String,pos: Vector3,col: Color=Color.WHITE,size: int=32) -> Label3D:
	var l=Label3D.new()
	l.text=txt
	l.position=pos
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size=size
	l.pixel_size=.008
	l.modulate=col
	l.outline_size=8
	parent.add_child(l)
	return l

func spawn_enemy(force_kind: int=-1):
	if enemies.size()>=min(7,2+int(level/5)):return
	var kind=rng.randi_range(0,5) if force_kind<0 else force_kind
	var elite=rng.randf()<.13
	var boss=level>=10 and level%10==0 and boss_spawned!=level
	if boss:boss_spawned=level
	var names=["Fire Slime","Ice Slime","Venom Slime","Thunder Slime","Mushroom","Forest Golem","Night Spirit"]
	if force_kind<0 and sun.light_energy<.7 and rng.randf()<.4:kind=6
	var colors=[Color("#ff784a"),Color("#77dfff"),Color("#8ee55c"),Color("#e3baff"),Color("#ff7dad"),Color("#82a878"),Color("#b08cff")]
	var col: Color=colors[kind]
	var n=Node3D.new()
	add_child(n)
	n.position=Vector3(rng.randf_range(-8,8),0,rng.randf_range(-8,-6))
	var model=Node3D.new()
	n.add_child(model)
	if kind<=3:
		ball(model,Vector3(0,.40,0),Vector3(.9,.74,.87),col,.35)
		ball(model,Vector3(0,.55,.31),Vector3(.34,.16,.10),col.lightened(.25),.25)
		for x in [-.23,.23]:ball(model,Vector3(x,.25,.25),Vector3(.34,.25,.34),col.darkened(.15))
		if kind==0:tube(model,Vector3(0,.95,0),0,.28,.46,Color("#ffc26c"),1.4)
		elif kind==1:
			for x in [-.20,.20]:tube(model,Vector3(x,.87,0),0,.14,.4,Color("#b9faff"),1.1)
		elif kind==2:ball(model,Vector3(0,.86,0),Vector3(.28,.36,.28),Color("#c7ff8c"),1.3)
		else:tube(model,Vector3(0,.95,0),0,.23,.45,Color("#eac5ff"),1.7)
	elif kind==4:
		ball(model,Vector3(0,.38,0),Vector3(.55,.75,.52),Color("#fff0cd"))
		ball(model,Vector3(0,.92,0),Vector3(1.20,.60,1.15),col,.15)
		for x in [-.33,.33]:ball(model,Vector3(x,1.1,.25),Vector3(.25,.09,.19),Color("#ffefd5"),.2)
	elif kind==5:
		box(model,Vector3(0,.50,0),Vector3(.83,.8,.67),col.darkened(.25))
		ball(model,Vector3(0,1.00,0),Vector3(.76,.64,.68),col)
		for x in [-.55,.55]:ball(model,Vector3(x,.50,0),Vector3(.37,.65,.39),col.darkened(.22))
	else:
		ball(model,Vector3(0,.72,0),Vector3(.83,1.0,.73),col,.55)
		tube(model,Vector3(0,.22,0),.33,0,.62,col,.5)
	for x in [-.15,.15]:ball(model,Vector3(x,.55 if kind<5 else .91,.36),Vector3(.11,.15,.08),Color("#fff1b0"),1.2)
	var mult=1.65 if boss else (1.24 if elite else 1.0)
	model.scale=Vector3.ONE*mult
	var name_text=("BOSS " if boss else ("ELITE " if elite else ""))+names[kind]
	var max_hp=int((24+level*2+(9 if kind==5 else 0))*(3.2 if boss else (1.65 if elite else 1)))
	var label=make_label(n,name_text,Vector3(0,1.55*mult,0),Color("#ffd7a0"),30)
	var bar=make_label(n,"",Vector3(0,1.24*mult,0),Color("#88ffc1"),28)
	var e={"node":n,"model":model,"name":name_text,"hp":max_hp,"max_hp":max_hp,"timer":0.0,"attack":0.0,"speed":rng.randf_range(.45,1.05),"bar":bar,"elite":elite,"boss":boss,"kind":kind}
	enemies.append(e)
	refresh_enemy(e)

func refresh_enemy(e: Dictionary):
	var filled=clampi(ceili(float(e.hp)/e.max_hp*10),0,10)
	e.bar.text="━".repeat(filled)+"─".repeat(10-filled)+" %d/%d"%[maxi(0,e.hp),e.max_hp]
	e.bar.modulate=Color("#91ffb3") if filled>5 else (Color("#ffd37d") if filled>2 else Color("#ff757b"))

func flash(pos: Vector3,color: Color,amount: int=8):
	for i in range(amount if quality>1 else mini(4,amount)):
		var vel=Vector3(rng.randf_range(-1.5,1.5),rng.randf_range(.8,2.6),rng.randf_range(-1.5,1.5))
		var obj=ball(self,pos,Vector3.ONE*rng.randf_range(.08,.16),color,2.4)
		effects.append({"node":obj,"life":.55,"vel":vel})

func floating_damage(pos: Vector3,txt: String,col: Color):
	var l=make_label(self,txt,pos,col,48)
	effects.append({"node":l,"life":.85,"vel":Vector3(0,1.4,0)})

func strike(id: int,pet: bool=false):
	if id<0 or id>=enemies.size():return
	var e=enemies[id]
	var critical=not pet and rng.randf()<crit_chance+(weapon_levels[weapon_index]-1)*.012
	var dmg=5+combat_skill*2 if pet else (WEAPON_DAMAGE[weapon_index]+weapon_levels[weapon_index]*5+combat_skill*3)*(2 if critical else 1)
	if not pet and weapon_element>0:dmg+=4+weapon_levels[weapon_index]
	if not pet and weapon_element==2:e.speed=maxf(.25,e.speed*.72)
	e.hp-=dmg
	refresh_enemy(e)
	floating_damage(e.node.position+Vector3(0,1.6,0),("%d CRIT!" if critical else "%d")%dmg,Color("#ffe169") if critical else Color("#ffffff"))
	flash(e.node.position+Vector3(0,.55,0),Color("#ffdc8a"),12 if critical else 6)
	if pet: flash(e.node.position+Vector3(0,.5,0),Color("#9cffab"),5)
	if not pet:
		attack_cooldown=WEAPON_SPEED[weapon_index]
		shake_time=.17 if critical and quality>1 else .06
		make_slash(e.node.position)
		set_mood("focus",.85)
		play_anim("1H_Ranged_Shoot" if weapon_index==3 else ("Spellcast_Shoot" if weapon_index==2 else "1H_Melee_Attack_Chop"))
		if weapon_index==2 or weapon_index==3:launch_projectile(e.node.position)
		play_sfx(attack_sound)
		stamina=maxf(0,stamina-1)
	if e.hp<=0:
		var pos: Vector3=e.node.position
		flash(pos+Vector3(0,.6,0),Color("#a4faff"),18)
		var defeated: Node3D=e.node
		var anim=create_tween()
		anim.tween_property(defeated,"scale",Vector3.ZERO,.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		anim.tween_callback(defeated.queue_free)
		enemies.remove_at(id)
		kills+=1
		coins+=12+level*2+(35 if e.elite or e.boss else 0)
		award(8+(15 if e.boss else 0))
		play_sfx(death_sound)
		say(e.name+" dikalahkan!")
		if e.boss or e.elite or rng.randf()<.55:spawn_crate(pos,3 if e.boss else -1)
		if target==id and action=="enemy":
			moving=false
			action=""
			target=-1
		elif action=="enemy" and target>id:target-=1
	elif not pet:
		moving=true
		action="enemy"
		target=id

func make_slash(pos: Vector3):
	var arc=Node3D.new()
	add_child(arc)
	arc.position=pos+Vector3(0,.6,0)
	for i in range(9):
		var a=-1.35+i*.31
		ball(arc,Vector3(cos(a)*.9,sin(a)*.18,sin(a)*.9),Vector3(.30,.07,.15)*float(i+4)/8.0,weapon_color(),3.3)
	effects.append({"node":arc,"life":.22,"vel":Vector3(0,.9,0)})

func spawn_crate(pos: Vector3=Vector3(99,0,99),forced: int=-1):
	if crates.size()>=6:return
	var roll=rng.randf()*100
	var rarity=forced if forced>=0 else (0 if roll<50 else (1 if roll<78 else (2 if roll<93 else (3 if roll<99 else 4))))
	var cols=[Color("#a2b3b4"),Color("#7de89c"),Color("#73c9ff"),Color("#c58bff"),Color("#ffd566")]
	var n=Node3D.new()
	add_child(n)
	n.position=Vector3(rng.randf_range(-7,7),0,rng.randf_range(-7,5)) if pos.x>50 else Vector3(pos.x,0,pos.z)
	box(n,Vector3(0,.25,0),Vector3(.77,.44,.64),Color("#966145"))
	box(n,Vector3(0,.54,0),Vector3(.82,.20,.67),Color("#775039"))
	for x in [-.26,.26]:box(n,Vector3(x,.38,0),Vector3(.07,.66,.70),cols[rarity],.7)
	box(n,Vector3(0,.43,.35),Vector3(.17,.19,.09),cols[rarity],1.8)
	var glow=ball(n,Vector3(0,.82,0),Vector3(.16,.16,.16),cols[rarity],2.3)
	make_label(n,["COMMON","UNCOMMON","RARE","EPIC","LEGENDARY"][rarity],Vector3(0,1.05,0),cols[rarity],24)
	crates.append({"node":n,"rarity":rarity,"orb":glow})

func open_crate(id: int):
	if id<0 or id>=crates.size():return
	var c=crates[id]
	var r: int=c.rarity
	var gold=(r+1)*18+rng.randi_range(0,12)
	coins+=gold
	crystals+=r
	fertilizer+=1+r
	if r>=3 and not dragon_owned:
		dragon_owned=true
		create_dragon()
		say("Telur ajaib menetas! Mini Dragon bergabung")
	else:say("Peti dibuka! +%d koin, +%d kristal, +%d pupuk"%[gold,r,1+r])
	flash(c.node.position+Vector3(0,.5,0),Color("#ffd66a"),15+r*4)
	play_sfx(loot_sound)
	c.node.queue_free()
	crates.remove_at(id)
	award(4+r*4)

func ai_decide():
	if stamina<15 or hp<35:rest();return
	if crates.size()>0:
		var nearest=0
		for i in range(crates.size()):
			if player.position.distance_to(crates[i].node.position)<player.position.distance_to(crates[nearest].node.position):nearest=i
		order("crate",nearest,crates[nearest].node.position)
		return
	if not dragon_owned and crystals>=12:hatch_dragon();return
	if skill_points>0:
		buy_skill("combat" if ai_mode==3 else "farm")
		return
	if count_stock()>=barn*10:sell_all();return
	if enemies.size()>0 and (ai_mode==3 or ai_mode==0 or enemies[0].timer>7):
		var nearest=0
		for i in range(enemies.size()):
			if player.position.distance_to(enemies[i].node.position)<player.position.distance_to(enemies[nearest].node.position):nearest=i
		order("enemy",nearest,enemies[nearest].node.position);return
	if ai_mode==1 and count_stock()>3:sell_all();return
	for i in range(animals.size()):
		if animals[i].ready>=12:
			order("animal",i,animals[i].node.position)
			return
	if ai_mode==4 and coins>tool_grade*65+20 and tool_grade<5:upgrade("tool");return
	if weapon_levels[weapon_index]<6 and coins>weapon_price()+80 and (ai_mode==3 or ai_mode==4):
		upgrade_weapon();return
	if estate<2 and land>=4 and coins>estate_price()+120 and ai_mode==4:
		buy_estate();return
	if ai_mode==1 and fish<level*2 and rng.randf()<.035:
		order("fish",-1,Vector3(8,0,-1));return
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
	if pause_game:
		update_portrait(delta)
		return
	clock+=delta
	update_portrait(delta)
	update_fishing(delta)
	update_pond(delta)
	attack_cooldown=maxf(0,attack_cooldown-delta)
	shake_time=maxf(0,shake_time-delta)
	lightning_time=maxf(0,lightning_time-delta)
	crate_clock+=delta
	event_clock+=delta
	if crate_clock>32:
		crate_clock=0
		spawn_crate()
	if event_clock>55:
		event_clock=0
		var event=rng.randi_range(0,3)
		if event==0:
			rain_time=20
			say("Hujan turun: semua tanaman disiram!")
		elif event==1:
			spawn_crate(Vector3(99,0,99),rng.randi_range(2,4))
			say("Meteor ajaib menjatuhkan peti!")
		elif event==2:
			spawn_merchant()
			merchant_timer=33
			say("Pedagang keliling tiba!")
		else:
			spawn_enemy()
			spawn_enemy()
			say("Invasi monster!")
	if merchant_timer>0:
		merchant_timer-=delta
		if merchant_timer<=0 and is_instance_valid(merchant):
			merchant.queue_free()
			merchant=null
	rain_time=maxf(0,rain_time-delta)
	if rain_time>0 and rng.randf()<delta*.13:lightning_time=.15
	for drop in rain_drops:
		drop.visible=rain_time>0 and quality>0
		if drop.visible:
			drop.position.y-=delta*6
			if drop.position.y<.1:drop.position.y=5
	for i in range(water_ripples.size()):
		water_ripples[i].scale.x=.65+.25*sin(clock*1.8+i)
	for i in range(effects.size()-1,-1,-1):
		var fx=effects[i]
		fx.life-=delta
		if fx.life<=0:
			fx.node.queue_free()
			effects.remove_at(i)
		else:fx.node.position+=fx.vel*delta
	for c in crates:c.orb.position.y=.85+.12*sin(clock*3)
	for a in animals:
		a.timer-=delta
		a.ready=minf(12,a.ready+delta*.45)
		if a.timer<=0:
			a.timer=rng.randf_range(3,7)
			if sun.light_energy<.65:a.goal=a.home
			elif rng.randf()<.65:a.goal=Vector3(rng.randf_range(-20 if estate>=1 else -10,7),0,rng.randf_range(-20 if estate>=2 else -6,4))
			else:a.goal=a.home+Vector3(rng.randf_range(-2,2),0,rng.randf_range(-1,1))
		var diff: Vector3=a.goal-a.node.position
		if diff.length()>.08:
			a.node.position=a.node.position.move_toward(a.goal,delta*(.8 if int(a.kind)>=5 else .55))
			a.model.rotation.y=atan2(diff.x,diff.z)
			a.model.position.y=abs(sin(clock*8))*.05
	if is_instance_valid(dragon):
		var pet_pos=player.position+Vector3(1.15,.6+.17*sin(clock*4),.65)
		dragon.position=dragon.position.move_toward(pet_pos,delta*4)
		dragon_clock+=delta
		if dragon_clock>2.5 and enemies.size()>0:
			dragon_clock=0
			for i in range(enemies.size()):
				if dragon.position.distance_to(enemies[i].node.position)<4:
					strike(i,true)
					break
	var daylight=(sin(clock*.035-0.9)+1.0)*.5
	sun.light_energy=(.18+daylight*2.15)*(.65 if rain_time>0 else 1.0)+lightning_time*22
	moon.light_energy=.35+(1-daylight)*.9
	env.fog_enabled=rain_time>0 and quality>=2
	env.fog_density=.012 if rain_time>0 else .0
	env.ambient_light_energy=.33+daylight*.36
	env.background_color=Color("#111a38").lerp(Color("#759c9c"),daylight*.65)
	for p in plots:
		if p.seed>=0 and rain_time>0:p.water=true
		if p.seed>=0 and p.water:
			p.age=min(GROW[p.seed],p.age+delta*(1.0+tool_grade*.10+farm_skill*.06))
			if is_instance_valid(p.plant):
				p.plant.scale=Vector3.ONE*max(.18,p.age/GROW[p.seed])
				p.plant.rotation.z=sin(clock*1.7+p.node.position.x)*.035
	for i in range(particles.size()):
		var f=particles[i]
		f[0].position=f[1]+Vector3(sin(clock*.8+f[2])*.45,cos(clock*.7+f[2])*.3,sin(clock*.63+f[2])*.4)
	enemy_clock+=delta
	if enemy_clock>max(5,15-level*.12):
		enemy_clock=0
		spawn_enemy()
	for e in enemies:
		e.timer+=delta
		var n=e.node
		var dest=player.position if n.position.distance_to(player.position)<4.5 else Vector3(0,0,-2)
		var flat_pos=Vector3(n.position.x,0,n.position.z)
		var dir=dest-flat_pos
		if dir.length()>.9:
			n.position=flat_pos.move_toward(dest,delta*e.speed)
			e.model.rotation.y=atan2(dir.x,dir.z)
		n.position.y=abs(sin(clock*4+e.timer))*.12
		e.attack-=delta
		if n.position.distance_to(player.position)<1.3 and e.attack<=0:
			e.attack=2.0
			hp=maxf(0,hp-(4+level*.12))
			set_mood("surprise",1.2)
			floating_damage(player.position+Vector3(0,1.6,0),"−HP",Color("#ff8b89"))
			if hp<=0:
				hp=100
				stamina=60
				coins=maxi(0,coins-10)
				player.position=Vector3(0,0,3.8)
				moving=false
				action=""
				say("Pingsan! Kembali ke rumah")
		if e.timer>13:
			e.timer=0
			for p in plots:
				if p.seed>=0 and p.water and p.age<GROW[p.seed]:
					p.age=max(0.0,p.age-3.0);say("Monster merusak tanaman!");break
	if moving:
		if action=="enemy" and target>=0 and target<enemies.size():destination=enemies[target].node.position
		if action=="animal" and target>=0 and target<animals.size():destination=animals[target].node.position
		var flat=Vector3(destination.x,0,destination.z)
		if not waypoints.is_empty() and action!="enemy":
			var wp=waypoints[0]
			var next=Vector3(wp.x,0,wp.y)
			if next.distance_to(player.position)<.35: waypoints.pop_front()
			else: flat=next
		var diff=flat-player.position
		if diff.length()<(float(WEAPON_RANGE[weapon_index]) if action=="enemy" else .56) and (waypoints.is_empty() or action=="enemy"):
			moving=false;body.position.y=0;do_action()
		else:
			player.position=player.position.move_toward(flat,delta*(3.6+tool_grade*.17))
			body.rotation.y=atan2(diff.x,diff.z)
			body.position.y=abs(sin(clock*12))*.10
	else:
		if not is_instance_valid(animator) or not animator.is_playing(): play_anim("Idle")
		body.position.y=sin(clock*2)*.025
		if ai and fishing_state==0:ai_decide()
	save_clock+=delta
	if save_clock>12:save_clock=0;save_game()
	update_hud()

func save_game():
	var a=[]
	for p in plots:a.append([p.seed,p.age,p.water])
	var f=FileAccess.open(storage+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify({"coins":coins,"level":level,"xp":xp,"harvests":harvests,"tool":tool_grade,"barn":barn,"land":land,"inventory":inventory,"quality":quality,"ai":ai,"unlocked":unlocked,"mode":ai_mode,"bloom":bloom_on,"intensity":bloom_intensity,"music":music_on,"sfx":sfx_on,"auto_sell":auto_sell,"zoom":zoom_factor,"hp":hp,"kills":kills,"crystals":crystals,"fertilizer":fertilizer,"dragon":dragon_owned,"fish":fish,"products":farm_products,"skill_points":skill_points,"combat_skill":combat_skill,"farm_skill":farm_skill,"decorated":decorated,"last_saved":Time.get_unix_time_from_system(),"hero":hero_index,"weapon":weapon_index,"weapon_levels":weapon_levels,"element":weapon_element,"estate":estate,"rod":rod_level,"fish_collection":fish_collection,"plots":a}))
	f.flush()
	f.close()
	if FileAccess.file_exists(storage):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(storage),ProjectSettings.globalize_path(storage+".bak"))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(storage+".tmp"),ProjectSettings.globalize_path(storage))

var saved_plots: Array=[]
func load_game():
	var d=null
	if FileAccess.file_exists(storage):
		var f=FileAccess.open(storage,FileAccess.READ)
		if f:d=JSON.parse_string(f.get_as_text())
	if not d is Dictionary and FileAccess.file_exists(storage+".bak"):
		var backup=FileAccess.open(storage+".bak",FileAccess.READ)
		if backup:d=JSON.parse_string(backup.get_as_text())
	if not d is Dictionary:return
	coins=int(d.get("coins",80));level=int(d.get("level",1));xp=int(d.get("xp",0));harvests=int(d.get("harvests",0))
	tool_grade=int(d.get("tool",1));barn=int(d.get("barn",1));land=int(d.get("land",1))
	inventory=d.get("inventory",[0,0,0,0,0]);quality=int(d.get("quality",2));ai=d.get("ai",false);unlocked=d.get("unlocked",false);ai_mode=int(d.get("mode",0))
	bloom_on=d.get("bloom",true);bloom_intensity=float(d.get("intensity",1.5));music_on=d.get("music",true);sfx_on=d.get("sfx",true);auto_sell=d.get("auto_sell",false)
	zoom_factor=clampf(float(d.get("zoom",1.0)), MIN_ZOOM, MAX_ZOOM)
	hp=float(d.get("hp",100))
	kills=int(d.get("kills",0));crystals=int(d.get("crystals",0));fertilizer=int(d.get("fertilizer",0));dragon_owned=d.get("dragon",false)
	fish=int(d.get("fish",0));farm_products=int(d.get("products",0));skill_points=int(d.get("skill_points",0));combat_skill=int(d.get("combat_skill",0));farm_skill=int(d.get("farm_skill",0));decorated=d.get("decorated",false)
	offline_seconds=clampf(Time.get_unix_time_from_system()-float(d.get("last_saved",Time.get_unix_time_from_system())),0,3600)
	hero_index=clampi(int(d.get("hero",0)),0,5)
	weapon_index=clampi(int(d.get("weapon",0)),0,5)
	weapon_levels=d.get("weapon_levels",[maxi(1,tool_grade),1,1,1,1,1])
	weapon_element=clampi(int(d.get("element",0)),0,4)
	estate=clampi(int(d.get("estate",0)),0,2)
	rod_level=int(d.get("rod",1))
	fish_collection=d.get("fish_collection",{})
	saved_plots=d.get("plots",[])

func load_plots():
	for i in range(min(plots.size(),saved_plots.size())):
		var a=saved_plots[i]
		plots[i].seed=int(a[0]);plots[i].age=float(a[1]);plots[i].water=a[2]
		if plots[i].seed>=0 and plots[i].water:plots[i].age=minf(GROW[plots[i].seed],plots[i].age+offline_seconds)
		plant_visual(i)

func setup_living_farm():
	for i in range(9):
		create_animal(i)
	if dragon_owned:create_dragon()
	spawn_crate(Vector3(1.7,0,4.8),1)
	for i in range(36):
		var drop=box(self,Vector3(rng.randf_range(-11,11),rng.randf_range(1,5),rng.randf_range(-10,10)),Vector3(.025,.26,.025),Color("#9ac9ed"),.4)
		drop.visible=false
		rain_drops.append(drop)
	if decorated:make_decoration()

func create_animal(kind: int):
	var n=Node3D.new()
	add_child(n)
	var home=Vector3(-8.3+float(kind%3)*1.9,0,5.1+float(kind/3)*1.5)
	n.position=home
	var model=Node3D.new()
	n.add_child(model)
	var names=["Sapi","Ayam","Domba","Kucing","Anjing","Anak Ayam","Bebek","Kelinci","Anak Domba"]
	var col=[Color("#e9e2d6"),Color("#fff0d9"),Color("#f4edec"),Color("#eaa45a"),Color("#c18b67"),Color("#fbe39a"),Color("#fff2a7"),Color("#d9b4c7"),Color("#e7ddd9")][kind]
	if kind==1 or kind==5 or kind==6:
		ball(model,Vector3(0,.37,0),Vector3(.56,.57,.59),col)
		ball(model,Vector3(0,.74,.13),Vector3(.38,.38,.38),col)
		tube(model,Vector3(0,.98,.12),.07,.10,.14,Color("#e86c5e"))
		ball(model,Vector3(0,.73,.33),Vector3(.19,.12,.16),Color("#ffb64c"))
		for x in [-.10,.10]:tube(model,Vector3(x,.12,0),.03,.045,.24,Color("#e8ac55"))
	else:
		ball(model,Vector3(0,.41,-.13),Vector3(.68,.66,.95),col)
		ball(model,Vector3(0,.66,.38),Vector3(.53,.52,.51),col)
		for x in [-.22,.22]:
			for z in [-.38,.18]:ball(model,Vector3(x,.16,z),Vector3(.18,.32,.19),col.darkened(.16))
		for x in [-.19,.19]:
			if kind==3 or kind==4 or kind==7:tube(model,Vector3(x,.99,.33),0,.13,.30,col.darkened(.12))
			else:ball(model,Vector3(x*1.4,.81,.37),Vector3(.20,.24,.17),col.darkened(.1))
		if kind==0:
			ball(model,Vector3(0,.58,.62),Vector3(.44,.28,.22),Color("#f0b3ad"))
			for x in [-.21,.21]:tube(model,Vector3(x,1.03,.38),0,.065,.21,Color("#c4b494"))
			ball(model,Vector3(.32,.47,-.2),Vector3(.13,.34,.36),Color("#584b49"))
		if kind==2 or kind==8:
			for x in [-.26,.26]:
				for z in [-.36,0,.26]:ball(model,Vector3(x,.58,z),Vector3(.38,.43,.40),Color("#fff9ef"))
		if kind>=3 and kind<=4:ball(model,Vector3(0,.65,-.65),Vector3(.16,.60,.18),col.darkened(.10))
	for x in [-.11,.11]:ball(model,Vector3(x,.78 if kind==1 else .73,.32 if kind==1 else .60),Vector3(.065,.095,.06),Color("#38313e"))
	if kind>=5:
		model.scale=Vector3.ONE*.63
		n.position=Vector3(-6+float(kind-5)*1.5,0,4.8)
		home=n.position
	make_label(n,names[kind],Vector3(0,1.23 if kind<5 else .85,0),Color("#fff1d1"),25)
	animals.append({"node":n,"model":model,"kind":kind,"home":home,"goal":home,"timer":rng.randf_range(1,5),"ready":0.0,"name":names[kind]})

func care_animal(id: int):
	if id<0 or id>=animals.size():return
	var a=animals[id]
	if a.ready<12:
		a.ready=minf(12,a.ready+5)
		say(a.name+" senang! Dirawat ♥")
	else:
		farm_products+=1
		coins+=8+int(a.kind)*2
		a.ready=0
		award(4)
		say("Merawat "+a.name+" • hasil ternak +1")
	flash(a.node.position+Vector3(0,.7,0),Color("#ffb9d7"),5)
	chime()

func create_dragon():
	if is_instance_valid(dragon):return
	dragon=Node3D.new()
	add_child(dragon)
	dragon.position=player.position+Vector3(1.2,.6,0)
	var col=Color("#82e5be")
	ball(dragon,Vector3(0,.36,-.1),Vector3(.56,.49,.68),col,.12)
	ball(dragon,Vector3(0,.65,.29),Vector3(.48,.46,.44),col,.18)
	for x in [-.14,.14]:
		ball(dragon,Vector3(x,.7,.49),Vector3(.085,.12,.075),Color("#f9ffb1"),1.2)
		tube(dragon,Vector3(x,.98,.25),0,.065,.25,Color("#f9c56b"),.7)
		var wing=ball(dragon,Vector3(x*3.1,.48,-.1),Vector3(.62,.12,.40),Color("#ae9bff"),.5)
		wing.rotation_degrees.z=signf(x)*22
	tube(dragon,Vector3(0,.34,-.55),.03,.11,.43,col,.4).rotation_degrees.x=-65
	make_label(dragon,"MINI DRAGON",Vector3(0,1.23,0),Color("#e1ffbb"),24)

func fish_now():
	fish+=1
	coins+=rng.randi_range(7,16)
	award(3)
	flash(Vector3(9.3,.3,player.position.z),Color("#9defff"),8)
	say("Ikan tertangkap! Total %d"%fish)
	chime()

func show_activities():
	open_menu("AKTIVITAS KEBUN")
	button(menu,"Skill tempur +1 (%d poin)"%skill_points,func(): buy_skill("combat"); show_activities())
	button(menu,"Skill tani +1 (%d poin)"%skill_points,func(): buy_skill("farm"); show_activities())
	button(menu,"Craft pupuk: 2 kristal",func(): craft_fertilizer(); show_activities())
	button(menu,"Gunakan pupuk (%d)"%fertilizer,func(): fertilize_all(); show_activities())
	button(menu,"Telur naga: 12 kristal",func(): hatch_dragon(); show_activities())
	button(menu,"Dekorasi kebun: 45 koin",func(): buy_decoration(); show_activities())
	button(menu,"KOLEKSI IKAN / JORAN",show_fishing_shop)
	button(menu,"Kembali",close_menu)

func buy_skill(kind: String):
	if skill_points<=0:say("Poin skill belum tersedia");return
	skill_points-=1
	if kind=="combat":combat_skill+=1
	else:farm_skill+=1
	say("Skill meningkat!")

func craft_fertilizer():
	if crystals<2:say("Kristal kurang");return
	crystals-=2
	fertilizer+=3
	say("Pupuk berhasil dibuat")

func fertilize_all():
	if fertilizer<=0:say("Pupuk kosong");return
	for p in plots:
		if p.seed>=0 and p.water and p.age<GROW[p.seed]:
			p.age=minf(GROW[p.seed],p.age+6+farm_skill)
			fertilizer-=1
			say("Tanaman dipupuk")
			flash(p.node.position+Vector3(0,.4,0),Color("#b5ff9e"),5)
			return
	say("Tidak ada tanaman yang membutuhkan pupuk")

func hatch_dragon():
	if dragon_owned:say("Mini Dragon sudah dimiliki");return
	if crystals<12:say("Butuh 12 kristal");return
	crystals-=12
	dragon_owned=true
	create_dragon()
	chime()

func make_decoration():
	for x in [-2.3,2.3]:
		for z in [5.3,6.7]:
			tube(self,Vector3(x,.6,z),.08,.12,1.2,Color("#754c47"))
			ball(self,Vector3(x,1.31,z),Vector3(.38,.43,.38),Color("#ffdd91"),2.3)
			light(self,Vector3(x,1.32,z),Color("#ffb36d"),1.7,3.5)

func buy_decoration():
	if decorated:say("Dekorasi sudah ada");return
	if coins<45:say("Koin belum cukup");return
	coins-=45
	decorated=true
	make_decoration()
	say("Lampion kebun dibangun")

func spawn_merchant():
	if is_instance_valid(merchant):return
	merchant=Node3D.new()
	add_child(merchant)
	merchant.position=Vector3(-2.2,0,5.8)
	ball(merchant,Vector3(0,.55,0),Vector3(.65,.85,.6),Color("#6c9eb6"))
	ball(merchant,Vector3(0,1.2,0),Vector3(.72,.72,.7),Color("#ffd5ad"))
	tube(merchant,Vector3(0,1.65,0),.27,.57,.22,Color("#9c75ba"))
	make_label(merchant,"PEDAGANG",Vector3(0,2,0),Color("#ffd2a7"),32)

func show_merchant():
	open_menu("PEDAGANG KELILING")
	button(menu,"3 pupuk: 20 koin",func(): buy_merchant("pupuk");show_merchant())
	button(menu,"2 kristal: 35 koin",func(): buy_merchant("kristal");show_merchant())
	button(menu,"Makanan pemulih HP: 10 koin",func(): buy_merchant("heal");show_merchant())
	button(menu,"Kembali",close_menu)

func buy_merchant(kind: String):
	var cost=20 if kind=="pupuk" else (35 if kind=="kristal" else 10)
	if coins<cost:say("Koin kurang");return
	coins-=cost
	if kind=="pupuk":fertilizer+=3
	elif kind=="kristal":crystals+=2
	else:rest()
	say("Pembelian berhasil")

func set_mood(value: String,duration: float=1.5):
	mood=value
	mood_time=duration

func update_portrait(delta: float):
	mood_time=maxf(0,mood_time-delta)
	blink_clock+=delta
	var expression=mood if mood_time>0 else ("tired" if stamina<20 else ("sad" if hp<35 else ("focus" if fishing_state>0 else "normal")))
	var blinking=fmod(blink_clock,4.1)>3.96
	var shown="blink" if blinking else expression
	var key="%d_%s"%[hero_index,shown]
	if is_instance_valid(portrait) and key!=last_portrait:
		last_portrait=key
		var path="res://assets/portraits/"+key+".svg"
		if ResourceLoader.exists(path):portrait.texture=load(path)
		mood_label.text=CHAR_NAMES[hero_index]+" • "+({"normal":"Tenang","happy":"Bahagia","sad":"Sedih","focus":"Fokus","tired":"Lelah","surprise":"Terkejut"}.get(expression,"Tenang"))
	if is_instance_valid(portrait):
		portrait.self_modulate=Color.WHITE.lerp(Color("#fff4c5"),.1+.1*sin(blink_clock*3))
	for eye in face_eyes:
		if is_instance_valid(eye):eye.scale.y=.015 if blinking else .152
	if is_instance_valid(face_mouth):
		face_mouth.scale.y=.09 if expression=="surprise" else (.06 if expression=="happy" else .034)

func show_characters():
	open_menu("PILIH KARAKTER")
	for i in range(6):
		var b=Button.new()
		b.text=CHAR_NAMES[i]+"  •  "+CHAR_ROLES[i]+("  ✓" if i==hero_index else "")
		b.icon=load("res://assets/portraits/%d_normal.svg"%i)
		b.expand_icon=true
		b.custom_minimum_size=Vector2(400,57)
		b.add_theme_stylebox_override("normal",style(Color("#315e5b")))
		b.pressed.connect(func():choose_hero(i);show_characters())
		menu.add_child(b)
	button(menu,"Kembali",close_menu)

func weapon_price()->int:return 45+weapon_levels[weapon_index]*40

func upgrade_weapon():
	if weapon_levels[weapon_index]>=15:say("Senjata sudah maksimal");return
	var price=weapon_price()
	if coins<price:say("Koin belum cukup");return
	coins-=price
	weapon_levels[weapon_index]+=1
	make_weapon()
	award(5)
	say("Upgrade senjata berhasil!")
	save_game()

func equip_weapon(i: int):
	weapon_index=clampi(i,0,5)
	make_weapon()
	save_game()

func enchant_weapon():
	if crystals<3:say("Butuh 3 kristal");return
	crystals-=3
	weapon_element=(weapon_element+1)%5
	make_weapon()
	say("Elemen "+ELEMENTS[weapon_element]+" aktif!")
	save_game()

func show_weapons():
	open_menu("BENGKEL SENJATA")
	button(menu,"Senjata: "+WEAPONS[weapon_index],func():equip_weapon((weapon_index+1)%6);show_weapons())
	button(menu,"Lv.%d  | Damage %d  | Jarak %.1f"%[weapon_levels[weapon_index],WEAPON_DAMAGE[weapon_index]+weapon_levels[weapon_index]*5+combat_skill*3,WEAPON_RANGE[weapon_index]],func():say("Pilih senjata untuk melihat statistik"))
	button(menu,"Upgrade: %d koin"%weapon_price(),func():upgrade_weapon();show_weapons())
	button(menu,"Elemen "+ELEMENTS[weapon_element]+" • 3 kristal",func():enchant_weapon();show_weapons())
	button(menu,"Kembali",close_menu)

func weapon_color()->Color:
	return [Color("#c3edff"),Color("#ff9b56"),Color("#74eaff"),Color("#cc9aff"),Color("#a6ef78")][weapon_element]

func make_weapon():
	if not is_instance_valid(weapon_mount):return
	if is_instance_valid(weapon_node):weapon_node.queue_free()
	weapon_node=Node3D.new()
	weapon_mount.add_child(weapon_node)
	weapon_node.rotation_degrees=Vector3(0,0,-18)
	var color=weapon_color()
	var power=.18+weapon_levels[weapon_index]*.12+(.8 if weapon_element>0 else 0)
	if weapon_index==0 or weapon_index==5:
		var length=.78 if weapon_index==0 else .43
		tube(weapon_node,Vector3(0,-.09,0),.04,.045,.22,Color("#7d5742"))
		box(weapon_node,Vector3(0,.03,0),Vector3(.28,.05,.08),Color("#eec181"),.2)
		box(weapon_node,Vector3(0,length*.5+.04,0),Vector3(.115,length,.043),color,power)
		tube(weapon_node,Vector3(0,length+.11,0),0,.06,.15,color,power)
	elif weapon_index==1 or weapon_index==4:
		tube(weapon_node,Vector3(0,.32,0),.052,.065,.9,Color("#885f43"))
		box(weapon_node,Vector3(.13,.68,0),Vector3(.42,.33,.18),color,power)
		if weapon_index==1:tube(weapon_node,Vector3(.40,.68,0),0,.16,.25,color,power).rotation_degrees.z=-90
	elif weapon_index==2:
		tube(weapon_node,Vector3(0,.44,0),.05,.06,1.2,Color("#a67a51"))
		ball(weapon_node,Vector3(0,1.14,0),Vector3(.24,.33,.24),color,power+1)
		for i in range(4):
			var a=i*TAU/4
			ball(weapon_node,Vector3(cos(a)*.20,1.12,sin(a)*.20),Vector3(.07,.16,.07),color,power)
	else:
		for i in range(11):
			var a=-1.4+i*.28
			ball(weapon_node,Vector3(cos(a)*.29,sin(a)*.65,0),Vector3(.11,.18,.08),Color("#b88c5b"))
		tube(weapon_node,Vector3(0,0,0),.012,.012,1.21,color,power)

func launch_projectile(pos: Vector3):
	var origin=player.position+Vector3(0,1,0)
	var projectile=ball(self,origin,Vector3(.18,.18,.18),weapon_color(),2.8)
	var tween=create_tween()
	tween.tween_property(projectile,"position",pos+Vector3(0,.6,0),.13)
	tween.tween_callback(projectile.queue_free)

func clamp_world(p: Vector3)->Vector3:
	return Vector3(clampf(p.x,-22 if estate>=1 else -10,10),0,clampf(p.z,-22 if estate>=2 else -9,9))

func build_expansion(id: int,center: Vector3):
	var region=Node3D.new()
	add_child(region)
	region.position=center
	expansion_nodes.append(region)
	box(region,Vector3(0,-.7,0),Vector3(10,1.2,10),Color("#34534a"))
	box(region,Vector3(0,-.1,0),Vector3(9.8,.25,9.8),Color("#628c65") if id==0 else Color("#527d79"))
	box(region,Vector3(0,.05,3.7),Vector3(9.7,.11,1.2),Color("#c1a57c"))
	for r in range(3):
		for c in range(4):
			var node=Node3D.new()
			region.add_child(node)
			node.position=Vector3((c-1.5)*2.05,0,-2.6+r*1.8)
			var base=box(node,Vector3(0,.13,0),Vector3(1.72,.25,1.48),Color("#774b3b"))
			for k in range(3):box(node,Vector3(-.52+k*.52,.27,0),Vector3(.14,.08,1.3),Color("#a96e4e"))
			plots.append({"node":node,"base":base,"plant":null,"seed":-1,"age":0.0,"water":false,"wet":null})
	# decorative lanterns and flora, physically connected to primary farm
	for x in [-4.1,4.1]:
		for z in [-4,4]:
			tube(region,Vector3(x,.65,z),.08,.12,1.3,Color("#674e40"))
			ball(region,Vector3(x,1.4,z),Vector3(.34,.40,.34),Color("#d7ffad") if id==0 else Color("#b7dfff"),2.3)
			light(region,Vector3(x,1.4,z),Color("#bdff98") if id==0 else Color("#8ccfff"),1.4,4)
	make_label(region,"MEADOW FARM" if id==0 else "CRYSTAL GARDEN",Vector3(0,2.2,-4),Color("#efffd1"),39)
	# Plot positions are local to the original root; reparent while maintaining world transforms.
	for i in range(plots.size()-12,plots.size()):
		plots[i].node.reparent(self,true)

func refresh_expansion():
	for i in range(expansion_nodes.size()):
		expansion_nodes[i].visible=i<estate
	for i in range(30,plots.size()):
		plots[i].node.visible=allowed(i)
	refresh_land()

func estate_price()->int:return 240+estate*260

func buy_estate():
	if estate>=2:say("Semua wilayah terbuka");return
	if land<4:say("Upgrade lahan utama hingga Lv.4 dulu");return
	if coins<estate_price():say("Koin untuk ekspansi belum cukup");return
	coins-=estate_price()
	estate+=1
	refresh_expansion()
	award(20)
	say("Wilayah baru dibuka! +12 petak")
	save_game()

func visit_estate(id: int):
	if id>=estate:say("Area masih terkunci");return
	camera_free=true
	free_focus=Vector3(-17,0,-1) if id==0 else Vector3(-1,0,-17)
	close_menu()
	set_zoom(1.5)

func show_expansions():
	open_menu("EKSPANSI KEBUN")
	button(menu,"Lahan utama Lv.%d/4"%land,show_shop)
	button(menu,"Buka wilayah %d/2 • %d koin"%[estate,estate_price()],func():buy_estate();show_expansions())
	button(menu,"Meadow Farm "+("✓" if estate>=1 else "Terkunci"),func():visit_estate(0))
	button(menu,"Crystal Garden "+("✓" if estate>=2 else "Terkunci"),func():visit_estate(1))
	button(menu,"Kebun utama",func():camera_free=true;free_focus=Vector3(0,0,-.6);set_zoom(1.0);close_menu())
	button(menu,"Kembali",close_menu)

func make_pond():
	# Shallow elliptical pond with a timber pier, reeds, lilies and visible swimming fish.
	var center=Vector3(9.5,0,-1)
	var shore=tube(self,center+Vector3(0,.035,0),1.0,1.0,.10,Color("#c3b18b"))
	shore.scale=Vector3(1.8,1,3.8)
	var pool=tube(self,center+Vector3(0,.11,0),1,1,.07,Color("#247da8"),.22)
	pool.scale=Vector3(1.58,1,3.55)
	for i in range(12):
		var a=i*TAU/12
		var pos=center+Vector3(cos(a)*1.65,.16,sin(a)*3.63)
		ball(self,pos,Vector3(.46,.27,.42),Color("#a0bbac"))
	for i in range(5):
		box(self,Vector3(7.67+i*.23,.22,-1.0),Vector3(.20,.12,1.05),Color("#9c6b4c"))
	for i in range(7):
		var pos=center+Vector3(rng.randf_range(-1.15,1.15),.17,rng.randf_range(-2.6,2.6))
		tube(self,pos,.22,.23,.035,Color("#78b969"))
		if i%2==0:ball(self,pos+Vector3(0,.08,0),Vector3(.16,.10,.16),Color("#f8a3cc"),.8)
	for i in range(9):
		water_ripples.append(box(self,Vector3(9.4,.168,-4+i*.74),Vector3(1.4,.008,.03),Color("#a4e7ef"),.5))
	for i in range(5):
		var n=Node3D.new()
		add_child(n)
		var col=[Color("#ffb36d"),Color("#e1eefc"),Color("#f5a6ba"),Color("#6ad8e2"),Color("#ffdf7b")][i]
		ball(n,Vector3.ZERO,Vector3(.21,.11,.40),col,.3)
		tube(n,Vector3(0,0,-.28),0,.13,.22,col,.25).rotation_degrees.x=90
		pond_fish.append(n)
	make_label(self,"MOONLIGHT POND",Vector3(9.5,1.6,-4.7),Color("#c3faff"),34)

func update_pond(delta: float):
	for i in range(pond_fish.size()):
		var a=clock*.42+i*TAU/pond_fish.size()
		pond_fish[i].position=Vector3(9.5+cos(a)*1.07,.19,-1+sin(a)*2.65)
		pond_fish[i].rotation.y=atan2(-sin(a)*1.07,cos(a)*2.65)
	if is_instance_valid(bobber):bobber.position.y=.24+sin(clock*6)*.065

func make_fishing_ui(root: Control):
	fish_panel=PanelContainer.new()
	fish_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	fish_panel.offset_left=-170
	fish_panel.offset_right=170
	fish_panel.offset_top=-218
	fish_panel.offset_bottom=-112
	fish_panel.add_theme_stylebox_override("panel",style(Color("#193341f5")))
	root.add_child(fish_panel)
	var v=VBoxContainer.new()
	fish_panel.add_child(v)
	fish_prompt=Label.new()
	fish_prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(fish_prompt)
	fish_meter=ProgressBar.new()
	fish_meter.max_value=1
	fish_meter.show_percentage=false
	fish_meter.custom_minimum_size=Vector2(300,12)
	v.add_child(fish_meter)
	fish_button=Button.new()
	fish_button.text="Tunggu..."
	fish_button.custom_minimum_size=Vector2(300,42)
	fish_button.pressed.connect(reel_fish)
	v.add_child(fish_button)
	fish_panel.hide()

func start_fishing():
	if fishing_state>0:return
	if stamina<4:say("Energi habis");return
	fishing_state=1
	fishing_wait=rng.randf_range(2.0,4.5)/sqrt(float(rod_level))
	fishing_timer=fishing_wait
	fish_panel.show()
	fish_prompt.text="Kail dilempar — tunggu ikan..."
	fish_button.text="Batal"
	bobber=ball(self,Vector3(9.35,.24,clampf(player.position.z,-3.5,1.8)),Vector3(.17,.22,.17),Color("#ff8a78"),1.1)
	set_mood("focus",fishing_wait+3)
	play_anim("Interact")
	say("Memancing di Moonlight Pond")

func cancel_fishing():
	fishing_state=0
	if is_instance_valid(bobber):bobber.queue_free();bobber=null
	if is_instance_valid(fish_panel):fish_panel.hide()

func update_fishing(delta: float):
	if fishing_state==0:return
	fishing_timer-=delta
	if fishing_state==1:
		fish_meter.value=1.0-maxf(0,fishing_timer)/fishing_wait
		if fishing_timer<=0:
			fishing_state=2
			fishing_timer=1.2+rod_level*.24
			fish_prompt.text="IKAN MENGGIGIT! Tarik sekarang!"
			fish_button.text="TARIK KAIL!"
			play_sfx(loot_sound)
			set_mood("surprise",1.5)
	elif fishing_state==2:
		fish_meter.value=clampf(fishing_timer/(1.2+rod_level*.24),0,1)
		if ai and fishing_timer<.9:reel_fish()
		elif fishing_timer<=0:cancel_fishing();say("Ikan lepas! Coba lagi")

func reel_fish():
	if fishing_state==2:
		var roll=rng.randf()+float(rod_level-1)*.018+(.06 if sun.light_energy<.8 else 0.0)+(.03 if rain_time>0 else 0.0)
		var tier=0 if roll<.48 else (1 if roll<.76 else (2 if roll<.93 else (3 if roll<1.035 else 4)))
		var index=tier*6+rng.randi_range(0,5)
		var name=FISH_NAMES[index]
		fish_collection[name]=int(fish_collection.get(name,0))+1
		fish+=1
		coins+=8+tier*14+rod_level*2
		stamina=maxf(0,stamina-4)
		award(4+tier*3)
		flash(Vector3(9.3,.3,player.position.z),Color("#9defff"),8+tier*2)
		say("Ikan tertangkap: "+name+" • "+["Common","Uncommon","Rare","Epic","Legendary"][tier])
		chime()
		cancel_fishing()
	elif fishing_state==1:
		cancel_fishing()
		say("Memancing dibatalkan")

func show_fishing_shop():
	open_menu("KOLEKSI IKAN")
	button(menu,"Jenis ikan %d / 30 • Total %d"%[fish_collection.size(),fish],show_fish_collection)
	button(menu,"Joran Lv.%d → %d • %d koin"%[rod_level,rod_level+1,rod_level*55],func():upgrade_rod();show_fishing_shop())
	button(menu,"Ke kolam pancing",func():close_menu();order("fish",-1,Vector3(8,0,-1)))
	button(menu,"Kembali",close_menu)

func upgrade_rod():
	if rod_level>=10:say("Joran sudah maksimal");return
	if coins<rod_level*55:say("Koin belum cukup");return
	coins-=rod_level*55
	rod_level+=1
	save_game()
	say("Joran berhasil ditingkatkan")

func show_fish_collection():
	open_menu("KOLEKSI IKAN %d/30"%fish_collection.size())
	var scroll=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(440,350)
	menu.add_child(scroll)
	var list=VBoxContainer.new()
	scroll.add_child(list)
	for name in FISH_NAMES:
		var l=Label.new()
		l.text=name+"  ×"+str(fish_collection[name]) if fish_collection.has(name) else "???  •  Belum ditemukan"
		list.add_child(l)
	button(menu,"Kembali",show_fishing_shop)
