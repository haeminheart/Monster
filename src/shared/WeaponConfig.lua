local WeaponConfig = {
	Damage = 25,
	Cooldown = 0.8,
	HitboxSize = Vector3.new(5, 5, 5), -- Slightly larger for easier hitting
	HitboxOffset = CFrame.new(0, 0, -3), -- In front of the player
	AnimationId = "rbxassetid://522635514", -- Verified R15 Sword Slash (longer than 0.04s)
}

return WeaponConfig
