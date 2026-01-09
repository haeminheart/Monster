local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WeaponConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))

local Tool = script.Parent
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
	
	-- 1. Play Animation
	if AttackTrack then
		AttackTrack:Play()
	else
		warn("SwordClient: No AttackTrack found!")
	end
	
	-- 2. Inform Server
	Remote:FireServer()
	
	-- 3. Cooldown
	task.wait(WeaponConfig.Cooldown)
	isCooldown = false
end)
