extends Control
## スピーカーの印（オプションの音量の行の、消す・戻すのボタンに載せる。docs/system-menu.md の「オプション」）。絵の素材は使わず、線と面で描く。
## 鳴っている（muted が偽）なら、スピーカーと音の波 2 本。消している（真）なら、スピーカーと × 。

const Palette := preload("res://game/ui_palette.gd")

## 消しているか。替えたら描き直す。
var muted := false:
	set(value):
		muted = value
		queue_redraw()


func _init(side := 22.0) -> void:
	custom_minimum_size = Vector2(side, side)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var s := minf(size.x, size.y)
	var o := (size - Vector2(s, s)) / 2.0
	var color := Palette.TEXT_DIM if muted else Palette.TEXT
	# スピーカー: 小さな四角と、右へ開く台形。
	var body := PackedVector2Array([
		o + Vector2(0.10, 0.36) * s, o + Vector2(0.26, 0.36) * s, o + Vector2(0.48, 0.16) * s,
		o + Vector2(0.48, 0.84) * s, o + Vector2(0.26, 0.64) * s, o + Vector2(0.10, 0.64) * s,
	])
	draw_colored_polygon(body, color)
	var width := maxf(1.5, s * 0.08)
	if muted:
		draw_line(o + Vector2(0.62, 0.34) * s, o + Vector2(0.92, 0.66) * s, Palette.DANGER, width, true)
		draw_line(o + Vector2(0.92, 0.34) * s, o + Vector2(0.62, 0.66) * s, Palette.DANGER, width, true)
		return
	var center := o + Vector2(0.48, 0.5) * s
	draw_arc(center, s * 0.2, -PI / 4.0, PI / 4.0, 12, color, width, true)
	draw_arc(center, s * 0.38, -PI / 4.0, PI / 4.0, 16, color, width, true)
