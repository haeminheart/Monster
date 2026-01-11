local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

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
	
	slots[index] = {
		Button = Slot,
		ToolNameLabel = ToolName,
		Tool = nil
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
InventoryRemote.OnClientEvent:Connect(function(action, slotIndex, tool)
	if action == "SlotUpdated" and slots[slotIndex] then
		slots[slotIndex].Tool = tool
		slots[slotIndex].ToolNameLabel.Text = tool and tool.Name or ""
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
