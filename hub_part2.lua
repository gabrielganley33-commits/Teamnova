		return
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp then
			if not espObjects[plr] then espObjects[plr] = createESP() end
			updateESP(plr, espObjects[plr], vp)
		end
	end
end)

connect(Players.PlayerRemoving, destroyESP)

------------------------------------------------------------------
-- Teleporte (waypoints salvos)
------------------------------------------------------------------
local waypoints = {}

local function teleportTo(cf)
	local _, hroot = getParts()
	if not hroot then return false end
	if flyConn then stopFly() end
	hroot.CFrame = cf + Vector3.new(0, 3, 0)
	return true
end

local function saveWaypoint(name)
	local _, hroot = getParts()
	if not hroot or name == "" then return false end
	table.insert(waypoints, { name = name, cf = hroot.CFrame })
	return true
end

------------------------------------------------------------------
-- Janela principal
------------------------------------------------------------------
local root = Instance.new("Frame")
root.Size = UDim2.fromOffset(900, 560)
root.Position = UDim2.fromOffset(40, 60)
root.BackgroundColor3 = C.bg
root.BorderSizePixel = 0
root.Active = true
root.Parent = gui
corner(root, 14)
stroke(root, C.stroke, 2)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 260, 1, 0)
sidebar.BackgroundColor3 = C.panel
sidebar.BorderSizePixel = 0
sidebar.Active = true
sidebar.Draggable = true
sidebar.Parent = root
corner(sidebar, 14)

local sideCover = Instance.new("Frame")
sideCover.Size = UDim2.new(0, 14, 1, 0)
sideCover.Position = UDim2.new(1, -14, 0, 0)
sideCover.BackgroundColor3 = C.panel
sideCover.BorderSizePixel = 0
sideCover.Parent = sidebar

local sideDivider = Instance.new("Frame")
sideDivider.Size = UDim2.new(0, 1, 1, 0)
sideDivider.Position = UDim2.new(1, 0, 0, 0)
sideDivider.BackgroundColor3 = C.stroke
sideDivider.BorderSizePixel = 0
sideDivider.Parent = sidebar

local headTitle = Instance.new("TextLabel")
headTitle.BackgroundTransparency = 1
headTitle.Position = UDim2.fromOffset(20, 18)
headTitle.Size = UDim2.fromOffset(180, 26)
headTitle.Font = Enum.Font.GothamBlack
headTitle.TextSize = 20
headTitle.TextXAlignment = Enum.TextXAlignment.Left
headTitle.TextColor3 = C.text
headTitle.Text = "LIMSYBER "
headTitle.Parent = sidebar

local headTitleAccent = Instance.new("TextLabel")
headTitleAccent.BackgroundTransparency = 1
headTitleAccent.Position = UDim2.fromOffset(130, 18)
headTitleAccent.Size = UDim2.fromOffset(80, 26)
headTitleAccent.Font = Enum.Font.GothamBlack
headTitleAccent.TextSize = 20
headTitleAccent.TextXAlignment = Enum.TextXAlignment.Left
headTitleAccent.TextColor3 = C.blue
headTitleAccent.Text = "HUB"
headTitleAccent.Parent = sidebar

local headSub = Instance.new("TextLabel")
headSub.BackgroundTransparency = 1
headSub.Position = UDim2.fromOffset(20, 44)
headSub.Size = UDim2.fromOffset(220, 16)
headSub.Font = Enum.Font.Gotham
headSub.TextSize = 11
headSub.TextXAlignment = Enum.TextXAlignment.Left
headSub.TextColor3 = C.mute
headSub.Text = "ACESSO LOCAL / SEM SILENT"
headSub.Parent = sidebar

local gearBtn = Instance.new("TextButton")
gearBtn.Size = UDim2.fromOffset(28, 28)
gearBtn.Position = UDim2.new(1, -46, 0, 18)
gearBtn.BackgroundColor3 = C.card
gearBtn.Text = "menu"
gearBtn.Font = Enum.Font.GothamBold
gearBtn.TextSize = 10
gearBtn.TextColor3 = C.text
gearBtn.Parent = sidebar
corner(gearBtn, 14)

local navHolder = Instance.new("Frame")
navHolder.Size = UDim2.new(1, -24, 1, -90)
navHolder.Position = UDim2.fromOffset(12, 78)
navHolder.BackgroundTransparency = 1
navHolder.Parent = sidebar
local navList = Instance.new("UIListLayout")
navList.Padding = UDim.new(0, 6)
navList.SortOrder = Enum.SortOrder.LayoutOrder
navList.Parent = navHolder

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -260, 1, 0)
content.Position = UDim2.fromOffset(260, 0)
content.BackgroundTransparency = 1
content.Parent = root

local contentHeader = Instance.new("Frame")
contentHeader.Size = UDim2.new(1, 0, 0, 70)
contentHeader.BackgroundTransparency = 1
contentHeader.Parent = content

local pageTitle = Instance.new("TextLabel")
pageTitle.BackgroundTransparency = 1
pageTitle.Position = UDim2.fromOffset(24, 18)
pageTitle.Size = UDim2.fromOffset(300, 32)
pageTitle.Font = Enum.Font.GothamBlack
pageTitle.TextSize = 22
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.TextColor3 = C.text
pageTitle.Text = "PLAYER"
pageTitle.Parent = contentHeader

local pagesHolder = Instance.new("Frame")
pagesHolder.Size = UDim2.new(1, 0, 1, -70)
pagesHolder.Position = UDim2.fromOffset(0, 70)
pagesHolder.BackgroundTransparency = 1
pagesHolder.Parent = content

local tabs, pages = {}, {}

local function makeNavButton(order, name)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 44)
	btn.BackgroundColor3 = C.panel
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.LayoutOrder = order
	btn.Parent = navHolder
	corner(btn, 8)

	local activeBg = Instance.new("Frame")
	activeBg.Size = UDim2.new(1, 0, 1, 0)
	activeBg.BackgroundColor3 = C.card
	activeBg.BackgroundTransparency = 1
	activeBg.Parent = btn
	corner(activeBg, 8)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(3, 22)
	bar.AnchorPoint = Vector2.new(0, 0.5)
	bar.Position = UDim2.new(0, 2, 0.5, 0)
	bar.BackgroundColor3 = C.blue
	bar.BackgroundTransparency = 1
	bar.Parent = btn
	corner(bar, 2)

	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -40, 1, 0)
	lbl.Position = UDim2.fromOffset(36, 0)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = C.mute
	lbl.Text = name
	lbl.ZIndex = 2
	lbl.Parent = btn

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, -24, 1, -12)
	page.Position = UDim2.fromOffset(12, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = C.stroke
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = pagesHolder

	local grid = Instance.new("UIGridLayout")
	grid.CellPadding = UDim2.fromOffset(14, 14)
	grid.CellSize = UDim2.fromOffset(300, 230)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = page

	tabs[name] = { btn = btn, bar = bar, lbl = lbl, activeBg = activeBg }
	pages[name] = page
	return page
end

local function selectTab(name)
	for n, t in pairs(tabs) do
		local active = n == name
		t.bar.BackgroundTransparency = active and 0 or 1
		t.activeBg.BackgroundTransparency = active and 0 or 1
		t.lbl.TextColor3 = active and C.text or C.mute
		pages[n].Visible = active
	end
	pageTitle.Text = string.upper(name)
end

local pgPlayer = makeNavButton(1, "Player")
local pgTele = makeNavButton(2, "Teleporte")
local pgESP = makeNavButton(3, "ESP")
local pgAimbot = makeNavButton(4, "Aimbot")

for name, t in pairs(tabs) do
	t.btn.MouseButton1Click:Connect(function() selectTab(name) end)
end

local function makeCard(parent, order, title)
	local card = Instance.new("Frame")
	card.BackgroundColor3 = C.card
	card.LayoutOrder = order
	card.Parent = parent
	corner(card, 10)
	stroke(card, C.stroke, 1)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 14)
	pad.PaddingLeft = UDim.new(0, 14)
	pad.PaddingRight = UDim.new(0, 14)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.Parent = card
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = card
	if title then
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, 0, 0, 20)
		t.Font = Enum.Font.GothamBold
		t.TextSize = 15
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = C.text
		t.Text = title
		t.LayoutOrder = 0
		t.Parent = card
	end
	return card
end

local function pillToggle(parent, order, label, key, onChange, desc)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, desc and 48 or 24)
	row.LayoutOrder = order
	row.Parent = parent
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -56, 0, 20)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = C.text
	lbl.Text = label
	lbl.Parent = row
	local track = Instance.new("Frame")
	track.Size = UDim2.fromOffset(40, 20)
	track.Position = UDim2.new(1, -40, 0, 0)
	track.BackgroundColor3 = S[key] and C.blue or C.trackOff
	track.Parent = row
	corner(track, 10)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(16, 16)
	knob.Position = S[key] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.Parent = track
	corner(knob, 8)
	if desc then
		local d = Instance.new("TextLabel")
		d.BackgroundTransparency = 1
		d.Position = UDim2.fromOffset(0, 22)
		d.Size = UDim2.new(1, 0, 0, 24)
		d.Font = Enum.Font.Gotham
		d.TextSize = 11
		d.TextWrapped = true
		d.TextXAlignment = Enum.TextXAlignment.Left
		d.TextColor3 = C.mute
		d.Text = desc
		d.Parent = row
	end
	local click = Instance.new("TextButton")
	click.BackgroundTransparency = 1
	click.Text = ""
	click.Size = UDim2.new(1, 0, 1, 0)
	click.Parent = row
	click.MouseButton1Click:Connect(function()
		S[key] = not S[key]
		track.BackgroundColor3 = S[key] and C.blue or C.trackOff
		knob.Position = S[key] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
		if onChange then onChange() end
	end)
	return row
end

local function labeledSlider(parent, order, label, key, min, max, step)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 40)
	row.LayoutOrder = order
	row.Parent = parent
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -60, 0, 18)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = C.text
	lbl.Text = label
	lbl.Parent = row
	local box = Instance.new("TextLabel")
	box.Size = UDim2.fromOffset(48, 22)
	box.Position = UDim2.new(1, -48, 0, -2)
	box.BackgroundColor3 = C.panel
	box.Font = Enum.Font.GothamBold
	box.TextSize = 12
	box.TextColor3 = C.text
	box.Text = tostring(S[key])
	box.Parent = row
	corner(box, 6)
	stroke(box, C.stroke, 1)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -56, 0, 6)
	bar.Position = UDim2.fromOffset(0, 28)
	bar.BackgroundColor3 = C.trackOff
	bar.Parent = row
	corner(bar, 3)
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = C.blue
	fill.Parent = bar
	corner(fill, 3)
	local function setFromAlpha(alpha)
		local raw = min + (max - min) * alpha
		local snapped = math.clamp(math.floor(raw / step + 0.5) * step, min, max)
		S[key] = snapped
		fill.Size = UDim2.new((snapped - min) / (max - min), 0, 1, 0)
		box.Text = tostring(snapped)
	end
	setFromAlpha((S[key] - min) / (max - min))
	local dragging = false
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromAlpha(math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1))
		end
	end)
	connect(UserInputService.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			setFromAlpha(math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1))
		end
	end)
	connect(UserInputService.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	return row
end

local function labeledCycle(parent, order, label, key, options, onChange)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 24)
	row.LayoutOrder = order
	row.Parent = parent
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = C.text
	lbl.Parent = row
	local function text() return label .. ":  " .. tostring(S[key]) end
	lbl.Text = text()
	local click = Instance.new("TextButton")
	click.BackgroundTransparency = 1
	click.Text = ""
	click.Size = UDim2.new(1, 0, 1, 0)
	click.Parent = row
	click.MouseButton1Click:Connect(function()
		local idx = (table.find(options, S[key]) or 1) % #options + 1
		S[key] = options[idx]
		lbl.Text = text()
		if onChange then onChange() end
	end)
	return row
end

local cardSpeed = makeCard(pgPlayer, 1, "Speed")
pillToggle(cardSpeed, 1, "Speed", "walk")
labeledSlider(cardSpeed, 2, "WalkSpeed", "walkSpeed", 16, 150, 2)
pillToggle(cardSpeed, 3, "JumpPower", "jump")
labeledSlider(cardSpeed, 4, "Forca Jump", "jumpPower", 50, 300, 10)
pillToggle(cardSpeed, 5, "Pulo+", "infJump", nil, "Ativa pulo extra (sem limite de pulos no ar).")

local cardFly = makeCard(pgPlayer, 2, "Fly")
pillToggle(cardFly, 1, "Fly", "fly", function()
	if S.fly then
		if not startFly() then S.fly = false end
	else
		stopFly()
	end
end)
labeledSlider(cardFly, 2, "Vel_Fly", "flySpeed", 10, 300, 5)
pillToggle(cardFly, 3, "Ghost Mode", "ghost", function()
	if not S.ghost then restoreCollision() end
end)
pillToggle(cardFly, 4, "Spin Player", "spin")

local cardMundo = makeCard(pgPlayer, 3, "Mundo")
pillToggle(cardMundo, 1, "Fullbright", "fullbright", function() applyFullbright(S.fullbright) end)
pillToggle(cardMundo, 2, "No Lag", "nolag", function() applyNoLag(S.nolag) end)

local cardFps = makeCard(pgPlayer, 4, "FPS Booster")
pillToggle(cardFps, 1, "Ativar FPS Booster", "fpsBooster", function() applyFpsBooster(S.fpsBooster) end)
labeledCycle(cardFps, 2, "Intensidade", "fpsIntensity", { "Baixa", "Media", "Alta" }, function()
	if S.fpsBooster then applyFpsBooster(true) end
end)

local cardTele = makeCard(pgTele, 1, "Waypoints")
local teleRow = Instance.new("Frame")
teleRow.BackgroundTransparency = 1
teleRow.Size = UDim2.new(1, 0, 0, 30)
teleRow.LayoutOrder = 1
teleRow.Parent = cardTele
local teleInput = Instance.new("TextBox")
teleInput.Size = UDim2.new(1, -70, 1, 0)
teleInput.BackgroundColor3 = C.panel
teleInput.Font = Enum.Font.Gotham
teleInput.TextSize = 13
teleInput.TextColor3 = C.text
teleInput.PlaceholderText = "nome do waypoint"
teleInput.PlaceholderColor3 = C.mute
teleInput.ClearTextOnFocus = false
teleInput.Text = ""
teleInput.Parent = teleRow
corner(teleInput, 6)
local teleSaveBtn = Instance.new("TextButton")
teleSaveBtn.Size = UDim2.fromOffset(60, 30)
teleSaveBtn.Position = UDim2.new(1, -60, 0, 0)
teleSaveBtn.BackgroundColor3 = C.blue
teleSaveBtn.Text = "Salvar"
teleSaveBtn.Font = Enum.Font.GothamBold
teleSaveBtn.TextSize = 12
teleSaveBtn.TextColor3 = Color3.new(1, 1, 1)
teleSaveBtn.Parent = teleRow
corner(teleSaveBtn, 6)

local teleList = Instance.new("Frame")
teleList.Size = UDim2.new(1, 0, 0, 0)
teleList.AutomaticSize = Enum.AutomaticSize.Y
teleList.BackgroundTransparency = 1
teleList.LayoutOrder = 2
teleList.Parent = cardTele
local teleListLayout = Instance.new("UIListLayout")
teleListLayout.Padding = UDim.new(0, 6)
teleListLayout.SortOrder = Enum.SortOrder.LayoutOrder
teleListLayout.Parent = teleList

local function addWaypointRow(wp)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 36)
	f.BackgroundColor3 = C.panel
	f.Parent = teleList
	corner(f, 6)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -64, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = C.text
	lbl.Text = wp.name
	lbl.Parent = f
	local goBtn = Instance.new("TextButton")
	goBtn.Size = UDim2.fromOffset(46, 22)
	goBtn.Position = UDim2.new(1, -54, 0.5, -11)
	goBtn.BackgroundColor3 = C.blue
	goBtn.Text = "Ir"
	goBtn.Font = Enum.Font.GothamBold
	goBtn.TextSize = 11
	goBtn.TextColor3 = Color3.new(1, 1, 1)
	goBtn.Parent = f
	corner(goBtn, 6)
	goBtn.MouseButton1Click:Connect(function() teleportTo(wp.cf) end)
end

teleSaveBtn.MouseButton1Click:Connect(function()
	local name = teleInput.Text
	if saveWaypoint(name ~= "" and name or ("Waypoint " .. (#waypoints + 1))) then
		addWaypointRow(waypoints[#waypoints])
		teleInput.Text = ""
	end
end)

local cardESP = makeCard(pgESP, 1, "ESP")
pillToggle(cardESP, 1, "ESP", "esp")
pillToggle(cardESP, 2, "Caixa", "espBox")
pillToggle(cardESP, 3, "Nome", "espName")
pillToggle(cardESP, 4, "Vida", "espHealth")
pillToggle(cardESP, 5, "Distancia", "espDistance")
pillToggle(cardESP, 6, "Linha (tracer)", "espTracer")
pillToggle(cardESP, 7, "Contorno (chams)", "espChams")
pillToggle(cardESP, 8, "Mostrar aliados", "espAllies")
labeledSlider(cardESP, 9, "Distancia maxima", "espMax", 100, 5000, 100)

local cardAim = makeCard(pgAimbot, 1, "Aimbot")
pillToggle(cardAim, 1, "Aimbot", "aimbot")
labeledCycle(cardAim, 2, "Mira em", "aimPart", { "Cabeca", "Peito", "Alternar" })
labeledCycle(cardAim, 3, "Ativacao", "activation", { "Sempre", "Botao direito (PC)" })
labeledSlider(cardAim, 4, "FOV", "fov", 20, 400, 5)
labeledSlider(cardAim, 5, "Suavizacao", "smooth", 0.05, 1, 0.05)
pillToggle(cardAim, 6, "Modo disfarcado", "legit")
pillToggle(cardAim, 7, "Checar time", "teamCheck")
pillToggle(cardAim, 8, "Checar parede", "wallCheck")

selectTab("Player")

local menuVisible = true
gearBtn.MouseButton1Click:Connect(function()
	menuVisible = not menuVisible
	root.Visible = menuVisible
end)

connect(UserInputService.InputBegan, function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.Insert then
		menuVisible = not menuVisible
		root.Visible = menuVisible
	end
end)

_G.limsyber_hub_v2 = {
	S = S,
	startFly = startFly,
	stopFly = stopFly,
	waypoints = waypoints,
}

end) -- fim do pcall

notify("LIMSYBER HUB", ok and "carregado sem erro" or ("ERRO: " .. tostring(err)), 15)
