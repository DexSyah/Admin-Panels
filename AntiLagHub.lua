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

-- ============================================================
-- GAME SCRIPTS: put your own GitHub links here
-- (you can also add games and scripts from the hub: Scripts section)
-- ============================================================
local GAME_SCRIPTS = {
	-- Remove the "--" in front of these lines, then edit them:
	-- {game = "Game Name", scripts = {
	-- 	{name = "Script 1", url = "https://github.com/USER/REPO/blob/main/script.lua"},
	-- 	{name = "Script 2", url = "https://raw.githubusercontent.com/USER/REPO/main/script.lua"},
	-- }},
}

-- AntiLag Hub v8.0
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
local prefs = {remember = true, stoppable = true}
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
	press(exitBtn, function()
		local shutdown = env.AntiLagHub
		env.AntiLagHub = nil
		shutdown()
	end)

	notify("AntiLag Hub v8.0 ready")
end)

-- Memory Guard: remove new effects/textures before they pile up, and fix memory leaks
feature("MemoryGuard", function()
	local render
	pcall(function() render = settings().Rendering end)

	-- release objects the game already removed ("saved" used to keep holding them)
	local function prune()
		for obj, props in pairs(saved) do
			local anchor = props.Parent or obj
			if obj ~= render and not anchor:IsDescendantOf(game) then
				saved[obj] = nil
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
	connect(RunService.Stepped, function()
		if not on then return end
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p ~= me and p.Character
			if char then
				for _, v in ipairs(char:GetDescendants()) do
					if v:IsA("BasePart") then ghost(v) end
				end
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
		if hub.chaosGuardActive and hub.chaosGuardActive() then
			last = nil -- Chaos ada guard sendiri, jangan lawan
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
				-- parts already held by Chaos keep their own collision state
				if not part.Anchored and part.AssemblyRootPart ~= root.AssemblyRootPart
					and not (hub.chaosOwns and hub.chaosOwns(part))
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
		local x, bottom = small and -70 or -137, small and 90 or 210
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
	btn(mini, "X", 188, 4, 28, red, function() stopView() end)
	btn(mini, "◀", 4, 178, 50, blue, function() step(-1) end)
	btn(mini, "−", 58, 178, 50, blue, function() zoom(dist * 1.3) end)
	btn(mini, "+", 112, 178, 50, blue, function() zoom(dist / 1.3) end)
	btn(mini, "▶", 166, 178, 50, blue, function() step(1) end)
	btn(fsBar, "◀", 3, 4, 34, blue, function() step(-1) end)
	btn(fsBar, "▶", 222, 4, 34, blue, function() step(1) end)
	btn(fsBar, "Mini", 260, 4, 40, accent, function() setFull(false) end)
	btn(fsBar, "X", 303, 4, 34, red, function() stopView() end)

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

-- Game Scripts: run a loadstring line, a raw link or Lua code, and turn it off again
feature("Games", function()
	local HttpService = game:GetService("HttpService")
	local FILE = "AntiLagHub_games.json" -- one list, shared by every game
	local added = {} -- {{game = "...", scripts = {{name = "...", url = "..."}}}}
	local open, form, filterText = {}, nil, ""
	local boxes = {} -- text boxes of the open form
	env.AntiLagScripts = env.AntiLagScripts or {}
	local running = env.AntiLagScripts -- kept when the hub is executed again
	local page, render

	pcall(function()
		if not isfile(FILE) then return end
		for _, g in ipairs(HttpService:JSONDecode(readfile(FILE))) do
			if type(g.game) == "string" and type(g.scripts) == "table" then
				table.insert(added, g)
			end
		end
	end)

	local function say(text) result.Text = text end

	local function save()
		local ok = writefile and pcall(function() writefile(FILE, HttpService:JSONEncode(added)) end)
		if not ok then say("This executor cannot save your list") end
		return ok
	end

	local function trim(s)
		return (tostring(s or ""):match("^%s*(.-)%s*$"))
	end

	-- turn page links into raw file links
	local function rawUrl(url)
		local user, repo, kind, path = url:match("^https?://github%.com/([^/]+)/([^/]+)/(%a+)/([^?#]+)")
		if user and (kind == "blob" or kind == "raw") then
			return ("https://raw.githubusercontent.com/%s/%s/%s"):format(user, repo, path)
		end
		local id = url:match("^https?://pastebin%.com/(%w+)/?$")
		if id then return "https://pastebin.com/raw/" .. id end
		return url
	end

	-- returns a link when the input is only a link, otherwise nil (it is code)
	local function asLink(text)
		text = text:match("^[\"'](https?://[^\"'%s]+)[\"']$") or text
		if text:match("^[%w%-]+%.[%w%-%.]+/%S+$") then text = "https://" .. text end
		if text:match("^https?://%S+$") then return rawUrl(text) end
		return nil
	end

	local function looksLikeScript(text)
		return asLink(text) ~= nil or text:find("loadstring", 1, true) ~= nil
	end

	-- returns an error message, or nil when the input can be used
	local function check(text)
		if text == "" then return "Paste a loadstring or raw link first" end
		local link = asLink(text)
		if link then
			if link:match("^https?://github%.com/") and not link:find("/releases/", 1, true) then
				return "That is a repo page. Open the file, then copy its link"
			end
			return nil
		end
		if not loadstring then return "This executor has no loadstring" end
		local fn, problem = loadstring(text)
		if not fn then
			warn(problem)
			return "Code incomplete or wrong: copy the whole line again"
		end
		return nil
	end

	-- redraw the page if the user is looking at it
	local function redraw()
		if alive and page and page.Visible then render() end
	end

	-- A stoppable script gets its own globals, so we know what belongs to it:
	-- its new objects, drawings, connections and wait loops.
	local function sandbox(fn, state)
		if not (setfenv and getfenv) then return end
		local base = getfenv(fn)
		local box = setmetatable({}, {__index = base, __newindex = base})
		-- after Stop, a loop sleeps forever at its next wait
		local function gate(...)
			if state.dead then coroutine.yield() end
			return ...
		end
		rawset(box, "wait", function(t) return gate(wait(t)) end)
		rawset(box, "task", setmetatable({
			wait = function(t) return gate(task.wait(t)) end,
		}, {__index = task}))
		rawset(box, "Instance", setmetatable({
			new = function(...)
				local made = Instance.new(...)
				if #state.made >= state.limit then -- forget destroyed objects
					local kept = {}
					for _, o in ipairs(state.made) do
						if o.Parent then table.insert(kept, o) end
					end
					state.made, state.limit = kept, #kept + 500
				end
				table.insert(state.made, made)
				return made
			end,
		}, {__index = Instance}))
		if Drawing then
			rawset(box, "Drawing", setmetatable({
				new = function(...)
					local shape = Drawing.new(...)
					table.insert(state.drawn, shape)
					return shape
				end,
			}, {__index = Drawing}))
		end
		-- hubs load more code: that code belongs to the same script
		rawset(box, "loadstring", function(...)
			local inner, problem = loadstring(...)
			if inner then setfenv(inner, box) end
			return inner, problem
		end)
		setfenv(fn, box)
		state.box = box
	end

	-- disconnect the events that the script connected
	local function unhook(box)
		if not (getconnections and box) then return end
		local sources = {
			{RunService, "Heartbeat"}, {RunService, "RenderStepped"}, {RunService, "Stepped"},
			{RunService, "PreSimulation"}, {RunService, "PostSimulation"}, {RunService, "PreRender"},
			{UIS, "InputBegan"}, {UIS, "InputEnded"}, {UIS, "InputChanged"}, {UIS, "JumpRequest"},
			{Players, "PlayerAdded"}, {Players, "PlayerRemoving"},
			{me, "CharacterAdded"}, {me, "Idled"},
			{workspace, "DescendantAdded"}, {workspace, "ChildAdded"},
		}
		for _, source in ipairs(sources) do
			pcall(function()
				for _, c in ipairs(getconnections(source[1][source[2]])) do
					local ok, own = pcall(function() return getfenv(c.Function) == box end)
					if ok and own then
						pcall(function() c:Disable() end)
						pcall(function() c:Disconnect() end)
					end
				end
			end)
		end
	end

	-- returns false when the script was started without Stoppable mode
	local function stopScript(key)
		local state = running[key]
		if not state then return true end
		running[key] = nil
		state.dead = true
		if state.thread then pcall(task.cancel, state.thread) end
		unhook(state.box)
		for _, o in ipairs(state.made) do pcall(function() o:Destroy() end) end
		for _, shape in ipairs(state.drawn) do pcall(function() shape:Remove() end) end
		if hub.unstuck then task.delay(0.1, hub.unstuck) end
		return state.box ~= nil
	end

	local function count()
		local n = 0
		for _ in pairs(running) do n += 1 end
		return n
	end

	local function stopAll()
		local keys = {}
		for key in pairs(running) do table.insert(keys, key) end
		local clean = true
		for _, key in ipairs(keys) do
			if not stopScript(key) then clean = false end
		end
		if #keys == 0 then say("No script is running")
		elseif clean then say("All scripts stopped")
		else say("Some need Server > Rejoin Server to stop") end
		if hub.saveNow then hub.saveNow() end
		redraw()
	end

	local function startScript(key, name, input)
		if running[key] then return end
		local text = trim(input)
		local problem = check(text)
		if problem then say(problem) return end
		if not loadstring then say("This executor has no loadstring") return end
		local state = {made = {}, drawn = {}, limit = 500}
		running[key] = state
		say("Loading " .. name .. "...")
		redraw()
		local function fail(message)
			say(message)
			if running[key] == state then running[key] = nil end
			redraw()
		end
		state.thread = task.spawn(function()
			local code, link = text, asLink(text)
			if link then
				local ok, source = pcall(function() return game:HttpGet(link) end)
				if not ok or source == "404: Not Found" then fail("Download failed: check the link") return end
				code = source
			end
			if state.dead then return end
			local fn, broken = loadstring(code)
			if not fn then
				warn(broken)
				fail(name .. ": script has a code error")
				return
			end
			if prefs.stoppable then pcall(sandbox, fn, state) end
			say(name .. " started")
			local ran, message = pcall(fn)
			if not ran and not state.dead then
				say(name .. " error: " .. tostring(message):sub(1, 90))
				warn(name .. ": " .. tostring(message))
			end
		end)
	end

	-- small text under each script name
	local function describe(input)
		local text = trim(input)
		local link = asLink(text) or text:match("https?://[^%s\"'%)]+")
		if not link then return "Lua code" end
		return link:match("githubusercontent%.com/([^/]+/[^/]+)") or link:match("//([^/]+)") or "link"
	end

	-- code list + saved list, joined by game name
	local function merged()
		local list, byName = {}, {}
		local function add(source, mine)
			for _, g in ipairs(source) do
				local name = tostring(g.game or "")
				if name ~= "" then
					local key = name:lower()
					local entry = byName[key]
					if not entry then
						entry = {name = name, key = key, scripts = {}}
						byName[key] = entry
						table.insert(list, entry)
					end
					if mine then entry.saved = g end
					for _, sc in ipairs(g.scripts or {}) do
						table.insert(entry.scripts, {name = tostring(sc.name), url = tostring(sc.url),
							owner = mine and g or nil, data = sc})
					end
				end
			end
		end
		add(GAME_SCRIPTS, false)
		add(added, true)
		return list
	end

	local function keyOf(g, sc) return g.key .. "|" .. sc.name .. "|" .. sc.url end

	page = make("ScrollingFrame", window, {
		Visible = false, BackgroundTransparency = 1, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3, ScrollBarImageColor3 = accent,
	})
	make("UIListLayout", page, {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
	ui.gamePage = page

	local order = 0
	local function line(parent, height, indent)
		order += 1
		return make("Frame", parent, {Size = UDim2.new(1, indent and -10 or 0, 0, height),
			BackgroundTransparency = 1, LayoutOrder = order})
	end
	local function card()
		order += 1
		local c = make("Frame", page, {Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(20, 23, 35), LayoutOrder = order})
		outline(c)
		make("UIListLayout", c, {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right})
		make("UIPadding", c, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})
		return c
	end
	local function button(parent, text, color, size, position, fn)
		local b = make("TextButton", parent, {Text = text, Size = size, Position = position,
			TextColor3 = white, TextSize = 12, Font = Enum.Font.GothamMedium,
			TextWrapped = true, BackgroundColor3 = color})
		b.Activated:Connect(function() beep() fn(b) end)
		return b
	end

	-- needs a second tap within 3 seconds
	local function twoTap(b, question, fn)
		if b:GetAttribute("Armed") then fn() return end
		local text = b.Text
		b:SetAttribute("Armed", true)
		b.Text = question
		task.delay(3, function()
			if b.Parent then
				b:SetAttribute("Armed", nil)
				b.Text = text
			end
		end)
	end

	local function input(parent, placeholder, key, tall)
		local box = make("TextBox", line(parent, tall and 70 or 34), {
			Size = UDim2.fromScale(1, 1), PlaceholderText = placeholder, Text = form[key] or "",
			ClearTextOnFocus = false, TextColor3 = white, PlaceholderColor3 = muted, TextSize = 12,
			Font = Enum.Font.Gotham, BackgroundColor3 = Color3.fromRGB(30, 34, 49),
			MultiLine = tall == true, TextWrapped = true, ClipsDescendants = true,
		})
		outline(box)
		boxes[key] = box
		box:GetPropertyChangedSignal("Text"):Connect(function()
			if form then form[key] = box.Text end
		end)
	end

	local function saveForm()
		for key, box in pairs(boxes) do form[key] = box.Text end
		local name = trim(form.name)
		if not form.game then -- new game
			if name == "" then say("Type a game name first") return end
			for _, g in ipairs(merged()) do
				if g.key == name:lower() then say("That game is already in the list") return end
			end
			table.insert(added, {game = name, scripts = {}})
			open[name:lower()] = true
		else -- new script
			local code = trim(form.code)
			-- script pasted into the name box by mistake: swap them
			if looksLikeScript(name) and not looksLikeScript(code) then
				name, code = code, name
			end
			local problem = check(code)
			if problem then say(problem) return end
			if name == "" then name = "Script " .. (#form.game.scripts + 1) end
			local target
			for _, g in ipairs(added) do
				if g.game:lower() == form.game.key then target = g end
			end
			if not target then
				target = {game = form.game.name, scripts = {}}
				table.insert(added, target)
			end
			table.insert(target.scripts, {name = name, url = code})
		end
		form = nil
		if save() then say("Saved") end
		render()
	end

	local function formButtons(parent)
		local holder = line(parent, 32)
		button(holder, "Save", accent, UDim2.new(0.5, -3, 1, 0), UDim2.new(), saveForm)
		button(holder, "Cancel", blue, UDim2.new(0.5, -3, 1, 0), UDim2.new(0.5, 3, 0, 0), function()
			form = nil
			render()
		end)
	end

	function render()
		for _, child in ipairs(page:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		order, boxes = 0, {}

		local bar = line(page, 34)
		bar.Size = UDim2.new(1, -8, 0, 34)
		button(bar, "+ Add Game", accent, UDim2.new(0.5, -3, 1, 0), UDim2.new(), function()
			form = {}
			render()
		end)
		local n = count()
		button(bar, "■ Stop All (" .. n .. ")", n > 0 and red or blue,
			UDim2.new(0.5, -3, 1, 0), UDim2.new(0.5, 3, 0, 0), stopAll)

		if form and not form.game then
			local c = card()
			input(c, "Game name", "name")
			formButtons(c)
		end

		local shown = 0
		for _, g in ipairs(merged()) do
			local match = g.name:lower():find(filterText, 1, true) ~= nil
			local on = 0
			for _, sc in ipairs(g.scripts) do
				if sc.name:lower():find(filterText, 1, true) then match = true end
				if running[keyOf(g, sc)] then on += 1 end
			end
			if match then
				shown += 1
				local expanded = open[g.key] or filterText ~= ""
				local c = card()
				local head = line(c, 30)
				local title = (expanded and "▼  " or "▶  ") .. g.name .. "  (" .. #g.scripts .. ")"
				if on > 0 then title ..= "  • " .. on .. " ON" end
				local headButton = button(head, title, blue, UDim2.new(1, g.saved and -38 or 0, 1, 0),
					UDim2.new(), function()
						open[g.key] = not open[g.key]
						render()
					end)
				headButton.BackgroundTransparency = 1
				headButton.TextXAlignment = Enum.TextXAlignment.Left
				if g.saved then
					button(head, "X", red, UDim2.new(0, 34, 1, 0), UDim2.new(1, -34, 0, 0), function(b)
						twoTap(b, "?", function()
							for _, sc in ipairs(g.scripts) do
								if sc.owner then stopScript(keyOf(g, sc)) end
							end
							table.remove(added, table.find(added, g.saved))
							save()
							say("Removed from your list")
							render()
						end)
					end)
				end

				if expanded then
					for _, sc in ipairs(g.scripts) do
						local key = keyOf(g, sc)
						local holder = line(c, 40, true)
						local switch = button(holder, "", blue, UDim2.new(1, sc.owner and -38 or 0, 1, 0),
							UDim2.new(), function()
								if running[key] then
									if stopScript(key) then say(sc.name .. " stopped")
									else say("Use Server > Rejoin Server to stop it") end
									if hub.saveNow then hub.saveNow() end
									render()
								else
									startScript(key, sc.name, sc.url)
								end
							end)
						setToggle(switch, sc.name .. "\n" .. describe(sc.url), running[key] ~= nil)
						if sc.owner then
							button(holder, "X", red, UDim2.new(0, 34, 1, 0), UDim2.new(1, -34, 0, 0), function(b)
								twoTap(b, "?", function()
									stopScript(key)
									table.remove(sc.owner.scripts, table.find(sc.owner.scripts, sc.data))
									save()
									say("Script removed")
									render()
								end)
							end)
						end
					end
					if form and form.game and form.game.key == g.key then
						input(c, "Script name (optional)", "name")
						input(c, "Paste loadstring(...) or raw link", "code", true)
						formButtons(c)
					else
						local holder = line(c, 30, true)
						button(holder, "+ Add Script", blue, UDim2.fromScale(1, 1), UDim2.new(), function()
							form = {game = g}
							render()
						end)
					end
				end
			end
		end

		if shown == 0 then
			local text = filterText == "" and "No games yet. Tap + Add Game." or "No game or script found"
			make("TextLabel", line(page, 30), {Size = UDim2.fromScale(1, 1), Text = text, TextColor3 = muted,
				TextSize = 12, Font = Enum.Font.Gotham, BackgroundTransparency = 1})
		end
	end

	-- used by Remember Settings
	hub.values.scripts = {
		get = function()
			local keys = {}
			for key in pairs(running) do table.insert(keys, key) end
			table.sort(keys)
			return keys
		end,
		set = function(keys)
			local wanted = {}
			for _, key in ipairs(keys) do wanted[key] = true end
			for _, g in ipairs(merged()) do
				for _, sc in ipairs(g.scripts) do
					local key = keyOf(g, sc)
					if wanted[key] then startScript(key, sc.name, sc.url) end
				end
			end
		end,
	}

	-- called by the menu when the Game section opens or the search text changes
	hub.showGames = function(query)
		filterText = query:lower()
		render()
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

	local function fromScript(o)
		for _, state in pairs(env.AntiLagScripts or {}) do
			for _, made in ipairs(state.made) do
				if made == o then return true end
			end
		end
		return false
	end

	-- a flying / holding force that the game did not put there
	local function foreign(v)
		return MOVERS[v.ClassName] == true and (fromScript(v) or (scanned and not native[v]))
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

	-- used when a game script is turned off
	hub.unstuck = function()
		if airborne() then return end
		local c, hum, root = body()
		if hum and root and (problem(c, hum, root) or cameraHeld()) then free(true) end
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
				-- Fake Lag freezes you on purpose; Chaos ada guard sendiri
				local faking = ui.fakeLag and ui.fakeLag:GetAttribute("On")
				local flying = airborne()
				local guarded = hub.chaosGuardActive and hub.chaosGuardActive()
				if not on or faking or flying or guarded or hum.SeatPart or not trying(hum) then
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
end)

-- Chaos v11: swarm berdenyut ke player lain. Part solid + berat (kuat langgar),
-- tapi ada shield halimunan pada badan kau supaya part tembus KAU sorang sahaja.
feature("Chaos", function()
	local env2 = (getgenv and getgenv()) or _G
	local hidden = {
		set = (type(sethiddenproperty) == "function" and sethiddenproperty) or rawget(env2, "sethiddenproperty"),
		get = (type(gethiddenproperty) == "function" and gethiddenproperty) or rawget(env2, "gethiddenproperty"),
		radius = (type(setsimulationradius) == "function" and setsimulationradius) or rawget(env2, "setsimulationradius"),
		owner = (type(isnetworkowner) == "function" and isnetworkowner) or rawget(env2, "isnetworkowner"),
		prop = "MaximumSimulationRadius", args = 2, mode = "none",
	}
	if hidden.set then
		if not pcall(hidden.set, me, "MaximumSimulationRadius", 10000) then
			if pcall(hidden.set, me, "MaxSimulationRadius", 10000) then hidden.prop = "MaxSimulationRadius" end
		end
	end
	if hidden.radius and not pcall(hidden.radius, 10000, 10000) then
		if pcall(hidden.radius, 10000) then hidden.args = 1 end
	end
	if hidden.owner then hidden.mode = "builtin"
	elseif hidden.get then
		if pcall(hidden.get, workspace, "AllowThirdPartySales") then hidden.mode = "hidden" end
	end

	local MODES = {"Swarm Ram (on target)", "Giant Sky Ball", "Black Hole Vortex", "Blender Tornado",
		"Atom Gyroscope Rings", "Protective Dome", "Orbital Halo Crown", "Helix Double Spiral",
		"Shockwave Repulsor", "Orbiting Serpent", "Homing Swarm", "Meteor Sky Slam",
		"Poltergeist Jitter", "Supernova Cycle"}
	local ANCHORS = {"LocalPlayer", "Selected Player", "Nearest Player", "Cursor Aim", "Random Player"}
	local ENGINES = {"Zero-Instance Velocity", "AlignPosition", "BodyPosition"}
	local GATES = {"Force (Bypass Probe)", "Hybrid (Light Pull)", "Strict (Claim First)"}
	local KEYS = {"None", "K", "G", "H", "J", "X", "B", "Q", "Y", "U"}

	local IS_TOUCH = UIS.TouchEnabled and not UIS.MouseEnabled
	local C = {mode = 1, anchor = 3, engine = 1, gate = 1, target = "",
		intensity = 1, radius = 18, spin = 12, salvo = 15, salvoSpeed = 780,
		safe = true, safeR = 6, crushR = 3.5, maxParts = IS_TOUCH and 120 or 300, uncapped = false,
		maxVel = 3200, tumble = 45, simR = 10000, maxSize = 800, scanR = 2500,
		ignoreChars = true, ignoreSeats = false, ghost = true, strip = true,
		esp = false, blast = 1400, keyToggle = "None", keyBlast = "None", keyNext = "None",
		gatherPad = 18, breakAnchors = true, massless = false, heavy = true, ram = 70,
		gatherSpeed = 340, anchorLimit = 26, voidGuard = true,
		selfGuard = true, nearVel = 520, guardSpeed = 120}

	local pool, held, active, shots, track = {}, {}, {}, {}, {}
	local on, phase, burstUntil, respawnAt = false, 0, 0, 0
	local rankAt, sweepAt, scanAt, statAt, maxAt, anchorAt = 0, 0, 0, 0, 0, 0
	local scanGen, dirty, randomTarget, aimPos, focusName = 0, true, nil, nil, ""
	local charConns, bodyParts, shieldPart = {}, {}, nil
	local guardLast, guardUntil, lastAnchor = nil, 0, nil

	local function root(p)
		local c = p and p.Character
		return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
	end
	local function alive_(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		return root(p) ~= nil and (hum == nil or hum.Health > 0)
	end
	local function mine(part)
		return me.Character ~= nil and part:IsDescendantOf(me.Character)
	end
	local function charTool(part)
		local cur = part.Parent
		while cur and cur ~= workspace do
			if cur:IsA("Tool") or cur:IsA("Accessory") then return true end
			if cur:IsA("Model") and (Players:GetPlayerFromCharacter(cur) or cur:FindFirstChildOfClass("Humanoid")) then
				return true
			end
			cur = cur.Parent
		end
		return false
	end

	-- Perlindungan diri: collision group, part tembus KAU sorang sahaja.
	-- Player lain kekal group Default, jadi dorang masih kena langgar.
	local groupOk = (function()
		local ps = game:GetService("PhysicsService")
		pcall(function() ps:RegisterCollisionGroup("ALC_Self") end)
		pcall(function() ps:RegisterCollisionGroup("ALC_Part") end)
		if not pcall(function() ps:CollisionGroupSetCollidable("ALC_Self", "ALC_Part", false) end) then
			return false
		end
		local test = Instance.new("Part")
		local ok = pcall(function() test.CollisionGroup = "ALC_Self" end)
		test:Destroy()
		return ok
	end)()

	-- fallback kalau executor tak bagi collision group
	local function buildShield()
		if shieldPart and shieldPart.Parent then shieldPart:Destroy() end
		shieldPart = nil
		local char = me.Character
		local r = char and char:FindFirstChild("HumanoidRootPart")
		if not r then return end
		local p = Instance.new("Part")
		p.Name = "ALC_Shield"
		p.Size = Vector3.new(4, 5, 4)
		p.CanCollide = true
		p.CanTouch = false
		p.CanQuery = false
		p.Massless = true
		p.Transparency = 1
		p.CFrame = r.CFrame
		p.Parent = char
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = r, p
		w.Parent = p
		shieldPart = p
	end

	local bodyGroup = {}
	local function markBody(part)
		if not groupOk or not part or not part:IsA("BasePart") or bodyGroup[part] ~= nil then return end
		bodyGroup[part] = part.CollisionGroup
		part.CollisionGroup = "ALC_Self"
	end
	local function clearBody()
		for p, g in pairs(bodyGroup) do
			if p.Parent then pcall(function() p.CollisionGroup = g end) end
		end
		table.clear(bodyGroup)
	end

	local function rebuildChars(char)
		for _, c in ipairs(charConns) do c:Disconnect() end
		table.clear(charConns)
		table.clear(bodyParts)
		clearBody()
		if not char then return end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then
				table.insert(bodyParts, d)
				markBody(d)
			end
		end
		table.insert(charConns, char.DescendantAdded:Connect(function(d)
			if d:IsA("BasePart") then
				table.insert(bodyParts, d)
				markBody(d)
			end
		end))
		if not groupOk then buildShield() end
	end
	if me.Character then rebuildChars(me.Character) end

	-- pool
	local function drop(part)
		local meta = pool[part]
		if meta then
			if meta.conn then meta.conn:Disconnect() end
			pool[part] = nil
		end
		track[part], shots[part] = nil, nil
	end

	local function add(part)
		if pool[part] or not part or not part:IsA("BasePart") or part:IsA("Terrain") then return end
		if not part:IsDescendantOf(workspace) or mine(part) then return end
		local s = part.Size
		if math.max(s.X, s.Y, s.Z) > C.maxSize then return end
		local meta = {next = 0, claimAt = 0, anchorAt = 0, claimed = false, tries = 0, half = 0}
		meta.conn = part:GetPropertyChangedSignal("Anchored"):Connect(function()
			if not part.Parent then drop(part) return end
			if part.Anchored then meta.anchorAt = 0 end
		end)
		pool[part] = meta
	end

	local function usable(part, meta, now)
		if not part.Parent or mine(part) then return false end
		local s = part.Size
		local size = math.max(s.X, s.Y, s.Z)
		if size > C.maxSize then return false end
		if part.Anchored and (not C.breakAnchors or size > C.anchorLimit) then return false end
		if C.ignoreSeats and (part:IsA("Seat") or part:IsA("VehicleSeat")) then return false end
		if meta and now >= meta.next then
			meta.next = now + 2.5
			meta.char = charTool(part)
		end
		if C.ignoreChars and meta and meta.char then return false end
		return true
	end

	local function claim(part, meta)
		if meta.claimed then return end
		meta.tries += 1
		meta.claimAt = os.clock() + 0.3
		local ok = pcall(function() part:SetNetworkOwner(me) end)
		if ok then
			meta.claimed = true
			return
		end
		if meta.tries >= 5 then meta.claimed = true end
	end

	local function owns(part)
		if C.gate == 1 or hidden.mode == "none" then return true end
		local rec = track[part] or {streak = 0}
		track[part] = rec
		if hidden.mode == "builtin" then
			local ok, res = pcall(hidden.owner, part)
			if ok then return res == true end
		elseif hidden.mode == "hidden" then
			local ok, age = pcall(hidden.get, part, "ReceiveAge")
			if ok and type(age) == "number" then
				if age > 0.0005 then rec.streak = 0 return false end
				rec.streak += 1
				return rec.streak >= (C.gate == 3 and 2 or 1)
			end
		end
		return true
	end

	local filter = OverlapParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	filter.MaxParts = 800

	local function sweep(center)
		filter.FilterDescendantsInstances = me.Character and {me.Character} or {}
		local ok, list = pcall(function() return workspace:GetPartBoundsInRadius(center, C.scanR, filter) end)
		if ok then
			for _, p in ipairs(list) do
				if not pool[p] then add(p) end
			end
		end
	end

	local function fullScan()
		scanGen += 1
		local gen = scanGen
		task.spawn(function()
			local all, t = workspace:GetDescendants(), os.clock()
			for i = 1, #all do
				if gen ~= scanGen or not alive then return end
				local v = all[i]
				if v:IsA("BasePart") and not v:IsA("Terrain") then add(v) end
				if i % 200 == 0 and os.clock() - t > 0.003 then
					task.wait()
					t = os.clock()
				end
			end
		end)
	end

	local function free(part)
		shots[part] = nil
		local rec = held[part]
		if not rec then return end
		held[part] = nil
		if rec.shieldLink and rec.shieldLink.Parent then rec.shieldLink:Destroy() end
		if rec.mover and rec.mover.Parent then rec.mover:Destroy() end
		if rec.att and rec.att.Parent then rec.att:Destroy() end
		if rec.box and rec.box.Parent then rec.box:Destroy() end
		for p, old in pairs(rec.parts) do
			if p.Parent then
				pcall(function()
					p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = old[1], old[2], old[3], old[4]
					p.CustomPhysicalProperties = old[5]
					if old[6] ~= nil then p.CollisionGroup = old[6] end
				end)
			end
		end
	end

	local function freeAll()
		local list = {}
		for part in pairs(held) do table.insert(list, part) end
		for _, part in ipairs(list) do free(part) end
		table.clear(active)
	end
	hub.chaosOwns = function(part) return held[part] ~= nil end

	local function flags(rec)
		for _, p in ipairs(rec.list) do
			if p.Parent then
				pcall(function()
					if not p.CanCollide then p.CanCollide = true end
					if C.strip then
						if p.CanTouch then p.CanTouch = false end
						if p.CanQuery then p.CanQuery = false end
					end
					if C.heavy then
						if not rec.cpp[p] then rec.cpp[p] = p.CustomPhysicalProperties end
						p.CustomPhysicalProperties = PhysicalProperties.new(14, 0.3, 0.2)
						if p.Massless then p.Massless = false end
					elseif C.massless and not p.Massless then
						p.Massless = true
					end
				end)
			end
		end
	end

	-- part tembus kau sorang: group, atau constraint ke shield kalau tak ada group
	local function shieldLink(part, rec)
		if not C.ghost then return end
		if groupOk then
			if rec.grouped then return end
			rec.grouped = true
			pcall(function() part.CollisionGroup = "ALC_Part" end)
			return
		end
		if rec.shieldLink and rec.shieldLink.Parent then return end
		if not (shieldPart and shieldPart.Parent) then return end
		local ok, c = pcall(function()
			local n = Instance.new("NoCollisionConstraint")
			n.Part0, n.Part1, n.Parent = part, shieldPart, part
			return n
		end)
		if ok then rec.shieldLink = c end
	end

	local function grab(part)
		local rec = held[part]
		if rec and rec.engine == C.engine then return rec end
		if rec then free(part) end

		local att, mover
		if C.engine == 2 then
			att = Instance.new("Attachment")
			att.Name, att.Parent = "ALC_Att", part
			mover = Instance.new("AlignPosition")
			mover.Mode, mover.Attachment0, mover.ApplyAtCenterOfMass = Enum.PositionAlignmentMode.OneAttachment, att, true
			mover.MaxForce, mover.MaxVelocity, mover.Responsiveness = 1e8, C.maxVel, 300
			mover.Position, mover.Parent = part.Position, part
		elseif C.engine == 3 then
			mover = Instance.new("BodyPosition")
			mover.MaxForce, mover.P, mover.D, mover.Position, mover.Parent = Vector3.one * 1e8, 6e4, 1e4, part.Position, part
		end

		rec = {engine = C.engine, att = att, mover = mover, parts = {}, cpp = {}, list = {},
			half = math.min(math.max(part.Size.X, part.Size.Y, part.Size.Z) * 0.5, 16)}
		local function track1(p)
			if p and p:IsA("BasePart") and not p:IsA("Terrain") and not rec.parts[p] and not mine(p) then
				rec.parts[p] = {p.CanCollide, p.CanTouch, p.CanQuery, p.Massless,
					p.CustomPhysicalProperties, p.CollisionGroup}
				table.insert(rec.list, p)
			end
		end
		track1(part)
		local ok, linked = pcall(function() return part:GetConnectedParts(true) end)
		if ok then for _, p in ipairs(linked) do track1(p) end end
		flags(rec)
		shieldLink(part, rec)
		held[part] = rec
		return rec
	end

	-- sasaran swarm: player lain
	local function anchor(now)
		local lr = root(me)
		local home = lr and lr.Position or Vector3.new(0, 15, 0)
		local pick = ANCHORS[C.anchor]
		focusName = ""
		if pick == "Selected Player" and C.target ~= "" then
			local p = Players:FindFirstChild(C.target)
			local r = p and alive_(p) and root(p)
			if r then
				focusName = p.DisplayName
				return r.Position
			end
		elseif pick == "Nearest Player" or pick == "Selected Player" then
			local best, dist, who = nil, math.huge, nil
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= me and alive_(p) then
					local r = root(p)
					if r then
						local d = (r.Position - home).Magnitude
						if d < dist then best, dist, who = r.Position, d, p end
					end
				end
			end
			if best then
				focusName = who and who.DisplayName or ""
				return best
			end
		elseif pick == "Random Player" then
			if now - anchorAt > 4 or not (randomTarget and randomTarget.Parent and alive_(randomTarget)) then
				anchorAt = now
				local list = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= me and alive_(p) and root(p) then table.insert(list, p) end
				end
				randomTarget = #list > 0 and list[math.random(#list)] or nil
			end
			local r = root(randomTarget)
			if r then
				focusName = randomTarget.DisplayName
				return r.Position
			end
		elseif pick == "Cursor Aim" then
			local cam = workspace.CurrentCamera
			if cam then
				local p = aimPos or UIS:GetMouseLocation()
				local ray = cam:ViewportPointToRay(p.X, p.Y)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = me.Character and {me.Character} or {}
				local hit = workspace:Raycast(ray.Origin, ray.Direction * 400, params)
				return hit and hit.Position or ray.Origin + ray.Direction * 120
			end
		end
		return home
	end

	local function tilt(v, yaw, pitch)
		local cy, sy, cp, sp = math.cos(yaw), math.sin(yaw), math.cos(pitch), math.sin(pitch)
		local x, z = v.X * cy - v.Z * sy, v.X * sy + v.Z * cy
		return Vector3.new(x, v.Y * cp - z * sp, v.Y * sp + z * cp)
	end

	local function goal(idx, total, at, radius, cur, now)
		local t, k, r = phase, C.intensity, math.max(4, C.radius)
		local mode = MODES[C.mode]
		if mode == "Swarm Ram (on target)" then
			-- denyut: ram masuk, lepas tu lepas
			local pulse = 1 + math.sin(now * 7.5) * 0.62
			local shell = radius * pulse + 0.5 + ((idx % 3) * 0.55)
			local y = 1 - ((idx - 0.5) / math.max(1, total)) * 2
			local flat = math.sqrt(math.max(0, 1 - y * y))
			local th = idx * 2.39996323 + t * 2.6
			local dir = Vector3.new(math.cos(th) * flat, y * 0.8, math.sin(th) * flat)
			return at + dir * (shell * k)
		elseif mode == "Giant Sky Ball" then
			local ball = math.max(7, r * 0.72 * k)
			local center = at + Vector3.new(0, math.max(radius + ball + 8, ball + 18), 0)
			local y = 1 - ((idx - 0.5) / math.max(1, total)) * 2
			local flat = math.sqrt(math.max(0, 1 - y * y))
			local th = idx * 2.39996323
			local dir = Vector3.new(math.cos(th) * flat, y, math.sin(th) * flat)
			local layer = (idx % 3 == 0) and 0.68 or (idx % 3 == 1) and 0.86 or 1
			return center + tilt(dir, t * 0.45, math.sin(t * 0.25) * 0.35) * (ball * layer)
		elseif mode == "Black Hole Vortex" then
			local a = t * (1.4 + (idx % 5) * 0.25) + idx * 2.39996
			local shell = r * (0.25 + 0.75 * ((idx % 7) / 6))
			return at + Vector3.new(math.cos(a) * shell, math.sin(t * 2.2 + idx * 0.7) * r * 0.65 + 3, math.sin(a) * shell)
		elseif mode == "Blender Tornado" then
			local f = (idx - 1) / math.max(1, total - 1)
			local cr, sp = (4 + f * r * 2.2) * k, t * (2.5 + (1 - f) * 3.5) + f * 18
			return at + Vector3.new(math.cos(sp) * cr, f * r * 3.5 - 2, math.sin(sp) * cr)
		elseif mode == "Atom Gyroscope Rings" then
			local ring = idx % 3
			local count = math.max(1, math.floor(total / 3))
			local a = (math.floor((idx - 1) / 3) / count) * math.pi * 2 + t * (1.5 + ring * 0.55)
			local rr = r * (0.85 + 0.22 * ring) * k
			local pt = Vector3.new(math.cos(a) * rr, 0, math.sin(a) * rr)
			if ring == 0 then pt = tilt(pt, t * 0.3, 0.75)
			elseif ring == 1 then pt = tilt(pt, -t * 0.35 + 1.05, -0.75)
			else pt = tilt(pt, t * 0.25 + 2.1, 1.35) end
			return at + Vector3.new(0, math.max(10, r * 0.6), 0) + pt
		elseif mode == "Protective Dome" then
			local dome = math.max(radius + 6, r * 0.85)
			local y = 1 - ((idx - 0.5) / math.max(1, total)) * 2
			local flat = math.sqrt(math.max(0, 1 - y * y))
			local th = idx * 2.39996323
			local dir = Vector3.new(math.cos(th) * flat, y, math.sin(th) * flat)
			return at + Vector3.new(0, 2, 0) + tilt(dir, t * 1.15, math.cos(t * 0.4) * 0.3) * dome
		elseif mode == "Orbital Halo Crown" then
			local a = ((idx - 1) / math.max(1, total)) * math.pi * 2 + t * 1.6
			local hr = r * (0.95 + 0.3 * math.sin(idx * 1.7 + t * 2)) * k
			local pt = Vector3.new(math.cos(a) * hr, math.sin(idx * 0.9 + t * 2.5) * 2.5, math.sin(a) * hr)
			return at + Vector3.new(0, math.max(18, r * 0.95), 0) + tilt(pt, t * 0.2, 0.28)
		elseif mode == "Helix Double Spiral" then
			local f = (total > 1) and ((idx - 1) / (total - 1)) or 0.5
			local a = f * 12 + t * 2.2 + (idx % 2) * math.pi
			local sr = math.max(5, r * 0.75 * k)
			return at + Vector3.new(math.cos(a) * sr, f * r * 3 + 4, math.sin(a) * sr)
		elseif mode == "Shockwave Repulsor" then
			local cyc, a = (t * 0.45) % 2, idx * 2.39996 + t * 0.7
			if cyc < 0.85 then
				local gr = math.max(5, r * 0.45)
				return at + Vector3.new(math.cos(a) * gr, 20 * k + (idx % 5) * 1.5, math.sin(a) * gr)
			end
			local wr = math.max(8, r * (0.5 + ((cyc - 0.85) / 1.15) * 4.5) * k)
			return at + Vector3.new(math.cos(a) * wr, 2 + (idx % 4) * 1.5, math.sin(a) * wr)
		elseif mode == "Orbiting Serpent" then
			local ph = t * 1.35 - (idx - 1) * 0.085
			local sr = r * 1.65 * k
			return at + Vector3.new(math.sin(ph) * sr, math.sin(ph * 2) * r * 0.55 + math.max(12, r * 0.85), math.cos(ph * 0.7) * sr)
				+ Vector3.new(math.cos(idx + t * 4), math.sin(idx + t * 4), 0) * 1.6
		elseif mode == "Homing Swarm" then
			local w = (t * 0.8 + idx * 0.13) % 2
			if w < 1 then
				return at + Vector3.new(0, 2, 0) + Vector3.new(math.cos(idx) * 2.5, math.sin(idx * 1.7) * 2.5, math.sin(idx) * 2.5)
			end
			local a = idx * 2.39996 + t
			return at + Vector3.new(math.cos(a) * r * 2.4, 12 + (idx % 6) * 3, math.sin(a) * r * 2.4)
		elseif mode == "Meteor Sky Slam" then
			local cyc = (t * 0.65 + (idx % 5) * 0.2) % 2
			local sx, sz = math.cos(idx * 2.4) * r * 0.9, math.sin(idx * 2.4) * r * 0.9
			if cyc < 1.2 then return at + Vector3.new(sx, 65 * k + (idx % 10) * 3, sz) end
			return at + Vector3.new(sx * 0.25, -4, sz * 0.25)
		elseif mode == "Poltergeist Jitter" then
			local seed = math.floor(now * 6 * k) + idx * 17
			return at + Vector3.new(math.sin(seed * 12.9898) * r * 1.8, math.abs(math.cos(seed * 78.233)) * r * 1.6 + 1,
				math.sin(seed * 43.123) * r * 1.8)
		elseif mode == "Supernova Cycle" then
			local cyc = (now * 0.7 * k) % 3
			if cyc < 1.8 then
				local a = t * 3 + idx
				return at + Vector3.new(math.cos(a) * 3, math.sin(a * 1.3) * 3 + 3, math.sin(a) * 3)
			end
			local d = cur - at
			local dir = d.Magnitude > 0.2 and d.Unit or Vector3.new(math.cos(idx), 0.3, math.sin(idx)).Unit
			return at + dir * r * 7 * k + Vector3.new(0, 12, 0)
		end
		return at
	end

	local function bubble(g, cur, center, radius, idx, half)
		if not C.safe then return g, false, radius * 0.5 end
		local safe = radius * 0.8 + (half or 0) * 0.8
		local off, dist = cur - center, (cur - center).Magnitude
		if dist < safe then
			local dir = dist > 0.05 and off.Unit or Vector3.new(math.cos(idx * 2.39996), 0.25, math.sin(idx * 2.39996)).Unit
			return center + dir * (safe + 3), true, safe
		end
		if (g - center).Magnitude < safe then
			local d = g - center
			g = center + (d.Magnitude > 0.05 and d.Unit or off.Unit) * safe
		end
		local seg = g - cur
		local len = seg.Magnitude
		if len > 0.5 then
			local sd = seg / len
			local proj = math.clamp((center - cur):Dot(sd), 0, len)
			local perp = cur + sd * proj - center
			if perp.Magnitude < safe then
				g = center + (perp.Magnitude > 0.05 and perp.Unit or Vector3.new(-sd.Z, 0.35, sd.X).Unit) * (safe + 2)
			end
		end
		return g, false, safe
	end

	local function salvo()
		if not on then result.Text = "Chaos: turn it on first" return end
		if not next(held) then result.Text = "Chaos: nothing pulled yet" return end
		local list = {}
		for part in pairs(held) do
			if part.Parent then table.insert(list, part) end
		end
		if #list == 0 then result.Text = "Chaos: nothing pulled yet" return end
		local cam = workspace.CurrentCamera
		local p = aimPos or UIS:GetMouseLocation()
		local ray = cam:ViewportPointToRay(p.X, p.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = list
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 800, params)
		local target = hit and hit.Position or ray.Origin + ray.Direction * 140
		table.sort(list, function(a, b)
			return (a.Position - target).Magnitude < (b.Position - target).Magnitude
		end)
		local now, n = os.clock(), math.min(C.salvo, #list)
		for i = 1, n do
			local part = list[i]
			local aim = target + Vector3.new((math.random() - 0.5) * 4, (math.random() - 0.5) * 4, (math.random() - 0.5) * 4)
			shots[part] = {to = aim, back = now + math.clamp((aim - part.Position).Magnitude / math.max(200, C.salvoSpeed) + 0.5, 0.8, 1.8)}
			local rec = held[part]
			if rec and rec.engine == 1 then
				pcall(function()
					part.AssemblyLinearVelocity = (aim - part.Position).Unit * math.min(C.maxVel, C.salvoSpeed)
				end)
			end
		end
		result.Text = ("Chaos: shot %d parts at your cursor"):format(n)
	end

	local function blast()
		if not next(held) then result.Text = "Chaos: nothing pulled yet" return end
		local center = anchor(os.clock())
		burstUntil = os.clock() + 0.5
		table.clear(shots)
		local n = 0
		for part in pairs(held) do
			if part.Parent then
				n += 1
				local d = part.Position - center
				local dir = d.Magnitude > 0.2 and d.Unit or Vector3.new(math.random() - 0.5, 0.35, math.random() - 0.5).Unit
				pcall(function()
					part.AssemblyLinearVelocity = dir * C.blast + Vector3.new(0, C.blast * 0.3, 0)
					part.AssemblyAngularVelocity = Vector3.new(C.tumble * 3, C.tumble * 3, C.tumble * 3)
				end)
			end
		end
		result.Text = ("Supernova: flung %d parts"):format(n)
	end

	local function panic()
		on = false
		guardLast, guardUntil = nil, 0
		setToggle(ui.chaosMaster, "Chaos Engine", false)
		scanGen += 1
		freeAll()
		pcall(function() settings().Physics.AllowSleep = true end)
		local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		local r = root(me)
		if hum and r then
			hum.PlatformStand = false
			r.AssemblyLinearVelocity, r.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		end
		if hub.unstuck then task.delay(0.1, hub.unstuck) end
		result.Text = "Chaos stopped, everything restored"
	end

	local function rank(at, now)
		local cap = C.uncapped and 1500 or C.maxParts
		local list, dead = {}, {}
		for part, meta in pairs(pool) do
			if not part.Parent then
				table.insert(dead, part)
			elseif usable(part, meta, now) then
				local r = part
				local ok, found = pcall(function() return part.AssemblyRootPart end)
				if ok and found and found:IsA("BasePart") then r = found end
				if not list[r] and not mine(r) and not (C.ignoreChars and charTool(r)) and owns(r) then
					list[r] = (r.Position - at).Magnitude
				end
			end
		end
		for _, d in ipairs(dead) do drop(d) end

		local ranked = {}
		for r, d in pairs(list) do table.insert(ranked, {r = r, d = d}) end
		table.sort(ranked, function(a, b) return a.d < b.d end)

		local keep = {}
		table.clear(active)
		for i = 1, math.min(cap, #ranked) do
			local r = ranked[i].r
			keep[r] = true
			active[i] = r
		end
		for part in pairs(held) do
			if not keep[part] or not part.Parent then free(part) end
		end
	end

	local function prepare(part, meta, now)
		if part.Anchored then
			if not C.breakAnchors then return false end
			local s = part.Size
			if math.max(s.X, s.Y, s.Z) > C.anchorLimit then return false end
			if now < meta.anchorAt then return false end
			meta.anchorAt = now + 0.5
			local r = part.AssemblyRootPart
			if r and r.Parent then r.Anchored = false end
			if part.Anchored then part.Anchored = false end
		end
		return true
	end

	connect(RunService.Stepped, function(_, dt)
		if not alive or not on then return end
		local now = os.clock()
		dt = math.clamp(dt, 1 / 240, 0.05)
		phase = (phase + dt * C.spin) % (math.pi * 2)

		if hidden.set then
			if now - maxAt > 1 then
				maxAt = now
				pcall(hidden.set, me, hidden.prop, C.simR)
			end
			pcall(hidden.set, me, "SimulationRadius", C.simR)
		elseif hidden.radius then
			if hidden.args == 2 then
				pcall(hidden.radius, C.simR, C.simR)
			else
				pcall(hidden.radius, C.simR)
			end
		end

		local myRoot = root(me)
		local pos = myRoot and myRoot.Position
		local at = anchor(now)
		lastAnchor = at

		if C.voidGuard and myRoot and respawnAt > 0 and now < respawnAt + 6
			and pos.Y < workspace.FallenPartsDestroyHeight + 60 then
			myRoot.CFrame += Vector3.new(0, 10, 0)
		end

		if now - sweepAt > 0.12 then
			sweepAt = now
			sweep(pos or at)
		end
		if now - scanAt > 1.5 then
			scanAt = now
			fullScan()
		end
		if now - rankAt > 0.15 then
			rankAt = now
			rank(at, now)
		end

		local onMe = pos and (at - pos).Magnitude < 6
		local radius = onMe and C.safeR or C.crushR
		local ram = (not onMe) and C.ram or 0
		local total = #active
		local bursting = now < burstUntil
		local redraw = dirty
		local budget = 45
		dirty = false

		for i = total, 1, -1 do
			local part = active[i]
			local meta = part and pool[part]
			if part and part.Parent and meta then
				if not meta.claimed and budget > 0 and now >= meta.claimAt then
					budget -= 1
					claim(part, meta)
				end
				if prepare(part, meta, now) then
					local rec = grab(part)
					if redraw and rec.mover then
						if rec.engine == 2 then
							rec.mover.MaxVelocity, rec.mover.MaxForce = C.maxVel, 1e8
						elseif rec.engine == 3 then
							rec.mover.MaxForce = Vector3.one * 1e8
						end
					end
					flags(rec)
					shieldLink(part, rec)
					if C.esp and not rec.box then
						local box = Instance.new("SelectionBox")
						box.Name, box.Adornee, box.LineThickness = "ALC_Box", part, 0.04
						box.SurfaceTransparency, box.Color3, box.Parent = 0.85, accent, part
						rec.box = box
					elseif not C.esp and rec.box then
						rec.box:Destroy()
						rec.box = nil
					end

					local shot = shots[part]
					if shot and now >= shot.back then shots[part], shot = nil, nil end

					local cur = part.Position
					local far = (cur - at).Magnitude
					local gatherR = radius + C.gatherPad

					if bursting then
						local d = cur - at
						local dir = d.Magnitude > 0.2 and d.Unit or Vector3.new(math.cos(i), 0.35, math.sin(i)).Unit
						if far < radius + rec.half then
							pcall(function() part.AssemblyLinearVelocity = dir * math.max(200, C.blast * 0.6) end)
						elseif rec.mover then
							pcall(function() rec.mover.Position = cur + dir * 40 end)
						end
					elseif not shot and far > gatherR then
						local aim = at + (far > 0.1 and -((cur - at).Unit) or Vector3.yAxis) * (radius + 2)
						local cap = onMe and math.min(C.maxVel, C.nearVel) or C.maxVel
						local v = (aim - cur).Unit * math.clamp(far * 10, C.gatherSpeed, cap)
						v += Vector3.new(0, workspace.Gravity * dt * 0.5, 0)
						if rec.engine == 1 then
							pcall(function()
								part.AssemblyLinearVelocity = v
								if C.tumble > 0 then
									part.AssemblyAngularVelocity = Vector3.new(math.sin(now * 3 + i) * C.tumble, C.tumble,
										math.cos(now * 2.5 + i) * C.tumble)
								end
							end)
						elseif rec.mover then
							pcall(function() rec.mover.Position = aim end)
						end
					else
						local want = shot and shot.to or goal(i, total, at, radius, cur, now)
						local inside, safe
						want, inside, safe = bubble(want, cur, at, radius, i, rec.half)
						if rec.engine == 1 then
							local v
							if inside then
								local d = cur - at
								local dir = d.Magnitude > 0.05 and d.Unit or Vector3.new(math.cos(i * 2.39996), 0.3, math.sin(i * 2.39996)).Unit
								local tangent = Vector3.new(-dir.Z, 0.15, dir.X).Unit
								local cap = onMe and math.min(C.maxVel, C.nearVel) or C.maxVel
								v = (dir + tangent * 0.3).Unit * math.clamp((safe + 3 - d.Magnitude) * 30, 100, cap)
							elseif shot then
								local err, dist = want - cur, (want - cur).Magnitude
								if dist > 3 then
									v = err.Unit * math.min(C.maxVel, math.max(C.salvoSpeed, dist * 16))
								else
									v = err * 24
								end
							else
								local err = want - cur
								local k = math.clamp(dt * 45, 0.1, 1.1)
								v = err * (k / dt)
								if v.Magnitude > C.maxVel then v = v.Unit * C.maxVel end
							end
							if v then
								if ram > 0 then v += (at - cur).Unit * ram end
								v += Vector3.new(0, workspace.Gravity * dt * 0.5, 0)
							end
							pcall(function()
								part.AssemblyLinearVelocity = v
								if C.tumble > 0 then
									part.AssemblyAngularVelocity = Vector3.new(math.sin(now * 3 + i) * C.tumble, C.tumble,
										math.cos(now * 2.5 + i) * C.tumble)
								end
							end)
						elseif rec.mover then
							pcall(function() rec.mover.Position = want end)
						end
					end
				end
			end
		end

		if now - statAt > 0.4 then
			statAt = now
			local count = 0
			for _ in pairs(pool) do count += 1 end
			local n = 0
			for _ in pairs(held) do n += 1 end
			local who = focusName ~= "" and (" → " .. focusName) or " → me"
			result.Text = ("Chaos: %d ramming%s | %d pool"):format(n, who, count)
		end
	end)

	-- Guard diri: part sendiri tak boleh fling kau (velocity + CFrame lock)
	local function guardOn()
		if not (on and C.selfGuard) then return false end
		local r = root(me)
		if not (r and lastAnchor) then return false end
		if (r.Position - lastAnchor).Magnitude > 30 then return false end
		if hub.flying and hub.flying() > 0 then return false end
		return true
	end
	hub.chaosGuardActive = guardOn

	connect(RunService.Heartbeat, function(dt)
		if not alive or not guardOn() then guardLast = nil return end
		local char = me.Character
		local body = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (body and hum) or hum.Health <= 0 or hum.SeatPart then guardLast = nil return end
		if ui.fakeLag and ui.fakeLag:GetAttribute("On") then return end

		local v = body.AssemblyLinearVelocity
		local spin = body.AssemblyAngularVelocity.Magnitude
		local move = hum.MoveDirection * hum.WalkSpeed
		local flat = Vector3.new(v.X, 0, v.Z)
		local limit = math.max(C.guardSpeed, hum.WalkSpeed * 3)

		if spin > 30 or flat.Magnitude > limit or v.Y > 220 or v.Y < -600 then
			guardUntil = os.clock() + 0.7
			body.AssemblyAngularVelocity = Vector3.zero
			body.AssemblyLinearVelocity = Vector3.new(move.X, math.clamp(v.Y, -50, 50), move.Z)
			local state = hum:GetState()
			if state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Ragdoll
				or state == Enum.HumanoidStateType.PlatformStanding then
				hum.PlatformStand = false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
			guardLast = body.CFrame
			return
		end

		-- CFrame lock: part masih tolak badan kau
		if os.clock() < guardUntil and guardLast then
			local off = body.Position - (guardLast.Position + move * math.min(dt, 0.05))
			if Vector3.new(off.X, 0, off.Z).Magnitude > math.max(2.5, hum.WalkSpeed * dt * 3) or off.Y > 4 then
				body.CFrame = guardLast
				body.AssemblyLinearVelocity = Vector3.new(move.X, math.clamp(v.Y, -50, 50), move.Z)
				body.AssemblyAngularVelocity = Vector3.zero
				guardUntil = os.clock() + 0.35
				return
			end
		end
		guardLast = body.CFrame
	end)

	connect(me.CharacterAdded, function(char)
		rebuildChars(char)
		freeAll()
		table.clear(active)
		table.clear(shots)
		respawnAt = os.clock() + 1.2
		sweepAt, scanAt, rankAt = 0, 0, 0
		task.delay(1.4, function()
			if not (on and alive) then return end
			local r = root(me)
			sweep(r and r.Position or Vector3.new(0, 15, 0))
			fullScan()
		end)
	end)
	connect(me.CharacterRemoving, function()
		freeAll()
		table.clear(active)
	end)

	-- UI
	local function cycle(label, list, field, after)
		local b = item("TextButton", 32, "", blue)
		local function paint() b.Text = label .. ": " .. list[C[field]] end
		paint()
		press(b, function()
			C[field] = C[field] % #list + 1
			paint()
			if after then after() end
		end)
		return b
	end

	ui.chaosMaster = item("TextButton", 36, "", red)
	setToggle(ui.chaosMaster, "Chaos Engine", on)
	press(ui.chaosMaster, function()
		on = not on
		if on then
			pcall(function() settings().Physics.AllowSleep = false end)
			sweepAt, scanAt, rankAt, respawnAt = 0, 0, 0, os.clock() + 1
			buildShield()
			fullScan()
			local r = root(me)
			sweep(r and r.Position or Vector3.new(0, 15, 0))
			result.Text = "Chaos ON: part ram ke player terdekat"
		else
			scanGen += 1
			freeAll()
			pcall(function() settings().Physics.AllowSleep = true end)
			result.Text = "Chaos OFF"
		end
		setToggle(ui.chaosMaster, "Chaos Engine", on)
	end)

	ui.chaosMode = cycle("Mode", MODES, "mode", function() phase = 0 end)
	ui.chaosAnchor = cycle("Anchor", ANCHORS, "anchor")

	local row, back, forward = stepper()
	ui.chaosTarget = row
	back.Text, forward.Text = "<", ">"
	local function names()
		local l = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= me then table.insert(l, p) end
		end
		table.sort(l, function(a, b) return a.Name:lower() < b.Name:lower() end)
		return l
	end
	local function paintTarget()
		local pick = ANCHORS[C.anchor]
		if pick == "Nearest Player" then
			row.Text = "Target: nearest (auto)"
		elseif pick == "LocalPlayer" then
			row.Text = "Target: me"
		elseif pick == "Cursor Aim" then
			row.Text = "Target: cursor"
		elseif pick == "Random Player" then
			row.Text = "Target: random"
		else
			row.Text = "Target: " .. (C.target ~= "" and C.target or "none")
		end
	end
	local function stepTarget(way)
		local l = names()
		if #l == 0 then return end
		local i = table.find(l, Players:FindFirstChild(C.target)) or 0
		i = ((i - 1 + way) % #l) + 1
		C.target = l[i].Name
		C.anchor = 2
		ui.chaosAnchor.Text = "Anchor: " .. ANCHORS[C.anchor]
		paintTarget()
	end
	press(back, function() stepTarget(-1) end)
	press(forward, function() stepTarget(1) end)
	paintTarget()

	local function num(label, field, low, high, stepBy, unit)
		local r, minus, plus = stepper()
		local function paint() r.Text = label .. ": " .. tostring(C[field]) .. (unit or "") end
		paint()
		press(minus, function() C[field] = math.clamp(C[field] - stepBy, low, high) paint() end)
		press(plus, function() C[field] = math.clamp(C[field] + stepBy, low, high) paint() end)
		return r
	end

	ui.chaosPower = num("Intensity", "intensity", 0.5, 3, 0.1, "x")
	ui.chaosRadius = num("Formation Radius", "radius", 4, 80, 2, " studs")
	ui.chaosSpin = num("Spin Speed", "spin", 1, 30, 1, " rad/s")

	ui.chaosSafe = item("TextButton", 32, "", red)
	setToggle(ui.chaosSafe, "Keep Off Body", C.safe)
	press(ui.chaosSafe, function()
		C.safe = not C.safe
		setToggle(ui.chaosSafe, "Keep Off Body", C.safe)
	end)
	ui.chaosCrushR = num("Ram Radius", "crushR", 2, 20, 1, " studs")
	ui.chaosRam = num("Ram Push", "ram", 0, 400, 10, " st/s")
	ui.chaosSafeR = num("Own Bubble Radius", "safeR", 4, 40, 2, " studs")

	ui.chaosSelfGuard = item("TextButton", 32, "", red)
	setToggle(ui.chaosSelfGuard, "Self Shield (anti fling)", C.selfGuard)
	press(ui.chaosSelfGuard, function()
		C.selfGuard = not C.selfGuard
		if not C.selfGuard then guardLast, guardUntil = nil, 0 end
		setToggle(ui.chaosSelfGuard, "Self Shield (anti fling)", C.selfGuard)
	end)

	ui.chaosFire = item("TextButton", 36, "Fire Salvo At Cursor", blue)
	press(ui.chaosFire, salvo)
	ui.chaosSalvo = num("Parts Per Salvo", "salvo", 1, 100, 5, "")
	ui.chaosSalvoSpeed = num("Salvo Speed", "salvoSpeed", 120, 2000, 40, " st/s")

	ui.chaosBlast = item("TextButton", 36, "Supernova Blast (fling all)", blue)
	press(ui.chaosBlast, blast)
	ui.chaosBlastPower = num("Blast Power", "blast", 100, 3000, 50, "")

	ui.chaosEngine = cycle("Mover", ENGINES, "engine", function()
		freeAll()
		dirty = true
	end)
	ui.chaosGate = cycle("Ownership", GATES, "gate", function() rankAt = 0 end)
	ui.chaosGather = num("Gather Reach", "gatherPad", 4, 120, 4, " studs")
	ui.chaosGatherSpeed = num("Gather Speed", "gatherSpeed", 100, 2000, 50, " st/s")
	ui.chaosParts = num("Max Parts", "maxParts", 25, 1000, 25, "")
	ui.chaosUncapped = item("TextButton", 32, "", red)
	setToggle(ui.chaosUncapped, "Uncapped Parts (1500, lag)", C.uncapped)
	press(ui.chaosUncapped, function()
		C.uncapped = not C.uncapped
		setToggle(ui.chaosUncapped, "Uncapped Parts (1500, lag)", C.uncapped)
	end)
	ui.chaosVel = num("Max Velocity", "maxVel", 100, 5000, 100, " st/s")
	ui.chaosTumble = num("Tumble Spin", "tumble", 0, 100, 5, " rad/s")
	ui.chaosSim = num("Sim Radius", "simR", 500, 10000, 500, " studs")

	ui.chaosAnchors = item("TextButton", 32, "", red)
	setToggle(ui.chaosAnchors, "Pull Anchored Parts", C.breakAnchors)
	press(ui.chaosAnchors, function()
		C.breakAnchors = not C.breakAnchors
		rankAt = 0
		setToggle(ui.chaosAnchors, "Pull Anchored Parts", C.breakAnchors)
	end)
	ui.chaosAnchorLimit = num("Unanchor Max Size", "anchorLimit", 8, 200, 4, " studs")
	ui.chaosGhost = item("TextButton", 32, "", red)
	setToggle(ui.chaosGhost, "Ghost Through Me", C.ghost)
	press(ui.chaosGhost, function()
		C.ghost = not C.ghost
		if not C.ghost then
			for _, rec in pairs(held) do
				if rec.shieldLink and rec.shieldLink.Parent then rec.shieldLink:Destroy() end
				rec.shieldLink, rec.grouped = nil, nil
				for p, old in pairs(rec.parts) do
					if p.Parent and old[6] ~= nil then pcall(function() p.CollisionGroup = old[6] end) end
				end
			end
		end
		setToggle(ui.chaosGhost, "Ghost Through Me", C.ghost)
	end)
	ui.chaosHeavy = item("TextButton", 32, "", red)
	setToggle(ui.chaosHeavy, "Heavy Parts (punch)", C.heavy)
	press(ui.chaosHeavy, function()
		C.heavy = not C.heavy
		for _, rec in pairs(held) do flags(rec) end
		setToggle(ui.chaosHeavy, "Heavy Parts (punch)", C.heavy)
	end)
	ui.chaosMassless = item("TextButton", 32, "", red)
	setToggle(ui.chaosMassless, "Massless Pull", C.massless)
	press(ui.chaosMassless, function()
		C.massless = not C.massless
		for _, rec in pairs(held) do flags(rec) end
		setToggle(ui.chaosMassless, "Massless Pull", C.massless)
	end)
	ui.chaosVoid = item("TextButton", 32, "", red)
	setToggle(ui.chaosVoid, "Void Guard (after respawn)", C.voidGuard)
	press(ui.chaosVoid, function()
		C.voidGuard = not C.voidGuard
		setToggle(ui.chaosVoid, "Void Guard (after respawn)", C.voidGuard)
	end)

	ui.chaosChars = item("TextButton", 32, "", red)
	setToggle(ui.chaosChars, "Ignore Characters", C.ignoreChars)
	press(ui.chaosChars, function()
		C.ignoreChars = not C.ignoreChars
		rankAt = 0
		setToggle(ui.chaosChars, "Ignore Characters", C.ignoreChars)
	end)
	ui.chaosSeats = item("TextButton", 32, "", red)
	setToggle(ui.chaosSeats, "Ignore Seats", C.ignoreSeats)
	press(ui.chaosSeats, function()
		C.ignoreSeats = not C.ignoreSeats
		rankAt = 0
		setToggle(ui.chaosSeats, "Ignore Seats", C.ignoreSeats)
	end)
	ui.chaosSize = num("Max Part Size", "maxSize", 50, 2000, 50, " studs")
	ui.chaosScan = num("Scan Radius", "scanR", 200, 5000, 200, " studs")

	ui.chaosStrip = item("TextButton", 32, "", red)
	setToggle(ui.chaosStrip, "Strip Touch & Query", C.strip)
	press(ui.chaosStrip, function()
		C.strip = not C.strip
		for _, rec in pairs(held) do flags(rec) end
		setToggle(ui.chaosStrip, "Strip Touch & Query", C.strip)
	end)
	ui.chaosEsp = item("TextButton", 32, "", red)
	setToggle(ui.chaosEsp, "Highlight Pulled Parts", C.esp)
	press(ui.chaosEsp, function()
		C.esp = not C.esp
		dirty = true
		setToggle(ui.chaosEsp, "Highlight Pulled Parts", C.esp)
	end)

	ui.chaosRescan = item("TextButton", 32, "Rescan Whole Workspace", blue)
	press(ui.chaosRescan, function()
		fullScan()
		local r = root(me)
		if r then sweep(r.Position) end
		rankAt = 0
		result.Text = "Chaos: scanning every part"
	end)
	ui.chaosDrop = item("TextButton", 32, "Drop All Parts", blue)
	press(ui.chaosDrop, function()
		freeAll()
		result.Text = "Chaos: all parts dropped"
	end)
	ui.chaosPanic = item("TextButton", 36, "PANIC (stop + restore)", red)
	press(ui.chaosPanic, panic)

	local function keyBtn(label, field)
		local b = item("TextButton", 32, "", blue)
		local function paint() b.Text = label .. ": " .. C[field] end
		paint()
		press(b, function()
			local i = table.find(KEYS, C[field]) or 1
			C[field] = KEYS[i % #KEYS + 1]
			paint()
		end)
		return b
	end
	ui.chaosKeyToggle = keyBtn("Toggle Key", "keyToggle")
	ui.chaosKeyBlast = keyBtn("Blast Key", "keyBlast")
	ui.chaosKeyNext = keyBtn("Next Mode Key", "keyNext")

	connect(UIS.InputBegan, function(i, used)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			aimPos = Vector2.new(i.Position.X, i.Position.Y)
			if not used and i.UserInputType == Enum.UserInputType.MouseButton1 and on
				and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
				salvo()
			end
			return
		end
		if used or UIS:GetFocusedTextBox() or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local k = i.KeyCode.Name
		if k == C.keyToggle and C.keyToggle ~= "None" then
			ui.handlers[ui.chaosMaster]()
		elseif k == C.keyBlast and C.keyBlast ~= "None" and on then
			blast()
		elseif k == C.keyNext and C.keyNext ~= "None" then
			ui.handlers[ui.chaosMode]()
		end
	end)
	connect(UIS.InputChanged, function(i, used)
		if not used and i.UserInputType == Enum.UserInputType.MouseMovement then
			aimPos = Vector2.new(i.Position.X, i.Position.Y)
		end
	end)

	local function value(field)
		return {
			get = function() return C[field] end,
			set = function(v)
				if type(v) == type(C[field]) then C[field] = v end
			end,
		}
	end
	for _, field in ipairs({"mode", "anchor", "engine", "gate", "target", "intensity", "radius", "spin",
		"salvo", "salvoSpeed", "safe", "safeR", "crushR", "ram", "maxParts", "uncapped", "maxVel", "tumble",
		"simR", "maxSize", "scanR", "ignoreChars", "ignoreSeats", "ghost", "strip", "esp", "blast",
		"gatherPad", "gatherSpeed", "breakAnchors", "anchorLimit", "massless", "heavy", "voidGuard",
		"selfGuard", "keyToggle", "keyBlast", "keyNext"}) do
		hub.values["chaos_" .. field] = value(field)
	end
	hub.values.chaosOn = {
		get = function() return on end,
		set = function(v)
			if type(v) == "boolean" and v ~= on then ui.handlers[ui.chaosMaster]() end
		end,
	}

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		on = false
		scanGen += 1
		guardLast, guardUntil, lastAnchor = nil, 0, nil
		for _, c in ipairs(charConns) do c:Disconnect() end
		freeAll()
		clearBody()
		if shieldPart then shieldPart:Destroy() end
		pcall(function() settings.Physics.AllowSleep = true end)
		pcall(function() settings().Physics.AllowSleep = true end)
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
		"Setup sekali sahaja:\n1. Simpan AntiLagHub.lua (atau .txt) dalam Delta/Workspace\n2. Tekan Copy Auto Execute Code\n3. Paste sebagai fail dalam Delta/Autoexecute", dark)
	ui.setupNote.TextSize = 11
	make("UIPadding", ui.setupNote, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})
	ui.setupNote.TextColor3 = muted
	ui.setupNote.TextXAlignment = Enum.TextXAlignment.Left
	ui.stoppable = switch("Stoppable Scripts", function() return prefs.stoppable end, function(v)
		prefs.stoppable = v
		savePrefs()
		result.Text = v and "Applies to scripts you start next" or "Scripts run normally (rejoin to stop)"
	end)
end)

-- Menu: title bar, sidebar with search, and collapsible cards
feature("Menu", function()
	local CARD = Color3.fromRGB(20, 23, 35)
	local FIELD = Color3.fromRGB(27, 30, 44)
	local CYAN = Color3.fromRGB(56, 189, 248)
	local TOP = 52

	-- one card per section: {object, search words, height, sub = true, hint = "short description"}
	local sections = {
		{tab = "Chaos", title = "🌀  Chaos Engine", items = {
			{ui.chaosMaster, "chaos engine vacuum pull tarik part physics on off", hint = "Throw every loose part at the nearest player"},
			{ui.chaosMode, "chaos mode formation shape ball vortex tornado", 32, sub = true,
				hint = "14 formations, tap to cycle"},
			{ui.chaosAnchor, "chaos anchor follow target tempat player lain", 32, sub = true},
			{ui.chaosTarget, "chaos target player follow pilih pemain", 32, sub = true},
			{ui.chaosPower, "chaos intensity power strength kuat", 32, sub = true},
			{ui.chaosRadius, "chaos radius size besar formasi", 32, sub = true},
			{ui.chaosSpin, "chaos spin speed pusing laju", 32, sub = true},
			{ui.chaosSafe, "chaos safe bubble keep off body selamat bubble", hint = "Keep parts from clipping into the body"},
			{ui.chaosCrushR, "chaos ram radius crush rapat", 32, sub = true},
			{ui.chaosRam, "chaos ram push pressure kuat", 32, sub = true},
			{ui.chaosSafeR, "chaos own bubble radius selamat", 32, sub = true},
			{ui.chaosSelfGuard, "chaos self shield anti fling sendiri protect selamat", hint = "Part tak boleh fling kau, orang lain tetap kena"},
			{ui.chaosPanic, "chaos panic stop restore drop all berhenti", hint = "Stop and give everything back"},
		}},
		{tab = "Chaos", title = "💥  Salvo & Blast", items = {
			{ui.chaosFire, "chaos fire salvo shoot cursor tembak", hint = "Hurl the nearest parts at your cursor"},
			{ui.chaosSalvo, "chaos salvo parts count tembakan", 32, sub = true},
			{ui.chaosSalvoSpeed, "chaos salvo speed laju tembak", 32, sub = true},
			{ui.chaosBlast, "chaos supernova blast fling all letup", hint = "Explode the formation outward"},
			{ui.chaosBlastPower, "chaos blast power letup kuat", 32, sub = true},
		}},
		{tab = "Chaos", title = "⚙️  Chaos Engine", items = {
			{ui.chaosEngine, "chaos mover engine alignposition bodyposition velocity enjin", hint = "How parts are driven"},
			{ui.chaosGate, "chaos ownership gate network owner claim", 32, sub = true},
			{ui.chaosGather, "chaos gather reach distance tarik dekat", 32, sub = true},
			{ui.chaosGatherSpeed, "chaos gather speed tarik laju", 32, sub = true},
			{ui.chaosParts, "chaos max parts limit had", 32, sub = true},
			{ui.chaosUncapped, "chaos uncapped parts 1500 lag", 32, sub = true},
			{ui.chaosVel, "chaos max velocity speed laju", 32, sub = true},
			{ui.chaosTumble, "chaos tumble spin pusing", 32, sub = true},
			{ui.chaosSim, "chaos sim radius simulation radius", 32, sub = true},
		}},
		{tab = "Chaos", title = "🧲  Chaos Filter", items = {
			{ui.chaosAnchors, "chaos break anchors unanchor map parts peta", hint = "Unanchor map parts so they fly to the target"},
			{ui.chaosAnchorLimit, "chaos unanchor max size had unanchor", 32, sub = true},
			{ui.chaosGhost, "chaos ghost through me bypass noclip tembus sendiri", hint = "Parts pass through YOU only, other players still get hit"},
			{ui.chaosHeavy, "chaos heavy parts berat punch density", 32, sub = true},
			{ui.chaosMassless, "chaos massless pull ringan", 32, sub = true},
			{ui.chaosVoid, "chaos void guard respawn jatuh mati", 32, sub = true},
			{ui.chaosChars, "chaos ignore characters avatar", hint = "Skip avatars and accessories"},
			{ui.chaosSeats, "chaos ignore seats vehicleseat", 32, sub = true},
			{ui.chaosSize, "chaos max part size besar", 32, sub = true},
			{ui.chaosScan, "chaos scan radius carian", 32, sub = true},
			{ui.chaosStrip, "chaos strip touch query", 32, sub = true},
			{ui.chaosEsp, "chaos highlight esp box pulled", 32, sub = true},
			{ui.chaosRescan, "chaos rescan workspace imbasan semula", hint = "Re-collect every loose part"},
			{ui.chaosDrop, "chaos drop all parts lepas", hint = "Release everything, keep it running"},
		}},
		{tab = "Chaos", title = "⌨️  Chaos Keys", items = {
			{ui.chaosKeyToggle, "chaos hotkey toggle key papan kekunci", 32},
			{ui.chaosKeyBlast, "chaos hotkey blast key papan kekunci", 32},
			{ui.chaosKeyNext, "chaos hotkey next mode key papan kekunci", 32},
		}},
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
		{tab = "Movement", title = "🏃  Movement", items = {
			{ui.fly, "flight mode fly terbang admin escape", hint = "Fly where you look, land softly"},
			{ui.flyRow, "flight fly speed laju kelajuan terbang taip", 32, sub = true},
			{ui.speed, "movement speed changer walk run fast laju kelajuan", hint = "Choose your own walk speed"},
			{ui.speedRow, "movement speed changer walk type laju kelajuan taip", 32, sub = true},
			{ui.wasd, "keyboard controls wasd movement button minecraft", hint = "Joystick that sends W A S D keys"},
			{ui.floatKeys, "floating keys keyboard button pc laptop butang terapung kekunci", hint = "Round keys: tap, hold or drag"},
			{ui.keyPicker, "floating keys keyboard choose select pilih key kekunci", 32, sub = true},
			{ui.antiFling, "anti fling shield launch protect hacker safety", hint = "Stop players from flinging you"},
			{ui.partShield, "debris shield anti part fling unanchored protect safety", hint = "Flying parts pass through you"},
			{ui.antiFall, "anti fall damage jatuh selamat protect safety", hint = "Slow down before you hit the ground"},
			{ui.fakeLag, "lag simulator fake lag freeze stutter troll", hint = "Freeze, then jump ahead"},
			{ui.lagLevel, "lag simulator intensity level", 32, sub = true},
		}},
		{tab = "Movement", title = "🪑  Head Ride", items = {
			{ui.targetRow, "head ride sit seat player target pilih pemain", 32},
			{ui.headsit, "head ride sit seat headsit duduk kepala player", hint = "Sit on a player, jump to get off"},
		}},
		{tab = "Fun", title = "🎭  Avatar & Fun", items = {
			{ui.stream, "streamer streaming mode name hide outfit clothes avatar", hint = "Hide names and change your outfit"},
			{ui.outfit, "shuffle outfit streaming clothes avatar", 32, sub = true},
			{ui.emote, "emotes dance wave animation fe avatar", hint = "Play Roblox and avatar emotes"},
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
		{tab = "Settings", title = "🧍  Character Recovery", items = {
			{ui.antiStuck, "settings auto anti stuck unstuck character freeze cannot move", hint = "Free your character when stuck"},
			{ui.unstuck, "settings force unstuck now free character", hint = "Tap twice to go to a safe spot"},
		}},
		{tab = "Settings", title = "💾  Config & Auto Execute", items = {
			{ui.remember, "settings auto save remember config", hint = "Turn features back on next time"},
			{ui.autoload, "settings auto execute load autoload delta start", hint = "Start the hub when you join"},
			{ui.copyLoader, "settings copy auto execute load code autoexecute", hint = "Save it in Delta/Autoexecute"},
			{ui.setupNote, "settings auto execute load setup", 76},
		}},
		{tab = "Settings", title = "🧩  Script Options", items = {
			{ui.stoppable, "settings stoppable game scripts library turn off stop", hint = "Lets you switch library scripts off"},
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
	header.Size = UDim2.new(1, -118, 0, 48)
	local logo = make("Frame", header, {Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = Color3.new(1, 1, 1)})
	local shine = Instance.new("UIGradient", logo)
	shine.Color, shine.Rotation = ColorSequence.new(accent, CYAN), 45
	text(logo, {Size = UDim2.fromScale(1, 1), Text = "⚡", TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Center})
	text(header, {Position = UDim2.fromOffset(50, 8), Size = UDim2.fromOffset(98, 18),
		Text = "AntiLag Hub", TextSize = 14})
	local version = text(header, {Position = UDim2.fromOffset(152, 9), Size = UDim2.fromOffset(36, 16),
		Text = "v8.0", TextSize = 10, BackgroundTransparency = 0, BackgroundColor3 = accent,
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
	press(windowButton("–", -108, blue), function()
		windowOpen = false
		window.Visible = false
	end)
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
		height = hint and 44 or height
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
		end
		text(obj, {Position = UDim2.fromOffset(switch and 12 or 0, switch and 23 or 16),
			Size = UDim2.new(1, switch and -62 or -20, 0, 14), Text = hint, TextSize = 10,
			Font = Enum.Font.Gotham, TextColor3 = muted})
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
		if ui.gamePage then ui.gamePage.Position, ui.gamePage.Size = panel.Position, panel.Size end
		result.Position = UDim2.new(0, left, 1, -28)
		result.Size = UDim2.new(1, -(left + 8), 0, 24)
	end

	local selected = "All"
	local chipButtons = {}
	local names = {
		{"All", "🏠", "Home"}, {"Chaos", "🌀", "Chaos"}, {"Game", "🎮", "Scripts"}, {"FPS", "🚀", "Boost"},
		{"Auto", "💤", "Auto"},
		{"Visual", "👁", "Visuals"}, {"Movement", "🏃", "Movement"}, {"Fun", "🎭", "Avatar"},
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
				obj.Visible = match and not closed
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
			local active = name == selected and (#query == 0 or selected == "Game")
			chip.BackgroundTransparency = active and 0 or 1
			chip.TextColor3 = active and white or muted
			chip.Mark.Visible = active
		end
		panel.CanvasPosition = Vector2.new()

		local games = selected == "Game" and ui.gamePage ~= nil
		panel.Visible = not games
		if ui.gamePage then
			ui.gamePage.Visible = games
			if games then hub.showGames(box.Text) end
		end
	end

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
		partShield = ui.partShield, antiFall = ui.antiFall,
		fakeLag = ui.fakeLag, antiStuck = ui.antiStuck, wasd = ui.wasd, stream = ui.stream, afk = afkBtn,
		speed = ui.speed, floatKeys = ui.floatKeys, chaos = ui.chaosMaster,
	}
	-- AFK goes last: it blacks out the screen
	local ORDER = {"antiStuck", "bar", "bright", "auto", "over", "guard", "xray", "minimap", "monster",
		"antiFling", "partShield", "antiFall", "fakeLag", "wasd", "floatKeys", "speed", "stream", "chaos", "afk"}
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
	hub.saveNow = saveNow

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
			if target and key ~= "scripts" then pcall(target.set, value) end
		end
		for _, key in ipairs(ORDER) do
			local button = toggles[key]
			if alive and button and type(d[key]) == "boolean"
				and (button:GetAttribute("On") == true) ~= d[key] then
				task.spawn(ui.handlers[button])
			end
		end
		if alive and hub.values.scripts and type(values.scripts) == "table" then
			hub.values.scripts.set(values.scripts)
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
