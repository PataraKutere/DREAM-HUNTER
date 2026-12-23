extends SceneTree
var game
func _initialize():
	call_deferred("run")
func run():
	game=load("res://hotel.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.stage=3
	game.build_stage()
	for i in range(20): await physics_frame
	print("start ", game.player.position)
	var waypoints=[Vector3(0,0,-2.2),Vector3(0.55,0,-4),Vector3(-0.55,0,-6.6),Vector3(0.55,0,-9.2),Vector3(-0.55,0,-11.8),Vector3(0.55,0,-14.4),Vector3(0,0,-17.5)]
	for j in range(waypoints.size()):
		if j>0: game.jump_request=true
		for i in range(80):
			var d=waypoints[j]-game.player.position
			game.move_axis=Vector2(d.x,d.z).limit_length() if Vector2(d.x,d.z).length()>0.14 else Vector2.ZERO
			await physics_frame
			if i>3 and game.player.is_on_floor() and Vector2(d.x,d.z).length()<0.24: break
		game.move_axis=Vector2.ZERO
		print("waypoint ",j," ",game.player.position," grounded ",game.player.is_on_floor())
		if game.player.position.z>waypoints[j].z+0.5:
			quit(1)
			return
	print("Parkour traversed physically")
	game.audio.stop_all()
	await create_timer(1.0).timeout
	game.queue_free()
	await process_frame
	quit()
