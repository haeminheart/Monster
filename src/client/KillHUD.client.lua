local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local pgui = player:WaitForChild("PlayerGui")

-- 1. Create UI Elements
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "KillCounterHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = pgui

-- Main Container
local container = Instance.new("Frame")
container.Name = "MainHUDContainer"
container.Size = UDim2.new(0, 300, 0, 45) -- Widened for two stats
container.Position = UDim2.new(0.5, -150, 0, 40)
container.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
container.BackgroundTransparency = 0.2
container.BorderSizePixel = 0
container.Parent = screenGui

local uiCorner = Instance.new("UICorner", container)
uiCorner.CornerRadius = UDim.new(0, 10)

local layout = Instance.new("UIListLayout", container)
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.Padding = UDim.new(0, 20)

-- Helper to create stat display
local function CreateStatDisplay(iconStr, defaultText, color)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 120, 1, 0)
	frame.BackgroundTransparency = 1
	frame.Parent = container
	
	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.new(0, 30, 1, 0)
	icon.BackgroundTransparency = 1
	icon.Text = iconStr
	icon.TextSize = 20
	icon.Parent = frame
	
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -35, 1, 0)
	label.Position = UDim2.new(0, 35, 0, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.TextSize = 16
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = defaultText
	label.Parent = frame
	
	return label
end

local killsLabel = CreateStatDisplay("💀", "0", Color3.new(1, 1, 1))
local goldLabel = CreateStatDisplay("💰", "0", Color3.fromRGB(255, 215, 0))

-- 2. Update Logic
local function SetupStats()
	local leaderstats = player:WaitForChild("leaderstats", 10)
	if not leaderstats then return end
	
	local function ListenToStat(name, label, prefix)
		local val = leaderstats:WaitForChild(name, 10)
		if not val then return end
		
		label.Text = tostring(val.Value)
		
		val.Changed:Connect(function(newVal)
			label.Text = tostring(newVal)
			
			-- Simple punch animation
			local originalPos = container.Position
			container:TweenSize(UDim2.new(0, 320, 0, 50), "Out", "Quad", 0.05, true)
			task.wait(0.05)
			container:TweenSize(UDim2.new(0, 300, 0, 45), "Out", "Quad", 0.1, true)
		end)
	end
	
	ListenToStat("Kills", killsLabel)
	ListenToStat("Gold", goldLabel)
end

task.spawn(SetupStats)
