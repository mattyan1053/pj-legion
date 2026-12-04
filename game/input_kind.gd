extends Node
## 最後に使った入力が、キーボードかマウスか（docs/keyboard.md の「操作の案内の札」）。
## 画面の案内の札（key_marks.gd）と、窓を開いたときの最初の選びを、それに合わせる。
## アプリの入口（app.gd）が 1 つ持ち、窓に届く入力を、どの画面が受けるより前に見て覚えるだけ（入力は食わない。Window.window_input）。
## 読む側は InputKind.keys を見る。

## 最後の入力がキーボードか（始めはマウス）。
static var keys := false


func _ready() -> void:
	get_window().window_input.connect(func(event: InputEvent) -> void: note(event))


## event を見て、最後の入力を覚え直す。キーを押した・離したならキーボード、マウスを本当に動かした・ボタンを押したならマウス。替わったら真。
static func note(event: InputEvent) -> bool:
	var was := keys
	if event is InputEventKey:
		keys = true
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		keys = false
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).relative != Vector2.ZERO:
		keys = false
	return keys != was
