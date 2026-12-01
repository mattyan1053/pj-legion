extends "res://game/talk_screen/talk_board.gd"
## 会話の場面（docs/story.md）。話し手の姿（駒の 3D の形。talk_figure.gd）を左右に立たせ、下に話し手の名前の札（陣営の色）と文の枠。
## 人の軍の話し手は左、敵の軍の話し手は右。話している側を明るく大きく、話していない側を暗く小さく。背景は対戦と同じ景色（backdrop.gd）。
## 立つ所は左右に 1 つずつ。同じ所に立つ話し手が何人かいれば、いちばん近くに話した人（まだ誰も話していなければ、次に話す人）が立つ。
## 敵の軍が出てこない会話は、最初に話す人が左、ほかの人が右（味方どうしが向き合って話す）。
## 背景は、話の盤（渡されなければ、タイトルと同じ景色）。場面の決まりは scene_flow.gd。流れ（run.gd）が、会話（talk_scene.gd。story.gd の run_of）を渡す。
## 背景と出すものは、会話の型（talk.shape）で決まる（talk_scene.gd の表）。
##
## - クリック・Enter・Space で次の文へ。文が出きる前なら、出しきるだけ。最後の文のあとは Run.NEXT で終える（流れの次の場面へ）。
## - 右クリックで 1 つ前の文へ戻る。Esc はシステムメニュー（ほかの場面と同じ）。
## - 「ログ」・ホイールを上へ・L で、これまでの文を遡って読む窓（talk_log.gd）を開く。
## - 「飛ばす」で、残りを読まずに Run.NEXT で終える。知らせの行（side 2。駒の解放など）は飛ばさず、そこで止まる。
## - 渡された会話に次の話（next_episode。ストーリーの、あとの会話）があれば、終えるときに行き先を選ばせる:
##   「次の話へ」（その話の流れを始める。Enter でも）か「話の一覧へ」（Run.NEXT。流れの行き先）。右クリックで最後の文へ戻る。
##
## ここは、組み立て（_ready）、入力、文の送り。役割ごとのファイル（game/talk_screen/）を、次の順に継ぐ:
## talk_base.gd（調整値・変数・小さな道具）→ talk_figures.gd（話し手の姿）→ talk_choice.gd（終わり方と行き先の選択）→ talk_ask.gd（選択肢）→ talk_naming.gd（主人公の名前を聞く行）
## → talk_board.gd（盤のカットシーンの舞台と出来事の塊）→ ここ。
##
## 盤のカットシーン（型が BOARD_CUT。docs/story.md の「盤のカットシーン」）: 背景は舞台（台本の兵が動く盤）。話し手の姿と見出しは出さない。
## 文の前に出来事の塊があれば、それを再生してから文を出す（再生の間は文の枠を消し、クリックで進めない）。最後の文のあとの塊は、再生してから終える。
## 「スキップ」は、残りの塊を見せずに終わりの盤まで済ませてから終える。盤の動きをまたいで、右クリックで前の文へは戻れない。


const KeyNav := preload("res://game/key_nav.gd")

## キーボードでボタンを選んで押す道具（最初のキーで作る）。
var _keys: KeyNav


func _ready() -> void:
	if context == null:
		context = AppContext.new()  # アプリを通さずに置いたとき
	var given: Variant = context.run_data()
	if given != null:
		talk = given
	_refresh_lines()
	# カットシーン（docs/story.md の「カットシーン」）: 文の枠も話し手も出さず、背景（景色か、色の幕）の上に、地の文を真ん中に出す。
	var cut := talk.shape == TalkScene.Shape.CUT
	var on_board := is_board_cut()
	var layer := CanvasLayer.new()
	_layer = layer
	# 背景は、会話の型で決まる（talk_scene.gd の表）。
	match talk.shape:
		TalkScene.Shape.MAP:
			_make_backdrop(talk.battle)  # 対戦のある話なら、背景の盤に駒を立たせる
		TalkScene.Shape.PLACE:
			_make_backdrop(null)
		TalkScene.Shape.CUT:
			if CUT_COLORS.has(talk.color):
				var fill := ColorRect.new()
				fill.color = CUT_COLORS[talk.color]
				fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
				layer.add_child(fill)
			else:
				_make_backdrop(null)
		TalkScene.Shape.BOARD_CUT:
			_make_cut_stage()
	add_child(layer)
	# 背景の盤を少し沈め、話し手の姿と文を浮かせる。
	var shade := ColorRect.new()
	shade.color = Color(Palette.SHADE, BACKDROP_SHADE if talk.shows_speakers() else CUT_SHADE)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(shade)
	# 足元を、下から夜の藍へ沈める（話し手の姿が、舞台に立って見える）。四隅も沈める。
	layer.add_child(_floor_shade())
	layer.add_child(UiTheme.vignette())
	# 縦に、見出し・話し手の姿の舞台・下の名前の札と文の枠。姿は舞台の中に収め、札・文の枠・「飛ばす」とは重ねない。
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = MARGIN.x
	root.offset_right = -MARGIN.x
	root.offset_top = MARGIN.y
	root.offset_bottom = -BOX_BOTTOM
	root.add_theme_constant_override("separation", 0)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var heading := _label(28, COLOR_TEXT)
	heading.theme_type_variation = UiTheme.LABEL_HEADING
	heading.add_theme_constant_override("outline_size", 10)  # 景色の上に直に置くので、縁取りを太くする
	heading.text = talk.title
	heading.modulate.a = 1.0 if talk.shows_speakers() else 0.0  # カットシーンは見出しを出さない（場所は取ったまま）
	root.add_child(heading)

	_stage = Control.new()
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.resized.connect(_place_figures)
	root.add_child(_stage)
	if not on_board:
		_make_figures()  # 盤のカットシーンは、盤の兵が話し手（姿は立たせない）
	_build_options()

	var bottom := VBoxContainer.new()
	bottom.add_theme_constant_override("separation", 0)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.custom_minimum_size = Vector2(BOX_WIDTH, 0.0)
	bottom.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root.add_child(bottom)
	_bottom = bottom
	if cut:
		# 文を画面の真ん中の高さへ（下にも、舞台と同じだけ伸びる余白を置く）。上下に黒い帯。
		var below := Control.new()
		below.size_flags_vertical = Control.SIZE_EXPAND_FILL
		below.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(below)
		# 上と下の端に、高さ CUT_BAR の帯（画面いっぱいに広げた部品が描く）。
		_cut_bars = EffectParts.Letterbox.new(CUT_BAR, Palette.OUTLINE)
		layer.add_child(_cut_bars)
		layer.move_child(_cut_bars, shade.get_index() + 1)

	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(top_row)
	# 名前の札: 話し手の陣営の色の、角を落とした札（色と縁は、行を出すときに決める）。
	_plate_style = UiTheme.box(Palette.RAISED, Palette.BORDER, 1, 8, 4.0, 4)
	_plate_style.corner_detail = 1
	_plate_style.border_width_bottom = 2
	_plate_style.content_margin_left = 20.0
	_plate_style.content_margin_right = 20.0
	_plate = PanelContainer.new()
	_plate.add_theme_stylebox_override("panel", _plate_style)
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 札の幅は、話し手の名前の長さで変えない（docs/ui-theme.md の「枠の大きさ」）。名前は真ん中に置く。
	_plate.custom_minimum_size = Vector2(PLATE_WIDTH, 0.0)
	Steady.mark(_plate, "talk.name_plate", Steady.RECT)
	top_row.add_child(_plate)
	_name = _label(22, Color.WHITE)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_plate.add_child(_name)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(spacer)
	# 行の高さは、前に「ログ」「スキップ」を置いていたときのまま（文の枠の場所を変えない）。
	var held := Control.new()
	held.custom_minimum_size = Vector2(0.0, ROW_HEIGHT)
	held.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(held)
	_build_corner(layer, cut)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0.0, PLATE_GAP)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(gap)

	# 文の枠: 影の付いた板。上の縁は太く、話し手の陣営の色にする（名前の札とつながって見える）。
	var box_style := UiTheme.box(COLOR_BOX, COLOR_BORDER, 1, 8, 12.0, 10)
	box_style.border_width_top = 3
	_box_style = box_style
	if cut:
		# 枠は見せない（地も縁も影も無し。大きさと置き方は同じ）。
		box_style.bg_color = Color(Palette.INK, 0.0)
		box_style.set_border_width_all(0)
		box_style.shadow_size = 0
	box_style.content_margin_left = BOX_MARGIN_X
	box_style.content_margin_right = BOX_MARGIN_X
	box_style.content_margin_top = 18.0
	box_style.content_margin_bottom = 12.0
	var box := PanelContainer.new()
	_box = box
	box.add_theme_stylebox_override("panel", box_style)
	box.custom_minimum_size = Vector2(BOX_WIDTH, BOX_HEIGHT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(box)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(column)
	# 駒の解放の知らせ（行の unit_kind）は、文の左に、その駒のアイコンを出す（unit_icons.gd）。持ち物（item）は持ち物の印（item_icon.gd）、軍略（troop_trait）は軍略の印。
	var text_row := HBoxContainer.new()
	text_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_row.add_theme_constant_override("separation", NOTICE_GAP)
	column.add_child(text_row)
	# どちらも、金の縁の額に入れる（手に入れたものとして見せる）。駒の額には役割の印が付く。
	_face = UnitFrame.new(UnitKind.Id.KING, 0, NOTICE_FRAME)
	_face.edge = Palette.BORDER_BRIGHT
	_face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_face.visible = false
	text_row.add_child(_face)
	_item_frame = PanelContainer.new()
	_item_frame.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.INK, 0.85), Palette.BORDER_BRIGHT, 1, 6, 8.0))
	_item_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_item_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_item_frame.visible = false
	text_row.add_child(_item_frame)
	_item_face = ItemIcon.new(Equipment.Id.IRON_SHIELD, NOTICE_FRAME - 16.0)
	_item_frame.add_child(_item_face)
	_trait_face = TraitIcon.new(Traits.NONE, NOTICE_FRAME - 16.0)
	_item_frame.add_child(_trait_face)
	# 折り返しは、文を出すときに text_wrap.gd で入れる（自動の折り返しは、ひらがなの語の途中や句読点の前で切る）。
	_text = _label(TEXT_FONT, COLOR_TEXT)
	if cut:
		_text.add_theme_constant_override("outline_size", 10)  # 景色の上に直に置くので、縁取りを太くする
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_row.add_child(_text)
	var foot := HBoxContainer.new()
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(foot)
	_count = _label(15, COLOR_DIM)
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(_count)
	# 操作の案内（「次へ」「戻る」「ログ」）は、ここ（文の枠の右下）だけに置く。右上の角はボタンだけ。
	_hint = KeyMarks.new()
	if cut:
		# 枠の無いカットシーンは、景色（雪や石畳の明るい地）の上に直に置くので、文と同じく縁取る。
		_count.add_theme_constant_override("outline_size", CUT_FOOT_OUTLINE)
		_hint.outline = CUT_FOOT_OUTLINE
	_set_guide(false)
	foot.add_child(_hint)

	_log = TalkLog.new()
	add_child(_log)
	_log.setup(context.overlays)
	_log.opened.connect(func() -> void: context.play_sound(&"menu_open"))
	_log.closed.connect(func() -> void: context.play_sound(&"menu_close"))
	# ログを開いたら、キーでのボタンの選び（「ログ」）をやめる: 開いている間に金の枠を幕の上に出さず、閉じたあとの Enter で開き直さない（文を送る）。
	_log.opened.connect(_clear_keys)
	# 解放の窓（知らせの行のところで開く。unlock_window.gd）。
	_unlock = UnlockWindow.new()
	add_child(_unlock)
	_unlock.setup(context.overlays, context.play_sound, context.checking != &"")
	_unlock.finished.connect(_after_news)
	_unlock.back_requested.connect(_back_from_news)

	if on_board:
		_go_to_line(0)
	else:
		_show_line(0)
	# 前の場面の「スキップ」の続き: この場面も飛ばす（止まる行があれば、そこで止まる）。
	# 飛ばすのは、場面が動き出してから（_process）。アプリが場面を切り替えている間（暗転が明けるまで）は止めてあり、
	# その間に終えると、次の場面への切り替えが受け付けられずに止まる。
	_skip_when_running = context.skipping_reading


## 背景の盤（話の盤か、別の場所の景色）。story_battle（story_battle.gd）があれば、その駒を立たせる
## （前の会話は初期位置、あとの会話は決着したときの駒。story_battle.gd の talk_battle）。無ければ景色だけ（マス目も本陣の旗も出さない）。
func _make_backdrop(story_battle: RefCounted) -> void:
	var shown: Battle = story_battle.talk_battle(talk.after) if story_battle != null else null
	var king_looks: Array[StringName] = []  # 三項の式で型の付いた空の配列を返すと、型の無い配列になって入らない
	if story_battle != null:
		king_looks = story_battle.king_looks()
	# 名前のある人物は、盤と同じく、その人の乗る駒をその人の形で立たせる（unit_looks.gd の assign_people）。
	var people: Dictionary = UnitLooks.assign_people(shown.units, story_battle.cast_looks()) if shown != null else {}
	_backdrop = Backdrop.new(talk.board, talk.look, shown, king_looks, people)
	_backdrop.scenery_only = shown == null
	add_child(_backdrop)


## 「スキップ」「ログ」: 画面の右上の角（システムメニューのボタンの左）。会話・カットシーン・盤のカットシーンのどれでも同じ所で、
## 「ログ」は対戦の上の帯の「ログ」と同じ所（system_menu.gd の BESIDE_*）。文や話し手で動かない。角にはボタンだけを置き、
## 操作の案内（「次へ」「戻る」「ログ」のキーの印）は文の枠の右下に置く（_set_guide）。
func _build_corner(layer: CanvasLayer, cut: bool) -> void:
	var corner := Control.new()
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corner.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	corner.offset_right = -SystemMenu.BESIDE_RIGHT
	corner.offset_left = corner.offset_right - CORNER_WIDTH
	corner.offset_top = 0.0
	corner.offset_bottom = SystemMenu.BAND_HEIGHT
	Steady.mark(corner, "talk.corner", Steady.RECT)
	layer.add_child(corner)
	_corner = corner
	_log_button = Button.new()
	_log_button.text = Text.t("talk.log")
	_log_button.tooltip_text = Text.t("talk.log.tooltip")
	_log_button.focus_mode = Control.FOCUS_NONE
	_log_button.add_theme_font_size_override("font_size", 15)
	_log_button.pressed.connect(open_log)
	corner.add_child(_log_button)
	_place_in_band(_log_button, CORNER_WIDTH, SystemMenu.BESIDE_SIZE)
	# 「スキップ」: クリックでこの場面だけ、長押しで続く会話の場面もまとめて（出撃準備・対戦か、話の終わりまで）。
	_skip = HoldButton.new()
	_skip.text = Text.t("talk.skip")
	var reach: Array = SKIP_REACH_TEXTS[_skip_reach()]
	_skip.held_text = Text.t(reach[0])
	_skip.tooltip_text = Text.t(reach[1])
	_skip.focus_mode = Control.FOCUS_NONE
	_skip.add_theme_font_size_override("font_size", 15)
	_skip.tapped.connect(press_skip_scene)
	_skip.held.connect(press_skip_reading)
	corner.add_child(_skip)
	_place_in_band(_skip, _log_button.position.x - CORNER_GAP, SKIP_SIZE)
	if cut:
		# 文だけを見せる場面なので、控えめに。
		corner.modulate.a = CUT_BUTTONS


## 右上の角のボタン button を、右の端 right・大きさ wanted（テーマの字と余白のぶん高くなれば、その高さ）で、帯の高さの真ん中に置く
## （対戦の上の帯の並びと同じ寄せ方）。木に入れてから呼ぶ（入れる前は、字の大きさが効かない）。
static func _place_in_band(button: Button, right: float, wanted: Vector2) -> void:
	button.size = wanted.max(button.get_combined_minimum_size())
	button.position = Vector2(right - button.size.x, floorf((SystemMenu.BAND_HEIGHT - button.size.y) / 2.0))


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


func _process(delta: float) -> void:
	if _skip_when_running:
		_skip_when_running = false
		press_skip()
	_elapsed += delta
	if _index < line_count() and _shown < _line_length():
		_shown = minf(_shown + delta * CHARS_PER_SECOND, _line_length())
		_text.visible_characters = int(_shown)
	_ask_if_due()
	_ask_name_if_due()
	_hint.modulate.a = 1.0 if not is_line_shown() else 0.5 + 0.5 * (0.5 + 0.5 * cos(_elapsed * TAU / BLINK_PERIOD))


## マウスに持ち替えたら、キーでのボタンの選びをやめる。
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).relative != Vector2.ZERO and _keys != null:
		_keys.clear()


func _unhandled_input(event: InputEvent) -> void:
	if context.overlays.is_open():
		return
	if _key_buttons(event):
		get_viewport().set_input_as_handled()
		return
	var wheel_up: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP
	var log_key: bool = event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_L
	if wheel_up or log_key:
		get_viewport().set_input_as_handled()
		open_log()
		return
	if is_choosing():
		_choice_input(event)
		return
	var asking := is_asking()
	if asking:
		_options_input(event)
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				press_next()
			MOUSE_BUTTON_RIGHT:
				press_back()
	elif event is InputEventKey and event.pressed and not event.echo:
		if asking:
			return  # 選ぶ間のキーは、_options_input が受けた（答えを決めたキーで、次の文まで送らない）
		match event.physical_keycode:
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				press_next()
			KEY_ESCAPE:
				context.open_menu()


## キーで画面のボタン（右上の「スキップ」「ログ」、終わりの「次の話へ」「話の一覧へ」）を選んで押す（docs/keyboard.md）。受けたら真。
## Tab・矢印で選ぶ（行き先を選ぶ間は矢印も。それ以外の間の矢印は使わない）。選んでいる間の Enter はそれを押し、Esc は選ぶのをやめる。
## 答えを選ぶ間（is_asking）は、前からの受け方のまま。「スキップ」は、キーでは押す（この場面だけ）だけ。
func _key_buttons(event: InputEvent) -> bool:
	if not (event is InputEventKey and event.pressed) or is_asking():
		return false
	keys()
	var code := (event as InputEventKey).physical_keycode
	var arrows := code in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]
	if code == KEY_TAB or (arrows and is_choosing()) or (arrows and _keys.current() != null):
		return _keys.input(event)
	if _keys.current() == null:
		return false
	match code:
		KEY_ENTER, KEY_KP_ENTER:
			return _keys.input(event)
		KEY_ESCAPE:
			if not event.echo:
				_keys.clear()
				return true
	return false


## キーでのボタンの選びをやめる（まだ道具を作っていなければ何もしない）。
func _clear_keys() -> void:
	if _keys != null:
		_keys.clear()


## キーボードで選ぶ道具（検査用）。
func keys() -> RefCounted:
	if _keys == null:
		_keys = KeyNav.new(_layer)
		_keys.start = _first_key_button
		choice_opened.connect(_keys.clear)
	return _keys


## キーで最初に選ぶボタン: 行き先を選ぶ間は「次の話へ」（ほかは読む順の最初）。
func _first_key_button() -> Control:
	if not is_choosing():
		return null
	for button: Node in _choice.find_children("*", "Button", true, false):
		if KeyNav.is_choosable(button):
			return button
	return null


## システムメニューの「戻る」の文字（ほかの場面と同じく、行き先を書く）。
func resume_label() -> String:
	return Text.t("talk.resume")


## 次へ: 文が出きる前なら出しきる。出ていたら次の文へ。最後の文のあとは、会話を終える。
func press_next() -> void:
	if _unlock.is_open():
		_unlock.press_next()  # 解放の窓を見ている間は、窓を送る
		return
	if _board_finished:
		_end()  # スキップで終えたあと、行き先の選択をやめて戻ってきた: もう一度、行き先を選ばせる
		return
	if is_beat_playing() or _board_skipped:
		return  # 兵が動いている間は、文を進めない
	if not is_line_shown():
		_shown = _line_length()
		_text.visible_characters = -1
		_ask_if_due()
		_ask_name_if_due()
		return
	if _choice_here() != null:
		_ask_if_due()  # 選ばせる行は、答えを選ぶまで進まない
		return
	if _names_at(_index):
		_ask_name_if_due()  # 名前を聞く行は、決めるまで進まない
		return
	if is_board_cut():
		if _index + 1 < line_count():
			context.play_sound(&"ui_click")
		_go_to_line(_index + 1)
	elif _index + 1 < line_count():
		context.play_sound(&"ui_click")
		_show_line(_index + 1)
	else:
		_end()


## 1 つ前の文へ戻る（最初の文なら何もしない）。戻った文は出しきって見せる。
func press_back() -> void:
	if _unlock.is_open():
		_unlock.press_back()
		return
	if _index == 0 or is_beat_playing() or _board_skipped or _moves_before(_index):
		return
	context.play_sound(&"ui_back")
	_show_line(_index - 1)
	_shown = _line_length()
	_text.visible_characters = -1
	_ask_if_due()


## 長押しの飛ぶ先 -> [押している間の文の鍵, ツールチップの鍵]。
const SKIP_REACH_TEXTS := {
	"sortie": ["talk.skip.held.sortie", "talk.skip.tooltip.sortie"],
	"battle": ["talk.skip.held.battle", "talk.skip.tooltip.battle"],
	"end": ["talk.skip.held.end", "talk.skip.tooltip.end"],
}


## 「スキップ」の長押しが飛ぶ先: sortie（出撃準備）、battle（対戦）、end（話の終わり）。流れの外の場面（検査で置いた場面）は end。
func _skip_reach() -> String:
	var run: RefCounted = context.run if context != null else null
	if run == null or run.scene() != SceneFlow.TALK:
		return "end"
	match run.next_scene_other_than(SceneFlow.TALK):
		SceneFlow.SORTIE:
			return "sortie"
		SceneFlow.BATTLE:
			return "battle"
	return "end"


## 「スキップ」のクリック: この場面の残りだけを飛ばす（次の場面は頭から。Issue #46 の 11/30「一気に２シーンくらいスキップされた」）。
func press_skip_scene() -> void:
	if is_asking() or _ended:
		return
	press_skip()


## 「スキップ」のボタン（検査用）。
func skip_button() -> Button:
	return _skip


## 「飛ばす」: 残りを読まずに会話を終える。この先に知らせの行か、選ばせる行、名前を聞く行があれば、そこへ飛ぶ（知らせは読ませ、答えは選ばせ、名前は聞く）。
## 「スキップ」の長押し: この場面の残りと、続く会話の場面（読み物）をまとめて飛ばす（出撃準備・対戦、か話の終わりまで）。
## 続く場面は、開いたらすぐ press_skip する（_ready）。選ばせる行・名前を聞く行・知らせ・行き先の選択で止まる（止まったら下ろす）。
func press_skip_reading() -> void:
	if is_asking() or _ended:
		return
	context.skipping_reading = true
	press_skip()


## この場面の残りを飛ばす（知らせの行・選ばせる行・名前を聞く行があれば、そこで止まる）。
func press_skip() -> void:
	if _unlock.is_open():
		_unlock.press_next()  # 解放の窓は、見せたら閉じてよい（窓の次から、また飛ばさない）
		return
	if is_asking():
		context.skipping_reading = false
		return
	if is_board_cut():
		if _board_skipped:
			if _board_finished:
				_end()  # 行き先の選択をやめて戻ってきた（話の最後の場面が盤のカットシーンのとき）: もう一度選ばせる
			return
		_board_skipped = true
		context.play_sound(&"ui_click")
		await _cut_stage.finish(_unplayed_events())
		_board_finished = true
		_end()
		return
	for index in range(_index, line_count()):
		if (index > _index and _lines[index].is_notice()) or _lines[index].asks() or _names_at(index):
			context.skipping_reading = false  # 読ませる・選ばせる行では止まる
			context.play_sound(&"ui_click")
			if index != _index:
				_show_line(index)
			_shown = _line_length()
			_text.visible_characters = -1
			_ask_if_due()
			_ask_name_if_due()
			return
	_end()


## 答え at（0 から）を選ぶ: 覚えて、その答えに続く行へ進む。
func press_option(at: int) -> void:
	var choice := _choice_here()
	if not is_asking() or choice == null or at < 0 or at >= choice.options.size():
		return
	var key := choice.options[at].key
	_answers[choice.name] = String(key)
	if context.story != null:
		context.story.choose_answer(choice.name, key)
	_close_options()
	_refresh_lines()
	if _index + 1 < _lines.size():
		_show_line(_index + 1)
	else:
		_answered_last = true  # 最後の行で選んだ: もう選ばせない（行き先の選択の下に、答えの枠を出し直さない）
		_record()  # 選んだ答えも控えに残す

		_end()


## 名前を決めたあと: 次の行へ（名を問う行が最後なら、会話を終える）。
func _after_naming() -> void:
	if _index + 1 < _lines.size():
		_show_line(_index + 1)
	else:
		_end()


## 選ぶ間のキー: 上下（W/S）で印を動かし、Enter・Space で決める。数字のキーは、その番号の答え。Esc はシステムメニュー。
func _options_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var count := option_texts().size()
	match event.physical_keycode:
		KEY_UP, KEY_W:
			_mark_option(count - 1 if _option_at <= 0 else _option_at - 1)
			context.play_sound(&"ui_click")
		KEY_DOWN, KEY_S:
			_mark_option(0 if _option_at < 0 or _option_at >= count - 1 else _option_at + 1)
			context.play_sound(&"ui_click")
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if _option_at >= 0 and not _option_guarded():
				context.play_sound(&"ui_confirm")
				press_option(_option_at)
		KEY_1, KEY_2, KEY_3, KEY_KP_1, KEY_KP_2, KEY_KP_3:
			var at: int = [KEY_1, KEY_2, KEY_3, KEY_KP_1, KEY_KP_2, KEY_KP_3].find(event.physical_keycode) % 3
			if at < count:
				context.play_sound(&"ui_confirm")
				press_option(at)
		KEY_ESCAPE:
			context.open_menu()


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
