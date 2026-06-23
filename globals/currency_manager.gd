extends Node

var registry: Dictionary = {}

var global_multiplier: float = 1.0
var skill_multipliers: Dictionary = {}
var item_multipliers: Dictionary = {}
var upgrade_levels: Dictionary = {}

const SAVE_PATH = "user://economy_save.dat"
@export var enable_saving: bool = true

func _ready() -> void:
	# Call your directory loader right when the manager boots up!
	_load_currencies_from_dir("res://resources/")
	load_game()

# --- DIRECTORY SCANNER ---
func _load_currencies_from_dir(path: String) -> void:
	if not path.ends_with("/"):
		path += "/"
		
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				_load_currencies_from_dir(path + file_name + "/")
			elif file_name.ends_with(".tres") or file_name.ends_with(".res"):
				var res = load(path + file_name)
				if res is CurrencyData:
					register_currency(res)
			file_name = dir.get_next()
		dir.list_dir_end()
	else:
		push_error("An error occurred when trying to access the path: " + path)

# --- CURRENCY REGISTRATION & EARNING ---
func register_currency(resource: CurrencyData) -> void:
	var skill = resource.skill_type
	var id = resource.item_index
	
	if not registry.has(skill):
		registry[skill] = {}
		skill_multipliers[skill] = 1.0
		item_multipliers[skill] = {}
		
	registry[skill][id] = resource
	
	if not item_multipliers[skill].has(id):
		item_multipliers[skill][id] = 1.0

func earn(skill: Currency.SkillType, item_id: int, base_amount: float = 1.0) -> void:
	if registry.has(skill) and registry[skill].has(item_id):
		var total_mult = global_multiplier * skill_multipliers[skill] * item_multipliers[skill][item_id]
		var total_earned: float = base_amount * total_mult
		
		var resource: CurrencyData = registry[skill][item_id] 
		resource.add_amount(total_earned)
		
		print("Earned %s %s. Total: %s" % [total_earned, resource.name, resource.current_amount])
	else:
		push_error("Currency not found for Skill: %s, Item ID: %s" % [skill, item_id])

# --- COSTS & SPENDING ---
func can_afford(costs: Array) -> bool:
	for cost in costs:
		var skill = cost[0]
		var item = cost[1]
		var amount = cost[2]
		
		if not registry.has(skill) or not registry[skill].has(item) or registry[skill][item].current_amount < amount:
			return false
	return true

func spend(costs: Array) -> void:
	for cost in costs:
		registry[cost[0]][cost[1]].add_amount(-cost[2])

# --- UPGRADE LOGIC ---
func _apply_reward(skill: Currency.SkillType, item_id: int, reward_data: Array) -> void:
	var type = reward_data[0]
	var amount = reward_data[1]
	
	if type == UpgradeDB.RewardType.MULTIPLIER:
		item_multipliers[skill][item_id] += amount
		
	elif type == UpgradeDB.RewardType.AUTO_COLLECT:
		var res = registry[skill][item_id]
		res.auto_collect_amount += amount
		
		# Automatically unlock the resource if they buy an auto-miner for it!
		if not res.is_unlocked and res.auto_collect_amount > 0:
			res.is_unlocked = true

func purchase_upgrade(upgrade_id: String) -> void:
	if not UpgradeDB.Upgrades.has(upgrade_id): return
	
	var db_entry = UpgradeDB.Upgrades[upgrade_id]
	var current_level = upgrade_levels.get(upgrade_id, 0)
	
	if current_level >= db_entry["tiers"].size():
		print("Upgrade Maxed!")
		return
		
	var tier_data = db_entry["tiers"][current_level]
	var costs = tier_data[0]
	var reward = tier_data[1]
	
	if can_afford(costs):
		spend(costs)
		_apply_reward(db_entry["skill"], db_entry["item"], reward)
		
		upgrade_levels[upgrade_id] = current_level + 1
		print("Upgraded %s to Level %s!" % [upgrade_id, current_level + 1])
	else:
		print("Cannot afford %s Level %s!" % [upgrade_id, current_level + 1])

# --- AUTO COLLECTION LOOP ---
func _physics_process(delta: float) -> void:
	for skill in registry:
		for item_id in registry[skill]:
			var res: CurrencyData = registry[skill][item_id]
			
			if res.is_unlocked and res.auto_collect_amount > 0:
				res.tick_progress += delta
				if res.tick_progress >= res.auto_collect_interval:
					var ticks_completed: int = floor(res.tick_progress / res.auto_collect_interval)
					res.tick_progress -= (ticks_completed * res.auto_collect_interval)
					earn(skill, item_id, res.auto_collect_amount * ticks_completed)

# --- SAVE / LOAD SYSTEM ---
func save_game() -> void:
	if not enable_saving: return
	
	var save_data: Dictionary = {
		"amounts": {},
		"upgrade_levels": upgrade_levels
	}
	
	for skill in registry:
		save_data["amounts"][skill] = {}
		for item in registry[skill]:
			save_data["amounts"][skill][item] = registry[skill][item].current_amount
			
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_var(save_data)
	print("Game Saved Successfully!")

func _notification(notif: int) -> void:
	# Triggered when the player clicks the 'X' on the game window
	if notif == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
		

func load_game() -> void:
	if not enable_saving or not FileAccess.file_exists(SAVE_PATH):
		print("Starting fresh game (No save found or saving disabled).")
		return
		
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var save_data: Dictionary = file.get_var()
	
	# 1. Load the amounts
	var loaded_amounts = save_data.get("amounts", {})
	for skill in loaded_amounts:
		for item in loaded_amounts[skill]:
			if registry.has(skill) and registry[skill].has(item):
				registry[skill][item].current_amount = loaded_amounts[skill][item]
				
	# 2. Load the levels
	upgrade_levels = save_data.get("upgrade_levels", {})
	
	# 3. Dynamically recalculate all stats based on purchased levels!
	for upgrade_id in upgrade_levels:
		if UpgradeDB.Upgrades.has(upgrade_id):
			var db_entry = UpgradeDB.Upgrades[upgrade_id]
			var saved_level = upgrade_levels[upgrade_id]
			
			for i in range(saved_level):
				var reward = db_entry["tiers"][i][1]
				_apply_reward(db_entry["skill"], db_entry["item"], reward)
				
func wipe_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var dir = DirAccess.open("user://")
		dir.remove("economy_save.dat")
		print("Save file deleted! Restart the game for a fresh state.")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F12:
		wipe_save()
		get_tree().quit()
