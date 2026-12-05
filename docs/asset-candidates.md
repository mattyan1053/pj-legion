# 素材の候補（変身する種族と、機械の国）

構想 `docs/concept-shifters-machines.md` の「3. 素材」が「足りない」とした姿と音を、探して並べた表。
**人間が「使う」「使わない」を決めるためのカタログ**で、ここに書いたものはまだ画面のどこにも出ていない（入れたものも、使うのは次の仕事）。
案が決まったら、使うものは機能の文書と `assets/` の README に移し、この文書は消す。

- 探した日: 2026-11-30。CC0 を先に探し、CC BY などは候補に書くだけで入れていない。外の AI の道具は使っていない。
- **入れたもの**は、いまの素材と同じ作者・同じ絵柄で CC0 のものだけ（要るモデル・音だけ。パックを丸ごとは入れていない）。
  出どころとライセンスは各 `assets/<出どころ>/README.md` と `LICENSE.txt`、クレジットは `game/credits.csv`。
- 見られたホスト: opengameart.org、github.com（KayKit のリポジトリ）。
  **見られなかったホスト**: quaternius.com・poly.pizza（Quaternius の新しいパックの配り元）、kaylousberg.itch.io（KayKit の itch だけのパック）、
  kenney.nl（403）、freesound.org。ここにしか無いものは確かめていない。

## いまの素材の絵柄（並べる基準）

| 素材 | 形 | 粗さ | 骨組みと動き |
| --- | --- | --- | --- |
| KayKit の人形（兵・将・骸骨） | 頭の大きい 2 頭身。絵 1 枚で塗る | 1 体 7,000 三角形ほど | 骨 41 本で共通。動き 76〜95（歩く・殴る・倒れるがそろう） |
| Quaternius の魔物（大蝙蝠・ほつれ・糸喰い） | 角ばった低い面。面ごとの単色 | 1 体 1,300 三角形ほど | 魔物ごとに別の骨。動き 4〜5 |
| Quaternius のかわいい魔物（殻蟹・糸茸） | 丸い体に大きな目。絵 1 枚で塗る | 1 体 1,000〜1,800 三角形 | 骨 11 本で共通。動き 10 |

素材に無い動きは、いまの仕組みが代わりの動き（`game/looks/unit_body.gd`）で埋める（糸茸・糸針と同じ）。

## 並べた絵

いまの兵（KayKit の Knight）と並べた。コンテナのソフトウェア描画で、色替えはどれも実行時（ファイルは変えていない）。
絵は PR #687 の本文に貼ってある（`screenshots` ブランチの `pr-687/`）。左から、いまの兵・骸骨兵・糸喰い・殻蟹と、狼（灰・黒）・Demon・YellowDragon / 竜の大きさ比べ / Robot（元の色・真鍮・殴る・倒れた姿） / 真鍮の Robot と砲・歯車の台・塔・水車小屋・製材所。

## 候補の表

「入れた」の列: **入れた** = `assets/` にある / 候補 = 入れていない（理由つき）。

### 魔人（角と翼の人型）

| 候補 | 出どころ・ライセンス | 中身 | いまの兵と並べて | 足りない動き | 入れた |
| --- | --- | --- | --- | --- | --- |
| Demon（Textured Cute Monster Pack） | Quaternius。https://opengameart.org/content/textured-cute-monster-pack 。CC0（ページと、同じ作者の zip の CC0 の文） | 角のある赤い丸い魔物。1,640 三角形、骨 11。動き 10（Idle・Walk・Bite_Front・HitRecieve・Death ほか） | 殻蟹・糸茸と同じパックなので、魔物の中では浮かない。**人型ではない**（丸い頭だけの体）。小悪魔・使い魔には合うが、魔人の長には軽い | なし（歩く・噛む・倒れるがある） | **入れた**（`assets/quaternius/cute/`） |
| GreenDemon（同じパック） | 同上 | Demon の緑で角の短い版 | 同上 | なし | 候補（Demon の色替えで足りる） |

**見つからなかったもの**: CC0 で、角と翼のある**人型**の魔人（動きつき）。Quaternius の「Ultimate Monsters」などにあるかもしれないが、配り元（quaternius.com・poly.pizza）に届かず確かめていない。

**探し直した（2026-12-05）**: 魔人の代役（小魔・狼）を置き換えるために探し直したが、**合うものが無く、入れていない**。いまも代役のまま。
届いたのは opengameart.org と github.com の git だけ（quaternius.com・poly.pizza・kaylousberg.itch.io・Google Drive は名前が引けず、kenney.nl は 403）。

| 見た候補 | 出どころ | 合わなかった訳 |
| --- | --- | --- |
| Demon・BlueDemon（Quaternius「Ultimate Monsters」の写し） | 第三者の github のリポジトリ（`511action/descent-3d-assets`）。ライセンスの文が無く、説明に「public domain」とだけ | 絵柄は合いそうだが、**配り元のページでライセンスを確かめられない**（配り元に届かない）。まとめた人と作者が違うので入れない。配り元に届けば、いちばんの候補 |
| Glutton Demon | opengameart（Teh_Bucket。FreeDoom 向け） | 写実の魔物で 9,000 三角形。法線の絵つき。2 頭身の駒から浮く |
| Fat Demon・Exploding Spider-Demon | opengameart（Lucian Pavel） | 骨が無い（動かない）。人型でない |
| Demon Statue | opengameart（yd） | 像（`.blend`）。骨も動きも無い |
| Low Spec Burger Demon | opengameart（pistachio） | 冗談のモデル（266 三角形）。骨が無い |
| Gargoyle Statue（Grab3D） | 第三者の github のまとめ（`oosawak/cc0-monsters`）。CC0 | 台に座った像で骨が無い。PBR の絵 2048px で絵柄が違う。作りに AI の道具を使っている（リグ付きの体は Meshy の自動の骨） |
| KayKit Halloween Bits | github（KayKit。CC0） | 墓・かぼちゃなどの小物だけで、体が無い |

次に探すなら: 配り元に届く環境で Quaternius の「Ultimate Monsters」（Demon）を確かめる。それまでは上の「代用の案」（KayKit の人形に、角と翼をコードで組んで付ける）が、素材を足さずに魔人へ寄せる道。

代用の案:
- **人の姿の長のまま魔人にする。** KayKit の Knight か Mage の体を黒と深い赤に塗り、角（円錐 2 つ）と翼（大蝙蝠の翼の形の板、または面を 2 枚）をコードで組んで頭と背の骨に付ける（骸骨旗手の旗・糸針をコードで組んだのと同じ道）。
  動きは KayKit の 76 がそのまま使える。
- 変身の後の姿を Demon にする。2x2 なら 1.4 倍ほど（並べた絵の「Demon を1.4倍」）。人型でないので「魔に呑まれた」見え方になる。

### 狼・狼に変わる人

| 候補 | 出どころ・ライセンス | 中身 | いまの兵と並べて | 足りない動き | 入れた |
| --- | --- | --- | --- | --- | --- |
| Wolf（Animal Pack Vol.2） | Quaternius。https://opengameart.org/content/animated-animales-low-poly 。CC0（ページ） | 四つ足の狼。622 三角形、骨 34。面は白の 1 色 | 角ばった面で、糸喰い・大蝙蝠と同じ作り。KayKit の 2 頭身とは比が違う（本物の比の獣）が、大蝙蝠と同じく魔物の側なので並べて浮くほどではない。白のままは目立つので、灰・黒に塗る（絵で確かめた） | **Idle と Walking の 2 つだけ。** 噛む・被弾・倒れるは代わりの動きで埋める（前へ跳ねる・揺れる・横に倒れる） | **入れた**（`assets/quaternius/animals/`） |
| Dog（同じパック） | 同上 | 犬。Wolf と同じ骨 | 同上 | 同上 | 候補（夜の獣を 2 種にするなら） |
| [Animated] Wolf | https://opengameart.org/content/animated-wolf 。**CC BY 4.0** | 低い面の狼、動きつき | 未確認（取っていない） | — | 候補（CC BY） |
| Low Poly Wolf | https://opengameart.org/content/low-poly-wolf 。**CC BY 3.0** | `.blend` | 未確認 | — | 候補（CC BY） |
| Wolf monsters animated | https://opengameart.org/content/wolf-monsters-animated 。**CC BY-SA 3.0 / 4.0** | 狼の魔物 2 種 | 未確認 | — | 候補（CC BY-SA） |

**見つからなかったもの**: CC0 で、噛む・倒れる動きのある狼。人と狼の間の姿（狼男）。
Quaternius の「Ultimate Animated Animal Pack」に動きの多い狼があるはずだが、配り元に届かず確かめていない。

代用の案（狼に変わる人）: 人の姿は KayKit の人形（Rogue の頭巾など）を黒と銀に塗る。変身で、体ごと Wolf（1.0〜1.2 倍）に入れ替える。間の姿は作らない。

### 竜

| 候補 | 出どころ・ライセンス | 中身 | いまの兵と並べて | 足りない動き | 入れた |
| --- | --- | --- | --- | --- | --- |
| いまの Dragon を大きく（糸喰いの借り） | Quaternius（入れてある） | 翼のある竜。1,344 三角形。動き 5 | 2 倍にしても形は崩れない。**糸喰いと同じ形なので、見分けは色と大きさだけ** | なし | 入れてある |
| YellowDragon（Textured Cute Monster Pack） | Quaternius。CC0（上の Demon と同じ） | 翼と角のある丸い竜。1,592 三角形、骨 23。動き 8（Flying・Bite_Front・HitRecieve・Death ほか） | 糸喰いと**形がはっきり違う**。ただし丸くてかわいい（殻蟹の仲間）ので、怖い竜には向かない。2 倍にすると顔が大きい | なし | **入れた**（`assets/quaternius/cute/`） |
| Animated 3D Dragon Model | https://opengameart.org/content/animated-3d-dragon-model 。**CC BY 3.0** | `.blend` の竜、動きつき | 未確認 | — | 候補（CC BY） |

**見つからなかったもの**: CC0 で、四つ足か首の長い竜（動きつき）。

代用の案: 怖い竜は、いまの Dragon を 2 倍にして黒・赤に塗る（いまの試しのやり方）。糸喰いとの見分けに、角（円錐）と背のとげをコードで足す。かわいい竜でよい話なら YellowDragon。

### 機械の兵（時計仕掛けの人形・真鍮）

| 候補 | 出どころ・ライセンス | 中身 | いまの兵と並べて | 足りない動き | 入れた |
| --- | --- | --- | --- | --- | --- |
| Robot（Animated Robot - Oct 2018） | Quaternius。https://opengameart.org/content/animated-lowpoly-robot 。CC0（ページと zip の `License.txt`） | 頭の大きい丸いロボット。3,238 三角形、骨 58。面は Main・Grey・Black の 3 色（絵なし）。動き 14（Idle・Walking・Running・Punch・Death・Jump・Wave ほか） | **頭の大きい比が KayKit の人形と近く、並べて浮かない。** 面ごとの色なので、真鍮・焦げ茶・黒に塗るだけで時計仕掛けに見える（絵で確かめた）。武器を持つ手ではない（はさみの手） | なし（歩く・殴る・倒れるがある）。撃つ・魔法の動きは無い（後衛は殴る動きか代わりの動き） | **入れた**（`assets/quaternius/robot/`。FBX 3.2 MB） |
| Animated Mech Pack（George・Leela・Mike・Stan） | Quaternius。https://opengameart.org/content/animated-mech-pack 。CC0（ページと zip の `License.txt`） | 4 体のメカ。2,400〜7,900 三角形、骨 24〜62。動き 18〜20（Walk・Run・Punch・Kick・SwordSlash・Shoot・Death ほか） | 細い脚の本物の比で、**未来の機械**の見た目（緑・白の塗装の絵）。2 頭身の兵の横では浮く。真鍮にするには絵の塗り替えが要る。FBX が 1 体 3.5〜10 MB と重い | なし（撃つ・斬るまである） | 候補（絵柄が違う。未来の機械にするなら） |

**見つからなかったもの**: CC0 で、はっきり「時計仕掛け・ぜんまい」の人形。

代用の案: Robot を真鍮に塗り、背にぜんまいの鍵（円柱と板）をコードで組んで付ける。兵種の見分けは、手に持たせる小物（KayKit の槌・盾・杖を手の骨に付ける。骸骨と同じ道。骨の名前は違うので付け先を探す）と大きさ。

### 機械の残骸

| 候補 | 中身 | 入れた |
| --- | --- | --- |
| Robot の Death の最後の姿 | 倒れると頭と手足がばらばらに落ちる動き。最後のコマで止めて暗い色にすると、そのまま残骸に見える（並べた絵の「Robot 倒れた姿」） | **入れた**（Robot に入っている） |
| Base（Turret Pack） | 歯車の形の低い台。残骸の土台か、歯車の山の代わり | **入れた**（下の表） |

### 機械の国の建物・障害物

| 候補 | 出どころ・ライセンス | 中身 | いまの景色と並べて | 入れた |
| --- | --- | --- | --- | --- |
| GearCannon_1・Base・Upwards_1（Turret Pack - March 2020） | Quaternius。https://opengameart.org/content/lowpoly-steampunk-turrets 。CC0（ページと zip の `License.txt`） | 歯車の台に載った砲・歯車の台・歯車の塔。どれも銅色の 1 色で、動きは無い。1 つ 30〜40 KB | 角ばった面で、KayKit の建物よりは細かさが少ない。真鍮に塗って金属の光りを足すと、機械の国の物に見える。砲は盤の「砲台」の見た目にも使える | **入れた**（`assets/quaternius/turrets/`） |
| ほかの 34 個（同じパック） | 同上 | 銃・大砲・転送の台など | 同上 | 候補（要るときに同じ zip から） |
| 水車小屋・製材所（`building_watermill_yellow`・`building_lumbermill_yellow`） | KayKit Medieval Hexagon Pack（いま入れているパック。コミット `84fa4e9`）。CC0 | 水車、のこぎりと歯車の付いた建物 | いまの景色と同じパックなので、そのまま合う。「工房の町」の盤の外に | **入れた**（`assets/kaykit/medieval-hexagon/`） |
| 風車・投石器の塔・鍛冶場（同じパック） | 同上 | — | 同上（鍛冶場の青は入れてある） | 候補 |
| KayKit Space Base Bits・City Builder Bits | github.com/KayKit-Game-Assets 。CC0 | 宇宙の基地、今の町 | 未来・今の物で、剣と銃の世界から浮く | 候補（入れない向き） |

### 機械の音（ぜんまい・歯車・時計仕掛け。蒸気でない）

音は聴けないので、配布元の説明と波形の測り（長さ・音量）で選んだ。**どれもまだ鳴らしていない**（`game/sound_catalog.gd` に載せるのは使う仕事で）。

| 候補 | 出どころ・ライセンス | 中身 | 使い道の案 | 入れた |
| --- | --- | --- | --- | --- |
| `multiwind2`（Clock Wind Sounds） | BMacZero。https://opengameart.org/content/clock-wind-sounds 。CC0（ページ） | 小さな時計のぜんまいを巻く。0.93 秒。小さめ（最大 -10 dB） | 立ち直る・巻き手が直す | **入れた**（`assets/audio/bmaczero/`。OGG にしただけ） |
| `mechanical1`・`clank1`（Mechanical Sounds） | BMacZero。https://opengameart.org/content/mechanical-sounds 。CC0（ページ） | 機械の小さな音の連なり（説明は「当たり・ラチェットなど」）、金属の重い当たり | 動き出し・攻撃の溜め、倒れる・残骸になる | **入れた**（同上） |
| `clock-1`（Ticking Clock） | AntumDeluge。https://opengameart.org/content/ticking-clock-0 。CC0（ページと zip の `LICENSE.txt`） | 時計の刻み 4 秒 | 工房の町の背景、機械の将の番 | **入れた**（`assets/audio/antumdeluge/`） |
| `sfx100v2_metal_hit_01`（100 CC0 SFX #2） | rubberduck（いま入れている作者）。https://opengameart.org/content/100-cc0-sfx-2 。CC0（ページ） | 金属を打つ音 0.8 秒 | 機械の兵の足音・当たり | **入れた**（`assets/audio/rubberduck/`） |
| ほかの BMacZero の音（`singlewind1〜3`・`lightclunk`・`rattle1`・`squeakyclick`）・`tickloop-amp` | 同上。CC0 | 1 回巻く、軽い当たり、がたつき、きしむ音、刻みのループ | 細かい出し分け | 候補 |
| `sfx100v2_loop_machine_01〜04`・`metal_01〜06`（rubberduck） | 同上。CC0 | 機械のうなりのループ、金属の音 | 工場の音で、蒸気・工場に寄る | 候補 |
| Metal clang sounds・Chain winch sounds | bart。https://opengameart.org/content/metal-clang-sounds ・https://opengameart.org/content/chain-winch-sounds 。CC0 | 高さ違いの金属の音、鎖の巻き上げ | 跳ね脚・工房の背景 | 候補 |
| Metal footsteps on concrete | Thimras。https://opengameart.org/content/metal-footsteps-on-concrete 。CC0 | 金属の足音 25 | 機械の兵の足音 | 候補 |
| JC Sounds - Mechanical Pack Vol 1 | https://opengameart.org/content/jc-sounds-mechanical-pack-vol-1 。**CC BY 4.0** | 機械・工場の音 50 | — | 候補（CC BY） |
| Mystericus Apparatus | qubodup。https://opengameart.org/content/mystericus-apparatus 。**CC BY 3.0 / GPL** | 機械の装置のループ（4 層） | — | 候補（CC BY） |
| Robotic mechanic step sounds | https://opengameart.org/content/robotic-mechanic-step-sounds 。**CC BY 3.0** | ロボットの足音 | — | 候補（CC BY） |

変身の一声は今回は探していない。いまある `creature_roar_02`（中ボスが現れた音、rubberduck）を使える。

## 入れたものの大きさ

リポジトリに足したファイルは 5.7 MB（Robot の FBX が 3.2 MB）。exe（書き出しは `all_resources` なので、使っていなくても入る）では、取り込んだ後の形で 1.0 MB ほど増える（手元で `.godot/imported/` を測った値）。
