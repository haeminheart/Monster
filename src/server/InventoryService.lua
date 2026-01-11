local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local StarterPack = game:GetService("StarterPack")

local InventoryRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("InventoryRemote")

local InventoryService = {}

-- Store slot mapping: player -> { [slotIndex] = ToolInstance }
local playerSlots = {}

function InventoryService:Start()
	print("InventoryService Started")
	
	InventoryRemote.OnServerEvent:Connect(function(player, action, ...)
		if action == "AssignSlot" then
			self:AssignSlot(player, ...)
		elseif action == "EquipSlot" then
			self:EquipSlot(player, ...)
		end
	end)
	
	Players.PlayerAdded:Connect(function(player)
		-- 1. Create OwnedWeapons container
		local ownedWeapons = Instance.new("Folder")
		ownedWeapons.Name = "OwnedWeapons"
		ownedWeapons.Parent = player
		
		-- 2. Give Starter Sword
		task.wait(1)
		local starterSword = StarterPack:FindFirstChild("Sword")
		if starterSword then
			local tool = starterSword:Clone()
			local id = Instance.new("StringValue")
			id.Name = "UniqueID"
			id.Value = "STARTER_SWORD"
			id.Parent = tool
			tool.Parent = ownedWeapons
			
			-- 3. Auto-assign to Slot 1
			self:AssignSlot(player, 1, tool)
		end
	end)
	
	Players.PlayerRemoving:Connect(function(player)
		playerSlots[player] = nil
	end)
end

function InventoryService:AssignSlot(player, slotIndex, tool)
	if not slotIndex or slotIndex < 1 or slotIndex > 9 then return end
	
	-- Verify ownership
	local ownedWeapons = player:FindFirstChild("OwnedWeapons")
	if not ownedWeapons or not tool or tool.Parent ~= ownedWeapons then
		warn("InventoryService: Player " .. player.Name .. " does not own tool " .. tostring(tool))
		return
	end
	
	if not playerSlots[player] then
		playerSlots[player] = {}
	end
	
	playerSlots[player][slotIndex] = tool
	print("InventoryService: Assigned " .. tool.Name .. " to slot " .. slotIndex .. " for " .. player.Name)
	
	-- Notify client of update
	InventoryRemote:FireClient(player, "SlotUpdated", slotIndex, tool)
end

function InventoryService:EquipSlot(player, slotIndex)
	local character = player.Character
	local humanoid = character and character:FindFirstChild("Humanoid")
	if not humanoid then return end
	
	-- Unequip current tool
	humanoid:UnequipTools()
	
	-- Clean up backpack (remove all clones)
	for _, item in ipairs(player.Backpack:GetChildren()) do
		if item:IsA("Tool") then
			item:Destroy()
		end
	end
	
	if not slotIndex then return end -- Just unequipped
	
	local tool = playerSlots[player] and playerSlots[player][slotIndex]
	if tool and tool:IsDescendantOf(player.OwnedWeapons) then
		local equippedTool = tool:Clone()
		equippedTool.Parent = player.Backpack
		humanoid:EquipTool(equippedTool)
	else
		warn("InventoryService: No tool in slot " .. slotIndex .. " for " .. player.Name)
	end
end

return InventoryService
