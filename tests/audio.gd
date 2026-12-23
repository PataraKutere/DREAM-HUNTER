extends SceneTree
func _initialize():
	call_deferred("run")
func check(ok:bool,label:String):
	if not ok:
		push_error("FAIL: "+label)
		quit(1)
		assert(ok)
	print("PASS: "+label)
func run():
	var game = load("res://hotel.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var sound = game.audio
	check(sound.players.size()==12,"all imported audio clips present")
	check(sound.players.hotel_air.stream is AudioStreamOggVorbis,"immutable imported Vorbis loop")
	for key in sound.players:
		check(sound.players[key].stream is AudioStreamOggVorbis,"imported clip "+key)
	var initial = sound.players.hotel_air.get_instance_id()
	for i in range(20):
		game.stage = i%10
		game.build_stage()
		sound.motion(1.7,true,i%2==0,.9,false,1.0)
		game.toggle_time()
		sound.set_foreground(false)
		check(not sound.players.hotel_air.playing,"background stops ambience")
		sound.set_foreground(true)
		await process_frame
	check(sound.players.hotel_air.get_instance_id()==initial,"persistent audio across 20 scene changes")
	sound.set_enabled(false)
	sound.play_clip("cue")
	check(not sound.players.cue.playing,"mute prevents playback")
	var cfg = ConfigFile.new()
	check(cfg.load(sound.SETTINGS)==OK and not cfg.get_value("audio","enabled"),"mute persistence")
	sound.stop_all()
	await create_timer(1.0).timeout
	game.queue_free()
	await process_frame
	quit()
