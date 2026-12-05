extends "res://tests/base_test.gd"
## 話のファイルの増援の節「[join 名前]」（docs/story.md の「増援」）: 読めること、書き損じを行の番号つきで弾くこと、
## 戦いの定義と途中の台詞へ届くこと、出撃準備の額。

const Episode := preload("res://game/episode.gd")
const StoryBattle := preload("res://game/story_battle.gd")
const BattleCues := preload("res://game/battle_cues.gd")
const Data := preload("res://tests/game/test_episode_data.gd")

const JOIN := """
[join 先駆け]
side = ally
when = turn 3
unit = shield_trooper + iron_shield
unit = sniper, level 2
cell = 1,21  2,20
say = 隊長: 間に合ったか
"""


func _probe(join := JOIN) -> String:
	return Data.PROBE + join


func test_a_join_reads_and_reaches_the_battle() -> void:
	var episode: Episode = Episode.parse(_probe())
	assert_eq(episode.problems, PackedStringArray())
	assert_eq(episode.joins.size(), 1)
	var join: Episode.JoinGroup = episode.joins[0]
	assert_eq(join.name, "先駆け")
	assert_eq(join.side, 0)
	assert_eq(join.trigger, Moment.Kind.TURN)
	assert_eq(join.value, 3)
	assert_eq(join.cells, [Vector2i(1, 21), Vector2i(2, 20)] as Array[Vector2i])
	assert_false(join.acted)
	assert_eq(join.says.size(), 1)
	assert_eq(join.members.size(), 2)
	assert_eq(join.members[0].kind, UnitKind.Id.SHIELD_TROOPER)
	assert_eq(join.members[0].items, [Equipment.Id.IRON_SHIELD] as Array[Equipment.Id])
	assert_eq(join.members[1].level, 2)
	assert_eq(join.members[1].size, 1)
	assert_eq(join.members[1].shift(), [-1, 1])
	var groups := StoryBattle.scenario_of(episode).reinforcements
	assert_eq(groups.size(), 1)
	assert_eq(groups[0].side, Unit.Side.PLAYER1)
	assert_eq(groups[0].units.size(), 2)
	assert_eq(groups[0].units[0]["equipment"], [Equipment.Id.IRON_SHIELD])
	assert_eq(groups[0].units[1]["level"], 2)
	var battle := StoryBattle.new(episode, MatchSetup.default_deck(UnitKind.Army.MILITARY)).make_setup(1).create_battle()
	assert_eq(battle.reinforcements.size(), 1)


func test_other_triggers_and_flags_read() -> void:
	var text := _probe(JOIN.replace("side = ally", "side = enemy").replace("when = turn 3", "when = fallen ally\nacted = yes\nhidden = yes")
		.replace("unit = shield_trooper + iron_shield", "unit = paladin").replace("unit = sniper, level 2", "unit = priest"))
	var episode: Episode = Episode.parse(text)
	assert_eq(episode.problems, PackedStringArray())
	var join: Episode.JoinGroup = episode.joins[0]
	assert_eq(join.side, 1)
	assert_eq(join.trigger, Moment.Kind.FALLEN)
	assert_eq(join.value, 0)
	assert_true(join.acted)
	assert_true(join.hidden)
	var king: Episode = Episode.parse(_probe(JOIN.replace("when = turn 3", "when = king_half enemy")))
	assert_eq(king.joins[0].trigger, Moment.Kind.KING_HALF)
	assert_eq(king.joins[0].value, 1)


func test_join_lines_become_cues_after_the_written_ones() -> void:
	var episode: Episode = Episode.parse(_probe())
	var source := StoryBattle.new(episode, MatchSetup.default_deck(UnitKind.Army.MILITARY))
	var cues: RefCounted = source.talk_cues()
	var battle := source.make_setup(1).create_battle()
	var unit := battle.units[1]
	var joined: Array[BattleEvent] = [UnitJoinedEvent.new(unit, 0, unit.cell)]
	var lines: Array = cues.on_events(battle, joined)
	assert_eq(lines.size(), 1)
	assert_eq(lines[0].text, "間に合ったか")
	assert_true(cues.on_events(battle, joined).is_empty(), "1 度だけ")
	var other: Array[BattleEvent] = [UnitJoinedEvent.new(unit, 1, unit.cell)]
	assert_true(BattleCues.new(cues._cues, [], []).on_events(battle, other).is_empty(), "ほかの組では出ない")


## わざと壊した [join] を、正しい行で弾く。
func test_broken_joins_are_caught_on_their_line() -> void:
	var cases := {
		"陣営": ["side = ally", "side = friend"],
		"きっかけ": ["when = turn 3", "when = turn_end 3"],
		"きっかけの陣営": ["when = turn 3", "when = fallen 1"],
		"味方はターン 2 から": ["when = turn 3", "when = turn 1"],
		"知らない駒": ["unit = sniper, level 2", "unit = snipper"],
		"マスの数": ["cell = 1,21  2,20", "cell = 1,21"],
		"置けないマス": ["cell = 1,21  2,20", "cell = 0,21  2,20"],
		"重なるマス": ["cell = 1,21  2,20", "cell = 1,21  1,21"],
		"知らない話し手": ["say = 隊長: 間に合ったか", "say = 団長: 間に合ったか"],
		"長い台詞": ["say = 隊長: 間に合ったか", "say = 隊長: " + "あ".repeat(Episode.CUE_MAX_CHARS + 1)],
		"地の文": ["say = 隊長: 間に合ったか", "say = > 土煙が上がった"],
		"台詞が多い": ["say = 隊長: 間に合ったか", "say = 隊長: 一\nsay = 隊長: 二\nsay = 隊長: 三"],
		"味方を伏せる": ["say = 隊長: 間に合ったか", "say = 隊長: 間に合ったか\nhidden = yes"],
		"yes でない": ["say = 隊長: 間に合ったか", "say = 隊長: 間に合ったか\nacted = no"],
		"知らないキー": ["say = 隊長: 間に合ったか", "say = 隊長: 間に合ったか\nwhere = 1,1"],
	}
	for name: String in cases:
		var case: Array = cases[name]
		var join := JOIN.replace(case[0], case[1])
		assert_ne(join, JOIN, "見本に「%s」が無い: %s" % [case[0], name])
		var text := _probe(join)
		var lines := text.split("\n")
		var wanted := lines.find(case[1].split("\n")[0]) + 1
		if name in ["味方を伏せる", "yes でない", "知らないキー"]:
			wanted = lines.find(case[1].split("\n")[1]) + 1
		var problems: PackedStringArray = Episode.parse(text).problems
		var on_line := Array(problems).any(func(problem: String) -> bool: return problem.begins_with("probe.txt:%d:" % wanted))
		assert_true(on_line, "%s: %d 行目で弾かない: %s" % [name, wanted, problems])
	var missing: PackedStringArray = Episode.parse(_probe(JOIN.replace("when = turn 3\n", ""))).problems
	assert_false(missing.is_empty(), "when の無い組を弾かない")
	var many := _probe(JOIN + JOIN.replace("先駆け", "二") + JOIN.replace("先駆け", "三") + JOIN.replace("先駆け", "四"))
	assert_false(Episode.parse(many).problems.is_empty(), "%d 組より多い増援を弾かない" % Episode.JOINS_MAX)


## 加わったときの台詞も、話の全部の行に入る（主人公の名前が入る）。
func test_join_lines_are_among_all_lines() -> void:
	var episode: Episode = Episode.parse(_probe())
	var say: RefCounted = episode.joins[0].says[0]
	assert_true(episode.all_lines().has(say))
	episode.set_hero("レオ")
	assert_eq(say.hero, "レオ")


## 番外「迎えを待つ谷」の水場の主: 2x2 の殻蟹が、ターン 4 の敵の番の始めに、占めるマスごと盤に加わる（大きい魔物の増援。docs/big-monsters.md）。
func test_the_big_crab_joins_whole_in_the_vale() -> void:
	var Story := preload("res://game/story.gd")
	var episode: Episode = null
	for each: Episode in Story.all_episodes():
		if each.id == &"patrol_shells":
			episode = each
	assert_true(episode != null)
	var battle := Story.first_battle(episode).make_setup(1).create_battle()
	var groups := battle.reinforcements.filter(func(group: Reinforcement) -> bool: return group.side == Unit.Side.PLAYER2)
	assert_eq(groups.size(), 1)
	assert_eq(groups[0].units[0]["size"], 2)
	assert_eq(episode.joins[0].members[0].size, 2, "出撃準備と道具が読む欄にも大きさが入る")
	battle.turn = groups[0].value
	var events := Reinforcement.start_phase(battle, Unit.Side.PLAYER2)
	var joined := events.filter(func(event: BattleEvent) -> bool: return event is UnitJoinedEvent)
	assert_eq(joined.size(), 1)
	assert_eq(joined[0].size, 2)
	var crab := battle.unit_by_id(joined[0].unit_id)
	assert_eq(crab.kind, UnitKind.Id.CRAB)
	for cell: Vector2i in crab.cells():
		assert_eq(battle.unit_at(cell), crab)
	assert_true(Movement.reachable(battle, crab).size() > 1, "加わったマスから動ける")


## 味方の増援は、1 マスのまま変身でき（shift）、手負いで加われる（hp）。大きくなる変身と、人の部隊の手負いは弾く。
func test_an_ally_join_can_shift_and_come_wounded() -> void:
	var episode: Episode = Episode.parse(_probe(JOIN.replace("unit = sniper, level 2", "unit = sniper, shift wolf, hp 30")))
	assert_eq(episode.problems, PackedStringArray())
	var member: Episode.JoinGroup.Member = episode.joins[0].members[1]
	assert_eq(member.shift(), [UnitKind.Id.WOLF, 1])
	assert_eq(member.hp_percent, 30)
	assert_eq(episode.joins[0].members[0].hp_percent, 100, "書かなければ満ちたまま")
	assert_eq(StoryBattle.scenario_of(episode).reinforcements[0].units[1]["hp_percent"], 30)
	var grown: Episode = Episode.parse(_probe(JOIN.replace("unit = sniper, level 2", "unit = sniper, shift dragon 2")))
	assert_eq(grown.problems.size(), 1, "味方の増援は大きくならない: %s" % grown.problems)
	var bad_hp: Episode = Episode.parse(_probe(JOIN.replace("unit = sniper, level 2", "unit = sniper, hp 100")))
	assert_eq(bad_hp.problems.size(), 1, "hp は 1 から 99: %s" % bad_hp.problems)
	var deck: Episode = Episode.parse(Data.PROBE.replace("unit = priest", "unit = priest, hp 50"))
	assert_eq(deck.problems.size(), 1, "部隊の兵は手負いにできない: %s" % deck.problems)
