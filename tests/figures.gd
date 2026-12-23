extends SceneTree
const Blueprint=preload("res://art/figures.gd")
func _init():
	for kind in ["Pike","Bow","Cart","Rider","Ram"]:
		var b=Blueprint.new()
		b.build_unit(kind,0)
		var pivots=[""]
		for pair in b.parts:
			assert(pair[1] in pivots)
			assert(pair[0] not in pivots)
			assert(pair[3]!=null)
			pivots.append(pair[0])
		assert(("head" if kind not in ["Ram","Cart"] else "wagon") in pivots)
	print("Human joints and geometry passed")
	quit()
