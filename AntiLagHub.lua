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

-- Emote Browser: every Roblox emote as image cards, saved list and settings
feature("Emote", function()
	local AvatarEditorService = game:GetService("AvatarEditorService")
	local HttpService = game:GetService("HttpService")
	local LocalPlayer = me
	local FILE = "AntiLagHub_emotes.json"
	local CARD_BG = Color3.fromRGB(36, 41, 60)
	local FALLBACK_ID = 115314801778772
	local PER_PAGE = 12

	local cfg = {stopOnMove = true, looped = true, highPriority = true, stopOthers = true, sounds = true,
		fadeIn = 0.1, fadeOut = 0.1, weight = 1, speed = 1, timePos = 0}
	local current, lastPos = nil, nil
	local cache, saved = {}, {}
	local catalog = {query = "", page = 1, pages = nil, sort = 1}
	local savedView = {query = "", fav = false, sort = 1, page = 1}

	local SORTS = {
		{Enum.CatalogSortType.Relevance, "Relevance"},
		{Enum.CatalogSortType.PriceHighToLow, "Price high to low"},
		{Enum.CatalogSortType.PriceLowToHigh, "Price low to high"},
		{Enum.CatalogSortType.MostFavorited, "Most favorited"},
		{Enum.CatalogSortType.RecentlyCreated, "Newest"},
		{Enum.CatalogSortType.Bestselling, "Bestselling"},
	}
	local SAVED_SORTS = {"Newest", "Oldest", "A to Z", "Z to A"}

	local function humanoid()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then return hum end
		return nil
	end
	local function isR6()
		local hum = humanoid()
		return hum ~= nil and hum.RigType == Enum.HumanoidRigType.R6
	end
	local function tap(button, fn)
		button.Activated:Connect(function()
			beep()
			fn()
		end)
	end

	-- turn an emote asset id into the real animation id (cached)
	local function resolveId(id)
		local n = tonumber(id)
		if not n then return nil end
		if cache[n] then return cache[n] end
		local found
		pcall(function()
			local desc = Instance.new("HumanoidDescription")
			desc.WalkAnimation, desc.RunAnimation, desc.JumpAnimation = n, n, n
			desc.FallAnimation, desc.ClimbAnimation, desc.SwimAnimation = n, n, n
			local model = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
			local animate = model and model:FindFirstChild("Animate")
			if animate then
				for _, folder in ipairs(animate:GetChildren()) do
					if folder:IsA("Folder") and folder.Name:lower() ~= "idle" then
						for _, child in ipairs(folder:GetChildren()) do
							if child:IsA("Animation") and child.AnimationId ~= "" then
								found = tonumber(child.AnimationId:match("%d+"))
								if found then break end
							end
						end
					end
					if found then break end
				end
			end
			if model then model:Destroy() end
		end)
		if not found then
			pcall(function()
				local objs = game:GetObjects("rbxassetid://" .. tostring(n))
				local function walk(inst)
					if found then return end
					if inst:IsA("Animation") and inst.AnimationId ~= "" then
						found = tonumber(inst.AnimationId:match("%d+"))
						return
					end
					for _, child in ipairs(inst:GetChildren()) do walk(child) end
				end
				if objs and objs[1] then walk(objs[1]) end
			end)
		end
		if found then cache[n] = found end
		return found
	end

	local function stopEmote()
		if current then
			pcall(function() current:Stop(cfg.fadeOut) end)
			current = nil
		end
	end

	local function playEmote(assetId, name)
		local hum = humanoid()
		if not hum then result.Text = "Emote: character not ready" return end
		local animation = resolveId(assetId)
		if not animation then result.Text = "Emote: cannot read this animation" return end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then return end
		stopEmote()
		local asset = Instance.new("Animation")
		asset.AnimationId = "rbxassetid://" .. tostring(animation)
		local track = hum:LoadAnimation(asset)
		local priority = cfg.highPriority and Enum.AnimationPriority.Action4 or Enum.AnimationPriority.Action
		track.Priority = priority
		if cfg.stopOthers then
			for _, other in ipairs(animator:GetPlayingAnimationTracks()) do
				if other.Priority ~= priority then pcall(function() other:Stop() end) end
			end
		end
		track:Play(cfg.fadeIn, cfg.weight <= 0 and 0.001 or cfg.weight, cfg.speed)
		track.Looped = cfg.looped
		if track.Length > 0 then
			track.TimePosition = math.clamp(cfg.timePos, 0, 1) * track.Length
		end
		current = track
		lastPos = nil
		ui.emoteStatus.Text = "Now playing: " .. (name or "emote")
	end

	-- saved list (own file, shared across games)
	local function writeSaved()
		pcall(function()
			if writefile then writefile(FILE, HttpService:JSONEncode(saved)) end
		end)
	end
	pcall(function()
		if isfile and isfile(FILE) then
			local data = HttpService:JSONDecode(readfile(FILE))
			if type(data) == "table" then
				for _, entry in ipairs(data) do
					if type(entry) == "table" and entry.assetId then
						table.insert(saved, {
							assetId = entry.assetId,
							name = tostring(entry.name or "Emote"),
							fav = entry.fav == true,
							at = tonumber(entry.at) or 0,
						})
					end
				end
			end
		end
	end)

	local renderSaved -- declared early: addSaved and the cards call it
	local function addSaved(assetId, name)
		for _, entry in ipairs(saved) do
			if tostring(entry.assetId) == tostring(assetId) then
				ui.emoteStatus.Text = "Already in your saved list"
				return
			end
		end
		table.insert(saved, {assetId = assetId, name = name or "Emote", fav = false, at = os.time()})
		writeSaved()
		ui.emoteStatus.Text = "Saved: " .. (name or assetId)
		if ui.emote and ui.emote:GetAttribute("On") then renderSaved() end
	end

	-- horizontal card strips
	local function frame(height)
		order += 1
		return make("Frame", panel, {
			Size = UDim2.new(1, -14, 0, height), BackgroundColor3 = dark, LayoutOrder = order,
		})
	end
	local function strip(height)
		local holder = frame(height)
		local back = make("TextButton", holder, {
			Size = UDim2.new(0, 24, 1, 0), Text = "‹", TextSize = 20, TextColor3 = white,
			BackgroundColor3 = blue,
		})
		local fwd = make("TextButton", holder, {
			Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(1, -24, 0, 0), Text = "›",
			TextSize = 20, TextColor3 = white, BackgroundColor3 = blue,
		})
		local scroller = make("ScrollingFrame", holder, {
			Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -56, 1, 0),
			BackgroundTransparency = 1, CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 3,
			ScrollBarImageColor3 = accent, ScrollingEnabled = true,
		})
		make("UIListLayout", scroller, {Padding = UDim.new(0, 6),
			FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder})
		make("UIPadding", scroller, {PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4)})
		local function slide(direction)
			local max = math.max(0, scroller.AbsoluteCanvasSize.X - scroller.AbsoluteWindowSize.X)
			scroller.CanvasPosition = Vector2.new(
				math.clamp(scroller.CanvasPosition.X + direction * 200, 0, max), 0)
		end
		tap(back, function() slide(-1) end)
		tap(fwd, function() slide(1) end)
		return scroller
	end
	local function clearStrip(scroller)
		for _, child in ipairs(scroller:GetChildren()) do
			if child:IsA("Frame") then child:Destroy() end
		end
		scroller:SetAttribute("n", 0)
		scroller.CanvasPosition = Vector2.zero
	end

	local function addCard(scroller, data, kind)
		local n = (scroller:GetAttribute("n") or 0) + 1
		scroller:SetAttribute("n", n)
		local card = make("Frame", scroller, {
			Size = UDim2.fromOffset(100, 124), BackgroundColor3 = CARD_BG, LayoutOrder = n,
		})
		outline(card)

		local thumb = make("ImageButton", card, {
			Size = UDim2.new(1, -8, 0, 68), Position = UDim2.fromOffset(4, 4),
			BackgroundColor3 = dark, BackgroundTransparency = 0.25, AutoButtonColor = false,
			Image = "rbxthumb://type=Asset&id=" .. tostring(data.assetId) .. "&w=150&h=150",
			ScaleType = Enum.ScaleType.Fit,
		})
		tap(thumb, function() playEmote(data.assetId, data.name) end)

		local price = tonumber(data.price) or 0
		if price > 0 then
			local badge = make("TextLabel", card, {
				Size = UDim2.fromOffset(36, 14), Position = UDim2.fromOffset(8, 52),
				BackgroundColor3 = dark, BackgroundTransparency = 0.15, Text = "R$" .. price,
				TextSize = 9, TextColor3 = white, Font = Enum.Font.GothamBold, ZIndex = 3,
			})
			badge:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		end

		local name = make("TextLabel", card, {
			Size = UDim2.new(1, -8, 0, 24), Position = UDim2.fromOffset(4, 74),
			BackgroundTransparency = 1, Text = tostring(data.name or "Emote"), TextSize = 10,
			TextColor3 = white, Font = Enum.Font.GothamMedium, TextWrapped = true,
			TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		if kind == "saved" then
			local play = make("TextButton", card, {
				Size = UDim2.fromOffset(50, 20), Position = UDim2.fromOffset(4, 100),
				BackgroundColor3 = accent, Text = "Play", TextSize = 10, TextColor3 = white,
				Font = Enum.Font.GothamBold,
			})
			tap(play, function() playEmote(data.assetId, data.name) end)
			local fav = make("TextButton", card, {
				Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(57, 100),
				BackgroundColor3 = blue, Text = data.fav and "★" or "☆", TextSize = 12,
				TextColor3 = data.fav and Color3.fromRGB(255, 204, 77) or muted,
				Font = Enum.Font.GothamBold,
			})
			tap(fav, function()
				data.fav = not data.fav
				writeSaved()
				renderSaved()
			end)
			local remove = make("TextButton", card, {
				Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(79, 100),
				BackgroundColor3 = red, Text = "✕", TextSize = 11, TextColor3 = white,
				Font = Enum.Font.GothamBold,
			})
			tap(remove, function()
				local at = table.find(saved, data)
				if at then table.remove(saved, at) end
				writeSaved()
				renderSaved()
			end)
			return
		end

		local play = make("TextButton", card, {
			Size = UDim2.new(1, -8, 0, 20), Position = UDim2.fromOffset(4, 100),
			BackgroundColor3 = accent, Text = "Play", TextSize = 10, TextColor3 = white,
			Font = Enum.Font.GothamBold,
		})
		tap(play, function() playEmote(data.assetId, data.name) end)
		local save = make("TextButton", card, {
			Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -26, 0, 8),
			BackgroundColor3 = dark, BackgroundTransparency = 0.15, Text = "＋", TextSize = 13,
			TextColor3 = white, Font = Enum.Font.GothamBold, ZIndex = 4,
		})
		tap(save, function() addSaved(data.assetId, data.name) end)
	end

	local function renderCatalog()
		clearStrip(ui.emoteStrip)
		if isR6() then
			addCard(ui.emoteStrip, {assetId = FALLBACK_ID, name = "Dance If You're The Best", price = 0}, "catalog")
			ui.emotePage.Text = "R6 avatar: one emote only"
			ui.emoteStatus.Text = "R6 rig detected"
			return
		end
		local pages = catalog.pages
		if not pages then return end
		local ok, items = pcall(function() return pages:GetCurrentPage() end)
		if not ok or type(items) ~= "table" then
			ui.emoteStatus.Text = "Catalog: page failed to load"
			return
		end
		if #items == 0 then
			ui.emoteStatus.Text = "Catalog: no emotes found"
			return
		end
		for _, entry in ipairs(items) do
			addCard(ui.emoteStrip, {
				assetId = entry.AssetId or entry.Id,
				name = entry.Name,
				price = entry.Price,
			}, "catalog")
		end
		ui.emoteStatus.Text = ("Catalog: %d emotes"):format(#items)
		ui.emotePage.Text = "Page " .. catalog.page
	end

	local function fetchCatalog()
		catalog.pages = nil
		catalog.page = 1
		if isR6() then renderCatalog() return end
		local params = CatalogSearchParams.new()
		params.SearchKeyword = catalog.query
		params.CategoryFilter = Enum.CatalogCategoryFilter.None
		params.SalesTypeFilter = Enum.SalesTypeFilter.All
		params.AssetTypes = {Enum.AvatarAssetType.EmoteAnimation}
		params.IncludeOffSale = true
		params.SortType = SORTS[catalog.sort][1]
		params.Limit = 10
		local ok, pages = pcall(function() return AvatarEditorService:SearchCatalog(params) end)
		if not ok or not pages then
			ui.emoteStatus.Text = "Catalog unavailable right now"
			clearStrip(ui.emoteStrip)
			return
		end
		catalog.pages = pages
		renderCatalog()
	end

	local function changePage(direction)
		if isR6() or not catalog.pages then return end
		local pages = catalog.pages
		if direction > 0 then
			if pcall(function() pages:AdvanceToNextPageAsync() end) then
				catalog.page += 1
				renderCatalog()
				return
			end
		elseif catalog.page > 1 then
			if pcall(function() pages:AdvanceToPreviousPageAsync() end) then
				catalog.page -= 1
				renderCatalog()
				return
			end
		end
		fetchCatalog()
	end

	renderSaved = function()
		clearStrip(ui.emoteSavedStrip)
		local list, query = {}, savedView.query
		for _, entry in ipairs(saved) do
			local match = query == "" or (entry.name or ""):lower():find(query, 1, true) ~= nil
			if savedView.fav and not entry.fav then match = false end
			if match then table.insert(list, entry) end
		end
		table.sort(list, function(a, b)
			if a.fav ~= b.fav then return a.fav end
			if savedView.sort == 1 then return (a.at or 0) > (b.at or 0) end
			if savedView.sort == 2 then return (a.at or 0) < (b.at or 0) end
			if savedView.sort == 3 then return (a.name or ""):lower() < (b.name or ""):lower() end
			return (a.name or ""):lower() > (b.name or ""):lower()
		end)
		local maxPage = math.max(1, math.ceil(#list / PER_PAGE))
		if savedView.page > maxPage then savedView.page = maxPage end
		local first = (savedView.page - 1) * PER_PAGE + 1
		for i = first, math.min(first + PER_PAGE - 1, #list) do
			addCard(ui.emoteSavedStrip, list[i], "saved")
		end
		ui.emoteSavedPage.Text = ("%d / %d"):format(savedView.page, maxPage)
		ui.emoteStatus.Text = #list == 0 and "Saved list is empty"
			or ("Saved emotes: %d"):format(#list)
	end

	-- quick emotes: Roblox defaults + your equipped emotes
	local DEFAULTS = {
		{"Wave", "wave", 507770239, 128777973},
		{"Point", "point", 507770453, 128853357},
		{"Cheer", "cheer", 507770677, 129423030},
		{"Laugh", "laugh", 507770818, 129423131},
		{"Dance 1", "dance", 507771019, 182435998, true},
		{"Dance 2", "dance2", 507776043, 182436842, true},
		{"Dance 3", "dance3", 507777268, 182436935, true},
	}
	local function playDefault(entry)
		local hum = humanoid()
		if not hum then return end
		stopEmote()
		local rig = hum.RigType == Enum.HumanoidRigType.R6
		local id = "rbxassetid://" .. tostring(rig and entry[4] or entry[3])
		local animate = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Animate")
		local folder = animate and animate:FindFirstChild(entry[2])
		local own = folder and folder:FindFirstChildOfClass("Animation")
		if own then id = own.AnimationId end
		local asset = Instance.new("Animation")
		asset.AnimationId = id
		local track = hum:LoadAnimation(asset)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = entry[5] == true
		track:Play(0.15)
		current = track
		lastPos = nil
		ui.emoteStatus.Text = "Now playing: " .. entry[1]
	end
	local function playEquipped(emoteName)
		local hum = humanoid()
		if not hum then return end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then return end
		stopEmote()
		local got
		local watch = animator.AnimationPlayed:Connect(function(track) got = track end)
		local ok, done = pcall(function() return hum:PlayEmote(emoteName) end)
		task.wait()
		watch:Disconnect()
		if ok and done and got then
			current = got
			lastPos = nil
			ui.emoteStatus.Text = "Now playing: " .. emoteName
		else
			result.Text = "Cannot play that emote, stand still first"
		end
	end
	local function equippedNames()
		local hum = humanoid()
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

	-- UI rows
	local function boxRow(placeholder, buttonText, onSearch, onButton)
		local row = frame(34)
		local box = make("TextBox", row, {
			Size = UDim2.new(1, -96, 1, 0), BackgroundColor3 = blue, Text = "",
			PlaceholderText = placeholder, PlaceholderColor3 = muted, ClearTextOnFocus = false,
			TextColor3 = white, TextSize = 12, Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		outline(box)
		make("UIPadding", box, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})
		local search = make("TextButton", row, {
			Size = UDim2.fromOffset(54, 34), Position = UDim2.new(1, -88, 0, 0),
			BackgroundColor3 = accent, Text = "Search", TextSize = 11, TextColor3 = white,
			Font = Enum.Font.GothamBold,
		})
		local extraBtn = make("TextButton", row, {
			Size = UDim2.fromOffset(30, 34), Position = UDim2.new(1, -30, 0, 0),
			BackgroundColor3 = blue, Text = buttonText, TextSize = 11, TextColor3 = white,
			Font = Enum.Font.GothamBold,
		})
		tap(search, function() onSearch(box.Text) end)
		tap(extraBtn, function() onButton() end)
		return box, extraBtn
	end

	local function pageRow()
		local row = frame(30)
		local back = make("TextButton", row, {
			Size = UDim2.fromOffset(70, 30), BackgroundColor3 = blue, Text = "‹ Prev",
			TextSize = 11, TextColor3 = white, Font = Enum.Font.GothamBold,
		})
		local label = make("TextLabel", row, {
			Position = UDim2.fromOffset(74, 0), Size = UDim2.new(1, -148, 1, 0),
			BackgroundTransparency = 1, Text = "Page 1", TextSize = 11, TextColor3 = muted,
			Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center,
		})
		local fwd = make("TextButton", row, {
			Size = UDim2.fromOffset(70, 30), Position = UDim2.new(1, -70, 0, 0),
			BackgroundColor3 = blue, Text = "Next ›", TextSize = 11, TextColor3 = white,
			Font = Enum.Font.GothamBold,
		})
		return back, fwd, label
	end

	ui.emote = item("TextButton", 44, "", red)
	setToggle(ui.emote, "Emote Browser", false)

	ui.emoteStatus = item("TextLabel", 34, "Browser is off", Color3.fromRGB(27, 30, 44))
	ui.emoteStatus.TextSize = 11
	ui.emoteStatus.TextColor3 = muted
	ui.emoteStatus.TextXAlignment = Enum.TextXAlignment.Left
	make("UIPadding", ui.emoteStatus, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})

	local searchBox, sortBtn = boxRow("Search Roblox emotes", "⇅", function(text)
		catalog.query = text or ""
		fetchCatalog()
	end, function()
		catalog.sort = catalog.sort % #SORTS + 1
		sortBtn.Text = "⇅"
		ui.emoteStatus.Text = "Sort: " .. SORTS[catalog.sort][2]
		fetchCatalog()
	end)
	ui.emoteSearch = searchBox.Parent

	ui.emoteStrip = strip(134)
	ui.emoteStripRow = ui.emoteStrip.Parent -- holder: arrows + cards
	local catBack, catNext, catLabel = pageRow()
	ui.emotePageRow = catBack.Parent
	ui.emotePage = catLabel
	tap(catBack, function() changePage(-1) end)
	tap(catNext, function() changePage(1) end)

	local savedBox, favBtn = boxRow("Search saved emotes", "★", function(text)
		savedView.query = (text or ""):lower()
		savedView.page = 1
		renderSaved()
	end, function()
		savedView.fav = not savedView.fav
		savedView.page = 1
		favBtn.Text = savedView.fav and "★" or "☆"
		favBtn.BackgroundColor3 = savedView.fav and Color3.fromRGB(255, 204, 77) or blue
		renderSaved()
	end)
	ui.emoteSavedSearch = savedBox.Parent

	ui.emoteSavedStrip = strip(134)
	ui.emoteSavedStripRow = ui.emoteSavedStrip.Parent
	local savedBack, savedNext, savedLabel = pageRow()
	ui.emoteSavedPageRow = savedBack.Parent
	ui.emoteSavedPage = savedLabel
	tap(savedBack, function()
		if savedView.page > 1 then
			savedView.page -= 1
			renderSaved()
		end
	end)
	tap(savedNext, function()
		savedView.page += 1
		renderSaved()
	end)

	-- add your own animation id
	local addRow = frame(34)
	local addBox = make("TextBox", addRow, {
		Size = UDim2.new(1, -60, 1, 0), BackgroundColor3 = blue, Text = "",
		PlaceholderText = "Animation or asset ID", PlaceholderColor3 = muted,
		ClearTextOnFocus = false, TextColor3 = white, TextSize = 12, Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	outline(addBox)
	make("UIPadding", addBox, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})
	local addBtn = make("TextButton", addRow, {
		Size = UDim2.fromOffset(54, 34), Position = UDim2.new(1, -54, 0, 0),
		BackgroundColor3 = accent, Text = "Add", TextSize = 11, TextColor3 = white,
		Font = Enum.Font.GothamBold,
	})
	tap(addBtn, function()
		local id = tonumber(addBox.Text)
		if not id then
			ui.emoteStatus.Text = "Invalid ID"
			return
		end
		addSaved(id, "Custom: " .. tostring(id))
		addBox.Text = ""
	end)
	ui.emoteAdd = addRow

	ui.emoteNote = item("TextLabel", 56,
		"Tap a card to play it, ＋ saves it. Emote images come from the Roblox catalog. R6 avatars can only use the one default emote.",
		Color3.fromRGB(27, 30, 44))
	ui.emoteNote.TextSize = 11
	ui.emoteNote.TextColor3 = muted
	ui.emoteNote.TextXAlignment = Enum.TextXAlignment.Left
	make("UIPadding", ui.emoteNote, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})

	-- quick emote chips
	local quick = frame(40)
	quick.AutomaticSize = Enum.AutomaticSize.Y
	local quickList = make("UIListLayout", quick, {Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder})
	local chipOrder = 0
	local function chip(label, fn)
		chipOrder += 1
		local b = make("TextButton", quick, {
			Size = UDim2.new(1, -8, 0, 26), Position = UDim2.fromOffset(4, 0), LayoutOrder = chipOrder,
			BackgroundColor3 = blue, Text = label, TextSize = 11, TextColor3 = white,
			Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
		})
		make("UIPadding", b, {PaddingLeft = UDim.new(0, 8)})
		tap(b, fn)
	end
	for _, entry in ipairs(DEFAULTS) do
		chip(entry[1], function() playDefault(entry) end)
	end
	for _, name in ipairs(equippedNames()) do
		chip("Equipped: " .. name, function() playEquipped(name) end)
	end
	ui.emoteQuick = quick

	-- settings rows
	local function toggleRow(label, key)
		local b = item("TextButton", 32, "", red)
		setToggle(b, label, cfg[key])
		press(b, function()
			cfg[key] = not cfg[key]
			setToggle(b, label, cfg[key])
		end)
		return b
	end
	local function floatRow(label, key, low, high, step)
		local row, down, up = stepper()
		local box = make("TextBox", row, {
			Position = UDim2.fromOffset(34, 3), Size = UDim2.new(1, -68, 1, -6), Text = "",
			ClearTextOnFocus = true, TextColor3 = white, TextSize = 13,
			Font = Enum.Font.GothamBold, BackgroundColor3 = blue,
		})
		outline(box)
		local function paint() box.Text = label .. ": " .. string.format("%.2f", cfg[key]) end
		local function change(v)
			cfg[key] = math.clamp(math.floor(v * 100 + 0.5) / 100, low, high)
			paint()
		end
		paint()
		press(down, function() change(cfg[key] - step) end)
		press(up, function() change(cfg[key] + step) end)
		connect(box.FocusLost, function()
			change(tonumber(box.Text:match("[%d%.]+")) or cfg[key])
		end)
		return row
	end

	ui.emoteStopMove = toggleRow("Stop Emote When Moving", "stopOnMove")
	ui.emoteLoop = toggleRow("Loop Emote", "looped")
	ui.emotePriority = toggleRow("High Priority", "highPriority")
	ui.emoteStopOthers = toggleRow("Stop Other Animations", "stopOthers")
	ui.emoteSounds = toggleRow("UI Sounds", "sounds")
	ui.emoteFadeIn = floatRow("Fade In", "fadeIn", 0, 2, 0.05)
	ui.emoteFadeOut = floatRow("Fade Out", "fadeOut", 0, 2, 0.05)
	ui.emoteWeight = floatRow("Weight", "weight", 0, 1, 0.05)
	ui.emoteSpeed = floatRow("Speed", "speed", 0, 5, 0.1)
	ui.emoteTime = floatRow("Start Position", "timePos", 0, 1, 0.05)
	ui.emoteReset = item("TextButton", 32, "Reset Emote Settings", blue)
	press(ui.emoteReset, function()
		cfg.stopOnMove, cfg.looped, cfg.highPriority = true, true, true
		cfg.stopOthers, cfg.sounds = true, true
		cfg.fadeIn, cfg.fadeOut, cfg.weight, cfg.speed, cfg.timePos = 0.1, 0.1, 1, 1, 0
		for _, row in ipairs({ui.emoteStopMove, ui.emoteLoop, ui.emotePriority,
			ui.emoteStopOthers, ui.emoteSounds}) do
			setToggle(row, row:GetAttribute("Label"), true)
		end
		result.Text = "Emote settings reset"
	end)

	-- loop / stop when moving
	connect(RunService.RenderStepped, function()
		local hum = humanoid()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if current and current.IsPlaying and cfg.looped then current.Looped = true end
		if not (hum and root) then return end
		if current and current.IsPlaying and cfg.stopOnMove then
			local moved = lastPos ~= nil and (root.Position - lastPos).Magnitude > 0.1
			if moved or hum:GetState() == Enum.HumanoidStateType.Jumping then stopEmote() end
		end
		lastPos = root.Position
	end)

	-- open / close the browser
	local function setBrowser(on)
		setToggle(ui.emote, "Emote Browser", on)
		if on then
			ui.emoteStatus.Text = "Loading catalog..."
			fetchCatalog()
			renderSaved()
		else
			stopEmote()
			ui.emoteStatus.Text = "Browser is off"
		end
		if hub.refilter then hub.refilter() end
	end
	press(ui.emote, function() setBrowser(ui.emote:GetAttribute("On") ~= true) end)

	-- persistence
	hub.values.emoteStopMove = {get = function() return cfg.stopOnMove end, set = function(v)
		if type(v) == "boolean" then cfg.stopOnMove = v setToggle(ui.emoteStopMove, "Stop Emote When Moving", v) end
	end}
	hub.values.emoteLoop = {get = function() return cfg.looped end, set = function(v)
		if type(v) == "boolean" then cfg.looped = v setToggle(ui.emoteLoop, "Loop Emote", v) end
	end}
	hub.values.emotePriority = {get = function() return cfg.highPriority end, set = function(v)
		if type(v) == "boolean" then cfg.highPriority = v setToggle(ui.emotePriority, "High Priority", v) end
	end}
	hub.values.emoteStopOthers = {get = function() return cfg.stopOthers end, set = function(v)
		if type(v) == "boolean" then cfg.stopOthers = v setToggle(ui.emoteStopOthers, "Stop Other Animations", v) end
	end}
	hub.values.emoteSounds = {get = function() return cfg.sounds end, set = function(v)
		if type(v) == "boolean" then cfg.sounds = v setToggle(ui.emoteSounds, "UI Sounds", v) end
	end}
	hub.values.emoteFadeIn = {get = function() return cfg.fadeIn end, set = function(v)
		if type(v) == "number" then cfg.fadeIn = math.clamp(v, 0, 2) end
	end}
	hub.values.emoteFadeOut = {get = function() return cfg.fadeOut end, set = function(v)
		if type(v) == "number" then cfg.fadeOut = math.clamp(v, 0, 2) end
	end}
	hub.values.emoteWeight = {get = function() return cfg.weight end, set = function(v)
		if type(v) == "number" then cfg.weight = math.clamp(v, 0, 1) end
	end}
	hub.values.emoteSpeed = {get = function() return cfg.speed end, set = function(v)
		if type(v) == "number" then cfg.speed = math.clamp(v, 0, 5) end
	end}
	hub.values.emoteTime = {get = function() return cfg.timePos end, set = function(v)
		if type(v) == "number" then cfg.timePos = math.clamp(v, 0, 1) end
	end}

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

-- Chaos Engine (SmileChaos port): vacuum every loose part on the map into physics patterns
feature("Chaos", function()
	local LocalPlayer = me
	local IS_TOUCH = UIS.TouchEnabled and not UIS.MouseEnabled

	-- executor reflection probe
	local Reflect = {
		SetHidden = (type(sethiddenproperty) == "function" and sethiddenproperty) or rawget(env, "sethiddenproperty"),
		GetHidden = (type(gethiddenproperty) == "function" and gethiddenproperty) or rawget(env, "gethiddenproperty"),
		SetSimRad = (type(setsimulationradius) == "function" and setsimulationradius) or rawget(env, "setsimulationradius"),
		GetSimRad = (type(getsimulationradius) == "function" and getsimulationradius) or rawget(env, "getsimulationradius"),
		IsNetOwner = (type(isnetworkowner) == "function" and isnetworkowner) or rawget(env, "isnetworkowner"),
		MaxSimProp = "MaximumSimulationRadius",
		SimRadArgs = 2,
		OwnershipMode = "None",
	}

	if Reflect.SetHidden then
		local okMax = pcall(Reflect.SetHidden, LocalPlayer, "MaximumSimulationRadius", 10000)
		if not okMax then
			local okAlt = pcall(Reflect.SetHidden, LocalPlayer, "MaxSimulationRadius", 10000)
			if okAlt then Reflect.MaxSimProp = "MaxSimulationRadius" end
		end
	end
	if Reflect.SetSimRad then
		local okTwo = pcall(Reflect.SetSimRad, 10000, 10000)
		if not okTwo then
			local okOne = pcall(Reflect.SetSimRad, 10000)
			if okOne then Reflect.SimRadArgs = 1 end
		end
	end
	do
		local probe = Instance.new("Part")
		local canReadAge = pcall(function() return type(probe.ReceiveAge) == "number" end)
		probe:Destroy()
		if Reflect.IsNetOwner then
			Reflect.OwnershipMode = "Builtin"
		elseif canReadAge then
			Reflect.OwnershipMode = "ReceiveAge"
		elseif Reflect.GetHidden then
			local okTest = pcall(Reflect.GetHidden, workspace, "AllowThirdPartySales")
			if okTest ~= nil then Reflect.OwnershipMode = "HiddenAge" end
		end
	end

	local function readPartReceiveAge(part)
		if Reflect.OwnershipMode == "ReceiveAge" then
			local ok, age = pcall(function() return part.ReceiveAge end)
			if ok and type(age) == "number" then return age end
		elseif Reflect.OwnershipMode == "HiddenAge" and Reflect.GetHidden then
			local ok, age = pcall(Reflect.GetHidden, part, "ReceiveAge")
			if ok and type(age) == "number" then return age end
		end
		return nil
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
			if setMaxToo then pcall(Reflect.SetHidden, LocalPlayer, Reflect.MaxSimProp, radius) end
			if pcall(Reflect.SetHidden, LocalPlayer, "SimulationRadius", radius) then return end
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

	local function applyPhysicsPatch(allowNoSleep)
		pcall(function()
			local phys = settings().Physics
			phys.AllowSleep = not allowNoSleep
			if allowNoSleep then
				phys.PhysicsEnvironmentalThrottle = Enum.EnviroThrottle.Disabled
			end
		end)
	end

	-- state
	local ChaosModes = {
		"Giant Sky Ball",
		"Black Hole Vortex",
		"Blender Tornado",
		"Atom Gyroscope Rings",
		"Protective Barrier Dome",
		"Orbital Halo Crown",
		"Helix Double Spiral",
		"Shockwave Repulsor",
		"Chaos Orbiting Serpent",
		"Target Swarm",
		"Meteor Sky Slam",
		"Poltergeist Jitter",
		"Supernova Cycle",
	}
	local Engines = {"Zero-Instance Velocity", "AlignPosition", "BodyPosition"}
	local Anchors = {"LocalPlayer", "Selected Player", "Nearest Player", "Cursor / Touch Aim", "Random Player"}

	local State = {
		Enabled = false,
		ModeIndex = 1,
		EngineIndex = 1,
		AnchorIndex = 1,
		Mode = ChaosModes[1],
		MoverEngine = Engines[1],
		AnchorMode = Anchors[1],
		TargetPlayerName = "",
		AimScreenPos = nil,
		AimDistance = 120,
		ChaosIntensity = 1.0,
		PullRadius = 18,
		SpinSpeed = 9.0,
		ChaosTumble = 35,
		MaxVelocity = 2200,
		Responsiveness = 160,
		MaxForce = 10000000,
		BurstPower = 550,
		SalvoCount = 15,
		SalvoSpeed = 420,
		NoCollideMe = true,
		AvoidLocalPlayer = true,
		SafeRadius = 14,
		SimRadiusTarget = 10000,
		MaxParts = IS_TOUCH and 250 or 500,
		ScanRadius = 2000,
		MaxPartSize = 500,
		AssemblyRootsOnly = true,
		IgnoreCharacters = true,
		DisableCollide = true,
		StripTouchQuery = true,
		PatchAllowSleep = true,
	}

	local Runtime = {
		Pool = {},
		Managed = {},
		NetTracker = {},
		ActiveList = {},
		ActiveSet = {},
		Shots = {},
		CharParts = {},
		CharConns = {},
		Phase = 0,
		LastRankAt = 0,
		LastSweepAt = 0,
		LastStatsAt = 0,
		LastMaxSimAt = 0,
		LastAnchorSwitchAt = 0,
		BurstUntil = 0,
		ScanGen = 0,
		RandomTargetPlayer = nil,
		MoverDirty = true,
		Unloaded = false,
		SmoothedFPS = 60,
	}

	local function isFiniteVec3(v)
		return typeof(v) == "Vector3"
			and v.X == v.X and v.Y == v.Y and v.Z == v.Z
			and math.abs(v.X) < 1e6 and math.abs(v.Y) < 1e6 and math.abs(v.Z) < 1e6
	end

	local function getPlayerRoot(plr)
		local char = plr and plr.Character
		return char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
	end

	local function clearRecordNoCollides(rec)
		if not rec or not rec.noCollides then return end
		for _, ncc in ipairs(rec.noCollides) do
			if ncc and ncc.Parent then
				pcall(function() ncc:Destroy() end)
			end
		end
		table.clear(rec.noCollides)
		rec.shieldActive = false
	end

	local function rebuildCharParts(char)
		for _, c in ipairs(Runtime.CharConns) do
			pcall(function() c:Disconnect() end)
		end
		table.clear(Runtime.CharConns)
		table.clear(Runtime.CharParts)

		for _, rec in pairs(Runtime.Managed) do
			clearRecordNoCollides(rec)
		end

		if not char then return end

		local function addCharPart(inst)
			if inst:IsA("BasePart") then
				table.insert(Runtime.CharParts, inst)
				for _, rec in pairs(Runtime.Managed) do
					if rec.shieldActive then clearRecordNoCollides(rec) end
				end
			end
		end

		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then table.insert(Runtime.CharParts, d) end
		end

		table.insert(Runtime.CharConns, char.DescendantAdded:Connect(addCharPart))
		table.insert(Runtime.CharConns, char.DescendantRemoving:Connect(function(inst)
			if inst:IsA("BasePart") then
				for i = #Runtime.CharParts, 1, -1 do
					if Runtime.CharParts[i] == inst then table.remove(Runtime.CharParts, i) end
				end
			end
		end))
	end

	if LocalPlayer.Character then rebuildCharParts(LocalPlayer.Character) end
	connect(LocalPlayer.CharacterAdded, rebuildCharParts)
	connect(LocalPlayer.CharacterRemoving, function() rebuildCharParts(nil) end)

	-- pool & ownership
	local function isCharacterOrTool(part)
		local cur = part.Parent
		while cur and cur ~= workspace do
			if cur:IsA("Tool") or cur:IsA("Accessory") then return true end
			if cur:IsA("Model") then
				if Players:GetPlayerFromCharacter(cur) or cur:FindFirstChildOfClass("Humanoid") then return true end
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
		Runtime.NetTracker[part] = nil
		Runtime.Shots[part] = nil
	end

	local function registerPoolPart(part)
		if Runtime.Pool[part] or not part or not part:IsA("BasePart") or part:IsA("Terrain") then return end
		if part.Anchored or not part:IsDescendantOf(workspace) or isLocalPlayerPart(part) then return end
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
		if State.IgnoreCharacters and meta and meta.isChar then return false end
		if meta and meta.grounded then return false end
		local sz = part.Size
		if math.max(sz.X, sz.Y, sz.Z) > State.MaxPartSize then return false end
		return true
	end

	local function evaluateOwnership(part)
		if Reflect.OwnershipMode == "None" then return true end
		local tracker = Runtime.NetTracker[part]
		if not tracker then
			tracker = {zeroStreak = 0, owned = false}
			Runtime.NetTracker[part] = tracker
		end
		if Reflect.OwnershipMode == "Builtin" then
			local ok, res = pcall(Reflect.IsNetOwner, part)
			if ok then
				tracker.owned = (res == true)
				return tracker.owned
			end
		elseif Reflect.OwnershipMode == "ReceiveAge" or Reflect.OwnershipMode == "HiddenAge" then
			local age = readPartReceiveAge(part)
			if age ~= nil then
				if age > 0.0005 then
					tracker.zeroStreak = 0
					tracker.owned = false
				else
					tracker.zeroStreak += 1
					tracker.owned = true
				end
				return tracker.owned
			end
		end
		return true
	end

	local function startFullWorkspaceScan()
		Runtime.ScanGen += 1
		local myGen = Runtime.ScanGen
		task.spawn(function()
			local all = workspace:GetDescendants()
			local sliceStart = os.clock()
			for i = 1, #all do
				if myGen ~= Runtime.ScanGen or Runtime.Unloaded or not alive then return end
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
			return workspace:GetPartBoundsInRadius(centerPos, State.ScanRadius, OverlapFilter)
		end)
		if ok and type(hitParts) == "table" then
			for _, p in ipairs(hitParts) do
				if not p.Anchored and not Runtime.Pool[p] then registerPoolPart(p) end
			end
		end
	end

	-- mover attach, safe bubble, release
	local function releasePart(root)
		Runtime.Shots[root] = nil
		local rec = Runtime.Managed[root]
		if not rec then return end
		Runtime.Managed[root] = nil
		clearRecordNoCollides(rec)
		if rec.mover and rec.mover.Parent then rec.mover:Destroy() end
		if rec.att and rec.att.Parent then rec.att:Destroy() end
		if rec.esp and rec.esp.Parent then rec.esp:Destroy() end
		if rec.parts then
			for part, orig in pairs(rec.parts) do
				if part and part.Parent then
					pcall(function()
						if orig.origCollide ~= nil then part.CanCollide = orig.origCollide end
						if orig.origTouch ~= nil then part.CanTouch = orig.origTouch end
						if orig.origQuery ~= nil then part.CanQuery = orig.origQuery end
					end)
				end
			end
		end
	end

	local function releaseAll()
		local list = {}
		for root in pairs(Runtime.Managed) do table.insert(list, root) end
		for _, root in ipairs(list) do releasePart(root) end
		table.clear(Runtime.ActiveList)
		table.clear(Runtime.ActiveSet)
		table.clear(Runtime.Shots)
	end

	local function syncRecordProperties(rec)
		if rec.mover then
			if rec.engine == "AlignPosition" then
				rec.mover.MaxForce = State.MaxForce
				rec.mover.MaxVelocity = State.MaxVelocity
				rec.mover.Responsiveness = State.Responsiveness
			elseif rec.engine == "BodyPosition" then
				local p = State.Responsiveness * 250
				rec.mover.P = p
				rec.mover.D = 2 * math.sqrt(p) * 0.85
				rec.mover.MaxForce = Vector3.new(State.MaxForce, State.MaxForce, State.MaxForce)
			end
		end
	end

	local function applyAssemblyCollisionFlags(rec)
		local wantNoCollide = State.DisableCollide
		local wantNoTouch = State.StripTouchQuery or State.NoCollideMe
		local wantNoQuery = State.StripTouchQuery
		if not (wantNoCollide or wantNoTouch or wantNoQuery) then return end
		for _, part in ipairs(rec.partList) do
			if part and part.Parent then
				pcall(function()
					if wantNoCollide and part.CanCollide then part.CanCollide = false end
					if wantNoTouch and part.CanTouch then part.CanTouch = false end
					if wantNoQuery and part.CanQuery then part.CanQuery = false end
				end)
			end
		end
	end

	local function syncRecordNoCollides(root, rec, myPos)
		if not State.NoCollideMe or not myPos or #Runtime.CharParts == 0 then
			if rec.shieldActive then clearRecordNoCollides(rec) end
			return
		end
		local enterDist = math.max(55, State.SafeRadius + 30)
		local exitDist = enterDist + 15
		local dist = (root.Position - myPos).Magnitude

		if not rec.shieldActive and dist <= enterDist then
			rec.shieldActive = true
			local limit = math.min(#rec.partList, 30)
			for i = 1, limit do
				local part = rec.partList[i]
				if part and part.Parent then
					for _, cPart in ipairs(Runtime.CharParts) do
						if cPart and cPart.Parent then
							local ok, ncc = pcall(function()
								local c = Instance.new("NoCollisionConstraint")
								c.Name = "SC_NoCollide"
								c.Part0 = part
								c.Part1 = cPart
								c.Parent = part
								return c
							end)
							if ok and ncc then table.insert(rec.noCollides, ncc) end
						end
					end
				end
			end
		elseif rec.shieldActive and dist > exitDist then
			clearRecordNoCollides(rec)
		end
	end

	local function attachControl(root)
		local existing = Runtime.Managed[root]
		if existing and existing.engine == State.MoverEngine then
			return existing
		elseif existing then
			releasePart(root)
		end

		local engine = State.MoverEngine
		local att, mover = nil, nil

		if engine == "AlignPosition" then
			att = Instance.new("Attachment")
			att.Name = "SC_Att"
			att.Parent = root
			local ap = Instance.new("AlignPosition")
			ap.Name = "SC_AlignPos"
			ap.Mode = Enum.PositionAlignmentMode.OneAttachment
			ap.Attachment0 = att
			ap.ApplyAtCenterOfMass = true
			ap.ReactionForceEnabled = false
			ap.Position = root.Position
			ap.Parent = root
			mover = ap
		elseif engine == "BodyPosition" then
			local bp = Instance.new("BodyPosition")
			bp.Name = "SC_BodyPos"
			bp.Position = root.Position
			bp.Parent = root
			mover = bp
		end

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
		local halfExtent = math.min(math.max(sz.X, sz.Y, sz.Z) * 0.5, 16)

		local rec = {
			engine = engine,
			att = att,
			mover = mover,
			parts = partsMap,
			partList = partList,
			noCollides = {},
			shieldActive = false,
			halfExtent = halfExtent,
		}
		syncRecordProperties(rec)
		applyAssemblyCollisionFlags(rec)
		Runtime.Managed[root] = rec
		return rec
	end

	-- anchor & chaos target solver
	local function getAnchorPosition(now)
		local localRoot = getPlayerRoot(LocalPlayer)
		local fallback = localRoot and localRoot.Position or Vector3.new(0, 15, 0)

		if State.AnchorMode == "Selected Player" and State.TargetPlayerName ~= "" then
			local tRoot = getPlayerRoot(Players:FindFirstChild(State.TargetPlayerName))
			if tRoot then return tRoot.Position end
		elseif State.AnchorMode == "Nearest Player" then
			local bestPos, bestDist = nil, math.huge
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer then
					local pr = getPlayerRoot(plr)
					if pr then
						local d = (pr.Position - fallback).Magnitude
						if d < bestDist then
							bestDist = d
							bestPos = pr.Position
						end
					end
				end
			end
			if bestPos then return bestPos end
		elseif State.AnchorMode == "Random Player" then
			if (now - Runtime.LastAnchorSwitchAt) >= 4.0 or not Runtime.RandomTargetPlayer
				or not Runtime.RandomTargetPlayer.Parent then
				Runtime.LastAnchorSwitchAt = now
				local candidates = {}
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer and getPlayerRoot(plr) then table.insert(candidates, plr) end
				end
				Runtime.RandomTargetPlayer = (#candidates > 0) and candidates[math.random(1, #candidates)] or nil
			end
			local rRoot = getPlayerRoot(Runtime.RandomTargetPlayer)
			if rRoot then return rRoot.Position end
		elseif State.AnchorMode == "Cursor / Touch Aim" then
			local cam = workspace.CurrentCamera
			if cam then
				local scr = State.AimScreenPos or UIS:GetMouseLocation()
				local ray = cam:ViewportPointToRay(scr.X, scr.Y)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				local ignore = {}
				if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
				params.FilterDescendantsInstances = ignore
				local hit = workspace:Raycast(ray.Origin, ray.Direction * 400, params)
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

		if mode == "Giant Sky Ball" then
			local origin = myPos or anchorPos
			local ballR = math.max(7, r * 0.72 * intensity)
			local hoverHeight = math.max(State.SafeRadius + ballR + 8, ballR + 18)
			local center = origin + Vector3.new(0, hoverHeight, 0)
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
		elseif mode == "Target Swarm" then
			local wavePhase = ((t * 0.8 + idx * 0.13) % 2)
			if wavePhase < 1 then
				local spread = Vector3.new(math.cos(idx) * 2.5, math.sin(idx * 1.7) * 2.5, math.sin(idx) * 2.5)
				return anchorPos + Vector3.new(0, 2, 0) + spread
			end
			local angle = idx * 2.39996 + t
			return anchorPos + Vector3.new(math.cos(angle) * (r * 2.4), 12 + (idx % 6) * 3, math.sin(angle) * (r * 2.4))
		elseif mode == "Meteor Sky Slam" then
			local cycle = (t * 0.65 + (idx % 5) * 0.2) % 2.0
			local spreadX = math.cos(idx * 2.4) * (r * 0.9)
			local spreadZ = math.sin(idx * 2.4) * (r * 0.9)
			if cycle < 1.2 then
				return anchorPos + Vector3.new(spreadX, 65 * intensity + (idx % 10) * 3, spreadZ)
			end
			return anchorPos + Vector3.new(spreadX * 0.25, -4, spreadZ * 0.25)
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
			end
			return anchorPos + unitDir * (r * 7 * intensity) + Vector3.new(0, 12, 0)
		end
		return anchorPos
	end

	local function applySafeBubbleToGoal(goal, curPos, myPos, idx, halfExtent)
		if not State.AvoidLocalPlayer or not myPos then return goal, false, State.SafeRadius end
		local safeR = State.SafeRadius + (halfExtent or 0)
		local curOffset = curPos - myPos
		local curDist = curOffset.Magnitude

		if curDist < safeR then
			local outDir = (curDist > 0.05) and curOffset.Unit
				or Vector3.new(math.cos(idx * 2.39996), 0.25, math.sin(idx * 2.39996)).Unit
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

	-- salvo & blast
	local function fireSkySalvo(screenPos)
		if not State.Enabled then
			result.Text = "Chaos: enable it first"
			return
		end
		if #Runtime.ActiveList == 0 then
			result.Text = "Chaos: no parts pulled yet"
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then return end

		local scr = screenPos or State.AimScreenPos or UIS:GetMouseLocation()
		local ray = cam:ViewportPointToRay(scr.X, scr.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = {}
		if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
		for _, r in ipairs(Runtime.ActiveList) do table.insert(ignore, r) end
		params.FilterDescendantsInstances = ignore

		local hit = workspace:Raycast(ray.Origin, ray.Direction * 800, params)
		local targetPos = hit and hit.Position or (ray.Origin + ray.Direction * math.max(120, State.AimDistance))

		local available, fallback = {}, {}
		for _, root in ipairs(Runtime.ActiveList) do
			if root and root.Parent and not root.Anchored then
				local d = (root.Position - targetPos).Magnitude
				if not Runtime.Shots[root] then
					table.insert(available, {root = root, dist = d})
				else
					table.insert(fallback, {root = root, dist = d})
				end
			end
		end

		local pool = (#available > 0) and available or fallback
		if #pool == 0 then return end
		table.sort(pool, function(a, b) return a.dist < b.dist end)

		local now = os.clock()
		local count = math.min(State.SalvoCount, #pool)
		for i = 1, count do
			local root = pool[i].root
			local spread = Vector3.new((math.random() - 0.5) * 4, (math.random() - 0.5) * 4, (math.random() - 0.5) * 4)
			local shotGoal = targetPos + spread
			local dist = (shotGoal - root.Position).Magnitude
			local flightTime = math.clamp(dist / math.max(120, State.SalvoSpeed) + 0.55, 0.85, 1.9)
			Runtime.Shots[root] = {target = shotGoal, returnAt = now + flightTime}
			local rec = Runtime.Managed[root]
			if rec and rec.engine == "Zero-Instance Velocity" then
				local dir = (dist > 0.1) and (shotGoal - root.Position).Unit or ray.Direction
				pcall(function()
					root.AssemblyLinearVelocity = dir * math.min(State.MaxVelocity, State.SalvoSpeed)
				end)
			end
		end
		result.Text = ("Chaos salvo: %d parts"):format(count)
	end

	local function triggerSupernovaBlast()
		if #Runtime.ActiveList == 0 then
			result.Text = "Chaos: no parts pulled yet"
			return
		end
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

	local function getPlayerNames()
		local names = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then table.insert(names, p.Name) end
		end
		if #names == 0 then table.insert(names, LocalPlayer.Name) end
		table.sort(names)
		return names
	end

	-- UI rows
	local function numRow(name, get, set, min, max, step)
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
		return row, paint
	end

	local function cycleRow(name, list, getIndex, setIndex)
		local row = item("TextLabel", 32, "", Color3.fromRGB(27, 30, 44))
		local back = make("TextButton", row, {
			Size = UDim2.new(0, 28, 1, 0), Position = UDim2.new(0, 0, 0, 0), Text = "<",
			TextSize = 18, TextColor3 = white, BackgroundColor3 = blue,
		})
		local fwd = make("TextButton", row, {
			Size = UDim2.new(0, 28, 1, 0), Position = UDim2.new(1, -28, 0, 0), Text = ">",
			TextSize = 18, TextColor3 = white, BackgroundColor3 = blue,
		})
		local label = make("TextLabel", row, {
			Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -64, 1, 0),
			Text = "", TextSize = 12, TextColor3 = white, Font = Enum.Font.GothamMedium,
			BackgroundTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local function paint()
			local items = list()
			local i = math.clamp(getIndex(), 1, math.max(1, #items))
			label.Text = name .. ": " .. (items[i] or "-")
		end
		press(back, function()
			local items = list()
			setIndex(((getIndex() - 2) % #items) + 1)
			paint()
		end)
		press(fwd, function()
			local items = list()
			setIndex((getIndex() % #items) + 1)
			paint()
		end)
		paint()
		return row, paint
	end

	local function stringList(t) return function() return t end end

	local function setChaos(on)
		if on == State.Enabled then return end
		State.Enabled = on
		if on then
			applyPhysicsPatch(State.PatchAllowSleep)
			startFullWorkspaceScan()
			result.Text = "Chaos ON: vacuuming loose parts"
		else
			Runtime.ScanGen += 1
			releaseAll()
			applyPhysicsPatch(false)
			result.Text = "Chaos OFF: parts released"
		end
		setToggle(ui.chaos, "Chaos Engine (Full Map)", on)
		if hub.refilter then hub.refilter() end
	end

	ui.chaos = item("TextButton", 44, "", red)
	setToggle(ui.chaos, "Chaos Engine (Full Map)", false)
	press(ui.chaos, function() setChaos(not State.Enabled) end)

	ui.chaosStatus = item("TextLabel", 46, "Status: IDLE | Active: 0 | Pool: 0", Color3.fromRGB(27, 30, 44))
	ui.chaosStatus.TextSize = 11
	ui.chaosStatus.TextXAlignment = Enum.TextXAlignment.Left
	ui.chaosStatus.TextColor3 = muted
	make("UIPadding", ui.chaosStatus, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})

	ui.chaosMode, ui.chaosPaintMode = cycleRow("Mode", stringList(ChaosModes), function()
		return State.ModeIndex
	end, function(v)
		State.ModeIndex = v
		State.Mode = ChaosModes[v]
	end)

	ui.chaosAnchor, ui.chaosPaintAnchor = cycleRow("Anchor", stringList(Anchors), function()
		return State.AnchorIndex
	end, function(v)
		State.AnchorIndex = v
		State.AnchorMode = Anchors[v]
	end)

	ui.chaosPlayer, ui.chaosPaintPlayer = cycleRow("Target", getPlayerNames, function()
		local list = getPlayerNames()
		local at = table.find(list, State.TargetPlayerName)
		return at or 1
	end, function(v)
		local list = getPlayerNames()
		State.TargetPlayerName = list[v] or ""
	end)

	ui.chaosIntensity = numRow("Intensity", function() return State.ChaosIntensity end, function(v)
		State.ChaosIntensity = v
	end, 1, 30, 1)

	ui.chaosRadius = numRow("Radius", function() return State.PullRadius end, function(v)
		State.PullRadius = v
	end, 4, 80, 2)

	ui.chaosSpin = numRow("Spin", function() return State.SpinSpeed end, function(v)
		State.SpinSpeed = v
	end, 1, 30, 1)

	ui.chaosEngine, ui.chaosPaintEngine = cycleRow("Mover", stringList(Engines), function()
		return State.EngineIndex
	end, function(v)
		State.EngineIndex = v
		State.MoverEngine = Engines[v]
		Runtime.MoverDirty = true
	end)

	ui.chaosMax = numRow("Max parts", function() return State.MaxParts end, function(v)
		State.MaxParts = v
	end, 25, 1500, 25)

	ui.chaosScan = numRow("Scan range", function() return State.ScanRadius end, function(v)
		State.ScanRadius = v
	end, 100, 2000, 100)

	ui.chaosSafe = item("TextButton", 32, "", red)
	setToggle(ui.chaosSafe, "Safe Bubble", State.AvoidLocalPlayer)
	press(ui.chaosSafe, function()
		State.AvoidLocalPlayer = not State.AvoidLocalPlayer
		setToggle(ui.chaosSafe, "Safe Bubble", State.AvoidLocalPlayer)
	end)

	ui.chaosSafeR = numRow("Bubble radius", function() return State.SafeRadius end, function(v)
		State.SafeRadius = v
	end, 6, 40, 2)

	ui.chaosSalvoN = numRow("Salvo parts", function() return State.SalvoCount end, function(v)
		State.SalvoCount = v
	end, 1, 100, 5)

	ui.chaosSalvoS = numRow("Salvo speed", function() return State.SalvoSpeed end, function(v)
		State.SalvoSpeed = v
	end, 120, 1500, 40)

	ui.chaosFire = item("TextButton", 32, "Fire Salvo At Aim (Ctrl + Click)", blue)
	press(ui.chaosFire, function() fireSkySalvo(nil) end)

	ui.chaosNova = item("TextButton", 32, "Supernova Blast (Fling All)", blue)
	press(ui.chaosNova, triggerSupernovaBlast)

	ui.chaosRescan = item("TextButton", 32, "Rescan Whole Workspace", blue)
	press(ui.chaosRescan, function()
		startFullWorkspaceScan()
		local lr = getPlayerRoot(LocalPlayer)
		if lr then sweepNearbyUnanchored(lr.Position) end
		Runtime.LastRankAt = 0
		result.Text = "Chaos: rescanning workspace"
	end)

	ui.chaosDrop = item("TextButton", 32, "Drop All Parts", blue)
	press(ui.chaosDrop, function()
		releaseAll()
		result.Text = "Chaos: all parts released"
	end)

	ui.chaosNote = item("TextLabel", 60,
		"Vacuums every loose unanchored part near you into a pattern. Ctrl + click fires a salvo at the cursor. High part counts need a strong executor.",
		Color3.fromRGB(27, 30, 44))
	ui.chaosNote.TextSize = 11
	ui.chaosNote.TextColor3 = muted
	ui.chaosNote.TextXAlignment = Enum.TextXAlignment.Left
	make("UIPadding", ui.chaosNote, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})

	-- input
	connect(UIS.InputBegan, function(inp, gp)
		if gp or UIS:GetFocusedTextBox() then return end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			local pos = Vector2.new(inp.Position.X, inp.Position.Y)
			State.AimScreenPos = pos
			local ctrlDown = UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)
			if ctrlDown and State.Enabled then fireSkySalvo(pos) end
		elseif inp.UserInputType == Enum.UserInputType.Touch then
			State.AimScreenPos = Vector2.new(inp.Position.X, inp.Position.Y)
		end
	end)
	connect(UIS.InputChanged, function(inp, gp)
		if not gp and inp.UserInputType == Enum.UserInputType.MouseMovement then
			State.AimScreenPos = Vector2.new(inp.Position.X, inp.Position.Y)
		end
	end)

	connect(workspace.DescendantAdded, function(inst)
		if State.Enabled and inst:IsA("BasePart") and not inst:IsA("Terrain") and not inst.Anchored then
			registerPoolPart(inst)
		end
	end)
	connect(workspace.DescendantRemoving, function(inst)
		if Runtime.Pool[inst] then untrackPoolPart(inst) end
		if Runtime.Managed[inst] then releasePart(inst) end
		Runtime.NetTracker[inst] = nil
		Runtime.Shots[inst] = nil
	end)

	local function rebuildChaosQueue(anchorPos, now)
		local cap = State.MaxParts
		local candidates, dead = {}, {}
		for p, meta in pairs(Runtime.Pool) do
			if not p.Parent or p.Anchored then
				table.insert(dead, p)
			elseif isPartEligible(p, meta, now) then
				local root = p
				if State.AssemblyRootsOnly then
					local ok, r = pcall(function() return p.AssemblyRootPart end)
					if ok and r and r:IsA("BasePart") and not r.Anchored then root = r end
				end
				if not candidates[root] and not isLocalPlayerPart(root) then
					local okRoot = true
					if State.IgnoreCharacters and isCharacterOrTool(root) then
						okRoot = false
					elseif root ~= p then
						local okG, g = pcall(function() return root:IsGrounded() end)
						if okG and g then okRoot = false end
					end
					if okRoot and evaluateOwnership(root) then
						candidates[root] = (root.Position - anchorPos).Magnitude
					end
				end
			end
		end

		for _, d in ipairs(dead) do untrackPoolPart(d) end

		local ranked = {}
		for root, dist in pairs(candidates) do table.insert(ranked, {root = root, dist = dist}) end
		table.sort(ranked, function(a, b) return a.dist < b.dist end)

		local nextList, nextSet = {}, {}
		for i = 1, math.min(cap, #ranked) do
			local r = ranked[i].root
			nextSet[r] = true
			table.insert(nextList, r)
		end

		Runtime.ActiveList = nextList
		Runtime.ActiveSet = nextSet

		for root in pairs(Runtime.Managed) do
			if not nextSet[root] or not root.Parent or root.Anchored then releasePart(root) end
		end
	end

	connect(RunService.Stepped, function(_, dt)
		if Runtime.Unloaded or not alive then return end
		local rawDt = math.max(dt, 1 / 240)
		Runtime.SmoothedFPS = Runtime.SmoothedFPS * 0.9 + (1 / rawDt) * 0.1
		if not State.Enabled then return end

		local now = os.clock()
		dt = math.clamp(dt, 1 / 240, 0.05)
		Runtime.Phase += dt * State.SpinSpeed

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
		local dirty = Runtime.MoverDirty
		Runtime.MoverDirty = false
		local burstActive = now < Runtime.BurstUntil

		for idx = total, 1, -1 do
			local root = Runtime.ActiveList[idx]
			if not root or not root.Parent or root.Anchored or isLocalPlayerPart(root) then
				table.remove(Runtime.ActiveList, idx)
				Runtime.ActiveSet[root] = nil
				releasePart(root)
			else
				local rec = attachControl(root)
				if dirty then syncRecordProperties(rec) end
				applyAssemblyCollisionFlags(rec)
				syncRecordNoCollides(root, rec, myPos)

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

					local insideBubble = false
					local effSafeR = State.SafeRadius
					goal, insideBubble, effSafeR = applySafeBubbleToGoal(goal, root.Position, myPos, idx, rec.halfExtent)

					if rec.engine == "Zero-Instance Velocity" then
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
								desiredVel = err.Unit * spd + Vector3.new(0, workspace.Gravity * dt * 0.5, 0)
							else
								desiredVel = err * 24 + Vector3.new(0, workspace.Gravity * dt * 0.5, 0)
							end
						else
							local err = goal - root.Position
							local gain = math.clamp(State.Responsiveness * 0.22, 4, 42)
							desiredVel = err * gain + Vector3.new(0, workspace.Gravity * dt * 0.5, 0)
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
									math.cos(now * 2.5 + idx) * State.ChaosTumble
								)
							end
						end)
					elseif rec.mover then
						pcall(function() rec.mover.Position = goal end)
					end
				end
			end
		end

		if (now - Runtime.LastStatsAt) >= 0.25 then
			Runtime.LastStatsAt = now
			local poolCount = 0
			for _ in pairs(Runtime.Pool) do poolCount += 1 end
			local simRad = readCurrentSimRadius()
			local fps = math.floor(Runtime.SmoothedFPS + 0.5)
			ui.chaosStatus.Text = string.format(
				"Status: CHAOS | Active: %d | Pool: %d | %d FPS\nSimRad: %s | Mode: %s",
				#Runtime.ActiveList, poolCount, fps,
				simRad >= 0 and (tostring(simRad) .. " studs") or "Hidden",
				State.Mode
			)
		end
	end)

	-- keep the player picker fresh
	task.spawn(function()
		while alive do
			task.wait(3)
			pcall(ui.chaosPaintPlayer)
		end
	end)

	-- persistence
	hub.values.chaosMode = {
		get = function() return State.ModeIndex end,
		set = function(v)
			if not ChaosModes[v] then return end
			State.ModeIndex, State.Mode = v, ChaosModes[v]
			pcall(ui.chaosPaintMode)
		end,
	}
	hub.values.chaosAnchor = {
		get = function() return State.AnchorIndex end,
		set = function(v)
			if not Anchors[v] then return end
			State.AnchorIndex, State.AnchorMode = v, Anchors[v]
			pcall(ui.chaosPaintAnchor)
		end,
	}
	hub.values.chaosEngine = {
		get = function() return State.EngineIndex end,
		set = function(v)
			if not Engines[v] then return end
			State.EngineIndex, State.MoverEngine = v, Engines[v]
			Runtime.MoverDirty = true
			pcall(ui.chaosPaintEngine)
		end,
	}
	hub.values.chaosIntensity = {
		get = function() return State.ChaosIntensity end,
		set = function(v) if type(v) == "number" then State.ChaosIntensity = math.clamp(v, 1, 30) end end,
	}
	hub.values.chaosRadius = {
		get = function() return State.PullRadius end,
		set = function(v) if type(v) == "number" then State.PullRadius = math.clamp(v, 4, 80) end end,
	}
	hub.values.chaosSpin = {
		get = function() return State.SpinSpeed end,
		set = function(v) if type(v) == "number" then State.SpinSpeed = math.clamp(v, 1, 30) end end,
	}
	hub.values.chaosMax = {
		get = function() return State.MaxParts end,
		set = function(v) if type(v) == "number" then State.MaxParts = math.clamp(v, 25, 1500) end end,
	}
	hub.values.chaosScan = {
		get = function() return State.ScanRadius end,
		set = function(v) if type(v) == "number" then State.ScanRadius = math.clamp(v, 100, 2000) end end,
	}
	hub.values.chaosSafe = {
		get = function() return State.AvoidLocalPlayer end,
		set = function(v)
			if type(v) == "boolean" then
				State.AvoidLocalPlayer = v
				setToggle(ui.chaosSafe, "Safe Bubble", v)
			end
		end,
	}
	hub.values.chaosSafeR = {
		get = function() return State.SafeRadius end,
		set = function(v) if type(v) == "number" then State.SafeRadius = math.clamp(v, 6, 40) end end,
	}
	hub.values.chaosSalvoN = {
		get = function() return State.SalvoCount end,
		set = function(v) if type(v) == "number" then State.SalvoCount = math.clamp(v, 1, 100) end end,
	}
	hub.values.chaosSalvoS = {
		get = function() return State.SalvoSpeed end,
		set = function(v) if type(v) == "number" then State.SalvoSpeed = math.clamp(v, 120, 1500) end end,
	}

	local previous = env.AntiLagHub
	env.AntiLagHub = function()
		Runtime.Unloaded = true
		State.Enabled = false
		Runtime.ScanGen += 1
		for p in pairs(Runtime.Pool) do untrackPoolPart(p) end
		releaseAll()
		for _, c in ipairs(Runtime.CharConns) do pcall(function() c:Disconnect() end) end
		table.clear(Runtime.CharConns)
		table.clear(Runtime.CharParts)
		applyPhysicsPatch(false)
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
	-- chaos settings only show while chaos is on
	local function chaosOn()
		return ui.chaos ~= nil and ui.chaos:GetAttribute("On") == true
	end
	-- emote browser rows only show while the browser is on
	local function emoteOn()
		return ui.emote ~= nil and ui.emote:GetAttribute("On") == true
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
		{tab = "Cheat", title = "🌌  Chaos Engine", items = {
			{ui.chaos, "cheat chaos engine physics pull parts vacuum fling workspace", hint = "Vacuum every loose part into a pattern"},
			{ui.chaosStatus, "cheat chaos status active pool fps simradius", 46, sub = true, gate = chaosOn},
			{ui.chaosMode, "cheat chaos mode pattern ball vortex tornado meteor", 32, sub = true, gate = chaosOn},
			{ui.chaosAnchor, "cheat chaos anchor center player cursor aim", 32, sub = true, gate = chaosOn},
			{ui.chaosPlayer, "cheat chaos target player anchor pick", 32, sub = true, gate = chaosOn},
			{ui.chaosIntensity, "cheat chaos intensity scale size power", 32, sub = true, gate = chaosOn},
			{ui.chaosRadius, "cheat chaos radius vortex ball size distance", 32, sub = true, gate = chaosOn},
			{ui.chaosSpin, "cheat chaos spin speed rotation rad", 32, sub = true, gate = chaosOn},
			{ui.chaosEngine, "cheat chaos mover engine velocity alignposition bodyposition", 32, sub = true, gate = chaosOn},
			{ui.chaosMax, "cheat chaos max parts limit count", 32, sub = true, gate = chaosOn},
			{ui.chaosScan, "cheat chaos scan radius range search", 32, sub = true, gate = chaosOn},
			{ui.chaosSafe, "cheat chaos safe bubble do not touch me", 32, sub = true, gate = chaosOn},
			{ui.chaosSafeR, "cheat chaos safe bubble radius protect", 32, sub = true, gate = chaosOn},
			{ui.chaosSalvoN, "cheat chaos salvo parts per shot count", 32, sub = true, gate = chaosOn},
			{ui.chaosSalvoS, "cheat chaos salvo launch speed shoot", 32, sub = true, gate = chaosOn},
			{ui.chaosFire, "cheat chaos fire salvo shoot aim ctrl click", 32, sub = true, gate = chaosOn},
			{ui.chaosNova, "cheat chaos supernova blast fling all burst", 32, sub = true, gate = chaosOn},
			{ui.chaosRescan, "cheat chaos rescan workspace refresh", 32, sub = true, gate = chaosOn},
			{ui.chaosDrop, "cheat chaos drop all parts release", 32, sub = true, gate = chaosOn},
			{ui.chaosNote, "cheat chaos note info vacuum parts executor", 60, gate = chaosOn},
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
			{ui.emoteQuick, "emote quick default wave dance cheer equipped animation", 40,
				hint = "One tap Roblox and avatar emotes"},
		}},
		{tab = "Fun", title = "💃  Emote Browser", items = {
			{ui.emote, "emote browser catalog dance animation play roblox images", hint = "Play any Roblox emote from picture cards"},
			{ui.emoteStatus, "emote status now playing", 34, sub = true, gate = emoteOn},
			{ui.emoteSearch, "emote search catalog keyword find", 34, sub = true, gate = emoteOn},
			{ui.emoteStripRow, "emote catalog cards images slide play save", 134, sub = true, gate = emoteOn},
			{ui.emotePageRow, "emote page next previous navigation", 30, sub = true, gate = emoteOn},
			{ui.emoteSavedSearch, "emote saved search favorite filter", 34, sub = true, gate = emoteOn},
			{ui.emoteSavedStripRow, "emote saved list favorites remove", 134, sub = true, gate = emoteOn},
			{ui.emoteSavedPageRow, "emote saved page next previous", 30, sub = true, gate = emoteOn},
			{ui.emoteAdd, "emote add custom animation asset id", 34, sub = true, gate = emoteOn},
			{ui.emoteNote, "emote note info catalog r6 avatar", 56, gate = emoteOn},
		}},
		{tab = "Fun", title = "🎛  Emote Settings", items = {
			{ui.emoteStopMove, "emote setting stop when moving walk", 32, sub = true, gate = emoteOn},
			{ui.emoteLoop, "emote setting loop repeat", 32, sub = true, gate = emoteOn},
			{ui.emotePriority, "emote setting high priority layer", 32, sub = true, gate = emoteOn},
			{ui.emoteStopOthers, "emote setting stop other animations", 32, sub = true, gate = emoteOn},
			{ui.emoteSounds, "emote setting ui sounds click", 32, sub = true, gate = emoteOn},
			{ui.emoteFadeIn, "emote setting fade in blend", 32, sub = true, gate = emoteOn},
			{ui.emoteFadeOut, "emote setting fade out blend", 32, sub = true, gate = emoteOn},
			{ui.emoteWeight, "emote setting weight blend amount", 32, sub = true, gate = emoteOn},
			{ui.emoteSpeed, "emote setting speed playback", 32, sub = true, gate = emoteOn},
			{ui.emoteTime, "emote setting start position time", 32, sub = true, gate = emoteOn},
			{ui.emoteReset, "emote setting reset default", 32, sub = true, gate = emoteOn},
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
		if ui.gamePage then ui.gamePage.Position, ui.gamePage.Size = panel.Position, panel.Size end
		result.Position = UDim2.new(0, left, 1, -28)
		result.Size = UDim2.new(1, -(left + 8), 0, 24)
	end

	local selected = "All"
	local chipButtons = {}
	local names = {
		{"All", "🏠", "Home"}, {"Game", "🎮", "Scripts"}, {"FPS", "🚀", "Boost"},
		{"Auto", "💤", "Auto"},
		{"Visual", "👁", "Visuals"}, {"Cheat", "🎯", "Cheat"}, {"Movement", "🏃", "Movement"},
		{"Fun", "🎭", "Avatar"},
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
		bypassHide = ui.bypassHide, chaos = ui.chaos,
		jumpGuard = ui.jumpGuard, antiStuck = ui.antiStuck, wasd = ui.wasd, stream = ui.stream, afk = afkBtn,
		speed = ui.speed, floatKeys = ui.floatKeys,
		aimbot = ui.aimbot, aimPredict = ui.aimPredict, aimAuto = ui.aimAuto, aimPing = ui.aimPing,
		espBody = ui.espBody, espName = ui.espName,
	}
	-- AFK goes last: it blacks out the screen
	local ORDER = {"antiStuck", "bar", "chaos", "aimbot", "aimPredict", "aimAuto", "aimPing",
		"espBody", "espName", "bright",
		"auto", "over", "guard", "xray", "minimap", "monster", "antiFling", "partShield", "antiFall",
		"jumpGuard", "wasd", "floatKeys", "speed", "stream", "bypass", "bypassHide", "afk"}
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
