print("init.server.lua is running!")
local MonsterService = require(script.MonsterService)
local PowerupService = require(script.PowerupService)

MonsterService:Start()
PowerupService:Start()

-- Temporary: Spawn a monster for testing after a short delay
task.delay(5, function()
    -- This will fail if there is no model in ServerStorage, but it sets up the call.
    -- MonsterService:SpawnMonster("Zombie", Vector3.new(0, 10, 0))
    print("MonsterService ready. call SpawnMonster to test.")
end)
