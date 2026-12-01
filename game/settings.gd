extends RefCounted
## 遊ぶ人ごとの設定（マウスの感度など）。項目の並び・範囲・既定の値と、いまの値を持つ。ノードに依存しない。
##
## 画面（settings_panel.gd）は ITEMS から行を作るので、項目を足すのは ITEMS に 1 つ足し、効かせる側
## （操作と再生は battle_screen/screen_overlays.gd の _apply_settings、音は sound.gd の apply_settings）に 1 行足すだけで済む。
##
## 取っておくのは save_store.gd（user:// の JSON）。読めないファイル・知らない項目・型の違う値・範囲の外の値は、
## 既定の値に戻すか、範囲に収める（起動を止めない）。

const Text := preload("res://game/text.gd")
const SaveFormat := preload("res://game/save_format.gd")

## 値が変わった（key は項目の名前）。
signal changed(key: StringName)

enum Kind { SLIDER, TOGGLE, CHOICE }

## save_store.gd で置くまとまりの名前と、中身の形の版（形を変えたら上げ、_migrate に読み替えを足す）。
const STORE_NAME := "settings"
const FORMAT_VERSION := 3

const MOUSE_SENSITIVITY := &"mouse_sensitivity"
const INVERT_VERTICAL_DRAG := &"invert_vertical_drag"
const CPU_PLAYBACK_SPEED := &"cpu_playback_speed"
const MASTER_VOLUME := &"master_volume"
const MUSIC_VOLUME := &"music_volume"
const EFFECTS_VOLUME := &"effects_volume"
const MUSIC_MUTED := &"music_muted"
const EFFECTS_MUTED := &"effects_muted"
const MUSIC_SET := &"music_set"
const ARRANGEMENT := &"arrangement"
const SHOW_MINIMAP := &"show_minimap"
const FULLSCREEN := &"fullscreen"
const SCREEN_EFFECTS := &"screen_effects"
const PIECE_OUTLINE := &"piece_outline"

## 項目（画面に並べる順）。
## - key: 名前（ファイルにも、この名前で書く）。section: 画面の区分の見出し。label: 項目の名前。note: 短い説明。
## - kind が SLIDER: 整数の min〜max を step 刻みで。unit は数のあとに付ける文字。
## - kind が TOGGLE: オン・オフ（bool）。
## - kind が CHOICE: choices（[値, 名前] の列）から 1 つ。
## - default: 既定の値。
## - mute（SLIDER だけ）: その行に置く「消す・戻す」のボタンの項目（TOGGLE）。paired の付いた項目は、自分の行を作らず、その行のボタンになる。
const ITEMS: Array[Dictionary] = [
	{
		"key": MOUSE_SENSITIVITY, "section": "settings.section.control", "label": "settings.mouse_sensitivity",
		"note": "settings.mouse_sensitivity.note",
		"kind": Kind.SLIDER, "min": 25, "max": 300, "step": 5, "unit": "%", "default": 100,
	},
	{
		"key": INVERT_VERTICAL_DRAG, "section": "settings.section.control", "label": "settings.invert_vertical_drag",
		"note": "settings.invert_vertical_drag.note",
		"kind": Kind.TOGGLE, "default": false,
	},
	{
		"key": CPU_PLAYBACK_SPEED, "section": "settings.section.playback", "label": "settings.cpu_playback_speed",
		"note": "settings.cpu_playback_speed.note",
		"kind": Kind.CHOICE, "choices": [[1, "settings.cpu_playback_speed.normal"], [2, "settings.cpu_playback_speed.fast"], [3, "settings.cpu_playback_speed.faster"]], "default": 1,
	},
	{
		"key": MASTER_VOLUME, "section": "settings.section.sound", "label": "settings.master_volume",
		"note": "settings.master_volume.note",
		"kind": Kind.SLIDER, "min": 0, "max": 100, "step": 5, "unit": "%", "default": 80,
	},
	{
		"key": MUSIC_VOLUME, "section": "settings.section.sound", "label": "settings.music_volume",
		"note": "settings.music_volume.note",
		"kind": Kind.SLIDER, "min": 0, "max": 100, "step": 5, "unit": "%", "default": 70, "mute": MUSIC_MUTED,
	},
	{
		# BGM の音量の行の、消す・戻すのボタン（音量の値はそのまま）。
		"key": MUSIC_MUTED, "section": "settings.section.sound", "label": "settings.music_volume",
		"kind": Kind.TOGGLE, "default": false, "paired": true,
	},
	{
		"key": EFFECTS_VOLUME, "section": "settings.section.sound", "label": "settings.effects_volume",
		"note": "settings.effects_volume.note",
		"kind": Kind.SLIDER, "min": 0, "max": 100, "step": 5, "unit": "%", "default": 80, "mute": EFFECTS_MUTED,
	},
	{
		# 効果音の音量の行の、消す・戻すのボタン（音量の値はそのまま）。
		"key": EFFECTS_MUTED, "section": "settings.section.sound", "label": "settings.effects_volume",
		"kind": Kind.TOGGLE, "default": false, "paired": true,
	},
	{
		# 値は sound_catalog.gd の MUSIC_SETS の番号。聴き比べのための候補の曲（docs/sound.md の「BGM の組」）。
		"key": MUSIC_SET, "section": "settings.section.sound", "label": "settings.music_set",
		"note": "settings.music_set.note",
		"kind": Kind.CHOICE, "choices": [[0, "settings.music_set.current"], [1, "settings.music_set.a"], [2, "settings.music_set.b"], [3, "settings.music_set.c"], [4, "settings.music_set.arrangement"]], "default": 0,
	},
	{
		# 値は sound_catalog.gd の ARRANGEMENT_SETS の番号。BGM の組が「編曲」のときに鳴らす版（docs/sound.md の「BGM の組」）。
		# 選択肢は 1 行に 7 つまでしか収まらないので、組とは別の行にした。
		"key": ARRANGEMENT, "section": "settings.section.sound", "label": "settings.arrangement",
		"note": "settings.arrangement.note",
		"kind": Kind.CHOICE, "choices": [[0, "settings.arrangement.winter_peak4"], [1, "settings.arrangement.summer_peak"], [2, "settings.arrangement.summer_storm"]], "default": 0,
	},
	{
		"key": FULLSCREEN, "section": "settings.section.screen", "label": "settings.fullscreen",
		"note": "settings.fullscreen.note",
		"kind": Kind.TOGGLE, "default": false,
	},
	{
		"key": SHOW_MINIMAP, "section": "settings.section.screen", "label": "settings.show_minimap",
		"note": "settings.show_minimap.note",
		"kind": Kind.TOGGLE, "default": true,
	},
	{
		# 光るものの光のにじみ、物の合わせ目の陰、色の調子（stage_look.gd）。古めの PC で重いときに切る。
		"key": SCREEN_EFFECTS, "section": "settings.section.screen", "label": "settings.screen_effects",
		"note": "settings.screen_effects.note",
		"kind": Kind.TOGGLE, "default": true,
	},
	{
		# 盤の駒・会話の姿の縁取り（piece_style.gd）。地面や範囲の色の上で、駒の形を見分けやすくする。
		"key": PIECE_OUTLINE, "section": "settings.section.screen", "label": "settings.piece_outline",
		"note": "settings.piece_outline.note",
		"kind": Kind.TOGGLE, "default": false,
	},
]

var _values := {}
## 読んだファイルの版と、知らない名前の設定（新しい版の exe が足したもの。書くときに戻す。save_format.gd）。
var _read_version := FORMAT_VERSION
var _kept := {}
## 取っておく先（null なら取っておかない。検査・自動の対戦・スクリーンショットでは null にする）。
var store: RefCounted


func _init() -> void:
	reset_all()


## 項目の定義（ITEMS の 1 つ）。無ければ空。
static func item(key: StringName) -> Dictionary:
	for entry in ITEMS:
		if entry["key"] == key:
			return entry
	return {}


static func keys() -> Array[StringName]:
	var found: Array[StringName] = []
	for entry in ITEMS:
		found.append(entry["key"])
	return found


func value(key: StringName) -> Variant:
	return _values.get(key)


## key の値を value にする（範囲に収め、刻みにそろえる。型が違えば何もしない）。変わったら changed を出す。
func set_value(key: StringName, new_value: Variant) -> void:
	var entry := item(key)
	if entry.is_empty():
		return
	var normalized: Variant = normalize(entry, new_value)
	if normalized == null or normalized == _values.get(key):
		return
	_values[key] = normalized
	changed.emit(key)


func default_value(key: StringName) -> Variant:
	return item(key).get("default")


func is_default(key: StringName) -> bool:
	return _values.get(key) == default_value(key)


func reset(key: StringName) -> void:
	set_value(key, default_value(key))


func reset_all() -> void:
	for entry in ITEMS:
		if _values.get(entry["key"]) != entry["default"]:
			_values[entry["key"]] = entry["default"]
			changed.emit(entry["key"])


## 項目 entry に入れられる形に直した値。直せない（型が違う、選択肢に無い）なら null。
static func normalize(entry: Dictionary, raw: Variant) -> Variant:
	match entry["kind"]:
		Kind.SLIDER:
			if typeof(raw) not in [TYPE_INT, TYPE_FLOAT] or is_nan(float(raw)) or is_inf(float(raw)):
				return null
			var step: int = entry["step"]
			var snapped := int(roundf((float(raw) - entry["min"]) / step)) * step + int(entry["min"])
			return clampi(snapped, entry["min"], entry["max"])
		Kind.TOGGLE:
			return raw if typeof(raw) == TYPE_BOOL else null
		Kind.CHOICE:
			if typeof(raw) not in [TYPE_INT, TYPE_FLOAT]:
				return null
			for choice: Array in entry["choices"]:
				if is_equal_approx(float(choice[0]), float(raw)):
					return choice[0]
			return null
	return null


## 値の見せ方（スライダーの横の文字など）。
static func value_text(entry: Dictionary, shown: Variant) -> String:
	match entry["kind"]:
		Kind.SLIDER:
			return "%d%s" % [shown, entry.get("unit", "")]
		Kind.TOGGLE:
			return Text.t("settings.on") if shown else Text.t("settings.off")
		Kind.CHOICE:
			for choice: Array in entry["choices"]:
				if choice[0] == shown:
					return Text.t(choice[1])
	return str(shown)


## ファイルに書く形（名前 -> 値）。
func to_dict() -> Dictionary:
	var data := {}
	for entry in ITEMS:
		data[String(entry["key"])] = _values[entry["key"]]
	return SaveFormat.with_unknown(data, _kept)


## ファイルから読んだ形（名前 -> 値）を入れる。無い・直せない値は既定の値にする。
## 知らない名前は、読んだファイルの版が新しければ（新しい版の exe が足した設定）使わずに残し、書くときに戻す。
## 版が同じか古ければ、やめた設定なので捨てる（save_format.gd）。
func from_dict(data: Dictionary) -> void:
	var known := ITEMS.map(func(entry: Dictionary) -> String: return String(entry["key"]))
	_kept = SaveFormat.unknown(data, known, _read_version, FORMAT_VERSION)
	for entry in ITEMS:
		var raw: Variant = data.get(String(entry["key"]))
		var normalized: Variant = normalize(entry, raw) if raw != null else null
		set_value(entry["key"], normalized if normalized != null else entry["default"])


## store から読む（無い・読めないなら、既定の値のまま）。
func load_saved() -> void:
	if store == null:
		return
	var saved: Dictionary = store.read(STORE_NAME)
	if saved.is_empty():
		return
	_read_version = saved["version"]  # from_dict が、知らない名前を残すかを決める
	from_dict(_migrate(saved["version"], saved["data"]))


## store へ書く。書けたかを返す（store が無ければ偽）。新しい版のファイルを読んでいたら、その版のまま書く。
func save() -> bool:
	return store != null and store.write(STORE_NAME, SaveFormat.written_version(_read_version, FORMAT_VERSION), to_dict())


## 版 version の中身を、いまの形に読み替える。
## - 版 1 → 2: 「音を消す」（mute。全体を消す）をやめ、BGM と効果音の行ごとの消す・戻すにした。mute がオンなら、両方を消した形にする。
## - 版 2 → 3: 編曲の版から山3（0 番）を外した（Issue #46 の 12/1「山４いいんじゃない？これでいこう」）。山3 は山4 に、ほかは 1 つ前の番号に。
## 新しい版（この版より後のもので書かれた）でも、知っている名前は読み、知らない名前は残す（from_dict）。
static func _migrate(version: int, data: Dictionary) -> Dictionary:
	var moved := data.duplicate()
	if version < 2 and moved.has("mute"):
		if moved["mute"] is bool and moved["mute"]:
			moved[String(MUSIC_MUTED)] = true
			moved[String(EFFECTS_MUTED)] = true
		moved.erase("mute")
	var arrangement: Variant = moved.get(String(ARRANGEMENT))
	if version < 3 and (arrangement is int or arrangement is float):
		moved[String(ARRANGEMENT)] = maxi(int(arrangement) - 1, 0)
	return moved
