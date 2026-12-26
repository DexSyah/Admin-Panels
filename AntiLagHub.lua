-- Autoload: wait for the game, then queue for the next teleport
if not game:IsLoaded() then game.Loaded:Wait() end
while not game:GetService("Players").LocalPlayer do task.wait() end

do
	local g = (getgenv and getgenv()) or _G
	local queue = queue_on_teleport or (syn and syn.queue_on_teleport)
	if not g.AntiLagQueued then
		if queue and readfile and isfile and isfile("AntiLagHub.lua") then
			g.AntiLagQueued = true
			queue('loadstring(readfile("AntiLagHub.lua"))()')
		else
			warn("AntiLagHub: teleport autoload unavailable or file not found")
		end
	end
end

-- AntiLag Hub v2 (local effects only)
local ICON_ID = "" -- optional: "rbxassetid://YOUR_IMAGE_ID"

local env = (getgenv and getgenv()) or _G
if env.AntiLagHub then env.AntiLagHub() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local UIS = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local conns, alive = {}, true
local function connect(signal, fn) table.insert(conns, signal:Connect(fn)) end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "AntiLagHub", false
gui.Parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")

env.AntiLagHub = function()
	alive = false
	for _, c in ipairs(conns) do c:Disconnect() end
	gui:Destroy()
end

local click = Instance.new("Sound")
click.SoundId, click.Volume, click.Parent = "rbxasset://sounds/clickfast.wav", 0.6, gui
local function beep() pcall(function() SoundService:PlayLocalSound(click) end) end

local white, dark = Color3.new(1, 1, 1), Color3.fromRGB(22, 22, 28)
local green, red = Color3.fromRGB(35, 134, 84), Color3.fromRGB(150, 55, 60)
local blue = Color3.fromRGB(50, 90, 170)

local function make(class, parent, props)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if o:IsA("GuiObject") then
		o.BorderSizePixel = 0
		Instance.new("UICorner", o).CornerRadius = UDim.new(0, 8)
	end
	o.Parent = parent
	return o
end

-- Top info bar
local bar = make("TextLabel", gui, {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4),
	Size = UDim2.fromOffset(270, 22), BackgroundColor3 = dark,
	BackgroundTransparency = 0.3, TextColor3 = white, TextSize = 13,
	Font = Enum.Font.GothamBold, RichText = true, Text = "...",
})

-- Movable window with scrollable content
local window = make("Frame", gui, {
	Position = UDim2.fromOffset(60, 40), Size = UDim2.fromOffset(200, 230),
	BackgroundTransparency = 1,
})
local header = make("TextButton", window, {
	Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Color3.fromRGB(110, 70, 200),
	Text = "⚡ AntiLag Hub", TextColor3 = white, TextSize = 13,
	Font = Enum.Font.GothamBold, AutoButtonColor = false,
})
local panel = make("ScrollingFrame", window, {
	Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 1, -32),
	BackgroundColor3 = dark,
	BackgroundTransparency = 0.1, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 5,
})
make("UIListLayout", panel, {Padding = UDim.new(0, 6),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder})
make("UIPadding", panel, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)})

local order = 0
local function item(class, height, text, color)
	order += 1
	return make(class, panel, {
		Size = UDim2.new(1, -18, 0, height), Text = text, TextSize = 13,
		TextColor3 = white, Font = Enum.Font.GothamMedium, TextWrapped = true,
		BackgroundColor3 = color, LayoutOrder = order,
	})
end

local result = item("TextLabel", 40, "Ready", Color3.fromRGB(40, 40, 50))
local scanBtn = item("TextButton", 32, "Scan Map", blue)
local boostBtn = item("TextButton", 32, "Boost FPS", blue)
local clearBtn = item("TextButton", 32, "Clear Effects", blue)
local afkBtn = item("TextButton", 32, "AFK Mode: OFF", red)
local autoBtn = item("TextButton", 32, "Auto Clear: OFF", red)
local function stepper()
	local row = item("TextLabel", 32, "", Color3.fromRGB(40, 40, 50))
	local function side(text, x)
		return make("TextButton", row, {
			Size = UDim2.fromOffset(32, 32), Position = UDim2.new(x, -32 * x, 0, 0),
			Text = text, TextSize = 20, TextColor3 = white, BackgroundColor3 = blue,
		})
	end
	return row, side("-", 0), side("+", 1)
end
local timeRow, timeDown, timeUp = stepper()
local overBtn = item("TextButton", 32, "Memory Limit Clear: OFF", red)
local limitRow, limitDown, limitUp = stepper()
local infoBtn = item("TextButton", 32, "FPS Bar: ON", green)

-- Draggable icon (tap = show/hide)
local icon = make(ICON_ID == "" and "TextButton" or "ImageButton", gui, {
	Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 10, 0.35, 0),
	BackgroundColor3 = Color3.fromRGB(110, 70, 200),
})
if ICON_ID == "" then
	icon.Text, icon.TextSize, icon.TextColor3 = "⚡", 22, white
else
	icon.Image = ICON_ID
end

local function place(target, x, y)
	local s = gui.AbsoluteSize
	target.Position = UDim2.fromOffset(
		math.clamp(x, 0, math.max(0, s.X - target.Size.X.Offset)),
		math.clamp(y, 0, math.max(0, s.Y - target.Size.Y.Offset)))
end

local function draggable(handle, target, onTap)
	local drag, start, origin, moved
	local mouse = Enum.UserInputType.MouseButton1
	connect(handle.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == mouse then
			drag, start, moved = i, i.Position, false
			origin = target.AbsolutePosition - gui.AbsolutePosition
		end
	end)
	connect(UIS.InputChanged, function(i)
		if not drag then return end
		if i == drag or (drag.UserInputType == mouse
			and i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - start
			if d.Magnitude > 8 then moved = true end
			if moved then place(target, origin.X + d.X, origin.Y + d.Y) end
		end
	end)
	connect(UIS.InputEnded, function(i)
		if drag and (i == drag or (i.UserInputType == mouse and drag.UserInputType == mouse)) then
			if not moved and onTap then onTap() end
			drag = nil
		end
	end)
end

draggable(icon, icon, function()
	beep()
	window.Visible = not window.Visible
end)
draggable(header, window)

-- Auto size
local function resize()
	local s = gui.AbsoluteSize
	if s.X == 0 then return end
	window.Size = UDim2.fromOffset(math.clamp(s.X * 0.35, 200, 260),
		math.min(420, s.Y * 0.7))
	place(window, window.Position.X.Offset, window.Position.Y.Offset)
end
connect(gui:GetPropertyChangedSignal("AbsoluteSize"), resize)
resize()

-- FPS, memory, clock
local function memory()
	local ok, m = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
	return ok and math.floor(m) or 0
end

local frames, last = 0, os.clock()
connect(RunService.RenderStepped, function()
	frames += 1
	local now = os.clock()
	if now - last >= 1 then
		local fps = math.floor(frames / (now - last) + 0.5)
		local c = fps >= 45 and "#55ff88" or fps >= 25 and "#ffd24a" or "#ff6666"
		bar.Text = ('<font color="%s">FPS %d</font>  |  <font color="#66ccff">MEM %d MB</font>  |  <font color="#ffcc66">%s</font>')
			:format(c, fps, memory(), os.date("%H:%M:%S"))
		frames, last = 0, now
	end
end)

-- Features
local function isEffect(v)
	return v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
		or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam") or v:IsA("PostEffect")
end

local function each(fn)
	local n = 0
	for _, root in ipairs({workspace, Lighting}) do
		for _, v in ipairs(root:GetDescendants()) do
			if not alive then return end
			pcall(fn, v)
			n += 1
			if n % 500 == 0 then task.wait() end
		end
	end
end

local function scan()
	local fx, tex, parts = 0, 0, 0
	each(function(v)
		if isEffect(v) then fx += 1
		elseif v:IsA("Decal") then tex += 1
		elseif v:IsA("BasePart") then parts += 1 end
	end)
	result.Text = ("Effects: %d | Textures: %d\nParts: %d"):format(fx, tex, parts)
end

-- Saved original values, so Boost can be undone
local saved = {}
local originalCap = 60
if getfpscap then pcall(function() originalCap = getfpscap() end) end

local function set(obj, prop, value)
	local old = obj[prop]
	if old == value then return end
	saved[obj] = saved[obj] or {}
	if saved[obj][prop] == nil then saved[obj][prop] = old end
	obj[prop] = value
end

local function optimize(v)
	if isEffect(v) then
		set(v, "Enabled", false)
	elseif v:IsA("Decal") then
		set(v, "Transparency", 1)
	elseif v:IsA("BasePart") then
		set(v, "CastShadow", false)
		set(v, "Reflectance", 0)
		set(v, "Material", Enum.Material.SmoothPlastic)
	end
end

local boosted, boostConn = false, nil
local function boost()
	pcall(set, Lighting, "GlobalShadows", false)
	pcall(function() set(settings().Rendering, "QualityLevel", Enum.QualityLevel.Level01) end)
	for _, prop in ipairs({"WaterWaveSize", "WaterWaveSpeed", "WaterReflectance"}) do
		pcall(set, workspace.Terrain, prop, 0)
	end
	if setfpscap then pcall(setfpscap, 120) end
	each(optimize)
	if not boosted then
		boosted = true
		boostConn = workspace.DescendantAdded:Connect(function(v) pcall(optimize, v) end)
		table.insert(conns, boostConn)
	end
	result.Text = "Boost active"
end

local function unboost()
	if boostConn then boostConn:Disconnect() boostConn = nil end
	boosted = false
	local n = 0
	for obj, props in pairs(saved) do
		for prop, value in pairs(props) do
			pcall(function() obj[prop] = value end)
		end
		n += 1
		if n % 500 == 0 then task.wait() end
	end
	saved = {}
	if setfpscap then pcall(setfpscap, originalCap) end
	result.Text = "Restored"
end

local function clear()
	local before = memory()
	each(function(v)
		if (isEffect(v) and not v:IsA("PostEffect")) or v:IsA("Decal") then
			v:Destroy()
		end
	end)
	task.wait(3)
	result.Text = ("Memory: %d > %d MB"):format(before, memory())
end

local busy = false
local function run(fn)
	if busy then return false end
	busy = true
	result.Text = "Please wait..."
	if not pcall(fn) then result.Text = "Something went wrong" end
	busy = false
	return true
end

local function press(button, fn)
	connect(button.Activated, function()
		beep()
		fn()
	end)
end

press(scanBtn, function() run(scan) end)
press(boostBtn, function() run(boost) end)
press(clearBtn, function() run(clear) end)

local auto, seconds, minutes = false, 0, 5
local over, limit, cooldown = false, 2200, 0
local function setToggle(button, label, on)
	button.Text = label .. (on and ": ON" or ": OFF")
	button.BackgroundColor3 = on and green or red
end
local function refresh()
	setToggle(autoBtn, "Auto Clear", auto)
	setToggle(overBtn, "Memory Limit Clear", over)
	timeRow.Text = "Every " .. minutes .. " min"
	limitRow.Text = "At " .. limit .. " MB"
end
refresh()

press(autoBtn, function() auto, seconds = not auto, 0 refresh() end)
press(overBtn, function() over = not over refresh() end)
press(timeDown, function() minutes, seconds = math.max(1, minutes - 1), 0 refresh() end)
press(timeUp, function() minutes, seconds = math.min(60, minutes + 1), 0 refresh() end)
press(limitDown, function() limit = math.max(500, limit - 100) refresh() end)
press(limitUp, function() limit = math.min(6000, limit + 100) refresh() end)
press(infoBtn, function()
	bar.Visible = not bar.Visible
	setToggle(infoBtn, "FPS Bar", bar.Visible)
end)

task.spawn(function()
	while alive do
		task.wait(1)
		seconds = auto and seconds + 1 or 0
		cooldown = math.max(0, cooldown - 1)
		local timed = auto and seconds >= minutes * 60
		local full = over and cooldown == 0 and memory() >= limit
		if (timed or full) and run(clear) then
			seconds, cooldown = 0, 60
			if over and memory() >= limit then
				cooldown = 300
				result.Text = "Still high: raise limit or rejoin"
			end
		end
	end
end)

-- AFK Mode
local afk, hidden = false, {}
local me = Players.LocalPlayer

local animators = {}
local function sweep()
	for _, p in ipairs(Players:GetPlayers()) do
		local char = p ~= me and p.Character
		if char and char.Parent then
			hidden[p] = {char = char, parent = char.Parent}
			pcall(function() char.Parent = nil end)
		end
	end
	for a in pairs(animators) do
		if a.Parent then
			pcall(function()
				for _, t in ipairs(a:GetPlayingAnimationTracks()) do t:Stop(0) end
			end)
		else
			animators[a] = nil
		end
	end
end

local function restore()
	for p, h in pairs(hidden) do
		if p.Parent and p.Character == h.char then
			pcall(function() h.char.Parent = h.parent end)
		end
	end
	hidden = {}
end

local function junk(v)
	if (isEffect(v) and not v:IsA("PostEffect")) or v:IsA("Decal") then
		v:Destroy()
	elseif v:IsA("BasePart") and not v:IsA("Terrain") and not v.CanCollide
		and v.Transparency < 1 and #v:GetChildren() == 0 then
		local model = v:FindFirstAncestorOfClass("Model")
		if not (model and model:FindFirstChildOfClass("Humanoid"))
			and not v:FindFirstAncestorOfClass("Tool") then
			v:Destroy()
		end
	end
end

local afkConn
-- Black screen behind the hub
local black = Instance.new("ScreenGui")
black.Name, black.ResetOnSpawn, black.Enabled = "AntiLagBlack", false, false
black.IgnoreGuiInset, black.DisplayOrder = true, 999
gui.DisplayOrder = 1000
local cover = Instance.new("Frame")
cover.Size, cover.BorderSizePixel = UDim2.fromScale(1, 1), 0
cover.BackgroundColor3 = Color3.new(0, 0, 0)
cover.Parent = black
black.Parent = gui.Parent

local function setAfk(on)
	black.Enabled = on
	if afkConn then afkConn:Disconnect() afkConn = nil end
	if on then
		afkConn = workspace.DescendantAdded:Connect(function(v)
			if v:IsA("Animator") then animators[v] = true end
			task.delay(1, function()
				if afk then pcall(junk, v) end
			end)
		end)
	end
	afk = on
	setToggle(afkBtn, "AFK Mode", on)
	pcall(function() RunService:Set3dRenderingEnabled(not on) end)
	if setfpscap then pcall(setfpscap, on and 15 or (boosted and 120 or originalCap)) end
	if not on then restore() animators = {} end
end

press(afkBtn, function()
	setAfk(not afk)
	if not afk then return end
	task.spawn(function()
		while busy and afk do task.wait(0.2) end
		if not afk then return end
		run(function()
			boost()
			each(function(v)
				if v:IsA("Animator") then animators[v] = true end
				junk(v)
			end)
			result.Text = "AFK cleanup done"
		end)
	end)
	task.spawn(function()
		while alive and afk do
			if setfpscap then pcall(setfpscap, 15) end
			sweep()
			if not afk then restore() end
			task.wait(3)
		end
	end)
end)

local close = env.AntiLagHub
env.AntiLagHub = function()
	if afk then setAfk(false) end
	black:Destroy()
	close()
end

-- Tabs
panel.Position, panel.Size = UDim2.fromOffset(0, 62), UDim2.new(1, 0, 1, -62)
local cheat = make("ScrollingFrame", window, {
	Position = panel.Position, Size = panel.Size, Visible = false,
	BackgroundColor3 = dark, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 5,
})
local function tab(text, x)
	return make("TextButton", window, {
		Position = UDim2.new(x, x * 4, 0, 32), Size = UDim2.new(0.5, -2, 0, 28),
		Text = text, TextSize = 13, TextColor3 = white,
		Font = Enum.Font.GothamBold, BackgroundColor3 = dark,
	})
end
local lagTab, cheatTab = tab("Performance", 0), tab("Tools", 0.5)
local function show(isCheat)
	panel.Visible, cheat.Visible = not isCheat, isCheat
	lagTab.BackgroundColor3 = isCheat and dark or blue
	cheatTab.BackgroundColor3 = isCheat and blue or dark
end
show(false)
press(lagTab, function() show(false) end)
press(cheatTab, function() show(true) end)

-- Suspicious player detector
local detectBtn = make("TextButton", cheat, {
	Position = UDim2.fromOffset(9, 8), Size = UDim2.new(1, -18, 0, 32),
	TextColor3 = white, TextSize = 13, Font = Enum.Font.GothamMedium,
})
local list = make("TextLabel", cheat, {
	Position = UDim2.fromOffset(9, 124), Size = UDim2.new(1, -18, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(40, 40, 50),
	TextColor3 = white, TextSize = 13, Font = Enum.Font.Gotham, TextWrapped = true,
})
local detect, track, flags = true, {}, {}
setToggle(detectBtn, "Auto Detect", detect)
press(detectBtn, function()
	detect, track = not detect, {}
	setToggle(detectBtn, "Auto Detect", detect)
end)

local function check(p, dt)
	local char = p.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (root and hum and char.Parent and hum.Health > 0) or hum.SeatPart then
		track[p] = nil
		return
	end
	local t = track[p]
	if not t or t.char ~= char then
		track[p] = {char = char, pos = root.Position, fast = 0, air = 0}
		return
	end
	local d = root.Position - t.pos
	t.pos = root.Position
	local speed = Vector3.new(d.X, 0, d.Z).Magnitude / dt
	t.fast = speed > math.max(hum.WalkSpeed, 16) * 2 + 10 and t.fast + 1 or 0
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {char}
	local ground = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), params)
	t.air = (not ground and math.abs(d.Y / dt) < 2) and t.air + 1 or 0
	if t.fast >= 6 then flags[p] = "very fast" end
	if t.air >= 10 then flags[p] = "floating" end
end

task.spawn(function()
	local prev = os.clock()
	while alive do
		task.wait(0.5)
		local now = os.clock()
		local dt, lines = now - prev, {}
		prev = now
		if detect then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= me then pcall(check, p, dt) end
			end
		end
		for p, why in pairs(flags) do
			if p.Parent then
				table.insert(lines, p.DisplayName .. " (@" .. p.Name .. "): " .. why)
			else
				flags[p], track[p] = nil, nil
			end
		end
		list.Text = #lines == 0 and "No suspicious players"
			or "Suspicious (not proof):\n" .. table.concat(lines, "\n")
	end
end)

-- Release data of players who left
connect(Players.PlayerRemoving, function(p)
	hidden[p], track[p], flags[p] = nil, nil, nil
end)

-- Live view of suspects
local function cheatButton(text, y, color)
	return make("TextButton", cheat, {
		Position = UDim2.fromOffset(9, y), Size = UDim2.new(1, -18, 0, 32),
		Text = text, TextColor3 = white, TextSize = 13, TextWrapped = true,
		Font = Enum.Font.GothamMedium, BackgroundColor3 = color,
	})
end
local viewBtn = cheatButton("View Suspect", 46, blue)
local stopBtn = cheatButton("Back to My View", 84, red)
local viewing, index = nil, 0

local function rootOf(p)
	local char = p.Character or workspace:FindFirstChild(p.Name)
	if not (char and char.Parent) then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or (char:IsA("Model") and char.PrimaryPart)
		or char:FindFirstChildWhichIsA("BasePart")
end

-- Orbit camera: drag to rotate, pinch to zoom
local savedType
local yaw, pitch, dist, pinchFrom = 0, -0.3, 15, 15
local touches, rightDown = {}, false

local function follow()
	local cam = workspace.CurrentCamera
	local root = viewing and rootOf(viewing)
	if not (cam and root) then return end
	cam.CameraType = Enum.CameraType.Scriptable
	local target = root.Position + Vector3.new(0, 2, 0)
	cam.CFrame = CFrame.new(target) * CFrame.fromOrientation(pitch, yaw, 0)
		* CFrame.new(0, 0, dist)
	cam.Focus = CFrame.new(target)
end

local function zoom(value) dist = math.clamp(value, 4, 2000) end
local function rotate(delta)
	yaw -= delta.X * 0.008
	pitch = math.clamp(pitch - delta.Y * 0.008, -1.4, 1.4)
end

connect(UIS.InputBegan, function(i, used)
	if used or not viewing then return end
	if i.UserInputType == Enum.UserInputType.Touch then touches[i] = true end
	if i.UserInputType == Enum.UserInputType.MouseButton2 then rightDown = true end
end)
connect(UIS.InputChanged, function(i, used)
	if not viewing then return end
	if touches[i] then
		local count = 0
		for _ in pairs(touches) do count += 1 end
		if count == 1 then rotate(i.Delta) end
	elseif rightDown and i.UserInputType == Enum.UserInputType.MouseMovement then
		rotate(i.Delta)
	elseif not used and i.UserInputType == Enum.UserInputType.MouseWheel then
		zoom(dist * (1 - i.Position.Z * 0.15))
	end
end)
connect(UIS.InputEnded, function(i)
	touches[i] = nil
	if i.UserInputType == Enum.UserInputType.MouseButton2 then rightDown = false end
end)
connect(UIS.TouchPinch, function(_, scale, _, state, used)
	if used or not viewing then return end
	if state == Enum.UserInputState.Begin then pinchFrom = dist end
	zoom(pinchFrom / math.max(scale, 0.05))
end)

local function look(p)
	if not (workspace.CurrentCamera and rootOf(p)) then return false end
	viewing = p
	if not savedType then
		savedType = workspace.CurrentCamera.CameraType
		RunService:BindToRenderStep("AdminView", Enum.RenderPriority.Camera.Value + 1, follow)
	end
	return true
end

local function stopView()
	viewing = nil
	viewBtn.Text = "View Suspect"
	if not savedType then return end
	RunService:UnbindFromRenderStep("AdminView")
	touches, rightDown = {}, false
	local cam = workspace.CurrentCamera
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	cam.CameraType = savedType
	if hum then cam.CameraSubject = hum end
	savedType = nil
end

press(viewBtn, function()
	if afk then viewBtn.Text = "Turn off AFK first" return end
	local found = {}
	for p in pairs(flags) do
		if p.Parent then table.insert(found, p) end
	end
	table.sort(found, function(a, b) return a.Name < b.Name end)
	if #found == 0 then viewBtn.Text = "No suspects yet" return end
	index = index % #found + 1
	local p = found[index]
	if look(p) then
		viewing = p
		viewBtn.Text = "Viewing @" .. p.Name .. " (next)"
	else
		viewBtn.Text = "Too far / not loaded"
	end
end)
press(stopBtn, stopView)

task.spawn(function()
	while alive do
		task.wait(0.5)
		if viewing and (afk or not viewing.Parent) then
			stopView()
		elseif viewing then
			look(viewing) -- follow after respawn
		end
	end
end)

local closeView = env.AntiLagHub
env.AntiLagHub = function()
	stopView()
	closeView()
end

-- Player Watcher (current server)
make("UIListLayout", cheat, {Padding = UDim.new(0, 6),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder})
make("UIPadding", cheat, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)})
detectBtn.LayoutOrder, viewBtn.LayoutOrder = 1, 2
stopBtn.LayoutOrder, list.LayoutOrder = 3, 4

local countLabel = make("TextLabel", cheat, {
	Size = UDim2.new(1, -18, 0, 28), LayoutOrder = 5, TextColor3 = white,
	TextSize = 13, Font = Enum.Font.GothamBold,
	BackgroundColor3 = Color3.fromRGB(110, 70, 200),
})
local rows = {}

local function addRow(p)
	if rows[p] then return end
	local row = cheatButton("@" .. p.Name, 0, Color3.fromRGB(40, 40, 50))
	row.Size, row.LayoutOrder, row.TextSize = UDim2.new(1, -18, 0, 84), 20, 12
	rows[p] = row
	press(row, function()
		if p == me then
			stopView()
		elseif not afk and look(p) then
			viewing = p
			viewBtn.Text = "Viewing @" .. p.Name .. " (next)"
		else
			row.Text = "@" .. p.Name .. "\nCannot view: not loaded / AFK"
		end
	end)
end

local function updateRows()
	local players = Players:GetPlayers()
	countLabel.Text = "Online: " .. #players
	local mine = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	for _, p in ipairs(players) do
		addRow(p)
		local root = rootOf(p)
		local char = p.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hp = hum and ("HP %d/%d"):format(hum.Health, hum.MaxHealth) or "HP -"
		local far = (mine and root) and (math.floor((root.Position - mine.Position).Magnitude) .. " studs")
			or "Not loaded (too far)"
		local tag = p == me and " (You)" or flags[p] and " [!]" or ""
		rows[p].Text = ("%s%s\n@%s\n%s\n%s\n%d days"):format(
			p.DisplayName, tag, p.Name, hp, far, p.AccountAge)
	end
end

connect(Players.PlayerRemoving, function(p)
	if rows[p] then rows[p]:Destroy() rows[p] = nil end
end)

task.spawn(function()
	while alive do
		if window.Visible and cheat.Visible then pcall(updateRows) end
		task.wait(1)
	end
end)

-- Restore Graphics (undo Boost)
local restoreBtn = item("TextButton", 32, "Restore Graphics", red)
restoreBtn.LayoutOrder = boostBtn.LayoutOrder
press(restoreBtn, function()
	if afk then result.Text = "Turn off AFK first" return end
	run(unboost)
end)

-- Clear Flags
local flagBtn = cheatButton("Reset Suspects", 0, red)
flagBtn.LayoutOrder = 3
press(flagBtn, function()
	stopView()
	table.clear(flags)
	table.clear(track)
	index = 0
end)

-- Anti Dark (local view only)
local brightOn, original = false, {}
local function force(obj, prop, value)
	local now = obj[prop]
	if now ~= value then
		original[obj] = original[obj] or {}
		original[obj][prop] = now -- latest value set by the game
		obj[prop] = value
	end
end

local function brighten()
	force(Lighting, "ClockTime", 14)
	force(Lighting, "Brightness", 2)
	force(Lighting, "ExposureCompensation", 0)
	force(Lighting, "Ambient", Color3.new(0.7, 0.7, 0.7))
	force(Lighting, "OutdoorAmbient", Color3.new(0.7, 0.7, 0.7))
	force(Lighting, "FogStart", 100000)
	force(Lighting, "FogEnd", 100000)
	for _, root in ipairs({Lighting, workspace.CurrentCamera}) do
		for _, v in ipairs(root:GetChildren()) do
			if v:IsA("Atmosphere") then
				force(v, "Density", 0)
				force(v, "Haze", 0)
			elseif v:IsA("ColorCorrectionEffect") or v:IsA("BlurEffect") then
				force(v, "Enabled", false)
			end
		end
	end
end

local function unbrighten()
	for obj, props in pairs(original) do
		for prop, value in pairs(props) do
			pcall(function() obj[prop] = value end)
		end
	end
	original = {}
end

local brightBtn = cheatButton("Anti Dark: OFF", 0, red)
press(brightBtn, function()
	brightOn = not brightOn
	setToggle(brightBtn, "Anti Dark", brightOn)
	if not brightOn then unbrighten() end
end)
connect(RunService.RenderStepped, function()
	if brightOn then pcall(brighten) end
end)

local closeBright = env.AntiLagHub
env.AntiLagHub = function()
	brightOn = false
	unbrighten()
	closeBright()
end

-- Menu order, grouped by section
local function section(parent, text, position)
	make("TextLabel", parent, {
		Size = UDim2.new(1, -18, 0, 20), LayoutOrder = position, Text = text,
		TextSize = 12, TextColor3 = Color3.fromRGB(190, 160, 255),
		Font = Enum.Font.GothamBold, BackgroundTransparency = 1,
	})
end

result.LayoutOrder = 1
section(panel, "GRAPHICS", 2)
boostBtn.LayoutOrder, restoreBtn.LayoutOrder = 3, 4
scanBtn.LayoutOrder, clearBtn.LayoutOrder = 5, 6
section(panel, "AUTO CLEAR", 7)
autoBtn.LayoutOrder, timeRow.LayoutOrder = 8, 9
overBtn.LayoutOrder, limitRow.LayoutOrder = 10, 11
section(panel, "OTHER", 12)
afkBtn.LayoutOrder, infoBtn.LayoutOrder = 13, 14

section(cheat, "VISUAL", 1)
brightBtn.LayoutOrder = 2
section(cheat, "SUSPECTS", 3)
detectBtn.LayoutOrder, viewBtn.LayoutOrder = 4, 5
stopBtn.LayoutOrder, flagBtn.LayoutOrder = 6, 7
list.LayoutOrder = 8
section(cheat, "PLAYERS", 9)
countLabel.LayoutOrder = 10
