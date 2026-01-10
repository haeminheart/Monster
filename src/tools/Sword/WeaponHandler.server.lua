local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local WeaponConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))

local Tool = script.Parent
local Remote = Tool:WaitForChild("RemoteEvent")

local WeaponHandler = {}

-- [AUTO-SETUP] Create Handle if missing
if not Tool:FindFirstChild("Handle") then
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.5, 4, 0.5)
	handle.Color = Color3.new(0.8, 0.8, 0.8) -- Grey/Silver
	handle.Material = Enum.Material.Metal
	handle.Position = Vector3.new(0, 5, 0)
	handle.Parent = Tool
	print("WeaponHandler: Auto-created Handle for Sword")
end

-- Function to handle attack
function WeaponHandler:OnAttack(player)
	local character = player.Character
	if not character then return end
	
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end
	
	local handle = Tool:FindFirstChild("Handle")
	if not handle then return end
	
	-- 1. Calculate Dynamic Hitbox based on Handle (Sword) size
	local swordLength = handle.Size.Y
	local hitboxSize = Vector3.new(WeaponConfig.HitboxSize.X, swordLength + 1, WeaponConfig.HitboxSize.Z)
	
	-- Position the hitbox at the center of the blade (Handle's top half)
	local hitboxCFrame = handle.CFrame * CFrame.new(0, 0, 0) 
	
	-- [DEBUG] Visualize Hitbox
	local visualBox = Instance.new("Part")
	visualBox.Name = "HitboxVisual"
	visualBox.Size = hitboxSize
	visualBox.CFrame = hitboxCFrame
	visualBox.Anchored = true
	visualBox.CanCollide = false
	visualBox.CanQuery = false
	visualBox.Transparency = 0.5
	visualBox.Color = Color3.new(1, 0.5, 0) -- Orange for Dynamic
	visualBox.Material = Enum.Material.ForceField
	visualBox.Parent = workspace
	Debris:AddItem(visualBox, 0.4)
	
	-- 2. Use OverlapParams to detect parts in that box
	local overlapParams = OverlapParams.new()
	overlapParams.FilterDescendantsInstances = {character} -- Ignore self
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	
	local parts = workspace:GetPartBoundsInBox(hitboxCFrame, hitboxSize, overlapParams)
	local hitHumanoids = {} -- To avoid hitting the same monster multiple times in one swing
	
	for _, part in ipairs(parts) do
		local hum = part.Parent:FindFirstChild("Humanoid")
		if hum and hum.Health > 0 and not hitHumanoids[hum] then
			hitHumanoids[hum] = true
			
			-- [NEW] Tag the humanoid for the kill counter
			self:TagHumanoid(hum, player)
			
			-- 3. Deal Damage
			hum:TakeDamage(WeaponConfig.Damage)
			print("Hit " .. part.Parent.Name .. " for " .. WeaponConfig.Damage .. " damage!")
			
			-- 4. Play Hit Sound (Optional)
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://131237241" -- Slash impact sound
			sound.Parent = rootPart
			sound:Play()
			Debris:AddItem(sound, 1)
		end
	end
end

-- [NEW] Function to tag humanoids for kill credit
function WeaponHandler:TagHumanoid(humanoid, player)
	-- Remove old tag if exists
	local existingTag = humanoid:FindFirstChild("creator")
	if existingTag then
		existingTag:Destroy()
	end
	
	-- Create new tag
	local tag = Instance.new("ObjectValue")
	tag.Name = "creator"
	tag.Value = player
	tag.Parent = humanoid
	
	-- Cleanup tag after a few seconds if no more hits
	Debris:AddItem(tag, 3)
end

-- Listen for Client request
Remote.OnServerEvent:Connect(function(player)
	print("Server received attack request from " .. player.Name)
	WeaponHandler:OnAttack(player)
end)
