local PowerupConfig = {
	Types = {
		Speed = {
			Name = "SpeedBoost",
			Color = Color3.fromRGB(0, 255, 255), -- Cyan
			Duration = 10,
			Value = 32, -- New WalkSpeed
			AttackSpeedValue = 0.5, -- New: Half cooldown (2x speed)
            Icon = "⚡"
		},
		Power = {
			Name = "PowerBoost",
			Color = Color3.fromRGB(255, 0, 0), -- Red
			Duration = 10,
			Value = 2, -- Damage Multiplier
            Icon = "🔥"
		},
		Jump = {
			Name = "JumpBoost",
			Color = Color3.fromRGB(0, 255, 0), -- Green
			Duration = 10,
			Value = 100, -- New JumpPower (Standard is 50)
            Icon = "🚀"
		},
		Range = {
			Name = "RangeBoost",
			Color = Color3.fromRGB(255, 255, 0), -- Yellow
			Duration = 10,
			Value = 2, -- Range Multiplier
            Icon = "📏"
		}
	},
	SpawnInterval = 15,
	RespawnTime = 30
}

return PowerupConfig
