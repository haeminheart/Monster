local WeaponConfig = {
	Sword = {
		Damage = 25,
		Cooldown = 0.8,
		HitboxSize = Vector3.new(5, 5, 5),
		AnimationId = "rbxassetid://522635514", -- R15 Sword Slash
		Price = 0, -- Starter weapon
		MaxDurability = 100,
	},
	Axe = {
		Damage = 50, -- Double damage
		Cooldown = 1.5, -- Slower
		HitboxSize = Vector3.new(7, 7, 7), -- Larger hitbox
		AnimationId = "rbxassetid://522635514", -- Temporary: Use same animation for now
		Price = 500,
		MaxDurability = 50,
	},
	Spear = {
		Damage = 10,
		Cooldown = 0.5,
		HitboxSize = Vector3.new(4, 5, 15), -- Range increased from 12 to 15
		AnimationId = "rbxassetid://522635514", -- Thrust would be better, but slash for now
		Price = 750,
		MaxDurability = 75,
	}
}

return WeaponConfig
