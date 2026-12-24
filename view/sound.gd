extends Node
## All audio is played from recorded assets. Limit overlapping transients by
## cue so the front rank stays legible when many attackers strike on one tick.
const BANK = {
	"click": preload("res://audio/click.wav"),
	"coin": preload("res://audio/coin.wav"),
	"build": preload("res://audio/build.wav"),
	"clash": preload("res://audio/clash.wav"),
	"fall": preload("res://audio/fall.wav"),
	"alarm": preload("res://audio/alarm.wav"),
	"arrow": preload("res://audio/arrow.wav"),
	"ram": preload("res://audio/ram.wav"),
	"collapse": preload("res://audio/collapse.wav"),
	"horse": preload("res://audio/horse.wav"),
}
const INTERVAL = {
	"coin": .36,
	"horse": 6.,
	"collapse": 1.3,
	"fall": .27,
	"alarm": 3.,
	"ram": .39,
	"clash": .13,
	"arrow": .167
}
const BEDS = [
	preload("res://audio/valley.ogg"),
	preload("res://audio/siege.ogg"),
	preload("res://audio/meadow.ogg"),
	preload("res://audio/rain.ogg"),
	preload("res://audio/shore.ogg"),
	preload("res://audio/wind.ogg")
]
var music = true
var enabled = true
var voices = []
var last_cue = {}
var beds = []
var cursor = 0
var seconds = 0.
var urgency = 0.
var blend = 0.
var paused = false
var country = 1.
var rain = 0.
var wind = 0.
var shore = 0.


func _ready():
	if DisplayServer.get_name() == "headless":
		enabled = false
		music = false
		set_process(false)
		return
	for i in 16:
		var voice = AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	for stream in BEDS:
		var bed = AudioStreamPlayer.new()
		stream.loop = true
		bed.stream = stream
		bed.volume_db = -70.
		add_child(bed)
		beds.append(bed)


func play(key, volume = -15., pitch = 1.):
	if not enabled or voices.is_empty():
		return
	if seconds - last_cue.get(key, -100.) < INTERVAL.get(key, .054):
		return
	last_cue[key] = seconds
	var voice = voices[cursor]
	cursor = (cursor + 1) % voices.size()
	voice.stream = BANK[key]
	voice.volume_db = volume
	voice.pitch_scale = pitch
	voice.play()


func engage():
	urgency = 11.


func environment(stage):
	if not stage:
		country = 1.
		rain = 0.
		wind = 0.
		shore = 0.
		return
	var winter = stage.surface.land.index == 1
	rain = stage.climate.rain
	wind = (.37 + stage.climate.snow * .58) if winter else rain * .157
	var dist = stage.surface.signed_water(stage.aim)
	shore = (1. - smoothstep(1.15, 9., dist)) * (1. - .64 * rain)
	country = (.15 if winter else 1. - .44 * shore) * (1. - .844 * rain) * (1. - .69 * stage.sky.dusk)


func levels():
	var quiet = 1. - .621 * blend
	return [
		sqrt(1. - blend) * .345,
		sqrt(blend) * .362,
		quiet * .223 * country,
		quiet * .454 * rain,
		quiet * .539 * shore,
		quiet * .283 * wind
	]


func _process(dt):
	seconds += dt
	urgency = maxf(0., urgency - dt)
	blend = move_toward(blend, 1. if urgency > 0 else 0., dt * (.59 if urgency > 0 else .264))
	var amplitude = levels()
	for i in beds.size():
		var player = beds[i]
		var gain = amplitude[i] if (enabled if i >= 2 else music) else 0.
		if paused:
			gain *= .46
		var dest = linear_to_db(maxf(.00031, gain))
		if gain > 0. and not player.playing:
			player.play()
		player.volume_db = move_toward(player.volume_db, dest, dt * 75.)
		if gain <= 0. and player.volume_db <= -69.:
			player.stop()


func stop_effects():
	for voice in voices:
		voice.stop()


func silence():
	enabled = false
	music = false
	stop_effects()
	for bed in beds:
		bed.stop()


func _exit_tree():
	silence()
