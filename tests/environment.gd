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
	var game=load("res://hotel.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for asset in ["GothicCabinet_01","GothicBed_01","Shelf_01","painted_wooden_chair_02","vintage_suitcase","vintage_grandfather_clock_01","wooden_crate_01","utility_box_02","power_box_01","Barrel_02"]:
		check(game.asset_scene(asset)!=null,"imported CC0 "+asset)
	check(game.materials.tile.albedo_texture!=null and game.materials.tile.normal_texture!=null,"tile PBR")
	var count=0
	var batches=0
	for level in range(15):
		game.stage=level
		game.build_stage()
		check(game.static_count>game.batch_count and game.batch_count>0,"static render batches chapter %d: %d -> %d" % [level+1,game.static_count,game.batch_count])
		count+=game.static_count
		batches+=game.batch_count
		await process_frame
	print("STRUCTURAL METRIC: ",count," eligible static meshes -> ",batches," multi-mesh groups across fifteen chapters")
	check(game.scene_cache.size()>=12,"model scenes cached")
	game.stage=0
	game.build_stage()
	await physics_frame
	check(game.props.size()==1,"suitcase rigid body placed")
	var body:RigidBody3D=game.props[0].body
	body.position=Vector3(0,.5,-1.8)
	body.linear_velocity=Vector3.ZERO
	game.player.position=Vector3(0,.86,.1)
	game.yaw=0
	game.pitch=-.15
	for i in range(8): await physics_frame
	var start=body.position
	var index=game.nearest()
	check(index>=0 and game.targets[index].has("body"),"physical prop via camera ray")
	game.interact()
	for i in range(12): await physics_frame
	check(body.position.distance_to(start)>.08,"impulse moves suitcase")
	game.toggle_time()
	check(body.freeze,"time freezes rigid body")
	var stopped=body.position
	for i in range(15): await physics_frame
	check(body.position.distance_to(stopped)<.05,"frozen body stable")
	game.toggle_time()
	check(not body.freeze,"time resumes rigid body")
	game.graphics_quality=0
	game.apply_quality()
	check(is_equal_approx(game.get_viewport().scaling_3d_scale,.72),"performance preset")
	game.graphics_quality=2
	game.apply_quality()
	check(is_equal_approx(game.get_viewport().scaling_3d_scale,1.0),"native resolution preset")
	game.save_game()
	game.graphics_quality=0
	game.load_game()
	check(game.graphics_quality==2,"graphics preset persists")
	game.audio.stop_all()
	await create_timer(1.0).timeout
	game.queue_free()
	await process_frame
	quit()
