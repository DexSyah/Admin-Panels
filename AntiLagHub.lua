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

-- AntiLag Hub v3 (local effects only)
local ICON_ID = "" -- optional: "rbxassetid://YOUR_IMAGE_ID"
local HUB_W, HUB_H = 520, 480 -- saiz maksimum kotak hub (auto kecil ikut skrin)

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
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")

env.AntiLagHub = function()
	alive = false
	for _, c in ipairs(conns) do c:Disconnect() end
	gui:Destroy()
end

local click = Instance.new("Sound")
click.SoundId, click.Volume, click.Parent = "rbxasset://sounds/electronicpingshort.wav", 0.25, gui
click.PlaybackSpeed = 1.6
local function beep() pcall(function() SoundService:PlayLocalSound(click) end) end

local white, dark = Color3.fromRGB(236, 237, 242), Color3.fromRGB(17, 18, 23)
local accent, muted = Color3.fromRGB(124, 92, 255), Color3.fromRGB(140, 143, 162)
local green, red = accent, Color3.fromRGB(205, 70, 86) -- green = warna aktif
local blue = Color3.fromRGB(36, 39, 50) -- warna kad / butang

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

local function outline(target, color)
	if target:FindFirstChildOfClass("UIStroke") then return end
	local stroke = Instance.new("UIStroke")
	stroke.Thickness, stroke.Color = 1, color or Color3.fromRGB(52, 55, 70)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target
end

-- Top info bar
local bar = make("TextLabel", gui, {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4),
	Size = UDim2.fromOffset(440, 22), BackgroundColor3 = dark,
	BackgroundTransparency = 0.3, TextColor3 = white, TextSize = 12,
	Font = Enum.Font.GothamBold, RichText = true, Text = "...",
})

-- Movable window with scrollable content
local window = make("Frame", gui, {
	Position = UDim2.fromOffset(64, 30), Size = UDim2.fromOffset(HUB_W, HUB_H),
	BackgroundColor3 = dark, BackgroundTransparency = 0.15,
})
local header = make("TextButton", window, {
	Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = accent,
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
local ui = {} -- buttons used by search and categories
local function item(class, height, text, color)
	order += 1
	return make(class, panel, {
		Size = UDim2.new(1, -18, 0, height), Text = text, TextSize = 13,
		TextColor3 = white, Font = Enum.Font.GothamMedium, TextWrapped = true,
		BackgroundColor3 = color, LayoutOrder = order,
	})
end

local result = item("TextLabel", 40, "Ready", Color3.fromRGB(28, 30, 39))
local scanBtn = item("TextButton", 32, "Scan Map", blue)
local clearBtn = item("TextButton", 32, "Clear Effects", blue)
local afkBtn = item("TextButton", 32, "AFK Mode: OFF", red)
local autoBtn = item("TextButton", 32, "Auto Clear: OFF", red)
local function stepper()
	local row = item("TextLabel", 32, "", Color3.fromRGB(28, 30, 39))
	local function side(text, x)
		return make("TextButton", row, {
			Size = UDim2.new(0, 28, 1, 0), Position = UDim2.new(x, -28 * x, 0, 0),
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
	BackgroundColor3 = accent,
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

local windowScale = Instance.new("UIScale", window)
local windowOpen = true
draggable(icon, icon, function()
	beep()
	windowOpen = not windowOpen
	local TS = game:GetService("TweenService")
	if windowOpen then
		window.Visible = true
		windowScale.Scale = 0.6
		TS:Create(windowScale, TweenInfo.new(0.25, Enum.EasingStyle.Back), {Scale = 1}):Play()
	else
		TS:Create(windowScale, TweenInfo.new(0.15), {Scale = 0.6}):Play()
		task.delay(0.15, function()
			if not windowOpen then window.Visible = false end
		end)
	end
end)
draggable(header, window)

-- Auto size
local function resize()
	local s = gui.AbsoluteSize
	if s.X == 0 then return end
	window.Size = UDim2.fromOffset(math.min(HUB_W, s.X - 16),
		math.min(HUB_H, s.Y - 32)) -- ruang atas untuk FPS bar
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
local joined = os.clock()
local function ping()
	local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
	return ok and math.floor(v) or 0
end
connect(RunService.RenderStepped, function()
	frames += 1
	local now = os.clock()
	if now - last >= 1 then
		local fps = math.floor(frames / (now - last) + 0.5)
		local c = fps >= 45 and "#55ff88" or fps >= 25 and "#ffd24a" or "#ff6666"
		local played = math.floor(now - joined)
		bar.Text = ('<font color="%s">FPS %d</font> | PING %d ms | <font color="#66ccff">MEM %d MB</font> | PLAY %d:%02d:%02d | <font color="#ffcc66">%s</font>')
			:format(c, fps, ping(), memory(), played // 3600, played % 3600 // 60, played % 60, os.date("%H:%M"))
		frames, last = 0, now
	end
end)

-- Extra settings (saved per game)
local EXTRA_FILE = "AntiLagHub_extra_" .. game.PlaceId .. ".json"
local extra = {friend = true, antiAfk = false, rejoin = false, autoPreset = false, cap = 0, keep = {}, esp = false}
pcall(function()
	if isfile(EXTRA_FILE) then
		local data = game:GetService("HttpService"):JSONDecode(readfile(EXTRA_FILE))
		for k, v in pairs(data) do
			if type(v) == type(extra[k]) then extra[k] = v end
		end
	end
end)

-- Features
local function isRawEffect(v)
	return v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
		or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam") or v:IsA("PostEffect")
end

-- whitelisted effects are left alone
local function isEffect(v)
	return isRawEffect(v) and not extra.keep[v.Name]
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

-- things you actually use keep their textures: your avatar, tools,
-- and anything you can click or interact with
local function interactive(o)
	return o ~= nil and (o:FindFirstChildWhichIsA("ClickDetector") ~= nil
		or o:FindFirstChildWhichIsA("ProximityPrompt") ~= nil)
end

local function inUse(v)
	local char = Players.LocalPlayer.Character
	if char and v:IsDescendantOf(char) then return true end
	return v:FindFirstAncestorOfClass("Tool") ~= nil or interactive(v) or interactive(v.Parent)
end

local function stripTexture(v)
	if v:IsA("Decal") then -- includes Texture
		set(v, "Transparency", 1)
	elseif v:IsA("SurfaceAppearance") then
		set(v, "Parent", nil)
	elseif v:IsA("MeshPart") then
		set(v, "TextureID", "")
	elseif v:IsA("SpecialMesh") then
		set(v, "TextureId", "")
	elseif v:IsA("Shirt") then
		set(v, "ShirtTemplate", "")
	elseif v:IsA("Pants") then
		set(v, "PantsTemplate", "")
	elseif v:IsA("ShirtGraphic") then
		set(v, "Graphic", "")
	end
end

-- preset Low: all effects and textures off (GUI, signs and sounds are not touched)
local function optimize(v)
	if isEffect(v) then
		set(v, "Enabled", false)
		-- stays invisible even if the game calls Emit() or turns it on again
		if v:IsA("ParticleEmitter") then
			set(v, "Lifetime", NumberRange.new(0))
		elseif v:IsA("Trail") or v:IsA("Beam") then
			set(v, "Transparency", NumberSequence.new(1))
		end
	elseif v:IsA("Explosion") then
		v.Visible = false
	elseif v:IsA("Light") then
		set(v, "Shadows", false) -- light stays so dark maps are still playable
	elseif v:IsA("Clouds") then
		set(v, "Enabled", false)
	elseif v:IsA("Sky") or v:IsA("Atmosphere") then
		set(v, "Parent", nil)
	else
		if v:IsA("BasePart") then
			pcall(set, v, "CastShadow", false)
			pcall(set, v, "Reflectance", 0)
			pcall(set, v, "Material", Enum.Material.SmoothPlastic)
		end
		if not inUse(v) then stripTexture(v) end
	end
end

local boosted, boostConns, grassOff = false, {}, false
local function boost(fn, level)
	fn = fn or optimize
	pcall(set, Lighting, "GlobalShadows", false)
	pcall(function() set(settings().Rendering, "QualityLevel", level or Enum.QualityLevel.Level01) end)
	for _, prop in ipairs({"WaterWaveSize", "WaterWaveSpeed", "WaterReflectance"}) do
		pcall(set, workspace.Terrain, prop, 0)
	end
	-- terrain grass (only if the executor allows it)
	if fn == optimize and not grassOff and sethiddenproperty and gethiddenproperty then
		local ok, grass = pcall(gethiddenproperty, workspace.Terrain, "Decoration")
		if ok and grass == true then
			grassOff = pcall(sethiddenproperty, workspace.Terrain, "Decoration", false)
		end
	end
	if setfpscap then pcall(setfpscap, extra.cap > 0 and extra.cap or 120) end
	each(fn)
	if not boosted then
		boosted = true
		local function added(v)
			task.defer(function()
				if boosted then pcall(fn, v) end
			end)
		end
		for _, root in ipairs({workspace, Lighting}) do
			local c = root.DescendantAdded:Connect(added)
			table.insert(boostConns, c)
			table.insert(conns, c)
		end
	end
	result.Text = "Boost active"
end

local function unboost()
	for _, c in ipairs(boostConns) do c:Disconnect() end
	boostConns = {}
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
	if grassOff then
		pcall(sethiddenproperty, workspace.Terrain, "Decoration", true)
		grassOff = false
	end
	if setfpscap then pcall(setfpscap, extra.cap > 0 and extra.cap or originalCap) end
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

local TweenService = game:GetService("TweenService")
local function tween(obj, time, props, style)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad), props)
	t:Play()
	return t
end

local function press(button, fn)
	connect(button.Activated, function()
		beep()
		local scale = button:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", button)
		scale.Scale = 0.9
		tween(scale, 0.2, {Scale = 1}, Enum.EasingStyle.Back)
		fn()
	end)
end

press(scanBtn, function() run(scan) end)
press(clearBtn, function() run(clear) end)

local auto, seconds, minutes = false, 0, 5
local over, limit, cooldown = false, 2200, 0
local function setToggle(button, label, on)
	local title = button:FindFirstChild("Title")
	local track = button:FindFirstChild("Switch")
	if not title then
		title = make("TextLabel", button, {
			Name = "Title", Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -46, 1, 0),
			BackgroundTransparency = 1, TextColor3 = white, TextSize = 12, TextWrapped = true,
			Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
		})
		track = make("Frame", button, {
			Name = "Switch", AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -7, 0.5, 0), Size = UDim2.fromOffset(28, 16),
		})
		local knob = make("Frame", track, {
			Name = "Knob", Size = UDim2.fromOffset(12, 12), BackgroundColor3 = white,
		})
		for _, o in ipairs({track, knob}) do
			o:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		end
	end
	button.Text, title.Text = "", label
	button:SetAttribute("Label", label)
	button:SetAttribute("On", on)
	button.BackgroundColor3 = on and Color3.fromRGB(45, 38, 80) or blue
	track.BackgroundColor3 = on and accent or Color3.fromRGB(70, 73, 90)
	track:FindFirstChild("Knob").Position = UDim2.fromOffset(on and 14 or 2, 2)
end
local function refresh()
	setToggle(autoBtn, "Auto Clear", auto)
	setToggle(overBtn, "Memory Limit Clear", over)
	timeRow.Text = "Every\n" .. minutes .. " min"
	limitRow.Text = "At\n" .. limit .. " MB"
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
	if setfpscap then
		pcall(setfpscap, on and 15 or (extra.cap > 0 and extra.cap) or (boosted and 120 or originalCap))
	end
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

-- Second page (moved into the categories at the end)
panel.Position, panel.Size = UDim2.fromOffset(0, 116), UDim2.new(1, 0, 1, -116)
local cheat = make("ScrollingFrame", window, {
	Position = panel.Position, Size = panel.Size, Visible = false,
	BackgroundColor3 = dark, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 5,
})
-- Release data of players who left
connect(Players.PlayerRemoving, function(p)
	hidden[p] = nil
end)

-- Live view of players
local function cheatButton(text, y, color)
	return make("TextButton", cheat, {
		Position = UDim2.fromOffset(9, y), Size = UDim2.new(1, -18, 0, 32),
		Text = text, TextColor3 = white, TextSize = 13, TextWrapped = true,
		Font = Enum.Font.GothamMedium, BackgroundColor3 = color,
	})
end
local stopBtn = cheatButton("Back to My View", 84, red)
local viewing = nil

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
	if not savedType then return end
	RunService:UnbindFromRenderStep("AdminView")
	touches, rightDown = {}, false
	local cam = workspace.CurrentCamera
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	cam.CameraType = savedType
	if hum then cam.CameraSubject = hum end
	savedType = nil
end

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

local countLabel = make("TextLabel", cheat, {
	Size = UDim2.new(1, -18, 0, 28), LayoutOrder = 5, TextColor3 = white,
	TextSize = 13, Font = Enum.Font.GothamBold,
	BackgroundColor3 = accent,
})
local rows = {}
local streaming = false
local myDisplay = Players.LocalPlayer.DisplayName -- real name, for the hub

local function addRow(p)
	if rows[p] then return end
	local row = cheatButton("@" .. p.Name, 0, Color3.fromRGB(28, 30, 39))
	row.Size, row.LayoutOrder, row.TextSize = UDim2.new(1, -18, 0, 84), 420, 12
	row.Parent, row.Visible = panel, countLabel.Visible
	rows[p] = row
	press(row, function()
		if p == me then
			stopView()
		elseif not afk and look(p) then
			viewing = p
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
		local tag = p == me and " (You)" or ""
		rows[p].Text = ("%s%s\n@%s\n%s\n%s\n%d days"):format(
			p == me and myDisplay or p.DisplayName, tag, p.Name, hp, far, p.AccountAge)
	end
end

connect(Players.PlayerRemoving, function(p)
	if rows[p] then rows[p]:Destroy() rows[p] = nil end
end)

task.spawn(function()
	while alive do
		if window.Visible and countLabel.Visible then pcall(updateRows) end
		task.wait(1)
	end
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
scanBtn.LayoutOrder, clearBtn.LayoutOrder = 5, 6
section(panel, "AUTO CLEAR", 7)
autoBtn.LayoutOrder, timeRow.LayoutOrder = 8, 9
overBtn.LayoutOrder, limitRow.LayoutOrder = 10, 11
section(panel, "OTHER", 12)
afkBtn.LayoutOrder, infoBtn.LayoutOrder = 13, 14

section(cheat, "VISUAL", 1)
brightBtn.LayoutOrder = 2
section(cheat, "PLAYERS", 10)
countLabel.LayoutOrder = 11
stopBtn.LayoutOrder = 12

-- Streaming Mode (only your screen changes)
do
	local LOOKS = { -- edit these catalog IDs if you like
		21070012, -- Dominus Empyreus
		48545806, -- Dominus Frigidus
		1365767, -- Valkyrie Helm
		72082328, -- Red Sparkle Time Fedora
		1235488, -- Clockwork's Headphones
	}
	local look, headless, token = 0, false, 0
	local added, changed = {}, {}
	local fake, texts = "", {}
	local NAMES = {"ShadowKing", "NovaStar", "LunarWolf", "PixelLord", "AquaBlaze"}

	local function restoreTexts()
		for obj, t in pairs(texts) do
			pcall(function()
				if obj.Text == t.new then obj.Text = t.old end
			end)
		end
		texts = {}
	end

	-- replace whole words only, so other players' names are left alone
	local function swap(text, name, alias)
		if text == name then return alias end
		local safe = name:gsub("%p", "%%%0")
		return (text:gsub("%f[%w_]" .. safe .. "%f[^%w_]", alias))
	end

	local function renameIn(root)
		if not root then return end
		for i, v in ipairs(root:GetDescendants()) do
			if not streaming then return end
			if (v:IsA("TextLabel") or v:IsA("TextButton")) and not v:IsDescendantOf(gui) then
				pcall(function()
					local old = v.Text
					local new = swap(swap(old, me.Name, fake), myDisplay, fake)
					for _, p in ipairs(Players:GetPlayers()) do
						if p ~= me then
							new = swap(swap(new, p.Name, "Player"), p.DisplayName, "Player")
						end
					end
					if new ~= old then
						texts[v] = {old = texts[v] and texts[v].old or old, new = new}
						v.Text = new
					end
				end)
			end
			if i % 500 == 0 then task.wait() end
		end
	end

	-- name tags above other players (original values kept for restore)
	local tags = {}
	local function hideTags()
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p ~= me and p.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				if tags[hum] == nil then tags[hum] = hum.DisplayDistanceType end
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				renameIn(char)
			end
		end
	end

	local function showTags()
		for hum, value in pairs(tags) do
			pcall(function() hum.DisplayDistanceType = value end)
		end
		tags = {}
	end

	task.spawn(function()
		while alive do
			if streaming then
				pcall(hideTags)
				pcall(renameIn, me:FindFirstChildOfClass("PlayerGui"))
				pcall(function() renameIn(game:GetService("CoreGui")) end)
				pcall(renameIn, me.Character)
			end
			task.wait(1)
		end
	end)

	local function change(obj, prop, value)
		table.insert(changed, {obj, prop, obj[prop]})
		obj[prop] = value
	end

	local function undo()
		token += 1
		for _, a in ipairs(added) do a:Destroy() end
		for i = #changed, 1, -1 do
			local c = changed[i]
			pcall(function() c[1][c[2]] = c[3] end)
		end
		added, changed = {}, {}
	end

	local function wear(char, id)
		local mine = token
		local acc = game:GetObjects("rbxassetid://" .. id)[1]
		if mine ~= token or not (acc and acc:IsA("Accessory")) then
			if acc then acc:Destroy() end
			return false
		end
		local handle = acc:FindFirstChild("Handle")
		local att = handle and handle:FindFirstChildOfClass("Attachment")
		local target = att and char:FindFirstChild(att.Name, true)
		if not (target and target.Parent:IsA("BasePart")) then
			acc:Destroy()
			return false
		end
		handle.Anchored, handle.CanCollide, handle.Massless = false, false, true
		handle.CFrame = target.Parent.CFrame * target.CFrame * att.CFrame:Inverse()
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1 = target.Parent, handle
		weld.C0, weld.C1 = target.CFrame, att.CFrame
		weld.Parent = handle
		acc.Parent = char
		table.insert(added, acc)
		return true
	end

	local function apply()
		undo()
		local mine = token
		local char = me.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (streaming and hum) then return end
		change(hum, "DisplayName", fake)
		for _, a in ipairs(char:GetChildren()) do
			local handle = a:IsA("Accessory") and a:FindFirstChild("Handle")
			if handle then change(handle, "Transparency", 1) end
		end
		local head = char:FindFirstChild("Head")
		if headless and head then
			change(head, "Transparency", 1)
			local face = head:FindFirstChildOfClass("Decal")
			if face then change(face, "Transparency", 1) end
		end
		local ok, worn = pcall(wear, char, LOOKS[look])
		if mine == token and not (ok and worn) then
			result.Text = "Item failed to load, try New Outfit"
		end
	end

	local function reroll()
		local nextLook = math.random(#LOOKS - 1)
		if nextLook >= look then nextLook += 1 end
		look, headless = nextLook, math.random() < 0.5
		restoreTexts()
		fake = NAMES[math.random(#NAMES)] .. math.random(10, 99)
		pcall(function() me.DisplayName = fake end)
		apply()
	end

	local function stop()
		streaming = false
		undo()
		restoreTexts()
		showTags()
		pcall(function() me.DisplayName = myDisplay end)
	end

	local streamBtn = cheatButton("Streaming Mode: OFF", 0, red)
	local outfitBtn = cheatButton("New Outfit", 0, blue)
	streamBtn.LayoutOrder, outfitBtn.LayoutOrder = 2, 2
	ui.stream, ui.outfit = streamBtn, outfitBtn

	press(streamBtn, function()
		if streaming then
			stop()
		else
			streaming = true
			reroll()
		end
		setToggle(streamBtn, "Streaming Mode", streaming)
	end)
	press(outfitBtn, function()
		if streaming then reroll() end
	end)
	connect(me.CharacterAdded, function(char)
		if not streaming then return end
		char:WaitForChild("Humanoid", 10)
		task.wait(1.5)
		if streaming and me.Character == char then apply() end
	end)

	local closeStream = env.AntiLagHub
	env.AntiLagHub = function()
		if streaming then stop() end
		closeStream()
	end
end

-- FPS presets, server tools, saved settings
local hub = {}
do
	local HttpService = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")

	-- FPS preset: High = best graphics, Medium = no shadows/particles, Low = maximum FPS
	local preset = "Default"
	local row = item("TextLabel", 32, "", dark)
	row.LayoutOrder = 3
	ui.preset = row
	local presetButtons = {}

	local function paint()
		for name, b in pairs(presetButtons) do
			b.BackgroundColor3 = name == preset and green or blue
		end
	end

	local function medium(v)
		if isEffect(v) and not v:IsA("PostEffect") then
			set(v, "Enabled", false)
		elseif v:IsA("BasePart") then
			set(v, "CastShadow", false)
		end
	end

	local function usePreset(name)
		if afk then result.Text = "Turn off AFK first" return false end
		local done = run(function()
			unboost()
			if name == "Medium" then
				boost(medium, Enum.QualityLevel.Level05)
			elseif name == "Low" then
				boost()
			elseif name == "High" then
				pcall(function() set(settings().Rendering, "QualityLevel", Enum.QualityLevel.Level21) end)
				pcall(set, Lighting, "GlobalShadows", true)
			end
			result.Text = "FPS preset: " .. name
		end)
		if done then
			preset = name
			paint()
		end
		return done
	end
	hub.usePreset = usePreset
	hub.preset = function() return preset end

	for i, name in ipairs({"Low", "Medium", "High"}) do
		local b = make("TextButton", row, {
			Size = UDim2.new(1/3, -4, 1, 0), Position = UDim2.new((i - 1) / 3, 2, 0, 0),
			Text = name, TextSize = 13, TextColor3 = white,
			Font = Enum.Font.GothamMedium, BackgroundColor3 = blue,
		})
		presetButtons[name] = b
		press(b, function() usePreset(name) end)
	end
	paint()
	connect(afkBtn.Activated, function()
		task.defer(function()
			if afk then preset = "Low" paint() end
		end)
	end)

	-- Server tools
	section(cheat, "SERVER", 3)
	local status = make("TextLabel", cheat, {
		Size = UDim2.new(1, -18, 0, 36), LayoutOrder = 9, Text = "Ready",
		TextColor3 = white, TextSize = 12, TextWrapped = true,
		Font = Enum.Font.Gotham, BackgroundColor3 = Color3.fromRGB(28, 30, 39),
	})

	local function join(placeId, jobId)
		status.Text = "Teleporting..."
		local ok = pcall(function()
			TeleportService:TeleportToPlaceInstance(placeId, jobId, me)
		end)
		if not ok then status.Text = "Teleport failed" end
	end
	connect(TeleportService.TeleportInitFailed, function(player)
		if player == me then status.Text = "Teleport failed, try again" end
	end)

	local function hop(most)
		status.Text = "Searching servers..."
		local ok, data = pcall(function()
			local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&excludeFullGames=true&limit=100")
				:format(game.PlaceId, most and "Desc" or "Asc")
			return HttpService:JSONDecode(game:HttpGet(url))
		end)
		if not (ok and data and data.data) then
			status.Text = "Server list unavailable, wait a moment"
			return
		end
		local best
		for _, sv in ipairs(data.data) do
			if sv.id ~= game.JobId and sv.playing and sv.playing < sv.maxPlayers then
				if not best or (most and sv.playing > best.playing)
					or (not most and sv.playing < best.playing) then
					best = sv
				end
			end
		end
		if best then
			join(game.PlaceId, best.id)
		else
			status.Text = "No other server found"
		end
	end

	local rejoinBtn = cheatButton("Rejoin", 0, blue)
	local fewBtn = cheatButton("Hop: Fewest Players", 0, blue)
	local manyBtn = cheatButton("Hop: Most Players", 0, blue)
	rejoinBtn.LayoutOrder, fewBtn.LayoutOrder, manyBtn.LayoutOrder = 4, 5, 6
	ui.rejoin, ui.few, ui.many, ui.status = rejoinBtn, fewBtn, manyBtn, status

	press(rejoinBtn, function() join(game.PlaceId, game.JobId) end)
	press(fewBtn, function() hop(false) end)
	press(manyBtn, function() hop(true) end)

	-- Save settings (per game)
	local FILE = "AntiLagHub_settings_" .. game.PlaceId .. ".json"
	local function current()
		return HttpService:JSONEncode({
			auto = auto, over = over, minutes = minutes, limit = limit,
			bar = bar.Visible, bright = brightOn, preset = preset,
			x = window.Position.X.Offset, y = window.Position.Y.Offset,
		})
	end

	if writefile and readfile and isfile then
		task.spawn(function()
			local ok, d = pcall(function()
				local source = isfile(FILE) and FILE or "AntiLagHub_settings.json"
				return isfile(source) and HttpService:JSONDecode(readfile(source))
			end)
			if ok and type(d) == "table" then
				auto, over = d.auto == true, d.over == true
				minutes = math.clamp(tonumber(d.minutes) or 5, 1, 60)
				limit = math.clamp(tonumber(d.limit) or 2200, 500, 6000)
				refresh()
				bar.Visible = d.bar ~= false
				setToggle(infoBtn, "FPS Bar", bar.Visible)
				brightOn = d.bright == true
				setToggle(brightBtn, "Anti Dark", brightOn)
				if tonumber(d.x) and tonumber(d.y) then place(window, d.x, d.y) end
				if d.preset == "Low" or d.preset == "Medium" or d.preset == "High" then
					while busy and alive do task.wait(0.2) end
					if alive then usePreset(d.preset) end
				end
			end
			local last = ""
			while alive do
				local now = current()
				if now ~= last and pcall(writefile, FILE, now) then last = now end
				task.wait(3)
			end
		end)
	else
		status.Text = "Settings cannot be saved on this executor"
	end
end

-- Autoclick
do
	local HttpService = game:GetService("HttpService")
	local GuiService = game:GetService("GuiService")
	local VIM
	pcall(function() VIM = game:GetService("VirtualInputManager") end)

	local cfg = {cps = 10, double = false, max = 0, minutes = 0, delay = 2, marker = true, tool = false}
	local running, token, count = false, 0, 0

	local ac = make("Frame", gui, {
		Position = UDim2.fromOffset(280, 40), Size = UDim2.fromOffset(200, 300),
		BackgroundTransparency = 1, Visible = false,
	})
	local acScale = Instance.new("UIScale", ac)
	local head = make("TextButton", ac, {
		Size = UDim2.new(1, -34, 0, 30), Text = "Autoclick", TextColor3 = white,
		TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false,
		BackgroundColor3 = accent,
	})
	local closeBtn = make("TextButton", ac, {
		Position = UDim2.new(1, -30, 0, 0), Size = UDim2.fromOffset(30, 30),
		Text = "X", TextColor3 = white, TextSize = 13, Font = Enum.Font.GothamBold,
		BackgroundColor3 = red,
	})
	local body = make("ScrollingFrame", ac, {
		Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 1, -32),
		BackgroundColor3 = dark, BackgroundTransparency = 0.1, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 5,
	})
	make("UIListLayout", body, {Padding = UDim.new(0, 6),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder})
	make("UIPadding", body, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)})
	draggable(head, ac)

	local function line(class, position, text, color)
		return make(class, body, {
			Size = UDim2.new(1, -18, 0, 32), LayoutOrder = position, Text = text,
			TextSize = 13, TextColor3 = white, TextWrapped = true,
			Font = Enum.Font.GothamMedium, BackgroundColor3 = color,
		})
	end

	-- target marker: drag it onto the spot to click
	local marker = make("TextButton", gui, {
		Position = UDim2.new(0.5, -18, 0.5, -18), Size = UDim2.fromOffset(36, 36),
		Text = "+", TextSize = 26, TextColor3 = white, Font = Enum.Font.GothamBold,
		BackgroundColor3 = red, BackgroundTransparency = 0.4, Visible = false,
	})
	draggable(marker, marker)

	local status = line("TextLabel", 1, "Ready", Color3.fromRGB(28, 30, 39))
	local startBtn = line("TextButton", 2, "Start", green)
	local refreshers = {}
	local function paint()
		for _, f in ipairs(refreshers) do f() end
		marker.Visible = ac.Visible and cfg.marker and not cfg.tool and not running
		startBtn.Text = running and "Stop" or "Start"
		startBtn.BackgroundColor3 = running and red or green
	end

	local function stepRow(position, key, low, high, step, format)
		local row = line("TextLabel", position, "", Color3.fromRGB(28, 30, 39))
		for i, sign in ipairs({-1, 1}) do
			local b = make("TextButton", row, {
				Size = UDim2.fromOffset(32, 32), Position = UDim2.new(i - 1, -32 * (i - 1), 0, 0),
				Text = sign < 0 and "-" or "+", TextSize = 20, TextColor3 = white,
				BackgroundColor3 = blue,
			})
			press(b, function()
				cfg[key] = math.clamp(cfg[key] + sign * step, low, high)
				paint()
			end)
		end
		table.insert(refreshers, function() row.Text = format(cfg[key]) end)
	end

	stepRow(3, "cps", 1, 30, 1, function(v) return v .. " clicks/s" end)
	local typeBtn = line("TextButton", 4, "", blue)
	stepRow(5, "max", 0, 10000, 100, function(v) return v == 0 and "No click limit" or "Max " .. v end)
	stepRow(6, "minutes", 0, 120, 1, function(v) return v == 0 and "No timer" or "Stop: " .. v .. " min" end)
	stepRow(7, "delay", 0, 10, 1, function(v) return "Delay " .. v .. " s" end)
	local markBtn = line("TextButton", 8, "", blue)
	local resetBtn = line("TextButton", 9, "Center Target", blue)
	table.insert(refreshers, function()
		typeBtn.Text = cfg.double and "Type: Double" or "Type: Single"
		markBtn.Text = cfg.marker and "Target: Shown" or "Target: Hidden"
	end)

	local function over(obj, x, y)
		if not obj.Visible then return false end
		local p, s = obj.AbsolutePosition, obj.AbsoluteSize
		return x >= p.X and x <= p.X + s.X and y >= p.Y and y <= p.Y + s.Y
	end

	local FINGER = 9001 -- separate from the player's own fingers
	local heldTool, heldAt

	-- let go of anything the autoclicker is still pressing
	local function release()
		if heldTool then
			pcall(function() heldTool:Deactivate() end)
			heldTool = nil
		end
		if heldAt then
			pcall(function() VIM:SendTouchEvent(FINGER, 2, heldAt.X, heldAt.Y) end)
			heldAt = nil
		end
	end

	local function stop(message)
		running = false
		token += 1
		release()
		status.Text = message or "Stopped"
		paint()
	end

	local function tap(x, y)
		if cfg.tool then
			local char = me.Character
			local tool = char and char:FindFirstChildOfClass("Tool")
			if not tool then return false end
			heldTool = tool
			tool:Activate()
			task.wait()
			release()
			return true
		end
		local inset = GuiService:GetGuiInset()
		heldAt = Vector2.new(x, y + inset.Y)
		VIM:SendTouchEvent(FINGER, 0, heldAt.X, heldAt.Y)
		task.wait()
		release()
		return true
	end

	local function start()
		running, count = true, 0
		token += 1
		local mine = token
		paint()
		task.spawn(function()
			for left = cfg.delay, 1, -1 do
				status.Text = "Start in " .. left
				task.wait(1)
				if mine ~= token or not alive then return end
			end
			local began = os.clock()
			while alive and mine == token do
				local c = marker.AbsolutePosition + marker.AbsoluteSize / 2
				if not cfg.tool and (over(window, c.X, c.Y) or over(ac, c.X, c.Y) or over(icon, c.X, c.Y)) then
					stop("Move target off the hub")
					return
				end
				local waiting = false
				for _ = 1, cfg.double and 2 or 1 do
					local ok, done = pcall(tap, c.X, c.Y)
					if not ok then
						stop(cfg.tool and "Tool cannot activate" or "Touch not supported, try Tool")
						return
					end
					if mine ~= token then return end
					if not done then waiting = true break end
					count += 1
					if cfg.max > 0 and count >= cfg.max then stop("Done: " .. count) return end
				end
				if cfg.minutes > 0 and os.clock() - began >= cfg.minutes * 60 then
					stop("Time up: " .. count)
					return
				end
				status.Text = waiting and "Equip a tool" or "Clicks: " .. count
				task.wait(1 / cfg.cps)
			end
		end)
	end

	local function toggle()
		if running then stop() else start() end
	end
	press(startBtn, toggle)
	press(typeBtn, function() cfg.double = not cfg.double paint() end)
	press(markBtn, function() cfg.marker = not cfg.marker paint() end)
	press(resetBtn, function()
		local s = gui.AbsoluteSize
		place(marker, s.X / 2 - 18, s.Y / 2 - 18)
	end)
	local methodBtn = line("TextButton", 2, "", blue)
	table.insert(refreshers, function()
		methodBtn.Text = cfg.tool and "Method: Tool" or "Method: Touch"
	end)
	press(methodBtn, function()
		if running then stop() end
		cfg.tool = not cfg.tool
		paint()
	end)

	local function open(on)
		if on then
			ac.Visible = true
			ac.Size = UDim2.fromOffset(200, math.min(352, gui.AbsoluteSize.Y * 0.75))
			place(ac, ac.Position.X.Offset, ac.Position.Y.Offset)
			-- hub besar: sorok dulu supaya target tak terlindung (tekan ikon petir untuk buka)
			windowOpen = false
			window.Visible = false
			acScale.Scale = 0.6
			tween(acScale, 0.25, {Scale = 1}, Enum.EasingStyle.Back)
		else
			ac.Visible = false -- autoclick keeps running
		end
		paint()
	end

	local closeClick = env.AntiLagHub
	env.AntiLagHub = function()
		if running then stop() end
		closeClick()
	end

	section(cheat, "AUTOCLICK", -2)
	local openBtn = cheatButton("Open Autoclick", 0, blue)
	openBtn.LayoutOrder = -1
	ui.clicker = openBtn
	press(openBtn, function() open(not ac.Visible) end)
	press(closeBtn, function() open(false) end)
	table.insert(refreshers, function()
		openBtn.Text = running and "Autoclick: ON (open)" or "Open Autoclick"
		openBtn.BackgroundColor3 = running and green or blue
	end)
	paint()

	-- save autoclick settings per game (never starts by itself)
	local FILE = "AntiLagHub_autoclick_" .. game.PlaceId .. ".json"
	if writefile and readfile and isfile then
		local ok, d = pcall(function()
			local source = isfile(FILE) and FILE or "AntiLagHub_autoclick.json"
			return isfile(source) and HttpService:JSONDecode(readfile(source))
		end)
		if ok and type(d) == "table" then
			for key, value in pairs(cfg) do
				if type(d[key]) == type(value) then cfg[key] = d[key] end
			end
			if tonumber(d.x) and tonumber(d.y) then
				marker.Position = UDim2.fromOffset(d.x, d.y)
			end
			paint()
		end
		task.spawn(function()
			local last = ""
			while alive do
				task.wait(3)
				local data = table.clone(cfg)
				if marker.Position.X.Scale == 0 then
					data.x, data.y = marker.Position.X.Offset, marker.Position.Y.Offset
				end
				local now = HttpService:JSONEncode(data)
				if now ~= last and pcall(writefile, FILE, now) then last = now end
			end
		end)
	end
end

-- Extras: notifications, friend alert, benchmark, whitelist,
-- FPS cap, auto preset, anti-AFK, auto rejoin, animation, close button
local function extras()
	local HttpService = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")
	local GuiService = game:GetService("GuiService")
	local purple = accent

	local function save()
		if writefile then
			pcall(function() writefile(EXTRA_FILE, HttpService:JSONEncode(extra)) end)
		end
	end

	-- Small notifications (top right)
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(1, 1)
	holder.Position = UDim2.new(1, -8, 1, -8)
	holder.Size = UDim2.fromOffset(210, 200)
	holder.BackgroundTransparency = 1
	holder.Parent = gui
	local holderList = Instance.new("UIListLayout")
	holderList.Padding = UDim.new(0, 6)
	holderList.VerticalAlignment = Enum.VerticalAlignment.Bottom
	holderList.Parent = holder

	local function notify(text)
		if not alive then return end
		local note = make("TextLabel", holder, {
			Size = UDim2.new(1, 0, 0, 36), Text = text, TextColor3 = white, TextSize = 12,
			TextWrapped = true, Font = Enum.Font.GothamMedium, BackgroundColor3 = dark,
			BackgroundTransparency = 1, TextTransparency = 1,
		})
		outline(note, accent)
		tween(note, 0.25, {BackgroundTransparency = 0.1, TextTransparency = 0})
		task.delay(3.5, function() note:Destroy() end)
	end

	-- Friend alert
	local function checkFriend(p, message)
		if p == me or not extra.friend then return end
		local ok, isFriend = pcall(function() return me:IsFriendsWith(p.UserId) end)
		if ok and isFriend then notify(message .. p.DisplayName) end
	end
	connect(Players.PlayerAdded, function(p) checkFriend(p, "Kawan masuk: ") end)
	task.spawn(function()
		for _, p in ipairs(Players:GetPlayers()) do checkFriend(p, "Kawan ada di sini: ") end
	end)

	-- Buttons
	local function button(text, position, color)
		local b = item("TextButton", 32, text, color)
		b.LayoutOrder = position
		return b
	end
	local function toggle(label, key, position)
		local b = button("", position, red)
		setToggle(b, label, extra[key])
		press(b, function()
			extra[key] = not extra[key]
			setToggle(b, label, extra[key])
			save()
		end)
		ui[key == "rejoin" and "autoRejoin" or key] = b
	end
	section(panel, "EXTRAS", 15)

	-- Benchmark: default graphics vs Low preset
	local testing = false
	local function measure()
		local n, began = 0, os.clock()
		while alive and os.clock() - began < 5 do
			RunService.RenderStepped:Wait()
			n += 1
		end
		return math.floor(n / math.max(os.clock() - began, 0.001) + 0.5)
	end
	local function uncap()
		if setfpscap then pcall(setfpscap, 240) end
	end

	local benchBtn = button("Benchmark FPS", 16, blue)
	ui.bench = benchBtn
	press(benchBtn, function()
		if testing or afk or busy then
			notify("Tunggu sekejap atau matikan AFK")
			return
		end
		testing = true
		local old, summary = hub.preset(), nil
		if hub.usePreset("Default") then
			uncap()
			notify("Uji tanpa boost (5s)")
			local before = measure()
			if alive and hub.usePreset("Low") then
				uncap()
				notify("Uji preset Low (5s)")
				local after = measure()
				summary = ("FPS: %d > %d"):format(before, after)
				notify(summary)
			end
			if alive then
				hub.usePreset(old)
				if summary then result.Text = summary end
			end
		end
		testing = false
	end)

	-- Effect whitelist window
	local wl = make("Frame", gui, {
		Position = UDim2.new(0.5, -105, 0.5, -120), Size = UDim2.fromOffset(210, 240),
		BackgroundColor3 = dark, Visible = false,
	})
	local wlHead = make("TextButton", wl, {
		Size = UDim2.new(1, -34, 0, 30), Text = "Effect Whitelist", TextColor3 = white,
		TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false,
		BackgroundColor3 = purple,
	})
	local wlClose = make("TextButton", wl, {
		Position = UDim2.new(1, -30, 0, 0), Size = UDim2.fromOffset(30, 30),
		Text = "X", TextColor3 = white, TextSize = 13, Font = Enum.Font.GothamBold,
		BackgroundColor3 = red,
	})
	local list = make("ScrollingFrame", wl, {
		Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34),
		BackgroundTransparency = 1, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 5,
	})
	make("UIListLayout", list, {Padding = UDim.new(0, 4),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder})
	draggable(wlHead, wl)
	press(wlClose, function() wl.Visible = false end)

	local function setKeep(name, on)
		extra.keep[name] = on or nil
		if on then -- turn back on what Boost already switched off
			for obj, props in pairs(saved) do
				if obj.Name == name and isRawEffect(obj) then
					for prop, value in pairs(props) do
						pcall(function() obj[prop] = value end)
					end
					saved[obj] = nil
				end
			end
		end
		save()
	end

	local function fillList()
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		local seen, names = {}, {}
		local function add(name)
			if not seen[name] then
				seen[name] = true
				table.insert(names, name)
			end
		end
		for name in pairs(extra.keep) do add(name) end
		for _, root in ipairs({workspace, Lighting}) do
			for _, v in ipairs(root:GetDescendants()) do
				if isRawEffect(v) then add(v.Name) end
			end
		end
		table.sort(names)
		for i = 1, math.min(#names, 100) do
			local name = names[i]
			local b = make("TextButton", list, {
				Size = UDim2.new(1, -16, 0, 28), LayoutOrder = i, TextColor3 = white,
				TextSize = 12, Font = Enum.Font.GothamMedium, Text = "", BackgroundColor3 = blue,
			})
			local function paintRow()
				local on = extra.keep[name] == true
				b.Text = (on and "KEKAL: " or "") .. name
				b.BackgroundColor3 = on and green or blue
			end
			paintRow()
			b.Activated:Connect(function()
				beep()
				setKeep(name, not extra.keep[name])
				paintRow()
			end)
		end
		if #names == 0 then notify("Tiada effect dijumpai") end
	end

	local wlBtn = button("Effect Whitelist", 17, blue)
	ui.whitelist = wlBtn
	press(wlBtn, function()
		wl.Visible = not wl.Visible
		if wl.Visible then fillList() end
	end)

	-- FPS cap: Auto > 30 > 60 > 120
	local function capText()
		return "FPS Cap: " .. (extra.cap == 0 and "Auto" or tostring(extra.cap))
	end
	local function applyCap()
		if setfpscap and not afk then
			pcall(setfpscap, (extra.cap > 0 and extra.cap) or (boosted and 120 or originalCap))
		end
	end
	local nextCap = {[0] = 30, [30] = 60, [60] = 120, [120] = 0}
	local capBtn = button(capText(), 18, blue)
	ui.cap = capBtn
	press(capBtn, function()
		if not setfpscap then
			notify("Executor tak sokong FPS cap")
			return
		end
		extra.cap = nextCap[extra.cap] or 0
		capBtn.Text = capText()
		applyCap()
		save()
	end)
	if extra.cap > 0 then applyCap() end

	-- Auto preset: Low after 10 seconds under 25 FPS
	toggle("Auto FPS Preset", "autoPreset", 19)
	local frameCount = 0
	connect(RunService.RenderStepped, function() frameCount += 1 end)
	task.spawn(function()
		local slow = 0
		while alive do
			frameCount = 0
			local began = os.clock()
			task.wait(1)
			local fps = frameCount / (os.clock() - began)
			if extra.autoPreset and not (afk or busy or testing)
				and hub.preset() ~= "Low" and fps < 25 then
				slow += 1
			else
				slow = 0
			end
			if slow >= 10 and alive then
				slow = 0
				if hub.usePreset("Low") then notify("FPS rendah: preset Low dihidupkan") end
			end
		end
	end)

	toggle("Friend Alert", "friend", 20)
	toggle("ESP Kawan", "esp", 23)

	-- Anti-AFK
	toggle("Anti-AFK", "antiAfk", 21)
	connect(me.Idled, function()
		if not extra.antiAfk then return end
		pcall(function()
			local user = game:GetService("VirtualUser")
			user:CaptureController()
			user:ClickButton2(Vector2.new())
		end)
	end)

	-- Auto rejoin after a disconnect
	toggle("Auto Rejoin", "rejoin", 22)
	local rejoining = false
	connect(GuiService.ErrorMessageChanged, function(message)
		if not extra.rejoin or rejoining or message == "" then return end
		local ok, kind = pcall(function() return GuiService:GetErrorType().Name end)
		if ok and kind:find("Teleport") then return end
		rejoining = true
		notify("Disconnect: rejoin dalam 5 saat")
		task.wait(5)
		if alive and extra.rejoin then
			pcall(function() TeleportService:Teleport(game.PlaceId, me) end)
		end
		rejoining = false
	end)

	-- Borders
	outline(icon, Color3.fromRGB(175, 155, 255))
	outline(wl)
	local corner = icon:FindFirstChildOfClass("UICorner")
	if corner then corner.CornerRadius = UDim.new(1, 0) end

	-- Close button, and restore graphics on close / re-run
	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		unboost()
		previous()
		if setfpscap then pcall(setfpscap, originalCap) end
	end

	header.Size = UDim2.new(1, -34, 0, 30)
	local exitBtn = make("TextButton", window, {
		Position = UDim2.new(1, -30, 0, 0), Size = UDim2.fromOffset(30, 30),
		Text = "X", TextColor3 = white, TextSize = 13, Font = Enum.Font.GothamBold,
		BackgroundColor3 = red,
	})
	ui.exit = exitBtn
	press(exitBtn, function()
		local shutdown = env.AntiLagHub
		env.AntiLagHub = nil
		shutdown()
	end)

	notify("AntiLag Hub v3 sedia")
end
extras()

-- ESP Kawan: highlight, nama, jarak dan HP untuk kawan Roblox sahaja
do
	local marks, friends = {}, {}

	local function drop(p)
		local m = marks[p]
		if not m then return end
		m.glow:Destroy()
		m.tag:Destroy()
		marks[p] = nil
	end

	local function clearAll()
		for p in pairs(marks) do drop(p) end
	end

	local function isFriend(p)
		if friends[p] == nil then
			friends[p] = false
			task.spawn(function()
				local ok, yes = pcall(function() return me:IsFriendsWith(p.UserId) end)
				if ok then
					friends[p] = yes
				else
					task.wait(10) -- try again later
					friends[p] = nil
				end
			end)
		end
		return friends[p]
	end

	local function mark(p, char, root)
		local m = marks[p]
		if m and m.root == root and m.glow.Parent and m.tag.Parent then return m end
		drop(p)
		local glow = Instance.new("Highlight")
		glow.Name, glow.Adornee = "AntiLagESP", char
		glow.FillColor, glow.OutlineColor = accent, Color3.fromRGB(0, 220, 255)
		glow.FillTransparency, glow.DepthMode = 0.7, Enum.HighlightDepthMode.AlwaysOnTop
		glow.Parent = char
		local tag = Instance.new("BillboardGui")
		tag.Name, tag.Adornee, tag.AlwaysOnTop = "AntiLagESP", root, true
		tag.Size, tag.StudsOffset = UDim2.fromOffset(170, 32), Vector3.new(0, 3.5, 0)
		local text = make("TextLabel", tag, {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextColor3 = white,
			TextSize = 12, Font = Enum.Font.GothamBold, TextStrokeTransparency = 0.3, Text = "",
		})
		tag.Parent = root
		m = {root = root, glow = glow, tag = tag, text = text}
		marks[p] = m
		return m
	end

	local function update()
		local mine = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p ~= me and p.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and isFriend(p) then
				local m = mark(p, char, root)
				local hum = char:FindFirstChildOfClass("Humanoid")
				local info = {}
				if mine then
					table.insert(info, math.floor((root.Position - mine.Position).Magnitude) .. " studs")
				end
				if hum then table.insert(info, "HP " .. math.floor(hum.Health)) end
				m.text.Text = (streaming and "Player" or p.DisplayName) .. "\n" .. table.concat(info, " | ")
			else
				drop(p)
			end
		end
	end

	task.spawn(function()
		while alive do
			if extra.esp then pcall(update) else clearAll() end
			task.wait(0.25)
		end
	end)
	connect(Players.PlayerRemoving, function(p)
		drop(p)
		friends[p] = nil
	end)
	connect(ui.esp.Activated, function()
		task.defer(function()
			if extra.esp then result.Text = "ESP aktif: kawan Roblox sahaja" end
		end)
	end)

	local closeEsp = env.AntiLagHub
	env.AntiLagHub = function()
		clearAll()
		closeEsp()
	end
end

-- Search and categories (every feature is still here, just easier to find)
local function organize()
	local groups = {
		{name = "FPS", items = {
			{ui.preset, "preset low medium high boost lag fps grafik graphics laju"},
			{ui.autoPreset, "auto fps preset lag rendah"},
			{autoBtn, "auto clear timer fps lag"},
			{timeRow, "auto clear masa minit time"},
			{overBtn, "memory limit clear ram fps lag"},
			{limitRow, "memory limit mb ram"},
			{scanBtn, "scan map kira effect texture parts"},
			{clearBtn, "clear effects buang padam memory lag"},
			{ui.bench, "benchmark test uji fps"},
			{ui.whitelist, "effect whitelist kekal simpan"},
			{ui.cap, "fps cap had limit panas bateri"},
			{infoBtn, "fps bar ping memory info masa jam"},
		}},
		{name = "Auto", items = {
			{afkBtn, "afk mode skrin hitam jimat"},
			{ui.antiAfk, "anti afk idle kick"},
			{ui.clicker, "autoclick auto click tap klik"},
		}},
		{name = "Visual", items = {
			{ui.esp, "esp kawan friend highlight nampak cari nama jarak hp"},
			{brightBtn, "anti dark bright terang gelap fog kabus"},
			{ui.stream, "streaming mode nama name hide sorok"},
			{ui.outfit, "new outfit baju streaming"},
		}},
		{name = "Players", items = {
			{ui.friend, "friend alert kawan notification"},
			{stopBtn, "back to my view players camera kamera"},
			{countLabel, "players player pemain online view tengok spectate"},
		}},
		{name = "Server", items = {
			{ui.rejoin, "server rejoin masuk semula"},
			{ui.few, "server hop fewest players sikit orang"},
			{ui.many, "server hop most players ramai orang"},
			{ui.autoRejoin, "auto rejoin disconnect server"},
			{ui.status, "server status"},
		}},
	}

	-- remove the old section titles only
	for _, page in ipairs({panel, cheat}) do
		for _, child in ipairs(page:GetChildren()) do
			if child:IsA("TextLabel") and child.BackgroundTransparency == 1 then child:Destroy() end
		end
	end
	-- the grid below positions everything itself
	for _, child in ipairs(panel:GetChildren()) do
		if child:IsA("UIListLayout") or child:IsA("UIPadding") then child:Destroy() end
	end

	local function label(text)
		return make("TextLabel", panel, {
			Text = text, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = muted, Font = Enum.Font.GothamBold, BackgroundTransparency = 1,
		})
	end

	local empty = label("Tak jumpa feature")
	for _, group in ipairs(groups) do
		group.header = label(group.name:upper())
		for _, entry in ipairs(group.items) do
			entry[1].Parent = panel
		end
	end

	-- items that take a whole line
	local wide = {[ui.preset] = true, [countLabel] = true, [ui.status] = true}

	local TOP, TILE, GAP, EDGE = 50, 44, 6, 2

	-- window: flat dark card
	window.BackgroundTransparency = 0.04
	window:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 14)
	outline(window)
	outline(bar)

	-- top bar: title (drag here) | search | close
	header.Position = UDim2.fromOffset(8, 8)
	header.BackgroundTransparency, header.TextSize = 1, 15
	header.TextXAlignment = Enum.TextXAlignment.Left
	ui.exit.Position, ui.exit.Size = UDim2.new(1, -42, 0, 8), UDim2.fromOffset(34, 34)
	ui.exit.BackgroundColor3 = blue

	local box = make("TextBox", window, {
		PlaceholderText = "🔍 Cari feature...", Text = "", ClearTextOnFocus = false,
		PlaceholderColor3 = muted, TextColor3 = white, TextSize = 14,
		Font = Enum.Font.GothamMedium, BackgroundColor3 = Color3.fromRGB(28, 30, 39),
	})
	outline(box)
	local wipe = make("TextButton", box, {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.fromOffset(26, 26), Text = "×", TextSize = 18, TextColor3 = white,
		Font = Enum.Font.GothamBold, BackgroundColor3 = blue, Visible = false,
	})

	-- categories on the left
	local chips = make("Frame", window, {
		Position = UDim2.fromOffset(8, TOP), BackgroundTransparency = 1,
	})
	make("UIListLayout", chips, {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder})

	-- feature grid on the right, status line under it
	panel.AutomaticCanvasSize = Enum.AutomaticSize.None
	panel.BackgroundTransparency = 1
	panel.ScrollBarThickness, panel.ScrollBarImageColor3 = 3, accent
	result.Parent = window
	result.BackgroundTransparency, result.TextColor3, result.TextSize = 1, muted, 11

	-- finish the look of the tiles
	stopBtn.BackgroundColor3 = blue
	setToggle(afkBtn, "AFK Mode", afk)
	setToggle(brightBtn, "Anti Dark", brightOn)
	setToggle(ui.stream, "Streaming Mode", streaming)
	setToggle(infoBtn, "FPS Bar", bar.Visible)
	-- Low / Medium / High sit inside the card like a segmented control
	for _, b in ipairs(ui.preset:GetChildren()) do
		if b:IsA("TextButton") then
			b.Size = UDim2.new(1/3, -4, 1, -6)
			b.Position = UDim2.new(b.Position.X.Scale, 2, 0, 3)
		end
	end

	local function sortedRows()
		local list = {}
		for p, row in pairs(rows) do table.insert(list, {p.Name:lower(), row}) end
		table.sort(list, function(a, b) return a[1] < b[1] end)
		return list
	end

	local function layout()
		-- smaller title and menu on narrow (portrait) screens
		local narrow = window.Size.X.Offset < 420
		local titleWidth = narrow and 26 or 100
		local side = narrow and 70 or 82
		local left = 8 + side + 6
		header.Text = narrow and "⚡" or "⚡ AntiLag"
		header.Size = UDim2.fromOffset(titleWidth, 34)
		box.Position = UDim2.fromOffset(8 + titleWidth + 4, 8)
		box.Size = UDim2.new(1, -(8 + titleWidth + 4 + 48), 0, 34)
		chips.Size = UDim2.new(0, side, 1, -(TOP + 8))
		panel.Position = UDim2.fromOffset(left, TOP)
		panel.Size = UDim2.new(1, -(left + 6), 1, -(TOP + 34))
		result.Position = UDim2.new(0, left, 1, -32)
		result.Size = UDim2.new(1, -(left + 8), 0, 28)

		local width = window.Size.X.Offset - left - 6
		local columns = math.clamp(math.floor(width / 125), 2, 3)
		local inner = width - EDGE * 2 - 4 -- 4 = scrollbar
		local cell = math.floor((inner - GAP * (columns - 1)) / columns)
		local column, y, tallest = 0, EDGE, 0

		local function newLine()
			if column > 0 then
				y += tallest + GAP
				column, tallest = 0, 0
			end
		end
		local function put(obj, height, full, plain)
			if not obj.Visible then return end
			if full or column >= columns then newLine() end
			obj.Position = UDim2.fromOffset(EDGE + column * (cell + GAP), y)
			obj.Size = UDim2.fromOffset(full and inner or cell, height)
			if not plain then
				local corner = obj:FindFirstChildOfClass("UICorner")
				if corner then corner.CornerRadius = UDim.new(0, 10) end
				outline(obj)
			end
			column = full and columns or column + 1
			tallest = math.max(tallest, height)
		end

		put(empty, 30, true, true)
		for _, group in ipairs(groups) do
			put(group.header, 16, true, true)
			for _, entry in ipairs(group.items) do
				local full = wide[entry[1]]
				put(entry[1], full and 36 or TILE, full)
			end
			if group.name == "Players" then
				newLine()
				for _, entry in ipairs(sortedRows()) do put(entry[2], 92) end
			end
		end
		newLine()
		panel.CanvasSize = UDim2.fromOffset(0, y)
	end

	local queued = false
	local function queueLayout()
		if queued then return end
		queued = true
		task.defer(function()
			queued = false
			if alive then layout() end
		end)
	end

	local selected = "Semua"
	local chipButtons = {}
	local names = {"Semua", "FPS", "Auto", "Visual", "Players", "Server", "Aktif"}

	local function isOn(obj)
		if obj == ui.preset then return hub.preset() ~= "Default" end
		if obj == ui.cap then return extra.cap > 0 end
		return obj:GetAttribute("On") == true
			or (obj:IsA("TextButton") and obj.Text:find(": ON", 1, true) ~= nil)
	end

	-- words shown on the tile can be searched too
	local function shownText(obj)
		return (obj:GetAttribute("Label") or obj.Text):lower()
	end

	local function filter()
		local query = {}
		for word in box.Text:lower():gmatch("%S+") do table.insert(query, word) end
		wipe.Visible = box.Text ~= ""
		local total = 0
		for _, group in ipairs(groups) do
			local shown = 0
			for _, entry in ipairs(group.items) do
				local obj = entry[1]
				local visible
				if #query > 0 then
					local words = entry[2] .. " " .. group.name:lower() .. " " .. shownText(obj)
					visible = true
					for _, word in ipairs(query) do
						if not words:find(word, 1, true) then visible = false break end
					end
				elseif selected == "Aktif" then
					visible = isOn(obj)
				else
					visible = selected == "Semua" or selected == group.name
				end
				obj.Visible = visible
				if visible then shown += 1 end
			end
			-- no titles while typing, so matches appear right under the search box
			group.header.Visible = shown > 0 and #query == 0
			total += shown
		end
		for _, row in pairs(rows) do row.Visible = countLabel.Visible end
		empty.Visible = total == 0
		for name, chip in pairs(chipButtons) do
			local active = #query == 0 and name == selected
			chip.BackgroundTransparency = active and 0 or 1
			chip.TextColor3 = active and white or muted
		end
		layout()
		panel.CanvasPosition = Vector2.new()
	end

	for i, name in ipairs(names) do
		local chip = make("TextButton", chips, {
			Size = UDim2.new(1, 0, 1 / #names, -2), Text = name, LayoutOrder = i,
			TextSize = 12, Font = Enum.Font.GothamBold, BackgroundColor3 = accent,
		})
		chipButtons[name] = chip
		press(chip, function()
			selected = name
			box.Text = ""
			filter()
		end)
	end
	connect(box:GetPropertyChangedSignal("Text"), filter)
	press(wipe, function() box.Text = "" end)

	-- redo the grid when the screen rotates or players join / leave
	connect(window:GetPropertyChangedSignal("Size"), queueLayout)
	connect(panel.ChildAdded, queueLayout)
	connect(panel.ChildRemoved, queueLayout)

	-- keep the small windows and the icon above the big box
	for _, child in ipairs(gui:GetChildren()) do
		if child == icon then child.ZIndex = 8
		elseif child:IsA("TextButton") then child.ZIndex = 9 -- autoclick target
		elseif child == bar then child.ZIndex = 2
		elseif child ~= window and child:IsA("GuiObject") then child.ZIndex = 5
		end
	end
	filter()
end
organize()
