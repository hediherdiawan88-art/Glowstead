extends Node3D

const MONSTERS = preload("res://monsters.gd")
const COMPANIONS = ["Mini Dragon","Silk Weaver","Wispy"]
const COMPANION_COLORS = [Color("#ffb76b"),Color("#a8f6b5"),Color("#99e7ff")]
const CROSSOVER = preload("res://crossover.gd")
const RIVERGUARD = preload("res://riverguard.gd")
var raid = RIVERGUARD.new(self)
var decor_pointer := -1
var decor_pointer_id := -99
var decor_candidate := Vector3.ZERO
var decor_dragging := false
var decor_marker: MeshInstance3D
var mill_blades: Node3D


const SEEDS = ["Sunroot", "Moonberry", "Crystal Bloom", "Starfruit", "Aurora Lily", "Honey Carrot", "Blush Radish", "Mint Leaf", "Cloud Pea", "Sakura Bean", "Pearl Onion", "Golden Corn", "Rose Tomato", "Dream Melon", "Ember Pepper", "Sun Mango", "Glow Grape", "Coral Berry", "Silver Potato", "Maple Pumpkin", "Amber Apple", "Copper Wheat", "Spice Beet", "Harvest Fig", "Ruby Squash", "Snow Cabbage", "Frost Turnip", "Ice Berry", "Winter Mint", "Blue Lotus", "Snowdrop", "Moon Plum", "Prism Orchid", "Celestial Rice", "Dragon Fruit", "Star Anise", "Eclipse Rose", "Spirit Mushroom", "Rainbow Fern", "Astral Blossom"]
const PRICE = [3, 7, 15, 27, 45, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45, 48, 51, 54, 57, 60, 63, 66, 69, 72, 75, 78, 81, 84, 87, 90, 93, 96, 99, 102, 105, 108, 111, 114]
const VALUE = [13, 25, 49, 85, 145, 35, 44, 53, 62, 71, 80, 89, 98, 107, 116, 125, 134, 143, 152, 161, 170, 179, 188, 197, 206, 215, 224, 233, 242, 251, 260, 269, 278, 287, 296, 305, 314, 323, 332, 341]
const GROW = [9.0, 14.0, 19.0, 25.0, 32.0, 16.0, 20.0, 24.0, 28.0, 32.0, 36.0, 40.0, 19.0, 23.0, 27.0, 31.0, 35.0, 39.0, 43.0, 22.0, 26.0, 30.0, 34.0, 38.0, 42.0, 46.0, 25.0, 29.0, 33.0, 37.0, 41.0, 45.0, 49.0, 28.0, 32.0, 36.0, 40.0, 44.0, 48.0, 52.0]
const BIOMES = ["Green Valley","Golden Meadow","Whispering Forest","Crystal Lake","Frozen Highlands","Crimson Desert","Mystic Swamp","Enchanted Village","Celestial Garden","Eternal Farm"]
const COLORS = [Color("#ffb647"),Color("#d98bff"),Color("#5ae9ff"),Color("#ff6ca0"),Color("#c6ff92")]
const CHAR_NAMES=["Celeste","Kael","Arlo","Finn","Aurora","Luna","Bramble","Hunter"]
const CHAR_ROLES=["Penyihir","Ksatria","Petualang","Pemburu","Penjelajah","Petani","Penjaga Kebun","Pemburu Naga"]
const CHAR_ASSETS=["player","knight","barbarian","rogue","hooded",""]
const WEAPONS=["Pedang","Kapak","Tongkat Sihir","Busur","Palu","Belati"]
const WEAPON_DAMAGE=[16,22,13,12,27,10]
const WEAPON_RANGE=[1.35,1.5,3.9,4.8,1.65,1.15]
const WEAPON_SPEED=[.63,.85,.8,.72,1.05,.36]
const ELEMENTS=["Normal","Api","Es","Petir","Racun"]
const FISH_NAMES=["Sunfish","Silver Minnow","Pink Koi","River Perch","Golden Carp","Blue Tang","Pearl Guppy","Amber Trout","Coral Bream","Rain Bass","Jade Catfish","Moon Koi","Cloud Eel","Frost Salmon","Ruby Betta","Firefin","Mint Angelfish","Shadow Pike","Crystal Chub","Lotus Carp","Thunderfin","Starlight Koi","Aurora Trout","Dream Eel","Glitter Ray","Prism Bass","Ghostfish","Dragon Koi","Astral Carp","Celestial Leviathan","Blossom Koi","Sakura Perch","Sunbeam Tuna","Summer Jelly","Maple Salmon","Amber Eel","Snow Minnow","Ice Pearl","Festival Goldfish","Dream Dragonfish"]
var hero_index=6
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
var companion_kind: int=0
var companion_support: float=0.0
var companion_rig: Dictionary={}
var river_foam: Array=[]
var river_fireflies: Array=[]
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
var zoom_factor = 1.65
var base_camera_size = 22.7
var camera_origin = Vector3(16,17,23)
var stride_speed: float = 0.0
var seasonal_asset_leaves: Array = []
var scenery_cache: Dictionary = {}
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
var hud_header: PanelContainer
var hud_details: VBoxContainer
var menu_scroll: ScrollContainer
var farm_scroll: ScrollContainer
var scroll_tip: Label
var touch_menu := preload("res://menu_touch.gd").new()
const HUNTER_BADGE = "res://assets/crossover/hunter-badge.svg"
var header_toggle: Button
var right_toggle: Button
var bottom_toggle: Button
var compact_hp: ProgressBar
var compact_hp_label: Label
var hud_fold: Array[bool]=[false,false,false]
var hit_sound: AudioStreamPlayer
var crit_sound: AudioStreamPlayer
var enemy_sound: AudioStreamPlayer
var spell_sound: AudioStreamPlayer
var objective: Label
var status: Label
var seed_label: Label
var panel: PanelContainer
var menu: VBoxContainer
var menu_dim: ColorRect
var menu_tween: Tween
var menu_closing=false
var title_layer: Control
var title_active=false
var allow_title_headless=false
var hud_hidden_state={}
var music_vol=.8
var sfx_vol=.9
const UI_FONT="res://assets/ui/Fredoka.ttf"
const UI_ICONS={"PENGATURAN":"settings","TOKO & UPGRADE":"store","JUAL PANEN":"paid","IKUTI CHIBI":"locate","AKTIVITAS":"stars","KARAKTER":"person","BENGKEL":"build","EKSPANSI":"map","DESA & KREASI":"home","JELAJAH DUNIA":"explore","TUTUP":"close","Simpan":"save","Istirahat":"hotel","MULAI BERMAIN":"play","LANJUTKAN":"play","KELUAR":"exit","Menu Utama":"menu","Kredit & Lisensi":"info","KREDIT":"info","PULANG KE KEBUN":"home","Pulang ke kebun":"home","PETA DUNIA":"map"}
var music: AudioStreamPlayer
var dragon_music: AudioStreamPlayer
var dragon_music_active := false
var dragon_music_mix := 0.0
var sound: AudioStreamPlayer
var rng = RandomNumberGenerator.new()
var material_cache = {}
var storage = "user://glowstead.json"
const NPC_NAMES=["Mira","Rowan","Poppy","Kai","Sera","Aiden","Yuna","Theo","Nora","Rin","Elio","Faye"]
const NPC_JOBS=["Tukang kebun","Nelayan","Koki","Pandai besi","Perawat hewan","Pengelana","Florist","Pedagang","Penjahit","Penjaga hutan","Pengrajin","Penyihir"]
const SEASONS=["Spring","Summer","Autumn","Winter"]
const DECOR_TYPES=["Lampion","Bangku","Pagar","Pot bunga","Air mancur","Gazebo","Gerbang","Patung kristal","Jembatan","Pohon ajaib"]
const DECOR_COLORS=[Color("#ffcc83"),Color("#c3a2ff"),Color("#81dfc2"),Color("#f19ab6"),Color("#8acfff")]
const DECOR_STYLE=["Emas","Ungu","Mint","Sakura","Es"]
const WORKSHOPS=["Penggilingan","Toko roti","Dapur selai","Pabrik keju","Bengkel kayu","Alkimia","Dapur ikan","Penenun","Toko teh","Penyuling madu","Tempa kristal","Kedai sup","Pabrik pakan","Studio keramik","Rumah kaca"]
const GOODS=["Tepung","Roti","Selai","Keju","Furnitur","Ramuan","Ikan panggang","Kain","Teh","Madu","Kristal halus","Sup","Pakan","Keramik","Benih ajaib"]
var village_day=1
var day_elapsed=0.0
var season=0
var friendship: Array=[]
var quest_days: Array=[]
var visitors: Array=[]
var visit_clock=0.0
var decor_data: Array=[]
var decor_nodes: Array=[]
var build_mode=0
var build_type=0
var build_style=0
var build_rotation=0
var build_selected=-1
var build_preview: Node3D
var build_hint: Label
var garden_ground: MeshInstance3D
var seasonal_ground: Array=[]
var seasonal_leaves: Array=[]
var village_flakes: Array=[]
var animal_records: Array=[]
var recipes: Array=[]
var workshop_levels: Array=[]
var production: Array=[]
var goods_stock: Array=[]
var market_day=0
var market_seed=0
var market_amount=3
var market_claimed=false
var auction_day=0
var auction_bid=0
var auction_timer=0.0
var auction_npc=0
var house_level=1
var daily_catch=0
var festival_claimed=0
var villager_help_clock=0.0
var garden_house: Node3D
var workshop_nodes: Dictionary={}
var music_theme=-1
var footstep: AudioStreamPlayer
var step_clock=0.0
var adventure: Node
var adventure_save: Dictionary={}
var farm_right: VBoxContainer
var farm_footer: PanelContainer

func _ready():
	rng.seed = 9128
	load_game()
	while inventory.size()<SEEDS.size():inventory.append(0)
	make_world()
	setup_navigation()
	rng.randomize()
	setup_living_farm()
	setup_village()
	make_ui()
	adventure=load("res://adventure.gd").new()
	add_child(adventure)
	adventure.setup(self,adventure_save)
	update_quality()
	update_hud()
	get_viewport().size_changed.connect(update_camera)
	update_camera()
	if music_on: music.play()
	show_title()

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
	if is_instance_valid(adventure) and adventure.active():adventure.camera_tick(delta);return
	if not is_instance_valid(camera) or not is_instance_valid(player): return
	var blend = 1.0 - exp(-delta * 8.0)
	camera.size = lerpf(camera.size, base_camera_size / zoom_factor, blend)
	var follow = smoothstep(1.0, 2.0, zoom_factor)
	var desired_focus = free_focus if camera_free else Vector3(0,0,-0.6).lerp(player.position + Vector3(0,1.0,0) + (Vector3(sin(body.rotation.y),0,cos(body.rotation.y))*.65 if moving else Vector3.ZERO), follow)
	camera_focus = camera_focus.lerp(desired_focus, 1.0-exp(-delta*5.5))
	camera.position = camera_origin + camera_focus - Vector3(0,0,-0.6)
	if shake_time>0:
		camera.position+=Vector3(sin(clock*90)*.045,cos(clock*77)*.035,0)*minf(1,shake_time*10)
	camera.look_at(camera_focus)

func clear_touch(index: int):
	if decor_pointer_id==index:decor_drag_cancel()
	touch_points.erase(index)
	touch_starts.erase(index)
	if touch_points.is_empty():
		touch_pinched = false
		touch_dragged = false
		pinch_distance = 0.0

func ground_at(pos: Vector2) -> Vector3:
	if is_instance_valid(adventure) and adventure.active():return adventure.ray_ground(pos)
	var origin = camera.project_ray_origin(pos)
	var direction = camera.project_ray_normal(pos)
	if abs(direction.y)<.001: return Vector3.ZERO
	return origin+direction*(-origin.y/direction.y)

func pan_camera(previous: Vector2, current: Vector2):
	if is_instance_valid(adventure) and adventure.active():adventure.pan(previous,current);return
	if not camera_free:
		free_focus=camera_focus
		camera_free=true
	var shift=ground_at(previous)-ground_at(current)
	free_focus.x=clampf(free_focus.x+shift.x,-24 if estate>=1 else -13,23)
	free_focus.z=clampf(free_focus.z+shift.z,-24 if estate>=2 else -12,12)

func follow_player():
	camera_free=false
	say("Kamera mengikuti karakter")

func drag_motion(previous: Vector2,current: Vector2):
	if is_instance_valid(adventure) and adventure.active():adventure.drag(previous,current);return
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
	if is_instance_valid(hud_root) and hud_root.visible:
		var surfaces: Array = []
		if is_instance_valid(panel) and panel.visible:
			surfaces.append(menu_scroll)
		elif is_instance_valid(adventure) and adventure.active():
			surfaces.append(adventure.side_scroll)
		else:
			surfaces.append(farm_scroll)
		if touch_menu.accepts(event,surfaces):
			get_viewport().set_input_as_handled()
			return
	# Release over a HUD control may be consumed; clean up after normal input dispatch.
	if event is InputEventScreenTouch and not event.pressed:
		clear_touch.call_deferred(event.index)
	if event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		clear_mouse.call_deferred()


func clear_mouse():
	mouse_down=false
	if decor_pointer_id==-1:decor_drag_cancel()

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
	camera.position=camera_origin
	add_child(camera)
	camera.look_at(Vector3(0,0,-0.6))
	camera.current=true
	box(self,Vector3(0,-0.7,0),Vector3(24,1.2,23),Color("#274d45"))
	seasonal_ground.append(box(self,Vector3(0,-0.1,0),Vector3(23,0.25,22),Color("#50865b")))
	box(self,Vector3(0,0.04,0),Vector3(1.7,0.12,20),Color("#c2a47c"))
	box(self,Vector3(0,0.04,3.8),Vector3(20,0.12,1.6),Color("#c2a47c"))
	for i in range(52):
		var x=rng.randf_range(-11,11)
		var z=rng.randf_range(-10.5,10.5)
		if abs(x)<9.4 and abs(z)<8.5: continue
		if absf(x-farm_river_x(z))<2.0:continue
		tree(Vector3(x,0,z),rng.randf_range(0.7,1.35))
	for i in range(40):
		var x=rng.randf_range(-11.25,11.25)
		var z=rng.randf_range(-10.7,10.7)
		if absf(x)<9.3 and absf(z)<8.9:continue
		if absf(x-farm_river_x(z))<1.85:continue
		nature(self,"Bush" if i%4==0 else "Grass_2",Vector3(x,.04,z),.20 if i%4==0 else .36,rng.randf()*TAU)
	for i in range(95):
		var x=rng.randf_range(-10.6,10.6)
		var z=rng.randf_range(-10,10)
		if abs(x)<7.4 and z<3.5 and z>-6.5: continue
		if abs(x)<1 or abs(z-3.8)<1: continue
		if absf(x-farm_river_x(z))<1.65:continue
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
	var kind="Tree_Fruit" if rng.randf()<.23 else "Tree"
	if nature(self,kind,pos,.39*s,rng.randf()*TAU,Color("#65965a"),true):
		return
	tube(self,pos+Vector3(0,.7*s,0),.14*s,.22*s,1.4*s,Color("#644b45"))
	seasonal_leaves.append(ball(self,pos+Vector3(0,1.55*s,0),Vector3(1.7,1.6,1.65)*s,Color("#225b50")))
	ball(self,pos+Vector3(.45*s,1.85*s,.08),Vector3(1.15,1.35,1.1)*s,Color("#478d68"))
	ball(self,pos+Vector3(-.35*s,2.1*s,.02),Vector3(.9,1.15,.9)*s,Color("#76bb79"))

func house(pos: Vector3,is_barn: bool):
	var n=Node3D.new()
	add_child(n)
	n.position=pos
	if not is_barn:
		var lodge:=CROSSOVER.fit(n,RIVERGUARD.PATH+"lodge.glb",4.35,4.45)
		if lodge:
			lodge.name="RiverLodge"
			box(n,Vector3(0,.10,.13),Vector3(4.48,.20,3.05),Color("#637878"))
			for side in [-1,1]:
				var colonnade:=Node3D.new()
				n.add_child(colonnade);colonnade.position=Vector3(side*1.55,0,1.82)
				CROSSOVER.fit(colonnade,RIVERGUARD.PATH+"pillar.glb",1.75,.62)
				ball(n,Vector3(side*1.16,1.38,1.60),Vector3(.10,.23,.10),Color("#ffe29c"),2.6)
			for j in range(3):
				box(n,Vector3(0,.035,2.0+j*.30),Vector3(1.55,.07,.27),Color("#9c9582"))
			light(n,Vector3(0,1.3,2.2),Color("#ffc57b"),1.5,4.2)
			make_label(n,"RUMAH ARUS BULAN",Vector3(0,4.60,0),Color("#fff2cd"),30)
			return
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
	detach_weapon_model()
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	animator=null
	weapon_mount=null
	face_eyes.clear()
	face_mouth=null
	if hero_index==7 and ResourceLoader.exists(CROSSOVER.HUNTER):
		hero_model=CROSSOVER.fit(body,CROSSOVER.HUNTER,2.55,1.85)
		hide_equipment(hero_model)
		animator=CROSSOVER.player(hero_model)
		var hunter_rig:=find_skeleton(hero_model) if is_instance_valid(hero_model) else null
		if hunter_rig and hunter_rig.find_bone("RightHand")>=0:
			var hunter_grip:=BoneAttachment3D.new()
			hunter_rig.add_child(hunter_grip)
			hunter_grip.bone_name="RightHand"
			weapon_mount=hunter_grip
		play_anim("Idle")
	elif hero_index==6 and ResourceLoader.exists("res://assets/quaternius/Character.gltf"):
		hero_model=load("res://assets/quaternius/Character.gltf").instantiate()
		body.add_child(hero_model)
		hide_equipment(hero_model)
		hero_model.scale=Vector3.ONE*.66
		animator=hero_model.find_child("AnimationPlayer",true,false) as AnimationPlayer
		if animator:
			for clip in ["Idle","Run","Walk"]:
				if animator.has_animation(clip):animator.get_animation(clip).loop_mode=Animation.LOOP_LINEAR
			play_anim("Idle")
		var rig=find_skeleton(hero_model)
		if rig and rig.find_bone("Fist.R")>=0:
			var grip=BoneAttachment3D.new()
			rig.add_child(grip)
			grip.bone_name="Fist.R"
			weapon_mount=grip
	elif hero_index<5:
		var path="res://assets/"+CHAR_ASSETS[hero_index]+".glb"
		if ResourceLoader.exists(path):
			var model=load(path)
			if model is PackedScene:
				hero_model=model.instantiate()
				body.add_child(hero_model)
				hero_model.scale=Vector3.ONE*1.08
				animator=hero_model.find_child("AnimationPlayer",true,false) as AnimationPlayer
				if animator:
					for anim in ["Idle","Running_A","Walking_A"]:
						if animator.has_animation(anim): animator.get_animation(anim).loop_mode=Animation.LOOP_LINEAR
					play_anim("Idle")
				var skeleton=find_skeleton(hero_model)
				if skeleton:
					var attach=BoneAttachment3D.new()
					skeleton.add_child(attach)
					attach.bone_name="handslot.r" if skeleton.find_bone("handslot.r")>=0 else "hand.r"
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
	cache_weapon_orientation()
	make_weapon()

func find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:return n
	for c in n.get_children():
		var found=find_skeleton(c)
		if found:return found
	return null

func hide_equipment(n: Node):
	if not is_instance_valid(n):return
	# Sembunyikan semua senjata/perisai/properti bawaan model (KayKit) supaya tidak menumpuk dengan senjata game.
	if n is MeshInstance3D and n.mesh != null:
		var low=str(n.name).to_lower()
		for word in ["wand","staff","spellbook","sword","shield","axe","dagger","crossbow","hammer","knife","mug","throwable","bow","spear","mace"]:
			if word in low:n.visible=false;break
		var p=n.get_parent()
		while p and not (p is Skeleton3D):
			if p is BoneAttachment3D and ("hand" in String(p.bone_name).to_lower() or "slot" in String(p.bone_name).to_lower()):
				n.visible=false;break
			p=p.get_parent()
		# Hunter menyimpan pedang di surface mesh tubuh, bukan sebagai node terpisah.
		for surface in range(n.mesh.get_surface_count()):
			var material=n.mesh.surface_get_material(surface)
			var material_name=material.resource_name.to_lower() if material else ""
			if material_name in ["blade steel","brass","grip leather"]:
				var hidden=ShaderMaterial.new()
				var shader=Shader.new()
				shader.code="shader_type spatial; render_mode shadows_disabled; void fragment(){discard;}"
				hidden.shader=shader
				n.set_surface_override_material(surface,hidden)
	for c in n.get_children():hide_equipment(c)

func choose_hero(i: int):
	hero_index=clampi(i,0,CHAR_NAMES.size()-1)
	create_chibi()
	set_mood("happy",2)
	save_game()
	say(CHAR_NAMES[hero_index]+" siap bertualang!")

func play_anim(name: String):
	if not is_instance_valid(animator):return
	var clip=name
	if hero_index==7:
		clip={"Idle":"Sword idle (guard)","Running_A":"Run","Walking_A":"Walk","Interact":"Block (unarmed)","1H_Melee_Attack_Chop":"Sword slash","1H_Ranged_Shoot":"Sword thrust","Spellcast_Shoot":"Sword thrust"}.get(name,"Sword idle (guard)")
		CROSSOVER.clip(animator,clip,clip in ["Sword idle (guard)","Run","Walk"])
		return
	if hero_index==6:
		clip={"Running_A":"Run","Walking_A":"Walk","Interact":"Duck","1H_Melee_Attack_Chop":"Punch","1H_Ranged_Shoot":"Punch","Spellcast_Shoot":"Wave"}.get(name,name)
	if animator.has_animation(clip):
		if animator.current_animation!=clip or not animator.is_playing():
			animator.play(clip,.18)
		animator.speed_scale=1.0

# Turn gradually while keeping pathfinding on its original safe route.
func stride(dir: Vector3, delta: float, max_speed: float, mount_height: float=0.0)->float:
	stride_speed=move_toward(stride_speed,max_speed,delta*12.0)
	body.rotation.y=lerp_angle(body.rotation.y,atan2(dir.x,dir.z),1.0-exp(-delta*14.0))
	body.position.y=mount_height+(0.0 if is_instance_valid(animator) else absf(sin(clock*11))*.045)
	if is_instance_valid(animator) and animator.current_animation in ["Run","Walk","Running_A","Walking_A"]:
		animator.speed_scale=clampf(stride_speed/max_speed,.55,1.20)
	return stride_speed

func stop_stride(mount_height:float=0.0):
	stride_speed=0.0
	body.position.y=mount_height
	if is_instance_valid(animator) and animator.current_animation in ["Run","Walk","Running_A","Walking_A"]:
		play_anim("Idle")

# General-purpose CC0 nature meshes. Geometry shared through the cached PackedScene.
func nature(parent:Node3D,kind:String,pos:Vector3,scale_factor:float,yaw:float=0.0,leaf_color:Color=Color.TRANSPARENT,seasonal:bool=false)->Node3D:
	if not scenery_cache.has(kind):
		var path="res://assets/quaternius/"+kind+".gltf"
		if not ResourceLoader.exists(path):return null
		scenery_cache[kind]=load(path)
	var n:Node3D=scenery_cache[kind].instantiate()
	parent.add_child(n)
	n.position=pos
	n.rotation.y=yaw
	n.scale=Vector3.ONE*scale_factor
	if leaf_color.a>0.0 or seasonal:
		for m in n.find_children("*","MeshInstance3D",true,false):
			for i in range(m.mesh.get_surface_count()):
				var surface=m.mesh.surface_get_material(i)
				if surface and surface.resource_name=="Green":
					if leaf_color.a>0.0:m.set_surface_override_material(i,mat(leaf_color))
					if seasonal:seasonal_asset_leaves.append([m,i])
	return n

func setup_navigation():
	pathfinder.region=Rect2i(-23,-23,47,34)
	pathfinder.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	pathfinder.update()
	for x in range(-23,24):
		for z in range(-23,10):
			if (z>=6 and abs(abs(x)-5)<=2) or (absf(x-farm_river_x(z))<1.3 and absf(z-3.8)>1.0 and z>=-10 and z<=9):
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
	var col=COLORS[int(p.seed)%COLORS.size()].lerp(DECOR_COLORS[int(p.seed/5)%5],.35 if p.seed>=5 else 0.0)
	tube(n,Vector3(0,.36,0),.045,.055,.72,Color("#78c975"))
	for side in [-1,1]:
		var leaf=ball(n,Vector3(side*.22,.48,0),Vector3(.48,.14,.25),Color("#58be7c"))
		leaf.rotation_degrees.z=side*35
	if p.seed>=5 and int(p.seed)%3==0:
		tube(n,Vector3(0,.71,0),.07,.26,.57,col,.45)
	elif p.seed>=5 and int(p.seed)%3==1:
		for dx in [-.19,.19]:ball(n,Vector3(dx,.72,.03),Vector3(.35,.40,.35),col,.6)
	else:ball(n,Vector3(0,.82,0),Vector3(.48,.53,.48),col,1.1 if p.seed>0 else .15)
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
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme=make_theme()
	var header=PanelContainer.new()
	hud_header=header
	header.position=Vector2(20,55)
	header.custom_minimum_size=Vector2(670,74)
	header.add_theme_stylebox_override("panel",glass(Color("#13333be6")))
	header.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(header)
	var headrow=HBoxContainer.new()
	header.add_child(headrow)
	portrait=TextureRect.new()
	portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
	portrait.custom_minimum_size=Vector2(84,84)
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	headrow.add_child(portrait)
	var v=VBoxContainer.new()
	hud_details=v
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
	status.position=Vector2(24,172)
	status.add_theme_font_size_override("font_size",19)
	status.modulate=Color("#fff1c4")
	status.add_theme_color_override("font_outline_color",Color("#10242c"))
	status.add_theme_constant_override("outline_size",6)
	root.add_child(status)
	build_hint=Label.new()
	build_hint.position=Vector2(24,247)
	build_hint.modulate=Color("#ffecbc")
	build_hint.add_theme_color_override("font_outline_color",Color("#10242c"))
	build_hint.add_theme_constant_override("outline_size",6)
	root.add_child(build_hint)
	build_hint.hide()
	var right=VBoxContainer.new()
	farm_right=right
	farm_scroll=make_side_scroll(root,right)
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
	drag_button.custom_minimum_size=Vector2(216,43)
	drag_button.add_theme_stylebox_override("normal",style(Color("#315e5b")))
	drag_button.pressed.connect(toggle_drag)
	right.add_child(drag_button)
	button(right,"IKUTI CHIBI",follow_player)
	button(right,"AKTIVITAS",show_activities)
	button(right,"KARAKTER",show_characters)
	button(right,"BENGKEL",show_weapons)
	button(right,"EKSPANSI",show_expansions)
	button(right,"DESA & KREASI",show_village)
	button(right,"JELAJAH DUNIA",func():adventure.show_map())
	button(right,"DUNGEON",func():adventure.dungeon.show_menu())
	var footer=PanelContainer.new()
	farm_footer=footer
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
	menu_dim=ColorRect.new()
	menu_dim.color=Color(.02,.05,.08,.66)
	menu_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_dim.mouse_filter=Control.MOUSE_FILTER_STOP
	menu_dim.z_index=49
	menu_dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:close_menu())
	root.add_child(menu_dim)
	menu_dim.hide()
	panel=PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left=-302
	panel.offset_right=302
	panel.offset_top=-275
	panel.offset_bottom=275
	panel.add_theme_stylebox_override("panel",glass(Color("#112a32e8")))
	panel.z_index=50
	root.add_child(panel)
	photo_button=Button.new()
	photo_button.theme=root.theme
	photo_button.text="Foto"
	photo_button.position=Vector2(20,208)
	photo_button.custom_minimum_size=Vector2(90,40)
	photo_button.add_theme_stylebox_override("normal",style(Color("#315e5b")))
	photo_button.pressed.connect(toggle_photo)
	canvas.add_child(photo_button)
	var panel_body=VBoxContainer.new()
	panel.add_child(panel_body)
	button(panel_body,"TUTUP ×",close_menu)
	menu_scroll=new_ui_scroll()
	menu_scroll.custom_minimum_size=Vector2(0,200)
	menu_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	panel_body.add_child(menu_scroll)
	menu=VBoxContainer.new()
	menu.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	menu.add_theme_constant_override("separation",6)
	menu_scroll.add_child(menu)
	scroll_tip=Label.new()
	scroll_tip.text="Geser untuk melihat pilihan lainnya"
	scroll_tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	scroll_tip.modulate=Color("#b6e6d4")
	scroll_tip.add_theme_font_size_override("font_size",14)
	panel_body.add_child(scroll_tip)
	panel.hide()
	make_fishing_ui(root)
	header_toggle=fold_button(root,"STATUS ▴",Vector2(20,12),0)
	right_toggle=fold_button(root,"MENU ▴",Vector2(1062,12),1)
	right_toggle.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right_toggle.offset_left=-266
	right_toggle.offset_right=-128
	right_toggle.offset_top=12
	right_toggle.offset_bottom=49
	bottom_toggle=fold_button(root,"AKSI ▾",Vector2(20,575),2)
	bottom_toggle.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	bottom_toggle.offset_left=20
	bottom_toggle.offset_right=158
	bottom_toggle.offset_top=-145
	bottom_toggle.offset_bottom=-108
	compact_hp=ProgressBar.new()
	compact_hp.position=Vector2(176,16)
	compact_hp.custom_minimum_size=Vector2(224,28)
	compact_hp.show_percentage=false
	compact_hp.mouse_filter=Control.MOUSE_FILTER_IGNORE
	compact_hp.add_theme_stylebox_override("background",style(Color("#291d2aee")))
	compact_hp.add_theme_stylebox_override("fill",style(Color("#ef5965")))
	root.add_child(compact_hp)
	compact_hp_label=Label.new()
	compact_hp_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	compact_hp_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	compact_hp_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	compact_hp_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	compact_hp.add_child(compact_hp_label)
	apply_hud_folds()
	setup_audio_buses()
	music=AudioStreamPlayer.new()
	add_child(music)
	music.bus="Music"
	music.stream=load("res://assets/music.wav")
	music.volume_db=-19
	dragon_music=AudioStreamPlayer.new()
	dragon_music.bus="Music"
	dragon_music.volume_db=-60.0
	add_child(dragon_music)
	music.finished.connect(func():
		if music_on: music.play())
	sound=AudioStreamPlayer.new()
	add_child(sound)
	sound.bus="SFX"
	sound.stream=load("res://assets/chime.wav")
	sound.volume_db=-13
	attack_sound=make_audio("res://assets/attack.wav",-10)
	death_sound=make_audio("res://assets/defeat.wav",-10)
	loot_sound=make_audio("res://assets/loot.wav",-12)
	footstep=make_audio("res://assets/step.wav",-22)
	hit_sound=make_audio("res://assets/hit.wav",-7)
	crit_sound=make_audio("res://assets/critical.wav",-8)
	enemy_sound=make_audio("res://assets/enemy_hit.wav",-9)
	spell_sound=make_audio("res://assets/spell.wav",-8)
	apply_volumes()

func fold_button(parent:Control,txt:String,pos:Vector2,slot:int)->Button:
	var b=Button.new()
	b.text=txt
	b.position=pos
	b.custom_minimum_size=Vector2(138,37)
	b.add_theme_stylebox_override("normal",style(Color("#214f52ec")))
	b.pressed.connect(func():toggle_hud_fold(slot))
	parent.add_child(b)
	return b

func toggle_hud_fold(slot:int):
	hud_fold[slot]=not hud_fold[slot]
	apply_hud_folds()

func apply_hud_folds():
	if not is_instance_valid(hud_header):return
	var exploring=is_instance_valid(adventure) and adventure.active()
	hud_header.visible=true
	hud_details.visible=not hud_fold[0]
	hud_header.custom_minimum_size=Vector2(104,0) if hud_fold[0] else Vector2(670,74)
	hud_header.reset_size()
	farm_right.visible=not exploring and not hud_fold[1]
	farm_scroll.visible=farm_right.visible
	farm_footer.visible=not exploring and not hud_fold[2]
	if is_instance_valid(adventure):
		adventure.side.visible=exploring and not hud_fold[1]
		adventure.side_scroll.visible=adventure.side.visible
		adventure.bottom.visible=exploring and not hud_fold[2]
		adventure.combat_panel.visible=exploring and not hud_fold[2]
	header_toggle.text="STATUS ▾" if hud_fold[0] else "STATUS ▴"
	right_toggle.text="MENU ◀" if hud_fold[1] else "MENU ▶"
	bottom_toggle.text="AKSI ▴" if hud_fold[2] else "AKSI ▾"
	bottom_toggle.offset_top=-53 if hud_fold[2] else -145
	bottom_toggle.offset_bottom=bottom_toggle.offset_top+37
	status.position.y=172
	photo_button.position.y=208

func combat_text(parent:Node3D,pos:Vector3,txt:String,color:Color)->Label3D:
	var label=make_label(parent,txt,pos,color,50)
	label.no_depth_test=true
	label.pixel_size=.011
	return label

func make_audio(path: String,volume: float) -> AudioStreamPlayer:
	var a=AudioStreamPlayer.new()
	add_child(a)
	a.bus="SFX"
	a.stream=load(path)
	a.volume_db=volume
	return a

func play_sfx(a: AudioStreamPlayer):
	if sfx_on and is_instance_valid(a):a.play()

func new_ui_scroll() -> ScrollContainer:
	var sc:=ScrollContainer.new()
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	sc.follow_focus=true
	sc.mouse_filter=Control.MOUSE_FILTER_STOP
	var bar:=sc.get_v_scroll_bar()
	bar.custom_minimum_size.x=11
	bar.add_theme_stylebox_override("scroll",style(Color("#142a2ac0")))
	bar.add_theme_stylebox_override("grabber",style(Color("#8fd4bcaa")))
	return sc

func make_side_scroll(root:Control,content:VBoxContainer) -> ScrollContainer:
	var sc:=new_ui_scroll()
	root.add_child(sc)
	sc.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	sc.offset_left=-272
	sc.offset_right=-16
	sc.offset_top=57
	sc.offset_bottom=-105
	content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",3)
	sc.add_child(content)
	return sc

func glass(c:Color) -> StyleBoxFlat:
	var s:=style(c)
	s.set_border_width_all(1)
	s.border_width_top=2
	s.border_color=Color("#a1e1d586")
	s.shadow_color=Color("#08192399")
	s.shadow_size=12
	s.shadow_offset=Vector2(0,5)
	return s

func style(c: Color) -> StyleBoxFlat:
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(18)
	s.set_border_width_all(2)
	s.border_color=Color(.62,.86,.78,.30)
	s.shadow_color=Color(0,0,0,.34)
	s.shadow_size=8
	s.shadow_offset=Vector2(0,3)
	s.content_margin_left=12
	s.content_margin_right=12
	s.content_margin_top=8
	s.content_margin_bottom=8
	return s

func ui_font(weight: int) -> Font:
	if not ResourceLoader.exists(UI_FONT):return null
	var v=FontVariation.new()
	v.base_font=load(UI_FONT)
	var tag=TextServerManager.get_primary_interface().name_to_tag("weight")
	v.variation_opentype={tag:float(weight)}
	return v

func glow_texture(c: Color,hard: float,px: int=64) -> Texture2D:
	var g=Gradient.new()
	g.offsets=PackedFloat32Array([0.0,hard,1.0])
	g.colors=PackedColorArray([c,c,Color(c.r,c.g,c.b,0.0)])
	var t=GradientTexture2D.new()
	t.gradient=g
	t.fill=GradientTexture2D.FILL_RADIAL
	t.fill_from=Vector2(.5,.5)
	t.fill_to=Vector2(1.0,.5)
	t.width=px
	t.height=px
	return t

func make_theme() -> Theme:
	var t=Theme.new()
	t.default_font_size=19
	var f=ui_font(500)
	if f:t.default_font=f
	var bf=ui_font(650)
	if bf:t.set_font("font","Button",bf)
	t.set_color("font_color","Label",Color("#f6f1e3"))
	t.set_stylebox("normal","Button",style(Color("#2f5d5a")))
	t.set_stylebox("hover","Button",style(Color("#44806f")))
	t.set_stylebox("pressed","Button",style(Color("#b08242")))
	t.set_stylebox("disabled","Button",style(Color("#2a3a40aa")))
	t.set_stylebox("focus","Button",StyleBoxEmpty.new())
	t.set_color("font_color","Button",Color("#fff6e0"))
	t.set_color("font_hover_color","Button",Color.WHITE)
	t.set_color("font_pressed_color","Button",Color("#2a1c0c"))
	t.set_color("font_disabled_color","Button",Color("#8fa0a0"))
	t.set_color("icon_pressed_color","Button",Color("#2a1c0c"))
	t.set_constant("h_separation","Button",8)
	t.set_stylebox("panel","PanelContainer",style(Color("#193341f5")))
	var line=StyleBoxLine.new()
	line.color=Color(.62,.86,.78,.28)
	line.thickness=2
	t.set_stylebox("separator","HSeparator",line)
	t.set_constant("separation","HSeparator",14)
	var rail=StyleBoxFlat.new()
	rail.bg_color=Color("#0e1f28")
	rail.set_corner_radius_all(6)
	rail.content_margin_top=5
	rail.content_margin_bottom=5
	t.set_stylebox("slider","HSlider",rail)
	var fill=StyleBoxFlat.new()
	fill.bg_color=Color("#e0a94f")
	fill.set_corner_radius_all(6)
	t.set_stylebox("grabber_area","HSlider",fill)
	var fill_hi=fill.duplicate()
	fill_hi.bg_color=Color("#f2c56f")
	t.set_stylebox("grabber_area_highlight","HSlider",fill_hi)
	var knob=glow_texture(Color("#ffe3a8"),.82,36)
	t.set_icon("grabber","HSlider",knob)
	t.set_icon("grabber_highlight","HSlider",knob)
	t.set_icon("grabber_disabled","HSlider",knob)
	return t

func press_pop(b: Button,down: bool):
	if not is_instance_valid(b):return
	b.pivot_offset=b.size/2
	var tw=b.create_tween()
	tw.tween_property(b,"scale",Vector2(.95,.95) if down else Vector2.ONE,.07)

func button(parent: Node,text: String,cb: Callable) -> Button:
	var b=Button.new()
	b.text=text
	b.custom_minimum_size=Vector2(128,52 if parent.get_parent() is ScrollContainer and parent!=menu else 42)
	b.focus_mode=Control.FOCUS_NONE
	var key=text.strip_edges()
	if UI_ICONS.has(key):
		var p="res://assets/ui/icons/%s.svg"%UI_ICONS[key]
		if ResourceLoader.exists(p):
			b.icon=load(p)
			b.expand_icon=true
			b.add_theme_constant_override("icon_max_width",24)
	b.button_down.connect(func():press_pop(b,true))
	b.button_up.connect(func():press_pop(b,false))
	b.add_theme_stylebox_override("normal",glass(Color("#315951e1")))
	b.add_theme_stylebox_override("hover",glass(Color("#497f72e9")))
	b.add_theme_stylebox_override("pressed",glass(Color("#478878")))
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func section_label(text: String):
	var l=Label.new()
	l.text=text
	l.add_theme_font_size_override("font_size",16)
	l.add_theme_color_override("font_color",Color("#8fd6bd"))
	menu.add_child(l)

func info_label(text: String,size: int=18,color: Color=Color("#e8e2d0")):
	var l=Label.new()
	l.text=text
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size=Vector2(430,0)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	menu.add_child(l)

func open_menu(title: String):
	for n in menu.get_children():
		menu.remove_child(n)
		n.queue_free()
	var l=Label.new()
	l.text=title
	l.add_theme_font_size_override("font_size",30)
	l.add_theme_color_override("font_color",Color("#ffe3a8"))
	menu.add_child(l)
	if title!="PILIH KARAKTER":menu.add_child(HSeparator.new())
	if not panel.visible or menu_closing:
		menu_closing=false
		if menu_tween and menu_tween.is_valid():menu_tween.kill()
		panel.show()
		menu_dim.show()
		if DisplayServer.get_name()!="headless":
			panel.pivot_offset=panel.size/2
			panel.modulate.a=0.0
			panel.scale=Vector2(.94,.94)
			menu_dim.modulate.a=0.0
			menu_tween=create_tween().set_parallel(true)
			menu_tween.tween_property(panel,"modulate:a",1.0,.16)
			menu_tween.tween_property(panel,"scale",Vector2.ONE,.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			menu_tween.tween_property(menu_dim,"modulate:a",1.0,.16)
	var sc=menu.get_parent() as ScrollContainer
	if sc:sc.set_deferred("scroll_vertical",0)
	touch_menu.reset()
	pause_game=true

func close_menu():
	touch_menu.reset()
	pause_game=title_active
	if not panel.visible or menu_closing:return
	if menu_tween and menu_tween.is_valid():menu_tween.kill()
	if DisplayServer.get_name()=="headless":
		panel.hide()
		menu_dim.hide()
		return
	menu_closing=true
	menu_tween=create_tween().set_parallel(true)
	menu_tween.tween_property(panel,"modulate:a",0.0,.12)
	menu_tween.tween_property(menu_dim,"modulate:a",0.0,.12)
	menu_tween.chain().tween_callback(finish_close_menu)

func finish_close_menu():
	if not menu_closing:return
	menu_closing=false
	panel.hide()
	menu_dim.hide()
	panel.modulate.a=1.0
	panel.scale=Vector2.ONE

func setup_audio_buses():
	for n in ["Music","SFX"]:
		if AudioServer.get_bus_index(n)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,n)

func apply_volumes():
	var mi=AudioServer.get_bus_index("Music")
	if mi>=0:
		AudioServer.set_bus_volume_db(mi,linear_to_db(maxf(music_vol,.0001)))
		AudioServer.set_bus_mute(mi,music_vol<=.001)
	var si=AudioServer.get_bus_index("SFX")
	if si>=0:
		AudioServer.set_bus_volume_db(si,linear_to_db(maxf(sfx_vol,.0001)))
		AudioServer.set_bus_mute(si,sfx_vol<=.001)

func volume_row(title: String,value: float,cb: Callable):
	var l=Label.new()
	l.text="%s  %d%%"%[title,int(round(value*100.0))]
	menu.add_child(l)
	var sl=HSlider.new()
	sl.min_value=0.0
	sl.max_value=1.0
	sl.step=.05
	sl.value=value
	sl.custom_minimum_size=Vector2(0,36)
	sl.value_changed.connect(func(v):volume_moved(v,l,title,cb))
	sl.drag_ended.connect(func(_c):save_game())
	menu.add_child(sl)

func volume_moved(v: float,l: Label,title: String,cb: Callable):
	cb.call(v)
	apply_volumes()
	l.text="%s  %d%%"%[title,int(round(v*100.0))]

func show_settings():
	open_menu("PENGATURAN")
	section_label("GRAFIS")
	button(menu,"Grafis: "+["Low","Medium","High","Ultra","Ultra+"][quality],func(): quality=(quality+1)%5; update_quality(); show_settings())
	button(menu,"Bloom: "+("ON" if bloom_on else "OFF"),func(): bloom_on=not bloom_on; update_quality(); show_settings())
	button(menu,"Intensitas glow: %.1f"%bloom_intensity,func(): bloom_intensity=1.0 if bloom_intensity>=2.5 else bloom_intensity+.5; update_quality(); show_settings())
	section_label("SUARA")
	button(menu,"Musik: "+("ON" if music_on else "OFF"),toggle_music)
	button(menu,"Efek suara: "+("ON" if sfx_on else "OFF"),func(): sfx_on=not sfx_on; show_settings())
	volume_row("Volume musik",music_vol,func(v):music_vol=v)
	volume_row("Volume efek",sfx_vol,func(v):sfx_vol=v)
	section_label("LAINNYA")
	button(menu,"Menu Utama",func():close_menu();show_title())
	button(menu,"Kredit & Lisensi",show_credits)
	button(menu,"Versi 1.9.8",tap_version)
	if unlocked:
		button(menu,"AI Autopilot: "+("ON" if ai else "OFF"),func(): ai=not ai; show_settings())
		button(menu,"Strategi AI: "+["Seimbang","Profit","Panen","Guardian","Progress","Peternak","Sosial","Explorer","Ultimate"][ai_mode],func(): ai_mode=(ai_mode+1)%9; show_settings())
	button(menu,"Kembali",close_menu)

func show_credits():
	open_menu("KREDIT & LISENSI")
	info_label("Glowstead: Enchanted Farm",22,Color("#ffe3a8"))
	info_label("Karakter petualang: KayKit Adventurers Pack oleh Kay Lousberg (CC0).")
	info_label("Bramble, pohon, semak, batu, koin dan lebah: Quaternius Ultimate Platformer Pack (CC0).")
	info_label("Font Fredoka: The Fredoka Project Authors (SIL Open Font License 1.1).")
	info_label("Ikon antarmuka: Material Design Icons oleh Google (Apache License 2.0).")
	info_label("Dunia, musik dan efek suara dibuat khusus untuk Glowstead.")
	info_label("Bestiary: Quaternius, Kay Lousberg (KayKit), br-n518, Gobkit dan Left It Running (CC0).")
	info_label("Ratu Laba-laba: Spider – Low Poly – Animated oleh RetroVandal / Psionic Games (CC BY 4.0), diadaptasi untuk Glowstead.")
	info_label("Rincian sumber dan modifikasi: assets/bestiary/CREDITS.txt.")
	info_label("Rumah dan kincir: Quaternius. Pilar: KayKit. Air terjun: Pixor. Ketiganya CC0.")
	info_label("Hunter dan Fire Dragon: lihat assets/crossover/CREDITS.txt.")
	button(menu,"Kembali",show_settings)

func show_title():
	if (DisplayServer.get_name()=="headless" and not allow_title_headless) or not is_instance_valid(hud_root) or is_instance_valid(title_layer):return
	title_active=true
	pause_game=true
	hud_hidden_state.clear()
	for c in hud_root.get_children():
		if c==panel or c==menu_dim:continue
		if c is CanvasItem:
			hud_hidden_state[c]=c.visible
			c.visible=false
	if is_instance_valid(photo_button):
		hud_hidden_state[photo_button]=photo_button.visible
		photo_button.visible=false
	title_layer=Control.new()
	title_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_layer.mouse_filter=Control.MOUSE_FILTER_STOP
	title_layer.z_index=40
	hud_root.add_child(title_layer)
	var scrim=TextureRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode=TextureRect.STRETCH_SCALE
	scrim.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var sg=Gradient.new()
	sg.offsets=PackedFloat32Array([0.0,.50,1.0])
	sg.colors=PackedColorArray([Color(.03,.07,.10,.97),Color(.04,.09,.13,.86),Color(.04,.09,.13,.10)])
	var st=GradientTexture2D.new()
	st.gradient=sg
	st.fill_from=Vector2(0,.5)
	st.fill_to=Vector2(1,.5)
	st.width=256
	st.height=8
	scrim.texture=st
	title_layer.add_child(scrim)
	var fx=CPUParticles2D.new()
	fx.position=Vector2(640,380)
	fx.amount=36
	fx.lifetime=8.0
	fx.preprocess=8.0
	fx.texture=glow_texture(Color("#ffe9a8"),.05,32)
	fx.emission_shape=CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fx.emission_rect_extents=Vector2(640,340)
	fx.direction=Vector2(0,-1)
	fx.spread=40.0
	fx.gravity=Vector2.ZERO
	fx.initial_velocity_min=6.0
	fx.initial_velocity_max=24.0
	fx.scale_amount_min=.15
	fx.scale_amount_max=.45
	var ramp=Gradient.new()
	ramp.offsets=PackedFloat32Array([0.0,.2,.8,1.0])
	ramp.colors=PackedColorArray([Color(1,1,1,0),Color(1,1,1,.9),Color(1,1,1,.9),Color(1,1,1,0)])
	fx.color_ramp=ramp
	title_layer.add_child(fx)
	var title_view=title_layer
	fx.position=title_view.size*.5
	fx.emission_rect_extents=title_view.size*.5
	title_view.resized.connect(func():
		fx.position=title_view.size*.5
		fx.emission_rect_extents=title_view.size*.5)
	if is_instance_valid(portrait) and portrait.texture:
		var pr=TextureRect.new()
		pr.texture=portrait.texture
		pr.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pr.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pr.custom_minimum_size=Vector2(340,380)
		pr.size=Vector2(340,380)
		pr.position=Vector2(820,170)
		pr.mouse_filter=Control.MOUSE_FILTER_IGNORE
		title_layer.add_child(pr)
		pr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		pr.offset_left=-460
		pr.offset_right=-120
		var bob=pr.create_tween().set_loops()
		bob.tween_property(pr,"position:y",156.0,2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		bob.tween_property(pr,"position:y",170.0,2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var col=VBoxContainer.new()
	col.position=Vector2(96,120)
	col.custom_minimum_size=Vector2(420,0)
	col.add_theme_constant_override("separation",12)
	title_layer.add_child(col)
	var t1=Label.new()
	t1.text="GLOWSTEAD"
	t1.add_theme_font_size_override("font_size",88)
	t1.add_theme_color_override("font_color",Color("#ffe2a6"))
	t1.add_theme_color_override("font_outline_color",Color("#3a2410"))
	t1.add_theme_constant_override("outline_size",10)
	t1.add_theme_color_override("font_shadow_color",Color(0,0,0,.45))
	t1.add_theme_constant_override("shadow_offset_y",5)
	col.add_child(t1)
	var t2=Label.new()
	t2.text="Enchanted Farm"
	t2.add_theme_font_size_override("font_size",32)
	t2.add_theme_color_override("font_color",Color("#9fe3c8"))
	t2.add_theme_color_override("font_outline_color",Color("#10241f"))
	t2.add_theme_constant_override("outline_size",6)
	col.add_child(t2)
	var gap=Control.new()
	gap.custom_minimum_size=Vector2(0,26)
	col.add_child(gap)
	var items: Array=[t1,t2]
	var has_save=FileAccess.file_exists(storage)
	var specs=[[("LANJUTKAN" if has_save else "MULAI BERMAIN"),hide_title],["PENGATURAN",show_settings],["KREDIT",show_credits],["KELUAR",func():get_tree().quit()]]
	for sp in specs:
		var b=button(col,sp[0],sp[1])
		b.custom_minimum_size=Vector2(380,60)
		b.add_theme_font_size_override("font_size",24)
		items.append(b)
	var ver=Label.new()
	ver.text="v1.9.8"
	ver.position=Vector2(26,680)
	ver.modulate=Color(1,1,1,.55)
	title_layer.add_child(ver)
	ver.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	ver.offset_left=26
	ver.offset_top=-40
	ver.offset_right=126
	ver.offset_bottom=-12
	var idx=0
	for it in items:
		it.modulate.a=0.0
		var tw=it.create_tween()
		tw.tween_interval(.07*idx)
		tw.tween_property(it,"modulate:a",1.0,.35)
		idx+=1
	var pulse=t1.create_tween().set_loops()
	pulse.tween_property(t1,"self_modulate",Color(1.25,1.12,.9),1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(t1,"self_modulate",Color.WHITE,1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func hide_title():
	if not is_instance_valid(title_layer):return
	var tl=title_layer
	title_layer=null
	title_active=false
	for c in hud_hidden_state.keys():
		if is_instance_valid(c):c.visible=hud_hidden_state[c]
	hud_hidden_state.clear()
	apply_hud_folds()
	pause_game=panel.visible
	tl.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var tw=tl.create_tween()
	tw.tween_property(tl,"modulate:a",0.0,.3)
	tw.tween_callback(tl.queue_free)

func toggle_music():
	music_on=not music_on
	if music_on: music.play()
	else:
		music.stop()
		if is_instance_valid(dragon_music): dragon_music.stop()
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
	button(menu,"Katalog 40 benih",show_seed_catalog)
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
	env.glow_bloom=[.06,.11,.20,.33,.40][quality]
	sun.shadow_enabled=quality>0
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X,Viewport.MSAA_4X][quality]
	for i in range(particles.size()):
		particles[i][0].visible=i < [8,20,35,48,48][quality]
	glow_light.light_energy=[.8,1.2,1.6,2.0,2.4][quality]
	Engine.max_fps=[30,45,60,90,120][quality]

func say(s: String):
	if is_instance_valid(status): status.text=s
	var low=s.to_lower()
	if "dikalahkan" in low or "panen " in low or "berhasil" in low or "tertangkap" in low or "menetas" in low:set_mood("happy",2.1)
	elif "peti" in low or "meteor" in low:set_mood("surprise",1.7)
	elif "pingsan" in low or "merusak" in low:set_mood("sad",2.7)
	elif "energi habis" in low:set_mood("tired",2)

func next_seed():
	for i in range(SEEDS.size()):
		selected=(selected+1)%SEEDS.size()
		if seed_available(selected):break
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
	for i in range(SEEDS.size()):
		total+=int(inventory[i])*VALUE[i]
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
	objective.text=SEASONS[season]+" H"+str(village_day)+"  •  "+"%s  •  XP %d/%d   •   Lumbung %d/%d   •   %s"%[biome(),xp,goal(),count_stock(),barn*12,"AI AKTIF" if ai else ("Malam" if sun.light_energy<.8 else "Siang")]
	if is_instance_valid(compact_hp):
		compact_hp.value=hp
		compact_hp_label.text="HP %d / 100"%int(hp)
	seed_label.text="%s | Kristal %d\n%d koin / benih"%[SEEDS[selected],crystals,PRICE[selected]]

func _unhandled_input(event):
	if pause_game:return
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_points[event.index] = event.position
			touch_starts[event.index] = event.position
			if touch_points.size()==1:decor_drag_select(event.position,event.index)
			if touch_points.size() >= 2:
				decor_drag_cancel()
				touch_pinched = true
				var keys = touch_points.keys()
				pinch_distance = touch_points[keys[0]].distance_to(touch_points[keys[1]])
		else:
			if decor_dragging and decor_pointer_id==event.index and not touch_pinched:
				decor_drag_finish(event.position)
			elif touch_points.has(event.index) and not touch_pinched and not touch_dragged and event.position.distance_to(touch_starts[event.index]) < 20.0:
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
			if not decor_drag_step(event.position):drag_motion(previous,event.position)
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
				decor_drag_select(event.position,-1)
			else:
				if mouse_down and decor_dragging:decor_drag_finish(event.position)
				elif mouse_down and not mouse_dragged:handle_tap(event.position)
				mouse_down=false
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and mouse_down and event.device != InputEvent.DEVICE_ID_EMULATION:
		if mouse_dragged or event.position.distance_to(mouse_start)>12:
			mouse_dragged=true
			if not decor_drag_step(event.position):drag_motion(event.position-event.relative,event.position)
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
	if is_instance_valid(adventure) and adventure.active():adventure.tap(pos);return
	if build_mode>0:
		build_at(ground_at(pos))
		return
	for v in visitors:
		if pos.distance_to(camera.unproject_position(v.node.position+Vector3(0,.8,0)))<35+zoom_factor*10:
			show_npc(v.id)
			return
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
			show_animal(i)
			return
	if is_instance_valid(merchant) and hit.distance_to(merchant.position)<1.3:
		show_merchant()
		return
	if hit.x>11.7 and hit.z< -5.5 and hit.z> -7.8:
		if hit.x<15:show_market()
		elif hit.x<19:show_workshops()
		else:show_festival()
		return
	for w in workshop_nodes:
		if hit.distance_to(workshop_nodes[w].position)<.8:show_workshop(int(w));return
	if hit.x>7.6 and absf(hit.x-farm_river_x(hit.z))<2.0 and hit.z>-8.0 and hit.z<8.0 and absf(hit.z-3.8)>1.0:
		order("fish",-1,Vector3(8.0 if hit.z>=5.6 else 7.35,0,clampf(hit.z,-7.8,8.0)))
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
	var kind=rng.randi_range(0,mini(19,6+int(level/2))) if force_kind<0 else clampi(force_kind,0,19)
	var elite=rng.randf()<.13
	var boss=level>=10 and level%10==0 and boss_spawned!=level
	if boss:boss_spawned=level
	var names=["Fire Slime","Ice Slime","Venom Slime","Thunder Slime","Mushroom","Forest Golem","Night Spirit"]
	if force_kind<0 and sun.light_energy<.7 and rng.randf()<.4:kind=6 if level<12 else 13
	var colors=[Color("#ff784a"),Color("#77dfff"),Color("#8ee55c"),Color("#e3baff"),Color("#ff7dad"),Color("#82a878"),Color("#b08cff")]
	var original_kind=kind
	var family=kind%7
	if original_kind>=7:
		names.append_array(["Crystal Slime","Peach Slime","Mint Slime","Astral Slime","Rose Mushroom","Moss Golem","Moon Wisp","Ember Orb","Frost Orb","Poison Sprout","Storm Sprite","Pumpkin Imp","Starlight Guardian"])
	var col: Color=colors[family].lerp(DECOR_COLORS[(original_kind/7)%5],.45 if original_kind>=7 else 0.0)
	kind=family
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
	if original_kind>=7:
		for side in [-1,1]:tube(model,Vector3(side*.37,.83,0),0,.14,.50,col.lightened(.35),.8)
	var name_text=("BOSS " if boss else ("ELITE " if elite else ""))+names[original_kind]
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
		if weapon_index==2 or weapon_index==3:
			if raid.active:raid.trail(player.position+Vector3(0,1.1,0),e.node.position+Vector3(0,1.0,0),weapon_color())
			else:launch_projectile(e.node.position)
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
		if not e.get("raider",false):
			kills+=1
			coins+=12+level*2+(35 if e.elite or e.boss else 0)
			award(8+(15 if e.boss else 0))
		play_sfx(death_sound)
		say(e.name+" dikalahkan!")
		if not e.get("raider",false) and (e.boss or e.elite or rng.randf()<.55):spawn_crate(pos,3 if e.boss else -1)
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
	if is_instance_valid(adventure) and adventure.maybe_depart():return
	if village_ai():return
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
		order("fish",-1,Vector3(7.35,0,-1));return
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
			selected=unlocked_seed_count()-1
			while selected>0 and coins<PRICE[selected]*3:selected-=1
		order("plot",best,plots[best].node.position)
	elif count_stock()>0:sell_all()
	elif enemies.size()>0:order("enemy",0,enemies[0].node.position)

func _process(delta):
	update_zoom_camera(delta)
	if is_instance_valid(adventure) and adventure.active():
		if raid.active:raid.finish("Bencana dihentikan karena meninggalkan kebun.",false)
		adventure.tick(delta)
		update_village_audio(delta)
		mix_dragon_audio(delta)
		update_portrait(delta)
		return
	mix_dragon_audio(delta)
	if pause_game:
		update_portrait(delta)
		return
	clock+=delta
	raid.tick(delta)
	update_village(delta)
	update_village_audio(delta)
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
	if event_clock>55 and not raid.active:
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
		a.ready=minf(12,a.ready+delta*.45*clampf(float(a.hunger)/70,.35,1.0))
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
	update_companion(delta)
	var daylight=(sin(clock*.035-0.9)+1.0)*.5
	sun.light_energy=(.18+daylight*2.15)*(.65 if rain_time>0 else 1.0)+lightning_time*22
	moon.light_energy=.35+(1-daylight)*.9
	env.fog_enabled=(rain_time>0 or season==3 or (quality>=4 and daylight<.35)) and quality>=2
	env.fog_density=.012 if rain_time>0 else (.006 if season==3 else .003)
	env.ambient_light_energy=.33+daylight*.36
	env.background_color=Color("#111a38").lerp([Color("#a9cbbf"),Color("#81c6cf"),Color("#caa591"),Color("#a5c2e2")][season],daylight*.65)
	sun.light_color=[Color("#ffd099"),Color("#fff1c1"),Color("#ffad76"),Color("#d5e5ff")][season]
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
	if enemy_clock>max(5,15-level*.12) and not raid.active:
		enemy_clock=0
		spawn_enemy()
	for e in enemies:
		if e.get("raider",false):
			raid.enemy_tick(e,delta)
			continue
		if raid.active:continue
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
			moving=false;stop_stride();do_action()
		else:
			player.position=player.position.move_toward(flat,delta*stride(diff,delta,3.6+tool_grade*.17))
	else:
		if not is_instance_valid(animator) or not animator.is_playing(): play_anim("Idle")
		stop_stride()
		if ai and fishing_state==0:ai_decide()
	save_clock+=delta
	if save_clock>12:save_clock=0;save_game()
	update_hud()

func save_game():
	var a=[]
	for p in plots:a.append([p.seed,p.age,p.water])
	var animal_save=[]
	for a1 in animals:
		animal_save.append({"name":a1.name,"kind":a1.kind,"hunger":a1.hunger,"happy":a1.happy,"health":a1.health,"age":a1.age,"ready":a1.ready})
	var f=FileAccess.open(storage+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify({"coins":coins,"level":level,"xp":xp,"harvests":harvests,"tool":tool_grade,"barn":barn,"land":land,"inventory":inventory,"quality":quality,"ai":ai,"unlocked":unlocked,"mode":ai_mode,"bloom":bloom_on,"intensity":bloom_intensity,"music":music_on,"sfx":sfx_on,"mvol":music_vol,"svol":sfx_vol,"auto_sell":auto_sell,"zoom":zoom_factor,"hp":hp,"kills":kills,"crystals":crystals,"fertilizer":fertilizer,"dragon":dragon_owned,"companion_kind":companion_kind,"fish":fish,"products":farm_products,"skill_points":skill_points,"combat_skill":combat_skill,"farm_skill":farm_skill,"decorated":decorated,"last_saved":Time.get_unix_time_from_system(),"hero":hero_index,"weapon":weapon_index,"weapon_levels":weapon_levels,"element":weapon_element,"estate":estate,"rod":rod_level,"fish_collection":fish_collection,"plots":a,"selected":selected,"village_day":village_day,"day_elapsed":day_elapsed,"friendship":friendship,"quests":quest_days,"decor_data":decor_data,"animals":animal_save,"workshops":workshop_levels,"production":production,"goods":goods_stock,"market_day":market_day,"market_seed":market_seed,"market_amount":market_amount,"market_claimed":market_claimed,"auction_day":auction_day,"house_level":house_level,"daily_catch":daily_catch,"festival_claimed":festival_claimed,"adventure":adventure.data() if is_instance_valid(adventure) else adventure_save}))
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
	bloom_on=d.get("bloom",true);bloom_intensity=float(d.get("intensity",1.5));music_on=d.get("music",true);sfx_on=d.get("sfx",true);music_vol=clampf(float(d.get("mvol",.8)),0.0,1.0);sfx_vol=clampf(float(d.get("svol",.9)),0.0,1.0);auto_sell=d.get("auto_sell",false)
	zoom_factor=clampf(float(d.get("zoom",1.0)), MIN_ZOOM, MAX_ZOOM)
	hp=float(d.get("hp",100))
	kills=int(d.get("kills",0));crystals=int(d.get("crystals",0));fertilizer=int(d.get("fertilizer",0));dragon_owned=d.get("dragon",false);companion_kind=clampi(int(d.get("companion_kind",0)),0,COMPANIONS.size()-1)
	fish=int(d.get("fish",0));farm_products=int(d.get("products",0));skill_points=int(d.get("skill_points",0));combat_skill=int(d.get("combat_skill",0));farm_skill=int(d.get("farm_skill",0));decorated=d.get("decorated",false)
	offline_seconds=clampf(Time.get_unix_time_from_system()-float(d.get("last_saved",Time.get_unix_time_from_system())),0,3600)
	hero_index=clampi(int(d.get("hero",6)),0,CHAR_NAMES.size()-1)
	weapon_index=clampi(int(d.get("weapon",0)),0,5)
	weapon_levels=d.get("weapon_levels",[maxi(1,tool_grade),1,1,1,1,1])
	weapon_element=clampi(int(d.get("element",0)),0,4)
	estate=clampi(int(d.get("estate",0)),0,2)
	rod_level=int(d.get("rod",1))
	fish_collection=d.get("fish_collection",{})
	saved_plots=d.get("plots",[])
	selected=clampi(int(d.get("selected",0)),0,SEEDS.size()-1)
	adventure_save=d.get("adventure",{})
	village_day=maxi(1,int(d.get("village_day",1)))
	day_elapsed=float(d.get("day_elapsed",0))
	friendship=d.get("friendship",[])
	quest_days=d.get("quests",[])
	decor_data=d.get("decor_data",[])
	animal_records=d.get("animals",[])
	workshop_levels=d.get("workshops",[])
	production=d.get("production",[])
	goods_stock=d.get("goods",[])
	market_day=int(d.get("market_day",0));market_seed=int(d.get("market_seed",0));market_amount=int(d.get("market_amount",3));market_claimed=d.get("market_claimed",false)
	auction_day=int(d.get("auction_day",0))
	house_level=int(d.get("house_level",1))
	daily_catch=int(d.get("daily_catch",0));festival_claimed=int(d.get("festival_claimed",0))
	quality=clampi(quality,0,4);ai_mode=clampi(ai_mode,0,8)

func load_plots():
	for i in range(min(plots.size(),saved_plots.size())):
		var a=saved_plots[i]
		plots[i].seed=int(a[0]);plots[i].age=float(a[1]);plots[i].water=a[2]
		if plots[i].seed>=0 and plots[i].water:plots[i].age=minf(GROW[plots[i].seed],plots[i].age+offline_seconds)
		plant_visual(i)

func setup_living_farm():
	for i in range(9):
		create_animal(i)
	for i in range(9,mini(animal_records.size(),18)):
		create_animal(clampi(int(animal_records[i].get("kind",0)),0,14))
	for i in range(mini(animals.size(),animal_records.size())):
		var a=animals[i];var r=animal_records[i]
		for key in ["name","hunger","happy","health","age","ready"]:
			if r.has(key):a[key]=r[key]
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
	if kind>=9:home=Vector3(13.5+float(animals.size()%5)*1.6,0,5.2+float(animals.size()%2)*1.2)
	n.position=home
	var model=Node3D.new()
	n.add_child(model)
	var names=["Sapi","Ayam","Domba","Kucing","Anjing","Anak Ayam","Bebek","Kelinci","Anak Domba","Kambing","Babi mini","Alpaka","Angsa","Lebah","Rubah"]
	var col=[Color("#e9e2d6"),Color("#fff0d9"),Color("#f4edec"),Color("#eaa45a"),Color("#c18b67"),Color("#fbe39a"),Color("#fff2a7"),Color("#d9b4c7"),Color("#e7ddd9"),Color("#e5c8a5"),Color("#e9a5a8"),Color("#d8c1ab"),Color("#f4f0dc"),Color("#f9ca5a"),Color("#e28b4e")][kind]
	if kind in [1,5,6,12,13]:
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
			if kind in [3,4,7,9,14]:tube(model,Vector3(x,.99,.33),0,.13,.30,col.darkened(.12))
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
	if kind in [5,7,8,13]:
		model.scale=Vector3.ONE*.63
		n.position=Vector3(-6+float(kind-5)*1.5,0,4.8)
		home=n.position
	if kind==10:ball(model,Vector3(0,.62,.62),Vector3(.32,.23,.24),Color("#e7848f"))
	if kind==11:tube(model,Vector3(0,.82,.33),.20,.26,.60,col)
	if kind==13:
		for x in [-.32,.32]:ball(model,Vector3(x,.59,0),Vector3(.42,.09,.30),Color("#daf5ff"),.15)
	if kind==14:ball(model,Vector3(0,.48,-.65),Vector3(.34,.42,.65),col)
	var tag=make_label(n,names[kind],Vector3(0,1.28,0),Color("#fff1d1"),25)
	animals.append({"node":n,"model":model,"kind":kind,"home":home,"goal":home,"timer":rng.randf_range(1,5),"ready":0.0,"name":names[kind],"hunger":100.0,"happy":75.0,"health":100.0,"age":0.0,"tag":tag})

func care_animal(id: int):
	if id<0 or id>=animals.size():return
	var a=animals[id]
	a.happy=minf(100,a.happy+15)
	a.hunger=minf(100,a.hunger+12)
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
	companion_rig={}
	if companion_kind==1 or companion_kind==2:
		var body=Node3D.new()
		dragon.add_child(body)
		var k:int=6 if companion_kind==1 else 8
		companion_rig=MONSTERS.build(self,body,k,false)
		body.scale=Vector3.ONE*.65
		if companion_rig.is_empty():
			ball(body,Vector3(0,.45,0),Vector3(.75,.6,.8),COMPANION_COLORS[companion_kind],.7)
		else:
			companion_rig.merge({"kind":k,"state":"","moving":false,"windup":0.0})
		make_label(dragon,COMPANIONS[companion_kind],Vector3(0,1.05,0),COMPANION_COLORS[companion_kind],24)
		return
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

func show_companions():
	open_menu("SAHABAT PETUALANG")
	if not dragon_owned:
		button(menu,"Buka sahabat: 12 kristal",func():hatch_dragon();show_companions())
	else:
		var desc=["Api • damage tambahan","Jaring • menahan monster","Roh • memulihkan HP"]
		for i in range(COMPANIONS.size()):
			button(menu,("%s%s • %s"%["✓ " if companion_kind==i else "",COMPANIONS[i],desc[i]]),func():select_companion(i);show_companions())
	button(menu,"Kembali",show_activities)

func select_companion(i:int):
	if not dragon_owned:return
	companion_kind=clampi(i,0,COMPANIONS.size()-1)
	if is_instance_valid(dragon):
		dragon.hide()
		dragon.queue_free()
		dragon=null
	create_dragon()
	dragon_clock=0.0
	companion_support=0.0
	say(COMPANIONS[companion_kind]+" bergabung!")
	save_game()

func update_companion(delta:float,expedition=null):
	if not is_instance_valid(dragon):return
	dragon_clock+=delta
	companion_support+=delta
	var goal=player.position+Vector3(1.05,0,.75)
	var target_id:int=-1
	var nearest:float=6.0
	var targets:Array=enemies if expedition==null else expedition.creatures
	for i in range(targets.size()):
		var e=targets[i]
		var dist:float=player.position.distance_to(e.node.position)
		if dist<nearest and (expedition==null or not expedition.dungeon.active or expedition.dungeon.line_clear(player.position,e.node.position)):
			nearest=dist
			target_id=i
	if target_id>=0:
		var enemy:Vector3=targets[target_id].node.position
		goal=enemy+(player.position-enemy).normalized()*1.5
	if expedition!=null:
		if expedition.is_water(goal.x,goal.z) and not expedition.bridge_at(goal.z):goal=player.position
		goal.y=expedition.walk_height(goal.x,goal.z)
	elif absf(goal.x-farm_river_x(goal.z))<1.6:goal.x=7.5
	goal.y+=0.0 if companion_kind==1 else .4+.12*sin(clock*4)
	if dragon.position.distance_to(player.position)>8.5:dragon.position=player.position
	var diff:Vector3=goal-dragon.position
	if diff.length()>.08:
		var step:Vector3=dragon.position.move_toward(goal,delta*5.5)
		if expedition!=null and expedition.dungeon.active and not expedition.dungeon.line_clear(dragon.position,step):
			step=player.position
		dragon.position=step
		if Vector2(diff.x,diff.z).length()>.1:dragon.rotation.y=lerp_angle(dragon.rotation.y,atan2(diff.x,diff.z),minf(1,delta*7))
	if not companion_rig.is_empty():
		companion_rig.moving=diff.length()>.25
		companion_rig.windup=0.3 if dragon_clock<.3 else 0.0
		MONSTERS.animate(companion_rig,clock,delta)
	if target_id>=0 and dragon_clock>=2.7 and dragon.position.distance_to(targets[target_id].node.position)<3.8:
		dragon_clock=0.0
		if expedition!=null:expedition.attack_creature(target_id,false,true)
		else:
			if companion_kind==1:targets[target_id].speed=maxf(.35,targets[target_id].speed*.82)
			strike(target_id,true)
	elif target_id<0 and expedition==null and companion_support>9.0:
		for p in plots:
			if p.seed>=0 and not p.water and player.position.distance_to(p.node.position)<5:
				p.water=true
				companion_support=0.0
				flash(p.node.position+Vector3(0,.4,0),Color("#9defff"),5)
				break
	if companion_kind==2 and hp<72 and companion_support>12:
		hp=minf(100,hp+8)
		companion_support=0.0
		if expedition!=null:expedition.combat_fx(player.position,COMPANION_COLORS[2],false)
		else:flash(player.position+Vector3(0,.7,0),COMPANION_COLORS[2],6)

func fish_now():
	fish+=1
	coins+=rng.randi_range(7,16)
	award(3)
	flash(Vector3(9.3,.3,player.position.z),Color("#9defff"),8)
	say("Ikan tertangkap! Total %d"%fish)
	chime()

func show_activities():
	open_menu("AKTIVITAS KEBUN")
	button(menu,"MODE BENCANA • Penjaga Arus",show_riverguard)
	button(menu,"GESER DEKORASI",func():begin_build(2))
	button(menu,"Skill tempur +1 (%d poin)"%skill_points,func(): buy_skill("combat"); show_activities())
	button(menu,"Skill tani +1 (%d poin)"%skill_points,func(): buy_skill("farm"); show_activities())
	button(menu,"Craft pupuk: 2 kristal",func(): craft_fertilizer(); show_activities())
	button(menu,"Gunakan pupuk (%d)"%fertilizer,func(): fertilize_all(); show_activities())
	button(menu,"SAHABAT • "+(COMPANIONS[companion_kind] if dragon_owned else "Buka telur"),show_companions)
	button(menu,"Dekorasi kebun: 45 koin",func(): buy_decoration(); show_activities())
	button(menu,"KOLEKSI IKAN / JORAN",show_fishing_shop)
	button(menu,"JELAJAH DUNIA",func():adventure.show_map())
	button(menu,"DESA & KREASI",show_village)
	button(menu,"Kembali",close_menu)

func show_riverguard():
	open_menu("MODE BENCANA • PENJAGA ARUS")
	info_label("Penyusup AI masuk dalam tiga gelombang dan menembaki pilar penjaga. Ketuk penyusup seperti saat melawan monster.")
	info_label("Kerusakan pilar hanya berlaku selama mode ini. Tidak menghapus tanaman atau bangunan.")
	if raid.active:
		info_label("Gelombang %d/3 · %d detik tersisa"%[raid.wave,ceili(raid.left)])
		button(menu,"Hentikan simulasi",func():raid.finish("Simulasi dihentikan.",false);close_menu())
	else:button(menu,"Mulai mode bencana",raid.start)
	button(menu,"Kembali",show_activities)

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
	if dragon_owned:say("Sahabat sudah dibuka");return
	if crystals<12:say("Butuh 12 kristal");return
	crystals-=12
	dragon_owned=true
	create_dragon()
	save_game()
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
		elif hero_index==7:portrait.texture=load(HUNTER_BADGE)
		mood_label.text=CHAR_NAMES[hero_index]+" • "+({"normal":"Tenang","happy":"Bahagia","sad":"Sedih","focus":"Fokus","tired":"Lelah","surprise":"Terkejut"}.get(expression,"Tenang"))
	if is_instance_valid(portrait):
		portrait.self_modulate=Color.WHITE.lerp(Color("#fff4c5"),.1+.1*sin(blink_clock*3))
	for eye in face_eyes:
		if is_instance_valid(eye):eye.scale.y=.015 if blinking else .152
	if is_instance_valid(face_mouth):
		face_mouth.scale.y=.09 if expression=="surprise" else (.06 if expression=="happy" else .034)

func show_characters():
	open_menu("PILIH KARAKTER")
	for i in [7,0,1,2,3,4,5,6]:
		var b=Button.new()
		b.text=("Hunter · Dragon Hunter" if i==7 else CHAR_NAMES[i]+"  •  "+CHAR_ROLES[i])+("  ✓" if i==hero_index else "")
		b.icon=load(HUNTER_BADGE if i==7 else "res://assets/portraits/%d_normal.svg"%i)
		b.expand_icon=true
		b.custom_minimum_size=Vector2(350,57)
		b.add_theme_stylebox_override("normal",glass(Color("#417d69da") if i==hero_index else Color("#284b4ce5")))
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

func detach_weapon_model():
	if not is_instance_valid(weapon_node):return
	var parent:=weapon_node.get_parent()
	if is_instance_valid(parent):parent.remove_child(weapon_node)
	weapon_node.queue_free()
	weapon_node=null

var weapon_basis_main=Basis.IDENTITY
var weapon_basis_bow=Basis.IDENTITY

func weapon_orientation()->Basis:
	return weapon_basis_bow if weapon_index==3 else weapon_basis_main

func cache_weapon_orientation():
	# Dihitung SEKALI dari pose Idle, lalu dipakai terus agar senjata tidak berubah arah saat animasi lain.
	if not (weapon_mount is BoneAttachment3D):
		weapon_basis_main=Basis(Vector3(0,0,1),deg_to_rad(-18))
		weapon_basis_bow=weapon_basis_main
		return
	weapon_basis_main=compute_weapon_basis(Vector3(0,.78,.62).normalized())
	weapon_basis_bow=compute_weapon_basis(Vector3(0,1,0))

func compute_weapon_basis(want: Vector3)->Basis:
	var rig=weapon_mount.get_parent() as Skeleton3D
	if rig==null or not is_instance_valid(body) or not body.is_inside_tree():return Basis.IDENTITY
	var idx=rig.find_bone(weapon_mount.bone_name)
	if idx<0:return Basis.IDENTITY
	if is_instance_valid(animator) and animator.has_animation("Idle"):
		animator.play("Idle")
		animator.advance(0.0)
	var body_b=body.global_transform.basis.orthonormalized()
	var pose_b=(rig.global_transform.basis*rig.get_bone_global_pose(idx).basis).orthonormalized()
	var rel=body_b.inverse()*pose_b
	var local_dir=rel.inverse()*want
	var axis=Vector3.UP.cross(local_dir)
	var r=Basis.IDENTITY
	if axis.length()>.0001:
		r=Basis(axis.normalized(),acos(clampf(Vector3.UP.dot(local_dir),-1.0,1.0)))
	elif local_dir.y<0:
		r=Basis(Vector3(1,0,0),PI)
	# Putar mengelilingi sumbu senjata agar kepala senjata/sisi bermata menghadap ke depan.
	var x_body=(rel*r).x.normalized()
	var fwd=(Vector3(0,0,1)-want*want.dot(Vector3(0,0,1))).normalized()
	var roll=x_body.signed_angle_to(fwd,want)
	return r*Basis(Vector3.UP,roll)

func make_weapon():
	if not is_instance_valid(weapon_mount):return
	detach_weapon_model()
	weapon_node=Node3D.new()
	weapon_mount.add_child(weapon_node)
	weapon_node.basis=weapon_orientation()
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
	return Vector3(clampf(p.x,-22 if estate>=1 else -10,22),0,clampf(p.z,-22 if estate>=2 else -9,9))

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

func farm_river_x(z:float)->float:
	return 9.55+.42*sin(z*.48)+.22*sin(z*.19)

func farm_river_mesh(width:float,height:float,water:bool)->MeshInstance3D:
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in range(45):
		var z:float=-11.0+float(r)*.5
		for j in range(9):
			var t:float=float(j)/8.0
			st.set_color(Color(sin(t*PI),0,0,1) if water else Color.WHITE)
			st.set_uv(Vector2(t,z*.25))
			st.add_vertex(Vector3(farm_river_x(z)+lerpf(-width,width,t),height,z))
	for r in range(44):
		for j in range(8):
			var a:int=r*9+j
			for id in [a,a+9,a+1,a+9,a+10,a+1]:st.add_index(id)
	st.generate_normals()
	var m=MeshInstance3D.new()
	m.mesh=st.commit()
	add_child(m)
	return m

func make_pond():
	# A continuous, meandering creek reuses the expedition water shader.
	var bank=farm_river_mesh(1.84,.095,false)
	bank.name="RiverBanks"
	bank.material_override=mat(Color("#c2b99c"))
	var river=farm_river_mesh(1.40,.18,true)
	river.name="FarmRiver"
	var water=ShaderMaterial.new()
	water.shader=load("res://assets/shaders/water.gdshader")
	water.set_shader_parameter("flow_speed",.76)
	water.set_shader_parameter("ripple_strength",.29)
	water.set_shader_parameter("depth_mul",.83)
	water.set_shader_parameter("shallow_color",Color("#5bc7b3"))
	water.set_shader_parameter("deep_color",Color("#156286"))
	river.material_override=water
	river.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(22):
		var z:float=-10.4+i*.96
		if absf(z-3.8)<1.5 or absf(z+1)<1.45:continue
		for side in [-1,1]:
			var x:float=farm_river_x(z)+side*1.57
			ball(self,Vector3(x,.18,z),Vector3(.42,.28,.57),Color("#9aa99b").lightened(rng.randf_range(-.08,.12)))
			if i%2==0:
				nature(self,"Grass_2",Vector3(x+side*.18,.12,z),.45,rng.randf()*TAU)
			if i%3==0:
				for k in range(3):
					var dx:float=side*.28+float(k)*.12
					tube(self,Vector3(x+dx,.33,z),.018,.035,.38,Color("#6c9d64"))
					ball(self,Vector3(x+dx,.56,z),Vector3(.13,.12,.13),[Color("#f9c7d8"),Color("#fff0b8"),Color("#bfbcff")][k],.3)
	# Two wooden piers and a bridge aligned with the village path.
	for z in [-5.4,-1.0,6.9]:
		for i in range(6):
			box(self,Vector3(7.55+i*.21,.24,z),Vector3(.21,.16,.95),Color("#a8764d").lightened(i*.018))
		for x in [7.65,8.62]:
			for dz in [-.42,.42]:
				tube(self,Vector3(x,.15,z+dz),.055,.08,.44,Color("#624b37"))
	for i in range(18):
		box(self,Vector3(7.25+i*.23,.26,3.8),Vector3(.24,.22,1.46),Color("#c39365").darkened((i%3)*.035))
	for side in [-1,1]:
		box(self,Vector3(9.2,.72,3.8+side*.64),Vector3(4.1,.10,.10),Color("#886345"))
		for x in [7.35,8.6,9.85,11.1]:
			tube(self,Vector3(x,.48,3.8+side*.64),.055,.07,.67,Color("#765238"))
	# Upstream spring and short waterfall, away from the house and plots.
	var wx:float=farm_river_x(-10.6)
	var cliff_mount:=Node3D.new()
	add_child(cliff_mount)
	cliff_mount.position=Vector3(wx,0,-10.7)
	var cliff:=CROSSOVER.fit(cliff_mount,RIVERGUARD.PATH+"waterfall-reference.glb",2.8,4.0)
	if cliff:
		cliff.name="SpringCliff"
		for node in cliff.find_children("*","MeshInstance3D",true,false):
			if String(node.name).to_lower().begins_with("pool"):node.hide()
		CROSSOVER.clip(CROSSOVER.player(cliff),"Flow",true)
		for side in [-1,1]:
			var pedestal:=Node3D.new()
			add_child(pedestal);pedestal.position=Vector3(wx+side*2.30,0,-9.95)
			CROSSOVER.fit(pedestal,RIVERGUARD.PATH+"pillar.glb",1.78,.67)
			ball(pedestal,Vector3(0,1.81,0),Vector3.ONE*.14,Color("#79fff0"),2.0)
		var mill:=Node3D.new()
		add_child(mill);mill.position=Vector3(16.2,0,-7.6)
		var model:=CROSSOVER.fit(mill,RIVERGUARD.PATH+"mill.glb",3.35,3.0)
		if model:mill_blades=model.find_child("Mill_Blades",true,false) as Node3D
	for i in range(5 if not cliff else 0):
		ball(self,Vector3(wx-1.45+i*.73,.7,-10.75),Vector3(.84,1.75,.85),Color("#7b958d"))
	var falls=box(self,Vector3(wx,.87,-10.25),Vector3(2.15,1.5,.10),Color("#a3ebef"))
	if cliff:falls.hide()
	var fall_mat=ShaderMaterial.new()
	fall_mat.shader=load("res://assets/shaders/waterfall.gdshader")
	falls.material_override=fall_mat
	falls.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(12):
		var pos=Vector3(wx+rng.randf_range(-1.0,1.0),.24,-9.9+rng.randf_range(-.2,.55))
		river_foam.append([ball(self,pos,Vector3(.16,.07,.25),Color("#ebffff"),.5),pos,i*.6])
	for i in range(9):
		var z:float=-9.0+i*1.9
		var pos=Vector3(farm_river_x(z)-1.88,.48,z)
		river_fireflies.append([ball(self,pos,Vector3.ONE*.07,Color("#fff5a2"),2.2),pos,i*.77])
	for i in range(7):
		var n=Node3D.new()
		add_child(n)
		var col=[Color("#ffb36d"),Color("#e1eefc"),Color("#f5a6ba"),Color("#6ad8e2"),Color("#ffdf7b")][i%5]
		ball(n,Vector3.ZERO,Vector3(.21,.11,.4),col,.3)
		tube(n,Vector3(0,0,-.28),0,.13,.22,col,.25).rotation_degrees.x=90
		pond_fish.append(n)
	make_label(self,"MOONLIGHT RIVER • MEMANCING",Vector3(8.6,1.45,-2.3),Color("#d4fbff"),28)

func update_pond(_delta:float):
	if is_instance_valid(mill_blades):mill_blades.rotate_object_local(Vector3.FORWARD,_delta*.55)
	for i in range(pond_fish.size()):
		var a:float=clock*.36+i*TAU/pond_fish.size()
		var z:float=sin(a)*8.6
		pond_fish[i].position=Vector3(farm_river_x(z)+sin(a*2+i)*.84,.23,z)
		pond_fish[i].rotation.y=atan2(cos(a*2+i)*.7,cos(a)*8.6)
	for f in river_foam:f[0].position=f[1]+Vector3(sin(clock*3+f[2])*.14,absf(sin(clock*4+f[2]))*.08,fmod(clock*.35+f[2],.8))
	for f in river_fireflies:f[0].position=f[1]+Vector3(sin(clock*.7+f[2])*.35,sin(clock*1.5+f[2])*.24,cos(clock+f[2])*.24)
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
	bobber=ball(self,Vector3(farm_river_x(player.position.z)-.45,.24,clampf(player.position.z,-8.0,8.0)),Vector3(.17,.22,.17),Color("#ff8a78"),1.1)
	set_mood("focus",fishing_wait+3)
	play_anim("Interact")
	say("Memancing di Moonlight River")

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
		if rng.randf()<.22:index=30+season*2+rng.randi_range(0,1)
		if tier>=3 and rng.randf()<.25:index=38+rng.randi_range(0,1)
		var name=FISH_NAMES[index]
		fish_collection[name]=int(fish_collection.get(name,0))+1
		fish+=1
		daily_catch+=1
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
	button(menu,"Jenis ikan %d / 40 • Total %d"%[fish_collection.size(),fish],show_fish_collection)
	button(menu,"Joran Lv.%d → %d • %d koin"%[rod_level,rod_level+1,rod_level*55],func():upgrade_rod();show_fishing_shop())
	button(menu,"Ke kolam pancing",func():close_menu();order("fish",-1,Vector3(7.35,0,-1)))
	button(menu,"Kembali",close_menu)

func upgrade_rod():
	if rod_level>=10:say("Joran sudah maksimal");return
	if coins<rod_level*55:say("Koin belum cukup");return
	coins-=rod_level*55
	rod_level+=1
	save_game()
	say("Joran berhasil ditingkatkan")

func show_fish_collection():
	open_menu("KOLEKSI IKAN %d/40"%fish_collection.size())
	var list=menu
	for name in FISH_NAMES:
		var l=Label.new()
		l.text=name+"  ×"+str(fish_collection[name]) if fish_collection.has(name) else "???  •  Belum ditemukan"
		list.add_child(l)
	button(menu,"Kembali",show_fishing_shop)

# Living Village — original systems; legacy plot and inventory indices are unchanged.
func setup_village():
	while friendship.size()<12:friendship.append(0)
	while quest_days.size()<12:quest_days.append(0)
	while workshop_levels.size()<15:workshop_levels.append(0)
	while goods_stock.size()<15:goods_stock.append(0)
	season=int((village_day-1)/5)%4
	garden_ground=box(self,Vector3(17,-.1,0),Vector3(12,.25,18),Color("#6fa36e"))
	box(self,Vector3(17,-.7,0),Vector3(12,1.2,18),Color("#31584a"))
	box(self,Vector3(11.5,.06,4),Vector3(3,.16,2),Color("#c0a781"))
	box(self,Vector3(17,.04,4),Vector3(11,.1,1.5),Color("#c2a47c"))
	make_label(self,"LIVING VILLAGE",Vector3(17,2.8,-8),Color("#fff4b9"),43)
	for x in [12.5,21.5]:
		for z in [-7.8,7.8]:
			tree(Vector3(x,0,z),.8)
	for x in [13,17,21]:
		var stall=Node3D.new()
		add_child(stall);stall.position=Vector3(x,0,-6.6)
		box(stall,Vector3(0,.55,0),Vector3(2.4,.9,1.3),Color("#855847"))
		for dx in [-1,1]:
			for dz in [-.55,.55]:tube(stall,Vector3(dx,1.15,dz),.055,.075,2.2,Color("#674748"))
		for j in range(6):
			box(stall,Vector3(-1+j*.4,2.1,0),Vector3(.4,.13,1.8),DECOR_COLORS[(j+int(x))%5])
		for j in range(3):ball(stall,Vector3(-.7+j*.65,1.08,0),Vector3(.38,.36,.36),DECOR_COLORS[j],.13)
		light(stall,Vector3(0,1.8,.6),Color("#ffc77e"),1.2,3.0)
	make_label(self,"PASAR",Vector3(13,2.7,-6.4),Color("#ffe2b3"),30)
	make_label(self,"BENGKEL",Vector3(17,2.7,-6.4),Color("#ffe2b3"),30)
	make_label(self,"KAFE",Vector3(21,2.7,-6.4),Color("#ffe2b3"),30)
	garden_house=Node3D.new()
	add_child(garden_house);garden_house.position=Vector3(21,0,7)
	refresh_house()
	for i in range(15):
		if int(workshop_levels[i])>0:refresh_workshop_model(i)
	for d in decor_data:
		decor_nodes.append(make_decor(int(d.type),int(d.style),Vector3(float(d.x),0,float(d.z)),int(d.rot)))
	for i in range(24):
		var f=ball(self,Vector3(rng.randf_range(-10,22),rng.randf_range(.5,5),rng.randf_range(-9,8)),Vector3(.055,.055,.055),Color("#f3faff"),.55)
		village_flakes.append(f)
	apply_season()
	refresh_market()
	spawn_visitor(0)
	spawn_visitor(1)

func apply_season():
	var grass=[Color("#69a666"),Color("#50865b"),Color("#b28a51"),Color("#c6deea")][season]
	var leaves=[Color("#ffb2cd"),Color("#478d68"),Color("#ec9b4a"),Color("#abc9d8")][season]
	for g in seasonal_ground:g.material_override=mat(grass)
	if is_instance_valid(garden_ground):garden_ground.material_override=mat(grass.lightened(.1))
	for l in seasonal_leaves:l.material_override=mat(leaves)
	for item in seasonal_asset_leaves:
		if is_instance_valid(item[0]):item[0].set_surface_override_material(item[1],mat(leaves))
	for f in village_flakes:f.visible=season==3

func refresh_market():
	if market_day==village_day:return
	market_day=village_day
	market_seed=rng.randi_range(0,mini(4,int((level-1)/3)))
	market_amount=rng.randi_range(2,4)
	market_claimed=false

func market_price(i: int)->int:
	return int(VALUE[i]*(1.4+float((village_day+i*3)%5)*.15))

func next_village_day():
	auction_timer=0;auction_bid=0;auction_npc=0
	village_day+=1
	day_elapsed=0
	daily_catch=0
	var new_season=int((village_day-1)/5)%4
	if new_season!=season:
		season=new_season
		apply_season()
		say("Musim baru: "+SEASONS[season]+"! Festival desa dimulai.")
	else:say("Hari %d • pesanan pasar baru"%village_day)
	refresh_market()
	save_game()

func update_village(delta: float):
	day_elapsed+=delta
	if day_elapsed>=180:next_village_day()
	visit_clock+=delta
	if visit_clock>20:
		visit_clock=0
		if visitors.size()<3:spawn_visitor(rng.randi_range(0,11))
	for i in range(visitors.size()-1,-1,-1):
		var v=visitors[i]
		v.time-=delta;v.walk-=delta
		if v.time<=0:
			v.node.queue_free();visitors.remove_at(i)
			continue
		if v.walk<=0:
			v.walk=rng.randf_range(4,9)
			v.goal=Vector3(rng.randf_range(-8,7),0,rng.randf_range(3.7,5.2))
		var dv:Vector3=v.goal-v.node.position
		if dv.length()>.15:
			v.node.position=v.node.position.move_toward(v.goal,delta*1.15)
			v.model.rotation.y=atan2(dv.x,dv.z)
			v.model.position.y=abs(sin(clock*8+v.id))*.08
		else:v.model.position.y=sin(clock*3+v.id)*.025
	for a in animals:
		a.age+=delta
		a.hunger=maxf(18,a.hunger-delta*.085)
		a.happy=maxf(20,a.happy-delta*.045)
		a.health=clampf(a.health+delta*(.035 if a.hunger>45 else -.018),25,100)
		if int(a.kind) in [5,8]:
			a.model.scale=Vector3.ONE*lerpf(.63,.98,clampf(a.age/240,0,1))
		a.tag.text=a.name+(" ♥" if a.happy>=80 else "")+(" • Siap" if a.ready>=12 else "")
	for k in range(production.size()-1,-1,-1):
		var job=production[k]
		job.left-=delta
		if job.left<=0:
			goods_stock[int(job.id)]+=int(job.qty)
			production.remove_at(k)
			say(GOODS[int(job.id)]+" selesai diproduksi!")
	if auction_timer>0:
		auction_timer=maxf(0,auction_timer-delta)
		if auction_timer==0:finish_auction()
	for f in village_flakes:
		if f.visible:
			f.position.y-=delta*.8
			f.position.x+=delta*.12
			if f.position.y<.1:f.position.y=4.8
			if f.position.x>23:f.position.x=-10

func spawn_visitor(id: int):
	for v in visitors:
		if int(v.id)==id:return
	var node=Node3D.new()
	add_child(node);node.position=Vector3(0,0,9)
	var model=Node3D.new()
	node.add_child(model)
	var skin=Color("#ffd5bc")
	var cloth=DECOR_COLORS[id%5].darkened(.15)
	var hair=[Color("#754638"),Color("#463b58"),Color("#ba8952"),Color("#72514e")][id%4]
	ball(model,Vector3(0,.64,0),Vector3(.58,.70,.48),cloth)
	ball(model,Vector3(0,1.27,-.04),Vector3(.88,.85,.84),hair)
	ball(model,Vector3(0,1.22,.14),Vector3(.77,.67,.63),skin)
	for x in [-.16,.16]:
		ball(model,Vector3(x,1.26,.43),Vector3(.10,.14,.045),Color("#453547"))
		ball(model,Vector3(x-.02,1.29,.455),Vector3(.033,.042,.018),Color.WHITE,.15)
		ball(model,Vector3(x*1.6,1.11,.385),Vector3(.12,.055,.04),Color("#f39ea8"))
		ball(model,Vector3(x,.18,.07),Vector3(.25,.26,.35),hair)
		ball(model,Vector3(x*2,.63,.04),Vector3(.18,.36,.18),skin)
	ball(model,Vector3(0,1.10,.45),Vector3(.11,.034,.018),Color("#b85a6d"))
	if id%2==0:
		for x in [-.35,.35]:ball(model,Vector3(x,1.15,-.04),Vector3(.30,.69,.32),hair)
		ball(model,Vector3(.29,1.57,.23),Vector3(.19,.19,.14),cloth,.4)
	else:
		tube(model,Vector3(0,1.65,-.03),.27,.48,.16,cloth)
		ball(model,Vector3(0,1.72,-.03),Vector3(.58,.33,.57),cloth)
	make_label(node,NPC_NAMES[id]+" ♡",Vector3(0,1.98,0),Color("#ffdfde"),31)
	visitors.append({"id":id,"node":node,"model":model,"time":rng.randf_range(95,145),"walk":0.0,"goal":Vector3(0,0,4)})
	say(NPC_NAMES[id]+" mampir ke kebun!")

func show_village():
	end_build()
	open_menu("LIVING VILLAGE • "+SEASONS[season])
	button(menu,"Kunjungi desa",func():close_menu();camera_free=true;free_focus=Vector3(17,0,0);set_zoom(1.15);order("walk",-1,Vector3(15,0,4)))
	button(menu,"Tetangga & persahabatan",show_neighbors)
	button(menu,"Kreasi kebun • %d dekorasi"%decor_data.size(),show_build)
	button(menu,"Peternakan • %d hewan"%animals.size(),show_ranch)
	button(menu,"Pasar & lelang",show_market)
	button(menu,"Produksi & crafting",show_workshops)
	button(menu,"Rumah Lv.%d • upgrade %d koin"%[house_level,house_level*180],func():upgrade_house();show_village())
	button(menu,"Festival "+SEASONS[season],show_festival)
	button(menu,"Kembali",close_menu)

func show_neighbors():
	open_menu("TETANGGA")
	for i in range(12):
		var present=false
		for v in visitors:
			if int(v.id)==i:present=true
		button(menu,NPC_NAMES[i]+" • "+NPC_JOBS[i]+" • ♥ "+str(friendship[i])+(" • Mampir" if present else ""),func():show_npc(i))
	button(menu,"Kembali",show_village)

func show_npc(id: int):
	open_menu(NPC_NAMES[id]+" • "+NPC_JOBS[id])
	var l=Label.new()
	l.text="Persahabatan ♥ %d/100"%int(friendship[id]);menu.add_child(l)
	var present=false
	for v in visitors:
		if int(v.id)==id:present=true
	if not present:
		button(menu,"Undang mampir (5 koin)",func():if_invite(id);show_npc(id))
	else:
		var dialog=Label.new()
		dialog.text=["Kebunmu cantik sekali!","Hari yang indah untuk panen!","Aku membawa cerita dari desa!"][int(village_day+id)%3]
		dialog.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;menu.add_child(dialog)
		button(menu,"Sapa & mengobrol",func():greet_npc(id);show_npc(id))
		button(menu,"Hadiah satu hasil panen",func():gift_npc(id);show_npc(id))
		button(menu,"Misi harian: 2 "+SEEDS[id%5],func():npc_quest(id);show_npc(id))
		button(menu,"Minta bantuan (♥ 20)",func():npc_help(id);show_npc(id))
	button(menu,"Kembali",show_neighbors)

func if_invite(id: int):
	if visitors.size()>=3:say("Tiga tamu sudah hadir.");return
	if coins<5:say("Koin kurang");return
	coins-=5;spawn_visitor(id)

func greet_npc(id: int):
	if int(quest_days[id])==-village_day or int(quest_days[id])==village_day:say("Sudah ngobrol hari ini.");return
	friendship[id]=mini(100,int(friendship[id])+3)
	quest_days[id]=-village_day
	say(NPC_NAMES[id]+" tersenyum!");chime()

func gift_npc(id: int):
	for i in range(inventory.size()):
		if inventory[i]>0:
			inventory[i]-=1;friendship[id]=mini(100,int(friendship[id])+5);say("Hadiah diterima ♥");chime();save_game();return
	say("Perlu hasil panen.")

func npc_quest(id: int):
	if int(quest_days[id])==village_day:say("Misi selesai hari ini.");return
	var seed=id%5
	if inventory[seed]<2:say("Bawa 2 "+SEEDS[seed]);return
	inventory[seed]-=2;coins+=VALUE[seed]*3;friendship[id]=mini(100,int(friendship[id])+10);quest_days[id]=village_day;award(15);save_game()

func npc_help(id: int):
	if friendship[id]<20 or villager_help_clock>clock:say("Butuh persahabatan 20 / bantuan belum siap");return
	villager_help_clock=clock+45
	for p in plots:
		if p.seed>=0:p.water=true
	say(NPC_NAMES[id]+" membantu menyiram semua tanaman!");chime()

func show_build():
	open_menu("CREATIVE GARDEN")
	button(menu,"Jenis: "+DECOR_TYPES[build_type],func():build_type=(build_type+1)%10;show_build())
	button(menu,"Warna: "+DECOR_STYLE[build_style],func():build_style=(build_style+1)%5;show_build())
	button(menu,"Rotasi: %d°"%(build_rotation*90),func():build_rotation=(build_rotation+1)%4;show_build())
	button(menu,"Letakkan • %d koin"%(20+build_type*8),func():begin_build(1))
	button(menu,"Geser dekorasi (atau tap objek → tempat)",func():begin_build(2))
	button(menu,"Putar dekorasi yang ada",func():begin_build(3))
	button(menu,"Simpan kembali dekorasi (refund 50%)",func():begin_build(4))
	button(menu,"Batal mode kreasi",func():end_build();close_menu())
	button(menu,"Kembali",show_village)

func begin_build(mode: int):
	build_mode=mode;build_selected=-1
	camera_free=true;free_focus=Vector3(17,0,0);set_zoom(1.3)
	close_menu()
	build_hint.text="Tahan dan geser dekorasi • hijau = boleh" if mode==2 else "KREASI: tap area desa x12–22 • buka DESA untuk batal"
	build_hint.show()

func end_build():
	decor_drag_cancel()
	build_mode=0;build_selected=-1
	if is_instance_valid(build_hint):build_hint.hide()

func build_position_valid(pos:Vector3,skip:int=-1)->bool:
	if pos.x<12 or pos.x>22 or pos.z< -4 or pos.z>3:return false
	for i in range(decor_nodes.size()):
		if i!=skip and pos.distance_to(decor_nodes[i].position)<1.45:return false
	return true

func decor_drag_select(screen:Vector2,pointer_id:int):
	if build_mode!=2 or not is_instance_valid(camera):return
	decor_drag_cancel()
	var best:=54.0
	for i in range(decor_nodes.size()):
		var n:Node3D=decor_nodes[i]
		var dist:=screen.distance_to(camera.unproject_position(n.position+Vector3(0,.65,0)))
		if dist<best:best=dist;decor_pointer=i
	if decor_pointer>=0:decor_pointer_id=pointer_id

func decor_drag_step(screen:Vector2)->bool:
	if build_mode!=2 or decor_pointer<0 or decor_pointer>=decor_nodes.size():return false
	var point:=ground_at(screen)
	decor_candidate=Vector3(roundf(point.x),0,roundf(point.z))
	decor_dragging=true
	if not is_instance_valid(decor_marker):
		var ring:=TorusMesh.new()
		ring.inner_radius=.52;ring.outer_radius=.76
		ring.rings=18;ring.ring_segments=6
		decor_marker=mesh(self,ring,decor_candidate,Color("#80ff99"),Vector3.ONE,2.0)
	decor_marker.position=decor_candidate+Vector3(0,.10,0)
	var valid:=build_position_valid(decor_candidate,decor_pointer)
	decor_marker.material_override=mat(Color("#80ff99") if valid else Color("#ff7777"),2.0)
	return true

func decor_drag_finish(screen:Vector2):
	if not decor_drag_step(screen):
		decor_drag_cancel();return
	var pos:=decor_candidate
	var idx:=decor_pointer
	if build_position_valid(pos,idx):
		build_selected=idx
		build_at(pos)
	else:
		decor_drag_cancel()
		say("Lokasi tidak bisa dipakai. Dekorasi tidak dipindah.")

func decor_drag_cancel():
	decor_dragging=false;decor_pointer=-1;decor_pointer_id=-99
	if is_instance_valid(decor_marker):
		decor_marker.hide();decor_marker.queue_free()
	decor_marker=null

func build_at(point:Vector3):
	var pos=Vector3(roundf(point.x),0,roundf(point.z))
	if build_mode>=2 and build_selected<0:
		for i in range(decor_nodes.size()):
			if decor_nodes[i].position.distance_to(pos)<1.4:
				if build_mode==2:
					build_selected=i;build_hint.text="Tap lokasi baru untuk memindahkan";return
				if build_mode==3:
					decor_data[i].rot=(int(decor_data[i].rot)+1)%4
					decor_nodes[i].rotation.y=float(decor_data[i].rot)*PI/2
				else:
					coins+=(20+int(decor_data[i].type)*8)/2
					decor_nodes[i].queue_free();decor_nodes.remove_at(i);decor_data.remove_at(i)
				end_build();save_game();return
		say("Tap dekorasi yang ada.");return
	if not build_position_valid(pos,build_selected):say("Lokasi bentrok / di luar area kreasi");return
	if build_mode==2 and build_selected>=0:
		decor_nodes[build_selected].position=pos;decor_data[build_selected].x=pos.x;decor_data[build_selected].z=pos.z
	elif build_mode==1:
		var cost=20+build_type*8
		if decor_nodes.size()>=28:say("Area kreasi penuh");return
		if coins<cost:say("Koin tidak cukup");return
		coins-=cost
		decor_data.append({"type":build_type,"style":build_style,"x":pos.x,"z":pos.z,"rot":build_rotation})
		decor_nodes.append(make_decor(build_type,build_style,pos,build_rotation))
	end_build();save_game();say("Dekorasi berhasil diatur!")

func make_decor(kind:int,variant:int,pos:Vector3,rot:int)->Node3D:
	var n=Node3D.new();add_child(n);n.position=pos;n.rotation.y=rot*PI/2
	var c=DECOR_COLORS[variant]
	var wood=Color("#885a46")
	match kind:
		0:
			tube(n,Vector3(0,.7,0),.07,.11,1.4,wood)
			ball(n,Vector3(0,1.48,0),Vector3(.43,.48,.43),c,2.2);light(n,Vector3(0,1.5,0),c,1.5,3)
		1:
			box(n,Vector3(0,.43,0),Vector3(1.3,.13,.5),c)
			box(n,Vector3(0,.72,-.24),Vector3(1.3,.55,.11),wood)
			for x in [-.45,.45]:box(n,Vector3(x,.22,0),Vector3(.13,.45,.4),wood)
		2:
			for x in [-.58,0,.58]:box(n,Vector3(x,.42,0),Vector3(.13,.84,.18),c)
			for y in [.27,.65]:box(n,Vector3(0,y,0),Vector3(1.3,.11,.11),wood)
		3:
			tube(n,Vector3(0,.24,0),.36,.26,.48,wood)
			for i in range(5):
				var a=i*TAU/5
				tube(n,Vector3(cos(a)*.2,.53,sin(a)*.2),.025,.04,.54,Color("#73b675"))
				ball(n,Vector3(cos(a)*.2,.81,sin(a)*.2),Vector3(.21,.17,.21),c,.45)
		4:
			tube(n,Vector3(0,.13,0),.65,.60,.26,c)
			tube(n,Vector3(0,.29,0),.52,.52,.035,Color("#76cfff"),.55)
			tube(n,Vector3(0,.58,0),.07,.23,.7,c)
			ball(n,Vector3(0,.99,0),Vector3(.18,.29,.18),Color("#9cecff"),1.5)
		5:
			for x in [-.55,.55]:
				for z in [-.55,.55]:tube(n,Vector3(x,.75,z),.06,.09,1.5,wood)
			tube(n,Vector3(0,1.58,0),0,.94,.6,c)
		6:
			for x in [-.58,.58]:tube(n,Vector3(x,.7,0),.1,.13,1.4,c)
			box(n,Vector3(0,1.45,0),Vector3(1.42,.25,.26),wood)
			ball(n,Vector3(0,1.62,0),Vector3(.30,.35,.30),c,1.2)
		7:
			tube(n,Vector3(0,.18,0),.42,.47,.36,wood)
			tube(n,Vector3(0,.86,0),0,.33,1.03,c,1.7)
		8:
			for i in range(7):box(n,Vector3(0,.15+sin(i*PI/6)*.20,-.63+i*.21),Vector3(1.25,.12,.22),c)
			for x in [-.63,.63]:box(n,Vector3(x,.64,0),Vector3(.08,.11,1.45),wood)
		9:
			tube(n,Vector3(0,.62,0),.14,.19,1.25,wood)
			for i in range(5):
				var a=i*TAU/5
				ball(n,Vector3(cos(a)*.31,1.22+sin(a)*.21,sin(a)*.29),Vector3(.64,.65,.64),c,.22)
	return n

func refresh_house():
	for n in garden_house.get_children():n.hide();n.queue_free()
	if CROSSOVER.fit(garden_house,RIVERGUARD.PATH+"cottage.glb",2.2+(house_level-1)*.20,2.75):
		make_label(garden_house,"RUMAH Lv."+str(house_level),Vector3(0,2.66+(house_level-1)*.20,0),Color("#fff4cf"),26)
		return
	box(garden_house,Vector3(0,.63,0),Vector3(1.5,1.25,1.4),Color("#eec8a0"))
	tube(garden_house,Vector3(0,1.40,0),0,1.12,.70,DECOR_COLORS[(house_level-1)%5])
	box(garden_house,Vector3(0,.47,.72),Vector3(.42,.93,.08),Color("#85634c"))
	for x in [-.48,.48]:box(garden_house,Vector3(x,.78,.74),Vector3(.3,.32,.06),Color("#ffde9a"),1.8)
	make_label(garden_house,"RUMAH Lv."+str(house_level),Vector3(0,2.1,0),Color("#fff4cf"),26)

func upgrade_house():
	if house_level>=5 or coins<house_level*180:say("Koin kurang / rumah maksimal");return
	coins-=house_level*180;house_level+=1;refresh_house();save_game()

func show_ranch():
	open_menu("PETERNAKAN")
	for i in range(animals.size()):
		var a=animals[i]
		button(menu,a.name+" • ♥%d  Pakan %d%%"%[int(a.happy),int(a.hunger)],func():show_animal(i))
	button(menu,"Adopsi hewan baru",show_adoption)
	button(menu,"Kembali",show_village)

func show_animal(i:int):
	open_menu("RAWAT "+animals[i].name)
	var a=animals[i]
	var l=Label.new()
	l.text="Kesehatan %d%% • Bahagia %d%%\nPakan %d%% • Usia %d hari\n%s"%[int(a.health),int(a.happy),int(a.hunger),int(a.age/180), "Siap dipanen" if a.ready>=12 else "Produksi sedang berjalan"]
	menu.add_child(l)
	button(menu,"Elus / panen hasil",func():care_animal(i);show_animal(i))
	button(menu,"Beri pakan • 4 koin",func():feed_animal(i);show_animal(i))
	button(menu,"Rawat kesehatan • 10 koin",func():if_heal_animal(i);show_animal(i))
	var name_box=LineEdit.new();name_box.text=a.name;name_box.max_length=18;menu.add_child(name_box)
	button(menu,"Simpan nama",func():a.name=name_box.text.strip_edges() if not name_box.text.strip_edges().is_empty() else a.name;save_game();show_animal(i))
	button(menu,"Kembang biak • 60 koin",func():breed_animal(i);show_animal(i))
	button(menu,"Kembali",show_ranch)

func feed_animal(i:int):
	if coins<4:return
	coins-=4;animals[i].hunger=100;animals[i].happy=minf(100,animals[i].happy+10)

func if_heal_animal(i:int):
	if coins<10:return
	coins-=10;animals[i].health=100;animals[i].happy=minf(100,animals[i].happy+5)

func breed_animal(i:int):
	if animals.size()>=18 or coins<60 or animals[i].happy<70:say("Butuh slot, 60 koin, dan bahagia 70%");return
	coins-=60;create_animal(5 if int(animals[i].kind) in [1,5] else (8 if int(animals[i].kind) in [2,8] else int(animals[i].kind)))
	animals[-1].model.scale=Vector3.ONE*.63
	save_game();say("Anak hewan lahir!")

func show_adoption():
	open_menu("ADOPSI HEWAN")
	var names=["Kambing","Babi mini","Alpaka","Angsa","Lebah","Rubah"]
	for i in range(6):
		button(menu,names[i]+" • "+str(75+i*15)+" koin",func():adopt_animal(i+9,75+i*15);show_adoption())
	button(menu,"Kembali",show_ranch)

func adopt_animal(kind:int,cost:int):
	if coins<cost or animals.size()>=18:say("Koin atau slot ternak kurang");return
	coins-=cost;create_animal(kind);save_game()

func show_market():
	open_menu("PASAR DESA • Hari "+str(village_day))
	for i in range(unlocked_seed_count()):
		if i>=5 and inventory[i]<=0:continue
		button(menu,"Jual "+SEEDS[i]+" x1 • "+str(market_price(i))+" koin",func():market_sell(i);show_market())
	button(menu,"Pesanan: %d %s • %d koin%s"%[market_amount,SEEDS[market_seed],market_price(market_seed)*market_amount+18," ✓" if market_claimed else ""],func():market_order();show_market())
	button(menu,"Lelang harian: peti langka",show_auction)
	button(menu,"Kembali",show_village)

func market_sell(i:int):
	if inventory[i]<1:say("Stok kosong");return
	inventory[i]-=1;coins+=market_price(i);save_game()

func market_order():
	if market_claimed or inventory[market_seed]<market_amount:say("Pesanan sudah selesai / stok kurang");return
	inventory[market_seed]-=market_amount
	coins+=market_price(market_seed)*market_amount+18
	market_claimed=true;award(14);save_game();say("Pesanan pasar berhasil!")

func show_auction():
	open_menu("LELANG PETI MAGIS")
	if auction_day==village_day:
		button(menu,"Lelang hari ini selesai",show_market)
	else:
		button(menu,"Bid %d koin • NPC: %d"%[maxi(40,maxi(auction_bid,auction_npc)+10),auction_npc],func():bid_auction();show_auction())
		button(menu,"Lanjutkan waktu lelang (5 dtk)",func():advance_auction();show_auction())
	button(menu,"Kembali",show_market)

func bid_auction():
	if auction_day==village_day:return
	var bid=maxi(40,maxi(auction_bid,auction_npc)+10)
	if coins<bid:say("Koin tidak cukup");return
	auction_bid=bid
	auction_timer=5

func advance_auction():
	if auction_timer<=0:return
	if rng.randf()<.55 and auction_bid<130:
		auction_npc=auction_bid+10
		say("NPC menawarkan "+str(auction_npc)+" koin")
		auction_timer=0
	else:finish_auction()

func finish_auction():
	auction_timer=0
	if auction_day==village_day:return
	if auction_bid>auction_npc and coins>=auction_bid:
		coins-=auction_bid
		spawn_crate(player.position+Vector3(1,0,0),3)
		say("Lelang menang! Peti magis muncul.")
	else:say("NPC menang lelang.")
	auction_day=village_day;auction_bid=0;auction_npc=0;save_game()

func show_workshops():
	open_menu("PRODUKSI & CRAFTING")
	for i in range(15):
		button(menu,WORKSHOPS[i]+" • "+GOODS[i]+(" x"+str(goods_stock[i]) if workshop_levels[i]>0 else " • terkunci"),func():show_workshop(i))
	button(menu,"Kembali",show_village)

func show_workshop(i:int):
	open_menu(WORKSHOPS[i])
	var l=Label.new()
	l.text="Lv.%d • Stok %d\n%s"%[int(workshop_levels[i]),int(goods_stock[i]),recipe_text(i)]
	for j in production:
		if int(j.id)==i:l.text+="\nDiproses: %d detik (tutup menu)"%ceili(j.left)
	menu.add_child(l)
	button(menu,("Bangun" if workshop_levels[i]==0 else "Upgrade")+" • %d koin"%workshop_cost(i),func():buy_workshop(i);show_workshop(i))
	button(menu,"Produksi "+GOODS[i],func():start_production(i);show_workshop(i))
	button(menu,"Jual produk • %d koin"%(30+i*10),func():sell_good(i);show_workshop(i))
	button(menu,"Kembali",show_workshops)

func workshop_cost(i:int)->int:return 65+i*15+int(workshop_levels[i])*80

func buy_workshop(i:int):
	if workshop_levels[i]>=5 or coins<workshop_cost(i):say("Koin kurang / maksimal");return
	coins-=workshop_cost(i);workshop_levels[i]+=1;refresh_workshop_model(i);save_game()

func recipe_text(i:int)->String:
	if i==1:return "1 Tepung"
	if i in [3,7,9,12]:return "2 hasil ternak"
	if i==6:return "1 ikan koleksi (total)"
	if i in [4,5,10,13]:return "2 kristal"
	return "2 "+SEEDS[i%5]

func start_production(i:int):
	if workshop_levels[i]<=0:say("Bangun bengkel terlebih dahulu");return
	for j in production:
		if int(j.id)==i:say("Produksi masih berjalan");return
	if i==1:
		if goods_stock[0]<1:say("Tepung kurang");return
		goods_stock[0]-=1
	elif i in [3,7,9,12]:
		if farm_products<2:say("Hasil ternak kurang");return
		farm_products-=2
	elif i==6:
		if fish<1:say("Ikan kurang");return
		fish-=1
	elif i in [4,5,10,13]:
		if crystals<2:say("Kristal kurang");return
		crystals-=2
	else:
		if inventory[i%5]<2:say("Panen kurang");return
		inventory[i%5]-=2
	production.append({"id":i,"left":maxf(5,22-int(workshop_levels[i])*3),"qty":1+int(workshop_levels[i]/3)})
	save_game();say("Produksi dimulai!")

func sell_good(i:int):
	if goods_stock[i]<1:return
	goods_stock[i]-=1;coins+=30+i*10;save_game()

func show_festival():
	open_menu("FESTIVAL "+SEASONS[season])
	var l=Label.new()
	l.text=["Festival Bunga: berikan 3 hasil panen","Turnamen Mancing: tangkap 3 ikan hari ini","Festival Panen: berikan 3 hasil panen","Festival Salju: berikan 3 kristal"][season]
	menu.add_child(l)
	button(menu,"Klaim hadiah musim",func():festival_reward();show_festival())
	button(menu,"Kembali",show_village)

func festival_reward():
	var cycle=int((village_day-1)/5)+1
	if festival_claimed==cycle:say("Hadiah musim sudah diambil.");return
	if season==1:
		if daily_catch<3:say("Tangkap 3 ikan hari ini");return
	elif season==3:
		if crystals<3:say("Perlu 3 kristal");return
		crystals-=3
	else:
		if inventory[0]<3:say("Perlu 3 Sunroot");return
		inventory[0]-=3
	festival_claimed=cycle;coins+=120;award(30);spawn_crate(player.position+Vector3(1,0,0),3);save_game()

func village_ai()->bool:
	if ai_mode in [5,8]:
		for i in range(animals.size()):
			if animals[i].hunger<50 and coins>=4:feed_animal(i);return true
			if animals[i].ready>=12:order("animal",i,animals[i].node.position);return true
	if ai_mode in [6,8]:
		for v in visitors:
			var i=int(v.id)
			if int(quest_days[i])!=village_day and inventory[i%5]>=2:npc_quest(i);return true
			if abs(int(quest_days[i]))!=village_day:greet_npc(i);return true
	if ai_mode in [1,8]:
		if not market_claimed and inventory[market_seed]>=market_amount:market_order();return true
		for i in range(goods_stock.size()):
			if goods_stock[i]>0:sell_good(i);return true
	if ai_mode in [7,8] and rng.randf()<.02 and daily_catch<3:
		order("fish",-1,Vector3(7.35,0,-1));return true
	return false

func unlocked_seed_count()->int:
	return mini(SEEDS.size(),1+int((level-1)/3))

func show_seed_catalog():
	open_menu("KATALOG BENIH")
	for i in range(SEEDS.size()):
		var unlocked_seed=seed_available(i)
		button(menu,SEEDS[i]+(" • %d koin • stok %d"%[PRICE[i],inventory[i]] if unlocked_seed else " • Lv.%d"%(i*3+1)),func():select_seed(i);show_seed_catalog())
	button(menu,"Kembali",show_shop)

func seed_available(i:int)->bool:
	return i<unlocked_seed_count() or (is_instance_valid(adventure) and adventure.has_seed(i))

func select_seed(i:int):
	if not seed_available(i):say("Benih masih terkunci");return
	selected=i;save_game()

func set_dragon_music(active: bool):
	dragon_music_active=active

func mix_dragon_audio(delta: float):
	if not is_instance_valid(dragon_music):return
	if not music_on:
		dragon_music_mix=0.0
		if dragon_music.playing:dragon_music.stop()
		return
	if dragon_music_active and not dragon_music.playing:
		if not dragon_music.stream:dragon_music.stream=CROSSOVER.soundtrack()
		if dragon_music.stream:dragon_music.play()
	dragon_music_mix=move_toward(dragon_music_mix,1.0 if dragon_music_active and dragon_music.playing else 0.0,delta/1.2)
	music.volume_db=-19.0+linear_to_db(maxf(.001,1.0-dragon_music_mix))
	dragon_music.volume_db=-14.0+linear_to_db(maxf(.001,dragon_music_mix))
	if not dragon_music_active and dragon_music_mix==0.0 and dragon_music.playing:dragon_music.stop()

func update_village_audio(delta:float):
	if not is_instance_valid(music):return
	var target_theme=4 if (is_instance_valid(adventure) and adventure.active()) or (action=="enemy" and moving) else season
	if music_theme!=target_theme:
		music_theme=target_theme
		music.stream=load("res://assets/village_music_%d.wav"%target_theme)
		if music_on:music.play()
	if moving and sfx_on and is_instance_valid(footstep):
		step_clock+=delta
		if step_clock>.39:
			step_clock=0
			footstep.pitch_scale=.84 if player.position.x>12 else 1.03
			footstep.play()


func refresh_workshop_model(i:int):
	if workshop_nodes.has(i):workshop_nodes[i].queue_free()
	var n=Node3D.new()
	add_child(n)
	n.position=Vector3(12.6+float(i%5)*1.75,0,(-4.8 if i<5 else (6.0 if i<10 else 7.65)))
	workshop_nodes[i]=n
	var c=DECOR_COLORS[i%5]
	box(n,Vector3(0,.51,0),Vector3(1.28,1.02,1.22),c.darkened(.22))
	tube(n,Vector3(0,1.14,0),0,.96,.48,c)
	box(n,Vector3(0,.38,.64),Vector3(.39,.75,.07),Color("#784e43"))
	box(n,Vector3(.42,.78,.65),Vector3(.24,.24,.06),Color("#ffdaa4"),1.1)
	make_label(n,GOODS[i]+" Lv."+str(int(workshop_levels[i])),Vector3(0,1.65,0),Color("#ffe2b8"),22)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:
		if is_instance_valid(player):save_game()
