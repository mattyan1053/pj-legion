extends SceneTree
const Story := preload("res://game/story.gd")
func _init() -> void:
	for campaign: RefCounted in Story.campaigns():
		for episode: RefCounted in campaign.episodes:
			if episode.id == StringName(OS.get_cmdline_user_args()[0]):
				var battle: Battle = Story.first_battle(episode).make_setup(1).create_battle()
				for unit: Unit in battle.units:
					print(unit.side, " ", UnitKind.Id.keys()[unit.kind], " ", unit.cell, " size ", unit.size)
	quit()
