extends "res://game/talk_screen/talk_board.gd"
## 会話の場面（talk_screen.gd）のうち、文を出すこと: 文 1 つを出す（_show_line）、知らせの行（駒の解放など）と解放の窓、
## 盤のカットシーンで文の前の塊を挟むこと（_go_to_line）、これまでの文のログ、検査とスクリーンショットの道具が読む問い合わせ。
## 組み立て・入力・文の送り（次へ・戻る・飛ばす・選択肢）は talk_screen.gd（これを継ぐ）。


## 盤のカットシーン: 文 index の前の塊を再生してから（無ければすぐ）、文 index を出す。最後の文のあと（index が文の数）なら、終える。
func _go_to_line(index: int) -> void:
	if index >= _beat_at and not _beat_before(index).is_empty():
		_beat_playing = index
		_set_text_shown(false)
		await _cut_stage.play(_beat_before(index))
		_beat_playing = -1
		_beat_at = index + 1
		if _board_skipped:
			return  # スキップが、残りを済ませて終える
	_beat_at = maxi(_beat_at, index + 1)
	if index >= line_count():
		_end()
		return
	_show_line(index)
	_set_text_shown(true)


## 会話のログを開く（これまでに出した文。いまの文まで）。
func open_log() -> void:
	if _log.is_open() or context.overlays.is_open():
		return
	_record()
	_log.open(_transcript().entries())


## 話の中で読んだ文の控え（story_transcript.gd）。流れが渡さなかったら（場面だけを置いたとき）、この場面だけの控えを作る。
func _transcript() -> RefCounted:
	if talk.transcript == null:
		talk.transcript = StoryTranscript.new()
	return talk.transcript


## この場面で出した文（いまの文まで。選んだ答えも）を、控えに書く。文を出すたび・答えを選ぶたびに呼ぶ（前の場面の文として、あとの場面のログに残る）。
func _record() -> void:
	_transcript().put(talk, talk.log_heading if talk.log_heading != "" else talk.title, _log_lines())


## 会話のログの窓（検査用）。
func talk_log() -> TalkLog:
	return _log


func line_count() -> int:
	return _lines.size()


## いま出している文の番号（0 から）。
func line_index() -> int:
	return _index


## いまの文が出きっているか。
func is_line_shown() -> bool:
	return _index >= line_count() or _shown >= _line_length()


## 背景の盤に立たせた駒の数（陣営ごと: [味方, 敵, 中立]。検査用）。
func backdrop_units() -> Array[int]:
	var counts: Array[int] = [0, 0, 0]
	if _backdrop == null:
		return counts
	for view in _backdrop.unit_views:
		counts[_backdrop.unit_sides[_backdrop.unit_views.find(view)]] += 1
	return counts


## いま立っている話し手の姿（検査用。左右に 1 人ずつまで）。
func figures() -> Array[TalkFigure]:
	return _figures.filter(func(view: TalkFigure) -> bool: return view.visible)


## 下の名前の札・「飛ばす」・文の枠が画面に占める四角（検査用。姿はこれと重ねない）。
func bottom_rect() -> Rect2:
	return _bottom.get_global_rect()


## 背景が景色だけか（検査用。マス目も本陣の旗も出さない。色の幕なら偽）。
func is_scenery_only() -> bool:
	if _backdrop == null or not _backdrop.scenery_only:
		return false
	return _backdrop.room_view() != null or not _backdrop.board_view().is_grid_visible()


## 「ログ」と「スキップ」が画面に占める四角（検査用）。
func buttons_rect() -> Rect2:
	return _log_button.get_global_rect().merge(_skip.get_global_rect())


## カットシーンの上下の黒い帯が画面に占める四角（検査用。カットシーンでなければ空）。
func cut_bar_rects() -> Array[Rect2]:
	if _cut_bars == null:
		return [] as Array[Rect2]
	return _cut_bars.bar_rects()


## 「ログ」のボタンが画面に占める四角（検査用。対戦の上の帯の「ログ」と同じ所）。
func log_button_rect() -> Rect2:
	return _log_button.get_global_rect()


## 右上の角（「スキップ」「ログ」のボタン）が画面に占める四角（検査用）。
func corner_rect() -> Rect2:
	return _corner.get_global_rect()


## カットシーンか（検査用。盤のカットシーンは is_board_cut）。
func is_cut() -> bool:
	return talk.shape == TalkScene.Shape.CUT


## いまの文が地の文か（検査用）。
func is_narrating() -> bool:
	return _index < line_count() and _lines[_index].is_narration()


## いまの話し手の名前と文（検査用）。
func speaker() -> String:
	return _name.text


## いまの文（折り返す前のもの）。
func line_text() -> String:
	return _raw_text


func _show_line(index: int) -> void:
	_index = index
	_shown = 0.0
	_answered_last = false
	_close_options()
	if index >= line_count():
		_name.text = ""
		_text.text = ""
		_raw_text = ""
		_face.visible = false
		_item_frame.visible = false
		_count.text = ""
		_plate.visible = false
		if is_board_cut():
			_cut_stage.show_speaker("")
		return
	var line := _lines[index]
	if line.is_notice():
		_show_news(index)
		return
	var narration := line.is_narration()
	_plate.visible = true
	_plate.modulate.a = 0.0 if narration else 1.0  # 地の文は札を出さない（場所は取ったまま。文の枠が上下に動かないように）
	_name.text = line.name
	_text.add_theme_font_override("font", UiTheme.FONT_HEADING if narration else UiTheme.FONT_BODY)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if narration else HORIZONTAL_ALIGNMENT_LEFT
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if narration else VERTICAL_ALIGNMENT_TOP
	if narration:
		_box_style.border_color = COLOR_BORDER
	elif line.side >= NOTICE_SIDE:
		# 知らせ（手に入れたもの）は、陣営の色ではなく金（札の色は talk_colors.gd）。
		TalkColors.paint_plate(_plate_style, line.side)
		_box_style.border_color = Palette.BORDER_BRIGHT
	else:
		TalkColors.paint_plate(_plate_style, line.side)
		_box_style.border_color = TalkColors.box_border(COLOR_BORDER, line.side)
	if is_board_cut():
		_cut_stage.show_speaker("" if narration else line.name, TalkColors.team(line.side))  # 盤にいる話し手の頭の上に印
	_raw_text = line.text
	_text.text = fold_line(line)
	_face.visible = line.unit_kind >= 0
	if _face.visible:
		_face.set_kind(line.unit_kind as UnitKind.Id)
	_item_frame.visible = line.item >= 0 or line.troop_trait >= 0
	_item_face.visible = line.item >= 0
	if _item_face.visible:
		_item_face.item = line.item
		_item_face.queue_redraw()
	_trait_face.visible = line.troop_trait >= 0
	_trait_face.set(&"trait_id", line.troop_trait if line.troop_trait >= 0 else Traits.NONE)
	_count.text = "%d / %d" % [index + 1, line_count()]
	var standing := _standing_at(index)
	for view in _figures:
		var stands := standing[view.place] == view.who
		# 立ったばかりの姿は、動きを挟まずに明るさを決める（暗いまま出てきて、あとから明るくならない）。
		view.set_speaking(view.who == line.speaker_no(), context.checking != &"" or not view.visible or not stands)
		view.visible = stands
	if context.checking != &"":
		_shown = _line_length()  # 検査とスクリーンショットは、文を出しきって始める
	_text.visible_characters = -1 if is_line_shown() else 0
	_record()
	_ask_if_due()
	_ask_name_if_due()


## 知らせの行（index を含む、続いた知らせの行のまとまり）: 解放の窓に札で並べる。文の枠には、その前の文を出したままにする。
## いまの行は、まとまりの最後の知らせの行にする（ログには知らせの文が残る）。窓を見終えたら、次の文へ（_after_news）。
func _show_news(index: int) -> void:
	var first := index
	while first > 0 and _lines[first - 1].is_notice():
		first -= 1
	var last := index
	while last + 1 < line_count() and _lines[last + 1].is_notice():
		last += 1
	if first > 0:
		_show_line(first - 1)
	else:
		_show_line(line_count())  # 知らせだけの場面: 文の枠は空
	_index = last
	_news_first = first
	_shown = _line_length()
	_text.visible_characters = -1
	_record()
	var news: Array[TalkScene.Line] = []
	news.assign(_lines.slice(first, last + 1))
	_bottom.visible = false  # 窓を見せる間は、文の枠を下げる（窓と重ねない）
	_unlock.open(news)
	context.story.mark_seen(news)  # 札は見せたと覚える（まだ見せていない札だけを、話の一覧で見せる）


## 解放の窓を見終えた: 次の文へ（無ければ、会話を終える）。
func _after_news() -> void:
	_bottom.visible = true
	if _index + 1 < line_count():
		if is_board_cut():
			_go_to_line(_index + 1)
		else:
			_show_line(_index + 1)
	else:
		_end()


## 解放の窓で右クリック: 知らせの前の文へ戻る（前の文が無ければ、窓を開き直す）。
func _back_from_news() -> void:
	_bottom.visible = true
	context.play_sound(&"ui_back")
	_show_line(maxi(_news_first - 1, 0))
	_shown = _line_length()
	_text.visible_characters = -1


## 解放の窓（検査用）。
func unlock_window() -> UnlockWindow:
	return _unlock


## いまの文が、文の枠からはみ出しているか（検査用）。文の欄より文が大きいか、文に押されて枠が決まった大きさ（BOX_WIDTH × BOX_HEIGHT）を超えたか。
func is_text_cut() -> bool:
	var need := _text.get_theme_font(&"font").get_multiline_string_size(_text.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _text.get_theme_font_size(&"font_size"))
	return need.x > _text.size.x + 0.5 or need.y > _text.size.y + 0.5 or _box.size.x > BOX_WIDTH + 0.5 or _box.size.y > BOX_HEIGHT + 0.5


func _line_length() -> float:
	return float(_text.get_total_character_count())
