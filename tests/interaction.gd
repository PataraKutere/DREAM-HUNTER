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
func target_by_id(id:String) -> Dictionary:
	for t in game.targets:
		if t.id==id: return t
	return {}
func aim(id:String,offset:Vector3):
	var t=target_by_id(id)
	check(not t.is_empty(),"placed target "+id)
	var pos:Vector3=t.pos
	game.player.position=Vector3(pos.x+offset.x,offset.y,pos.z+offset.z)
	game.player.velocity=Vector3.ZERO
	var eye=game.player.position+Vector3(0,.6,0)
	var dir=pos-eye
	game.yaw=atan2(-dir.x,-dir.z)
	game.pitch=atan2(dir.y,Vector2(dir.x,dir.z).length())
	await physics_frame
	await physics_frame
	var i=game.nearest()
	check(i>=0 and game.targets[i].id==id,"camera can reach "+id)
func run():
	game=load("res://hotel.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for id in ["register","key","bell"]:
		await aim(id,Vector3(0,.86,1.4))
		game.interact()
	check(game.solved,"reception via real interaction")
	await aim("exit",Vector3(0,.86,1.1))
	game.interact()
	await aim("clue_clock",Vector3(0,.86,1.4))
	game.interact()
	for id in ["fuse","fuse_b"]:
		await aim(id,Vector3(0,.86,1.4))
		if not game.frozen: game.toggle_time()
		game.interact()
	check(game.solved,"clock via real interaction")
	game.stage=2
	game.build_stage()
	await aim("clue_symbols",Vector3(0,.86,1.4))
	game.interact()
	for id in ["moon","key_symbol","eye"]:
		await aim(id,Vector3(0,.86,1.4))
		game.interact()
	check(game.solved,"symbol puzzle via real interaction")
	# Inject a test-only marker behind the collision partition.
	game.target(Vector3(0,1.2,-7.65),"blocked_test","Test")
	game.player.position=Vector3(0,.86,-5.8)
	game.yaw=0
	game.pitch=-.1
	await physics_frame
	await physics_frame
	check(game.nearest()==-1,"partition prevents through-wall interaction")
	game.stage=3
	game.build_stage()
	await aim("checkpoint",Vector3(0,1.1,.6))
	game.interact()
	check(game.parkour_saved,"checkpoint persisted")
	var expected=game.checkpoint
	game.parkour_saved=false
	game.load_game()
	game.build_stage()
	await physics_frame
	check(game.has_flag("checkpoint") and game.player.position.distance_to(expected)<.2,"checkpoint restored after loading")
	game.parkour_saved=false
	game.stage=4
	game.build_stage()
	for id in ["memory1","memory2","memory3"]:
		await aim(id,Vector3(0,.86,1.4))
		game.interact()
	check(game.threat_active,"final shadow activated")
	await aim("final_clock",Vector3(0,.86,1.2))
	game.toggle_time()
	var shadow_pos=game.apparition.position
	for i in range(5): await physics_frame
	check(game.apparition.position.is_equal_approx(shadow_pos),"frozen shadow does not move")
	game.toggle_journal()
	var energy=game.energy
	for i in range(5): await physics_frame
	check(is_equal_approx(energy,game.energy),"journal pauses game simulation")
	game.toggle_journal()
	game.interact()
	check(game.solved,"final clock via real interaction")
	game.stage=5
	game.build_stage()
	await aim("clue_valve",Vector3(0,.86,1.4))
	game.interact()
	for id in ["valve_cold","valve_hot","valve_steam"]:
		await aim(id,Vector3(0,.86,1.4))
		if id=="valve_steam": game.toggle_time()
		game.interact()
	check(game.solved,"laundry via real interaction")
	game.stage=6
	game.build_stage()
	await aim("clue_archive",Vector3(0,.86,1.4))
	game.interact()
	for id in ["digit_3","digit_1","digit_7","digit_3"]:
		await aim(id,Vector3(0,.86,1.4))
		game.interact()
	check(game.solved,"archive via real interaction")
	game.stage=8
	game.build_stage()
	game.toggle_time()
	for id in ["seal_a","seal_b"]:
		await aim(id,Vector3(0,.86,1.4))
		game.interact()
	check(game.solved,"mirror seals via real interaction")
	game.stage=9
	game.build_stage()
	await aim("clue_echo",Vector3(0,.86,1.4))
	game.interact()
	for id in ["echo_home","echo_voice","echo_name"]:
		await aim(id,Vector3(0,.86,1.4))
		game.interact()
	await aim("wake",Vector3(0,.86,1.4))
	game.toggle_time()
	game.interact()
	check(game.solved,"ending via real interaction")
	game.audio.stop_all()
	await create_timer(1.0).timeout
	game.queue_free()
	await process_frame
	quit()
