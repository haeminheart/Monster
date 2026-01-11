local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local WeaponConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WeaponConfig"))
local ShopRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ShopRemote")

-- UI Construction
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WeaponShopGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

-- Toggle Button
local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenShop"
OpenBtn.Size = UDim2.new(0, 100, 0, 40)
OpenBtn.Position = UDim2.new(0, 20, 1, -60)
OpenBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
OpenBtn.BorderSizePixel = 0
OpenBtn.Text = "SHOP 🛒"
OpenBtn.TextColor3 = Color3.new(1, 1, 1)
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.TextSize = 16
OpenBtn.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner", OpenBtn)
OpenCorner.CornerRadius = UDim.new(0, 8)

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 400, 0, 500)
MainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BackgroundTransparency = 0.1
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner", MainFrame)
MainCorner.CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundTransparency = 1
Title.Text = "WEAPON SHOP"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 24
Title.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "Close"
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -40, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Parent = MainFrame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)

-- Scrolling Container
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 1, -70)
Scroll.Position = UDim2.new(0, 10, 0, 60)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.Parent = MainFrame

local Layout = Instance.new("UIListLayout", Scroll)
Layout.Padding = UDim.new(0, 10)
Layout.SortOrder = Enum.SortOrder.LayoutOrder

-- Template Function
local function CreateItemRow(name, data)
	local Row = Instance.new("Frame")
	Row.Name = name
	Row.Size = UDim2.new(1, -10, 0, 80)
	Row.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	Row.BorderSizePixel = 0
	Row.Parent = Scroll
	Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 8)
	
	local WeaponName = Instance.new("TextLabel")
	WeaponName.Size = UDim2.new(0, 150, 0, 30)
	WeaponName.Position = UDim2.new(0, 15, 0, 10)
	WeaponName.BackgroundTransparency = 1
	WeaponName.Text = name
	WeaponName.TextColor3 = Color3.new(1, 1, 1)
	WeaponName.Font = Enum.Font.GothamBold
	WeaponName.TextXAlignment = Enum.TextXAlignment.Left
	WeaponName.TextSize = 18
	WeaponName.Parent = Row
	
	local Stats = Instance.new("TextLabel")
	Stats.Size = UDim2.new(0, 200, 0, 20)
	Stats.Position = UDim2.new(0, 15, 0, 40)
	Stats.BackgroundTransparency = 1
	Stats.Text = string.format("Damage: %d  |  Range: %.1f", data.Damage, data.HitboxSize.Y)
	Stats.TextColor3 = Color3.fromRGB(180, 180, 180)
	Stats.Font = Enum.Font.Gotham
	Stats.TextXAlignment = Enum.TextXAlignment.Left
	Stats.TextSize = 14
	Stats.Parent = Row
	
	local BuyBtn = Instance.new("TextButton")
	BuyBtn.Size = UDim2.new(0, 100, 0, 40)
	BuyBtn.Position = UDim2.new(1, -115, 0.5, -20)
	BuyBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
	BuyBtn.Text = data.Price == 0 and "FREE" or tostring(data.Price) .. " Kills"
	BuyBtn.TextColor3 = Color3.new(1, 1, 1)
	BuyBtn.Font = Enum.Font.GothamBold
	BuyBtn.TextSize = 14
	BuyBtn.Parent = Row
	Instance.new("UICorner", BuyBtn).CornerRadius = UDim.new(0, 6)
	
	BuyBtn.Activated:Connect(function()
		-- Visual feedback
		BuyBtn.Text = "BUYING..."
		ShopRemote:FireServer(name)
		task.wait(0.5)
		BuyBtn.Text = data.Price == 0 and "FREE" or tostring(data.Price) .. " Kills"
	end)
end

-- Populate Shop
for weaponName, data in pairs(WeaponConfig) do
	CreateItemRow(weaponName, data)
end

-- Interactivity
local function ToggleShop()
	MainFrame.Visible = not MainFrame.Visible
end

OpenBtn.Activated:Connect(ToggleShop)
CloseBtn.Activated:Connect(ToggleShop)

print("ShopUI Initialized")
