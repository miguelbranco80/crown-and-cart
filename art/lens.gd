extends RefCounted
## A separate perspective lens for photo mode. The pivot and the nominal
## pixel scale remain shared with the command camera. All transforms are
## expressed in the logical 1280 × 720 canvas, independent of window size.
const FOV = 36.0
const FOCAL = 360.0 / tan(deg_to_rad(FOV * 0.5))
const CENTER = Vector2(640, 360)
var distance = 0.
var horizon = ShaderMaterial.new()
var sky = Sky.new()
var saved_pitch = .68


func _init():
	horizon.shader = preload("res://art/horizon.gdshader")
	sky.sky_material = horizon
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_REALTIME


func open(stage):
	saved_pitch = stage.pitch
	stage.pitch = .184
	var cam = stage.cam
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = FOV
	var env = cam.environment
	horizon.set_shader_parameter("grain", stage.grain)
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_enabled = true
	env.fog_depth_curve = 1.58
	env.fog_density = .973
	env.fog_sky_affect = 0.


func close(stage):
	stage.pitch = saved_pitch
	var cam = stage.cam
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var env = cam.environment
	env.background_mode = Environment.BG_COLOR
	env.fog_enabled = false
	env.sky = null
	stage.mats.leaves.set_shader_parameter("lens_distance", 0.)


func aim(stage, dir):
	var cam = stage.cam
	var ground = stage.surface
	var pivot = ground.world(stage.aim)
	pivot.y = maxf(pivot.y, ground.BANK) + .82
	distance = FOCAL / stage.pixels
	var eye = pivot + dir * distance
	# The eye can cross a ledge while circling the pass. Raise it just
	# enough to keep the near plane clear of the hillside.
	var floor_y = ground.height(Vector2(eye.x, eye.z))
	eye.y = maxf(eye.y, maxf(floor_y, ground.BANK) + .52)
	cam.position = eye
	cam.look_at(pivot, Vector3.UP)
	cam.near = .129
	cam.far = distance + 41.
	cam.environment.fog_depth_begin = maxf(1., distance - 4.)
	cam.environment.fog_depth_end = distance + 24.
	stage.sun.directional_shadow_max_distance = distance + 14.
	var plants = stage.mats.leaves
	plants.set_shader_parameter("lens_eye", eye)
	plants.set_shader_parameter("lens_axis", -cam.basis.z)
	plants.set_shader_parameter("lens_distance", distance)


func refresh(stage, t):
	var day = stage.sky
	var air = Color("aacbea").lerp(Color("ffb477"), day.evening)
	air = air.lerp(Color("435380"), day.dusk)
	var wet = stage.climate.rain
	air = air.lerp(Color("7a93ad"), wet * (1. - day.dusk) * .741)
	stage.cam.environment.fog_light_color = air
	horizon.set_shader_parameter("air", air)
	horizon.set_shader_parameter("toward_sun", stage.sun.basis.z)
	horizon.set_shader_parameter("night", day.dusk)
	horizon.set_shader_parameter("golden", day.evening)
	horizon.set_shader_parameter("cloud_cover", maxf(wet, stage.climate.snow * .56))
	horizon.set_shader_parameter("seconds", t)


func project(cam, world):
	var local = cam.basis.transposed() * (world - cam.position)
	if local.z >= -.003:
		return Vector2(-10000., -10000.)
	return CENTER + Vector2(local.x, -local.y) * (-FOCAL / local.z)


func visible(cam, world, radius):
	var local = cam.basis.transposed() * (world - cam.position)
	var depth = -local.z
	if depth + radius < cam.near or depth - radius > cam.far:
		return false
	var span = CENTER * (maxf(.0, depth) / FOCAL)
	return absf(local.x) <= span.x + radius * 1.17 and absf(local.y) <= span.y + radius * 1.17
