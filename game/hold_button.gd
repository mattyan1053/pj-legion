extends Button
## 押して離すと tapped、押したまま HOLD_SECONDS たつと held を出すボタン（会話の「スキップ」。docs/story.md）。
## 押している間は、ボタンの下からゲージが左から右へたまり、文が held_text に替わる（長押しで何が起きるか、押せば見える）。
## 大きさは変えない（文は切って収める。docs/ui-theme.md の「枠の大きさ」）。押したまま外へ出て離したら、何もしない。

const Palette := preload("res://game/ui_palette.gd")

## 押して離した（長押しになる前に）。
signal tapped
## 押したまま HOLD_SECONDS たった（離すのを待たない）。
signal held

## 長押しになるまで（秒）。
const HOLD_SECONDS := 0.7
## これより短く押している間は、ゲージも文も出さない（ふつうのクリックで、ちらつかせない。秒）。
const SHOW_AFTER := 0.12
const GAUGE_COLOR := Color(Palette.ACCENT, 0.5)

## 長押しの間に出す文（空なら替えない）。
var held_text := ""

var _holding := false
var _held_for := 0.0
var _rest_text := ""
var _gauge: ColorRect


func _ready() -> void:
	clip_text = true
	_gauge = ColorRect.new()
	_gauge.color = GAUGE_COLOR
	_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gauge.show_behind_parent = false
	_gauge.visible = false
	add_child(_gauge)
	button_down.connect(_on_down)
	button_up.connect(_on_up)
	mouse_exited.connect(cancel)  # 押したまま外へ出たら、長押しをやめる（離すのを待たない）


## 長押しのゲージのたまり具合（0〜1。押していなければ 0）。
func progress() -> float:
	return clampf(_held_for / HOLD_SECONDS, 0.0, 1.0) if _holding else 0.0


## 押している間か（検査用）。
func is_holding() -> bool:
	return _holding


## 押したことにする（検査と道具。マウスの代わり）。
func press_down() -> void:
	_on_down()


## 離したことにする（検査と道具）。
func release() -> void:
	_on_up(true)


## 長押しをやめる（何も出さない）。押したままボタンの外へ出たとき。
func cancel() -> void:
	if _holding:
		_stop()


## 押したまま seconds 進める（検査用。_process と同じ）。
func hold_for(seconds: float) -> void:
	if _holding:
		_advance(seconds)


func _process(delta: float) -> void:
	if _holding:
		_advance(delta)


func _on_down() -> void:
	if disabled or _holding:
		return
	_holding = true
	_held_for = 0.0
	_rest_text = text


func _on_up(inside := false) -> void:
	if not _holding:
		return
	var was_inside := inside or is_hovered()
	_stop()
	if was_inside:
		tapped.emit()


func _advance(seconds: float) -> void:
	_held_for += seconds
	if _held_for >= SHOW_AFTER:
		_gauge.visible = true
		_gauge.position = Vector2.ZERO
		_gauge.size = Vector2(size.x * progress(), size.y)
		if held_text != "":
			text = held_text
	if _held_for >= HOLD_SECONDS:
		_stop()
		held.emit()


func _stop() -> void:
	_holding = false
	_held_for = 0.0
	_gauge.visible = false
	if _rest_text != "":
		text = _rest_text
