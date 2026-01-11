local MonsterConfig = {}

MonsterConfig.Default = {
	Health = 100,
	WalkSpeed = 12,
	Damage = 10,
	AttackRange = 5,
	DetectionRange = 40,
	AttackCooldown = 1.5,
}

MonsterConfig.Zombie = {
	Health = 100,
	WalkSpeed = 8,
	Damage = 15,
	AttackRange = 4,
	DetectionRange = 30,
	AttackCooldown = 2.0,
	
	Animations = {
		Idle = "rbxassetid://507766388", -- Placeholder (R15 Idle)
		Walk = "rbxassetid://507777826", -- Placeholder (R15 Walk)
		Attack = "rbxassetid://507768375", -- Placeholder (R15 Attack/Swipe)
	}
}

MonsterConfig.MegaZombie = {
	Health = 1000,
	WalkSpeed = 6, -- Slower boss
	Damage = 40,
	AttackRange = 8,
	DetectionRange = 100,
	AttackCooldown = 3.0,
	
	Animations = {
		Idle = "rbxassetid://507766388",
		Walk = "rbxassetid://507777826",
		Attack = "rbxassetid://507768375",
	}
}

MonsterConfig.Spawner = {
	SpawnInterval = 5,
	BossSpawnInterval = 60, -- 1 minute for boss
	MonsterType = "Zombie"
}

return MonsterConfig
