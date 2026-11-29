extends RefCounted
## 会話の話し手の名前の札の色の決まり。会話の場面（talk_screen.gd）・会話のログ（talk_log.gd）・対戦の中の台詞（battle_talk.gd）が、ここだけを見る。
## 陣営の色は battle_screen.gd の TEAM_COLORS と同じ（0 = 人の軍、1 = 敵の軍）。2 = 知らせ（talk_scene.gd の NOTICE_SIDE）。

const Palette := preload("res://game/ui_palette.gd")
const TalkScene := preload("res://game/talk_scene.gd")

const TEAMS: Array[Color] = [Palette.TEAM_BLUE, Palette.TEAM_RED, Palette.TEXT_OFF]


## 話し手の陣営 side の色（範囲の外は端に寄せる）。
static func team(side: int) -> Color:
	return TEAMS[clampi(side, 0, TEAMS.size() - 1)]


## 名前の札の飾り style を、陣営 side の色にする。知らせ（gold_notice のとき）は、陣営の色ではなく金: 選ばれている地の札と、金の縁。
static func paint_plate(style: StyleBoxFlat, side: int, gold_notice := true) -> void:
	if gold_notice and side >= TalkScene.NOTICE_SIDE:
		style.bg_color = Palette.CHOSEN
		style.border_color = Palette.BORDER_BRIGHT
		return
	style.bg_color = team(side).darkened(0.15)
	style.border_color = team(side).lightened(0.35)


## 文の枠の縁の色: 枠の縁の色 border を、陣営 side の色へ寄せたもの。
static func box_border(border: Color, side: int) -> Color:
	return border.lerp(team(side).lightened(0.2), 0.85)
