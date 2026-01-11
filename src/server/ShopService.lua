local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterPack = game:GetService("StarterPack")
local Players = game:GetService("Players")

local WeaponConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))
local ShopRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ShopRemote")

local ShopService = {}

function ShopService:Start()
	print("ShopService Started")
	
	ShopRemote.OnServerEvent:Connect(function(player, weaponName)
		self:ProcessPurchase(player, weaponName)
	end)
end

function ShopService:ProcessPurchase(player, weaponName)
	local config = WeaponConfig[weaponName]
	if not config then
		warn("ShopService: Invalid weapon name " .. tostring(weaponName))
		return
	end
	
	local leaderstats = player:FindFirstChild("leaderstats")
	local kills = leaderstats and leaderstats:FindFirstChild("Kills")
	
	if not kills then
		warn("ShopService: Leaderstats or Kills not found for " .. player.Name)
		return
	end
	
	-- 1. Setup OwnedWeapons container
	local ownedWeapons = player:FindFirstChild("OwnedWeapons")
	if not ownedWeapons then
		ownedWeapons = Instance.new("Folder")
		ownedWeapons.Name = "OwnedWeapons"
		ownedWeapons.Parent = player
	end
	
	-- 2. Check price
	if kills.Value >= config.Price then
		-- Deduct price
		kills.Value -= config.Price
		
		-- 3. Give Tool
		-- Premium tools are now in ServerStorage.Tools
		local serverTools = ServerStorage:FindFirstChild("Tools")
		local toolTemplate = (serverTools and serverTools:FindFirstChild(weaponName)) or StarterPack:FindFirstChild(weaponName)
		
		if toolTemplate then
			local newTool = toolTemplate:Clone()
			
			-- Give unique ID to identify duplicates
			local uniqueId = Instance.new("StringValue")
			uniqueId.Name = "UniqueID"
			uniqueId.Value = game:GetService("HttpService"):GenerateGUID(false)
			uniqueId.Parent = newTool
			
			newTool.Parent = ownedWeapons
			print("ShopService: " .. player.Name .. " purchased " .. weaponName .. " (ID: " .. uniqueId.Value .. ")")
		else
			warn("ShopService: Tool " .. weaponName .. " not found in ServerStorage.Tools or StarterPack")
		end
	else
		print("ShopService: " .. player.Name .. " does not have enough kills for " .. weaponName)
	end
end

return ShopService
