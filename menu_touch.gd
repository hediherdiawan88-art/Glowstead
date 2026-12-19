extends RefCounted
# Handle native Android swipes without letting a Button or the world consume the drag.
var finger := -1
var scroll: ScrollContainer
var hit: BaseButton
var slider: HSlider
var origin := Vector2.ZERO
var shift := 0
var dragging := false

func reset():
	finger=-1
	scroll=null
	hit=null
	slider=null
	dragging=false

func accepts(event: InputEvent, surfaces: Array) -> bool:
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return finger>=0 or _surface(event.position,surfaces)!=null
	if event is InputEventScreenTouch:
		if event.pressed:
			var target:=_surface(event.position,surfaces)
			if not target:return false
			if finger>=0:return true
			finger=event.index
			scroll=target
			hit=_button_at(target,event.position)
			slider=_slider_at(target,event.position)
			if is_instance_valid(slider):_set_slider(event.position)
			origin=event.position
			shift=target.scroll_vertical
			dragging=false
			return true
		if finger!=event.index:return false
		var btn:=hit
		if is_instance_valid(slider):
			_set_slider(event.position)
			slider.drag_ended.emit(true)
			reset()
			return true
		var tap:bool=not dragging and not event.is_canceled() and origin.distance_to(event.position)<12.0
		reset()
		if tap and is_instance_valid(btn) and btn.is_visible_in_tree() and not btn.disabled and btn.get_global_rect().has_point(event.position):
			btn.pressed.emit()
		return true
	if event is InputEventScreenDrag and finger==event.index:
		if not is_instance_valid(scroll) or not scroll.is_visible_in_tree():
			reset()
			return true
		if is_instance_valid(slider):
			_set_slider(event.position)
			return true
		var diff: Vector2 = event.position-origin
		if diff.length()>11.0:dragging=true
		if dragging:scroll.scroll_vertical=shift-roundi(diff.y)
		return true
	return false

func _surface(pos:Vector2,surfaces:Array) -> ScrollContainer:
	for sc in surfaces:
		if is_instance_valid(sc) and sc.is_visible_in_tree() and sc.get_global_rect().has_point(pos):return sc
	return null

func _button_at(node:Control,pos:Vector2) -> BaseButton:
	if not node.is_visible_in_tree():return null
	if (node.clip_contents or node is BaseButton) and not node.get_global_rect().has_point(pos):return null
	var children:=node.get_children()
	children.reverse()
	for ch in children:
		if ch is Control and not ch is ScrollBar:
			var found:=_button_at(ch,pos)
			if found:return found
	return node as BaseButton

func _slider_at(node:Control,pos:Vector2)->HSlider:
	if not node.is_visible_in_tree():return null
	if node.clip_contents and not node.get_global_rect().has_point(pos):return null
	if node is HSlider and node.get_global_rect().has_point(pos):return node
	for child in node.get_children():
		if child is Control:
			var found:=_slider_at(child,pos)
			if found:return found
	return null

func _set_slider(pos:Vector2):
	var rect:=slider.get_global_rect()
	slider.value=lerpf(slider.min_value,slider.max_value,clampf((pos.x-rect.position.x)/maxf(1.0,rect.size.x),0.0,1.0))
