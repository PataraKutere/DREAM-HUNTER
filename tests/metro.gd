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
func aim(id:String):
	var t:Dictionary={}
	for candidate in game.targets:
		if candidate.id==id: t=candidate
	check(not t.is_empty(),"placed "+id)
	var pos:Vector3=t.pos
	game.player.position=pos+Vector3(0,-.34,1.35)
	game.player.velocity=Vector3.ZERO
	var dir=pos-(game.player.position+Vector3(0,.6,0))
	game.yaw=atan2(-dir.x,-dir.z)
	game.pitch=atan2(dir.y,Vector2(dir.x,dir.z).length())
	await physics_frame
	await physics_frame
	var i=game.nearest()
	check(i>=0 and game.targets[i].id==id,"camera can reach "+id)
	game.interact()
func run():
	var old=ConfigFile.new()
	old.set_value("game","stage",10)
	old.set_value("game","xp",1000)
	old.set_value("game","skill_speed",2)
	old.set_value("game","skill_points",4)
	old.set_value("game","schema",6)
	old.save("user://dream_hunter.cfg")
	game=load("res://hotel.tscn").instantiate()
	root.add_child(game)
	await process_frame
	check(game.stage==10 and game.frontier==10 and game.skill_speed==2 and game.xp==1000,"0.6 completion migrates without replay")
	game.show_menu("home")
	check(not game.metro_button.disabled,"metro unlocked in menu")
	game.select_world(0)
	check(game.stage==0 and game.xp==1000,"hotel replay retains character")
	game.select_world(1)
	check(game.stage==10 and game.skill_points==4,"return to metro frontier")
	await aim("fuse_backup")
	check(game.progress==0,"power sequence blocked before clue")
	await aim("clue_power")
	await aim("fuse_main")
	await aim("fuse_backup")
	await aim("signal")
	check(not game.solved,"signal requires frozen time")
	game.toggle_time()
	await aim("signal")
	check(game.solved and game.metro_indicators.signal.material_override==game.materials.signal_green,"station power and signal turns green")
	await aim("exit")
	check(game.stage==11 and game.xp==1100 and game.frontier==11,"first metro reward")
	check(game.threat_active,"tunnel pursuit")
	for i in range(4): await physics_frame
	check(game.apparition.visible,"shadow appears behind player")
	game.toggle_time()
	var frozen_pos:Vector3=game.apparition.position
	for i in range(8): await physics_frame
	check(game.apparition.position.is_equal_approx(frozen_pos),"metro shadow freezes")
	game.toggle_time()
	await aim("lamp_a")
	check(game.shadow_cooldown>0 and game.progress==1,"emergency lamp repels shadow")
	await aim("lamp_b")
	await aim("shelter")
	check(game.solved and not game.threat_active,"tunnel escape")
	await aim("exit")
	check(game.stage==12,"train stage opens")
	# Physical roof traversal tested independently in parkour.gd.
	game.player.position=Vector3(0,1.12,-16.8)
	await aim("checkpoint")
	check(game.parkour_saved,"train checkpoint saved")
	game.select_world(0)
	game.select_world(1)
	check(game.stage==12 and game.has_flag("checkpoint"),"metro anchor restored after world switch")
	game.toggle_time()
	await aim("anchor")
	check(game.solved,"frozen train control")
	await aim("exit")
	await aim("clue_rail")
	await aim("rail_a")
	check(game.progress==0,"wrong rail resets")
	for id in ["rail_b","rail_a","rail_c"]: await aim(id)
	await aim("control")
	check(not game.solved,"rail signal requires freeze")
	game.toggle_time()
	await aim("control")
	await aim("exit")
	check(game.stage==14,"final chapter opens")
	for id in ["ticket_home","ticket_voice","ticket_name"]: await aim(id)
	check(game.threat_active and game.progress==3,"final memory tickets activate pursuit")
	game.toggle_time()
	await aim("terminus")
	await aim("exit")
	check(game.finished and game.frontier==15 and game.xp==1500 and game.skill_points==9,"all fifteen chapters and rewards")
	game.select_world(1)
	check(game.stage==10 and game.xp==1500,"completed world replay available")
	game.solved=true
	await aim("exit")
	check(game.xp==1500 and game.skill_points==9 and game.frontier==15,"replay cannot farm XP")
	game.save_game()
	game.load_game()
	check(game.frontier==15 and game.stage==11 and game.skill_speed==2,"global progression persisted")
	# Let the final one-shot Ogg complete naturally before shutting down the headless audio driver.
	game.show_menu("pause")
	await create_timer(3.2).timeout
	game.audio.stop_all()
	await create_timer(1.0).timeout
	game.queue_free()
	await process_frame
	quit()
