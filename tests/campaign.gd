extends SceneTree
var game
func _initialize():
	call_deferred("run")
func check(ok:bool, label:String):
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
	game.build_stage()
	use("exit")
	check(game.stage == 0,"locked exit blocks progress")
	game.player.position = Vector3(-2.4,0.94,-1.7)
	await process_frame
	check(game.nearest() >= 0 and game.targets[game.nearest()].id == "key","camera-facing interaction")
	game.interact()
	check(game.solved,"reception key")
	use("exit")
	check(game.stage == 1 and game.xp == 100,"chapter one reward")
	use("fuse")
	check(not game.solved,"time freeze required")
	game.toggle_time()
	use("fuse")
	check(game.solved,"frozen fuse")
	use("exit")
	use("eye")
	check(game.progress == 0,"wrong sequence resets")
	use("moon")
	use("key_symbol")
	use("eye")
	check(game.solved,"correct symbol sequence")
	use("exit")
	check(game.stage == 3,"parkour scene")
	await physics_frame
	for i in range(12):
		await physics_frame
	check(game.player.is_on_floor(),"player lands on starting floor")
	game.jump_request = true
	await physics_frame
	await physics_frame
	check(game.player.velocity.y > 0.0,"jump applies vertical velocity")
	game.player.position.y = -5
	await physics_frame
	await physics_frame
	check(game.player.position.y > -4,"fall recovery")
	use("anchor")
	use("exit")
	check(game.stage == 4,"final scene")
	use("memory1")
	use("memory2")
	use("memory3")
	use("exit")
	check(game.finished and game.xp == 500,"campaign completion")
	var config = ConfigFile.new()
	check(config.load(game.SAVE) == OK and config.get_value("game","stage") == 5,"persistent completion")
	DirAccess.remove_absolute(game.SAVE)
	await process_frame
	game.cue.stop()
	game.ambience.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	quit()
