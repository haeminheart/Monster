local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local PowerupConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PowerupConfig"))

local PowerupService = {}
local activeSpawners = {} -- [Part] = boolean (isBusy)

function PowerupService:Start()
	print("PowerupService Started")
    
    -- Try to find spawners
    task.spawn(function()
        local spawnersFolder = workspace:WaitForChild("PowerupSpawners", 5)
        if not spawnersFolder then
            warn("No 'PowerupSpawners' folder found. Powerups won't spawn.")
            return
        end
        
        while true do
            self:CheckAndSpawn(spawnersFolder)
            task.wait(PowerupConfig.SpawnInterval)
        end
    end)
end

function PowerupService:CheckAndSpawn(folder)
    local spawners = folder:GetChildren()
    for _, spawner in ipairs(spawners) do
        if spawner:IsA("BasePart") and not activeSpawners[spawner] then
            -- Randomly pick a type from all available types in config
            local types = {"Speed", "Power", "Jump", "Range"}
            local selectedType = types[math.random(1, #types)]
            self:SpawnItem(selectedType, spawner)
        end
    end
end

function PowerupService:SpawnItem(typeName, spawner)
    local config = PowerupConfig.Types[typeName]
    activeSpawners[spawner] = true
    
    local part = Instance.new("Part")
    part.Name = config.Name
    part.Size = Vector3.new(2, 2, 2)
    part.Position = spawner.Position + Vector3.new(0, 2, 0)
    part.Color = config.Color
    part.Material = Enum.Material.Neon
    part.Anchored = true
    part.CanCollide = false
    part.Parent = workspace
    
    -- Visual: Add a spinning billboard or particle
    local attachment = Instance.new("Attachment", part)
    local particles = Instance.new("ParticleEmitter", attachment)
    particles.Color = ColorSequence.new(config.Color)
    particles.Rate = 10
    particles.Speed = NumberRange.new(2, 5)
    
    -- Float animation
    task.spawn(function()
        local startY = part.Position.Y
        while part.Parent do
            part.CFrame = part.CFrame * CFrame.Angles(0, math.rad(2), 0)
            part.Position = Vector3.new(part.Position.X, startY + math.sin(tick() * 2) * 0.5, part.Position.Z)
            task.wait()
        end
    end)

    part.Touched:Connect(function(hit)
        local character = hit.Parent
        local player = Players:GetPlayerFromCharacter(character)
        if player then
            part:Destroy()
            self:ApplyBuff(player, typeName)
            
            -- Respawn logic
            task.delay(PowerupConfig.RespawnTime, function()
                activeSpawners[spawner] = false
            end)
        end
    end)
end

function PowerupService:ApplyBuff(player, typeName)
    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local config = PowerupConfig.Types[typeName]
    print(player.Name .. " picked up " .. typeName)
    
    -- [NEW] Play Pickup Sound
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://566593606" -- Clean powerup sound
    sound.Volume = 0.5
    sound.Parent = character:FindFirstChild("Head") or character.PrimaryPart
    sound:Play()
    Debris:AddItem(sound, 2)
    
    -- [NEW] Clear ALL previous buffs first
    -- 1. Reset Stats
    humanoid.WalkSpeed = 16
    humanoid.JumpPower = 50 
    
    -- 2. Remove existing Tags & Highlights
    for _, child in ipairs(character:GetChildren()) do
        if child.Name == "PowerBuff" or child.Name == "RangeBuff" or child.Name == "SpeedBuff" or child:IsA("Highlight") then
            child:Destroy()
        end
    end

    -- Apply NEW Buff
    -- Basic Highlight
    local highlight = Instance.new("Highlight", character)
    highlight.FillColor = config.Color
    highlight.FillTransparency = 0.5
    Debris:AddItem(highlight, config.Duration)

    if typeName == "Speed" then
        humanoid.WalkSpeed = config.Value
		
		-- [NEW] Add SpeedBuff tag for Attack Speed
		local buffTag = Instance.new("NumberValue")
		buffTag.Name = "SpeedBuff"
		buffTag.Value = config.AttackSpeedValue
		buffTag.Parent = character
		Debris:AddItem(buffTag, config.Duration)

        task.delay(config.Duration, function()
            if humanoid.Parent and humanoid.WalkSpeed == config.Value then 
                humanoid.WalkSpeed = 16 
            end
        end)
        
    elseif typeName == "Jump" then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = config.Value
        task.delay(config.Duration, function()
            if humanoid.Parent and humanoid.JumpPower == config.Value then 
                humanoid.JumpPower = 50 
            end
        end)
        
    elseif typeName == "Power" then
        local buffTag = Instance.new("NumberValue")
        buffTag.Name = "PowerBuff"
        buffTag.Value = config.Value
        buffTag.Parent = character
        Debris:AddItem(buffTag, config.Duration)

    elseif typeName == "Range" then
        local buffTag = Instance.new("NumberValue")
        buffTag.Name = "RangeBuff"
        buffTag.Value = config.Value
        buffTag.Parent = character
        Debris:AddItem(buffTag, config.Duration)
    end
end

return PowerupService
