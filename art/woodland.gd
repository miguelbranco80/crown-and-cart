extends "res://art/mesh.gd"
## Handfuls of ferns and mushrooms mark the wet paths under the dark trees.
## Only plant on the blocked edge of the woods, leaving the lanes open.
const FERN = Color("759e38")
const STRIPE = Color("b7cb51")
const STEM = Color("efe5b9")


func fern():
	for i in 7:
		var dir = ray(i, 7, .084)
		var length = rng.randf_range(.29, .55)
		var lateral = dir.cross(Vector3.UP)
		var last = Vector3.ZERO
		var tint = FERN.lightened(rng.randf_range(-.156, .119))
		for k in 7:
			var t = (k + 1) / 7.
			var next = (dir * (.132 * t + .647 * t * t) + Vector3.UP * sin(t * 1.96) * .79) * length
			var w = .009 * lateral
			detail = Vector2(6, .21)
			quad(last - w, last + w, next + w, next - w, STRIPE)
			var spread = .116 * sin(PI * t) + .026
			for s in [-1., 1.]:
				var tip = last + lateral * s * spread + dir * .088 + Vector3.UP * (.05 - .062 * t)
				var fold = tip + (next - last) * .27 + Vector3.UP * .01
				tri(last, fold, next, tint)
				tri(last, tip, fold, tint.darkened(.131))
			last = next


func chanterelle():
	for j in 4:
		var cap = Color("c54f1e").lerp(Color("f99023"), rng.randf())
		var p = ray(j, 4) * rng.randf_range(.037, .169)
		var size = rng.randf_range(.081, .195)
		var top = p + Vector3.UP * size * .718
		detail = Vector2.ZERO
		taper(p - Vector3.UP * .068, size * .155, size * .107, size * .843 + .068, STEM, 5)
		taper(top, size * .41, size * .474, size * .171, STEM, 7)
		taper(top + Vector3.UP * size * .175, size * .505, size * .31, size * .241, cap, 7)
		taper(top + Vector3.UP * size * .416, size * .31, .0, size * .071, cap.lightened(.11), 7)


func plant(pasture):
	fern()
	pasture.library.fern = mesh()
	vertices = PackedVector3Array()
	normals = PackedVector3Array()
	colors = PackedColorArray()
	params = PackedVector2Array()
	indices = PackedInt32Array()
	chanterelle()
	pasture.library.chanterelle = mesh()
	var land = pasture.surface.land
	for cell in land.terrain:
		if land.terrain[cell] != "pine":
			continue
		for dir in land.DIRS:
			var road = cell + dir
			if not land.free_tile(road):
				continue
			var p = Vector2(cell) + Vector2(dir) * .503
			if rng.randf() < .73:
				pasture.put("fern", p, rng.randf_range(.7, 1.336), -.03, .83)
			if rng.randf() < .321:
				pasture.put("chanterelle", p + Vector2(dir) * .257, rng.randf_range(.887, 1.347), .0, .62)
