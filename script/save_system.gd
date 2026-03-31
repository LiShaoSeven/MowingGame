extends Node2D

# 存档系统脚本

var save_file = "./save.cfg"
var encryption_key = "snail_grass_money"  # 加密密钥

# 当前目录
var current_dir = ""

# 信号
signal save_completed
signal load_completed

func _ready() -> void:
	# 游戏启动时加载存档
	load_save()

func save_game() -> void:
	print("开始保存游戏...")
	# 创建配置文件
	var config = ConfigFile.new()
	
	# 获取save节点
	var save_node = get_parent().get_node_or_null("save")
	if save_node:
		print("找到save节点")
		# 保存钱数
		if save_node.has("money"):
			var money = save_node.money
			print("保存钱数：", money)
			config.set_value("player", "money", str(money))  # 暂时不加密，测试是否能保存
		else:
			print("save节点没有money属性")
	else:
		print("未找到save节点")
	
	# 获取升级系统
	var upgrade_system = get_parent().get_node_or_null("upgrade_system")
	if upgrade_system:
		print("找到upgrade_system节点")
		# 保存升级状态
		if upgrade_system.has("upgrades"):
			var upgrades = upgrade_system.upgrades
			print("升级数量：", upgrades.size())
			for upgrade_type in upgrades.keys():
				var upgrade = upgrades[upgrade_type]
				if upgrade and upgrade.has("purchased"):
					print("保存升级：", upgrade_type, " 状态：", upgrade.purchased)
					config.set_value("upgrades", str(upgrade_type), str(upgrade.purchased))  # 暂时不加密，测试是否能保存
				else:
					print("升级对象无效或没有purchased属性")
		else:
			print("upgrade_system节点没有upgrades属性")
	else:
		print("未找到upgrade_system节点")
	
	# 保存到文件
	print("保存到文件：", save_file)
	var error = config.save(save_file)
	if error == OK:
		print("存档成功！")
		save_completed.emit()
	else:
		print("存档失败：", error)
		# 尝试获取当前目录
		var dir = DirAccess.open(".")
		if dir != null:
			print("目录打开成功")
			print("当前目录：", dir.get_current_dir())
		else:
			print("目录打开失败")

func load_save() -> void:
	print("开始加载游戏...")
	# 创建配置文件
	var config = ConfigFile.new()
	
	# 加载文件
	print("加载文件：", save_file)
	var error = config.load(save_file)
	if error == OK:
		print("加载存档成功！")
		
		# 加载钱数
		var save_node = get_parent().get_node_or_null("save")
		if save_node:
			print("找到save节点")
			var money_str = config.get_value("player", "money", "0")
			print("加载钱数字符串：", money_str)
			var money = int(money_str) if money_str.is_valid_integer() else 0
			print("加载钱数：", money)
			save_node.money = money
			# 更新标签
			if save_node.has_method("update_money_label"):
				save_node.update_money_label()
				print("更新钱数标签")
			else:
				print("save节点没有update_money_label方法")
		else:
			print("未找到save节点")
		
		# 加载升级状态
		var upgrade_system = get_parent().get_node_or_null("upgrade_system")
		if upgrade_system:
			print("找到upgrade_system节点")
			if upgrade_system.has("upgrades"):
				var upgrades = upgrade_system.upgrades
				print("升级数量：", upgrades.size())
				for upgrade_type in upgrades.keys():
					var purchased_str = config.get_value("upgrades", str(upgrade_type), "false")
					print("加载升级：", upgrade_type, " 状态字符串：", purchased_str)
					var purchased = purchased_str.to_bool()
					print("加载升级：", upgrade_type, " 状态：", purchased)
					var upgrade = upgrades[upgrade_type]
					if upgrade:
						upgrade.purchased = purchased
						if purchased:
							upgrade.level = 1
					else:
						print("升级对象无效")
				# 发送升级更新信号
				if upgrade_system.has_method("emit_signal"):
					upgrade_system.emit_signal("upgrade_chain_updated", "harvest")
					print("发送升级链更新信号")
				else:
					print("upgrade_system节点没有emit_signal方法")
			else:
				print("upgrade_system节点没有upgrades属性")
		else:
			print("未找到upgrade_system节点")
		
		load_completed.emit()
	else:
		print("加载存档失败或存档不存在，使用默认值")
		# 尝试获取当前目录和检查文件是否存在
		var dir = DirAccess.open(".")
		if dir != null:
			print("目录打开成功")
			print("当前目录：", dir.get_current_dir())
			if dir.file_exists(save_file):
				print("存档文件存在")
			else:
				print("存档文件不存在")
		else:
			print("目录打开失败")

func encrypt_value(value: String) -> String:
	# 简单的加密算法
	var result = ""
	for i in range(value.length()):
		var char = value[i]
		var key_char = encryption_key[i % encryption_key.length()]
		var encrypted_char = String.chr(ord(char) ^ ord(key_char))
		result += encrypted_char
	# 转换为base64以确保可存储
	return result.to_utf8().base64_encode()

func decrypt_value(encrypted_value: String) -> String:
	# 解密算法
	var value = encrypted_value
	var result = ""
	for i in range(value.length()):
		var char = value[i]
		var key_char = encryption_key[i % encryption_key.length()]
		var decrypted_char = String.chr(ord(char) ^ ord(key_char))
		result += decrypted_char
	return result

func _exit_tree() -> void:
	# 游戏关闭时保存存档
	save_game()
