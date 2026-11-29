extends RefCounted
## 焚き火の炎の形をコードで作る（絵も素材も使わない。景色の「fire」。stage_look.gd）。
##
## 太い炎 1 本のまわりに、傾いた細い炎が並ぶ。炎は、底の広い四角錐をねじって細くしたもの（面ごとに平らな影）。
## 光る色で塗るので、夜の景色で、遠くからも火と分かる。薪は描かない（景色の木材の山 resource_lumber を近くに置く）。
## 高さ 1・差し渡しおよそ 0.8 に収まる。形は決まっている（置くときに向きと大きさを変える）。

const SIDES := 4
## 炎 1 本の、中ほどの括れの高さ（0〜1）と、そこでの太さの割合。
const WAIST := 0.45
const WAIST_WIDTH := 0.6
## 中ほどで、炎をねじる角（度）。
const TWIST := 40.0


## 炎の群れ。
static func cluster() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_flame(st, Transform3D(Basis.from_scale(Vector3(0.24, 1.0, 0.24)), Vector3.ZERO))
	# [向き（度）, 外へ出す距離, 傾き（度）, 高さ, 太さ]
	for spec: Array in [[30.0, 0.16, 16.0, 0.7, 0.18], [150.0, 0.18, 20.0, 0.62, 0.17], [260.0, 0.15, 14.0, 0.74, 0.16], [90.0, 0.26, 28.0, 0.42, 0.14], [330.0, 0.28, 30.0, 0.38, 0.13]]:
		var toward := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(spec[0]))
		var axis := toward.cross(Vector3.UP).normalized()
		var basis := Basis(axis, -deg_to_rad(spec[2])) * Basis.from_scale(Vector3(spec[4], spec[3], spec[4]))
		_add_flame(st, Transform3D(basis, toward * float(spec[1])))
	st.generate_normals()
	return st.commit()


## 炎 1 本（半径 1・高さ 1）を、place で動かして足す: 底の四角 → ねじった細い括れ → 先端。
static func _add_flame(st: SurfaceTool, place: Transform3D) -> void:
	var bottom: Array[Vector3] = []
	var waist: Array[Vector3] = []
	for i in SIDES:
		var angle := TAU * i / SIDES
		bottom.append(Vector3(cos(angle), 0.0, sin(angle)))
		var turned := angle + deg_to_rad(TWIST)
		waist.append(Vector3(cos(turned) * WAIST_WIDTH, WAIST, sin(turned) * WAIST_WIDTH))
	var tip := Vector3(0.0, 1.0, 0.0)
	for i in SIDES:
		var a := bottom[i]
		var b := bottom[(i + 1) % SIDES]
		var c := waist[i]
		var d := waist[(i + 1) % SIDES]
		_triangle(st, place * a, place * d, place * b)
		_triangle(st, place * a, place * c, place * d)
		_triangle(st, place * c, place * tip, place * d)


## a → b → c が外から見て反時計回りになるように渡す（Godot は時計回りを表とするので、ここで入れ替える）。
static func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)
