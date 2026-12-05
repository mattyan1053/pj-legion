extends "res://tests/base_test.gd"
## 番外の物語（物語のファイルの side_of）と、開く条件（after）。docs/story.md の「番外の物語」。

const Story := preload("res://game/story.gd")
const Campaign := preload("res://game/campaign.gd")
const SaveStore := preload("res://game/save_store.gd")

var _dir := ""


## 開く条件のある物語の試し: 本編 of の話を 1 つ借りて、遊べる形にする（話の中身は見ない）。
func _side(of: Campaign) -> Campaign:
	var side: Campaign = Campaign.new()
	side.id = &"side_probe"
	side.side_of = of.id
	side.after = of.id
	side.army = of.army
	side.episodes.append(of.episodes[0])
	return side


func test_a_side_story_opens_when_its_main_story_is_cleared() -> void:
	var fantasy := Story.campaign_by_id(&"fantasy")
	var side := _side(fantasy)
	var context := preload("res://game/app_context.gd").new()
	assert_false(context.story.is_open(side), "本編をクリアする前は選べない")
	context.story.choose_campaign(fantasy)
	for episode: RefCounted in fantasy.episodes.slice(0, fantasy.episodes.size() - 1):
		context.story.clear(episode.id)
	assert_false(context.story.is_open(side), "最後の話の前は、まだ選べない")
	context.story.clear(fantasy.episodes[-1].id)
	assert_true(context.story.is_open(side), "本編の話を全部クリアしたら選べる")
	assert_true(context.story.is_open(fantasy) and context.story.is_open(Story.military()), "開く条件の無い物語は、最初から選べる")


func test_open_all_opens_locked_side_stories() -> void:
	var side := _side(Story.campaign_by_id(&"fantasy"))
	var context := preload("res://game/app_context.gd").new()
	context.story.open_all = true
	assert_true(context.story.is_open(side), "確かめ用の解放（F5）の間は、開く条件を見ない")


## 番外を足す前のセーブ（番外の記録が無い）でも読めて、本編の記録から開くかが決まる。
func test_an_old_save_without_side_records_still_reads() -> void:
	_dir = "user://test_side_stories_%d" % (Time.get_ticks_usec() + randi())
	var fantasy := Story.campaign_by_id(&"fantasy")
	var story := Story.new()
	story.store = SaveStore.new(_dir)
	story.load_saved()
	story.choose_campaign(fantasy)
	for episode: RefCounted in fantasy.episodes:
		story.clear(episode.id)
	var again := Story.new()
	again.store = SaveStore.new(_dir)
	again.load_saved()
	var side := _side(fantasy)
	assert_true(again.is_open(side), "本編の記録から開く")
	assert_eq(again.cleared_count(side), 0)
	again.store.remove(Story.STORE_NAME)
	DirAccess.remove_absolute(_dir)


## 番外「縫い代の見回り」は、連邦の本編をクリアすると開く（本編 15 話のあとの話）。
## 開く条件を足す前に番外を進めていたセーブは、進みを残したまま未解放になり、本編をクリアすると続きから遊べる。
func test_the_patrol_opens_after_the_military_story_and_keeps_old_progress() -> void:
	_dir = "user://test_side_stories_%d" % (Time.get_ticks_usec() + randi())
	var patrol := Story.campaign_by_id(&"berk_patrol")
	var military := Story.military()
	assert_true(patrol.side_of == military.id and patrol.after == military.id)
	var story := Story.new()
	story.store = SaveStore.new(_dir)
	story.load_saved()
	story.choose_campaign(patrol)  # 開く条件を足す前のセーブ: 本編より先に、番外を 2 話進めた
	story.clear(patrol.episodes[0].id)
	story.clear(patrol.episodes[1].id)
	var again := Story.new()
	again.store = SaveStore.new(_dir)
	again.load_saved()
	assert_false(again.is_open(patrol), "本編をクリアする前は、番外は未解放")
	assert_eq(again.cleared_count(patrol), 2, "未解放でも、番外の進みは残る")
	again.choose_campaign(military)
	for episode: RefCounted in military.episodes:
		again.clear(episode.id)
	var later := Story.new()
	later.store = SaveStore.new(_dir)
	later.load_saved()
	assert_true(later.is_open(patrol), "本編をクリアしたら開く")
	assert_eq(later.cleared_count(patrol), 2, "続きから遊べる")
	later.store.remove(Story.STORE_NAME)
	DirAccess.remove_absolute(_dir)


## 物語のファイルの side_of と after は、ほかの物語の id。番外の番外は書けない。
func test_side_links_name_other_campaigns() -> void:
	var dir := "user://test_side_links_%d" % randi()
	var base := "[campaign]\ntitle = %s\narmy = fantasy\nrules = %s\nbudget = 10\n%s\n[start]\nunit = paladin\n"
	var files := {
		"main": base % ["本編", "main", ""],
		"side": base % ["番外", "side", "side_of = main\nafter = main"],
		"bad": base % ["番外の番外", "bad", "side_of = side\nafter = nowhere"],
		"self": base % ["自分", "self", "after = self"],
	}
	for folder: String in files:
		DirAccess.make_dir_recursive_absolute(dir.path_join(folder))
		var file := FileAccess.open(dir.path_join(folder).path_join("story.txt"), FileAccess.WRITE)
		file.store_string(files[folder])
		file.close()
	var found: Array = Campaign.load_all(dir)["campaigns"]
	var by_id := {}
	for each: Campaign in found:
		by_id[each.id] = each
	assert_eq(by_id[&"side"].problems, PackedStringArray())
	assert_true(by_id[&"side"].is_side() and by_id[&"side"].after == &"main")
	assert_false(by_id[&"main"].is_side())
	assert_eq(by_id[&"bad"].problems.size(), 2, "番外の番外と、無い物語: %s" % by_id[&"bad"].problems)
	assert_false(by_id[&"bad"].is_side() or by_id[&"bad"].after != &"", "書き間違いの指す先は外す")
	assert_eq(by_id[&"self"].problems.size(), 1, "自分を指す")
	for folder: String in files:
		DirAccess.remove_absolute(dir.path_join(folder).path_join("story.txt"))
		DirAccess.remove_absolute(dir.path_join(folder))
	DirAccess.remove_absolute(dir)


## 物語を選ぶ場面: 番外は本編の右の列に小さいカードで並び、未解放の番外は押せず「未解放」の札。全部が画面の幅に収まる。
func test_the_campaign_screen_lists_side_stories_beside_the_main_ones() -> void:
	preload("res://game/ui_theme.gd").install()
	var CampaignList: GDScript = load("res://game/campaign_list_screen.gd")
	var screen: Node = CampaignList.new()
	await settle(screen)
	var right := 0.0
	var mains: Array = Story.campaigns().filter(func(each: Campaign) -> bool: return not each.is_side())
	for main: Campaign in mains:
		right = maxf(right, screen.card_of(main).get_global_rect().end.x)
	for each: Campaign in Story.campaigns():
		var card: Control = screen.card_of(each)
		assert_true(card.get_global_rect().end.x <= 1280.0 and card.get_global_rect().position.x >= 0.0, "%s のカードが画面の外" % each.title)
		if each.is_side():
			assert_true(card.get_global_rect().position.x > right, "%s: 番外は本編の右" % each.title)
			assert_eq(card.size, CampaignList.SIDE_CARD_SIZE, "%s: 番外の小さいカード" % each.title)
			assert_true(screen.deck_tab_of(each).get_global_rect().end.x <= 1280.0, "%s の帯が画面の外" % each.title)
		var open: bool = screen.context.story.is_open(each)
		assert_eq(screen.is_card_enabled(each), open, each.title)
		if Story.is_ready(each) and not open:
			assert_true(screen.status_text(each).begins_with("未解放"), "%s: %s" % [each.title, screen.status_text(each)])
	assert_true(Story.campaigns().filter(func(each: Campaign) -> bool: return each.is_side()).size() <= CampaignList.SIDE_MAX, "番外は %d つまで" % CampaignList.SIDE_MAX)
	screen.free()
