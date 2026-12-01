extends "res://tests/base_test.gd"
## 対戦の画面の下の段の枠どうしが重ならない（docs/battle-view.md の「リプレイ」、docs/hand-cards.md の「画面」）。
## 3 つの窓の大きさ（16:9、横長 21:9、4:3）の論理の大きさで、手札の帯・リプレイの帯・左下の駒の情報・ログ・システムメニューの角のボタン・
## 決着の画面の「リプレイ」を並べて確かめる。リプレイの間も、手札の帯と必殺の札の欄はいつもの所に出し、リプレイの帯は下の帯の右に並べる
## （人間の 12/1「リプレイで手札が見えなくなった」）。

const UiTheme := preload("res://game/ui_theme.gd")
const BattleHud := preload("res://game/battle_hud.gd")
const BattleTexts := preload("res://game/battle_texts.gd")
const SystemMenu := preload("res://game/system_menu.gd")
const ScreenSize := preload("res://game/screen_size.gd")
const ResultSummary := preload("res://game/result_summary.gd")
const CpuGame := preload("res://tests/support/cpu_game.gd")

const WINDOWS: Array[Vector2] = [Vector2(1280, 720), Vector2(3440, 1440), Vector2(1024, 768)]


func _cards() -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	for id: int in Card.Id.values().slice(0, BattleHud.HAND_SLOTS):
		cards.append({"card": id, "usable": true, "off": "", "chosen": false, "confirming": false})
	return cards


## システムメニューの角のボタン（別の層。system_menu.gd の置き方と同じ）。
static func _corner(screen: Vector2) -> Rect2:
	var size := SystemMenu.CORNER_BUTTON_SIZE
	return Rect2(screen.x - SystemMenu.CORNER_MARGIN - size.x, (50.0 - size.y) / 2.0, size.x, size.y)


func test_replay_bar_hand_band_and_corner_buttons_never_overlap() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var kept_size := root.content_scale_size
	var kept_aspect := root.content_scale_aspect
	for window in WINDOWS:
		var screen := ScreenSize.logical_size(window, ScreenSize.base_size(), ScreenSize.project_aspect())
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		root.content_scale_size = Vector2i(screen.round())
		UiTheme.install()
		var hud := BattleHud.new()
		hud.setup([Color.BLUE, Color.RED, Color.GRAY] as Array[Color])
		hud.battle = CpuGame.small_battle(1)
		await settle(hud)
		var unit: Unit = hud.battle.units[0]
		hud.show_unit(unit, BattleTexts.unit_state(hud.battle, unit), "")
		hud.set_hand(true, _cards(), 20, 3)
		hud.set_specials(true, _cards().slice(0, 3), 50)
		await settle(hud)
		var at := "（窓 %dx%d、論理 %s）" % [window.x, window.y, screen]
		var area := Rect2(Vector2.ZERO, screen)
		var log_rect := hud.log_button_rect()
		var info := hud.info_rect()
		var hand := hud.hand_rect()
		assert_true(hud.hand_shown(), "対戦の間に、手札の帯が出ない" + at)
		assert_true(info.has_area() and log_rect.has_area(), "駒の情報かログのボタンが出ない" + at)
		assert_true(area.encloses(hand) and hand.end.y <= screen.y - BattleHud.BOTTOM_BAR_HEIGHT, "手札の帯が画面か下の帯にはみ出す: %s%s" % [hand, at])
		for other: Rect2 in [info, log_rect, _corner(screen)]:
			assert_false(hand.intersects(other), "手札の帯が %s に重なる%s" % [other, at])
		var specials := hud.specials_rect()
		assert_true(hud.specials_shown() and area.encloses(specials) and specials.end.y <= screen.y - BattleHud.BOTTOM_BAR_HEIGHT, "必殺の札の欄が出ないか、はみ出す: %s%s" % [specials, at])
		for other: Rect2 in [hand, info, log_rect, _corner(screen), hud.minimap_rect()]:
			assert_false(other.has_area() and specials.intersects(other), "必殺の札の欄が %s に重なる%s" % [other, at])

		hud.show_replay_bar(true)
		hud.replay_bar().show_foe_hand(true, false)
		hud.set_hand(true, _cards(), 20, 3)  # 盤を描き直したとき（_refresh）も、いつもの所に出す
		hud.set_specials(true, _cards().slice(0, 3), 50)
		await settle(hud)
		assert_true(hud.hand_shown() and hud.specials_shown(), "リプレイの間に、手札の帯か必殺の札の欄が出ない" + at)
		assert_eq(hud.hand_rect(), hand, "リプレイの間も、手札の帯はいつもの所" + at)
		var bar := hud.replay_bar_rect()
		assert_true(area.encloses(bar) and bar.position.y >= screen.y - BattleHud.BOTTOM_BAR_HEIGHT, "リプレイの帯が画面からはみ出すか、下の帯の外: %s%s" % [bar, at])
		for other: Rect2 in [hud.hand_rect(), specials, hud.info_rect(), log_rect, _corner(screen), hud.minimap_rect()]:
			assert_false(other.has_area() and bar.intersects(other), "リプレイの帯が %s に重なる%s" % [other, at])
		assert_false(hud.guide_overflows(), "リプレイの帯を出すと、下の帯の案内がはみ出す" + at)

		hud.show_replay_bar(false)
		hud.set_hand(true, _cards(), 20, 3)
		await settle(hud)
		assert_true(hud.hand_shown(), "リプレイを終えても、手札の帯が戻らない" + at)

		# 決着の画面の「リプレイ」は、上の段のログ・システムメニューのボタンに重ならない（決着のあとは手札の帯を出さない）。
		var summary := ResultSummary.new()
		summary.headline = "VICTORY"
		hud.result_screen().present(summary)
		hud.result_screen().set_replay(true)
		hud.result_screen().skip()
		await settle(hud)
		var again := hud.result_screen().replay_button_rect()
		assert_true(again.has_area() and area.encloses(again), "「リプレイ」が出ないか、画面からはみ出す: %s%s" % [again, at])
		for other: Rect2 in [log_rect, _corner(screen)]:
			assert_false(again.intersects(other), "「リプレイ」が %s に重なる%s" % [other, at])
		hud.free()
	root.content_scale_size = kept_size
	root.content_scale_aspect = kept_aspect
