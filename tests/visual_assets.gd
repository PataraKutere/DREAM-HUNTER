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
	for asset in ["Sofa_01","ArmChair_01","WoodenTable_02","WoodenTable_03","ClassicConsole_01"]:
		check(ResourceLoader.exists("res://assets/"+asset+"/model.gltf"),"imported model "+asset)
	for key in ["floor","wall","rug","wood"]:
		var mat:StandardMaterial3D = game.materials[key]
		check(mat.albedo_texture!=null and mat.normal_texture!=null and mat.roughness_texture!=null,"PBR surface "+key)
	game.stage = 1
	game.build_stage()
	check(game.world.get_node_or_null("ClassicConsole_01")!=null,"console actually placed")
	check(game.lamps.size()>2 and game.lamps[0].shadow_enabled,"bounded shadow lighting")
	game.audio.stop_all()
	await create_timer(1.0).timeout
	game.queue_free()
	await process_frame
	quit()
