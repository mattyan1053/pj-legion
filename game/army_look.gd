extends RefCounted
## 軍で決まる見た目の表（ルールの値は rules/armies.gd。名前は文の表の army.<鍵>）。
## 軍の色・紋・空の色・物語の景色の構えを、ここ 1 か所から読む（docs/unit-roster.md の「軍を足すとき」）。
##
## 表の欄:
## - color: 国の色（物語のカードの帯と紋、軍略の札・印・線、部隊編成の軍の名前）
## - crest: 紋の形（game/crest.gd が描く。gear = 歯車と山形、crystal = 結晶の菱形と星）
## - sky: 物語の景色で、空をこの色へ寄せる（game/title_backdrop.gd）
## - view: 物語の景色の構え（game/title_backdrop.gd の VIEWS の鍵。その国の側の空へ向く）
## - battles: 対戦モードで、この軍の人が遊ぶときの対戦の曲（sound_catalog.gd の MUSIC の名前。マップの並びで順に回す。docs/sound.md の「対戦モードの曲」）。
##   軍の物語の主題から選ぶ（連邦はヴィヴァルディ、騎士領は古典派）
## - climax: 同じく終盤の曲（battles に無い、同じ軍の物語の主題。最終章だけの曲は使わない）
## - after_result: 同じく決着の曲のあとの曲（軍の物語の日常の会話の曲）

const Palette := preload("res://game/ui_palette.gd")

const _BUILT_IN := {
	UnitKind.Army.MILITARY: {
		"color": Palette.NATION_MILITARY,
		"crest": &"gear",
		"sky": Color(0.80, 0.50, 0.28),
		"view": &"berg_map",
		"battles": [&"battle_drill", &"battle_yelda", &"battle_celis"],
		"climax": &"battle_warden",
		"after_result": &"talk_berk_day",
	},
	UnitKind.Army.FANTASY: {
		"color": Palette.NATION_FANTASY,
		"crest": &"crystal",
		"sky": Color(0.50, 0.36, 0.86),
		"view": &"ruel_map",
		"battles": [&"battle_trial", &"battle_scouts"],
		"climax": &"battle_wald",
		"after_result": &"talk_ruel_day",
	},
}

## いまの表（テストが仮の軍を足すときだけ替わる。add_for_test）。
static var _table: Dictionary = _BUILT_IN


## 表にある軍か。
static func has(army: int) -> bool:
	return _table.has(army)


## 国の色。表に無い軍（軍なしも）は、表の最初の軍の色。
static func color(army: int) -> Color:
	return _row(army).get("color", (_table.values()[0] as Dictionary)["color"])


## 紋の形。表に無い軍は、表の最初の軍の紋。
static func crest(army: int) -> StringName:
	return _row(army).get("crest", (_table.values()[0] as Dictionary)["crest"])


## 空を寄せる色。表に無い軍なら透明（寄せない）。
static func sky(army: int) -> Color:
	return _row(army).get("sky", Color(0, 0, 0, 0))


## 物語の景色の構え。表に無い軍は、表の最初の軍の構え。
static func view(army: int) -> StringName:
	return _row(army).get("view", (_table.values()[0] as Dictionary)["view"])


## 対戦モードの対戦の曲の組（表に無い軍は空。呼ぶ側が盤の見た目の曲にする）。
static func battles(army: int) -> Array:
	return _row(army).get("battles", [])


## 対戦モードの終盤の曲（表に無い軍は空）。
static func climax(army: int) -> StringName:
	return _row(army).get("climax", &"")


## 対戦モードの決着のあとの曲（表に無い軍は空）。
static func after_result(army: int) -> StringName:
	return _row(army).get("after_result", &"")


static func _row(army: int) -> Dictionary:
	return _table.get(army, {})


# ---- テストだけが使う ----


## 仮の軍 army の見た目を、表の終わりに足す（tests/rules/test_armies.gd と組で使う）。reset_for_test で戻す。
static func add_for_test(army: int, row: Dictionary) -> void:
	var table := _table.duplicate()
	table[army] = row
	_table = table


static func reset_for_test() -> void:
	_table = _BUILT_IN
