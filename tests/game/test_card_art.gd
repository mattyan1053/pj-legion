extends "res://tests/base_test.gd"
## 札の絵（game/card_art.gd）。札を足して絵を書き忘れると、既定の絵（爆発）で黙って入るので、ここで落とす。

const CARD_ART := "res://game/card_art.gd"


## どの札にも、CardArt.draw の match に自分の絵の枝（`Card.Id.<名前>:`）がある。
func test_every_card_has_its_own_art() -> void:
	var source := FileAccess.get_file_as_string(CARD_ART)
	for card in Card.all():
		var name: String = Card.Id.find_key(card)
		var branch := RegEx.create_from_string("\\n\\t\\t(?:[A-Za-z_.]+, )*Card\\.Id\\.%s(?:, [A-Za-z_.]+)*:" % name)
		assert_true(branch.search(source) != null, "札の絵が無い（爆発の絵になる）: %s" % name)
