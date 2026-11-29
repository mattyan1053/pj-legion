extends "res://tests/base_test.gd"
## ストーリーのクリアの記録（game/story.gd）: 書いて読み戻す、壊れた・古い記録を読む、話を足す前のセーブの続き、確かめ用の解放。
## 話の流れと話の対戦は tests/game/test_story.gd。

const Names := preload("res://game/names.gd")
const Story := preload("res://game/story.gd")
const SaveStore := preload("res://game/save_store.gd")
const StorySteps := preload("res://tests/support/story_steps.gd")

var _dir := ""


func _store() -> RefCounted:
	if _dir == "":
		_dir = "user://test_story_records_%d" % (Time.get_ticks_usec() + randi())
	return SaveStore.new(_dir)


## _store() で作ったディレクトリを消す（user:// に test_story_records_* を残さない）。_store() を使うテストの最後に呼ぶ。
func _cleanup() -> void:
	if _dir != "":
		_store().remove(Story.STORE_NAME)
		DirAccess.remove_absolute(_dir)


## MILITARY の物語の、id の話。
func _episode(id: StringName) -> RefCounted:
	for campaign: RefCounted in Story.campaigns():
		for episode: RefCounted in campaign.episodes:
			if episode.id == id:
				return episode
	assert_true(false, "話が無い: %s" % id)
	return null


func test_a_win_records_the_clear() -> void:
	var episode: RefCounted = Story.military().episodes[0]
	var context := preload("res://game/app_context.gd").new()
	assert_false(context.story.is_cleared(episode.id))
	Story.first_battle(episode).record_win(context)
	assert_true(context.story.is_cleared(episode.id))
	assert_eq(context.story.cleared_count(), 1)


func test_clears_are_saved_and_read_back() -> void:
	var episode: RefCounted = Story.military().episodes[0]
	var story := Story.new()
	story.store = _store()
	story.load_saved()
	assert_eq(story.cleared_count(), 0, "記録が無ければ、何もクリアしていない")
	var changes := [0]
	story.changed.connect(func() -> void: changes[0] += 1)
	story.clear(episode.id)
	story.clear(episode.id)
	assert_eq(changes[0], 1, "2 回目は何も変わらない")
	var again := Story.new()
	again.store = _store()
	again.load_saved()
	assert_true(again.is_cleared(episode.id))
	assert_eq(again.cleared_count(), 1)
	assert_eq(_store().read(Story.STORE_NAME), {"version": Story.FORMAT_VERSION, "data": {"campaigns": {"military": {"cleared": [String(episode.id)]}}}})
	_cleanup()


func test_the_chosen_squad_is_saved_with_the_clears() -> void:
	var story := Story.new()
	story.store = _store()
	story.load_saved()
	assert_eq(story.squad_id, "", "記録が無ければ、既定の編成")
	story.choose_squad("3")
	var again := Story.new()
	again.store = _store()
	again.load_saved()
	assert_eq(again.squad_id, "3", "出撃準備で選んだ部隊は、次に起動しても選ばれている")
	assert_eq(_store().read(Story.STORE_NAME)["data"], {"campaigns": {"military": {"cleared": [], "squad": "3"}}})
	again.choose_squad("")
	assert_eq(_store().read(Story.STORE_NAME)["data"], {"campaigns": {}}, "既定の編成に戻したら、書かない")
	story.load_data({"cleared": [], "squad": 4}, 1)
	assert_eq(story.squad_id, "", "形の違う部隊の記録は、既定の編成として読む")
	_cleanup()


func test_broken_or_unknown_records_do_not_stop_loading() -> void:
	var story := Story.new()
	story.load_data({"cleared": "ridge_path"}, 1)
	assert_eq(story.cleared_count(), 0)
	story.load_data({"cleared": [3, "", "future_episode", "future_episode"]}, 1)
	assert_eq(story.cleared_count(), 0)
	assert_eq(story.to_data(), {"campaigns": {"military": {"cleared": ["future_episode"]}}}, "知らない話の記録は、消さずに残す")
	story.load_data({"campaigns": {"future": {"cleared": ["far"], "squad": "2"}, "": {"cleared": ["x"]}, "military": "broken"}})
	assert_eq(story.cleared_count(), 0)
	assert_eq(story.to_data(), {"campaigns": {"future": {"cleared": ["far"], "squad": "2"}}}, "知らない物語の記録は、消さずに残す")


func test_story_starts_from_the_first_episode_not_cleared() -> void:
	var story := Story.new()
	assert_eq(story.next_episode(), Story.military().episodes[0])
	for episode in Story.military().episodes:
		story.clear(episode.id)
	assert_eq(story.next_episode(), Story.military().episodes[0], "全部クリアしたら、最初の話をもう一度")


## 2 つ目の物語の記録が無い古いセーブ（版 1 の形、版 2 で MILITARY の物語だけ）からも、2 つ目の物語を頭から遊べる。
func test_an_old_save_without_the_second_campaign_starts_it_from_the_top() -> void:
	var other: RefCounted = Story.campaigns()[1]
	for saved: Array in [[1, {"cleared": ["ridge_path"], "squad": "5"}], [2, {"campaigns": {"military": {"cleared": ["ridge_path"]}}}]]:
		var story := Story.new()
		story.load_data(saved[1], saved[0])
		assert_true(story.is_cleared(&"ridge_path"), "MILITARY の物語の記録は、そのまま読む")
		story.choose_campaign(other)
		assert_eq(story.cleared_count(), 0)
		assert_eq(story.squad_id, "")
		assert_eq(story.unlocked_kinds(), other.starting_kinds)
		assert_true(story.is_available(other.episodes[0]), "2 つ目の物語の最初の話を遊べる")
		for later: RefCounted in other.episodes.slice(1):
			assert_false(story.is_available(later), "%s: 前の話をクリアするまで遊べない" % later.id)
		assert_false(story.all_cleared())
		assert_false((story.to_data()["campaigns"] as Dictionary).has(String(other.id)), "遊んでいない物語は書かない")


func test_a_saved_squad_with_a_kind_the_campaign_cannot_hire_does_not_stop_loading() -> void:
	# パラディン（FANTASY の駒）を解放していたころに取っておいた、ストーリー用の部隊。
	var context := preload("res://game/app_context.gd").new()
	context.story.load_data({"cleared": ["ridge_path", "ridge_ambush"], "squad": "1"}, 1)
	context.decks.load_data({"next_id": 2, "decks": [{"id": "1", "name": "パラディン入り", "rules": "story", "army": "MILITARY",
			"units": [{"kind": "PALADIN", "equipment": ["IRON_SHIELD"]}, {"kind": "SNIPER", "equipment": []}]}]})
	var saved: RefCounted = context.decks.items()[0]
	assert_eq(saved.deck.rules.id, Story.military().rules_id, "部隊は読める（消さない）")
	assert_false(saved.playable(), "雇えない駒がいるので、出せない（理由つきで一覧に残る）")
	assert_true(saved.issues().size() > 0)
	var sortie := preload("res://game/sortie_screen.gd").new()
	sortie.context = context
	context.run = context.story.run_now(_episode(&"ridge_hold"))
	StorySteps.to_sortie(context.run)
	context.scene = Story.SORTIE
	var root := Node.new()
	root.add_child(sortie)
	sortie._ready()  # 木に入れずに組み立てる（root は SceneTree の外）
	assert_false(sortie.is_option_enabled("1"), "出撃準備では押せない")
	assert_eq(sortie.chosen_id(), "", "覚えていた部隊が出せなければ、既定の編成")
	root.free()
	Names.set_boss("")  # 出撃準備が入れた話の中ボスの名前を戻す（ほかのテストの文に混ざらないように）


func test_old_versus_save_files_still_load_as_versus() -> void:
	var context := preload("res://game/app_context.gd").new()
	context.decks.load_data({"next_id": 2, "decks": [{"id": "1", "name": "古い部隊", "rules": "versus", "army": "MILITARY",
			"units": [{"kind": "SNIPER", "equipment": []}]}]})
	var saved: RefCounted = context.decks.items()[0]
	assert_eq(saved.deck.rules, DeckRules.versus())
	assert_true(saved.playable())
	assert_true(context.decks.for_rules(Story.military().rules_id).is_empty())


func test_an_old_single_story_record_is_read_as_the_military_campaign() -> void:
	var story := Story.new()
	story.store = _store()
	_store().write(Story.STORE_NAME, 1, {"cleared": ["ridge_path", "ridge_ambush"], "squad": "5"})
	story.load_saved()
	story.choose_campaign(Story.military())
	assert_true(story.is_cleared(&"ridge_path") and story.is_cleared(&"ridge_ambush"), "物語が 1 つだったころの記録は、MILITARY の物語の記録")
	assert_eq(story.cleared_count(), Story.military().episodes.find(_episode(&"ridge_ambush")) + 1, "前の演習もクリアしたものとして読む")
	assert_eq(story.squad_id, "5")
	story.clear(&"ridge_hold")
	var written: Dictionary = _store().read(Story.STORE_NAME)
	assert_eq(written["version"], Story.FORMAT_VERSION)
	assert_eq(written["data"]["campaigns"]["military"]["squad"], "5", "書くときは、物語ごとの形")
	assert_true((written["data"]["campaigns"]["military"]["cleared"] as Array).has("ridge_hold"))
	_cleanup()


func test_progress_is_kept_per_campaign() -> void:
	var story := Story.new()
	var other: RefCounted = Story.campaigns()[1]
	assert_ne(other, Story.military())
	story.clear(Story.military().episodes[0].id)
	story.choose_squad("7")
	story.choose_campaign(other)
	assert_eq(story.campaign, other)
	assert_eq(story.cleared_count(), 0, "ほかの物語のクリアは数えない")
	assert_false(story.is_cleared(Story.military().episodes[0].id))
	assert_eq(story.squad_id, "", "選んだ部隊も物語ごと")
	assert_eq(story.unlocked_kinds(), other.starting_kinds)
	assert_eq(story.deck_rules().id, other.rules_id)
	assert_eq(story.deck_rules().armies(), [other.army] as Array[UnitKind.Army])
	assert_eq(story.rules_by_id(Story.military().rules_id).roster(Story.military().army).size(), Story.military().starting_kinds.size() + Story.military().episodes[0].unlock_kinds.size(),
			"取っておいた部隊は、選んでいない物語の決まりでも、その物語の進み具合で引ける")
	assert_true(story.rules_by_id(DeckRules.VERSUS) == null)
	story.run_now(Story.military().episodes[1])
	assert_eq(story.campaign, Story.military(), "話を始めると、その話の物語になる")
	assert_eq(story.squad_id, "7")


func test_a_save_from_before_the_tutorial_keeps_its_unlocks_and_its_place() -> void:
	# 演習（頭の 6 話）が入る前の記録: 本編の 1・2 話目だけをクリアしていた。
	var story := Story.new()
	story.load_data({"campaigns": {"military": {"cleared": ["ridge_path", "ridge_ambush"]}}})
	for episode: RefCounted in Story.military().episodes:
		if episode.squad_deck() != null:
			assert_true(story.is_cleared(episode.id), "%s: 先の話をクリアしていれば、前の話もクリアしたもの" % episode.id)
	assert_true(story.unlocked_kinds().has(UnitKind.Id.MEDIC), "演習で増える衛生兵を失わない")
	assert_true(story.unlocked().items.has(Equipment.Id.IRON_SHIELD), "演習で増える盾を失わない")
	assert_true(story.is_available(_episode(&"ridge_hold")), "本編の続きを遊べる")
	var fresh := Story.new()
	fresh.load_data({"campaigns": {"military": {"cleared": ["drill_first_steps"]}}})
	assert_eq(fresh.cleared_count(), 1, "クリアした話より後ろは、クリアにしない")


## 物語の途中に演習を足した（FANTASY の「分かれ道」）: 足す前の記録で、その演習より後ろの話をクリアしていた人は、
## 足した演習もクリアしたものとして読み、本編の続きをそのまま遊べる。演習の手前までの人は、足した演習から続ける。
func test_a_save_from_before_an_inserted_trial_keeps_its_place() -> void:
	var fantasy: RefCounted = Story.campaign_of_army(UnitKind.Army.FANTASY)
	var before_trial := ["trial_first_steps", "trial_fireball", "trial_ward", "trial_shadow_step", "trial_eruption"]
	var story := Story.new()
	story.load_data({"campaigns": {"fantasy": {"cleared": before_trial + ["gorge_crossing"]}}})
	story.choose_campaign(fantasy)
	assert_true(story.is_cleared(&"trial_evolution"), "後ろの話をクリアしていれば、足した演習もクリアしたもの")
	assert_true(story.is_available(Story.episode_after(_any_episode(&"gorge_crossing"))), "本編の続きを遊べる")
	assert_eq(story.cleared_count(fantasy), before_trial.size() + 2)
	var midway := Story.new()
	midway.load_data({"campaigns": {"fantasy": {"cleared": before_trial}}})
	midway.choose_campaign(fantasy)
	assert_false(midway.is_cleared(&"trial_evolution"))
	assert_eq(midway.next_episode().id, &"trial_evolution", "演習の手前までの人は、足した演習から")
	assert_false(midway.is_available(_any_episode(&"gorge_crossing")))


## 本編の間に話を足した（FANTASY の「岩山の合流」）: 足す前の記録で、それより後ろの話をクリアしていた人は、
## 足した話もクリアしたものとして読み、続きをそのまま遊べる。足した話の手前までの人は、足した話から続ける。
func test_a_save_from_before_the_inserted_rejoin_keeps_its_place() -> void:
	var fantasy: RefCounted = Story.campaign_of_army(UnitKind.Army.FANTASY)
	var trials := ["trial_first_steps", "trial_fireball", "trial_ward", "trial_shadow_step", "trial_eruption", "trial_evolution"]
	var story := Story.new()
	story.load_data({"campaigns": {"fantasy": {"cleared": trials + ["gorge_crossing", "ridge_siege"]}}})
	story.choose_campaign(fantasy)
	assert_true(story.is_cleared(&"gorge_rejoin"), "後ろの話をクリアしていれば、足した話もクリアしたもの")
	assert_true(story.is_available(_any_episode(&"barrow_vigil")), "続きを遊べる")
	assert_true(story.is_available(_any_episode(&"ridge_siege")), "クリアした後ろの話を遊び直せる")
	var midway := Story.new()
	midway.load_data({"campaigns": {"fantasy": {"cleared": trials + ["gorge_crossing"]}}})
	midway.choose_campaign(fantasy)
	assert_eq(midway.next_episode().id, &"gorge_rejoin", "足した話の手前までの人は、足した話から")
	assert_false(midway.is_available(_any_episode(&"ridge_siege")))


func _any_episode(id: StringName) -> RefCounted:
	for episode: RefCounted in Story.all_episodes():
		if episode.id == id:
			return episode
	assert_true(false, "話が無い: %s" % id)
	return null


## 確かめ用の解放（F5）: 開いている間は、どの話も遊べ、全部の解放を使える。記録には書かない。戻すと元の進み具合。
func test_opening_everything_for_checks_never_touches_the_record() -> void:
	var story := Story.new()
	story.store = _store()
	story.load_saved()
	var episodes: Array = Story.military().episodes
	story.clear(episodes[0].id)
	var saved: Dictionary = _store().read(Story.STORE_NAME)
	var real_kinds := story.unlocked_kinds().duplicate()
	story.open_all = true
	for episode: RefCounted in episodes:
		assert_true(story.is_available(episode), "開いても、%s を遊べない" % episode.title)
	var all := Story.starting(Story.military())
	for episode: RefCounted in episodes:
		all.add(episode)
	assert_eq(story.unlocked().kinds, all.kinds, "開いても、全部の駒を雇えない")
	assert_eq(story.unlocked().budget, all.budget, "開いても、コストの上限が全部の解放のぶん上がらない")
	# 開いている間に勝った話は、その起動のあいだだけクリアになる（記録は変わらない）。
	var last: RefCounted = episodes[-1]
	assert_true(story.run_now(last).size() > 0)
	story.clear(last.id)
	assert_true(story.is_cleared(last.id))
	assert_eq(_store().read(Story.STORE_NAME), saved, "開いている間のクリアを、記録に書いた")
	story.open_all = false
	assert_false(story.is_cleared(last.id), "戻しても、開いている間のクリアが残る")
	assert_false(story.is_available(episodes[2]), "戻しても、先の話が遊べる")
	assert_eq(story.unlocked_kinds(), real_kinds, "戻しても、解放が残る")
	# 開いて始めた先の話（上の run_now）に、戻してから勝っても、記録に書かない（一本道の読み方で、前の話が全部クリアになるので）。
	story.clear(last.id)
	assert_false(story.is_cleared(last.id), "戻してから勝った先の話を、クリアにした")
	assert_eq(_store().read(Story.STORE_NAME), saved, "戻してから勝った先の話を、記録に書いた")
	story.clear(episodes[1].id)
	assert_true(story.is_cleared(episodes[1].id), "記録どおりに遊べる次の話は、クリアを書く")
	# 別のスロット（最後の話の 1 つ前までクリアした記録）を読めば、そこでは最後の話に勝てばクリアを書く（開いて始めたことを持ち越さない）。
	var further := {"campaigns": {String(Story.military().id): {"cleared": [String(episodes[-2].id)], "squad": ""}}}
	story.load_data(further)
	assert_true(story.is_available(last), "読んだスロットで、最後の話が遊べない")
	story.clear(last.id)
	assert_true(story.is_cleared(last.id), "前のスロットで開いて始めた話を、別のスロットで勝ってもクリアにしない")
	_cleanup()


## 選択肢で選んだ答えは、物語ごとに覚えて、書いて読み戻せる（版 3 の欄 answers）。版 2 の記録は、答えが無いだけ。
func test_answers_are_kept_per_campaign_and_read_back() -> void:
	var story := Story.new()
	story.store = _store()
	story.choose_campaign(Story.military())
	assert_eq(story.answer_of(&"greeting"), "", "まだ選んでいない")
	story.choose_answer(&"greeting", &"warm")
	story.choose_answer(&"greeting", &"cool")
	story.choose_campaign(Story.campaigns()[1])
	assert_eq(story.answer_of(&"greeting"), "", "ほかの物語の答えは見えない")
	var written: Dictionary = _store().read(Story.STORE_NAME)
	assert_eq(written["version"], Story.FORMAT_VERSION)
	assert_eq(written["data"]["campaigns"]["military"]["answers"], {"greeting": "cool"})
	var again := Story.new()
	again.store = _store()
	again.load_saved()
	again.choose_campaign(Story.military())
	assert_eq(again.answer_of(&"greeting"), "cool")
	again.load_data({"campaigns": {"military": {"cleared": ["ridge_path"], "answers": {"a": 3, "": "x", "ok": "yes"}}}}, 2)
	assert_eq([again.answer_of(&"a"), again.answer_of(&"ok")], ["", "yes"], "形の違う答えは読み飛ばす")


## 読み物の続き（docs/save-slots.md の「保存する所」）: 話の会話の場面を始めると覚えて書き、その話をまた始めると、その場面から始まる。
## 話を読み終えたら消す。書いて読み戻せる。
func test_the_reading_bookmark_resumes_the_episode_at_that_scene() -> void:
	var episode: RefCounted = Story.military().episodes[0]
	var story := Story.new()
	story.store = _store()
	story.load_saved()
	story.choose_campaign(Story.military())
	var run: RefCounted = story.run_now(episode)
	assert_eq(run.index, 0, "続きが無ければ、話の頭から")
	# 流れの 2 つ目の会話の場面まで進めて、アプリと同じく場面を始めたと伝える。
	var talks := 0
	while not run.is_done():
		if run.scene() == Story.TALK:
			talks += 1
			if talks == 2:
				break
		run.advance()
	var at: int = run.index
	var scene: int = run.data().scene_index
	assert_true(scene > 0 and story.enter_scene(run.scene(), run.data()), "話の会話の場面を始めたら、覚える")
	var part: String = run.data().scene_part
	assert_eq(story.reading(), {"episode": String(episode.id), "scene": scene, "part": part}, "場面の番号と名前を覚える")
	assert_false(story.enter_scene(Story.SORTIE, {}), "会話でない場面は覚えない")
	var again := Story.new()
	again.store = _store()
	again.load_saved()
	again.choose_campaign(Story.military())
	assert_eq(again.reading(), {"episode": String(episode.id), "scene": scene, "part": part}, "書いて読み戻せる")
	var resumed: RefCounted = again.run_now(episode)
	assert_eq([resumed.index, resumed.data().scene_index], [at, scene], "その場面から始まる")
	resumed.back()
	assert_eq(resumed.index, at, "前の場面（1 度だけの読み物）へは戻らない")
	assert_eq(again.run_now(Story.military().episodes[1]).index, 0, "ほかの話は、頭から")
	# 出撃準備のあと・対戦の前の場面なら、出撃準備から通し（部隊と初期位置を決め直す）、そのあとは続きの場面へ。
	var sortie_run: RefCounted = again.run_now(episode)
	while sortie_run.scene() != Story.SORTIE:
		sortie_run.advance()
	var before_battle: RefCounted = null
	var sortie_at: int = sortie_run.index
	while sortie_run.scene() != Story.BATTLE:
		if sortie_run.scene() == Story.TALK:
			before_battle = sortie_run.data()
		sortie_run.advance()
	assert_true(before_battle != null, "第 1 話は、出撃準備のあとに会話がある")
	again.mark_reading(episode.id, before_battle.scene_index, before_battle.scene_part)
	var through: RefCounted = again.run_now(episode)
	assert_eq([through.index, through.scene()], [sortie_at, Story.SORTIE], "出撃準備から通す")
	through.advance()
	assert_true(through.scene() == Story.TALK and through.data().scene_index == before_battle.scene_index, "出撃準備のあとは、続きの場面へ（間の場面は飛ばす）")
	# 確かめ用に開いている間は、ふだんの続きを消さない。
	again.open_all = true
	again.clear_reading()
	assert_false(again.reading().is_empty(), "確かめ用に開いている間は、続きを消さない")
	again.open_all = false
	again.clear_reading()
	assert_eq(again.reading(), {}, "読み終えたら消す")
	_cleanup()


## しおりと話のファイルの書き直し: 話の本物のファイルの頭に場面を 1 つ足して読み直すと、場面の番号は 1 つずれる。
## しおりは名前で同じ場面を探して、そこから始める（番号だけなら、ずれた別の場面から始まる）。その場面を消した話なら、頭から。
## 名前の無い古いしおり（場面の名前を覚える前の作り）は、番号だけで決める。
func test_the_reading_bookmark_follows_its_scene_when_the_episode_file_is_rewritten() -> void:
	var Episode: GDScript = load("res://game/episode.gd")
	var episode: RefCounted = _episode(&"barrow_knight")
	var story := Story.new()
	story.store = _store()
	story.load_saved()
	story.choose_campaign(Story.military())
	# 対戦のあとの会話（[talk 留めていた者]）まで進めて、アプリと同じく場面を始めたと伝える。
	var run: RefCounted = story.run_now(episode)
	while not (run.scene() == Story.TALK and run.data().scene_part == "talk 留めていた者"):
		run.advance()
	assert_true(story.enter_scene(run.scene(), run.data()))
	var bookmark: Dictionary = story.reading().duplicate()
	# 話のファイルを書き直す: 頭（出撃準備の前）に会話の場面を 1 つ足す。
	var text := FileAccess.get_file_as_string(episode.path)
	assert_true(text.contains("\n[sortie]\n"), "墓守の話は、出撃準備から始まる")
	var moved: RefCounted = Episode.parse(text.replace("\n[sortie]\n", "\n[talk 朝]\nmusic = talk_calm\nハーデン: 朝だ。\n\n[sortie]\n"), episode.path)
	assert_eq(moved.id, episode.id, "同じ話")
	var moved_run: RefCounted = Story.run_of(moved, null)
	var moved_at := -1
	for step: int in moved_run.size():
		var data: Variant = moved_run.data_at(step)
		if data is Story.TalkScene and data.scene_part == "talk 留めていた者":
			moved_at = step
			assert_eq(data.scene_index, bookmark["scene"] + 1, "場面を足すと、番号は 1 つずれる")
	assert_true(story.resume_reading(moved_run, moved), "続きから始める")
	assert_eq([moved_run.index, moved_run.data().scene_part], [moved_at, "talk 留めていた者"], "ずれた先の、同じ名前の場面から始まる")
	# 番号だけのしおり（名前の無い古いしおり）なら、ずれた別の場面から始まる（前の作りのふるまい。名前を覚える理由）。
	story.mark_reading(episode.id, bookmark["scene"])
	var by_number: RefCounted = Story.run_of(moved, null)
	story.resume_reading(by_number, moved)
	assert_ne(by_number.data().scene_part, "talk 留めていた者", "番号だけなら、別の場面")
	# その場面が無くなった話: 同じ名前の場面が無ければ、頭から。
	story.mark_reading(episode.id, bookmark["scene"], "talk 消えた場面")
	var gone: RefCounted = Story.run_of(moved, null)
	assert_false(story.resume_reading(gone, moved), "同じ名前の場面が無ければ、続きから始めない")
	assert_eq(gone.index, 0, "話の頭から")
	# 出撃準備のあと・対戦の前の場面（[talk 墓守]）は、ずれても出撃準備から通す。
	var before_battle := -1
	var sortie_at := -1
	for step: int in moved_run.size():
		if moved_run.scene_at(step) == Story.SORTIE:
			sortie_at = step
		elif moved_run.data_at(step) is Story.TalkScene and moved_run.data_at(step).scene_part == "talk 墓守":
			before_battle = step
	story.mark_reading(episode.id, 1, "talk 墓守")
	var through: RefCounted = Story.run_of(moved, null)
	assert_true(story.resume_reading(through, moved))
	assert_eq([through.index, through.scene()], [sortie_at, Story.SORTIE], "出撃準備から通す")
	through.advance()
	assert_eq(through.index, before_battle, "出撃準備のあとは、同じ名前の場面へ")
	# 話を書き直していなければ、名前の無いしおりも、前と同じ番号の場面から。
	story.mark_reading(episode.id, bookmark["scene"])
	assert_eq(story.run_now(episode).data().scene_part, "talk 留めていた者", "名前の無いしおりは、番号の場面から")
	_cleanup()


## 場面の名前を覚える前の作りのセーブ（版 5、しおりに名前が無い）と、しおりの欄の無い古い版（4）を読む。
func test_old_saves_read_the_reading_bookmark_without_a_scene_name() -> void:
	var story := Story.new()
	story.load_data({"campaigns": {"military": {"cleared": [], "reading": {"episode": "ridge_path", "scene": 3}}}}, 5)
	story.choose_campaign(Story.military())
	assert_eq(story.reading(), {"episode": "ridge_path", "scene": 3}, "名前の無いしおりは、番号だけ")
	story.load_data({"campaigns": {"military": {"cleared": [], "reading": {"episode": "ridge_path", "scene": 3, "part": "after"}}}}, 5)
	assert_eq(story.reading(), {"episode": "ridge_path", "scene": 3, "part": "after"}, "名前のあるしおり")
	story.load_data({"campaigns": {"military": {"cleared": [], "reading": {"episode": "ridge_path", "scene": 3, "part": 7}}}}, 5)
	assert_eq(story.reading(), {"episode": "ridge_path", "scene": 3}, "形の悪い名前は読み捨てる")
	story.load_data({"campaigns": {"military": {"cleared": ["ridge_path"]}}}, 4)
	assert_eq(story.reading(), {}, "しおりの欄の無い古い版は、しおり無し")
