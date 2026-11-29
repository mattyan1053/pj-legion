extends RefCounted
## 流れが、寄り道の部隊編成の場面（deck_screen.gd）へ渡すもの: 話の一覧・物語選択（story.gd の deck_run）、出撃準備（sortie_choice.gd）、
## 対戦設定・マップ選択（match_choice.gd の deck_run）から開く。会話の場面へ渡す talk_scene.gd と同じ形（鍵で読む辞書にしない）。

## 組む部隊の決まりの名前（DeckRules の id。対戦用か、物語のストーリー用）。
var rules := DeckRules.VERSUS
## 「戻る」のボタンの文字の鍵（game/text/）。
var back_label := "common.back"
## 対戦用の寄り道で、組む部隊の側（対戦設定のどちらの部隊か）。
var side := Unit.Side.PLAYER1
## 曲（空なら場面の表の曲。出撃準備から開いたときは、出撃準備の曲を続ける。scene_flow.gd の music_for）。
var track := &""


static func make(of_rules: StringName, label: String, of_side := Unit.Side.PLAYER1, of_track := &"") -> RefCounted:
	var detour: RefCounted = load("res://game/deck_detour.gd").new()
	detour.rules = of_rules
	detour.back_label = label
	detour.side = of_side
	detour.track = of_track
	return detour


## 鳴らす曲（アプリが聞く。scene_flow.gd の music_for）。
func music() -> StringName:
	return track
