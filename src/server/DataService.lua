local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local GameDataStore = DataStoreService:GetDataStore("MonsterGameData_v1")

local DataService = {}

-- Cache to store player data during session
local sessionData = {}

function DataService:Start()
	print("DataService Started")
	
	Players.PlayerAdded:Connect(function(player)
		self:LoadData(player)
	end)
    
    -- Handle players already in game (Studio/Hot-reload)
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(function()
            self:LoadData(player)
        end)
    end
	
	Players.PlayerRemoving:Connect(function(player)
		self:SaveData(player)
		sessionData[player] = nil
	end)
	
	-- Fail-safe for server shutdown
	game:BindToClose(function()
		for _, player in ipairs(Players:GetPlayers()) do
			self:SaveData(player)
		end
		-- Wait a bit for saves to finish
		task.wait(2)
	end)
end

function DataService:LoadData(player)
    if sessionData[player] then return end -- Already loaded
    
	local key = "Player_" .. player.UserId
	local success, data = pcall(function()
		return GameDataStore:GetAsync(key)
	end)
	
	if not success then
		warn("DataService: Failed to load data for " .. player.Name)
		data = nil
	end
	
	-- Default data
	data = data or {
		Kills = 0,
		Gold = 0,
		OwnedWeapons = {}, -- List of weapon names
		Hotbar = {} -- [slotIndex] = weaponName
	}
	
	sessionData[player] = data
	
	-- 1. Setup Leaderstats
	local leaderstats = player:FindFirstChild("leaderstats") or Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	
	local kills = leaderstats:FindFirstChild("Kills") or Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = data.Kills
	kills.Parent = leaderstats
	
	local gold = leaderstats:FindFirstChild("Gold") or Instance.new("IntValue")
	gold.Name = "Gold"
	gold.Value = data.Gold
	gold.Parent = leaderstats
	
	leaderstats.Parent = player
	
	-- 2. Setup OwnedWeapons Folder
	local ownedWeapons = player:FindFirstChild("OwnedWeapons") or Instance.new("Folder")
	ownedWeapons.Name = "OwnedWeapons"
	ownedWeapons.Parent = player
	
	-- Request InventoryService to populate items (we'll emit an event or just let it handle it)
	-- For simplicity, let's signal that data is ready
	player:SetAttribute("DataLoaded", true)
	
	print("DataService: Loaded data for " .. player.Name)
end

function DataService:SaveData(player)
	if not sessionData[player] then return end
	
	local key = "Player_" .. player.UserId
	local leaderstats = player:FindFirstChild("leaderstats")
	
	if leaderstats then
		sessionData[player].Kills = leaderstats.Kills.Value
		sessionData[player].Gold = leaderstats.Gold.Value
	end
	
	-- InventoryService will update sessionData.OwnedWeapons and Hotbar before we save
	-- OR we grab them here. Let's grab them here for robustness.
	local ownedFolder = player:FindFirstChild("OwnedWeapons")
	if ownedFolder then
		local weapons = {}
		for _, tool in ipairs(ownedFolder:GetChildren()) do
			local dur = tool:FindFirstChild("Durability")
			local idVal = tool:FindFirstChild("UniqueID")
			table.insert(weapons, {
				Name = tool.Name,
				ID = idVal and idVal.Value or nil,
				Durability = dur and dur.Value or 100,
				Enchant = tool:GetAttribute("EnchantEffect")
			})
		end
		sessionData[player].OwnedWeapons = weapons
	end
	
	-- We'll need a way to get Hotbar mapping from InventoryService. 
	-- Let's just use a Remote or Attribute for now, or just let InventoryService push updates.
	-- Actually, let's provide a getter/setter.
	
	local success, err = pcall(function()
		GameDataStore:SetAsync(key, sessionData[player])
	end)
	
	if success then
		print("DataService: Saved data for " .. player.Name)
	else
		warn("DataService: Error saving data for " .. player.Name .. ": " .. tostring(err))
	end
end

function DataService:GetSessionData(player)
	return sessionData[player]
end

function DataService:UpdateHotbarData(player, hotbarMapping)
	if sessionData[player] then
		sessionData[player].Hotbar = hotbarMapping
	end
end

return DataService
