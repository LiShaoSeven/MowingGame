extends Area2D

var is_dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO

# 拖动范围限制
var drag_bounds: Rect2
var is_playing_tween: bool = false
var animation_cooldown = 0.5  # 动画冷却时间，与动画时长匹配

# 钱袋子区域名称
var money_bag_name: String = "money_bag"

func _ready() -> void:
	input_event.connect(_on_input_event)
	
	# 设置碰撞层和掩码
	collision_layer = 1  # 硬币所在的层
	collision_mask = 1  # 检测与哪些层碰撞
	
	# 设置拖动边界
	setup_drag_bounds()
	
	# 启动传送带检查
	start_conveyor_check()

func start_conveyor_check() -> void:
	# 创建定时器，定期检查传送带功能
	var timer = Timer.new()
	timer.wait_time = 0.1
	timer.autostart = true
	timer.timeout.connect(_on_conveyor_check)
	add_child(timer)

func _on_conveyor_check() -> void:
	# 检查是否购买了传送带升级
	if has_conveyor_belt_upgrade():
		# 延迟0.5秒后自动消失并增加钱数
		var timer = Timer.new()
		timer.wait_time = 0.5
		timer.one_shot = true
		timer.timeout.connect(func():
			# 播放金币的缩小动画
			play_coin_shrink_animation()
			# 增加钱数
			add_money()
		)
		add_child(timer)
		timer.start()
		# 停止传送带检查
		var conveyor_timer = get_node_or_null("Timer")
		if conveyor_timer:
			conveyor_timer.stop()
			conveyor_timer.queue_free()

func has_conveyor_belt_upgrade() -> bool:
	# 检查是否购买了传送带升级
	var upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		return upgrade_system.is_upgrade_purchased(11)  # 11 是 UpgradeType.CONVEYOR_BELT
	
	return false

func move_towards_money_bag(target_position: Vector2) -> void:
	# 计算移动方向
	var direction = (target_position - global_position).normalized()
	# 计算移动距离
	var distance = min((target_position - global_position).length(), 50)
	# 移动到目标位置
	global_position += direction * distance
	
	# 检查是否到达钱袋子区域
	check_money_bag_area()

func setup_drag_bounds():
	# 获取视口尺寸
	var viewport = get_viewport()
	if viewport:
		var viewport_size = viewport.size
		# 考虑硬币的大小，留出边距
		var margin = 8  # 硬币的大致大小
		drag_bounds = Rect2(
			margin,  # 左边界
			margin,  # 上边界
			viewport_size.x - margin *16,  # 宽度
			viewport_size.y - margin *16  # 高度
		)
	else:
		# 默认边界
		drag_bounds = Rect2(16, 16, 1888, 1048)  # 1920x1080 减去边距

func _input(event: InputEvent) -> void:
	# 全局检测鼠标释放，确保即使快速点击也能正确停止拖动
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed and is_dragging:
			is_dragging = false
			set_process(false)
			# 鼠标释放时检测是否在钱袋范围内
			check_money_bag_area()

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
		target_position.x = clamp(target_position.x, drag_bounds.position.x, drag_bounds.position.x + drag_bounds.size.x)
		target_position.y = clamp(target_position.y, drag_bounds.position.y, drag_bounds.position.y + drag_bounds.size.y)
		
		# 跟随鼠标位置
		global_position = target_position

func check_money_bag_area() -> void:
	# 检测当前位置是否与钱袋区域碰撞
	var overlapping_areas = get_overlapping_areas()
	for area in overlapping_areas:
		if area.name == money_bag_name and not is_playing_tween:
			# 播放硬币的缩小动画
			play_coin_shrink_animation()
			# 播放钱袋的动画
			play_target_animation(area)
			# 增加save节点的钱数
			var save_node = get_node_or_null("../save")
			if save_node:
				save_node.add_money(1)
			return

func play_coin_shrink_animation() -> void:
	# 为金币添加动画效果
	# 生成向上然后随机方向的向量，幅度比钱袋子弹出小
	var random_x = randf_range(-100, 100)  # 随机水平速度（范围较小）
	var velocity = Vector2(random_x, -400)  # 向上的垂直速度（较慢）
	
	# 使用Tween实现线性弹出动画
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_LINEAR)  # 设置为线性动画
	var start_pos = global_position
	var end_pos = start_pos + velocity * 0.3  # 计算结束位置
	
	# 动画参数
	tween.tween_property(self, "global_position", end_pos, 0.2)  # 0.2秒内完成
	tween.tween_property(self, "scale", Vector2(0, 0), 0.2)
	tween.tween_callback(func():
		queue_free()
	)

func add_money() -> void:
	# 增加save节点的钱数
	var save_node = get_node_or_null("/root/Grassland/save")
	if save_node:
		save_node.add_money(1)

func _on_animation_finished() -> void:
	# 动画完成后设置is_playing_tween为false
	is_playing_tween = false

func play_target_animation(target_area: Area2D) -> void:
	# 查找目标区域下的 Sprite2D
	var sprite = target_area.get_node_or_null("Sprite2D")
	if not sprite:
		# 尝试查找 AnimatedSprite2D
		sprite = target_area.get_node_or_null("AnimatedSprite2D")
	
	if sprite and not is_playing_tween:
		# 立即重置到原始缩放值
		sprite.scale = Vector2(20, 20)  # 从场景文件中获取的原始缩放值
		var original_scale = sprite.scale
		var original_color = sprite.modulate
		
		# 创建一个新的tween，确保不会与其他动画冲突
		var tween = target_area.create_tween()
		tween.set_parallel(false)  # 确保动画顺序执行
		tween.set_trans(Tween.TRANS_CUBIC)  # 设置为平滑动画
		tween.set_ease(Tween.EASE_IN_OUT)  # 设置缓动效果
		is_playing_tween = true
		
		# 动画序列：颜色变黄并放大，然后恢复（平滑效果）
		tween.tween_property(sprite, "modulate", Color(1, 1, 0), 0.3)  # 变黄
		tween.tween_property(sprite, "scale", original_scale * 1.2, 0.3)  # 放大
		tween.tween_property(sprite, "modulate", original_color, 0.3)  # 恢复颜色
		tween.tween_property(sprite, "scale", original_scale, 0.3)  # 恢复大小
		
		# 在动画完成后设置冷却
		tween.tween_callback(_on_animation_finished)
