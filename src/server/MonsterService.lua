print("MonsterService: Loading module...")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local MonsterAI = require(script.Parent.MonsterAI)
local MonsterConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MonsterConfig"))
print("MonsterService: Requires done")

local LOOT_CONFIG = {
	Zombie = { MinGold = 10, MaxGold = 35 },
	-- Add more monster types here
}

local MonsterService = {}
local activeMonsters = {}
local spawnerOccupancy = {} -- [SpawnerPart] = MonsterInstance

function MonsterService:Start()
	print("MonsterService Started")
	
	-- [NEW] Create Leaderstats for players
	local function SetupLeaderstats(player)
		-- Wait a bit for player to fully initialize
		task.wait(0.5)
		if not player:IsDescendantOf(game:GetService("Players")) then return end

		print("MonsterService: Setting up leaderstats for " .. player.Name)
		
		-- Remove old leaderstats if exists (to avoid duplicates)
		local old = player:FindFirstChild("leaderstats")
		if old then old:Destroy() end

		local leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
		
		local kills = Instance.new("IntValue")
		kills.Name = "Kills" -- 'Zombies'에서 'Kills'로 바꿔보겠습니다.
		kills.Value = 0
		kills.Parent = leaderstats

		local gold = Instance.new("IntValue")
		gold.Name = "Gold"
		gold.Value = 0
		gold.Parent = leaderstats
		
		-- 중요한 부분: 안의 내용물을 다 만들고 나서 마지막에 플레이어에게 넣습니다.
		leaderstats.Parent = player
		print("MonsterService: Leaderstats UI force-synced for " .. player.Name)
	end

	Players.PlayerAdded:Connect(SetupLeaderstats)
	
	-- Handle players who might have joined early (Studio testing)
	for _, player in ipairs(Players:GetPlayers()) do
		SetupLeaderstats(player)
	end
	
	-- Connect Heartbeat for AI updates
	RunService.Heartbeat:Connect(function(dt)
		for _, monster in ipairs(activeMonsters) do
			monster:Update(dt)
		end
	end)
	
	task.spawn(function()
		self:StartSpawning()
	end)
end

function MonsterService:StartSpawning()
	print("Spawn Loop: Waiting for 'Spawners' folder...")
	local spawnersFolder = workspace:WaitForChild("Spawners", 5)
	if not spawnersFolder then
		warn("No 'Spawners' folder found in Workspace. Spawning disabled.")
		return
	end
	print("Spawn Loop: 'Spawners' folder found. Starting loop.")
	
	while true do
		task.wait(MonsterConfig.Spawner.SpawnInterval)
		
		local spawners = spawnersFolder:GetChildren()
		for _, spawnerPart in ipairs(spawners) do
			if spawnerPart:IsA("BasePart") then
				-- Check if this spawner is empty
				if spawnerOccupancy[spawnerPart] == nil then
					self:SpawnMonster(MonsterConfig.Spawner.MonsterType, spawnerPart)
				end
			end
		end
	end
end

function MonsterService:SpawnMonster(monsterType, spawnerPart)
	-- Assumption: You have a folder named 'Monsters' in ServerStorage
	-- containing models named after the MonsterType (e.g., "Zombie")
	local monsterModelTemplate = ServerStorage:FindFirstChild("Monsters") and ServerStorage.Monsters:FindFirstChild(monsterType)
	
	if not monsterModelTemplate then
        -- Fallback for testing if no model exists
		warn("Monster model not found: " .. monsterType)
        return
	end
	
	local monsterModel = monsterModelTemplate:Clone()
	-- Spawn directly on top of the spawner part
	local spawnPos = spawnerPart.Position + Vector3.new(0, 3, 0)
	monsterModel:SetPrimaryPartCFrame(CFrame.new(spawnPos))
	monsterModel.Parent = workspace
	
	local ai = MonsterAI.new(monsterModel, monsterType)
	table.insert(activeMonsters, ai)
	
	-- Mark spawner as occupied
	spawnerOccupancy[spawnerPart] = ai
	print("Spawned monster at " .. spawnerPart.Name)
	
	-- Cleanup on death
	if ai.Humanoid then
		ai.Humanoid.Died:Connect(function()
			-- [NEW] Award point and Gold to killer
			local creatorTag = ai.Humanoid:FindFirstChild("creator")
			if creatorTag and creatorTag.Value then
				local player = creatorTag.Value
				local leaderstats = player:FindFirstChild("leaderstats")
				if leaderstats then
					local kills = leaderstats:FindFirstChild("Kills")
					if kills then
						kills.Value += 1
						print(player.Name .. " earned a zombie kill!")
					end
		
					local gold = leaderstats:FindFirstChild("Gold")
					if gold then
						local monsterName = monsterModel.Name
						local loot = LOOT_CONFIG[monsterName] or { MinGold = 5, MaxGold = 15 }
						local reward = math.random(loot.MinGold, loot.MaxGold)
						gold.Value += reward
						print("MonsterService: Awarded " .. reward .. " Gold to " .. player.Name)
					end
				end
			end
			
			task.wait(3) -- Wait a bit before cleanup
			monsterModel:Destroy()
			
			-- Remove from activeMonsters table
            for i, v in ipairs(activeMonsters) do
                if v == ai then
                    table.remove(activeMonsters, i)
                    break
                end
            end
			
			-- Free up the spawner
			spawnerOccupancy[spawnerPart] = nil
			print("Monster died. Spawner " .. spawnerPart.Name .. " is now free.")
		end)
	end
    
    return ai
end

-- Test function to spawn a dummy zombie
function MonsterService:DebugSpawn(modelName)
    if not ServerStorage:FindFirstChild("Monsters") then
        local folder = Instance.new("Folder")
        folder.Name = "Monsters"
        folder.Parent = ServerStorage
    end
    
    -- If the model doesn't exist, we can't spawn it, but the AI script expects it.
    -- The user needs to provide models.
end

return MonsterService
