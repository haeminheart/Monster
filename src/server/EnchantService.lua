local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local EnchantConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EnchantConfig"))
local EnchantRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EnchantRemote")

local EnchantService = {}

function EnchantService:Start()
	print("EnchantService Started")
	
	EnchantRemote.OnServerEvent:Connect(function(player, action, ...)
		if action == "EnchantWeapon" then
			self:EnchantWeapon(player, ...)
		end
	end)
end

function EnchantService:EnchantWeapon(player, tool, enchantType)
	if not tool or not enchantType or not EnchantConfig[enchantType] then
		warn("EnchantService: Invalid request from " .. player.Name)
		return
	end
	
	-- 1. Check if player owns the tool in their inventory
	local ownedWeapons = player:FindFirstChild("OwnedWeapons")
	if not tool:IsDescendantOf(ownedWeapons) then
		warn("EnchantService: Player " .. player.Name .. " does not own this tool.")
		return
	end
	
	-- 2. Check Gold
	local leaderstats = player:FindFirstChild("leaderstats")
	local gold = leaderstats and leaderstats:FindFirstChild("Gold")
	local config = EnchantConfig[enchantType]
	
	if gold and gold.Value >= config.Price then
		-- 3. Deduct Gold
		gold.Value -= config.Price
		
		-- 4. Apply Enchantment Visuals (SelectionBox & Particles)
		self:ApplyEnchantVisuals(tool, enchantType)
		
		-- [NEW] Sync with currently equipped tool if it's the same one
		local character = player.Character
		if character then
			for _, item in ipairs(character:GetChildren()) do
				if item:IsA("Tool") then
					local idVal = item:FindFirstChild("UniqueID")
					local sourceId = tool:FindFirstChild("UniqueID")
					if idVal and sourceId and idVal.Value == sourceId.Value then
						self:ApplyEnchantVisuals(item, enchantType)
						break
					end
				end
			end
		end
		
		print("EnchantService: " .. player.Name .. " enchanted " .. tool.Name .. " with " .. enchantType)
		
		-- Notify client for UI refresh
		EnchantRemote:FireClient(player, "Enchanted", tool, enchantType)
	else
		print("EnchantService: " .. player.Name .. " does not have enough Gold for " .. enchantType)
	end
end

function EnchantService:ApplyEnchantVisuals(tool, enchantType)
	-- On the server, we only need to set the attribute.
	-- The client-side EnchantVisualsController will handle the particles and glow locally.
	tool:SetAttribute("EnchantEffect", enchantType)
	print("EnchantService: Applied attribute " .. enchantType .. " to " .. tool.Name)
end

return EnchantService
