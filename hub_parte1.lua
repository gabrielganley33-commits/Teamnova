-- LIMSYBER HUB v2 ASCII | sem acentos/simbolos, debug com notificacao (Delta / Roblox)
local StarterGui = game:GetService("StarterGui")
local function notify(title, text, dur)
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = dur or 12 })
	end)
end

local ok, err = pcall(function()

local env = (getgenv and getgenv()) or {}
local KEY_LOADED, KEY_SHARED = "lsb_ld_ascii", "lsb_sh_ascii"
if env[KEY_LOADED] then
	error("ja carregado nesta sessao (reentre no jogo para recarregar)")
end
env[KEY_LOADED] = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer
local camera = workspace.CurrentCamera
local mouse = lp:GetMouse()

local conns = {}
local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end

local function rnd(n)
	local t = table.create(n or 8)
	for i = 1, (n or 8) do t[i] = string.char(math.random(97, 122)) end
	return table.concat(t)
end

local S = {
	aimbot = false, legit = true, aimPart = "Cabeca", activation = "Sempre",
	teamCheck = true, wallCheck = true, fov = 120, smooth = 0.20,
	fly = false, flySpeed = 50, walk = false, walkSpeed = 32,
	jump = false, jumpPower = 80, infJump = false, ghost = false, spin = false,
	fullbright = false, nolag = false, fpsBooster = false, fpsIntensity = "Media",
	esp = false, espBox = true, espName = true, espHealth = true, espDistance = true,
	espTracer = false, espChams = false, espAllies = false, espMax = 1000,
}

local LEGIT_MAX_DEG_PER_SEC = 220

local C = {
	ally = Color3.fromRGB(90, 220, 130), enemy = Color3.fromRGB(70, 160, 255),
	blue = Color3.fromRGB(70, 110, 255), bg = Color3.fromRGB(6, 8, 18),
	panel = Color3.fromRGB(10, 13, 28), card = Color3.fromRGB(14, 17, 36),
	stroke = Color3.fromRGB(45, 65, 160), text = Color3.fromRGB(230, 234, 250),
	mute = Color3.fromRGB(140, 150, 190), knobOff = Color3.fromRGB(90, 95, 120),
	trackOff = Color3.fromRGB(35, 38, 58),
}

local function eff() return { fov = S.fov, wall = S.wallCheck, smooth = S.smooth } end

local function getParts()
	local char = lp.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if hum and root and hum:GetState() ~= Enum.HumanoidStateType.Dead then
		return hum, root
	end
end

------------------------------------------------------------------
-- Aimbot (camera, sem hook)
------------------------------------------------------------------
local currentTarget
local jitter, jitterUntil = Vector3.zero, 0
local altPart, altUntil = "Cabeca", 0

local function resolveAimName()
	if S.aimPart == "Alternar" then
		local now = os.clock()
		if now >= altUntil then
			altPart = (altPart == "Cabeca") and "Peito" or "Cabeca"
			altUntil = now + 0.6 + math.random() * 0.9
		end
		return altPart
	end
	return S.aimPart
end

local function getAimPart(char, name)
	if name == "Cabeca" then
		return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	end
	return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		or char:FindFirstChild("HumanoidRootPart")
end

local function getValidCharacter(plr)
	if plr == lp then return nil end
	if S.teamCheck and lp.Team ~= nil and plr.Team == lp.Team then return nil end
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	return char
end

local function isVisible(part, char)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { lp.Character, char }
	local origin = camera.CFrame.Position
	return workspace:Raycast(origin, part.Position - origin, params) == nil
end

local function getTarget(aimName)
	local e = eff()
	local vp = camera.ViewportSize
	local center = Vector2.new(vp.X / 2, vp.Y / 2)
	local best, bestScore
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = getValidCharacter(plr)
		local part = char and getAimPart(char, aimName)
		if part then
			local pos, onScreen = camera:WorldToViewportPoint(part.Position)
			if onScreen then
				local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
				if d <= e.fov and (not e.wall or isVisible(part, char)) then
					if not bestScore or d < bestScore then
						best, bestScore = part, d
					end
				end
			end
		end
	end
	return best
end

local function activationOk()
	return S.activation == "Sempre"
		or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
end

local function aimStep(dt)
	local e = eff()
	local cf = camera.CFrame
	local aimPos = currentTarget.Position
	if S.legit then
		if os.clock() >= jitterUntil then
			jitter = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1) * 0.25
			jitterUntil = os.clock() + 0.1 + math.random() * 0.2
		end
		aimPos = aimPos + jitter
	end
	local goal = CFrame.lookAt(cf.Position, aimPos)
	local total = math.acos(math.clamp(cf.LookVector:Dot(goal.LookVector), -1, 1))
	if total < 1e-4 then return end
	local alpha = 1 - (1 - e.smooth) ^ (dt * 60)
	if S.legit then
		alpha = math.min(alpha, math.rad(LEGIT_MAX_DEG_PER_SEC) * dt / total)
	end
	camera.CFrame = cf:Lerp(goal, math.min(alpha, 1))
end

connect(RunService.RenderStepped, function(dt)
	if not S.aimbot or not activationOk() then currentTarget = nil return end
	currentTarget = getTarget(resolveAimName())
	if currentTarget then aimStep(dt) end
end)

------------------------------------------------------------------
-- Voar
------------------------------------------------------------------
local bodyVel, bodyGyro, flyConn
local controls
local function getControls()
	if controls ~= nil then return controls or nil end
	local okc, res = pcall(function()
		local pm = lp.PlayerScripts:FindFirstChild("PlayerModule")
		return pm and require(pm):GetControls()
	end)
	controls = (okc and res) or false
	return controls or nil
end

local function ensureMovers(root)
	if not bodyVel or bodyVel.Parent ~= root then
		if bodyVel then bodyVel:Destroy() end
		bodyVel = Instance.new("BodyVelocity")
		bodyVel.Name = rnd()
		bodyVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
		bodyVel.Velocity = Vector3.zero
		bodyVel.Parent = root
	end
	if not bodyGyro or bodyGyro.Parent ~= root then
		if bodyGyro then bodyGyro:Destroy() end
		bodyGyro = Instance.new("BodyGyro")
		bodyGyro.Name = rnd()
		bodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
		bodyGyro.P = 9e4
		bodyGyro.CFrame = root.CFrame
		bodyGyro.Parent = root
	end
end

local function stopFly()
	if flyConn then flyConn:Disconnect() flyConn = nil end
	if bodyVel then bodyVel:Destroy() bodyVel = nil end
	if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
	local hum = getParts()
	if hum then hum.PlatformStand = false end
	S.fly = false
end

local function startFly()
	if flyConn then return true end
	local hum, rootPart = getParts()
	if not hum then return false end
	hum.PlatformStand = true
	ensureMovers(rootPart)
	flyConn = RunService.Heartbeat:Connect(function()
		local h, r = getParts()
		if not h then stopFly() return end
		local cf = camera.CFrame
		local dir
		local c = getControls()
		if c then
			local okc, mv = pcall(c.GetMoveVector, c)
			if okc and typeof(mv) == "Vector3" then
				dir = cf.LookVector * -mv.Z + cf.RightVector * mv.X
			end
		end
		if not dir then
			local move = h.MoveDirection
			local look = cf.LookVector
			local flatDir = Vector3.new(look.X, 0, look.Z)
			if flatDir.Magnitude > 0 then flatDir = flatDir.Unit end
			dir = move + Vector3.new(0, look.Y * move:Dot(flatDir), 0)
		end
		if dir.Magnitude > 1 then dir = dir.Unit end
		local vertical = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertical = vertical + 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.C) then vertical = vertical - 1 end
		local vel = dir * S.flySpeed + Vector3.new(0, vertical * S.flySpeed, 0)
		ensureMovers(r)
		bodyVel.Velocity = vel
		r.AssemblyLinearVelocity = vel
		h.PlatformStand = true
		local look = cf.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude > 0 then
			bodyGyro.CFrame = CFrame.lookAt(r.Position, r.Position + flat.Unit)
		end
	end)
	return true
end

------------------------------------------------------------------
-- Andar / pular
------------------------------------------------------------------
local humConns = {}

local function applyHumanoid(hum)
	if S.walk and hum.WalkSpeed ~= S.walkSpeed then hum.WalkSpeed = S.walkSpeed end
	if S.jump then
		if not hum.UseJumpPower then hum.UseJumpPower = true end
		if hum.JumpPower ~= S.jumpPower then hum.JumpPower = S.jumpPower end
	end
end

local function clearHumConns()
	for _, c in ipairs(humConns) do c:Disconnect() end
	table.clear(humConns)
end

local function bindHumanoid(char)
	clearHumConns()
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum or lp.Character ~= char then return end
	table.insert(humConns, hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function() applyHumanoid(hum) end))
	table.insert(humConns, hum:GetPropertyChangedSignal("JumpPower"):Connect(function() applyHumanoid(hum) end))
end

connect(lp.CharacterAdded, bindHumanoid)
if lp.Character then bindHumanoid(lp.Character) end

connect(UserInputService.JumpRequest, function()
	if S.infJump then
		local hum = getParts()
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

------------------------------------------------------------------
-- Ghost Mode e Spin Player
------------------------------------------------------------------
connect(RunService.Stepped, function()
	local char = lp.Character
	if not char then return end
	if S.ghost then
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") and d.CanCollide then
				d.CanCollide = false
			end
		end
	end
end)

local function restoreCollision()
	local char = lp.Character
	if not char then return end
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
			d.CanCollide = true
		end
	end
end

connect(RunService.Heartbeat, function(dt)
	if S.spin then
		local _, r = getParts()
		if r then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(180) * dt, 0) end
	end
end)

------------------------------------------------------------------
-- Fullbright
------------------------------------------------------------------
local lightingOriginal = {
	Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
	GlobalShadows = Lighting.GlobalShadows, OutdoorAmbient = Lighting.OutdoorAmbient,
	Ambient = Lighting.Ambient, FogEnd = Lighting.FogEnd,
}

local function applyFullbright(on)
	if on then
		Lighting.Brightness = 3
		Lighting.ClockTime = 14
		Lighting.GlobalShadows = false
		Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
		Lighting.Ambient = Color3.fromRGB(180, 180, 180)
		Lighting.FogEnd = 1e6
	else
		Lighting.Brightness = lightingOriginal.Brightness
		Lighting.ClockTime = lightingOriginal.ClockTime
		Lighting.GlobalShadows = lightingOriginal.GlobalShadows
		Lighting.OutdoorAmbient = lightingOriginal.OutdoorAmbient
		Lighting.Ambient = lightingOriginal.Ambient
		Lighting.FogEnd = lightingOriginal.FogEnd
	end
end

------------------------------------------------------------------
-- No Lag
------------------------------------------------------------------
local noLagDisabled = {}
local noLagConn
local EFFECT_CLASSES = { "ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles" }

local function disableEffect(inst)
	if inst.Enabled == nil then return end
	if noLagDisabled[inst] ~= nil then return end
	noLagDisabled[inst] = inst.Enabled
	inst.Enabled = false
end

local function applyNoLag(on)
	if on then
		for _, cls in ipairs(EFFECT_CLASSES) do
			for _, inst in ipairs(Workspace:GetDescendants()) do
				if inst:IsA(cls) then disableEffect(inst) end
			end
		end
		noLagConn = Workspace.DescendantAdded:Connect(function(inst)
			for _, cls in ipairs(EFFECT_CLASSES) do
				if inst:IsA(cls) then disableEffect(inst) break end
			end
		end)
	else
		if noLagConn then noLagConn:Disconnect() noLagConn = nil end
		for inst, wasEnabled in pairs(noLagDisabled) do
			if inst and inst.Parent then inst.Enabled = wasEnabled end
		end
		table.clear(noLagDisabled)
	end
end

------------------------------------------------------------------
-- FPS Booster
------------------------------------------------------------------
local postEffectsDisabled = {}
local INTENSITY_QUALITY = {
	Baixa = Enum.SavedQualitySetting.QualityLevel5,
	Media = Enum.SavedQualitySetting.QualityLevel3,
	Alta = Enum.SavedQualitySetting.QualityLevel1,
}

local function applyFpsBooster(on)
	local settingsOk, gameSettings = pcall(function()
		return UserSettings():GetService("UserGameSettings")
	end)
	if on then
		if settingsOk then
			pcall(function()
				gameSettings.SavedQualityLevel = INTENSITY_QUALITY[S.fpsIntensity] or Enum.SavedQualitySetting.QualityLevel3
			end)
		end
		for _, inst in ipairs(Lighting:GetChildren()) do
			if inst:IsA("PostEffect") and inst.Enabled then
				postEffectsDisabled[inst] = true
				inst.Enabled = false
			end
		end
	else
		if settingsOk then
			pcall(function() gameSettings.SavedQualityLevel = Enum.SavedQualitySetting.Automatic end)
		end
		for inst in pairs(postEffectsDisabled) do
			if inst and inst.Parent then inst.Enabled = true end
		end
		table.clear(postEffectsDisabled)
	end
end

------------------------------------------------------------------
-- Base visual
------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = rnd(10)
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parented = pcall(function()
	gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not parented or not gui.Parent then
	gui.Parent = lp:WaitForChild("PlayerGui")
end

local function stroke(obj, color, thickness)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = color
	s.Thickness = thickness or 1
	s.Parent = obj
	return s
end

local function corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = obj
	return c
end

local espLayer = Instance.new("Frame")
espLayer.Name = rnd(10)
espLayer.Size = UDim2.new(1, 0, 1, 0)
espLayer.BackgroundTransparency = 1
espLayer.Active = false
espLayer.Parent = gui

------------------------------------------------------------------
-- ESP
------------------------------------------------------------------
local espObjects = {}

local function mkFrame(parent, color)
	local f = Instance.new("Frame")
	f.Name = rnd()
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Visible = false
	f.Parent = parent
	return f
end

local function mkLabel(anchor)
	local l = Instance.new("TextLabel")
	l.Name = rnd()
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromOffset(140, 14)
	l.AnchorPoint = anchor
	l.Font = Enum.Font.GothamBold
	l.TextSize = 12
	l.TextStrokeTransparency = 0.4
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Visible = false
	l.Parent = espLayer
	return l
end

local function setLine(frame, a, b, thickness, color)
	local delta = b - a
	frame.Size = UDim2.fromOffset(delta.Magnitude, thickness)
	frame.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	frame.BackgroundColor3 = color
	frame.Visible = true
end

local function createESP()
	local o = {}
	o.box = Instance.new("Frame")
	o.box.Name = rnd()
	o.box.BackgroundTransparency = 1
	o.box.BorderSizePixel = 0
	o.box.Visible = false
	o.box.Parent = espLayer
	o.boxStroke = stroke(o.box, C.enemy, 1.5)
	o.name = mkLabel(Vector2.new(0.5, 1))
	o.dist = mkLabel(Vector2.new(0.5, 0))
	o.hpBg = mkFrame(espLayer, Color3.fromRGB(20, 20, 20))
	o.hpBg.AnchorPoint = Vector2.new(1, 0)
	o.hpFill = Instance.new("Frame")
	o.hpFill.Name = rnd()
	o.hpFill.BorderSizePixel = 0
	o.hpFill.AnchorPoint = Vector2.new(0, 1)
	o.hpFill.Position = UDim2.new(0, 0, 1, 0)
	o.hpFill.Parent = o.hpBg
	o.tracer = mkFrame(espLayer, C.enemy)
	o.dot = mkFrame(espLayer, C.enemy)
	o.dot.Size = UDim2.fromOffset(6, 6)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = o.dot
	return o
end

local function hideESP(o)
	o.box.Visible = false
	o.name.Visible = false
	o.dist.Visible = false
	o.hpBg.Visible = false
	o.tracer.Visible = false
	o.dot.Visible = false
	if o.highlight then o.highlight.Enabled = false end
end

local function destroyESP(plr)
	local o = espObjects[plr]
	if not o then return end
	for _, key in ipairs({ "box", "name", "dist", "hpBg", "tracer", "dot" }) do
		o[key]:Destroy()
	end
	if o.highlight then o.highlight:Destroy() end
	espObjects[plr] = nil
end

local function updateESP(plr, o, vp)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local rootPart = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	if not (hum and rootPart and head and hum.Health > 0) then return hideESP(o) end
	local ally = lp.Team ~= nil and plr.Team == lp.Team
	if ally and not S.espAllies then return hideESP(o) end
	local dist = (camera.CFrame.Position - rootPart.Position).Magnitude
	if dist > S.espMax then return hideESP(o) end
	local color = ally and C.ally or C.enemy

	if S.espChams then
		if not o.highlight or o.highlight.Parent ~= gui then
			if o.highlight then o.highlight:Destroy() end
			local h = Instance.new("Highlight")
			h.Name = rnd()
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.FillTransparency = 0.55
			h.OutlineColor = Color3.new(1, 1, 1)
			h.Adornee = char
			h.Parent = gui
			o.highlight = h
		end
		o.highlight.Adornee = char
		o.highlight.FillColor = color
		o.highlight.Enabled = true
	elseif o.highlight then
		o.highlight.Enabled = false
	end

	local headPos, headOnScreen = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
	local footPos, footOnScreen = camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))
	if not headOnScreen and not footOnScreen then return hideESP(o) end

	local top, bottom = Vector2.new(headPos.X, headPos.Y), Vector2.new(footPos.X, footPos.Y)
	local height = math.max(bottom.Y - top.Y, 1)
	local width = height * 0.55
	local centerX = (top.X + bottom.X) / 2

	if S.espBox then
		o.box.Size = UDim2.fromOffset(width, height)
		o.box.Position = UDim2.fromOffset(centerX, (top.Y + bottom.Y) / 2)
		o.boxStroke.Color = color
		o.box.Visible = true
	else
		o.box.Visible = false
	end
	if S.espName then
		o.name.Text = plr.Name
		o.name.Position = UDim2.fromOffset(centerX, top.Y - 2)
		o.name.Visible = true
	else
		o.name.Visible = false
	end
	if S.espDistance then
		o.dist.Text = string.format("%d m", dist / 3.57)
		o.dist.Position = UDim2.fromOffset(centerX, bottom.Y + 2)
		o.dist.Visible = true
	else
		o.dist.Visible = false
	end
	if S.espHealth then
		o.hpBg.Size = UDim2.fromOffset(4, height)
		o.hpBg.Position = UDim2.fromOffset(centerX - width / 2 - 6, (top.Y + bottom.Y) / 2)
		local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		o.hpFill.Size = UDim2.new(1, 0, pct, 0)
		o.hpFill.BackgroundColor3 = Color3.fromRGB(255 * (1 - pct), 255 * pct, 40)
		o.hpBg.Visible = true
	else
		o.hpBg.Visible = false
	end
	if S.espTracer then
		setLine(o.tracer, Vector2.new(vp.X / 2, vp.Y), Vector2.new(centerX, bottom.Y), 1, color)
	else
		o.tracer.Visible = false
	end
	o.dot.Position = UDim2.fromOffset(centerX, top.Y)
	o.dot.BackgroundColor3 = color
	o.dot.Visible = true
end

connect(RunService.RenderStepped, function()
	local vp = camera.ViewportSize
	if not S.esp then
		for _,
