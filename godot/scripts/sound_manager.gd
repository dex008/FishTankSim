class_name TSSound
extends Node
## Procedural audio manager: looping tank ambience + small UI/game SFX.

const AMBIENT := preload("res://assets/audio/ambient_aquarium.wav")
const SFX := {
	"ui_click": preload("res://assets/audio/ui_click.wav"),
	"feed_plop": preload("res://assets/audio/feed_plop.wav"),
	"water_change": preload("res://assets/audio/water_change.wav"),
	"level_up": preload("res://assets/audio/level_up.wav"),
	"fry_birth": preload("res://assets/audio/fry_birth.wav"),
	"hunger_chime": preload("res://assets/audio/hunger_chime.wav"),
}

var enabled := true
var volume := 0.7
var _ambient: AudioStreamPlayer
var _players: Array[AudioStreamPlayer] = []
var _next := 0

func _ready() -> void:
	_ambient = AudioStreamPlayer.new()
	_ambient.name = "TankAmbience"
	add_child(_ambient)
	var amb: AudioStreamWAV = AMBIENT
	if amb != null:
		amb.loop_mode = AudioStreamWAV.LOOP_FORWARD
		amb.loop_begin = 0
		amb.loop_end = int(amb.get_length() * amb.mix_rate)
	_ambient.stream = AMBIENT
	_ambient.volume_db = linear_to_db(maxf(0.0001, volume * 0.32))
	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	apply_enabled()

func apply_enabled() -> void:
	if _ambient == null:
		return
	if enabled:
		if not _ambient.playing:
			_ambient.play()
	else:
		_ambient.stop()

func set_enabled(on: bool) -> void:
	enabled = on
	apply_enabled()

func set_volume(v: float) -> void:
	volume = clampf(v, 0.0, 1.0)
	if _ambient != null:
		_ambient.volume_db = linear_to_db(maxf(0.0001, volume * 0.32))

func play(sfx_name: String) -> void:
	if not enabled or volume <= 0.001:
		return
	if not SFX.has(sfx_name):
		return
	var p: AudioStreamPlayer = null
	for q in _players:
		if not q.playing:
			p = q
			break
	if p == null:
		p = _players[_next % _players.size()]
		_next += 1
	p.stream = SFX[sfx_name]
	p.volume_db = linear_to_db(clampf(volume * 0.75, 0.001, 1.0))
	p.play()
