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

Tool.Equipped:Connect(function()
	print(Tool.Name .. " equipped")
	Character = Player.Character
	if not Character then return end
	
	local humanoid = Character:WaitForChild("Humanoid", 3)
	if humanoid then
		Animator = humanoid:WaitForChild("Animator", 3)
		if Animator then
			if not AttackTrack then
				local anim = Instance.new("Animation")
				anim.AnimationId = WeaponConfig.AnimationId
				AttackTrack = Animator:LoadAnimation(anim)
				AttackTrack.Priority = Enum.AnimationPriority.Action
			end
		end
	end
end)

Tool.Activated:Connect(function()
	if isCooldown then return end
	isCooldown = true
	
	local animSpeed = 1
	local cooldownMultiplier = 1
	
	local speedBuff = Character and Character:FindFirstChild("SpeedBuff")
	if speedBuff and speedBuff:IsA("NumberValue") then
		cooldownMultiplier = speedBuff.Value
		animSpeed = 1 / cooldownMultiplier
	end

	if AttackTrack then
		AttackTrack:AdjustSpeed(animSpeed)
		AttackTrack:Play()
	end
	
	Remote:FireServer()
	
	task.wait(WeaponConfig.Cooldown * cooldownMultiplier)
	isCooldown = false
end)
