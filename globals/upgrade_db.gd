class_name UpgradeDB

enum RewardType { MULTIPLIER, AUTO_COLLECT }

const Upgrades: Dictionary = {
	"bronze_production_buff": {
		"skill": Currency.SkillType.MINING,
		"item": Currency.Mining.BRONZE,
		"tiers": [
			# Tier 1: Costs 20 Bronze AND 10 Silver. Reward: +0.15 Multiplier
			[ 
				[
					[Currency.SkillType.MINING, Currency.Mining.BRONZE, 20.0],
					[Currency.SkillType.MINING, Currency.Mining.SILVER, 10.0], 
				], 
				[RewardType.MULTIPLIER, 0.15] 
			],
			
			# Tier 2: Costs 50 Gold. Reward: +0.30 Multiplier
			[ 
				[
					[Currency.SkillType.MINING, Currency.Mining.GOLD, 50.0]
				], 
				[RewardType.MULTIPLIER, 0.30] 
			],
		]
	},
	"bronze_auto_miner": {
		"skill": Currency.SkillType.MINING,
		"item": Currency.Mining.BRONZE,
		"tiers": [
			# Tier 1: Costs 20 Bronze. Reward: +1.0 Auto-Collect per tick
			[ 
				[
					[Currency.SkillType.MINING, Currency.Mining.BRONZE, 20.0],
				], 
				[RewardType.AUTO_COLLECT, 1.0] 
			],
			
			# Tier 2: Costs 50 Bronze. Reward: +2.0 Auto-Collect per tick
			[ 
				[
					[Currency.SkillType.MINING, Currency.Mining.BRONZE, 50.0],
				], 
				[RewardType.AUTO_COLLECT, 2.0] 
			],
		]
	}
}
