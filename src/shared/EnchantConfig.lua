local EnchantConfig = {
	Fire = {
		Price = 1000,
		Color = Color3.fromRGB(255, 100, 0),
		Duration = 5,
		DamagePerSecond = 10,
		Description = "5초 동안 지속적인 화상 피해를 입힙니다.",
		Particle = {
			Texture = "rbxassetid://244432104", -- Standard fire
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1.2)}),
			Rate = 40,
			Speed = NumberRange.new(1, 3),
			Lifetime = NumberRange.new(0.5, 1),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
			Spread = 45
		}
	},
	Ice = {
		Price = 1200,
		Color = Color3.fromRGB(150, 220, 255),
		Duration = 10,
		SlowAmount = 0.5,
		Description = "10초 동안 적의 이동 속도를 50% 감소시킵니다.",
		Particle = {
			Texture = "rbxassetid://302322125", -- Sparkles/Ice
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)}),
			Rate = 30,
			Speed = NumberRange.new(0.5, 2),
			Lifetime = NumberRange.new(1, 1.5),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1)}),
		}
	},
	Electric = {
		Price = 1500,
		Color = Color3.fromRGB(255, 255, 100),
		StunChance = 100,
		StunDuration = 10,
		Description = "100% 확률로 적을 10초 동안 기절시킵니다.",
		Particle = {
			Texture = "rbxassetid://242911609", 
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 0)}),
			Rate = 25,
			Speed = NumberRange.new(0, 0),
			Lifetime = NumberRange.new(0.3, 0.6),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})
		}
	},
	Poison = {
		Price = 2000,
		Color = Color3.fromRGB(100, 255, 100),
		Duration = 10,
		TotalDamage = 150,
		Description = "10초 동안 강력한 수치로 서서히 생명력을 깎아냅니다.",
		Particle = {
			Texture = "rbxassetid://315757041",
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)}),
			Rate = 20,
			Speed = NumberRange.new(1, 2),
			Lifetime = NumberRange.new(1, 1.5),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
			Spread = 60
		}
	}
}

return EnchantConfig
