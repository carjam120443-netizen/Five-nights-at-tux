extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const MASCOT_FACTORY = preload("res://scripts/mascots.gd")

var player: OfficePlayer
var prompt_label: Label
var status_label: Label
var camera_panel: PanelContainer
var camera_title: Label
var camera_description: Label
var crosshair: Label
var pause_panel: PanelContainer
var monitor_area: Area3D
var camera_open := false
var paused := false
var selected_camera := 1
var room_names := ["CAM 01 — SERVER HALL", "CAM 02 — STORAGE", "CAM 03 — MAIN CORRIDOR"]
var room_descriptions := [
	"Rows of humming servers. One status light keeps blinking.",
	"Old computer parts sit beneath a flickering ceiling lamp.",
	"The corridor stretches into darkness. Something may be moving."
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_world()
	_build_player()
	_build_hud()
	_update_camera_feed()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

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

	_add_box("Floor", Vector3(0, -0.15, 0), Vector3(10, 0.3, 10), Color(0.12, 0.13, 0.16))
	_add_box("Back wall", Vector3(0, 2, -5), Vector3(10, 4, 0.25), Color(0.10, 0.12, 0.16))
	_add_box("Left wall", Vector3(-5, 2, 0), Vector3(0.25, 4, 10), Color(0.08, 0.10, 0.14))
	_add_box("Right wall", Vector3(5, 2, 0), Vector3(0.25, 4, 10), Color(0.08, 0.10, 0.14))
	_add_box("Ceiling", Vector3(0, 4, 0), Vector3(10, 0.2, 10), Color(0.07, 0.08, 0.11))

	_add_box("Desk top", Vector3(0, 1.0, -1.65), Vector3(3.8, 0.16, 1.0), Color(0.20, 0.16, 0.13))
	_add_box("Desk left leg", Vector3(-1.55, 0.48, -1.65), Vector3(0.12, 0.9, 0.12), Color(0.12, 0.10, 0.09))
	_add_box("Desk right leg", Vector3(1.55, 0.48, -1.65), Vector3(0.12, 0.9, 0.12), Color(0.12, 0.10, 0.09))

	_add_box("CRT monitor casing", Vector3(0, 1.65, -2.0), Vector3(1.15, 0.85, 0.42), Color(0.16, 0.17, 0.18))
	_add_box("CRT screen", Vector3(0, 1.67, -1.775), Vector3(0.96, 0.64, 0.025), Color(0.035, 0.13, 0.12), true)
	_add_box("Keyboard", Vector3(0, 1.13, -1.15), Vector3(0.9, 0.06, 0.32), Color(0.10, 0.11, 0.12))

	_add_box("Door frame left", Vector3(-4.84, 1.35, -0.5), Vector3(0.08, 2.7, 1.7), Color(0.22, 0.23, 0.25))
	_add_box("Door frame right", Vector3(4.84, 1.35, -0.5), Vector3(0.08, 2.7, 1.7), Color(0.22, 0.23, 0.25))
	_add_box("Hall darkness", Vector3(0, 1.5, -4.82), Vector3(2.8, 2.9, 0.05), Color(0.015, 0.02, 0.03))
	_spawn_mascots()

	var ceiling_light := OmniLight3D.new()
	ceiling_light.position = Vector3(0, 3.65, 0)
	ceiling_light.light_color = Color(0.72, 0.78, 1.0)
	ceiling_light.light_energy = 0.8
	ceiling_light.omni_range = 7.0
	add_child(ceiling_light)

	monitor_area = Area3D.new()
	monitor_area.name = "MonitorInteractArea"
	monitor_area.position = Vector3(0, 1.65, -1.75)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.5, 1.2, 1.1)
	collision.shape = shape
	monitor_area.add_child(collision)
	add_child(monitor_area)

func _spawn_mascots() -> void:
	var cast := [
		{"kind": "tux", "display_name": "Tux", "position": Vector3(-3.25, 0.0, -3.65)},
		{"kind": "gnu", "display_name": "GNU", "position": Vector3(-1.10, 0.0, -3.72)},
		{"kind": "beastie", "display_name": "BSD Beastie", "position": Vector3(1.10, 0.0, -3.72)},
		{"kind": "glenda", "display_name": "Glenda", "position": Vector3(3.25, 0.0, -3.65)}
	]
	for character in cast:
		var mascot: Node3D = MASCOT_FACTORY.create_mascot(character["kind"])
		mascot.name = character["display_name"]
		mascot.position = character["position"]
		add_child(mascot)

func _build_player() -> void:
	player = PLAYER_SCRIPT.new()
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.position = Vector3(0, 0.15, 2.5)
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
	crosshair.position = Vector2(-5, -12)
	crosshair.add_theme_font_size_override("font_size", 18)
	crosshair.add_theme_color_override("font_color", Color(0.75, 1.0, 0.88))
	layer.add_child(crosshair)

	prompt_label = Label.new()
	prompt_label.text = "WASD MOVE  •  MOUSE LOOK  •  E USE MONITOR  •  F FLASHLIGHT"
	prompt_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	prompt_label.offset_left = 10
	prompt_label.offset_bottom = -10
	prompt_label.add_theme_font_size_override("font_size", 10)
	prompt_label.add_theme_color_override("font_color", Color(0.68, 0.75, 0.78))
	layer.add_child(prompt_label)

	status_label = Label.new()
	status_label.text = "12:00 AM     NIGHT 1"
	status_label.position = Vector2(12, 10)
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_color", Color(0.75, 1.0, 0.82))
	layer.add_child(status_label)

	camera_panel = PanelContainer.new()
	camera_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	camera_panel.offset_left = -230
	camera_panel.offset_top = -130
	camera_panel.offset_right = 230
	camera_panel.offset_bottom = 130
	camera_panel.visible = false
	layer.add_child(camera_panel)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.015, 0.025, 0.025, 0.97)
	panel_style.border_color = Color(0.25, 0.65, 0.48)
	panel_style.set_border_width_all(2)
	panel_style.content_margin_left = 16
	panel_style.content_margin_right = 16
	panel_style.content_margin_top = 12
	panel_style.content_margin_bottom = 12
	camera_panel.add_theme_stylebox_override("panel", panel_style)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	camera_panel.add_child(column)

	camera_title = Label.new()
	camera_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camera_title.add_theme_font_size_override("font_size", 17)
	camera_title.add_theme_color_override("font_color", Color(0.45, 1.0, 0.72))
	column.add_child(camera_title)

	camera_description = Label.new()
	camera_description.custom_minimum_size = Vector2(410, 90)
	camera_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camera_description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	camera_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	camera_description.add_theme_font_size_override("font_size", 13)
	camera_description.add_theme_color_override("font_color", Color(0.78, 0.84, 0.80))
	column.add_child(camera_description)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	column.add_child(buttons)
	_add_camera_button(buttons, "1", 0)
	_add_camera_button(buttons, "2", 1)
	_add_camera_button(buttons, "3", 2)

	var close_button := Button.new()
	close_button.text = "LOWER MONITOR  [E]"
	close_button.pressed.connect(_close_camera)
	column.add_child(close_button)

	pause_panel = PanelContainer.new()
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pause_panel.offset_left = -120
	pause_panel.offset_top = -45
	pause_panel.offset_right = 120
	pause_panel.offset_bottom = 45
	pause_panel.visible = false
	layer.add_child(pause_panel)
	var pause_text := Label.new()
	pause_text.text = "PAUSED\nPress ESC to resume"
	pause_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pause_panel.add_child(pause_text)

func _add_camera_button(parent: HBoxContainer, button_text: String, index: int) -> void:
	var button := Button.new()
	button.text = "CAM " + button_text
	button.pressed.connect(_select_camera.bind(index))
	parent.add_child(button)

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

	var static_body := StaticBody3D.new()
	static_body.name = object_name + "Collision"
	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = box_size
	collision.shape = collision_shape
	static_body.position = box_position
	static_body.add_child(collision)
	add_child(static_body)
	return mesh_instance

func _process(_delta: float) -> void:
	if camera_open or paused:
		return
	var can_use := player.global_position.distance_to(monitor_area.global_position) < 2.7
	prompt_label.modulate = Color(0.8, 1.0, 0.85) if can_use else Color(0.68, 0.75, 0.78)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if camera_open:
			_close_camera()
		elif player.global_position.distance_to(monitor_area.global_position) < 2.7:
			_open_camera()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("flashlight") and not camera_open and not paused:
		player.toggle_flashlight()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause_game"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and camera_open:
		if event.keycode >= KEY_1 and event.keycode <= KEY_3:
			_select_camera(event.keycode - KEY_1)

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
	if not paused:
		player.set_look_enabled(true)

func _select_camera(index: int) -> void:
	selected_camera = clampi(index, 0, 2)
	_update_camera_feed()

func _update_camera_feed() -> void:
	camera_title.text = room_names[selected_camera]
	camera_description.text = "[ SIGNAL CONNECTED ]\n\n" + room_descriptions[selected_camera] + "\n\nUse 1, 2, or 3 to switch feeds."

func _toggle_pause() -> void:
	paused = not paused
	pause_panel.visible = paused
	get_tree().paused = paused
	if paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		if camera_open:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
