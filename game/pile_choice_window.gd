extends "res://game/window_base.gd"
## 番の始めに山が 0 枚のとき、再構築するか、引かずにペナルティを受けるかを選ぶ窓（docs/hand-cards.md の「山が尽きたとき」）。
## 2 つの選択肢を、ボタンと、何が起きるかの 1 文で並べる。選ぶまで閉じない（右クリック・Esc・窓の外でも閉じない）。
## 窓・選択肢の欄は決まった大きさ（docs/ui-theme.md の「枠の大きさ」）。

const Text := preload("res://game/text.gd")

const SIZE := Vector2(620.0, 310.0)
const CHOICE_SIZE := Vector2(SIZE.x - 40.0, 78.0)
const BUTTON_WIDTH := 150.0

## 選んだ（rebuild なら再構築）。
signal chosen(rebuild: bool)

var _notes: Array[Label] = []
var _status: Label


func setup(overlays: RefCounted) -> void:
	pausing = true
	var panel := build_window(overlays, "battle.pile_window", SIZE, 0.45)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var title := Label.new()
	title.theme_type_variation = UiTheme.LABEL_HEADING
	title.add_theme_font_size_override("font_size", 24)
	title.text = Text.t("battle.pile.title")
	column.add_child(title)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 15)
	_status.add_theme_color_override("font_color", Palette.TEXT_DIM)
	column.add_child(_status)
	column.add_child(UiTheme.window_rule())
	for rebuild: bool in [true, false]:
		var row := HBoxContainer.new()
		row.custom_minimum_size = CHOICE_SIZE
		row.add_theme_constant_override("separation", 14)
		column.add_child(row)
		var button := Button.new()
		button.text = Text.t("battle.pile.rebuild" if rebuild else "battle.pile.no_draw")
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(BUTTON_WIDTH, 48.0)
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		button.add_theme_font_size_override("font_size", 18)
		button.theme_type_variation = UiTheme.BUTTON_PRIMARY if rebuild else &""
		button.pressed.connect(_choose.bind(rebuild))
		row.add_child(button)
		var note := Label.new()
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.max_lines_visible = 2
		note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		note.custom_minimum_size = Vector2(CHOICE_SIZE.x - BUTTON_WIDTH - 14.0, 0.0)
		note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		note.add_theme_font_size_override("font_size", 16)
		row.add_child(note)
		_notes.append(note)


## 窓を開く。discards は再構築で山に戻る札の枚数。
func open_for(discards: int) -> void:
	_status.text = Text.t("battle.pile.status", {"discards": discards})
	_notes[0].text = Text.t("battle.pile.rebuild.note", {"count": discards, "damage": Hand.REBUILD_DAMAGE})
	_notes[1].text = Text.t("battle.pile.no_draw.note", {"damage": Hand.NO_DRAW_DAMAGE})
	visible = true


func _choose(rebuild: bool) -> void:
	close_window()
	chosen.emit(rebuild)


## 選ぶまで閉じない。
func _on_back() -> void:
	pass


## 選択肢の文（検査用。[再構築, 引かない]）。
func texts() -> Array[String]:
	return [_notes[0].text, _notes[1].text]


## 文が欄の 2 行に収まらずに切れているか（検査用）。
func cut() -> bool:
	return _notes.any(func(note: Label) -> bool: return note.get_line_count() > note.max_lines_visible)


func press_rebuild() -> void:
	_choose(true)


func press_no_draw() -> void:
	_choose(false)
