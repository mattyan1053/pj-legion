extends RefCounted
## 話の流れ（story.gd の run_of）が出撃準備の場面（sortie_screen.gd）へ渡すもの。会話の場面へ渡す talk_scene.gd と同じ形（鍵で読む辞書にしない）。

## 話（episode.gd）と、その対戦（story_battle.gd。出撃準備で人の部隊と初期位置を選び直す）。
var episode: RefCounted
var battle: RefCounted
## 曲（空なら場面の表の曲。直前の会話の場面の曲を続ける。scene_flow.gd の music_for）。
var track := &""


static func make(of_episode: RefCounted, of_battle: RefCounted, of_track := &"") -> RefCounted:
	var scene: RefCounted = load("res://game/sortie_scene.gd").new()
	scene.episode = of_episode
	scene.battle = of_battle
	scene.track = of_track
	return scene


## 鳴らす曲（アプリが聞く。scene_flow.gd の music_for）。
func music() -> StringName:
	return track
