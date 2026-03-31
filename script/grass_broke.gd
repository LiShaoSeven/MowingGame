extends Area2D

signal grass_dropped

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var drop_chance: float = 0.3

func _ready():
	input_event.connect(_on_input_event)
	mouse_entered.connect(_on_mouse_entered)
	# 根据草类型升级设置动画
	set_grass_animation()
	await get_tree().create_timer(randf_range(0,1.5)).timeout
	$AnimatedSprite2D.play()

func set_grass_animation():
	# 根据草类型升级设置动画
	var grass_type = get_grass_type()
	if grass_type == "plantera":
		$AnimatedSprite2D.animation = "plantera"
	elif grass_type == "starfruit":
		$AnimatedSprite2D.animation = "starfruit"
	else:
		$AnimatedSprite2D.animation = "default"

func get_grass_type() -> String:
	# 获取当前草类型
	var upgrade_system = get_node_or_null("../../../../upgrade_system")
	if not upgrade_system:
		upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	
	if upgrade_system and upgrade_system.has_method("get_grass_type_info"):
		var grass_info = upgrade_system.get_grass_type_info()
		return grass_info["type"]
	
	return "normal"

func _on_input_event(viewport: Viewport, event: InputEvent, shape_idx: int):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		play_squash_animation()
		
		# 检查是否购买了镰刀升级或按概率掉落
		var should_drop = has_sickle_upgrade() or (randf() < drop_chance)
		
		if should_drop:
			# 播放草被割掉的动画
			play_cut_animation()
		else:
			# 只播放挤压动画，不割掉
			pass

func has_sickle_upgrade() -> bool:
	# 检查是否购买了镰刀升级
	# 草是由grassspawn生成的，所以路径需要向上多一级
	var upgrade_system = get_node_or_null("../../../../upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		return upgrade_system.is_upgrade_purchased(0)  # 0 是 UpgradeType.SICKLE
	
	# 如果找不到，尝试直接从根节点查找
	upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		return upgrade_system.is_upgrade_purchased(0)  # 0 是 UpgradeType.SICKLE
	
	return false

func play_squash_animation():
	if animated_sprite == null:
		return
	
	var tween = create_tween()
	
	# 原始scale
	var original_scale = animated_sprite.scale
	
	# 高缩小，宽放大
	var squash_scale = Vector2(original_scale.x * 1.3, original_scale.y * 0.7)
	
	# 动画序列
	tween.tween_property(animated_sprite, "scale", squash_scale, 0.05)
	tween.tween_property(animated_sprite, "scale", original_scale, 0.05)

func play_cut_animation():
	if animated_sprite == null:
		return
	
	var tween = create_tween()
	
	# 原始scale
	var original_scale = animated_sprite.scale
	
	# 动画序列：先挤压，然后缩小消失
	tween.tween_property(animated_sprite, "scale", Vector2(original_scale.x * 1.3, original_scale.y * 0.7), 0.1)
	tween.tween_property(animated_sprite, "scale", Vector2(0, 0), 0.1)
	tween.tween_callback(func():
		# 发射信号
		grass_dropped.emit()
		# 销毁自身
		queue_free()
	)

func _on_mouse_entered():
	# 当鼠标进入草的区域时，检查是否购买了割草机升级
	if has_mower_upgrade():
		play_squash_animation()
		# 直接割掉草
		play_cut_animation()

func has_mower_upgrade() -> bool:
	# 检查是否购买了割草机升级
	var upgrade_system = get_node_or_null("../../../../upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		return upgrade_system.is_upgrade_purchased(1)  # 1 是 UpgradeType.AUTOMATIC_MOWER
	
	# 如果找不到，尝试直接从根节点查找
	upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		return upgrade_system.is_upgrade_purchased(1)  # 1 是 UpgradeType.AUTOMATIC_MOWER
	
	return false

func has_magnet_upgrade() -> bool:
	# 检查是否购买了磁铁升级
	var upgrade_system = get_node_or_null("../../../../upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		return upgrade_system.is_upgrade_purchased(10)  # 10 是 UpgradeType.MAGNET
	
	# 如果找不到，尝试直接从根节点查找
	upgrade_system = get_node_or_null("/root/Grassland/upgrade_system")
	if upgrade_system and upgrade_system.has_method("is_upgrade_purchased"):
		return upgrade_system.is_upgrade_purchased(10)  # 10 是 UpgradeType.MAGNET
	
	return false
