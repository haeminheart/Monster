local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local WeaponConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local InventoryRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("InventoryRemote")

-- Disable Default Backpack
local function DisableDefaultBackpack()
	local success
	repeat
		success = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
		end)
		task.wait(0.1)
	until success or not Player.Parent
end
task.spawn(DisableDefaultBackpack)

-- UI Construction
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HotbarGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local HotbarFrame = Instance.new("Frame")
HotbarFrame.Name = "HotbarFrame"
HotbarFrame.Size = UDim2.new(0, 500, 0, 60)
HotbarFrame.Position = UDim2.new(0.5, -250, 1, -80)
HotbarFrame.BackgroundTransparency = 1
HotbarFrame.Parent = ScreenGui

local Layout = Instance.new("UIListLayout", HotbarFrame)
Layout.FillDirection = Enum.FillDirection.Horizontal
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Layout.Padding = UDim.new(0, 10)

local slots = {}
local activeSlot = nil

local function CreateSlot(index)
	local Slot = Instance.new("TextButton")
	Slot.Name = "Slot" .. index
	Slot.Size = UDim2.new(0, 50, 0, 50)
	Slot.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	Slot.BorderSizePixel = 0
	Slot.Text = ""
	Slot.Parent = HotbarFrame
	
	local Corner = Instance.new("UICorner", Slot)
	Corner.CornerRadius = UDim.new(0, 6)
	
	local Number = Instance.new("TextLabel")
	Number.Name = "Number"
	Number.Size = UDim2.new(0, 15, 0, 15)
	Number.Position = UDim2.new(0, 2, 0, 2)
	Number.BackgroundTransparency = 1
	Number.Text = tostring(index)
	Number.TextColor3 = Color3.fromRGB(150, 150, 150)
	Number.Font = Enum.Font.GothamBold
	Number.TextSize = 10
	Number.Parent = Slot
	
	local ToolName = Instance.new("TextLabel")
	ToolName.Name = "ToolName"
	ToolName.Size = UDim2.new(1, -4, 0, 20)
	ToolName.Position = UDim2.new(0, 2, 0.5, -10)
	ToolName.BackgroundTransparency = 1
	ToolName.Text = ""
	ToolName.TextColor3 = Color3.new(1, 1, 1)
	ToolName.Font = Enum.Font.Gotham
	ToolName.TextSize = 10
	ToolName.TextWrapped = true
	ToolName.Parent = Slot
	
	local DurBG = Instance.new("Frame")
	DurBG.Name = "DurabilityBG"
	DurBG.Size = UDim2.new(0.8, 0, 0, 4)
	DurBG.Position = UDim2.new(0.1, 0, 1, -8)
	DurBG.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	DurBG.BorderSizePixel = 0
	DurBG.Visible = false
	DurBG.Parent = Slot
	
	local DurBar = Instance.new("Frame")
	DurBar.Name = "Bar"
	DurBar.Size = UDim2.new(1, 0, 1, 0)
	DurBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	DurBar.BorderSizePixel = 0
	DurBar.Parent = DurBG
	
	slots[index] = {
		Button = Slot,
		ToolNameLabel = ToolName,
		DurBG = DurBG,
		DurBar = DurBar,
		Tool = nil,
		Connection = nil
	}
	
	Slot.Activated:Connect(function()
		_G.EquipHotbarSlot(index)
	end)
end

for i = 1, 9 do
	CreateSlot(i)
end

-- Equipping Logic
_G.EquipHotbarSlot = function(index)
	if activeSlot == index then
		-- Unequip
		activeSlot = nil
		InventoryRemote:FireServer("EquipSlot", nil)
	else
		-- Equip
		activeSlot = index
		InventoryRemote:FireServer("EquipSlot", index)
	end
	
	-- Visual Update
	for i, slot in pairs(slots) do
		local isActive = (i == activeSlot)
		TweenService:Create(slot.Button, TweenInfo.new(0.2), {
			BackgroundColor3 = isActive and Color3.fromRGB(80, 80, 80) or Color3.fromRGB(30, 30, 30),
			Size = isActive and UDim2.new(0, 55, 0, 55) or UDim2.new(0, 50, 0, 50)
		}):Play()
	end
end

-- Update Slot UI when server notifies or assignment happens
_G.AssignedTools = {} -- [ToolInstance] = true

InventoryRemote.OnClientEvent:Connect(function(action, slotIndex, tool)
	if action == "SlotUpdated" and slots[slotIndex] then
		local slot = slots[slotIndex]
		
		-- Clear previous tool from assignment tracking
		local oldTool = slot.Tool
		if oldTool then
			_G.AssignedTools[oldTool] = nil
			if slot.Connection then
				slot.Connection:Disconnect()
				slot.Connection = nil
			end
		end
		
		slot.Tool = tool
		if tool then
			_G.AssignedTools[tool] = true
			
			local enchant = tool:GetAttribute("EnchantEffect")
			local enchantEmoji = { Fire = "🔥", Ice = "❄️", Electric = "⚡", Poison = "🧪" }
			
			if enchant then
				slot.ToolNameLabel.Text = (enchantEmoji[enchant] or "✨") .. " " .. tool.Name
				local EnchantConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EnchantConfig"))
				local config = EnchantConfig[enchant]
				if config then
					slot.ToolNameLabel.TextColor3 = config.Color
				end
			else
				slot.ToolNameLabel.Text = tool.Name
				slot.ToolNameLabel.TextColor3 = Color3.new(1, 1, 1)
			end
			
			slot.DurBG.Visible = true
			
			local durVal = tool:WaitForChild("Durability", 5)
			if durVal then
				local config = WeaponConfig[tool.Name]
				local maxDur = config and config.MaxDurability or 100
				
				local function UpdateBar()
					local percent = math.clamp(durVal.Value / maxDur, 0, 1)
					slot.DurBar.Size = UDim2.new(percent, 0, 1, 0)
					slot.DurBar.BackgroundColor3 = Color3.fromHSV(percent * 0.33, 1, 1) -- Green to Red
				end
				
				UpdateBar()
				slot.Connection = durVal.Changed:Connect(UpdateBar)
			end
			
			-- [NEW] Real-time Enchantment Update
			local enchantConn
			local function UpdateEnchant()
				local currentEnchant = tool:GetAttribute("EnchantEffect")
				local emojis = { Fire = "🔥", Ice = "❄️", Electric = "⚡", Poison = "🧪" }
				if currentEnchant then
					slot.ToolNameLabel.Text = (emojis[currentEnchant] or "✨") .. " " .. tool.Name
					local EnchantConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EnchantConfig"))
					local config = EnchantConfig[currentEnchant]
					if config then
						slot.ToolNameLabel.TextColor3 = config.Color
					end
				else
					slot.ToolNameLabel.Text = tool.Name
					slot.ToolNameLabel.TextColor3 = Color3.new(1, 1, 1)
				end
			end
			
			enchantConn = tool:GetAttributeChangedSignal("EnchantEffect"):Connect(UpdateEnchant)
			-- Store connection to cleanup later if needed
			local oldDisconnect = slot.Connection.Disconnect
			slot.Connection.Disconnect = function()
				enchantConn:Disconnect()
				oldDisconnect(slot.Connection)
			end
		else
			slot.ToolNameLabel.Text = ""
			slot.DurBG.Visible = false
		end
		
		-- Signal inventory to refresh if it's open
		if _G.RefreshInventoryUI then
			_G.RefreshInventoryUI()
		end
	elseif action == "Refresh" then
		-- Full reset (helpful when tools break)
		if _G.RefreshInventoryUI then _G.RefreshInventoryUI() end
	end
end)

-- Keyboard Binds
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	
	if input.KeyCode.Value >= Enum.KeyCode.One.Value and input.KeyCode.Value <= Enum.KeyCode.Nine.Value then
		local index = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
		_G.EquipHotbarSlot(index)
	end
end)

print("HotbarController Loaded")
