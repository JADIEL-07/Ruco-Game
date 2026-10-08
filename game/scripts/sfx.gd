extends Node
## Autoload "Sfx": reproduce efectos de sonido desde res://assets/audio/<nombre>.wav

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var enabled := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cf := ConfigFile.new()
	if cf.load("user://ruco.cfg") == OK:
		enabled = bool(cf.get_value("audio", "enabled", true))
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play(sfx_name: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not enabled:
		return
	if not _streams.has(sfx_name):
		var path := "res://assets/audio/%s.wav" % sfx_name
		_streams[sfx_name] = load(path) if ResourceLoader.exists(path) else null
	var s: AudioStream = _streams[sfx_name]
	if s == null:
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = s
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()
