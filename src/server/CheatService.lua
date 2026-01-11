local Players = game:GetService("Players")

local CheatService = {}

function CheatService:Start()
	print("CheatService Started")
	
	local function SetupCheatListener(player)
		print("CheatService: Setting up listener for " .. player.Name)
		player.Chatted:Connect(function(message)
			print("CheatService: [" .. player.Name .. "] sent message: " .. message)
			self:HandleCommand(player, message)
		end)
	end
	
	Players.PlayerAdded:Connect(SetupCheatListener)
	
	-- Handle existing players
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(SetupCheatListener, player)
	end
end

function CheatService:HandleCommand(player, message)
	-- Use a more robust split (ignores extra spaces)
	local args = {}
	for word in string.gmatch(message, "%S+") do
		table.insert(args, word)
	end
	
	if #args < 2 then return end
	
	local command = args[1]:lower()
	
	-- Support both / and ! prefixes
	if command == "/givekills" or command == "!givekills" then
		local amount = tonumber(args[2])
		if not amount then 
			print("CheatService: Invalid amount: " .. tostring(args[2]))
			return 
		end
		
		local leaderstats = player:FindFirstChild("leaderstats")
		local kills = leaderstats and leaderstats:FindFirstChild("Kills")
		
		if kills then
			kills.Value += amount
			print("CheatService: SUCCESS! Added " .. amount .. " kills to " .. player.Name)
		else
			warn("CheatService: FAILED! Could not find Kills stat for " .. player.Name)
		end
	elseif command == "/givegold" or command == "!givegold" then
		local amount = tonumber(args[2])
		if not amount then 
			print("CheatService: Invalid amount: " .. tostring(args[2]))
			return 
		end
		
		local leaderstats = player:FindFirstChild("leaderstats")
		local gold = leaderstats and leaderstats:FindFirstChild("Gold")
		
		if gold then
			gold.Value += amount
			print("CheatService: SUCCESS! Added " .. amount .. " Gold to " .. player.Name)
		else
			warn("CheatService: FAILED! Could not find Gold stat for " .. player.Name)
		end
	end
end

return CheatService
