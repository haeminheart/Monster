local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MonsterConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MonsterConfig"))
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")

local MonsterAI = {}
MonsterAI.__index = MonsterAI

function MonsterAI.new(model, monsterType)
	local self = setmetatable({}, MonsterAI)
	
	self.Model = model
	self.Humanoid = model:FindFirstChildOfClass("Humanoid")
	self.RootPart = model:FindFirstChild("HumanoidRootPart")
	
	self.Config = MonsterConfig[monsterType] or MonsterConfig.Default
	
	self.State = "Idle" -- Idle, Chase, Attack
	self.Target = nil
	self.LastAttackTime = 0
	self.LastPathTime = 0
	self.Path = PathfindingService:CreatePath()
	self.Waypoints = {}
	self.CurrentWaypointIndex = 2
	
	-- [NEW] Status Effects
	self.StatusEffects = {} -- [EffectName] = {ExpireTime, Data}
	self.IsStunned = false
	
	
	-- Initialize Humanoid properties
	if self.Humanoid then
		self.Humanoid.MaxHealth = self.Config.Health
		self.Humanoid.Health = self.Config.Health
		self.Humanoid.WalkSpeed = self.Config.WalkSpeed
		
		-- Setup Animations
		self.Animator = self.Humanoid:FindFirstChildOfClass("Animator")
		if not self.Animator then
			self.Animator = Instance.new("Animator")
			self.Animator.Parent = self.Humanoid
		end
		
		self.AnimationTracks = {}
		if self.Config.Animations then
			for name, id in pairs(self.Config.Animations) do
				local anim = Instance.new("Animation")
				anim.AnimationId = id
				self.AnimationTracks[name] = self.Animator:LoadAnimation(anim)
			end
		end
	end
	
	return self
end

function MonsterAI:FindTarget()
	local closestPlayer = nil
	local closestDist = self.Config.DetectionRange
	
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character and character:FindFirstChild("HumanoidRootPart") and character.Humanoid.Health > 0 then
			local dist = (character.HumanoidRootPart.Position - self.RootPart.Position).Magnitude
			if dist < closestDist then
				closestDist = dist
				closestPlayer = character
			end
		end
	end
	
	return closestPlayer
end

function MonsterAI:Update(dt)
	if not self.Model or not self.Model.Parent or self.Humanoid.Health <= 0 then
		return
	end
	
	self.Target = self:FindTarget()
	
	if self.Target then
		local dist = (self.Target.HumanoidRootPart.Position - self.RootPart.Position).Magnitude
		
		if dist <= self.Config.AttackRange then
			self:SetState("Attack")
		else
			self:SetState("Chase")
		end
	else
		self:SetState("Idle")
	end
	
	self:UpdateStatusEffects(dt)
	
	if self.IsStunned then
		self.Humanoid:MoveTo(self.RootPart.Position)
		return
	end

	self:ProcessState()
end

function MonsterAI:UpdateStatusEffects(dt)
	local currentTime = tick()
	local stunActive = false
	
	for effectName, effectData in pairs(self.StatusEffects) do
		if currentTime > effectData.ExpireTime then
			self.StatusEffects[effectName] = nil
			-- Reset speed if Ice expired
			if effectName == "Ice" then
				self.Humanoid.WalkSpeed = self.Config.WalkSpeed
			end
			continue
		end
		
		-- Apply periodic effects
		if effectName == "Fire" then
			self.Humanoid:TakeDamage(effectData.DamagePerSecond * dt)
		elseif effectName == "Poison" then
			self.Humanoid:TakeDamage(effectData.DamagePerTick * dt)
		elseif effectName == "Electric" then
			stunActive = true
		end
	end
	
	self.IsStunned = stunActive
end

function MonsterAI:ApplyStatusEffect(effectName, config)
	local currentTime = tick()
	
	if effectName == "Fire" then
		self.StatusEffects["Fire"] = {
			ExpireTime = currentTime + config.Duration,
			DamagePerSecond = config.DamagePerSecond
		}
	elseif effectName == "Ice" then
		self.StatusEffects["Ice"] = {
			ExpireTime = currentTime + config.Duration
		}
		self.Humanoid.WalkSpeed = self.Config.WalkSpeed * config.SlowAmount
	elseif effectName == "Electric" then
		if math.random() <= config.StunChance then
			self.StatusEffects["Electric"] = {
				ExpireTime = currentTime + config.StunDuration
			}
		end
	elseif effectName == "Poison" then
		self.StatusEffects["Poison"] = {
			ExpireTime = currentTime + config.Duration,
			DamagePerTick = config.TotalDamage / config.Duration
		}
	end
	
	-- Visual feedback (simple color change)
	self:ApplyEffectVisual(effectName, config.Color)
end

function MonsterAI:ApplyEffectVisual(name, color)
	for _, part in ipairs(self.Model:GetChildren()) do
		if part:IsA("BasePart") then
			local highlight = part:FindFirstChild("EffectHighlight") or Instance.new("SelectionBox")
			highlight.Name = "EffectHighlight"
			highlight.Adornee = part
			highlight.Color3 = color
			highlight.Transparency = 0.5
			highlight.Parent = part
			
			task.delay(1, function()
				if highlight.Parent then highlight:Destroy() end
			end)
		end
	end
end

function MonsterAI:SetState(newState)
	if self.State == newState then return end
	self.State = newState
	-- print("State changed to: " .. newState)
	
	self:UpdateAnimation()
end

function MonsterAI:UpdateAnimation()
	-- Stop all unrelated animations (optional optimization)
	-- local currentTrack = self.AnimationTracks[self.State]
	
	if self.State == "Chase" then
		self:PlayAnimation("Walk")
	elseif self.State == "Idle" then
		self:PlayAnimation("Idle")
	end
end

function MonsterAI:PlayAnimation(name)
	local track = self.AnimationTracks[name]
	if track and not track.IsPlaying then
		-- Stop others
		for n, t in pairs(self.AnimationTracks) do
			if n ~= name and n ~= "Attack" then -- Don't stop attack abruptly if blended, but here we simple swap
				t:Stop(0.2)
			end
		end
		track:Play(0.2)
	end
end

function MonsterAI:ProcessState()
	if self.State == "Chase" and self.Target then
		self:MoveToTarget(self.Target)
	elseif self.State == "Attack" and self.Target then
		self.Humanoid:MoveTo(self.RootPart.Position) -- Stop moving
		self:Attack()
	elseif self.State == "Idle" then
		-- Optional: Implement random wandering here
	end
end

function MonsterAI:MoveToTarget(target)
	local currentTime = tick()
	
	-- Recalculate path every 1 second or if no waypoints
	if currentTime - self.LastPathTime > 1.0 then
		self.LastPathTime = currentTime
		
		local success, errorMessage = pcall(function()
			self.Path:ComputeAsync(self.RootPart.Position, target.HumanoidRootPart.Position)
		end)
		
		if success and self.Path.Status == Enum.PathStatus.Success then
			self.Waypoints = self.Path:GetWaypoints()
			self.CurrentWaypointIndex = 2 -- Skip first waypoint (current pos)
		end
	end
	
	-- Follow waypoints
	if self.Waypoints and #self.Waypoints >= self.CurrentWaypointIndex then
		local waypoint = self.Waypoints[self.CurrentWaypointIndex]
		self.Humanoid:MoveTo(waypoint.Position)
		
		-- Check if reached waypoint
		if (self.RootPart.Position - waypoint.Position).Magnitude < 4 then
			self.CurrentWaypointIndex = self.CurrentWaypointIndex + 1
			
			-- Jump if needed
			if waypoint.Action == Enum.PathWaypointAction.Jump then
				self.Humanoid.Jump = true
			end
		end
	else
		-- Fallback: Direct Line of Sight Move
		self.Humanoid:MoveTo(target.HumanoidRootPart.Position)
	end
end

function MonsterAI:Attack()
	local currentTime = tick()
	if currentTime - self.LastAttackTime >= self.Config.AttackCooldown then
		self.LastAttackTime = currentTime
		-- print("Attacking target!")
		
		-- Simple damage logic
		if self.Target and self.Target:FindFirstChild("Humanoid") then
			self.Target.Humanoid:TakeDamage(self.Config.Damage)
			print("MonsterAI: Damage dealt to " .. self.Target.Name)
			
			-- Play damage sound
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://12222200" -- Classic 'Oof' sound as a test/fallback
			sound.Volume = 1.0
			sound.Parent = self.Target:FindFirstChild("Head") or self.Target.PrimaryPart
			
			if sound.Parent then
				sound:Play()
				game:GetService("Debris"):AddItem(sound, 2)
			end
		end
		
		self:PlayAnimation("Attack")
	end
end

return MonsterAI
