extends Node3D

# ==============================================================================
# GRAND PROCEDURAL AUTO 3D — ПОЛНЫЙ ОТКРЫТЫЙ МИР (GODOT 4.x)
# ==============================================================================

class GameData:
	enum GameState { MENU, PLAYING, WASTED, BUSTED }
	static var state: GameState = GameState.MENU
	static var money: int = 500
	static var wanted_level: int = 0
	static var wanted_timer: float = 0.0
	static var is_night: bool = false
	static var weather_mode: int = 0

	static var suit_colors: Array[Color] = [
		Color(0.95, 0.40, 0.08), Color(0.12, 0.14, 0.18),
		Color(0.15, 0.60, 0.95), Color(0.90, 0.90, 0.94), Color(0.25, 0.36, 0.20)
	]
	static var current_suit_idx: int = 0
	static var has_glasses: bool = false
	static var has_backpack: bool = false

	static var keybinds: Dictionary = {
		"forward": KEY_W, "backward": KEY_S, "left": KEY_A, "right": KEY_D,
		"sprint": KEY_SHIFT, "jump": KEY_SPACE, "interact": KEY_E,
		"reload": KEY_R, "grenade": KEY_G, "map": KEY_M,
		"radio": KEY_TAB, "day_night": KEY_N, "weather": KEY_P
	}

	static var keybind_labels: Dictionary = {
		"forward": "Вперёд / Газ", "backward": "Назад / Тормоз",
		"left": "Влево", "right": "Вправо",
		"sprint": "Бег / Снижение (авиа)", "jump": "Прыжок / Парашют / Вверх",
		"interact": "Сесть в технику / Ограбить", "reload": "Перезарядка",
		"grenade": "Бросить гранату", "map": "Карта острова",
		"radio": "Радио в транспорте", "day_night": "День / Ночь",
		"weather": "Погода (Ясно/Туман/Ливень)"
	}

	static var current_quest: Dictionary = {}
	static var quest_pool: Array[Dictionary] = [
		{"id": "kill_cops", "title": "Устрани 6 бойцов полиции или военных", "target": 6, "progress": 0, "reward": 600},
		{"id": "rob_shop", "title": "Зайди в магазин и ограбь кассу [E]", "target": 1, "progress": 0, "reward": 450},
		{"id": "steal_plane", "title": "Угони самолёт или реактивный истребитель", "target": 1, "progress": 0, "reward": 900},
		{"id": "mil_base", "title": "Проникни на Военную Базу (Юго-Восток)", "target": 1, "progress": 0, "reward": 800}
	]

	static var weapon_classes: Array[String] = [
		"1. Пистолеты", "2. Автоматы и ПП", "3. Дробовики и Пулемёты",
		"4. Снайперские винтовки", "5. Гранатомёты"
	]

	static func get_key_name(action: String) -> String:
		return OS.get_keycode_string(keybinds.get(action, KEY_UNKNOWN))
	static var arsenal: Array[Array] = [
		[
			{"name": "ПМ 9мм", "driveby": true, "auto": false, "rate": 0.24, "dmg": 28.0, "pellets": 1, "spread": 0.015, "mag": 8, "max_mag": 8, "ammo": 120, "reload": 1.0, "zoom": 65.0, "scope": false, "explosive": false, "col": Color(0.2, 0.2, 0.22), "size": Vector3(0.06, 0.11, 0.24)},
			{"name": "Glock-18 Авто", "driveby": true, "auto": true, "rate": 0.09, "dmg": 20.0, "pellets": 1, "spread": 0.032, "mag": 19, "max_mag": 19, "ammo": 190, "reload": 1.1, "zoom": 65.0, "scope": false, "explosive": false, "col": Color(0.14, 0.15, 0.17), "size": Vector3(0.06, 0.12, 0.26)},
			{"name": "Револьвер .357", "driveby": true, "auto": false, "rate": 0.42, "dmg": 68.0, "pellets": 1, "spread": 0.008, "mag": 6, "max_mag": 6, "ammo": 60, "reload": 1.4, "zoom": 60.0, "scope": false, "explosive": false, "col": Color(0.75, 0.78, 0.82), "size": Vector3(0.07, 0.13, 0.32)},
			{"name": "Desert Eagle .50", "driveby": true, "auto": false, "rate": 0.36, "dmg": 82.0, "pellets": 1, "spread": 0.010, "mag": 7, "max_mag": 7, "ammo": 70, "reload": 1.3, "zoom": 60.0, "scope": false, "explosive": false, "col": Color(0.85, 0.72, 0.25), "size": Vector3(0.07, 0.14, 0.34)},
			{"name": "Полицейский Тазер", "driveby": true, "auto": false, "rate": 0.80, "dmg": 5.0, "pellets": 1, "spread": 0.018, "mag": 4, "max_mag": 4, "ammo": 24, "reload": 1.2, "zoom": 65.0, "scope": false, "explosive": false, "taser": true, "col": Color(0.95, 0.80, 0.10), "size": Vector3(0.07, 0.12, 0.25)}
		],
		[
			{"name": "Микро-Узи", "driveby": true, "auto": true, "rate": 0.075, "dmg": 19.0, "pellets": 1, "spread": 0.042, "mag": 32, "max_mag": 32, "ammo": 256, "reload": 1.2, "zoom": 62.0, "scope": false, "explosive": false, "col": Color(0.18, 0.18, 0.2), "size": Vector3(0.08, 0.15, 0.36)},
			{"name": "HK MP5", "driveby": true, "auto": true, "rate": 0.085, "dmg": 24.0, "pellets": 1, "spread": 0.024, "mag": 30, "max_mag": 30, "ammo": 240, "reload": 1.3, "zoom": 58.0, "scope": false, "explosive": false, "col": Color(0.12, 0.13, 0.15), "size": Vector3(0.08, 0.16, 0.52)},
			{"name": "АК-47", "driveby": false, "auto": true, "rate": 0.105, "dmg": 34.0, "pellets": 1, "spread": 0.028, "mag": 30, "max_mag": 30, "ammo": 240, "reload": 1.5, "zoom": 55.0, "scope": false, "explosive": false, "col": Color(0.45, 0.26, 0.14), "size": Vector3(0.09, 0.17, 0.72)},
			{"name": "M4A1 Тактический", "driveby": false, "auto": true, "rate": 0.088, "dmg": 31.0, "pellets": 1, "spread": 0.018, "mag": 30, "max_mag": 30, "ammo": 240, "reload": 1.4, "zoom": 52.0, "scope": false, "explosive": false, "col": Color(0.16, 0.18, 0.2), "size": Vector3(0.09, 0.17, 0.68)},
			{"name": "Карабин SWAT", "driveby": false, "auto": true, "rate": 0.078, "dmg": 38.0, "pellets": 1, "spread": 0.014, "mag": 45, "max_mag": 45, "ammo": 270, "reload": 1.3, "zoom": 50.0, "scope": false, "explosive": false, "col": Color(0.07, 0.10, 0.16), "size": Vector3(0.09, 0.18, 0.74)}
		],
		[
			{"name": "Обрез двустволки", "driveby": true, "auto": false, "rate": 0.45, "dmg": 22.0, "pellets": 8, "spread": 0.15, "mag": 2, "max_mag": 2, "ammo": 40, "reload": 1.3, "zoom": 65.0, "scope": false, "explosive": false, "col": Color(0.38, 0.22, 0.12), "size": Vector3(0.10, 0.13, 0.46)},
			{"name": "Помповый Remington", "driveby": false, "auto": false, "rate": 0.72, "dmg": 24.0, "pellets": 7, "spread": 0.10, "mag": 8, "max_mag": 8, "ammo": 64, "reload": 1.6, "zoom": 60.0, "scope": false, "explosive": false, "col": Color(0.25, 0.22, 0.20), "size": Vector3(0.10, 0.15, 0.76)},
			{"name": "Боевой SPAS-12", "driveby": false, "auto": true, "rate": 0.34, "dmg": 21.0, "pellets": 7, "spread": 0.11, "mag": 8, "max_mag": 8, "ammo": 64, "reload": 1.7, "zoom": 60.0, "scope": false, "explosive": false, "col": Color(0.15, 0.15, 0.17), "size": Vector3(0.11, 0.16, 0.78)},
			{"name": "Пулемёт РПК", "driveby": false, "auto": true, "rate": 0.095, "dmg": 36.0, "pellets": 1, "spread": 0.030, "mag": 75, "max_mag": 75, "ammo": 300, "reload": 2.3, "zoom": 55.0, "scope": false, "explosive": false, "col": Color(0.32, 0.24, 0.15), "size": Vector3(0.11, 0.19, 0.88)},
			{"name": "Шестиствольный Миниган", "driveby": false, "auto": true, "rate": 0.04, "dmg": 28.0, "pellets": 1, "spread": 0.045, "mag": 250, "max_mag": 250, "ammo": 750, "reload": 2.8, "zoom": 62.0, "scope": false, "explosive": false, "col": Color(0.22, 0.25, 0.28), "size": Vector3(0.22, 0.24, 0.92)}
		],
		[
			{"name": "Винтовка СВД", "driveby": false, "auto": false, "rate": 0.65, "dmg": 125.0, "pellets": 1, "spread": 0.002, "mag": 10, "max_mag": 10, "ammo": 60, "reload": 1.8, "zoom": 24.0, "scope": true, "explosive": false, "col": Color(0.36, 0.24, 0.14), "size": Vector3(0.08, 0.15, 0.98)},
			{"name": "Remington 700", "driveby": false, "auto": false, "rate": 1.05, "dmg": 165.0, "pellets": 1, "spread": 0.001, "mag": 5, "max_mag": 5, "ammo": 40, "reload": 2.0, "zoom": 18.0, "scope": true, "explosive": false, "col": Color(0.18, 0.24, 0.18), "size": Vector3(0.08, 0.15, 1.02)},
			{"name": "ВСС Винторез", "driveby": false, "auto": true, "rate": 0.14, "dmg": 65.0, "pellets": 1, "spread": 0.005, "mag": 20, "max_mag": 20, "ammo": 100, "reload": 1.6, "zoom": 28.0, "scope": true, "explosive": false, "col": Color(0.16, 0.18, 0.16), "size": Vector3(0.09, 0.16, 0.84)},
			{"name": "Barrett M82 .50", "driveby": false, "auto": false, "rate": 1.25, "dmg": 280.0, "pellets": 1, "spread": 0.001, "mag": 5, "max_mag": 5, "ammo": 30, "reload": 2.3, "zoom": 14.0, "scope": true, "explosive": false, "col": Color(0.14, 0.15, 0.17), "size": Vector3(0.11, 0.18, 1.18)},
			{"name": "Гаусс-винтовка", "driveby": false, "auto": false, "rate": 0.90, "dmg": 340.0, "pellets": 1, "spread": 0.0005, "mag": 8, "max_mag": 8, "ammo": 48, "reload": 2.1, "zoom": 16.0, "scope": true, "explosive": false, "col": Color(0.15, 0.45, 0.65), "size": Vector3(0.10, 0.17, 1.08)}
		],
		[
			{"name": "РПГ-7", "driveby": false, "auto": false, "rate": 1.4, "dmg": 280.0, "pellets": 1, "spread": 0.01, "mag": 1, "max_mag": 1, "ammo": 12, "reload": 2.1, "zoom": 55.0, "scope": false, "explosive": true, "proj_spd": 68.0, "radius": 12.0, "col": Color(0.28, 0.32, 0.18), "size": Vector3(0.14, 0.16, 0.95)},
			{"name": "Гранатомёт M79", "driveby": false, "auto": false, "rate": 1.1, "dmg": 190.0, "pellets": 1, "spread": 0.02, "mag": 1, "max_mag": 1, "ammo": 18, "reload": 1.6, "zoom": 60.0, "scope": false, "explosive": true, "proj_spd": 42.0, "radius": 9.0, "col": Color(0.35, 0.25, 0.15), "size": Vector3(0.12, 0.15, 0.65)},
			{"name": "Револьверный МГЛ-6", "driveby": false, "auto": false, "rate": 0.45, "dmg": 170.0, "pellets": 1, "spread": 0.025, "mag": 6, "max_mag": 6, "ammo": 24, "reload": 2.6, "zoom": 60.0, "scope": false, "explosive": true, "proj_spd": 46.0, "radius": 8.5, "col": Color(0.18, 0.18, 0.20), "size": Vector3(0.16, 0.18, 0.72)},
			{"name": "Четырёхствольный M202", "driveby": false, "auto": false, "rate": 0.38, "dmg": 240.0, "pellets": 1, "spread": 0.015, "mag": 4, "max_mag": 4, "ammo": 16, "reload": 2.8, "zoom": 50.0, "scope": false, "explosive": true, "proj_spd": 78.0, "radius": 11.0, "col": Color(0.22, 0.28, 0.18), "size": Vector3(0.20, 0.20, 0.88)},
			{"name": "Зенитный Стингер", "driveby": false, "auto": false, "rate": 1.5, "dmg": 380.0, "pellets": 1, "spread": 0.005, "mag": 1, "max_mag": 1, "ammo": 10, "reload": 2.2, "zoom": 40.0, "scope": true, "explosive": true, "proj_spd": 95.0, "radius": 14.0, "col": Color(0.20, 0.26, 0.16), "size": Vector3(0.15, 0.17, 1.05)}
		]
	]
class WorldBuilder extends Node3D:
	var building_mat: ShaderMaterial
	var road_mat: StandardMaterial3D
	var water_mat: ShaderMaterial
	var street_lamps: Array[OmniLight3D] = []
	var shops: Array[Dictionary] = []
	var mud_zones: Array[Rect2] = []
	var crosswalks: Array[Vector3] = []
	var sidewalk_points: Array[Vector3] = []
	var airport_interior_points: Array[Vector3] = []
	const MAP_HALF := 1100.0

	func build_all(parent: Node3D) -> void:
		_setup_shaders()
		_build_ocean_and_terrain(parent)
		_build_impassable_forest_border(parent)
		_build_roads(parent)
		_build_city(parent)
		_build_village(parent)
		_build_airport(parent)
		_build_rural_airfield(parent)
		_build_military_base(parent)

	func _setup_shaders() -> void:
		var b_sh := Shader.new()
		b_sh.code = "shader_type spatial; uniform float night_boost = 0.35; varying vec3 wp; varying vec3 wn; float h21(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); } void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz); } void fragment(){ vec3 c=vec3(0.22,0.25,0.31); vec3 e=vec3(0.0); if(abs(wn.y)<0.5 && wp.y>2.4){ vec2 g=fract(vec2(wp.x+wp.z,wp.y)*vec2(0.42,0.34)); vec2 id=floor(vec2(wp.x+wp.z,wp.y)*vec2(0.42,0.34)); float w=step(0.2,g.x)*step(g.x,0.8)*step(0.22,g.y)*step(g.y,0.78); if(w>0.5 && h21(id)>0.45){ c=vec3(1.0,0.84,0.48); e=c*night_boost; } } ALBEDO=c; EMISSION=e; }"
		building_mat = ShaderMaterial.new(); building_mat.shader = b_sh
		var w_sh := Shader.new()
		w_sh.code = "shader_type spatial; void fragment(){ float w=sin(VERTEX.x*0.25+TIME*2.0)*cos(VERTEX.z*0.25+TIME*1.6)*0.04; ALBEDO=vec3(0.03,0.22,0.42)+vec3(w); ROUGHNESS=0.08; METALLIC=0.65; }"
		water_mat = ShaderMaterial.new(); water_mat.shader = w_sh

	func get_terrain_height(x: float, z: float) -> float:
		if abs(x) < 340.0 and abs(z) < 340.0: return 0.0
		if x < -350.0 and abs(z) < 320.0: return 0.0
		if x > 320.0 and z > 320.0: return 0.0
		if x < -320.0 and z > 320.0: return 0.0
		if abs(x - 260.0) < 36.0: return -2.5
		var dist_edge: float = max(abs(x), abs(z))
		var hill: float = (sin(x * 0.012) * cos(z * 0.012) + 1.0) * 6.5
		if dist_edge > 820.0: hill += (dist_edge - 820.0) * 0.12
		return hill

	func _build_ocean_and_terrain(parent: Node3D) -> void:
		var ocean := MeshInstance3D.new(); var om := PlaneMesh.new()
		om.size = Vector2(5000.0, 5000.0); om.material = water_mat; ocean.mesh = om
		ocean.position = Vector3(0.0, -0.4, 0.0); parent.add_child(ocean)

		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var steps := 80; var step_size := (MAP_HALF * 2.0) / float(steps)
		for ix in range(steps):
			for iz in range(steps):
				var x0 := -MAP_HALF + ix * step_size; var z0 := -MAP_HALF + iz * step_size
				var x1 := x0 + step_size; var z1 := z0 + step_size
				var p00 := Vector3(x0, get_terrain_height(x0, z0), z0)
				var p10 := Vector3(x1, get_terrain_height(x1, z0), z0)
				var p01 := Vector3(x0, get_terrain_height(x0, z1), z1)
				var p11 := Vector3(x1, get_terrain_height(x1, z1), z1)
				var col := Color(0.68, 0.62, 0.45) if p00.y < -0.5 else (Color(0.16, 0.17, 0.19) if (abs(x0) < 330.0 and abs(z0) < 330.0) else Color(0.20, 0.34, 0.15))
				st.set_color(col)
				st.add_vertex(p00); st.add_vertex(p10); st.add_vertex(p01)
				st.add_vertex(p10); st.add_vertex(p11); st.add_vertex(p01)
		st.generate_normals()
		var mesh := st.commit()
		var t_mat := StandardMaterial3D.new(); t_mat.vertex_color_use_as_albedo = true; t_mat.roughness = 0.88
		mesh.surface_set_material(0, t_mat)
		var sb := StaticBody3D.new(); var mi := MeshInstance3D.new(); mi.mesh = mesh; sb.add_child(mi)
		var cs := CollisionShape3D.new(); cs.shape = mesh.create_trimesh_shape(); sb.add_child(cs)
		parent.add_child(sb)

	func _build_impassable_forest_border(parent: Node3D) -> void:
		var wall_mat := StandardMaterial3D.new(); wall_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; wall_mat.albedo_color = Color(0, 0, 0, 0)
		var b := MAP_HALF - 40.0
		parent.add_child(_make_box(Vector3(0, 25, -b), Vector3(b * 2.2, 60, 8), wall_mat))
		parent.add_child(_make_box(Vector3(0, 25, b), Vector3(b * 2.2, 60, 8), wall_mat))
		parent.add_child(_make_box(Vector3(-b, 25, 0), Vector3(8, 60, b * 2.2), wall_mat))
		parent.add_child(_make_box(Vector3(b, 25, 0), Vector3(8, 60, b * 2.2), wall_mat))

		var t_mat := StandardMaterial3D.new(); t_mat.albedo_color = Color(0.32, 0.20, 0.10)
		var l_mat := StandardMaterial3D.new(); l_mat.albedo_color = Color(0.10, 0.26, 0.08)
		var rng := RandomNumberGenerator.new(); rng.seed = 44551
		for i in range(240):
			var side := i % 4; var off := rng.randf_range(-b, b); var dep := rng.randf_range(0.0, 95.0)
			var pos := Vector3(off, 0, -b + dep) if side == 0 else (Vector3(off, 0, b - dep) if side == 1 else (Vector3(-b + dep, 0, off) if side == 2 else Vector3(b - dep, 0, off)))
			pos.y = get_terrain_height(pos.x, pos.z)
			_spawn_tree(parent, pos, rng.randf_range(1.1, 1.8), t_mat, l_mat)

	func _spawn_tree(parent: Node3D, pos: Vector3, sc: float, t_mat: Material, l_mat: Material) -> void:
		var sb := StaticBody3D.new(); sb.position = pos
		var col := CollisionShape3D.new(); var cyl := CylinderShape3D.new()
		cyl.radius = 0.7 * sc; cyl.height = 7.0 * sc; col.shape = cyl; col.position.y = 3.5 * sc; sb.add_child(col)
		var tr := MeshInstance3D.new(); var tm := CylinderMesh.new()
		tm.top_radius = 0.35 * sc; tm.bottom_radius = 0.55 * sc; tm.height = 6.0 * sc; tm.material = t_mat
		tr.mesh = tm; tr.position.y = 3.0 * sc; sb.add_child(tr)
		var cr := MeshInstance3D.new(); var cm := SphereMesh.new()
		cm.radius = 3.2 * sc; cm.height = 5.5 * sc; cm.material = l_mat
		cr.mesh = cm; cr.position.y = 7.0 * sc; sb.add_child(cr)
		parent.add_child(sb)
	func _build_roads(parent: Node3D) -> void:
		road_mat = StandardMaterial3D.new(); road_mat.albedo_color = Color(0.11, 0.12, 0.14); road_mat.roughness = 0.85
		parent.add_child(_make_box(Vector3(-340, 0.04, 0), Vector3(360, 0.08, 18), road_mat))
		parent.add_child(_make_box(Vector3(340, 0.04, 240), Vector3(320, 0.08, 16), road_mat))
		parent.add_child(_make_box(Vector3(260, 0.35, 0), Vector3(84, 0.6, 20), road_mat))

	func _build_city(parent: Node3D) -> void:
		var sw_mat := StandardMaterial3D.new(); sw_mat.albedo_color = Color(0.32, 0.34, 0.38)
		var zebra_mat := StandardMaterial3D.new(); zebra_mat.albedo_color = Color(0.92, 0.92, 0.95)
		var rng := RandomNumberGenerator.new(); rng.seed = 90210
		for gx in range(-4, 4):
			for gz in range(-4, 4):
				if gx == 0 and gz == 0: continue
				var center := Vector3(gx * 64.0, 0.0, gz * 64.0)
				parent.add_child(_make_box(center + Vector3(0, 0.14, 0), Vector3(44.0, 0.28, 44.0), sw_mat))
				sidewalk_points.append(center + Vector3(20.0, 0.3, 20.0))
				sidewalk_points.append(center + Vector3(-20.0, 0.3, -20.0))

				# Сбиваемые лавочки и урны на тротуарах!
				_spawn_prop(parent, center + Vector3(19.5, 0.6, 8.0), "bench")
				_spawn_prop(parent, center + Vector3(20.2, 0.6, 11.0), "bin")
				_spawn_prop(parent, center + Vector3(-19.5, 0.6, -8.0), "bench")

				var cw_pos := center + Vector3(26.0, 0.03, 0.0)
				crosswalks.append(cw_pos)
				for s in range(-3, 4):
					parent.add_child(_make_box(cw_pos + Vector3(0, 0, s * 1.4), Vector3(4.5, 0.04, 0.65), zebra_mat))

				var lamp := OmniLight3D.new(); lamp.position = center + Vector3(20.5, 5.5, 20.5)
				lamp.light_color = Color(1.0, 0.85, 0.55); lamp.light_energy = 2.8; lamp.omni_range = 20.0; lamp.visible = false
				parent.add_child(lamp); street_lamps.append(lamp)

				for b in range(rng.randi_range(2, 3)):
					var w := rng.randf_range(11.0, 16.0); var d := rng.randf_range(11.0, 16.0); var h := rng.randf_range(18.0, 56.0)
					var pos := center + Vector3(rng.randf_range(-10.0, 10.0), h * 0.5 + 0.28, rng.randf_range(-10.0, 10.0))
					parent.add_child(_make_box(pos, Vector3(w, h, d), building_mat))

		# Полноценные здания магазинов с входом внутрь, прилавком и кассой!
		_build_enterable_shop(parent, Vector3(-26, 0.0, -24), "rob")
		_build_enterable_shop(parent, Vector3(26, 0.0, 24), "clothes")
		_build_enterable_shop(parent, Vector3(-92, 0.0, 24), "rob")

	func _spawn_prop(parent: Node3D, pos: Vector3, kind: String) -> void:
		var rb := RigidBody3D.new(); rb.position = pos; rb.mass = 12.0
		var sz := Vector3(0.7, 0.6, 1.8) if kind == "bench" else Vector3(0.5, 0.8, 0.5)
		var col := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = sz; col.shape = sh; rb.add_child(col)
		var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz
		var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.48, 0.28, 0.14) if kind == "bench" else Color(0.22, 0.34, 0.24)
		bm.material = mat; mi.mesh = bm; rb.add_child(mi); parent.add_child(rb)

	func _build_enterable_shop(parent: Node3D, pos: Vector3, kind: String) -> void:
		var wall_m := StandardMaterial3D.new(); wall_m.albedo_color = Color(0.82, 0.78, 0.72) if kind == "rob" else Color(0.25, 0.32, 0.45)
		var floor_m := StandardMaterial3D.new(); floor_m.albedo_color = Color(0.65, 0.65, 0.68)
		# Пол, крыша, задняя и боковые стены, передняя стена с широким дверным проёмом
		parent.add_child(_make_box(pos + Vector3(0, 0.15, 0), Vector3(12, 0.3, 12), floor_m))
		parent.add_child(_make_box(pos + Vector3(0, 4.6, 0), Vector3(12.6, 0.5, 12.6), wall_m))
		parent.add_child(_make_box(pos + Vector3(0, 2.3, -5.7), Vector3(12, 4.4, 0.6), wall_m))
		parent.add_child(_make_box(pos + Vector3(-5.7, 2.3, 0), Vector3(0.6, 4.4, 12), wall_m))
		parent.add_child(_make_box(pos + Vector3(5.7, 2.3, 0), Vector3(0.6, 4.4, 12), wall_m))
		parent.add_child(_make_box(pos + Vector3(-3.8, 2.3, 5.7), Vector3(4.4, 4.4, 0.6), wall_m))
		parent.add_child(_make_box(pos + Vector3(3.8, 2.3, 5.7), Vector3(4.4, 4.4, 0.6), wall_m))
		# Прилавок и светящаяся касса/стойка внутри магазина
		var counter_m := StandardMaterial3D.new(); counter_m.albedo_color = Color(0.32, 0.20, 0.12)
		parent.add_child(_make_box(pos + Vector3(0, 0.7, -3.2), Vector3(6.0, 1.1, 1.2), counter_m))
		var reg_pos := pos + Vector3(0, 0.3, -2.0)
		var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.9, 0.9, 0.9)
		var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.1, 0.95, 0.3) if kind == "rob" else Color(0.2, 0.75, 1.0)
		mat.emission_enabled = true; mat.emission = mat.albedo_color; mat.emission_energy_multiplier = 2.5
		bm.material = mat; mi.mesh = bm; mi.position = pos + Vector3(0, 1.5, -3.2); parent.add_child(mi)
		shops.append({"pos": reg_pos, "kind": kind, "cooldown": 0.0})
	func _build_village(parent: Node3D) -> void:
		var dirt_mat := StandardMaterial3D.new(); dirt_mat.albedo_color = Color(0.38, 0.26, 0.16)
		parent.add_child(_make_box(Vector3(0, 0.05, 480), Vector3(360, 0.1, 14), dirt_mat))
		parent.add_child(_make_box(Vector3(0, 0.05, 520), Vector3(14, 0.1, 240), dirt_mat))
		var mud_mat := StandardMaterial3D.new(); mud_mat.albedo_color = Color(0.16, 0.10, 0.05); mud_mat.roughness = 0.18
		for mz in [Vector3(-60, 0.08, 480), Vector3(70, 0.08, 480), Vector3(0, 0.08, 560)]:
			parent.add_child(_make_box(mz, Vector3(26, 0.1, 16), mud_mat))
			mud_zones.append(Rect2(mz.x - 13.0, mz.z - 8.0, 26.0, 16.0))

		var wall_m := StandardMaterial3D.new(); wall_m.albedo_color = Color(0.48, 0.32, 0.17)
		var roof_m := StandardMaterial3D.new(); roof_m.albedo_color = Color(0.55, 0.18, 0.14)
		for vx in [-110, -65, -25, 30, 75, 120]:
			for vz in [450.0, 520.0]:
				var base_p := Vector3(vx, get_terrain_height(vx, vz), vz)
				parent.add_child(_make_box(base_p + Vector3(0, 2.2, 0), Vector3(9.0, 4.4, 7.5), wall_m))
				var roof := _make_box(base_p + Vector3(0, 5.2, 0), Vector3(9.8, 1.8, 8.2), roof_m)
				roof.rotation_degrees.z = 12.0; parent.add_child(roof)
		_build_enterable_shop(parent, Vector3(24, 0.0, 464), "rob")

	func _build_airport(parent: Node3D) -> void:
		var rwy_mat := StandardMaterial3D.new(); rwy_mat.albedo_color = Color(0.09, 0.09, 0.11)
		parent.add_child(_make_box(Vector3(-580, 0.04, 0), Vector3(54, 0.08, 520), rwy_mat))
		var glow := StandardMaterial3D.new(); glow.albedo_color = Color(0.2, 0.85, 1.0); glow.emission_enabled = true; glow.emission = glow.albedo_color; glow.emission_energy_multiplier = 4.0
		for rz in range(-240, 250, 30):
			parent.add_child(_make_box(Vector3(-606, 0.3, rz), Vector3(0.6, 0.6, 0.6), glow))
			parent.add_child(_make_box(Vector3(-554, 0.3, rz), Vector3(0.6, 0.6, 0.6), glow))

		var term_wall := StandardMaterial3D.new(); term_wall.albedo_color = Color(0.84, 0.86, 0.90)
		var glass_mat := StandardMaterial3D.new(); glass_mat.albedo_color = Color(0.45, 0.75, 0.95, 0.35); glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var floor_mat := StandardMaterial3D.new(); floor_mat.albedo_color = Color(0.72, 0.74, 0.78)
		var tx := -490.0
		parent.add_child(_make_box(Vector3(tx, 0.15, 0), Vector3(44, 0.3, 90), floor_mat))
		parent.add_child(_make_box(Vector3(tx, 11.5, 0), Vector3(46, 0.8, 92), term_wall))
		parent.add_child(_make_box(Vector3(tx, 5.8, -44.5), Vector3(44, 11.5, 1.0), term_wall))
		parent.add_child(_make_box(Vector3(tx, 5.8, 44.5), Vector3(44, 11.5, 1.0), term_wall))
		parent.add_child(_make_box(Vector3(tx + 21.5, 5.8, -26), Vector3(1.0, 11.5, 36), glass_mat))
		parent.add_child(_make_box(Vector3(tx + 21.5, 5.8, 26), Vector3(1.0, 11.5, 36), glass_mat))
		parent.add_child(_make_box(Vector3(tx - 21.5, 5.8, -26), Vector3(1.0, 11.5, 36), glass_mat))
		parent.add_child(_make_box(Vector3(tx - 21.5, 5.8, 26), Vector3(1.0, 11.5, 36), glass_mat))

		var desk_mat := StandardMaterial3D.new(); desk_mat.albedo_color = Color(0.18, 0.25, 0.42)
		for dz in [-24, -12, 12, 24]:
			parent.add_child(_make_box(Vector3(tx - 6.0, 0.9, dz), Vector3(2.2, 1.2, 5.0), desk_mat))
			airport_interior_points.append(Vector3(tx + 4.0, 0.4, dz))

	func _build_rural_airfield(parent: Node3D) -> void:
		var dirt_m := StandardMaterial3D.new(); dirt_m.albedo_color = Color(0.36, 0.25, 0.15)
		parent.add_child(_make_box(Vector3(-480, 0.04, 480), Vector3(220, 0.08, 28), dirt_m))

	func _build_military_base(parent: Node3D) -> void:
		var mil_m := StandardMaterial3D.new(); mil_m.albedo_color = Color(0.24, 0.28, 0.20)
		parent.add_child(_make_box(Vector3(520, 0.04, 520), Vector3(260, 0.08, 260), mil_m))
		parent.add_child(_make_box(Vector3(520, 3.0, 390), Vector3(260, 6.0, 1.5), mil_m))
		parent.add_child(_make_box(Vector3(390, 3.0, 445), Vector3(1.5, 6.0, 110), mil_m))
		parent.add_child(_make_box(Vector3(390, 3.0, 595), Vector3(1.5, 6.0, 110), mil_m))
		parent.add_child(_make_box(Vector3(560, 5.5, 560), Vector3(36, 11, 26), mil_m))

	func _make_box(pos: Vector3, sz: Vector3, mat: Material) -> StaticBody3D:
		var sb := StaticBody3D.new(); sb.position = pos
		var col := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = sz; col.shape = sh; sb.add_child(col)
		var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz; bm.material = mat; mi.mesh = bm; sb.add_child(mi)
		return sb
class VehicleFactory:
	static func spawn(parent: Node3D, vtype: String, pos: Vector3, has_ai: bool) -> Dictionary:
		var rb := RigidBody3D.new()
		rb.position = pos; rb.linear_damp = 0.45; rb.angular_damp = 3.2
		rb.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
		rb.center_of_mass = Vector3(0.0, -0.5, 0.0)
		parent.add_child(rb)

		var sz := Vector3(2.1, 0.85, 4.5)
		var col_c := Color(randf_range(0.2, 0.92), randf_range(0.2, 0.92), randf_range(0.2, 0.92))
		var max_spd := 30.0; var max_hp := 140.0; var is_air := false; var is_boat := false

		match vtype:
			"sport": sz = Vector3(2.05, 0.65, 4.4); max_spd = 46.0; rb.mass = 1250.0
			"suv": sz = Vector3(2.25, 1.05, 4.7); max_spd = 29.0; rb.mass = 1950.0; max_hp = 180.0
			"pickup": sz = Vector3(2.20, 0.95, 4.9); max_spd = 27.0; rb.mass = 1750.0; col_c = Color(0.45, 0.32, 0.20)
			"police": sz = Vector3(2.1, 0.85, 4.5); max_spd = 38.0; rb.mass = 1500.0; col_c = Color(0.1, 0.14, 0.32); max_hp = 170.0
			"swat_van": sz = Vector3(2.5, 1.7, 5.8); max_spd = 28.0; rb.mass = 3600.0; col_c = Color(0.08, 0.10, 0.14); max_hp = 380.0
			"gun_jeep": sz = Vector3(2.2, 0.95, 4.5); max_spd = 32.0; rb.mass = 2100.0; col_c = Color(0.22, 0.28, 0.18); max_hp = 260.0
			"tank": sz = Vector3(3.5, 1.4, 6.6); max_spd = 19.0; rb.mass = 12000.0; col_c = Color(0.20, 0.26, 0.16); max_hp = 950.0
			"boat": sz = Vector3(2.5, 0.8, 6.2); max_spd = 34.0; is_boat = true; rb.mass = 1100.0; col_c = Color(0.92, 0.92, 0.95)
			"biplane": sz = Vector3(2.0, 1.3, 5.8); max_spd = 54.0; is_air = true; rb.gravity_scale = 0.0; col_c = Color(0.90, 0.25, 0.15)
			"airliner": sz = Vector3(4.2, 3.8, 19.0); max_spd = 82.0; is_air = true; rb.gravity_scale = 0.0; col_c = Color(0.95, 0.96, 0.99); max_hp = 550.0
			"fighter_jet", "police_jet":
				sz = Vector3(2.8, 1.3, 9.2); max_spd = 105.0; is_air = true; rb.gravity_scale = 0.0; max_hp = 320.0
				col_c = Color(0.12, 0.16, 0.35) if vtype == "police_jet" else Color(0.32, 0.36, 0.42)
			"mil_heli", "police_heli":
				sz = Vector3(2.4, 1.8, 7.2); max_spd = 52.0; is_air = true; rb.gravity_scale = 0.0; max_hp = 300.0
				col_c = Color(0.10, 0.15, 0.35) if vtype == "police_heli" else Color(0.18, 0.24, 0.16)

		var col := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = sz; col.shape = sh; rb.add_child(col)
		var body_mat := StandardMaterial3D.new(); body_mat.albedo_color = col_c; body_mat.roughness = 0.32; body_mat.metallic = 0.35
		var glass_mat := StandardMaterial3D.new(); glass_mat.albedo_color = Color(0.15, 0.25, 0.35, 0.75); glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var wheel_mat := StandardMaterial3D.new(); wheel_mat.albedo_color = Color(0.08, 0.08, 0.09)

		var wheels: Array[MeshInstance3D] = []
		var rotor: MeshInstance3D = null

		if is_air:
			var fuse := MeshInstance3D.new(); var fm := CylinderMesh.new()
			fm.top_radius = sz.x * 0.42; fm.bottom_radius = sz.x * 0.45; fm.height = sz.z * 0.78; fm.material = body_mat
			fuse.mesh = fm; fuse.rotation_degrees.x = 90.0; rb.add_child(fuse)
			var nose := MeshInstance3D.new(); var nm := CylinderMesh.new()
			nm.top_radius = 0.04; nm.bottom_radius = sz.x * 0.42; nm.height = sz.z * 0.26; nm.material = body_mat
			nose.mesh = nm; nose.rotation_degrees.x = -90.0; nose.position = Vector3(0, 0, -sz.z * 0.50); rb.add_child(nose)
			if "heli" in vtype:
				_add_part(rb, BoxMesh.new(), Vector3(0.4, 0.4, sz.z * 0.75), Vector3(0, 0.2, sz.z * 0.55), body_mat)
				_add_part(rb, SphereMesh.new(), Vector3(sz.x * 0.85, sz.y * 0.75, 2.2), Vector3(0, 0.1, -1.6), glass_mat)
			else:
				var wing_span := sz.x * (4.8 if vtype == "airliner" else 3.8)
				_add_part(rb, BoxMesh.new(), Vector3(wing_span, 0.14, sz.z * 0.26), Vector3(0, 0.0, -0.2), body_mat)
				if vtype == "biplane": _add_part(rb, BoxMesh.new(), Vector3(wing_span, 0.14, sz.z * 0.26), Vector3(0, 1.15, -0.2), body_mat)
				_add_part(rb, BoxMesh.new(), Vector3(0.18, sz.y * 1.4, 1.8), Vector3(0, sz.y * 0.7, sz.z * 0.36), body_mat)
				if "jet" in vtype:
					_add_part(rb, SphereMesh.new(), Vector3(1.1, 0.85, 2.6), Vector3(0, 0.65, -1.5), glass_mat)
					var flame_m := StandardMaterial3D.new(); flame_m.albedo_color = Color(0.2, 0.6, 1.0); flame_m.emission_enabled = true; flame_m.emission = flame_m.albedo_color; flame_m.emission_energy_multiplier = 5.0
					_add_part(rb, CylinderMesh.new(), Vector3(0.7, 0.7, 0.6), Vector3(0, 0, sz.z * 0.42), flame_m)
			if vtype in ["mil_heli", "police_heli", "biplane"]:
				rotor = MeshInstance3D.new(); var rm := BoxMesh.new()
				rm.size = Vector3(8.8, 0.08, 0.35) if "heli" in vtype else Vector3(2.8, 0.22, 0.08)
				rm.material = wheel_mat; rotor.mesh = rm
				rotor.position = Vector3(0, sz.y * 0.65, 0) if "heli" in vtype else Vector3(0, 0.0, -sz.z * 0.56); rb.add_child(rotor)
		elif is_boat:
			_add_part(rb, BoxMesh.new(), sz, Vector3.ZERO, body_mat)
			var bow := MeshInstance3D.new(); var pm := PrismMesh.new(); pm.size = Vector3(sz.x, sz.y, 2.2); pm.material = body_mat
			bow.mesh = pm; bow.rotation_degrees.x = -90.0; bow.position = Vector3(0, 0, -sz.z * 0.5 - 1.0); rb.add_child(bow)
			_add_part(rb, BoxMesh.new(), Vector3(sz.x * 0.7, 0.9, 2.0), Vector3(0, 0.75, 0.4), glass_mat)
		else:
			_add_part(rb, BoxMesh.new(), sz, Vector3.ZERO, body_mat)
			if vtype != "tank":
				var cab_z := -0.3 if vtype == "pickup" else 0.1
				var cab_len := sz.z * (0.42 if vtype == "pickup" else 0.56)
				_add_part(rb, BoxMesh.new(), Vector3(sz.x * 0.86, 0.62, cab_len), Vector3(0, sz.y * 0.5 + 0.28, cab_z), glass_mat)
				_add_part(rb, BoxMesh.new(), Vector3(sz.x * 0.88, 0.08, cab_len * 0.96), Vector3(0, sz.y * 0.5 + 0.60, cab_z), body_mat)
				var head_m := StandardMaterial3D.new(); head_m.albedo_color = Color(1.0, 0.95, 0.8); head_m.emission_enabled = true; head_m.emission = head_m.albedo_color; head_m.emission_energy_multiplier = 3.0
				_add_part(rb, BoxMesh.new(), Vector3(0.35, 0.18, 0.08), Vector3(-sz.x * 0.34, 0.05, -sz.z * 0.5), head_m)
				_add_part(rb, BoxMesh.new(), Vector3(0.35, 0.18, 0.08), Vector3(sz.x * 0.34, 0.05, -sz.z * 0.5), head_m)
				for wx in [-sz.x * 0.48, sz.x * 0.48]:
					for wz in [-sz.z * 0.32, sz.z * 0.32]:
						var w_mi := MeshInstance3D.new(); var cm := CylinderMesh.new()
						cm.top_radius = 0.42; cm.bottom_radius = 0.42; cm.height = 0.30; cm.material = wheel_mat
						w_mi.mesh = cm; w_mi.rotation_degrees.z = 90.0; w_mi.position = Vector3(wx, -sz.y * 0.35, wz)
						rb.add_child(w_mi); wheels.append(w_mi)

			if vtype == "sport": _add_part(rb, BoxMesh.new(), Vector3(sz.x * 1.04, 0.08, 0.35), Vector3(0, sz.y * 0.5 + 0.32, sz.z * 0.44), body_mat)
			elif vtype == "suv":
				var spare := MeshInstance3D.new(); var spm := CylinderMesh.new()
				spm.top_radius = 0.44; spm.bottom_radius = 0.44; spm.height = 0.26; spm.material = wheel_mat
				spare.mesh = spm; spare.rotation_degrees.x = 90.0; spare.position = Vector3(0, 0.15, sz.z * 0.52); rb.add_child(spare)
			elif vtype == "pickup": _add_part(rb, BoxMesh.new(), Vector3(sz.x * 0.8, 0.12, 1.4), Vector3(0, sz.y * 0.5 + 0.68, -0.3), wheel_mat)
			elif vtype == "police":
				var siren_m := StandardMaterial3D.new(); siren_m.albedo_color = Color(0.1, 0.4, 1.0); siren_m.emission_enabled = true; siren_m.emission = siren_m.albedo_color; siren_m.emission_energy_multiplier = 4.0
				_add_part(rb, BoxMesh.new(), Vector3(0.9, 0.14, 0.22), Vector3(0, sz.y * 0.5 + 0.68, 0.1), siren_m)
			elif vtype in ["tank", "gun_jeep"]:
				_add_part(rb, BoxMesh.new(), Vector3(1.8, 0.75, 2.2) if vtype == "tank" else Vector3(0.7, 0.5, 0.7), Vector3(0, sz.y * 0.55, 0), body_mat)
				var barrel := MeshInstance3D.new(); var bm := CylinderMesh.new()
				bm.top_radius = 0.15 if vtype == "tank" else 0.08; bm.bottom_radius = bm.top_radius; bm.height = 3.6 if vtype == "tank" else 1.6; bm.material = wheel_mat
				barrel.mesh = bm; barrel.rotation_degrees.x = 90.0; barrel.position = Vector3(0, sz.y * 0.65, -2.0 if vtype == "tank" else -1.0); rb.add_child(barrel)

		return {"node": rb, "type": vtype, "hp": max_hp, "max_hp": max_hp, "max_spd": max_spd, "is_air": is_air, "is_boat": is_boat, "has_ai": has_ai, "wheels": wheels, "rotor": rotor, "fire_cd": 0.0}

	static func _add_part(parent: Node3D, mesh: Mesh, sz: Vector3, pos: Vector3, mat: Material) -> void:
		var mi := MeshInstance3D.new()
		if mesh is BoxMesh: mesh.size = sz
		elif mesh is SphereMesh: mesh.radius = sz.x * 0.5; mesh.height = sz.y
		elif mesh is CylinderMesh: mesh.top_radius = sz.x * 0.5; mesh.bottom_radius = sz.x * 0.5; mesh.height = sz.z
		mesh.material = mat; mi.mesh = mesh; mi.position = pos; parent.add_child(mi)
class PlayerController extends CharacterBody3D:
	var body_mesh: MeshInstance3D
	var glasses_mesh: MeshInstance3D
	var backpack_mesh: MeshInstance3D
	var weapon_mesh: MeshInstance3D
	var muzzle_point: Node3D
	var parachute_mesh: MeshInstance3D
	var cam_pivot: Node3D
	var spring_arm: SpringArm3D
	var camera: Camera3D
	var cam_distance: float = 5.5

	var hp: float = 100.0
	var armor: float = 0.0	
	var regen_delay: float = 0.0
	var is_parachuting: bool = false
	var is_aiming: bool = false

	var current_class: int = 0
	var class_indices := PackedInt32Array([0, 0, 0, 0, 0])

	var fire_cd: float = 0.0
	var reload_timer: float = 0.0
	var grenades: int = 5
	var current_vehicle: Dictionary = {}

	signal request_shoot(origin: Vector3, target_pos: Vector3, weapon: Dictionary, from_vehicle: bool)
	signal request_grenade(origin: Vector3, dir: Vector3)
	signal request_interact()

	func setup() -> void:
		position = Vector3(0.0, 1.5, 0.0)
		var col := CollisionShape3D.new(); col.name = "Col"
		var cap := CapsuleShape3D.new(); cap.radius = 0.38; cap.height = 1.75
		col.shape = cap; col.position.y = 0.88; add_child(col)

		body_mesh = MeshInstance3D.new(); var bm := CapsuleMesh.new(); bm.radius = 0.34; bm.height = 1.25
		var mat := StandardMaterial3D.new(); mat.albedo_color = GameData.suit_colors[GameData.current_suit_idx]
		bm.material = mat; body_mesh.mesh = bm; body_mesh.position.y = 0.65; add_child(body_mesh)

		var head := MeshInstance3D.new(); var hm := SphereMesh.new(); hm.radius = 0.25; hm.height = 0.50
		var hmat := StandardMaterial3D.new(); hmat.albedo_color = Color(0.95, 0.84, 0.76)
		hm.material = hmat; head.mesh = hm; head.position.y = 1.48; add_child(head)

		glasses_mesh = MeshInstance3D.new(); var gm := BoxMesh.new(); gm.size = Vector3(0.40, 0.09, 0.16)
		var gmat := StandardMaterial3D.new(); gmat.albedo_color = Color(0.05, 0.06, 0.08)
		gm.material = gmat; glasses_mesh.mesh = gm; glasses_mesh.position = Vector3(0, 1.50, -0.20)
		glasses_mesh.visible = GameData.has_glasses; add_child(glasses_mesh)

		backpack_mesh = MeshInstance3D.new(); var bpm := BoxMesh.new(); bpm.size = Vector3(0.44, 0.62, 0.24)
		var bpmat := StandardMaterial3D.new(); bpmat.albedo_color = Color(0.20, 0.22, 0.25)
		bpm.material = bpmat; backpack_mesh.mesh = bpm; backpack_mesh.position = Vector3(0, 0.85, 0.28)
		backpack_mesh.visible = GameData.has_backpack; add_child(backpack_mesh)

		weapon_mesh = MeshInstance3D.new(); weapon_mesh.position = Vector3(0.35, 1.05, -0.35); add_child(weapon_mesh)
		muzzle_point = Node3D.new(); weapon_mesh.add_child(muzzle_point); update_weapon_visuals()

		parachute_mesh = MeshInstance3D.new(); var pm := SphereMesh.new(); pm.radius = 2.5; pm.height = 1.4
		var pmat := StandardMaterial3D.new(); pmat.albedo_color = Color(1.0, 0.45, 0.1)
		pm.material = pmat; parachute_mesh.mesh = pm; parachute_mesh.position = Vector3(0, 3.2, 0)
		parachute_mesh.visible = false; add_child(parachute_mesh)

		cam_pivot = Node3D.new(); cam_pivot.position = Vector3(0.45, 1.60, 0.0); add_child(cam_pivot)
		spring_arm = SpringArm3D.new(); spring_arm.spring_length = cam_distance; cam_pivot.add_child(spring_arm)
		camera = Camera3D.new(); camera.current = true; spring_arm.add_child(camera)

	func get_current_weapon() -> Dictionary:
		return GameData.arsenal[current_class][class_indices[current_class]]

	func update_weapon_visuals() -> void:
		var w: Dictionary = get_current_weapon()
		var bm := BoxMesh.new(); bm.size = w["size"]
		var mat := StandardMaterial3D.new(); mat.albedo_color = w["col"]
		bm.material = mat; weapon_mesh.mesh = bm; muzzle_point.position = Vector3(0, 0, -w["size"].z * 0.55)

	func handle_input(event: InputEvent, map_open: bool) -> void:
		if GameData.state != GameData.GameState.PLAYING: return
		if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			var w: Dictionary = get_current_weapon()
			var sens: float = 0.0008 if (is_aiming and bool(w["scope"])) else (0.0014 if is_aiming else 0.0028)
			cam_pivot.rotation.y -= event.relative.x * sens
			cam_pivot.rotation.x = clamp(cam_pivot.rotation.x - event.relative.y * sens, deg_to_rad(-65), deg_to_rad(55))
			cam_pivot.rotation.z = 0.0
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not map_open: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				else: try_fire()
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				is_aiming = event.pressed; camera.fov = float(get_current_weapon()["zoom"]) if is_aiming else 75.0
			elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
				if is_aiming and bool(get_current_weapon()["scope"]): camera.fov = max(8.0, camera.fov - 4.0)
				else: cam_distance = max(2.5, cam_distance - 0.6); spring_arm.spring_length = cam_distance
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				if is_aiming and bool(get_current_weapon()["scope"]): camera.fov = min(45.0, camera.fov + 4.0)
				else: cam_distance = min(16.0, cam_distance + 0.6); spring_arm.spring_length = cam_distance
		if event is InputEventKey and event.pressed and not event.echo:
			var kc: int = event.keycode
			if kc >= KEY_1 and kc <= KEY_5:
				var cls := kc - KEY_1
				if current_class == cls: class_indices[cls] = (class_indices[cls] + 1) % 5
				else: current_class = cls
				reload_timer = 0.0; update_weapon_visuals()
			elif kc == GameData.keybinds["reload"]: start_reload()
			elif kc == GameData.keybinds["interact"]: request_interact.emit()
			elif kc == GameData.keybinds["grenade"] and current_vehicle.is_empty() and grenades > 0:
				grenades -= 1; rotation.y = cam_pivot.rotation.y
				request_grenade.emit(muzzle_point.global_position, (-camera.global_transform.basis.z + Vector3.UP * 0.3).normalized())

	func step_physics(delta: float, mud_zones: Array[Rect2]) -> void:
		if fire_cd > 0.0: fire_cd -= delta
		if reload_timer > 0.0:
			reload_timer -= delta
			if reload_timer <= 0.0:
				var w: Dictionary = get_current_weapon(); var need: int = min(int(w["max_mag"]) - int(w["mag"]), int(w["ammo"]))
				w["mag"] = int(w["mag"]) + need; w["ammo"] = int(w["ammo"]) - need
		if regen_delay > 0.0: regen_delay -= delta
		elif hp < 100.0: hp = min(100.0, hp + 5.0 * delta)
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			if bool(get_current_weapon()["auto"]): try_fire()

		if not current_vehicle.is_empty():
			var rb: RigidBody3D = current_vehicle["node"]
			if is_instance_valid(rb):
				global_position = rb.global_position; cam_pivot.global_position = rb.global_position + Vector3(0, 2.3, 0); cam_pivot.rotation.z = 0.0
			return

		if not is_on_floor():
			if is_parachuting: velocity.y = max(-4.2, velocity.y - 4.0 * delta)
			else:
				velocity.y -= 22.0 * delta
				if Input.is_key_pressed(GameData.keybinds["jump"]) and global_position.y > 12.0: is_parachuting = true; parachute_mesh.visible = true
		else:
			if is_parachuting: is_parachuting = false; parachute_mesh.visible = false
			if Input.is_key_pressed(GameData.keybinds["jump"]): velocity.y = 8.4

		var inp := Vector2.ZERO
		if Input.is_key_pressed(GameData.keybinds["forward"]): inp.y -= 1.0
		if Input.is_key_pressed(GameData.keybinds["backward"]): inp.y += 1.0
		if Input.is_key_pressed(GameData.keybinds["left"]): inp.x -= 1.0
		if Input.is_key_pressed(GameData.keybinds["right"]): inp.x += 1.0
		inp = inp.normalized()

		var cam_yaw := cam_pivot.rotation.y
		var dir := (Basis(Vector3.UP, cam_yaw) * Vector3(inp.x, 0, inp.y)).normalized()
		var spd := 10.5 if Input.is_key_pressed(GameData.keybinds["sprint"]) else 6.0
		for mz in mud_zones:
			if mz.has_point(Vector2(global_position.x, global_position.z)): spd *= 0.45; break

		velocity.x = lerp(velocity.x, dir.x * spd, 12.0 * delta)
		velocity.z = lerp(velocity.z, dir.z * spd, 12.0 * delta)
		if is_aiming or fire_cd > 0.0: rotation.y = lerp_angle(rotation.y, cam_yaw, 20.0 * delta)
		elif dir.length() > 0.1: rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 12.0 * delta)

		move_and_slide()
		cam_pivot.global_position = global_position + Vector3(0, 1.6, 0) + Basis(Vector3.UP, cam_yaw) * Vector3(0.45, 0, 0)

	func start_reload() -> void:
		var w: Dictionary = get_current_weapon()
		if reload_timer <= 0.0 and int(w["mag"]) < int(w["max_mag"]) and int(w["ammo"]) > 0: reload_timer = float(w["reload"])

	func try_fire() -> void:
		if fire_cd > 0.0 or reload_timer > 0.0: return
		var w: Dictionary = get_current_weapon()
		if not current_vehicle.is_empty() and not bool(w["driveby"]): return
		if int(w["mag"]) <= 0: start_reload(); return
		if current_vehicle.is_empty(): rotation.y = cam_pivot.rotation.y
		w["mag"] = int(w["mag"]) - 1; fire_cd = float(w["rate"])
		var sc := get_viewport().get_visible_rect().size * 0.5
		var r_from := camera.project_ray_origin(sc); var r_to := r_from + camera.project_ray_normal(sc) * 240.0
		var q := PhysicsRayQueryParameters3D.create(r_from, r_to); q.exclude = [self]
		if not current_vehicle.is_empty(): q.exclude.append(current_vehicle["node"])
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		var t_pos: Vector3 = hit["position"] if not hit.is_empty() else r_to
		var orig: Vector3 = muzzle_point.global_position if current_vehicle.is_empty() else (cam_pivot.global_position + camera.global_transform.basis.x * 0.8)
		request_shoot.emit(orig, t_pos, w, not current_vehicle.is_empty())

	func exit_vehicle_cleanly(rb: RigidBody3D) -> void:
		visible = true; get_node("Col").disabled = false
		global_position = rb.global_position + rb.global_transform.basis.x * 2.8 + Vector3.UP * 1.2
		cam_pivot.rotation.z = 0.0; cam_pivot.rotation.x = 0.0
		if bool(current_vehicle["is_air"]) and global_position.y > 14.0: is_parachuting = true; parachute_mesh.visible = true
		current_vehicle = {}
class NPCManager extends Node:
	var npcs: Array[Dictionary] = []
	var loot_items: Array[Dictionary] = []

	func spawn_initial_population(parent: Node3D, world: WorldBuilder) -> void:
		for i in range(32):
			var sp: Vector3 = world.sidewalk_points[i % world.sidewalk_points.size()] + Vector3(randf_range(-4, 4), 0.2, randf_range(-4, 4))
			var armed := "bat" if i % 6 == 0 else ("pistol" if i % 9 == 0 else "none")
			spawn_npc(parent, "civilian", sp, armed)
		for pt in world.airport_interior_points:
			spawn_npc(parent, "civilian", pt + Vector3(randf_range(-2, 2), 0.2, randf_range(-2, 2)), "none")
			if randf() < 0.45: spawn_npc(parent, "guard", pt + Vector3(-5.0, 0.2, 0.0), "pistol")
		for i in range(10):
			spawn_npc(parent, "villager", Vector3(randf_range(-100, 100), 0.4, randf_range(455, 535)), "bat" if i % 3 == 0 else "none")
		for i in range(12):
			spawn_npc(parent, "military", Vector3(randf_range(420, 620), 0.4, randf_range(420, 620)), "rifle")

	func spawn_npc(parent: Node3D, role: String, pos: Vector3, weapon: String = "none") -> Dictionary:
		var body := CharacterBody3D.new(); body.position = pos; parent.add_child(body)
		var col := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.36; cap.height = 1.7
		col.shape = cap; col.position.y = 0.85; body.add_child(col)
		var mesh := MeshInstance3D.new(); var cm := CapsuleMesh.new(); cm.radius = 0.32; cm.height = 1.2
		var mat := StandardMaterial3D.new(); var hp := 85.0; var armor := 0.0
		match role:
			"civilian": mat.albedo_color = Color(randf_range(0.2, 0.9), randf_range(0.2, 0.9), randf_range(0.2, 0.9))
			"villager": mat.albedo_color = Color(0.46, 0.34, 0.20)
			"guard": mat.albedo_color = Color(0.16, 0.22, 0.32); hp = 110.0
			"police": mat.albedo_color = Color(0.10, 0.18, 0.48); hp = 120.0; weapon = "pistol"
			"swat": mat.albedo_color = Color(0.08, 0.10, 0.14); hp = 180.0; armor = 80.0; weapon = "carbine"
			"military": mat.albedo_color = Color(0.22, 0.32, 0.18); hp = 170.0; armor = 70.0; weapon = "rifle"
		cm.material = mat; mesh.mesh = cm; mesh.position.y = 0.62; body.add_child(mesh)

		var head := MeshInstance3D.new(); var hm := SphereMesh.new(); hm.radius = 0.23; hm.height = 0.46
		var hmat := StandardMaterial3D.new(); hmat.albedo_color = Color(0.92, 0.80, 0.72)
		hm.material = hmat; head.mesh = hm; head.position.y = 1.42; body.add_child(head)

		if weapon != "none":
			var w_mi := MeshInstance3D.new(); var bm := BoxMesh.new()
			bm.size = Vector3(0.08, 0.75, 0.08) if weapon == "bat" else Vector3(0.07, 0.12, 0.35)
			var wm := StandardMaterial3D.new(); wm.albedo_color = Color(0.55, 0.35, 0.15) if weapon == "bat" else Color(0.15, 0.15, 0.18)
			bm.material = wm; w_mi.mesh = bm; w_mi.position = Vector3(0.35, 1.0, -0.25); body.add_child(w_mi)

		var allegiance := "neutral"
		if role in ["police", "swat", "military", "guard"]: allegiance = "law"
		elif weapon != "none": allegiance = "ally" if randf() < 0.45 else "law"

		var d := {"node": body, "role": role, "hp": hp, "armor": armor, "weapon": weapon, "allegiance": allegiance, "target_pos": pos, "timer": randf_range(1.0, 4.0), "shoot_cd": 0.0, "dead": false, "knockback": Vector3.ZERO}
		npcs.append(d); return d

	func update_all(delta: float, parent: Node3D, player: PlayerController, vehicles: Array[Dictionary], world: WorldBuilder, main_game: Node) -> void:
		if GameData.wanted_level > 0:
			GameData.wanted_timer -= delta
			if GameData.wanted_timer <= 0.0: GameData.wanted_level = max(0, GameData.wanted_level - 1); GameData.wanted_timer = 20.0
			var cops := 0
			for n in npcs:
				if not bool(n["dead"]) and str(n["role"]) in ["police", "swat", "military"]: cops += 1
			if cops < GameData.wanted_level * 2:
				var ang := randf() * TAU; var sp := player.global_position + Vector3(cos(ang) * 48.0, 1.0, sin(ang) * 48.0)
				spawn_npc(parent, "police" if GameData.wanted_level <= 2 else ("swat" if GameData.wanted_level == 3 else "military"), sp)

		for n in npcs:
			var body: CharacterBody3D = n["node"]
			if not is_instance_valid(body): continue
			if bool(n["dead"]):
				var kb: Vector3 = n["knockback"]
				if kb.length() > 0.2:
					body.velocity = kb; n["knockback"].y -= 22.0 * delta; body.move_and_slide()
					if body.is_on_floor(): n["knockback"] = Vector3.ZERO
				continue
			if not body.is_on_floor(): body.velocity.y -= 20.0 * delta

			for v in vehicles:
				var rb: RigidBody3D = v["node"]
				if is_instance_valid(rb) and rb.linear_velocity.length() > 6.5 and body.global_position.distance_to(rb.global_position) < 2.8:
					kill_npc(parent, n, (body.global_position - rb.global_position).normalized() * rb.linear_velocity.length() * 1.4 + Vector3.UP * 6.5, main_game); break
			if bool(n["dead"]): continue

			var dist_p: float = body.global_position.distance_to(player.global_position)
			if GameData.wanted_level > 0 and str(n["allegiance"]) == "ally" and dist_p < 60.0:
				var enemy: Dictionary = _find_nearest_law(body.global_position)
				if not enemy.is_empty():
					_engage(body, n, enemy["node"].global_position, delta, func(): damage_npc(parent, enemy, 25.0, Vector3.ZERO, main_game))
					body.move_and_slide(); continue
			elif GameData.wanted_level > 0 and str(n["allegiance"]) == "law" and dist_p < 65.0:
				_engage(body, n, player.global_position, delta, func(): main_game.damage_player(7.0 if str(n["role"]) in ["swat", "military"] else 4.5))
				body.move_and_slide(); continue

			n["timer"] = float(n["timer"]) - delta
			if float(n["timer"]) <= 0.0:
				n["timer"] = randf_range(3.0, 6.5)
				if world.crosswalks.size() > 0 and randf() < 0.35 and body.global_position.length() < 300.0: n["target_pos"] = world.crosswalks[randi() % world.crosswalks.size()]
				else: n["target_pos"] = body.global_position + Vector3(randf_range(-16, 16), 0, randf_range(-16, 16))
			var to_t: Vector3 = n["target_pos"] - body.global_position; to_t.y = 0
			if to_t.length() > 1.0:
				var d := to_t.normalized(); body.velocity.x = d.x * 2.5; body.velocity.z = d.z * 2.5; body.rotation.y = atan2(-d.x, -d.z)
			else: body.velocity.x = 0.0; body.velocity.z = 0.0
			body.move_and_slide()

		for i in range(loot_items.size() - 1, -1, -1):
			var lt: Dictionary = loot_items[i]; var mi: MeshInstance3D = lt["node"]; mi.rotate_y(2.5 * delta)
			if mi.global_position.distance_to(player.global_position) < 2.2:
				match str(lt["kind"]):
					"money": GameData.money += int(lt["val"])
					"medkit": player.hp = min(100.0, player.hp + 40.0)
					"armor": player.armor = min(100.0, player.armor + 50.0)
					"ammo": var w: Dictionary = player.get_current_weapon(); w["ammo"] = int(w["ammo"]) + int(w["max_mag"]) * 2
				mi.queue_free(); loot_items.remove_at(i)

	func _engage(body: CharacterBody3D, n: Dictionary, target: Vector3, delta: float, on_hit: Callable) -> void:
		var to_t := target - body.global_position; to_t.y = 0; var dist := to_t.length(); var reach := 2.2 if str(n["weapon"]) == "bat" else 18.0
		if dist > reach:
			var d := to_t.normalized(); body.velocity.x = d.x * 5.4; body.velocity.z = d.z * 5.4; body.rotation.y = atan2(-d.x, -d.z)
		else:
			body.velocity.x = 0.0; body.velocity.z = 0.0; n["shoot_cd"] = float(n["shoot_cd"]) - delta
			if float(n["shoot_cd"]) <= 0.0:
				n["shoot_cd"] = 0.85 if str(n["weapon"]) == "bat" else 1.2
				if randf() < 0.45: on_hit.call()

	func _find_nearest_law(from_pos: Vector3) -> Dictionary:
		var best: Dictionary = {}; var best_d := 45.0
		for n in npcs:
			if not bool(n["dead"]) and str(n["allegiance"]) == "law":
				var d: float = n["node"].global_position.distance_to(from_pos)
				if d < best_d: best_d = d; best = n
		return best

	func damage_npc(parent: Node3D, n: Dictionary, dmg: float, knock: Vector3, main_game: Node) -> void:
		if bool(n["dead"]): return
		var arm: float = float(n["armor"])
		if arm > 0.0: var a: float = min(arm, dmg * 0.75); n["armor"] = arm - a; dmg -= a
		n["hp"] = float(n["hp"]) - dmg
		if float(n["hp"]) <= 0.0: kill_npc(parent, n, knock, main_game)

	func kill_npc(parent: Node3D, n: Dictionary, knock: Vector3, main_game: Node) -> void:
		n["dead"] = true; n["knockback"] = knock; n["node"].rotation_degrees.x = 90.0; n["node"].position.y += 0.3
		if str(n["allegiance"]) == "law":
			GameData.wanted_level = clamp(GameData.wanted_level + 1, 1, 5); GameData.wanted_timer = 22.0
			main_game.advance_quest("kill_cops", 1)
		var kinds := ["money", "medkit", "armor", "ammo"]; var k: String = kinds[randi() % kinds.size()]
		var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.45, 0.25, 0.45)
		var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.1, 0.9, 0.2) if k == "money" else (Color(0.9, 0.15, 0.15) if k == "medkit" else (Color(0.2, 0.6, 1.0) if k == "armor" else Color(0.9, 0.75, 0.1)))
		mat.emission_enabled = true; mat.emission = mat.albedo_color; mat.emission_energy_multiplier = 2.0
		bm.material = mat; mi.mesh = bm; mi.position = n["node"].global_position + Vector3(0, 0.35, 0); parent.add_child(mi)
		loot_items.append({"node": mi, "kind": k, "val": randi_range(40, 150)})
var world: WorldBuilder
var player: PlayerController
var npc_mgr: NPCManager
var vehicles: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []

var env: Environment
var sun: DirectionalLight3D
var rain_particles: GPUParticles3D
var radio_station: int = 0
var last_wanted_spawn_star: int = 0

var ui_layer: CanvasLayer
var menu_panel: PanelContainer
var rebind_panel: PanelContainer
var waiting_rebind_action: String = ""
var hud_label: Label
var quest_label: Label
var scope_overlay: Control
var map_panel: ColorRect
var map_canvas: Control


func _ready() -> void:
	_setup_env()
	world = WorldBuilder.new(); add_child(world); world.build_all(self)
	player = PlayerController.new(); add_child(player); player.setup()
	player.request_shoot.connect(_on_player_shoot)
	player.request_grenade.connect(_on_player_grenade)
	player.request_interact.connect(_on_player_interact)
	_spawn_all_vehicles()
	npc_mgr = NPCManager.new(); add_child(npc_mgr); npc_mgr.spawn_initial_population(self, world)
	_pick_new_quest()
	_build_ui()


func _setup_env() -> void:
	var we := WorldEnvironment.new(); env = Environment.new()
	var sky := Sky.new(); sky.sky_material = ProceduralSkyMaterial.new()
	env.background_mode = Environment.BG_SKY; env.sky = sky; env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true; env.fog_enabled = true; env.fog_density = 0.0014
	we.environment = env; add_child(we)

	sun = DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 35, 0); sun.light_energy = 1.6; sun.shadow_enabled = true; add_child(sun)
	rain_particles = GPUParticles3D.new(); rain_particles.amount = 3000; rain_particles.lifetime = 1.0; rain_particles.emitting = false
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(36, 1, 36); pm.direction = Vector3(0.1, -1, 0); pm.initial_velocity_min = 28.0; pm.initial_velocity_max = 35.0
	rain_particles.process_material = pm; var dm := BoxMesh.new(); dm.size = Vector3(0.02, 0.6, 0.02); rain_particles.draw_pass_1 = dm; add_child(rain_particles)


func _spawn_all_vehicles() -> void:
	var types := ["sedan", "sport", "suv", "pickup"]
	for i in range(18):
		var p := Vector3(randf_range(-190, 140), 1.0, randf_range(-190, 190))
		vehicles.append(VehicleFactory.spawn(self, types[i % types.size()], p, i < 12))
	for i in range(4):
		vehicles.append(VehicleFactory.spawn(self, "pickup", Vector3(randf_range(-120, 120), 1.0, 480), true))
	vehicles.append(VehicleFactory.spawn(self, "boat", Vector3(255, 0.2, -60), false))
	vehicles.append(VehicleFactory.spawn(self, "boat", Vector3(265, 0.2, 80), false))
	vehicles.append(VehicleFactory.spawn(self, "airliner", Vector3(-580, 2.5, -120), false))
	vehicles.append(VehicleFactory.spawn(self, "airliner", Vector3(-580, 2.5, 90), false))
	vehicles.append(VehicleFactory.spawn(self, "biplane", Vector3(-520, 1.5, 480), false))
	vehicles.append(VehicleFactory.spawn(self, "biplane", Vector3(-430, 1.5, 480), false))
	vehicles.append(VehicleFactory.spawn(self, "tank", Vector3(440, 1.5, 450), false))
	vehicles.append(VehicleFactory.spawn(self, "gun_jeep", Vector3(440, 1.3, 490), false))
	vehicles.append(VehicleFactory.spawn(self, "mil_heli", Vector3(500, 1.8, 460), false))
	vehicles.append(VehicleFactory.spawn(self, "fighter_jet", Vector3(500, 1.8, 560), false))


func _input(event: InputEvent) -> void:
	if waiting_rebind_action != "" and event is InputEventKey and event.pressed:
		GameData.keybinds[waiting_rebind_action] = event.keycode
		waiting_rebind_action = ""; _rebuild_rebind_ui(); return
	if GameData.state != GameData.GameState.PLAYING: return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.keycode
		if kc == KEY_ESCAPE:
			map_panel.visible = false; GameData.state = GameData.GameState.MENU; menu_panel.visible = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; return
		elif kc == GameData.keybinds["map"]:
			map_panel.visible = !map_panel.visible
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if map_panel.visible else Input.MOUSE_MODE_CAPTURED
		elif kc == GameData.keybinds["radio"] and not player.current_vehicle.is_empty():
			radio_station = (radio_station + 1) % 4
		elif kc == GameData.keybinds["day_night"]:
			GameData.is_night = !GameData.is_night; _apply_weather_and_time()
		elif kc == GameData.keybinds["weather"]:
			GameData.weather_mode = (GameData.weather_mode + 1) % 3; _apply_weather_and_time()
	player.handle_input(event, map_panel.visible)


func _physics_process(delta: float) -> void:
	if GameData.state != GameData.GameState.PLAYING: return
	if player.global_position.x > 390.0 and player.global_position.z > 390.0:
		GameData.wanted_level = max(GameData.wanted_level, 4); GameData.wanted_timer = 22.0
		advance_quest("mil_base", 1)
	_check_wanted_vehicle_escalation()
	player.step_physics(delta, world.mud_zones)
	_process_vehicles(delta)
	_process_projectiles(delta)
	npc_mgr.update_all(delta, self, player, vehicles, world, self)
	_update_hud()
	if map_panel.visible: map_canvas.queue_redraw()


func _process_vehicles(delta: float) -> void:
	for i in range(vehicles.size() - 1, -1, -1):
		var v: Dictionary = vehicles[i]; var rb: RigidBody3D = v["node"]
		if not is_instance_valid(rb): vehicles.remove_at(i); continue
		if float(v["fire_cd"]) > 0.0: v["fire_cd"] = float(v["fire_cd"]) - delta
		if v["rotor"] != null: v["rotor"].rotate_y(25.0 * delta)
		for w_mi in v["wheels"]: w_mi.rotate_x(-rb.linear_velocity.length() * delta * 2.0)

		var is_driven := (player.current_vehicle == v)
		var throttle := 0.0; var steer := 0.0; var pitch := 0.0; var fwd := -rb.global_transform.basis.z
		if is_driven:
			if Input.is_key_pressed(GameData.keybinds["forward"]): throttle += 1.0
			if Input.is_key_pressed(GameData.keybinds["backward"]): throttle -= 1.0
			if Input.is_key_pressed(GameData.keybinds["left"]): steer += 1.0
			if Input.is_key_pressed(GameData.keybinds["right"]): steer -= 1.0
			if Input.is_key_pressed(GameData.keybinds["jump"]): pitch += 1.0
			if Input.is_key_pressed(GameData.keybinds["sprint"]): pitch -= 1.0

			if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and float(v["fire_cd"]) <= 0.0:
				var vt: String = v["type"]
				if vt == "tank":
					v["fire_cd"] = 1.6; _spawn_projectile(rb.global_position + Vector3(0, 2.2, 0) + fwd * 4.0, fwd * 110.0, 380.0, true, 14.0)
				elif vt in ["gun_jeep", "mil_heli", "police_heli", "fighter_jet", "police_jet"]:
					v["fire_cd"] = 0.10; _spawn_projectile(rb.global_position + Vector3(0, 1.5, 0) + fwd * 4.5, fwd * 150.0, 55.0, "jet" in vt, 6.0)
		elif bool(v["has_ai"]):
			throttle = 0.55
			if str(v["type"]) in ["police", "swat_van", "gun_jeep", "tank", "police_heli", "police_jet"] and GameData.wanted_level > 0:
				var to_p := (player.global_position - rb.global_position).normalized()
				steer = clamp(fwd.cross(to_p).y * 2.5, -1.0, 1.0); throttle = 0.85

		if bool(v["is_air"]):
			var spd: float = float(v["max_spd"])
			if "heli" in str(v["type"]): rb.linear_velocity = fwd * throttle * spd * 0.75 + Vector3.UP * pitch * 18.0; rb.angular_velocity.y = steer * 1.8
			else:
				var cur_s: float = clamp(rb.linear_velocity.length() + throttle * 30.0 * delta, 14.0 if is_driven else 35.0, spd)
				rb.linear_velocity = fwd * cur_s + Vector3.UP * pitch * 24.0; rb.angular_velocity.y = steer * 1.5
		elif bool(v["is_boat"]):
			if rb.global_position.y < 0.2: rb.apply_central_force(Vector3.UP * (0.2 - rb.global_position.y) * rb.mass * 38.0)
			rb.apply_central_force(fwd * throttle * rb.mass * 26.0); rb.angular_velocity.y = steer * 2.1
		else:
			# Боковое сцепление шин (управляемый занос без кувырков)
			var right_v := rb.global_transform.basis.x
			rb.apply_central_force(-right_v * rb.linear_velocity.dot(right_v) * rb.mass * 4.2)
			rb.rotation.z = lerp(rb.rotation.z, 0.0, 4.0 * delta)
			var mud_mult := 1.0
			for mz in world.mud_zones:
				if mz.has_point(Vector2(rb.global_position.x, rb.global_position.z)): mud_mult = 0.42; break
			if rb.linear_velocity.length() < float(v["max_spd"]) * mud_mult: rb.apply_central_force(fwd * throttle * rb.mass * 28.0 * mud_mult)
			if rb.linear_velocity.length() > 1.2:
				var rev := -1.0 if throttle < 0.0 else 1.0; rb.angular_velocity.y = steer * 2.2 * rev
func _pick_new_quest() -> void:
	if GameData.quest_pool.is_empty():
		return
	var q: Dictionary = GameData.quest_pool[randi() % GameData.quest_pool.size()].duplicate()
	q["progress"] = 0
	GameData.current_quest = q


func _advance_quest(qid: String, amount: int = 1) -> void:
	if GameData.current_quest.is_empty() or GameData.current_quest["id"] != qid:
		return
	GameData.current_quest["progress"] += amount
	if GameData.current_quest["progress"] >= GameData.current_quest["target"]:
		GameData.money += GameData.current_quest["reward"]
		_pick_new_quest()
