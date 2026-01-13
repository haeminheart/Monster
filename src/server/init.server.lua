print("init.server.lua is running!")
local MonsterService = require(script.MonsterService)
local PowerupService = require(script.PowerupService)
local ShopService = require(script.ShopService)
local CheatService = require(script.CheatService)
local InventoryService = require(script.InventoryService)
local DataService = require(script.DataService)
local EnchantService = require(script.EnchantService)

DataService:Start()
MonsterService:Start()
PowerupService:Start()
ShopService:Start()
CheatService:Start()
InventoryService:Start()
EnchantService:Start()

-- Temporary: Spawn a monster for testing after a short delay
task.delay(5, function()
    -- This will fail if there is no model in ServerStorage, but it sets up the call.
    -- MonsterService:SpawnMonster("Zombie", Vector3.new(0, 10, 0))
    print("MonsterService ready. call SpawnMonster to test.")
end)
