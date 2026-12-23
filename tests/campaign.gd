extends SceneTree
var game
func _initialize():
	call_deferred("run")
func check(ok:bool,label:String):
	if not ok:
		push_error("FAIL: "+label)
		quit(1)
		assert(ok)
	print("PASS: "+label)
func use(id:String):
	for i in range(game.targets.size()):
		if game.targets[i].id == id:
			game.apply_target(i)
			return
	check(false,"target exists "+id)
func run():
	game = load("res://hotel.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.stage = 0
	game.xp = 0
	game.skill_points = 0
	game.build_stage()
	use("exit")
	check(game.stage == 0,"locked exit blocks progress")
	use("key")
	check(not game.has_flag("key"),"register required")
	game.player.position = Vector3(-2.4,0.94,-1.7)
	await physics_frame
	await physics_frame
	check(game.nearest() >= 0 and game.targets[game.nearest()].id == "register","camera-facing register")
	game.interact()
	check(game.has_flag("register") and game.journal.size()==2,"register adds clue")
	use("bell")
	check(not game.solved,"bell requires card")
	use("key")
	use("bell")
	check(game.solved and game.exit_door.position.y>3,"card and bell unlock physical door")
	use("exit")
	check(game.stage == 1 and game.xp == 100 and game.skill_points==1,"chapter one reward")
	game.upgrade_skill("time")
	check(game.skill_time==1 and game.skill_points==0,"skill preserved")
	use("clue_clock")
	use("fuse")
	check(not game.solved and game.progress==0,"time freeze required")
	game.toggle_time()
	var x = game.hazards[0].node.position.x
	await physics_frame
	await physics_frame
	check(is_equal_approx(x,game.hazards[0].node.position.x),"frozen security sensor")
	use("fuse")
	check(not game.solved and game.progress==1,"two circuits required")
	game.toggle_time()
	use("fuse_b")
	check(not game.solved,"second circuit also requires freeze")
	game.toggle_time()
	use("fuse_b")
	check(game.solved,"dual frozen circuits")
	use("exit")
	use("eye")
	check(game.progress==0,"letter required")
	use("clue_symbols")
	use("moon")
	use("eye")
	check(game.progress==0 and game.has_flag("clue_symbols"),"wrong sequence resets symbols, keeps clue")
	use("moon")
	use("key_symbol")
	use("eye")
	check(game.solved,"correct symbol sequence")
	use("exit")
	check(game.stage==3,"parkour scene")
	for i in range(12): await physics_frame
	check(game.player.is_on_floor(),"player lands on starting floor")
	game.jump_request = true
	await physics_frame
	await physics_frame
	check(game.player.velocity.y>0,"jump applies velocity")
	use("anchor")
	check(not game.solved,"first anchor required")
	use("checkpoint")
	game.player.position.y = -5
	await physics_frame
	await physics_frame
	check(game.player.position.z < -16 and game.player.position.y>0,"fall recovery at anchor")
	game.toggle_time()
	var bridge_x=game.platform.position.x
	for i in range(5): await physics_frame
	check(is_equal_approx(bridge_x,game.platform.position.x),"moving bridge freezes")
	use("anchor")
	use("exit")
	check(game.stage==4,"final scene")
	use("final_clock")
	check(not game.solved,"memories required")
	use("memory1")
	use("memory2")
	check(game.threat_active,"shadow activated by memories")
	use("memory3")
	use("final_clock")
	check(not game.solved,"final clock needs frozen time")
	game.toggle_time()
	use("final_clock")
	check(game.solved and not game.threat_active,"final clock silences shadow")
	use("exit")
	check(game.finished and game.xp==500,"campaign completion")
	var config=ConfigFile.new()
	check(config.load(game.SAVE)==OK and config.get_value("game","stage")==5 and config.get_value("game","skill_time")==1,"persistent completion and skill")
	DirAccess.remove_absolute(game.SAVE)
	game.audio.stop_all()
	await create_timer(1.0).timeout
	game.queue_free()
	await process_frame
	quit()
