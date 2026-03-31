extends Area2D

var is_dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO
var original_position: Vector2

# 拖动范围限制
var drag_bounds: Rect2
var is_playing_tween = false
var animation_cooldown = 0.5  # 动画冷却时间，与动画时长匹配

# 目标区域名称
var target_area_name: String = "snail"
# 弹出场景
@export var pop_scene: PackedScene

func _ready() -> void:
	original_position = global_position
	input_event.connect(_on_input_event)
	
	# 根据草类型升级设置贴图
	set_grass_texture()
	
	# 设置拖动边界
	setup_drag_bounds()
	
	# 启动磁铁吸引检查
	start_magnet_check()

func set_grass_texture():
	# 根据草类型升级设置贴图
	var grass_type = get_grass_type()
	var sprite = $Sprite2D
	if sprite:
		if grass_type == "plantera":
			sprite.texture = load("res://res/drop_plantera.png")
		elif grass_type == "starfruit":
			sprite.texture = load("res://res/drop_starfruit.png")
		else:
			# 使用默认贴图
			pass

func get_grass_type() -> String:
	# 获取当前草类型
	var upgrade_system = get_node_or_null("../../upgrade_system")
	if not upgrade_system:
		upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	
	if upgrade_system and upgrade_system.has_method("get_grass_type_info"):
		var grass_info = upgrade_system.get_grass_type_info()
		return grass_info["type"]
	
	return "normal"

func start_magnet_check() -> void:
	# 创建定时器，定期检查磁铁吸引
	var timer = Timer.new()
	timer.name = "Timer"
	timer.wait_time = 0.1
	timer.autostart = true
	timer.timeout.connect(_on_magnet_check)
	add_child(timer)

func _on_magnet_check() -> void:
	# 检查是否购买了磁铁升级
	if has_magnet_upgrade():
		# 停止磁铁检查定时器
		var magnet_timer = get_node_or_null("Timer")
		if magnet_timer:
			magnet_timer.stop()
			magnet_timer.queue_free()
		
		# 延迟0.5秒后自动消失并生成金币
		var timer = Timer.new()
		timer.name = "MagnetTimer"
		timer.wait_time = 0.5
		timer.one_shot = true
		timer.timeout.connect(func():
			# 播放草的缩小动画
			play_grass_shrink_animation()
			# 生成金币，磁铁固定为1个
			spawn_coin(true)
			timer.queue_free()
		)
		add_child(timer)
		timer.start()

func has_magnet_upgrade() -> bool:
	# 检查是否购买了磁铁升级
	# 尝试使用相对路径
	var upgrade_system = get_node_or_null("../../upgrade_system")
	
	# 如果相对路径失败，尝试使用绝对路径
	if not upgrade_system:
		upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	
	if upgrade_system:
		if upgrade_system.has_method("is_upgrade_purchased"):
			# 尝试使用枚举值
			var magnet_type = 10  # UpgradeType.MAGNET
			var result = upgrade_system.is_upgrade_purchased(magnet_type)
			return result
	
	return false

func move_towards_target(target_position: Vector2) -> void:
	# 计算移动方向
	var direction = (target_position - global_position).normalized()
	# 计算移动距离
	var distance = min((target_position - global_position).length(), 50)
	# 移动到目标位置
	global_position += direction * distance
	
	# 检查是否到达目标区域
	check_target_area()

func setup_drag_bounds():
	# 获取视口尺寸
	var viewport = get_viewport()
	if viewport:
		var viewport_size = viewport.size
		# 考虑草的大小，留出边距
		var margin = 32  # 草的大致大小
		drag_bounds = Rect2(
			margin,  # 左边界
			margin,  # 上边界
			viewport_size.x - margin * 2,  # 宽度
			viewport_size.y - margin * 2   # 高度
		)
	else:
		# 默认边界
		drag_bounds = Rect2(32, 32, 1856, 1016)  # 1920x1080 减去边距

func _input(event: InputEvent) -> void:
	# 全局检测鼠标释放，确保即使快速点击也能正确停止拖动
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed and is_dragging:
			is_dragging = false
			set_process(false)
			# 检测是否碰到目标区域
			check_target_area()

func _on_input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			# 开始拖动
			is_dragging = true
			drag_offset = global_position - get_global_mouse_position()
			set_process(true)  # 启用_process

func _process(delta: float) -> void:
	if is_dragging:
		# 计算目标位置
		var target_position = get_global_mouse_position() + drag_offset
		
		# 限制位置在边界内
		target_position.x = clamp(target_position.x, drag_bounds.position.x - 60, drag_bounds.position.x + drag_bounds.size.x - 60)
		target_position.y = clamp(target_position.y, drag_bounds.position.y - 60, drag_bounds.position.y + drag_bounds.size.y - 60)
		
		# 跟随鼠标位置
		global_position = target_position

func check_target_area() -> void:
	# 检测当前位置是否与目标区域碰撞
	var overlapping_areas = get_overlapping_areas()
	for area in overlapping_areas:
		if area.name == target_area_name and not is_playing_tween:
			# 播放草的缩小动画
			play_grass_shrink_animation()
			# 播放目标区域的动画
			play_target_animation(area)
			# 生成弹出场景
			spawn_pop_scene()
			return

func play_grass_shrink_animation() -> void:
	var tween = create_tween()
	# 确保在中心缩小
	tween.tween_property(self, "scale", Vector2(0, 0), 0.2)
	tween.tween_callback(func():
		queue_free()
	)

func play_target_animation(target_area: Area2D) -> void:
	var sprite = target_area.get_node_or_null("Sprite2D")
	if not sprite:
		sprite = target_area.get_node_or_null("AnimatedSprite2D")

	if not sprite or is_playing_tween:
		return

	# 只在第一次记录原始缩放，避免被动画污染
	if not sprite.has_meta("default_scale"):
		sprite.set_meta("default_scale", sprite.scale)
	var default_scale = sprite.get_meta("default_scale")

	# 先把 scale 还原到初始值，防止叠加变形
	sprite.scale = default_scale
	is_playing_tween = true

	# 用 target_area 创建 Tween，避免对象释放问题
	var tween = target_area.create_tween()
	tween.set_parallel(false)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)

	var squash_scale = default_scale * Vector2(1.2, 0.8)
	var narrow_scale = default_scale * Vector2(0.9, 1.1)

	tween.tween_property(sprite, "scale", squash_scale, 0.2)
	tween.tween_property(sprite, "scale", narrow_scale, 0.2)
	tween.tween_property(sprite, "scale", default_scale, 0.2)
	tween.tween_callback(_on_animation_finished)

func spawn_pop_scene() -> void:
	# 调用spawn_coin函数生成金币，根据草变钱倍率升级
	spawn_coin(false)

func _on_animation_finished() -> void:
	# 动画完成后设置is_playing_tween为false
	is_playing_tween = false

func spawn_coin(is_magnet: bool = false) -> void:
	# 获取草变钱倍率
	var multiplier = 1
	
	# 尝试获取升级系统节点
	var upgrade_system = get_node_or_null("../../upgrade_system")
	if not upgrade_system:
		upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	
	if upgrade_system and upgrade_system.has_method("get_money_multiplier"):
		multiplier = upgrade_system.get_money_multiplier()
	
	# 根据草类型升级增加掉落数量
	if upgrade_system and upgrade_system.has_method("get_grass_type_info"):
		var grass_info = upgrade_system.get_grass_type_info()
		multiplier *= grass_info["drop_count"]
	
	# 加载金币场景
	var coin_scene = load("res://scene/drop_coin.tscn")
	if coin_scene:
		# 根据倍率生成多个金币
		for i in range(multiplier):
			var coin_instance = coin_scene.instantiate()
			if coin_instance:
				# 设置位置为当前位置
				coin_instance.global_position = global_position
				# 添加到场景
				get_parent().add_child(coin_instance)
				
				# 为金币添加动画效果
				var random_x = randf_range(-100, 100)
				var velocity = Vector2(random_x, -400)
				
				# 使用Tween实现线性弹出动画
				var tween = coin_instance.create_tween()
				tween.set_trans(Tween.TRANS_LINEAR)
				var start_pos = coin_instance.global_position
				var end_pos = start_pos + velocity * 0.3
				tween.tween_property(coin_instance, "global_position", end_pos, 0.2)
