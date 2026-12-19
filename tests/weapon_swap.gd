extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var ok=true
	for rep in range(3):
		for h in [0,3,6,2,5,1,4,7]:
			scene.choose_hero(h)
			for w in range(6):
				scene.equip_weapon(w)
				await process_frame
				var m=scene.weapon_mount
				var custom=0
				for c in m.get_children():
					if c is Node3D and not c.is_queued_for_deletion() and c is not MeshInstance3D:custom+=1
				var vis_builtin=0
				var st=[scene.hero_model]
				while st.size()>0:
					var n=st.pop_back()
					for c in n.get_children():st.append(c)
					if n is MeshInstance3D and n.is_visible_in_tree():
						var low=str(n.name).to_lower()
						for k in ["wand","staff","spellbook","sword","shield","axe","knife","mug","throwable","crossbow"]:
							if k in low:vis_builtin+=1
				if custom!=1 or vis_builtin!=0:
					ok=false;print("FAIL hero",h," weapon",w," custom=",custom," builtin_visible=",vis_builtin)
	assert(ok,"Weapon swap regression")
	print("RESULT_OK=",ok)
	quit()
