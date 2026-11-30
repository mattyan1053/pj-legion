# Quaternius

クレジット（タイトルの「クレジット」の窓と、書き出しに添える CREDITS.txt）に出す名前・作者・出どころ・ライセンスは、`game/credits.csv` に 1 行ずつ置いてある（`docs/credits.md`）。ここの素材を足したら、そこにも足す。

骸骨でない魔物（`monsters/` の Bat・Slime・Dragon と、`cute/` の Crab・Mushroom）と骸骨旗手（`monsters/` の Skeleton）の素材（`game/looks/monster_body.gd`、`game/looks/quaternius_skeleton.gd`）。
2026-11-30 に、変身する種族と機械の国の案（`docs/concept-shifters-machines.md`）のための素材を足した（`cute/` の Demon・YellowDragon、`robot/`、`animals/`、`turrets/`）。
**これらはまだどこでも使っていない**（使うのは次の仕事。候補の表と並べた絵は `docs/asset-candidates.md`）。
2026-11-25 に、駒の見た目の組「人物」を外したので、その組だけが使っていた `characters/`（Ultimate Animated Character Pack）と `weapons/`（RPG Characters の武器）を消した。

- 作者: Quaternius（https://quaternius.com）
- ライセンス: CC0 1.0（`LICENSE.txt`。前に入れていた RPG Characters の zip に入っていた `License.txt` をそのまま置いた）。商用・改変・再配布が自由で、クレジット表記は任意
- 取ってきた日・ライセンスを確かめた日: 2026-11-17（配布元のページの「License(s)」が CC0 で、投稿者が作者本人であることを確かめた）
- 改変: なし（FBX のまま。陣営の色の塗り替えは実行時にしている）

## monsters/（Animated Monster Pack - Aug 2018）

- 配布元: https://opengameart.org/content/lowpoly-animated-monsters （`Animated Monster Pack by @Quaternius.zip`。投稿者は作者本人）
- ライセンス: CC0 1.0。配布元のページの「License(s)」が CC0 で、zip の `License.txt` も CC0 1.0 Universal（`monsters/LICENSE.txt` にそのまま置いた。クレジットは任意）
- 取ってきた日・ライセンスを確かめた日: 2026-11-21
- 改変: なし（FBX のまま。骨の色、旗、腰の布は実行時に付けている）
- 2026-11-23 に、同じ zip から `Bat.fbx`・`Slime.fbx` を足した（改変なし。面の色の塗り替えと、浮かせる・回すのは実行時）。
- 2026-11-23 に、同じ zip から `Dragon.fbx` を足した（改変なし。配布元のページが CC0 のままであることを取り直して確かめた）。
- 骨は 17 本（Skeleton）。腕の骨は素材の中で `L.UpperLeg.001`・`L.DownLeg.001` などの名前（脚と同じ名前に `.001` が付いたもの）。
  動きは Skeleton_Idle・Skeleton_Running・Skeleton_Attack・Skeleton_Death・Skeleton_Spawn の 5 つ。

| ファイル | 使い道 |
| --- | --- |
| `Skeleton.fbx` | 骸骨旗手（どの組でも。`game/looks/quaternius_skeleton.gd`、`game/looks/monster_body.gd`） |
| `Bat.fbx` | 大蝙蝠（どの組でも。`game/looks/monster_body.gd`）。動きは Bat_Flying・Bat_Attack・Bat_Attack2・Bat_Hit・Bat_Death |
| `Slime.fbx` | ほつれ（どの組でも。`game/looks/monster_body.gd`）。動きは Slime_Idle・Slime_Walk・Slime_Attack・Slime_Death |
| `Dragon.fbx` | 糸喰い（どの組でも。`game/looks/monster_body.gd`）。動きは Dragon_Flying・Dragon_Attack・Dragon_Attack2・Dragon_Hit・Dragon_Death |

## cute/（Cute Animated Monsters - Aug 2020。配布元のページの題は「Textured Cute Monster Pack」）

- 配布元: https://opengameart.org/content/textured-cute-monster-pack （`cute_animated_monsters_-_aug_2020.zip`。投稿者は作者本人）
- ライセンス: CC0 1.0。配布元のページの「License(s)」が CC0（本文も「free to use in personal and commercial projects」）。
  zip にライセンスの文は入っていない。CC0 1.0 の文は `LICENSE.txt`（同じ作者の RPG Characters の zip のもの）。
- 取ってきた日・ライセンスを確かめた日: 2026-11-24
- 改変: なし（FBX と絵のまま。FBX は絵を中に持たないので、実行時に貼る。絵の決まった色合いの所を陣営の色に塗り替えるのも実行時。`game/looks/team_recolor.gdshader`）
- 入れたもの: 21 体のうち 2 体（`FBX/` と `Textures/` から）。どれも骨は同じ形（MonsterArmature）。

| ファイル | 使い道（`game/looks/monster_body.gd` の `MODELS`） |
| --- | --- |
| `Crab.fbx`・`Crab_Texture.png` | 殻蟹（どの組でも）。殻の赤を陣営の色に。動きは Idle・Walk・Bite_Front・HitRecieve・Death など 10 |
| `Mushroom.fbx`・`Mushroom_Texture.png` | 糸茸（どの組でも）。笠の茶色を陣営の色に。素材の動きは Idle だけ（ほかは代わりの動き） |
| `Demon.fbx`・`Demon_Texture.png` | （まだ使っていない）角のある赤い丸い魔物。魔人の代わりの候補。動きは Crab と同じ 10 |
| `YellowDragon.fbx`・`YellowDragon_Texture.png` | （まだ使っていない）翼のある丸い竜。糸喰いと見分けられる竜の候補。動きは Flying・Bite_Front・HitRecieve・Death など 8 |

2026-11-30 に、同じ zip（配布元のページが CC0 のままであることを取り直して確かめた）から `Demon`・`YellowDragon` を足した（改変なし）。

## robot/（Animated Robot - Oct 2018）

- 配布元: https://opengameart.org/content/animated-lowpoly-robot （`Animated Robot - Oct 2018.zip`。投稿者は作者本人）
- ライセンス: CC0 1.0。配布元のページの「License(s)」が CC0 で、zip の `License.txt` も CC0 1.0 Universal（`robot/LICENSE.txt` にそのまま置いた）
- 取ってきた日・ライセンスを確かめた日: 2026-11-30
- 改変: なし（FBX のまま。真鍮色への塗り替えは実行時にする）
- 入れたもの: `FBX/Robot.fbx`（3.2 MB）だけ。骨 58 本。面は Main・Grey・Black の 3 つの色（絵を持たない）なので、色替えは面ごとに色を当てるだけで済む。
  動きは Robot_Idle・Robot_Walking・Robot_Running・Robot_Punch・Robot_Death・Robot_Jump ほか、全部で 14

| ファイル | 使い道 |
| --- | --- |
| `Robot.fbx` | （まだ使っていない）機械の兵（時計仕掛けの人形）の候補 |

## animals/（Animal Pack Vol.2）

- 配布元: https://opengameart.org/content/animated-animales-low-poly （`Animal Pack Vol.2 by @Quaternius.zip`。投稿者は作者本人）
- ライセンス: CC0 1.0。配布元のページの「License(s)」が CC0。zip にライセンスの文は入っていないので、ページの表記を `animals/LICENSE.txt` に書き写した
- 取ってきた日・ライセンスを確かめた日: 2026-11-30
- 改変: なし（FBX のまま。素材の色は白い 1 色なので、灰や黒への塗り替えは実行時にする）
- 入れたもの: 5 体のうち `FBX/Wolf.fbx` だけ。骨 34 本。動きは Idle・Walking の 2 つだけ（殴る・倒れるは代わりの動き）

| ファイル | 使い道 |
| --- | --- |
| `Wolf.fbx` | （まだ使っていない）狼・夜の獣の候補 |

## turrets/（Turret Pack - March 2020。配布元のページの題は「LowPoly Steampunk Turrets」）

- 配布元: https://opengameart.org/content/lowpoly-steampunk-turrets （`turret_pack_by_quaternius.zip`。投稿者は作者本人）
- ライセンス: CC0 1.0。配布元のページの「License(s)」が CC0 で、zip の `License.txt` も CC0 1.0 Universal（`turrets/LICENSE.txt` にそのまま置いた）
- 取ってきた日・ライセンスを確かめた日: 2026-11-30
- 改変: なし（FBX のまま。どれも銅色の 1 色で、動きは無い）
- 入れたもの: 37 個のうち 3 つ（`FBX/` から）

| ファイル | 使い道 |
| --- | --- |
| `GearCannon_1.fbx` | （まだ使っていない）歯車の台に載った砲。機械の国の障害物・砲台の候補 |
| `Base.fbx` | （まだ使っていない）歯車の形の低い台。機械の残骸の土台・障害物の候補 |
| `Upwards_1.fbx` | （まだ使っていない）歯車の台に立つ細い塔。工房の町の盤の外の景色の候補 |
