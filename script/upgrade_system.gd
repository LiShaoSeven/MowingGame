extends Node2D

# 升级系统脚本

# 升级类型枚举
enum UpgradeType {
	# 收割类升级
	SICKLE,        # 镰刀升级
	AUTOMATIC_MOWER,  # 自动割草机
	AUTOMATIC_SICKLE,  # 自动镰刀组
	
	# 重生时间升级
	BONEMEAL,      # 骨粉 - 缩短重生时间到2秒
	JINKELA,       # 金坷垃 - 缩短重生时间到1秒
	JUNIMOS,       # 祝尼魔 - 缩短重生时间到0.5秒
	
	# 种植类升级
	PLANT_GRASS_1,  # 种植第1株草
	PLANT_GRASS_2,  # 种植第2株草
	PLANT_GRASS_3,  # 种植第3株草
	PLANT_GRASS_4,  # 种植第4株草
	
	# 自动化升级
	MAGNET,        # 磁铁吸引 - 草自动进入草箱子
	CONVEYOR_BELT, # 传送带 - 钱自动进入钱袋子
	
	# 草变钱倍率升级
	RECYCLING_GUIDE,  # 回收宝典 - 草变钱倍率x3
	WEAVING_SKILL,    # 我二哥织席贩履 - 草变钱倍率x3
	
	# 草类型升级
	STARFRUIT,     # 星果草 - 掉落2个
	PLANTERA,      # 世纪之花草 - 掉落6个
	
	# 其他类别（暂空）
	CATEGORY_6
}

# 升级数据结构
class UpgradeData:
	var type: UpgradeType
	var name: String
	var description: String
	var cost: int
	var purchased: bool = false
	var level: int = 0
	var image_path: String = ""

# 升级数据字典
var upgrades: Dictionary = {
	UpgradeType.SICKLE: UpgradeData.new(),
	UpgradeType.AUTOMATIC_MOWER: UpgradeData.new(),
	UpgradeType.AUTOMATIC_SICKLE: UpgradeData.new(),
	UpgradeType.BONEMEAL: UpgradeData.new(),
	UpgradeType.JINKELA: UpgradeData.new(),
	UpgradeType.JUNIMOS: UpgradeData.new(),
	UpgradeType.PLANT_GRASS_1: UpgradeData.new(),
	UpgradeType.PLANT_GRASS_2: UpgradeData.new(),
	UpgradeType.PLANT_GRASS_3: UpgradeData.new(),
	UpgradeType.PLANT_GRASS_4: UpgradeData.new(),
	UpgradeType.MAGNET: UpgradeData.new(),
	UpgradeType.CONVEYOR_BELT: UpgradeData.new(),
	UpgradeType.RECYCLING_GUIDE: UpgradeData.new(),
	UpgradeType.WEAVING_SKILL: UpgradeData.new(),
	UpgradeType.STARFRUIT: UpgradeData.new(),
	UpgradeType.PLANTERA: UpgradeData.new(),
	UpgradeType.CATEGORY_6: UpgradeData.new()
}

# 升级链数据
var upgrade_chains: Dictionary = {
	# 收割类升级链
	"harvest": [
		UpgradeType.SICKLE,
		UpgradeType.AUTOMATIC_MOWER,
		UpgradeType.AUTOMATIC_SICKLE
	],
	# 重生时间升级链
	"regrowth": [
		UpgradeType.BONEMEAL,
		UpgradeType.JINKELA,
		UpgradeType.JUNIMOS
	],
	# 种植类升级链
	"plant": [
		UpgradeType.PLANT_GRASS_1,
		UpgradeType.PLANT_GRASS_2,
		UpgradeType.PLANT_GRASS_3,
		UpgradeType.PLANT_GRASS_4
	],
	# 自动化升级链
	"automation": [
		UpgradeType.MAGNET,
		UpgradeType.CONVEYOR_BELT
	],
	# 草变钱倍率升级链
	"money_multiplier": [
		UpgradeType.RECYCLING_GUIDE,
		UpgradeType.WEAVING_SKILL
	],
	# 草类型升级链
	"grass_type": [
		UpgradeType.STARFRUIT,
		UpgradeType.PLANTERA
	],
	# 其他类别升级链（暂空）
	"category_6": []
}

# 信号
signal upgrade_purchased(type: UpgradeType)
signal upgrade_updated(type: UpgradeType)
signal upgrade_chain_updated(chain_name: String)
signal plant_grass_upgraded()  # 种植草升级信号

func _ready() -> void:
	# 初始化升级数据
	initialize_upgrades()

func initialize_upgrades() -> void:
	# 初始化镰刀升级
	var sickle = upgrades[UpgradeType.SICKLE]
	sickle.type = UpgradeType.SICKLE
	sickle.name = "镰刀"
	sickle.description = "一击就可以割草"
	sickle.cost = 10  # 10元
	sickle.purchased = false
	sickle.level = 0
	sickle.image_path = "res://res/update/Sickle-一击杀草.png"
	
	# 初始化自动割草机升级
	var mower = upgrades[UpgradeType.AUTOMATIC_MOWER]
	mower.type = UpgradeType.AUTOMATIC_MOWER
	mower.name = "割草机"
	mower.description = "不用点击割草"
	mower.cost = 60  # 60元
	mower.purchased = false
	mower.level = 0
	mower.image_path = "res://res/update/LawnMower自动割草.png"
	
	# 初始化自动镰刀组升级
	var auto_sickle = upgrades[UpgradeType.AUTOMATIC_SICKLE]
	auto_sickle.type = UpgradeType.AUTOMATIC_SICKLE
	auto_sickle.name = "自动镰刀组"
	auto_sickle.description = "杂草听令，自刎归天！"
	auto_sickle.cost = 200  # 200元
	auto_sickle.purchased = false
	auto_sickle.level = 0
	auto_sickle.image_path = "res://res/update/AutoBlade自动镰刀组自刎归天.png"
	
	# 初始化骨粉升级
	var bonemeal = upgrades[UpgradeType.BONEMEAL]
	bonemeal.type = UpgradeType.BONEMEAL
	bonemeal.name = "骨粉"
	bonemeal.description = "杂草生长2秒"
	bonemeal.cost = 25  # 25元
	bonemeal.purchased = false
	bonemeal.level = 0
	bonemeal.image_path = "res://res/update/Bonemeal骨粉.png"
	
	# 初始化金坷垃升级
	var jinkela = upgrades[UpgradeType.JINKELA]
	jinkela.type = UpgradeType.JINKELA
	jinkela.name = "金坷垃"
	jinkela.description = "一袋能顶两袋撒"
	jinkela.cost = 150  # 150元
	jinkela.purchased = false
	jinkela.level = 0
	jinkela.image_path = "res://res/update/Jinkela金坷垃-肥料掺了金坷垃-一袋能顶两袋撒.png"
	
	# 初始化祝尼魔升级
	var junimos = upgrades[UpgradeType.JUNIMOS]
	junimos.type = UpgradeType.JUNIMOS
	junimos.name = "祝尼魔"
	junimos.description = "杂草生长0.5秒"
	junimos.cost = 500  # 500元（增加后期价格提高挑战性）
	junimos.purchased = false
	junimos.level = 0
	junimos.image_path = "res://res/update/Junimos祝尼魔.png"
	
	# 初始化磁铁吸引升级
	var magnet = upgrades[UpgradeType.MAGNET]
	magnet.type = UpgradeType.MAGNET
	magnet.name = "磁铁吸引"
	magnet.description = "草自动进入草箱子"
	magnet.cost = 200  # 200元（降低价格让开局更顺畅）
	magnet.purchased = false
	magnet.level = 0
	magnet.image_path = "res://res/update/Magnet磁铁吸引.png"
	
	# 初始化传送带升级
	var conveyor_belt = upgrades[UpgradeType.CONVEYOR_BELT]
	conveyor_belt.type = UpgradeType.CONVEYOR_BELT
	conveyor_belt.name = "传送带"
	conveyor_belt.description = "核心正在遭受攻击"
	conveyor_belt.cost = 450  # 450元（增加后期价格提高挑战性）
	conveyor_belt.purchased = false
	conveyor_belt.level = 0
	conveyor_belt.image_path = "res://res/update/ConveyorBelt核心正在遭受攻击.png"
	
	# 初始化种植草升级
	var plant_grass_1 = upgrades[UpgradeType.PLANT_GRASS_1]
	plant_grass_1.type = UpgradeType.PLANT_GRASS_1
	plant_grass_1.name = "种植草+1"
	plant_grass_1.description = "增加1株草"
	plant_grass_1.cost = 20  # 20元
	plant_grass_1.purchased = false
	plant_grass_1.level = 0
	plant_grass_1.image_path = "res://res/update/plusGrass-种草.png"
	
	var plant_grass_2 = upgrades[UpgradeType.PLANT_GRASS_2]
	plant_grass_2.type = UpgradeType.PLANT_GRASS_2
	plant_grass_2.name = "种植草+2"
	plant_grass_2.description = "再增加1株草"
	plant_grass_2.cost = 50  # 50元
	plant_grass_2.purchased = false
	plant_grass_2.level = 0
	plant_grass_2.image_path = "res://res/update/plusGrass-种草.png"
	
	var plant_grass_3 = upgrades[UpgradeType.PLANT_GRASS_3]
	plant_grass_3.type = UpgradeType.PLANT_GRASS_3
	plant_grass_3.name = "种植草+3"
	plant_grass_3.description = "再再增加1株草"
	plant_grass_3.cost = 180  # 180元
	plant_grass_3.purchased = false
	plant_grass_3.level = 0
	plant_grass_3.image_path = "res://res/update/plusGrass-种草.png"
	
	var plant_grass_4 = upgrades[UpgradeType.PLANT_GRASS_4]
	plant_grass_4.type = UpgradeType.PLANT_GRASS_4
	plant_grass_4.name = "种植草+4"
	plant_grass_4.description = "再再再增加1株草"
	plant_grass_4.cost = 500  # 500元（降低价格让开局更顺畅）
	plant_grass_4.purchased = false
	plant_grass_4.level = 0
	plant_grass_4.image_path = "res://res/update/plusGrass-种草.png"
	
	# 初始化回收宝典升级
	var recycling_guide = upgrades[UpgradeType.RECYCLING_GUIDE]
	recycling_guide.type = UpgradeType.RECYCLING_GUIDE
	recycling_guide.name = "回收宝典"
	recycling_guide.description = "草变钱倍率x3"
	recycling_guide.cost = 200  # 200元（降低价格让开局更顺畅）
	recycling_guide.purchased = false
	recycling_guide.level = 0
	recycling_guide.image_path = "res://res/update/RecyclingGuide回收宝典.png"
	
	# 初始化我二哥织席贩履升级
	var weaving_skill = upgrades[UpgradeType.WEAVING_SKILL]
	weaving_skill.type = UpgradeType.WEAVING_SKILL
	weaving_skill.name = "编织技术"
	weaving_skill.description = "我大哥织席贩履"
	weaving_skill.cost = 800  # 800元（增加后期价格提高挑战性）
	weaving_skill.purchased = false
	weaving_skill.level = 0
	weaving_skill.image_path = "res://res/update/WeavingSkill我二哥织席贩履.png"
	
	# 初始化星果草升级
	var starfruit = upgrades[UpgradeType.STARFRUIT]
	starfruit.type = UpgradeType.STARFRUIT
	starfruit.name = "杨桃"
	starfruit.description = "啤酒花的小曲"
	starfruit.cost = 350  # 350元（降低价格让开局更顺畅）
	starfruit.purchased = false
	starfruit.level = 0
	starfruit.image_path = "res://res/update/starfruit啤酒花的小曲.png"
	
	# 初始化世纪之花草升级
	var plantera = upgrades[UpgradeType.PLANTERA]
	plantera.type = UpgradeType.PLANTERA
	plantera.name = "世纪之花"
	plantera.description = "↑→→→ ↑→↓ ↓ ↓ ↓ ↓ ↓ ↓"
	plantera.cost = 1200  # 1200元（增加后期价格提高挑战性）
	plantera.purchased = false
	plantera.level = 0
	plantera.image_path = "res://res/update/Plantera↑→→→ ↑→↓ ↓ ↓ ↓ ↓ ↓ ↓.png"
	
	var category6 = upgrades[UpgradeType.CATEGORY_6]
	category6.type = UpgradeType.CATEGORY_6
	category6.name = "类别6"
	category6.description = "暂未开放"
	category6.cost = 0
	category6.purchased = false
	category6.level = 0
	category6.image_path = "res://res/comeslater.png"

func get_upgrade(type: UpgradeType) -> UpgradeData:
	return upgrades.get(type, null)

func can_purchase(type: UpgradeType) -> bool:
	var upgrade = get_upgrade(type)
	if not upgrade:
		return false
	
	# 检查是否已经购买
	if upgrade.purchased:
		return false
	
	# 检查钱是否足够
	var save_node = get_parent().get_node_or_null("save")
	if not save_node:
		return false
	
	
	
	return save_node.money >= upgrade.cost

func purchase_upgrade(type: UpgradeType) -> bool:
	var upgrade = get_upgrade(type)
	if not upgrade:
		return false
	
	# 检查是否可以购买
	if not can_purchase(type):
		return false
	
	# 扣除钱
	var save_node = get_parent().get_node_or_null("save")
	if save_node:
		# 使用remove_money函数扣除钱
		if save_node.has_method("remove_money"):
			save_node.remove_money(upgrade.cost)
		else:
			# 备用方案：直接修改money变量
			save_node.money -= upgrade.cost
			if save_node.money < 0:
				save_node.money = 0
			# 手动更新标签
			if save_node.has_method("update_money_label"):
				save_node.update_money_label()
		
		# 标记为已购买
		upgrade.purchased = true
		upgrade.level = 1
		
		# 发送信号
		upgrade_purchased.emit(type)
		upgrade_updated.emit(type)
		
		# 检查升级链并发送更新信号
		for chain_name in upgrade_chains.keys():
			var chain = upgrade_chains[chain_name]
			if type in chain:
				upgrade_chain_updated.emit(chain_name)
				break
		
		# 检查是否是种植草升级，如果是，发出信号
		if type >= UpgradeType.PLANT_GRASS_1 and type <= UpgradeType.PLANT_GRASS_4:
			plant_grass_upgraded.emit()
		
		return true
	
	return false

func is_upgrade_purchased(type: UpgradeType) -> bool:
	var upgrade = get_upgrade(type)
	return upgrade and upgrade.purchased

func get_upgrade_cost(type: UpgradeType) -> int:
	var upgrade = get_upgrade(type)
	return upgrade.cost if upgrade else 0

func get_next_upgrade_in_chain(chain_name: String) -> UpgradeData:
	# 获取升级链中的下一个可购买升级
	var chain = upgrade_chains.get(chain_name, [])
	for upgrade_type in chain:
		var upgrade = get_upgrade(upgrade_type)
		if upgrade and not upgrade.purchased and upgrade.cost > 0:
			return upgrade
	return null

func get_current_upgrade_in_chain(chain_name: String) -> UpgradeData:
	# 获取升级链中当前显示的升级（下一个可购买的）
	return get_next_upgrade_in_chain(chain_name)

func is_chain_complete(chain_name: String) -> bool:
	# 检查升级链是否全部完成
	var chain = upgrade_chains.get(chain_name, [])
	for upgrade_type in chain:
		var upgrade = get_upgrade(upgrade_type)
		if upgrade and not upgrade.purchased:
			return false
	return true

func get_money_multiplier() -> int:
	# 获取当前草变钱倍率
	var multiplier = 1
	
	# 检查回收宝典升级
	if is_upgrade_purchased(UpgradeType.RECYCLING_GUIDE):
		multiplier *= 3
	
	# 检查我二哥织席贩履升级
	if is_upgrade_purchased(UpgradeType.WEAVING_SKILL):
		multiplier *= 3
	
	return multiplier

func get_grass_type_info() -> Dictionary:
	# 获取当前草类型和掉落数量
	var grass_type = "normal"
	var drop_count = 1
	
	if is_upgrade_purchased(UpgradeType.PLANTERA):
		grass_type = "plantera"
		drop_count = 6
	elif is_upgrade_purchased(UpgradeType.STARFRUIT):
		grass_type = "starfruit"
		drop_count = 2
	
	return {"type": grass_type, "drop_count": drop_count}
