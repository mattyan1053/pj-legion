extends Control
## キーボードで選んでいるもの（key_nav.gd）を囲む、金の枠と光。マウスは通す。
## 選んでいるものの上に重ねて描き、動いても（並びが替わっても、送っても）付いていく。

const Palette := preload("res://game/ui_palette.gd")

## 開いている間、ほかの所で選んでいるものの枠を隠す（窓の土台 window_base.gd が入る）。
## 枠はいちばん上に描くので、同じ層に置いた窓（タイトルのクレジットなど）の上にも、後ろの画面の枠が重なって見えてしまうため。
## 隠すだけで、選びはそのまま（窓を閉じれば枠が戻る）。窓の中で選んでいるものの枠は隠さない。
const COVER := &"key_ring_cover"

## 枠を、囲むものの外へ出す幅（px）と、線の太さ、角の丸み。
const PAD := 4.0
const WIDTH := 3
const RADIUS := 8

## 囲むもの（null なら出さない）。
var target: Control:
	set(value):
		target = value
		_follow()

var _box: StyleBoxFlat


func _init() -> void:
	top_level = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 50
	_box = StyleBoxFlat.new()
	_box.draw_center = false
	_box.set_border_width_all(WIDTH)
	_box.set_corner_radius_all(RADIUS)
	_box.border_color = Palette.ACCENT
	_box.shadow_color = Color(Palette.ACCENT, 0.45)  # 金の光がにじむ
	_box.shadow_size = 8
	_box.anti_aliasing = true
	visible = false


func _process(_delta: float) -> void:
	_follow()


func _draw() -> void:
	draw_style_box(_box, Rect2(Vector2.ZERO, size))


func _follow() -> void:
	var shown := target != null and is_instance_valid(target) and target.is_visible_in_tree() and not _covered()
	visible = shown
	if not shown:
		return
	var rect := target.get_global_rect().grow(PAD)
	if rect.position != global_position or rect.size != size:
		global_position = rect.position
		size = rect.size
		queue_redraw()


## target の外の窓（COVER）が開いているか。
func _covered() -> bool:
	if not is_inside_tree():
		return false
	for node: Node in get_tree().get_nodes_in_group(COVER):
		if node is CanvasItem and (node as CanvasItem).is_visible_in_tree() and not node.is_ancestor_of(target):
			return true
	return false
