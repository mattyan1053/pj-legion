class_name PileChoiceAction
extends BattleAction
## 番の始めに山が 0 枚だったプレイヤーが、山をどうするかを選ぶ（docs/hand-cards.md の「山が尽きたとき」）。
## rebuild なら、手札を除く捨て札を全部混ぜて山に戻し、軽いペナルティを受けて引く。でなければ、何も引かずに重いペナルティを受ける。
## 選ぶのを待っている間（Battle.pile_choice）は、これのほかの行動を受け付けない。

var rebuild: bool


func _init(rebuilds: bool) -> void:
	rebuild = rebuilds


func is_valid(battle: Battle) -> bool:
	return battle.pile_choice != -1 and battle.pile_choice == battle.phase


func execute(battle: Battle) -> Array[BattleEvent]:
	return Hand.choose_pile(battle, rebuild)
