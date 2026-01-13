local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterPack = game:GetService("StarterPack")
local Players = game:GetService("Players")

local WeaponConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))
local ShopRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ShopRemote")

local ShopService = {}

function ShopService:Start()
	print("ShopService Started")
	
	local InventoryService = require(script.Parent:WaitForChild("InventoryService"))
	
	ShopRemote.OnServerEvent:Connect(function(player, weaponName)
		self:ProcessPurchase(player, weaponName, InventoryService)
	end)
end

function ShopService:ProcessPurchase(player, weaponName, InventoryService)
	local config = WeaponConfig[weaponName]
	if not config then
		warn("ShopService: Invalid weapon name " .. tostring(weaponName))
		return
	end
	
	local leaderstats = player:FindFirstChild("leaderstats")
	local gold = leaderstats and leaderstats:FindFirstChild("Gold")
	
	if not gold then
		warn("ShopService: Leaderstats or Gold not found for " .. player.Name)
		return
	end
	
	-- 1. Setup OwnedWeapons container (Ensure it exists)
	local ownedWeapons = player:FindFirstChild("OwnedWeapons")
	if not ownedWeapons then
		ownedWeapons = Instance.new("Folder")
		ownedWeapons.Name = "OwnedWeapons"
		ownedWeapons.Parent = player
	end
	
	-- 2. Check price
	if gold.Value >= config.Price then
		-- Deduct price
		gold.Value -= config.Price
		
		-- 3. Give Tool using InventoryService for consistency
		local serverTools = ServerStorage:FindFirstChild("Tools")
		local toolTemplate = (serverTools and serverTools:FindFirstChild(weaponName)) or StarterPack:FindFirstChild(weaponName)
		
		if toolTemplate then
			local newTool = InventoryService:GiveTool(player, toolTemplate, nil, nil)
			print("ShopService: " .. player.Name .. " purchased " .. weaponName .. " (ID: " .. (newTool:FindFirstChild("UniqueID") and newTool.UniqueID.Value or "N/A") .. ")")
		else
			warn("ShopService: Tool " .. weaponName .. " not found in ServerStorage.Tools or StarterPack")
		end
	else
		print("ShopService: " .. player.Name .. " does not have enough Gold for " .. weaponName)
	end
end

return ShopService
