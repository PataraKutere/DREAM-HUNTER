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
	game.show_menu("home")
	check(game.menu.visible and game.continue_button.visible,"main menu available")
	var before = game.clock
	for i in range(5): await physics_frame
	check(is_equal_approx(before,game.clock),"menu pauses gameplay")
	game.resume_game()
	check(not game.menu.visible,"continue resumes")
	game.skill_points=2
	game.upgrade_skill("speed")
	game.upgrade_skill("focus")
	game.sensitivity=1.6
	game.save_game()
	game.skill_speed=0
	game.skill_focus=0
	game.sensitivity=1.0
	game.load_game()
	check(game.skill_speed==1 and game.skill_focus==1 and is_equal_approx(game.sensitivity,1.6),"skills and sensitivity persist")
	game.toggle_skills()
	check(game.skill_menu.visible,"skill menu")
	game.toggle_skills()
	var touch=InputEventScreenTouch.new()
	touch.index=2
	touch.position=Vector2(170,530)
	touch.pressed=true
	game._unhandled_input(touch)
	var drag=InputEventScreenDrag.new()
	drag.index=2
	drag.position=Vector2(245,530)
	game._unhandled_input(drag)
	check(game.move_axis.x>.7 and game.move_id==2,"dynamic joystick drag")
	var look=InputEventScreenTouch.new()
	look.index=3
	look.position=Vector2(600,420)
	look.pressed=true
	game._unhandled_input(look)
	check(game.look_id==3 and game.move_id==2,"independent multitouch tracking")
	touch.pressed=false
	game._input(touch)
	check(game.move_axis==Vector2.ZERO and game.move_id==-1,"joystick release")
	game.show_menu("pause")
	check(game.look_id==-1 and game.menu.visible,"pause resets touch")
	game.resume_game()
	var old=ConfigFile.new()
	old.set_value("game","stage",5)
	old.set_value("game","xp",500)
	old.save(game.SAVE)
	game.load_game()
	game.build_stage()
	check(game.stage==5 and not game.finished and game.xp==500,"0.4 completed save migrates to chapter six")
	game.audio.stop_all()
	await create_timer(1.0).timeout
	game.queue_free()
	await process_frame
	quit()
