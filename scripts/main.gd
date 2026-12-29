extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const MASCOT_FACTORY = preload("res://scripts/mascots.gd")

var player: OfficePlayer
var prompt_label: Label
var status_label: Label
var power_label: Label
var camera_panel: PanelContainer
var camera_title: Label
var camera_description: Label
var camera_view: TextureRect
var camera_viewports: Array[SubViewport] = []
var jumpscare_active := false
var jumpscare_timer := 0.0
var jumpscare_mascot: Node3D
var jumpscare_overlay: ColorRect
var sfx_players: Array[AudioStreamPlayer] = []
var office_light: OmniLight3D
var flicker_timer := 0.0
var crosshair: Label
var menu_layer: Control
var menu_panel: PanelContainer
var menu_title: Label
var menu_subtitle: Label
var menu_button: Button
var left_door_mesh: MeshInstance3D
var right_door_mesh: MeshInstance3D
var left_door_closed := false
var right_door_closed := false
var camera_open := false
var paused := false
var game_started := false
var game_over := false
var selected_camera := 0
var power := 100.0
var night_seconds := 0.0
var ai_data: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var room_names := ["CAM 01 — SHOW STAGE", "CAM 02 — DINING ROOM", "CAM 03 — ARCADE", "CAM 04 — KITCHEN", "CAM 05 — WEST HALL", "CAM 06 — EAST HALL"]
var room_descriptions := [
	"SHOW STAGE // The mascots begin their shift here.",
	"DINING ROOM // Tables, party supplies and dark corners.",
	"ARCADE // Cabinet screens flicker in the dark.",
	"KITCHEN // The camera signal is unstable.",
	"WEST HALL // This route leads to the left office door.",
	"EAST HALL // This route leads to the right office door."
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rng.randomize()
	_build_world()
	_build_player()
	_build_hud()
	_build_camera_feeds()
	_build_audio()
	_show_menu("FIVE NIGHTS AT TUX", "A quiet shift. Probably.")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.008, 0.012, 0.022)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.22, 0.25, 0.34)
	environment.ambient_light_energy = 0.35
	world_env.environment = environment
	add_child(world_env)
	_add_box("Pizzeria floor", Vector3(0,-0.15,0), Vector3(36,0.3,34), Color(0.12,0.13,0.16))
	_add_box("North wall", Vector3(0,2,-17), Vector3(36,4,0.25), Color(0.10,0.12,0.16))
	_add_box("South wall", Vector3(0,2,17), Vector3(36,4,0.25), Color(0.10,0.12,0.16))
	_add_box("West outer wall", Vector3(-18,2,0), Vector3(0.25,4,34), Color(0.08,0.10,0.14))
	_add_box("East outer wall", Vector3(18,2,0), Vector3(0.25,4,34), Color(0.08,0.10,0.14))
	_add_box("Office back wall", Vector3(0,2,15.9), Vector3(10,4,0.25), Color(0.10,0.12,0.16))
	_add_box("Office left wall", Vector3(-5,2,11), Vector3(0.25,4,9.8), Color(0.08,0.10,0.14))
	_add_box("Office right wall", Vector3(5,2,11), Vector3(0.25,4,9.8), Color(0.08,0.10,0.14))
	_add_box("Office front west wall",Vector3(-4.15,2,9.8),Vector3(1.7,4,0.25),Color(0.08,0.10,0.14))
	_add_box("Office front center wall",Vector3(0,2,9.8),Vector3(3.4,4,0.25),Color(0.08,0.10,0.14))
	_add_box("Office front east wall",Vector3(4.15,2,9.8),Vector3(1.7,4,0.25),Color(0.08,0.10,0.14))
	_add_box("Dining divider west", Vector3(-10,2,-1), Vector3(0.2,4,14), Color(0.09,0.10,0.14))
	_add_box("Dining divider east", Vector3(10,2,-1), Vector3(0.2,4,14), Color(0.09,0.10,0.14))
	_add_box("Ceiling", Vector3(0,4,0), Vector3(36,0.2,34), Color(0.07,0.08,0.11))
	_add_box("Desk top", Vector3(0, 1.0, 11.4), Vector3(3.8, 0.16, 1.0), Color(0.20, 0.16, 0.13))
	_add_box("Desk left leg", Vector3(-1.55, 0.48, 11.4), Vector3(0.12, 0.9, 0.12), Color(0.12, 0.10, 0.09))
	_add_box("Desk right leg", Vector3(1.55, 0.48, 11.4), Vector3(0.12, 0.9, 0.12), Color(0.12, 0.10, 0.09))
	_add_box("CRT monitor casing", Vector3(0, 1.65, 11.0), Vector3(1.15, 0.85, 0.42), Color(0.16, 0.17, 0.18))
	_add_box("CRT screen", Vector3(0, 1.67, 11.22), Vector3(0.96, 0.64, 0.025), Color(0.035, 0.13, 0.12), true)
	_add_box("Keyboard", Vector3(0, 1.13, 11.9), Vector3(0.9, 0.06, 0.32), Color(0.10, 0.11, 0.12))
	left_door_mesh = _add_box("LEFT SECURITY DOOR", Vector3(-2.5, 1.35, 9.8), Vector3(1.55, 2.55, 0.12), Color(0.28, 0.32, 0.36))
	right_door_mesh = _add_box("RIGHT SECURITY DOOR", Vector3(2.5, 1.35, 9.8), Vector3(1.55, 2.55, 0.12), Color(0.28, 0.32, 0.36))
	left_door_mesh.visible = false
	right_door_mesh.visible = false
	_add_box("Hall darkness", Vector3(0, 1.5, 15.72), Vector3(2.8, 2.9, 0.05), Color(0.015, 0.02, 0.03))
	office_light = OmniLight3D.new()
	office_light.position = Vector3(0, 3.65, 11)
	office_light.light_color = Color(0.58, 0.68, 0.86)
	office_light.light_energy = 0.62
	office_light.omni_range = 7.0
	add_child(office_light)
	_add_office_details()
	_build_pizzeria_rooms()
	_spawn_mascots()

func _spawn_mascots() -> void:
	var cast := [
		{"kind":"tux","name":"Tux","position":Vector3(-3.0,0,-13.0),"side":-1.0},
		{"kind":"gnu","name":"GNU","position":Vector3(-1.0,0,-13.0),"side":-1.0},
		{"kind":"beastie","name":"BSD Beastie","position":Vector3(1.0,0,-13.0),"side":1.0},
		{"kind":"glenda","name":"Glenda","position":Vector3(3.0,0,-13.0),"side":1.0}
	]
	for item in cast:
		var mascot: Node3D = MASCOT_FACTORY.create_mascot(item.kind)
		mascot.name = item.name
		mascot.position = item.position
		add_child(mascot)
		var route: Array[Vector3] = [
			Vector3(item.side * 3.8,0,-8.5),
			Vector3(item.side * 4.8,0,-3.0),
			Vector3(item.side * 4.8,0,3.5),
			Vector3(item.side * 2.5,0,8.6)
		]
		ai_data.append({"node":mascot,"route":route,"step":0,"wait":rng.randf_range(7.0,15.0),"side":int(item.side),"at_door":false})

func _build_player() -> void:
	player = PLAYER_SCRIPT.new()
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.position = Vector3(0, 0, 12.8)
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.8
	capsule.shape = shape
	capsule.position.y = 0.9
	player.add_child(capsule)
	add_child(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	crosshair = Label.new()
	crosshair.text = "+"
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-5,-12)
	crosshair.add_theme_font_size_override("font_size",18)
	crosshair.add_theme_color_override("font_color",Color(0.75,1.0,0.88))
	layer.add_child(crosshair)
	prompt_label = Label.new()
	prompt_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	prompt_label.offset_left = 10
	prompt_label.offset_bottom = -8
	prompt_label.add_theme_font_size_override("font_size",10)
	prompt_label.add_theme_color_override("font_color",Color(0.68,0.75,0.78))
	layer.add_child(prompt_label)
	status_label = Label.new()
	status_label.position = Vector2(12,10)
	status_label.add_theme_font_size_override("font_size",12)
	status_label.add_theme_color_override("font_color",Color(0.75,1.0,0.82))
	layer.add_child(status_label)
	power_label = Label.new()
	power_label.position = Vector2(12,30)
	power_label.add_theme_font_size_override("font_size",11)
	power_label.add_theme_color_override("font_color",Color(0.75,1.0,0.82))
	layer.add_child(power_label)
	camera_panel = PanelContainer.new()
	camera_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	camera_panel.offset_left = -230
	camera_panel.offset_top = -155
	camera_panel.offset_right = 230
	camera_panel.offset_bottom = 155
	camera_panel.visible = false
	layer.add_child(camera_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",10)
	camera_panel.add_child(column)
	camera_title = Label.new()
	camera_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camera_title.add_theme_font_size_override("font_size",17)
	column.add_child(camera_title)
	camera_description = Label.new()
	camera_description.custom_minimum_size = Vector2(410,22)
	camera_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camera_description.add_theme_font_size_override("font_size",10)
	column.add_child(camera_description)
	camera_view = TextureRect.new()
	camera_view.custom_minimum_size = Vector2(410,150)
	camera_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	camera_view.stretch_mode = TextureRect.STRETCH_SCALE
	camera_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	column.add_child(camera_view)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(buttons)
	for i in range(6):
		var button := Button.new()
		button.text = "CAM " + str(i + 1)
		button.custom_minimum_size = Vector2(58,26)
		button.add_theme_font_size_override("font_size",9)
		button.pressed.connect(_select_camera.bind(i))
		buttons.add_child(button)
	var lower := Button.new()
	lower.text = "LOWER MONITOR [E]"
	lower.pressed.connect(_close_camera)
	column.add_child(lower)
	menu_layer = Control.new()
	menu_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(menu_layer)
	var shade := ColorRect.new()
	shade.color = Color(0,0,0,0.82)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(shade)
	menu_panel = PanelContainer.new()
	menu_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu_panel.offset_left = -190
	menu_panel.offset_top = -105
	menu_panel.offset_right = 190
	menu_panel.offset_bottom = 105
	menu_layer.add_child(menu_panel)
	var menu_box := VBoxContainer.new()
	menu_box.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_box.add_theme_constant_override("separation",12)
	menu_panel.add_child(menu_box)
	menu_title = Label.new()
	menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_title.add_theme_font_size_override("font_size",24)
	menu_title.add_theme_color_override("font_color",Color(0.55,1.0,0.72))
	menu_box.add_child(menu_title)
	menu_subtitle = Label.new()
	menu_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_subtitle.add_theme_font_size_override("font_size",11)
	menu_box.add_child(menu_subtitle)
	menu_button = Button.new()
	menu_button.name = "MenuAction"
	menu_button.text = "▶  START NIGHT 1"
	menu_button.custom_minimum_size = Vector2(180,38)
	menu_button.pressed.connect(_menu_action)
	menu_box.add_child(menu_button)
	var controls := Label.new()
	controls.text = "WASD MOVE   MOUSE LOOK\nE MONITOR   F FLASHLIGHT\nQ LEFT DOOR   R RIGHT DOOR   ESC PAUSE"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_font_size_override("font_size",10)
	menu_box.add_child(controls)

func _add_box(object_name: String, box_position: Vector3, box_size: Vector3, color: Color, emissive := false) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = object_name
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh_instance.mesh = mesh
	mesh_instance.position = box_position
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.7
	mesh_instance.material_override = material
	add_child(mesh_instance)
	var body := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = box_size
	collision.shape = collision_shape
	body.name = object_name + "_Collision"
	body.position = box_position
	body.add_child(collision)
	add_child(body)
	return mesh_instance


func _add_office_details() -> void:
	for i in range(5):
		var x := -3.8 + float(i) * 1.9
		_add_box("Server rack %d" % i, Vector3(x,1.1,14.7), Vector3(0.72,2.2,0.48), Color(0.055,0.075,0.09))
		_add_box("Server LED %d" % i, Vector3(x,1.65,14.42), Vector3(0.08,0.08,0.025), Color(0.15,0.8,0.42), true)
	var warning := OmniLight3D.new()
	warning.position = Vector3(0,2.7,12.2)
	warning.light_color = Color(0.45,0.06,0.04)
	warning.light_energy = 0.28
	warning.omni_range = 4.0
	add_child(warning)

func _build_pizzeria_rooms() -> void:
	# Raised show stage and curtain.
	_add_box("Show stage platform",Vector3(0,0.35,-14.0),Vector3(12,0.7,5.0),Color(0.20,0.08,0.12))
	_add_box("Stage curtain",Vector3(0,2.4,-16.35),Vector3(12,4.2,0.18),Color(0.34,0.035,0.09))
	_add_box("Stage left wing",Vector3(-6.0,2.0,-14.0),Vector3(0.25,4.0,4.5),Color(0.22,0.04,0.08))
	_add_box("Stage right wing",Vector3(6.0,2.0,-14.0),Vector3(0.25,4.0,4.5),Color(0.22,0.04,0.08))
	# Dining tables and seats.
	for i in range(3):
		for j in range(2):
			var x := -5.0 + float(i) * 5.0
			var z := -5.5 + float(j) * 4.0
			_add_box("Party table %d-%d" % [i,j],Vector3(x,0.95,z),Vector3(2.4,0.16,1.5),Color(0.28,0.12,0.16))
			for side in [-1.0,1.0]:
				_add_box("Party bench %d-%d-%d" % [i,j,int(side)],Vector3(x,0.48,z + side * 1.0),Vector3(1.8,0.8,0.18),Color(0.12,0.16,0.22))
	# Arcade room along the west side.
	for i in range(4):
		var z := -8.0 + float(i) * 3.0
		_add_box("Arcade cabinet %d" % i,Vector3(-14.0,1.25,z),Vector3(1.0,2.5,0.85),Color(0.07,0.10,0.18))
		_add_box("Arcade screen %d" % i,Vector3(-14.0,1.65,z + 0.44),Vector3(0.72,0.55,0.035),Color(0.08,0.38,0.48),true)
	# Kitchen counters and cold storage on the east side.
	_add_box("Kitchen prep counter",Vector3(14.0,1.0,-5.0),Vector3(5.5,1.9,1.2),Color(0.28,0.30,0.32))
	_add_box("Kitchen freezer",Vector3(15.2,1.5,-10.0),Vector3(2.2,3.0,2.0),Color(0.12,0.16,0.19))
	_add_box("Kitchen service shelf",Vector3(11.5,2.0,-10.0),Vector3(2.0,0.12,4.0),Color(0.30,0.28,0.22))
	# Hallway warning lamps.
	for x in [-8.0,8.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x,2.8,4.0)
		lamp.light_color = Color(0.48,0.08,0.06)
		lamp.light_energy = 0.32
		lamp.omni_range = 5.0
		add_child(lamp)

func _build_camera_feeds() -> void:
	var positions := [Vector3(0,3.6,-15.0),Vector3(0,3.6,-4.5),Vector3(-13,3.6,-4.0),Vector3(13,3.6,-4.0),Vector3(-8,3.6,5.0),Vector3(8,3.6,5.0)]
	var targets := [Vector3(0,1,-10),Vector3(0,1,-1),Vector3(-8,1,-3),Vector3(8,1,-3),Vector3(-5,1,8),Vector3(5,1,8)]
	for i in range(6):
		var viewport := SubViewport.new()
		viewport.name = "SecurityFeed%d" % (i + 1)
		viewport.size = Vector2i(410,190)
		viewport.world_3d = get_viewport().world_3d
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(viewport)
		var cam := Camera3D.new()
		cam.position = positions[i]
		cam.look_at(targets[i],Vector3.UP)
		cam.fov = 72.0
		viewport.add_child(cam)
		camera_viewports.append(viewport)

func _build_audio() -> void:
	for i in range(4):
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	var ambience := AudioStreamPlayer.new()
	ambience.stream = _make_tone(48.0,2.0,0.035,true)
	ambience.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	ambience.volume_db = -10.0
	add_child(ambience)
	ambience.play()

func _make_tone(frequency: float, duration: float, volume: float, layered := false) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var count := int(stream.mix_rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(stream.mix_rate)
		var sample := sin(TAU * frequency * t) * volume
		if layered:
			sample += sin(TAU * frequency * 1.51 * t) * volume * 0.2
		bytes.encode_s16(i * 2,int(clampf(sample,-1.0,1.0) * 32767.0))
	stream.data = bytes
	return stream

func _play_sfx(kind: int) -> void:
	if sfx_players.is_empty():
		return
	var p: AudioStreamPlayer = sfx_players[kind % sfx_players.size()]
	match kind:
		0: p.stream = _make_tone(92.0,0.16,0.24)
		1: p.stream = _make_tone(680.0,0.09,0.10,true)
		2: p.stream = _make_tone(58.0,0.42,0.28)
		_: p.stream = _make_tone(180.0,0.12,0.2)
	p.play()

func _process(delta: float) -> void:
	if jumpscare_active:
		jumpscare_timer -= delta
		if is_instance_valid(jumpscare_mascot):
			var progress := 1.0 - maxf(jumpscare_timer,0.0) / 0.85
			jumpscare_mascot.position = Vector3(0,-0.1,-maxf(0.18,1.0 - progress * 0.8))
			jumpscare_mascot.scale = Vector3.ONE * (1.0 + progress * 0.9)
		if jumpscare_timer <= 0.0:
			jumpscare_active = false
			_end_game(false)
		return
	if not game_started or paused or game_over:
		return
	night_seconds += delta
	flicker_timer -= delta
	if flicker_timer <= 0.0:
		flicker_timer = rng.randf_range(0.08,0.45)
		office_light.light_energy = rng.randf_range(0.42,0.72)
	var hour := mini(5, int(night_seconds / 60.0))
	status_label.text = "%02d:00 AM     NIGHT 1" % (12 if hour == 0 else hour)
	var drain := 0.12
	if left_door_closed: drain += 0.22
	if right_door_closed: drain += 0.22
	if player.flashlight_on: drain += 0.08
	power = maxf(0.0, power - drain * delta)
	power_label.text = "POWER  %03d%%" % int(ceil(power))
	if power <= 0.0:
		left_door_closed = false
		right_door_closed = false
		_update_doors()
		player.flashlight_on = false
		player.flashlight.visible = false
		power_label.text = "POWER OUT"
	if night_seconds >= 360.0:
		_end_game(true)
		return
	_update_mascots(delta)
	var left_near := player.global_position.distance_to(Vector3(-2.5,0,9.8)) < 2.0
	var right_near := player.global_position.distance_to(Vector3(2.5,0,9.8)) < 2.0
	prompt_label.text = "WASD MOVE  •  E MONITOR  •  F LIGHT  •  Q LEFT DOOR%s  •  R RIGHT DOOR%s" % [" [CLOSED]" if left_door_closed else "", " [CLOSED]" if right_door_closed else ""]
	if left_near or right_near:
		prompt_label.text += "  •  STAND NEAR A DOOR TO TOGGLE IT"

func _update_mascots(delta: float) -> void:
	for i in range(ai_data.size()):
		var data: Dictionary = ai_data[i]
		var mascot: Node3D = data.node
		if mascot.global_position.distance_to(player.global_position) < 1.8:
			_trigger_jumpscare(mascot)
			return
		if bool(data.at_door):
			var door_blocked := left_door_closed if int(data.side) < 0 else right_door_closed
			if not door_blocked:
				mascot.set("moving",true)
				mascot.position = mascot.position.move_toward(player.global_position,delta * 2.5)
				if mascot.global_position.distance_to(player.global_position) < 1.65:
					_trigger_jumpscare(mascot)
					return
			else:
				data.wait = float(data.wait) - delta
				if float(data.wait) <= 0.0:
					data.at_door = false
					data.step = 0
					mascot.position = Vector3(-3.0 if int(data.side) < 0 else 3.0,0,-13.0)
					data.wait = rng.randf_range(8.0,14.0)
			ai_data[i] = data
			continue
		data.wait = float(data.wait) - delta
		if float(data.wait) > 0.0:
			mascot.set("moving", false)
		if float(data.wait) <= 0.0:
			var route: Array = data.route
			var step: int = int(data.step)
			if step < route.size():
				var target: Vector3 = route[step]
				mascot.set("moving", true)
				mascot.position = mascot.position.move_toward(target, delta * (0.42 + night_seconds / 900.0))
				var face := target - mascot.position
				if face.length_squared() > 0.02:
					mascot.rotation.y = lerp_angle(mascot.rotation.y, atan2(-face.x, -face.z), delta * 2.0)
				if mascot.position.distance_to(target) < 0.08:
					data.step = step + 1
					data.wait = rng.randf_range(1.0,3.5)
				if int(data.step) >= route.size():
					data.at_door = true
					mascot.set("moving", false)
					_play_sfx(2)
					data.wait = 4.0
		ai_data[i] = data

func _unhandled_input(event: InputEvent) -> void:
	if not game_started or game_over:
		if event.is_action_pressed("pause_game") and menu_layer.visible:
			return
		return
	if event.is_action_pressed("interact"):
		if camera_open: _close_camera()
		elif player.global_position.distance_to(_monitor_position()) < 2.7: _open_camera()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("flashlight") and not camera_open:
		if power > 0.0: player.toggle_flashlight()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause_game"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and not camera_open:
		if event.keycode == KEY_Q: _toggle_door(-1)
		elif event.keycode == KEY_R: _toggle_door(1)
	elif event is InputEventKey and event.pressed and camera_open:
		if event.keycode >= KEY_1 and event.keycode <= KEY_6: _select_camera(event.keycode - KEY_1)

func _monitor_position() -> Vector3:
	return Vector3(0,1.65,11.0)

func _trigger_jumpscare(mascot: Node3D) -> void:
	if jumpscare_active: return
	jumpscare_active = true
	jumpscare_timer = 0.85
	jumpscare_mascot = mascot
	camera_open = false
	camera_panel.visible = false
	crosshair.visible = false
	mascot.reparent(player.camera)
	mascot.position = Vector3(0,-0.1,-1.0)
	mascot.rotation = Vector3.ZERO
	mascot.scale = Vector3.ONE * 1.15
	mascot.set_process(false)
	player.set_look_enabled(false)
	_play_sfx(2)


func _toggle_door(side: int) -> void:
	if power <= 0.0: return
	if side < 0: left_door_closed = not left_door_closed
	else: right_door_closed = not right_door_closed
	_update_doors()

func _update_doors() -> void:
	left_door_mesh.visible = left_door_closed
	right_door_mesh.visible = right_door_closed
	var left_body := get_node_or_null("LEFT SECURITY DOOR_Collision") as StaticBody3D
	var right_body := get_node_or_null("RIGHT SECURITY DOOR_Collision") as StaticBody3D
	if left_body and left_body.get_child_count() > 0: (left_body.get_child(0) as CollisionShape3D).disabled = not left_door_closed
	if right_body and right_body.get_child_count() > 0: (right_body.get_child(0) as CollisionShape3D).disabled = not right_door_closed
	_play_sfx(0)

func _open_camera() -> void:
	camera_open = true
	camera_panel.visible = true
	crosshair.visible = false
	player.set_look_enabled(false)
	_update_camera_feed()

func _close_camera() -> void:
	camera_open = false
	camera_panel.visible = false
	crosshair.visible = true
	if not paused: player.set_look_enabled(true)

func _select_camera(index: int) -> void:
	selected_camera = clampi(index,0,5)
	_update_camera_feed()

func _update_camera_feed() -> void:
	camera_title.text = room_names[selected_camera]
	camera_description.text = "[ LIVE FEED // " + str(selected_camera + 1) + " ]  " + room_descriptions[selected_camera]
	if selected_camera < camera_viewports.size():
		camera_view.texture = camera_viewports[selected_camera].get_texture()
	_play_sfx(1)

func _toggle_pause() -> void:
	paused = not paused
	get_tree().paused = paused
	if paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_show_menu("PAUSED","Press RESUME to return to the office.")
	else:
		menu_layer.visible = false
		if not camera_open: player.set_look_enabled(true)
		else: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _show_menu(title: String, subtitle: String) -> void:
	menu_title.text = title
	menu_subtitle.text = subtitle
	menu_button.text = "RESUME" if paused else ("PLAY AGAIN" if game_over else "▶  START NIGHT 1")
	menu_layer.visible = true

func _menu_action() -> void:
	if paused:
		paused = false
		get_tree().paused = false
		menu_layer.visible = false
		if not camera_open: player.set_look_enabled(true)
		return
	_start_game()

func _start_game() -> void:
	game_started = true
	game_over = false
	jumpscare_active = false
	jumpscare_mascot = null
	paused = false
	get_tree().paused = false
	camera_open = false
	camera_panel.visible = false
	menu_layer.visible = false
	night_seconds = 0.0
	player.position = Vector3(0,0,12.8)
	player.velocity = Vector3.ZERO
	player.camera.rotation = Vector3.ZERO
	power = 100.0
	office_light.light_energy = 0.62
	player.flashlight_on = false
	player.flashlight.visible = false
	left_door_closed = false
	right_door_closed = false
	_update_doors()
	for i in range(ai_data.size()):
		var data: Dictionary = ai_data[i]
		var mascot: Node3D = data.node
		if mascot.get_parent() != self: mascot.reparent(self)
		mascot.position = Vector3([-3.0,-1.0,1.0,3.0][i],0.0,-13.0)
		mascot.scale = Vector3.ONE
		mascot.rotation = Vector3.ZERO
		mascot.set_process(true)
		data.step = 0
		data.wait = rng.randf_range(7.0,15.0)
		data.at_door = false
		mascot.set("moving", false)
		ai_data[i] = data
	player.set_look_enabled(true)
	status_label.text = "12:00 AM     NIGHT 1"
	power_label.text = "POWER  100%"

func _end_game(won: bool) -> void:
	game_over = true
	game_started = false
	camera_open = false
	camera_panel.visible = false
	player.set_look_enabled(false)
	_show_menu("6:00 AM — YOU MADE IT" if won else "SIGNAL LOST", "Night 1 complete." if won else "A mascot reached the office. Try closing the correct door.")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()
