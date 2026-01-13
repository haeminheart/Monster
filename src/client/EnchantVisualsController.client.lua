local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnchantConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("EnchantConfig"))

local function applyVisuals(tool)
	local enchant = tool:GetAttribute("EnchantEffect")
	if not enchant then 
		-- Cleanup if enchant removed
		local handle = tool:FindFirstChild("Handle")
		if handle then
			local s = handle:FindFirstChild("EnchantEffectUI")
			if s then s:Destroy() end
			local a = handle:FindFirstChild("EnchantAttachment")
			if a then a:Destroy() end
		end
		return 
	end
	
	local config = EnchantConfig[enchant]
	if not config then return end
	
	local handle = tool:WaitForChild("Handle", 5)
	if not handle then return end
	
	-- 1. SelectionBox
	local selection = handle:FindFirstChild("EnchantEffectUI")
	if not selection then
		selection = Instance.new("SelectionBox")
		selection.Name = "EnchantEffectUI"
		selection.Parent = handle
	end
	selection.Adornee = handle
	selection.Color3 = config.Color
	selection.LineThickness = 0.05
	selection.Transparency = 0.3
	
	-- 2. Attachment
	local attachment = handle:FindFirstChild("EnchantAttachment")
	if not attachment then
		attachment = Instance.new("Attachment")
		attachment.Name = "EnchantAttachment"
		attachment.Parent = handle
	end
	
	-- 3. ParticleEmitter
	local oldEmitter = attachment:FindFirstChild("EnchantParticles")
	if oldEmitter then oldEmitter:Destroy() end
	
	-- [NEW] Look for Custom Templates from ReplicatedStorage
	local effectsFolder = ReplicatedStorage:FindFirstChild("EnchantEffects")
	local customTemplate = effectsFolder and effectsFolder:FindFirstChild(enchant)
	
	if customTemplate then
		-- If it's a folder, clone all its children (allows multiple emitters per enchant)
		if customTemplate:IsA("Folder") or customTemplate:IsA("Model") then
			for _, effect in ipairs(customTemplate:GetChildren()) do
				local clone = effect:Clone()
				clone.Name = "EnchantParticles"
				if clone:IsA("ParticleEmitter") then
					clone.Enabled = true
				end
				clone.Parent = attachment
			end
		else
			-- If it's a single emitter/effect
			local clone = customTemplate:Clone()
			clone.Name = "EnchantParticles"
			if clone:IsA("ParticleEmitter") then
				clone.Enabled = true
			end
			clone.Parent = attachment
		end
	else
		-- Fallback to Code-generated Particles
		local p = config.Particle
		if p then
			local emitter = Instance.new("ParticleEmitter")
			emitter.Name = "EnchantParticles"
			emitter.Texture = p.Texture or "rbxasset://textures/particles/sparkles_main.dds"
			emitter.Color = ColorSequence.new(config.Color)
			emitter.Size = p.Size or NumberSequence.new(0.5)
			emitter.Rate = p.Rate or 30
			emitter.Speed = p.Speed or NumberRange.new(2, 5)
			emitter.SpreadAngle = Vector2.new(p.Spread or 0, p.Spread or 0)
			emitter.Lifetime = p.Lifetime or NumberRange.new(0.5, 1.5)
			emitter.Transparency = p.Transparency or NumberSequence.new(0)
			
			emitter.Enabled = true
			emitter.LockedToPart = true
			emitter.LightEmission = 1
			emitter.LightInfluence = 0
			emitter.Brightness = 3
			emitter.ZOffset = 0.5
			emitter.Orientation = Enum.ParticleOrientation.FacingCamera
			emitter.Parent = attachment
			
			task.spawn(function()
				emitter:Emit(15) -- Force a burst to confirm it's working
			end)
		end
	end
end

local function onDescendantAdded(descendant)
	if descendant:IsA("Tool") then
		applyVisuals(descendant)
		descendant:GetAttributeChangedSignal("EnchantEffect"):Connect(function()
			applyVisuals(descendant)
		end)
	end
end

-- Monitor workspace for all tools (equipped or on ground)
workspace.DescendantAdded:Connect(onDescendantAdded)
for _, v in ipairs(workspace:GetDescendants()) do
	onDescendantAdded(v)
end

-- Monitor all players' backpacks
local function monitorPlayer(p)
	local function onBackpackAdded(bp)
		bp.ChildAdded:Connect(onDescendantAdded)
		for _, tool in ipairs(bp:GetChildren()) do
			onDescendantAdded(tool)
		end
	end
	p.ChildAdded:Connect(function(child)
		if child:IsA("Backpack") then onBackpackAdded(child) end
	end)
	local b = p:FindFirstChild("Backpack")
	if b then onBackpackAdded(b) end
end

Players.PlayerAdded:Connect(monitorPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	monitorPlayer(p)
end
