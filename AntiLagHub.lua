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

-- AntiLag Hub v10.0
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
	if on and ui.stopChaos then ui.stopChaos() end -- release Chaos parts first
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

	notify("AntiLag Hub v10.0 ready")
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

	--============ touch controls: the jump button must be visible AND working ============--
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

	-- remove everything that stops the humanoid from jumping or moving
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

	-- jump the humanoid directly, without relying on the Roblox button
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

	-- touch on the button: if the game does not jump, we do
	connect(UIS.InputBegan, function(i, processed)
		if not armed() or not processed then return end
		if i.UserInputType ~= Enum.UserInputType.Touch
			and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if overJumpButton(i.Position) then doJump() end
	end)
	connect(UIS.JumpRequest, function()
		if armed() then doJump() end
	end)

	-- look after the humanoid while the aimbot is on (camera untouched)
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

	-- manual recovery (called from Settings > Character Recovery)
	hub.fixTouch = function()
		armTouch(12)
		pcall(enableControls)
		pcall(fixHumanoid)
		result.Text = "Jump button restored: try jumping now"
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

-- Gaze Emotes: catalog, saved list and playback settings in its own window.
-- Swipe the cards left / right (or use the arrows) to change pages.
feature("GazeEmotes", function()
	local HttpService = game:GetService("HttpService")
	local AvatarEditorService = game:GetService("AvatarEditorService")
	local FILE = "GazeEmotes_NewNEWN3WSaved.json" -- same file as the old script, so saves carry over
	local MOUSE, TOUCH = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch

	local TH = {
		bg = Color3.fromRGB(16, 16, 19), card = Color3.fromRGB(25, 25, 30),
		field = Color3.fromRGB(36, 36, 43), line = Color3.fromRGB(48, 48, 58),
		txt = Color3.fromRGB(238, 238, 244), sub = Color3.fromRGB(145, 145, 160),
		acc = Color3.fromRGB(122, 108, 255), ok = Color3.fromRGB(48, 176, 112),
		bad = Color3.fromRGB(205, 72, 82), gold = Color3.fromRGB(255, 204, 77),
	}
	local DEFAULTS = {stopMove = true, looped = true, speed = 1, timePos = 0, weight = 1,
		fadeIn = 0.1, fadeOut = 0.1, stopOthers = true, highPriority = true, sounds = true}
	local cfg = table.clone(DEFAULTS)

	-- =============== sounds ===============
	local SND = {
		click = {"rbxasset://sounds/clickfast.wav", 1.1, 0.4},
		off = {"rbxasset://sounds/clickfast.wav", 0.75, 0.4},
		ok = {"rbxasset://sounds/electronicpingshort.wav", 1.25, 0.25},
		err = {"rbxasset://sounds/electronicpingshort.wav", 0.55, 0.3},
	}
	local sounds = {}
	local function sfx(kind)
		if not cfg.sounds then return end
		pcall(function()
			local s = sounds[kind]
			if not s then
				s = Instance.new("Sound")
				s.SoundId, s.PlaybackSpeed, s.Volume = SND[kind][1], SND[kind][2], SND[kind][3]
				s.Parent = gui
				sounds[kind] = s
			end
			SoundService:PlayLocalSound(s)
		end)
	end

	-- =============== saved emotes ===============
	local saved = {}
	local function store()
		if not writefile then return end
		pcall(function() writefile(FILE, HttpService:JSONEncode(saved)) end)
	end
	local function nextIndex()
		local top = 0
		for _, e in ipairs(saved) do top = math.max(top, tonumber(e.Idx) or 0) end
		return top + 1
	end
	do
		local ok, data = pcall(function()
			if readfile and isfile and isfile(FILE) then
				return HttpService:JSONDecode(readfile(FILE))
			end
			return nil
		end)
		if ok and type(data) == "table" then
			local changed = false
			for i, e in ipairs(data) do
				if type(e) == "table" and tonumber(e.Id or e.AssetId) then
					if not e.Id then e.Id = tonumber(e.AssetId) changed = true end
					if not e.AnimationId then
						e.AnimationId = "rbxassetid://" .. tostring(e.AssetId or e.Id)
						changed = true
					end
					if e.Favorite == nil then e.Favorite = false changed = true end
					if not e.Price then e.Price = 0 changed = true end
					if not e.Idx then e.Idx = i changed = true end
					table.insert(saved, e)
				end
			end
			if changed then store() end
		end
	end
	local function findSaved(id)
		for i, e in ipairs(saved) do
			if e.Id == id then return i end
		end
		return nil
	end

	-- =============== playback ===============
	local resolved = {}
	-- catalog emote ID -> animation ID (returns nil when it cannot be resolved)
	local function resolve(id)
		local n = tonumber(id)
		if not n then return nil end
		if resolved[n] then return resolved[n] end
		local found
		pcall(function()
			local d = Instance.new("HumanoidDescription")
			d.WalkAnimation, d.RunAnimation, d.JumpAnimation = n, n, n
			d.FallAnimation, d.ClimbAnimation, d.SwimAnimation = n, n, n
			local model = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
			local animate = model:FindFirstChild("Animate")
			if animate then
				for _, folder in ipairs(animate:GetChildren()) do
					if folder:IsA("Folder") and string.lower(folder.Name) ~= "idle" then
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
				local objects = game:GetObjects("rbxassetid://" .. tostring(n))
				local function search(o)
					if o:IsA("Animation") and o.AnimationId ~= "" then
						found = tonumber(o.AnimationId:match("%d+"))
						if found then return end
					end
					for _, c in ipairs(o:GetChildren()) do
						if found then return end
						search(c)
					end
				end
				if objects and objects[1] then search(objects[1]) end
			end)
		end
		if found then resolved[n] = found end
		return found
	end

	local track, token, startedAt = nil, 0, 0
	local ghosted, rootWas = {}, nil -- collision changed while an emote plays

	local function solid()
		for part in pairs(ghosted) do
			if part.Parent then part.CanCollide = true end
		end
		table.clear(ghosted)
		if rootWas and rootWas.Parent then rootWas.CanCollide = false end
		rootWas = nil
	end

	local function stopEmote()
		token = token + 1
		if track then
			local old = track
			track = nil
			pcall(function() old:Stop(cfg.fadeOut) end)
		end
		solid()
	end

	local function humanoid()
		local char = me.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then return hum, char end
		return nil
	end

	local function priority()
		return cfg.highPriority and Enum.AnimationPriority.Action4 or Enum.AnimationPriority.Action
	end

	-- known = animation ID that is already resolved
	local function play(id, known)
		local hum = humanoid()
		if not hum then return end
		token = token + 1
		local mine = token
		task.spawn(function()
			local animId = known or resolve(id) or id
			if mine ~= token or not alive or humanoid() ~= hum then return end
			local ok, new = pcall(function()
				local a = Instance.new("Animation")
				a.AnimationId = "rbxassetid://" .. tostring(animId)
				local animator = hum:FindFirstChildOfClass("Animator") or hum
				return animator:LoadAnimation(a)
			end)
			if not ok or not new then
				sfx("err")
				result.Text = "This emote cannot be played here"
				return
			end
			if track then pcall(function() track:Stop(cfg.fadeOut) end) end
			local level = priority()
			new.Priority = level
			if cfg.stopOthers then
				local animator = hum:FindFirstChildOfClass("Animator")
				if animator then
					for _, other in ipairs(animator:GetPlayingAnimationTracks()) do
						if other ~= new and other.Priority ~= level then other:Stop() end
					end
				end
			end
			new.Looped = cfg.looped
			new:Play(cfg.fadeIn, cfg.weight == 0 and 0.001 or cfg.weight, cfg.speed)
			track, startedAt = new, os.clock()
			if cfg.timePos > 0 then
				local waited = 0
				while new.Length <= 0 and waited < 3 and mine == token do waited = waited + task.wait() end
				if mine == token and new.Length > 0 then new.TimePosition = cfg.timePos * new.Length end
			end
		end)
	end

	local function playSaved(e)
		local anim = tonumber(tostring(e.AnimationId):match("%d+"))
		if anim and anim ~= e.Id then
			play(e.Id, anim)
		else
			play(e.Id)
		end
	end

	-- your limbs do not push you around while you emote (restored afterwards)
	connect(RunService.Stepped, function()
		if not (track and track.IsPlaying) then return end
		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return end
		if not root.CanCollide then
			root.CanCollide = true
			rootWas = root
		end
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") and p ~= root and p.CanCollide then
				p.CanCollide = false
				ghosted[p] = true
			end
		end
	end)

	connect(RunService.Heartbeat, function()
		if not track then return end
		if not track.IsPlaying then
			if os.clock() - startedAt > 1 then stopEmote() end
			return
		end
		if track.Looped ~= cfg.looped then track.Looped = cfg.looped end
		if not cfg.stopMove then return end
		local hum, char = humanoid()
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not (hum and root) then return end
		if hum.MoveDirection.Magnitude > 0.1 or hum.Jump or root.AssemblyLinearVelocity.Magnitude > 3
			or hum:GetState() == Enum.HumanoidStateType.Jumping then
			stopEmote()
		end
	end)

	-- =============== window ===============
	local winW, winH = 480, 330
	local win = make("Frame", gui, {Size = UDim2.fromOffset(winW, winH), BackgroundColor3 = TH.bg,
		BackgroundTransparency = 0.04, Visible = false, Active = true})
	win:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 12)
	outline(win, TH.line)
	local scale = Instance.new("UIScale", win)

	local swiped = false -- true while a finger is sliding the cards
	local function tap(button, fn, sound)
		connect(button.Activated, function()
			if swiped then return end
			if sound ~= false then sfx(sound or "click") end
			fn()
		end)
	end
	local function label(parent, text, size, position, textSize, props)
		local l = make("TextLabel", parent, {Text = text, Size = size, Position = position,
			BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = textSize or 12,
			TextColor3 = TH.txt})
		for k, v in pairs(props or {}) do l[k] = v end
		return l
	end
	local function button(parent, text, size, position, color, fn, sound)
		local b = make("TextButton", parent, {Text = text, Size = size, Position = position,
			BackgroundColor3 = color or TH.field, AutoButtonColor = true, Font = Enum.Font.GothamBold,
			TextSize = 11, TextColor3 = TH.txt, TextTruncate = Enum.TextTruncate.AtEnd})
		if fn then tap(b, fn, sound) end
		return b
	end
	local function input(parent, hint, size, position)
		return make("TextBox", parent, {Text = "", PlaceholderText = hint, PlaceholderColor3 = TH.sub,
			Size = size, Position = position, BackgroundColor3 = TH.field, ClearTextOnFocus = false,
			Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = TH.txt, ClipsDescendants = true})
	end

	local header = make("Frame", win, {Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Active = true})
	local title = label(header, "Gaze Emotes", UDim2.fromOffset(96, 26), UDim2.fromOffset(12, 6), 13,
		{Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd})
	local tabBar = make("Frame", header, {Size = UDim2.new(1, -184, 0, 26), Position = UDim2.fromOffset(112, 6),
		BackgroundColor3 = TH.card})

	local function page(visible)
		return make("Frame", win, {Size = UDim2.new(1, -16, 1, -52), Position = UDim2.fromOffset(8, 44),
			BackgroundTransparency = 1, Visible = visible})
	end
	local catalogPage, savedPage, settingsPage = page(true), page(false), page(false)

	local currentTab = "c"
	local catalogTab, savedTab, settingsTab

	local function isR6()
		local char = me.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and hum.RigType == Enum.HumanoidRigType.R6
	end

	-- =============== card grid with slide pages ===============
	local function gridSize()
		local w, h = winW - 16, winH - 52 - 68
		local cols = math.max(1, math.floor((w + 6) / 114))
		local rows = math.max(1, math.floor((h + 6) / 106))
		return cols, rows, math.floor((w - (cols - 1) * 6) / cols), math.floor((h - (rows - 1) * 6) / rows)
	end
	local function perPage()
		local cols, rows = gridSize()
		return cols * rows
	end

	local function makeGrid(parent, emptyText)
		local grid = {}
		grid.view = make("Frame", parent, {Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -68),
			BackgroundTransparency = 1, ClipsDescendants = true, Active = true})
		grid.empty = label(parent, emptyText, UDim2.new(1, -20, 0, 40), UDim2.new(0, 10, 0.5, -20), 13,
			{TextColor3 = TH.sub, TextWrapped = true, Visible = false})
		-- direction: 1 = slide in from the right, -1 = from the left, 0 = no animation
		function grid.show(items, build, direction)
			local holder = make("Frame", grid.view, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
				Position = UDim2.fromScale(direction or 0, 0)})
			local cols, _, cardW, cardH = gridSize()
			for i, it in ipairs(items) do
				local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
				local card = build(holder, it, cardW, cardH)
				card.Position = UDim2.fromOffset(col * (cardW + 6), row * (cardH + 6))
			end
			local old = grid.holder
			grid.holder = holder
			if old then
				if direction and direction ~= 0 then
					tween(old, 0.2, {Position = UDim2.fromScale(-direction, 0)})
					task.delay(0.22, function() old:Destroy() end)
				else
					old:Destroy()
				end
			end
			if direction and direction ~= 0 then tween(holder, 0.2, {Position = UDim2.fromScale(0, 0)}) end
			grid.empty.Visible = #items == 0
		end
		function grid.clear()
			if grid.holder then grid.holder:Destroy() grid.holder = nil end
			grid.empty.Visible = false
		end
		return grid
	end

	local function makeCard(holder, it, assetId, width, height)
		local card = make("Frame", holder, {Size = UDim2.fromOffset(width, height), BackgroundColor3 = TH.card})
		outline(card, TH.line)
		make("ImageLabel", card, {Size = UDim2.new(1, -8, 1, -50), Position = UDim2.fromOffset(4, 4),
			BackgroundColor3 = TH.field, BackgroundTransparency = 0.4, ScaleType = Enum.ScaleType.Fit,
			Image = "rbxthumb://type=Asset&id=" .. tostring(assetId) .. "&w=150&h=150"})
		label(card, tostring(it.Name or "Unknown"), UDim2.new(1, -8, 0, 16), UDim2.new(0, 4, 1, -44), 10,
			{TextTruncate = Enum.TextTruncate.AtEnd})
		local price = tonumber(it.Price)
		label(card, (price and price > 0) and ("R$" .. price) or "Free", UDim2.fromOffset(40, 14),
			UDim2.fromOffset(7, 7), 9, {BackgroundTransparency = 0.2, BackgroundColor3 = TH.bg,
			Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2})
		return card
	end
	local function cardIcon(card, text, y, fn)
		local b = button(card, text, UDim2.fromOffset(20, 20), UDim2.new(1, -25, 0, y), TH.bg, fn, "ok")
		b.ZIndex = 3
		return b
	end
	local function cardButton(card, text, right, color, fn, sound)
		return button(card, text, UDim2.new(0.5, -6, 0, 22),
			right and UDim2.new(0.5, 2, 1, -26) or UDim2.new(0, 4, 1, -26), color, fn, sound)
	end
	local function copy(b, text, icon)
		local set = setclipboard or toclipboard
		local ok = set and pcall(set, text)
		b.Text = ok and "✅" or "✖"
		task.delay(0.7, function()
			if b.Parent then b.Text = icon end
		end)
	end

	local function footer(parent)
		local prev = button(parent, "‹ Prev", UDim2.fromOffset(86, 28), UDim2.new(0, 0, 1, -28))
		local nextB = button(parent, "Next ›", UDim2.fromOffset(86, 28), UDim2.new(1, -86, 1, -28))
		local box = input(parent, "Page", UDim2.new(1, -192, 0, 28), UDim2.new(0, 96, 1, -28))
		box.BackgroundTransparency, box.TextColor3, box.TextSize = 1, TH.sub, 11
		box.ClearTextOnFocus = true
		return prev, nextB, box
	end

	-- =============== catalog ===============
	local SORTS = {
		{"Relevance", "Relevance"}, {"PriceHighToLow", "Price H→L"}, {"PriceLowToHigh", "Price L→H"},
		{"MostFavorited", "Most Fav"}, {"RecentlyCreated", "Recent"}, {"Bestselling", "Bestsell"},
	}
	local sortIndex, query = 1, ""
	local results, pages, finished = {}, nil, true
	local catalogAt, generation, loading, searched = 1, 0, false, false

	local searchBox = input(catalogPage, "Search emotes...", UDim2.new(1, -142, 0, 28), UDim2.new())
	local sortButton = button(catalogPage, "Sort: Relevance", UDim2.fromOffset(100, 28), UDim2.new(1, -136, 0, 0))
	local refreshButton = button(catalogPage, "↻", UDim2.fromOffset(30, 28), UDim2.new(1, -30, 0, 0))
	refreshButton.TextSize = 16
	local catalogGrid = makeGrid(catalogPage, "No emotes found")
	local cPrev, cNext, cPageBox = footer(catalogPage)

	local renderSaved -- forward

	local function catalogCard(holder, it, width, height)
		local assetId = it.AssetId or it.Id
		local card = makeCard(holder, it, assetId, width, height)
		local link
		link = cardIcon(card, "🔗", 6, function()
			copy(link, "https://www.roblox.com/catalog/" .. tostring(it.Id), "🔗")
		end)
		cardButton(card, "Play", false, TH.acc, function() play(assetId) end)
		local save
		save = cardButton(card, findSaved(it.Id) and "Saved ✓" or "Save", true, TH.field, function()
			if findSaved(it.Id) then
				sfx("err")
				save.Text = "Already"
				task.delay(0.7, function()
					if save.Parent then save.Text = "Saved ✓" end
				end)
				return
			end
			local entry = {Id = it.Id, AssetId = assetId, Name = it.Name or "Unknown",
				AnimationId = "rbxassetid://" .. tostring(assetId), Favorite = false,
				Price = it.Price or 0, Idx = nextIndex()}
			table.insert(saved, entry)
			store()
			save.Text = "Saved ✓"
			sfx("ok")
			renderSaved()
			task.spawn(function()
				local anim = resolve(assetId)
				if anim then
					entry.AnimationId = "rbxassetid://" .. tostring(anim)
					store()
				end
			end)
		end, false)
		return card
	end

	local function newSearch()
		if isR6() then
			local only = {{Id = 115314801778772, AssetId = 115314801778772,
				Name = "Dance If Youre The Best", Price = 0}}
			return {IsFinished = true, GetCurrentPage = function() return only end}
		end
		local function run(limit)
			local params = CatalogSearchParams.new()
			params.SearchKeyword = query
			params.CategoryFilter = Enum.CatalogCategoryFilter.None
			params.SalesTypeFilter = Enum.SalesTypeFilter.All
			params.AssetTypes = {Enum.AvatarAssetType.EmoteAnimation}
			params.IncludeOffSale = true
			params.SortType = Enum.CatalogSortType[SORTS[sortIndex][1]]
			params.Limit = limit
			return AvatarEditorService:SearchCatalog(params)
		end
		local ok, found = pcall(run, 30)
		if not ok then ok, found = pcall(run, 10) end
		return ok and found or nil
	end

	local function addResults()
		local ok, list = pcall(function() return pages:GetCurrentPage() end)
		if not ok or type(list) ~= "table" then return false end
		for _, it in ipairs(list) do table.insert(results, it) end
		finished = pages.IsFinished == true
		return true
	end

	-- load until "count" results exist (or the catalog has no more)
	local function fetch(count, gen)
		while #results < count and not finished do
			local ok = pcall(function() pages:AdvanceToNextPageAsync() end)
			if gen ~= generation then return false end
			if not ok or not addResults() then return false end
		end
		return true
	end

	local function catalogFooter()
		cPrev.Visible = catalogAt > 1
		cNext.Visible = #results > catalogAt * perPage() or not finished
		cPageBox.Text = catalogAt .. " / Enter page"
	end

	local function renderCatalog(direction)
		local per, list = perPage(), {}
		for i = (catalogAt - 1) * per + 1, math.min(catalogAt * per, #results) do
			table.insert(list, results[i])
		end
		catalogGrid.show(list, catalogCard, direction)
		catalogFooter()
	end

	local function goCatalog(target, direction)
		if loading or not pages then return end
		target = math.max(1, math.floor(target))
		loading = true
		local gen = generation
		task.spawn(function()
			cPageBox.Text = "Loading..."
			local ok, complete = pcall(fetch, target * perPage(), gen)
			if gen ~= generation then return end
			loading = false
			local last = math.max(1, math.ceil(#results / perPage()))
			target = math.min(target, last)
			if not (ok and complete) then
				sfx("err")
				result.Text = "Gaze Emotes: could not load more, try again"
			end
			if target == catalogAt then catalogFooter() return end
			catalogAt = target
			renderCatalog(direction)
		end)
	end

	local function search(text)
		generation = generation + 1
		local gen = generation
		query, catalogAt, results, pages, finished = text or "", 1, {}, nil, true
		loading, searched = true, true
		catalogGrid.clear()
		cPrev.Visible, cNext.Visible = false, false
		cPageBox.Text = "Loading..."
		task.spawn(function()
			local found = newSearch()
			if gen ~= generation then return end
			if not found then
				loading, searched = false, false
				cPageBox.Text = "ERROR: press ↻"
				return
			end
			pages = found
			addResults()
			pcall(fetch, perPage(), gen)
			if gen ~= generation then return end
			loading = false
			renderCatalog(0)
		end)
	end

	tap(refreshButton, function() search(searchBox.Text) end)
	connect(searchBox.FocusLost, function(enter)
		if enter then search(searchBox.Text) end
	end)
	tap(sortButton, function()
		sortIndex = sortIndex % #SORTS + 1
		sortButton.Text = "Sort: " .. SORTS[sortIndex][2]
		search(query)
	end)
	connect(cPageBox.FocusLost, function(enter)
		local n = tonumber(cPageBox.Text:match("%d+"))
		if enter and n then
			goCatalog(math.min(n, 200), n > catalogAt and 1 or -1)
		elseif not loading then
			catalogFooter()
		end
	end)

	-- =============== saved ===============
	local SAVED_SORTS = {"Newest", "Oldest", "A-Z", "Z-A", "Price H-L", "Price L-H"}
	local savedSort, savedAt, savedPages = 1, 1, 1
	local favOnly, maxPrice, minPrice = false, nil, nil

	local savedSearch = input(savedPage, "Search saved...", UDim2.new(1, -226, 0, 28), UDim2.new())
	local savedSortButton = button(savedPage, "Sort: Newest", UDim2.fromOffset(96, 28), UDim2.new(1, -220, 0, 0))
	local filterButton = button(savedPage, "Filter", UDim2.fromOffset(56, 28), UDim2.new(1, -118, 0, 0))
	local addButton = button(savedPage, "+ Add", UDim2.fromOffset(56, 28), UDim2.new(1, -56, 0, 0), TH.acc)
	local savedGrid = makeGrid(savedPage, "Nothing here yet. Press Save in Catalog, or + Add.")
	local sPrev, sNext, sPageBox = footer(savedPage)

	local function savedCard(holder, e, width, height)
		local card = makeCard(holder, e, e.AssetId or e.Id, width, height)
		local copyId
		copyId = cardIcon(card, "📋", 6, function()
			copy(copyId, tostring(e.AnimationId):match("%d+") or tostring(e.Id), "📋")
		end)
		local star = cardIcon(card, e.Favorite and "★" or "☆", 28, function()
			e.Favorite = not e.Favorite
			store()
			renderSaved()
		end)
		star.TextSize = 14
		star.TextColor3 = e.Favorite and TH.gold or TH.sub
		cardButton(card, "Play", false, TH.acc, function() playSaved(e) end)
		cardButton(card, "Remove", true, TH.bad, function()
			local i = findSaved(e.Id)
			if i then
				table.remove(saved, i)
				store()
				renderSaved()
			end
		end, "off")
		return card
	end

	function renderSaved(direction)
		local q, list = savedSearch.Text:lower(), {}
		for _, e in ipairs(saved) do
			local price = tonumber(e.Price) or 0
			if (q == "" or tostring(e.Name or ""):lower():find(q, 1, true))
				and (not favOnly or e.Favorite)
				and (not maxPrice or price <= maxPrice)
				and (not minPrice or price >= minPrice) then
				table.insert(list, e)
			end
		end
		table.sort(list, function(a, b)
			if a.Favorite ~= b.Favorite then return a.Favorite == true end
			local an, bn = tostring(a.Name or ""):lower(), tostring(b.Name or ""):lower()
			local ap, bp = tonumber(a.Price) or 0, tonumber(b.Price) or 0
			local ai, bi = tonumber(a.Idx) or 0, tonumber(b.Idx) or 0
			if savedSort == 2 then return ai < bi end
			if savedSort == 3 and an ~= bn then return an < bn end
			if savedSort == 4 and an ~= bn then return an > bn end
			if savedSort == 5 and ap ~= bp then return ap > bp end
			if savedSort == 6 and ap ~= bp then return ap < bp end
			return ai > bi
		end)
		local per = perPage()
		savedPages = math.max(1, math.ceil(#list / per))
		savedAt = math.clamp(savedAt, 1, savedPages)
		local shown = {}
		for i = (savedAt - 1) * per + 1, math.min(savedAt * per, #list) do table.insert(shown, list[i]) end
		savedGrid.show(shown, savedCard, direction)
		sPrev.Visible, sNext.Visible = savedAt > 1, savedAt < savedPages
		sPageBox.Text = savedAt .. " / " .. savedPages
	end

	local function goSaved(target, direction)
		target = math.clamp(math.floor(target), 1, savedPages)
		if target == savedAt then sPageBox.Text = savedAt .. " / " .. savedPages return end
		savedAt = target
		renderSaved(direction)
	end

	tap(savedSortButton, function()
		savedSort = savedSort % #SAVED_SORTS + 1
		savedSortButton.Text = "Sort: " .. SAVED_SORTS[savedSort]
		savedAt = 1
		renderSaved()
	end)
	connect(savedSearch:GetPropertyChangedSignal("Text"), function()
		savedAt = 1
		renderSaved()
	end)
	connect(sPageBox.FocusLost, function(enter)
		local n = tonumber(sPageBox.Text:match("%d+"))
		if enter and n then
			goSaved(n, n > savedAt and 1 or -1)
		else
			sPageBox.Text = savedAt .. " / " .. savedPages
		end
	end)

	local function turn(step)
		if currentTab == "c" then
			if step > 0 and not cNext.Visible then return end
			if step < 0 and catalogAt <= 1 then return end
			goCatalog(catalogAt + step, step)
		elseif currentTab == "s" then
			goSaved(savedAt + step, step)
		end
	end
	tap(cPrev, function() turn(-1) end)
	tap(cNext, function() turn(1) end)
	tap(sPrev, function() turn(-1) end)
	tap(sNext, function() turn(1) end)

	-- =============== popups: add and filter ===============
	local overlay = make("TextButton", win, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 50})
	local function popup(height, heading)
		local f = make("Frame", overlay, {Size = UDim2.fromOffset(240, height), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = TH.card, Active = true, Visible = false,
			ZIndex = 51})
		outline(f, TH.line)
		label(f, heading, UDim2.new(1, 0, 0, 30), UDim2.new(), 13, {Font = Enum.Font.GothamBold})
		return f
	end
	local addForm = popup(164, "Add Custom Emote")
	local filterForm = popup(198, "Filters")
	local function closePopups()
		overlay.Visible, addForm.Visible, filterForm.Visible = false, false, false
	end
	local function openPopup(form)
		closePopups()
		overlay.Visible, form.Visible = true, true
	end

	local addId = input(addForm, "Animation or Asset ID", UDim2.new(1, -20, 0, 30), UDim2.fromOffset(10, 34))
	local addName = input(addForm, "Custom Name (Optional)", UDim2.new(1, -20, 0, 30), UDim2.fromOffset(10, 70))
	button(addForm, "Cancel", UDim2.new(0.5, -14, 0, 30), UDim2.fromOffset(10, 122), TH.field, closePopups, "off")
	local addConfirm
	local function flash(text)
		sfx("err")
		addConfirm.Text = text
		task.delay(1, function() addConfirm.Text = "Add Emote" end)
	end
	addConfirm = button(addForm, "Add Emote", UDim2.new(0.5, -14, 0, 30), UDim2.new(0.5, 4, 0, 122), TH.acc, function()
		local id = tonumber(addId.Text:match("%d+"))
		if not id then flash("Invalid ID!") return end
		if findSaved(id) then flash("Already Exists!") return end
		local name = addName.Text ~= "" and addName.Text or ("Custom ID: " .. id)
		local entry = {Id = id, AssetId = id, Name = name, AnimationId = "rbxassetid://" .. id,
			Favorite = false, Price = 0, Idx = nextIndex()}
		table.insert(saved, entry)
		store()
		sfx("ok")
		closePopups()
		renderSaved()
		task.spawn(function()
			local anim = resolve(id)
			if anim then
				entry.AnimationId = "rbxassetid://" .. tostring(anim)
				store()
			end
		end)
	end, false)
	tap(addButton, function()
		addId.Text, addName.Text = "", ""
		openPopup(addForm)
	end)

	local favButton
	local function paintFav()
		favButton.Text = "Show favorites only? " .. (favOnly and "YES" or "NO")
		favButton.BackgroundColor3 = favOnly and TH.gold or TH.field
		favButton.TextColor3 = favOnly and TH.bg or TH.txt
	end
	local maxBox = input(filterForm, "Max price", UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 96))
	local minBox = input(filterForm, "Min price", UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 128))
	button(filterForm, "Reset Filters", UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 32), TH.field, function()
		favOnly, maxPrice, minPrice = false, nil, nil
		maxBox.Text, minBox.Text = "", ""
		paintFav()
		closePopups()
		savedAt = 1
		renderSaved()
	end, "off")
	favButton = button(filterForm, "", UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 64), TH.field, function()
		favOnly = not favOnly
		paintFav()
	end)
	paintFav()
	button(filterForm, "Apply Filters", UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 162), TH.acc, function()
		maxPrice, minPrice = tonumber(maxBox.Text), tonumber(minBox.Text)
		if not maxPrice then maxBox.Text = "" end
		if not minPrice then minBox.Text = "" end
		closePopups()
		savedAt = 1
		renderSaved()
	end, "ok")
	tap(filterButton, function() openPopup(filterForm) end)

	-- =============== settings ===============
	local settings = make("ScrollingFrame", settingsPage, {Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = TH.line})
	make("UIListLayout", settings, {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
	local rowOrder, painters = 0, {}
	local function settingRow(height)
		rowOrder = rowOrder + 1
		return make("Frame", settings, {Size = UDim2.new(1, -8, 0, height), BackgroundColor3 = TH.card,
			LayoutOrder = rowOrder})
	end
	local function paintSettings()
		for _, fn in ipairs(painters) do fn() end
	end
	local function applyLive(key)
		if not (track and track.IsPlaying) then return end
		if key == "speed" then
			track:AdjustSpeed(cfg.speed)
		elseif key == "weight" then
			track:AdjustWeight(cfg.weight == 0 and 0.001 or cfg.weight)
		elseif key == "timePos" and track.Length > 0 then
			track.TimePosition = cfg.timePos * track.Length
		elseif key == "looped" then
			track.Looped = cfg.looped
		end
	end

	rowOrder = rowOrder + 1
	local reset = button(settings, "Reset Settings", UDim2.new(1, -8, 0, 30), UDim2.new(), TH.field, nil)
	reset.LayoutOrder = rowOrder

	local function toggle(name, key)
		local row = settingRow(34)
		label(row, name, UDim2.new(1, -66, 1, 0), UDim2.fromOffset(10, 0), 12,
			{TextXAlignment = Enum.TextXAlignment.Left})
		local b = button(row, "", UDim2.fromOffset(36, 20), UDim2.new(1, -46, 0.5, -10), TH.field, nil)
		b.AutoButtonColor = false
		b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		local knob = make("Frame", b, {Size = UDim2.fromOffset(14, 14), BackgroundColor3 = white})
		local function paint()
			b.BackgroundColor3 = cfg[key] and TH.acc or TH.field
			knob.Position = cfg[key] and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
		end
		table.insert(painters, paint)
		tap(b, function()
			cfg[key] = not cfg[key]
			paint()
			applyLive(key)
			sfx(cfg[key] and "click" or "off")
		end, false)
	end

	local function slider(name, key, low, high)
		local row = settingRow(46)
		label(row, name, UDim2.new(1, -80, 0, 18), UDim2.fromOffset(10, 5), 12,
			{TextXAlignment = Enum.TextXAlignment.Left})
		local box = input(row, "", UDim2.fromOffset(52, 18), UDim2.new(1, -62, 0, 5))
		box.TextSize = 11
		local hit = make("Frame", row, {Size = UDim2.new(1, -28, 0, 18), Position = UDim2.fromOffset(14, 25),
			BackgroundTransparency = 1, Active = true})
		local rail = make("Frame", hit, {Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0.5, -2),
			BackgroundColor3 = TH.field})
		local fill = make("Frame", rail, {Size = UDim2.new(), BackgroundColor3 = TH.acc})
		local knob = make("Frame", rail, {Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = white})
		local function paint()
			local at = math.clamp((cfg[key] - low) / (high - low), 0, 1)
			box.Text = string.format("%.2f", cfg[key])
			fill.Size = UDim2.new(at, 0, 1, 0)
			knob.Position = UDim2.new(at, 0, 0.5, 0)
		end
		table.insert(painters, paint)
		local function set(v)
			cfg[key] = math.clamp(v, low, high)
			paint()
			applyLive(key)
		end
		local finger
		local function move(i)
			local at = math.clamp((i.Position.X - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X), 0, 1)
			set(math.floor((low + (high - low) * at) * 100) / 100)
		end
		connect(hit.InputBegan, function(i)
			if i.UserInputType == TOUCH or i.UserInputType == MOUSE then
				finger, settings.ScrollingEnabled = i, false
				sfx("click")
				move(i)
			end
		end)
		connect(UIS.InputChanged, function(i)
			if finger and (i == finger or (finger.UserInputType == MOUSE
				and i.UserInputType == Enum.UserInputType.MouseMovement)) then move(i) end
		end)
		connect(UIS.InputEnded, function(i)
			if finger and (i == finger or i.UserInputType == MOUSE) then
				finger, settings.ScrollingEnabled = nil, true
			end
		end)
		connect(box.FocusLost, function()
			local typed = tonumber(box.Text)
			if typed then set(typed) else paint() end
		end)
	end

	toggle("Stop Emote When Moving", "stopMove")
	toggle("Looped", "looped")
	slider("Speed", "speed", 0, 5)
	slider("Time Position", "timePos", 0, 1)
	slider("Weight", "weight", 0, 1)
	slider("Fade In", "fadeIn", 0, 2)
	slider("Fade Out", "fadeOut", 0, 2)
	toggle("Stop Other Animations On Play", "stopOthers")
	toggle("High Priority", "highPriority")
	toggle("UI Sounds", "sounds")
	paintSettings()
	tap(reset, function()
		for k, v in pairs(DEFAULTS) do cfg[k] = v end
		paintSettings()
		for k in pairs(DEFAULTS) do applyLive(k) end
	end, "ok")

	-- =============== tabs ===============
	local function showTab(name)
		currentTab = name
		catalogPage.Visible = name == "c"
		savedPage.Visible = name == "s"
		settingsPage.Visible = name == "t"
		for key, b in pairs({c = catalogTab, s = savedTab, t = settingsTab}) do
			b.BackgroundColor3 = key == name and TH.acc or TH.card
			b.TextColor3 = key == name and white or TH.sub
		end
	end
	catalogTab = button(tabBar, "Catalog", UDim2.new(1 / 3, -4, 1, -4), UDim2.fromOffset(2, 2), TH.acc, function()
		showTab("c")
	end)
	savedTab = button(tabBar, "Saved", UDim2.new(1 / 3, -4, 1, -4), UDim2.new(1 / 3, 2, 0, 2), TH.card, function()
		showTab("s")
		renderSaved()
	end)
	settingsTab = button(tabBar, "Settings", UDim2.new(1 / 3, -4, 1, -4), UDim2.new(2 / 3, 2, 0, 2), TH.card, function()
		showTab("t")
	end)

	-- R6 characters have no Saved tab (same as the old script)
	local rigShown
	local function applyRig()
		local r6 = isR6()
		if r6 == rigShown then return end
		local changed = rigShown ~= nil
		rigShown = r6
		title.Text = r6 and "Gaze Smotes" or "Gaze Emotes"
		catalogTab.Text = r6 and "Anim" or "Catalog"
		savedTab.Visible = not r6
		local w = r6 and 1 / 2 or 1 / 3
		catalogTab.Size = UDim2.new(w, -4, 1, -4)
		settingsTab.Size = UDim2.new(w, -4, 1, -4)
		settingsTab.Position = UDim2.new(1 - w, 2, 0, 2)
		if r6 and currentTab == "s" then showTab("c") end
		if changed then searched = false end
	end

	-- =============== open / close / move / resize ===============
	local fromHub, armed = false, false

	local function screenSize()
		local s = gui.AbsoluteSize
		if s.X > 0 then return s end
		return workspace.CurrentCamera.ViewportSize
	end
	local function fitScale()
		local s = screenSize()
		return math.clamp(math.min(s.X * 0.96 / winW, s.Y * 0.94 / winH), 0.5, 1.15)
	end
	local function center()
		local s, k = screenSize(), fitScale()
		scale.Scale = k
		win.Position = UDim2.fromOffset(math.max(0, (s.X - winW * k) / 2), math.max(0, (s.Y - winH * k) / 2))
	end

	local function redraw()
		if pages and not loading then
			catalogAt = math.clamp(catalogAt, 1, math.max(1, math.ceil(#results / perPage())))
			renderCatalog(0)
		end
		renderSaved()
	end

	local function open(hubClosed)
		fromHub, armed = hubClosed == true, true
		if fromHub then windowOpen, window.Visible = false, false end
		applyRig()
		win.Visible = true
		center()
		local k = scale.Scale
		scale.Scale = k * 0.9
		tween(scale, 0.16, {Scale = k})
		renderSaved()
		if not searched then search(searchBox.Text) end
	end
	local function close()
		win.Visible = false
		closePopups()
		if fromHub then
			fromHub = false
			ui.showHub(true)
		end
	end

	button(header, "■", UDim2.fromOffset(26, 26), UDim2.new(1, -66, 0, 6), TH.field, stopEmote, "off")
	button(header, "✕", UDim2.fromOffset(26, 26), UDim2.new(1, -34, 0, 6), TH.field, close, "off")

	local grip = make("TextButton", win, {Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -16, 1, -16),
		BackgroundTransparency = 1, Text = "◢", TextColor3 = TH.sub, TextSize = 10, ZIndex = 10})
	local moving, sizing -- {finger, start, origin}
	local function same(state, i)
		return state and (i == state.finger or (state.finger.UserInputType == MOUSE
			and i.UserInputType == Enum.UserInputType.MouseMovement))
	end
	connect(header.InputBegan, function(i)
		if i.UserInputType == TOUCH or i.UserInputType == MOUSE then
			moving = {finger = i, start = i.Position, origin = win.AbsolutePosition - gui.AbsolutePosition}
		end
	end)
	connect(grip.InputBegan, function(i)
		if i.UserInputType == TOUCH or i.UserInputType == MOUSE then
			sizing = {finger = i, start = i.Position, origin = Vector2.new(winW, winH)}
		end
	end)

	-- swipe the cards left / right to change pages
	local swipe
	connect(UIS.InputBegan, function(i)
		if not (i.UserInputType == TOUCH or i.UserInputType == MOUSE) then return end
		swiped, swipe = false, nil
		if not win.Visible or overlay.Visible or currentTab == "t" then return end
		local grid = currentTab == "c" and catalogGrid or savedGrid
		local p, a, s = i.Position, grid.view.AbsolutePosition, grid.view.AbsoluteSize
		if p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y then
			swipe = {finger = i, start = p, grid = grid, last = p}
		end
	end)
	connect(UIS.InputChanged, function(i)
		if same(moving, i) then
			local d, s, size = i.Position - moving.start, screenSize(), win.AbsoluteSize
			win.Position = UDim2.fromOffset(
				math.clamp(moving.origin.X + d.X, 0, math.max(0, s.X - size.X)),
				math.clamp(moving.origin.Y + d.Y, 0, math.max(0, s.Y - size.Y)))
		end
		if same(sizing, i) then
			local d, k, s = i.Position - sizing.start, scale.Scale, screenSize()
			winW = math.floor(math.clamp(sizing.origin.X + d.X / k, 400, math.max(400, s.X / k)))
			winH = math.floor(math.clamp(sizing.origin.Y + d.Y / k, 280, math.max(280, s.Y / k)))
			win.Size = UDim2.fromOffset(winW, winH)
		end
		if same(swipe, i) then
			swipe.last = i.Position
			local d = i.Position - swipe.start
			if d.Magnitude > 14 then swiped = true end
			if swiped and swipe.grid.holder then
				swipe.grid.holder.Position = UDim2.fromOffset(d.X / scale.Scale, 0)
			end
		end
	end)
	connect(UIS.InputEnded, function(i)
		local function ends(state)
			return state and (i == state.finger or (i.UserInputType == MOUSE
				and state.finger.UserInputType == MOUSE))
		end
		if ends(moving) then moving = nil end
		if ends(sizing) then
			sizing = nil
			redraw()
		end
		if ends(swipe) then
			local d, grid = swipe.last - swipe.start, swipe.grid
			swipe = nil
			if not swiped then return end
			local before = currentTab == "c" and catalogAt or savedAt
			local holder = grid.holder
			if math.abs(d.X) > 50 and math.abs(d.X) > math.abs(d.Y) then
				turn(d.X < 0 and 1 or -1)
			end
			-- no page change: slide the cards back into place
			if holder and holder == grid.holder and before == (currentTab == "c" and catalogAt or savedAt) then
				tween(holder, 0.15, {Position = UDim2.new()})
			end
		end
	end)

	-- PC: ← / → change pages, G opens / closes (after Gaze Emotes was opened once)
	connect(UIS.InputBegan, function(i, used)
		if used or UIS:GetFocusedTextBox() then return end
		if i.KeyCode == Enum.KeyCode.G and armed then
			if win.Visible then close() else open(window.Visible) end
		elseif win.Visible and i.KeyCode == Enum.KeyCode.Right then
			turn(1)
		elseif win.Visible and i.KeyCode == Enum.KeyCode.Left then
			turn(-1)
		end
	end)

	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		task.delay(0.3, function()
			if alive and win.Visible then center() end
		end)
	end)
	connect(me.CharacterAdded, function(char)
		token, track = token + 1, nil
		table.clear(ghosted)
		rootWas = nil
		char:WaitForChild("Humanoid", 10)
		if not alive then return end
		applyRig()
		if win.Visible and not searched then search(searchBox.Text) end
	end)

	-- =============== hub buttons ===============
	ui.gaze = item("TextButton", 36, "Gaze Emotes", blue)
	press(ui.gaze, function() open(true) end)

	local quick = make("TextButton", gui, {Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(42, 42),
		Text = "G", TextColor3 = white, TextSize = 18, Font = Enum.Font.GothamBold, BackgroundColor3 = TH.bg,
		Visible = false})
	quick:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 13)
	outline(quick, TH.acc)
	draggable(quick, quick, function()
		beep()
		if win.Visible then close() else open(false) end
	end)
	ui.gazeQuick = item("TextButton", 36, "", red)
	setToggle(ui.gazeQuick, "Gaze Quick Button", false)
	press(ui.gazeQuick, function()
		quick.Visible = not quick.Visible
		setToggle(ui.gazeQuick, "Gaze Quick Button", quick.Visible)
	end)

	ui.gazeStop = item("TextButton", 36, "Stop Gaze Emote", blue)
	press(ui.gazeStop, stopEmote)

	hub.values.gazeSettings = {
		get = function() return cfg end,
		set = function(v)
			if type(v) ~= "table" then return end
			for k, default in pairs(DEFAULTS) do
				if type(v[k]) == type(default) then cfg[k] = v[k] end
			end
			paintSettings()
		end,
	}

	applyRig()
	showTab("c")

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		stopEmote()
		previous()
	end
end)

-- Chaos: pulls every unanchored part on the map into moving shapes.
-- (The Chaos tab of SmileChaos, rebuilt with the hub's own buttons.)
feature("Chaos", function()
	local Services = {Players = Players, RunService = RunService, UserInputService = UIS, Workspace = workspace}
	local LocalPlayer = me

	local MODES = {
		"Giant Sky Ball (Ctrl+M1)", "Black Hole Vortex", "Blender Tornado", "Atom Gyroscope Rings",
		"Protective Barrier Dome", "Orbital Halo Crown", "Helix Double Spiral", "Shockwave Repulsor",
		"Chaos Orbiting Serpent", "Target Swarm (Homing)", "Meteor Sky Slam", "Poltergeist Jitter",
		"Supernova Cycle",
	}
	local ANCHORS = {"LocalPlayer", "Selected Player", "Nearest Player", "Cursor / Touch Aim", "Random Player"}

	local State = {
		Enabled = false, Mode = MODES[1], AnchorMode = ANCHORS[1], TargetPlayerName = "",
		AimScreenPos = nil, AimDistance = 120,
		-- tuning (sliders)
		ChaosIntensity = 1.0, PullRadius = 18, SpinSpeed = 9.0, SalvoCount = 15, SalvoSpeed = 420,
		AvoidLocalPlayer = true, SafeRadius = 14,
		-- engine defaults
		ChaosTumble = 35, MaxVelocity = 2200, Responsiveness = 160, BurstPower = 550,
		SimRadiusTarget = 10000, MaxParts = (UIS.TouchEnabled and not UIS.MouseEnabled) and 250 or 500,
		ScanRadius = 2000, MaxPartSize = 500,
	}
	local Runtime = {
		Pool = {}, Managed = {}, ActiveList = {}, Shots = {}, Phase = 0, LastRankAt = 0, LastSweepAt = 0,
		LastStatsAt = 0, LastMaxSimAt = 0, LastAnchorSwitchAt = 0, BurstUntil = 0, ScanGen = 0,
		RandomTargetPlayer = nil,
	}

	-- =============== executor functions (only used once Chaos is switched on) ===============
	local Reflect
	local function probe()
		if Reflect then return end
		local genv = env
		Reflect = {
			SetHidden = (type(sethiddenproperty) == "function" and sethiddenproperty)
				or rawget(genv, "sethiddenproperty") or rawget(genv, "set_hidden_property"),
			GetHidden = (type(gethiddenproperty) == "function" and gethiddenproperty)
				or rawget(genv, "gethiddenproperty") or rawget(genv, "get_hidden_property"),
			SetSimRad = (type(setsimulationradius) == "function" and setsimulationradius)
				or rawget(genv, "setsimulationradius") or rawget(genv, "set_simulation_radius"),
			GetSimRad = (type(getsimulationradius) == "function" and getsimulationradius)
				or rawget(genv, "getsimulationradius") or rawget(genv, "get_simulation_radius"),
			MaxSimProp = "MaximumSimulationRadius",
			SimRadArgs = 2,
		}
		if Reflect.SetHidden then
			if not pcall(Reflect.SetHidden, LocalPlayer, "MaximumSimulationRadius", 10000) then
				if pcall(Reflect.SetHidden, LocalPlayer, "MaxSimulationRadius", 10000) then
					Reflect.MaxSimProp = "MaxSimulationRadius"
				end
			end
		end
		if Reflect.SetSimRad then
			if not pcall(Reflect.SetSimRad, 10000, 10000) then
				if pcall(Reflect.SetSimRad, 10000) then Reflect.SimRadArgs = 1 end
			end
		end
	end

	local function readCurrentSimRadius()
		if Reflect.GetSimRad then
			local ok, r = pcall(Reflect.GetSimRad)
			if ok and type(r) == "number" then return math.floor(r + 0.5) end
		end
		if Reflect.GetHidden then
			local ok, r = pcall(Reflect.GetHidden, LocalPlayer, "SimulationRadius")
			if ok and type(r) == "number" then return math.floor(r + 0.5) end
		end
		local okD, r = pcall(function() return LocalPlayer.SimulationRadius end)
		return (okD and type(r) == "number") and math.floor(r + 0.5) or -1
	end

	local function applySimulationRadius(radius, setMaxToo)
		if Reflect.SetHidden then
			if setMaxToo then
				pcall(Reflect.SetHidden, LocalPlayer, Reflect.MaxSimProp, radius)
			end
			if pcall(Reflect.SetHidden, LocalPlayer, "SimulationRadius", radius) then
				return
			end
		end
		if Reflect.SetSimRad then
			local ok = (Reflect.SimRadArgs == 2) and pcall(Reflect.SetSimRad, radius, radius) or pcall(Reflect.SetSimRad, radius)
			if ok then return end
		end
		pcall(function()
			if setMaxToo then LocalPlayer.MaximumSimulationRadius = radius end
			LocalPlayer.SimulationRadius = radius
		end)
	end


	-- physics settings are put back exactly as they were when Chaos is switched off
	local oldPhysics
	local function physicsPatch(on)
		pcall(function()
			local phys = settings().Physics
			if on then
				oldPhysics = oldPhysics or {sleep = phys.AllowSleep, throttle = phys.PhysicsEnvironmentalThrottle}
				phys.AllowSleep = false
				phys.PhysicsEnvironmentalThrottle = Enum.EnviroThrottle.Disabled
			elseif oldPhysics then
				phys.AllowSleep = oldPhysics.sleep
				phys.PhysicsEnvironmentalThrottle = oldPhysics.throttle
				oldPhysics = nil
			end
		end)
	end

	local function isFiniteVec3(v)
		return typeof(v) == "Vector3"
			and v.X == v.X and v.Y == v.Y and v.Z == v.Z
			and math.abs(v.X) < 1e6 and math.abs(v.Y) < 1e6 and math.abs(v.Z) < 1e6
	end

	local function getPlayerRoot(plr)
		local char = plr and plr.Character
		return char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
	end

	-- =============== part pool ===============
	local function isCharacterOrTool(part)
		local cur = part.Parent
		while cur and cur ~= Services.Workspace do
			if cur:IsA("Tool") or cur:IsA("Accessory") then
				return true
			end
			if cur:IsA("Model") then
				if Services.Players:GetPlayerFromCharacter(cur) or cur:FindFirstChildOfClass("Humanoid") then
					return true
				end
			end
			cur = cur.Parent
		end
		return false
	end

	local function isLocalPlayerPart(part)
		local char = LocalPlayer.Character
		return char ~= nil and part:IsDescendantOf(char)
	end

	local function untrackPoolPart(part)
		local meta = Runtime.Pool[part]
		if meta then
			if meta.anchoredConn then pcall(function() meta.anchoredConn:Disconnect() end) end
			Runtime.Pool[part] = nil
		end
		Runtime.Shots[part] = nil
	end

	local function registerPoolPart(part)
		if not State.Enabled or Runtime.Pool[part] or not part or not part:IsA("BasePart")
			or part:IsA("Terrain") then
			return
		end
		if part.Anchored or not part:IsDescendantOf(Services.Workspace) or isLocalPlayerPart(part) then
			return
		end
		local conn = part:GetPropertyChangedSignal("Anchored"):Connect(function()
			if not part.Parent or part.Anchored then untrackPoolPart(part) end
		end)
		local okG, g = pcall(function() return part:IsGrounded() end)
		Runtime.Pool[part] = {
			isChar = isCharacterOrTool(part),
			anchoredConn = conn,
			grounded = okG and g or false,
			nextCheck = os.clock() + 2.0,
		}
	end

	local function isPartEligible(part, meta, now)
		if not part or not part.Parent or part.Anchored or isLocalPlayerPart(part) then return false end
		if meta and now >= meta.nextCheck then
			meta.nextCheck = now + 2.5
			meta.isChar = isCharacterOrTool(part)
			local okG, g = pcall(function() return part:IsGrounded() end)
			meta.grounded = okG and g or false
		end
		if meta and (meta.isChar or meta.grounded) then return false end
		local sz = part.Size
		return math.max(sz.X, sz.Y, sz.Z) <= State.MaxPartSize
	end

	local function startFullWorkspaceScan()
		Runtime.ScanGen += 1
		local myGen = Runtime.ScanGen
		task.spawn(function()
			local all = Services.Workspace:GetDescendants()
			local sliceStart = os.clock()
			for i = 1, #all do
				if myGen ~= Runtime.ScanGen or not alive then return end
				local inst = all[i]
				if inst:IsA("BasePart") and not inst:IsA("Terrain") and not inst.Anchored then
					registerPoolPart(inst)
				end
				if (i % 250) == 0 and (os.clock() - sliceStart) >= 0.002 then
					task.wait()
					sliceStart = os.clock()
				end
			end
		end)
	end

	local OverlapFilter = OverlapParams.new()
	OverlapFilter.FilterType = Enum.RaycastFilterType.Exclude
	OverlapFilter.MaxParts = 1000

	local function sweepNearbyUnanchored(centerPos)
		local ignore = {}
		if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
		OverlapFilter.FilterDescendantsInstances = ignore
		local ok, hitParts = pcall(function()
			return Services.Workspace:GetPartBoundsInRadius(centerPos, State.ScanRadius, OverlapFilter)
		end)
		if ok and type(hitParts) == "table" then
			for _, p in ipairs(hitParts) do
				if not p.Anchored and not Runtime.Pool[p] then
					registerPoolPart(p)
				end
			end
		end
	end

	-- =============== take control / release ===============
	local function releasePart(root)
		Runtime.Shots[root] = nil
		local rec = Runtime.Managed[root]
		if not rec then return end
		Runtime.Managed[root] = nil
		for part, orig in pairs(rec.parts) do
			if part and part.Parent then
				pcall(function()
					part.CanCollide = orig.origCollide
					part.CanTouch = orig.origTouch
					part.CanQuery = orig.origQuery
				end)
			end
		end
	end

	local function releaseAll()
		local list = {}
		for root in pairs(Runtime.Managed) do table.insert(list, root) end
		for _, root in ipairs(list) do releasePart(root) end
		table.clear(Runtime.ActiveList)
		table.clear(Runtime.Shots)
	end

	-- pulled parts pass through everything, so they never touch you
	local function ghostParts(rec)
		for _, part in ipairs(rec.partList) do
			if part and part.Parent then
				pcall(function()
					if part.CanCollide then part.CanCollide = false end
					if part.CanTouch then part.CanTouch = false end
					if part.CanQuery then part.CanQuery = false end
				end)
			end
		end
	end

	local function attachControl(root)
		local existing = Runtime.Managed[root]
		if existing then return existing end
		local partsMap, partList = {}, {}
		local function addTrackedPart(p)
			if p and p:IsA("BasePart") and not p:IsA("Terrain") and not partsMap[p] and not isLocalPlayerPart(p) then
				partsMap[p] = {origCollide = p.CanCollide, origTouch = p.CanTouch, origQuery = p.CanQuery}
				table.insert(partList, p)
			end
		end
		addTrackedPart(root)
		local okConn, connected = pcall(function() return root:GetConnectedParts(true) end)
		if okConn and type(connected) == "table" then
			for _, p in ipairs(connected) do addTrackedPart(p) end
		end
		local sz = root.Size
		local rec = {parts = partsMap, partList = partList,
			halfExtent = math.min(math.max(sz.X, sz.Y, sz.Z) * 0.5, 16)}
		ghostParts(rec)
		Runtime.Managed[root] = rec
		return rec
	end

	-- =============== anchor and shapes ===============
	local function getAnchorPosition(now)
		local localRoot = getPlayerRoot(LocalPlayer)
		local fallback = localRoot and localRoot.Position or Vector3.new(0, 15, 0)

		if State.AnchorMode == "Selected Player" and State.TargetPlayerName ~= "" then
			local tRoot = getPlayerRoot(Services.Players:FindFirstChild(State.TargetPlayerName))
			if tRoot then return tRoot.Position end
		elseif State.AnchorMode == "Nearest Player" then
			local bestPos, bestDist = nil, math.huge
			for _, plr in ipairs(Services.Players:GetPlayers()) do
				local pr = plr ~= LocalPlayer and getPlayerRoot(plr)
				if pr then
					local d = (pr.Position - fallback).Magnitude
					if d < bestDist then bestDist, bestPos = d, pr.Position end
				end
			end
			if bestPos then return bestPos end
		elseif State.AnchorMode == "Random Player" then
			local current = Runtime.RandomTargetPlayer
			if (now - Runtime.LastAnchorSwitchAt) >= 4.0 or not current or not current.Parent then
				Runtime.LastAnchorSwitchAt = now
				local candidates = {}
				for _, plr in ipairs(Services.Players:GetPlayers()) do
					if plr ~= LocalPlayer and getPlayerRoot(plr) then table.insert(candidates, plr) end
				end
				Runtime.RandomTargetPlayer = (#candidates > 0) and candidates[math.random(1, #candidates)] or nil
			end
			local rRoot = getPlayerRoot(Runtime.RandomTargetPlayer)
			if rRoot then return rRoot.Position end
		elseif State.AnchorMode == "Cursor / Touch Aim" then
			local cam = Services.Workspace.CurrentCamera
			if cam then
				local scr = State.AimScreenPos
				local ray
				if scr then
					ray = cam:ScreenPointToRay(scr.X, scr.Y)
				else
					ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
				end
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = {LocalPlayer.Character}
				local hit = Services.Workspace:Raycast(ray.Origin, ray.Direction * 400, params)
				return hit and hit.Position or (ray.Origin + ray.Direction * State.AimDistance)
			end
		end
		return fallback
	end

	local function rotateYAndTilt(v, yaw, pitch)
		local cy, sy = math.cos(yaw), math.sin(yaw)
		local x1 = v.X * cy - v.Z * sy
		local z1 = v.X * sy + v.Z * cy
		local cp, sp = math.cos(pitch), math.sin(pitch)
		local y2 = v.Y * cp - z1 * sp
		local z2 = v.Y * sp + z1 * cp
		return Vector3.new(x1, y2, z2)
	end

	local function computeChaosGoal(idx, total, anchorPos, myPos, currentPos, now)
		local t = Runtime.Phase
		local intensity = State.ChaosIntensity
		local r = math.max(4, State.PullRadius)
		local mode = State.Mode

		if mode == "Giant Sky Ball (Ctrl+M1)" then
			local origin = myPos or anchorPos
			local ballR = math.max(7, r * 0.72 * intensity)
			local hoverHeight = math.max(State.SafeRadius + ballR + 8, ballR + 18)
			local center = origin + Vector3.new(0, hoverHeight, 0)

			-- Fibonacci sphere distribution for a dense spherical ball
			local y = 1 - ((idx - 0.5) / math.max(1, total)) * 2
			local rAtY = math.sqrt(math.max(0, 1 - y * y))
			local theta = idx * 2.39996323
			local dir = Vector3.new(math.cos(theta) * rAtY, y, math.sin(theta) * rAtY)
			local rotated = rotateYAndTilt(dir, t * 0.45, math.sin(t * 0.25) * 0.35)
			local layerScale = (idx % 3 == 0) and 0.68 or ((idx % 3 == 1) and 0.86 or 1.0)
			return center + rotated * (ballR * layerScale)

		elseif mode == "Black Hole Vortex" then
			local angle = t * (1.4 + (idx % 5) * 0.25) + idx * 2.39996
			local band = math.sin(t * 2.2 + idx * 0.7) * (r * 0.65)
			local shellR = r * (0.25 + 0.75 * ((idx % 7) / 6))
			return anchorPos + Vector3.new(math.cos(angle) * shellR, band + 3, math.sin(angle) * shellR)

		elseif mode == "Blender Tornado" then
			local frac = (idx - 1) / math.max(1, total - 1)
			local coneR = (4 + frac * r * 2.2) * intensity
			local coneY = frac * (r * 3.5) - 2
			local spin = t * (2.5 + (1 - frac) * 3.5) + frac * 18
			return anchorPos + Vector3.new(math.cos(spin) * coneR, coneY, math.sin(spin) * coneR)

		elseif mode == "Atom Gyroscope Rings" then
			local ring = idx % 3
			local ringCount = math.max(1, math.floor(total / 3))
			local ringIdx = math.floor((idx - 1) / 3)
			local baseAngle = (ringIdx / ringCount) * math.pi * 2
			local ringR = r * (0.85 + 0.22 * ring) * intensity
			local spin = baseAngle + t * (1.5 + ring * 0.55)
			local localPt = Vector3.new(math.cos(spin) * ringR, 0, math.sin(spin) * ringR)
			local tilted
			if ring == 0 then
				tilted = rotateYAndTilt(localPt, t * 0.3, 0.75)
			elseif ring == 1 then
				tilted = rotateYAndTilt(localPt, -t * 0.35 + 1.05, -0.75)
			else
				tilted = rotateYAndTilt(localPt, t * 0.25 + 2.1, 1.35)
			end
			return anchorPos + Vector3.new(0, math.max(10, r * 0.6), 0) + tilted

		elseif mode == "Protective Barrier Dome" then
			local origin = myPos or anchorPos
			local domeR = math.max(State.SafeRadius + 6, r * 0.85)
			local y = 1 - ((idx - 0.5) / math.max(1, total)) * 2
			local rAtY = math.sqrt(math.max(0, 1 - y * y))
			local theta = idx * 2.39996323
			local dir = Vector3.new(math.cos(theta) * rAtY, y, math.sin(theta) * rAtY)
			local rotated = rotateYAndTilt(dir, t * 1.15, math.cos(t * 0.4) * 0.3)
			return origin + Vector3.new(0, 2, 0) + rotated * domeR

		elseif mode == "Orbital Halo Crown" then
			local frac = (idx - 1) / math.max(1, total)
			local angle = frac * math.pi * 2 + t * 1.6
			local haloR = r * (0.95 + 0.3 * math.sin(idx * 1.7 + t * 2)) * intensity
			local pt = Vector3.new(math.cos(angle) * haloR, math.sin(idx * 0.9 + t * 2.5) * 2.5, math.sin(angle) * haloR)
			local tilted = rotateYAndTilt(pt, t * 0.2, 0.28)
			return anchorPos + Vector3.new(0, math.max(18, r * 0.95), 0) + tilted

		elseif mode == "Helix Double Spiral" then
			local frac = (total > 1) and ((idx - 1) / (total - 1)) or 0.5
			local strandOffset = (idx % 2) * math.pi
			local angle = frac * 12 + t * 2.2 + strandOffset
			local spiralR = math.max(5, r * 0.75 * intensity)
			local y = frac * (r * 3.0) + 4
			return anchorPos + Vector3.new(math.cos(angle) * spiralR, y, math.sin(angle) * spiralR)

		elseif mode == "Shockwave Repulsor" then
			local cycle = (t * 0.45) % 2.0
			local angle = idx * 2.39996 + t * 0.7
			if cycle < 0.85 then
				local gatherR = math.max(5, r * 0.45)
				return anchorPos + Vector3.new(math.cos(angle) * gatherR, 20 * intensity + (idx % 5) * 1.5, math.sin(angle) * gatherR)
			else
				local expand = (cycle - 0.85) / 1.15
				local waveR = math.max(8, r * (0.5 + expand * 4.5) * intensity)
				return anchorPos + Vector3.new(math.cos(angle) * waveR, 2 + (idx % 4) * 1.5, math.sin(angle) * waveR)
			end

		elseif mode == "Chaos Orbiting Serpent" then
			local lag = (idx - 1) * 0.085
			local phase = t * 1.35 - lag
			local spreadR = r * 1.65 * intensity
			local x = math.sin(phase) * spreadR
			local y = math.sin(phase * 2.0) * (r * 0.55) + math.max(12, r * 0.85)
			local z = math.cos(phase * 0.7) * spreadR
			local wiggle = Vector3.new(math.cos(idx + t * 4), math.sin(idx + t * 4), 0) * 1.6
			return anchorPos + Vector3.new(x, y, z) + wiggle

		elseif mode == "Target Swarm (Homing)" then
			local wavePhase = ((t * 0.8 + idx * 0.13) % 2)
			if wavePhase < 1 then
				local spread = Vector3.new(math.cos(idx) * 2.5, math.sin(idx * 1.7) * 2.5, math.sin(idx) * 2.5)
				return anchorPos + Vector3.new(0, 2, 0) + spread
			else
				local angle = idx * 2.39996 + t
				return anchorPos + Vector3.new(math.cos(angle) * (r * 2.4), 12 + (idx % 6) * 3, math.sin(angle) * (r * 2.4))
			end

		elseif mode == "Meteor Sky Slam" then
			local cycle = (t * 0.65 + (idx % 5) * 0.2) % 2.0
			local spreadX = math.cos(idx * 2.4) * (r * 0.9)
			local spreadZ = math.sin(idx * 2.4) * (r * 0.9)
			if cycle < 1.2 then
				return anchorPos + Vector3.new(spreadX, 65 * intensity + (idx % 10) * 3, spreadZ)
			else
				return anchorPos + Vector3.new(spreadX * 0.25, -4, spreadZ * 0.25)
			end

		elseif mode == "Poltergeist Jitter" then
			local seed = math.floor(now * 6 * intensity) + idx * 17
			local rx = math.sin(seed * 12.9898) * (r * 1.8)
			local ry = math.abs(math.cos(seed * 78.233)) * (r * 1.6) + 1
			local rz = math.sin(seed * 43.123) * (r * 1.8)
			return anchorPos + Vector3.new(rx, ry, rz)

		elseif mode == "Supernova Cycle" then
			local cycle = (now * 0.7 * intensity) % 3.0
			local dir = (currentPos - anchorPos)
			local unitDir = (dir.Magnitude > 0.2) and dir.Unit or Vector3.new(math.cos(idx), 0.3, math.sin(idx)).Unit
			if cycle < 1.8 then
				local a = t * 3 + idx
				return anchorPos + Vector3.new(math.cos(a) * 3, math.sin(a * 1.3) * 3 + 3, math.sin(a) * 3)
			else
				return anchorPos + unitDir * (r * 7 * intensity) + Vector3.new(0, 12, 0)
			end
		end

		return anchorPos
	end

	local function applySafeBubbleToGoal(goal, curPos, myPos, idx, halfExtent)
		if not State.AvoidLocalPlayer or not myPos then
			return goal, false, State.SafeRadius
		end

		local safeR = State.SafeRadius + (halfExtent or 0)
		local curOffset = curPos - myPos
		local curDist = curOffset.Magnitude

		if curDist < safeR then
			local outDir = (curDist > 0.05) and curOffset.Unit or Vector3.new(math.cos(idx * 2.39996), 0.25, math.sin(idx * 2.39996)).Unit
			return myPos + outDir * (safeR + 6), true, safeR
		end

		local goalOffset = goal - myPos
		if goalOffset.Magnitude < safeR then
			local dir = (goalOffset.Magnitude > 0.05) and goalOffset.Unit or curOffset.Unit
			goal = myPos + dir * safeR
		end

		local toGoal = goal - curPos
		local segLen = toGoal.Magnitude
		if segLen > 0.5 then
			local segDir = toGoal / segLen
			local toMe = myPos - curPos
			local proj = math.clamp(toMe:Dot(segDir), 0, segLen)
			local closest = curPos + segDir * proj
			local perp = closest - myPos
			if perp.Magnitude < safeR then
				local sideDir = (perp.Magnitude > 0.05) and perp.Unit or Vector3.new(-segDir.Z, 0.35, segDir.X).Unit
				goal = myPos + sideDir * (safeR + 4)
			end
		end

		return goal, false, safeR
	end

	-- =============== salvo and blast ===============
	local function fireSalvo(screenPos)
		if not State.Enabled then result.Text = "Turn on Full-Map Chaos first" return end
		if #Runtime.ActiveList == 0 then result.Text = "Chaos: no parts pulled yet" return end
		local cam = Services.Workspace.CurrentCamera
		if not cam then return end

		local scr = screenPos or State.AimScreenPos
		local ray
		if scr then
			ray = cam:ScreenPointToRay(scr.X, scr.Y)
		else
			ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
		end
		local ignore = {}
		if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
		for _, r in ipairs(Runtime.ActiveList) do table.insert(ignore, r) end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignore
		local hit = Services.Workspace:Raycast(ray.Origin, ray.Direction * 800, params)
		local targetPos = hit and hit.Position or (ray.Origin + ray.Direction * math.max(120, State.AimDistance))

		local available, busyParts = {}, {}
		for _, root in ipairs(Runtime.ActiveList) do
			if root and root.Parent and not root.Anchored then
				local entry = {root = root, dist = (root.Position - targetPos).Magnitude}
				table.insert(Runtime.Shots[root] and busyParts or available, entry)
			end
		end
		local pool = (#available > 0) and available or busyParts
		if #pool == 0 then return end
		table.sort(pool, function(a, b) return a.dist < b.dist end)

		local now = os.clock()
		local count = math.min(State.SalvoCount, #pool)
		for i = 1, count do
			local root = pool[i].root
			local spread = Vector3.new((math.random() - 0.5) * 4, (math.random() - 0.5) * 4, (math.random() - 0.5) * 4)
			local shotGoal = targetPos + spread
			local dist = (shotGoal - root.Position).Magnitude
			Runtime.Shots[root] = {
				target = shotGoal,
				returnAt = now + math.clamp(dist / math.max(120, State.SalvoSpeed) + 0.55, 0.85, 1.9),
			}
			if Runtime.Managed[root] then
				local dir = (dist > 0.1) and (shotGoal - root.Position).Unit or ray.Direction
				pcall(function()
					root.AssemblyLinearVelocity = dir * math.min(State.MaxVelocity, State.SalvoSpeed)
				end)
			end
		end
		result.Text = ("Salvo: fired %d parts, returning soon"):format(count)
	end

	local function supernova()
		if #Runtime.ActiveList == 0 then result.Text = "Chaos: no parts pulled yet" return end
		local center = getAnchorPosition(os.clock())
		Runtime.BurstUntil = os.clock() + 0.45
		table.clear(Runtime.Shots)
		for _, root in ipairs(Runtime.ActiveList) do
			if root and root.Parent then
				local delta = root.Position - center
				local dir = (delta.Magnitude > 0.2) and delta.Unit
					or Vector3.new(math.random() - 0.5, 0.35, math.random() - 0.5).Unit
				pcall(function()
					root.AssemblyLinearVelocity = dir * State.BurstPower + Vector3.new(0, State.BurstPower * 0.25, 0)
					root.AssemblyAngularVelocity = Vector3.new(State.ChaosTumble, State.ChaosTumble, State.ChaosTumble)
				end)
			end
		end
		result.Text = ("Supernova: flung %d parts"):format(#Runtime.ActiveList)
	end

	-- =============== hub rows ===============
	local statusRow = item("TextLabel", 46, "", Color3.fromRGB(27, 30, 44))
	statusRow.TextSize, statusRow.Font = 11, Enum.Font.Code
	ui.chaosStatus = statusRow
	local function idleStatus()
		statusRow.Text = "Status: IDLE | Active: 0 | Pool: 0\nMode: " .. State.Mode
	end
	idleStatus()

	ui.chaos = item("TextButton", 36, "", red)
	setToggle(ui.chaos, "Full-Map Chaos", false)

	local links = {}
	local function setChaos(on)
		if on == State.Enabled then return end
		if on and afk then result.Text = "Turn off AFK Power Saver first" return end
		State.Enabled = on
		setToggle(ui.chaos, "Full-Map Chaos", on)
		if on then
			probe()
			physicsPatch(true)
			links = {
				workspace.DescendantAdded:Connect(function(inst)
					if inst:IsA("BasePart") then registerPoolPart(inst) end
				end),
				workspace.DescendantRemoving:Connect(function(inst)
					if Runtime.Pool[inst] then untrackPoolPart(inst) end
					if Runtime.Managed[inst] then releasePart(inst) end
				end),
			}
			Runtime.LastRankAt = 0
			startFullWorkspaceScan()
			result.Text = "Chaos ON"
		else
			Runtime.ScanGen = Runtime.ScanGen + 1
			for _, c in ipairs(links) do c:Disconnect() end
			links = {}
			releaseAll()
			local pooled = {}
			for part in pairs(Runtime.Pool) do table.insert(pooled, part) end
			for _, part in ipairs(pooled) do untrackPoolPart(part) end
			physicsPatch(false)
			idleStatus()
			result.Text = "Chaos OFF: parts released"
		end
	end
	ui.stopChaos = function() setChaos(false) end -- AFK Power Saver switches Chaos off first
	press(ui.chaos, function() setChaos(not State.Enabled) end)

	-- a row that opens into a list of choices
	local function picker(title, get, choices, pick)
		local box = make("Frame", panel, {Size = UDim2.new(1, -18, 0, 32), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1})
		make("UIListLayout", box, {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder})
		local head = make("TextButton", box, {Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 1, Text = "",
			TextColor3 = white, TextSize = 12, Font = Enum.Font.GothamBold, BackgroundColor3 = blue,
			TextTruncate = Enum.TextTruncate.AtEnd})
		local list = make("Frame", box, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, Visible = false, LayoutOrder = 2})
		make("UIListLayout", list, {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder})
		local function paint()
			local value = get()
			head.Text = title .. ": " .. (value ~= "" and value or "None") .. "   " .. (list.Visible and "▲" or "▼")
		end
		local function close()
			list.Visible = false
			paint()
		end
		press(head, function()
			if list.Visible then close() return end
			for _, c in ipairs(list:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
			local names = choices()
			for i, name in ipairs(names) do
				local b = make("TextButton", list, {Size = UDim2.new(1, 0, 0, 28), LayoutOrder = i, Text = name,
					TextColor3 = white, TextSize = 12, Font = Enum.Font.GothamMedium,
					BackgroundColor3 = name == get() and accent or Color3.fromRGB(27, 30, 44)})
				b.Activated:Connect(function()
					beep()
					pick(name)
					close()
				end)
			end
			if #names == 0 then result.Text = "No other players in this server" return end
			list.Visible = true
			paint()
		end)
		paint()
		return box, paint
	end

	local paintMode, paintAnchor, paintTarget
	ui.chaosMode, paintMode = picker("Chaos Mode", function() return State.Mode end,
		function() return MODES end, function(v)
			State.Mode = v
			if not State.Enabled then idleStatus() end
		end)
	ui.chaosAnchor, paintAnchor = picker("Chaos Anchor", function() return State.AnchorMode end,
		function() return ANCHORS end, function(v) State.AnchorMode = v end)
	ui.chaosTarget, paintTarget = picker("Target Player", function() return State.TargetPlayerName end,
		function()
			local names = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= me then table.insert(names, p.Name) end
			end
			table.sort(names)
			return names
		end, function(v) State.TargetPlayerName = v end)
	connect(Players.PlayerRemoving, function(p)
		if p.Name == State.TargetPlayerName then
			State.TargetPlayerName = ""
			paintTarget()
		end
	end)

	local setters = {}
	local function slider(label, key, low, high, step, decimals, suffix)
		local row, down, up = stepper()
		local box = make("TextBox", row, {
			Position = UDim2.fromOffset(34, 3), Size = UDim2.new(1, -68, 1, -6),
			Text = "", PlaceholderText = label, PlaceholderColor3 = muted,
			ClearTextOnFocus = true, TextColor3 = white, TextSize = 13,
			Font = Enum.Font.GothamBold, BackgroundColor3 = blue,
		})
		outline(box)
		local format = "%s: %." .. decimals .. "f%s"
		local function paint() box.Text = format:format(label, State[key], suffix) end
		local function change(v)
			local unit = 10 ^ decimals
			State[key] = math.clamp(math.floor(v * unit + 0.5) / unit, low, high)
			paint()
		end
		paint()
		press(down, function() change(State[key] - step) end)
		press(up, function() change(State[key] + step) end)
		connect(box.FocusLost, function()
			change(tonumber(box.Text:match("([%d%.]+)[^%d]*$")) or State[key])
		end)
		setters[key] = change
		return row
	end

	ui.chaosIntensity = slider("Intensity", "ChaosIntensity", 0.5, 3, 0.1, 1, "x")
	ui.chaosRadius = slider("Vortex / Ball Radius", "PullRadius", 4, 80, 2, 0, " st")
	ui.chaosSpin = slider("Spin Speed", "SpinSpeed", 1, 30, 0.5, 1, " rad/s")
	ui.chaosSalvo = slider("Parts Per Shot", "SalvoCount", 1, 100, 5, 0, " parts")
	ui.chaosSalvoSpeed = slider("Launch Speed", "SalvoSpeed", 120, 1500, 60, 0, " st/s")

	ui.chaosBubble = item("TextButton", 36, "", red)
	setToggle(ui.chaosBubble, "Anti-Touch Safe Bubble", State.AvoidLocalPlayer)
	press(ui.chaosBubble, function()
		State.AvoidLocalPlayer = not State.AvoidLocalPlayer
		setToggle(ui.chaosBubble, "Anti-Touch Safe Bubble", State.AvoidLocalPlayer)
	end)
	ui.chaosBubbleSize = slider("Safe Bubble Radius", "SafeRadius", 6, 40, 2, 0, " st")

	ui.chaosFire = item("TextButton", 36, "Fire Salvo At Aim", blue)
	press(ui.chaosFire, function() fireSalvo(nil) end)
	ui.chaosBlast = item("TextButton", 36, "Supernova Blast (Fling All)", blue)
	press(ui.chaosBlast, supernova)
	ui.chaosScan = item("TextButton", 36, "Rescan Entire Map", blue)
	press(ui.chaosScan, function()
		if not State.Enabled then result.Text = "Turn on Full-Map Chaos first" return end
		startFullWorkspaceScan()
		local root = getPlayerRoot(LocalPlayer)
		if root then sweepNearbyUnanchored(root.Position) end
		Runtime.LastRankAt = 0
		result.Text = "Chaos: scanning all unanchored parts..."
	end)
	ui.chaosDrop = item("TextButton", 36, "Drop All Parts", blue)
	press(ui.chaosDrop, function()
		releaseAll()
		result.Text = "Chaos: released all parts"
	end)

	-- =============== aim and Ctrl+Click salvo ===============
	connect(UIS.InputBegan, function(inp, gp)
		if gp or UIS:GetFocusedTextBox() then return end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			local pos = Vector2.new(inp.Position.X, inp.Position.Y)
			State.AimScreenPos = pos
			if State.Enabled and (UIS:IsKeyDown(Enum.KeyCode.LeftControl)
				or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
				fireSalvo(pos)
			end
		elseif inp.UserInputType == Enum.UserInputType.Touch then
			State.AimScreenPos = Vector2.new(inp.Position.X, inp.Position.Y)
		end
	end)
	connect(UIS.InputChanged, function(inp, gp)
		if not gp and inp.UserInputType == Enum.UserInputType.MouseMovement then
			State.AimScreenPos = Vector2.new(inp.Position.X, inp.Position.Y)
		end
	end)

	-- =============== main loop ===============
	local function rebuildChaosQueue(anchorPos, now)
		local candidates, dead = {}, {}
		for p, meta in pairs(Runtime.Pool) do
			if not p.Parent or p.Anchored then
				table.insert(dead, p)
			elseif isPartEligible(p, meta, now) then
				local root = p
				local ok, r = pcall(function() return p.AssemblyRootPart end)
				if ok and r and r:IsA("BasePart") and not r.Anchored then root = r end
				if not candidates[root] and not isLocalPlayerPart(root) then
					local okRoot = true
					if isCharacterOrTool(root) then
						okRoot = false
					elseif root ~= p then
						local okG, g = pcall(function() return root:IsGrounded() end)
						if okG and g then okRoot = false end
					end
					if okRoot then candidates[root] = (root.Position - anchorPos).Magnitude end
				end
			end
		end
		for _, d in ipairs(dead) do untrackPoolPart(d) end

		local ranked = {}
		for root, dist in pairs(candidates) do table.insert(ranked, {root = root, dist = dist}) end
		table.sort(ranked, function(a, b) return a.dist < b.dist end)

		local nextList, nextSet = {}, {}
		for i = 1, math.min(State.MaxParts, #ranked) do
			local r = ranked[i].root
			nextSet[r] = true
			table.insert(nextList, r)
		end
		Runtime.ActiveList = nextList
		local gone = {}
		for root in pairs(Runtime.Managed) do
			if not nextSet[root] or not root.Parent or root.Anchored then table.insert(gone, root) end
		end
		for _, root in ipairs(gone) do releasePart(root) end
	end

	connect(RunService.Stepped, function(_, dt)
		if not State.Enabled then return end

		local now = os.clock()
		dt = math.clamp(dt, 1 / 240, 0.05)
		Runtime.Phase = Runtime.Phase + dt * State.SpinSpeed

		local needMax = (now - Runtime.LastMaxSimAt) >= 1.0
		if needMax then Runtime.LastMaxSimAt = now end
		applySimulationRadius(State.SimRadiusTarget, needMax)

		local localRoot = getPlayerRoot(LocalPlayer)
		local myPos = localRoot and localRoot.Position or nil
		local anchorPos = getAnchorPosition(now)

		if (now - Runtime.LastSweepAt) >= 0.6 then
			Runtime.LastSweepAt = now
			sweepNearbyUnanchored(myPos or anchorPos)
		end
		if (now - Runtime.LastRankAt) >= 0.2 then
			Runtime.LastRankAt = now
			rebuildChaosQueue(anchorPos, now)
		end

		local total = #Runtime.ActiveList
		local burstActive = now < Runtime.BurstUntil

		for idx = total, 1, -1 do
			local root = Runtime.ActiveList[idx]
			if not root or not root.Parent or root.Anchored or isLocalPlayerPart(root) then
				table.remove(Runtime.ActiveList, idx)
				if root then releasePart(root) end
			else
				local rec = attachControl(root)
				ghostParts(rec)

				local shot = Runtime.Shots[root]
				if shot and now >= shot.returnAt then
					Runtime.Shots[root] = nil
					shot = nil
				end

				if burstActive then
					if State.AvoidLocalPlayer and myPos
						and (root.Position - myPos).Magnitude < (State.SafeRadius + rec.halfExtent) then
						local delta = root.Position - myPos
						local outDir = (delta.Magnitude > 0.05) and delta.Unit
							or Vector3.new(math.cos(idx), 0.35, math.sin(idx)).Unit
						pcall(function()
							root.AssemblyLinearVelocity = outDir * math.max(120, State.BurstPower * 0.5)
						end)
					end
				else
					local goal
					if shot then
						goal = shot.target
					else
						goal = computeChaosGoal(idx, total, anchorPos, myPos, root.Position, now)
					end
					if not isFiniteVec3(goal) then goal = anchorPos end

					local insideBubble, effSafeR
					goal, insideBubble, effSafeR = applySafeBubbleToGoal(goal, root.Position, myPos, idx, rec.halfExtent)

					local lift = Vector3.new(0, Services.Workspace.Gravity * dt * 0.5, 0)
					local desiredVel
					if insideBubble and myPos then
						local delta = root.Position - myPos
						local outDir = (delta.Magnitude > 0.05) and delta.Unit
							or Vector3.new(math.cos(idx * 2.39996), 0.3, math.sin(idx * 2.39996)).Unit
						local tangent = Vector3.new(-outDir.Z, 0.15, outDir.X).Unit
						local pushSpeed = math.clamp((effSafeR + 6 - delta.Magnitude) * 28, 90, State.MaxVelocity)
						desiredVel = (outDir + tangent * 0.35).Unit * pushSpeed
					elseif shot then
						local err = goal - root.Position
						local dist = err.Magnitude
						if dist > 3 then
							local spd = math.min(State.MaxVelocity, math.max(State.SalvoSpeed, dist * 16))
							desiredVel = err.Unit * spd + lift
						else
							desiredVel = err * 24 + lift
						end
					else
						local err = goal - root.Position
						local gain = math.clamp(State.Responsiveness * 0.22, 4, 42)
						desiredVel = err * gain + lift
						if desiredVel.Magnitude > State.MaxVelocity then
							desiredVel = desiredVel.Unit * State.MaxVelocity
						end
					end
					pcall(function()
						root.AssemblyLinearVelocity = desiredVel
						if State.ChaosTumble > 0 then
							root.AssemblyAngularVelocity = Vector3.new(
								math.sin(now * 3 + idx) * State.ChaosTumble,
								State.ChaosTumble,
								math.cos(now * 2.5 + idx) * State.ChaosTumble)
						end
					end)
				end
			end
		end

		if (now - Runtime.LastStatsAt) >= 0.25 then
			Runtime.LastStatsAt = now
			local poolCount = 0
			for _ in pairs(Runtime.Pool) do poolCount = poolCount + 1 end
			local simRad = readCurrentSimRadius()
			statusRow.Text = ("Status: CHAOS | Active: %d | Pool: %d | SimRad: %s\nMode: %s"):format(
				#Runtime.ActiveList, poolCount, simRad >= 0 and (tostring(simRad) .. " st") or "Hidden", State.Mode)
		end
	end)

	-- =============== saved settings ===============
	local function remember(name, key)
		hub.values[name] = {
			get = function() return State[key] end,
			set = function(v)
				if type(v) == "number" and setters[key] then setters[key](v) end
			end,
		}
	end
	remember("chaosIntensity", "ChaosIntensity")
	remember("chaosRadius", "PullRadius")
	remember("chaosSpin", "SpinSpeed")
	remember("chaosSalvo", "SalvoCount")
	remember("chaosSalvoSpeed", "SalvoSpeed")
	remember("chaosBubbleRadius", "SafeRadius")
	hub.values.chaosBubble = {
		get = function() return State.AvoidLocalPlayer end,
		set = function(v)
			if type(v) == "boolean" then
				State.AvoidLocalPlayer = v
				setToggle(ui.chaosBubble, "Anti-Touch Safe Bubble", v)
			end
		end,
	}
	hub.values.chaosMode = {
		get = function() return State.Mode end,
		set = function(v)
			if table.find(MODES, v) then
				State.Mode = v
				paintMode()
				idleStatus()
			end
		end,
	}
	hub.values.chaosAnchor = {
		get = function() return State.AnchorMode end,
		set = function(v)
			if table.find(ANCHORS, v) then
				State.AnchorMode = v
				paintAnchor()
			end
		end,
	}

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		setChaos(false)
		previous()
	end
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
			{ui.gaze, "gaze emotes catalog search save saved favorite dance animation", hint = "Catalog, saved list, swipe left / right"},
			{ui.gazeQuick, "gaze emotes quick floating g button", 32, sub = true},
			{ui.gazeStop, "gaze emotes stop", 32, sub = true},
		}},
		{tab = "Chaos", title = "🌪  Chaos (Unanchored Parts)", items = {
			{ui.chaosStatus, "chaos status unanchored parts", 46},
			{ui.chaos, "chaos full map unanchored parts vacuum enable", hint = "Pull every loose part into moving shapes"},
			{ui.chaosMode, "chaos mode shape ball vortex tornado rings dome halo helix shockwave serpent swarm meteor supernova", 32},
			{ui.chaosAnchor, "chaos anchor center player cursor touch aim", 32},
			{ui.chaosTarget, "chaos target player select", 32},
			{ui.chaosIntensity, "chaos intensity power", 32, sub = true},
			{ui.chaosRadius, "chaos vortex ball radius size", 32, sub = true},
			{ui.chaosSpin, "chaos spin speed", 32, sub = true},
			{ui.chaosSalvo, "chaos salvo parts per shot", 32, sub = true, hint = "How many parts one salvo fires"},
			{ui.chaosSalvoSpeed, "chaos salvo launch speed", 32, sub = true},
			{ui.chaosBubble, "chaos anti touch safe bubble protect", hint = "Keep parts away from you"},
			{ui.chaosBubbleSize, "chaos safe bubble radius", 32, sub = true},
			{ui.chaosFire, "chaos fire salvo aim shoot", hint = "Tap the world to aim (PC: Ctrl+Click)"},
			{ui.chaosBlast, "chaos supernova blast fling all", hint = "Throw every pulled part outward"},
			{ui.chaosScan, "chaos rescan scan entire map workspace"},
			{ui.chaosDrop, "chaos drop release all parts"},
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
			{ui.jumpGuard, "settings jump button guard missing mobile touch", hint = "Keeps the jump button on screen"},
			{ui.fixTouch, "settings jump button missing restore touch control mobile cannot jump", 36,
				hint = "Bring the jump button back without rejoining"},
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
	local version = text(header, {Position = UDim2.fromOffset(152, 9), Size = UDim2.fromOffset(38, 16),
		Text = "v10.0", TextSize = 10, BackgroundTransparency = 0, BackgroundColor3 = accent,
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
		{"Fun", "🎭", "Avatar"}, {"Chaos", "🌪", "Chaos"},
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
		speed = ui.speed, floatKeys = ui.floatKeys, gazeQuick = ui.gazeQuick,
		aimbot = ui.aimbot, aimPredict = ui.aimPredict, aimAuto = ui.aimAuto, aimPing = ui.aimPing,
		espBody = ui.espBody, espName = ui.espName,
	}
	-- AFK goes last: it blacks out the screen
	local ORDER = {"antiStuck", "bar", "aimbot", "aimPredict", "aimAuto", "aimPing",
		"espBody", "espName", "bright",
		"auto", "over", "guard", "xray", "minimap", "monster", "antiFling", "partShield", "antiFall",
		"jumpGuard", "wasd", "floatKeys", "gazeQuick", "speed", "stream", "bypass", "bypassHide", "afk"}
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
