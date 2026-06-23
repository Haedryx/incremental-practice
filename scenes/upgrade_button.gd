extends Button
class_name UpgradeButton

# Now, EVERY instance of this button gets its own unique ID!
@export var upgrade_id: String = ""

func _ready() -> void:
	# Optional: Automatically update the button's text when it loads!
	if UpgradeDB.Upgrades.has(upgrade_id):
		text = upgrade_id.capitalize()

func _on_pressed() -> void:
	if upgrade_id != "":
		CurrencyManager.purchase_upgrade(upgrade_id)
	else:
		push_error("UpgradeButton pressed, but no upgrade_id was assigned!")
