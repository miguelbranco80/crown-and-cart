extends Node3D
## Match time drives a shower and a longer drying interval. The weather
## is purely visual and acoustic. It never changes sight or path costs.
const KINDS = ["Seasonal", "Clear", "Storm"]
var mode = 0
var season = 0
var rain = 0.
var snow = 0.
var wet = 0.
var sheet
var shader
var stage


func begin(world):
	stage = world
	season = stage.surface.land.index
	if not sheet:
		var batch = MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_custom_data = true
		batch.mesh = QuadMesh.new()
		batch.instance_count = 3450
		batch.custom_aabb = AABB(Vector3(-30, -10, -30), Vector3(120, 36, 100))
		var rnd = RandomNumberGenerator.new()
		rnd.seed = 742
		for i in batch.instance_count:
			batch.set_instance_transform(i, Transform3D.IDENTITY)
			batch.set_instance_custom_data(i, Color(rnd.randf(), rnd.randf(), rnd.randf(), rnd.randf()))
		shader = ShaderMaterial.new()
		shader.shader = preload("res://art/shower.gdshader")
		shader.render_priority = 6
		sheet = MultiMeshInstance3D.new()
		sheet.multimesh = batch
		sheet.material_override = shader
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sheet)
	var surface = stage.surface
	shader.set_shader_parameter("vision", stage.mats.earth.get_shader_parameter("vision"))
	shader.set_shader_parameter("origin", Vector2(surface.MIN))
	shader.set_shader_parameter("resolution", float(surface.RES))
	shader.set_shader_parameter("elevation", surface.ground_texture())
	sheet.hide()


func advance(t):
	var hour = fposmod(t + [.0, 22., 53., 174., 94., 225.][season], 263.)
	var shower = smoothstep(77., 89., hour) * (1. - smoothstep(108., 123., hour))
	var saturation = smoothstep(81., 109., hour) * (1. - smoothstep(127., 186., hour))
	var snowing = season == 1
	var strength = shower if mode == 0 else 1. if mode == 2 else 0.
	snow = 0. if not snowing or mode == 1 else .5 + .5 * strength
	rain = 0. if snowing else strength
	wet = 0. if snowing or mode == 1 else 1. if mode == 2 else saturation
	stage.sun.light_energy *= 1. - .397 * strength
	stage.sun.light_color = stage.sun.light_color.lerp(
		Color("b9cfed"), strength * .517 * (1. - stage.sky.dusk)
	)
	stage.sun.shadow_opacity = .93 - .351 * strength
	stage.mats.earth.set_shader_parameter("wet", wet)
	stage.mats.water.set_shader_parameter("rain", rain)
	stage.mats.model.set_shader_parameter("wet", wet)
	stage.mats.troops.set_shader_parameter("wet", wet)
	sheet.visible = rain > .002
	if not sheet.visible:
		return
	sheet.multimesh.visible_instance_count = roundi([967, 2472, 3450][stage.quality] * maxf(.23, rain))
	shader.set_shader_parameter("intensity", smoothstep(0., .57, rain))
	shader.set_shader_parameter("seconds", t)
	shader.set_shader_parameter("dusk", stage.sky.dusk)
	shader.set_shader_parameter("center", stage.aim)
	shader.set_shader_parameter("pixels", stage.pixels)
