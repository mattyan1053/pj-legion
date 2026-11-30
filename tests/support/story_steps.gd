extends RefCounted
## テスト用に、話の流れ（Story.run_of / run_now の流れ）を、場面の種類や名前の所まで進める。
##
## 話のファイルは書き足される（場面が増える・並びが変わる）。テストは「何番目の場面」を決め打ちせず、ここで場面を引く。
##
##   const StorySteps := preload("res://tests/support/story_steps.gd")
##   StorySteps.to_sortie(run)              # 出撃準備まで（出撃準備より前に、カットシーンや会話のある話）
##   StorySteps.to_talk(run, "talk 夕餉")    # 名前（話のファイルの節の見出し）で引く会話の場面まで
##   StorySteps.to_last(run)                # 最後の場面まで

const TalkScene := preload("res://game/talk_scene.gd")


## 流れを、場面 scene（Story.SORTIE・&"battle" など）まで進める。いまがそうなら進めない。無ければ最後の場面で止まり、false。
static func to_scene(run: RefCounted, scene: StringName) -> bool:
	while run.scene() != scene:
		if run.index >= run.size() - 1:
			return false
		run.advance()
	return true


## 出撃準備まで進める（無ければ false）。
static func to_sortie(run: RefCounted) -> bool:
	return to_scene(run, &"sortie")


## 会話の場面で、節の見出しが part（"talk 夕餉"・"cut 森の道" など）のものまで進める（無ければ false）。
static func to_talk(run: RefCounted, part: String) -> bool:
	return to_talk_where(run, func(talk: TalkScene) -> bool: return talk.scene_part == part)


## 会話の場面で、found（TalkScene -> bool）に合うものまで進める。いまの場面が合えば進めない（無ければ false）。
static func to_talk_where(run: RefCounted, found: Callable) -> bool:
	while not (run.data() is TalkScene and found.call(run.data())):
		if run.index >= run.size() - 1:
			return false
		run.advance()
	return true


## 最後の場面まで進める（場面の節で書いた話は、場面の数が話ごとに違う）。
static func to_last(run: RefCounted) -> void:
	while run.index < run.size() - 1:
		run.advance()
