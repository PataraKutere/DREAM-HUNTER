extends Node3D

const SAVE = "user://dream_hunter.cfg"
const TITLES = ["Resepsiyon", "Saatlerin Koridoru", "Kayıp Misafir", "Çatlak Kat", "Uyanış", "Çamaşırhane", "Kayıp Arşiv", "Asansör Boşluğu", "Ayna Katı", "Son Gece", "Son İstasyon", "Karanlık Tünel", "Hayalet Tren", "Kontrol Merkezi", "Sonsuz Hat"]
const STORIES = [
	"03:17. Otel kayıt defterinde kendi adın var. Resepsiyonun arkasındaki defteri incele.",
	"Saatler durmuş değil; seni izliyorlar. İki devreyi zaman duruyorken onar.",
	"Misafir 317 hiç çıkış yapmadı. Üç simgenin sırasını mektupta ara.",
	"Otel parçalanıyor. Güvenli adacıkları kullanıp iki çapa noktasına ulaş.",
	"Bu otel senin hafızandan inşa edilmiş. Anıları topla, son saati sustur.",
	"Uyanamadın. Alt katın buharı kapıyı kilitlemiş. Bakım levhasını oku, basıncı düşür.",
	"Arşivde olmayan bir oda var. Dosyada yazan dört rakamı doğru sırayla gir.",
	"Asansör kabini yok. Kirişlerden geç, hareketli platformu dondur ve çıkışa ulaş.",
	"Aynadaki gölge artık seninle birlikte hareket ediyor. İki mührü zaman durmuşken kır.",
	"Son alarm çalıyor. Üç hatırayı sırasıyla birleştir ve uyanış düğmesini dondur.",
	"03:19. Otel asansörü seni terk edilmiş metroya indirdi. Bakım talimatını bul, iki sigortayı tak ve sinyali aç.",
	"Tüneldeki anons adını söylüyor. Gölge peşinde; iki acil durum lambasını yak ve sığınağa ulaş.",
	"Boşluğa giden tren hareketi hiç bırakmıyor. Vagonlara sıçra, peron çapasını kaydet ve treni dondur.",
	"Kontrol merkezinde hat haritasını bul. Makasları doğru sıraya getir, kırmızı sinyali zaman durmuşken değiştir.",
	"Son trenin yolcuları hatıralarından ibaret. Üç bileti topla, zaman durmuşken sürücü panelini çalıştır."
]
const LAYOUTS = [[10.0,26.0],[6.0,28.0],[10.0,30.0],[8.0,30.0],[12.0,28.0],[10.0,29.0],[12.0,32.0],[9.0,32.0],[8.0,30.0],[12.0,34.0],[12.0,34.0],[8.0,38.0],[10.0,32.0],[14.0,36.0],[12.0,40.0]]
const SYMBOL_ORDER = ["moon","key_symbol","eye"]
const RAIL_ORDER = ["rail_b","rail_a","rail_c"]
var stage = 0
var frontier = 0
var saved_anchors: Dictionary = {}
var metro_indicators: Dictionary = {}
var metro_switch_rails: Dictionary = {}
var metro_button: Button
var hotel_button: Button
var xp = 0
var skill_time = 0
var skill_recovery = 0
var skill_points = 0
var skill_speed = 0
var skill_focus = 0
var sensitivity = 1.0
var menu_title: Label
var menu_info: Label
var continue_button: Button
var menu_mode = "home"
var joystick: Control
var skill_info: Label
var energy_bar: ProgressBar
var new_confirm = false
const ARCHIVE_CODE = ["digit_3","digit_1","digit_7","digit_3"]
const ECHO_ORDER = ["echo_home","echo_voice","echo_name"]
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
var exit_door: Node3D
var checkpoint: Vector3
var flags: Dictionary = {}
var journal: Array[String] = []
var journal_panel: PanelContainer
var journal_label: Label
var objective_label: Label
var threat_label: Label
var threat_active = false
var threat_visible = false
var shadow_cooldown = 0.0
var falls = 0
var parkour_saved = false
var platform: AnimatableBody3D
var platform_origin: Vector3
var stage_width = 8.0
var stage_length = 20.0
var light_elapsed = 0.0
var environment: Environment
var scene_cache: Dictionary = {}
var props: Array[Dictionary] = []
var static_count = 0
var batch_count = 0
var shadow_elapsed = 0.0
var graphics_quality = 1
var quality_label: Button
var bob_clock = 0.0
var camera_bob = 0.0
var dread_cooldown = 0.0
var lamp_tint = Color("#ffcc96")
const PALETTES = [Color("#ffd5a5"),Color("#e1bb8e"),Color("#eac7a1"),Color("#8ca5b5"),Color("#d9ae93"),Color("#a5cbc6"),Color("#dbcba1"),Color("#9cb6d1"),Color("#b6c9e3"),Color("#e3b18c"),Color("#8fd8d2"),Color("#b28779"),Color("#89b6d8"),Color("#b5ddab"),Color("#dc9a89")]

func _ready():
	load_game()
	make_materials()
	make_audio()
	make_ui()
	apply_quality()
	build_stage()
	if DisplayServer.get_name() != "headless" : show_menu("finished" if finished else "home")

func load_game():
	var c = ConfigFile.new()
	if c.load(SAVE) == OK:
		stage = clampi(int(c.get_value("game","stage",0)),0,TITLES.size())
		xp = maxi(0,int(c.get_value("game","xp",0)))
		frontier = clampi(int(c.get_value("game","frontier",maxi(stage,floori(xp/100.0)))),0,TITLES.size())
		skill_time = clampi(int(c.get_value("game","skill_time",0)),0,3)
		skill_recovery = clampi(int(c.get_value("game","skill_recovery",0)),0,3)
		skill_points = maxi(0,int(c.get_value("game","skill_points",0)))
		saved_anchors = c.get_value("game","anchors",{})
		var legacy_anchor=int(c.get_value("game","anchor_stage",stage if bool(c.get_value("game","parkour_checkpoint",false)) else -1))
		if legacy_anchor in [3,7,12]: saved_anchors[legacy_anchor]=true
		parkour_saved = stage in [3,7,12] and saved_anchors.has(stage)
		skill_speed = clampi(int(c.get_value("game","skill_speed",0)),0,3)
		skill_focus = clampi(int(c.get_value("game","skill_focus",0)),0,3)
		sensitivity = clampf(float(c.get_value("settings","sensitivity",1.0)),0.5,2.0)
		graphics_quality = clampi(int(c.get_value("settings","graphics_quality",1)),0,2)

func save_game():
	var c = ConfigFile.new()
	c.set_value("game","stage",stage)
	c.set_value("game","frontier",frontier)
	if parkour_saved and stage in [3,7,12]: saved_anchors[stage]=true
	c.set_value("game","anchors",saved_anchors)
	c.set_value("game","xp",xp)
	c.set_value("game","skill_time",skill_time)
	c.set_value("game","skill_recovery",skill_recovery)
	c.set_value("game","skill_points",skill_points)
	c.set_value("game","parkour_checkpoint",stage in [3,7,12] and parkour_saved)
	c.set_value("game","skill_speed",skill_speed)
	c.set_value("game","skill_focus",skill_focus)
	c.set_value("settings","sensitivity",sensitivity)
	c.set_value("settings","graphics_quality",graphics_quality)
	c.set_value("game","schema",7)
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
	materials["tile"] = StandardMaterial3D.new()
	apply_surface("tile","worn_tile_floor",Color.WHITE,0.85)
	materials["concrete"] = StandardMaterial3D.new()
	apply_surface("concrete","painted_plaster_wall",Color("#777e80"),1.25)
	for key in ["safety","signal_green","signal_red","steel"]:
		var m=StandardMaterial3D.new()
		m.albedo_color={"safety":Color("#d3a52d"),"signal_green":Color("#48de9a"),"signal_red":Color("#db423b"),"steel":Color("#8797a1")}[key]
		m.metallic=.65 if key=="steel" else .1
		m.roughness=.38
		if key.begins_with("signal"):
			m.emission_enabled=true
			m.emission=m.albedo_color
			m.emission_energy_multiplier=1.8
		materials[key]=m
	var mirror = StandardMaterial3D.new()
	mirror.albedo_color = Color("#b5c4d4")
	mirror.metallic = 1.0
	mirror.roughness = .16
	materials["mirror"] = mirror
	var red = StandardMaterial3D.new()
	red.albedo_color = Color("#8b2724")
	red.metallic = .65
	red.roughness = .43
	materials["red"] = red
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
	n.set_meta("static_box",true)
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
	lamp_light.light_color = lamp_tint
	lamp_light.light_energy = 1.7
	lamp_light.omni_range = 5.4
	lamp_light.shadow_enabled = lamps.size() < 2
	lamp_light.omni_attenuation = 1.6
	world.add_child(lamp_light)
	lamp_light.position = pos
	lamps.append(lamp_light)

func asset_scene(asset:String) -> PackedScene:
	if not scene_cache.has(asset):
		var path = "res://assets/%s/model.gltf" % asset
		if ResourceLoader.exists(path):
			scene_cache[asset] = load(path) as PackedScene
	return scene_cache.get(asset,null)

func model(asset:String,pos:Vector3,rotation_y = 0.0):
	var scene = asset_scene(asset)
	if scene:
		if scene:
			var n = scene.instantiate() as Node3D
			if n:
				world.add_child(n)
				n.position = pos
				n.rotation.y = rotation_y
				n.name = asset
				# Approximate collision boxes for imported furniture using source dimensions.
				var bounds = {"Sofa_01":Vector3(1.57,0.80,0.66),"ArmChair_01":Vector3(0.85,1.06,0.77),"WoodenTable_02":Vector3(0.30,0.42,0.30),"WoodenTable_03":Vector3(1.33,0.83,0.57),"ClassicConsole_01":Vector3(1.54,0.95,0.59),"GothicCabinet_01":Vector3(1.72,2.36,1.02),"GothicBed_01":Vector3(1.50,1.54,2.05),"Shelf_01":Vector3(1.01,2.09,.52),"painted_wooden_chair_02":Vector3(.66,1.27,.65),"vintage_grandfather_clock_01":Vector3(.65,2.20,.48),"utility_box_02":Vector3(.65,1.1,.45),"Barrel_02":Vector3(.60,.9,.60),"power_box_01":Vector3(.70,1.20,.40)}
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

func model_bounds(node:Node3D) -> AABB:
	var result = AABB()
	var found = false
	for child in node.find_children("*","MeshInstance3D",true,false):
		var mesh_node = child as MeshInstance3D
		if mesh_node.mesh == null: continue
		var relative = node.global_transform.affine_inverse()*mesh_node.global_transform
		var bounds = relative * mesh_node.get_aabb()
		result = result.merge(bounds) if found else bounds
		found = true
	return result

func physical_prop(asset:String,pos:Vector3):
	var scene = asset_scene(asset)
	if scene == null: return
	var body = RigidBody3D.new()
	body.name = "Prop_"+asset
	body.mass = 5.0
	body.linear_damp = 1.6
	body.angular_damp = 2.2
	body.continuous_cd = true
	body.position = pos
	world.add_child(body)
	var visual = scene.instantiate() as Node3D
	body.add_child(visual)
	var bounds = model_bounds(visual)
	if bounds.size.length()<.05:
		body.queue_free()
		return
	var center = bounds.get_center()
	visual.position = -center
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = bounds.size.max(Vector3(.08,.08,.08))
	collision.shape = shape
	body.add_child(collision)
	body.position.y = shape.size.y/2.0+.04
	var id = "prop_"+str(props.size())
	var item = {"pos":body.position,"id":id,"title":"Bavulu it" if asset=="vintage_suitcase" else "Sandığı it","used":false,"visual":visual,"body":body}
	targets.append(item)
	props.append({"body":body,"target":item,"spawn":body.position})

func batch_architecture():
	# Batch only original world-root BoxMesh geometry. Keep collision and interactive bodies.
	var groups: Dictionary = {}
	var unit = BoxMesh.new()
	unit.size = Vector3.ONE
	for n in world.get_children():
		if not n is Node3D or not n.has_meta("static_box") or n==exit_door: continue
		if n.get_child_count()>2: continue
		var mesh_node: MeshInstance3D
		var has_light = false
		for child in n.get_children():
			if child is Light3D: has_light=true
			if child is MeshInstance3D: mesh_node=child
		if has_light or mesh_node==null or not mesh_node.mesh is BoxMesh: continue
		var mat = mesh_node.material_override
		var chunk = floori(n.position.z/8.0)
		var key = str(mat.get_instance_id())+":"+str(chunk)
		if not groups.has(key): groups[key] = {"material":mat,"xforms":[],"nodes":[]}
		var xform = mesh_node.global_transform
		xform.basis = xform.basis.scaled(mesh_node.mesh.size)
		groups[key].xforms.append(xform)
		groups[key].nodes.append(mesh_node)
	static_count=0
	batch_count=0
	for item in groups.values():
		if item.xforms.size()<2: continue
		var mm = MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=unit
		mm.instance_count=item.xforms.size()
		for i in range(item.xforms.size()):
			mm.set_instance_transform(i,item.xforms[i])
			item.nodes[i].hide()
		var inst=MultiMeshInstance3D.new()
		inst.name="ArchitectureBatch"
		inst.multimesh=mm
		inst.material_override=item.material
		world.add_child(inst)
		static_count+=item.xforms.size()
		batch_count+=1

func dress_stage():
	# Keep floor traversal/mission approach paths clear; side alcoves carry props.
	match stage:
		0:
			model("GothicCabinet_01",Vector3(-4.0,0,-17),PI/2)
			model("vintage_grandfather_clock_01",Vector3(4.0,0,-10),-PI/2)
			physical_prop("vintage_suitcase",Vector3(3.7,0,-11))
		1:
			model("vintage_grandfather_clock_01",Vector3(-2.3,0,-4),PI/2)
			model("vintage_grandfather_clock_01",Vector3(2.3,0,-21),-PI/2)
		2:
			model("GothicBed_01",Vector3(3.55,0,-10),PI/2)
			model("GothicCabinet_01",Vector3(-3.8,0,-22),PI/2)
			physical_prop("vintage_suitcase",Vector3(3.8,0,-4.8))
		3:
			model("painted_wooden_chair_02",Vector3(-2.9,0,-.7),PI/2)
			physical_prop("wooden_crate_01",Vector3(2.9,0,-.6))
		4:
			model("GothicBed_01",Vector3(3.9,0,-13),PI/2)
			model("vintage_grandfather_clock_01",Vector3(-4.9,0,-23),PI/2)
		5:
			model("Shelf_01",Vector3(-4.5,0,-5),PI/2)
			physical_prop("wooden_crate_01",Vector3(3.6,0,-5))
			physical_prop("vintage_suitcase",Vector3(-3.8,0,-21))
		6:
			model("Shelf_01",Vector3(4.8,0,-4),-PI/2)
			model("Shelf_01",Vector3(4.8,0,-14),-PI/2)
			model("GothicCabinet_01",Vector3(-4.5,0,-26),PI/2)
		7:
			physical_prop("wooden_crate_01",Vector3(3.2,0,-.5))
			model("painted_wooden_chair_02",Vector3(-3.0,0,-25),PI/2)
		8:
			model("vintage_grandfather_clock_01",Vector3(2.9,0,-7),-PI/2)
		9:
			model("GothicBed_01",Vector3(4.2,0,-13),PI/2)
			model("GothicCabinet_01",Vector3(-4.4,0,-26),PI/2)
			model("vintage_grandfather_clock_01",Vector3(4.7,0,-29),-PI/2)

func set_prop_frozen(value:bool):
	for entry in props:
		var body:RigidBody3D=entry.body
		if body.freeze!=value:
			body.freeze=value
			if not value: body.sleeping=false

func apply_quality():
	get_viewport().scaling_3d_scale = [0.72,0.88,1.0][graphics_quality]
	if is_instance_valid(quality_label):
		quality_label.text = ["GRAFİK: PERFORMANS","GRAFİK: DENGELİ","GRAFİK: YÜKSEK"][graphics_quality]

func cycle_quality():
	graphics_quality=(graphics_quality+1)%3
	apply_quality()
	save_game()

func door(pos:Vector3, name_text:String):
	exit_door = box(pos,Vector3(1.6,2.75,0.18),"wood")
	var panel = box(pos+Vector3(0,0,0.12),Vector3(1.24,2.38,0.06),"metal",false)
	panel.reparent(exit_door)
	var knob = box(pos+Vector3(0.53,-0.15,0.19),Vector3(0.09,0.12,0.1),"gold",false)
	knob.reparent(exit_door)
	text3(pos+Vector3(0,1.45,0.25),name_text)

func target(pos:Vector3, id:String, title:String):
	var anchor = Node3D.new()
	anchor.name = "Target_"+id
	world.add_child(anchor)
	anchor.position = pos
	var marker: Node3D
	if id == "key" or id.begins_with("clue") or id == "register":
		marker = box(pos,Vector3(0.26,0.035,0.18),"cream",false)
		box(pos+Vector3(0,0.024,0),Vector3(0.18,0.012,0.025),"black",false).reparent(anchor)
	elif id.begins_with("valve"):
		var wheel = MeshInstance3D.new()
		var torus = TorusMesh.new()
		torus.inner_radius=.11
		torus.outer_radius=.20
		torus.rings=16
		torus.ring_segments=10
		wheel.mesh=torus
		wheel.material_override=materials.red
		anchor.add_child(wheel)
		wheel.rotation.x=PI/2
		marker=box(pos,Vector3(.08,.08,.16),"metal",false)
		anchor.set_meta("actuator",wheel)
	elif id.begins_with("fuse"):
		marker = box(pos,Vector3(0.4,0.48,0.19),"metal",false)
		var lever=box(pos+Vector3(0,0,0.12),Vector3(0.10,0.22,0.09),"gold",false)
		lever.reparent(anchor)
		anchor.set_meta("actuator",lever)
	elif id == "exit":
		marker = box(pos,Vector3(0.12,0.18,0.05),"gold",false)
	else:
		marker = box(pos,Vector3(0.22,0.22,0.18),"gold",false)
	marker.reparent(anchor)
	if id in SYMBOL_ORDER or id.begins_with("fuse") or id.begins_with("valve") or id.begins_with("digit") or id.begins_with("seal") or id.begins_with("echo") or stage>=10 or id in ["checkpoint","anchor","final_clock","wake"]:
		var label = Label3D.new()
		label.text = title.to_upper()
		label.font_size = 36
		label.pixel_size = 0.0045
		label.modulate = Color("#e8c68e")
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		anchor.add_child(label)
		label.position.y = 0.43
	targets.append({"pos":pos,"id":id,"title":title,"used":false,"visual":anchor})

func partition(z:float, gap_x:float, gap_width:float = 2.3):
	# Real collision walls define side rooms without blocking the intended route.
	var left = gap_x-gap_width/2.0+stage_width/2.0
	var right = stage_width/2.0-gap_x-gap_width/2.0
	if left > 0.1:
		box(Vector3(-stage_width/2.0+left/2.0,1.6,z),Vector3(left,3.2,0.24),"wall")
	if right > 0.1:
		box(Vector3(stage_width/2.0-right/2.0,1.6,z),Vector3(right,3.2,0.24),"wall")
	box(Vector3(gap_x,2.85,z),Vector3(gap_width,0.7,0.28),"wood")
	for side in [-1,1]:
		box(Vector3(gap_x+side*gap_width/2.0,1.4,z),Vector3(0.16,2.8,0.34),"wood",false)

func sensor(z:float, phase:float):
	var bar = box(Vector3(0,0.08,z),Vector3(1.35,0.12,0.5),"shade",false)
	var glow = OmniLight3D.new()
	glow.light_color = Color("#e34536")
	glow.light_energy = 1.2
	glow.omni_range = 2.2
	bar.add_child(glow)
	glow.position.y = 0.55
	hazards.append({"node":bar,"phase":phase,"range":stage_width/2.0-0.85})

func make_shadow(pos:Vector3):
	apparition = Node3D.new()
	world.add_child(apparition)
	apparition.position = pos
	# Original low-detail shadow, not a humanoid character asset.
	for part in [[Vector3(0,1.2,0),0.26,0.84],[Vector3(0,1.77,0),0.18,0.36],[Vector3(-0.12,0.45,0),0.12,0.86],[Vector3(0.12,0.45,0),0.12,0.86],[Vector3(-0.31,1.10,0),0.09,0.67],[Vector3(0.31,1.10,0),0.09,0.67]]:
		var mesh = CapsuleMesh.new()
		mesh.radius = part[1]
		mesh.height = part[2]
		mesh.radial_segments = 12
		mesh.rings = 4
		var mi = MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = materials.black
		apparition.add_child(mi)
		mi.position = part[0]
	apparition.hide()

func moving_bridge(pos:Vector3):
	platform = AnimatableBody3D.new()
	platform.position = pos
	platform_origin = pos
	var shape = CollisionShape3D.new()
	var hull = BoxShape3D.new()
	hull.size = Vector3(2.6,0.26,1.8)
	shape.shape = hull
	platform.add_child(shape)
	var mi = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = hull.size
	mi.mesh = mesh
	mi.material_override = materials.steel if stage==12 else materials.wood
	platform.add_child(mi)
	world.add_child(platform)

func metro_room(width:float,length:float):
	var mid=3-length/2
	box(Vector3(0,4.3,mid),Vector3(width,.28,length),"concrete")
	for side in [-1,1]:
		box(Vector3(side*width/2,2.1,mid),Vector3(.28,4.4,length),"concrete")
		box(Vector3(side*(width/2-.19),.55,mid),Vector3(.12,1.05,length),"tile",false)
		box(Vector3(side*(width/2-.25),3.6,mid),Vector3(.32,.20,length),"metal",false)
		for z in range(1,-int(length)+5,-5):
			box(Vector3(side*(width/2-.40),2.1,z),Vector3(.58,4.2,.75),"steel")
			box(Vector3(side*(width/2-.6),3.25,z-2),Vector3(.55,.13,2.2),"shade",false)
			lamp(Vector3(side*(width/2-.8),3.0,z-2))
			box(Vector3(side*(width/2-.33),1.15,z-1),Vector3(.06,.18,3.3),"safety",false)
	for z in range(1,-int(length)+5,-4):
		box(Vector3(0,4.05,z),Vector3(width,.36,.42),"metal",false)
	for z in [3.0,3.0-length]:
		box(Vector3(0,2.1,z),Vector3(width,4.4,.25),"concrete")
	# Track bed and rails are below the walking surface; no false collision across gaps.
	for z in range(1,-int(length)+4,-1):
		box(Vector3(0,-.67 if stage==12 else -.19,z),Vector3(2.7,.13,.24),"wood",false)
	for x in [-.83,.83]:
		box(Vector3(x,-.46 if stage==12 else -.06,mid),Vector3(.12,.13,length),"steel",false)
		box(Vector3(x,-.57 if stage==12 else -.13,mid),Vector3(.20,.09,length),"metal",false)
	if stage!=12:
		box(Vector3(0,-.28,mid),Vector3(2.8,.3,length),"concrete")
		for side in [-1,1]:
			var w=width/2-1.4
			box(Vector3(side*(1.4+w/2),-.14,mid),Vector3(w,.28,length),"tile")
			box(Vector3(side*1.48,.007,mid),Vector3(.15,.018,length),"safety",false)
	else:
		# The deep track trench is a fall hazard, unlike the other stations.
		box(Vector3(0,-4.8,mid),Vector3(width,.2,length),"concrete",false)
	text3(Vector3(0,3.1,-1.5),"KAYIP METRO • HAT 317",55)

func train_car(pos:Vector3, moving=false):
	# Original segmented wagon shell, built around the walkable roof collision.
	var parent:Node3D=platform if moving else world
	var parts=[
		[Vector3(0,-.36,0),Vector3(2.4,.38,1.7),"steel"],
		[Vector3(0,-.93,0),Vector3(2.3,.75,1.68),"metal"],
		[Vector3(0,-1.38,0),Vector3(2.45,.18,1.75),"black"],
		[Vector3(0,-.55,.865),Vector3(1.28,.38,.045),"mirror"],
		[Vector3(0,-.55,-.865),Vector3(1.28,.38,.045),"mirror"],
		[Vector3(-.81,-.81,.86),Vector3(.34,.74,.055),"steel"],
		[Vector3(.81,-.81,.86),Vector3(.34,.74,.055),"steel"],
		[Vector3(0,-1.05,.87),Vector3(2.27,.12,.04),"red"],
		[Vector3(-.76,-1.18,.88),Vector3(.24,.14,.05),"shade"],
		[Vector3(.76,-1.18,.88),Vector3(.24,.14,.05),"shade"]]
	for part in parts:
		var mesh=box(pos+part[0],part[1],part[2],false)
		if moving: mesh.reparent(parent)
	for side in [-1,1]:
		var panel=box(pos+Vector3(side*1.18,-.66,0),Vector3(.045,.38,1.25),"mirror",false)
		if moving: panel.reparent(parent)

func metro_console(pos:Vector3,id:String,title:String):
	model("utility_box_02",Vector3(pos.x,0,pos.z-.38))
	target(pos,id,title)
	# Status lamps remain visible after activation; moving rail segments show the chosen route.
	var indicator=box(pos+Vector3(0,.37,-.12),Vector3(.19,.11,.08),"signal_red",false)
	indicator.remove_meta("static_box")
	metro_indicators[id]=indicator.get_child(0)
	if id.begins_with("rail_"):
		var rail=box(Vector3(0,.04,pos.z),Vector3(.11,.12,3.0),"steel",false)
		rail.remove_meta("static_box")
		metro_switch_rails[id]=rail

func metro_dress():
	var edge=stage_width/2-1.05
	model("power_box_01",Vector3(-edge,0,-1.0 if stage==12 else -3.5),PI/2)
	model("Barrel_02",Vector3(edge,0,-1.0 if stage==12 else -5.5))
	if stage!=12:
		for z in [-8.0,-20.0]:
			model("Barrel_02",Vector3(-edge,0,z))
			model("Shelf_01",Vector3(edge,0,z),-PI/2)
		physical_prop("wooden_crate_01",Vector3(edge,0,-11))
		model("vintage_suitcase",Vector3(-edge,0,-15))
	else:
		physical_prop("wooden_crate_01",Vector3(edge-1,0,0))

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
	box(Vector3(0,-0.15,z),Vector3(width,0.3,length),"tile" if stage in [5,7,8,12] else "floor")
	if stage not in [5,7,8,12]:
		box(Vector3(0,0.005,z),Vector3(minf(width-0.2,2.7),0.018,length-0.05),"rug",false)

func build_stage():
	clear_touch_state()
	hud_elapsed = 0.0
	if is_instance_valid(audio): audio.reset_motion()
	tension = 0.0
	apparition = null
	platform = null
	exit_door = null
	flags.clear()
	metro_indicators.clear()
	metro_switch_rails.clear()
	journal.clear()
	falls = 0
	threat_active = false
	threat_visible = false
	shadow_cooldown = 0.0
	light_elapsed = 0.0
	shadow_elapsed=0.0
	bob_clock=0.0
	camera_bob=0.0
	dread_cooldown=9.0
	props.clear()
	static_count=0
	batch_count=0
	if is_instance_valid(journal_panel): journal_panel.hide()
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
	menu.visible = false
	if finished:
		status.text = "İKİ RÜYA • BİTTİ\n%d deneyim puanı" % xp
		hud.text = "LOST METRO TAMAMLANDI"
		hint.text = ""
		objective_label.text = ""
		threat_label.text = ""
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		show_menu("finished")
		return
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#121419")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#c5b7af")
	e.ambient_light_energy = .38 if stage in [0,2,6] else .27
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_light_color = PALETTES[stage]*.35
	e.fog_density = .018 if stage in [3,5,7,8,9,11,12,14] else .007
	e.fog_sky_affect=0.0
	env.environment = e
	environment=e
	lamp_tint=PALETTES[stage]
	world.add_child(env)
	stage_width = LAYOUTS[stage][0]
	stage_length = LAYOUTS[stage][1]
	if stage>=10: metro_room(stage_width,stage_length)
	else: room(stage_width,stage_length)
	if stage == 12:
		floor_piece(0,6,stage_width)
		for i in range(5):
			var h=[.1,.42,.67,.42,.14][i]
			var pos=Vector3(-.65 if i%2==0 else .65,h,-4.0-i*2.6)
			box(pos-Vector3(0,.18,0),Vector3(2.5,.35,1.8),"steel")
			train_car(pos)
		box(Vector3(0,.05,-16.8),Vector3(6,.35,2.3),"tile")
		moving_bridge(Vector3(0,.18,-20))
		train_car(platform.position,true)
		floor_piece(-25,8,stage_width)
	elif stage == 3:
		floor_piece(0,6,stage_width)
		# A raised landing halfway through, plus a time-sensitive moving final slab.
		for i in range(5):
			var height = 0.15 if i%2==0 else 0.38
			box(Vector3(0.55 if i%2==0 else -0.55,height-0.18,-4.0-i*2.6),Vector3(2.4,0.35,1.7),"wood")
		box(Vector3(0,0.03,-16.8),Vector3(5.8,0.35,2.2),"floor")
		moving_bridge(Vector3(0,0.14,-20.0))
		floor_piece(-24.0,6,stage_width)
		# Side wall damage and beams emphasize the collapsed floor without false walkable geometry.
		for side in [-1,1]:
			for z in [-5.0,-11.0,-18.0]:
				box(Vector3(side*3.5,-0.12,z),Vector3(0.45,0.5,2.0),"wood",false)
	elif stage == 7:
		floor_piece(0,6,stage_width)
		for i in range(5):
			var height = [0.1,0.42,0.67,0.42,0.14][i]
			box(Vector3(-0.65 if i%2==0 else 0.65,height-0.18,-4.0-i*2.6),Vector3(2.5,0.35,1.8),"metal")
		box(Vector3(0,0.05,-16.8),Vector3(6,0.35,2.3),"floor")
		moving_bridge(Vector3(0,0.18,-20.0))
		floor_piece(-25,8,stage_width)
		for side in [-1,1]:
			for z in [-4,-10,-16,-22]:
				box(Vector3(side*3.8,1.5,z),Vector3(.18,3,.18),"metal",false)
	elif stage<10:
		floor_piece(3-stage_length/2,stage_length,stage_width)
	var exit_z = 3-stage_length+0.4
	door(Vector3(0,1.37,exit_z),"ASANSÖR" if stage < 9 else "ÇIKIŞ")
	target(Vector3(0,1.15,exit_z+0.65),"exit","Asansör" if stage<9 else "Çıkış")
	match stage:
		0:
			box(Vector3(-2.45,0.55,-4.0),Vector3(1.4,1.1,3.4),"wood")
			box(Vector3(-2.45,1.15,-4),Vector3(1.6,0.13,3.6),"gold")
			model("Sofa_01",Vector3(3.4,0,-3),PI/2)
			model("WoodenTable_02",Vector3(3.4,0,-5))
			model("ArmChair_01",Vector3(3.5,0,-7))
			model("WoodenTable_03",Vector3(-3.5,0,-10),PI/2)
			target(Vector3(-2.4,1.33,-3.0),"register","Kayıt defteri")
			target(Vector3(-3.5,0.96,-10),"key","317 oda kartı")
			partition(-12,1.7)
			model("ClassicConsole_01",Vector3(3.5,0,-16),PI/2)
			target(Vector3(3.5,1.04,-16),"bell","Resepsiyon zili")
			text3(Vector3(-2.5,2,-5.5),"KAYIT • 03:17")
			text3(Vector3(1.7,2.45,-11.8),"SERVİS KORİDORU",34)
		1:
			sensor(-7,0.0)
			sensor(-17,PI/2)
			target(Vector3(-2.1,1.25,-8),"fuse","Devre A")
			target(Vector3(2.1,1.25,-18),"fuse_b","Devre B")
			model("ClassicConsole_01",Vector3(2.1,0,-4),PI/2)
			target(Vector3(2.1,1.05,-4),"clue_clock","Bakım notu")
			partition(-13,0.0,2.2)
			for i in range(5):
				text3(Vector3(-2.65,2.25,-3-i*4),"03:17" if i<3 else "03:18",40)
		2:
			partition(-7,-2.7)
			partition(-16,2.7)
			model("ArmChair_01",Vector3(3.5,0,-3))
			model("ClassicConsole_01",Vector3(-2.8,0,-3))
			target(Vector3(-2.8,1.06,-3),"clue_symbols","317 numaralı mektup")
			model("WoodenTable_02",Vector3(-2.7,0,-10))
			model("WoodenTable_02",Vector3(2.7,0,-13))
			model("WoodenTable_02",Vector3(2.7,0,-21))
			target(Vector3(-2.7,1.0,-10),"moon","Ay")
			target(Vector3(2.7,1.0,-13),"eye","Göz")
			target(Vector3(2.7,1.0,-21),"key_symbol","Anahtar")
			text3(Vector3(-2.7,2.45,-6.8),"ODA 317",36)
			text3(Vector3(2.7,2.45,-15.8),"ARŞİV",36)
		3:
			target(Vector3(0,1.18,-16.8),"checkpoint","İlk çapa")
			target(Vector3(0,1.0,-24),"anchor","Son çapa")
			text3(Vector3(0,2.0,0),"ÖNCE ÇAPA • SONRA ZAMAN",36)
		4:
			partition(-9,-3.0,2.7)
			partition(-17,3.0,2.7)
			model("ClassicConsole_01",Vector3(-3.4,0,-4))
			model("Sofa_01",Vector3(3.6,0,-4),PI/2)
			model("WoodenTable_02",Vector3(-3.3,0,-12))
			model("WoodenTable_03",Vector3(3.2,0,-21))
			target(Vector3(-3.4,1.12,-4),"memory1","Ev anısı")
			target(Vector3(-3.3,1.0,-12),"memory2","Ses anısı")
			target(Vector3(3.2,1.0,-21),"memory3","İsim anısı")
			target(Vector3(0,1.25,-23.2),"final_clock","Son saat")
			text3(Vector3(0,2.55,-23.4),"03:17",56)
		5:
			partition(-8,-2.6)
			partition(-17,2.6)
			model("WoodenTable_03",Vector3(-3,0,-3))
			target(Vector3(-3,1.02,-3),"clue_valve","Bakım çizelgesi")
			for item in [[-3.2,-12.0,"valve_cold","Soğuk"],[2.8,-14.0,"valve_hot","Sıcak"],[2.6,-22.0,"valve_steam","Buhar"]]:
				box(Vector3(item[0],.55,item[1]),Vector3(.75,1.1,.55),"metal")
				target(Vector3(item[0],1.28,item[1]),item[2],item[3])
			text3(Vector3(0,2.4,-20),"BASINÇ ODASI",36)
			sensor(-19,0.5)
		6:
			partition(-9,-3.0)
			partition(-19,3.0)
			model("ClassicConsole_01",Vector3(-3,0,-4))
			target(Vector3(-3,1.1,-4),"clue_archive","Arşiv dosyası")
			for z in [-12,-15,-23]:
				model("WoodenTable_03",Vector3(-4.6,0,z),PI/2)
			for i in range(4):
				target(Vector3(-1.8+i*1.2,1.25,-26),"digit_"+str([1,3,7,9][i]),str([1,3,7,9][i]))
			text3(Vector3(0,2.3,-26),"ODA KODU",42)
		7:
			target(Vector3(0,1.22,-16.8),"checkpoint","Kabin çapası")
			target(Vector3(0,1.05,-25),"anchor","Asansör kumandası")
		8:
			partition(-10,-2.0)
			partition(-19,2.0)
			for z in [-4,-13,-23]:
				box(Vector3(-3.65,1.6,z),Vector3(.07,2.6,1.8),"mirror",false)
				box(Vector3(3.65,1.6,z),Vector3(.07,2.6,1.8),"mirror",false)
			target(Vector3(-2.3,1.2,-6),"seal_a","Sol mühür")
			target(Vector3(2.3,1.2,-23),"seal_b","Sağ mühür")
			text3(Vector3(0,2.2,-15),"ARKANA BAKMA",40)
			threat_active = true
		9:
			partition(-10,-3.0)
			partition(-22,3.0)
			model("Sofa_01",Vector3(3.4,0,-4),PI/2)
			model("ClassicConsole_01",Vector3(-3.2,0,-5))
			target(Vector3(-3.2,1.1,-5),"clue_echo","Son mektup")
			for item in [[-3.0,-13.0,"echo_home","Ev"],[3.0,-18.0,"echo_voice","Ses"],[3.0,-26.0,"echo_name","İsim"]]:
				model("WoodenTable_02",Vector3(item[0],0,item[1]))
				target(Vector3(item[0],1.0,item[1]),item[2],item[3])
			target(Vector3(0,1.25,-29),"wake","Uyanış düğmesi")
			text3(Vector3(0,2.45,-29),"03:18",56)
		10:
			target(Vector3(-3.3,1.2,-4),"clue_power","Bakım talimatı")
			metro_console(Vector3(-3,1.2,-11),"fuse_main","Ana besleme")
			metro_console(Vector3(3,1.2,-19),"fuse_backup","Yedek besleme")
			metro_console(Vector3(0,1.2,-27),"signal","Çıkış sinyali")
			sensor(-15,.4)
			# Ticket hall barrier rows leave a central path.
			for x in [-4.3,-2.0,2.0,4.3]:
				box(Vector3(x,.48,-8),Vector3(.55,.96,1.2),"steel")
				box(Vector3(x,1.01,-8),Vector3(.45,.1,.9),"black",false)
			text3(Vector3(0,3.0,-25),"PERON 01 • SİNYAL KAPALI",45)
		11:
			partition(-10,-2.3,2.5)
			partition(-23,2.3,2.5)
			metro_console(Vector3(-2.1,1.2,-7),"lamp_a","Acil lamba A")
			metro_console(Vector3(2.1,1.2,-19),"lamp_b","Acil lamba B")
			metro_console(Vector3(0,1.2,-30),"shelter","Sığınak kapısı")
			threat_active=true
			text3(Vector3(0,3,-29),"ACİL SIĞINAK",48)
		12:
			target(Vector3(0,1.22,-16.8),"checkpoint","Peron çapası")
			target(Vector3(0,1.05,-25),"anchor","Tren kumandası")
		13:
			target(Vector3(-4,1.2,-4),"clue_rail","Hat haritası")
			metro_console(Vector3(-3,1.2,-11),"rail_a","Makas A • batı")
			metro_console(Vector3(3,1.2,-14),"rail_b","Makas B • kuzey")
			metro_console(Vector3(-3,1.2,-22),"rail_c","Makas C • doğu")
			metro_console(Vector3(0,1.2,-28),"control","Merkez sinyali")
			text3(Vector3(0,3,-26),"HAT KONTROL • 317",48)
			for x in [-4.8,4.8]:
				box(Vector3(x,1.7,-19),Vector3(2.8,1.6,.20),"black",false)
				for j in range(3):
					box(Vector3(x-.85+j*.85,1.9,-18.85),Vector3(.6,.46,.07),"mirror",false)
				box(Vector3(x,1.0,-18.5),Vector3(2.9,.22,1.2),"steel")
			text3(Vector3(0,2.8,-8),"B KUZEY • A BATI • C DOĞU",36)
		14:
			partition(-11,-3.0,2.7)
			partition(-24,3.0,2.7)
			target(Vector3(-3,1.2,-6),"ticket_home","Ev bileti")
			target(Vector3(-3,1.2,-16),"ticket_voice","Ses bileti")
			target(Vector3(3,1.2,-29),"ticket_name","İsim bileti")
			metro_console(Vector3(0,1.2,-34),"terminus","Sürücü paneli")
			text3(Vector3(0,3,-34),"SONSUZ HAT • 03:20",44)
	if stage>=10: metro_dress()
	else: dress_stage()
	# Single baked-once reflection probe: approximate environment reflection, not a planar mirror.
	if stage==8:
		var probe=ReflectionProbe.new()
		probe.size=Vector3(8,4,12)
		probe.update_mode=ReflectionProbe.UPDATE_ONCE
		world.add_child(probe)
		probe.position=Vector3(0,1.6,-9)
	if stage in [1,2,4,5,8,9,11,14]:
		make_shadow(Vector3(stage_width/2.0-1.0,0,exit_z+2.0))
	batch_architecture()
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
	checkpoint = spawn_point
	if stage in [3,7,12] and parkour_saved:
		add_journal(STORIES[stage])
		checkpoint = Vector3(0,1.12,-16.8)
		player.position = checkpoint
		flags["checkpoint"] = true
		for t in targets:
			if t.id=="checkpoint": t.used = true
		add_journal("İlk çapa korunuyor. Hareketli köprü zamanla donar.")
	camera = Camera3D.new()
	camera.position = Vector3(0,0.6,0)
	camera.fov = 80
	camera.near = 0.05
	player.add_child(camera)
	camera.current = true
	yaw = 0
	pitch = 0
	say(STORIES[stage],8)
	add_journal(STORIES[stage])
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
		if t.has("body"): t.pos=t.body.position
		var d = camera.global_position.distance_to(t.pos)
		if d < dist and -camera.global_transform.basis.z.dot((t.pos-camera.global_position).normalized()) > 0.45:
			var query = PhysicsRayQueryParameters3D.create(camera.global_position,t.pos)
			query.exclude = [player.get_rid()]
			var hit = world.get_world_3d().direct_space_state.intersect_ray(query)
			if hit.is_empty() or hit.position.distance_to(t.pos) < 0.22 or (t.has("body") and hit.collider==t.body):
				best = i
				dist = d
	return best

func interact():
	if journal_panel.visible or menu.visible: return
	var i = nearest()
	if i < 0:
		say("Nesneye yaklaş ve bak.")
		return
	apply_target(i)

func add_journal(entry:String):
	if not entry in journal:
		journal.append(entry)
	if is_instance_valid(journal_label):
		journal_label.text = "\n\n".join(journal)

func has_flag(id:String) -> bool:
	return flags.has(id)

func use_target(t:Dictionary, hide_visual = true):
	t.used = true
	flags[t.id] = true
	if metro_indicators.has(t.id):
		metro_indicators[t.id].material_override=materials.signal_green
	if metro_switch_rails.has(t.id):
		var rail:Node3D=metro_switch_rails[t.id]
		var switch_tween=world.create_tween()
		switch_tween.tween_property(rail,"rotation:y",.36 if t.id=="rail_b" else -.36,.4)
	if is_instance_valid(t.visual) and t.visual.has_meta("actuator"):
		var actuator:Node3D=t.visual.get_meta("actuator")
		var tween=world.create_tween()
		tween.tween_property(actuator,"rotation:z",actuator.rotation.z+PI/2,.32)
	if hide_visual and is_instance_valid(t.visual):
		t.visual.hide()
	if is_instance_valid(audio):
		audio.play_clip("cue")

func unlock_exit():
	solved = true
	if is_instance_valid(exit_door):
		# Move the whole door including collision into the ceiling.
		exit_door.position.y += 2.85
		for child in exit_door.get_children():
			if child is CollisionShape3D: continue
			child.position.y -= 2.85
			var tween=world.create_tween()
			tween.tween_property(child,"position:y",child.position.y+2.85,.55).set_trans(Tween.TRANS_SINE)
	say("Çıkış açıldı. İstasyondan ayrıl." if stage>=10 else "Asansör açıldı. Çıkışa ulaş.",5)

func mission_objective() -> String:
	if solved: return "Çıkışa ulaş"
	match stage:
		0:
			if not has_flag("register"): return "Kayıt defterini oku"
			if not has_flag("key"): return "317 oda kartını bul"
			return "Servis koridorundaki zili çalıştır"
		1: return "Devreleri dondur ve onar • %d/2" % progress
		2:
			if not has_flag("clue_symbols"): return "Mektubu bul ve oku"
			return "Simge dizisi • %d/3 (İpucu: günlük)" % progress
		3:
			if not has_flag("checkpoint"): return "İlk çapaya ulaş"
			return "Hareketli köprüyü geç ve son çapayı etkinleştir"
		4:
			if progress < 3: return "Anıları topla • %d/3" % progress
			return "Son saatte zamanı durdur"
		5: return "Bakım çizelgesini oku" if not has_flag("clue_valve") else "Basınç vanaları • %d/3" % progress
		6: return "Arşiv dosyasını bul" if not has_flag("clue_archive") else "Oda kodu • %d/4" % progress
		7: return "Kabin çapasına ulaş" if not has_flag("checkpoint") else "Köprüyü dondur, kumandaya ulaş"
		8: return "Zaman durmuşken mühürleri kır • %d/2" % progress
		9: return "Son mektubu oku" if not has_flag("clue_echo") else ("Hatıraları birleştir • %d/3" % progress if progress<3 else "Uyanış düğmesini dondur")
		10:
			if not has_flag("clue_power"): return "Bakım talimatını oku"
			return "Beslemeleri onar • %d/2" % progress if progress<2 else "Sinyali zaman durmuşken aç"
		11: return "Gölgeden kaç • lambalar %d/2" % progress if progress<2 else "Sığınağı aç"
		12: return "Peron çapasına ulaş" if not has_flag("checkpoint") else "Hareketli treni dondur ve kumandaya ulaş"
		13: return "Hat haritasını oku" if not has_flag("clue_rail") else ("Makaslar • %d/3" % progress if progress<3 else "Merkez sinyalini dondur")
		14: return "Hatıra biletleri • %d/3" % progress if progress<3 else "Sürücü panelini zaman durmuşken çalıştır"
	return ""

func reset_sequence(ids:Array):
	for item in targets:
		if item.id in ids:
			item.used = false
			item.visual.show()
			flags.erase(item.id)
			if metro_indicators.has(item.id): metro_indicators[item.id].material_override=materials.signal_red
			if metro_switch_rails.has(item.id):
				var rail:Node3D=metro_switch_rails[item.id]
				var tween=world.create_tween()
				tween.tween_property(rail,"rotation:y",0.0,.25)
	progress = 0
	tension = minf(1.0,tension+0.25)

func apply_target(i:int):
	if finished or i<0 or i>=targets.size(): return
	var t = targets[i]
	if t.used: return
	var id: String = t.id
	if t.has("body"):
		if frozen:
			say("Nesne zamanla birlikte dondu.")
			return
		var dir = -player.global_transform.basis.z
		t.body.apply_central_impulse(Vector3(dir.x,.05,dir.z)*7.5)
		audio.play_clip("cue")
		say("Nesneyi ittin.")
		return
	if id == "exit":
		if not solved:
			say("Kapı kilitli. "+mission_objective())
			return
		if stage==frontier:
			frontier+=1
			xp+=100
			skill_points+=1
		saved_anchors.erase(stage)
		stage += 1
		parkour_saved = saved_anchors.has(stage)
		save_game()
		build_stage()
		return
	match stage:
		0:
			if id == "register":
				use_target(t,false)
				add_journal("Defter: 317 • Giriş 03:17 • Çıkış: YOK. Kart, servis dolabında.")
				say("Bu el yazısı senin. Kart servis dolabında.",6)
			elif id == "key":
				if not has_flag("register"):
					say("Önce kayıt defterinden oda numarasını doğrula.")
					return
				use_target(t)
				add_journal("317 kartı: Arka koridordaki zille asansörü çağır.")
				say("Oda kartı bulundu.")
			elif id == "bell":
				if not has_flag("key"):
					say("Zil kart olmadan çalışmıyor.")
					return
				use_target(t,false)
				unlock_exit()
		1:
			if id == "clue_clock":
				use_target(t,false)
				add_journal("Bakım: İki devreyi ayrı ayrı zaman durmuşken onar. Enerjinin dolmasını bekleyebilirsin.")
				say("Bakım notu günlüğe kaydedildi.",5)
			else:
				if not frozen:
					say("Önce zamanı durdur.")
					return
				use_target(t,false)
				progress += 1
				say("Devre onarıldı: %d/2" % progress)
				if progress == 2: unlock_exit()
		2:
			if id == "clue_symbols":
				use_target(t,false)
				add_journal("317 mektubu: Önce ay doğdu. Sonra anahtar kapıyı açtı. En son göz beni gördü.")
				say("Mektubu okudun. Günlük her zaman yanında.",6)
			else:
				if not has_flag("clue_symbols"):
					say("Önce 317 numaralı mektubu oku.")
					return
				if progress >= 3 or id != SYMBOL_ORDER[progress]:
					for item in targets:
						if item.id in SYMBOL_ORDER:
							item.used = false
							item.visual.show()
							flags.erase(item.id)
					progress = 0
					tension = minf(1.0,tension+0.30)
					say("Yanlış sıra. Simgeler sıfırlandı; mektup korundu.",5)
					return
				use_target(t)
				progress += 1
				say("Simge %d/3" % progress)
				if progress == 3: unlock_exit()
		3,7,12:
			if id == "checkpoint":
				use_target(t,false)
				checkpoint = Vector3(0,1.12,-16.8)
				parkour_saved = true
				save_game()
				energy = 5.0+skill_time
				add_journal("İlk çapa sabitlendi. Düşersen bu adaya dönersin. Hareketli köprü zamanla donar.")
				say("Güvenli çapa kaydedildi.",5)
			elif id == "anchor":
				if not has_flag("checkpoint"):
					say("Önce ilk çapayı sabitle.")
					return
				if stage==12 and not frozen:
					say("Tren kumandası yalnız durmuş zamanda çalışır.")
					return
				use_target(t)
				unlock_exit()
		4:
			if id.begins_with("memory"):
				use_target(t)
				progress += 1
				var entries = {"memory1":"Ev: 03:17'de kapıyı hiç açmadın.","memory2":"Ses: Otelin zili aslında kendi alarmındı.","memory3":"İsim: Misafir 317, uyuyan sensin."}
				add_journal(entries[id])
				say(entries[id],6)
				tension = minf(1.0,tension+0.16)
				if progress == 2:
					threat_active = true
					shadow_cooldown = 0.0
			elif id == "final_clock":
				if progress < 3:
					say("Üç anıyı tamamla.")
					return
				if not frozen:
					say("Son saati yalnız zaman durmuşken susturabilirsin.")
					return
				use_target(t,false)
				threat_active = false
				if is_instance_valid(apparition): apparition.hide()
				add_journal("Saat sustu. Kapı açıldı ama otel bitmedi. Alt kata in.")
				unlock_exit()
		5:
			if id=="clue_valve":
				use_target(t,false)
				add_journal("Bakım çizelgesi: önce soğuk, sonra sıcak, en son buhar. Buhar vanası yalnız zaman durmuşken kapanır.")
			else:
				var order = ["valve_cold","valve_hot","valve_steam"]
				if not has_flag("clue_valve"):
					say("Bakım çizelgesini oku.")
					return
				if progress>=3 or id!=order[progress]:
					reset_sequence(order)
					say("Basınç yükseldi. Vanalar sıfırlandı.")
					return
				if id=="valve_steam" and not frozen:
					say("Buharı zaman durmuşken kapat.")
					return
				use_target(t,false)
				progress += 1
				if progress==3: unlock_exit()
		6:
			if id=="clue_archive":
				use_target(t,false)
				add_journal("Dosya: oda 317, son mühür giriş rakamının tekrarı. Kod: 3-1-7-3.")
			elif not solved:
				if not has_flag("clue_archive"):
					say("Önce arşiv dosyasını oku.")
					return
				if id!=ARCHIVE_CODE[progress]:
					progress=0
					tension=minf(1.0,tension+.2)
					say("Yanlış kod. Tekrar dene.")
					return
				progress+=1
				audio.play_clip("cue")
				say("Kod: %d/4" % progress)
				if progress==4: unlock_exit()
		8:
			if not frozen:
				say("Mührü yalnız zaman durmuşken kır.")
				return
			use_target(t)
			progress+=1
			if progress==2:
				threat_active=false
				apparition.hide()
				unlock_exit()
		9:
			if id=="clue_echo":
				use_target(t,false)
				add_journal("Son mektup: ev, ses, isim. Hatıraları bu sırayla birleştir; alarmı zaman durmuşken sustur.")
			elif id=="wake":
				if progress<3 or not frozen:
					say("Üç hatıra ve durmuş zaman gerekli.")
					return
				use_target(t,false)
				threat_active=false
				if is_instance_valid(apparition): apparition.hide()
				add_journal("03:18. Nihayet uyandın. Otelin ötesinde başka rüyalar var.")
				unlock_exit()
			else:
				if not has_flag("clue_echo"):
					say("Son mektubu oku.")
					return
				if progress>=3 or id!=ECHO_ORDER[progress]:
					reset_sequence(ECHO_ORDER)
					say("Hatıralar dağıldı. Günlüğe bak.")
					return
				use_target(t)
				progress+=1
				if progress>=2: threat_active=true
		10:
			if id=="clue_power":
				use_target(t,false)
				add_journal("Besleme: önce ana, sonra yedek sigorta. Sinyali yalnız durmuş zamanda aç.")
			elif id=="signal":
				if progress!=2 or not frozen:
					say("İki besleme ve durmuş zaman gerekli.")
					return
				use_target(t,false)
				unlock_exit()
			else:
				if not has_flag("clue_power") or id!=["fuse_main","fuse_backup"][mini(progress,1)]:
					say("Talimat: ana besleme, ardından yedek.")
					return
				use_target(t,false)
				progress+=1
		11:
			if id=="shelter":
				if progress<2:
					say("İki acil lamba yanmadan sığınak açılmaz.")
					return
				use_target(t,false)
				threat_active=false
				apparition.hide()
				unlock_exit()
			else:
				use_target(t,false)
				progress+=1
				var light=OmniLight3D.new()
				light.light_color=Color("#a1e6da")
				light.light_energy=2.3
				light.omni_range=5.0
				world.add_child(light)
				light.position=t.pos+Vector3.UP
				apparition.hide()
				shadow_cooldown=6.0
				add_journal("Acil lamba yandı. Gölge kısa süreliğine geri çekildi.")
		13:
			if id=="clue_rail":
				use_target(t,false)
				add_journal("Hat haritası: kuzey (B) → batı (A) → doğu (C). Merkez sinyali donmuş zamanda.")
			elif id=="control":
				if progress<3 or not frozen:
					say("Doğru ray rotası ve durmuş zaman gerekli.")
					return
				use_target(t,false)
				unlock_exit()
			else:
				if not has_flag("clue_rail"):
					say("Hat haritasını oku.")
					return
				if progress>=3 or id!=RAIL_ORDER[progress]:
					reset_sequence(RAIL_ORDER)
					say("Makaslar yanlış hatta. Rota sıfırlandı.")
					return
				use_target(t,false)
				progress+=1
		14:
			if id=="terminus":
				if progress<3 or not frozen:
					say("Üç bilet ve durmuş zaman gerekli.")
					return
				use_target(t,false)
				threat_active=false
				apparition.hide()
				add_journal("03:20. Tren durdu. Yolcular kayboldu; rüyaların kaynağı hâlâ ileride.")
				unlock_exit()
			else:
				use_target(t)
				progress+=1
				threat_active=true
				tension=minf(1.0,tension+.22)
				add_journal(t.title+": Hatıra yeniden birleşti.")
	refresh()

func toggle_time():
	if finished or journal_panel.visible or menu.visible:
		return
	if energy < 0.5 and not frozen:
		say("Zaman gücü yenileniyor.")
		return
	frozen = not frozen
	set_prop_frozen(frozen)
	if is_instance_valid(audio):
		audio.play_clip("freeze")
	say("Zaman dondu." if frozen else "Zaman akıyor.")

func _physics_process(delta):
	if finished or not is_instance_valid(player) or menu.visible or journal_panel.visible or skill_menu.visible:
		return
	if frozen:
		energy = maxf(0,energy-delta)
		if energy <= 0:
			frozen = false
			set_prop_frozen(false)
	else:
		energy = minf(5.0+skill_time,energy+delta*(0.45+skill_recovery*0.12))
		clock += delta
	if is_instance_valid(platform):
		platform.position.x = platform_origin.x + sin(clock*1.15)*1.15
	for entry in hazards:
		var h:Node3D = entry.node
		h.position.x = sin(clock*1.7+entry.phase)*entry.range
		if not frozen and absf(player.position.z-h.position.z)<0.48 and absf(player.position.x-h.position.x)<0.80:
			reset_player("Güvenlik ışığına yakalandın. Onarılan devreler korundu.")
			break
	if not frozen:
		tension = move_toward(tension, 1.0 if stage in [1,2,4,5,8,9,11,14] and not solved else 0.0, delta*0.035)
		shadow_cooldown = maxf(0.0,shadow_cooldown-delta)
		if is_instance_valid(apparition) and not solved:
			if threat_active:
				if not apparition.visible and shadow_cooldown<=0:
					# Place behind the player; allow a grace interval and no wall traversal.
					var behind = player.position + player.transform.basis.z*4.5
					behind.x = clampf(behind.x,-stage_width/2+0.5,stage_width/2-0.5)
					behind.z = clampf(behind.z,3-stage_length+1,2.0)
					behind.y = 0
					apparition.position = behind
					apparition.show()
					shadow_cooldown = 1.0
					audio.play_clip("tension")
				elif apparition.visible and shadow_cooldown<=0:
					# The shadow only advances while in the same room (raycast clear).
					var from = apparition.position+Vector3.UP
					var to = player.position
					var query = PhysicsRayQueryParameters3D.create(from,to)
					query.exclude = [player.get_rid()]
					if world.get_world_3d().direct_space_state.intersect_ray(query).is_empty():
						var dir = (Vector3(to.x,0,to.z)-apparition.position).normalized()
						apparition.position += dir*(1.15-skill_focus*0.10)*delta
						apparition.rotation.y=atan2(dir.x,dir.z)
						for limb in range(2,apparition.get_child_count()):
							apparition.get_child(limb).rotation.x=sin(clock*6.0+PI*(limb%2))*.24
						if apparition.position.distance_to(Vector3(to.x,0,to.z)) < 0.72:
							reset_player("Gölge seni yakaladı. Anıların korundu.")
							apparition.hide()
							shadow_cooldown = 7.0
					else:
						apparition.hide()
						shadow_cooldown = 4.0
			elif not threat_visible and tension>0.24:
				apparition.show()
				threat_visible = true
			elif apparition.visible and player.position.distance_to(apparition.position)<4.0:
				apparition.hide()
				say("Bir anlığına yalnız olmadığını hissettin.",4.0)
	for entry in props:
		var body:RigidBody3D=entry.body
		if body.position.y < -3:
			body.position=entry.spawn
			body.linear_velocity=Vector3.ZERO
			body.angular_velocity=Vector3.ZERO
	shadow_elapsed+=delta
	if shadow_elapsed>=.55:
		shadow_elapsed=0
		var sorted=lamps.duplicate()
		sorted.sort_custom(func(a,b): return a.position.distance_squared_to(player.position)<b.position.distance_squared_to(player.position))
		for lamp_node in lamps:
			lamp_node.shadow_enabled=lamp_node in sorted.slice(0,1 if graphics_quality==0 else 2)
	if not frozen and not solved and stage in [1,4,5,8,9,11,14]:
		dread_cooldown-=delta
		if dread_cooldown<=0 and tension>.32:
			dread_cooldown=17.0
			audio.play_clip("tension")
			say("Uzakta bir kapı kapandı.",3)
	light_elapsed += delta
	if light_elapsed >= 0.10:
		light_elapsed = 0.0
		for i in range(lamps.size()):
			var flicker = pow(maxf(0.0,sin(clock*8.0+i*2.1)),12.0)
			lamps[i].light_energy = maxf(.42,1.5+.22*sin(clock*1.9+i*2.1)-tension*flicker)
	var axis = move_axis
	axis += Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	axis = axis.limit_length()
	player.rotation.y = yaw
	camera.rotation.x = pitch
	var v = player.transform.basis * Vector3(axis.x,0,axis.y)
	var acceleration = 30.0 if player.is_on_floor() else 14.0
	player.velocity.x = move_toward(player.velocity.x,v.x*(4.2+skill_speed*0.20),acceleration*delta)
	player.velocity.z = move_toward(player.velocity.z,v.z*(4.2+skill_speed*0.20),acceleration*delta)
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
	var speed = Vector2(travel.x,travel.z).length()/maxf(delta,.001)
	bob_clock+=speed*delta*3.2
	var amplitude=.022 if player.is_on_floor() and speed>.5 else 0.0
	camera_bob=lerpf(camera_bob,sin(bob_clock)*amplitude,minf(1.0,delta*10))
	camera.position.y=.6+camera_bob
	if is_instance_valid(audio):
		audio.motion(Vector2(travel.x,travel.z).length(),player.is_on_floor(),absf(player.position.x)<1.35 and stage not in [3,5,7,8,10,11,12,13,14],tension,frozen,delta)
	if player.position.y < -4:
		reset_player("Rüya çöktü. Yeniden dene.")
	note_time -= delta
	hud_elapsed += delta
	if hud_elapsed >= 0.1:
		hud_elapsed = 0.0
		refresh()

func reset_player(message:String):
	player.position = checkpoint
	falls += 1
	frozen = false
	set_prop_frozen(false)
	if is_instance_valid(audio): audio.reset_motion()
	player.velocity = Vector3.ZERO
	jump_buffer = 0.0
	ground_grace = 0.0
	say(message)

func refresh():
	hud.text = "%s  •  %02d/15  %s  •  SV %d  •  XP %d" % ["HOTEL" if stage<10 else "METRO",stage+1,TITLES[stage],1+floori(xp/200.0),xp]
	energy_bar.max_value = 5.0+skill_time
	energy_bar.value = energy
	if is_instance_valid(skill_info):
		skill_info.text = "Puan: %d | Zaman %d • Yenilenme %d • Hız %d • Odak %d" % [skill_points,skill_time,skill_recovery,skill_speed,skill_focus]
	status.text = note if note_time > 0 else STORIES[stage]
	objective_label.text = mission_objective()
	threat_label.text = "ZAMAN DONDU" if frozen else ("GÖLGE AKTİF" if threat_active else "")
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
	elif which == "speed" and skill_speed < 3:
		skill_speed += 1
	elif which == "focus" and skill_focus < 3:
		skill_focus += 1
	else:
		say("Yetenek en yüksek seviyede.")
		return
	skill_points -= 1
	save_game()
	say("Yetenek geliştirildi.")
	if not finished: refresh()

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
	energy_bar = ProgressBar.new()
	energy_bar.position = Vector2(24,190)
	energy_bar.size = Vector2(260,13)
	energy_bar.show_percentage = false
	energy_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(energy_bar)
	status = Label.new()
	status.position = Vector2(24,52)
	status.size = Vector2(1000,75)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size",22)
	root.add_child(status)
	objective_label = Label.new()
	objective_label.position = Vector2(24,125)
	objective_label.add_theme_font_size_override("font_size",22)
	objective_label.modulate = Color("#e8c68e")
	root.add_child(objective_label)
	threat_label = Label.new()
	threat_label.position = Vector2(24,161)
	threat_label.add_theme_font_size_override("font_size",18)
	threat_label.modulate = Color("#e3a097")
	root.add_child(threat_label)
	hint = Label.new()
	hint.position = Vector2(440,330)
	hint.size = Vector2(400,50)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",24)
	root.add_child(hint)
	make_button(root,"GÜNLÜK",Vector2(1060,270),toggle_journal)
	make_button(root,"ETKİLEŞ",Vector2(1060,480),interact)
	make_button(root,"ZAMAN",Vector2(1060,570),toggle_time)
	make_button(root,"ZIPLA",Vector2(880,570),func(): jump_request = true)
	make_button(root,"YETENEK",Vector2(1060,100),toggle_skills)
	make_button(root,"DURAKLAT",Vector2(1060,12),func(): show_menu("pause"))
	audio_button = make_button(root,"SES: AÇIK" if audio.enabled else "SES: KAPALI",Vector2(1060,185),toggle_audio)
	skill_menu = PanelContainer.new()
	skill_menu.position = Vector2(460,215)
	root.add_child(skill_menu)
	var skills = VBoxContainer.new()
	skill_menu.add_child(skills)
	skill_info = Label.new()
	skill_info.add_theme_font_size_override("font_size",18)
	skills.add_child(skill_info)
	for item in [["Zaman kapasitesi +1 sn","time"],["Yenilenme hızı +0.12","recovery"],["Hareket hızı +0.2 m/s","speed"],["Odak: gölge hızı -0.10","focus"]]:
		var skill_button = Button.new()
		skill_button.text = item[0]
		skill_button.custom_minimum_size = Vector2(400,54)
		skills.add_child(skill_button)
		skill_button.pressed.connect(upgrade_skill.bind(item[1]))
	var close_skills = Button.new()
	close_skills.text = "KAPAT"
	close_skills.pressed.connect(toggle_skills)
	skills.add_child(close_skills)
	skill_menu.hide()
	journal_panel = PanelContainer.new()
	journal_panel.position = Vector2(350,185)
	journal_panel.size = Vector2(650,300)
	root.add_child(journal_panel)
	var journal_box = VBoxContainer.new()
	journal_panel.add_child(journal_box)
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(620,235)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	journal_box.add_child(scroll)
	journal_label = Label.new()
	journal_label.custom_minimum_size = Vector2(590,0)
	journal_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_label.add_theme_font_size_override("font_size",21)
	scroll.add_child(journal_label)
	var close = Button.new()
	close.text = "KAPAT"
	close.pressed.connect(toggle_journal)
	journal_box.add_child(close)
	journal_panel.hide()
	joystick = preload("res://joystick_view.gd").new()
	joystick.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(joystick)
	joystick.game = self
	make_menu(root)

func make_menu(root:Control):
	menu = PanelContainer.new()
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(menu)
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#10141cee")
	menu.add_theme_stylebox_override("panel",panel_style)
	var theme = Theme.new()
	theme.default_font_size=22
	for state in ["normal","hover","pressed","focus"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("#292d37") if state=="normal" else Color("#494239")
		style.border_color=Color("#a99370")
		style.set_border_width_all(1)
		style.set_corner_radius_all(10)
		theme.set_stylebox(state,"Button",style)
	menu.theme=theme
	var center = CenterContainer.new()
	menu.add_child(center)
	var col = VBoxContainer.new()
	col.custom_minimum_size = Vector2(540,0)
	col.add_theme_constant_override("separation",8)
	center.add_child(col)
	menu_title = Label.new()
	menu_title.text = "DREAM HUNTER"
	menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_title.add_theme_font_size_override("font_size",48)
	menu_title.modulate = Color("#e7c895")
	col.add_child(menu_title)
	menu_info = Label.new()
	menu_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_info.add_theme_font_size_override("font_size",23)
	col.add_child(menu_info)
	continue_button = Button.new()
	continue_button.text = "DEVAM ET"
	continue_button.custom_minimum_size = Vector2(540,54)
	continue_button.pressed.connect(resume_game)
	col.add_child(continue_button)
	var worlds=HBoxContainer.new()
	col.add_child(worlds)
	hotel_button=Button.new()
	hotel_button.custom_minimum_size=Vector2(265,58)
	hotel_button.pressed.connect(select_world.bind(0))
	worlds.add_child(hotel_button)
	metro_button=Button.new()
	metro_button.custom_minimum_size=Vector2(265,58)
	metro_button.pressed.connect(select_world.bind(1))
	worlds.add_child(metro_button)
	var restart = Button.new()
	restart.text = "YENİ OYUN"
	restart.custom_minimum_size = Vector2(540,64)
	col.add_child(restart)
	restart.pressed.connect(func():
		if not new_confirm:
			new_confirm=true
			menu_info.text="Yeni oyun mevcut ilerlemeyi siler. Tekrar basarak onayla."
			return
		new_confirm=false
		stage=0
		frontier=0
		saved_anchors.clear()
		xp=0
		skill_time=0
		skill_recovery=0
		skill_speed=0
		skill_focus=0
		skill_points=0
		parkour_saved=false
		save_game()
		build_stage()
		resume_game()
	)
	var sound = Button.new()
	sound.text = "SES: AÇIK" if audio.enabled else "SES: KAPALI"
	sound.custom_minimum_size=Vector2(540,56)
	sound.pressed.connect(func(): toggle_audio(); sound.text="SES: AÇIK" if audio.enabled else "SES: KAPALI")
	col.add_child(sound)
	quality_label=Button.new()
	quality_label.custom_minimum_size=Vector2(540,54)
	quality_label.pressed.connect(cycle_quality)
	col.add_child(quality_label)
	apply_quality()
	var label=Label.new()
	label.text="Kamera hassasiyeti"
	col.add_child(label)
	var slider=HSlider.new()
	slider.min_value=.5
	slider.max_value=2.0
	slider.step=.1
	slider.value=sensitivity
	slider.custom_minimum_size=Vector2(540,40)
	slider.value_changed.connect(func(value): sensitivity=value; save_game())
	col.add_child(slider)
	menu.hide()

func show_menu(mode:String):
	menu_mode=mode
	new_confirm=false
	clear_touch_state()
	journal_panel.hide()
	skill_menu.hide()
	menu_title.text = "İKİ RÜYA TAMAMLANDI" if mode=="finished" else ("DURAKLATILDI" if mode=="pause" else "DREAM HUNTER")
	menu_info.text = "%d/15 tamamlandı • %d XP" % [frontier,xp] if finished else "%02d/15 • %s • %d XP" % [stage+1,TITLES[stage],xp]
	hotel_button.text="ENDLESS HOTEL  %d/10" % mini(frontier,10)
	metro_button.text="LOST METRO  %d/5" % clampi(frontier-10,0,5) if frontier>=10 else "LOST METRO • KİLİTLİ"
	metro_button.disabled=frontier<10
	continue_button.visible = not finished
	menu.show()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func select_world(index:int):
	if index==1 and frontier<10: return
	if parkour_saved: saved_anchors[stage]=true
	stage = (frontier if frontier<10 else 0) if index==0 else (frontier if frontier<15 else 10)
	parkour_saved=saved_anchors.has(stage)
	save_game()
	build_stage()
	resume_game()

func resume_game():
	if finished: return
	menu.hide()
	new_confirm=false
	clear_touch_state()
	if not OS.has_feature("mobile"):
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func toggle_skills():
	if menu.visible: return
	skill_menu.visible = not skill_menu.visible
	clear_touch_state()
	journal_panel.hide()

func toggle_journal():
	if menu.visible: return
	journal_panel.visible = not journal_panel.visible
	clear_touch_state()
	if journal_panel.visible:
		skill_menu.hide()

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
	if finished or journal_panel.visible or menu.visible or skill_menu.visible:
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
			var raw = ((event.position-move_origin)/85).limit_length()
			move_axis = Vector2.ZERO if raw.length()<.09 else raw.normalized()*((raw.length()-.09)/.91)
		elif event.index == look_id:
			yaw -= event.relative.x*0.004*sensitivity
			pitch = clampf(pitch-event.relative.y*0.004*sensitivity,-1.25,1.25)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x*0.0025
		pitch = clampf(pitch-event.relative.y*0.0025,-1.25,1.25)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_E: interact()
			KEY_F: toggle_time()
			KEY_SPACE: jump_request = true
			KEY_ESCAPE: show_menu("pause")
