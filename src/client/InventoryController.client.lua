local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local WeaponConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local InventoryRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("InventoryRemote")

-- UI Construction First
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "InventoryGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

-- Toggle Button
local OpenInvBtn = Instance.new("TextButton")
OpenInvBtn.Name = "OpenInventory"
OpenInvBtn.Size = UDim2.new(0, 120, 0, 40)
OpenInvBtn.Position = UDim2.new(0, 130, 1, -60)
OpenInvBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
OpenInvBtn.BorderSizePixel = 0
OpenInvBtn.Text = "INVENTORY 🎒"
OpenInvBtn.TextColor3 = Color3.new(1, 1, 1)
OpenInvBtn.Font = Enum.Font.GothamBold
OpenInvBtn.TextSize = 14
OpenInvBtn.Parent = ScreenGui
Instance.new("UICorner", OpenInvBtn).CornerRadius = UDim.new(0, 8)

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "InventoryFrame"
MainFrame.Size = UDim2.new(0, 450, 0, 400)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundTransparency = 1
Title.Text = "MY WEAPONS"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 22
Title.Parent = MainFrame

local HelpText = Instance.new("TextLabel")
HelpText.Size = UDim2.new(1, 0, 0, 20)
HelpText.Position = UDim2.new(0, 0, 0, 45)
HelpText.BackgroundTransparency = 1
HelpText.Text = "Click a weapon, then press a slot (1-9) to assign"
HelpText.TextColor3 = Color3.fromRGB(150, 150, 150)
HelpText.Font = Enum.Font.Gotham
HelpText.TextSize = 12
HelpText.Parent = MainFrame

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 1, -80)
Scroll.Position = UDim2.new(0, 10, 0, 70)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.Parent = MainFrame

local Layout = Instance.new("UIGridLayout", Scroll)
Layout.CellSize = UDim2.new(0, 100, 0, 100)
Layout.CellPadding = UDim2.new(0, 10, 0, 10)

local selectedTool = nil
local ownedWeapons = nil

local function RefreshInventory()
    -- Get folder if not yet obtained
    if not ownedWeapons then
        ownedWeapons = Player:FindFirstChild("OwnedWeapons")
    end
    if not ownedWeapons then return end
    
	for _, child in ipairs(Scroll:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	
	for _, tool in ipairs(ownedWeapons:GetChildren()) do
		if not tool:IsA("Tool") then continue end
		
		-- Skip if already assigned to hotbar
		if _G.AssignedTools and _G.AssignedTools[tool] then
			continue
		end
		
		local durVal = tool:FindFirstChild("Durability")
		local config = WeaponConfig[tool.Name]
		local maxDur = config and config.MaxDurability or 100
		local currentDur = durVal and durVal.Value or maxDur
		
		local enchant = tool:GetAttribute("EnchantEffect")
		local enchantEmoji = {
			Fire = "🔥",
			Ice = "❄️",
			Electric = "⚡",
			Poison = "🧪"
		}
		local enchantColors = {
			Fire = Color3.fromRGB(255, 120, 0),
			Ice = Color3.fromRGB(120, 200, 255),
			Electric = Color3.fromRGB(255, 255, 100),
			Poison = Color3.fromRGB(150, 255, 150)
		}
		
		local ItemBtn = Instance.new("TextButton")
		ItemBtn.Name = tool.Name
		ItemBtn.Size = UDim2.new(0, 100, 0, 100)
		ItemBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
		
		local displayText = tool.Name
		if enchant then
			displayText = (enchantEmoji[enchant] or "✨") .. " " .. displayText .. "\n" .. "[" .. enchant .. "]"
		end
		displayText = displayText .. "\n[" .. math.floor(currentDur) .. "/" .. maxDur .. "]"
		
		ItemBtn.Text = displayText
		ItemBtn.TextColor3 = enchant and enchantColors[enchant] or Color3.new(1, 1, 1)
		ItemBtn.Font = Enum.Font.GothamBold
		ItemBtn.TextSize = 12
		ItemBtn.TextWrapped = true
		ItemBtn.Parent = Scroll
		Instance.new("UICorner", ItemBtn).CornerRadius = UDim.new(0, 8)
		
		ItemBtn.Activated:Connect(function()
			if selectedTool == tool then
				selectedTool = nil
				ItemBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
			else
				selectedTool = tool
				for _, btn in ipairs(Scroll:GetChildren()) do
					if btn:IsA("TextButton") then
						btn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
					end
				end
				ItemBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 120)
			end
		end)
		
		-- [NEW] Real-time Attribute Update
		local conn
		conn = tool:GetAttributeChangedSignal("EnchantEffect"):Connect(function()
			if not ItemBtn or not ItemBtn.Parent then
				conn:Disconnect()
				return
			end
			RefreshInventory()
		end)
	end
end

_G.RefreshInventoryUI = RefreshInventory

-- Dynamic connection for new tools
task.spawn(function()
    local folder = Player:WaitForChild("OwnedWeapons", 20)
    if folder then
        ownedWeapons = folder
        folder.ChildAdded:Connect(function()
            task.wait(0.1) -- Wait a frame for server values
            RefreshInventory()
        end)
        folder.ChildRemoved:Connect(RefreshInventory)
        
        -- Initial refresh in case we missed early items
        RefreshInventory()
    end
end)

-- Assignment via Keys
local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if not MainFrame.Visible or not selectedTool then return end
	
	if input.KeyCode.Value >= Enum.KeyCode.One.Value and input.KeyCode.Value <= Enum.KeyCode.Nine.Value then
		local slotIndex = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
		InventoryRemote:FireServer("AssignSlot", slotIndex, selectedTool)
		
		HelpText.Text = "Assigned " .. selectedTool.Name .. " to Slot " .. slotIndex .. "!"
		HelpText.TextColor3 = Color3.new(0.5, 1, 0.5)
		task.delay(1, function()
			HelpText.Text = "Click a weapon, then press a slot (1-9) to assign"
			HelpText.TextColor3 = Color3.fromRGB(150, 150, 150)
		end)
	end
end)

-- Interactivity
OpenInvBtn.Activated:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
	if MainFrame.Visible then
		RefreshInventory()
	end
end)

print("InventoryController Loaded")
