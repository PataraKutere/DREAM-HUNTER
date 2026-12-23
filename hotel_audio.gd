extends Node
## Players and imported streams outlive each chapter. No runtime WAV buffers,
## no per-step stream replacement, no scene-owned native audio objects.
const MARKER = "user://audio_session_active"
const SETTINGS = "user://audio_settings.cfg"
var enabled := true
var foreground := true
var players: Dictionary = {}
var step_index := 0
var walk_distance := 0.0
var tension_timer := 0.0

func _ready():
	var c := ConfigFile.new()
	if c.load(SETTINGS) == OK:
		enabled = bool(c.get_value("audio","enabled",true))
	# A force-stop/power loss also leaves a marker; fail safe rather than
	# assuming every interrupted session was an audio crash.
	if OS.has_feature("android") and FileAccess.file_exists(MARKER):
		enabled = false
		set_enabled(false)
	for name in ["hotel_air","cue","freeze","tension"]:
		install(name, -23.0 if name == "hotel_air" else -12.0)
	for surface in ["wood","carpet"]:
		for i in range(4):
			install("step_%s_%d" % [surface,i],-12.0)
	if enabled:
		start_ambient()

func install(key:String, db:float):
	var path := "res://assets/audio/%s.ogg" % key
	if not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStreamOggVorbis
	if stream == null:
		return
	stream.loop = key == "hotel_air"
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	p.max_polyphony = 1
	add_child(p)
	players[key] = p

func mark_session(active:bool):
	if not OS.has_feature("android"):
		return
	if active:
		var file := FileAccess.open(MARKER,FileAccess.WRITE)
		if file:
			file.store_string("Audio enabled; unclean exit triggers safe mode.")
	else:
		if FileAccess.file_exists(MARKER):
			DirAccess.remove_absolute(MARKER)

func start_ambient():
	if not enabled or not foreground:
		return
	mark_session(true)
	play_clip("hotel_air")

func set_enabled(value:bool):
	enabled = value
	var c := ConfigFile.new()
	c.set_value("audio","enabled",enabled)
	c.save(SETTINGS)
	if enabled:
		start_ambient()
	else:
		stop_all()
		mark_session(false)

func stop_all():
	for p in players.values():
		p.stop()

func play_clip(key:String):
	if enabled and foreground and players.has(key):
		var p:AudioStreamPlayer = players[key]
		if not p.playing:
			p.play()

func reset_motion():
	walk_distance = 0.0
	tension_timer = 0.0

func motion(distance:float, grounded:bool, carpet:bool, threat:float, frozen:bool, delta:float):
	if not enabled or not foreground:
		return
	if grounded and distance > .005:
		walk_distance += distance
		if walk_distance >= 1.65:
			walk_distance = fmod(walk_distance,1.65)
			play_clip("step_%s_%d" % ["carpet" if carpet else "wood",step_index])
			step_index = (step_index+1)%4
	if not frozen and threat > .4:
		tension_timer += delta
		if tension_timer >= 12.0:
			tension_timer = 0.0
			play_clip("tension")
	if players.has("hotel_air"):
		players.hotel_air.volume_db = -37.0 if frozen else -23.0

func set_foreground(value:bool):
	if foreground == value:
		return
	foreground = value
	if value:
		start_ambient()
	else:
		stop_all()
		mark_session(false)
		reset_motion()

func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		set_foreground(false)
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		set_foreground(true)

func _exit_tree():
	stop_all()
	mark_session(false)
