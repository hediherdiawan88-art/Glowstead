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
			var previous_weapon=scene.weapon_node
			scene.choose_hero(h)
			assert(not is_instance_valid(previous_weapon) or previous_weapon.get_parent()==null)
			for w in range(6):
				previous_weapon=scene.weapon_node
				scene.equip_weapon(w)
				assert(previous_weapon.get_parent()==null)
				assert(scene.weapon_mount.get_child_count()==1)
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
					if n is MeshInstance3D and n.mesh != null and n.is_visible_in_tree():
						var low=str(n.name).to_lower()
						for k in ["wand","staff","spellbook","sword","shield","axe","knife","mug","throwable","crossbow"]:
							if k in low:vis_builtin+=1
						for surface in range(n.mesh.get_surface_count()):
							var material=n.mesh.surface_get_material(surface)
							var material_name=material.resource_name.to_lower() if material else ""
							if material_name in ["blade steel","brass","grip leather"] and n.get_surface_override_material(surface)==null:
								vis_builtin+=1
				if custom!=1 or vis_builtin!=0:
					ok=false;print("FAIL hero",h," weapon",w," custom=",custom," builtin_visible=",vis_builtin)
	assert(ok,"Weapon swap regression")
	print("RESULT_OK=",ok)
	quit()
