local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Tool = script.Parent
local WeaponConfigModule = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))
local WeaponConfig = WeaponConfigModule[Tool.Name] or WeaponConfigModule.Sword
local Remote = Tool:WaitForChild("RemoteEvent")

local Player = Players.LocalPlayer
local Character = nil
local Animator = nil
local AttackTrack = nil
local isCooldown = false

-- Runs when the tool is equipped
Tool.Equipped:Connect(function()
	print("SwordClient: Equipped")
	Character = Player.Character
	if not Character then return end
	
	local humanoid = Character:WaitForChild("Humanoid", 3)
	if humanoid then
		Animator = humanoid:WaitForChild("Animator", 3)
		if Animator then
			-- Load animation once
			if not AttackTrack then
				local anim = Instance.new("Animation")
				anim.AnimationId = WeaponConfig.AnimationId
				AttackTrack = Animator:LoadAnimation(anim)
				AttackTrack.Priority = Enum.AnimationPriority.Action
				
				-- Wait a split second for length to load from cloud
				task.delay(0.5, function()
					print("DEBUG_V2: Animation is ready! Length is:", AttackTrack.Length)
				end)
			end
		end
	end
end)

-- Runs when the player clicks
Tool.Activated:Connect(function()
	if isCooldown then return end
	isCooldown = true
	print("SwordClient: Activated (Swing)")
	
	-- 1. Calculate Buffs
	local animSpeed = 1
	local cooldownMultiplier = 1
	
	local speedBuff = Character and Character:FindFirstChild("SpeedBuff")
	if speedBuff and speedBuff:IsA("NumberValue") then
		cooldownMultiplier = speedBuff.Value -- e.g. 0.5
		animSpeed = 1 / cooldownMultiplier -- e.g. 2.0x speed
		print("DEBUG: Attack Speed Boost Active! Speed:", animSpeed)
	end

	-- 2. Play Animation
	if AttackTrack then
		AttackTrack:AdjustSpeed(animSpeed)
		AttackTrack:Play()
	else
		warn("SwordClient: No AttackTrack found!")
	end
	
	-- 3. Inform Server
	Remote:FireServer()
	
	-- 4. Cooldown
	task.wait(WeaponConfig.Cooldown * cooldownMultiplier)
	isCooldown = false
end)
