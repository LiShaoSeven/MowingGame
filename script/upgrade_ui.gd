extends Node2D

# 升级UI交互脚本

# 升级系统引用
var upgrade_system: Node2D

# 图标资源路径
var correct_icon_path = "res://res/correct.png"  # 完成图标
var comes_later_icon_path = "res://res/bag.png"  # 未开放图标

# 冷却状态
var is_cooldown = false

func _ready() -> void:
	# 查找升级系统
	upgrade_system = get_parent().get_node_or_null("upgrade_system")
	
	# 连接信号
	if upgrade_system:
		upgrade_system.upgrade_updated.connect(_on_upgrade_updated)
		upgrade_system.upgrade_chain_updated.connect(_on_upgrade_chain_updated)
	
	# 连接升级图标的点击事件
	var harvest_area = get_node_or_null("harvest")
	if harvest_area:
		harvest_area.input_event.connect(_on_harvest_input_event)
	
	# 连接其他类别的点击事件
	var category3_area = get_node_or_null("category3")
	if category3_area:
		category3_area.input_event.connect(_on_category3_input_event)
	
	var category4_area = get_node_or_null("category4")
	if category4_area:
		category4_area.input_event.connect(_on_category4_input_event)
	
	var category5_area = get_node_or_null("category5")
	if category5_area:
		category5_area.input_event.connect(_on_category5_input_event)
	
	var category6_area = get_node_or_null("category6")
	if category6_area:
		category6_area.input_event.connect(_on_category6_input_event)
	
	var category7_area = get_node_or_null("category7")
	if category7_area:
		category7_area.input_event.connect(_on_category7_input_event)
	
	# 初始化UIs
	update_ui()

func _on_harvest_input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	# 检测鼠标点击
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# 检查是否处于冷却状态
		if not is_cooldown:
			# 尝试购买当前升级链中的升级
			purchase_current_harvest_upgrade()

func purchase_current_harvest_upgrade() -> void:
	if upgrade_system:
		# 获取当前收割类升级链中的下一个升级
		var current_upgrade = upgrade_system.get_current_upgrade_in_chain("harvest")
		if current_upgrade:
			if upgrade_system.can_purchase(current_upgrade.type):
				var success = upgrade_system.purchase_upgrade(current_upgrade.type)
				if success:
					print("成功购买升级：" + current_upgrade.name + "！")
					# 等待一段时间后更新UI，显示下一个升级
					tween_chain_update()
			else:
				print("钱不够购买升级！")
		else:
			print("收割类升级链已全部完成！")

func update_ui() -> void:
	# 更新收割类升级链的UI
	update_category_ui("harvest", "harvestsprite", "harvest")
	# 更新重生时间升级链的UI
	update_category_ui("category3", "sprite", "regrowth")
	# 更新种植类升级链的UI
	update_category_ui("category4", "sprite", "plant")
	# 更新自动化升级链的UI
	update_category_ui("category5", "sprite", "automation")
	# 更新草类型升级链的UI
	update_category_ui("category6", "sprite", "grass_type")
	# 更新草变钱倍率升级链的UI
	update_category_ui("category7", "sprite", "money_multiplier")

func update_category_ui(category_path: String, sprite_name: String, chain_name: String) -> void:
	var label = get_node_or_null(category_path + "/Label")
	var sprite = get_node_or_null(category_path + "/" + sprite_name)
	if label and sprite and upgrade_system:
		# 获取当前升级链中的升级
		var current_upgrade = upgrade_system.get_current_upgrade_in_chain(chain_name)
		if current_upgrade:
			if current_upgrade.purchased:
				label.text = current_upgrade.name + " 已购买\n" + current_upgrade.description
			else:
				label.text = current_upgrade.name + " " + format_number(current_upgrade.cost) + "\n" + current_upgrade.description
			# 更新图片
			if current_upgrade.image_path:
				var texture = load(current_upgrade.image_path)
				if texture:
					sprite.texture = texture
		else:
			# 升级链已完成
			label.text = chain_name + "升级\n已全部完成！"
			# 显示完成图标
			var correct_texture = load(correct_icon_path)
			if correct_texture:
				sprite.texture = correct_texture

		# 检查是否是未开放的类别
		if current_upgrade and current_upgrade.cost == 0 and not current_upgrade.purchased:
			# 显示未开放图标
			var comes_later_texture = load(comes_later_icon_path)
			if comes_later_texture:
				sprite.texture = comes_later_texture

func tween_chain_update() -> void:
	# 播放升级动画
	play_upgrade_animation()
	
	# 设置冷却状态
	is_cooldown = true
	
	# 创建一个延迟，然后更新UI
	var timer = Timer.new()
	timer.wait_time = 1.0  # 1秒延迟
	timer.autostart = true
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)

func _on_timer_timeout() -> void:
	# 更新UI
	update_ui()
	# 解除冷却状态
	is_cooldown = false

func play_upgrade_animation() -> void:
	# 为所有升级类别播放动画
	play_category_animation("harvest", "harvestsprite")
	play_category_animation("category3", "sprite")
	play_category_animation("category4", "sprite")
	play_category_animation("category5", "sprite")
	play_category_animation("category6", "sprite")
	play_category_animation("category7", "sprite")

func play_category_animation(category_path: String, sprite_name: String) -> void:
	var label = get_node_or_null(category_path + "/Label")
	var sprite = get_node_or_null(category_path + "/" + sprite_name)
	if label and sprite:
		# 图标弹性动画
		var sprite_tween = create_tween()
		sprite_tween.tween_property(sprite, "scale", sprite.scale * 1.2, 0.2)
		sprite_tween.tween_property(sprite, "scale", sprite.scale * 0.9, 0.1)
		sprite_tween.tween_property(sprite, "scale", sprite.scale, 0.1)
		
		# 文字放大动画
		var label_tween = create_tween()
		label_tween.tween_property(label, "scale", label.scale * 1.1, 0.2)
		label_tween.tween_property(label, "scale", label.scale, 0.2)

func format_number(number: int) -> String:
	# 格式化数字，添加单位
	# M代表10元
	if number == 10:
		return "10M"
	elif number == 100:
		return "100M"
	else:
		return str(number)

func _on_upgrade_updated(type: int) -> void:
	# 升级更新时更新UI
	update_ui()

func _on_category3_input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	# 检测鼠标点击
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# 检查是否处于冷却状态
		if not is_cooldown:
			# 尝试购买当前升级链中的升级
			purchase_current_category3_upgrade()

func _on_category4_input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	# 检测鼠标点击
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# 检查是否处于冷却状态
		if not is_cooldown:
			# 尝试购买当前升级链中的升级
			purchase_current_category4_upgrade()

func _on_category5_input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	# 检测鼠标点击
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# 检查是否处于冷却状态
		if not is_cooldown:
			# 尝试购买当前升级链中的升级
			purchase_current_category5_upgrade()

func _on_category6_input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	# 检测鼠标点击
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# 检查是否处于冷却状态
		if not is_cooldown:
			# 尝试购买当前升级链中的升级
			purchase_current_category6_upgrade()

func _on_category7_input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	# 检测鼠标点击
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# 检查是否处于冷却状态
		if not is_cooldown:
			# 尝试购买当前升级链中的升级
			purchase_current_category7_upgrade()

func purchase_current_category3_upgrade() -> void:
	if upgrade_system:
		# 获取当前重生时间升级链中的下一个升级
		var current_upgrade = upgrade_system.get_current_upgrade_in_chain("regrowth")
		if current_upgrade:
			if upgrade_system.can_purchase(current_upgrade.type):
				var success = upgrade_system.purchase_upgrade(current_upgrade.type)
				if success:
					print("成功购买升级：" + current_upgrade.name + "！")
					# 等待一段时间后更新UI，显示下一个升级
					tween_chain_update()
			else:
				print("钱不够购买升级！")
		else:
			print("重生时间升级链已全部完成！")

func purchase_current_category4_upgrade() -> void:
	if upgrade_system:
		# 获取当前种植类升级链中的下一个升级
		var current_upgrade = upgrade_system.get_current_upgrade_in_chain("plant")
		if current_upgrade:
			if upgrade_system.can_purchase(current_upgrade.type):
				var success = upgrade_system.purchase_upgrade(current_upgrade.type)
				if success:
					print("成功购买升级：" + current_upgrade.name + "！")
					# 等待一段时间后更新UI，显示下一个升级
					tween_chain_update()
			else:
				print("钱不够购买升级！")
		else:
			print("种植类升级链已全部完成！")

func purchase_current_category5_upgrade() -> void:
	if upgrade_system:
		# 获取当前自动化升级链中的下一个升级
		var current_upgrade = upgrade_system.get_current_upgrade_in_chain("automation")
		if current_upgrade:
			if upgrade_system.can_purchase(current_upgrade.type):
				var success = upgrade_system.purchase_upgrade(current_upgrade.type)
				if success:
					print("成功购买升级：" + current_upgrade.name + "！")
					# 等待一段时间后更新UI，显示下一个升级
					tween_chain_update()
			else:
				print("钱不够购买升级！")
		else:
			print("自动化升级链已全部完成！")

func purchase_current_category6_upgrade() -> void:
	if upgrade_system:
		# 获取当前草类型升级链中的下一个升级
		var current_upgrade = upgrade_system.get_current_upgrade_in_chain("grass_type")
		if current_upgrade:
			if upgrade_system.can_purchase(current_upgrade.type):
				var success = upgrade_system.purchase_upgrade(current_upgrade.type)
				if success:
					print("成功购买升级：" + current_upgrade.name + "！")
					# 等待一段时间后更新UI，显示下一个升级
					tween_chain_update()
			else:
				print("钱不够购买升级！")
		else:
			print("草类型升级链已全部完成！")

func purchase_current_category7_upgrade() -> void:
	if upgrade_system:
		# 获取当前草变钱倍率升级链中的下一个升级
		var current_upgrade = upgrade_system.get_current_upgrade_in_chain("money_multiplier")
		if current_upgrade:
			if upgrade_system.can_purchase(current_upgrade.type):
				var success = upgrade_system.purchase_upgrade(current_upgrade.type)
				if success:
					print("成功购买升级：" + current_upgrade.name + "！")
					# 等待一段时间后更新UI，显示下一个升级
					tween_chain_update()
			else:
				print("钱不够购买升级！")
		else:
			print("草变钱倍率升级链已全部完成！")

func _on_upgrade_chain_updated(chain_name: String) -> void:
	# 升级链更新时更新UI
	if chain_name == "harvest":
		update_ui()
	elif chain_name == "regrowth":
		update_ui()
	elif chain_name == "plant":
		update_ui()
	elif chain_name == "automation":
		update_ui()
	elif chain_name == "money_multiplier":
		update_ui()
	elif chain_name == "grass_type":
		update_ui()
	elif chain_name == "category_6":
		update_ui()
	elif chain_name == "category_7":
		update_ui()
