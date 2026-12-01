extends RefCounted
## キーボードだけで、画面・窓のボタンを選んで押す（docs/keyboard.md）。
## 画面・窓は 1 つ持ち、キーの入力を input に渡すだけ。どのボタンを選べるかは、root の下を見て決める（足したボタンも、そのまま選べる）。
##
## - 矢印: いま選んでいるものから、その向きでいちばん近いものへ（端で止まる）。何も選んでいなければ、最初のもの（start か、左上から読んで最初）。
## - Tab / Shift+Tab: 読む順（上の行から、左から）に次へ・前へ（端で回る）。
## - Enter: 選んでいるものを押す（クリックと同じ道。音も鳴る）。スライダーは左右の矢印で値を動かす。
## - マウスを本当に動かしたら、キーでの選びをやめる（card_keys.gd と同じ）。
## 選んでいるものは、マウスを乗せたときの見た目にし、金の枠（key_ring.gd）で囲む。
## 選んだ・やめたときに、そのボタンの mouse_entered・mouse_exited を出す（乗せたときに出る説明を、キーで選んでも出す）。
##
## 選べるもの: root の下の、見えていて押せる BaseButton と Slider と、メタ PRESS を持つ Control（mouse_filter が IGNORE のもの、
## メタ SKIP を持つもの、その下にあるもの、ほとんど透明なものは除く）。
##
##   _keys = KeyNav.new(root)
##   func _unhandled_input(event): if _keys.input(event): get_viewport().set_input_as_handled()

const CardKeys := preload("res://game/card_keys.gd")
const KeyRing := preload("res://game/key_ring.gd")

## このメタを持つ Control（と、その下）は選ばない。
const SKIP := &"key_skip"
## ボタンでないのにクリックで何かする Control（札の絵など）は、このメタに押したときの Callable（() -> void）を持たせると、選んで Enter で押せる。
const PRESS := &"key_press"
## 左右の矢印でスライダーを動かす幅（全体に対する割合。スライダーの刻みより細かくはしない）。
const SLIDER_STEP := 0.05
## 横にずれている所へ進むときの重み（向きに沿った距離に足す、横のすき間の倍率）。大きいほど、まっすぐ先を選ぶ。
const SIDE_WEIGHT := 3.0
## 横に重ならないもの（まっすぐ先にないもの）に足す距離（px）。まっすぐ先にあるものを、いつも先に選ぶ。
const OFF_LINE := 100000.0

## 選ぶものが替わった（何かを選んだ）ときに鳴らす音（() -> void）。アプリ（app.gd）が、キーで選ぶ先が動いた音（ui_move）を入れる。
## どの画面・窓の KeyNav でも同じなので、ここに 1 つ持つ。無ければ鳴らさない（テスト）。
static var moved_sound := Callable()

## 選べるものを探す根（Control か、帯や枠を直に並べた CanvasLayer）。
var root: Node
## 何も選んでいないときに、最初に選ぶもの。() -> Control。無いか null を返せば、読む順の最初。
var start: Callable
## 押した（Enter）ときに、押す前に呼ぶ（無くてよい）。(Control) -> void。
var on_press: Callable
## 選んだものが替わった（無くてよい）。(Control) -> void。選ぶのをやめたら null。
var changed: Callable

var _current: Control
## 選んでいたものの場所（画面の座標）。並びを作り直して選んでいたものが消えたら、ここにいちばん近いものを選び直す。
var _current_rect := Rect2()
## 何かを選んでいるか（選んでいたものが消えても、選び直すまで真）。
var _chosen := false
var _ring: KeyRing


func _init(target: Node) -> void:
	root = target


## キーの入力を受ける。受けた（矢印・Tab・Enter で何かした）なら真（呼ぶ側が set_input_as_handled する）。
## マウスを本当に動かしたら、選ぶのをやめる（偽を返す。マウスの入力は食わない）。
func input(event: InputEvent) -> bool:
	if CardKeys.is_pointer_move(event):
		clear()
		return false
	if not (event is InputEventKey and event.pressed):
		return false
	if root == null or not root.is_inside_tree() or _typing():
		return false
	var key := event as InputEventKey
	var reselected := _reselect()
	match key.physical_keycode:
		KEY_UP:
			return _step(Vector2.UP)
		KEY_DOWN:
			return _step(Vector2.DOWN)
		KEY_LEFT:
			return _slide(-1) or _step(Vector2.LEFT)
		KEY_RIGHT:
			return _slide(1) or _step(Vector2.RIGHT)
		KEY_TAB:
			return _cycle(-1 if key.shift_pressed else 1)
		KEY_ENTER, KEY_KP_ENTER:
			if key.echo or current() == null:
				return false
			if reselected:
				return true  # 選び直したものは、まず見せる（見えていないものを押さない）
			press(current())
			return true
	return false


## いま選んでいるもの（無ければ null。消えたものも null）。
func current() -> Control:
	return _current if is_instance_valid(_current) else null


## 選んでいたものが消えた・押せなくなった（押したあとに並びを作り直した、など）なら、その場所にいちばん近いものを選び直す（選び直したら真）。
func _reselect() -> bool:
	if not _chosen:
		return false
	if is_instance_valid(_current) and is_choosable(_current):
		_current_rect = _current.get_global_rect()
		return false
	var lost := _current_rect.get_center()
	var best: Control = null
	for control in choosable():
		if best == null or control.get_global_rect().get_center().distance_to(lost) < best.get_global_rect().get_center().distance_to(lost):
			best = control
	if not is_instance_valid(_current):
		_current = null  # 消えたものの見た目は戻さない
	select(best)
	return true


## control を選ぶ（null で選ぶのをやめる）。
func select(control: Control) -> void:
	if control == null:
		_chosen = false  # 選んでいたものが消えていても、選び直しの待ちをやめる
	if current() == control:
		return
	if current() != null:
		_light(_current, false)
		if _current.is_inside_tree():
			_current.mouse_exited.emit()
	_current = control
	_chosen = control != null
	if control == null:
		if _ring != null and is_instance_valid(_ring):
			_ring.target = null
	else:
		_current_rect = control.get_global_rect()
		_light(control, true)
		_show_in_scroll(control)
		if _ring == null or not is_instance_valid(_ring):
			_ring = KeyRing.new()
			root.add_child(_ring)
		elif _ring.get_parent() != root:
			_ring.reparent(root, false)
		_ring.target = control
		control.mouse_entered.emit()  # 乗せたときに出る説明（札の中身、項目の説明など）も出す
		if moved_sound.is_valid():
			moved_sound.call()
	if changed.is_valid():
		changed.call(control)


## 選べるものを探す根を替える（画面の中で、見せる板を切り替える場面）。替わったら、選ぶのをやめる。
func set_root(target: Node) -> void:
	if target != root:
		clear()
		root = target


## 選ぶのをやめる（窓を閉じたとき、マウスに持ち替えたとき）。
func clear() -> void:
	select(null)


## 選べるもの（読む順。上の行から、左から）。
func choosable() -> Array[Control]:
	var found: Array[Control] = []
	if root != null:
		_collect(root, found)
	found.sort_custom(_reads_before)
	return found


## control を、いま選べるか。
static func is_choosable(control: Control) -> bool:
	if control == null or not is_instance_valid(control) or not control.is_visible_in_tree():
		return false
	if not (control is BaseButton or control is Slider or control.has_meta(PRESS)):
		return false
	if control is BaseButton and (control as BaseButton).disabled:
		return false
	if (control.mouse_filter == Control.MOUSE_FILTER_IGNORE and not control.has_meta(PRESS)) or control.has_meta(SKIP):
		return false
	var node: Node = control
	while node is CanvasItem:
		if node.has_meta(SKIP) or (node as CanvasItem).modulate.a < 0.05 or (node as CanvasItem).self_modulate.a < 0.05:
			return false
		node = node.get_parent()
	return true


## control を押す（クリックと同じ道）: トグルなら入・切を替えてから pressed、長押しのボタン（hold_button.gd）なら tapped、
## 選ぶ欄（OptionButton）なら並びを開く。
func press(control: Control) -> void:
	if on_press.is_valid():
		on_press.call(control)
	if control.has_meta(PRESS):
		(control.get_meta(PRESS) as Callable).call()
		return
	if control is OptionButton:
		(control as OptionButton).show_popup()
		return
	if control is MenuButton:
		(control as MenuButton).show_popup()
		return
	if not control is BaseButton:
		return
	var button := control as BaseButton
	if button.has_signal(&"tapped"):
		button.emit_signal(&"tapped")
		return
	if button.toggle_mode:
		var group := button.button_group
		if not (button.button_pressed and group != null and not group.allow_unpress):
			button.button_pressed = not button.button_pressed
	button.pressed.emit()


## from（ない・選べないなら null）から、向き way でいちばん近い所（rects の番号。無ければ -1）。ノードに依存しない。
## 向きに沿って先にあるものだけを見て、まっすぐ先（横に重なる）なら向きに沿った距離の近いもの、無ければ向きに沿った距離 + 横のすき間 × SIDE_WEIGHT が小さいものを選ぶ。
static func nearest(rects: Array[Rect2], from: int, way: Vector2) -> int:
	if from < 0 or from >= rects.size():
		return -1
	var here := rects[from]
	var best := -1
	var best_score := INF
	for i in rects.size():
		if i == from:
			continue
		var there := rects[i]
		var along := (there.get_center() - here.get_center()).dot(way)
		if along <= 1.0:
			continue
		var side := Vector2(way.y, way.x).abs()  # 向きに直交する軸
		var gap := maxf(0.0, maxf(here.position.dot(side) - there.end.dot(side), there.position.dot(side) - here.end.dot(side)))
		# 横に重なるもの（まっすぐ先）を先に。無ければ、ずれの小さいもの。
		var score := along if gap <= 0.0 else along + gap * SIDE_WEIGHT + OFF_LINE
		if score < best_score:
			best_score = score
			best = i
	return best


func _step(way: Vector2) -> bool:
	var listed := choosable()
	if listed.is_empty():
		return false
	if current() == null:
		select(_first(listed))
		return true
	var rects: Array[Rect2] = []
	for control in listed:
		rects.append(control.get_global_rect())
	var at := nearest(rects, listed.find(_current), way)
	if at >= 0:
		select(listed[at])
	return true


func _cycle(step: int) -> bool:
	var listed := choosable()
	if listed.is_empty():
		return false
	if current() == null:
		select(_first(listed) if step > 0 else listed.back())
		return true
	var at := listed.find(_current)
	select(listed[posmod(at + step, listed.size())])
	return true


## 選んでいるのがスライダーなら、左右で値を動かす。
func _slide(step: int) -> bool:
	if not current() is Slider:
		return false
	var slider := _current as Slider
	var amount := maxf(slider.step, (slider.max_value - slider.min_value) * SLIDER_STEP)
	slider.value = clampf(slider.value + amount * step, slider.min_value, slider.max_value)
	return true


func _first(listed: Array[Control]) -> Control:
	if start.is_valid():
		var chosen: Control = start.call()
		if chosen != null and listed.has(chosen):
			return chosen
	return listed[0]


func _collect(node: Node, found: Array[Control]) -> void:
	for child in node.get_children():
		if child is CanvasItem and not (child as CanvasItem).visible:
			continue
		if child.has_meta(SKIP) or child is KeyRing:
			continue
		if child is Control and is_choosable(child):
			found.append(child)
		if not child is OptionButton:
			_collect(child, found)


## 読む順: 上下に重ならないなら上が先、重なるなら左が先。
static func _reads_before(a: Control, b: Control) -> bool:
	var ra := a.get_global_rect()
	var rb := b.get_global_rect()
	var overlap := minf(ra.end.y, rb.end.y) - maxf(ra.position.y, rb.position.y)
	if overlap > minf(ra.size.y, rb.size.y) * 0.5:
		return ra.position.x < rb.position.x
	return ra.position.y < rb.position.y


## 文字を打っている間（LineEdit・TextEdit が入力を持っている間）は、矢印と Enter をそちらに任せる。
func _typing() -> bool:
	var owner := root.get_viewport().gui_get_focus_owner()
	return owner is LineEdit or owner is TextEdit


## 選んでいるボタンを、マウスを乗せたときと同じ見た目にする（lit が偽なら戻す。前から上書きしていた見た目は、そのまま戻す）。
static func _light(control: Control, lit: bool) -> void:
	if not is_instance_valid(control) or not control is Button:
		return
	var button := control as Button
	if lit:
		if button.has_meta(&"key_lit"):
			return
		var kept := {}
		if button.has_theme_stylebox_override(&"normal"):
			kept["style"] = button.get_theme_stylebox(&"normal")
		if button.has_theme_color_override(&"font_color"):
			kept["color"] = button.get_theme_color(&"font_color")
		button.set_meta(&"key_lit", kept)
		button.add_theme_stylebox_override(&"normal", button.get_theme_stylebox(&"hover"))
		button.add_theme_color_override(&"font_color", button.get_theme_color(&"font_hover_color"))
	else:
		if not button.has_meta(&"key_lit"):
			return
		var kept: Dictionary = button.get_meta(&"key_lit")
		button.remove_meta(&"key_lit")
		if kept.has("style"):
			button.add_theme_stylebox_override(&"normal", kept["style"])
		else:
			button.remove_theme_stylebox_override(&"normal")
		if kept.has("color"):
			button.add_theme_color_override(&"font_color", kept["color"])
		else:
			button.remove_theme_color_override(&"font_color")


## 送れる枠の中なら、見える所まで送る。
static func _show_in_scroll(control: Control) -> void:
	var node := control.get_parent()
	while node != null:
		if node is ScrollContainer:
			(node as ScrollContainer).ensure_control_visible(control)
			return
		node = node.get_parent()
