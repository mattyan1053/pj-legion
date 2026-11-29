extends RefCounted
## 対戦の画面の操作の状態（選んでいる駒、見ている駒、対象を選ぶ途中、確かめの途中、押している途中、再生と CPU の番の途中）。
## ノードに依存しない。対戦の場面（battle_screen.gd）が 1 つ持ち、状態はここを通して変える。
##
## 状態を消すときの単位は、ここに 1 つずつ置く（clear_for_new_battle、clear_after_action、select など）。
## 状態を 1 つ足したら、消す単位のどれに入るかを決めて、ここに足す。場面の側に、消す並びを書き写さない。
## 組み合わせの決まり（見ている駒が選んでいる駒と同じなら見るのをやめる、など）は reconcile に置く。

const NO_CELL := Vector2i(-1, -1)

## 押してから離すまでにマウスがこれより動いたら、クリックではなくドラッグ（視点を回す・傾ける）と見る（px）。
## 回す速さ（感度）は OrbitCamera.drag_sensitivity。
const DRAG_THRESHOLD := 8.0

## 対象を選んでいる途中か。その間は、塗るのは対象のマスだけで、クリックは対象を選ぶ（ほかのマスなら、やめる）。
## NONE でも、赤・緑のマスを直接クリックすれば攻撃・回復できる（メニューの「攻撃」「回復」は、相手だけを見せる近道）。
enum Mode { NONE, ATTACK, HEAL, SKILL }

## 戻す（右クリック・Esc）で、次に何をするか（back）。
enum Back {
	NOTHING,  ## 戻すものが無い
	DONE,  ## ここで戻した（確かめ・閲覧・対象を選ぶ途中をやめた）。場面は表示を作り直す
	UNDO_MOVE,  ## 動いたあと。場面が移動の取り消しを行う
	DESELECT,  ## 選択（とマスの情報、ターン終了の確かめ）をやめる。場面が select(0) を通す
	UNPIN_ALL,  ## 表示したままにしている範囲（pinned_ids）を、ここで全部外した。場面は表示を作り直す
}

## 選んでいる駒（行動させる駒）の番号。0 なら選んでいない。
var selected_id := 0
## 見ている（閲覧している）駒の番号。選んでいる駒とは別に持つ。
## 見ている間は、その駒の動ける範囲と脅威範囲を塗り、選択・移動・対象を選ぶ途中はそのまま残す。0 なら見ていない。
var inspected_id := 0
## クリックして情報を出しているマス（駒のいないマス。無ければ NO_CELL）。
var inspected_cell := NO_CELL
## 攻撃範囲を表示したままにしている（ピン留めした）駒の番号（留めた順）。行動や番が変わっても残る。
## 倒れた駒は、場面が外す（drop_missing_pins）。
var pinned_ids: Array[int] = []
var mode := Mode.NONE
## 確かめ（ターン終了・必殺技）を始めてから、この間（ミリ秒）は 2 回目を受け付けない。
## ダブルクリックや、キーの連打で、確かめを飛ばさないため。
const CONFIRM_GUARD_MSEC := 400

## 未行動の駒を残したままターンを終えるかを、もう一度押して確かめている途中か。
var confirming_end := false
## 必殺技を使うかを、もう一度押して確かめている途中か（対象を選ばず、取り消せないので、1 回では使わない）。
var confirming_ult := false
## このターンの残りを CPU に任せる（おまかせ）かを、もう一度押して確かめている途中か（取り消せないので、1 回では任せない）。
var confirming_auto := false
## 相手を選んでいる途中の手札の札（Card.Id。無ければ -1。docs/hand-cards.md）と、駒を動かす札で、もう選んだ駒のマス。
## 相手を選ばない札は、card に入っている間が「もう一度押すと使う」の確かめ。
var card := -1
var card_target := NO_CELL
## 構え（札を 1 枚捨てて、味方 1 体に構えを付ける）を選んでいる途中か。途中の間、card は捨てる札（まだなら -1）。
var bracing := false
## いまの確かめを始めた時刻（ミリ秒。場面が渡す時計の値）。
var confirm_started_msec := 0
## マウスが乗っているメニューの項目（乗っていなければ空の名前）。その項目の説明を、左下の枠に出す。
## 画面（battle_hud.gd）が知らせるマウスの位置を写すだけなので、消す単位には入れない。
var menu_hover_id := &""

## 左ボタンを押した場所と、押している途中か、そこが駒のいるマスか、押してからドラッグになったか。
var press_position := Vector2.ZERO
var pressing := false
var press_on_unit := false
## いま押しているのが、ダブルクリックの 2 回目か（離したときに、クリックの代わりにダブルクリックとして扱う）。
var press_double := false
var dragging := false

## イベントを再生している途中か。この間は、操作を受け付けない。
var busy := false
## CPU の番を進めている途中か（行動と行動の間の待ち時間も含む）。この間は、操作を受け付けない。
var cpu_running := false


# ---- 消す単位 ----


## 新しい対戦を始める: 選択・閲覧・対象を選ぶ途中・確かめ・押している途中を、前の対戦から持ち越さない
## （駒の番号は対戦ごとに 1 から振り直すので、前の対戦の番号を残すと、別の駒を指す）。
func clear_for_new_battle() -> void:
	selected_id = 0
	inspected_id = 0
	inspected_cell = NO_CELL
	mode = Mode.NONE
	confirming_end = false
	confirming_ult = false
	confirming_auto = false
	pinned_ids.clear()
	clear_card()
	cancel_press()


## 行動をルールに渡した: 閲覧・マスの情報・対象を選ぶ途中・確かめをやめる（盤が変わるので）。選んでいる駒は、再生のあとに決める（settle_after_action）。
func clear_after_action() -> void:
	clear_card()
	mode = Mode.NONE
	inspected_id = 0
	inspected_cell = NO_CELL
	confirming_end = false
	confirming_ult = false
	confirming_auto = false


## 行動の再生が終わったあとに、選んでいる駒を決める。
## - CPU の番は、選べることを出さない。
## - 進化先を選ぶ駒がいれば（決着していなければ）、選ぶまでその駒を見せる（evolving_id）。
## - 動いたあと（acting_id）は、その駒のまま。続けて攻撃・回復・待機・取り消しを選ぶ。
## - そのほかは選択を外す。ただし、移動の取り消しと必殺技（駒の行動ではない）なら、選んでいた駒はそのまま（keeps_selection）。
func settle_after_action(cpu_turn: bool, evolving_id: int, acting_id: int, keeps_selection: bool) -> void:
	if cpu_turn:
		selected_id = 0
	elif evolving_id != 0:
		selected_id = evolving_id
	elif acting_id != 0:
		selected_id = acting_id
	elif not keeps_selection:
		selected_id = 0


## 駒を選ぶ（0 なら選ぶのをやめる）。閲覧・マスの情報・対象を選ぶ途中・確かめはやめる。選ぶ駒が変わったかを返す。
func select(unit_id: int) -> bool:
	var changed := unit_id != selected_id
	clear_card()
	selected_id = unit_id
	inspected_id = 0
	inspected_cell = NO_CELL
	mode = Mode.NONE
	confirming_end = false
	confirming_ult = false
	confirming_auto = false
	return changed


## 手札の札を選び、相手を選び始める（選択・閲覧・ほかの確かめはやめる）。now_msec は、いまの時刻（ミリ秒）。
func choose_card(id: int, now_msec: int) -> void:
	select(0)
	card = id
	confirm_started_msec = now_msec


## 札の相手を選ぶのをやめる。
func clear_card() -> void:
	card = -1
	card_target = NO_CELL
	bracing = false


## 構えを選び始める（選択・閲覧・ほかの確かめはやめる）。捨てる札を選ぶ所から。
func start_bracing() -> void:
	select(0)
	bracing = true


## 駒を見る（閲覧）。選んでいる駒、動いたあとの状態、対象を選ぶ途中は、そのまま残す。0 なら見るのをやめる。
func inspect(unit_id: int) -> void:
	inspected_id = unit_id
	confirming_end = false


## 駒のそばのメニューの項目を押した: 必殺技の確かめと閲覧をやめて、選んでいる駒の行動へ戻る。
func focus_selected() -> void:
	confirming_ult = false
	inspected_id = 0


## 必殺技を使うかを確かめ始める（ほかの確かめと、対象を選ぶ途中はやめる）。now_msec は、いまの時刻（ミリ秒）。
func start_confirming_ult(now_msec: int) -> void:
	clear_card()
	confirming_ult = true
	confirming_end = false
	confirming_auto = false
	mode = Mode.NONE
	confirm_started_msec = now_msec


## このターンの残りを CPU に任せるかを、確かめ始める（ほかの確かめと、対象を選ぶ途中はやめる）。now_msec は、いまの時刻（ミリ秒）。
func start_confirming_auto(now_msec: int) -> void:
	clear_card()
	confirming_auto = true
	confirming_end = false
	confirming_ult = false
	mode = Mode.NONE
	confirm_started_msec = now_msec


## 未行動の駒を残したままターンを終えるかを、確かめ始める（ほかの確かめはやめる）。now_msec は、いまの時刻（ミリ秒）。
func start_confirming_end(now_msec: int) -> void:
	clear_card()
	confirming_end = true
	confirming_ult = false
	confirming_auto = false
	confirm_started_msec = now_msec


## 確かめを始めた直後で、2 回目をまだ受け付けないか（CONFIRM_GUARD_MSEC）。
func confirm_guarded(now_msec: int) -> bool:
	return now_msec - confirm_started_msec < CONFIRM_GUARD_MSEC


## 戻す（右クリック・Esc）。必殺技の確かめ、閲覧、対象を選ぶ途中の順に、1 つだけやめる。
## そのどれでもなければ、動いたあと（moving）なら移動の取り消し、選択・マスの情報・ターン終了の確かめがあれば選ぶのをやめる。
## それも無ければ、表示したままにしている範囲を全部外す。
## 何をするか（Back）を返す。DONE のときは、ここでもうやめている。
func back(moving: bool) -> Back:
	if confirming_ult:
		confirming_ult = false
		return Back.DONE
	if confirming_auto:
		confirming_auto = false
		return Back.DONE
	if bracing:
		if card != -1:
			card = -1  # 構える兵を選ぶ途中なら、捨てる札を選ぶ所へ戻る
		else:
			clear_card()
		return Back.DONE
	if card != -1:
		if card_target != NO_CELL:
			card_target = NO_CELL  # 動かす先を選ぶ途中なら、駒を選ぶ所へ戻る
		else:
			clear_card()
		return Back.DONE
	if inspected_id != 0:
		inspect(0)  # 見るのをやめて、元の行動の途中へ戻る
		return Back.DONE
	if mode != Mode.NONE:
		mode = Mode.NONE
		return Back.DONE
	if moving:
		return Back.UNDO_MOVE
	if selected_id != 0 or inspected_cell != NO_CELL or confirming_end:
		return Back.DESELECT
	if not pinned_ids.is_empty():
		pinned_ids.clear()
		return Back.UNPIN_ALL
	return Back.NOTHING


# ---- 範囲のピン留め ----


## 駒 unit_id の範囲を、表示したままにする・やめる（切り替え）。留めたかを返す。
func toggle_pin(unit_id: int) -> bool:
	if pinned_ids.has(unit_id):
		pinned_ids.erase(unit_id)
		return false
	pinned_ids.append(unit_id)
	return true


## もう盤にいない駒（倒れた駒）のピンを外す。exists は、駒の番号を受けて、盤にいるかを返す。
func drop_missing_pins(exists: Callable) -> void:
	pinned_ids = pinned_ids.filter(func(id: int) -> bool: return exists.call(id))


# ---- 組み合わせの決まり ----


## 表示を作り直す前に、いまの盤では成り立たない組み合わせを外す。引数は、場面がルールに問い合わせた、いまの盤のこと。
## - CPU の番を進めている途中か、必殺技を使えなければ（can_ult）、必殺技の確かめをやめる。
## - 選んでいる駒がいなくなったら（selected_exists）、選択を外す。
## - 対象を選ぶ途中は、選んでいる駒が行動できない・決着した・CPU の番（cpu_turn）・選べる対象が無くなったら、やめる。
## - 駒を選んでいれば、マスの情報は出さない。
## - 見ている駒がいなくなったか、決着したか、見ている駒が選んでいる駒と同じなら、見るのをやめる。
func reconcile(
	selected_exists: bool, selected_can_act: bool, inspected_exists: bool, over: bool, cpu_turn: bool,
	can_ult: bool, can_attack: bool, can_heal: bool, can_skill: bool
) -> void:
	if cpu_running or not can_ult:
		confirming_ult = false
	if cpu_running or cpu_turn:
		confirming_auto = false
	if not selected_exists:
		selected_id = 0
	if not selected_exists or over or cpu_turn or not selected_can_act:
		mode = Mode.NONE
	elif mode == Mode.SKILL and not can_skill:
		mode = Mode.NONE
	elif mode == Mode.ATTACK and not can_attack:
		mode = Mode.NONE
	elif mode == Mode.HEAL and not can_heal:
		mode = Mode.NONE
	if selected_exists:
		inspected_cell = NO_CELL
	if not inspected_exists or over or inspected_id == selected_id:
		inspected_id = 0


# ---- 押している途中（左ボタン） ----


## 左ボタンを押した。押しただけでは何もしない（離すまでに動かなければクリック、動けばドラッグ。駒の上で押したときは、いつもクリック）。
## double はダブルクリックの 2 回目の押し（OS の間隔で決まる）。
func press(position: Vector2, on_unit: bool, double := false) -> void:
	pressing = true
	dragging = false
	press_position = position
	press_on_unit = on_unit
	press_double = double


## 左ボタンを離した。押している途中で、ドラッグにならなかったなら、クリックとして真を返す。
func release() -> bool:
	if not pressing:
		return false
	pressing = false
	var click := not dragging
	dragging = false
	return click


## 押している途中のマウスが position へ動いた。視点を動かす（ドラッグ）なら真を返す。
func drag(position: Vector2) -> bool:
	if press_on_unit:
		return false
	if not dragging and position.distance_to(press_position) > DRAG_THRESHOLD:
		dragging = true
	return dragging


## 押している途中の操作をやめる（メニュー・ログを開いた、ボタンを帯やメニューの上で離した、新しい対戦）。
func cancel_press() -> void:
	pressing = false
	dragging = false
