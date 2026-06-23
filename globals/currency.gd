class_name Currency

enum SkillType { MINING, FISHING, WOODCUTTING, GEMS }

enum Mining { BRONZE=10, SILVER=20, GOLD=30, PLATINUM=40 }
enum Fishing { SALMON=10, TROUT=20, SHARK=30 }
enum Woodcutting { OAK=10, WILLOW=20, MAPLE=30 }
enum Gems { JADE=10, RUBY=20, DIAMOND=30, SAPPHIRE=40 }

# --- STATIC EDITOR HELPERS ---

# 1. The helper to format the string
static func _build_enum_hint(enum_dict: Dictionary) -> String:
	var parts: Array[String] = []
	for key in enum_dict:
		parts.append("%s:%d" % [key, enum_dict[key]])
	return ",".join(parts)

# 2. The master function that generates the property dictionary!
static func get_item_dropdown(skill: SkillType) -> Dictionary:
	var hint_string: String = ""
	
	match skill:
		SkillType.MINING:
			hint_string = _build_enum_hint(Mining)
		SkillType.FISHING:
			hint_string = _build_enum_hint(Fishing)
		SkillType.WOODCUTTING:
			hint_string = _build_enum_hint(Woodcutting)
		SkillType.GEMS:
			hint_string = _build_enum_hint(Gems)
			
	return {
		"name": "item_index",
		"type": TYPE_INT,
		"usage": PROPERTY_USAGE_DEFAULT, 
		"hint": PROPERTY_HINT_ENUM,      
		"hint_string": hint_string
	}
