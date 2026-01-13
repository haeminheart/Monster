local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local StarterPack = game:GetService("StarterPack")
local WeaponConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))

local InventoryRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("InventoryRemote")

local InventoryService = {}

-- Store slot mapping: player -> { [slotIndex] = ToolInstance }
local playerSlots = {}

function InventoryService:Start()
	print("InventoryService Started")
	
	local DataService = require(script.Parent:WaitForChild("DataService"))
	
	InventoryRemote.OnServerEvent:Connect(function(player, action, ...)
		if action == "AssignSlot" then
			self:AssignSlot(player, ...)
			
			-- Update DataService for saving
			local mapping = {}
			if playerSlots[player] then
				for slot, tool in pairs(playerSlots[player]) do
					local idVal = tool:FindFirstChild("UniqueID")
					mapping[tostring(slot)] = idVal and idVal.Value or tool.Name
				end
			end
			DataService:UpdateHotbarData(player, mapping)
		elseif action == "EquipSlot" then
			self:EquipSlot(player, ...)
		elseif action == "BreakTool" then
			self:BreakTool(player, ...)
		end
	end)
	
	Players.PlayerAdded:Connect(function(player)
		self:InitializePlayer(player, DataService)
	end)
    
    -- Handle existing players
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(function()
            self:InitializePlayer(player, DataService)
        end)
    end
	
	Players.PlayerRemoving:Connect(function(player)
		playerSlots[player] = nil
	end)
end

function InventoryService:InitializePlayer(player, DataService)
    if player:GetAttribute("InventoryInitialized") then return end
    player:SetAttribute("InventoryInitialized", true)
    
    -- Wait for DataLoaded attribute (set by DataService)
    task.spawn(function()
        local timeout = 20
        local elapsed = 0
        while not player:GetAttribute("DataLoaded") do
            task.wait(0.1)
            elapsed += 0.1
            if not player.Parent or elapsed > timeout then return end
        end
        
        local data = DataService:GetSessionData(player)
        if not data then return end
        
        local ownedFolder = player:WaitForChild("OwnedWeapons", 5)
        if not ownedFolder then return end
        
        -- 1. Restore Owned Weapons
        -- If no weapons (new player), give starter sword
        if #data.OwnedWeapons == 0 then
            local starter = StarterPack:FindFirstChild("Sword")
            if starter then
                local tool = self:GiveTool(player, starter)
                self:AssignSlot(player, 1, tool)
                DataService:UpdateHotbarData(player, {["1"] = "Sword"})
            end
        else
            -- Restore from list
            local createdTools = {}
            for _, weaponData in ipairs(data.OwnedWeapons) do
                local weaponName = (type(weaponData) == "table") and weaponData.Name or weaponData
                local durability = (type(weaponData) == "table") and weaponData.Durability or nil
                local enchant = (type(weaponData) == "table") and weaponData.Enchant or nil
                local savedId = (type(weaponData) == "table") and weaponData.ID or nil
                
                local serverTools = game:GetService("ServerStorage"):FindFirstChild("Tools")
                local template = (serverTools and serverTools:FindFirstChild(weaponName)) or StarterPack:FindFirstChild(weaponName)
                
                if template then
                    local tool = self:GiveTool(player, template, durability, enchant, savedId)
                    table.insert(createdTools, tool)
                end
            end
            
            -- 2. Restore Hotbar Assignments
            if data.Hotbar then
                for slotStr, weaponIdOrName in pairs(data.Hotbar) do
                    local slotIndex = tonumber(slotStr)
                    -- Find the tool by ID (preferred) or Name (fallback)
                    for _, tool in ipairs(createdTools) do
                        local idVal = tool:FindFirstChild("UniqueID")
                        if (idVal and idVal.Value == weaponIdOrName) or (tool.Name == weaponIdOrName) then
                            self:AssignSlot(player, slotIndex, tool)
                            -- CRITICAL: Prevent same tool from being used for multiple slots unless intended
                            -- But here we actually want to avoid reusing instances if we have duplicates.
                            -- We remove it from the temporarily created list if it's already used.
                            for i, v in ipairs(createdTools) do
                                if v == tool then
                                    table.remove(createdTools, i)
                                    break
                                end
                            end
                            break
                        end
                    end
                end
            end
        end
    end)
end

function InventoryService:GiveTool(player, template, durability, enchant, savedId)
	local ownedFolder = player:FindFirstChild("OwnedWeapons")
	if not ownedFolder then return end
	
	local tool = template:Clone()
	local id = tool:FindFirstChild("UniqueID")
	if not id then
		id = Instance.new("StringValue")
		id.Name = "UniqueID"
		id.Value = savedId or game:GetService("HttpService"):GenerateGUID(false)
		id.Parent = tool
	end
	
	-- Update ID if restoring from data
	if type(durability) == "string" then -- If we used a legacy hack, skip, but here let's assume third param is enchant
	end
	
	-- [NEW] Add Durability
	local config = WeaponConfig[tool.Name]
	local maxDur = config and config.MaxDurability or 100
	
	local durVal = Instance.new("NumberValue")
	durVal.Name = "Durability"
	durVal.Value = durability or maxDur
	durVal.Parent = tool
	
	if enchant then
		local EnchantService = require(script.Parent:WaitForChild("EnchantService"))
		task.delay(0.1, function()
			EnchantService:ApplyEnchantVisuals(tool, enchant)
		end)
	end
	
	tool.Parent = ownedFolder
	return tool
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

function InventoryService:BreakTool(player, tool)
	if tool and tool.Parent == player:FindFirstChild("OwnedWeapons") then
		print("InventoryService: Tool " .. tool.Name .. " broke for " .. player.Name)
		-- If equipped, unequip first
		local char = player.Character
		if char and char:FindFirstChild(tool.Name) then
			char:FindFirstChild(tool.Name):Destroy()
		end
		tool:Destroy()
		
		-- Notify client to refresh
		InventoryRemote:FireClient(player, "Refresh")
	end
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
