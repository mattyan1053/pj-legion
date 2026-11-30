extends "res://tests/base_test.gd"
## ストーリーのどの話も、人の側に勝ち目がある（人の側も CPU に持たせて回す。docs/story.md の「敵の強さ」）。
## 勝率は手元で tools/cpu_matches.gd -- --episode で測る（docs/cpu-ai.md の「ストーリーの話」）。ここでは、
## CPU や話の敵を変えたあとに、人の側が 1 度も勝てなくなった話（0%）があれば落とす。
## 魔力解放（演習）は、CPU の危険の読みを変えた #527 から人の側が負け続けていたのに、気づけなかった。
## CPU が考えるところが遅いので、長い検査（`test_long_`）に置く。

const CpuMatch := preload("res://tools/cpu_match.gd")
const Story := preload("res://game/story.gd")
const StoryBattle := preload("res://game/story_battle.gd")
const Episode := preload("res://game/episode.gd")
const Campaign := preload("res://game/campaign.gd")

## 部隊を自分で選ぶ話で回す局の種（局ごとに部隊を変える。tools/cpu_matches.gd の --squads=random と同じ部隊）。
## 人の側が勝った局で、その話は止める。どの話も、人の側の勝率は 70% を超える（めやす）ので、ほとんど 1 局で済む。
const SEEDS: Array[int] = [1, 2, 3, 4]
## ターンの上限（集計の道具の既定と同じ）。上限まで決着しなければ、勝てなかった局に数える。
const MAX_TURNS := 60


## 演習（部隊が決まっている話）は、盤に乱数が無く、どの種でも同じ 1 局。その 1 局を人の側が勝つ。
func test_long_cpu_wins_every_drill_with_its_given_squad() -> void:
	var drills := 0
	for episode: RefCounted in Story.all_episodes():
		if not episode.has_squad():
			continue
		drills += 1
		var outcome := _play(Story.first_battle(episode), 1)
		assert_eq(outcome.winner, Unit.Side.PLAYER1, "%s: 人の側が勝てない（%s、%d ターン）" % [episode.id, outcome.ending, outcome.turns])
	assert_true(drills > 0, "演習が 1 つも無い")


## 部隊を自分で選ぶ話は、局ごとに部隊を変えて、決まった種のどれかで人の側が勝つ。
## 物語で 2 つのテストに分けてある（MILITARY の物語と、ほかの物語。どちらも 1 分半ほど）。長い検査が、別々のプロセスで並べて回す。
func test_long_cpu_wins_every_story_battle_military() -> void:
	_assert_story_battles_won(func(campaign: Campaign) -> bool: return campaign == Story.military())


func test_long_cpu_wins_every_story_battle_other_stories() -> void:
	_assert_story_battles_won(func(campaign: Campaign) -> bool: return campaign != Story.military())


func _assert_story_battles_won(picks: Callable) -> void:
	var tool := load("res://tools/cpu_matches.gd")
	var battles := 0
	for campaign: Campaign in Story.campaigns():
		if not picks.call(campaign):
			continue
		for episode: Episode in campaign.episodes:
			if episode.has_squad():
				continue
			battles += 1
			var endings: Array[String] = []
			for squad_seed in SEEDS:
				var outcome := _play(StoryBattle.new(episode, tool._random_squad(episode, squad_seed)), squad_seed)
				if outcome.winner == Unit.Side.PLAYER1:
					endings.clear()
					break
				endings.append("%s %d ターン" % [outcome.ending, outcome.turns])
			assert_true(endings.is_empty(), "%s: 種 %s で人の側が 1 度も勝てない（%s）" % [episode.id, str(SEEDS), ", ".join(endings)])
	assert_true(battles > 0, "部隊を選ぶ話が 1 つも無い")


func _play(story_battle: StoryBattle, battle_seed: int) -> CpuMatch.Outcome:
	var setup := story_battle.make_setup(battle_seed)
	for side: Unit.Side in [Unit.Side.PLAYER1, Unit.Side.PLAYER2]:
		setup.controllers[side] = MatchSetup.Controller.CPU
	return CpuMatch.play(setup.create_battle(), MAX_TURNS)
