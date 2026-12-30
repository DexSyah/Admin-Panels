-- Optional: your GitHub "Raw" link. Leave it as it is if you keep
-- AntiLagHub.lua in Delta/Workspace
local SCRIPT_URL = "https://raw.githubusercontent.com/USERNAME/REPO/main/AntiLagHub.lua"

-- AUTO EXECUTE: save this code in Delta/Autoexecute (Settings > Copy Auto Execute Code).
-- It starts the hub only when Settings > Auto Execute is ON.
local AUTOLOAD_CODE = ([[
-- AntiLag Hub auto load
if not game:IsLoaded() then game.Loaded:Wait() end
local g = (getgenv and getgenv()) or _G
if g.AntiLagBoot then return end
g.AntiLagBoot = true
local ok, flag = pcall(readfile, "AntiLagHub_autoload.txt")
if ok and flag == "off" then return end
local url, source = "__URL__", nil
if not url:find("USERNAME/REPO", 1, true) then
	local got, body = pcall(function() return game:HttpGet(url) end)
	if got and body ~= "404: Not Found" then source = body end
end
for _, name in ipairs({"AntiLagHub.lua", "AntiLagHub.txt"}) do
	if not source and isfile and isfile(name) then source = readfile(name) end
end
if source then loadstring(source)() else warn("AntiLagHub: put AntiLagHub.lua in Delta/Workspace") end
]]):gsub("__URL__", function() return SCRIPT_URL end)

if not game:IsLoaded() then game.Loaded:Wait() end
while not game:GetService("Players").LocalPlayer do task.wait() end

do
	local g = (getgenv and getgenv()) or _G
	g.AntiLagBoot = true -- the auto load code will not start a second copy
	local queue = queue_on_teleport or (syn and syn.queue_on_teleport)
	if queue and not g.AntiLagQueued then
		g.AntiLagQueued = true
		queue(AUTOLOAD_CODE) -- load again after a teleport
	end
end

-- AntiLag Hub v9.0
local ICON_ID = "" -- optional: "rbxassetid://YOUR_IMAGE_ID"
local HUB_W, HUB_H = 560, 420 -- maximum hub size (shrinks to fit the screen)

local env = (getgenv and getgenv()) or _G
if env.AntiLagHub then pcall(env.AntiLagHub) end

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

local white, dark = Color3.fromRGB(240, 242, 250), Color3.fromRGB(13, 15, 23)
local accent, muted = Color3.fromRGB(108, 99, 255), Color3.fromRGB(139, 147, 174)
local green, red = accent, Color3.fromRGB(225, 75, 100) -- green = active color
local blue = Color3.fromRGB(30, 34, 49) -- card / button color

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
	stroke.Thickness, stroke.Color = 1, color or Color3.fromRGB(46, 52, 74)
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

local result = item("TextLabel", 40, "Ready", Color3.fromRGB(27, 30, 44))
local scanBtn = item("TextButton", 32, "Map Analyzer", blue)
local clearBtn = item("TextButton", 32, "Remove Effects", blue)
local afkBtn = item("TextButton", 32, "AFK Power Saver: OFF", red)
local autoBtn = item("TextButton", 32, "Auto Cleanup: OFF", red)
local function stepper()
	local row = item("TextLabel", 32, "", Color3.fromRGB(27, 30, 44))
	local function side(text, x)
		return make("TextButton", row, {
			Size = UDim2.new(0, 28, 1, 0), Position = UDim2.new(x, -28 * x, 0, 0),
			Text = text, TextSize = 20, TextColor3 = white, BackgroundColor3 = blue,
		})
	end
	return row, side("-", 0), side("+", 1)
end
local timeRow, timeDown, timeUp = stepper()
local overBtn = item("TextButton", 32, "Smart RAM Cleanup: OFF", red)
local limitRow, limitDown, limitUp = stepper()
local infoBtn = item("TextButton", 32, "Stats Overlay: ON", green)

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

-- open / close the hub window (the ⚡ icon always stays on screen)
ui.showHub = function(open)
	windowOpen, window.Visible, windowScale.Scale = open, open, 1
end

-- Auto size
local function resize()
	local s = gui.AbsoluteSize
	if s.X == 0 then return end
	window.Size = UDim2.fromOffset(math.min(HUB_W, s.X - 16),
		math.min(HUB_H, s.Y - 32)) -- leave room for the FPS bar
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
		local c = fps >= 45 and "#4ade80" or fps >= 25 and "#fbbf24" or "#f87171"
		local played = math.floor(now - joined)
		bar.Text = ('<font color="%s">FPS %d</font> | Ping %d ms | <font color="#7dd3fc">RAM %d MB</font> | Session %d:%02d:%02d | <font color="#fcd34d">%s</font>')
			:format(c, fps, ping(), memory(), played // 3600, played % 3600 // 60, played % 60, os.date("%H:%M"))
		frames, last = 0, now
	end
end)

-- Extra settings (saved per game)
local EXTRA_FILE = "AntiLagHub_extra_" .. game.PlaceId .. ".json"
local extra = {friend = true, antiAfk = false, rejoin = false, autoPreset = false, cap = 0, keep = {}}
pcall(function()
	if isfile(EXTRA_FILE) then
		local data = game:GetService("HttpService"):JSONDecode(readfile(EXTRA_FILE))
		for k, v in pairs(data) do
			if type(v) == type(extra[k]) then extra[k] = v end
		end
	end
end)

-- Hub settings shared by every game
local prefs = {remember = true}
pcall(function()
	local data = game:GetService("HttpService"):JSONDecode(readfile("AntiLagHub_prefs.json"))
	for k, v in pairs(data) do
		if type(v) == type(prefs[k]) then prefs[k] = v end
	end
end)
if not prefs.remember then
	extra.antiAfk, extra.rejoin, extra.autoPreset = false, false, false
end

-- Features
local function isRawEffect(v)
	return v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
		or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam") or v:IsA("PostEffect")
end

-- whitelisted effects are left alone
local function isEffect(v)
	return isRawEffect(v) and not extra.keep[v.Name]
end

-- split the work: max 4 ms per frame so the game does not freeze
local function each(fn)
	local t = os.clock()
	for _, root in ipairs({workspace, Lighting}) do
		for _, v in ipairs(root:GetDescendants()) do
			if not alive then return end
			pcall(fn, v)
			if os.clock() - t > 0.004 then
				task.wait()
				t = os.clock()
			end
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
	result.Text = "Boost is on"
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
	result.Text = "Original graphics restored"
end

local function clear()
	local before = memory()
	each(function(v)
		if (isEffect(v) and not v:IsA("PostEffect")) or v:IsA("Decal") then
			v:Destroy()
		end
	end)
	task.wait(3)
	result.Text = ("Memory: %d MB → %d MB"):format(before, memory())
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

ui.handlers = {} -- used to switch remembered features back on
local function press(button, fn)
	ui.handlers[button] = fn
	connect(button.Activated, function()
		beep()
		local scale = button:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", button)
		scale.Scale = 0.97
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
			Name = "Title", Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -62, 1, 0),
			BackgroundTransparency = 1, TextColor3 = white, TextSize = 13, TextWrapped = true,
			Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
		})
		track = make("Frame", button, {
			Name = "Switch", AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(38, 20),
		})
		local shine = Instance.new("UIGradient")
		shine.Name, shine.Color = "Shine", ColorSequence.new(accent, Color3.fromRGB(56, 189, 248))
		shine.Parent = track
		local knob = make("Frame", track, {
			Name = "Knob", Size = UDim2.fromOffset(16, 16), BackgroundColor3 = white,
			Position = UDim2.fromOffset(on and 20 or 2, 2),
		})
		for _, o in ipairs({track, knob}) do
			o:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		end
		local glow = Instance.new("UIStroke")
		glow.Name, glow.Thickness, glow.Color = "Glow", 1, accent
		glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		glow.Parent = button
	end
	button.Text, title.Text = "", label
	button:SetAttribute("Label", label)
	button:SetAttribute("On", on)
	button.BackgroundColor3 = on and Color3.fromRGB(36, 38, 72) or blue
	button.Glow.Transparency = on and 0.35 or 1
	track.BackgroundColor3 = on and Color3.new(1, 1, 1) or Color3.fromRGB(62, 68, 94)
	track.Shine.Enabled = on
	tween(track:FindFirstChild("Knob"), 0.15, {Position = UDim2.fromOffset(on and 20 or 2, 2)})
end
local function refresh()
	setToggle(autoBtn, "Auto Cleanup", auto)
	setToggle(overBtn, "Smart RAM Cleanup", over)
	timeRow.Text = "Clean every " .. minutes .. " min"
	limitRow.Text = "RAM limit: " .. limit .. " MB"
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
	setToggle(infoBtn, "Stats Overlay", bar.Visible)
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
				result.Text = "RAM still high: raise the limit or rejoin"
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
	setToggle(afkBtn, "AFK Power Saver", on)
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
			result.Text = "AFK Power Saver is ready"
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
local stopBtn = cheatButton("Stop Spectating", 84, red)
local viewing = nil

local function rootOf(p)
	local char = p.Character or workspace:FindFirstChild(p.Name)
	if not (char and char.Parent) then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or (char:IsA("Model") and char.PrimaryPart)
		or char:FindFirstChildWhichIsA("BasePart")
end

-- filled in by the Spectate module below
local look = function() return false end
local stopView = function() end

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
	local row = cheatButton("@" .. p.Name, 0, Color3.fromRGB(27, 30, 44))
	row.Size, row.LayoutOrder, row.TextSize = UDim2.new(1, -18, 0, 84), 420, 12
	row.Name, row.Parent = p.Name, ui.playerGrid or panel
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
	countLabel.Text = "Players online: " .. #players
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
		rows[p].Text = ("%s%s\n@%s\n%s\n%s\nAccount: %d days"):format(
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

local brightBtn = cheatButton("Full Bright: OFF", 0, red)
press(brightBtn, function()
	brightOn = not brightOn
	setToggle(brightBtn, "Full Bright", brightOn)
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

result.LayoutOrder = 1
scanBtn.LayoutOrder, clearBtn.LayoutOrder = 5, 6
autoBtn.LayoutOrder, timeRow.LayoutOrder = 8, 9
overBtn.LayoutOrder, limitRow.LayoutOrder = 10, 11
afkBtn.LayoutOrder, infoBtn.LayoutOrder = 13, 14
brightBtn.LayoutOrder = 2
countLabel.LayoutOrder = 11
stopBtn.LayoutOrder = 12

-- Every module runs separately: avoids Luau's 200-local limit,
-- and if one module errors, the others still work
local failed = {}
local function feature(name, fn)
	local ok, err = pcall(fn)
	if not ok then
		table.insert(failed, name)
		warn("AntiLagHub [" .. name .. "]: " .. tostring(err))
	end
end

-- Streaming Mode (only your screen changes)
feature("Streaming", function()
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
		local pass = 0
		while alive do
			if streaming then
				pcall(hideTags)
				pcall(renameIn, me:FindFirstChildOfClass("PlayerGui"))
				-- CoreGui is huge: scanning it every second makes the game stutter
				if pass % 3 == 0 then
					pcall(function() renameIn(game:GetService("CoreGui")) end)
				end
				pcall(renameIn, me.Character)
				pass += 1
			else
				pass = 0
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
			result.Text = "Item failed to load, try Shuffle Outfit"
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

	local streamBtn = cheatButton("Streamer Mode: OFF", 0, red)
	local outfitBtn = cheatButton("Shuffle Outfit", 0, blue)
	streamBtn.LayoutOrder, outfitBtn.LayoutOrder = 2, 2
	ui.stream, ui.outfit = streamBtn, outfitBtn

	press(streamBtn, function()
		if streaming then
			stop()
		else
			streaming = true
			reroll()
		end
		setToggle(streamBtn, "Streamer Mode", streaming)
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
end)

-- FPS presets, server tools, saved settings
local hub = {values = {}} -- values: extra things to remember
feature("Server", function()
	local HttpService = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")

	-- FPS preset: High = best graphics, Medium = no shadows/particles, Low = maximum FPS
	local preset = "Default"
	local TITLES = {Low = "Max FPS", Medium = "Balanced", High = "Quality", Default = "Default"}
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
		if afk then result.Text = "Turn off AFK Power Saver first" return false end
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
			result.Text = "Graphics mode: " .. TITLES[name]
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
			Text = TITLES[name], TextSize = 12, TextColor3 = white,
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
	local status = make("TextLabel", cheat, {
		Size = UDim2.new(1, -18, 0, 36), LayoutOrder = 9, Text = "Ready",
		TextColor3 = white, TextSize = 12, TextWrapped = true,
		Font = Enum.Font.Gotham, BackgroundColor3 = Color3.fromRGB(27, 30, 44),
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

	local rejoinBtn = cheatButton("Rejoin Server", 0, blue)
	local fewBtn = cheatButton("Find Quiet Server", 0, blue)
	local manyBtn = cheatButton("Find Busy Server", 0, blue)
	rejoinBtn.LayoutOrder, fewBtn.LayoutOrder, manyBtn.LayoutOrder = 4, 5, 6
	ui.rejoin, ui.few, ui.many, ui.status = rejoinBtn, fewBtn, manyBtn, status

	press(rejoinBtn, function() join(game.PlaceId, game.JobId) end)
	press(fewBtn, function() hop(false) end)
	press(manyBtn, function() hop(true) end)

end)

-- Autoclick Pro (own window, drag anywhere) | F6 = start/stop (PC)
feature("Autoclick", function()
	if env.AutoClickPro then pcall(env.AutoClickPro) env.AutoClickPro = nil end -- close the standalone version

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local GuiService = game:GetService("GuiService")
	local TweenService = game:GetService("TweenService")
	local HttpService = game:GetService("HttpService")
	local me = Players.LocalPlayer
	local VIM
	pcall(function() VIM = game:GetService("VirtualInputManager") end)

	local NORMAL_MAX, TURBO_MAX, PER_FRAME, FINGER = 30, 1000, 50, 9001
	local METHODS = {"Touch", "Mouse", "Tool", "Jump"}
	local cfg = {cps = 10, turbo = false, double = false, max = 0, minutes = 0, delay = 2,
		marker = true, method = "Touch", targets = 1}

	local white, dark = Color3.fromRGB(240, 242, 250), Color3.fromRGB(13, 15, 23)
	local CARD, BTN = Color3.fromRGB(27, 30, 44), Color3.fromRGB(36, 41, 60)
	local PURPLE, BLUE, CYAN = Color3.fromRGB(108, 99, 255), Color3.fromRGB(37, 99, 235), Color3.fromRGB(56, 189, 248)
	local RED, muted = Color3.fromRGB(225, 75, 100), Color3.fromRGB(139, 147, 174)

	local conns = {}
	local function connect(signal, fn) table.insert(conns, signal:Connect(fn)) end

	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "AutoClickPro", false, 1001
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = (gethui and gethui()) or me:WaitForChild("PlayerGui")

	-- UI helpers
	local function make(class, parent, props, radius)
		local o = Instance.new(class)
		o.BorderSizePixel = 0
		Instance.new("UICorner", o).CornerRadius = UDim.new(0, radius or 10)
		if class == "TextLabel" or class == "TextButton" then
			o.Text, o.TextColor3, o.TextSize, o.Font = "", white, 12, Enum.Font.GothamBold
		end
		if class == "TextButton" then o.AutoButtonColor = false end
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function gradient(o, a, b)
		local g = Instance.new("UIGradient")
		g.Color, g.Parent = ColorSequence.new(a, b), o
		return g
	end
	local function stroke(o)
		local s = Instance.new("UIStroke")
		s.Thickness, s.Color = 1.5, white
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = o
		gradient(s, PURPLE, CYAN)
	end
	local function label(parent, text, size, props)
		local l = make("TextLabel", parent, {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
			Text = text, TextSize = size})
		for k, v in pairs(props or {}) do l[k] = v end
		return l
	end
	local function press(button, fn)
		connect(button.Activated, function()
			beep()
			local s = button:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", button)
			s.Scale = 0.92
			TweenService:Create(s, TweenInfo.new(0.2, Enum.EasingStyle.Back), {Scale = 1}):Play()
			fn()
		end)
	end
	local function place(target, x, y)
		local s = gui.AbsoluteSize
		target.Position = UDim2.fromOffset(
			math.clamp(x, 0, math.max(0, s.X - target.Size.X.Offset)),
			math.clamp(y, 0, math.max(0, s.Y - target.Size.Y.Offset)))
	end
	local function isPointer(i)
		return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
	end
	local function draggable(handle, target, onTap)
		local drag, start, origin, moved
		connect(handle.InputBegan, function(i)
			if isPointer(i) then
				drag, start, moved = i, i.Position, false
				origin = target.AbsolutePosition - gui.AbsolutePosition
			end
		end)
		connect(UIS.InputChanged, function(i)
			if not drag then return end
			if i == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1
				and i.UserInputType == Enum.UserInputType.MouseMovement) then
				local d = i.Position - start
				if d.Magnitude > 8 then moved = true end
				if moved then place(target, origin.X + d.X, origin.Y + d.Y) end
			end
		end)
		connect(UIS.InputEnded, function(i)
			if drag and (i == drag or (i.UserInputType == Enum.UserInputType.MouseButton1
				and drag.UserInputType == i.UserInputType)) then
				if not moved and onTap then onTap() end
				drag = nil
			end
		end)
	end

	-- Window
	local win = make("Frame", gui, {Position = UDim2.fromOffset(60, 8), BackgroundColor3 = dark,
		BackgroundTransparency = 0.04, Visible = false}, 16)
	stroke(win)
	local top = make("Frame", win, {Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 34),
		BackgroundColor3 = Color3.new(1, 1, 1)})
	gradient(top, PURPLE, BLUE)
	local head = make("TextButton", top, {Size = UDim2.new(1, -66, 1, 0), BackgroundTransparency = 1,
		Text = "⚡ Auto Clicker", TextSize = 13})
	draggable(head, win)
	local function headButton(text, x)
		return make("TextButton", top, {Position = UDim2.new(1, x, 0, 4), Size = UDim2.fromOffset(26, 26),
			Text = text, BackgroundColor3 = dark, BackgroundTransparency = 0.4}, 8)
	end
	local minBtn, closeBtn = headButton("–", -60), headButton("✕", -30)

	local body = make("ScrollingFrame", win, {Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 1, -100),
		BackgroundTransparency = 1, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3})
	local layout = Instance.new("UIListLayout", body)
	layout.Padding, layout.SortOrder = UDim.new(0, 6), Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local order, refreshers = 0, {}
	local paint, toggleRun
	local function card(class, height)
		order += 1
		return make(class, body, {Size = UDim2.new(1, -18, 0, height), LayoutOrder = order,
			BackgroundColor3 = CARD})
	end

	local stat = card("Frame", 62)
	local big = label(stat, "0", 30, {Size = UDim2.new(0.45, 0, 0, 40), TextColor3 = CYAN, Font = Enum.Font.GothamBlack})
	label(stat, "Clicks / sec", 10, {Position = UDim2.fromOffset(0, 40), Size = UDim2.new(0.45, 0, 0, 14), TextColor3 = muted})
	local status = label(stat, "Ready", 12, {Position = UDim2.fromScale(0.45, 0), Size = UDim2.new(0.55, -6, 1, 0), TextWrapped = true})

	-- Speed slider
	local slideCard = card("Frame", 50)
	local speedText = label(slideCard, "", 12, {Size = UDim2.new(1, 0, 0, 24)})
	local track = make("TextButton", slideCard, {Position = UDim2.fromOffset(14, 24), Size = UDim2.new(1, -28, 0, 22),
		BackgroundTransparency = 1})
	local rail = make("Frame", track, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = BTN})
	local fill = make("Frame", rail, {BackgroundColor3 = Color3.new(1, 1, 1)})
	gradient(fill, PURPLE, CYAN)
	local knob = make("Frame", rail, {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = white}, 8)
	local sliding
	local function slide(x)
		local frac = math.clamp((x - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X), 0, 1)
		cfg.cps = math.max(1, math.floor(frac * (cfg.turbo and TURBO_MAX or NORMAL_MAX) + 0.5))
		paint()
	end
	connect(track.InputBegan, function(i)
		if isPointer(i) then
			sliding, body.ScrollingEnabled = i, false
			slide(i.Position.X)
		end
	end)
	connect(UIS.InputChanged, function(i)
		if sliding and (i == sliding or i.UserInputType == Enum.UserInputType.MouseMovement) then slide(i.Position.X) end
	end)
	connect(UIS.InputEnded, function(i)
		if sliding and (i == sliding or i.UserInputType == Enum.UserInputType.MouseButton1) then
			sliding, body.ScrollingEnabled = nil, true
		end
	end)

	local function toggleRow(key, title, after)
		local b = card("TextButton", 32)
		label(b, title, 12, {Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -56, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left})
		local sw = make("Frame", b, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(32, 18)}, 9)
		local dot = make("Frame", sw, {Size = UDim2.fromOffset(14, 14), BackgroundColor3 = white}, 7)
		table.insert(refreshers, function()
			sw.BackgroundColor3 = cfg[key] and PURPLE or BTN
			dot.Position = UDim2.fromOffset(cfg[key] and 16 or 2, 2)
		end)
		press(b, function()
			cfg[key] = not cfg[key]
			if after then after() end
			paint()
		end)
	end

	local function buttonRow(names, onPick, isActive)
		local row = card("Frame", 30)
		row.BackgroundTransparency = 1
		for i, name in ipairs(names) do
			local b = make("TextButton", row, {Size = UDim2.new(1 / #names, -4, 1, 0),
				Position = UDim2.new((i - 1) / #names, 2, 0, 0), Text = tostring(name)}, 8)
			press(b, function() onPick(name) paint() end)
			table.insert(refreshers, function() b.BackgroundColor3 = isActive(name) and PURPLE or BTN end)
		end
	end

	local function stepper(key, low, high, step, format)
		local row = card("Frame", 32)
		local text = label(row, "", 12)
		for i, sign in ipairs({-1, 1}) do
			local b = make("TextButton", row, {Size = UDim2.fromOffset(32, 32), TextSize = 18,
				Position = UDim2.new(i - 1, -32 * (i - 1), 0, 0), Text = sign < 0 and "−" or "+",
				BackgroundColor3 = BTN})
			press(b, function()
				cfg[key] = math.clamp(cfg[key] + sign * step, low, high)
				paint()
			end)
		end
		table.insert(refreshers, function() text.Text = format(cfg[key]) end)
	end

	toggleRow("turbo", "⚡ Turbo Mode")
	buttonRow({10, 30, 100, 1000}, function(v)
		if v > NORMAL_MAX then cfg.turbo = true end
		cfg.cps = v
	end, function(v) return cfg.cps == v end)
	buttonRow(METHODS, function(v) toggleRun(false) cfg.method = v end, function(v) return cfg.method == v end)
	stepper("targets", 1, 5, 1, function(v) return "Tap Points: " .. v end)
	stepper("max", 0, 10000, 100, function(v) return v == 0 and "Click Limit: Off" or "Click Limit: " .. v end)
	stepper("minutes", 0, 120, 1, function(v) return v == 0 and "Auto Stop: Off" or "Auto Stop: " .. v .. " min" end)
	stepper("delay", 0, 10, 1, function(v) return "Start Delay: " .. v .. " s" end)
	toggleRow("double", "Double Click")
	toggleRow("marker", "Show Tap Points")

	local startBtn = make("TextButton", win, {Position = UDim2.new(0, 8, 1, -48), Size = UDim2.new(1, -16, 0, 40),
		BackgroundColor3 = Color3.new(1, 1, 1)}, 12)
	local startColor = gradient(startBtn, PURPLE, BLUE)
	local startText = label(startBtn, "", 15)

	local mini = make("TextButton", gui, {Position = UDim2.new(1, -80, 0.55, 0), Size = UDim2.fromOffset(58, 58),
		BackgroundColor3 = PURPLE, Visible = false, ZIndex = 3}, 29)
	stroke(mini)
	local openBtn = make("TextButton", gui, {Position = UDim2.new(0, 10, 0.6, 0), Size = UDim2.fromOffset(40, 40),
		Text = "AC", BackgroundColor3 = BTN, Visible = false}, 20)
	stroke(openBtn)

	local markers = {}
	for i = 1, 5 do
		local m = make("TextButton", gui, {Position = UDim2.new(0.5, 30 + (i - 1) * 46, 0.5, -20),
			Size = UDim2.fromOffset(40, 40), Text = tostring(i), TextSize = 16,
			BackgroundColor3 = PURPLE, BackgroundTransparency = 0.4, ZIndex = 4}, 20)
		stroke(m)
		draggable(m, m)
		markers[i] = m
	end

	-- Click engine
	local running, count, acc, index = false, 0, 0, 0
	local startAt, lastCount, lastTime = 0, 0, 0
	local held

	local function pointer(method, p, down)
		if method == "Touch" then
			VIM:SendTouchEvent(FINGER, down and 0 or 2, p.X, p.Y)
		else
			VIM:SendMouseButtonEvent(p.X, p.Y, 0, down, game, 0)
		end
	end
	local function release()
		local h = held
		held = nil
		if not h then return end
		pcall(function()
			if h.tool then h.tool:Deactivate() else pointer(h.method, h.pos, false) end
		end)
	end
	local function over(o, p)
		local a, s = o.AbsolutePosition, o.AbsoluteSize
		return o.Visible and p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
	end
	-- jump: make the character jump directly (only when on the ground)
	local lastJump = 0
	local function jump()
		local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		if not hum or hum.FloorMaterial == Enum.Material.Air or os.clock() - lastJump < 0.15 then
			return "air"
		end
		lastJump = os.clock()
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		return "ok"
	end
	local function onJumpButton(p)
		local pg = me:FindFirstChildOfClass("PlayerGui")
		local touch = pg and pg:FindFirstChild("TouchGui")
		local button = touch and touch:FindFirstChild("JumpButton", true)
		return button ~= nil and over(button, p)
	end

	local function down()
		if cfg.method == "Jump" then return jump() end
		if cfg.method == "Tool" then
			local tool = me.Character and me.Character:FindFirstChildOfClass("Tool")
			if not tool then return "notool" end
			held = {tool = tool}
			tool:Activate()
		else
			index = index % cfg.targets + 1
			local m = markers[index]
			local p = m.AbsolutePosition + m.AbsoluteSize / 2
			if over(win, p) or over(mini, p) or over(openBtn, p)
				or over(window, p) or over(icon, p) then return "hub" end
			if onJumpButton(p) then return jump() end -- target is on the Roblox jump button
			p += Vector2.new(0, GuiService:GetGuiInset().Y)
			held = {method = cfg.method, pos = p}
			pointer(cfg.method, p, true)
		end
		return "ok"
	end

	local function stop(message)
		running = false
		release()
		big.Text, status.Text = "0", message or "Stopped"
		paint()
	end
	function toggleRun(on)
		if on == nil then on = not running end
		if not on then
			if running then stop() end
			return
		end
		running, count, acc, index, lastCount = true, 0, 0, 0, 0
		startAt = os.clock() + cfg.delay
		lastTime = startAt
		status.Text = "Starting..."
		paint()
	end

	connect(RunService.Heartbeat, function(dt)
		if not running then return end
		local now = os.clock()
		if now < startAt then
			status.Text = "Starting in " .. math.ceil(startAt - now)
			return
		end
		acc += math.min(dt, 0.1) * cfg.cps * (cfg.double and 2 or 1)
		local n
		if cfg.turbo then
			-- turbo: press + release together, many clicks per frame
			n = math.floor(acc)
			acc -= n
			n = math.min(n, PER_FRAME)
		else
			-- normal: hold for one frame (most compatible with games)
			if held then release() return end
			n = acc >= 1 and 1 or 0
			acc = math.min(acc - n, 1)
		end
		local waiting = false
		for _ = 1, n do
			local ok, res = pcall(down)
			if not ok then stop("Method not supported, try another") return end
			if res == "hub" then stop("Move the tap points off the menu") return end
			if res == "notool" then waiting = true break end
			if res == "air" then continue end
			count += 1
			if cfg.turbo then release() end
			if cfg.max > 0 and count >= cfg.max then stop("Done: " .. count) return end
			if os.clock() - now > 0.006 then break end -- keep the game smooth
		end
		if cfg.minutes > 0 and now - startAt >= cfg.minutes * 60 then stop("Time is up: " .. count) return end
		if now - lastTime >= 0.5 then
			local real = math.floor((count - lastCount) / (now - lastTime) + 0.5)
			big.Text, mini.Text = tostring(real), "■\n" .. real
			status.Text = waiting and "Equip a tool first" or "Clicks: " .. count
			lastCount, lastTime = count, now
		end
	end)

	function paint()
		if not cfg.turbo then cfg.cps = math.min(cfg.cps, NORMAL_MAX) end
		for _, f in ipairs(refreshers) do f() end
		local frac = cfg.cps / (cfg.turbo and TURBO_MAX or NORMAL_MAX)
		fill.Size, knob.Position = UDim2.fromScale(frac, 1), UDim2.fromScale(frac, 0.5)
		speedText.Text = "Click Speed: " .. cfg.cps .. " CPS"
		for i, m in ipairs(markers) do
			m.Visible = win.Visible and cfg.marker and not running and cfg.method ~= "Tool" and cfg.method ~= "Jump" and i <= cfg.targets
		end
		startText.Text = running and "■  STOP" or "▶  START"
		startColor.Color = running and ColorSequence.new(RED, Color3.fromRGB(150, 40, 90))
			or ColorSequence.new(PURPLE, BLUE)
		mini.Text = running and "■" or "▶"
		mini.BackgroundColor3 = running and RED or PURPLE
	end

	local function resize()
		local h = gui.AbsoluteSize.Y
		win.Size = UDim2.fromOffset(250, math.clamp((h > 0 and h or 380) - 16, 220, 440))
	end
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), resize)
	resize()

	press(startBtn, function() toggleRun() end)
	press(minBtn, function()
		win.Visible, mini.Visible, openBtn.Visible = false, true, true
		paint()
	end)
	draggable(mini, mini, function() toggleRun() end) -- tap = start/stop, drag = move
	draggable(openBtn, openBtn, function()
		win.Visible, mini.Visible, openBtn.Visible = true, false, false
		paint()
	end)
	connect(UIS.InputBegan, function(i, used)
		if not used and i.KeyCode == Enum.KeyCode.F6 then toggleRun() end
	end)

	local closeClick = env.AntiLagHub
	env.AntiLagHub = function()
		running = false
		release()
		for _, c in ipairs(conns) do c:Disconnect() end
		gui:Destroy()
		closeClick()
	end
	press(closeBtn, function()
		toggleRun(false)
		win.Visible, mini.Visible, openBtn.Visible = false, false, false
		paint()
		ui.showHub(true)
	end)

	-- button inside the hub
	local hubBtn = cheatButton("Auto Clicker", 0, blue)
	ui.clicker = hubBtn
	press(hubBtn, function()
		win.Visible, mini.Visible, openBtn.Visible = true, false, false
		windowOpen = false
		window.Visible = false
		resize()
		place(win, win.Position.X.Offset, win.Position.Y.Offset)
		paint()
	end)
	table.insert(refreshers, function()
		hubBtn.Text = running and "Auto Clicker (running)" or "Auto Clicker"
		hubBtn.BackgroundColor3 = running and green or blue
	end)

	-- Save settings per game
	local FILE = "AutoClickPro_" .. game.PlaceId .. ".json"
	local canSave = writefile and readfile and isfile
	if canSave then
		pcall(function()
			if not isfile(FILE) then return end
			local d = HttpService:JSONDecode(readfile(FILE))
			for k, v in pairs(cfg) do
				if type(d[k]) == type(v) then cfg[k] = d[k] end
			end
			for i, p in ipairs(d.pos or {}) do
				if markers[i] and type(p) == "table" then markers[i].Position = UDim2.fromOffset(p[1], p[2]) end
			end
		end)
	end
	cfg.targets = math.clamp(math.floor(cfg.targets), 1, 5)
	cfg.cps = math.clamp(math.floor(cfg.cps), 1, TURBO_MAX)
	if not table.find(METHODS, cfg.method) then cfg.method = "Touch" end
	paint()

	if canSave then
		task.spawn(function()
			while gui.Parent do
				task.wait(3)
				local data = table.clone(cfg)
				data.pos = {}
				for i, m in ipairs(markers) do
					local p = m.Position
					data.pos[i] = p.X.Scale == 0 and {p.X.Offset, p.Y.Offset} or false
				end
				pcall(function() writefile(FILE, HttpService:JSONEncode(data)) end)
			end
		end)
	end
end)

-- Extras: notifications, friend alert, benchmark, whitelist,
-- FPS cap, auto preset, anti-AFK, auto rejoin, animation, close button
feature("Extras", function()
	local HttpService = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")
	local GuiService = game:GetService("GuiService")
	local purple = accent

	local function save()
		if writefile then
			pcall(function() writefile(EXTRA_FILE, HttpService:JSONEncode(extra)) end)
		end
	end

	-- Small notifications (bottom right)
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
	connect(Players.PlayerAdded, function(p) checkFriend(p, "Friend joined: ") end)
	task.spawn(function()
		for _, p in ipairs(Players:GetPlayers()) do checkFriend(p, "Friend is here: ") end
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

	local benchBtn = button("FPS Benchmark", 16, blue)
	ui.bench = benchBtn
	press(benchBtn, function()
		if testing or afk or busy then
			notify("Wait a moment or turn off AFK Power Saver")
			return
		end
		testing = true
		local old, summary = hub.preset(), nil
		if hub.usePreset("Default") then
			uncap()
			notify("Testing without boost (5s)")
			local before = measure()
			if alive and hub.usePreset("Low") then
				uncap()
				notify("Testing Max FPS (5s)")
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
		Size = UDim2.new(1, -34, 0, 30), Text = "Protected Effects", TextColor3 = white,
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
				b.Text = (on and "✓ " or "") .. name
				b.BackgroundColor3 = on and green or blue
			end
			paintRow()
			b.Activated:Connect(function()
				beep()
				setKeep(name, not extra.keep[name])
				paintRow()
			end)
		end
		if #names == 0 then notify("No effects found") end
	end

	local wlBtn = button("Protected Effects", 17, blue)
	ui.whitelist = wlBtn
	press(wlBtn, function()
		wl.Visible = not wl.Visible
		if wl.Visible then fillList() end
	end)

	-- FPS cap: Auto > 30 > 60 > 120
	local function capText()
		return "FPS Limit: " .. (extra.cap == 0 and "Auto" or tostring(extra.cap))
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
			notify("Executor does not support FPS limit")
			return
		end
		extra.cap = nextCap[extra.cap] or 0
		capBtn.Text = capText()
		applyCap()
		save()
	end)
	if extra.cap > 0 then applyCap() end

	-- Auto preset: Low after 10 seconds under 25 FPS
	toggle("Auto Optimize", "autoPreset", 19)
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
				if hub.usePreset("Low") then notify("Low FPS: switched to Max FPS") end
			end
		end
	end)

	toggle("Friend Notifications", "friend", 20)

	-- Anti-AFK
	toggle("Anti Idle Kick", "antiAfk", 21)
	connect(me.Idled, function()
		if not extra.antiAfk then return end
		pcall(function()
			local user = game:GetService("VirtualUser")
			user:CaptureController()
			user:ClickButton2(Vector2.new())
		end)
	end)

	-- Auto rejoin after a disconnect
	toggle("Auto Reconnect", "rejoin", 22)
	local rejoining = false
	pcall(function()
		connect(GuiService.ErrorMessageChanged, function(message)
			if not extra.rejoin or rejoining or message == "" then return end
			local ok, kind = pcall(function() return GuiService:GetErrorType().Name end)
			if ok and kind:find("Teleport") then return end
			rejoining = true
			notify("Disconnected: rejoining in 5 seconds")
			task.wait(5)
			if alive and extra.rejoin then
				pcall(function() TeleportService:Teleport(game.PlaceId, me) end)
			end
			rejoining = false
		end)
	end)

	-- Borders
	outline(icon, Color3.fromRGB(165, 180, 252))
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
	press(exitBtn, function() ui.showHub(false) end) -- tap ⚡ to open again

	notify("AntiLag Hub v9.0 ready")
end)

-- Memory Guard: remove new effects/textures before they pile up, and fix memory leaks
feature("MemoryGuard", function()
	local render
	pcall(function() render = settings().Rendering end)

	-- release objects the game already removed ("saved" used to keep holding them)
	local function prune()
		local list = {}
		for obj in pairs(saved) do table.insert(list, obj) end
		local t = os.clock()
		for _, obj in ipairs(list) do
			local props = saved[obj]
			if props and obj ~= render and not (props.Parent or obj):IsDescendantOf(game) then
				saved[obj] = nil
			end
			-- spread the work over frames, so it does not hitch every 5 seconds
			if os.clock() - t > 0.002 then
				task.wait()
				t = os.clock()
			end
		end
	end

	local on, base, removed = false, 0, 0
	local pending, links = {}, {}

	local function trim(v)
		if (isEffect(v) and not v:IsA("PostEffect"))
			or ((v:IsA("Decal") or v:IsA("SurfaceAppearance")) and not inUse(v)) then
			v:Destroy()
			removed += 1
		end
	end

	-- at most 1 ms per frame
	connect(RunService.Heartbeat, function()
		local t = os.clock()
		while #pending > 0 and os.clock() - t < 0.001 do
			pcall(trim, table.remove(pending))
		end
	end)

	ui.guard = item("TextButton", 32, "", red)
	setToggle(ui.guard, "Memory Shield", false)

	press(ui.guard, function()
		on = not on
		setToggle(ui.guard, "Memory Shield", on)
		for _, c in ipairs(links) do c:Disconnect() end
		links = {}
		table.clear(pending)
		if not on then return end

		base, removed = memory(), 0
		for _, root in ipairs({workspace, Lighting}) do
			local c = root.DescendantAdded:Connect(function(v)
				if isRawEffect(v) or v:IsA("Decal") or v:IsA("SurfaceAppearance") then
					table.insert(pending, v)
				end
			end)
			table.insert(links, c)
			table.insert(conns, c)
		end
		task.spawn(function()
			while busy and on do task.wait(0.2) end
			if on then
				run(function()
					each(trim)
					result.Text = "Memory Shield is on"
				end)
			end
		end)
	end)

	task.spawn(function()
		while alive do
			task.wait(5)
			if not afk then prune() end -- AFK hides players temporarily
			if on then
				setToggle(ui.guard, ("Memory Shield (%+d MB)"):format(memory() - base), true)
			end
		end
	end)
end)

-- X-Ray: see-through walls (your screen only)
feature("XRay", function()
	local on, link = false, nil

	local function isBody(v)
		local m = v:FindFirstAncestorOfClass("Model")
		return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
	end
	local function apply(v)
		if on and v:IsA("BasePart") and not v:IsA("Terrain") and not isBody(v) then
			v.LocalTransparencyModifier = 0.65
		end
	end
	local function off()
		on = false
		if link then link:Disconnect() link = nil end
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("BasePart") and not isBody(v) then v.LocalTransparencyModifier = 0 end
		end
	end

	ui.xray = item("TextButton", 32, "", red)
	setToggle(ui.xray, "X-Ray Vision", false)
	press(ui.xray, function()
		if on then
			off()
		else
			on = true
			link = workspace.DescendantAdded:Connect(function(v) task.defer(pcall, apply, v) end)
			table.insert(conns, link)
			task.spawn(each, apply)
		end
		setToggle(ui.xray, "X-Ray Vision", on)
	end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		if on then off() end
		previous()
	end
end)

-- Minimap + Monster Detector
feature("Minimap", function()
	local SIZE, ranges, pick = 150, {100, 250, 600}, 2
	local R = SIZE / 2
	local MODES, mode = {"Both", "Enemy", "Team"}, 1
	local MODE_NAMES = {Both = "All", Enemy = "Enemies", Team = "Allies"}
	local MATE, ENEMY = Color3.fromRGB(80, 170, 255), Color3.fromRGB(255, 82, 96)
	local FRIEND, CYAN = Color3.fromRGB(85, 255, 136), Color3.fromRGB(56, 189, 248)
	local MONSTER, NPC = Color3.fromRGB(255, 140, 40), Color3.fromRGB(255, 214, 74)

	local function words(list)
		local t = {}
		for w in list:gmatch("%S+") do t[w] = true end
		return t
	end
	-- if a monster is not detected, add its name here (lowercase)
	local MONSTER_WORDS = words([[monster enemy killer murderer ghost hantu zombie infected
		entity demon creature beast boss mob rush ambush seek seeker figure screech piggy
		granny rake slender jeff clown nightmare hunter a60 a120]])
	local WEAPON_WORDS = words("knife hammer bat axe machete chainsaw scythe cleaver")

	local function hit(name, list)
		name = name:gsub("(%l)(%u)", "%1 %2"):lower()
		for w in name:gmatch("%w+") do
			if list[w] or list[(w:gsub("%d+$", ""))] or list[(w:gsub("s$", ""))] then return true end
		end
		return false
	end

	local function round(o)
		o:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		return o
	end
	local function center(class, parent, w, h, props)
		local o = make(class, parent, props)
		o.AnchorPoint, o.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		o.Size = UDim2.fromOffset(w, h)
		return round(o)
	end
	local function ring(parent, color, thickness, alpha)
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.Transparency = color, thickness, alpha or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = parent
		return s
	end

	local map = make("TextButton", gui, {
		Position = UDim2.new(1, -SIZE - 12, 0, 36), Size = UDim2.fromOffset(SIZE, SIZE),
		Text = "", BackgroundColor3 = white, BackgroundTransparency = 0.12,
		AutoButtonColor = false, Visible = false,
	})
	round(map)
	local shade = Instance.new("UIGradient", map)
	shade.Color, shade.Rotation = ColorSequence.new(Color3.fromRGB(32, 36, 70), dark), 90
	local edge = Instance.new("UIGradient", ring(map, white, 2))
	edge.Color, edge.Rotation = ColorSequence.new(accent, CYAN), 45

	for _, d in ipairs({SIZE * 0.62, SIZE * 0.31}) do
		ring(center("Frame", map, d, d, {BackgroundTransparency = 1}), white, 1, 0.85)
	end
	for _, s in ipairs({{1, SIZE - 16}, {SIZE - 16, 1}}) do
		center("Frame", map, s[1], s[2], {BackgroundColor3 = white, BackgroundTransparency = 0.92})
	end
	for _, angle in ipairs({-35, 35}) do
		local len, rad = R - 8, math.rad(angle)
		local beam = center("Frame", map, 2, len, {BackgroundColor3 = CYAN, Rotation = angle})
		beam.Position = UDim2.new(0.5, math.sin(rad) * len / 2, 0.5, -math.cos(rad) * len / 2)
		local fade = Instance.new("UIGradient", beam)
		fade.Transparency, fade.Rotation = NumberSequence.new(1, 0.2), 90
	end

	local north = center("TextLabel", map, 15, 15, {
		Text = "N", TextColor3 = white, TextSize = 9, Font = Enum.Font.GothamBold,
		BackgroundColor3 = accent, ZIndex = 3,
	})
	local arrow = center("TextLabel", map, 20, 20, {
		Text = "▲", TextColor3 = white, TextSize = 16, Font = Enum.Font.GothamBold,
		BackgroundTransparency = 1, TextStrokeTransparency = 0.4, ZIndex = 4,
	})
	local info = center("TextLabel", map, 128, 18, {
		Text = "", TextColor3 = white, TextSize = 10, Font = Enum.Font.GothamBold,
		BackgroundColor3 = dark, ZIndex = 5,
	})
	info.Position = UDim2.fromScale(0.5, 1)
	ring(info, accent, 1, 0.3)

	-- list of nearest threats (bottom of screen)
	local alertBox = make("TextLabel", gui, {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -90),
		Size = UDim2.fromOffset(300, 25), BackgroundColor3 = dark,
		BackgroundTransparency = 0.2, TextColor3 = MONSTER, TextSize = 12,
		Font = Enum.Font.GothamBold, Text = "", Visible = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local function nextRange()
		pick = pick % #ranges + 1
		if ui.mapRange then ui.mapRange.Text = "Radar Range: " .. ranges[pick] .. " studs" end
	end
	draggable(map, map, nextRange) -- tap = change range

	local dots, friends = {}, {}
	-- returns: friend/team?, same team?
	local function side(p)
		if friends[p] == nil then
			friends[p] = false
			task.spawn(function()
				local ok, yes = pcall(function() return me:IsFriendsWith(p.UserId) end)
				friends[p] = ok and yes
			end)
		end
		local teams = not me.Neutral and not p.Neutral
		local mate = teams and p.TeamColor == me.TeamColor
		return mate or (not teams and friends[p] == true), mate
	end

	local scanOn, found, links, threats = false, {}, {}, {}

	-- a player who is the monster/killer: by team name or held weapon
	local function isKiller(p, friendly)
		if not scanOn or friendly then return false end
		if p.Team and hit(p.Team.Name, MONSTER_WORDS) then return true end
		local tool = p.Character and p.Character:FindFirstChildOfClass("Tool")
		return tool ~= nil and hit(tool.Name, WEAPON_WORDS)
	end

	local function partOf(m)
		return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
			or m:FindFirstChildWhichIsA("BasePart", true)
	end

	local function check(m)
		if not (scanOn and m:IsA("Model") and m:IsDescendantOf(workspace)) or found[m] then return end
		local a = m
		while a and a ~= workspace do
			if Players:GetPlayerFromCharacter(a) then return end
			a = a.Parent
		end
		local hum = m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildOfClass("AnimationController")
		local folder = m.Parent ~= workspace and m.Parent.Name or ""
		local named = hit(m.Name, MONSTER_WORDS) or (hum ~= nil and hit(folder, MONSTER_WORDS))
		if not (hum or named) then return end
		local part = partOf(m)
		if not part then return end
		-- without a Humanoid: only counted when it moves (skips props)
		found[m] = {named = named, still = not hum, start = part.Position}
	end

	local alerted = setmetatable({}, {__mode = "k"})
	task.spawn(function()
		while alive do
			local dt = task.wait(0.25)
			local list, mine = {}, rootOf(me)
			if scanOn and mine then
				for m, e in pairs(found) do
					local part = m:IsDescendantOf(workspace) and partOf(m)
					if not part or Players:GetPlayerFromCharacter(m) then
						found[m] = nil
					else
						local pos = part.Position
						e.still = e.still and (pos - e.start).Magnitude < 3
						local d = (pos - mine.Position).Magnitude
						if e.pos and d < 150 and ((e.pos - mine.Position).Magnitude - d) / dt > 6 then
							e.chase = os.clock() + 2
						end
						e.pos = pos
						local hum = m:FindFirstChildOfClass("Humanoid")
						if not e.still and not (hum and hum.Health <= 0 and hum.MaxHealth > 0) then
							local chase = (e.chase or 0) > os.clock()
							table.insert(list, {key = m, part = part, name = m.Name, d = d, chase = chase,
								kind = (e.named or chase) and "MONSTER" or "NPC"})
						end
					end
				end
				for _, p in ipairs(Players:GetPlayers()) do
					local root = p ~= me and rootOf(p)
					if root and isKiller(p, (side(p))) then
						table.insert(list, {key = p, kind = "KILLER",
							name = streaming and "Player" or p.DisplayName,
							d = (root.Position - mine.Position).Magnitude})
					end
				end
			end
			table.sort(list, function(a, b)
				local na, nb = a.kind == "NPC", b.kind == "NPC"
				if na ~= nb then return nb end
				return a.d < b.d
			end)
			threats = list
			local lines = {}
			for i, t in ipairs(list) do
				if t.kind ~= "NPC" and not alerted[t.key] then
					alerted[t.key] = true
					beep()
				end
				if i <= 3 then
					lines[i] = ("%s | %s | %d studs%s"):format(t.kind, t.name, math.floor(t.d),
						t.chase and " | CHASING" or "")
				end
			end
			alertBox.Visible = #lines > 0
			if #lines > 0 then
				alertBox.Text = table.concat(lines, "\n")
				alertBox.Size = UDim2.fromOffset(300, 10 + 15 * #lines)
				alertBox.TextColor3 = list[1].kind == "NPC" and NPC or MONSTER
			end
		end
	end)

	local function dot(p)
		if dots[p] then return dots[p] end
		local f = center("Frame", map, 8, 8, {ZIndex = 2})
		local face = round(make("ImageLabel", f, {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
		}))
		dots[p] = {frame = f, face = face, ring = ring(f, dark, 1.5)}
		return dots[p]
	end

	local marks = {}
	local heading, range = nil, ranges[pick]
	local function update(dt)
		local cam, mine = workspace.CurrentCamera, rootOf(me)
		if not (cam and mine) then return end
		local flat = cam.CFrame.LookVector * Vector3.new(1, 0, 1)
		if flat.Magnitude >= 0.01 then
			heading = heading and heading:Lerp(flat.Unit, math.min(1, dt * 18)) or flat.Unit
			if heading.Magnitude < 0.1 then heading = flat.Unit end
		end
		if not heading then return end
		local f = heading.Unit
		local function screen(o)
			return Vector2.new(o.Z * f.X - o.X * f.Z, -(o.X * f.X + o.Z * f.Z))
		end
		local smooth = math.min(1, dt * 14)
		range += (ranges[pick] - range) * smooth

		local n = screen(Vector3.new(0, 0, -1)) * (R - 1)
		north.Position = UDim2.new(0.5, n.X, 0.5, n.Y)
		local look = screen(mine.CFrame.LookVector)
		arrow.Rotation = math.deg(math.atan2(look.X, -look.Y))

		local nearby = 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= me then
				local d, root = dot(p), rootOf(p)
				local friendly, mate = side(p)
				local show = root ~= nil and (MODES[mode] == "Both" or (MODES[mode] == "Team") == friendly)
				d.frame.Visible = show
				if show then
					local v = screen(root.Position - mine.Position) / range * (R - 10)
					local far = v.Magnitude > R - 10
					if far then v = v.Unit * (R - 10) else nearby += 1 end
					d.pos = d.pos and d.pos:Lerp(v, smooth) or v

					local killer = isKiller(p, friendly)
					local color = mate and MATE or (friendly and FRIEND or (killer and MONSTER or ENEMY))
					local avatar = friendly and not far and not streaming
					if avatar and d.face.Image == "" then
						d.face.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48"):format(p.UserId)
					end
					d.face.Visible = avatar

					local size = avatar and 16 or (killer and 11) or (far and 6 or 8)
					d.frame.Size = UDim2.fromOffset(size, size)
					d.frame.Rotation = friendly and 0 or 45
					d.frame:FindFirstChildOfClass("UICorner").CornerRadius =
						friendly and UDim.new(1, 0) or UDim.new(0, 2)
					d.frame.BackgroundColor3 = color
					d.frame.BackgroundTransparency = far and 0.45 or 0
					d.ring.Color = avatar and color or dark
					d.frame.Position = UDim2.new(0.5, d.pos.X, 0.5, d.pos.Y)
				else
					d.pos = nil
				end
			end
		end

		-- monsters (!) and NPCs (yellow dot)
		local used = 0
		for _, t in ipairs(threats) do
			if t.part and t.part.Parent and used < 30 then
				used += 1
				local m = marks[used] or center("TextLabel", map, 12, 12, {
					TextColor3 = dark, TextSize = 10, Font = Enum.Font.GothamBlack, ZIndex = 3,
				})
				marks[used] = m
				local v = screen(t.part.Position - mine.Position) / range * (R - 10)
				local far = v.Magnitude > R - 10
				if far then v = v.Unit * (R - 10) end
				local big = t.kind ~= "NPC"
				local size = big and (far and 10 or 13) or (far and 5 or 7)
				m.Size = UDim2.fromOffset(size, size)
				m.Text = big and "!" or ""
				m.BackgroundColor3 = big and MONSTER or NPC
				m.Position = UDim2.new(0.5, v.X, 0.5, v.Y)
				m.Visible = true
			end
		end
		for i = used + 1, #marks do marks[i].Visible = false end
		info.Text = ("%d studs | %s %d"):format(ranges[pick], MODE_NAMES[MODES[mode]], nearby)
	end

	connect(Players.PlayerRemoving, function(p)
		if dots[p] then dots[p].frame:Destroy() dots[p] = nil end
		friends[p] = nil
	end)
	connect(RunService.RenderStepped, function(dt)
		if map.Visible then pcall(update, dt) end
	end)

	ui.minimap = item("TextButton", 32, "", red)
	setToggle(ui.minimap, "Radar Minimap", false)
	press(ui.minimap, function()
		map.Visible = not map.Visible
		setToggle(ui.minimap, "Radar Minimap", map.Visible)
	end)

	ui.mapRange = item("TextButton", 32, "Radar Range: " .. ranges[pick] .. " studs", blue)
	press(ui.mapRange, nextRange)

	ui.mapFilter = item("TextButton", 32, "Show: All", blue)
	hub.values.mapRange = {
		get = function() return pick end,
		set = function(v)
			if not ranges[v] then return end
			pick = v
			ui.mapRange.Text = "Radar Range: " .. ranges[pick] .. " studs"
		end,
	}
	hub.values.mapFilter = {
		get = function() return mode end,
		set = function(v)
			if not MODES[v] then return end
			mode = v
			ui.mapFilter.Text = "Show: " .. MODE_NAMES[MODES[mode]]
		end,
	}
	press(ui.mapFilter, function()
		mode = mode % #MODES + 1
		ui.mapFilter.Text = "Show: " .. MODE_NAMES[MODES[mode]]
	end)

	ui.monster = item("TextButton", 32, "", red)
	setToggle(ui.monster, "Threat Detector", false)
	press(ui.monster, function()
		scanOn = not scanOn
		setToggle(ui.monster, "Threat Detector", scanOn)
		for _, c in ipairs(links) do c:Disconnect() end
		links, found, threats = {}, {}, {}
		if not scanOn then return end
		local c = workspace.DescendantAdded:Connect(function(v)
			if v:IsA("Model") then
				task.delay(0.2, check, v)
			elseif v:IsA("Humanoid") then
				task.delay(0.2, check, v.Parent)
			end
		end)
		links[1] = c
		table.insert(conns, c)
		task.spawn(each, function(v)
			if v:IsA("Model") then check(v) end
		end)
	end)
end)

-- Emote FE (others can see): Roblox emotes + emotes on your avatar
feature("Emote", function()
	-- {label, name in the Animate script, R15 ID, R6 ID, looped}
	local DEFAULTS = {
		{"Wave", "wave", 507770239, 128777973},
		{"Point", "point", 507770453, 128853357},
		{"Cheer", "cheer", 507770677, 129423030},
		{"Laugh", "laugh", 507770818, 129423131},
		{"Dance 1", "dance", 507771019, 182435998, true},
		{"Dance 2", "dance2", 507776043, 182436842, true},
		{"Dance 3", "dance3", 507777268, 182436935, true},
	}
	local cache, cacheFor, track = {}, nil, nil

	local function body()
		local char = me.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		return char, hum, hum and hum:FindFirstChildOfClass("Animator")
	end
	local function stopEmote()
		if track then pcall(function() track:Stop(0.15) end) track = nil end
	end

	local function playDefault(e)
		local char, hum, animator = body()
		if not animator then return end
		stopEmote()
		local id = "rbxassetid://" .. (hum.RigType == Enum.HumanoidRigType.R6 and e[4] or e[3])
		local animate = char:FindFirstChild("Animate")
		local folder = animate and animate:FindFirstChild(e[2])
		local own = folder and folder:FindFirstChildOfClass("Animation")
		if own then id = own.AnimationId end
		if cacheFor ~= animator then cache, cacheFor = {}, animator end
		if not cache[id] then
			local a = Instance.new("Animation")
			a.AnimationId = id
			cache[id] = animator:LoadAnimation(a)
		end
		track = cache[id]
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = e[5] == true
		track:Play(0.15)
	end

	local function equipped()
		local _, hum = body()
		local names = {}
		if hum then
			pcall(function()
				local desc = hum:FindFirstChildOfClass("HumanoidDescription") or hum:GetAppliedDescription()
				for name in pairs(desc:GetEmotes()) do table.insert(names, name) end
			end)
		end
		table.sort(names)
		return names
	end

	local function playEquipped(name)
		local _, hum, animator = body()
		if not animator then return end
		stopEmote()
		local got
		local c = animator.AnimationPlayed:Connect(function(t) got = t end)
		local ok, done = pcall(function() return hum:PlayEmote(name) end)
		task.wait()
		c:Disconnect()
		if ok and done then
			track = got
		else
			result.Text = "Cannot play this emote (stand still first)"
		end
	end

	connect(RunService.Heartbeat, function()
		if not track then return end
		local _, hum = body()
		if not hum or hum.MoveDirection.Magnitude > 0 or hum.Jump then stopEmote() end
	end)

	local win = make("Frame", gui, {
		Position = UDim2.new(0.5, -90, 0.5, -115), Size = UDim2.fromOffset(180, 230),
		BackgroundColor3 = dark, Visible = false,
	})
	outline(win)
	local head = make("TextButton", win, {
		Size = UDim2.new(1, -34, 0, 30), Text = "Emotes", TextColor3 = white, TextSize = 13,
		Font = Enum.Font.GothamBold, AutoButtonColor = false, BackgroundColor3 = accent,
	})
	local shut = make("TextButton", win, {
		Position = UDim2.new(1, -30, 0, 0), Size = UDim2.fromOffset(30, 30), Text = "X",
		TextColor3 = white, TextSize = 13, Font = Enum.Font.GothamBold, BackgroundColor3 = red,
	})
	local list = make("ScrollingFrame", win, {
		Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34),
		BackgroundTransparency = 1, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5,
	})
	make("UIListLayout", list, {Padding = UDim.new(0, 4),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder})
	draggable(head, win)
	press(shut, function() win.Visible = false end)

	local function row(text, position, color, fn)
		local b = make("TextButton", list, {
			Size = UDim2.new(1, -16, 0, 30), LayoutOrder = position, Text = text,
			TextColor3 = white, TextSize = 12, Font = Enum.Font.GothamMedium,
			BackgroundColor3 = color,
		})
		b.Activated:Connect(function() beep() fn() end)
	end
	local function fill()
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		row("Stop", 1, red, stopEmote)
		for i, e in ipairs(DEFAULTS) do
			row(e[1], i + 1, blue, function() playDefault(e) end)
		end
		for i, name in ipairs(equipped()) do
			row("★ " .. name, 20 + i, blue, function() playEquipped(name) end)
		end
	end

	ui.emote = item("TextButton", 32, "Emotes", blue)
	press(ui.emote, function()
		win.Visible = not win.Visible
		if win.Visible then fill() end
	end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		stopEmote()
		previous()
	end
end)

-- Gaze Emotes: catalog browser with slides, saving, favourites and playback
feature("GazeEmote", function()
	local HttpService = game:GetService("HttpService")
	local Editor = game:GetService("AvatarEditorService")
	local CARD = Color3.fromRGB(27, 30, 44)
	local FIELD = Color3.fromRGB(36, 41, 60)
	local GOLD = Color3.fromRGB(255, 204, 77)
	local Z = 20
	local FILE = "GazeEmotes_Saved.json"

	local cfg = {
		speed = 1, weight = 1, fadeIn = 0.1, fadeOut = 0.1, timePos = 0,
		looped = true, stopMove = true, stopOthers = true, highPrio = true,
	}
	local list, track, lastPos, resolveCache = {}, nil, nil, {}

	local function mkz(class, parent, props, z)
		local o = make(class, parent, props or {})
		if o:IsA("GuiObject") then o.ZIndex = z or (Z + 1) end
		return o
	end

	local function save()
		if not writefile then return end
		pcall(function() writefile(FILE, HttpService:JSONEncode(list)) end)
	end

	local function load()
		local ok, data = pcall(function()
			if readfile and isfile and isfile(FILE) then return HttpService:JSONDecode(readfile(FILE)) end
		end)
		if not (ok and type(data) == "table") then return end
		for i, e in ipairs(data) do
			if type(e) == "table" and e.Id then
				table.insert(list, {
					Id = e.Id, AssetId = e.AssetId or e.Id, Name = e.Name or ("Emote " .. i),
					AnimationId = e.AnimationId or ("rbxassetid://" .. tostring(e.Id)),
					Favorite = e.Favorite == true, Price = tonumber(e.Price) or 0, Idx = i,
				})
			end
		end
	end
	load()

	local function stop()
		if track then pcall(function() track:Stop(cfg.fadeOut) end) track = nil end
	end

	-- turn any asset id into the animation inside it
	local function resolve(id)
		local n = tonumber(id)
		if not n then return nil end
		if resolveCache[n] then return resolveCache[n] end
		local found
		pcall(function()
			local d = Instance.new("HumanoidDescription")
			d.WalkAnimation, d.RunAnimation, d.JumpAnimation = n, n, n
			d.FallAnimation, d.ClimbAnimation, d.SwimAnimation = n, n, n
			local model = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
			local an = model:FindFirstChild("Animate")
			if an then
				for _, folder in ipairs(an:GetChildren()) do
					if folder:IsA("Folder") and folder.Name:lower() ~= "idle" then
						for _, c in ipairs(folder:GetChildren()) do
							if c:IsA("Animation") and c.AnimationId ~= "" then
								found = tonumber(c.AnimationId:match("%d+"))
								if found then break end
							end
						end
					end
					if found then break end
				end
			end
			model:Destroy()
		end)
		if not found then
			pcall(function()
				local ob = game:GetObjects("rbxassetid://" .. n)
				if ob and ob[1] then
					local function walk(c)
						if found then return end
						if c:IsA("Animation") and c.AnimationId ~= "" then
							found = tonumber(c.AnimationId:match("%d+"))
							if found then return end
						end
						for _, ch in ipairs(c:GetChildren()) do walk(ch) end
					end
					walk(ob[1])
				end
			end)
		end
		if found then resolveCache[n] = found end
		return found
	end

	local function play(id)
		local char = me.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local aId = resolve(id)
		if not aId then result.Text = "Gaze Emotes: could not load that emote" return end
		stop()
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://" .. aId
		local tr = hum:LoadAnimation(anim)
		local prio = cfg.highPrio and Enum.AnimationPriority.Action4 or Enum.AnimationPriority.Action
		tr.Priority = prio
		local animator = hum:FindFirstChildOfClass("Animator")
		if cfg.stopOthers and animator then
			for _, other in ipairs(animator:GetPlayingAnimationTracks()) do
				if other.Priority ~= prio then pcall(function() other:Stop() end) end
			end
		end
		tr:Play(cfg.fadeIn, cfg.weight <= 0 and 0.001 or cfg.weight, cfg.speed)
		tr.Looped = cfg.looped
		tr.TimePosition = math.clamp(cfg.timePos, 0, 1) * (tr.Length or 1)
		track, lastPos = tr, nil
		result.Text = "Gaze Emotes: playing"
	end

	-- stop when you move or jump
	connect(RunService.RenderStepped, function()
		if not track then return end
		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (root and hum) then return end
		if cfg.stopMove and lastPos and (root.Position - lastPos).Magnitude > 0.15 then
			stop()
			return
		end
		if hum:GetState() == Enum.HumanoidStateType.Jumping then stop() return end
		lastPos = root.Position
	end)

	-- window
	local win = mkz("Frame", gui, {
		Position = UDim2.new(0.5, -190, 0.5, -210), Size = UDim2.fromOffset(380, 420),
		BackgroundColor3 = dark, BackgroundTransparency = 0.03, Visible = false, Active = true,
	}, Z)
	outline(win, accent)
	local head = mkz("TextButton", win, {
		Size = UDim2.new(1, -68, 0, 32), Text = "Gaze Emotes", TextColor3 = white,
		TextSize = 13, Font = Enum.Font.GothamBold, BackgroundColor3 = accent, AutoButtonColor = false,
	}, Z + 1)
	draggable(head, win)
	local stopBtn = mkz("TextButton", win, {
		Position = UDim2.new(1, -64, 0, 0), Size = UDim2.fromOffset(32, 32), Text = "■",
		TextColor3 = white, TextSize = 12, Font = Enum.Font.GothamBold, BackgroundColor3 = FIELD,
	}, Z + 1)
	press(stopBtn, function() stop() end)
	local shut = mkz("TextButton", win, {
		Position = UDim2.new(1, -32, 0, 0), Size = UDim2.fromOffset(32, 32), Text = "X",
		TextColor3 = white, TextSize = 12, Font = Enum.Font.GothamBold, BackgroundColor3 = red,
	}, Z + 1)
	press(shut, function() win.Visible = false end)

	local function tabBtn(text, x)
		return mkz("TextButton", win, {
			Position = UDim2.new(x, 2, 0, 36), Size = UDim2.new(1 / 3, -4, 0, 26),
			Text = text, TextColor3 = white, TextSize = 11, Font = Enum.Font.GothamBold,
			BackgroundColor3 = FIELD,
		}, Z + 1)
	end
	local tabC, tabS, tabT = tabBtn("Catalog", 0), tabBtn("Saved", 1 / 3), tabBtn("Settings", 2 / 3)

	local function newPage()
		return mkz("Frame", win, {
			Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 1, -100),
			BackgroundTransparency = 1, Visible = false,
		}, Z + 1)
	end
	local catPage, savePage = newPage(), newPage()
	local setPage = mkz("ScrollingFrame", win, {
		Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 1, -100),
		BackgroundTransparency = 1, Visible = false, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
		ScrollBarImageColor3 = accent,
	}, Z + 1)
	make("UIListLayout", setPage, {Padding = UDim.new(0, 6),
		HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder})
	make("UIPadding", setPage, {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8)})

	local function makeGrid(parent, y, h)
		local sf = mkz("ScrollingFrame", parent, {
			Position = UDim2.fromOffset(6, y), Size = UDim2.new(1, -12, 0, h),
			BackgroundTransparency = 1, CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
			ScrollBarImageColor3 = accent,
		}, Z + 2)
		make("UIGridLayout", sf, {CellSize = UDim2.fromOffset(112, 126),
			CellPadding = UDim2.fromOffset(6, 6),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder})
		return sf
	end

	local function makeFooter(parent, prevText, nextText)
		local prev = mkz("TextButton", parent, {
			Position = UDim2.new(0, 6, 1, -26), Size = UDim2.fromOffset(64, 24),
			Text = prevText, TextSize = 11, Font = Enum.Font.GothamBold,
			BackgroundColor3 = FIELD, TextColor3 = white,
		}, Z + 2)
		local nextB = mkz("TextButton", parent, {
			Position = UDim2.new(1, -70, 1, -26), Size = UDim2.fromOffset(64, 24),
			Text = nextText, TextSize = 11, Font = Enum.Font.GothamBold,
			BackgroundColor3 = FIELD, TextColor3 = white,
		}, Z + 2)
		local box = mkz("TextBox", parent, {
			Position = UDim2.new(0, 74, 1, -26), Size = UDim2.new(1, -148, 0, 24),
			BackgroundTransparency = 1, Text = "1 / 1", TextColor3 = muted, TextSize = 11,
			Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Center,
		}, Z + 2)
		return prev, nextB, box
	end

	local function makeEmpty(parent)
		return mkz("TextLabel", parent, {
			Position = UDim2.new(0, 10, 0.35, 0), Size = UDim2.new(1, -20, 0, 40),
			BackgroundTransparency = 1, Text = "", TextColor3 = muted, TextSize = 12,
			TextWrapped = true, Visible = false,
		}, Z + 2)
	end

	local renderSaved -- filled in further down

	-- one card
	local function card(it, saved)
		local id = tonumber(it.AssetId or it.Id) or 0
		local cd = mkz("Frame", nil, {
			Size = UDim2.fromOffset(112, 126), BackgroundColor3 = CARD,
		}, Z + 2)
		mkz("ImageLabel", cd, {
			Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(104, 52),
			BackgroundColor3 = FIELD, BackgroundTransparency = 0.3, ScaleType = Enum.ScaleType.Fit,
			Image = "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150",
		}, Z + 3)
		mkz("TextLabel", cd, {
			Position = UDim2.fromOffset(4, 58), Size = UDim2.fromOffset(104, 24),
			BackgroundTransparency = 1, Text = it.Name or "Unknown", TextColor3 = white,
			TextSize = 10, Font = Enum.Font.GothamMedium, TextWrapped = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, Z + 3)
		local copy = mkz("TextButton", cd, {
			Position = UDim2.new(1, -24, 0, 8), Size = UDim2.fromOffset(18, 18),
			Text = "🔗", TextSize = 10, TextColor3 = white, BackgroundColor3 = dark,
		}, Z + 4)
		press(copy, function()
			local text = saved and tostring(it.AnimationId or id):gsub("rbxassetid://", "")
				or ("https://www.roblox.com/catalog/" .. id)
			if setclipboard then pcall(setclipboard, text) end
			copy.Text = "✅"
			task.delay(0.7, function() if copy.Parent then copy.Text = "🔗" end end)
		end)
		local playB = mkz("TextButton", cd, {
			Position = UDim2.fromOffset(4, 86), Size = UDim2.fromOffset(104, 18),
			Text = "Play", TextSize = 11, Font = Enum.Font.GothamBold,
			BackgroundColor3 = accent, TextColor3 = white,
		}, Z + 3)
		press(playB, function() play(it.Id) end)
		local last = mkz("TextButton", cd, {
			Position = UDim2.fromOffset(4, 106), Size = UDim2.fromOffset(104, 18),
			Text = saved and "Remove" or "Save", TextSize = 11, Font = Enum.Font.GothamBold,
			BackgroundColor3 = saved and red or FIELD, TextColor3 = white,
		}, Z + 3)
		if saved then
			local fav = mkz("TextButton", cd, {
				Position = UDim2.fromOffset(6, 8), Size = UDim2.fromOffset(18, 18),
				Text = it.Favorite and "★" or "☆", TextSize = 12,
				TextColor3 = it.Favorite and GOLD or white,
				BackgroundColor3 = dark, BackgroundTransparency = 0.2,
			}, Z + 4)
			press(fav, function()
				it.Favorite = not it.Favorite
				fav.Text = it.Favorite and "★" or "☆"
				fav.TextColor3 = it.Favorite and GOLD or white
				save()
				if renderSaved then renderSaved() end
			end)
			press(last, function()
				for i, e in ipairs(list) do
					if e.Id == it.Id then
						table.remove(list, i)
						save()
						break
					end
				end
				if renderSaved then renderSaved() end
			end)
		else
			press(last, function()
				for _, e in ipairs(list) do
					if e.Id == it.Id then
						last.Text = "Saved"
						task.delay(0.8, function() if last.Parent then last.Text = "Save" end end)
						return
					end
				end
				last.Text = "..."
				task.spawn(function()
					local resolved = resolve(it.Id)
					table.insert(list, {
						Id = it.Id, AssetId = it.AssetId or it.Id, Name = it.Name or "Emote",
						AnimationId = "rbxassetid://" .. tostring(resolved or it.Id),
						Favorite = false, Price = tonumber(it.Price) or 0, Idx = #list + 1,
					})
					save()
					if last.Parent then last.Text = "Saved" end
					task.delay(0.8, function() if last.Parent then last.Text = "Save" end end)
				end)
			end)
		end
		return cd
	end

	--================ catalog ================--
	local SORTS = {
		{Enum.CatalogSortType.Relevance, "Relevance"},
		{Enum.CatalogSortType.PriceHighToLow, "Price H-L"},
		{Enum.CatalogSortType.PriceLowToHigh, "Price L-H"},
		{Enum.CatalogSortType.MostFavorited, "Favourites"},
		{Enum.CatalogSortType.RecentlyCreated, "Newest"},
		{Enum.CatalogSortType.Bestselling, "Bestselling"},
	}
	local query, sortIdx, pageIdx = "", 1, 1
	local pageObj, renderGen = nil, 0

	local catSearch = mkz("TextBox", catPage, {
		Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -142, 0, 28),
		BackgroundColor3 = FIELD, Text = "", PlaceholderText = "Search emotes...",
		PlaceholderColor3 = muted, TextColor3 = white, TextSize = 12,
		Font = Enum.Font.Gotham, ClearTextOnFocus = false,
	}, Z + 2)
	local sortBtn = mkz("TextButton", catPage, {
		Position = UDim2.new(1, -130, 0, 0), Size = UDim2.fromOffset(86, 28),
		Text = "Sort: " .. SORTS[sortIdx][2], TextSize = 11, Font = Enum.Font.GothamBold,
		BackgroundColor3 = FIELD, TextColor3 = white,
	}, Z + 2)
	local goBtn = mkz("TextButton", catPage, {
		Position = UDim2.new(1, -38, 0, 0), Size = UDim2.fromOffset(30, 28),
		Text = "↻", TextSize = 15, Font = Enum.Font.GothamBold,
		BackgroundColor3 = FIELD, TextColor3 = white,
	}, Z + 2)
	local catGrid = makeGrid(catPage, 32, 262)
	local catEmpty = makeEmpty(catPage)
	catEmpty.Text = "No emotes found. Try another search."
	local catPrev, catNext, catBox = makeFooter(catPage, "‹ Prev", "Next ›")
	local catErr = mkz("TextLabel", catPage, {
		Position = UDim2.new(0.2, 0, 1, -52), Size = UDim2.new(0.6, 0, 0, 20),
		BackgroundColor3 = red, BackgroundTransparency = 0.1, Text = "", TextSize = 11,
		TextColor3 = white, Visible = false,
	}, Z + 3)

	local function pageError(text)
		catErr.Text = text
		catErr.Visible = true
		task.delay(2, function() if catErr.Parent then catErr.Visible = false end end)
		catBox.Text = pageIdx .. " / page"
	end

	local function newSearch()
		local sp = CatalogSearchParams.new()
		sp.SearchKeyword = query
		sp.CategoryFilter = Enum.CatalogCategoryFilter.None
		sp.SalesTypeFilter = Enum.SalesTypeFilter.All
		sp.AssetTypes = {Enum.AvatarAssetType.EmoteAnimation}
		sp.IncludeOffSale = true
		sp.SortType = SORTS[sortIdx][1]
		sp.Limit = 10
		local ok, res = pcall(function() return Editor:SearchCatalog(sp) end)
		return ok and res or nil
	end

	local function fetchTo(n)
		local first = newSearch()
		if not first then return nil end
		if n <= 1 then return first end
		for _ = 2, n do
			if first.IsFinished then break end
			if not pcall(function() first:AdvanceToNextPageAsync() end) then break end
		end
		return first
	end

	local function renderCatalog()
		renderGen += 1
		local gen = renderGen
		catBox.Text = "Loading..."
		for _, c in ipairs(catGrid:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end
		catGrid.CanvasPosition = Vector2.new()
		local ok, items = pcall(function() return pageObj:GetCurrentPage() end)
		if not ok then pageError("Fetch failed") return end
		if gen ~= renderGen then return end
		if items and #items > 0 then
			catEmpty.Visible = false
			for _, it in ipairs(items) do
				if gen ~= renderGen then break end
				card(it, false).Parent = catGrid
			end
		else
			catEmpty.Visible = true
		end
		catBox.Text = pageIdx .. " / page"
		catPrev.Visible = pageIdx > 1
		catNext.Visible = not pageObj.IsFinished
	end

	local function go(n)
		pageIdx = math.max(1, math.floor(n))
		local obj = fetchTo(pageIdx)
		if not obj then pageError("Fetch failed") return end
		pageObj = obj
		renderCatalog()
	end

	local function startSearch()
		query = catSearch.Text or ""
		pageIdx = 1
		pageObj = nil
		catBox.Text = "Loading..."
		local obj = newSearch()
		if not obj then pageError("Catalog unavailable") return end
		pageObj = obj
		renderCatalog()
	end

	press(sortBtn, function()
		sortIdx = sortIdx % #SORTS + 1
		sortBtn.Text = "Sort: " .. SORTS[sortIdx][2]
		startSearch()
	end)
	press(goBtn, function() startSearch() end)
	connect(catSearch.FocusLost, function() startSearch() end)
	press(catPrev, function() if pageIdx > 1 then go(pageIdx - 1) end end)
	press(catNext, function() if pageObj and not pageObj.IsFinished then go(pageIdx + 1) end end)
	connect(catBox.FocusLost, function()
		local n = tonumber(catBox.Text:match("%d+"))
		if not n or n < 1 then pageError("Invalid page") return end
		go(n)
	end)
	connect(UIS.InputBegan, function(i, used)
		if used or not win.Visible then return end
		if UIS:GetFocusedTextBox() then return end
		if i.KeyCode == Enum.KeyCode.Right then
			if pageObj and not pageObj.IsFinished then go(pageIdx + 1) end
		elseif i.KeyCode == Enum.KeyCode.Left then
			if pageIdx > 1 then go(pageIdx - 1) end
		end
	end)

	--================ saved ================--
	local addId = mkz("TextBox", savePage, {
		Position = UDim2.fromOffset(8, 0), Size = UDim2.fromOffset(88, 26),
		BackgroundColor3 = FIELD, Text = "", PlaceholderText = "Animation ID",
		PlaceholderColor3 = muted, TextColor3 = white, TextSize = 11, Font = Enum.Font.Gotham,
		ClearTextOnFocus = false,
	}, Z + 2)
	local addName = mkz("TextBox", savePage, {
		Position = UDim2.fromOffset(100, 0), Size = UDim2.new(1, -146, 0, 26),
		BackgroundColor3 = FIELD, Text = "", PlaceholderText = "Name (optional)",
		PlaceholderColor3 = muted, TextColor3 = white, TextSize = 11, Font = Enum.Font.Gotham,
		ClearTextOnFocus = false,
	}, Z + 2)
	local addBtn = mkz("TextButton", savePage, {
		Position = UDim2.new(1, -42, 0, 0), Size = UDim2.fromOffset(34, 26),
		Text = "+", TextSize = 16, Font = Enum.Font.GothamBold,
		BackgroundColor3 = accent, TextColor3 = white,
	}, Z + 2)
	local saveSearch = mkz("TextBox", savePage, {
		Position = UDim2.fromOffset(8, 30), Size = UDim2.new(1, -192, 0, 28),
		BackgroundColor3 = FIELD, Text = "", PlaceholderText = "Search saved...",
		PlaceholderColor3 = muted, TextColor3 = white, TextSize = 12,
		Font = Enum.Font.Gotham, ClearTextOnFocus = false,
	}, Z + 2)
	local SAVED_SORTS = {"Newest", "Oldest", "A-Z", "Z-A", "Price H-L", "Price L-H"}
	local sSort = 1
	local saveSort = mkz("TextButton", savePage, {
		Position = UDim2.new(1, -180, 0, 30), Size = UDim2.fromOffset(84, 28),
		Text = "Sort: " .. SAVED_SORTS[sSort], TextSize = 11, Font = Enum.Font.GothamBold,
		BackgroundColor3 = FIELD, TextColor3 = white,
	}, Z + 2)
	local FILTERS = {"All", "Favourites", "Free", "Priced"}
	local filterIdx = 1
	local filterBtn = mkz("TextButton", savePage, {
		Position = UDim2.new(1, -92, 0, 30), Size = UDim2.fromOffset(84, 28),
		Text = "Filter: All", TextSize = 11, Font = Enum.Font.GothamBold,
		BackgroundColor3 = FIELD, TextColor3 = white,
	}, Z + 2)
	local saveGrid = makeGrid(savePage, 62, 232)
	local saveEmpty = makeEmpty(savePage)
	saveEmpty.Text = "No saved emotes yet. Save one from the catalog."
	local savePrev, saveNext, saveBox = makeFooter(savePage, "‹ Prev", "Next ›")
	local savePage_, saveMax, saveGen = 1, 1, 0

	renderSaved = function()
		saveGen += 1
		local gen = saveGen
		for _, c in ipairs(saveGrid:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end
		local q = (saveSearch.Text or ""):lower()
		local mode = FILTERS[filterIdx]
		local shown = {}
		for _, it in ipairs(list) do
			if q == "" or (it.Name or ""):lower():find(q, 1, true) then
				local pass = true
				if mode == "Favourites" and not it.Favorite then pass = false end
				if mode == "Free" and (tonumber(it.Price) or 0) > 0 then pass = false end
				if mode == "Priced" and (tonumber(it.Price) or 0) <= 0 then pass = false end
				if pass then table.insert(shown, it) end
			end
		end
		table.sort(shown, function(a, b)
			if a.Favorite ~= b.Favorite then return a.Favorite end
			if sSort == 1 then return (a.Idx or 0) > (b.Idx or 0) end
			if sSort == 2 then return (a.Idx or 0) < (b.Idx or 0) end
			if sSort == 3 then return (a.Name or ""):lower() < (b.Name or ""):lower() end
			if sSort == 4 then return (a.Name or ""):lower() > (b.Name or ""):lower() end
			if sSort == 5 then return (tonumber(a.Price) or 0) > (tonumber(b.Price) or 0) end
			return (tonumber(a.Price) or 0) < (tonumber(b.Price) or 0)
		end)
		saveMax = math.max(1, math.ceil(#shown / 6))
		if savePage_ > saveMax then savePage_ = saveMax end
		saveBox.Text = savePage_ .. " / " .. saveMax
		savePrev.Visible, saveNext.Visible = savePage_ > 1, savePage_ < saveMax
		local from = (savePage_ - 1) * 6 + 1
		local to = math.min(from + 5, #shown)
		if #shown == 0 then
			saveEmpty.Visible = true
		else
			saveEmpty.Visible = false
			for i = from, to do
				if gen ~= saveGen then break end
				card(shown[i], true).Parent = saveGrid
			end
		end
	end

	press(addBtn, function()
		local id = tonumber(addId.Text)
		if not id then
			addId.Text = ""
			addId.PlaceholderText = "Invalid ID"
			return
		end
		for _, e in ipairs(list) do
			if e.Id == id then
				addBtn.Text = "!"
				task.delay(0.8, function() if addBtn.Parent then addBtn.Text = "+" end end)
				return
			end
		end
		local nm = addName.Text
		if nm == "" then nm = "Custom " .. id end
		addBtn.Text = "..."
		task.spawn(function()
			local resolved = resolve(id)
			table.insert(list, {
				Id = id, AssetId = id, Name = nm,
				AnimationId = "rbxassetid://" .. tostring(resolved or id),
				Favorite = false, Price = 0, Idx = #list + 1,
			})
			save()
			addId.Text, addName.Text = "", ""
			if addBtn.Parent then addBtn.Text = "+" end
			renderSaved()
		end)
	end)
	press(saveSort, function()
		sSort = sSort % #SAVED_SORTS + 1
		saveSort.Text = "Sort: " .. SAVED_SORTS[sSort]
		savePage_ = 1
		renderSaved()
	end)
	press(filterBtn, function()
		filterIdx = filterIdx % #FILTERS + 1
		filterBtn.Text = "Filter: " .. FILTERS[filterIdx]
		savePage_ = 1
		renderSaved()
	end)
	connect(saveSearch:GetPropertyChangedSignal("Text"), function()
		savePage_ = 1
		renderSaved()
	end)
	press(savePrev, function()
		if savePage_ > 1 then savePage_ = savePage_ - 1 renderSaved() end
	end)
	press(saveNext, function()
		if savePage_ < saveMax then savePage_ = savePage_ + 1 renderSaved() end
	end)
	connect(saveBox.FocusLost, function()
		local n = tonumber(saveBox.Text:match("%d+"))
		if n then
			savePage_ = math.clamp(n, 1, saveMax)
			renderSaved()
		else
			saveBox.Text = savePage_ .. " / " .. saveMax
		end
	end)

	--================ settings ================--
	local function slider(label, key, min, max)
		local row = mkz("Frame", setPage, {
			Size = UDim2.new(1, -16, 0, 40), BackgroundColor3 = CARD,
		}, Z + 2)
		mkz("TextLabel", row, {
			Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -80, 0, 16),
			BackgroundTransparency = 1, Text = label, TextColor3 = white, TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, Z + 3)
		local box = mkz("TextBox", row, {
			Position = UDim2.new(1, -60, 0, 4), Size = UDim2.fromOffset(52, 18),
			BackgroundColor3 = FIELD, TextColor3 = white, TextSize = 11, Text = "",
			Font = Enum.Font.Gotham,
		}, Z + 3)
		local hit = mkz("Frame", row, {
			Position = UDim2.fromOffset(8, 26), Size = UDim2.new(1, -16, 0, 10),
			BackgroundTransparency = 1, Active = true,
		}, Z + 3)
		local rail = mkz("Frame", hit, {
			Position = UDim2.new(0, 0, 0.5, -2), Size = UDim2.new(1, 0, 0, 4),
			BackgroundColor3 = FIELD,
		}, Z + 3)
		local fill = mkz("Frame", rail, {
			Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = accent,
		}, Z + 4)
		local knob = mkz("Frame", rail, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(10, 10), BackgroundColor3 = white,
		}, Z + 4)
		local function paint()
			local alpha = (cfg[key] - min) / (max - min)
			box.Text = string.format("%.2f", cfg[key])
			fill.Size = UDim2.new(alpha, 0, 1, 0)
			knob.Position = UDim2.fromScale(alpha, 0.5)
		end
		local function apply(alpha)
			alpha = math.clamp(alpha, 0, 1)
			cfg[key] = math.floor((min + (max - min) * alpha) * 100) / 100
			paint()
			if track and track.IsPlaying then
				if key == "speed" then track:AdjustSpeed(cfg.speed)
				elseif key == "weight" then track:AdjustWeight(cfg.weight <= 0 and 0.001 or cfg.weight) end
			end
		end
		local dragging = false
		connect(hit.InputBegan, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1
				or i.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				apply((i.Position.X - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X))
			end
		end)
		connect(UIS.InputChanged, function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
				or i.UserInputType == Enum.UserInputType.Touch) then
				apply((i.Position.X - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X))
			end
		end)
		connect(UIS.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1
				or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
		end)
		connect(box.FocusLost, function()
			local v = tonumber(box.Text)
			if v then cfg[key] = math.clamp(v, min, max) end
			paint()
		end)
		paint()
	end

	local function switchRow(label, key)
		local row = mkz("Frame", setPage, {
			Size = UDim2.new(1, -16, 0, 30), BackgroundColor3 = CARD,
		}, Z + 2)
		mkz("TextLabel", row, {
			Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -58, 1, 0),
			BackgroundTransparency = 1, Text = label, TextColor3 = white, TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, Z + 3)
		local b = mkz("TextButton", row, {
			Position = UDim2.new(1, -50, 0, 5), Size = UDim2.fromOffset(40, 20),
			BackgroundColor3 = FIELD, Text = "",
		}, Z + 3)
		b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		local dot = mkz("Frame", b, {
			Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(cfg[key] and 23 or 3, 3),
			BackgroundColor3 = white,
		}, Z + 4)
		dot:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		press(b, function()
			cfg[key] = not cfg[key]
			b.BackgroundColor3 = cfg[key] and accent or FIELD
			dot.Position = UDim2.fromOffset(cfg[key] and 23 or 3, 3)
		end)
		b.BackgroundColor3 = cfg[key] and accent or FIELD
	end

	slider("Playback Speed", "speed", 0, 5)
	slider("Weight", "weight", 0, 1)
	slider("Fade In", "fadeIn", 0, 2)
	slider("Fade Out", "fadeOut", 0, 2)
	slider("Start Position", "timePos", 0, 1)
	switchRow("Loop", "looped")
	switchRow("Stop When Moving", "stopMove")
	switchRow("Stop Other Animations", "stopOthers")
	switchRow("High Priority", "highPrio")

	--================ tabs ================--
	local function showTab(n)
		catPage.Visible, savePage.Visible, setPage.Visible = n == 1, n == 2, n == 3
		tabC.BackgroundColor3 = n == 1 and accent or FIELD
		tabS.BackgroundColor3 = n == 2 and accent or FIELD
		tabT.BackgroundColor3 = n == 3 and accent or FIELD
		if n == 2 then renderSaved() end
	end
	press(tabC, function() showTab(1) end)
	press(tabS, function() showTab(2) end)
	press(tabT, function() showTab(3) end)

	--================ hub rows ================--
	ui.gaze = item("TextButton", 32, "", blue)
	setToggle(ui.gaze, "Gaze Emote Browser", false)
	press(ui.gaze, function()
		win.Visible = not win.Visible
		setToggle(ui.gaze, "Gaze Emote Browser", win.Visible)
		if win.Visible then
			showTab(1)
			startSearch()
		end
	end)

	ui.gazeSaved = item("TextButton", 32, "Open Saved Emotes", blue)
	press(ui.gazeSaved, function()
		win.Visible = true
		setToggle(ui.gaze, "Gaze Emote Browser", true)
		showTab(2)
	end)

	ui.gazeStop = item("TextButton", 32, "Stop Gaze Emote", blue)
	press(ui.gazeStop, function()
		stop()
		result.Text = "Gaze Emotes: stopped"
	end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		stop()
		win:Destroy()
		previous()
	end
end)

-- Chaos Engine: full-workspace unanchored part vacuum (SmileChaos core only)
feature("Chaos", function()
	local SetHidden = type(sethiddenproperty) == "function" and sethiddenproperty or nil
	local SetSim = type(setsimulationradius) == "function" and setsimulationradius or nil
	local NetOwner = type(isnetworkowner) == "function" and isnetworkowner or nil

	local MODES = {
		"Sky Ball", "Black Hole", "Tornado", "Atom Rings", "Barrier Dome",
		"Orbital Halo", "Double Helix", "Shockwave", "Orbiting Serpent",
		"Target Swarm", "Meteor Slam", "Poltergeist", "Supernova Cycle",
	}
	local ANCHORS = {"Me", "Selected Player", "Nearest Player", "Cursor Aim", "Random Player"}
	local ENGINES = {"Velocity", "AlignPosition", "BodyPosition"}
	local GATES = {"Force", "Hybrid", "Strict"}

	local C = {
		on = false, mode = 1, anchor = 1, target = "", aim = nil,
		intensity = 1, radius = 18, spin = 9, tumble = 35, maxVel = 2200,
		resp = 160, salvo = 15, salvoSpeed = 420, noCollide = true, avoid = true,
		safe = 14, gate = 1, simRad = 10000, maxParts = 300, engine = 1,
		scanRadius = 2000, maxSize = 500, ignoreChars = true, noclip = true, esp = false,
	}

	local pool, managed, active, aset, shots = {}, {}, {}, {}, {}
	local myParts, myConns = {}, {}
	local phase, lastRank, lastSweep, lastSim, lastStats = 0, 0, 0, 0, 0
	local burstUntil, scanGen, randTarget, randAt = 0, 0, nil, 0
	local filter = OverlapParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	filter.MaxParts = 1000

	local function myRoot()
		local char = me.Character
		return char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
	end

	local function charPart(part)
		local char = me.Character
		return char ~= nil and part:IsDescendantOf(char)
	end

	local function bodyPart(part)
		local cur = part.Parent
		while cur and cur ~= workspace do
			if cur:IsA("Tool") or cur:IsA("Accessory") then return true end
			if cur:IsA("Model") and (Players:GetPlayerFromCharacter(cur)
				or cur:FindFirstChildOfClass("Humanoid")) then return true end
			cur = cur.Parent
		end
		return false
	end

	local function physics(on)
		pcall(function()
			local phys = settings().Physics
			phys.AllowSleep = not on
			if on then phys.PhysicsEnvironmentalThrottle = Enum.EnviroThrottle.Disabled end
		end)
	end

	local function applySim(radius, alsoMax)
		if SetHidden then
			if alsoMax then pcall(SetHidden, me, "MaximumSimulationRadius", radius) end
			if pcall(SetHidden, me, "SimulationRadius", radius) then return end
		end
		if SetSim then
			if pcall(SetSim, radius, radius) then return end
			if pcall(SetSim, radius) then return end
		end
		pcall(function()
			if alsoMax then me.MaximumSimulationRadius = radius end
			me.SimulationRadius = radius
		end)
	end

	--================ pool ================--
	local function untrack(part)
		local meta = pool[part]
		if meta then
			if meta.conn then pcall(function() meta.conn:Disconnect() end) end
			pool[part] = nil
		end
		shots[part] = nil
	end

	local function register(part)
		if pool[part] or not part or not part:IsA("BasePart") or part:IsA("Terrain") then return end
		if part.Anchored or not part:IsDescendantOf(workspace) or charPart(part) then return end
		pool[part] = {
			conn = part:GetPropertyChangedSignal("Anchored"):Connect(function()
				if not part.Parent or part.Anchored then untrack(part) end
			end),
			body = bodyPart(part),
			next = os.clock() + 2,
		}
	end

	local function eligible(part, meta, now)
		if not part or not part.Parent or part.Anchored or charPart(part) then return false end
		if meta and now >= meta.next then
			meta.next = now + 2.5
			meta.body = bodyPart(part)
		end
		if C.ignoreChars and meta and meta.body then return false end
		local sz = part.Size
		if math.max(sz.X, sz.Y, sz.Z) > C.maxSize then return false end
		return true
	end

	local function owned(part)
		if C.gate == 1 then return true end
		if NetOwner then
			local ok, v = pcall(NetOwner, part)
			if ok then return v == true end
		end
		if C.gate == 3 then
			local ok, age = pcall(function() return part.ReceiveAge end)
			if ok and type(age) == "number" then return age <= 0.0005 end
		end
		return true
	end

	local function scanAll()
		scanGen += 1
		local gen = scanGen
		task.spawn(function()
			local all = workspace:GetDescendants()
			local t = os.clock()
			for i = 1, #all do
				if gen ~= scanGen or not alive then return end
				local v = all[i]
				if v:IsA("BasePart") and not v:IsA("Terrain") and not v.Anchored then register(v) end
				if i % 250 == 0 and os.clock() - t > 0.002 then
					task.wait()
					t = os.clock()
				end
			end
		end)
	end

	local function sweep(center)
		local ignore = {}
		if me.Character then table.insert(ignore, me.Character) end
		filter.FilterDescendantsInstances = ignore
		local ok, list = pcall(function()
			return workspace:GetPartBoundsInRadius(center, C.scanRadius, filter)
		end)
		if ok and list then
			for _, p in ipairs(list) do
				if not p.Anchored and not pool[p] then register(p) end
			end
		end
	end

	--================ release ================--
	local function clearShield(rec)
		if not rec or not rec.shield then return end
		for _, c in ipairs(rec.shield) do
			if c and c.Parent then pcall(function() c:Destroy() end) end
		end
		table.clear(rec.shield)
		rec.on = false
	end

	local function release(root)
		shots[root] = nil
		local rec = managed[root]
		if not rec then return end
		managed[root] = nil
		clearShield(rec)
		if rec.att and rec.att.Parent then rec.att:Destroy() end
		if rec.mover and rec.mover.Parent then rec.mover:Destroy() end
		if rec.esp and rec.esp.Parent then rec.esp:Destroy() end
		for part, orig in pairs(rec.parts) do
			if part and part.Parent then
				pcall(function()
					part.CanCollide = orig.c
					part.CanTouch = orig.t
					part.CanQuery = orig.q
				end)
			end
		end
	end

	local function releaseAll()
		local list = {}
		for root in pairs(managed) do table.insert(list, root) end
		for _, root in ipairs(list) do release(root) end
		table.clear(active)
		table.clear(aset)
		table.clear(shots)
	end

	--================ control ================--
	local function syncProps(rec)
		if rec.mover then
			if rec.engine == 2 then
				rec.mover.MaxForce = 1e7
				rec.mover.MaxVelocity = C.maxVel
				rec.mover.Responsiveness = C.resp
			elseif rec.engine == 3 then
				local p = C.resp * 250
				rec.mover.P = p
				rec.mover.D = 2 * math.sqrt(p) * 0.85
				rec.mover.MaxForce = Vector3.new(1e7, 1e7, 1e7)
			end
		end
		if C.esp and not rec.esp then
			local box = Instance.new("SelectionBox")
			box.LineThickness = 0.04
			box.SurfaceTransparency = 0.85
			box.Adornee = rec.root
			box.Color3 = red
			box.Parent = rec.root
			rec.esp = box
		elseif not C.esp and rec.esp then
			rec.esp:Destroy()
			rec.esp = nil
		end
	end

	local function flags(rec)
		for _, part in ipairs(rec.list) do
			if part and part.Parent then
				if C.noclip and part.CanCollide then part.CanCollide = false end
				if part.CanTouch then part.CanTouch = false end
				if part.CanQuery then part.CanQuery = false end
			end
		end
	end

	local function attach(root)
		local rec = managed[root]
		if rec and rec.engine == C.engine then return rec end
		if rec then release(root) end
		local att, mover
		if C.engine == 2 then
			att = Instance.new("Attachment")
			att.Parent = root
			local ap = Instance.new("AlignPosition")
			ap.Mode = Enum.PositionAlignmentMode.OneAttachment
			ap.Attachment0 = att
			ap.ApplyAtCenterOfMass = true
			ap.Position = root.Position
			ap.Parent = root
			mover = ap
		elseif C.engine == 3 then
			local bp = Instance.new("BodyPosition")
			bp.Position = root.Position
			bp.Parent = root
			mover = bp
		end
		local map, list = {}, {}
		local function add(p)
			if p and p:IsA("BasePart") and not p:IsA("Terrain") and not map[p] and not charPart(p) then
				map[p] = {c = p.CanCollide, t = p.CanTouch, q = p.CanQuery}
				table.insert(list, p)
			end
		end
		add(root)
		local ok, connected = pcall(function() return root:GetConnectedParts(true) end)
		if ok and connected then
			for _, p in ipairs(connected) do add(p) end
		end
		local sz = root.Size
		rec = {
			root = root, engine = C.engine, att = att, mover = mover,
			parts = map, list = list, shield = {}, on = false,
			extent = math.min(math.max(sz.X, sz.Y, sz.Z) * 0.5, 16),
		}
		syncProps(rec)
		flags(rec)
		managed[root] = rec
		return rec
	end

	local function rebuildChar()
		for _, c in ipairs(myConns) do pcall(function() c:Disconnect() end) end
		table.clear(myConns)
		table.clear(myParts)
		for _, rec in pairs(managed) do clearShield(rec) end
		local char = me.Character
		if not char then return end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then table.insert(myParts, d) end
		end
		table.insert(myConns, char.DescendantAdded:Connect(function(d)
			if d:IsA("BasePart") then
				table.insert(myParts, d)
				for _, rec in pairs(managed) do clearShield(rec) end
			end
		end))
		table.insert(myConns, char.DescendantRemoving:Connect(function(d)
			if d:IsA("BasePart") then
				for i = #myParts, 1, -1 do
					if myParts[i] == d then table.remove(myParts, i) end
				end
			end
		end))
	end
	rebuildChar()
	connect(me.CharacterAdded, function() rebuildChar() end)

	local function shield(root, rec, myPos)
		if not C.noCollide or not myPos or #myParts == 0 then
			clearShield(rec)
			return
		end
		local enter = math.max(55, C.safe + 30)
		local leave = enter + 15
		local d = (root.Position - myPos).Magnitude
		if not rec.on and d <= enter then
			rec.on = true
			local limit = math.min(#rec.list, 30)
			for i = 1, limit do
				local part = rec.list[i]
				if part and part.Parent then
					for _, cp in ipairs(myParts) do
						if cp and cp.Parent then
							local ok, nc = pcall(function()
								local c = Instance.new("NoCollisionConstraint")
								c.Part0, c.Part1 = part, cp
								c.Parent = part
								return c
							end)
							if ok and nc then table.insert(rec.shield, nc) end
						end
					end
				end
			end
		elseif rec.on and d > leave then
			clearShield(rec)
		end
	end

	--================ anchor & shapes ================--
	local function anchorPos(now)
		local lr = myRoot()
		local fallback = lr and lr.Position or Vector3.new(0, 15, 0)
		local mode = C.anchor
		if mode == 2 and C.target ~= "" then
			local t = rootOf(Players:FindFirstChild(C.target))
			if t then return t.Position end
		elseif mode == 3 then
			local best, bestD
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= me then
					local r = rootOf(p)
					if r then
						local d = (r.Position - fallback).Magnitude
						if not bestD or d < bestD then best, bestD = r.Position, d end
					end
				end
			end
			if best then return best end
		elseif mode == 5 then
			if now - randAt >= 4 or not randTarget or not randTarget.Parent then
				randAt = now
				local c = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= me and rootOf(p) then table.insert(c, p) end
				end
				randTarget = #c > 0 and c[math.random(#c)] or nil
			end
			local r = rootOf(randTarget)
			if r then return r.Position end
		elseif mode == 4 then
			local cam = workspace.CurrentCamera
			if cam then
				local scr = C.aim or UIS:GetMouseLocation()
				local ray = cam:ViewportPointToRay(scr.X, scr.Y)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				local ignore = {}
				if me.Character then table.insert(ignore, me.Character) end
				params.FilterDescendantsInstances = ignore
				local hit = workspace:Raycast(ray.Origin, ray.Direction * 400, params)
				return hit and hit.Position or (ray.Origin + ray.Direction * 120)
			end
		end
		return fallback
	end

	local function rotate(v, yaw, pitch)
		local cy, sy = math.cos(yaw), math.sin(yaw)
		local x1, z1 = v.X * cy - v.Z * sy, v.X * sy + v.Z * cy
		local cp, sp = math.cos(pitch), math.sin(pitch)
		return Vector3.new(x1, v.Y * cp - z1 * sp, v.Y * sp + z1 * cp)
	end

	local function goal(idx, total, anchor, myPos, cur, now)
		local t = phase
		local k = C.intensity
		local r = math.max(4, C.radius)
		local m = C.mode

		if m == 1 then
			local origin = myPos or anchor
			local ball = math.max(7, r * 0.72 * k)
			local hover = math.max(C.safe + ball + 8, ball + 18)
			local center = origin + Vector3.new(0, hover, 0)
			local y = 1 - ((idx - 0.5) / math.max(1, total)) * 2
			local ring = math.sqrt(math.max(0, 1 - y * y))
			local theta = idx * 2.39996323
			local dir = Vector3.new(math.cos(theta) * ring, y, math.sin(theta) * ring)
			local layer = (idx % 3 == 0) and 0.68 or ((idx % 3 == 1) and 0.86 or 1)
			return center + rotate(dir, t * 0.45, math.sin(t * 0.25) * 0.35) * (ball * layer)
		elseif m == 2 then
			local angle = t * (1.4 + (idx % 5) * 0.25) + idx * 2.39996
			local band = math.sin(t * 2.2 + idx * 0.7) * (r * 0.65)
			local shell = r * (0.25 + 0.75 * ((idx % 7) / 6))
			return anchor + Vector3.new(math.cos(angle) * shell, band + 3, math.sin(angle) * shell)
		elseif m == 3 then
			local frac = (idx - 1) / math.max(1, total - 1)
			local cone = (4 + frac * r * 2.2) * k
			local spin = t * (2.5 + (1 - frac) * 3.5) + frac * 18
			return anchor + Vector3.new(math.cos(spin) * cone, frac * (r * 3.5) - 2, math.sin(spin) * cone)
		elseif m == 4 then
			local ring = idx % 3
			local count = math.max(1, math.floor(total / 3))
			local at = math.floor((idx - 1) / 3)
			local base = (at / count) * math.pi * 2
			local ringR = r * (0.85 + 0.22 * ring) * k
			local spin = base + t * (1.5 + ring * 0.55)
			local pt = Vector3.new(math.cos(spin) * ringR, 0, math.sin(spin) * ringR)
			local tilted
			if ring == 0 then
				tilted = rotate(pt, t * 0.3, 0.75)
			elseif ring == 1 then
				tilted = rotate(pt, -t * 0.35 + 1.05, -0.75)
			else
				tilted = rotate(pt, t * 0.25 + 2.1, 1.35)
			end
			return anchor + Vector3.new(0, math.max(10, r * 0.6), 0) + tilted
		elseif m == 5 then
			local origin = myPos or anchor
			local dome = math.max(C.safe + 6, r * 0.85)
			local y = 1 - ((idx - 0.5) / math.max(1, total)) * 2
			local ring = math.sqrt(math.max(0, 1 - y * y))
			local theta = idx * 2.39996323
			local dir = Vector3.new(math.cos(theta) * ring, y, math.sin(theta) * ring)
			return origin + Vector3.new(0, 2, 0) + rotate(dir, t * 1.15, math.cos(t * 0.4) * 0.3) * dome
		elseif m == 6 then
			local frac = (idx - 1) / math.max(1, total)
			local angle = frac * math.pi * 2 + t * 1.6
			local halo = r * (0.95 + 0.3 * math.sin(idx * 1.7 + t * 2)) * k
			local pt = Vector3.new(math.cos(angle) * halo, math.sin(idx * 0.9 + t * 2.5) * 2.5, math.sin(angle) * halo)
			return anchor + Vector3.new(0, math.max(18, r * 0.95), 0) + rotate(pt, t * 0.2, 0.28)
		elseif m == 7 then
			local frac = (total > 1) and ((idx - 1) / (total - 1)) or 0.5
			local angle = frac * 12 + t * 2.2 + (idx % 2) * math.pi
			local spiral = math.max(5, r * 0.75 * k)
			return anchor + Vector3.new(math.cos(angle) * spiral, frac * (r * 3) + 4, math.sin(angle) * spiral)
		elseif m == 8 then
			local cycle = (t * 0.45) % 2
			local angle = idx * 2.39996 + t * 0.7
			if cycle < 0.85 then
				local gather = math.max(5, r * 0.45)
				return anchor + Vector3.new(math.cos(angle) * gather, 20 * k + (idx % 5) * 1.5, math.sin(angle) * gather)
			end
			local expand = (cycle - 0.85) / 1.15
			local wave = math.max(8, r * (0.5 + expand * 4.5) * k)
			return anchor + Vector3.new(math.cos(angle) * wave, 2 + (idx % 4) * 1.5, math.sin(angle) * wave)
		elseif m == 9 then
			local lag = (idx - 1) * 0.085
			local p = t * 1.35 - lag
			local spread = r * 1.65 * k
			local wiggle = Vector3.new(math.cos(idx + t * 4), math.sin(idx + t * 4), 0) * 1.6
			return anchor + Vector3.new(math.sin(p) * spread, math.sin(p * 2) * (r * 0.55) + math.max(12, r * 0.85),
				math.cos(p * 0.7) * spread) + wiggle
		elseif m == 10 then
			local wave = ((t * 0.8 + idx * 0.13) % 2)
			if wave < 1 then
				local spread = Vector3.new(math.cos(idx) * 2.5, math.sin(idx * 1.7) * 2.5, math.sin(idx) * 2.5)
				return anchor + Vector3.new(0, 2, 0) + spread
			end
			local angle = idx * 2.39996 + t
			return anchor + Vector3.new(math.cos(angle) * (r * 2.4), 12 + (idx % 6) * 3, math.sin(angle) * (r * 2.4))
		elseif m == 11 then
			local cycle = (t * 0.65 + (idx % 5) * 0.2) % 2
			local sx = math.cos(idx * 2.4) * (r * 0.9)
			local sz = math.sin(idx * 2.4) * (r * 0.9)
			if cycle < 1.2 then
				return anchor + Vector3.new(sx, 65 * k + (idx % 10) * 3, sz)
			end
			return anchor + Vector3.new(sx * 0.25, -4, sz * 0.25)
		elseif m == 12 then
			local seed = math.floor(now * 6 * k) + idx * 17
			return anchor + Vector3.new(
				math.sin(seed * 12.9898) * (r * 1.8),
				math.abs(math.cos(seed * 78.233)) * (r * 1.6) + 1,
				math.sin(seed * 43.123) * (r * 1.8))
		elseif m == 13 then
			local cycle = (now * 0.7 * k) % 3
			local delta = cur - anchor
			local unit = (delta.Magnitude > 0.2) and delta.Unit
				or Vector3.new(math.cos(idx), 0.3, math.sin(idx)).Unit
			if cycle < 1.8 then
				local a = t * 3 + idx
				return anchor + Vector3.new(math.cos(a) * 3, math.sin(a * 1.3) * 3 + 3, math.sin(a) * 3)
			end
			return anchor + unit * (r * 7 * k) + Vector3.new(0, 12, 0)
		end
		return anchor
	end

	local function safeBubble(g, cur, myPos, idx, extent)
		if not C.avoid or not myPos then return g, false, C.safe end
		local safe = C.safe + (extent or 0)
		local offset = cur - myPos
		local dist = offset.Magnitude
		if dist < safe then
			local out = (dist > 0.05) and offset.Unit
				or Vector3.new(math.cos(idx * 2.39996), 0.25, math.sin(idx * 2.39996)).Unit
			return myPos + out * (safe + 6), true, safe
		end
		local goalOffset = g - myPos
		if goalOffset.Magnitude < safe then
			local dir = (goalOffset.Magnitude > 0.05) and goalOffset.Unit or offset.Unit
			g = myPos + dir * safe
		end
		local toGoal = g - cur
		local len = toGoal.Magnitude
		if len > 0.5 then
			local dir = toGoal / len
			local toMe = myPos - cur
			local proj = math.clamp(toMe:Dot(dir), 0, len)
			local closest = cur + dir * proj
			local perp = closest - myPos
			if perp.Magnitude < safe then
				local side = (perp.Magnitude > 0.05) and perp.Unit or Vector3.new(-dir.Z, 0.35, dir.X).Unit
				g = myPos + side * (safe + 4)
			end
		end
		return g, false, safe
	end

	--================ salvo & blast ================--
	local function fireSalvo(screenPos)
		if not C.on then
			result.Text = "Chaos: enable it first"
			return
		end
		if #active == 0 then
			result.Text = "Chaos: no parts pulled yet"
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local scr = screenPos or C.aim or UIS:GetMouseLocation()
		local ray = cam:ViewportPointToRay(scr.X, scr.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = {}
		if me.Character then table.insert(ignore, me.Character) end
		for _, r in ipairs(active) do table.insert(ignore, r) end
		params.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 800, params)
		local target = hit and hit.Position or (ray.Origin + ray.Direction * 120)

		local ready, backup = {}, {}
		for _, root in ipairs(active) do
			if root and root.Parent and not root.Anchored then
				local d = (root.Position - target).Magnitude
				if not shots[root] then
					table.insert(ready, {root = root, d = d})
				else
					table.insert(backup, {root = root, d = d})
				end
			end
		end
		local pick = (#ready > 0) and ready or backup
		if #pick == 0 then return end
		table.sort(pick, function(a, b) return a.d < b.d end)
		local now = os.clock()
		local count = math.min(C.salvo, #pick)
		for i = 1, count do
			local root = pick[i].root
			local spread = Vector3.new((math.random() - 0.5) * 4, (math.random() - 0.5) * 4, (math.random() - 0.5) * 4)
			local spot = target + spread
			local dist = (spot - root.Position).Magnitude
			shots[root] = {target = spot, returnAt = now + math.clamp(dist / math.max(120, C.salvoSpeed) + 0.55, 0.85, 1.9)}
			local rec = managed[root]
			if rec and rec.engine == 1 then
				local dir = (dist > 0.1) and (spot - root.Position).Unit or ray.Direction
				pcall(function() root.AssemblyLinearVelocity = dir * math.min(C.maxVel, C.salvoSpeed) end)
			end
		end
		result.Text = ("Chaos: salvo of %d parts fired"):format(count)
	end

	local function supernova()
		if #active == 0 then
			result.Text = "Chaos: no parts pulled yet"
			return
		end
		local center = anchorPos(os.clock())
		burstUntil = os.clock() + 0.45
		table.clear(shots)
		for _, root in ipairs(active) do
			if root and root.Parent then
				local delta = root.Position - center
				local dir = (delta.Magnitude > 0.2) and delta.Unit
					or Vector3.new(math.random() - 0.5, 0.35, math.random() - 0.5).Unit
				pcall(function()
					root.AssemblyLinearVelocity = dir * 550 + Vector3.new(0, 137.5, 0)
					root.AssemblyAngularVelocity = Vector3.new(C.tumble, C.tumble, C.tumble)
				end)
			end
		end
		result.Text = ("Chaos: supernova flung %d parts"):format(#active)
	end

	local function rank(anchor, now)
		local cand, dead = {}, {}
		for p, meta in pairs(pool) do
			if not p.Parent or p.Anchored then
				table.insert(dead, p)
			elseif eligible(p, meta, now) then
				local root = p
				local ok, r = pcall(function() return p.AssemblyRootPart end)
				if ok and r and r:IsA("BasePart") and not r.Anchored then root = r end
				if not cand[root] and not charPart(root) then
					local fine = true
					if C.ignoreChars and bodyPart(root) then fine = false end
					if fine and owned(root) then cand[root] = (root.Position - anchor).Magnitude end
				end
			end
		end
		for _, d in ipairs(dead) do untrack(d) end
		local ranked = {}
		for root, dist in pairs(cand) do table.insert(ranked, {r = root, d = dist}) end
		table.sort(ranked, function(a, b) return a.d < b.d end)
		table.clear(active)
		table.clear(aset)
		for i = 1, math.min(C.maxParts, #ranked) do
			active[i] = ranked[i].r
			aset[ranked[i].r] = true
		end
		for root in pairs(managed) do
			if not aset[root] or not root.Parent or root.Anchored then release(root) end
		end
	end

	--================ main loop ================--
	connect(RunService.Stepped, function(_, dt)
		if not alive or not C.on then return end
		local now = os.clock()
		dt = math.clamp(dt, 1 / 240, 0.05)
		phase += dt * C.spin
		if now - lastSim >= 1 then
			lastSim = now
			applySim(C.simRad, true)
		end
		local lr = myRoot()
		local myPos = lr and lr.Position or nil
		local anchor = anchorPos(now)
		if now - lastSweep >= 0.6 then
			lastSweep = now
			sweep(myPos or anchor)
		end
		if now - lastRank >= 0.2 then
			lastRank = now
			rank(anchor, now)
		end
		local total = #active
		local burst = now < burstUntil
		for idx = total, 1, -1 do
			local root = active[idx]
			if not root or not root.Parent or root.Anchored or charPart(root) then
				table.remove(active, idx)
				aset[root] = nil
				release(root)
			else
				local rec = attach(root)
				flags(rec)
				shield(root, rec, myPos)
				local shot = shots[root]
				if shot and now >= shot.returnAt then
					shots[root] = nil
					shot = nil
				end
				if burst then
					if C.avoid and myPos and (root.Position - myPos).Magnitude < (C.safe + rec.extent) then
						local delta = root.Position - myPos
						local out = (delta.Magnitude > 0.05) and delta.Unit
							or Vector3.new(math.cos(idx), 0.35, math.sin(idx)).Unit
						pcall(function() root.AssemblyLinearVelocity = out * math.max(120, 275) end)
					end
				else
					local g = shot and shot.target
						or goal(idx, total, anchor, myPos, root.Position, now)
					local inside, safeR = false, C.safe
					g, inside, safeR = safeBubble(g, root.Position, myPos, idx, rec.extent)
					if rec.engine == 1 then
						local want
						if inside and myPos then
							local delta = root.Position - myPos
							local out = (delta.Magnitude > 0.05) and delta.Unit
								or Vector3.new(math.cos(idx * 2.39996), 0.3, math.sin(idx * 2.39996)).Unit
							local tangent = Vector3.new(-out.Z, 0.15, out.X).Unit
							local push = math.clamp((safeR + 6 - delta.Magnitude) * 28, 90, C.maxVel)
							want = (out + tangent * 0.35).Unit * push
						elseif shot then
							local err = g - root.Position
							local dist = err.Magnitude
							if dist > 3 then
								want = err.Unit * math.min(C.maxVel, math.max(C.salvoSpeed, dist * 16))
									+ Vector3.new(0, workspace.Gravity * dt * 0.5, 0)
							else
								want = err * 24 + Vector3.new(0, workspace.Gravity * dt * 0.5, 0)
							end
						else
							local err = g - root.Position
							local gain = math.clamp(C.resp * 0.22, 4, 42)
							want = err * gain + Vector3.new(0, workspace.Gravity * dt * 0.5, 0)
							if want.Magnitude > C.maxVel then want = want.Unit * C.maxVel end
						end
						pcall(function()
							root.AssemblyLinearVelocity = want
							if C.tumble > 0 then
								root.AssemblyAngularVelocity = Vector3.new(
									math.sin(now * 3 + idx) * C.tumble, C.tumble,
									math.cos(now * 2.5 + idx) * C.tumble)
							end
						end)
					elseif rec.mover then
						pcall(function() rec.mover.Position = g end)
					end
				end
			end
		end
		if now - lastStats >= 0.3 then
			lastStats = now
			local total2 = 0
			for _ in pairs(pool) do total2 += 1 end
			result.Text = ("Chaos: %d active | %d pooled | %s"):format(#active, total2, MODES[C.mode])
		end
	end)

	--================ rows ================--
	ui.chaos = item("TextButton", 36, "", red)
	setToggle(ui.chaos, "Chaos Engine", false)
	press(ui.chaos, function()
		C.on = not C.on
		if C.on then
			physics(true)
			scanAll()
		else
			scanGen += 1
			releaseAll()
			physics(false)
		end
		setToggle(ui.chaos, "Chaos Engine", C.on)
		result.Text = C.on and "Chaos ON: pulling loose parts" or "Chaos OFF"
	end)

	ui.chaosMode = item("TextButton", 32, "Mode: " .. MODES[C.mode], blue)
	press(ui.chaosMode, function()
		C.mode = C.mode % #MODES + 1
		ui.chaosMode.Text = "Mode: " .. MODES[C.mode]
	end)

	ui.chaosAnchor = item("TextButton", 32, "Anchor: " .. ANCHORS[C.anchor], blue)
	press(ui.chaosAnchor, function()
		C.anchor = C.anchor % #ANCHORS + 1
		ui.chaosAnchor.Text = "Anchor: " .. ANCHORS[C.anchor]
	end)

	local function playerNames()
		local names = {""}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= me then table.insert(names, p.Name) end
		end
		table.sort(names)
		return names
	end
	ui.chaosTarget = item("TextButton", 32, "", blue)
	local function paintTarget()
		ui.chaosTarget.Text = "Anchor Player: " .. (C.target ~= "" and C.target or "Auto")
	end
	press(ui.chaosTarget, function()
		local names = playerNames()
		local at = table.find(names, C.target) or 1
		C.target = names[(at % #names) + 1]
		paintTarget()
	end)
	paintTarget()
	connect(Players.PlayerAdded, paintTarget)
	connect(Players.PlayerRemoving, paintTarget)

	ui.chaosFire = item("TextButton", 32, "Fire Salvo (Ctrl + Click)", blue)
	press(ui.chaosFire, function() fireSalvo(nil) end)
	ui.chaosNova = item("TextButton", 32, "Supernova Blast (Fling All)", blue)
	press(ui.chaosNova, supernova)
	ui.chaosRescan = item("TextButton", 32, "Rescan Workspace", blue)
	press(ui.chaosRescan, function()
		scanAll()
		local lr = myRoot()
		if lr then sweep(lr.Position) end
		result.Text = "Chaos: scanning for loose parts"
	end)
	ui.chaosDrop = item("TextButton", 32, "Drop All Parts", blue)
	press(ui.chaosDrop, function()
		releaseAll()
		result.Text = "Chaos: all parts released"
	end)

	-- numeric rows: name + box + minus / plus
	local function numRow(label, get, set, min, max, step, suffix)
		local row, down, up = stepper()
		local box = make("TextBox", row, {
			Position = UDim2.fromOffset(34, 3), Size = UDim2.new(1, -68, 1, -6),
			Text = "", PlaceholderText = label, PlaceholderColor3 = muted,
			ClearTextOnFocus = true, TextColor3 = white, TextSize = 13,
			Font = Enum.Font.GothamBold, BackgroundColor3 = blue,
		})
		outline(box)
		local function paint() box.Text = label .. ": " .. tostring(get()) .. (suffix or "") end
		local function change(v)
			set(math.clamp(math.floor(v + 0.5), min, max))
			paint()
		end
		paint()
		press(down, function() change(get() - step) end)
		press(up, function() change(get() + step) end)
		connect(box.FocusLost, function()
			change(tonumber(box.Text:match("%d+")) or get())
		end)
		return row, change, paint
	end

	ui.chaosIntensity = select(1, numRow("Intensity", function() return math.floor(C.intensity * 10) end,
		function(v) C.intensity = v / 10 end, 5, 30, 1, "x"))
	ui.chaosRadius = select(1, numRow("Radius", function() return C.radius end,
		function(v) C.radius = v end, 4, 80, 2, " st"))
	ui.chaosSpin = select(1, numRow("Spin", function() return math.floor(C.spin * 10) end,
		function(v) C.spin = v / 10 end, 10, 300, 5, " rad/s"))
	ui.chaosSalvo = select(1, numRow("Salvo Parts", function() return C.salvo end,
		function(v) C.salvo = v end, 1, 100, 1, " parts"))
	ui.chaosSalvoSpeed = select(1, numRow("Salvo Speed", function() return C.salvoSpeed end,
		function(v) C.salvoSpeed = v end, 120, 1500, 30, " st/s"))

	ui.chaosAvoid = item("TextButton", 32, "", red)
	setToggle(ui.chaosAvoid, "Safe Bubble", C.avoid)
	press(ui.chaosAvoid, function()
		C.avoid = not C.avoid
		setToggle(ui.chaosAvoid, "Safe Bubble", C.avoid)
	end)
	ui.chaosSafe = select(1, numRow("Bubble Size", function() return C.safe end,
		function(v) C.safe = v end, 6, 40, 2, " st"))

	ui.chaosEngine = item("TextButton", 32, "Mover: " .. ENGINES[C.engine], blue)
	press(ui.chaosEngine, function()
		C.engine = C.engine % #ENGINES + 1
		ui.chaosEngine.Text = "Mover: " .. ENGINES[C.engine]
		releaseAll()
	end)

	ui.chaosGate = item("TextButton", 32, "Ownership: " .. GATES[C.gate], blue)
	press(ui.chaosGate, function()
		C.gate = C.gate % #GATES + 1
		ui.chaosGate.Text = "Ownership: " .. GATES[C.gate]
	end)

	ui.chaosParts = select(1, numRow("Max Parts", function() return C.maxParts end,
		function(v) C.maxParts = v end, 25, 1000, 25, ""))
	ui.chaosSim = select(1, numRow("Sim Radius", function() return C.simRad end,
		function(v) C.simRad = v end, 500, 10000, 500, " st"))
	ui.chaosVel = select(1, numRow("Max Velocity", function() return C.maxVel end,
		function(v) C.maxVel = v end, 100, 5000, 100, " st/s"))

	ui.chaosNoCollide = item("TextButton", 32, "", red)
	setToggle(ui.chaosNoCollide, "Never Collide With Me", C.noCollide)
	press(ui.chaosNoCollide, function()
		C.noCollide = not C.noCollide
		if not C.noCollide then
			for _, rec in pairs(managed) do clearShield(rec) end
		end
		setToggle(ui.chaosNoCollide, "Never Collide With Me", C.noCollide)
	end)

	ui.chaosIgnore = item("TextButton", 32, "", red)
	setToggle(ui.chaosIgnore, "Ignore Characters", C.ignoreChars)
	press(ui.chaosIgnore, function()
		C.ignoreChars = not C.ignoreChars
		setToggle(ui.chaosIgnore, "Ignore Characters", C.ignoreChars)
	end)

	ui.chaosNoclip = item("TextButton", 32, "", red)
	setToggle(ui.chaosNoclip, "Noclip Pulled Parts", C.noclip)
	press(ui.chaosNoclip, function()
		C.noclip = not C.noclip
		for _, rec in pairs(managed) do
			for part, orig in pairs(rec.parts) do
				if part and part.Parent then
					pcall(function() part.CanCollide = C.noclip and false or orig.c end)
				end
			end
		end
		setToggle(ui.chaosNoclip, "Noclip Pulled Parts", C.noclip)
	end)

	ui.chaosESP = item("TextButton", 32, "", red)
	setToggle(ui.chaosESP, "Highlight Pulled Parts", C.esp)
	press(ui.chaosESP, function()
		C.esp = not C.esp
		for _, rec in pairs(managed) do syncProps(rec) end
		setToggle(ui.chaosESP, "Highlight Pulled Parts", C.esp)
	end)

	-- aim capture + Ctrl + click salvo
	connect(UIS.InputBegan, function(i, used)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			C.aim = Vector2.new(i.Position.X, i.Position.Y)
			if not used and C.on and (UIS:IsKeyDown(Enum.KeyCode.LeftControl)
				or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
				fireSalvo(C.aim)
			end
		elseif i.UserInputType == Enum.UserInputType.Touch then
			C.aim = Vector2.new(i.Position.X, i.Position.Y)
		end
	end)
	connect(UIS.InputChanged, function(i, used)
		if not used and i.UserInputType == Enum.UserInputType.MouseMovement then
			C.aim = Vector2.new(i.Position.X, i.Position.Y)
		end
	end)

	hub.values.chaos = {
		get = function()
			return {mode = C.mode, anchor = C.anchor, engine = C.engine, gate = C.gate,
				parts = C.maxParts, sim = C.simRad, vel = C.maxVel, radius = C.radius}
		end,
		set = function(v)
			if type(v) ~= "table" then return end
			if MODES[v.mode] then
				C.mode = v.mode
				ui.chaosMode.Text = "Mode: " .. MODES[C.mode]
			end
			if ANCHORS[v.anchor] then
				C.anchor = v.anchor
				ui.chaosAnchor.Text = "Anchor: " .. ANCHORS[C.anchor]
			end
			if ENGINES[v.engine] then
				C.engine = v.engine
				ui.chaosEngine.Text = "Mover: " .. ENGINES[C.engine]
			end
			if GATES[v.gate] then
				C.gate = v.gate
				ui.chaosGate.Text = "Ownership: " .. GATES[C.gate]
			end
			if type(v.parts) == "number" then C.maxParts = math.clamp(v.parts, 25, 1000) end
			if type(v.sim) == "number" then C.simRad = math.clamp(v.sim, 500, 10000) end
			if type(v.vel) == "number" then C.maxVel = math.clamp(v.vel, 100, 5000) end
			if type(v.radius) == "number" then C.radius = math.clamp(v.radius, 4, 80) end
		end,
	}

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		C.on = false
		scanGen += 1
		releaseAll()
		for p in pairs(pool) do untrack(p) end
		for _, c in ipairs(myConns) do pcall(function() c:Disconnect() end) end
		physics(false)
		previous()
	end
end)

-- Fake Lag: the character freezes briefly then "jumps" forward (ping is not touched)
feature("FakeLag", function()
	-- {name, hold min, hold max, gap min, gap max} in seconds
	local LEVELS = {
		{"Light", 0.15, 0.3, 0.8, 1.6},
		{"Medium", 0.3, 0.6, 0.6, 1.2},
		{"Heavy", 0.6, 1.1, 0.4, 0.9},
	}
	local on, level, timer = false, 2, 0
	local frozen, offset = nil, Vector3.zero

	local function between(a, b) return a + math.random() * (b - a) end

	local function thaw(catchUp)
		local root, move = frozen, offset
		frozen, offset = nil, Vector3.zero
		if not (root and root.Parent) then return end
		root.Anchored = false
		if catchUp and move.Magnitude > 0.5 then
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {root.Parent}
			params.RespectCanCollide = true
			local hit = workspace:Raycast(root.Position, move, params)
			if hit then move = move.Unit * math.max(0, hit.Distance - 2) end -- do not pass through walls
			root.CFrame += move
		end
	end

	local heldAt
	connect(RunService.Heartbeat, function(dt)
		if not on then return end
		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (root and hum and hum.Health > 0) then thaw(false) return end
		if frozen and frozen ~= root then thaw(false) end
		local L = LEVELS[level]
		timer -= dt
		if frozen then
			-- the game teleported you while frozen: keep the new position
			if (root.Position - heldAt).Magnitude > 8 then
				thaw(false)
				timer = between(L[4], L[5])
				return
			end
			offset += hum.MoveDirection * hum.WalkSpeed * dt
			if timer <= 0 then
				thaw(true)
				timer = between(L[4], L[5])
			end
		elseif timer <= 0 and not root.Anchored and not hum.SeatPart
			and hum.FloorMaterial ~= Enum.Material.Air then
			root.Anchored = true
			frozen, heldAt = root, root.Position
			timer = between(L[2], L[3])
		end
	end)

	ui.fakeLag = item("TextButton", 32, "", red)
	setToggle(ui.fakeLag, "Lag Simulator", false)
	ui.lagLevel = item("TextButton", 32, "Lag Intensity: " .. LEVELS[level][1], blue)

	press(ui.fakeLag, function()
		on = not on
		if on then timer = 0 else thaw(false) end
		setToggle(ui.fakeLag, "Lag Simulator", on)
	end)
	hub.values.lagLevel = {
		get = function() return level end,
		set = function(v)
			if not LEVELS[v] then return end
			level = v
			ui.lagLevel.Text = "Lag Intensity: " .. LEVELS[level][1]
		end,
	}
	press(ui.lagLevel, function()
		level = level % #LEVELS + 1
		ui.lagLevel.Text = "Lag Intensity: " .. LEVELS[level][1]
	end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		on = false
		thaw(false)
		previous()
	end
end)

-- Anti Fling v3: stops physics flings without blocking game teleports
feature("AntiFling", function()
	if env.AntiFlingPro then pcall(env.AntiFlingPro) env.AntiFlingPro = nil end -- close the standalone version

	local on, blocked, attackUntil = false, 0, 0
	local changed = {} -- [part] = time when its collision is restored
	local safe, last, lastSpeed = nil, nil, 0
	local danger, warned = 0, 0 -- a flinger is close until "danger"
	local stateHum, wasFall, wasRagdoll
	local FALL, RAGDOLL = Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll

	-- restore the original humanoid states
	local function unguard()
		if stateHum and stateHum.Parent then
			stateHum:SetStateEnabled(FALL, wasFall)
			stateHum:SetStateEnabled(RAGDOLL, wasRagdoll)
		end
		stateHum = nil
	end

	-- the character cannot fall over / ragdoll
	local function guard(hum)
		unguard()
		stateHum = hum
		wasFall, wasRagdoll = hum:GetStateEnabled(FALL), hum:GetStateEnabled(RAGDOLL)
		hum:SetStateEnabled(FALL, false)
		hum:SetStateEnabled(RAGDOLL, false)
	end

	-- drop every remembered position, so we never pull you back to an old place
	local function forget()
		safe, last, lastSpeed, attackUntil = nil, nil, 0, 0
	end

	local function restoreParts()
		for part in pairs(changed) do
			if part.Parent then part.CanCollide = true end
		end
		table.clear(changed)
		danger = 0
		forget()
		unguard()
	end

	local function ghost(part)
		if part.CanCollide then
			part.CanCollide = false
			changed[part] = os.clock() + 1
		elseif changed[part] then
			changed[part] = os.clock() + 1
		end
	end

	local function paint()
		local label = blocked > 0 and ("Anti-Fling Shield (" .. blocked .. ")") or "Anti-Fling Shield"
		setToggle(ui.antiFling, label, on)
	end

	-- a player near you who is spinning or moving at fling speed
	local function flinger(root)
		for _, p in ipairs(Players:GetPlayers()) do
			local r = p ~= me and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if r and (r.Position - root.Position).Magnitude < 30
				and (r.AssemblyAngularVelocity.Magnitude > 50 or r.AssemblyLinearVelocity.Magnitude > 250) then
				return p
			end
		end
		return nil
	end

	-- before physics: pass through other players and dangerous loose parts
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	-- body parts are listed once a second, not 60 times a second
	local cache = setmetatable({}, {__mode = "k"})
	local function bodyParts(char)
		local list = cache[char]
		if not list or os.clock() > list.expires then
			list = {expires = os.clock() + 1}
			for _, v in ipairs(char:GetDescendants()) do
				if v:IsA("BasePart") then table.insert(list, v) end
			end
			cache[char] = list
		end
		return list
	end

	connect(RunService.Stepped, function()
		if not on then return end
		local mine = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p ~= me and p.Character
			local other = char and char:FindFirstChild("HumanoidRootPart")
			-- players further than 60 studs cannot touch you
			if char and not (mine and other and (other.Position - mine.Position).Magnitude > 60) then
				for _, v in ipairs(bodyParts(char)) do ghost(v) end
			end
		end

		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			-- stop a spin before physics can turn it into a launch
			if os.clock() < math.max(attackUntil, danger) and root.AssemblyAngularVelocity.Magnitude > 30
				and not (hub.flying and hub.flying() > 0) then
				root.AssemblyAngularVelocity = Vector3.zero
			end
			params.FilterDescendantsInstances = {char}
			for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, 30, params)) do
				if not part.Anchored and part.AssemblyRootPart ~= root.AssemblyRootPart
					and (part.AssemblyLinearVelocity.Magnitude > 150
						or part.AssemblyAngularVelocity.Magnitude > 60) then
					ghost(part)
				end
			end
		end

		-- give collision back once the danger is gone, so floors and platforms stay solid
		local now = os.clock()
		for part, untilTime in pairs(changed) do
			if now > untilTime then
				changed[part] = nil
				if part.Parent then part.CanCollide = true end
			end
		end
	end)

	-- after physics: cancel the fling, you can still walk
	connect(RunService.Heartbeat, function(dt)
		if not on then return end
		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (root and hum) or hum.Health <= 0 then forget() return end
		if hum ~= stateHum then
			guard(hum) -- new character (respawn / new round)
			forget()
		end
		if hub.flying and hub.flying() > 0 then
			forget() -- Fly has its own anti fling in every flight type
			return
		end
		if root.Anchored then -- e.g. Fake Lag, or the game is holding you
			last = nil
			return
		end

		local now = os.clock()
		local v = root.AssemblyLinearVelocity
		local spin = root.AssemblyAngularVelocity.Magnitude
		local speed = v.Magnitude

		local who = flinger(root)
		if who then
			danger = now + 1
			if now > warned then
				warned = now + 5
				local name = streaming and "a player" or who.DisplayName
				result.Text = "Anti-Fling Shield: " .. name .. " may be flinging, holding you"
			end
		end

		-- a jump your speed cannot explain is a game teleport. While attacked,
		-- only a big and calm jump counts, so a shove cannot pass as a teleport
		if last then
			local jump = (root.Position - last.Position).Magnitude
			if jump > math.max(speed, lastSpeed) * dt * 2 + 8
				and (now >= math.max(attackUntil, danger) or (jump > 40 and spin <= 50 and speed < 150)) then
				forget()
			end
		end
		lastSpeed = speed

		if hum.SeatPart then
			last = nil
			if spin > 50 or speed > 800 then -- forced into a seat, then launched
				hum.Sit = false
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
			return
		end

		-- high limits, so launch pads and speed boosts from the game still work
		local flat = Vector3.new(v.X, 0, v.Z).Magnitude
		local attacked = spin > 50
			or flat > math.max(250, hum.WalkSpeed * 4)
			or v.Y > math.max(250, hum.JumpPower * 3)
			or v.Y < -500

		if attacked then
			if now > attackUntil then
				blocked += 1
				paint()
				result.Text = "Anti-Fling Shield: attack blocked"
			end
			attackUntil = now + 1.5
			local move = hum.MoveDirection * hum.WalkSpeed
			root.AssemblyAngularVelocity = Vector3.zero
			root.AssemblyLinearVelocity = Vector3.new(move.X, math.clamp(v.Y, -50, 50), move.Z)
			lastSpeed = root.AssemblyLinearVelocity.Magnitude
			local state = hum:GetState()
			if state == FALL or state == RAGDOLL
				or state == Enum.HumanoidStateType.PlatformStanding then
				hum.PlatformStand = false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		elseif now < math.max(attackUntil, danger) and flat > math.max(60, hum.WalkSpeed * 2) then
			-- a flinger is close: cancel smaller shoves too
			local move = hum.MoveDirection * hum.WalkSpeed
			root.AssemblyLinearVelocity = Vector3.new(move.X, math.min(v.Y, 50), move.Z)
			lastSpeed = root.AssemblyLinearVelocity.Magnitude
		end

		-- void rescue only right after an attack, so normal falls and round resets still work
		local recent = attackUntil > 0 and now < attackUntil + 4
		if safe and recent and root.Position.Y < workspace.FallenPartsDestroyHeight + 50 then
			root.CFrame = safe
			root.AssemblyLinearVelocity = Vector3.zero
			last = safe
		else
			-- CFrame lock: while under attack only your own walking and jumping may move you
			local pushed = false
			if now < math.max(attackUntil, danger) and last then
				local off = root.Position - (last.Position + hum.MoveDirection * hum.WalkSpeed * dt)
				-- pull you back sooner while you are being hit
				local side, up = attacked and 0.75 or 2, attacked and 1.5 or 4
				pushed = Vector3.new(off.X, 0, off.Z).Magnitude > math.max(side, hum.WalkSpeed * dt * 1.5)
					or off.Y > math.max(up, hum.JumpPower * dt * 1.5)
					or (attacked and root.CFrame.UpVector.Y < 0.7) -- knocked over
			end
			if pushed then
				root.CFrame = last
				local move = hum.MoveDirection * hum.WalkSpeed
				root.AssemblyLinearVelocity = Vector3.new(move.X,
					math.clamp(root.AssemblyLinearVelocity.Y, -50, 50), move.Z)
				root.AssemblyAngularVelocity = Vector3.zero
			else
				last = root.CFrame
				if not attacked and hum.FloorMaterial ~= Enum.Material.Air then
					safe = root.CFrame
				end
			end
		end
	end)

	ui.antiFling = item("TextButton", 32, "", red)
	paint()
	press(ui.antiFling, function()
		on = not on
		if not on then restoreParts() end
		paint()
	end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		on = false
		restoreParts()
		previous()
	end
end)

-- Anti Part Fling: loose parts that fly or spin very fast near you pass through you
feature("PartShield", function()
	local on, warned = false, 0
	local ghosted = {} -- [part] = time when its collision comes back
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude

	local function giveBack(all)
		local now = os.clock()
		for part, untilTime in pairs(ghosted) do
			if all or now > untilTime then
				ghosted[part] = nil
				if part.Parent then part.CanCollide = true end
			end
		end
	end

	-- Stepped runs before physics, so the part is ghosted before it can hit you
	connect(RunService.Stepped, function()
		if not on then return end
		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			params.FilterDescendantsInstances = {char}
			local now = os.clock()
			for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, 40, params)) do
				if not part.Anchored and part.AssemblyRootPart ~= root.AssemblyRootPart
					and (part.AssemblyLinearVelocity.Magnitude > 100
						or part.AssemblyAngularVelocity.Magnitude > 40) then
					if part.CanCollide then
						part.CanCollide = false
						ghosted[part] = now + 2
						if now > warned then
							warned = now + 3
							result.Text = "Debris Shield: blocked a flying part"
						end
					elseif ghosted[part] then
						ghosted[part] = now + 2
					end
				end
			end
		end
		giveBack(false)
	end)

	ui.partShield = item("TextButton", 32, "", red)
	setToggle(ui.partShield, "Debris Shield", on)
	press(ui.partShield, function()
		on = not on
		if not on then giveBack(true) end
		setToggle(ui.partShield, "Debris Shield", on)
	end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		on = false
		giveBack(true)
		previous()
	end
end)

-- Anti Fall Damage: brake with velocity just before the ground, then restart the fall
feature("AntiFall", function()
	local on, braking, done = false, false, false
	local FAST, SOFT = 60, 30 -- falling faster than FAST is slowed to SOFT
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true

	local function reset()
		braking, done = false, false
	end

	-- Stepped runs before physics, so you are slowed before you touch the ground
	connect(RunService.Stepped, function(_, dt)
		if not on then return end
		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (root and hum) or hum.Health <= 0 then reset() return end
		local v = root.AssemblyLinearVelocity
		local speed = -v.Y
		if speed < 5 then reset() return end -- on the ground or going up
		if speed <= FAST and not braking then return end
		if root.Anchored or hum.SeatPart then return end
		if hub.flying and hub.flying() > 0 then return end -- Fly already lands softly

		local feet = hum.RigType == Enum.HumanoidRigType.R6 and 3 or hum.HipHeight + root.Size.Y / 2
		local reach = feet + math.max(20, speed * math.max(0.1, dt * 3))
		params.FilterDescendantsInstances = {char}
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -reach, 0), params)
		if not hit then
			braking = false
			return
		end
		braking = true
		if speed > SOFT then
			root.AssemblyLinearVelocity = Vector3.new(v.X, -SOFT, v.Z)
		end
		-- some games measure the height instead: restart the fall close to the ground
		if not done and root.Position.Y - hit.Position.Y - feet <= 8 then
			done = true
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
	end)

	ui.antiFall = item("TextButton", 32, "", red)
	setToggle(ui.antiFall, "Anti Fall Damage", on)
	press(ui.antiFall, function()
		on = not on
		reset()
		setToggle(ui.antiFall, "Anti Fall Damage", on)
	end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		on = false
		previous()
	end
end)

-- WASD Mode: joystick & jump as usual, but driven by the keyboard (W A S D + Space)
feature("WASD", function()
	local VIM
	pcall(function() VIM = game:GetService("VirtualInputManager") end)
	local on = false

	local active, walking, bound, pushing, jumping = false, false, false, false, false
	local moveDir, knobOffset = Vector3.zero, Vector2.zero
	local stickTouch, jumps, sent = nil, {}, {}
	local base, knob, knobHome, jumpArt, jumpScale, nativeFrame

	local padGui = Instance.new("ScreenGui")
	padGui.Name, padGui.ResetOnSpawn, padGui.Enabled = "AntiLagWASD", false, false
	padGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	padGui.DisplayOrder = 998 -- below the hub, so it does not cover the menu
	padGui.Parent = gui.Parent

	local function circle(parent, size, position, alpha)
		local f = make("Frame", parent, {Size = size, Position = position,
			BackgroundColor3 = white, BackgroundTransparency = alpha})
		f:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		return f
	end

	local function isPointer(i)
		return i.UserInputType == Enum.UserInputType.Touch
			or i.UserInputType == Enum.UserInputType.MouseButton1
	end

	-- Roblox hides the default joystick when a keyboard is detected, so we copy its look
	local function build()
		padGui:ClearAllChildren()
		stickTouch = nil
		table.clear(jumps)

		local pg = me:FindFirstChildOfClass("PlayerGui")
		local touch = pg and pg:FindFirstChild("TouchGui")
		nativeFrame = touch and touch:FindFirstChild("TouchControlFrame")
		if touch then
			padGui.IgnoreGuiInset = touch.IgnoreGuiInset
			pcall(function() padGui.ScreenInsets = touch.ScreenInsets end)
		end

		local screen = workspace.CurrentCamera.ViewportSize
		local small = math.min(screen.X, screen.Y) <= 500
		local s = small and 70 or 120

		-- classic joystick
		local native = nativeFrame and nativeFrame:FindFirstChild("ThumbstickFrame")
		if native and native:FindFirstChild("StickImage") then
			base = native:Clone()
		else
			base = Instance.new("Frame")
			base.BackgroundTransparency = 1
			base.Size = UDim2.fromOffset(s, s)
			base.Position = small and UDim2.new(0, s / 2 - 10, 1, -s - 20)
				or UDim2.new(0, s / 2, 1, -s * 1.75)
			outline(circle(base, UDim2.fromScale(1, 1), UDim2.new(), 0.85), white)
			local stick = circle(base, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.25, 0.25), 0.35)
			stick.Name = "StickImage"
		end
		base.Visible = true
		base.Parent = padGui
		knob = base:FindFirstChild("StickImage")
		knobHome = knob.Position

		local w, h = base.Size.X.Offset, base.Size.Y.Offset
		local area = make("TextButton", padGui, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = base.Position + UDim2.fromOffset(w / 2, h / 2),
			Size = UDim2.fromOffset(w * 2.2, h * 2.2), -- easy to reach with your thumb
			BackgroundTransparency = 1, Text = "", ZIndex = 5,
		})
		connect(area.InputBegan, function(i)
			if isPointer(i) and not stickTouch then stickTouch = i end
		end)

		-- jump button
		local nativeJump = nativeFrame and nativeFrame:FindFirstChild("JumpButton")
		if nativeJump then
			jumpArt = nativeJump:Clone()
			jumpArt.Visible = true
			jumpArt.Parent = padGui
		else
			jumpArt = make("TextButton", padGui, {
				Size = UDim2.fromOffset(s, s), Text = "▲", TextColor3 = white, TextSize = s * 0.4,
				Position = small and UDim2.new(1, -(s * 1.5 - 10), 1, -s - 20)
					or UDim2.new(1, -(s * 1.5 - 10), 1, -s * 1.75),
				BackgroundColor3 = dark, BackgroundTransparency = 0.5,
			})
			jumpArt:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
			outline(jumpArt, white)
		end
		connect(jumpArt.InputBegan, function(i)
			if isPointer(i) then jumps[i] = true end
		end)
		jumpScale = Instance.new("UIScale", jumpArt)
	end

	local function ended(i)
		return i.UserInputState == Enum.UserInputState.End
			or i.UserInputState == Enum.UserInputState.Cancel
	end

	-- real keyboard keys
	local function sendKeys(held)
		for _, name in ipairs({"W", "A", "S", "D", "Space"}) do
			local down = held[name] == true
			if down ~= (sent[name] == true) then
				sent[name] = down or nil
				local ok = VIM and pcall(function()
					VIM:SendKeyEvent(down, Enum.KeyCode[name], false, game)
				end)
				if not ok then result.Text = "Delta does not support real keys" end
			end
		end
	end

	-- walk direction is applied twice per frame so it does not stutter
	local function apply()
		if not active then return end
		local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		if jumping then hum.Jump = true end
		if moveDir.Magnitude > 0 then
			walking = true
			hum:Move(moveDir, true)
		elseif walking then
			walking = false
			hum:Move(Vector3.zero, false)
		end
	end

	local function update(dt)
		if nativeFrame then nativeFrame.Visible = false end

		local radius = math.max(1, base.AbsoluteSize.X / 2)
		local d = Vector2.zero
		if stickTouch and ended(stickTouch) then stickTouch = nil end
		if stickTouch then
			d = Vector2.new(stickTouch.Position.X, stickTouch.Position.Y)
				- (base.AbsolutePosition + base.AbsoluteSize / 2)
			if d.Magnitude > radius then d = d.Unit * radius end
		end
		-- the knob follows your finger, and returns to center smoothly
		knobOffset = stickTouch and d or knobOffset:Lerp(Vector2.zero, math.min(1, dt * 18))
		knob.Position = knobHome + UDim2.fromOffset(knobOffset.X, knobOffset.Y)

		local held = {}
		for i in pairs(jumps) do
			if ended(i) then jumps[i] = nil else held.Space = true end
		end
		jumpScale.Scale = held.Space and 0.92 or 1
		if afk or UIS:GetFocusedTextBox() then
			held, d = {}, Vector2.zero
		end

		-- different on/off limits, so keys do not flicker at the edge
		pushing = d.Magnitude / radius > (pushing and 0.12 or 0.18)
		local u = pushing and d.Unit or Vector2.zero
		held.W = u.Y < -(sent.W and 0.3 or 0.42)
		held.S = u.Y > (sent.S and 0.3 or 0.42)
		held.A = u.X < -(sent.A and 0.3 or 0.42)
		held.D = u.X > (sent.D and 0.3 or 0.42)
		sendKeys(held)
		jumping = held.Space == true

		-- the character follows your finger 360 degrees, with smooth turns
		local want = Vector3.new(u.X, 0, u.Y)
		if not pushing then
			moveDir = Vector3.zero
		elseif moveDir.Magnitude == 0 then
			moveDir = want
		else
			local blend = moveDir:Lerp(want, math.min(1, dt * 22))
			moveDir = blend.Magnitude > 0.1 and blend.Unit or want
		end

		local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		if seat and seat:IsA("VehicleSeat") then -- you can drive cars too
			local forward = (held.W and 1 or 0) - (held.S and 1 or 0)
			local side = (held.D and 1 or 0) - (held.A and 1 or 0)
			seat.ThrottleFloat, seat.SteerFloat = forward, side
			seat.Throttle, seat.Steer = forward, side
		end
		apply()
	end
	connect(RunService.Stepped, apply)

	local function start()
		active = true
		build()
		padGui.Enabled = true
		if not bound then
			RunService:BindToRenderStep("AntiLagWASD", Enum.RenderPriority.Input.Value + 1, update)
			bound = true
		end
	end
	local function stop()
		active = false
		if bound then
			RunService:UnbindFromRenderStep("AntiLagWASD")
			bound = false
		end
		stickTouch = nil
		table.clear(jumps)
		sendKeys({})
		moveDir, knobOffset, pushing, jumping = Vector3.zero, Vector2.zero, false, false
		if walking then
			walking = false
			local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum:Move(Vector3.zero, false) end
		end
		padGui.Enabled = false
		if nativeFrame then nativeFrame.Visible = true end
	end

	-- rebuild when the screen rotates
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		task.delay(0.3, function()
			if active and alive and not stickTouch and not next(jumps) then build() end
		end)
	end)

	ui.wasd = item("TextButton", 32, "", red)
	setToggle(ui.wasd, "Keyboard Controls", on)
	press(ui.wasd, function()
		on = not on
		if on then start() else stop() end
		setToggle(ui.wasd, "Keyboard Controls", on)
	end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		stop()
		padGui:Destroy()
		previous()
	end
end)

-- Floating Keys: any PC / laptop key as a round button (tap, hold or drag)
feature("FloatKeys", function()
	local VIM
	pcall(function() VIM = game:GetService("VirtualInputManager") end)
	local SIZE, HOLD = 54, 0.2 -- button size, seconds before a press becomes a hold
	local MOUSE = Enum.UserInputType.MouseButton1

	-- "KeyCodeName:Label" (no ":" = label is the same as the name)
	local GROUPS = {
		{"Letters", "A B C D E F G H I J K L M N O P Q R S T U V W X Y Z"},
		{"Numbers", "One:1 Two:2 Three:3 Four:4 Five:5 Six:6 Seven:7 Eight:8 Nine:9 Zero:0"},
		{"Main keys", "Escape:Esc Tab CapsLock:Caps LeftShift:Shift RightShift:R-Shift LeftControl:Ctrl "
			.. "RightControl:R-Ctrl LeftAlt:Alt RightAlt:R-Alt LeftSuper:Win RightSuper:R-Win Menu "
			.. "Space Return:Enter Backspace:Bksp"},
		{"Symbols", "Backquote:` Minus:- Equals:= LeftBracket:[ RightBracket:] BackSlash:\\ "
			.. "Semicolon:; Quote:' Comma:, Period:. Slash:/"},
		{"Arrows and navigation", "Up:↑ Down:↓ Left:← Right:→ Insert:Ins Delete:Del Home End "
			.. "PageUp:PgUp PageDown:PgDn Print:PrtSc ScrollLock:ScrLk Pause"},
		{"Function keys", "F1 F2 F3 F4 F5 F6 F7 F8 F9 F10 F11 F12"},
		{"Numpad", "NumLock:Num KeypadZero:N0 KeypadOne:N1 KeypadTwo:N2 KeypadThree:N3 KeypadFour:N4 "
			.. "KeypadFive:N5 KeypadSix:N6 KeypadSeven:N7 KeypadEight:N8 KeypadNine:N9 KeypadDivide:N/ "
			.. "KeypadMultiply:N* KeypadMinus:N- KeypadPlus:N+ KeypadPeriod:N. KeypadEnter:NEnt "
			.. "KeypadEquals:N="},
	}

	local codes, labels, names, groups = {}, {}, {}, {}
	for _, group in ipairs(GROUPS) do
		local keys = {}
		for word in group[2]:gmatch("%S+") do
			local name, label = word:match("^([^:]+):(.+)$")
			name, label = name or word, label or word
			local ok, code = pcall(function() return Enum.KeyCode[name] end)
			if ok and code then
				codes[name], labels[name] = code, label
				table.insert(names, name)
				table.insert(keys, name)
			end
		end
		table.insert(groups, {title = group[1], keys = keys})
	end

	local on = false
	local selected = {X = true} -- default: one key only
	local buttons, states, spots, chips = {}, {}, {}, {}

	local pad = Instance.new("ScreenGui")
	pad.Name, pad.ResetOnSpawn, pad.Enabled = "AntiLagKeys", false, false
	pad.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pad.DisplayOrder = 998 -- below the hub, so it does not cover the menu
	pad.Parent = gui.Parent

	local function send(name, down)
		local ok = VIM and pcall(function()
			VIM:SendKeyEvent(down, codes[name], false, game)
		end)
		if not ok then result.Text = "Delta does not support real keys" end
	end

	-- let go without pressing anything new
	local function release(name)
		local state = states[name]
		states[name] = nil
		if state and state.down then send(name, false) end
		if buttons[name] then buttons[name].BackgroundColor3 = dark end
	end

	-- finger lifted: a short touch that did not move is one key tap
	local function finish(name)
		local state = states[name]
		local tap = state and not state.down and not state.moved
		release(name)
		if not tap then return end
		send(name, true)
		local b = buttons[name]
		if b then b.BackgroundColor3 = accent end
		task.delay(0.06, function()
			send(name, false)
			if b then b.BackgroundColor3 = dark end
		end)
	end

	local function put(b, x, y)
		if gui.AbsoluteSize.X > 0 then
			place(b, x, y)
		else
			b.Position = UDim2.fromOffset(x, y)
		end
	end

	-- first empty place for a new key
	local function freeSpot()
		local screen = gui.AbsoluteSize
		local w, h = math.max(screen.X, 320), math.max(screen.Y, 320)
		local step = SIZE + 8
		local cols = math.clamp(math.floor((w - 16) / step), 1, 5)
		local right, top = math.floor((w + cols * step) / 2), math.floor(h * 0.3)
		for i = 0, 119 do
			local x, y = right - (i % cols + 1) * step, top + (i // cols) * step
			local free = true
			for _, b in pairs(buttons) do
				if math.abs(b.Position.X.Offset - x) < SIZE and math.abs(b.Position.Y.Offset - y) < SIZE then
					free = false
					break
				end
			end
			if free then return x, y end
		end
		return right - step, top
	end

	local function spawnKey(name)
		local label = labels[name]
		local b = make("TextButton", pad, {Size = UDim2.fromOffset(SIZE, SIZE), Text = label,
			TextColor3 = white, TextSize = utf8.len(label) > 2 and 13 or 22, Font = Enum.Font.GothamBold,
			BackgroundColor3 = dark, BackgroundTransparency = 0.3, AutoButtonColor = false})
		b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		outline(b, white)
		if spots[name] then
			put(b, spots[name][1], spots[name][2])
		else
			local x, y = freeSpot()
			put(b, x, y)
			spots[name] = {b.Position.X.Offset, b.Position.Y.Offset}
		end
		b.InputBegan:Connect(function(i)
			if states[name] or not (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == MOUSE) then
				return
			end
			local state = {finger = i, start = i.Position, origin = b.AbsolutePosition - gui.AbsolutePosition}
			states[name] = state
			task.delay(HOLD, function()
				-- still touching and not dragged: hold the key down like a real keyboard
				if not alive or states[name] ~= state or state.moved then return end
				if i.UserInputState == Enum.UserInputState.End
					or i.UserInputState == Enum.UserInputState.Cancel then return end
				state.down = true
				send(name, true)
				b.BackgroundColor3 = accent
			end)
		end)
		return b
	end

	connect(UIS.InputChanged, function(i)
		for name, state in pairs(states) do
			local finger = state.finger
			if i == finger or (finger.UserInputType == MOUSE
				and i.UserInputType == Enum.UserInputType.MouseMovement) then
				local d = i.Position - state.start
				local b = buttons[name]
				-- a held key needs a longer pull before it lets go and moves
				if d.Magnitude > (state.down and 30 or 8) then
					if state.down then
						send(name, false)
						state.down = false
						if b then b.BackgroundColor3 = dark end
					end
					state.moved = true
				end
				if state.moved and b then
					place(b, state.origin.X + d.X, state.origin.Y + d.Y)
					spots[name] = {b.Position.X.Offset, b.Position.Y.Offset}
				end
			end
		end
	end)
	connect(UIS.InputEnded, function(i)
		for name, state in pairs(states) do
			if i == state.finger or (i.UserInputType == MOUSE and state.finger.UserInputType == MOUSE) then
				if i.UserInputState == Enum.UserInputState.Cancel then release(name) else finish(name) end
			end
		end
	end)
	-- never leave a key stuck down
	connect(RunService.Heartbeat, function()
		for name, state in pairs(states) do
			local s = state.finger.UserInputState
			if s == Enum.UserInputState.End then
				finish(name)
			elseif s == Enum.UserInputState.Cancel then
				release(name)
			end
		end
	end)

	ui.floatKeys = item("TextButton", 36, "", red)
	setToggle(ui.floatKeys, "Floating Keys", on)

	-- key picker: opens below the switch with the down arrow
	local box = make("Frame", panel, {Size = UDim2.new(1, -18, 0, 32), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = 999})
	ui.keyPicker = box
	make("UIListLayout", box, {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder})
	local head = make("TextButton", box, {Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 1, Text = "",
		TextColor3 = white, TextSize = 13, Font = Enum.Font.GothamBold, BackgroundColor3 = blue,
		TextTruncate = Enum.TextTruncate.AtEnd})
	local list = make("Frame", box, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Visible = false, LayoutOrder = 2})

	local function paint()
		local picked = {}
		for _, name in ipairs(names) do
			if selected[name] then table.insert(picked, labels[name]) end
			if chips[name] then chips[name].BackgroundColor3 = selected[name] and accent or blue end
		end
		local shown = #picked == 0 and "none" or #picked <= 3 and table.concat(picked, " ")
			or (#picked .. " keys")
		head.Text = "Choose Keys: " .. shown .. "   " .. (list.Visible and "▲" or "▼")
	end

	local function rebuild()
		for name, b in pairs(buttons) do
			if not selected[name] then
				release(name)
				b:Destroy()
				buttons[name] = nil
			end
		end
		for _, name in ipairs(names) do
			if selected[name] and not buttons[name] then buttons[name] = spawnKey(name) end
		end
		paint()
	end

	local built = false
	local function buildList()
		built = true
		make("UIListLayout", list, {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder})
		for i, group in ipairs(groups) do
			make("TextLabel", list, {Size = UDim2.new(1, 0, 0, 18), LayoutOrder = i * 2 - 1,
				Text = group.title, TextColor3 = muted, TextSize = 11, Font = Enum.Font.GothamBold,
				BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left})
			local grid = make("Frame", list, {Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i * 2})
			make("UIGridLayout", grid, {CellSize = UDim2.fromOffset(44, 30),
				CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder})
			for j, name in ipairs(group.keys) do
				local chip = make("TextButton", grid, {Text = labels[name], TextColor3 = white, TextSize = 11,
					Font = Enum.Font.GothamBold, BackgroundColor3 = blue, LayoutOrder = j})
				chips[name] = chip
				press(chip, function()
					selected[name] = not selected[name] or nil
					rebuild()
				end)
			end
		end
	end

	press(head, function()
		if not built then buildList() end
		list.Visible = not list.Visible
		paint()
	end)

	press(ui.floatKeys, function()
		on = not on
		pad.Enabled = on
		if not on then
			for name in pairs(states) do release(name) end
		end
		setToggle(ui.floatKeys, "Floating Keys", on)
		result.Text = on and "Tap = press, hold = hold the key, drag = move" or "Floating Keys OFF"
	end)

	rebuild()

	-- keep the keys on screen when it rotates
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		task.delay(0.3, function()
			if not alive then return end
			for name, b in pairs(buttons) do
				if spots[name] then put(b, spots[name][1], spots[name][2]) end
			end
		end)
	end)

	-- remember the chosen keys and where you put them
	hub.values.floatKeys = {
		get = function()
			local picked = {}
			for _, name in ipairs(names) do
				if selected[name] then table.insert(picked, name) end
			end
			return {keys = picked, spots = spots}
		end,
		set = function(v)
			if type(v) ~= "table" then return end
			if type(v.spots) == "table" then
				for name, p in pairs(v.spots) do
					if codes[name] and type(p) == "table" and tonumber(p[1]) and tonumber(p[2]) then
						spots[name] = {tonumber(p[1]), tonumber(p[2])}
					end
				end
			end
			if type(v.keys) == "table" then
				table.clear(selected)
				for _, name in ipairs(v.keys) do
					if codes[name] then selected[name] = true end
				end
			end
			for name, b in pairs(buttons) do -- make them again at the saved spots
				release(name)
				b:Destroy()
				buttons[name] = nil
			end
			rebuild()
		end,
	}

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		for name in pairs(states) do release(name) end
		pad:Destroy()
		previous()
	end
end)

-- Movement Speed: type the walk speed you want
feature("Speed", function()
	local on, value = false, 32
	local hum, normal, applied

	ui.speed = item("TextButton", 32, "", red)
	setToggle(ui.speed, "Movement Speed", false)

	local row, down, up = stepper()
	ui.speedRow = row
	local box = make("TextBox", row, {
		Position = UDim2.fromOffset(34, 3), Size = UDim2.new(1, -68, 1, -6),
		Text = "", PlaceholderText = "Set walk speed", PlaceholderColor3 = muted,
		ClearTextOnFocus = true, TextColor3 = white, TextSize = 13,
		Font = Enum.Font.GothamBold, BackgroundColor3 = blue,
	})
	outline(box)

	local function change(v)
		value = math.clamp(math.floor(v), 1, 1000)
		box.Text = "Walk Speed: " .. value
	end
	change(value)

	-- give back the speed the game wanted
	local function restore()
		if hum and hum.Parent and hum.WalkSpeed > 0 then hum.WalkSpeed = normal end
		hum, normal, applied = nil, nil, nil
	end

	press(ui.speed, function()
		on = not on
		if not on then restore() end
		setToggle(ui.speed, "Movement Speed", on)
	end)
	press(down, function() change(value - 5) end)
	press(up, function() change(value + 5) end)

	-- typing a number also switches Movement Speed ON
	connect(box.FocusLost, function()
		local typed = tonumber(box.Text:match("%d+"))
		change(typed or value)
		if typed and not on then ui.handlers[ui.speed]() end
	end)

	connect(RunService.Heartbeat, function()
		if not on then return end
		local char = me.Character
		local h = char and char:FindFirstChildOfClass("Humanoid")
		if not h or h.WalkSpeed <= 0 then return end -- the game froze you on purpose
		if h ~= hum or h.WalkSpeed ~= applied then
			hum, normal = h, h.WalkSpeed -- new character, or the game changed it
		end
		h.WalkSpeed = value
		applied = h.WalkSpeed
	end)

	hub.values.walkSpeed = {
		get = function() return value end,
		set = function(v)
			if type(v) == "number" then change(v) end
		end,
	}

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		on = false
		restore()
		previous()
	end
end)

-- Fly (admin style): goes exactly where you look, lands softly
feature("Fly", function()
	local on, used, value = false, false, 50
	local landing = false -- gliding down after OFF, so there is no fall to hurt you
	local LAND = 30 -- top sideways speed while landing
	local hum, root -- your character
	local spot -- where Fly is holding you
	local holds = {} -- fingers holding + or - (fly speed)
	local lifts = {} -- fingers holding ▲ or ▼ (up / down)
	local controls -- reads the Roblox joystick / keyboard
	local pinned -- root that Fly anchored

	-- on-screen buttons (needed on phones)
	local pad = Instance.new("ScreenGui")
	pad.Name, pad.ResetOnSpawn, pad.Enabled = "AntiLagFly", false, false
	pad.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pad.DisplayOrder = 998 -- below the hub, so it does not cover the menu
	pad.Parent = gui.Parent

	local function round(text, size)
		local b = make("TextButton", pad, {Size = UDim2.fromOffset(size, size), Text = text,
			TextColor3 = white, TextSize = 20, Font = Enum.Font.GothamBold,
			BackgroundColor3 = dark, BackgroundTransparency = 0.3, AutoButtonColor = false})
		b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		outline(b, white)
		return b
	end
	local fastBtn, slowBtn, quick = round("+", 54), round("-", 54), round("✈", 46)
	local upBtn, downBtn = round("▲", 54), round("▼", 54)
	local speedTag = make("TextLabel", pad, {Size = UDim2.fromOffset(54, 20), Text = "",
		TextColor3 = white, TextSize = 13, Font = Enum.Font.GothamBold,
		BackgroundColor3 = dark, BackgroundTransparency = 0.3})

	-- keep the buttons clear of the jump button
	local function layout()
		local screen = workspace.CurrentCamera.ViewportSize
		local small = math.min(screen.X, screen.Y) <= 500
		local x, bottom = small and -70 or -137, small and 120 or 210
		speedTag.Position = UDim2.new(1, x, 1, -(bottom + 148))
		fastBtn.Position = UDim2.new(1, x, 1, -(bottom + 124))
		slowBtn.Position = UDim2.new(1, x, 1, -(bottom + 62))
		upBtn.Position = UDim2.new(1, x - 62, 1, -(bottom + 124))
		downBtn.Position = UDim2.new(1, x - 62, 1, -(bottom + 62))
		quick.Position = UDim2.new(1, x - 118, 1, -(bottom + 58))
	end

	-- joystick / WASD as the camera sees it: X = right, Z = back
	local function stick(cam)
		if controls == nil then
			local ok, found = pcall(function()
				return require(me.PlayerScripts.PlayerModule):GetControls()
			end)
			controls = ok and found or false
		end
		local move = Vector3.zero
		if controls then
			local ok, v = pcall(function() return controls:GetMoveVector() end)
			if ok and v then move = v end
		end
		-- WASD Mode draws its own joystick: read it from the character instead
		local own = ui.wasd and ui.wasd:GetAttribute("On")
		if move.Magnitude < 0.05 and (own or not controls) and hum.MoveDirection.Magnitude > 0.05 then
			local look = cam.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude > 0.01 then
				move = CFrame.lookAt(Vector3.zero, flat):VectorToObjectSpace(hum.MoveDirection)
			end
		end
		return move
	end

	-- joystick plus up / down (▲ ▼ buttons, jump button, Space/E and Q/Ctrl)
	local function input(cam)
		local move, lift = Vector3.zero, 0
		if not UIS:GetFocusedTextBox() then
			move = stick(cam)
			if hum.Jump then lift += 1 end
			hum.Jump = false -- the controls set it again while you keep holding jump
			if UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then lift += 1 end
			if UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then lift -= 1 end
		end
		for _, way in pairs(lifts) do lift += way end
		return move, math.clamp(lift, -1, 1)
	end

	-- the way the camera faces, kept level (works even when looking straight down)
	local function level(cam)
		return Vector3.yAxis:Cross(cam.CFrame.RightVector).Unit
	end

	-- joystick movement without up / down (landing)
	local function levelMove(cam, move)
		local dir = level(cam) * -move.Z + cam.CFrame.RightVector * move.X
		dir = Vector3.new(dir.X, 0, dir.Z)
		if dir.Magnitude > 1 then dir = dir.Unit end
		return dir
	end

	-- how high a root part is above its feet
	local function legs(h, r)
		if h.RigType == Enum.HumanoidRigType.R6 then return 3 end
		return h.HipHeight + r.Size.Y / 2
	end

	-- distance from your root part down to the ground (players do not count)
	local function ground()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local skip = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then table.insert(skip, p.Character) end
		end
		params.FilterDescendantsInstances = skip
		params.RespectCanCollide = true
		local hit = workspace:Raycast(root.Position + Vector3.new(0, 1, 0), Vector3.new(0, -3000, 0), params)
		if not hit then return nil end
		return root.Position.Y - hit.Position.Y
	end

	local function clearance()
		return legs(hum, root) + 0.5
	end

	-- never push into a wall or floor (that can shove you under the map) or sink into the void
	local function safe(v)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {me.Character}
		params.RespectCanCollide = true
		for _ = 1, 3 do -- wall, floor and corner
			if v.Magnitude < 0.1 then break end
			local way = v.Unit
			local margin = 2 + math.abs(way.Y) * (clearance() - 2)
			local hit = workspace:Raycast(root.Position, way * (margin + v.Magnitude * 0.1), params)
			if not hit then break end
			local into = -v:Dot(hit.Normal)
			local allowed = math.max(0, hit.Distance - margin) * 10
			if into <= allowed then break end
			v += hit.Normal * (into - allowed) -- slow down and slide along it
		end
		if root.Position.Y < workspace.FallenPartsDestroyHeight + 30 and v.Y < 40 then
			v = Vector3.new(v.X, 40, v.Z) -- too close to the void: go back up
		end
		return v
	end

	local function release()
		if pinned then
			if pinned.Parent then pinned.Anchored = false end
			pinned = nil
		end
	end

	local function detach()
		release()
		if not hum then return end
		if hum and hum.Parent then
			hum.PlatformStand = false
			if not hum.SeatPart and hum.Health > 0 then
				if root and root.Parent then
					root.AssemblyLinearVelocity = Vector3.zero
					root.AssemblyAngularVelocity = Vector3.zero
				end
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end
		hum, root, spot = nil, nil, nil
	end

	local function engage(h, r)
		hum, root, spot = h, r, nil
	end

	ui.fly = item("TextButton", 36, "", red)

	local function paint()
		setToggle(ui.fly, "Flight Mode", on)
		fastBtn.Visible, slowBtn.Visible, speedTag.Visible = on, on, on
		upBtn.Visible, downBtn.Visible = on, on
		quick.BackgroundColor3 = on and accent or dark
		pad.Enabled = on -- all Fly buttons (plane too) show only while Flight Mode is ON
	end

	-- stop right now, wherever you are
	local function stop()
		on, landing = false, false
		table.clear(holds)
		table.clear(lifts)
		detach()
		paint()
	end

	-- OFF while in the air: glide down first, so there is no fall damage
	local function land()
		on = false
		table.clear(holds)
		table.clear(lifts)
		if root and root.Parent then
			local d = ground()
			if not d or d > clearance() + 3 then
				landing = true
				result.Text = "Landing softly, so no fall damage"
				paint()
				return
			end
		end
		stop()
		result.Text = "Flight Mode OFF"
	end

	-- Move without anchoring the character root. Anchoring can prevent the
	-- client from smoothly updating character movement in some experiences.
	local function slide(v, rotation, dt)
		if not root or not root.Parent then return end
		if pinned ~= root then
			pinned = root
			spot = root.Position
		end

		-- If another game system anchors the character, do not fight that system.
		if root.Anchored then
			spot = root.Position
			return
		end

		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero

		-- Re-sync after a respawn, teleport, or server correction so movement
		-- does not keep trying to travel from an outdated position.
		if not spot or (root.Position - spot).Magnitude > 8 then
			spot = root.Position
		end

		local nextSpot = spot + v * math.min(dt, 1 / 20)
		spot = nextSpot
		root.CFrame = rotation + nextSpot
	end

	-- admin fly: go exactly where you look; let go and you hang in the air
	local function steer(dt)
		local cam = workspace.CurrentCamera
		local move, lift = input(cam)
		local dir = cam.CFrame.LookVector * -move.Z + cam.CFrame.RightVector * move.X
			+ Vector3.new(0, lift, 0)
		if dir.Magnitude > 1 then dir = dir.Unit end
		slide(safe(dir * value), cam.CFrame.Rotation, dt) -- your body follows the camera
	end

	local function glide(dt)
		local d = ground()
		if d and d <= clearance() + 0.5 then
			stop()
			result.Text = "Landed safely"
			return
		end
		local cam = workspace.CurrentCamera
		local move = input(cam)
		local fall = 0
		if d then
			fall = math.clamp((d - clearance()) * 2, 8, 70)
		else
			result.Text = "No ground below: steer over land"
		end
		slide(safe(levelMove(cam, move) * math.min(value, LAND)) + Vector3.new(0, -fall, 0),
			CFrame.lookAt(Vector3.zero, level(cam)), dt)
	end

	local function setFly(state)
		if not state then land() return end
		if hub.stopSit then hub.stopSit() end
		on, used, landing = true, true, false
		local h = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		if h and h.SeatPart then
			h.Sit = false
			h:ChangeState(Enum.HumanoidStateType.Jumping)
		end
		result.Text = "Flight Mode ON: look where you want to go, ▲ / ▼ = up / down, + / - = speed"
		paint()
	end

	press(ui.fly, function() setFly(not on) end)

	local row, down, up = stepper()
	ui.flyRow = row
	local box = make("TextBox", row, {
		Position = UDim2.fromOffset(34, 3), Size = UDim2.new(1, -68, 1, -6),
		Text = "", PlaceholderText = "Set flight speed", PlaceholderColor3 = muted,
		ClearTextOnFocus = true, TextColor3 = white, TextSize = 13,
		Font = Enum.Font.GothamBold, BackgroundColor3 = blue,
	})
	outline(box)

	local function change(v)
		value = math.clamp(math.floor(v), 10, 500)
		box.Text = "Flight Speed: " .. value
		speedTag.Text = tostring(value)
	end
	change(value)
	press(down, function() change(value - 10) end)
	press(up, function() change(value + 10) end)
	connect(box.FocusLost, function()
		change(tonumber(box.Text:match("%d+")) or value)
	end)

	-- + / - = fly speed: tap for one step, hold to keep changing
	local function hold(button, step)
		connect(button.InputBegan, function(i)
			if i.UserInputType == Enum.UserInputType.Touch
				or i.UserInputType == Enum.UserInputType.MouseButton1 then
				change(value + step)
				holds[i] = {step = step, at = os.clock() + 0.4}
			end
		end)
	end
	hold(fastBtn, 10)
	hold(slowBtn, -10)

	-- ▲ / ▼ = hold to go up / down
	local function lifter(button, way)
		connect(button.InputBegan, function(i)
			if i.UserInputType == Enum.UserInputType.Touch
				or i.UserInputType == Enum.UserInputType.MouseButton1 then
				lifts[i] = way
			end
		end)
	end
	lifter(upBtn, 1)
	lifter(downBtn, -1)

	connect(UIS.InputEnded, function(i) holds[i], lifts[i] = nil, nil end)

	-- quick ON/OFF without opening the menu (you can drag it)
	draggable(quick, quick, function()
		beep()
		setFly(not on)
	end)
	-- PC: press F (works after you have turned Fly on once)
	connect(UIS.InputBegan, function(i, processed)
		if used and not processed and i.KeyCode == Enum.KeyCode.F and not UIS:GetFocusedTextBox() then
			setFly(not on)
		end
	end)

	local function ended(finger)
		local state = finger.UserInputState
		return state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel
	end

	connect(RunService.Heartbeat, function(dt)
		if not (on or landing) then return end
		for finger in pairs(lifts) do
			if ended(finger) then lifts[finger] = nil end
		end
		for finger, held in pairs(holds) do
			if ended(finger) then
				holds[finger] = nil
			elseif os.clock() >= held.at then
				held.at = os.clock() + 0.1
				change(value + held.step)
			end
		end
		local char = me.Character
		local h = char and char:FindFirstChildOfClass("Humanoid")
		local r = char and char:FindFirstChild("HumanoidRootPart")
		if not (h and r) or h.Health <= 0 then
			stop() -- died or respawning: Fly goes OFF, so you do not die again and again
			result.Text = "Flight Mode OFF: you respawned"
			return
		end
		if h.SeatPart then
			if landing then stop() else detach() end -- sitting: you fly again afterwards
			return
		end
		if r ~= root or h ~= hum then
			if landing then stop() return end
			detach() -- new character
			engage(h, r)
		end
		h.PlatformStand = true
		if landing then
			glide(dt)
		else
			steer(dt)
		end
	end)

	layout()
	paint()
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		task.delay(0.3, function()
			if alive then layout() end
		end)
	end)

	hub.flying = function() return (on or landing) and value or 0 end
	hub.stopFly = function()
		if on or landing then
			stop()
			result.Text = "Flight Mode OFF"
		end
	end
	hub.values.flySpeed = {
		get = function() return value end,
		set = function(v)
			if type(v) == "number" then change(v) end
		end,
	}

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		on, landing = false, false
		detach()
		pad:Destroy()
		previous()
	end
end)

-- Sit on Head: pick a player and sit on their head
feature("Ride", function()
	local choice, sitting = nil, nil -- chosen player (nil = nearest), whose head you are on
	local ghosted = {}

	local row, back, forward = stepper()
	ui.targetRow = row
	back.Text, forward.Text = "<", ">"
	ui.headsit = item("TextButton", 36, "", red)

	local function others()
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= me then table.insert(list, p) end
		end
		table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
		return list
	end

	local function nearest()
		local mine = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local best, distance = nil, math.huge
		for _, p in ipairs(others()) do
			local theirs = rootOf(p)
			if mine and theirs then
				local d = (theirs.Position - mine.Position).Magnitude
				if d < distance then best, distance = p, d end
			end
		end
		return best
	end

	local function paint()
		local who = sitting or choice
		row.Text = "Target: " .. (who and who.DisplayName or "Nearest")
		setToggle(ui.headsit, "Head Ride", sitting ~= nil)
	end

	local function solid()
		for part in pairs(ghosted) do
			if part.Parent then part.CanCollide = true end
		end
		table.clear(ghosted)
	end

	local function stand(hop)
		if not sitting then return end
		sitting = nil
		solid()
		local h = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		if h and h.Health > 0 then
			h.Sit = false
			if hop then h:ChangeState(Enum.HumanoidStateType.Jumping) end
		end
		paint()
	end

	local function sit(player)
		if not (player and player.Character and player.Character:FindFirstChild("Head")) then
			result.Text = "Head Ride: no player found"
			return
		end
		if hub.stopFly then hub.stopFly() end
		sitting = player
		result.Text = "Riding " .. player.DisplayName .. ": jump to get off"
		paint()
	end

	press(ui.headsit, function()
		if sitting then stand(true) else sit(choice or nearest()) end
	end)

	local function cycle(step)
		local list = others()
		local index = (choice and table.find(list, choice) or 0) + step
		choice = list[index % (#list + 1)] -- 0 = the nearest player
		-- already riding: move over to the new player
		if choice and sitting then sit(choice) end
		paint()
	end
	press(back, function() cycle(-1) end)
	press(forward, function() cycle(1) end)

	connect(RunService.Heartbeat, function()
		if not sitting then return end
		local char = me.Character
		local h = char and char:FindFirstChildOfClass("Humanoid")
		local r = char and char:FindFirstChild("HumanoidRootPart")
		if not (h and r) or h.Health <= 0 then stand() return end
		local them = sitting.Character
		local head = them and them:FindFirstChild("Head")
		local theirs = them and them:FindFirstChild("HumanoidRootPart")
		if not (head and theirs) then return end -- they are respawning: wait
		h.Sit = true
		local look = theirs.CFrame.LookVector
		local face = Vector3.new(look.X, 0, look.Z)
		if face.Magnitude < 0.01 then face = Vector3.new(0, 0, -1) end
		local spot = head.Position + Vector3.new(0, head.Size.Y / 2 + 1.4, 0)
		r.CFrame = CFrame.lookAt(spot, spot + face)
		local v = theirs.AssemblyLinearVelocity
		if v.Magnitude > 100 then v = v.Unit * 100 end -- never look like a fling
		r.AssemblyLinearVelocity = v
		r.AssemblyAngularVelocity = Vector3.zero
	end)

	-- you do not push the player you sit on (on your screen)
	connect(RunService.Stepped, function()
		if not (sitting and me.Character) then return end
		for _, v in ipairs(me.Character:GetDescendants()) do
			if v:IsA("BasePart") and v.CanCollide then
				v.CanCollide = false
				ghosted[v] = true
			end
		end
	end)

	connect(UIS.JumpRequest, function()
		if sitting then stand(true) end
	end)

	connect(Players.PlayerRemoving, function(p)
		if p == choice then choice = nil end
		if p == sitting then stand(true) end
		paint()
	end)

	hub.riding = function() return sitting ~= nil end
	hub.stopSit = function() stand() end
	paint()

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		stand()
		previous()
	end
end)

-- Spectate Pro: mini window + fullscreen
feature("Spectate", function()
	local full, savedType, smooth = false, nil, nil
	local yaw, pitch, dist, pinchFrom = 0, -0.3, 15, 15
	local drag, lastPos
	local scene, center
	local actors, npcs, token, builtAt, npcAt = {}, {}, 0, 0, 0
	local Touch, Mouse = Enum.UserInputType.Touch, Enum.UserInputType.MouseButton1

	local function btn(parent, text, x, y, w, color, fn)
		local b = make("TextButton", parent, {Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, 30), Text = text, TextColor3 = white, TextSize = 13,
			Font = Enum.Font.GothamBold, BackgroundColor3 = color})
		press(b, fn)
		return b
	end
	local function label(parent, props)
		local o = make("TextLabel", parent, {Text = "", TextColor3 = white, TextSize = 11,
			Font = Enum.Font.GothamBold, BackgroundTransparency = 1})
		for k, v in pairs(props) do o[k] = v end
		return o
	end

	-- Mini window
	local mini = make("Frame", gui, {Position = UDim2.new(1, -232, 0, 40),
		Size = UDim2.fromOffset(220, 212), BackgroundColor3 = dark, Visible = false, Active = true, ZIndex = 5})
	outline(mini, accent)
	local title = make("TextButton", mini, {Position = UDim2.fromOffset(4, 4),
		Size = UDim2.fromOffset(132, 30), Text = "", TextColor3 = white, TextSize = 12,
		Font = Enum.Font.GothamBold, BackgroundColor3 = blue, AutoButtonColor = false,
		TextTruncate = Enum.TextTruncate.AtEnd})
	draggable(title, mini)
	local view = make("ViewportFrame", mini, {Position = UDim2.fromOffset(4, 38),
		Size = UDim2.fromOffset(212, 136), BackgroundColor3 = Color3.fromRGB(95, 130, 180),
		Ambient = Color3.fromRGB(170, 170, 170), LightColor = white,
		LightDirection = Vector3.new(-1, -2, -1)})
	local cam = Instance.new("Camera")
	cam.Parent = view
	view.CurrentCamera = cam
	local pad = make("TextButton", mini, {Position = view.Position, Size = view.Size,
		Text = "", BackgroundTransparency = 1, ZIndex = 2})
	local info = label(mini, {Position = UDim2.fromOffset(8, 154), Size = UDim2.fromOffset(204, 18),
		BackgroundColor3 = dark, BackgroundTransparency = 0.3, ZIndex = 3})

	-- Fullscreen control bar
	local fsBar = make("Frame", gui, {AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 30), Size = UDim2.fromOffset(340, 38),
		BackgroundColor3 = dark, BackgroundTransparency = 0.25, Visible = false, ZIndex = 5})
	local fsText = label(fsBar, {Position = UDim2.fromOffset(40, 3), Size = UDim2.fromOffset(178, 32),
		TextTruncate = Enum.TextTruncate.AtEnd})

	-- Copies for the mini window
	local function strip(part)
		local ok, copy = pcall(part.Clone, part)
		if not (ok and copy) then return nil end
		for _, c in ipairs(copy:GetChildren()) do
			if not (c:IsA("DataModelMesh") or c:IsA("Decal") or c:IsA("SurfaceAppearance")) then
				c:Destroy()
			end
		end
		copy.Anchored = true
		return copy
	end

	local function removeActor(char)
		actors[char].model:Destroy()
		actors[char] = nil
	end

	local function clearMini()
		token += 1
		if scene then scene:Destroy() end
		for char in pairs(actors) do removeActor(char) end
		scene, center, npcs, npcAt = nil, nil, {}, 0
	end

	-- NPC models (not part of the map)
	local function isActor(m)
		return m ~= nil and (m:FindFirstChildOfClass("Humanoid") ~= nil
			or m:FindFirstChildOfClass("AnimationController") ~= nil)
			and #m:GetDescendants() <= 300
	end

	-- live copy of one player / NPC
	local function buildActor(char)
		local model, links = Instance.new("Model"), {}
		local hum = Instance.new("Humanoid")
		local real = char:FindFirstChildOfClass("Humanoid")
		if real then hum.RigType = real.RigType end
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.Parent = model
		for _, c in ipairs(char:GetChildren()) do
			if c:IsA("Clothing") or c:IsA("ShirtGraphic") or c:IsA("BodyColors")
				or c:IsA("CharacterMesh") then
				local ok, copy = pcall(c.Clone, c)
				if ok and copy then copy.Parent = model end
			end
		end
		for _, v in ipairs(char:GetDescendants()) do
			if v:IsA("BasePart") and (v.Name ~= "HumanoidRootPart" or v.Transparency < 1) then
				local copy = strip(v)
				if copy then
					copy.Parent = model
					table.insert(links, {v, copy})
				end
			end
		end
		model.Parent = view
		return {model = model, links = links, count = #char:GetChildren()}
	end

	-- players + NPCs within 60 studs of the target (max 15 closest)
	local function updateActors(target, pos)
		if os.clock() - npcAt > 1.5 then
			npcAt, npcs = os.clock(), {}
			for _, v in ipairs(workspace:GetPartBoundsInRadius(pos, 60)) do
				local m = v:FindFirstAncestorOfClass("Model")
				if m and not npcs[m] and not Players:GetPlayerFromCharacter(m) and isActor(m) then
					npcs[m] = true
				end
			end
		end
		local list = {}
		local function consider(char, part)
			if char and char.Parent and part then
				local d = char == target and -1 or (part.Position - pos).Magnitude
				if d <= 60 then table.insert(list, {char, d}) end
			end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			consider(p.Character or workspace:FindFirstChild(p.Name), rootOf(p))
		end
		for m in pairs(npcs) do
			consider(m, m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				or m:FindFirstChildWhichIsA("BasePart"))
		end
		table.sort(list, function(x, y) return x[2] < y[2] end)
		local keep = {}
		for i = 1, math.min(#list, 15) do
			local char = list[i][1]
			keep[char] = true
			local actor = actors[char]
			if not actor or actor.count ~= #char:GetChildren() then
				if actor then removeActor(char) end
				local ok, made = pcall(buildActor, char)
				if ok then actors[char] = made end
			end
		end
		for char in pairs(actors) do
			if not keep[char] then removeActor(char) end
		end
	end

	-- surrounding map (max 300 parts, built gradually to avoid lag)
	local function buildScene(pos)
		token += 1
		local mine = token
		center, builtAt = pos, os.clock()
		task.spawn(function()
			local skip = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p.Character then table.insert(skip, p.Character) end
			end
			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = skip
			local found = {}
			for _, v in ipairs(workspace:GetPartBoundsInRadius(pos, 60, params)) do
				if not v:IsA("Terrain") and v.Transparency < 1
					and not isActor(v:FindFirstAncestorOfClass("Model")) then
					table.insert(found, v)
				end
			end
			table.sort(found, function(a, b) return a.Size.Magnitude > b.Size.Magnitude end)
			local model, t = Instance.new("Model"), os.clock()
			for i = 1, math.min(#found, 300) do
				if mine ~= token or not alive then model:Destroy() return end
				local copy = strip(found[i])
				if copy then copy.Parent = model end
				if os.clock() - t > 0.003 then
					task.wait()
					t = os.clock()
				end
			end
			if mine ~= token then model:Destroy() return end
			if scene then scene:Destroy() end
			scene = model
			model.Parent = view
		end)
	end

	-- Camera
	local function orbit(root, dt)
		local target = root.Position + Vector3.new(0, 2, 0)
		if not smooth or (smooth - target).Magnitude > 30 then smooth = target end
		smooth = smooth:Lerp(target, math.min(1, dt * 20))
		return CFrame.new(smooth) * CFrame.fromOrientation(pitch, yaw, 0) * CFrame.new(0, 0, dist)
	end

	local function follow(dt)
		local main = workspace.CurrentCamera
		local root = viewing and rootOf(viewing)
		if not (main and root) then return end
		main.CameraType = Enum.CameraType.Scriptable
		main.CFrame = orbit(root, dt)
		main.Focus = CFrame.new(smooth)
	end

	local function release()
		full, fsBar.Visible = false, false
		if not savedType then return end
		RunService:UnbindFromRenderStep("SpectateFull")
		local main = workspace.CurrentCamera
		local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		main.CameraType = savedType
		if hum then main.CameraSubject = hum end
		savedType = nil
	end

	local function setFull(on)
		if not viewing then return end
		if on and not full then
			savedType = workspace.CurrentCamera.CameraType
			full, smooth = true, nil
			mini.Visible, fsBar.Visible = false, true
			windowOpen, window.Visible = false, false
			clearMini()
			RunService:BindToRenderStep("SpectateFull", Enum.RenderPriority.Camera.Value + 1, follow)
		elseif not on then
			release()
			mini.Visible = true
		end
	end

	local function describe()
		if not viewing then return end
		local name = streaming and "Player" or viewing.DisplayName
		local hum = viewing.Character and viewing.Character:FindFirstChildOfClass("Humanoid")
		local root, my = rootOf(viewing), rootOf(me)
		local text = "Not loaded (too far)"
		if root then
			text = hum and ("HP %d"):format(hum.Health) or "HP -"
			if my then
				text ..= (" | %d studs"):format((root.Position - my.Position).Magnitude)
			end
		end
		title.Text, info.Text = name, text
		fsText.Text = name .. "\n" .. text
	end

	-- replace the old "view player" function
	look = function(p)
		local root = rootOf(p)
		if not root then return false end
		if viewing == p then return true end
		viewing, smooth = p, nil
		yaw = select(2, root.CFrame:ToOrientation()) -- start from behind the player
		clearMini()
		if not full then mini.Visible = true end
		describe()
		return true
	end

	stopView = function()
		viewing, drag = nil, nil
		release()
		mini.Visible = false
		clearMini()
	end

	local function step(dir)
		local list, at = {}, 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= me and rootOf(p) then
				table.insert(list, p)
				if p == viewing then at = #list end
			end
		end
		if #list > 0 then look(list[(at - 1 + dir) % #list + 1]) end
	end

	local function zoom(value) dist = math.clamp(value, 4, 200) end

	-- Buttons
	btn(mini, "FULL", 140, 4, 44, accent, function() setFull(true) end)
	btn(mini, "X", 188, 4, 28, red, function() stopView() ui.showHub(true) end)
	btn(mini, "◀", 4, 178, 50, blue, function() step(-1) end)
	btn(mini, "−", 58, 178, 50, blue, function() zoom(dist * 1.3) end)
	btn(mini, "+", 112, 178, 50, blue, function() zoom(dist / 1.3) end)
	btn(mini, "▶", 166, 178, 50, blue, function() step(1) end)
	btn(fsBar, "◀", 3, 4, 34, blue, function() step(-1) end)
	btn(fsBar, "▶", 222, 4, 34, blue, function() step(1) end)
	btn(fsBar, "Mini", 260, 4, 40, accent, function() setFull(false) end)
	btn(fsBar, "X", 303, 4, 34, red, function() stopView() ui.showHub(true) end)

	-- Drag to rotate, pinch / scroll to zoom
	connect(pad.InputBegan, function(i)
		if i.UserInputType == Touch or i.UserInputType == Mouse then
			drag, lastPos = i, i.Position
		end
	end)
	connect(UIS.InputBegan, function(i, used)
		if full and not used and (i.UserInputType == Touch
			or i.UserInputType == Enum.UserInputType.MouseButton2) then
			drag, lastPos = i, i.Position
		end
	end)
	connect(UIS.InputChanged, function(i, used)
		if drag and (i == drag or (drag.UserInputType ~= Touch
			and i.UserInputType == Enum.UserInputType.MouseMovement)) then
			local d = i.Position - lastPos
			if d.Magnitude == 0 then d = i.Delta end
			lastPos = i.Position
			yaw -= d.X * 0.008
			pitch = math.clamp(pitch - d.Y * 0.008, -1.4, 1.4)
		elseif full and not used and i.UserInputType == Enum.UserInputType.MouseWheel then
			zoom(dist * (1 - i.Position.Z * 0.15))
		end
	end)
	connect(UIS.InputEnded, function(i)
		if drag and (i == drag or (drag.UserInputType ~= Touch
			and i.UserInputType == drag.UserInputType)) then
			drag = nil
		end
	end)
	connect(UIS.TouchPinch, function(_, scale, _, state, used)
		if used or not full then return end
		if state == Enum.UserInputState.Begin then pinchFrom = dist end
		drag = nil
		zoom(pinchFrom / math.max(scale, 0.05))
	end)

	connect(RunService.RenderStepped, function(dt)
		if not (viewing and mini.Visible) then return end
		local root = rootOf(viewing)
		if not root then return end
		for _, actor in pairs(actors) do
			for _, l in ipairs(actor.links) do
				l[2].CFrame = l[1].CFrame
				l[2].Transparency = l[1].Transparency
			end
		end
		cam.CFrame = orbit(root, dt)
	end)

	task.spawn(function()
		while alive do
			task.wait(0.3)
			if not viewing then
				if mini.Visible or full then stopView() end
			elseif afk or not viewing.Parent then
				stopView()
			else
				pcall(describe)
				local root = mini.Visible and rootOf(viewing)
				if root then
					local char = viewing.Character or root.Parent
					pcall(updateActors, char, root.Position)
					if not center or ((root.Position - center).Magnitude > 30
						and os.clock() - builtAt > 1) then
						buildScene(root.Position)
					end
				end
			end
		end
	end)

	press(stopBtn, function() stopView() end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		stopView()
		previous()
	end
end)

-- Anti Stuck: get moving again when a script leaves the character stuck
feature("AntiStuck", function()
	local MOVERS = {BodyVelocity = true, BodyPosition = true, BodyGyro = true, BodyAngularVelocity = true,
		BodyForce = true, BodyThrust = true, RocketPropulsion = true, AlignPosition = true,
		AlignOrientation = true, LinearVelocity = true, AngularVelocity = true, VectorForce = true}
	local on = true
	local char, native, scanned = nil, {}, false -- movers the game itself put on you
	local speed, jumpPower, jumpHeight = 16, 50, 7.2 -- last normal values
	local safe, recent, recentAt = nil, nil, 0 -- places where you could walk
	local lastPos, stuckFor, lastTap = nil, 0, -10
	local fingers = {} -- touches on the joystick side of the screen

	pcall(function()
		local starter = game:GetService("StarterPlayer")
		if (starter.CharacterWalkSpeed or 0) > 0 then speed = starter.CharacterWalkSpeed end
	end)

	local function body()
		local c = me.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local root = c and c:FindFirstChild("HumanoidRootPart")
		return c, hum, root
	end

	local function adopt(c)
		char, native, scanned = c, {}, false
		safe, recent, lastPos, stuckFor = nil, nil, nil, 0
		task.delay(2, function()
			if char ~= c then return end
			for _, v in ipairs(c:GetDescendants()) do
				if MOVERS[v.ClassName] then native[v] = true end
			end
			scanned = true
		end)
	end

	-- a flying / holding force that the game did not put there
	local function foreign(v)
		return MOVERS[v.ClassName] == true and scanned and not native[v]
	end

	local function embedded(c, root)
		local ok, inside = pcall(function()
			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {c}
			for _, part in ipairs(workspace:GetPartBoundsInBox(root.CFrame, root.Size * 0.5, params)) do
				if part.CanCollide then return true end
			end
			return false
		end)
		return ok and inside
	end

	local function cameraHeld()
		return not viewing and workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable
	end

	-- is something really holding the character? (walking into a wall is not)
	local function problem(c, hum, root)
		if hum.PlatformStand or (hum.Sit and not hum.SeatPart) or hum.WalkSpeed <= 0 then return true end
		local state = hum:GetState()
		if state == Enum.HumanoidStateType.Physics or state == Enum.HumanoidStateType.Ragdoll
			or state == Enum.HumanoidStateType.PlatformStanding
			or state == Enum.HumanoidStateType.FallingDown then
			return true
		end
		for _, v in ipairs(c:GetDescendants()) do
			if (v:IsA("BasePart") and v.Anchored) or foreign(v) then return true end
		end
		return embedded(c, root)
	end

	local function enableControls()
		pcall(function()
			require(me.PlayerScripts.PlayerModule):GetControls():Enable()
		end)
	end

	local function airborne()
		return (hub.flying ~= nil and hub.flying() > 0) or (hub.riding ~= nil and hub.riding())
	end

	local function free(withCamera)
		if hub.stopSit then hub.stopSit() end
		if hub.stopFly then hub.stopFly() end -- land first
		local c, hum, root = body()
		if not (hum and root and hum.Health > 0) then return false end
		for _, v in ipairs(c:GetDescendants()) do
			if v:IsA("BasePart") then
				if v.Anchored then v.Anchored = false end
			elseif foreign(v) then
				v:Destroy()
			end
		end
		hum.PlatformStand, hum.Sit, hum.AutoRotate = false, false, true
		if hum.WalkSpeed <= 0 then hum.WalkSpeed = speed end
		if hum.JumpPower <= 0 then hum.JumpPower = jumpPower end
		if hum.JumpHeight <= 0 then hum.JumpHeight = jumpHeight end
		for _, name in ipairs({"Running", "Jumping", "GettingUp", "Freefall", "Landed", "Climbing", "Swimming"}) do
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType[name], true) end)
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		enableControls()
		if withCamera and cameraHeld() then
			workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			workspace.CurrentCamera.CameraSubject = hum
		end
		return true
	end

	-- back to where you could walk, or a little higher
	local function escape(root)
		local spot = safe or recent
		if spot then
			root.CFrame = spot
		else
			root.CFrame += Vector3.new(0, 6, 0)
		end
	end

	-- trying to walk? (joystick, finger on the joystick side, or keys)
	local function trying(hum)
		if hum.MoveDirection.Magnitude > 0.1 or next(fingers) then return true end
		for _, key in ipairs({"W", "A", "S", "D"}) do
			if UIS:IsKeyDown(Enum.KeyCode[key]) and not UIS:GetFocusedTextBox() then return true end
		end
		return false
	end

	connect(UIS.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch then return end
		local size, p = workspace.CurrentCamera.ViewportSize, i.Position
		local a, s = window.AbsolutePosition, window.AbsoluteSize
		local onHub = window.Visible and p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
		if not onHub and p.X < size.X * 0.4 and p.Y > size.Y * 0.4 then fingers[i] = true end
	end)
	connect(UIS.InputEnded, function(i) fingers[i] = nil end)

	task.spawn(function()
		while alive do
			local dt = task.wait(0.25)
			pcall(function()
				local c, hum, root = body()
				if c and c ~= char then adopt(c) end
				if not (hum and root and hum.Health > 0) then return end
				local pos = root.Position
				local moved = lastPos and (pos - lastPos).Magnitude or 1
				lastPos = pos
				if moved > 0.4 then
					stuckFor = 0
					local flying = airborne()
					if not flying and not root.Anchored and hum.WalkSpeed > 0 then
						-- do not remember the Movement Speed value as normal
						if not (ui.speed and ui.speed:GetAttribute("On")) then speed = hum.WalkSpeed end
						if hum.JumpPower > 0 then jumpPower = hum.JumpPower end
						if hum.JumpHeight > 0 then jumpHeight = hum.JumpHeight end
						if hum.FloorMaterial ~= Enum.Material.Air and os.clock() - recentAt > 2 then
							safe, recent, recentAt = recent, root.CFrame, os.clock()
						end
					end
					return
				end
				-- Fake Lag freezes you on purpose; Fly/Ride have their own control
				local faking = ui.fakeLag and ui.fakeLag:GetAttribute("On")
				local flying = airborne()
				if not on or faking or flying or hum.SeatPart or not trying(hum) then
					stuckFor = 0
					return
				end
				stuckFor += dt
				if stuckFor < 1.5 then return end
				stuckFor = 0
				if problem(c, hum, root) then
					local inWall = embedded(c, root)
					free(false)
					if inWall then escape(root) end
					result.Text = "Auto Unstuck: character freed"
				elseif hum.MoveDirection.Magnitude < 0.1 then
					enableControls() -- a script switched the joystick off
				end
			end)
		end
	end)

	ui.antiStuck = item("TextButton", 36, "", blue)
	setToggle(ui.antiStuck, "Auto Unstuck", on)
	press(ui.antiStuck, function()
		on = not on
		stuckFor = 0
		setToggle(ui.antiStuck, "Auto Unstuck", on)
	end)

	ui.unstuck = item("TextButton", 36, "Force Unstuck", blue)
	press(ui.unstuck, function()
		local again = os.clock() - lastTap < 4
		lastTap = os.clock()
		local c, _, root = body()
		local inWall = c and root and embedded(c, root)
		if not free(true) then
			result.Text = "No character to free"
		elseif again or inWall then
			escape(root)
			result.Text = "Moved you back to a safe spot"
		else
			result.Text = "Freed. Still stuck? Tap again"
		end
	end)

	ui.fixTouch = item("TextButton", 36, "Restore Jump Button", blue)
	press(ui.fixTouch, function()
		if hub.fixTouch then
			hub.fixTouch()
		else
			result.Text = "Aimbot module not loaded"
		end
	end)
end)

-- Anti-Cheat Bypass v2: locks key values the moment they are touched,
-- hides the GUI inside CoreGui, and rejoins if you get kicked
feature("Bypass", function()
	local GuiService = game:GetService("GuiService")
	local TeleportService = game:GetService("TeleportService")
	local on, hide, rejoining, fixing = true, true, false, false
	local locked = {} -- [humanoid] = original values
	local realName = gui.Name
	local keep -- forward: the re-apply function

	local function lock(hum)
		if not hum or not hum.Parent or locked[hum] then return end
		locked[hum] = {
			WalkSpeed = hum.WalkSpeed,
			JumpPower = hum.JumpPower,
			JumpHeight = hum.JumpHeight,
			HipHeight = hum.HipHeight,
			Gravity = workspace.Gravity,
		}
		pcall(function() hum.MaxSlopeAngle = 89 end)
		pcall(function() hum.AutoRotate = true end)
		-- re-apply the instant the game writes a value back
		for _, prop in ipairs({"WalkSpeed", "JumpPower", "JumpHeight", "HipHeight"}) do
			pcall(function()
				connect(hum:GetPropertyChangedSignal(prop), function()
					if on and not fixing then keep() end
				end)
			end)
		end
	end

	function keep()
		if fixing then return end
		fixing = true
		local char = me.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			local rec = locked[hum]
			if not rec then
				fixing = false
				lock(hum)
				return
			end
			if not hum.SeatPart then
				-- Speed uses its own value
				if ui.speed and ui.speed:GetAttribute("On") then
					rec.WalkSpeed = hum.WalkSpeed
				elseif rec.WalkSpeed > 0 and math.abs(hum.WalkSpeed - rec.WalkSpeed) > 0.01 then
					hum.WalkSpeed = rec.WalkSpeed
				end
				if rec.JumpPower > 0 and math.abs(hum.JumpPower - rec.JumpPower) > 0.01 then
					hum.JumpPower = rec.JumpPower
				end
				if rec.JumpHeight > 0 and math.abs(hum.JumpHeight - rec.JumpHeight) > 0.01 then hum.JumpHeight = rec.JumpHeight end
				if math.abs(hum.HipHeight - rec.HipHeight) > 0.01 then hum.HipHeight = rec.HipHeight end
				if not hum.AutoRotate then hum.AutoRotate = true end
			end
			if hum.MaxSlopeAngle < 89 then hum.MaxSlopeAngle = 89 end
			if math.abs(workspace.Gravity - rec.Gravity) > 0.01 then workspace.Gravity = rec.Gravity end
		end
		fixing = false
	end

	local function stealth(state)
		if state then
			pcall(function() gui.Name = "RobloxGui" end)
			pcall(function() gui.Parent = game:GetService("CoreGui") end)
			pcall(function() gui.DisplayOrder = 5 end)
		else
			pcall(function() gui.Name = realName end)
			pcall(function() gui.DisplayOrder = 1000 end)
			pcall(function() gui.Parent = (gethui and gethui()) or me:WaitForChild("PlayerGui") end)
		end
	end

	local function onError(message)
		if not (on or extra.rejoin) or rejoining or message == "" then return end
		local ok, kind = pcall(function() return GuiService:GetErrorType().Name end)
		if ok and kind:find("Teleport") then return end
		rejoining = true
		result.Text = "Bypass: reconnect in 3s"
		task.wait(3)
		if alive then pcall(function() TeleportService:Teleport(game.PlaceId, me) end) end
		rejoining = false
	end
	connect(GuiService.ErrorMessageChanged, onError)
	connect(me.CharacterAdded, function(char)
		local hum = char:WaitForChild("Humanoid", 10)
		if hum and on then lock(hum) end
	end)

	connect(RunService.Heartbeat, function()
		if on then pcall(keep) end
	end)

	-- turn both on right away
	stealth(true)
	local startHum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if startHum then lock(startHum) end

	ui.bypass = item("TextButton", 36, "", red)
	setToggle(ui.bypass, "Anti-Cheat Bypass", on)
	press(ui.bypass, function()
		on = not on
		if on then
			local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
			if hum then lock(hum) end
			result.Text = "Bypass ON: WalkSpeed / Jump / Gravity locked"
		else
			locked = {}
			result.Text = "Bypass OFF"
		end
		setToggle(ui.bypass, "Anti-Cheat Bypass", on)
	end)

	ui.bypassHide = item("TextButton", 32, "", red)
	setToggle(ui.bypassHide, "Hide From Detectors", hide)
	press(ui.bypassHide, function()
		hide = not hide
		stealth(hide)
		setToggle(ui.bypassHide, "Hide From Detectors", hide)
	end)

	ui.bypassNote = item("TextLabel", 56,
		"Locks WalkSpeed, Jump, HipHeight and Gravity the moment the game changes them, hides the GUI inside CoreGui, and rejoins if you get kicked.",
		Color3.fromRGB(27, 30, 44))
	ui.bypassNote.TextSize = 11
	ui.bypassNote.TextColor3 = muted
	ui.bypassNote.TextXAlignment = Enum.TextXAlignment.Left
	make("UIPadding", ui.bypassNote, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})

	hub.values.bypass = {
		get = function() return on end,
		set = function(v)
			if type(v) == "boolean" and v ~= on then ui.handlers[ui.bypass]() end
		end,
	}
	hub.values.bypassHide = {
		get = function() return hide end,
		set = function(v)
			if type(v) == "boolean" and v ~= hide then ui.handlers[ui.bypassHide]() end
		end,
	}

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		on = false
		locked = {}
		stealth(false)
		previous()
	end
end)

-- Cheat: predictive camera aimbot (client side) + player ESP
feature("Cheat", function()
	-- aim.speed is the projectile speed of the game (studs/second) and is measured
	-- automatically from the game's own bullets while Auto Speed is on
	local aim = {on = false, fov = 160, smooth = 25, predict = true, strength = 100,
		autoSpeed = true, speed = 800, ping = true}
	local espBody, espName = false, false
	local targets = {} -- [player] = {label = TextLabel, hl = Highlight, char = Model}
	local vel = {} -- [player] = smoothed character velocity, for the lead
	local samples = {} -- recently measured bullet speeds
	local current -- target being aimed at
	local MATE = Color3.fromRGB(80, 170, 255)

	-- The ESP layer ignores the top bar, so screen points match the camera exactly
	local espGui = Instance.new("ScreenGui")
	espGui.Name, espGui.ResetOnSpawn, espGui.IgnoreGuiInset = "AntiLagESP", false, true
	espGui.DisplayOrder = 997 -- under the hub
	espGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	espGui.Enabled = true
	espGui.Parent = gui.Parent

	-- FOV ring, locked to the exact screen centre. Never Active, so touches pass through
	local ring = make("Frame", espGui, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(aim.fov * 2, aim.fov * 2), Active = false,
		BackgroundTransparency = 1, Visible = false, ZIndex = 4,
	})
	ring:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0.5, 0)
	outline(ring, accent)

	local function ringSize()
		ring.Size = UDim2.fromOffset(aim.fov * 2, aim.fov * 2)
	end

	--============ touch controls: butang lompat mesti nampak DAN berfungsi ============--
	local touchUntil, patching = 0, false
	local touchLinks, controls = {}, nil

	local function touchFrame()
		local pg = me:FindFirstChildOfClass("PlayerGui")
		local touch = pg and pg:FindFirstChild("TouchGui")
		if not touch then return nil, nil end
		return touch, touch:FindFirstChild("TouchControlFrame")
	end

	local function armed() return aim.on or os.clock() < touchUntil end
	local function flying() return hub.flying ~= nil and hub.flying() > 0 end
	local function riding() return hub.riding ~= nil and hub.riding() end

	local function humOf()
		local char = me.Character
		return char and char:FindFirstChildOfClass("Humanoid"),
			char and char:FindFirstChild("HumanoidRootPart")
	end

	local function enableControls()
		if controls == nil then
			local ok, c = pcall(function()
				return require(me.PlayerScripts.PlayerModule):GetControls()
			end)
			controls = ok and c or false
		end
		if controls then pcall(function() controls:Enable() end) end
	end

	-- buang semua sebab yang buat humanoid tak boleh lompat atau gerak
	local function fixHumanoid()
		local hum, root = humOf()
		if not hum or hum.Health <= 0 then return end
		if hum.Sit and not hum.SeatPart then hum.Sit = false end
		if hum.PlatformStand and not flying() then hum.PlatformStand = false end
		if not hum:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end)
		end
		if hum.JumpPower <= 0 then hum.JumpPower = 50 end
		if hum.JumpHeight <= 0 then hum.JumpHeight = 7.2 end
		if hum.WalkSpeed <= 0 and not (ui.speed and ui.speed:GetAttribute("On")) then hum.WalkSpeed = 16 end
		local s = hum:GetState()
		if s == Enum.HumanoidStateType.Physics or s == Enum.HumanoidStateType.PlatformStanding
			or s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.Ragdoll then
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		end
	end

	-- lompat terus pada humanoid, tak bergantung pada butang Roblox
	local function doJump()
		local hum, root = humOf()
		if not hum or not root or hum.Health <= 0 then return end
		if hum.SeatPart then
			hum.Sit = false
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
			return
		end
		fixHumanoid()
		if root.Anchored and not flying() then root.Anchored = false end
		hum.Jump = true
		task.defer(function()
			if not hum.Parent or hum.Health <= 0 then return end
			local s = hum:GetState()
			if s ~= Enum.HumanoidStateType.Jumping and s ~= Enum.HumanoidStateType.Freefall
				and hum.FloorMaterial ~= Enum.Material.Air then
				pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
			end
		end)
	end

	local function overJumpButton(pos)
		local _, frame = touchFrame()
		local jump = frame and frame:FindFirstChild("JumpButton")
		if not jump then return false end
		local a, s = jump.AbsolutePosition, jump.AbsoluteSize
		return pos.X >= a.X - 6 and pos.X <= a.X + s.X + 6
			and pos.Y >= a.Y - 6 and pos.Y <= a.Y + s.Y + 6
	end

	-- sentuhan pada butang: kalau game tak lompat, kita lompat
	connect(UIS.InputBegan, function(i, processed)
		if not armed() or not processed then return end
		if i.UserInputType ~= Enum.UserInputType.Touch
			and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if overJumpButton(i.Position) then doJump() end
	end)
	connect(UIS.JumpRequest, function()
		if armed() then doJump() end
	end)

	-- jaga humanoid sepanjang aimbot hidup (tak sentuh kamera)
	connect(RunService.Heartbeat, function()
		if not armed() or flying() or riding() then return end
		local hum = humOf()
		if not hum or hum.Health <= 0 then return end
		if hum.PlatformStand then hum.PlatformStand = false end
		if hum.Sit and not hum.SeatPart then hum.Sit = false end
		if not hum:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end)
		end
		if hum.JumpPower <= 0 then hum.JumpPower = 50 end
		if hum.JumpHeight <= 0 then hum.JumpHeight = 7.2 end
		if hum.WalkSpeed <= 0 and not (ui.speed and ui.speed:GetAttribute("On")) then hum.WalkSpeed = 16 end
	end)

	local function unhook()
		for _, c in ipairs(touchLinks) do pcall(function() c:Disconnect() end) end
		touchLinks = {}
	end

	local function hookControl()
		local touch, frame = touchFrame()
		unhook()
		if not frame then return end
		local list = {
			{touch, "Enabled"},
			{frame, "Visible"},
			{frame:FindFirstChild("ThumbstickFrame"), "Visible"},
			{frame:FindFirstChild("JumpButton"), "Visible"},
		}
		for _, pair in ipairs(list) do
			local o, prop = pair[1], pair[2]
			if o then
				table.insert(touchLinks, o:GetPropertyChangedSignal(prop):Connect(function()
					if patching or not armed() then return end
					if ui.wasd and ui.wasd:GetAttribute("On") then return end
					patching = true
					pcall(function()
						if o[prop] ~= true then o[prop] = true end
						if o.Name == "JumpButton" then
							fixHumanoid()
						elseif o.Name == "ThumbstickFrame" then
							enableControls()
						end
					end)
					patching = false
				end))
			end
		end
	end

	local function armTouch(seconds)
		touchUntil = math.max(touchUntil, os.clock() + (seconds or 10))
		task.spawn(function()
			if not alive then return end
			pcall(enableControls)
			pcall(hookControl)
			task.delay(0.6, function()
				if alive and armed() then pcall(hookControl) end
			end)
		end)
	end

	connect(me.CharacterAdded, function()
		touchUntil = math.max(touchUntil, os.clock() + 6)
		task.delay(1.5, function()
			if not alive then return end
			pcall(fixHumanoid)
			if armed() then pcall(hookControl) end
		end)
	end)

	--============ aimbot logic ============--
	local RENDER = "AntiLagAimbotCamera"

	local function rayExcludeType()
		local ok, t = pcall(function()
			return Enum.RaycastFilterType.Exclude
		end)
		if ok then return t end
		return Enum.RaycastFilterType.Blacklist
	end
	local EXCLUDE = rayExcludeType()

	local function canSee(char)
		local myChar = me.Character
		local head = char and char:FindFirstChild("Head")
		local cam = workspace.CurrentCamera
		if not myChar or not head or not cam then return true end

		local params = RaycastParams.new()
		params.FilterType = EXCLUDE
		params.FilterDescendantsInstances = { myChar, char }

		local origin = cam.CFrame.Position
		local result = workspace:Raycast(origin, head.Position - origin, params)
		return result == nil
	end

	-- ping of the server, cut in half (one way) and capped
	local function pingSeconds()
		local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		if not ok or type(v) ~= "number" then return 0 end
		return math.clamp(v / 2000, 0, 0.25)
	end

	-- keep a smoothed velocity per player: exact enough to lead, calm enough to stay steady
	local function trackVelocity()
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local v = root and root.AssemblyLinearVelocity
			if v then
				local old = vel[p]
				vel[p] = old and old:Lerp(v, 0.5) or v
			else
				vel[p] = nil
			end
		end
	end

	-- AUTO BULLET SPEED: copy the speed of the game's own projectiles.
	-- Only small, fast, loose parts are used, so scenery and players never count.
	local function measureBullet(v)
		if not (aim.on and aim.predict and aim.autoSpeed) then return end
		if not v:IsA("BasePart") or v.Anchored or v:IsA("Terrain") then return end
		local holder = v:FindFirstAncestorOfClass("Model")
		if holder and Players:GetPlayerFromCharacter(holder) then return end
		if v.Size.Magnitude > 14 then return end
		task.spawn(function()
			for _ = 1, 8 do
				if not v.Parent or not aim.autoSpeed then return end
				local s = v.AssemblyLinearVelocity.Magnitude
				if s > 120 and s < 6000 then
					table.insert(samples, math.floor(s))
					if #samples > 20 then table.remove(samples, 1) end
					local sorted = table.clone(samples)
					table.sort(sorted)
					local guess = sorted[math.ceil(#sorted / 2)] -- median, so one odd shot cannot ruin it
					if guess and math.abs(guess - aim.speed) > math.max(12, aim.speed * 0.04) then
						aim.speed = math.clamp(guess, 100, 5000)
						if ui.aimSetSpeed then ui.aimSetSpeed(aim.speed) end
					end
					return
				end
				task.wait()
			end
		end)
	end
	connect(workspace.DescendantAdded, function(v)
		if aim.on and aim.predict and aim.autoSpeed and v:IsA("BasePart") then
			measureBullet(v)
		end
	end)

	-- is the target off the ground? (gravity only matters then)
	local function airborne(char, root)
		local params = RaycastParams.new()
		params.FilterType = EXCLUDE
		params.FilterDescendantsInstances = {char}
		params.RespectCanCollide = true
		return workspace:Raycast(root.Position, Vector3.new(0, -7, 0), params) == nil
	end

	-- where the target will be when the bullet gets there
	local function lead(target, from)
		if not aim.predict then return target.pos end
		local char = target.char
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return target.pos end

		local travel = (target.pos - from).Magnitude / math.max(1, aim.speed)
		if aim.ping then travel += pingSeconds() end
		travel = math.min(travel, 0.4) * (aim.strength / 100)
		if travel <= 0 then return target.pos end

		local v = vel[target.p] or root.AssemblyLinearVelocity
		local point = target.pos + v * travel
		if airborne(char, root) then
			-- a jumping / falling target drops during the flight: aim where it will be
			point -= Vector3.new(0, 0.5 * workspace.Gravity * travel * travel, 0)
		end

		local off = point - target.pos
		if off.Magnitude > 80 then point = target.pos + off.Unit * 80 end -- never over-lead
		return point
	end

	local function findTarget(cam)
		local myChar = me.Character
		if not myChar then return nil end
		local myHum = myChar:FindFirstChildOfClass("Humanoid")
		if myHum and myHum.Health <= 0 then return nil end

		local center = cam.ViewportSize * 0.5
		local best, bestDist = nil, math.huge

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= me then
				local char = plr.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if char and hum and hum.Health > 0 and not char:FindFirstChild("ForceField") then
					local teamSkip = false
					if me.Team and plr.Team and plr.Team == me.Team then
						teamSkip = true
					end
					if not teamSkip then
						local part = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
						if part then
							local sp, onScreen = cam:WorldToViewportPoint(part.Position)
							if onScreen and sp.Z > 0 then
								local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
								if d <= aim.fov and d < bestDist and canSee(char) then
									best = { char = char, pos = part.Position, part = part, p = plr }
									bestDist = d
								end
							end
						end
					end
				end
			end
		end

		return best
	end

	RunService:BindToRenderStep(RENDER, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not aim.on then
			current = nil
			return
		end
		trackVelocity()

		local cam = workspace.CurrentCamera
		if not cam then return end

		ringSize()

		local target = findTarget(cam)
		current = target
		if not target then return end

		local from = cam.CFrame.Position
		local point = lead(target, from)
		local desired = cam.CFrame
		if (point - from).Magnitude > 0.1 then desired = CFrame.lookAt(from, point) end

		-- smoothness 0 = snap. A moving target turns the camera faster, so the lead is kept
		local speed = aim.smooth <= 0 and 1e6 or 6 + (aim.smooth / 100) ^ 2 * 50
		speed *= 1 + math.min(1.5, (vel[target.p] or Vector3.zero).Magnitude / 50)
		cam.CFrame = cam.CFrame:Lerp(desired, 1 - math.exp(-speed * dt))
	end)

	--============ ESP: body outline + name ============--
	local function entry(p)
		local e = targets[p]
		if e then return e end
		local label = make("TextLabel", espGui, {
			AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, 150, 0, 14), Active = false,
			BackgroundTransparency = 1, Text = "", TextColor3 = red, TextSize = 11,
			Font = Enum.Font.GothamBold, TextStrokeTransparency = 0.4, Visible = false, ZIndex = 3,
		})
		e = {label = label}
		targets[p] = e
		return e
	end

	local function drawBody(e, char, color)
		if e.char ~= char then
			if e.hl then e.hl:Destroy() end
			local hl = Instance.new("Highlight")
			hl.FillTransparency = 1
			hl.OutlineTransparency = 0
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Adornee = char
			hl.Parent = char
			e.hl, e.char = hl, char
		end
		e.hl.OutlineColor = color
		e.hl.Enabled = true
	end

	local function dropBody(e)
		if e.hl then
			e.hl:Destroy()
			e.hl, e.char = nil, nil
		end
	end

	local function hide(e)
		e.label.Visible = false
		if e.hl then e.hl.Enabled = false end
	end

	connect(Players.PlayerRemoving, function(p)
		local e = targets[p]
		if e then
			e.label:Destroy()
			dropBody(e)
			targets[p] = nil
		end
		vel[p] = nil
	end)

	local drawn = false
	connect(RunService.RenderStepped, function()
		if not (espBody or espName) then
			if drawn then -- ESP is OFF: hide once, then do no work
				drawn = false
				for _, e in pairs(targets) do hide(e) end
			end
			return
		end
		drawn = true
		local cam = workspace.CurrentCamera
		for _, p in ipairs(Players:GetPlayers()) do
			local e = targets[p]
			if p == me then
				if e then hide(e) end
			else
				local char = p.Character
				local head = char and char:FindFirstChild("Head")
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local top, onScreen = nil, false
				if cam and head and root and hum and hum.Health > 0 then
					local a, onA = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.6, 0))
					local b, onB = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
					if onA and onB and a.Z > 0 and b.Z > 0 then
						top, onScreen = a, true
					end
				end
				if onScreen then
					e = e or entry(p)
					local mate = me.Team and p.Team and p.Team == me.Team
					local color = mate and MATE or red
					if espBody then drawBody(e, char, color) elseif e.hl then e.hl.Enabled = false end
					e.label.Text = p.DisplayName
					e.label.TextColor3 = color
					e.label.Position = UDim2.fromOffset(top.X, top.Y - 17)
					e.label.Visible = espName
				elseif e then
					hide(e)
				end
			end
		end
	end)

	--============ settings (hub rows, shown while the aimbot is ON) ============--
	ui.aimbot = item("TextButton", 44, "", red)
	setToggle(ui.aimbot, "Aimbot (Predictive)", aim.on)

	local function setAim(on)
		aim.on = on
		ring.Visible = on
		if on then ringSize() end
		setToggle(ui.aimbot, "Aimbot (Predictive)", on)
		result.Text = on and ("Aimbot ON | Prediction " .. (aim.predict and "ON" or "OFF")) or "Aimbot OFF"
		if on then
			armTouch(6)
			pcall(fixHumanoid)
		else
			armTouch(10)
			pcall(fixHumanoid)
			task.delay(11, function()
				if alive and not aim.on then unhook() end
			end)
		end
		if hub.refilter then hub.refilter() end
	end
	press(ui.aimbot, function() setAim(not aim.on) end)

	-- pemulihan manual (dipanggil dari Settings > Character Recovery)
	hub.fixTouch = function()
		armTouch(12)
		pcall(enableControls)
		pcall(fixHumanoid)
		result.Text = "Jump button restored: cuba lompat sekarang"
	end

	-- one settings row: name + number box, - and + buttons
	local function sliderRow(name, get, set, min, max, step)
		local row, down, up = stepper()
		local box = make("TextBox", row, {
			Position = UDim2.fromOffset(34, 3), Size = UDim2.new(1, -68, 1, -6),
			Text = "", PlaceholderText = name, PlaceholderColor3 = muted,
			ClearTextOnFocus = true, TextColor3 = white, TextSize = 13,
			Font = Enum.Font.GothamBold, BackgroundColor3 = blue,
		})
		outline(box)
		local function paint() box.Text = name .. ": " .. get() end
		local function change(v)
			set(math.clamp(math.floor(v + 0.5), min, max))
			paint()
		end
		paint()
		press(down, function() change(get() - step) end)
		press(up, function() change(get() + step) end)
		connect(box.FocusLost, function()
			change(tonumber(box.Text:match("%d+")) or get())
		end)
		return row, change
	end

	ui.aimFov, ui.aimSetFov = sliderRow("FOV", function() return aim.fov end, function(v)
		aim.fov = v
		ringSize()
	end, 40, 400, 5)

	ui.aimSmooth, ui.aimSetSmooth = sliderRow("Smoothness", function() return aim.smooth end, function(v)
		aim.smooth = v
	end, 0, 100, 5)

	ui.aimPredict = item("TextButton", 32, "", red)
	setToggle(ui.aimPredict, "Prediction", aim.predict)
	press(ui.aimPredict, function()
		aim.predict = not aim.predict
		setToggle(ui.aimPredict, "Prediction", aim.predict)
		result.Text = aim.predict and "Prediction ON: leading moving targets" or "Prediction OFF: aim at the body"
		if hub.refilter then hub.refilter() end
	end)

	ui.aimPredictRow, ui.aimSetStrength = sliderRow("Strength", function() return aim.strength end, function(v)
		aim.strength = v
	end, 0, 200, 10)

	ui.aimSpeed, ui.aimSetSpeed = sliderRow("Bullet Speed", function() return aim.speed end, function(v)
		aim.speed = v
	end, 100, 5000, 100)

	ui.aimAuto = item("TextButton", 32, "", red)
	setToggle(ui.aimAuto, "Auto Bullet Speed", aim.autoSpeed)
	press(ui.aimAuto, function()
		aim.autoSpeed = not aim.autoSpeed
		if aim.autoSpeed then table.clear(samples) end
		setToggle(ui.aimAuto, "Auto Bullet Speed", aim.autoSpeed)
		result.Text = aim.autoSpeed and "Auto Speed ON: learning the game's bullets" or "Auto Speed OFF: set the speed yourself"
		if hub.refilter then hub.refilter() end
	end)

	ui.aimPing = item("TextButton", 32, "", red)
	setToggle(ui.aimPing, "Ping Compensation", aim.ping)
	press(ui.aimPing, function()
		aim.ping = not aim.ping
		setToggle(ui.aimPing, "Ping Compensation", aim.ping)
		if hub.refilter then hub.refilter() end
	end)

	ui.espBody = item("TextButton", 32, "", red)
	setToggle(ui.espBody, "ESP Body", false)
	press(ui.espBody, function()
		espBody = not espBody
		setToggle(ui.espBody, "ESP Body", espBody)
		if hub.refilter then hub.refilter() end
	end)

	ui.espName = item("TextButton", 32, "", red)
	setToggle(ui.espName, "ESP Name", false)
	press(ui.espName, function()
		espName = not espName
		setToggle(ui.espName, "ESP Name", espName)
		if hub.refilter then hub.refilter() end
	end)

	ui.aimNote = item("TextLabel", 72,
		"Head aim with wall check and team check. Prediction leads moving, jumping and falling targets using their velocity, gravity and your ping. Camera only, so it stays client side (bypass).",
		Color3.fromRGB(27, 30, 44))
	ui.aimNote.TextSize = 11
	ui.aimNote.TextColor3 = muted
	ui.aimNote.TextXAlignment = Enum.TextXAlignment.Left
	make("UIPadding", ui.aimNote, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})

	hub.values.aimFov = {
		get = function() return aim.fov end,
		set = function(v)
			if type(v) == "number" then ui.aimSetFov(v) end
		end,
	}
	hub.values.aimSmooth = {
		get = function() return aim.smooth end,
		set = function(v)
			if type(v) == "number" then ui.aimSetSmooth(v) end
		end,
	}
	hub.values.aimPredict = {
		get = function() return aim.predict end,
		set = function(v)
			if type(v) == "boolean" then
				aim.predict = v
				setToggle(ui.aimPredict, "Prediction", v)
			end
		end,
	}
	hub.values.aimStrength = {
		get = function() return aim.strength end,
		set = function(v)
			if type(v) == "number" then ui.aimSetStrength(v) end
		end,
	}
	hub.values.aimSpeed = {
		get = function() return aim.speed end,
		set = function(v)
			if type(v) == "number" then ui.aimSetSpeed(v) end
		end,
	}
	hub.values.aimAutoSpeed = {
		get = function() return aim.autoSpeed end,
		set = function(v)
			if type(v) == "boolean" then
				aim.autoSpeed = v
				setToggle(ui.aimAuto, "Auto Bullet Speed", v)
			end
		end,
	}
	hub.values.aimPing = {
		get = function() return aim.ping end,
		set = function(v)
			if type(v) == "boolean" then
				aim.ping = v
				setToggle(ui.aimPing, "Ping Compensation", v)
			end
		end,
	}

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		aim.on, espBody, espName = false, false, false
		current = nil
		pcall(fixHumanoid)
		unhook()
		vel, samples = {}, {}
		pcall(function() RunService:UnbindFromRenderStep(RENDER) end)
		for _, e in pairs(targets) do
			e.label:Destroy()
			dropBody(e)
		end
		targets = {}
		ring:Destroy()
		espGui:Destroy()
		previous()
	end
end)

-- Jump Button Guard: keeps the phone jump button visible and working.
-- Fake key/mouse input (Floating Keys, Keyboard Controls, Auto Clicker) makes
-- Roblox think a keyboard is used, so it hides the touch buttons.
feature("JumpGuard", function()
	local GuiService = game:GetService("GuiService")
	local on, missingSince = true, nil

	-- backup button, shown only when the game has no Roblox jump button
	local backup = make("TextButton", gui, {
		Text = "▲", TextColor3 = white, Font = Enum.Font.GothamBold, Visible = false,
		BackgroundColor3 = dark, BackgroundTransparency = 0.4,
	})
	backup:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	outline(backup, white)

	local function nativeButton()
		local pg = me:FindFirstChildOfClass("PlayerGui")
		local touch = pg and pg:FindFirstChild("TouchGui")
		local frame = touch and touch:FindFirstChild("TouchControlFrame")
		return touch, frame, frame and frame:FindFirstChild("JumpButton")
	end

	local function humanoid()
		local char = me.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then return hum end
		return nil
	end

	local function flying()
		return hub.flying ~= nil and hub.flying() > 0
	end

	-- Keyboard Controls has its own button, AFK has a black screen
	local function paused()
		return afk or (ui.wasd ~= nil and ui.wasd:GetAttribute("On") == true)
	end

	local function allowJump(hum)
		if not hum:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
			hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		end
		if hum.UseJumpPower then
			if hum.JumpPower <= 0 then hum.JumpPower = 50 end
		elseif hum.JumpHeight <= 0 then
			hum.JumpHeight = 7.2
		end
	end

	local function layout()
		local screen = workspace.CurrentCamera.ViewportSize
		local small = math.min(screen.X, screen.Y) <= 500
		local s = small and 70 or 120
		backup.Size = UDim2.fromOffset(s, s)
		backup.TextSize = small and 26 or 44
		backup.Position = UDim2.new(1, -(s * 1.5 - 10), 1, small and -(s + 20) or -(s * 1.75))
	end

	local function fix()
		local hum = humanoid()
		if not (on and UIS.TouchEnabled and hum) or paused() then
			backup.Visible, missingSince = false, nil
			return
		end
		pcall(allowJump, hum)
		pcall(function()
			if not GuiService.TouchControlsEnabled then GuiService.TouchControlsEnabled = true end
		end)
		local touch, frame, button = nativeButton()
		if button then
			touch.Enabled, frame.Visible, button.Visible = true, true, true
			missingSince = nil
		else
			missingSince = missingSince or os.clock()
		end
		local show = missingSince ~= nil and os.clock() - missingSince > 2
		if show then layout() end
		backup.Visible = show
	end

	local function jump()
		local hum = humanoid()
		if not hum or flying() then return end
		if hum.SeatPart then hum.Sit = false else pcall(allowJump, hum) end
		hum.Jump = true
		task.defer(function()
			if not hum.Parent or hum.Health <= 0 then return end
			local s = hum:GetState()
			if s ~= Enum.HumanoidStateType.Jumping and s ~= Enum.HumanoidStateType.Freefall
				and hum.FloorMaterial ~= Enum.Material.Air then
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end)
	end

	local function isTap(i)
		return i.UserInputType == Enum.UserInputType.Touch
			or i.UserInputType == Enum.UserInputType.MouseButton1
	end

	connect(backup.InputBegan, function(i)
		if isTap(i) then jump() end
	end)

	-- pressing the Roblox button always jumps, even right after it was restored
	connect(UIS.InputBegan, function(i, processed)
		if not (on and processed and isTap(i)) or paused() then return end
		local _, _, button = nativeButton()
		if not button then return end
		local p, a, s = i.Position, button.AbsolutePosition, button.AbsoluteSize
		if p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y then jump() end
	end)

	ui.jumpGuard = item("TextButton", 36, "", blue)
	setToggle(ui.jumpGuard, "Jump Button Guard", on)
	press(ui.jumpGuard, function()
		on = not on
		setToggle(ui.jumpGuard, "Jump Button Guard", on)
		pcall(fix)
	end)

	-- the "Restore Jump Button" button now forces everything back at once
	hub.fixTouch = function()
		pcall(function() require(me.PlayerScripts.PlayerModule):GetControls():Enable() end)
		local hum = humanoid()
		if hum and not flying() then
			hum.PlatformStand = false
			if hum.Sit and not hum.SeatPart and not (hub.riding and hub.riding()) then hum.Sit = false end
			local s = hum:GetState()
			if s == Enum.HumanoidStateType.Physics or s == Enum.HumanoidStateType.Ragdoll
				or s == Enum.HumanoidStateType.FallingDown
				or s == Enum.HumanoidStateType.PlatformStanding then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end
		if not on then ui.handlers[ui.jumpGuard]() else pcall(fix) end
		result.Text = "Jump button restored"
	end

	-- react at once when Roblox hides the buttons, and check 4 times a second
	connect(UIS.LastInputTypeChanged, function() task.defer(pcall, fix) end)
	task.spawn(function()
		while alive do
			pcall(fix)
			task.wait(0.25)
		end
	end)
end)

-- Settings: Remember Settings, Auto Load and Stoppable Game Scripts
feature("Settings", function()
	local HttpService = game:GetService("HttpService")
	local FLAG = "AntiLagHub_autoload.txt" -- read by the auto load code
	local autoload = true
	pcall(function() autoload = readfile(FLAG) ~= "off" end)

	local function savePrefs()
		if writefile then
			pcall(function() writefile("AntiLagHub_prefs.json", HttpService:JSONEncode(prefs)) end)
		end
	end
	local function switch(label, get, change)
		local b = item("TextButton", 36, "", blue)
		setToggle(b, label, get())
		press(b, function()
			change(not get())
			setToggle(b, label, get())
		end)
		return b
	end

	-- removes the hub completely; tap twice so it cannot happen by accident
	local armedAt = -10
	ui.shutdown = item("TextButton", 36, "Shut Down Hub", blue)
	press(ui.shutdown, function()
		if os.clock() - armedAt > 3 then
			armedAt = os.clock()
			ui.shutdown.Text = "Tap again to shut down"
			task.delay(3, function()
				if alive then ui.shutdown.Text = "Shut Down Hub" end
			end)
			return
		end
		local shutdown = env.AntiLagHub
		env.AntiLagHub = nil
		gui.Enabled = false -- disappear at once, then clean up
		if shutdown then shutdown() end
	end)

	ui.remember = switch("Auto-Save Settings", function() return prefs.remember end, function(v)
		prefs.remember = v
		savePrefs()
		result.Text = v and "Features you turn on are remembered" or "Next start: features begin OFF"
	end)
	ui.autoload = switch("Auto Execute", function() return autoload end, function(v)
		autoload = v
		local ok = writefile and pcall(writefile, FLAG, v and "on" or "off")
		result.Text = not ok and "This executor cannot save files" or v and "Auto Execute ON" or "Auto Execute OFF"
	end)
	ui.copyLoader = item("TextButton", 36, "Copy Auto Execute Code", blue)
	press(ui.copyLoader, function()
		local copy = setclipboard or toclipboard
		if copy and pcall(copy, AUTOLOAD_CODE) then
			result.Text = "Copied! Save it in Delta/Autoexecute"
		else
			result.Text = "Cannot copy on this executor"
		end
	end)
	ui.setupNote = item("TextLabel", 76,
		"One-time setup:\n1. Save AntiLagHub.lua (or .txt) in Delta/Workspace\n2. Tap Copy Auto Execute Code\n3. Paste it as a file in Delta/Autoexecute", dark)
	ui.setupNote.TextSize = 11
	make("UIPadding", ui.setupNote, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})
	ui.setupNote.TextColor3 = muted
	ui.setupNote.TextXAlignment = Enum.TextXAlignment.Left
end)

-- Menu: title bar, sidebar with search, and collapsible cards
feature("Menu", function()
	local CARD = Color3.fromRGB(20, 23, 35)
	local FIELD = Color3.fromRGB(27, 30, 44)
	local CYAN = Color3.fromRGB(56, 189, 248)
	local TOP = 52

	-- aimbot settings only show while the aimbot (or an ESP) is on
	local function aimOn() return ui.aimbot ~= nil and ui.aimbot:GetAttribute("On") == true end
	local function espOn()
		return aimOn() or (ui.espBody and ui.espBody:GetAttribute("On") == true)
			or (ui.espName and ui.espName:GetAttribute("On") == true)
	end
	-- prediction settings only show while prediction is on
	local function predOn()
		return aimOn() and ui.aimPredict ~= nil and ui.aimPredict:GetAttribute("On") == true
	end

	-- one card per section: {object, search words, height, sub = true, hint = "short description"}
	local sections = {
		{tab = "FPS", title = "🚀  Performance", items = {
			{ui.preset, "graphics mode preset max fps balanced quality low medium high boost lag", 38},
			{ui.autoPreset, "auto optimize fps preset lag low", hint = "Switch to Max FPS when FPS drops"},
			{ui.cap, "fps limit cap heat battery", hint = "Lower limit = less heat and battery"},
			{ui.bench, "fps benchmark test", hint = "Compare normal vs Max FPS"},
			{ui.whitelist, "protected effects whitelist keep save", hint = "Effects that cleanup must keep"},
			{infoBtn, "stats overlay fps bar ping ram memory info time clock", hint = "FPS, ping, RAM and session time"},
		}},
		{tab = "FPS", title = "🧹  Memory Cleanup", items = {
			{autoBtn, "auto cleanup clear timer fps lag", hint = "Remove effects on a timer"},
			{timeRow, "auto cleanup clear timer every minutes", 32, sub = true},
			{overBtn, "smart ram cleanup memory limit clear fps lag", hint = "Clean up when RAM passes a limit"},
			{limitRow, "smart ram cleanup memory limit mb", 32, sub = true},
			{ui.guard, "memory shield guard cache ram protect lag", hint = "Stop new effects from piling up"},
			{clearBtn, "remove clear effects delete memory lag", hint = "Delete effects and textures now"},
			{scanBtn, "map analyzer scan count effect texture parts", hint = "Count effects, textures and parts"},
		}},
		{tab = "Auto", title = "💤  AFK & Automation", items = {
			{afkBtn, "afk power saver mode black screen", hint = "Black screen, 15 FPS, less heat"},
			{ui.antiAfk, "anti idle kick afk", hint = "Prevent the 20-minute idle kick"},
			{ui.clicker, "auto clicker autoclick tap cps target turbo fast", hint = "Auto tap, click, tool use or jump"},
		}},
		{tab = "Visual", title = "👁  Visuals", items = {
			{brightBtn, "full bright anti dark light fog", hint = "See clearly in dark or foggy maps"},
			{ui.xray, "xray x-ray vision see through walls", hint = "See through walls on your screen"},
		}},
		{tab = "Visual", title = "🧭  Radar", items = {
			{ui.minimap, "radar minimap map dot player", hint = "Players around you on a radar"},
			{ui.mapRange, "radar minimap map range", 32, sub = true},
			{ui.mapFilter, "radar minimap map filter team allies enemy friend", 32, sub = true},
			{ui.monster, "threat monster detector ghost horror killer entity npc", 32, sub = true,
				hint = "Alerts for monsters and killers"},
		}},
		{tab = "Cheat", title = "🎯  Aimbot & ESP", items = {
			{ui.aimbot, "cheat aimbot aim lock target fov bypass undetected 100%", hint = "Camera only, 100% bypass"},
			{ui.aimFov, "cheat aimbot fov circle radius", 32, sub = true, gate = aimOn},
			{ui.aimSmooth, "cheat aimbot smoothness speed snap", 32, sub = true, gate = aimOn},
			{ui.aimPredict, "cheat aimbot prediction predict lead moving jumping falling target", 32, sub = true, gate = aimOn,
				hint = "Lead moving, jumping and falling targets"},
			{ui.aimPredictRow, "cheat aimbot prediction strength lead amount", 32, sub = true, gate = predOn},
			{ui.aimSpeed, "cheat aimbot bullet speed projectile velocity hitscan", 32, sub = true, gate = predOn,
				hint = "Projectile speed of the game (studs/s)"},
			{ui.aimAuto, "cheat aimbot auto bullet speed measure learn projectile", 32, sub = true, gate = predOn,
				hint = "Learn the real bullet speed by itself"},
			{ui.aimPing, "cheat aimbot ping compensation lag delay", 32, sub = true, gate = predOn},
			{ui.espBody, "cheat esp body outline players", 32, sub = true, gate = espOn},
			{ui.espName, "cheat esp name names players", 32, sub = true, gate = espOn},
			{ui.aimNote, "cheat aimbot note info head aim wall check team check prediction gravity", 72, gate = aimOn},
		}},
		{tab = "Movement", title = "🏃  Movement", items = {
			{ui.fly, "flight mode fly admin escape", hint = "Fly where you look, land softly"},
			{ui.flyRow, "flight fly speed", 32, sub = true},
			{ui.speed, "movement speed changer walk run fast", hint = "Choose your own walk speed"},
			{ui.speedRow, "movement speed changer walk type", 32, sub = true},
			{ui.wasd, "keyboard controls wasd movement button minecraft", hint = "Joystick that sends W A S D keys"},
			{ui.floatKeys, "floating keys keyboard button pc laptop", hint = "Round keys: tap, hold or drag"},
			{ui.keyPicker, "floating keys keyboard choose select key", 32, sub = true},
			{ui.antiFling, "anti fling shield launch protect hacker safety", hint = "Stop players from flinging you"},
			{ui.partShield, "debris shield anti part fling unanchored protect safety", hint = "Flying parts pass through you"},
			{ui.antiFall, "anti fall damage landing safe protect safety", hint = "Slow down before you hit the ground"},
			{ui.fakeLag, "lag simulator fake lag freeze stutter troll", hint = "Freeze, then jump ahead"},
			{ui.lagLevel, "lag simulator intensity level", 32, sub = true},
		}},
		{tab = "Movement", title = "🪑  Head Ride", items = {
			{ui.targetRow, "head ride sit seat player target", 32},
			{ui.headsit, "head ride sit seat headsit player", hint = "Sit on a player, jump to get off"},
		}},
		{tab = "Fun", title = "🎭  Avatar & Fun", items = {
			{ui.stream, "streamer streaming mode name hide outfit clothes avatar", hint = "Hide names and change your outfit"},
			{ui.outfit, "shuffle outfit streaming clothes avatar", 32, sub = true},
			{ui.emote, "emotes dance wave animation fe avatar", hint = "Play Roblox and avatar emotes"},
		}},
		{tab = "Emote", title = "💃  Gaze Emotes", items = {
			{ui.gaze, "gaze emotes browser catalog animation emote dance save slide", hint = "Browse the emote catalog, save and play"},
			{ui.gazeSaved, "gaze emotes saved list favourites library", hint = "Open your saved emotes"},
			{ui.gazeStop, "gaze emotes stop animation", hint = "Stop the animation that is playing"},
		}},
		{tab = "Chaos", title = "🌀  Chaos Engine", items = {
			{ui.chaos, "chaos engine vacuum pull unanchored parts fling fun", hint = "Pull every loose part into a chaos formation"},
			{ui.chaosMode, "chaos mode formation ball vortex tornado helix meteor", 32, sub = true},
			{ui.chaosAnchor, "chaos anchor centre target location", 32, sub = true},
			{ui.chaosTarget, "chaos anchor player target", 32, sub = true},
			{ui.chaosFire, "chaos salvo fire shoot launch", hint = "Shoot the parts at your cursor"},
			{ui.chaosNova, "chaos supernova blast fling all", hint = "Fling everything outward"},
			{ui.chaosRescan, "chaos rescan workspace parts", hint = "Scan the map again"},
			{ui.chaosDrop, "chaos drop release parts", hint = "Let every part go"},
			{ui.chaosIntensity, "chaos intensity strength", 32, sub = true},
			{ui.chaosRadius, "chaos radius size", 32, sub = true},
			{ui.chaosSpin, "chaos spin speed", 32, sub = true},
			{ui.chaosSalvo, "chaos salvo parts count", 32, sub = true},
			{ui.chaosSalvoSpeed, "chaos salvo speed", 32, sub = true},
			{ui.chaosAvoid, "chaos safe bubble avoid touch", 32, sub = true},
			{ui.chaosSafe, "chaos safe bubble radius", 32, sub = true},
			{ui.chaosNoCollide, "chaos never collide shield", 32, sub = true},
			{ui.chaosEngine, "chaos engine mover velocity align bodyposition", 32, sub = true},
			{ui.chaosGate, "chaos ownership gate force hybrid strict", 32, sub = true},
			{ui.chaosParts, "chaos max active parts limit", 32, sub = true},
			{ui.chaosSim, "chaos simulation radius", 32, sub = true},
			{ui.chaosVel, "chaos max velocity", 32, sub = true},
			{ui.chaosIgnore, "chaos ignore characters accessories", 32, sub = true},
			{ui.chaosNoclip, "chaos noclip pulled parts", 32, sub = true},
			{ui.chaosESP, "chaos highlight esp parts", 32, sub = true},
		}},
		{tab = "Players", title = "👥  Players", items = {
			{ui.friend, "friend notifications alert", hint = "Know when a friend joins"},
			{stopBtn, "stop spectating back to my view players camera mini fullscreen", hint = "Return the camera to you"},
			{countLabel, "players player online view watch spectate", 30},
		}},
		{tab = "Server", title = "🌐  Server", items = {
			{ui.rejoin, "server rejoin", hint = "Reconnect to this server"},
			{ui.few, "find quiet server hop fewest players", hint = "Join the emptiest server"},
			{ui.many, "find busy server hop most players", hint = "Join the fullest server"},
			{ui.autoRejoin, "auto reconnect rejoin disconnect server", hint = "Rejoin after a disconnect"},
			{ui.status, "server status"},
		}},
		{tab = "Settings", title = "🛡  Anti-Cheat Bypass", items = {
			{ui.bypass, "settings bypass anticheat anti cheat lock walkspeed jump power gravity all games", hint = "Locks key values the moment the game changes them"},
			{ui.bypassHide, "settings bypass hide detector hidden gui detected coregui", hint = "Hides the GUI from detectors"},
			{ui.bypassNote, "settings bypass note description", 56},
		}},
		{tab = "Settings", title = "🧍  Character Recovery", items = {
			{ui.antiStuck, "settings auto anti stuck unstuck character freeze cannot move", hint = "Free your character when stuck"},
			{ui.unstuck, "settings force unstuck now free character", hint = "Tap twice to go to a safe spot"},
			{ui.jumpGuard, "settings jump button guard lompat hilang mobile touch", hint = "Keeps the jump button on screen"},
			{ui.fixTouch, "settings jump button hilang restore touch control mobile lompat tak jadi", 36,
				hint = "Pulangkan butang lompat tanpa rejoin"},
		}},
		{tab = "Settings", title = "💾  Config & Auto Execute", items = {
			{ui.remember, "settings auto save remember config", hint = "Turn features back on next time"},
			{ui.autoload, "settings auto execute load autoload delta start", hint = "Start the hub when you join"},
			{ui.copyLoader, "settings copy auto execute load code autoexecute", hint = "Save it in Delta/Autoexecute"},
			{ui.setupNote, "settings auto execute load setup", 76},
			{ui.shutdown, "settings shut down close exit remove hub", hint = "Remove the hub completely (tap twice)"},
		}},
	}

	-- drop buttons that do not exist (when their module failed)
	for _, section in ipairs(sections) do
		for i = #section.items, 1, -1 do
			if not section.items[i][1] then table.remove(section.items, i) end
		end
	end

	-- finish the look of the toggles
	stopBtn.BackgroundColor3 = blue
	setToggle(afkBtn, "AFK Power Saver", afk)
	setToggle(brightBtn, "Full Bright", brightOn)
	if ui.stream then setToggle(ui.stream, "Streamer Mode", streaming) end
	setToggle(infoBtn, "Stats Overlay", bar.Visible)

	for _, child in ipairs(panel:GetChildren()) do
		if child:IsA("UIListLayout") or child:IsA("UIPadding") then child:Destroy() end
	end

	local function text(parent, props)
		local o = make("TextLabel", parent, {Text = "", TextColor3 = white, TextSize = 12,
			Font = Enum.Font.GothamBold, BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
		for k, v in pairs(props) do o[k] = v end
		return o
	end

	-- window
	window.BackgroundTransparency = 0.03
	window:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 14)
	outline(window)
	outline(bar)

	-- title bar (drag here)
	header.Position, header.Text = UDim2.fromOffset(0, 0), ""
	header.BackgroundTransparency = 1
	header.Size = UDim2.new(1, -84, 0, 48)
	local logo = make("Frame", header, {Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = Color3.new(1, 1, 1)})
	local shine = Instance.new("UIGradient", logo)
	shine.Color, shine.Rotation = ColorSequence.new(accent, CYAN), 45
	text(logo, {Size = UDim2.fromScale(1, 1), Text = "⚡", TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Center})
	text(header, {Position = UDim2.fromOffset(50, 8), Size = UDim2.fromOffset(98, 18),
		Text = "AntiLag Hub", TextSize = 14})
	local version = text(header, {Position = UDim2.fromOffset(152, 9), Size = UDim2.fromOffset(36, 16),
		Text = "v9.0", TextSize = 10, BackgroundTransparency = 0, BackgroundColor3 = accent,
		TextXAlignment = Enum.TextXAlignment.Center})
	version:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	local gameName = text(header, {Position = UDim2.fromOffset(50, 26), Size = UDim2.new(1, -54, 0, 14),
		Text = "Delta", TextSize = 10, Font = Enum.Font.Gotham, TextColor3 = muted})
	task.spawn(function()
		pcall(function()
			gameName.Text = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
		end)
	end)

	-- thin accent line under the title bar
	local stripe = make("Frame", window, {Position = UDim2.fromOffset(12, 48), Size = UDim2.new(1, -24, 0, 2),
		BackgroundColor3 = Color3.new(1, 1, 1)})
	local flow = Instance.new("UIGradient", stripe)
	flow.Color, flow.Transparency = ColorSequence.new(accent, CYAN), NumberSequence.new(0, 0.85)

	local function windowButton(symbol, x, color)
		return make("TextButton", window, {Position = UDim2.new(1, x, 0, 9), Size = UDim2.fromOffset(30, 30),
			Text = symbol, TextColor3 = white, TextSize = 14, Font = Enum.Font.GothamBold,
			BackgroundColor3 = color})
	end
	local normalW, normalH, big, oldSpot = HUB_W, HUB_H, false, nil
	press(windowButton("▢", -74, blue), function()
		big = not big
		if big then
			oldSpot = window.Position
			HUB_W, HUB_H = 4000, 4000
			resize()
			place(window, 8, 30)
		else
			HUB_W, HUB_H = normalW, normalH
			resize()
			if oldSpot then place(window, oldSpot.X.Offset, oldSpot.Y.Offset) end
		end
	end)
	if ui.exit then
		ui.exit.Position, ui.exit.Size = UDim2.new(1, -40, 0, 9), UDim2.fromOffset(30, 30)
		ui.exit.BackgroundColor3 = red
	end

	-- sidebar: search, categories, profile
	local box = make("TextBox", window, {
		PlaceholderText = "🔍 Search features", Text = "", ClearTextOnFocus = false,
		PlaceholderColor3 = muted, TextColor3 = white, TextSize = 12,
		Font = Enum.Font.GothamMedium, BackgroundColor3 = FIELD,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	outline(box)
	make("UIPadding", box, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 24)})
	local wipe = make("TextButton", box, {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 20, 0.5, 0),
		Size = UDim2.fromOffset(22, 22), Text = "×", TextSize = 16, TextColor3 = white,
		Font = Enum.Font.GothamBold, BackgroundColor3 = blue, Visible = false,
	})

	local chips = make("ScrollingFrame", window, {
		BackgroundTransparency = 1, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2, ScrollBarImageColor3 = accent,
	})
	make("UIListLayout", chips, {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder})

	local profile = make("Frame", window, {BackgroundTransparency = 1})
	local face = make("ImageLabel", profile, {Position = UDim2.fromOffset(0, 4), Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = FIELD})
	face:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	pcall(function() face.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48"):format(me.UserId) end)
	local nick = text(profile, {Position = UDim2.fromOffset(35, 4), Size = UDim2.new(1, -35, 0, 16), TextSize = 11})
	local user = text(profile, {Position = UDim2.fromOffset(35, 19), Size = UDim2.new(1, -35, 0, 14),
		TextSize = 9, Font = Enum.Font.Gotham, TextColor3 = muted})
	task.spawn(function()
		while alive do
			-- Streaming Mode also hides your name here
			nick.Text = streaming and "Player" or myDisplay
			user.Text = streaming and "hidden" or "@" .. me.Name
			face.ImageTransparency = streaming and 1 or 0
			task.wait(1)
		end
	end)

	local line = make("Frame", window, {BackgroundColor3 = white, BackgroundTransparency = 0.92})

	-- content: a list of cards, status line under it
	panel.BackgroundTransparency = 1
	panel.CanvasSize = UDim2.new()
	panel.AutomaticCanvasSize = Enum.AutomaticSize.Y
	panel.ScrollBarThickness, panel.ScrollBarImageColor3 = 3, accent
	make("UIListLayout", panel, {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
	result.Parent = window
	result.BackgroundTransparency, result.TextColor3, result.TextSize = 1, muted, 11

	local empty = text(panel, {Size = UDim2.new(1, -6, 0, 30), Text = "No features match your search", TextColor3 = muted,
		LayoutOrder = 0})

	local filter

	-- rows look like a settings list: name, short description, switch or arrow
	local function style(obj, height, sub, hint)
		local field = obj:FindFirstChildOfClass("TextBox")
		height = hint and (field and 58 or 44) or height
		obj.Size = UDim2.new(1, sub and -14 or 0, 0, height)
		local corner = obj:FindFirstChildOfClass("UICorner")
		if corner then corner.CornerRadius = UDim.new(0, 10) end
		local switch = obj:FindFirstChild("Switch")
		if obj:IsA("TextButton") and not switch then
			local top = hint and 7 or 0
			obj.TextXAlignment = Enum.TextXAlignment.Left
			if hint then obj.TextYAlignment = Enum.TextYAlignment.Top end
			make("UIPadding", obj, {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, top)})
			text(obj, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -top),
				Size = UDim2.fromOffset(14, height), Text = "›", TextSize = 18, TextColor3 = muted,
				TextXAlignment = Enum.TextXAlignment.Right})
		end
		if not hint then return end
		if switch then
			local title = obj:FindFirstChild("Title")
			title.Position, title.Size = UDim2.fromOffset(12, 6), UDim2.new(1, -62, 0, 17)
			text(obj, {Position = UDim2.fromOffset(12, 23), Size = UDim2.new(1, -62, 0, 14),
				Text = hint, TextSize = 10, Font = Enum.Font.Gotham, TextColor3 = muted})
			return
		end
		if field then
			-- slider row: the control stays on top, the description sits underneath it
			field.Position, field.Size = UDim2.fromOffset(34, 3), UDim2.new(1, -68, 0, 26)
			for _, c in ipairs(obj:GetChildren()) do
				if c:IsA("TextButton") then
					c.Size = UDim2.new(0, 28, 0, 26)
					c.Position = UDim2.new(c.Position.X.Scale, -28 * c.Position.X.Scale, 0, 3)
				end
			end
			text(obj, {Position = UDim2.fromOffset(34, 34), Size = UDim2.new(1, -44, 0, 14),
				Text = hint, TextSize = 10, Font = Enum.Font.Gotham, TextColor3 = muted})
			return
		end
		text(obj, {Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, -20, 0, 14),
			Text = hint, TextSize = 10, Font = Enum.Font.Gotham, TextColor3 = muted})
	end

	for index, section in ipairs(sections) do
		local card = make("Frame", panel, {Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = CARD, LayoutOrder = index})
		outline(card)
		make("UIListLayout", card, {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right})
		make("UIPadding", card, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})
		card:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 12)
		local head = make("TextButton", card, {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
			Text = "", AutoButtonColor = false, LayoutOrder = 0})
		local tick = make("Frame", head, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(3, 14), BackgroundColor3 = Color3.new(1, 1, 1)})
		local tint = Instance.new("UIGradient", tick)
		tint.Color, tint.Rotation = ColorSequence.new(accent, CYAN), 90
		text(head, {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -80, 1, 0),
			Text = section.title, TextSize = 13})
		section.badge = text(head, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -24, 0.5, 0),
			Size = UDim2.fromOffset(40, 16), TextSize = 10, BackgroundColor3 = accent,
			BackgroundTransparency = 0.2, TextXAlignment = Enum.TextXAlignment.Center, Visible = false})
		section.card = card
		section.arrow = text(head, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(20, 24), Text = "▼", TextSize = 10, TextColor3 = muted,
			TextXAlignment = Enum.TextXAlignment.Right})
		head.Activated:Connect(function()
			beep()
			section.closed = not section.closed
			filter()
		end)

		for i, entry in ipairs(section.items) do
			local obj = entry[1]
			style(obj, entry[3] or 36, entry.sub, entry.hint)
			obj.LayoutOrder = i
			obj.Parent = card
		end

		-- live player list inside the Players card
		if section.tab == "Players" then
			local grid = make("Frame", card, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1, LayoutOrder = 100})
			make("UIGridLayout", grid, {CellSize = UDim2.new(0.5, -3, 0, 92), CellPadding = UDim2.fromOffset(6, 6),
				SortOrder = Enum.SortOrder.Name})
			ui.playerGrid = grid
			table.insert(section.items, {grid, "players player online view watch spectate"})
			for p, row in pairs(rows) do
				row.Name, row.Parent, row.Visible = p.Name, grid, true
			end
		end
	end

	-- Low / Medium / High sit inside the row like a segmented control
	if ui.preset then
		for _, b in ipairs(ui.preset:GetChildren()) do
			if b:IsA("TextButton") then
				b.Size = UDim2.new(1/3, -4, 1, -6)
				b.Position = UDim2.new(b.Position.X.Scale, 2, 0, 3)
			end
		end
	end

	local function relayout()
		local side = window.Size.X.Offset < 420 and 94 or 116
		local left = 8 + side + 8
		box.Position, box.Size = UDim2.fromOffset(8, TOP), UDim2.fromOffset(side, 30)
		chips.Position = UDim2.fromOffset(8, TOP + 36)
		-- short screens: hide the profile so more categories fit
		profile.Visible = window.Size.Y.Offset >= 340
		chips.Size = UDim2.new(0, side, 1, -(TOP + 36 + (profile.Visible and 46 or 8)))
		profile.Position, profile.Size = UDim2.new(0, 8, 1, -44), UDim2.fromOffset(side, 40)
		line.Position, line.Size = UDim2.fromOffset(left - 4, TOP), UDim2.new(0, 1, 1, -(TOP + 8))
		panel.Position = UDim2.fromOffset(left, TOP)
		panel.Size = UDim2.new(1, -(left + 4), 1, -(TOP + 30))
		result.Position = UDim2.new(0, left, 1, -28)
		result.Size = UDim2.new(1, -(left + 8), 0, 24)
	end

	local selected = "All"
	local chipButtons = {}
	local names = {
		{"All", "🏠", "Home"}, {"FPS", "🚀", "Boost"},
		{"Auto", "💤", "Auto"},
		{"Visual", "👁", "Visuals"}, {"Cheat", "🎯", "Cheat"}, {"Movement", "🏃", "Movement"},
		{"Fun", "🎭", "Avatar"}, {"Emote", "💃", "Emotes"}, {"Chaos", "🌀", "Chaos"},
		{"Players", "👥", "Players"}, {"Server", "🌐", "Server"}, {"Active", "✅", "Enabled"},
		{"Settings", "⚙️", "Settings"},
	}

	local function isOn(obj)
		if obj == ui.preset then return hub.preset ~= nil and hub.preset() ~= "Default" end
		if obj == ui.cap then return extra.cap > 0 end
		return obj:GetAttribute("On") == true
	end

	-- words shown on the row can be searched too
	local function shownText(obj)
		if not (obj:IsA("TextButton") or obj:IsA("TextLabel")) then return "" end
		return (obj:GetAttribute("Label") or obj.Text):lower()
	end

	function filter()
		local query = {}
		for word in box.Text:lower():gmatch("%S+") do table.insert(query, word) end
		wipe.Visible = box.Text ~= ""
		local total = 0
		for _, section in ipairs(sections) do
			local shown = 0
			local closed = section.closed and #query == 0
			for _, entry in ipairs(section.items) do
				local obj = entry[1]
				local match
				if #query > 0 then
					local words = entry[2] .. " " .. section.tab:lower() .. " " .. shownText(obj) .. " " .. (entry.hint or ""):lower()
					match = true
					for _, word in ipairs(query) do
						if not words:find(word, 1, true) then match = false break end
					end
				elseif selected == "Active" then
					match = isOn(obj)
				else
					match = selected == "All" or selected == section.tab
				end
				obj.Visible = match and not closed and (not entry.gate or entry.gate())
				if match then shown += 1 end
			end
			section.card.Visible = shown > 0
			section.arrow.Text = closed and "▶" or "▼"
			total += shown
		end
		empty.Text = (selected == "Active" and #query == 0) and "Nothing is turned on yet"
			or "No features match your search"
		empty.Visible = total == 0
		for name, chip in pairs(chipButtons) do
			local active = name == selected and #query == 0
			chip.BackgroundTransparency = active and 0 or 1
			chip.TextColor3 = active and white or muted
			chip.Mark.Visible = active
		end
		panel.CanvasPosition = Vector2.new()
	end
	hub.refilter = filter -- the Cheat rows use this when the aimbot is switched

	for i, entry in ipairs(names) do
		local name = entry[1]
		local chip = make("TextButton", chips, {
			Size = UDim2.new(1, -4, 0, 28), Text = "  " .. entry[2] .. "  " .. entry[3], LayoutOrder = i,
			TextSize = 12, Font = Enum.Font.GothamBold, BackgroundColor3 = Color3.fromRGB(44, 46, 96),
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		})
		make("Frame", chip, {Name = "Mark", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(3, 14), BackgroundColor3 = CYAN, Visible = false})
		chipButtons[name] = chip
		press(chip, function()
			selected = name
			box.Text = ""
			filter()
		end)
	end
	connect(box:GetPropertyChangedSignal("Text"), filter)

	-- small "2 on" badge on each section
	task.spawn(function()
		while alive do
			if window.Visible then
				for _, section in ipairs(sections) do
					local count = 0
					for _, entry in ipairs(section.items) do
						if isOn(entry[1]) then count += 1 end
					end
					section.badge.Visible = count > 0
					section.badge.Text = count .. " on"
				end
			end
			task.wait(0.5)
		end
	end)
	press(wipe, function() box.Text = "" end)

	-- redo the layout when the screen rotates or the window is maximized
	connect(window:GetPropertyChangedSignal("Size"), relayout)

	-- keep the small windows and the icon above the big box
	for _, child in ipairs(gui:GetChildren()) do
		if child == icon then child.ZIndex = 8
		elseif child:IsA("TextButton") then child.ZIndex = 9 -- minimap
		elseif child == bar then child.ZIndex = 2
		elseif child ~= window and child:IsA("GuiObject") then child.ZIndex = 5
		end
	end
	relayout()
	filter()
end)

-- Restore: bring back what was ON, then keep saving (one file per game)
feature("Restore", function()
	local HttpService = game:GetService("HttpService")
	local FILE = "AntiLagHub_settings_" .. game.PlaceId .. ".json"
	local toggles = {
		bar = infoBtn, bright = brightBtn, auto = autoBtn, over = overBtn, guard = ui.guard,
		xray = ui.xray, minimap = ui.minimap, monster = ui.monster, antiFling = ui.antiFling,
		partShield = ui.partShield, antiFall = ui.antiFall, bypass = ui.bypass,
		bypassHide = ui.bypassHide,
		jumpGuard = ui.jumpGuard, antiStuck = ui.antiStuck, wasd = ui.wasd, stream = ui.stream, afk = afkBtn,
		speed = ui.speed, floatKeys = ui.floatKeys, chaos = ui.chaos,
		aimbot = ui.aimbot, aimPredict = ui.aimPredict, aimAuto = ui.aimAuto, aimPing = ui.aimPing,
		espBody = ui.espBody, espName = ui.espName,
	}
	-- AFK goes last: it blacks out the screen
	local ORDER = {"antiStuck", "bar", "aimbot", "aimPredict", "aimAuto", "aimPing",
		"espBody", "espName", "bright",
		"auto", "over", "guard", "xray", "minimap", "monster", "antiFling", "partShield", "antiFall",
		"jumpGuard", "wasd", "floatKeys", "speed", "stream", "bypass", "bypassHide", "chaos", "afk"}
	local ready, last = false, ""

	local function current()
		local d = {minutes = minutes, limit = limit, preset = hub.preset and hub.preset() or "Default",
			x = window.Position.X.Offset, y = window.Position.Y.Offset, values = {}}
		for key, button in pairs(toggles) do d[key] = button:GetAttribute("On") == true end
		for key, value in pairs(hub.values) do d.values[key] = value.get() end
		return HttpService:JSONEncode(d)
	end

	local function saveNow()
		if not (ready and writefile) then return end
		local ok, now = pcall(current)
		if ok and now ~= last and pcall(writefile, FILE, now) then last = now end
	end

	local function restoreAll(d)
		if tonumber(d.x) and tonumber(d.y) then place(window, d.x, d.y) end
		if not prefs.remember then return end
		-- after Auto Load the character may not be there yet
		local waited = 0
		while alive and not me.Character and waited < 15 do waited += task.wait(0.5) end
		task.wait(1)
		if not alive then return end

		minutes = math.clamp(tonumber(d.minutes) or 5, 1, 60)
		limit = math.clamp(tonumber(d.limit) or 2200, 500, 6000)
		refresh()
		if hub.usePreset and (d.preset == "Low" or d.preset == "Medium" or d.preset == "High") then
			while busy and alive do task.wait(0.2) end
			if alive then hub.usePreset(d.preset) end
		end
		local values = type(d.values) == "table" and d.values or {}
		for key, value in pairs(values) do
			local target = hub.values[key]
			if target then pcall(target.set, value) end
		end
		for _, key in ipairs(ORDER) do
			local button = toggles[key]
			if alive and button and type(d[key]) == "boolean"
				and (button:GetAttribute("On") == true) ~= d[key] then
				task.spawn(ui.handlers[button])
			end
		end
		task.wait(2)
	end

	task.spawn(function()
		local ok, d = pcall(function()
			local source = isfile(FILE) and FILE or "AntiLagHub_settings.json"
			return isfile(source) and HttpService:JSONDecode(readfile(source))
		end)
		if ok and type(d) == "table" then
			local done, problem = pcall(restoreAll, d)
			if not done then warn("AntiLagHub [Restore]: " .. tostring(problem)) end
		end
		ready = true
		while alive do
			saveNow()
			task.wait(1.5)
		end
	end)

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		saveNow()
		ready = false
		previous()
	end
end)

if #failed > 0 then
	result.Text = "Failed: " .. table.concat(failed, ", ")
end
