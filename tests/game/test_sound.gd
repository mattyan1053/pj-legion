extends "res://tests/base_test.gd"
## 音（game/sound.gd、game/sound_catalog.gd）: 場面ごとの BGM、曲のつなぎ、効果音の入口、音量の設定。
## 検査は音の出ないドライバで動く。鳴っているかは、再生器の状態で見る。

const Sound := preload("res://game/sound.gd")
const Catalog := preload("res://game/sound_catalog.gd")
const SceneFlow := preload("res://game/scene_flow.gd")
const SortieScene := preload("res://game/sortie_scene.gd")
const DeckDetour := preload("res://game/deck_detour.gd")
const Settings := preload("res://game/settings.gd")
const SaveStore := preload("res://game/save_store.gd")
const BattleScreen := preload("res://game/battle_screen.gd")
const BattleEffects := preload("res://game/battle_effects.gd")
const StageLook := preload("res://game/stage_look.gd")
const MatchChoice := preload("res://game/match_choice.gd")
const StoryBattle := preload("res://game/story_battle.gd")
const Story := preload("res://game/story.gd")
const VersusFields := preload("res://game/versus_fields.gd")
const ArmyLook := preload("res://game/army_look.gd")


## 木に入れずに使う（テストはフレームを進めないので、鳴らすところまでは行かず、選んだ曲と音を見る）。
func _sound() -> Sound:
	return Sound.new()


func _drop(sound: Sound) -> void:
	sound.free()


func test_each_scene_has_its_music() -> void:
	assert_eq(SceneFlow.music(&"title"), &"title", "タイトルは主題歌")
	assert_eq(SceneFlow.music(&"decks"), &"menu", "選んでいる間（編成・対戦設定など）は同じ曲（途切れない）")
	assert_eq(SceneFlow.music(&"setup"), &"menu")
	assert_eq(SceneFlow.music(&"battle"), &"battle")
	assert_eq(SceneFlow.music(&"nowhere"), &"")
	for scene: StringName in SceneFlow.SCENES:
		var track := SceneFlow.music(scene)
		assert_true(Catalog.has_music(track), "%s の曲 %s が表にある" % [scene, track])
		assert_true(Catalog.MUSIC[track]["loop"], "場面の曲はループする（%s）" % track)


func test_each_look_has_its_battle_music() -> void:
	var tracks := {}
	for look_name: StringName in StageLook.THEMES:
		var track := Catalog.battle_music(look_name)
		assert_true(Catalog.has_music(track), "%s の対戦の曲 %s が表にある" % [look_name, track])
		assert_true(Catalog.MUSIC[track]["loop"], "対戦の曲はループする（%s）" % track)
	# 対戦モードの生成のマップの見た目は、どれも違う曲（手で作ったマップのための見た目は、近い景色の曲を使い回してよい）。
	for look_name: StringName in StageLook.OF_STAGE.values():
		tracks[Catalog.battle_music(look_name)] = true
	assert_eq(tracks.size(), StageLook.OF_STAGE.size(), "生成のマップの見た目ごとに違う曲")
	for look_name: StringName in Catalog.LOOK_MUSIC:
		assert_true(StageLook.THEMES.has(look_name), "LOOK_MUSIC の鍵は見た目の名前（%s）" % look_name)
	assert_eq(Catalog.battle_music(&"no_such_look"), &"battle", "知らない見た目は、いつもの対戦の曲")


## 同じ曲が続けて当たらない: 物語の並びで隣り合う話の対戦の曲は違う（同じ相手の主題 SoundCatalog.THEMES は続いてよい）。対戦モードの、並びで隣り合うマップの曲も違う。
func test_neighbouring_battles_differ_in_music() -> void:
	for of_campaign: RefCounted in Story.campaigns():
		var previous := &""
		for episode: RefCounted in of_campaign.episodes:
			var track: StringName = StoryBattle.new(episode, null).music()
			if not Catalog.THEMES.has(track):
				assert_ne(track, previous, "%s: 前の話と同じ対戦の曲 %s" % [episode.id, track])
			previous = track
	var ids := VersusFields.ids()
	for i in range(1, ids.size()):
		assert_ne(Catalog.battle_music(VersusFields.look_of(ids[i])), Catalog.battle_music(VersusFields.look_of(ids[i - 1])),
				"対戦モードの隣り合うマップ %s と %s" % [ids[i - 1], ids[i]])


## 物語ごとの曲の設計（docs/sound.md）: 主題の話と最終章は、終盤でも曲を替えない（その曲の山で盛り上げる）。主題の曲は、どれかの話で鳴る。
func test_theme_episodes_keep_their_theme_through_the_climax() -> void:
	var heard := {}
	for episode: RefCounted in Story.all_episodes():
		var battle := StoryBattle.new(episode, null)
		if Catalog.THEMES.has(battle.music()) or Catalog.FINALS.has(battle.music()):
			heard[battle.music()] = true
			assert_eq(battle.climax_music(), battle.music(), "%s: 主題の話は、終盤も同じ曲" % episode.id)
	for track: StringName in Catalog.THEMES:
		assert_true(Catalog.MUSIC.has(track) and Catalog.MUSIC[track]["loop"], "主題 %s は表にあるループの曲" % track)
		assert_true(heard.has(track), "主題 %s が、どの話でも鳴らない" % track)
	assert_eq(StoryBattle.new(Story.military().episodes[-1], null).music(), &"battle_berk_final", "連邦の物語の最終章は、最終章だけの曲")
	assert_eq(StoryBattle.new(Story.campaign_by_id(&"fantasy").episodes[-1], null).music(), &"battle_ruel_final", "騎士領の物語の最終章は、最終章だけの曲")
	for final: StringName in Catalog.FINALS:
		var finals := Story.all_episodes().filter(func(episode: RefCounted) -> bool: return StoryBattle.new(episode, null).music() == final)
		assert_eq(finals.size(), 1, "最終章だけの曲 %s は、最終章の 1 話だけ" % final)


func test_story_climax_music() -> void:
	for episode: RefCounted in Story.all_episodes():
		var track: StringName = StoryBattle.new(episode, null).climax_music()
		assert_true(Catalog.has_music(track) and Catalog.MUSIC[track]["loop"], "%s の終盤の曲 %s" % [episode.id, track])
	var versus := MatchChoice.new()
	assert_eq(versus.climax_music(), ArmyLook.climax(versus.music_army()), "対戦モードは、軍ごとの終盤の曲")
	var last: RefCounted = Story.campaigns()[0].episodes[-1]
	assert_ne(StoryBattle.new(last, null).climax_music(), Catalog.CLIMAX_MUSIC, "物語の最後の話は、別の終盤の曲")


## 対戦モードの曲（docs/sound.md の「対戦モードの曲」）: 人の軍の物語の主題から、マップの並びで回す。終盤と決着のあとも軍ごと。
func test_versus_battle_plays_the_music_of_the_army() -> void:
	for army: UnitKind.Army in Armies.all():
		var pool: Array = ArmyLook.battles(army)
		assert_true(pool.size() >= 2, "%s: 対戦モードの曲の組（2 曲以上）" % army)
		var previous := &""
		for field: StringName in VersusFields.ids():
			var choice := MatchChoice.new()
			choice.field = field
			choice.armies[choice.human_row()] = army
			var track := choice.music()
			assert_true(pool.has(track), "%s: %s の対戦の曲 %s が、軍の組 %s に無い" % [army, field, track, pool])
			assert_true(Catalog.THEMES.has(track) and Catalog.MUSIC[track]["loop"], "%s: 物語の主題の曲（%s）" % [field, track])
			assert_ne(track, previous, "%s: 並びで隣り合うマップは違う曲（%s）" % [army, field])
			previous = track
			assert_eq(SceneFlow.music_for(SceneFlow.BATTLE, choice), track, "対戦の場面へ入るときから、その曲")
			assert_false(pool.has(choice.climax_music()), "終盤は組に無い曲へ替わる（%s）" % choice.climax_music())
			assert_false(Catalog.FINALS.has(choice.climax_music()), "最終章だけの曲は、対戦モードで鳴らさない")
			assert_true(Catalog.has_music(choice.after_result_music()), "決着のあとの曲が表にある")
	# 手番がランダムで、人が後手（プレイヤー 2）を引いても、人の設定の行の軍。
	var drawn := MatchChoice.new()
	drawn.random_side = true
	drawn.drawn_side = Unit.Side.PLAYER2
	drawn.armies = [Armies.all()[1], Armies.all()[0]] as Array[UnitKind.Army]
	drawn.armies[drawn.human_row()] = Armies.all()[1]
	drawn.armies[drawn.cpu_row()] = Armies.all()[0]
	assert_true(ArmyLook.battles(Armies.all()[1]).has(drawn.music()), "後手を引いても、人の選んだ軍の曲")
	assert_eq(drawn.climax_music(), ArmyLook.climax(Armies.all()[1]))
	# 人どうしは、プレイヤー 1 の軍。
	var both := MatchChoice.new()
	both.cpu_opponent = false
	both.armies = [Armies.all()[1], Armies.all()[0]] as Array[UnitKind.Army]
	assert_true(ArmyLook.battles(Armies.all()[1]).has(both.music()), "人どうしはプレイヤー 1 の軍の曲")
	# 表に無い軍は、盤の見た目の曲。
	var none := MatchChoice.new()
	none.armies[none.human_row()] = UnitKind.Army.NONE
	assert_eq(none.music(), Catalog.battle_music(none.look()), "表に無い軍は、盤の見た目の曲")


func test_story_music_comes_from_the_episode() -> void:
	for episode: RefCounted in Story.all_episodes():
		var battle := StoryBattle.new(episode, null)
		var track := battle.music()
		assert_true(Catalog.has_music(track), "%s の対戦の曲 %s が表にある" % [episode.id, track])
		if episode.music == &"":
			assert_eq(track, Catalog.battle_music(episode.look), "%s: music が無ければ、盤の見た目の曲" % episode.id)
		# 会話の場面ごとに: 曲が表にある、話のファイルが選んである、対戦より前の対戦の曲はその話の対戦の曲、対戦のあとに戦いの曲は鳴らさない。
		var fought := false
		for scene: RefCounted in episode.scenes:
			fought = fought or scene.is_battle()
			if not scene.is_talk():
				continue
			var played := SceneFlow.music_for(SceneFlow.TALK, Story.talk_of(episode, scene.lines, scene.music))
			assert_true(Catalog.has_music(played), "%s [%s] の曲 %s が表にある" % [episode.id, scene.part, played])
			assert_true(scene.music_written, "%s [%s]: 会話の曲を、話のファイルが選んでいる" % [episode.id, scene.part])
			if fought:
				assert_false(Catalog.is_battle_music(played), "%s [%s]: 対戦のあとの会話に戦いの曲を鳴らさない" % [episode.id, scene.part])
			elif Catalog.is_battle_music(played):
				assert_eq(played, track, "%s [%s]: 対戦より前の会話の対戦の曲は、その話の対戦の曲（そのまま対戦へつながる）" % [episode.id, scene.part])
	# 守り切る話は、相手の主題が無ければ緊迫した曲（主題のある話は、主題が先。docs/sound.md の「物語ごとの曲の設計」）。
	var hold: RefCounted = Story.campaign_by_id(&"berk_patrol").find_episode(&"patrol_shells")
	var held: StringName = StoryBattle.new(hold, null).music()
	assert_true(held == &"battle_tense" or Catalog.THEMES.has(held), "守り切る話は、緊迫した曲か相手の主題: %s" % held)


func test_battle_tracks_are_loops_apart_from_the_menu() -> void:
	var calm: Array[StringName] = [&"menu", &"talk"]
	for track: StringName in Catalog.MUSIC:
		if String(track).begins_with("battle"):
			assert_true(Catalog.MUSIC[track]["loop"], "対戦の曲はループする（%s）" % track)
			for other in calm:
				assert_ne(Catalog.MUSIC[track]["path"], Catalog.MUSIC[other]["path"], "対戦の曲は、メニュー・会話の曲と別（%s）" % track)
	assert_true(Catalog.has_music(Catalog.CLIMAX_MUSIC), "終盤の曲が表にある")


func _versus_battle() -> Battle:
	var setup := MatchSetup.versus_human(
		BoardGenerator.Stage.PLAIN, 1, MatchSetup.default_deck(UnitKind.Army.MILITARY), MatchSetup.default_deck(UnitKind.Army.FANTASY)
	)
	return setup.create_battle()


func test_climax_starts_when_either_king_is_down_to_half() -> void:
	var battle := _versus_battle()
	var kings := Catalog.kings_of(battle)
	assert_eq(kings.size(), 2, "両陣営の将")
	assert_false(Catalog.climax_reached(battle, kings), "始めは終盤でない")
	for id in kings:
		var check := _versus_battle()
		var king := check.unit_by_id(id)
		king.hp = int(king.max_hp() * Catalog.CLIMAX_KING_HP) + 1
		assert_false(Catalog.climax_reached(check, kings), "半分より上なら、まだ")
		king.hp = int(king.max_hp() * Catalog.CLIMAX_KING_HP)
		assert_true(Catalog.climax_reached(check, kings), "どちらの将でも、半分以下で終盤（陣営 %d）" % king.side)
	var gone := _versus_battle()
	gone.units.erase(gone.unit_by_id(kings[0]))
	assert_true(Catalog.climax_reached(gone, kings), "将がいなくなっても終盤")


## [before]・[after] で書いた話の曲。見本の物語の [before]・[after] の話（game/story/_template/first_battle.txt）に、対戦の曲を書き足して読む。
func test_talk_music_defaults() -> void:
	var path := "res://game/story/_template/first_battle.txt"
	var text := FileAccess.get_file_as_string(path).replace("before_music = talk_calm\n", "music = battle_rout\nbefore_music = battle_rout\n")
	var Episode: GDScript = Story.military().episodes[0].get_script()
	var plain: RefCounted = Episode.parse(text.replace("before_music = battle_rout\n", "").replace("after_music = talk_berk_bright\n", ""), path)
	assert_eq(plain.problems, PackedStringArray())
	assert_eq(plain.before_talk_music(), &"battle_rout", "前の会話は、書かなければ、その話の対戦の曲")
	assert_eq(plain.after_talk_music(), Catalog.AFTER_TALK_MUSIC, "あとの会話は、書かなければ、落ち着いた曲")
	var wrong: RefCounted = Episode.parse(text.replace("before_music = battle_rout", "before_music = battle_boss"), path)
	assert_eq(wrong.problems.size(), 1, "前の会話に、対戦と違う戦いの曲は書けない")


func test_battle_music_is_quieter_under_talk() -> void:
	assert_eq(SceneFlow.music_offset_db(SceneFlow.TALK, &"battle_tense"), Catalog.TALK_BATTLE_DB, "会話の間の対戦の曲は小さく")
	assert_eq(SceneFlow.music_offset_db(SceneFlow.TALK, &"talk_calm"), 0.0, "会話の曲は表の大きさ")
	assert_eq(SceneFlow.music_offset_db(SceneFlow.BATTLE, &"battle_tense"), 0.0, "対戦の場面では表の大きさ")
	var sound := _sound()
	sound.play_scene_music(&"battle_tense", Catalog.TALK_BATTLE_DB)
	var player: AudioStreamPlayer = sound._music[sound._active]
	sound.play_scene_music(&"battle_tense")
	assert_true(sound._music[sound._active] == player, "会話から対戦へ同じ曲なら、鳴らし直さない")
	assert_eq(sound.current_offset_db(), 0.0, "大きさだけ表の大きさへ戻す")
	_drop(sound)


func test_music_for_falls_back_to_the_scene_table() -> void:
	assert_eq(SceneFlow.music_for(SceneFlow.TITLE, null), &"title")
	assert_eq(SceneFlow.music_for(SceneFlow.SORTIE, SortieScene.make(null, null)), &"menu", "空の名前なら、場面の表の曲")
	assert_eq(SceneFlow.music_for(SceneFlow.SORTIE, SortieScene.make(null, null, &"battle_tense")), &"battle_tense")
	assert_eq(SceneFlow.music_for(SceneFlow.DECKS, DeckDetour.make(DeckRules.VERSUS, "setup.back", Unit.Side.PLAYER1, &"talk_calm")), &"talk_calm")
	assert_eq(SceneFlow.music_for(SceneFlow.SORTIE, {"music": &"battle_tense"}), &"menu", "鍵で読む辞書は、曲を決めない")


func test_new_board_with_another_look_changes_the_music() -> void:
	var sound := _sound()
	sound.play_scene_music(Catalog.battle_music(StageLook.GRASSLAND))
	var player: AudioStreamPlayer = sound._music[sound._active]
	sound.play_scene_music(Catalog.battle_music(StageLook.GRASSLAND))
	assert_true(sound._music[sound._active] == player, "同じ見た目でやり直すなら、鳴らし直さない")
	sound.play_scene_music(Catalog.battle_music(StageLook.CRYSTAL_FOREST))
	assert_eq(sound.current_track(), &"battle_crystal")
	assert_eq(sound.scene_track(), &"battle_crystal", "決着の曲のあとは、この曲へ戻る")
	_drop(sound)


func test_result_music_is_played_once() -> void:
	for track: StringName in [&"victory", &"defeat"]:
		assert_true(Catalog.has_music(track), String(track))
		assert_false(Catalog.MUSIC[track]["loop"], "決着の曲は 1 回だけ（%s）" % track)


func test_every_listed_sound_has_its_file() -> void:
	assert_eq(Catalog.missing_files(), [] as Array[String])


func test_result_music_follows_who_won() -> void:
	var p1 := Unit.Side.PLAYER1
	var p2 := Unit.Side.PLAYER2
	assert_eq(BattleScreen.result_music(false, p1, true, p1), &"victory", "CPU に勝った")
	assert_eq(BattleScreen.result_music(false, p1, true, p2), &"defeat", "CPU に負けた（人は後手）")
	assert_eq(BattleScreen.result_music(false, p2, false, p1), &"victory", "人どうしは、どちらかが勝っている")
	assert_eq(BattleScreen.result_music(true, Unit.Side.NEUTRAL, true, p1), &"defeat", "引き分け")
	var quiet := Catalog.MOOD_QUIET
	assert_eq(BattleScreen.result_music(false, p1, true, p1, quiet), &"", "静かな話は、勝ってもファンファーレを鳴らさない")
	assert_eq(BattleScreen.result_music(false, p1, true, p2, quiet), &"defeat", "静かな話でも、負けは負けの曲")


func test_story_victory_mood_comes_from_the_episode() -> void:
	var quiet := 0
	for episode: RefCounted in Story.all_episodes():
		var battle := StoryBattle.new(episode, null)
		assert_true(Catalog.MOODS.has(battle.victory_mood()), "%s の勝ったときの調子" % episode.id)
		assert_eq(battle.after_result_music(), episode.scene_after_battle().music, "%s: 決着の曲のあとは、あとの会話の曲（そのまま会話へ）" % episode.id)
		if battle.victory_mood() == Catalog.MOOD_QUIET:
			quiet += 1
	assert_true(quiet > 0, "静かに勝つ話がある")
	assert_eq(MatchChoice.new().victory_mood(), Catalog.MOOD_BRIGHT, "対戦モードは明るい")
	var versus := MatchChoice.new()
	assert_eq(versus.after_result_music(), ArmyLook.after_result(versus.music_army()), "対戦モードの決着のあとは、軍の物語の日常の会話の曲")


func test_same_music_is_not_restarted() -> void:
	var sound := _sound()
	sound.play_scene_music(&"menu")
	assert_eq(sound.current_track(), &"menu")
	var player: AudioStreamPlayer = sound._music[sound._active]
	sound.play_scene_music(&"menu")
	assert_true(sound._music[sound._active] == player, "同じ曲なら、同じ再生器のまま（鳴らし直さない）")
	sound.play_scene_music(&"battle")
	assert_eq(sound.current_track(), &"battle")
	assert_true(sound._music[sound._active] != player, "曲が替わると、もう片方の再生器で入ってくる（フェードでつなぐ）")
	_drop(sound)


func test_jingle_then_back_to_the_scene_music() -> void:
	var sound := _sound()
	sound.play_scene_music(&"battle")
	sound.play_jingle(&"victory")
	assert_eq(sound.current_track(), &"victory")
	assert_eq(sound.scene_track(), &"battle", "決着の曲の間も、場面の曲は覚えている")
	sound.resume_scene_music()
	assert_eq(sound.current_track(), &"battle")
	_drop(sound)


func test_jingle_then_a_quiet_track() -> void:
	var sound := _sound()
	sound.play_scene_music(&"battle")
	sound.play_jingle(&"victory", &"talk_calm")
	assert_eq(sound.current_track(), &"victory")
	assert_eq(sound._music[sound._active].volume_db, Catalog.MUSIC[&"victory"]["volume_db"], "ファンファーレはフェードで入れず、頭から鳴らす")
	assert_eq(sound.pending_track(), &"talk_calm", "鳴り終えたら静かな曲へ")
	sound._on_music_finished(sound._active)
	assert_eq(sound.current_track(), &"talk_calm")
	assert_eq(sound.scene_track(), &"battle", "場面の曲は覚えたまま（再戦で戻る）")
	sound.play_jingle(&"", &"talk_berk_sad")
	assert_eq(sound.current_track(), &"talk_berk_sad", "ファンファーレが無ければ、すぐ静かな曲へ")
	sound.play_jingle(&"defeat", &"talk_calm")
	sound.resume_scene_music()
	assert_eq(sound.pending_track(), &"", "再戦で対戦の曲へ戻ったら、静かな曲へはつながない")
	sound._on_music_finished(1 - sound._active)
	assert_eq(sound.current_track(), &"battle")
	_drop(sound)


func test_unknown_names_do_nothing() -> void:
	var sound := _sound()
	sound.play_scene_music(&"menu")
	sound.play_music(&"no_such_track")
	assert_eq(sound.current_track(), &"", "知らない曲なら、いまの曲を消すだけ")
	sound.play(&"no_such_sound")
	assert_eq(sound.recent, [] as Array[StringName], "表に無い効果音は鳴らさない")
	_drop(sound)


func test_effects_play_by_name_once_per_frame() -> void:
	var sound := _sound()
	sound.play(&"ui_confirm")
	sound.play(&"ui_confirm")
	sound.play(&"ui_back")
	assert_eq(sound.recent, [&"ui_back", &"ui_confirm"] as Array[StringName], "同じフレームの同じ音は 1 回")
	_drop(sound)


func test_button_click_gives_way_to_other_sounds() -> void:
	var sound := _sound()
	var frame := Engine.get_process_frames()
	sound.play(&"ui_click")
	sound.play(&"menu_open")
	sound._flush_weak(frame)
	assert_eq(sound.recent, [&"menu_open"] as Array[StringName], "メニューを開いた音が鳴るなら、ボタンの音は譲る")
	sound.play(&"ui_click")
	sound._played_frame.clear()
	sound._flush_weak(frame)
	assert_eq(sound.recent[0], &"ui_click", "ほかに鳴らなければ、ボタンの音を鳴らす")
	_drop(sound)


func test_volume_settings_reach_the_buses() -> void:
	var settings := Settings.new()
	Sound.apply_settings(settings)
	var master := AudioServer.get_bus_index(Sound.BUS_MASTER)
	var music := AudioServer.get_bus_index(Sound.BUS_MUSIC)
	var effects := AudioServer.get_bus_index(Sound.BUS_EFFECTS)
	assert_true(music > 0 and effects > 0, "BGM と効果音のバスがある")
	assert_eq(AudioServer.get_bus_send(music), Sound.BUS_MASTER)
	assert_eq(AudioServer.get_bus_send(effects), Sound.BUS_MASTER)
	settings.set_value(Settings.MUSIC_VOLUME, 50)
	Sound.apply_settings(settings)
	assert_between(AudioServer.get_bus_volume_db(music), -12.1, -11.9, "50% は約 -12 dB")
	settings.set_value(Settings.EFFECTS_VOLUME, 0)
	Sound.apply_settings(settings)
	assert_true(AudioServer.is_bus_mute(effects), "0% は消す")
	settings.set_value(Settings.EFFECTS_VOLUME, 80)
	settings.set_value(Settings.MUSIC_MUTED, true)
	Sound.apply_settings(settings)
	assert_true(AudioServer.is_bus_mute(music), "BGM の行で消すと、BGM を消す")
	assert_false(AudioServer.is_bus_mute(effects) or AudioServer.is_bus_mute(master), "効果音と全体は鳴ったまま")
	assert_between(AudioServer.get_bus_volume_db(music), -12.1, -11.9, "消しても、音量の値はそのまま")
	settings.set_value(Settings.EFFECTS_MUTED, true)
	Sound.apply_settings(settings)
	assert_true(AudioServer.is_bus_mute(effects), "効果音の行で消すと、効果音を消す")
	settings.reset_all()
	Sound.apply_settings(settings)
	assert_false(AudioServer.is_bus_mute(master))
	assert_false(AudioServer.is_bus_mute(effects))
	assert_eq(Sound.volume_db(100), 0.0)


func test_volume_settings_are_saved() -> void:
	var store := SaveStore.new("user://test_sound_%d" % (Time.get_ticks_usec() + randi()))
	var settings := Settings.new()
	settings.store = store
	settings.set_value(Settings.MASTER_VOLUME, 55)
	settings.set_value(Settings.MUSIC_VOLUME, 20)
	settings.set_value(Settings.EFFECTS_VOLUME, 35)
	settings.set_value(Settings.MUSIC_MUTED, true)
	assert_true(settings.save())
	var again := Settings.new()
	again.store = store
	again.load_saved()
	assert_eq(again.value(Settings.MASTER_VOLUME), 55)
	assert_eq(again.value(Settings.MUSIC_VOLUME), 20)
	assert_eq(again.value(Settings.EFFECTS_VOLUME), 35)
	assert_eq(again.value(Settings.MUSIC_MUTED), true)
	assert_eq(again.value(Settings.EFFECTS_MUTED), false)
	for file in DirAccess.get_files_at(store.dir):
		DirAccess.remove_absolute(store.dir.path_join(file))
	DirAccess.remove_absolute(store.dir)


func test_gap_keeps_the_same_sound_from_repeating() -> void:
	var sound := _sound()
	assert_true(Catalog.EFFECTS[&"heal"].get("gap", 0.0) > 0.0, "回復の音には間がある")
	sound.play(&"heal")
	sound._played_frame.clear()  # 次のフレームのつもり
	sound.play(&"heal")
	assert_eq(sound.recent, [&"heal"] as Array[StringName], "間の中では、同じ音を鳴らし直さない")
	sound.play(&"critical")
	assert_eq(sound.recent[0], &"critical", "ほかの音は鳴る")
	sound._played_frame.clear()
	sound._played_msec.clear()  # 間が過ぎたつもり
	sound.play(&"heal")
	assert_eq(sound.recent[0], &"heal", "間が過ぎれば、また鳴る")
	_drop(sound)


## 同じ音は、同時に limit（無ければ SAME_LIMIT）までしか鳴らさない（範囲の攻撃・続けて起きる被弾で、何重にも重ならないように）。
func test_the_same_sound_plays_at_most_a_few_at_once() -> void:
	var sound := _sound()
	for i in 4:
		sound._played_frame.clear()
		sound._played_msec.clear()  # 間が過ぎたつもり（鳴っている間のうち）
		sound.play(&"hit_plain")
	assert_eq(sound.recent.count(&"hit_plain"), Sound.SAME_LIMIT, "鳴っている数がいっぱいなら、間引く")
	assert_eq(sound.playing_count(&"hit_plain"), Sound.SAME_LIMIT)
	_drop(sound)


## 同じフレームに違う音がいくつも鳴っても、どれも鳴る（2 つ目から少し遅らせる。声は、空いている声から使う）。
func test_sounds_in_one_frame_all_play_and_take_free_voices() -> void:
	var sound := _sound()
	for name: StringName in [&"hit_slam", &"critical", &"defeated"]:
		sound.play(name)
	assert_eq(sound.recent, [&"defeated", &"critical", &"hit_slam"] as Array[StringName])
	assert_eq(sound._started_count, 3, "同じフレームに鳴らし始めた音を数える（2 つ目から STAGGER ずつ遅らせる）")
	var used := {}
	for name: StringName in sound._voices_of:
		for at: int in sound._voices_of[name]:
			used[at] = true
	assert_eq(used.size(), 3, "鳴っている声を奪わない")
	_drop(sound)


## 必殺の見せ場の音（hush）の間は、札・ゲージ・操作の小さい音（hushable）を下げる。
func test_the_finisher_hushes_small_sounds() -> void:
	var sound := _sound()
	sound.play(&"ult")
	sound._played_frame.clear()
	sound.play(&"card_draw")
	var voice: AudioStreamPlayer = sound._voices[sound._voices_of[&"card_draw"][0]]
	assert_eq(voice.volume_db, Catalog.EFFECTS[&"card_draw"]["volume_db"] + Catalog.HUSH_DB, "見せ場の間は、札の音を下げる")
	sound.play(&"hit_slam")
	voice = sound._voices[sound._voices_of[&"hit_slam"][0]]
	assert_eq(voice.volume_db, Catalog.EFFECTS[&"hit_slam"]["volume_db"], "見せ場の技の音（当たった音など）は下げない")
	_drop(sound)


## 操作の音は、会話の静かな曲の静かな所より 8 dB 以上下（docs/sound.md の「大きさ」の表の「鳴る大きさ」）。
func test_ui_sounds_stay_under_the_quiet_talk_music() -> void:
	assert_eq(Catalog.UI_CEILING_DB, Catalog.TALK_QUIET_LUFS - 8.0)
	var rows := _doc_effect_rows()
	for name: StringName in Catalog.EFFECTS:
		if not (String(name).begins_with("ui_") or String(name).begins_with("menu_")):
			continue
		assert_true(rows.has(String(name)), "docs/sound.md の効果音の大きさの表に %s が無い" % name)
		if rows.has(String(name)):
			assert_true(rows[String(name)] <= Catalog.UI_CEILING_DB, "%s が会話の静かな曲の上でうるさい: %.1f dB" % [name, rows[String(name)]])


## docs/sound.md の効果音の大きさの表: 名前 -> 鳴る大きさ（dB）。測った値 + volume_db が、鳴る大きさと合い、volume_db が表と合うことも確かめる。
func _doc_effect_rows() -> Dictionary:
	var rows := {}
	for line in FileAccess.get_file_as_string("res://docs/sound.md").split("\n"):
		var cells := line.split("|")
		if cells.size() < 6 or not cells[1].strip_edges().begins_with("`"):
			continue
		var name := cells[1].strip_edges().trim_prefix("`").trim_suffix("`")
		if not Catalog.EFFECTS.has(StringName(name)) or not cells[2].strip_edges().is_valid_float():
			continue
		var measured := cells[2].strip_edges().to_float()
		var volume := cells[3].strip_edges().trim_prefix("`").trim_suffix("`").to_float()
		var played := cells[4].strip_edges().to_float()
		assert_eq(volume, Catalog.EFFECTS[StringName(name)]["volume_db"], "docs/sound.md の %s の volume_db が表と違う" % name)
		assert_true(absf(measured + volume - played) < 0.051, "docs/sound.md の %s の鳴る大きさが、測った値 + volume_db と違う" % name)
		rows[name] = played
	return rows


func test_battle_sounds_cover_every_style_and_skill() -> void:
	for style: int in BattleEffects.Style.values():
		assert_true(Catalog.has_effect(BattleEffects.STYLE_SOUNDS[style]), "当たり方 %d の音" % style)
	for skill: int in Skill.Id.values():
		assert_true(BattleEffects.SKILL_SOUNDS.has(skill), "スキル %d に音がある" % skill)
		assert_true(Catalog.has_effect(BattleEffects.SKILL_SOUNDS[skill]), "スキル %d の音が表にある" % skill)


## 画面の側（game/）のコードが名前で鳴らす効果音（play_sound(&"…")、_sound(&"…")）は、どれも表にある（書き間違えると黙って鳴らないため）。
func test_every_sound_name_in_the_code_is_listed() -> void:
	var pattern := RegEx.create_from_string("(?:play_sound|_sound|Sound\\.play)\\(&\"([a-z_0-9]+)\"\\)")
	var found := 0
	# 分けた先のディレクトリ（game/battle_screen/ など）も見る。話とマップと文の表のディレクトリには .gd が無い。
	var files: Array[String] = []
	var dirs: Array[String] = ["res://game"]
	while not dirs.is_empty():
		var dir: String = dirs.pop_back()
		for sub: String in DirAccess.get_directories_at(dir):
			dirs.append(dir.path_join(sub))
		for name: String in DirAccess.get_files_at(dir):
			files.append(dir.path_join(name).trim_prefix("res://game/"))
	for file in files:
		if not file.ends_with(".gd"):
			continue
		var text := FileAccess.get_file_as_string("res://game".path_join(file))
		for m in pattern.search_all(text):
			found += 1
			assert_true(Catalog.has_effect(StringName(m.get_string(1))), "%s の %s が表にある" % [file, m.get_string(1)])
	assert_true(found >= 15, "対戦の音を名前で鳴らしている（%d か所）" % found)


## BGM の組（オプション）: 組は MUSIC の曲だけを差し替え、ループかどうかは元の曲と同じ。選んだ組の素材が鳴る。
func test_music_sets_replace_tracks_of_the_same_kind() -> void:
	var choices: Array = Settings.item(Settings.MUSIC_SET)["choices"]
	assert_eq(choices.size(), Catalog.MUSIC_SETS.size(), "オプションの選択肢は、組の数だけ")
	assert_eq(Settings.item(Settings.MUSIC_SET)["default"], 0, "既定は、いまの組")
	assert_true(Catalog.MUSIC_SETS[0].is_empty(), "0 番（いまの組）は何も差し替えない")
	assert_true(Catalog.MUSIC_SETS[Catalog.ARRANGEMENT_SET].is_empty(), "「編曲」の組の中身は ARRANGEMENT_SETS から取る")
	var arrangements: Array = Settings.item(Settings.ARRANGEMENT)["choices"]
	assert_eq(arrangements.size(), Catalog.ARRANGEMENT_SETS.size(), "編曲の版の選択肢は、版の数だけ")
	assert_true(arrangements.size() <= 7, "編曲の版は 1 行に収まる 7 つまで")
	assert_eq(Settings.item(Settings.ARRANGEMENT)["default"], 0, "既定は 0 番の版")
	assert_eq(Catalog.ARRANGEMENT_SETS[0][&"battle_last"]["path"], Catalog.CLASSICAL_DIR + "winter_peak4.ogg", "0 番の版（既定）は「冬」の山4")
	assert_eq(Catalog.ARRANGEMENT_SETS[0][&"battle_boss"]["path"], Catalog.CLASSICAL_DIR + "summer_peak.ogg", "山4 の中ボスは「夏」")
	for of_set: Dictionary in Catalog.MUSIC_SETS + Catalog.ARRANGEMENT_SETS:
		for track: StringName in of_set:
			assert_true(Catalog.has_music(track), "組が差し替えるのは表の曲（%s）" % track)
			assert_eq(of_set[track]["loop"], Catalog.MUSIC[track]["loop"], "ループかどうかは元の曲と同じ（%s）" % track)
			assert_ne(of_set[track]["path"], Catalog.MUSIC[track]["path"], "組の曲は、いまの曲と別（%s）" % track)
			assert_true(ResourceLoader.exists(of_set[track]["path"]), "組の曲の素材がある（%s）" % of_set[track]["path"])
		assert_false(of_set.has(&"title"), "タイトルの曲は決まった（組で差し替えない）")
	assert_eq(Catalog.MUSIC[&"title"]["path"], Catalog.CLASSICAL_DIR + "gate_peak.ogg", "タイトルは「キエフの大門」（どの物語にも寄らない額縁。docs/sound.md）")
	# 物語の最終章は、物語ごとの最終章だけの曲（連邦は「冬」、騎士領は「運命」。docs/sound.md の「物語ごとの曲の設計」）。
	assert_eq(StoryBattle.new(Story.military().find_episode(&"quarry_blast"), null).music(), &"battle_berk_final")
	assert_eq(StoryBattle.new(Story.campaign_by_id(&"fantasy").find_episode(&"vale_keeper"), null).music(), &"battle_ruel_final")


func test_music_set_changes_what_plays() -> void:
	var settings := Settings.new()
	var sound := _sound()
	Sound.apply_settings(settings)
	sound.play_scene_music(&"talk_calm")
	var player: AudioStreamPlayer = sound._music[sound._active]
	assert_eq(player.stream.resource_path, Catalog.MUSIC[&"talk_calm"]["path"], "既定は、いまの曲")
	settings.set_value(Settings.MUSIC_SET, 1)
	Sound.apply_settings(settings)
	sound.refresh_music()
	assert_true(sound._music[sound._active] != player, "組を替えると、同じ場面のまま新しい曲へつなぎ直す")
	assert_eq(sound._music[sound._active].stream.resource_path, Catalog.MUSIC_SETS[1][&"talk_calm"]["path"])
	assert_eq(sound.current_track(), &"talk_calm")
	var again: AudioStreamPlayer = sound._music[sound._active]
	sound.play_scene_music(&"talk_calm")
	assert_true(sound._music[sound._active] == again, "同じ組の同じ曲なら、鳴らし直さない")
	sound.play_scene_music(&"title")
	assert_eq(sound._music[sound._active].stream.resource_path, Catalog.MUSIC[&"title"]["path"], "タイトルは、どの組でも同じ曲")
	sound.play_scene_music(&"menu")
	assert_eq(sound._music[sound._active].stream.resource_path, Catalog.MUSIC[&"menu"]["path"], "組に無い曲は、いまの曲のまま")
	settings.set_value(Settings.MUSIC_SET, 0)
	Sound.apply_settings(settings)
	assert_eq(Catalog.music_set, 0)
	_drop(sound)


## 編曲の版（オプション）: BGM の組が「編曲」のときだけ効き、版ごとに別の曲が鳴る。
func test_arrangement_picks_the_version_only_in_the_arrangement_set() -> void:
	var settings := Settings.new()
	settings.set_value(Settings.ARRANGEMENT, 3)
	Sound.apply_settings(settings)
	assert_eq(Catalog.music_entry(&"battle_last")["path"], Catalog.MUSIC[&"battle_last"]["path"], "組が「いま」なら、版を選んでも、いまの曲")
	settings.set_value(Settings.MUSIC_SET, Catalog.ARRANGEMENT_SET)
	var paths := {}
	for version in Catalog.ARRANGEMENT_SETS.size():
		settings.set_value(Settings.ARRANGEMENT, version)
		Sound.apply_settings(settings)
		var path: String = Catalog.music_entry(&"battle_last")["path"]
		assert_eq(path, Catalog.ARRANGEMENT_SETS[version][&"battle_last"]["path"])
		paths[path] = true
		assert_eq(Catalog.music_entry(&"menu")["path"], Catalog.MUSIC[&"menu"]["path"], "編曲が差し替えない曲は、いまの曲のまま")
	assert_eq(paths.size(), Catalog.ARRANGEMENT_SETS.size(), "版ごとに別の曲")
	settings.set_value(Settings.MUSIC_SET, 0)
	settings.set_value(Settings.ARRANGEMENT, 0)
	Sound.apply_settings(settings)


## 前の版（1）の設定の「音を消す」（mute。全体を消す）は、BGM と効果音の両方を消した形に読み替える。
func test_old_mute_setting_turns_into_both_mutes() -> void:
	var store := SaveStore.new("user://test_sound_old_%d" % (Time.get_ticks_usec() + randi()))
	assert_true(store.write(Settings.STORE_NAME, 1, {"mute": true, "music_volume": 40}))
	var settings := Settings.new()
	settings.store = store
	settings.load_saved()
	assert_eq([settings.value(Settings.MUSIC_MUTED), settings.value(Settings.EFFECTS_MUTED), settings.value(Settings.MUSIC_VOLUME)], [true, true, 40])
	assert_true(settings.save())
	assert_false((store.read(Settings.STORE_NAME)["data"] as Dictionary).has("mute"), "やめた欄は書き戻さない")
	assert_true(store.write(Settings.STORE_NAME, 1, {"mute": false}))
	settings = Settings.new()
	settings.store = store
	settings.load_saved()
	assert_eq([settings.value(Settings.MUSIC_MUTED), settings.value(Settings.EFFECTS_MUTED)], [false, false])
	for file in DirAccess.get_files_at(store.dir):
		DirAccess.remove_absolute(store.dir.path_join(file))
	DirAccess.remove_absolute(store.dir)


## 話の流れの場面ごとに鳴る曲の列（[場面, 曲]）。部隊編成へ寄り道したら、出撃準備のあとに [部隊編成, 曲] と、戻った出撃準備を足す。
static func _tracks_through(run: RefCounted, detour := false) -> Array:
	var heard := []
	while not run.is_done():
		var scene: StringName = run.scene()
		heard.append([scene, SceneFlow.music_for(scene, run.data())])
		if detour and scene == SceneFlow.SORTIE:
			# 出撃準備の「部隊編成」と同じ差し込み方（sortie_choice.gd の press_edit_decks）。
			run.insert(SceneFlow.DECKS, DeckDetour.make(DeckRules.VERSUS, "sortie.back", Unit.Side.PLAYER1, run.data().track))
			heard.append([run.scene(), SceneFlow.music_for(run.scene(), run.data())])
			run.advance()
			heard.append([run.scene(), SceneFlow.music_for(run.scene(), run.data())])
		run.advance()
	return heard


## 曲の切り替わりを、流れのとおりに通して見る（Issue #46 の 11/29「読み物のあとの出撃準備で、話の一覧の曲に戻るのは白ける」、
## 11/30「会話中の BGM がチャプター選択とおなじになった？ ストーリーの雰囲気にあった BGM 流さないと」）。
## 見本の話: 話の途中の出撃準備は、直前の会話の曲をそのまま続ける（部隊編成へ寄り道して戻っても）。
func test_story_music_runs_through_the_scenes() -> void:
	var template: RefCounted = preload("res://game/campaign.gd").load_file("res://game/story/_template/story.txt").episodes[1]
	var heard := _tracks_through(Story.run_of(template, Story.default_deck(Story.starting())), true)
	var scenes := heard.map(func(pair: Array) -> StringName: return pair[0])
	assert_eq(scenes, [SceneFlow.TALK, SceneFlow.TALK, SceneFlow.TALK, SceneFlow.TALK, SceneFlow.SORTIE, SceneFlow.DECKS, SceneFlow.SORTIE,
		SceneFlow.TALK, SceneFlow.BATTLE, SceneFlow.TALK, SceneFlow.TALK, SceneFlow.TALK], "見本の話の場面の列")
	for at: int in [4, 5, 6]:
		assert_eq(heard[at][1], heard[3][1], "出撃準備（と寄り道の部隊編成）は、直前の会話の曲を続ける: %s" % [heard])


## 全部の話の全部の場面の [場面, 曲] の表: 会話の場面にも出撃準備にも、画面を選ぶ所の曲（話の一覧の menu など。SoundCatalog.NOT_FOR_STORY）を置かない。
## 会話の曲は、会話の曲（talk_ で始まる）か、対戦より前ならその話の対戦の曲。出撃準備は、直前の会話の曲か（話の頭なら）その話の対戦の曲。
## 話の中で曲が替わりすぎない（場所か空気が替わる所でだけ替える。MAX_SWITCHES 回まで）。表の会話の曲は、どれもどこかの場面で鳴る。
const MAX_SWITCHES := 7
func test_story_scenes_never_play_the_menu_music() -> void:
	var talks := 0
	var heard_tracks := {}
	for episode: RefCounted in Story.all_episodes():
		var through := _tracks_through(Story.run_of(episode, Story.default_deck(Story.starting())), true)
		var fought := false
		var switches := 0
		for i in through.size():
			var scene: StringName = through[i][0]
			var track: StringName = through[i][1]
			heard_tracks[track] = true
			if i > 0 and track != through[i - 1][1]:
				switches += 1
			assert_true(Catalog.has_music(track), "%s: %d 番目の %s の曲 %s が表に無い" % [episode.id, i, scene, track])
			assert_false(Catalog.NOT_FOR_STORY.has(track), "%s: %d 番目の %s で、画面を選ぶ所の曲 %s が鳴る（表 %s）" % [episode.id, i, scene, track, through])
			match scene:
				SceneFlow.TALK:
					talks += 1
					var fits: bool = String(track).begins_with("talk_") or (not fought and track == episode.battle_music())
					assert_true(fits, "%s: %d 番目の会話の曲 %s が、会話の曲でも、この話の対戦の曲でもない" % [episode.id, i, track])
				SceneFlow.SORTIE, SceneFlow.DECKS:
					var before: Array = through[i - 1] if i > 0 else []
					var expected: StringName = before[1] if not before.is_empty() else episode.battle_music()
					assert_eq(track, expected, "%s: %s の曲（通しの列 %s）" % [episode.id, scene, through])
				SceneFlow.BATTLE:
					fought = true
		assert_true(switches <= MAX_SWITCHES, "%s: 曲が %d 回替わる（表 %s）" % [episode.id, switches, through])
	assert_true(talks > 300, "会話の場面を数えきれていない: %d" % talks)
	for track: StringName in Catalog.MUSIC:
		if String(track).begins_with("talk_") and track != Catalog.AFTER_RESULT_MUSIC:  # 対戦モードの決着のあとの曲は、話の外
			assert_true(heard_tracks.has(track), "会話の曲 %s が、どの話の場面でも鳴らない" % track)


## 物語ごとの会話の曲（docs/sound.md の「会話の曲」。Issue #46 の 12/1「同じ作曲家の曲をベースにしたものを同じ物語にまとめる」）:
## 会話と出撃準備の会話の曲は、その物語の組（SoundCatalog.STORY_TALKS）か、相手の主題の静かな形（THEME_TALKS）。
## 主題の相手（番人・亡者）と戦う話は、出撃準備がその主題の静かな形か対戦の曲（会話 → 出撃準備 → 対戦が同じ曲でつながる）。
## 番外の魔物の主題（INTRO_THEMES）の話は、出撃準備から対戦の曲。
func test_each_story_talks_in_its_own_composer() -> void:
	for of_campaign: RefCounted in Story.campaigns():
		var own: Array = Catalog.STORY_TALKS.get(of_campaign.id, [])
		assert_false(own.is_empty(), "%s の会話の曲の組が無い" % of_campaign.id)
		for episode: RefCounted in of_campaign.episodes:
			var battle: StringName = episode.battle_music()
			for pair: Array in _tracks_through(Story.run_of(episode, Story.default_deck(Story.starting()))):
				var track: StringName = pair[1]
				if String(track).begins_with("talk_"):
					assert_true(own.has(track) or Catalog.THEME_TALKS.has(track), "%s: 会話の曲 %s が、この物語の組 %s に無い" % [episode.id, track, own])
				if pair[0] == SceneFlow.SORTIE and Catalog.THEME_TALKS.values().has(battle):
					assert_true(track == battle or Catalog.THEME_TALKS.get(track, &"") == battle, "%s: 出撃準備の曲 %s が、主題 %s の静かな形でない" % [episode.id, track, battle])
				if pair[0] == SceneFlow.SORTIE and Catalog.INTRO_THEMES.has(battle):
					assert_eq(track, battle, "%s: 会話の組と作曲家の違う主題の話は、出撃準備から対戦の曲" % episode.id)


## 話の頭の出撃準備は、話の一覧の曲に戻らず、その話の対戦の曲。
func test_a_sortie_at_the_head_of_an_episode_plays_the_field_music() -> void:
	var episode: RefCounted = preload("res://game/episode.gd").parse("[episode]\ntitle = 出撃から\nmap = ridge_path\n[cast]\n少尉 = ally\n[sortie]\n[battle]\n[talk あと]\nmusic = talk_calm\n少尉: 終わった。\n", "res://probe/sortie_first.txt")
	var run := Story.run_of(episode, Story.default_deck(Story.starting()))
	assert_eq(run.scene(), SceneFlow.SORTIE)
	assert_eq(SceneFlow.music_for(run.scene(), run.data()), episode.battle_music())


## 話のファイルに、画面を選ぶ所の曲を書くと、読み込みが弾く。
func test_episode_files_cannot_use_the_menu_music() -> void:
	for track: StringName in Catalog.NOT_FOR_STORY:
		var episode: RefCounted = preload("res://game/episode.gd").parse("[episode]\ntitle = 曲\nmap = ridge_path\n[cast]\n少尉 = ally\n[talk 朝]\nmusic = %s\n少尉: 朝だ。\n" % track)
		assert_true(Array(episode.problems).any(func(problem: String) -> bool: return problem.contains("「%s」" % track)), "%s を弾かない: %s" % [track, episode.problems])
		assert_true(episode.scenes.all(func(scene: RefCounted) -> bool: return scene.music != track))


## 会話の曲を続ける出撃準備・部隊編成でも、対戦の曲は会話と同じく小さく。
func test_battle_music_carried_into_the_sortie_stays_quiet() -> void:
	assert_eq(SceneFlow.music_offset_db(SceneFlow.SORTIE, &"battle_tense"), Catalog.TALK_BATTLE_DB)
	assert_eq(SceneFlow.music_offset_db(SceneFlow.DECKS, &"battle_tense"), Catalog.TALK_BATTLE_DB)
	assert_eq(SceneFlow.music_offset_db(SceneFlow.SORTIE, &"menu"), 0.0)
