extends Node3D

const SAVE = "user://dream_hunter.cfg"
const TITLES = ["Resepsiyon", "Saatlerin Koridoru", "Kayıp Misafir", "Çatlak Kat", "Uyanış"]
const STORIES = [
	"03:17 • Kendi adını otelin kayıt defterinde gördün. Kartı bul ve asansöre ulaş.",
	"Bütün saatler aynı dakikada kaldı. Zamanı durdur; güvenlik ışığı donunca sigortayı çalıştır.",
	"Odalar bir anıya ait. Defterdeki üç simgeyi doğru sırada etkinleştir.",
	"Kat çökmüş. Bavullar ve geçit taşları üzerinde atlayarak karşıya geç.",
	"Resepsiyona geri döndün, ama bu kez otel seni tanıyor. Üç anıyı topla, saate dön."
]
var stage = 0
var xp = 0
var skill_time = 0
var skill_recovery = 0
var skill_points = 0
var skill_menu: PanelContainer
var solved = false
var progress = 0
var energy = 5.0
var frozen = false
var world: Node3D
var player: CharacterBody3D
var camera: Camera3D
var yaw = 0.0
var pitch = 0.0
var spawn_point = Vector3.ZERO
var targets: Array = []
var hazards: Array = []
var lamps: Array = []
var materials: Dictionary = {}
var clock = 0.0
var look_id = -1
var move_id = -1
var move_origin = Vector2.ZERO
var move_axis = Vector2.ZERO
var jump_request = false
var jump_buffer = 0.0
var ground_grace = 0.0
var hud: Label
var hint: Label
var status: Label
var menu: PanelContainer
var audio: Node
var audio_button: Button
var note = ""
var note_time = 0.0
var finished = false
var hud_elapsed = 0.0
var tension = 0.0
var apparition: Node3D

func _ready():
	load_game()
	make_materials()
	make_audio()
	make_ui()
	build_stage()

func load_game():
	var c = ConfigFile.new()
	if c.load(SAVE) == OK:
		stage = clampi(int(c.get_value("game","stage",0)),0,5)
		xp = maxi(0,int(c.get_value("game","xp",0)))
		skill_time = clampi(int(c.get_value("game","skill_time",0)),0,3)
		skill_recovery = clampi(int(c.get_value("game","skill_recovery",0)),0,3)
		skill_points = maxi(0,int(c.get_value("game","skill_points",0)))

func save_game():
	var c = ConfigFile.new()
	c.set_value("game","stage",stage)
	c.set_value("game","xp",xp)
	c.set_value("game","skill_time",skill_time)
	c.set_value("game","skill_recovery",skill_recovery)
	c.set_value("game","skill_points",skill_points)
	return c.save(SAVE)

func make_materials():
	var colors = {"wall":Color("#74695b"),"wood":Color("#39271d"),"gold":Color("#a8824e"),"floor":Color("#40342a"),"rug":Color("#5b2530"),"cream":Color("#b5a18b"),"metal":Color("#30363c"),"black":Color("#171b21")}
	for key in colors:
		var m = StandardMaterial3D.new()
		m.albedo_color = colors[key]
		m.roughness = 0.85
		if key == "gold" or key == "metal":
			m.metallic = 0.5
			m.roughness = 0.37
		materials[key] = m
	apply_surface("floor","wood_floor",Color.WHITE,0.8)
	apply_surface("wall","painted_plaster_wall",Color("#a99b88"),0.65)
	apply_surface("rug","dirty_carpet",Color("#a04b46"),1.6)
	apply_surface("wood","wood_floor",Color("#6f4b36"),1.4)
	var glow = StandardMaterial3D.new()
	glow.albedo_color = Color("#ffdbac")
	glow.emission_enabled = true
	glow.emission = Color("#ffbf78")
	glow.emission_energy_multiplier = 1.4
	materials["shade"] = glow

func apply_surface(key:String, texture:String, tint:Color, scale_uv:float):
	var m:StandardMaterial3D = materials[key]
	var base = "res://assets/%s/" % texture
	if not ResourceLoader.exists(base+"diffuse.jpg"):
		return
	m.albedo_texture = load(base+"diffuse.jpg")
	m.albedo_color = tint
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE*scale_uv
	if ResourceLoader.exists(base+"normal.jpg"):
		m.normal_enabled = true
		m.normal_texture = load(base+"normal.jpg")
		m.normal_scale = 0.65
	if ResourceLoader.exists(base+"rough.jpg"):
		m.roughness_texture = load(base+"rough.jpg")

func box(pos: Vector3, size: Vector3, mat: String, solid = true) -> Node3D:
	var n: Node3D
	if solid:
		n = StaticBody3D.new()
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = size
		col.shape = shape
		n.add_child(col)
	else:
		n = Node3D.new()
	var mi = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = materials[mat]
	n.add_child(mi)
	world.add_child(n)
	n.position = pos
	return n

func text3(pos:Vector3, value:String, size = 44):
	var l = Label3D.new()
	l.text = value
	l.font_size = size
	l.pixel_size = 0.005
	l.modulate = Color("#e8d6ac")
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = false
	world.add_child(l)
	l.position = pos

func lamp(pos:Vector3):
	box(pos + Vector3(0,-0.20,0), Vector3(0.16,0.20,0.16),"gold",false)
	var shade = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = 0.12
	mesh.bottom_radius = 0.23
	mesh.height = 0.34
	mesh.radial_segments = 16
	shade.mesh = mesh
	shade.material_override = materials.shade
	world.add_child(shade)
	shade.position = pos
	var lamp_light = OmniLight3D.new()
	lamp_light.light_color = Color("#ffcc96")
	lamp_light.light_energy = 1.7
	lamp_light.omni_range = 6.0
	lamp_light.shadow_enabled = lamps.size() < 2
	lamp_light.omni_attenuation = 1.6
	world.add_child(lamp_light)
	lamp_light.position = pos
	lamps.append(lamp_light)

func model(asset:String,pos:Vector3,rotation_y = 0.0):
	var path = "res://assets/%s/model.gltf" % asset
	if ResourceLoader.exists(path):
		var scene = load(path) as PackedScene
		if scene:
			var n = scene.instantiate() as Node3D
			if n:
				world.add_child(n)
				n.position = pos
				n.rotation.y = rotation_y
				n.name = asset
				# Approximate collision boxes for imported furniture using source dimensions.
				var bounds = {"Sofa_01":Vector3(1.57,0.80,0.66),"ArmChair_01":Vector3(0.85,1.06,0.77),"WoodenTable_02":Vector3(0.30,0.42,0.30),"WoodenTable_03":Vector3(1.33,0.83,0.57),"ClassicConsole_01":Vector3(1.54,0.95,0.59)}
				if asset == "WoodenTable_02":
					n.scale = Vector3.ONE*2.0
				if bounds.has(asset):
					var size:Vector3 = bounds[asset] * n.scale.x
					var body = StaticBody3D.new()
					var collision = CollisionShape3D.new()
					var hull = BoxShape3D.new()
					hull.size = size
					collision.shape = hull
					body.position = pos + Vector3(0,size.y/2.0,0)
					body.rotation.y = rotation_y
					body.add_child(collision)
					world.add_child(body)
				return
	# Original furniture placeholder when external assets aren't imported.
	box(pos + Vector3(0,0.35,0),Vector3(1.3,0.5,0.7),"wood",false)
	box(pos + Vector3(0,0.65,0),Vector3(1.2,0.2,0.65),"rug",false)
	box(pos + Vector3(0,0.98,0.3),Vector3(1.3,0.72,0.16),"rug",false)
	for x in [-0.6,0.6]:
		box(pos+Vector3(x,0.78,0),Vector3(0.12,0.36,0.65),"wood",false)

func door(pos:Vector3, name_text:String):
	box(pos,Vector3(1.6,2.75,0.18),"wood")
	box(pos+Vector3(0,0,0.12),Vector3(1.24,2.38,0.06),"metal",false)
	box(pos+Vector3(0.53,-0.15,0.19),Vector3(0.09,0.12,0.1),"gold",false)
	text3(pos+Vector3(0,1.45,0.25),name_text)

func target(pos:Vector3, id:String, title:String):
	if id == "key":
		box(pos,Vector3(0.18,0.025,0.11),"gold",false)
		box(pos+Vector3(0,0.017,0),Vector3(0.12,0.01,0.018),"black",false)
	elif id == "fuse":
		box(pos,Vector3(0.4,0.48,0.19),"metal",false)
		box(pos+Vector3(0,0,0.12),Vector3(0.10,0.22,0.09),"gold",false)
	else:
		box(pos,Vector3(0.22,0.22,0.18),"gold",false)
	text3(pos+Vector3(0,0.48,0),title,32)
	targets.append({"pos":pos,"id":id,"title":title,"used":false})

func room(width:float,length:float):
	box(Vector3(0,3.2,-length/2+3),Vector3(width,0.2,length),"cream")
	for side in [-1,1]:
		box(Vector3(side*width/2,1.6,-length/2+3),Vector3(0.25,3.2,length),"wall")
		box(Vector3(side*(width/2-0.19),0.43,-length/2+3),Vector3(0.12,0.85,length),"wood",false)
		box(Vector3(side*(width/2-0.23),0.89,-length/2+3),Vector3(0.16,0.09,length),"gold",false)
		box(Vector3(side*(width/2-0.21),3.01,-length/2+3),Vector3(0.20,0.17,length),"wood",false)
		for z in range(1,-int(length)+5,-4):
			box(Vector3(side*(width/2-0.18),1.8,z),Vector3(0.14,2.1,1.45),"wood",false)
			box(Vector3(side*(width/2-0.27),1.8,z),Vector3(0.04,1.74,1.12),"wall",false)
			lamp(Vector3(side*(width/2-0.52),2.5,z-1.5))
	box(Vector3(0,1.6,3),Vector3(width,3.2,0.25),"wall")
	box(Vector3(0,1.6,3-length),Vector3(width,3.2,0.25),"wall")

func floor_piece(z:float,length:float,width = 8.0):
	box(Vector3(0,-0.15,z),Vector3(width,0.3,length),"floor")
	box(Vector3(0,0.005,z),Vector3(minf(width-0.2,2.7),0.018,length-0.05),"rug",false)

func build_stage():
	clear_touch_state()
	hud_elapsed = 0.0
	if is_instance_valid(audio): audio.reset_motion()
	tension = 0.0
	apparition = null
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	world = Node3D.new()
	add_child(world)
	targets.clear()
	hazards.clear()
	lamps.clear()
	solved = false
	progress = 0
	frozen = false
	energy = 5.0 + skill_time
	clock = 0
	note = ""
	finished = stage >= TITLES.size()
	menu.visible = finished
	if finished:
		status.text = "ENDLESS HOTEL • BİTTİ\n%d deneyim puanı" % xp
		hud.text = "DEMO TAMAMLANDI"
		hint.text = ""
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#121419")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#c5b7af")
	e.ambient_light_energy = 0.32
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_light_color = Color("#50433b")
	e.fog_density = 0.014 if stage in [1,2,4] else 0.006
	env.environment = e
	world.add_child(env)
	var length = 20.0 if stage != 3 else 25.0
	room(8,length)
	if stage == 3:
		floor_piece(0,6)
		for i in range(5):
			box(Vector3(0.55 if i%2==0 else -0.55,-0.18,-4.0-i*2.6),Vector3(2.4,0.35,1.7),"wood")
		floor_piece(-18.6,7)
	else:
		floor_piece(3-length/2,length)
	var exit_z = 3-length+0.4
	door(Vector3(0,1.37,exit_z),"ASANSÖR" if stage < 4 else "ÇIKIŞ")
	target(Vector3(0,1.15,exit_z+0.5),"exit","Kapı")
	match stage:
		0:
			box(Vector3(-2.45,0.55,-4.0),Vector3(1.4,1.1,3.4),"wood")
			box(Vector3(-2.45,1.15,-4),Vector3(1.6,0.13,3.6),"gold")
			model("Sofa_01",Vector3(2.5,0,-2.5),PI/2)
			model("WoodenTable_02",Vector3(2.7,0,-4.5))
			model("WoodenTable_03",Vector3(-2.8,0,-9),PI/2)
			model("ArmChair_01",Vector3(2.6,0,-7))
			target(Vector3(-2.4,1.33,-3.0),"key","Oda kartı")
			text3(Vector3(-2.5,2,-5.5),"KAYIT DEFTERİ • 03:17")
		1:
			var bar = box(Vector3(0,0.08,-8),Vector3(2,0.12,0.48),"gold",false)
			hazards.append(bar)
			target(Vector3(0,1.0,-8),"fuse","Sigorta")
			model("ClassicConsole_01",Vector3(2.9,0,-4),PI/2)
			for i in range(3):
				text3(Vector3(-3.2,2.3,-3-i*3),"03:17")
		2:
			text3(Vector3(0,2,1.5),"DEFTER: AY → ANAHTAR → GÖZ",37)
			target(Vector3(-2,1,-4),"moon","AY")
			target(Vector3(2,1,-8),"eye","GÖZ")
			target(Vector3(-2,1,-12),"key_symbol","ANAHTAR")
			model("ArmChair_01",Vector3(2.5,0,-3))
			model("WoodenTable_02",Vector3(-2,0,-4))
			model("WoodenTable_02",Vector3(2,0,-8))
			model("WoodenTable_02",Vector3(-2,0,-12))
		3:
			target(Vector3(0,1,exit_z+2.5),"anchor","Rüya çapası")
		4:
			target(Vector3(-2.3,1,-3),"memory1","Ev")
			target(Vector3(2.3,1,-7),"memory2","Ses")
			target(Vector3(-2.3,1,-12),"memory3","İsim")
			model("Sofa_01",Vector3(2.5,0,-4),PI/2)
			model("ClassicConsole_01",Vector3(-2.3,0,-3))
			model("WoodenTable_02",Vector3(2.3,0,-7))
			model("WoodenTable_03",Vector3(-2.3,0,-12))
	# A distant silhouette vanishes as the player approaches; no collision.
	if stage in [1,2,4]:
		apparition = box(Vector3(2.8,0.9,exit_z+2.0),Vector3(0.42,1.8,0.28),"black",false)
	player = CharacterBody3D.new()
	var shape = CollisionShape3D.new()
	var cap = CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.7
	shape.shape = cap
	player.add_child(shape)
	world.add_child(player)
	spawn_point = Vector3(0,0.94,1.6)
	player.position = spawn_point
	camera = Camera3D.new()
	camera.position = Vector3(0,0.6,0)
	camera.fov = 80
	camera.near = 0.05
	player.add_child(camera)
	camera.current = true
	yaw = 0
	pitch = 0
	say(STORIES[stage],8)
	refresh()
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func say(v:String, seconds = 3.0):
	note = v
	note_time = seconds

func nearest() -> int:
	if finished or not is_instance_valid(camera):
		return -1
	var best = -1
	var dist = 2.4
	for i in range(targets.size()):
		var t = targets[i]
		if t.used:
			continue
		var d = camera.global_position.distance_to(t.pos)
		if d < dist and -camera.global_transform.basis.z.dot((t.pos-camera.global_position).normalized()) > 0.22:
			best = i
			dist = d
	return best

func interact():
	var i = nearest()
	if i < 0:
		say("Nesneye yaklaş ve bak.")
		return
	apply_target(i)

func apply_target(i:int):
	var t = targets[i]
	if t.used:
		return
	var id: String = t.id
	if id == "exit":
		if not solved:
			say("Kapı kilitli. Önce bölümün gizemini çöz.")
			return
		stage += 1
		xp += 100
		skill_points += 1
		save_game()
		build_stage()
		return
	if id == "fuse" and not frozen:
		say("Önce zamanı durdur.")
		return
	if stage == 2:
		var order = ["moon","key_symbol","eye"]
		if id != order[progress]:
			for item in targets:
				item.used = false
			progress = 0
			say("Yanlış sıra. Simge dizisi sıfırlandı.")
			return
	t.used = true
	progress += 1
	if is_instance_valid(audio):
		audio.play_clip("cue")
	var needed = 3 if stage in [2,4] else 1
	solved = progress >= needed
	say("Kapı açıldı. Asansöre ilerle." if solved else "%d/%d anı" % [progress, needed])
	refresh()

func toggle_time():
	if finished:
		return
	if energy < 0.5 and not frozen:
		say("Zaman gücü yenileniyor.")
		return
	frozen = not frozen
	if is_instance_valid(audio):
		audio.play_clip("freeze")
	say("Zaman dondu." if frozen else "Zaman akıyor.")

func _physics_process(delta):
	if finished or not is_instance_valid(player):
		return
	if frozen:
		energy = maxf(0,energy-delta)
		if energy <= 0:
			frozen = false
	else:
		energy = minf(5.0+skill_time,energy+delta*(0.45+skill_recovery*0.12))
		clock += delta
	for h in hazards:
		h.position.x = sin(clock*1.7)*2.3
		if not frozen and player.position.distance_to(h.position+Vector3(0,0.8,0)) < 0.9:
			reset_player("Güvenlik ışığına yakalandın.")
	if not frozen:
		tension = move_toward(tension, 1.0 if stage in [1,2,4] and not solved else 0.0, delta*0.035)
	if is_instance_valid(apparition) and apparition.visible and player.position.distance_to(apparition.position) < 4.0:
		apparition.hide()
		say("Bir anlığına yalnız olmadığını hissettin.",4.0)
	for i in range(lamps.size()):
		var flicker = pow(maxf(0.0,sin(clock*8.0+i*2.1)),12.0)
		lamps[i].light_energy = maxf(0.2,1.4 + 0.3*sin(clock*1.9+i*2.1)-tension*flicker)
	var axis = move_axis
	axis += Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	axis = axis.limit_length()
	player.rotation.y = yaw
	camera.rotation.x = pitch
	var v = player.transform.basis * Vector3(axis.x,0,axis.y)
	var acceleration = 30.0 if player.is_on_floor() else 14.0
	player.velocity.x = move_toward(player.velocity.x,v.x*4.2,acceleration*delta)
	player.velocity.z = move_toward(player.velocity.z,v.z*4.2,acceleration*delta)
	if jump_request:
		jump_buffer = 0.12
	jump_request = false
	jump_buffer = maxf(0.0,jump_buffer-delta)
	if player.is_on_floor():
		ground_grace = 0.10
	else:
		ground_grace = maxf(0.0,ground_grace-delta)
		player.velocity.y -= 14.0*delta
	if jump_buffer > 0.0 and ground_grace > 0.0:
		player.velocity.y = 5.9
		jump_buffer = 0.0
		ground_grace = 0.0
	var prev = player.position
	player.move_and_slide()
	var travel = player.position-prev
	if is_instance_valid(audio):
		audio.motion(Vector2(travel.x,travel.z).length(),player.is_on_floor(),absf(player.position.x)<1.35 and stage!=3,tension,frozen,delta)
	if player.position.y < -4:
		reset_player("Rüya çöktü. Yeniden dene.")
	note_time -= delta
	hud_elapsed += delta
	if hud_elapsed >= 0.1:
		hud_elapsed = 0.0
		refresh()

func reset_player(message:String):
	player.position = spawn_point
	if is_instance_valid(audio): audio.reset_motion()
	player.velocity = Vector3.ZERO
	jump_buffer = 0.0
	ground_grace = 0.0
	say(message)

func refresh():
	hud.text = "%02d/05  %s  •  XP %d  •  Zaman %.1f s" % [stage+1,TITLES[stage],xp,energy]
	status.text = note if note_time > 0 else ("Kapı açıldı" if solved else STORIES[stage])
	var i = nearest()
	hint.text = "ETKİLEŞ: "+targets[i].title if i >= 0 else "·"

func make_audio():
	audio = preload("res://hotel_audio.gd").new()
	add_child(audio)

func toggle_audio():
	audio.set_enabled(not audio.enabled)
	audio_button.text = "SES: AÇIK" if audio.enabled else "SES: KAPALI"

func upgrade_skill(which: String):
	if skill_points <= 0:
		say("Yetenek puanı yok.")
		return
	if which == "time" and skill_time < 3:
		skill_time += 1
	elif which == "recovery" and skill_recovery < 3:
		skill_recovery += 1
	else:
		say("Yetenek en yüksek seviyede.")
		return
	skill_points -= 1
	save_game()
	say("Yetenek geliştirildi.")

func make_ui():
	var layer = CanvasLayer.new()
	add_child(layer)
	var root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	hud = Label.new()
	hud.position = Vector2(24,12)
	hud.add_theme_font_size_override("font_size",25)
	root.add_child(hud)
	status = Label.new()
	status.position = Vector2(24,52)
	status.size = Vector2(1200,90)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size",22)
	root.add_child(status)
	hint = Label.new()
	hint.position = Vector2(440,320)
	hint.size = Vector2(400,50)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",24)
	root.add_child(hint)
	make_button(root,"ETKİLEŞ",Vector2(1060,480),interact)
	make_button(root,"ZAMAN",Vector2(1060,570),toggle_time)
	make_button(root,"ZIPLA",Vector2(880,570),func(): jump_request = true)
	make_button(root,"YETENEK",Vector2(1060,100),func(): skill_menu.visible = not skill_menu.visible)
	audio_button = make_button(root,"SES: AÇIK" if audio.enabled else "SES: KAPALI",Vector2(1060,185),toggle_audio)
	skill_menu = PanelContainer.new()
	skill_menu.position = Vector2(740,270)
	root.add_child(skill_menu)
	var skills = VBoxContainer.new()
	skill_menu.add_child(skills)
	for item in [["Zaman kapasitesi +1 sn","time"],["Yenilenme hızı +0.12","recovery"]]:
		var skill_button = Button.new()
		skill_button.text = item[0]
		skill_button.custom_minimum_size = Vector2(300,65)
		skills.add_child(skill_button)
		skill_button.pressed.connect(upgrade_skill.bind(item[1]))
	skill_menu.hide()
	var joystick = Label.new()
	joystick.text = "◀   ↑   ▶\n      ↓"
	joystick.position = Vector2(50,520)
	joystick.add_theme_font_size_override("font_size",37)
	joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(joystick)
	menu = PanelContainer.new()
	menu.position = Vector2(480,280)
	root.add_child(menu)
	var b = Button.new()
	b.text = "YENİ OYUN"
	b.custom_minimum_size = Vector2(320,90)
	menu.add_child(b)
	b.pressed.connect(func(): stage=0; xp=0; skill_time=0; skill_recovery=0; skill_points=0; save_game(); build_stage())
	menu.hide()

func make_button(root:Control,label:String,pos:Vector2,action:Callable) -> Button:
	var b = Button.new()
	b.text = label
	b.position = pos
	b.size = Vector2(170,75)
	b.add_theme_font_size_override("font_size",23)
	b.focus_mode = Control.FOCUS_NONE
	root.add_child(b)
	b.button_down.connect(action)
	return b

func clear_touch_state():
	move_id = -1
	look_id = -1
	move_axis = Vector2.ZERO
	jump_request = false
	jump_buffer = 0.0
	ground_grace = 0.0

func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		clear_touch_state()

func _input(event):
	# Release tracking must also run when a UI button consumes the touch.
	if event is InputEventScreenTouch and not event.pressed:
		if event.index == move_id:
			move_id = -1
			move_axis = Vector2.ZERO
		if event.index == look_id:
			look_id = -1

func _unhandled_input(event):
	if finished:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < 410 and event.position.y > 320 and move_id == -1:
				move_id = event.index
				move_origin = event.position
			elif event.position.x >= 410 and look_id == -1:
				look_id = event.index
		else:
			if event.index == move_id:
				move_id = -1
				move_axis = Vector2.ZERO
			if event.index == look_id:
				look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_id:
			move_axis = ((event.position-move_origin)/85).limit_length()
		elif event.index == look_id:
			yaw -= event.relative.x*0.004
			pitch = clampf(pitch-event.relative.y*0.004,-1.25,1.25)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x*0.0025
		pitch = clampf(pitch-event.relative.y*0.0025,-1.25,1.25)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_E: interact()
			KEY_F: toggle_time()
			KEY_SPACE: jump_request = true
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
