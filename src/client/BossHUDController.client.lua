local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local BossRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BossRemote")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BossHUD"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local NotificationFrame = Instance.new("Frame")
NotificationFrame.Name = "NotificationFrame"
NotificationFrame.Size = UDim2.new(0, 400, 0, 100)
NotificationFrame.Position = UDim2.new(0.5, -200, 0, -120) -- Start off-screen top
NotificationFrame.BackgroundColor3 = Color3.fromRGB(80, 0, 0)
NotificationFrame.BorderSizePixel = 0
NotificationFrame.Parent = ScreenGui

local Corner = Instance.new("UICorner", NotificationFrame)
Corner.CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", NotificationFrame)
Stroke.Color = Color3.fromRGB(200, 0, 0)
Stroke.Thickness = 3

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, 0, 0.6, 0)
Title.BackgroundTransparency = 1
Title.Text = "BOSS SPAWNED!"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 32
Title.Parent = NotificationFrame

local Subtitle = Instance.new("TextLabel")
Subtitle.Name = "Subtitle"
Subtitle.Size = UDim2.new(1, 0, 0.4, 0)
Subtitle.Position = UDim2.new(0, 0, 0.6, 0)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "A MegaZombie has emerged!"
Subtitle.TextColor3 = Color3.fromRGB(255, 200, 200)
Subtitle.Font = Enum.Font.GothamBold
Subtitle.TextSize = 16
Subtitle.Parent = NotificationFrame

local function ShowNotification(titleText, subtitleText, color)
    Title.Text = titleText
    Subtitle.Text = subtitleText
    NotificationFrame.BackgroundColor3 = color or Color3.fromRGB(80, 0, 0)
    
    NotificationFrame.Position = UDim2.new(0.5, -200, 0, -120)
    local tweenIn = TweenService:Create(NotificationFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -200, 0, 50)
    })
    
    tweenIn:Play()
    
    task.delay(4, function()
        local tweenOut = TweenService:Create(NotificationFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, -200, 0, -120)
        })
        tweenOut:Play()
    end)
end

BossRemote.OnClientEvent:Connect(function(action, arg1)
    if action == "Spawned" then
        ShowNotification("BOSS SPAWNED!", "A MegaZombie has emerged!", Color3.fromRGB(80, 0, 0))
        
        -- Optional: Play a sound
        local sound = Instance.new("Sound")
        sound.SoundId = "rbxassetid://138090596" -- Boss spawn sound
        sound.Volume = 0.5
        sound.Parent = PlayerGui
        sound:Play()
        game:GetService("Debris"):AddItem(sound, 5)
        
    elseif action == "Defeated" then
        local killerName = arg1
        ShowNotification("BOSS DEFEATED!", killerName .. " has slain the MegaZombie!", Color3.fromRGB(0, 80, 0))
    end
end)

print("BossHUDController Loaded")
