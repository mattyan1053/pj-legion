extends RefCounted
## 増援の組 1 つ（話の [join 名前]。docs/story.md の「増援」）。ノードに依存しない。
## 読むのは episode_joins.gd、使うのは出撃準備（sortie_choice.gd）・戦いの定義（Episode.reinforcements）・台本（tools/story_script.gd）。
## 読む側は欄を名前で読む（鍵の打ち間違いは、読み込みのときに落ちる）。

const TalkLine := preload("res://game/episode/talk_line.gd")


## 組の兵 1 体（[join] の unit の 1 行）。
class Member:
	extends RefCounted
	## 駒の種類（UnitKind.Id）。
	var kind := 0
	## 持ち物。
	var items: Array[Equipment.Id] = []
	## 始めのレベルと経験値。
	var level := 1
	var experience := 0
	## 占めるマスの大きさ（大きい魔物。docs/big-monsters.md）。
	var size := 1
	## 変身の先の種類と大きさ（docs/shifters.md）。変身しなければ -1 と 1。
	var shift_kind := -1
	var shift_size := 1
	## 加わるときの HP（最大 HP に対する割合。100 なら満ちたまま。話のファイルの「hp 40」）。
	var hp_percent := 100

	## 変身の [先の種類, 大きさ]（額の部品が受け取る形）。
	func shift() -> Array:
		return [shift_kind, shift_size]


## 節の名前。
var name := ""
## 0 = 人の軍、1 = 敵の軍（読めなければ -1）。
var side := -1
## いつ加わるか（Moment.Kind。読めなければ -1）と、その値（ターンの数か陣営）。
var trigger := -1
var value := 0
## 兵（書いた順）。
var members: Array[Member] = []
## 置くマス（兵と同じ順。大きい魔物は左上）。
var cells: Array[Vector2i] = []
## 行動済みで加わるか。
var acted := false
## 出撃準備で伏せるか（敵だけ）。
var hidden := false
## 加わったときの台詞。
var says: Array[TalkLine] = []
## 節の見出しの行。
var line := 0
