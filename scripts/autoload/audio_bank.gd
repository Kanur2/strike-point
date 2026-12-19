extends Node
## Procedurally synthesized SFX — no audio files required.

const RATE := 44100

var pistol_shot: AudioStreamWAV
var rifle_shot: AudioStreamWAV
var shotgun_shot: AudioStreamWAV
var sniper_shot: AudioStreamWAV
var dry_fire: AudioStreamWAV
var reload_click: AudioStreamWAV
var reload_end: AudioStreamWAV
var footstep: AudioStreamWAV
var impact: AudioStreamWAV
var hit_marker: AudioStreamWAV
var hurt: AudioStreamWAV
var death: AudioStreamWAV
var ui_click: AudioStreamWAV
var ui_hover: AudioStreamWAV
var round_start: AudioStreamWAV
var round_win: AudioStreamWAV
var round_loss: AudioStreamWAV
var scope_in: AudioStreamWAV

func _ready() -> void:
	pistol_shot = _shot(0.22, 1500.0, 0.55, 0.95, 11)
	rifle_shot = _shot(0.30, 2300.0, 0.80, 1.05, 23)
	shotgun_shot = _shot(0.55, 950.0, 1.15, 1.25, 37)
	sniper_shot = _shot(0.80, 2700.0, 1.0, 0.85, 53)
	dry_fire = _click(0.055, 1900.0, 0.35, 71)
	reload_click = _click(0.085, 1250.0, 0.5, 83)
	reload_end = _click(0.12, 2500.0, 0.55, 97)
	footstep = _step(0.10, 320.0, 101)
	impact = _shot(0.12, 3300.0, 0.30, 0.65, 113)
	hit_marker = _click(0.07, 3500.0, 0.45, 127)
	hurt = _step(0.18, 230.0, 131)
	death = _shot(0.45, 520.0, 0.65, 0.75, 149)
	ui_click = _click(0.05, 2700.0, 0.40, 151)
	ui_hover = _click(0.035, 3700.0, 0.22, 163)
	round_start = _bell(0.9, 440.0, 173)
	round_win = _bell(1.1, 660.0, 181)
	round_loss = _bell(1.1, 320.0, 191)
	scope_in = _click(0.09, 950.0, 0.35, 197)
	apply_settings()

func apply_settings() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(GameState.master_volume, 0.001)))

# ---------------------------------------------------------------- synthesis

func _shot(dur: float, bright: float, punch: float, decay: float, _noise_seed: int) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = _noise_seed
	var alpha := clampf(bright / (RATE * 0.5), 0.03, 1.0)
	var lp := 0.0
	for i in n:
		var t := float(i) / RATE
		var env := exp(-t * (5.0 / decay) * 6.0)
		lp += (rng.randf_range(-1.0, 1.0) - lp) * alpha
		var thump := sin(TAU * (80.0 - t * 26.0) * t) * exp(-t * 24.0) * punch
		out[i] = lp * env * 0.95 + thump * 0.55
	return _to_stream(out)

func _click(dur: float, freq: float, gain: float, noise_seed: int) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = noise_seed
	for i in n:
		var t := float(i) / RATE
		var env := exp(-t * 46.0)
		out[i] = (rng.randf_range(-1.0, 1.0) * 0.45 + sin(TAU * freq * t) * 0.55) * env * gain
	return _to_stream(out)

func _step(dur: float, freq: float, noise_seed: int) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = noise_seed
	var lp := 0.0
	for i in n:
		var t := float(i) / RATE
		lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.12
		out[i] = lp * exp(-t * 32.0) * 1.4 + sin(TAU * freq * t) * exp(-t * 40.0) * 0.25
	return _to_stream(out)

func _bell(dur: float, freq: float, noise_seed: int) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = noise_seed
	for i in n:
		var t := float(i) / RATE
		var env := exp(-t * 3.2)
		out[i] = (sin(TAU * freq * t) * 0.5 + sin(TAU * freq * 2.01 * t) * 0.22
			+ sin(TAU * freq * 3.02 * t) * 0.12 + rng.randf_range(-1.0, 1.0) * 0.04) * env
	return _to_stream(out)

func _to_stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	return s

# ---------------------------------------------------------------- playback

func play_3d(stream: AudioStreamWAV, pos: Vector3, volume_db := 0.0, pitch := 1.0, parent: Node = null) -> void:
	if stream == null:
		return
	var host := parent if parent != null else get_tree().current_scene
	if host == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.volume_db = volume_db - 4.0
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.unit_size = 24.0
	p.max_db = 6.0
	host.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.play()

func play_ui(stream: AudioStreamWAV, volume_db := 0.0, pitch := 1.0) -> void:
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db - 4.0
	p.pitch_scale = pitch
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
