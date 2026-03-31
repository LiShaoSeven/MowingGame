extends Node2D

signal money_changed

var money = 0

func _ready() -> void:
	# 初始化时更新标签
	update_money_label()

func add_money(amount: int) -> void:
	money += amount
	money_changed.emit()
	update_money_label()

func remove_money(amount: int) -> void:
	money -= amount
	if money < 0:
		money = 0
	money_changed.emit()
	update_money_label()

func update_money_label() -> void:
	# 查找钱数标签和硬币图标
	var label = get_parent().get_node_or_null("moneytitle/Label")
	var coin_icon = get_parent().get_node_or_null("moneytitle/Coin")
	if label:
		label.text = str(money)
		# 添加钱数变化的动画效果
		play_money_animation(label, coin_icon)

var is_playing_money_animation = false

func play_money_animation(label: Label, coin_icon: Node) -> void:
	# 检查是否正在播放动画
	if is_playing_money_animation:
		return
	
	# 设置动画播放状态
	is_playing_money_animation = true
	
	# 创建tween动画
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)  # 设置为平滑动画
	tween.set_ease(Tween.EASE_IN_OUT)  # 设置缓动效果
	
	# 保存原始属性
	var original_color = label.modulate
	var original_label_scale = label.scale
	var original_coin_scale = coin_icon.scale if coin_icon else Vector2(1, 1)
	
	# 动画序列：颜色变黄并放大，然后恢复（平滑效果）
	tween.tween_property(label, "modulate", Color(1, 1, 0), 0.3)  # 变黄
	tween.tween_property(label, "scale", original_label_scale * 1.2, 0.3)  # 标签放大
	if coin_icon:
		tween.tween_property(coin_icon, "scale", original_coin_scale * 1.2, 0.3)  # 硬币图标放大
	tween.tween_property(label, "modulate", original_color, 0.3)  # 恢复颜色
	tween.tween_property(label, "scale", original_label_scale, 0.3)  # 恢复标签大小
	if coin_icon:
		tween.tween_property(coin_icon, "scale", original_coin_scale, 0.3)  # 恢复硬币图标大小
	
	# 动画完成后设置状态
	tween.tween_callback(func():
		is_playing_money_animation = false
	)
