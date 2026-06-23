@tool
extends Button
class_name EarnButton

# 1. The Setter
@export var skill_type: Currency.SkillType = Currency.SkillType.MINING:
	set(value):
		if skill_type != value:
			skill_type = value
			notify_property_list_changed()

# 2. The Hidden Variable
var item_index: int = 0
@export var base_earn_amount: float = 1.0

# 3. The One-Line Property Generator!
func _get_property_list() -> Array:
	return [ Currency.get_item_dropdown(skill_type) ]

# 4. The Gameplay Logic
func _on_pressed() -> void:
	# CRITICAL: Because this is a @tool script, it runs in the editor.
	# We must prevent the button from trying to mine ores while you are just clicking around in the editor UI!
	if Engine.is_editor_hint(): 
		return
		
	CurrencyManager.earn(skill_type, item_index, base_earn_amount)

#	ADDITIONAL INFORMATION: 
	#	Whenever you add a new script that needs this dynamic dropdown you just paste those same quick lines 
	#	(the setter, the hidden variable, and the one-line _get_property_list()).
	#
	#	If you ever add a new skill (like FARMING), 
	#	you only have to update the match statement in the Currency class.
