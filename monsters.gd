extends RefCounted

const CROSSOVER = preload("res://crossover.gd")
const PATH := "res://assets/bestiary/"
const MODELS := {
	4:["goleling-evolved.glb",1.45,1.6,0.0],
	5:["green-blob.glb",.85,1.1,0.0],
	6:["spider-cc0.glb",.85,1.45,0.0],
	8:["ghost-skull.glb",1.15,1.10,0.0],
	12:["mushnub.glb",1.12,1.10,0.0],
	13:["Skeleton_Warrior.glb",1.48,1.25,0.0],
	14:["Skeleton_Rogue.glb",1.42,1.25,0.0],
	15:["scorpion.glb",.83,1.55,0.0],
	16:["mimic.glb",.94,1.3,0.0],
}
const ALIASES := {
	"idle":["idle","idle a","idle 1","idle1","idle normal","standing idle","flying idle"],
	"walk":["walk","walking","walk a","walking a","run","running a","fast flying","flying","fly"],
	"attack":["attack","attack 1","attack1","1h melee attack chop","melee attack","attack a","bite","headbutt","punch","1h melee attack slice diagonal","2h ranged shoot"],
}
static func build(g, parent:Node3D, kind:int, boss:bool)->Dictionary:
	if not MODELS.has(kind):return {}
	var spec:Array=MODELS[kind].duplicate()
	if kind==6 and boss and ResourceLoader.exists(PATH+"spider-queen.glb"):
		spec[0]="spider-queen.glb"
	var model:=CROSSOVER.fit(parent,PATH+spec[0],spec[1],spec[2])
	if not is_instance_valid(model):return {}
	model.rotation.y=spec[3]
	model.name="Bestiary_%d"%kind
	var anim:=CROSSOVER.player(model)
	if kind==15 and anim and anim.get_animation_list().size()<=2:
		_slice_gobkit(anim)
	if kind==6 and boss and spec[0]=="spider-queen.glb":
		_make_clips(anim,"queen_actions","spider",30.0,[["walk",1,46],["attack",47,66],["idle",165,214],["crouch",151,156],["death",281,300]])
	if kind==8:
		model.position.y=.24
	if kind==6 and boss:
		# Subtle emissive core; the anticipation ring remains distinct from the glow.
		g.ball(parent,Vector3(0,.25,.18),Vector3(.16,.12,.16),Color("#aa65ff"),2.2)
	var data:Dictionary={"rig":model,"anim":anim,"height":float(spec[1])+model.position.y}
	if anim: _play(anim,"idle")
	return data

static func _norm(value:String)->String:
	return value.get_slice("/",value.count("/")).get_slice("|",value.count("|")).to_lower().replace("_"," ").replace("-"," ").strip_edges()

static func _play(p:AnimationPlayer,state:String)->void:
	if not is_instance_valid(p):return
	var names=p.get_animation_list()
	for alias in ALIASES[state]:
		for key in names:
			var label:=_norm(String(key))
			if label!=alias and not label.begins_with(alias+" "):continue
			if state!="attack": p.get_animation(key).loop_mode=Animation.LOOP_LINEAR
			if p.current_animation!=key or (state!="attack" and not p.is_playing()): p.play(key,.10)
			return

static func animate(c:Dictionary,time:float,_dt:float)->void:
	var state:="attack" if c.windup>0.0 else ("walk" if c.moving else "idle")
	if c.state!=state:
		c.state=state
		_play(c.anim,state)
	if c.kind==8: c.rig.position.y=.23+sin(time*4.0)*.13

static func _slice_gobkit(p:AnimationPlayer)->void:
	_make_clips(p,"glow_actions","",24.0,[["idle",0,29],["attack",30,59],["walk",90,119]])

static func _make_clips(p:AnimationPlayer, library:String, prefix:String, fps:float, clips:Array)->void:
	if not is_instance_valid(p):return
	var names:=p.get_animation_list()
	var src:Animation=null
	for n in names:
		var a:=p.get_animation(n)
		if a.length>4.0 and (prefix.is_empty() or String(n).to_lower().begins_with(prefix)):
			src=a
			break
	if src==null or p.has_animation_library(library):return
	var lib:=AnimationLibrary.new()
	for clip in clips:
		var from:=float(clip[1])/fps
		var to:=float(clip[2])/fps
		var a:=Animation.new()
		a.length=to-from
		for track in range(src.get_track_count()):
			var new_track:=a.add_track(src.track_get_type(track))
			a.track_set_path(new_track,src.track_get_path(track))
			a.track_set_interpolation_type(new_track,src.track_get_interpolation_type(track))
			if src.track_get_key_count(track)==1:
				a.track_insert_key(new_track,0.0,src.track_get_key_value(track,0))
				continue
			for key in range(src.track_get_key_count(track)):
				var t:=src.track_get_key_time(track,key)
				if t>=from-.001 and t<=to+.001:
					a.track_insert_key(new_track,clampf(t-from,0.0,a.length),src.track_get_key_value(track,key))
		lib.add_animation(clip[0],a)
	p.add_animation_library(library,lib)
