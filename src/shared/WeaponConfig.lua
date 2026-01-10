local WeaponConfig = {
	Sword = {
		Damage = 25,
		Cooldown = 0.8,
		HitboxSize = Vector3.new(5, 5, 5),
		AnimationId = "rbxassetid://522635514", -- R15 Sword Slash
	},
	Axe = {
		Damage = 50, -- Double damage
		Cooldown = 1.5, -- Slower
		HitboxSize = Vector3.new(7, 7, 7), -- Larger hitbox
		AnimationId = "rbxassetid://522635514", -- Temporary: Use same animation for now
	}
}

return WeaponConfig
