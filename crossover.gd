extends RefCounted

const HUNTER := "res://assets/crossover/hunter.glb"
const DRAGON := "res://assets/crossover/fire-dragon.glb"
const BOSS_TRACK := "res://assets/crossover/ember_gate.wav"

static func fit(parent: Node3D, path: String, height: float, max_width: float) -> Node3D:
	if not ResourceLoader.exists(path): return null
	var scene := load(path) as PackedScene
	if not scene: return null
	var rig := scene.instantiate() as Node3D
	if not rig: return null
	var model := Node3D.new()
	parent.add_child(model)
	model.add_child(rig)
	var bounds := AABB()
	var first := true
	for child in rig.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		if not mesh.mesh: continue
		var relative := model.global_transform.affine_inverse() * mesh.global_transform
		var shape: AABB = relative * mesh.get_aabb()
		bounds = shape if first else bounds.merge(shape)
		first = false
	if first or bounds.size.y < .001:
		model.queue_free()
		return null
	var factor := minf(height / bounds.size.y, max_width / maxf(.001, bounds.size.x))
	var center := bounds.get_center()
	model.scale = Vector3.ONE * factor
	rig.position -= Vector3(center.x, bounds.position.y, center.z)
	return model

static func player(model: Node3D) -> AnimationPlayer:
	return model.find_child("AnimationPlayer", true, false) as AnimationPlayer if is_instance_valid(model) else null

static func clip(p: AnimationPlayer, wanted: String, loop := false) -> void:
	if not is_instance_valid(p): return
	for key in p.get_animation_list():
		if String(key).to_lower().replace("_", " ").replace("-", " ").get_slice("/", String(key).count("/")) != wanted.to_lower(): continue
		if loop: p.get_animation(key).loop_mode = Animation.LOOP_LINEAR
		if p.current_animation != key or not p.is_playing(): p.play(key, .15)
		return

static func soundtrack() -> AudioStream:
	# Private, optional personal copy. It is never bundled with the project.
	for path in ["user://dragon_boss.mp3", "res://assets/crossover/local_boss.mp3"]:
		if path.begins_with("user://") and FileAccess.file_exists(path):
			var bytes := FileAccess.get_file_as_bytes(path) if FileAccess.get_size(path) < 24_000_000 else PackedByteArray()
			if not bytes.is_empty():
				var mp3 := AudioStreamMP3.new()
				mp3.data = bytes
				if mp3.get_length() > 1.0:
					mp3.loop = true
					return mp3
		elif ResourceLoader.exists(path):
			var imported := load(path) as AudioStreamMP3
			if imported:
				var copy := imported.duplicate() as AudioStreamMP3
				copy.loop = true
				return copy
	var fallback := load(BOSS_TRACK) as AudioStreamWAV
	if fallback:
		fallback.loop_mode = AudioStreamWAV.LOOP_FORWARD
		fallback.loop_begin = 0
		fallback.loop_end = fallback.data.size() / (4 if fallback.stereo else 2)
	return fallback
