local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local EnchantConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EnchantConfig"))
local EnchantRemote = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EnchantRemote")

local EnchantUIController = {}

local selectedTool = nil

function EnchantUIController:Init()
	-- Create ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "EnchantUI"
	screenGui.ResetOnSpawn = false
	screenGui.Enabled = false
	screenGui.Parent = PlayerGui
	
	-- Main Frame
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(0.6, 0, 0.6, 0)
	mainFrame.Position = UDim2.new(0.2, 0, 0.2, 0)
	mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui
	
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 10)
	uiCorner.Parent = mainFrame
	
	-- Title
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 0.1, 0)
	title.BackgroundTransparency = 1
	title.Text = "✨ Weapon Enchantment Studio"
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextSize = 24
	title.Font = Enum.Font.SourceSansBold
	title.Parent = mainFrame
	
	-- Close Button
	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.Size = UDim2.new(0.05, 0, 0.1, 0)
	closeBtn.Position = UDim2.new(0.95, 0, 0, 0)
	closeBtn.BackgroundTransparency = 1
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.new(1, 0, 0)
	closeBtn.TextSize = 20
	closeBtn.Parent = mainFrame
	closeBtn.MouseButton1Click:Connect(function()
		screenGui.Enabled = false
	end)
	
	-- Left Side: Weapon List
	local weaponScroll = Instance.new("ScrollingFrame")
	weaponScroll.Name = "WeaponList"
	weaponScroll.Size = UDim2.new(0.35, 0, 0.85, 0)
	weaponScroll.Position = UDim2.new(0.02, 0, 0.12, 0)
	weaponScroll.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	weaponScroll.BorderSizePixel = 0
	weaponScroll.CanvasSize = UDim2.new(0, 0, 2, 0)
	weaponScroll.Parent = mainFrame
	
	Instance.new("UICorner").Parent = weaponScroll
	local weaponLayout = Instance.new("UIListLayout")
	weaponLayout.Padding = UDim.new(0, 5)
	weaponLayout.Parent = weaponScroll
	
	-- Right Side: Enchant Options
	local enchantFrame = Instance.new("Frame")
	enchantFrame.Name = "EnchantOptions"
	enchantFrame.Size = UDim2.new(0.58, 0, 0.85, 0)
	enchantFrame.Position = UDim2.new(0.4, 0, 0.12, 0)
	enchantFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	enchantFrame.BorderSizePixel = 0
	enchantFrame.Parent = mainFrame
	enchantFrame.Visible = false
	
	Instance.new("UICorner").Parent = enchantFrame
	
	local enchantTitle = Instance.new("TextLabel")
	enchantTitle.Size = UDim2.new(1, 0, 0.1, 0)
	enchantTitle.BackgroundTransparency = 1
	enchantTitle.Text = "Select an Enchantment"
	enchantTitle.TextColor3 = Color3.new(0.8, 0.8, 0.8)
	enchantTitle.TextSize = 18
	enchantTitle.Parent = enchantFrame
	
	local enchantScroll = Instance.new("ScrollingFrame")
	enchantScroll.Size = UDim2.new(0.9, 0, 0.85, 0)
	enchantScroll.Position = UDim2.new(0.05, 0, 0.12, 0)
	enchantScroll.BackgroundTransparency = 1
	enchantScroll.CanvasSize = UDim2.new(0, 0, 1.5, 0)
	enchantScroll.Parent = enchantFrame
	
	local enchantLayout = Instance.new("UIListLayout")
	enchantLayout.Padding = UDim.new(0, 10)
	enchantLayout.Parent = enchantScroll
	
	-- Function to refresh weapon list
	local function refreshWeaponList()
		for _, child in ipairs(weaponScroll:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		
		local owned = Player:FindFirstChild("OwnedWeapons")
		if not owned then return end
		
		for _, tool in ipairs(owned:GetChildren()) do
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(0.95, 0, 0, 40)
			btn.BackgroundColor3 = (selectedTool == tool) and Color3.fromRGB(100, 100, 200) or Color3.fromRGB(50, 50, 50)
			
			local currentEnchant = tool:GetAttribute("EnchantEffect")
			btn.Text = tool.Name .. (currentEnchant and (" [" .. currentEnchant .. "]") or "")
			btn.TextColor3 = Color3.new(1, 1, 1)
			btn.Parent = weaponScroll
			Instance.new("UICorner").Parent = btn
			
			btn.MouseButton1Click:Connect(function()
				selectedTool = tool
				enchantFrame.Visible = true
				enchantTitle.Text = "Enchanting: " .. tool.Name
				refreshWeaponList() -- Highlight selection
			end)
		end
	end
	
	-- Generate Enchantment Buttons once
	for enchantName, config in pairs(EnchantConfig) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0.95, 0, 0, 50)
		btn.BackgroundColor3 = config.Color:Lerp(Color3.new(0,0,0), 0.3)
		btn.Text = ""
		btn.Parent = enchantScroll
		Instance.new("UICorner").Parent = btn
		
		local nLabel = Instance.new("TextLabel")
		nLabel.Size = UDim2.new(0.6, 0, 0.6, 0)
		nLabel.Position = UDim2.new(0.05, 0, 0.1, 0)
		nLabel.BackgroundTransparency = 1
		nLabel.Text = enchantName
		nLabel.TextColor3 = Color3.new(1,1,1)
		nLabel.TextSize = 16
		nLabel.TextXAlignment = Enum.TextXAlignment.Left
		nLabel.Parent = btn
		
		local pLabel = Instance.new("TextLabel")
		pLabel.Size = UDim2.new(0.3, 0, 1, 0)
		pLabel.Position = UDim2.new(0.65, 0, 0, 0)
		pLabel.BackgroundTransparency = 1
		pLabel.Text = config.Price .. " G"
		pLabel.TextColor3 = Color3.new(1, 0.8, 0)
		pLabel.TextSize = 14
		pLabel.Parent = btn
		
		btn.MouseButton1Click:Connect(function()
			if selectedTool then
				EnchantRemote:FireServer("EnchantWeapon", selectedTool, enchantName)
			end
		end)
	end
	
	-- Toggle Key
	game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.K then
			screenGui.Enabled = not screenGui.Enabled
			if screenGui.Enabled then
				refreshWeaponList()
			end
		end
	end)
	
	-- Update when enchant is done
	EnchantRemote.OnClientEvent:Connect(function(action, tool, enchant)
		if action == "Enchanted" then
			refreshWeaponList()
		end
	end)

	print("EnchantUIController V2 Loaded. Press 'K' to open.")
end

EnchantUIController:Init()

return EnchantUIController
