extends Node
# Small synthesized sound bank. Generate once, then play samples through pooled voices.
const RATE = 22050
const MELODY = [
	62,
	69,
	74,
	0,
	76,
	77,
	76,
	72,
	69,
	65,
	62,
	0,
	60,
	64,
	67,
	0,
	65,
	69,
	72,
	74,
	72,
	69,
	65,
	0,
	67,
	64,
	60,
	0,
	62,
	0,
	0,
	0,
	69,
	72,
	74,
	76,
	77,
	0,
	79,
	77,
	76,
	72,
	69,
	0,
	67,
	69,
	72,
	0,
	74,
	69,
	65,
	67,
	69,
	65,
	64,
	60,
	62,
	65,
	69,
	72,
	74,
	0,
	0,
	0
]
const BASS = [38, 36, 41, 36, 38, 33, 34, 36, 38, 41, 36, 33, 34, 36, 38, 38]
var enabled = true
var music = true
var bank = {}
var voices = []
var cursor = 0
var beat = 0
var next = 0.0
var rng = RandomNumberGenerator.new()


func _ready():
	if DisplayServer.get_name() == "headless":
		enabled = false
		set_process(false)
		return
	rng.seed = 187
	for i in 14:
		var v = AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)
	for note in MELODY + BASS:
		if note > 0 and not bank.has(note):
			bank[note] = sample(440.0 * pow(2, (note - 69) / 12.0), 1.4, 0, 4.2 if note > 50 else 2.8)
	bank.click = sample(680, 0.09, 0.08, 48)
	bank.coin = sample(1280, 0.36, 0.01, 13)
	bank.build = sample(138, 0.24, 0.4, 19)
	bank.arrow = sample(710, 0.17, 0.92, 20)
	bank.clash = sample(883, 0.22, 0.52, 19)
	bank.fall = sample(71, 0.7, 0.63, 6)
	bank.drum = sample(86, 0.26, 0.12, 14)
	bank.alarm = sample(288, 0.65, 0.03, 3.8)


func sample(freq, duration, noise, decay):
	var data = PackedByteArray()
	data.resize(int(RATE * duration) * 2)
	for i in int(RATE * duration):
		var t = i / float(RATE)
		var a = t * freq * TAU
		var wave = sin(a) * 0.58 + sin(a * 2.002) * 0.24 + sin(a * 3.01) * 0.14 + sin(a * 5) * 0.04
		var value = lerpf(wave, rng.randf_range(-1, 1), noise)
		value *= minf(1, t * 420) * exp(-decay * t) * minf(1, (duration - t) * 40)
		data.encode_s16(i * 2, int(value * 30000))
	var audio = AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = RATE
	audio.data = data
	return audio


func play(key, volume = -15.0, pitch = 1.0):
	if not enabled or voices.is_empty():
		return
	var v = voices[cursor]
	cursor = (cursor + 1) % voices.size()
	v.stream = bank[key]
	v.volume_db = volume
	v.pitch_scale = pitch
	v.play()


func _process(delta):
	if not enabled or not music:
		return
	next -= delta
	if next <= 0:
		next += 0.31
		var n = MELODY[beat % 64]
		if n:
			play(n, -25, 1.0 if beat < 64 else 0.75)
		if beat % 4 == 0:
			play(BASS[beat / 4 % 16], -23, 1.0 if beat < 64 else 0.75)
		if beat % 8 in [0, 3, 6]:
			play("drum", -29, 1.2 if beat % 8 else 0.86)
		beat = (beat + 1) % 128


func silence():
	for v in voices:
		v.stop()
		v.stream = null


func _exit_tree():
	silence()
