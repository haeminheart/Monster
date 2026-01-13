print("MonsterService: Loading module...")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local MonsterAI = require(script.Parent.MonsterAI)
local MonsterConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MonsterConfig"))

local BossRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BossRemote")

local LOOT_CONFIG = {
	Zombie = { MinGold = 10, MaxGold = 35 },
	MegaZombie = { MinGold = 250, MaxGold = 600 },
}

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
    
    task.spawn(function()
        self:StartBossSpawning()
    end)
end

function MonsterService:StartSpawning()
	local spawnersFolder = workspace:WaitForChild("Spawners", 5)
	if not spawnersFolder then
		warn("No 'Spawners' folder found in Workspace.")
		return
	end
	
	while true do
		task.wait(MonsterConfig.Spawner.SpawnInterval)
		
		for _, spawnerPart in ipairs(spawnersFolder:GetChildren()) do
			if spawnerPart:IsA("BasePart") and spawnerPart.Name == "Spawner" then
				if spawnerOccupancy[spawnerPart] == nil then
					self:SpawnMonster("Zombie", spawnerPart)
				end
			end
		end
	end
end

function MonsterService:StartBossSpawning()
    local spawnersFolder = workspace:WaitForChild("Spawners", 5)
	if not spawnersFolder then return end

    while true do
        task.wait(MonsterConfig.Spawner.BossSpawnInterval)
        
        for _, spawnerPart in ipairs(spawnersFolder:GetChildren()) do
            if spawnerPart:IsA("BasePart") and spawnerPart.Name == "BossSpawner" then
                if spawnerOccupancy[spawnerPart] == nil then
                    self:SpawnMonster("MegaZombie", spawnerPart)
                    BossRemote:FireAllClients("Spawned", "MegaZombie")
                end
            end
        end
    end
end

function MonsterService:SpawnMonster(monsterType, spawnerPart)
	local monsterModelTemplate = ServerStorage:FindFirstChild("Monsters") and ServerStorage.Monsters:FindFirstChild(monsterType)
	
	if not monsterModelTemplate then
		warn("Monster model not found: " .. monsterType)
        return
	end
	
	local monsterModel = monsterModelTemplate:Clone()
	local spawnPos = spawnerPart.Position + Vector3.new(0, 3, 0)
	monsterModel:SetPrimaryPartCFrame(CFrame.new(spawnPos))
	monsterModel.Parent = workspace
	
	local ai = MonsterAI.new(monsterModel, monsterType)
	table.insert(activeMonsters, ai)
	
	spawnerOccupancy[spawnerPart] = ai
	print("Spawned " .. monsterType .. " at " .. spawnerPart.Name)
	
	if ai.Humanoid then
		ai.Humanoid.Died:Connect(function()
			local creatorTag = ai.Humanoid:FindFirstChild("creator")
			if creatorTag and creatorTag.Value then
				local player = creatorTag.Value
				local leaderstats = player:FindFirstChild("leaderstats")
				if leaderstats then
					local kills = leaderstats:FindFirstChild("Kills")
					if kills then
						kills.Value += (monsterType == "MegaZombie" and 10 or 1)
					end
		
					local gold = leaderstats:FindFirstChild("Gold")
					if gold then
						local loot = LOOT_CONFIG[monsterType] or { MinGold = 5, MaxGold = 15 }
						local reward = math.random(loot.MinGold, loot.MaxGold)
						gold.Value += reward
						print("MonsterService: " .. player.Name .. " defeated " .. monsterType .. " and got " .. reward .. " Gold!")
                        
                        if monsterType == "MegaZombie" then
                            BossRemote:FireAllClients("Defeated", player.Name)
                        end
					end
				end
			end
			
			task.wait(3)
			monsterModel:Destroy()
			
            for i, v in ipairs(activeMonsters) do
                if v == ai then
                    table.remove(activeMonsters, i)
                    break
                end
            end
			
			spawnerOccupancy[spawnerPart] = nil
		end)
	end
    
    return ai
end

function MonsterService:HitMonster(monsterModel, damage, player, weapon)
	local ai = nil
	for _, a in ipairs(activeMonsters) do
		if a.Model == monsterModel then
			ai = a
			break
		end
	end
	
	if ai and ai.Humanoid and ai.Humanoid.Health > 0 then
		-- Tag for credit
		local tag = ai.Humanoid:FindFirstChild("creator")
		if not tag then
			tag = Instance.new("ObjectValue")
			tag.Name = "creator"
			tag.Parent = ai.Humanoid
		end
		tag.Value = player
		
		-- Deal Damage
		ai.Humanoid:TakeDamage(damage)
		
		-- Apply Enchantment
		if weapon then
			local enchantType = weapon:GetAttribute("EnchantEffect")
			if enchantType then
				local EnchantConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EnchantConfig"))
				local config = EnchantConfig[enchantType]
				if config then
					ai:ApplyStatusEffect(enchantType, config)
				end
			end
		end
	end
end

return MonsterService
