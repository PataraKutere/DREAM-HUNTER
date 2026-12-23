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
func drive(point:Vector3,jump:bool):
	if jump: game.jump_request=true
	for i in range(100):
		var d=point-game.player.position
		game.move_axis=Vector2(d.x,d.z).limit_length() if Vector2(d.x,d.z).length()>0.12 else Vector2.ZERO
		await physics_frame
		if i>3 and game.player.is_on_floor() and Vector2(d.x,d.z).length()<0.24: break
	game.move_axis=Vector2.ZERO
	var error=Vector2(point.x-game.player.position.x,point.z-game.player.position.z).length()
	print("waypoint ",point," -> ",game.player.position," grounded ",game.player.is_on_floor())
	check(error<0.45 and game.player.is_on_floor(),"physically reached waypoint")
func use(id:String):
	for i in range(game.targets.size()):
		if game.targets[i].id==id:
			game.apply_target(i)
			return
func run():
	game=load("res://hotel.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for level in [3,7,12]:
		await traverse(level)
	game.audio.stop_all()
	await create_timer(1.0).timeout
	game.queue_free()
	await process_frame
	quit()
func traverse(level:int):
	game.stage=level
	game.parkour_saved=false
	game.build_stage()
	for i in range(20): await physics_frame
	var waypoints=[Vector3(0,0,-2.2),Vector3(0.55,0,-4),Vector3(-0.55,0,-6.6),Vector3(0.55,0,-9.2),Vector3(-0.55,0,-11.8),Vector3(0.55,0,-14.4),Vector3(0,0,-16.8)]
	if level in [7,12]:
		for j in range(waypoints.size()): waypoints[j].x *= -1.0
	for j in range(waypoints.size()):
		await drive(waypoints[j],j>0)
	use("checkpoint")
	check(game.has_flag("checkpoint"),"anchor acquired")
	game.toggle_time()
	var bridge=game.platform.position
	await drive(bridge,true)
	await drive(Vector3(0,0,-22.5),true)
	await drive(Vector3(0,0,-24.7 if level in [7,12] else -23.7),false)
	if level==12 and not game.frozen: game.toggle_time()
	use("anchor")
	check(game.solved and game.falls==0,"parkour completed without falls chapter %d" % (level+1))
