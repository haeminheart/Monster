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
container.Name = "MainContainer"
container.Size = UDim2.new(0, 180, 0, 50)
container.Position = UDim2.new(0.5, -90, 0.05, 0)-- Top-Center corner
container.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
container.BackgroundTransparency = 0.3
container.BorderSizePixel = 0
container.Parent = screenGui

-- Rounded Corners
local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = container

-- Icon (Optional/Stylistic)
local icon = Instance.new("TextLabel")
icon.Name = "Icon"
icon.Size = UDim2.new(0, 40, 1, 0)
icon.BackgroundTransparency = 1
icon.Text = "💀"
icon.TextSize = 24
icon.Parent = container

-- Score Text
local scoreLabel = Instance.new("TextLabel")
scoreLabel.Name = "ScoreLabel"
scoreLabel.Size = UDim2.new(1, -50, 1, 0)
scoreLabel.Position = UDim2.new(0, 45, 0, 0)
scoreLabel.BackgroundTransparency = 1
scoreLabel.Font = Enum.Font.GothamBold
scoreLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
scoreLabel.TextSize = 20
scoreLabel.TextXAlignment = Enum.TextXAlignment.Left
scoreLabel.Text = "KILLS: 0"
scoreLabel.Parent = container

-- 2. Update Logic
local function UpdateScore()
	local leaderstats = player:WaitForChild("leaderstats", 5)
	if not leaderstats then return end
	
	local killsVal = leaderstats:WaitForChild("Kills", 5)
	if not killsVal then return end
	
	scoreLabel.Text = "KILLS: " .. tostring(killsVal.Value)
	
	-- Anim effect on change
	killsVal.Changed:Connect(function(newVal)
		scoreLabel.Text = "KILLS: " .. tostring(newVal)
		
		-- Simple punch animation
		container:TweenSize(UDim2.new(0, 200, 0, 60), "Out", "Quad", 0.1, true)
		task.wait(0.1)
		container:TweenSize(UDim2.new(0, 180, 0, 50), "Out", "Quad", 0.1, true)
	end)
end

-- Start updating
task.spawn(UpdateScore)
