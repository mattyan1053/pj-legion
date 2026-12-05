extends Node
## 話の一覧の場面（docs/story.md）。物語を選ぶ場面（campaign_list_screen.gd）のあと。いまの物語（story.gd の campaign）の話のカードを並べ、選んだ話の流れ（出撃準備 → 会話 → 対戦 → 会話）を始める。
## 背景はタイトルと同じ、裂けた空の下の結晶の森を、その物語の国の側の空へ向いて見たもの（title_backdrop.gd）。場面の決まりは scene_flow.gd。話の流れを終えたら、ここへ戻る（story.gd の run_of）。
##
## - カードには、話の番号と名前、盤の縮図（map_card.gd。両軍の駒の初期位置に点）、クリアしたか、クリアで増えるもの（兵・持ち物・軍略・コストの上限）の印（reward_marks.gd。乗せると名前）を載せる。
## - 話が多いと横に並びきらないので、横に送れる枠に入れる。チュートリアルの話（lesson のある話）の番号には「（演習）」を付ける。
##   同じマップを使い回す話でも、初期位置の違いが見える。
## - 話は一本道。前の話をクリアしていない話のカードは押せない（「第 N 話をクリアすると遊べる」）。クリアした話は遊び直せる。
##   まだ遊べない話は、名前・縮図・顔を伏せる（「？？？」。遊べるようになるまで中身を見せない）。番号と、開く条件とクリアで増えるものは見せる。
## - カードのクリックで、その話を始める。キーボードでは、左右の矢印で選んで Enter（card_keys.gd。1〜9 のキーでも、その番号の話）。
## - 下の欄に、いま雇える駒・持ち物・コストの上限（クリアした話から求める）。
## - 「部隊編成」で、この物語のストーリー用の部隊を組む（寄り道。戻るとここ）。
## - 「物語を選び直す」（右クリック・Esc でも）で &"back"（物語を選ぶ場面へ）。
## - 解放したのに、まだ解放の窓で見せていない札（手札が入る前にクリアした話の札など。story_unlocks.gd の unseen_card_news）があれば、
##   開いたときに解放の窓（unlock_window.gd）でまとめて見せる。

const Text := preload("res://game/text.gd")
const Steady := preload("res://game/steady.gd")
const Names := preload("res://game/names.gd")
const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const Ornament := preload("res://game/ui_ornament.gd")
const Crest := preload("res://game/crest.gd")
const AppContext := preload("res://game/app_context.gd")
const TitleBackdrop := preload("res://game/title_backdrop.gd")
const NationDecor := preload("res://game/nation_decor.gd")
const BattleScreen := preload("res://game/battle_screen.gd")
const MapCard := preload("res://game/map_card.gd")
const MapFrame := preload("res://game/map_frame.gd")
const Episode := preload("res://game/episode.gd")
const Story := preload("res://game/story.gd")
const StoryBattle := preload("res://game/story_battle.gd")
const UnitIcons := preload("res://game/unit_icons.gd")
const SceneFlow := preload("res://game/scene_flow.gd")
const CardPicker := preload("res://game/card_picker.gd")
const UnitFrame := preload("res://game/unit_frame.gd")
const ItemIcon := preload("res://game/item_icon.gd")
const CostGems := preload("res://game/cost_gems.gd")
const RewardMarks := preload("res://game/reward_marks.gd")
const App := preload("res://game/app.gd")
const HeroNameWindow := preload("res://game/hero_name_window.gd")
const ScreenSize := preload("res://game/screen_size.gd")
const UnlockWindow := preload("res://game/unlock_window.gd")

signal finished(outcome: StringName)

const CARD_WIDTH := 280.0
## 下の欄（いま雇える駒・持ち物・コスト上限）の文の幅。
## 下の欄（いま雇える兵・持ち物・コスト上限）の大きさ。兵の額と持ち物の印の大きさ。持ち物が全部そろっても 1 行に収まる。
const NOTE_SIZE := Vector2(860.0, 94.0)
const ROSTER_FACE := 44.0
const ROSTER_ITEM := 28.0
## 縮図の 1 マスの大きさ（px）と、縮図を置く枠の高さ。
const MAP_CELL := 8
const MAP_HEIGHT := 180.0
## 縦長の窓（論理の高さが 720 より高い。4:3 なら 960）で、増えた高さのうち、縮図を高くするのに使う割合と上限（px）。残りは下の欄の上の空き。
const TALL_MAP_SHARE := 0.6
const TALL_MAP_MAX := 150.0
## 縮図の右下に重ねる、その話の顔（敵の話し手の姿のアイコン）の大きさ（px）。
const FACE_SIZE := 72.0
## 主な人物の欄（物語のファイルの [cast]）: 姿の額の大きさと、人と人の間（px）。
const CAST_FACE := 40.0
## 主な人物の欄の「名前を変える」の大きさ（px）。
const RENAME_SIZE := Vector2(104.0, 30.0)
const CAST_GAP := 22

const COLOR_PANEL := Palette.OVERLAY
const COLOR_TEXT_DIM := Palette.TEXT_DIM
const COLOR_CLEARED := Palette.ACCENT
const COLOR_NEW := Palette.INFO
const COLOR_LOCKED := Palette.TEXT_OFF

var context: AppContext
## 話（episode.gd）-> カード（Button）。
var _cards := {}
## 縮図の高さ（縦長の窓では高くする。_ready で決める）。
var _map_height := MAP_HEIGHT
## 下の欄の、兵の額と持ち物の印の並び（検査用）。
var _roster_kinds: HBoxContainer
var _roster_items: HBoxContainer
var _roster_budget: Label
var _saved: Label
var _scroll: ScrollContainer
var _backdrop: TitleBackdrop
## 左右の矢印で選んでいるカードの番号（話の並びの順。選んでいなければ -1）。
var _key_index := -1
## キーとマウスの受け方（card_picker.gd）。
var _keys: CardPicker
## 主人公の名前を付ける窓と、主な人物の欄の主人公の名前の字。
var _hero_window: HeroNameWindow
var _hero_label: Label
## まだ見せていない札を見せる解放の窓。
var _unlock: UnlockWindow


func _ready() -> void:
	if context == null:
		context = AppContext.new()  # アプリを通さずに置いたとき
	# 背景はタイトルと同じ裂けた空の下で、その物語の国の側の空へ向き、空をその国の色へ寄せる（ベルク連邦は琥珀、リュエル騎士領は菫）。
	# 地面は、選んでいる話のマップの景色（開いたときは次に遊ぶ話。カードに乗せると、その話のマップに替わる。title_backdrop.gd の show_story）。
	var army: UnitKind.Army = context.story.campaign.army
	_backdrop = TitleBackdrop.new()
	var first := context.story.next_episode()
	_backdrop.show_story(army, first.map.make_board(), first.look, first.id)
	add_child(_backdrop)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(UiTheme.vista_shade())
	# 縦長の窓では、増えた高さで縮図を大きくし（その話のマップの絵）、下の欄とボタンは画面の下へ寄せる。
	var tall := ScreenSize.extra_height(get_viewport().get_visible_rect().size) if is_inside_tree() else 0.0
	_map_height = MAP_HEIGHT + minf(tall * TALL_MAP_SHARE, TALL_MAP_MAX)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_top = 36.0
	root.offset_bottom = -28.0
	root.add_theme_constant_override("separation", 10)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	# 見出し: 物語の名前を、その国の紋で左右から挟む。
	var nation := Crest.color_of(army)
	var head_row := HBoxContainer.new()
	head_row.alignment = BoxContainer.ALIGNMENT_CENTER
	head_row.add_theme_constant_override("separation", 18)
	head_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(head_row)
	head_row.add_child(Crest.new(army, 44.0, nation.lightened(0.15)))
	var heading := _label(context.story.campaign.title, 40)
	heading.theme_type_variation = UiTheme.LABEL_HEADING
	heading.add_theme_font_override("font", UiTheme.spaced_heading(4))
	heading.add_theme_constant_override("outline_size", 10)  # 景色の上に直に置くので、縁取りを太くする
	head_row.add_child(heading)
	head_row.add_child(Crest.new(army, 44.0, nation.lightened(0.15)))
	var ornament := Ornament.new(440.0, 16.0)
	ornament.color = nation.lightened(0.1)  # その物語の国の色
	ornament.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root.add_child(ornament)
	# 見出しの下: 主な人物（物語のファイルの [cast]。姿の額・名前・立ち位置）。書いていない物語は「話の選択」の小見出し。
	if context.story.campaign.cast.is_empty():
		var sub := _label(Text.t("story.episodes.sub"), 18)
		sub.add_theme_color_override("font_color", COLOR_TEXT_DIM)
		root.add_child(sub)
	else:
		root.add_child(cast_row(context.story.campaign))

	# 話が多いと横に並びきらないので、横に送れる枠に入れる（マウスのホイールでも送れる）。
	# 開いたときは、次に遊ぶ話のカードが見えるところまで送っておく。
	var scroll := ScrollContainer.new()
	_scroll = scroll
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0.0, _map_height + 172.0)
	scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(scroll)
	# 左右に余白を置き、送り切ったときもカードが画面の端に付かないようにする（マップ選択とそろえる）。
	# 幅に収まれば真ん中に寄せる。
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", UiTheme.SCROLL_ROW_EDGE)
	margin.add_theme_constant_override("margin_right", UiTheme.SCROLL_ROW_EDGE)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(margin)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)
	for episode: Episode in context.story.campaign.episodes:
		var card := _build_card(episode)
		row.add_child(card)
		_cards[episode] = card
	scroll.ensure_control_visible.call_deferred(_cards[context.story.next_episode()])

	if tall > 0.0:
		var gap := Control.new()
		gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(gap)
	root.add_child(roster_note(army))

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 16)
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(footer)
	var back := Button.new()
	back.text = Text.t("story.episodes.back")
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_size_override("font_size", 18)
	back.custom_minimum_size = Vector2(220.0, 48.0)
	back.pressed.connect(press_back)
	footer.add_child(back)
	var decks := Button.new()
	decks.text = Text.t("setup.edit_deck")
	decks.focus_mode = Control.FOCUS_NONE
	decks.add_theme_font_size_override("font_size", 18)
	decks.custom_minimum_size = Vector2(220.0, 48.0)
	decks.pressed.connect(press_edit_decks)
	footer.add_child(decks)
	# 最後に保存した所（オートセーブ。docs/save-slots.md）。ほかの並びを動かさないよう、画面の右下の隅に置く。
	_saved = _label(saved_text(), 14)
	_saved.add_theme_color_override("font_color", COLOR_TEXT_DIM)
	_saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_saved.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_saved.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_saved.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_saved.offset_right = -18.0
	_saved.offset_bottom = -10.0
	layer.add_child(_saved)
	_hero_window = HeroNameWindow.new()
	_hero_window.setup(context.overlays)
	layer.add_child(_hero_window)
	_keys = CardPicker.new(context.overlays, context.play_sound)
	_keys.count = func() -> int: return context.story.campaign.episodes.size()
	_keys.enabled = func(i: int) -> bool: return context.story.is_available(context.story.campaign.episodes[i])
	_keys.start = func() -> int: return context.story.campaign.episodes.find(context.story.next_episode())
	_keys.current = func() -> int: return _key_index
	_keys.selected = select_by_key
	_keys.chosen = func(i: int) -> void: choose(context.story.campaign.episodes[i])
	_keys.back = press_back
	_keys.use_nav(root, func() -> Array:
		return context.story.campaign.episodes.map(func(e: Episode) -> Control: return _cards[e]))
	_unlock = UnlockWindow.new()
	add_child(_unlock)
	_unlock.setup(context.overlays, context.play_sound, context.checking != &"")
	_unlock.back_requested.connect(func() -> void: context.play_sound(&"ui_back"))
	_unlock.page_shown.connect(context.story.mark_seen)  # 見せた組の札だけを覚える（右クリックで途中で閉じたら、残りは次に開いたとき）
	# 検査とスクリーンショットは、クリアを手で書いて画面を組むので、窓を勝手に開かない（撮る道具が show_unseen を呼ぶ）。
	if context.checking == &"":
		show_unseen()


## まだ見せていない解放した札があれば、解放の窓で見せる（見せた組ごとに覚える）。開いたか。
func show_unseen() -> bool:
	var news := context.story.unseen_card_news()
	if news.is_empty():
		return false
	_unlock.open(news)
	return true


## 解放の窓（検査用）。
func unlock_window() -> UnlockWindow:
	return _unlock


func resume_label() -> String:
	return Text.t("story.episodes.resume")


## 話 episode を始める（出撃準備から）。遊べない話なら何もしない。
func choose(episode: Episode) -> void:
	if not context.story.is_available(episode):
		return
	var run: RefCounted = context.story.run_now(episode)
	# 切り替えの幕に、話の扉（番号・題・物語の軍の紋）を出す（title_card.gd）。
	context.title_card = {
		"number": Text.t("story.episodes.number_drill" if episode.lesson != "" else "story.episodes.number", {"number": Story.number_of(episode)}),
		"title": episode.title,
		"army": context.story.campaign.army,
	}
	context.start_run(run)


## 「部隊編成」: この物語のストーリー用の部隊を組む（寄り道。編成の「話の一覧へ戻る」で、ここへ戻る）。
func press_edit_decks() -> void:
	context.start_run(Story.deck_run(context.story.campaign, SceneFlow.EPISODES, "story.episodes.resume"))


## 「物語を選び直す」。
func press_back() -> void:
	finished.emit(&"back")


## 並んでいる話と、遊べるか（検査用）。
func episodes() -> Array:
	return _cards.keys()


func is_card_enabled(episode: Episode) -> bool:
	return not (_cards[episode] as Button).disabled


## 話 episode のカードの状態の文（「クリア済み」など。検査用）。
func card_status(episode: Episode) -> String:
	return status_text(episode)


## 下の欄の文: いま雇える駒、持たせられる持ち物、部隊のコストの上限（話をクリアすると増える）。
## 最後にオートセーブした時刻の文（「最後のオートセーブ: 日時」）。
func saved_text() -> String:
	return App.last_saved_text(context.slots)


## 下の欄: いま雇える兵の額、持ち物の印、コスト上限の宝石と数を、小さな札の見出しで 3 つに分けて 1 行に。
## 額と印は、乗せると名前が出る。欄の大きさは中身で変えない（NOTE_SIZE）。
func roster_note(army: UnitKind.Army) -> PanelContainer:
	var now: RefCounted = context.story.unlocked()
	var note := _panel(COLOR_PANEL)
	note.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	note.custom_minimum_size = NOTE_SIZE
	note.name = &"Roster"
	Steady.mark(note, "episodes.roster")
	note.add_child(NationDecor.new(army, 0.0, 40.0))  # 上の縁に、その国の色の帯
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_child(row)
	_roster_kinds = _roster_group(row, Text.t("story.episodes.roster_kinds"), 6)
	for kind: UnitKind.Id in now.kinds:
		var frame := UnitFrame.new(kind, 0, ROSTER_FACE)
		frame.edge = Crest.color_of(army)
		frame.mouse_filter = Control.MOUSE_FILTER_PASS
		frame.tooltip_text = Names.kind(kind)
		_roster_kinds.add_child(frame)
	row.add_child(_divider())
	_roster_items = _roster_group(row, Text.t("story.episodes.roster_items"), 4)
	for item: Equipment.Id in now.items:
		var slot := PanelContainer.new()
		slot.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.INK, 0.7), Color(Palette.BORDER, 0.8), 1, 5, 4.0))
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		slot.tooltip_text = Names.item(item)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.add_child(ItemIcon.new(item, ROSTER_ITEM))
		_roster_items.add_child(slot)
	if now.items.is_empty():
		var none := _label(Text.t("battle.hud.no_items"), 15)
		none.add_theme_color_override("font_color", COLOR_LOCKED)
		_roster_items.add_child(none)
	row.add_child(_divider())
	var budget := _roster_group(row, Text.t("story.episodes.roster_budget"), 6)
	var gem := CostGems.new(1, 0, 14.0)
	gem.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	budget.add_child(gem)
	_roster_budget = _label(str(now.budget), 28)
	_roster_budget.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_roster_budget.add_theme_color_override("font_color", Palette.ACCENT)
	budget.add_child(_roster_budget)
	return note


## 下の欄の 1 つの塊: 上に小さな見出し、下に中身の並び（返す）。
func _roster_group(row: HBoxContainer, caption: String, gap: int) -> HBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(column)
	var head := _label(caption, 13)
	head.add_theme_color_override("font_color", COLOR_TEXT_DIM)
	column.add_child(head)
	var items := HBoxContainer.new()
	items.alignment = BoxContainer.ALIGNMENT_CENTER
	items.add_theme_constant_override("separation", gap)
	items.custom_minimum_size.y = ROSTER_FACE
	items.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(items)
	return items


func _divider() -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(Palette.BORDER, 0.7)
	line.custom_minimum_size = Vector2(1.0, 48.0)
	line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


## 下の欄に並べた兵の種類・持ち物と、コスト上限の数。検査用。
func roster_kinds() -> Array[UnitKind.Id]:
	var kinds: Array[UnitKind.Id] = []
	for frame in _roster_kinds.get_children():
		kinds.append(frame.get_child(0).get_meta(&"icon_kind"))
	return kinds


func roster_items() -> Array[Equipment.Id]:
	var items: Array[Equipment.Id] = []
	for slot in _roster_items.get_children():
		if slot is PanelContainer:
			items.append(slot.get_child(0).item)
	return items


func roster_budget() -> int:
	return int(_roster_budget.text)


## 話 episode の状態の文。
func status_text(episode: Episode) -> String:
	if context.story.is_cleared(episode.id):
		return Text.t("story.episodes.cleared")
	if not context.story.is_available(episode):
		return Text.t("story.episodes.locked", {"number": (Story.number_of(episode) - 1)})
	return Text.t("story.episodes.not_cleared")


func _input(event: InputEvent) -> void:
	_keys.input(event, get_viewport())


func _unhandled_input(event: InputEvent) -> void:
	_keys.unhandled_input(event, get_viewport())


## キーボードで index 番目の話のカードを選ぶ（マウスを乗せたときと同じ見た目にし、見える所まで送る）。-1 で選ぶのをやめる。
func select_by_key(index: int) -> void:
	var listed: Array[Episode] = context.story.campaign.episodes
	if _key_index >= 0:
		CardPicker.light(_cards[listed[_key_index]], false)
	_key_index = index
	if index < 0:
		return
	var card: Button = _cards[listed[index]]
	CardPicker.light(card, true)
	_scroll.ensure_control_visible(card)
	focus(listed[index])


## 話 episode を選んでいる（マウスを乗せた・キーで選んだ）: 背景の景色を、その話のマップのものに替える（とどまったら）。まだ遊べない話は替えない。
func focus(episode: Episode) -> void:
	if not context.story.is_available(episode) or _backdrop.story_key() == episode.id:
		return
	_backdrop.queue_story(context.story.campaign.army, episode.map.make_board(), episode.look, episode.id)


## 背景が見せている（替える途中なら、これから見せる）話の id と、待たずに替える入口（検査とスクリーンショットの道具用）。
func backdrop() -> TitleBackdrop:
	return _backdrop


## キーボードで選んでいる話（無ければ null。検査用）。
func key_choice() -> Episode:
	return null if _key_index < 0 else context.story.campaign.episodes[_key_index]


func _build_card(episode: Episode) -> Button:
	var available: bool = context.story.is_available(episode)
	var card := Button.new()
	card.focus_mode = Control.FOCUS_NONE
	card.custom_minimum_size = Vector2(CARD_WIDTH, _map_height + 170.0)
	Steady.mark(card, "episodes.card")
	card.disabled = not available
	card.set_meta(&"sound", &"ui_confirm")  # 決める音（sound.gd）
	card.theme_type_variation = UiTheme.BUTTON_CARD  # カードの板と、乗ったときの金の縁（docs/ui-theme.md）
	card.pressed.connect(choose.bind(episode))
	if available:
		card.mouse_entered.connect(focus.bind(episode))
		card.mouse_exited.connect(func() -> void: _backdrop.cancel_queued())

	# 上の縁に国の色の帯と淡い光（物語のカードと同じ向き）。まだ遊べない話は色を抜く。次に遊ぶ話は、帯を金にして目立たせる。
	var decor := NationDecor.new(context.story.campaign.army, 0.0, 70.0)
	decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not available:
		decor.band_color = Color(Palette.TEXT_OFF, 0.6)
	elif episode == context.story.next_episode() and not context.story.is_cleared(episode.id):
		decor.band_color = Palette.ACCENT
	card.add_child(decor)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 12.0
	column.offset_right = -12.0
	column.offset_top = 14.0
	column.offset_bottom = -10.0
	column.add_theme_constant_override("separation", 4)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(column)
	var number := _label(Text.t("story.episodes.number_drill" if episode.lesson != "" else "story.episodes.number", {"number": Story.number_of(episode)}), 16)
	number.add_theme_color_override("font_color", COLOR_TEXT_DIM)
	column.add_child(number)
	var title := _label(card_title(episode), 24)
	title.add_theme_font_override("font", UiTheme.FONT_HEADING)
	if not available:
		title.add_theme_color_override("font_color", COLOR_LOCKED)
	column.add_child(title)
	var map := TextureRect.new()
	if available:
		map.texture = ImageTexture.create_from_image(map_image(episode))
	map.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	map.custom_minimum_size = Vector2(0.0, _map_height)
	map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not available:
		map.modulate = Color(0.45, 0.45, 0.45)
	column.add_child(map)
	if not available:
		# 伏せた縮図: 封をした札（暗い地に斜めの細い線、薄い国の紋）の上に「？？？」。後ろの景色は透かさない。
		map.add_child(Sealed.new(context.story.campaign.army))
	map.add_child(MapFrame.new())  # 真鍮の縁と四隅の鉤（選べない話は、縮図ごと沈む）
	if available:
		if episode.has_battle():  # 対戦の無い話に、敵の顔は無い（景色だけ）
			map.add_child(face_of(episode))
	else:
		var hidden := _label(Text.t("story.episodes.hidden"), 30)
		hidden.add_theme_font_override("font", UiTheme.FONT_HEADING)
		hidden.add_theme_color_override("font_color", Palette.TEXT_DIM)
		hidden.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hidden.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hidden.modulate = Color(1.0 / 0.45, 1.0 / 0.45, 1.0 / 0.45)  # 縮図ごと沈めたぶんを戻す（字は読めるように）
		map.add_child(hidden)
	var status := _label(status_text(episode), 18)
	var cleared: bool = context.story.is_cleared(episode.id)
	status.add_theme_color_override("font_color", COLOR_CLEARED if cleared else (COLOR_NEW if available else COLOR_LOCKED))
	column.add_child(status)
	if RewardMarks.count_of(episode) > 0:
		var rewards := RewardMarks.new(episode, not available)
		rewards.name = &"Rewards"
		column.add_child(rewards)
	return card


## カードに出す話の名前（まだ遊べない話は伏せる）。
func card_title(episode: Episode) -> String:
	return episode.title if context.story.is_available(episode) else Text.t("story.episodes.hidden")


## カードに縮図と顔を出しているか（まだ遊べない話は伏せる。検査用）。
func is_card_revealed(episode: Episode) -> bool:
	var card: Button = _cards[episode]
	for node in card.find_children("*", "TextureRect", true, false):
		if (node as TextureRect).texture != null:
			return true
	return false


## 話の顔: 敵の話し手の姿（話のファイルの figure。骸骨の将なども）のアイコンを、縮図の右下に重ねる。
static func face_of(episode: Episode) -> TextureRect:
	var figure: Dictionary = episode.figures[1]
	var face := UnitIcons.rect(figure["kind"], 1, figure.get("evolved", false), FACE_SIZE, figure.get("look", &""))
	face.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	face.offset_left = -FACE_SIZE
	face.offset_top = -FACE_SIZE
	return face


## 話 episode の盤の縮図。両軍の駒の初期位置（初めて遊ぶときの既定の編成で置いたもの）に、陣営の色の点を打つ。
static func map_image(episode: Episode) -> Image:
	if not episode.has_battle():
		return MapCard.draw(episode.map.make_board(), episode.look, BattleScreen.TEAM_COLORS, MAP_CELL)  # 対戦の無い話は、景色だけ
	var battle := Story.first_battle(episode).make_setup(1).create_battle()
	var image := MapCard.draw(battle.board, episode.look, BattleScreen.TEAM_COLORS, MAP_CELL)
	for unit in battle.units:
		if unit.side == Unit.Side.NEUTRAL or unit.kind == UnitKind.Id.KING:
			continue
		var corner := unit.cell * MAP_CELL
		image.fill_rect(Rect2i(corner, Vector2i(MAP_CELL, MAP_CELL)), Color.BLACK)
		image.fill_rect(Rect2i(corner + Vector2i(1, 1), Vector2i(MAP_CELL - 2, MAP_CELL - 2)), BattleScreen.TEAM_COLORS[unit.side].lightened(0.2))
	return image


func _panel(color: Color) -> PanelContainer:
	var style := UiTheme.box(color, Color(Palette.BORDER, 0.9), 1, 8, 14.0)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel


## 主な人物の欄: 1 人ずつ、姿の額（人の軍の色）と、名前・立ち位置を横に並べる。
func cast_row(campaign: RefCounted) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", CAST_GAP)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.name = &"Cast"
	for person: Dictionary in campaign.cast:
		var figure: Dictionary = person["figure"]
		var entry := HBoxContainer.new()
		entry.add_theme_constant_override("separation", 8)
		entry.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(entry)
		var frame := UnitFrame.new(figure["kind"], 0, CAST_FACE, false, figure.get("evolved", false), figure.get("look", &""))
		frame.edge = Crest.color_of(campaign.army)
		entry.add_child(frame)
		var words := VBoxContainer.new()
		words.add_theme_constant_override("separation", -2)
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		entry.add_child(words)
		var name_label := _label(campaign.cast_name(person, context.story.hero_name(campaign)), 16)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_label.add_theme_font_override("font", UiTheme.FONT_BOLD)
		words.add_child(name_label)
		if campaign.hero != "" and person["name"] == campaign.hero:
			_hero_label = name_label
		var role := _label(person["role"], 13)
		role.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		role.add_theme_color_override("font_color", COLOR_TEXT_DIM)
		words.add_child(role)
		if campaign.hero != "" and person["name"] == campaign.hero:
			# 主人公の名前は、ここで変えられる（docs/story.md の「主人公の名前」）。
			var rename := Button.new()
			rename.text = Text.t("hero.rename")
			# ふつうのボタンの濃さにする（控えめなボタンの薄さだと、押せないボタンに見えた）。
			rename.focus_mode = Control.FOCUS_NONE
			rename.add_theme_font_size_override("font_size", 14)
			rename.custom_minimum_size = RENAME_SIZE
			rename.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			rename.pressed.connect(press_rename)
			entry.add_child(rename)
	return row


## 主な人物の欄の「名前を変える」: 主人公の名前の窓を出す。決めたら、欄の名前を替える。
func press_rename() -> void:
	var campaign: RefCounted = context.story.campaign
	if campaign.hero == "" or _hero_window.is_open():
		return
	context.play_sound(&"menu_open")
	_hero_window.ask(context.story.hero_name(), campaign.hero, campaign.hero_role(), func(named: String) -> void:
		context.story.name_hero(campaign, named)
		if _hero_label != null:
			_hero_label.text = context.story.hero_name())


## 主人公の名前の窓と、主な人物の欄の主人公の名前（検査用）。
func hero_window() -> HeroNameWindow:
	return _hero_window


func hero_label_text() -> String:
	return _hero_label.text if _hero_label != null else ""


func _label(text: String, font_size: int) -> Label:
	return UiTheme.caption_label(text, font_size)


## 伏せた縮図の地（まだ遊べない話）。封をした札に見せる: 暗い地、斜めの細い線、真ん中に薄い国の紋。絵は使わず、ここで描く。
class Sealed extends Control:
	const Palette := preload("res://game/ui_palette.gd")
	const Crest := preload("res://game/crest.gd")
	## 斜めの線の間隔（px）。
	const HATCH := 12.0

	func _init(army: UnitKind.Army) -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		var crest := Crest.new(army, 0.0, Color(Palette.TEXT_DIM, 0.22))
		crest.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 22)
		add_child(crest)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Palette.INK)
		var line := Color(Palette.BORDER_BRIGHT, 0.2)
		var at := -size.y
		while at < size.x:
			draw_line(Vector2(at, size.y), Vector2(at + size.y, 0.0), line, 1.0, true)
			at += HATCH


## キーボードでカードとボタンを選ぶ道具（key_nav.gd。検査とスクリーンショットの道具用）。
func keys() -> RefCounted:
	return _keys.nav
