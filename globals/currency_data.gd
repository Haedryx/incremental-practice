@tool
class_name CurrencyData
extends Resource

@export var name: String = ""

# Triggers an inspector refresh whenever you change the skill type
@export var skill_type: Currency.SkillType = Currency.SkillType.MINING:
	set(value):
		if skill_type != value:
			skill_type = value
			item_index = 0 # Prevent out-of-bounds errors
			notify_property_list_changed() 

# Hidden from standard export so we can manually draw it as a dynamic dropdown
var item_index: int = 0

@export_group("Balances")
@export var current_amount: float = 0.0
@export var max_amount: float = 1000.0

@export_group("Auto Collection")
@export var is_unlocked: bool = false
@export var auto_collect_amount: float = 0.0
@export var auto_collect_interval: float = 1.0 # In seconds

@export_group("Upgrades")
@export var upgrade_level: int = 0
@export var upgrade_tiers: Array = []

@export_group("Item Index")

# Manually tell Godot how to display item_index in the inspector
func _get_property_list() -> Array:
	var properties: Array = []
	var hint_string_for_enum: String = ""
	
	match skill_type:
		Currency.SkillType.MINING:
			hint_string_for_enum = _build_enum_hint(Currency.Mining)
		Currency.SkillType.FISHING:
			hint_string_for_enum = _build_enum_hint(Currency.Fishing)
		Currency.SkillType.WOODCUTTING:
			hint_string_for_enum = _build_enum_hint(Currency.Woodcutting)
		Currency.SkillType.GEMS:
			hint_string_for_enum = _build_enum_hint(Currency.Gems)
			
	properties.append({
		"name": "item_index",
		"type": TYPE_INT,
		"usage": PROPERTY_USAGE_DEFAULT, # Makes it save properly and show in inspector
		"hint": PROPERTY_HINT_ENUM,      # Tells the inspector to render a dropdown
		"hint_string": hint_string_for_enum
	})
	
	return properties

# Internal timer for delta accumulation (not exported to the inspector)
var tick_progress: float = 0.0

func add_amount(value: float) -> void:
	current_amount = clamp(current_amount + value, 0.0, max_amount)

# Helper function to build the explicit ID string for Godot's inspector
func _build_enum_hint(enum_dict: Dictionary) -> String:
	var parts: Array[String] = []
	for key in enum_dict:
		# Formats as "NAME:ID" (e.g., "SILVER:20")
		parts.append("%s:%d" % [key, enum_dict[key]])
	return ",".join(parts)
