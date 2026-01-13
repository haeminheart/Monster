local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Tool = script.Parent
local WeaponConfigModule = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))
local WeaponConfig = WeaponConfigModule[Tool.Name] or WeaponConfigModule.Sword
local Remote = Tool:WaitForChild("RemoteEvent")
local InventoryRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("InventoryRemote")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerDir = ServerScriptService:WaitForChild("Server")
local InventoryService = require(ServerDir:WaitForChild("InventoryService"))
local MonsterService = require(ServerDir:WaitForChild("MonsterService"))

local WeaponHandler = {}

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
	local hitboxSize = Vector3.new(WeaponConfig.HitboxSize.X, swordLength + WeaponConfig.HitboxSize.Y, WeaponConfig.HitboxSize.Z)
	
	-- [NEW] Apply Range Buff if active
	local rangeBuff = character:FindFirstChild("RangeBuff")
	if rangeBuff and rangeBuff:IsA("NumberValue") then
		hitboxSize *= rangeBuff.Value
		print("RANGE BUFF ACTIVE! Multiplied Size:", hitboxSize)
	end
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
			
			-- 3. Deal Damage via MonsterService to apply Enchantments
			local finalDamage = WeaponConfig.Damage
			local powerBuff = character:FindFirstChild("PowerBuff")
			if powerBuff and powerBuff:IsA("NumberValue") then
				finalDamage *= powerBuff.Value
				print("POWER BUFF ACTIVE! Multiplied Damage:", finalDamage)
			end
			
			MonsterService:HitMonster(part.Parent, finalDamage, player, Tool)
			print("Hit " .. part.Parent.Name .. " (Enchantments applied if any)")
			
			-- [NEW] Decrease Durability
			local uniqueId = Tool:FindFirstChild("UniqueID")
			if uniqueId then
				local ownedWeapons = player:FindFirstChild("OwnedWeapons")
				local sourceTool = nil
				if ownedWeapons then
					for _, t in ipairs(ownedWeapons:GetChildren()) do
						local tid = t:FindFirstChild("UniqueID")
						if tid and tid.Value == uniqueId.Value then
							sourceTool = t
							break
						end
					end
				end
				
				if sourceTool then
					local dur = sourceTool:FindFirstChild("Durability")
					if dur then
						dur.Value -= 1
						print("Durability: " .. dur.Value)
						if dur.Value <= 0 then
							InventoryService:BreakTool(player, sourceTool)
							return -- Stop processing hits if broken
						end
					end
				end
			end
			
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
