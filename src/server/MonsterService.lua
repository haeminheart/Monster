local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MonsterAI = require(script.Parent.MonsterAI)
local MonsterConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MonsterConfig"))

local MonsterService = {}
local activeMonsters = {}
local spawnerOccupancy = {} -- [SpawnerPart] = MonsterInstance

function MonsterService:Start()
	print("MonsterService Started")
	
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
