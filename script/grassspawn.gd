extends Node2D

@export var grass_scene: PackedScene
@export var grass_count: int = 6
@export var min_distance: float = 200.0  # 草之间的最小距离
@export var grass_dropped_scene: PackedScene
@export var base_respawn_delay: float = 4.0  # 基础重生延迟时间

# 生成范围（基于1920x1080屏幕）
var spawn_min: Vector2 = Vector2(30, 110)
var spawn_max: Vector2 = Vector2(1400, 650)  # 调整Y坐标到屏幕内

var grass_positions: Array[Vector2] = []
var active_grass: Array[Node] = []

# 开发者口令相关
var developer_code_sequence = [KEY_UP, KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN]
var current_code_index = 0

func _ready() -> void:
	spawn_initial_grass()
	
	# 监听种植草升级信号
	var upgrade_system = get_node_or_null("upgrade_system")
	if upgrade_system and upgrade_system.has_signal("plant_grass_upgraded"):
		upgrade_system.plant_grass_upgraded.connect(_on_plant_grass_upgraded)
	else:
		# 如果找不到，尝试直接从根节点查找
		upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
		if upgrade_system and upgrade_system.has_signal("plant_grass_upgraded"):
			upgrade_system.plant_grass_upgraded.connect(_on_plant_grass_upgraded)

func _input(event: InputEvent) -> void:
	# 检测开发者口令
	if event is InputEventKey and event.pressed:
		var key = event.keycode
		
		# 检查当前按键是否正确
		if key == developer_code_sequence[current_code_index]:
			current_code_index += 1
			
			# 检查是否完成了整个序列
			if current_code_index >= developer_code_sequence.size():
				# 执行开发者口令效果
				on_developer_code_activated()
				# 重置序列
				current_code_index = 0
		else:
			# 按键错误，重置序列
			current_code_index = 0

func on_developer_code_activated() -> void:
	# 开发者口令激活，获得99999金币
	var save_node = get_node_or_null("save")
	if not save_node:
		save_node = get_node_or_null("/root/Grassland/save")
	
	if save_node:
		# 添加99999金币
		if save_node.has_method("add_money"):
			save_node.add_money(99999)
		else:
			# 备用方案：直接修改money变量
			save_node.money += 99999
			# 手动更新标签
			if save_node.has_method("update_money_label"):
				save_node.update_money_label()
	

func _on_plant_grass_upgraded() -> void:
	# 生成新草
	spawn_grass()

func get_current_respawn_delay() -> float:
	# 获取当前的重生延迟时间
	var delay = base_respawn_delay
	
	# 检查是否购买了重生时间升级
	var upgrade_system = get_node_or_null("upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		# 检查骨粉升级（缩短到2秒）
		if upgrade_system.is_upgrade_purchased(3):  # BONEMEAL
			delay = 2.0
		# 检查金坷垃升级（缩短到1秒）
		if upgrade_system.is_upgrade_purchased(4):  # JINKELA
			delay = 1.0
		# 检查祝尼魔升级（缩短到0.5秒）
		if upgrade_system.is_upgrade_purchased(5):  # JUNIMOS
			delay = 0.5
	else:
		# 如果找不到，尝试直接从根节点查找
		upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
		if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
			# 检查骨粉升级（缩短到2秒）
			if upgrade_system.is_upgrade_purchased(3):  # BONEMEAL
				delay = 2.0
			# 检查金坷垃升级（缩短到1秒）
			if upgrade_system.is_upgrade_purchased(4):  # JINKELA
				delay = 1.0
			# 检查祝尼魔升级（缩短到0.5秒）
			if upgrade_system.is_upgrade_purchased(5):  # JUNIMOS
				delay = 0.5
	
	return delay

func spawn_initial_grass() -> void:
	# 获取基础草数量
	var base_count = grass_count
	# 获取购买的种植草升级数量
	var plant_upgrade_count = get_plant_grass_upgrade_count()
	# 计算总草数量
	var total_count = base_count + plant_upgrade_count
	
	for i in range(total_count):
		spawn_grass()

func get_plant_grass_upgrade_count() -> int:
	# 检查是否购买了种植草升级
	var upgrade_system = get_node_or_null("upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		var count = 0
		# 检查种植草升级1
		if upgrade_system.is_upgrade_purchased(6):  # PLANT_GRASS_1
			count += 1
		# 检查种植草升级2
		if upgrade_system.is_upgrade_purchased(7):  # PLANT_GRASS_2
			count += 1
		# 检查种植草升级3
		if upgrade_system.is_upgrade_purchased(8):  # PLANT_GRASS_3
			count += 1
		# 检查种植草升级4
		if upgrade_system.is_upgrade_purchased(9):  # PLANT_GRASS_4
			count += 1
		return count
	
	# 如果找不到，尝试直接从根节点查找
	upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		var count = 0
		# 检查种植草升级1
		if upgrade_system.is_upgrade_purchased(6):  # PLANT_GRASS_1
			count += 1
		# 检查种植草升级2
		if upgrade_system.is_upgrade_purchased(7):  # PLANT_GRASS_2
			count += 1
		# 检查种植草升级3
		if upgrade_system.is_upgrade_purchased(8):  # PLANT_GRASS_3
			count += 1
		# 检查种植草升级4
		if upgrade_system.is_upgrade_purchased(9):  # PLANT_GRASS_4
			count += 1
		return count
	
	return 0

func spawn_grass() -> void:
	if grass_scene == null:
		push_error("草场景未设置！")
		return
	
	var position = find_valid_position()
	if position == Vector2.ZERO:
		push_warning("无法找到有效位置生成草")
		return
	
	var grass = grass_scene.instantiate()
	grass.position = position
	
	# 代码绑定信号
	if grass.has_signal("grass_dropped"):
		grass.grass_dropped.connect(_on_grass_dropped.bind(grass))
	else:
		push_warning("草场景没有 grass_dropped 信号")
	
	add_child(grass)
	grass_positions.append(position)
	active_grass.append(grass)
	
	# 检查是否购买了自动割草机升级
	if has_automatic_mower_upgrade():
		# 启动自动割草定时器
		start_automatic_mower_timer(grass)

func has_automatic_mower_upgrade() -> bool:
	# 检查是否购买了自动镰刀组升级
	var upgrade_system = get_node_or_null("upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		return upgrade_system.is_upgrade_purchased(2)  # 2 是自动镰刀组
	
	# 如果找不到，尝试直接从根节点查找
	upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		return upgrade_system.is_upgrade_purchased(2)  # 2 是自动镰刀组
	
	return false

func start_automatic_mower_timer(grass: Node) -> void:
	# 生成0.5-1秒的随机时间
	var random_time = randf_range(0.5, 1.0)
	
	# 创建定时器
	var timer = Timer.new()
	timer.wait_time = random_time
	timer.autostart = true
	timer.one_shot = true
	timer.timeout.connect(func():
		# 检查草是否仍然存在
		if is_instance_valid(grass):
			# 触发草的割掉动画
			if grass.has_method("play_cut_animation"):
				grass.play_cut_animation()
		timer.queue_free()
	)
	add_child(timer)

func find_valid_position() -> Vector2:
	var max_attempts = 100
	
	for attempt in range(max_attempts):
		# 直接生成随机坐标
		var random_x = randf_range(spawn_min.x, spawn_max.x)
		var random_y = randf_range(spawn_min.y, spawn_max.y)
		
		var candidate_position = Vector2(random_x, random_y)
		
		# 检查是否与其他草距离足够
		if is_position_valid(candidate_position):
			return candidate_position
	
	return Vector2.ZERO

func is_position_valid(position: Vector2) -> bool:
	for existing_position in grass_positions:
		if position.distance_to(existing_position) < min_distance:
			return false
	return true

func _on_grass_dropped(grass: Node) -> void:
	# 从活跃列表中移除
	if active_grass.has(grass):
		active_grass.erase(grass)
	
	# 从位置列表中移除
	if grass_positions.has(grass.position):
		grass_positions.erase(grass.position)
	
	# 生成掉落草
	if grass_dropped_scene != null:
		var drop_grass = grass_dropped_scene.instantiate()
		drop_grass.position = grass.position
		add_child(drop_grass)
	
	# 延迟重生
	var current_delay = get_current_respawn_delay()
	await get_tree().create_timer(current_delay).timeout
	spawn_grass()
