local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	return
end

local VirtualInputManager = nil
pcall(function()
	VirtualInputManager = game:GetService("VirtualInputManager")
end)

local CopyToClipboard = setclipboard or toclipboard or set_clipboard or nil

local SPLASH_DURATION = 4.0
local WIKI_CALC_URL = "https://superpowertrainingsimulator.wiki"
local BASE_WIDTH = 656
local BASE_HEIGHT = 548

local STAT_LIST = {
	"FS/BT/PP",
	"Movement Speed",
	"Jump Force",
}

local STAT_TICK_SECONDS = {
	["FS/BT/PP"] = 0.72,
	["Movement Speed"] = 1.03,
	["Jump Force"] = 1.55,
}

local THEMES = {
	{
		name = "Obsidian",
		primary = Color3.fromRGB(16, 16, 20),
		surface = Color3.fromRGB(24, 24, 30),
		control = Color3.fromRGB(36, 36, 44),
		accent = Color3.fromRGB(92, 96, 108),
		text = Color3.fromRGB(242, 244, 248),
		muted = Color3.fromRGB(160, 166, 178),
	},
	{
		name = "Ivory",
		primary = Color3.fromRGB(238, 240, 244),
		surface = Color3.fromRGB(224, 228, 234),
		control = Color3.fromRGB(204, 210, 218),
		accent = Color3.fromRGB(255, 255, 255),
		text = Color3.fromRGB(10, 10, 14),
		muted = Color3.fromRGB(58, 63, 72),
	},
	{
		name = "Crimson",
		primary = Color3.fromRGB(178, 24, 38),
		surface = Color3.fromRGB(132, 18, 28),
		control = Color3.fromRGB(96, 14, 22),
		accent = Color3.fromRGB(235, 48, 66),
		text = Color3.fromRGB(252, 244, 246),
		muted = Color3.fromRGB(224, 188, 194),
	},
	{
		name = "Cobalt",
		primary = Color3.fromRGB(28, 92, 212),
		surface = Color3.fromRGB(20, 68, 162),
		control = Color3.fromRGB(16, 50, 122),
		accent = Color3.fromRGB(68, 142, 255),
		text = Color3.fromRGB(244, 248, 255),
		muted = Color3.fromRGB(182, 204, 242),
	},
	{
		name = "Emerald",
		primary = Color3.fromRGB(20, 158, 86),
		surface = Color3.fromRGB(15, 118, 64),
		control = Color3.fromRGB(12, 86, 48),
		accent = Color3.fromRGB(48, 224, 126),
		text = Color3.fromRGB(242, 255, 248),
		muted = Color3.fromRGB(174, 228, 198),
	},
	{
		name = "Amber",
		primary = Color3.fromRGB(218, 116, 18),
		surface = Color3.fromRGB(168, 88, 14),
		control = Color3.fromRGB(122, 64, 10),
		accent = Color3.fromRGB(255, 156, 42),
		text = Color3.fromRGB(12, 10, 8),
		muted = Color3.fromRGB(42, 36, 30),
	},
	{
		name = "Burgundy",
		primary = Color3.fromRGB(116, 20, 42),
		surface = Color3.fromRGB(86, 14, 32),
		control = Color3.fromRGB(62, 10, 24),
		accent = Color3.fromRGB(168, 36, 66),
		text = Color3.fromRGB(250, 242, 245),
		muted = Color3.fromRGB(214, 180, 190),
	},
	{
		name = "Rose",
		primary = Color3.fromRGB(218, 84, 142),
		surface = Color3.fromRGB(172, 62, 112),
		control = Color3.fromRGB(126, 44, 82),
		accent = Color3.fromRGB(255, 134, 186),
		text = Color3.fromRGB(14, 8, 12),
		muted = Color3.fromRGB(54, 28, 42),
	},
	{
		name = "Midnight",
		primary = Color3.fromRGB(86, 36, 188),
		surface = Color3.fromRGB(62, 26, 142),
		control = Color3.fromRGB(44, 18, 104),
		accent = Color3.fromRGB(138, 82, 255),
		text = Color3.fromRGB(246, 242, 255),
		muted = Color3.fromRGB(196, 182, 232),
	},
	{
		name = "Slate",
		primary = Color3.fromRGB(96, 106, 120),
		surface = Color3.fromRGB(72, 80, 92),
		control = Color3.fromRGB(52, 58, 68),
		accent = Color3.fromRGB(146, 158, 174),
		text = Color3.fromRGB(244, 246, 250),
		muted = Color3.fromRGB(198, 206, 218),
	},
}

local FONT_TITLE = Enum.Font.GothamBlack
local FONT_BODY = Enum.Font.GothamBold

local SUFFIX_MULTIPLIERS = {
	k = 1e3,
	m = 1e6,
	b = 1e9,
	t = 1e12,
	qa = 1e15,
	qi = 1e18,
	sx = 1e21,
	sp = 1e24,
	oc = 1e27,
	no = 1e30,
	dc = 1e33,
}

local LITE_AUTO_KEYS = {
	AutoMove = true,
	AutoJump = true,
	AutoSideward = true,
	AuraToggle = true,
}

local function getGuiParent()
	local ok, playerGui = pcall(function()
		return LocalPlayer:WaitForChild("PlayerGui", 10)
	end)
	if ok and playerGui then
		return playerGui
	end
	if gethui then
		local okGui, hui = pcall(gethui)
		if okGui and hui then
			return hui
		end
	end
	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	return okCore and coreGui or nil
end

local guiParent = getGuiParent()
if not guiParent then
	return
end

do
	local existing = guiParent:FindFirstChild("TheAutopilotGui")
	if existing then
		existing:Destroy()
	end
end

local function detectInitialDeviceMode()
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Lite"
	end
	return "Full"
end

local initialMode = detectInitialDeviceMode()
local splashActive = true
local splashToken = 0
local walkRunHeld = false
local Connections = {}
local activeSkipBtn = nil
local screenGui = nil

local State = {
	DeviceMode = initialMode,
	ActiveTab = "AUTO",
	ThemeIndex = 1, -- Obsidian (dominant black-silver)
	Visible = true,
	Minimized = false,
	UiToggleKey = Enum.KeyCode.Delete,
	NoClipKey = Enum.KeyCode.N,
	ListeningForUiKey = false,
	ScriptTerminated = false,

	AutoMove = false,
	AutoJump = false,
	AutoForward = false,
	AutoSideward = false,

	AutoPunch = false,
	AutoOrb = false,
	AutoBulletPunch = false,
	AutoSoulAttack = false,

	WalkRun = false,
	AuraToggle = false,

	AutoClickerEnabled = false,
	AutoClickInterval = 0.12,
	AutoClickPosX = nil,
	AutoClickPosY = nil,

	CalcStatIndex = 1,
	CalcGainRaw = "1M",
	CalcCurrentRaw = "0",
	CalcTargetRaw = "1M",

	CalcTpmRaw = "500",
	CalcHoursRaw = "8",

	MoveHold = 0.10,
	DefaultJumpInterval = 0.15,
	JumpInterval = 0.15,
	CustomJumpInterval = false,
	NoClip = false,
	FullBright = false,
	NightMode = false,
	Transparency = 0.05,
}

local AutoFeatureMeta = {
	AutoMove = { label = "Move", keyLabel = "F1", toggleKey = Enum.KeyCode.F1, actionKeys = { Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D } },
	AutoJump = { label = "Jump", keyLabel = "F2", toggleKey = Enum.KeyCode.F2, actionKey = Enum.KeyCode.Space },
	AutoForward = { label = "Forward", keyLabel = "F3", toggleKey = Enum.KeyCode.F3, actionKey = Enum.KeyCode.W },
	AutoSideward = { label = "Sideward", keyLabel = "F4", toggleKey = Enum.KeyCode.F4, actionKeys = { Enum.KeyCode.A, Enum.KeyCode.D } },
	AutoPunch = { label = "Punch", keyLabel = "No Key", toggleKey = nil, actionKey = Enum.KeyCode.C },
	AutoOrb = { label = "Energy Sphere", keyLabel = "F5", toggleKey = Enum.KeyCode.F5, actionKey = Enum.KeyCode.R },
	AutoBulletPunch = { label = "Bullet Punch", keyLabel = "F6", toggleKey = Enum.KeyCode.F6, actionKey = Enum.KeyCode.F },
	AutoSoulAttack = { label = "Soul Attack", keyLabel = "F7", toggleKey = Enum.KeyCode.F7, actionKey = Enum.KeyCode.B },
	WalkRun = { label = "Walk/Run", keyLabel = "No Key", toggleKey = nil, actionKey = Enum.KeyCode.LeftControl },
	AuraToggle = { label = "Aura On/Off", keyLabel = "No Key", toggleKey = nil, actionKey = Enum.KeyCode.X },
}

local OriginalLighting = {
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	FogEnd = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
}

local SavedCollisions = {}

local UIRefs = {
	ToggleButtons = {},
	ToggleRings = {},
	AutoRows = {},
	LiteSettingsRows = {},
	FullOnlySettingsRows = {},
	TabHolders = {},
	TabPages = {},
	TabButtons = {},
	TabGlows = {},
	KeybindButtons = {},
	SkinnableFrames = {},
	ThemedPrimary = {},
	ThemedSurface = {},
	ThemedControl = {},
	ThemedAccentBg = {},
	ThemedAccentStroke = {},
	ThemedText = {},
	ThemedMuted = {},
	YokeLEDs = {},
	NumberSyncFns = {},
	ScrollSyncFns = {},
	MainFrame = nil,
	UiScale = nil,
	FloatingBadgeBtn = nil,
	FloatingRingStroke = nil,
	DeviceModeBtn = nil,
	ThemeBtn = nil,
	StatusLabel = nil,
	ModeFooterLabel = nil,
	CalcUpdateFn = nil,
	ClickCursorFrame = nil,
	ClickCursorLabel = nil,
}

local function currentTheme()
	return THEMES[State.ThemeIndex] or THEMES[1]
end

local function trackConn(conn)
	if conn then
		table.insert(Connections, conn)
	end
	return conn
end

local function addCorner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 6)
	corner.Parent = instance
	return corner
end

local function applySilverStroke(instance, thickness, transparency)
	local t = currentTheme()
	local stroke = instance:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Thickness = thickness or 1.3
	stroke.Transparency = transparency or 0.25
	stroke.Color = t.accent
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = instance
	table.insert(UIRefs.ThemedAccentStroke, stroke)
	return stroke
end

local function registerThemed(instance, role)
	if role == "primary" then
		table.insert(UIRefs.ThemedPrimary, instance)
	elseif role == "surface" then
		table.insert(UIRefs.ThemedSurface, instance)
	elseif role == "control" then
		table.insert(UIRefs.ThemedControl, instance)
	elseif role == "accentBg" then
		table.insert(UIRefs.ThemedAccentBg, instance)
	elseif role == "text" then
		table.insert(UIRefs.ThemedText, instance)
	elseif role == "muted" then
		table.insert(UIRefs.ThemedMuted, instance)
	end
	return instance
end

local function createFlightYokeIcon(parent, size, pos, anchor, zIndex)
	local t = currentTheme()
	local holder = Instance.new("Frame")
	holder.Name = "FlightYokeIcon"
	holder.Size = UDim2.fromOffset(size, size)
	holder.Position = pos or UDim2.fromScale(0.5, 0.5)
	holder.AnchorPoint = anchor or Vector2.new(0.5, 0.5)
	holder.BackgroundColor3 = t.primary
	holder.BorderSizePixel = 0
	holder.ZIndex = zIndex or 6
	holder.Parent = parent
	addCorner(holder, math.max(6, math.floor(size * 0.24)))
	registerThemed(holder, "primary")
	local outerStroke = applySilverStroke(holder, 1.4, 0.2)

	local crossbar = Instance.new("Frame")
	crossbar.Size = UDim2.fromScale(0.68, 0.14)
	crossbar.Position = UDim2.fromScale(0.5, 0.58)
	crossbar.AnchorPoint = Vector2.new(0.5, 0.5)
	crossbar.BackgroundColor3 = t.text
	crossbar.BorderSizePixel = 0
	crossbar.ZIndex = zIndex + 2
	crossbar.Parent = holder
	addCorner(crossbar, 99)
	registerThemed(crossbar, "text")

	local column = Instance.new("Frame")
	column.Size = UDim2.fromScale(0.14, 0.34)
	column.Position = UDim2.fromScale(0.5, 0.72)
	column.AnchorPoint = Vector2.new(0.5, 0.5)
	column.BackgroundColor3 = t.text
	column.BorderSizePixel = 0
	column.ZIndex = zIndex + 1
	column.Parent = holder
	addCorner(column, 3)
	registerThemed(column, "text")

	local leftGrip = Instance.new("Frame")
	leftGrip.Size = UDim2.fromScale(0.16, 0.46)
	leftGrip.Position = UDim2.fromScale(0.20, 0.44)
	leftGrip.AnchorPoint = Vector2.new(0.5, 0.5)
	leftGrip.Rotation = -12
	leftGrip.BackgroundColor3 = t.text
	leftGrip.BorderSizePixel = 0
	leftGrip.ZIndex = zIndex + 2
	leftGrip.Parent = holder
	addCorner(leftGrip, 99)
	registerThemed(leftGrip, "text")

	local rightGrip = Instance.new("Frame")
	rightGrip.Size = UDim2.fromScale(0.16, 0.46)
	rightGrip.Position = UDim2.fromScale(0.80, 0.44)
	rightGrip.AnchorPoint = Vector2.new(0.5, 0.5)
	rightGrip.Rotation = 12
	rightGrip.BackgroundColor3 = t.text
	rightGrip.BorderSizePixel = 0
	rightGrip.ZIndex = zIndex + 2
	rightGrip.Parent = holder
	addCorner(rightGrip, 99)
	registerThemed(rightGrip, "text")

	local hub = Instance.new("Frame")
	hub.Size = UDim2.fromScale(0.32, 0.32)
	hub.Position = UDim2.fromScale(0.5, 0.54)
	hub.AnchorPoint = Vector2.new(0.5, 0.5)
	hub.BackgroundColor3 = t.control
	hub.BorderSizePixel = 0
	hub.ZIndex = zIndex + 3
	hub.Parent = holder
	addCorner(hub, 999)
	registerThemed(hub, "control")
	applySilverStroke(hub, 1.1, 0.25)

	local ledGlow = Instance.new("Frame")
	ledGlow.Name = "YokeLedGlow"
	ledGlow.Size = UDim2.fromScale(0.26, 0.26)
	ledGlow.Position = UDim2.fromScale(0.5, 0.54)
	ledGlow.AnchorPoint = Vector2.new(0.5, 0.5)
	ledGlow.BackgroundColor3 = Color3.fromRGB(220, 232, 245)
	ledGlow.BackgroundTransparency = 0.78
	ledGlow.BorderSizePixel = 0
	ledGlow.ZIndex = zIndex + 4
	ledGlow.Parent = holder
	addCorner(ledGlow, 999)

	local ledCore = Instance.new("Frame")
	ledCore.Name = "YokeLedCore"
	ledCore.Size = UDim2.fromScale(0.14, 0.14)
	ledCore.Position = UDim2.fromScale(0.5, 0.54)
	ledCore.AnchorPoint = Vector2.new(0.5, 0.5)
	ledCore.BackgroundColor3 = t.muted
	ledCore.BorderSizePixel = 0
	ledCore.ZIndex = zIndex + 5
	ledCore.Parent = holder
	addCorner(ledCore, 999)

	table.insert(UIRefs.YokeLEDs, { core = ledCore, glow = ledGlow })
	return holder, outerStroke
end

local function styleToggleButton(stateKey, enabled)
	local t = currentTheme()
	local btn = UIRefs.ToggleButtons[stateKey]
	local rings = UIRefs.ToggleRings[stateKey]
	if btn then
		btn.Text = enabled and "ON" or "OFF"
		btn.BackgroundColor3 = enabled and t.accent or t.control
		btn.TextColor3 = t.text
	end
	if rings then
		if rings.outer then
			rings.outer.Visible = enabled and (State.DeviceMode == "Full")
		end
		if rings.glow then
			rings.glow.BackgroundColor3 = t.accent
			rings.glow.BackgroundTransparency = (enabled and State.DeviceMode == "Full") and 0.75 or 1
		end
	end
end

local function attachDrag(handle, target, onDragStateChanged, onPositionChanged)
	local dragging = false
	local activeInput = nil
	local dragStart = nil
	local startPos = nil
	local moved = false

	trackConn(handle.InputBegan:Connect(function(input)
		if State.ScriptTerminated then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			activeInput = input
			dragStart = input.Position
			startPos = target.Position
		end
	end))

	trackConn(UserInputService.InputChanged:Connect(function(input)
		if State.ScriptTerminated or not dragging or input ~= activeInput then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			if delta.Magnitude > 8 then
				moved = true
			end
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
			if onPositionChanged then
				onPositionChanged(target)
			end
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if dragging and input == activeInput then
			dragging = false
			activeInput = nil
			if onDragStateChanged then
				onDragStateChanged(moved)
			end
		end
	end))
end

local function sendKeyDown(keyCode)
	if State.ScriptTerminated then
		return
	end
	if VirtualInputManager then
		pcall(function()
			VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
		end)
	end
end

local function sendKeyUp(keyCode)
	if VirtualInputManager then
		pcall(function()
			VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
		end)
	end
end

local function tapKey(keyCode, holdTime)
	if State.ScriptTerminated then
		return
	end
	sendKeyDown(keyCode)
	task.wait(holdTime or 0.03)
	sendKeyUp(keyCode)
end

local function holdKey(keyCode, duration)
	if State.ScriptTerminated then
		return
	end
	sendKeyDown(keyCode)
	task.wait(duration)
	sendKeyUp(keyCode)
end

local function getAutoClickCoords()
	local cursor = UIRefs.ClickCursorFrame
	if cursor and cursor.AbsoluteSize.X > 0 then
		local center = cursor.AbsolutePosition + (cursor.AbsoluteSize * 0.5)
		return center.X, center.Y
	end
	if State.AutoClickPosX and State.AutoClickPosY then
		return State.AutoClickPosX, State.AutoClickPosY
	end
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	return vp.X * 0.5, vp.Y * 0.5
end

local function syncClickCursorPosition()
	local cursor = UIRefs.ClickCursorFrame
	if not cursor then
		return
	end
	if State.AutoClickPosX and State.AutoClickPosY then
		cursor.AnchorPoint = Vector2.new(0.5, 0.5)
		cursor.Position = UDim2.fromOffset(State.AutoClickPosX, State.AutoClickPosY)
	else
		cursor.AnchorPoint = Vector2.new(0.5, 0.5)
		cursor.Position = UDim2.fromScale(0.5, 0.5)
	end
end

local function updateClickCursorVisibility()
	local cursor = UIRefs.ClickCursorFrame
	if not cursor then
		return
	end
	cursor.Visible = (not State.ScriptTerminated) and State.AutoClickerEnabled and (not splashActive)
	if cursor.Visible and (State.AutoClickPosX == nil or State.AutoClickPosY == nil) then
		task.defer(function()
			if State.ScriptTerminated then
				return
			end
			if cursor.AbsoluteSize.X > 0 then
				local center = cursor.AbsolutePosition + (cursor.AbsoluteSize * 0.5)
				State.AutoClickPosX = center.X
				State.AutoClickPosY = center.Y
			end
		end)
	end
end

local function triggerAutoClickAtCurrentTarget()
	if State.ScriptTerminated then
		return
	end
	local x, y = getAutoClickCoords()
	State.AutoClickPosX = x
	State.AutoClickPosY = y

	if VirtualInputManager then
		local tapped = false
		if State.DeviceMode == "Lite" and UserInputService.TouchEnabled then
			pcall(function()
				if VirtualInputManager.SendTouchEvent then
					VirtualInputManager:SendTouchEvent(1, Enum.UserInputState.Begin.Value, x, y)
					task.wait(0.02)
					VirtualInputManager:SendTouchEvent(1, Enum.UserInputState.End.Value, x, y)
					tapped = true
				end
			end)
		end
		if not tapped then
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
				task.wait(0.02)
				VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
			end)
		end
	end

	if UIRefs.ClickCursorLabel and not State.ScriptTerminated then
		UIRefs.ClickCursorLabel.Text = "TAP"
		task.delay(0.06, function()
			if not State.ScriptTerminated and UIRefs.ClickCursorLabel and State.AutoClickerEnabled then
				UIRefs.ClickCursorLabel.Text = "DRAG"
			end
		end)
	end
end

local function setCharacterCollisions(enabled)
	local char = LocalPlayer.Character
	if not char then
		return
	end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if not enabled then
				if SavedCollisions[part] == nil then
					SavedCollisions[part] = part.CanCollide
				end
				part.CanCollide = false
			else
				if SavedCollisions[part] ~= nil then
					part.CanCollide = SavedCollisions[part]
				elseif part.Name ~= "HumanoidRootPart" then
					part.CanCollide = true
				end
			end
		end
	end
end

local function parseNumberWithSuffix(raw)
	if type(raw) ~= "string" then
		return nil
	end
	local cleaned = raw:gsub(",", ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
	if cleaned == "" then
		return nil
	end
	local numPart, suffixPart = cleaned:match("^([+-]?%d*%.?%d+)([a-z]*)$")
	if not numPart then
		return nil
	end
	local baseVal = tonumber(numPart)
	if not baseVal then
		return nil
	end
	if suffixPart == "" then
		return baseVal
	end
	local mult = SUFFIX_MULTIPLIERS[suffixPart]
	if not mult then
		return nil
	end
	return baseVal * mult
end

local function formatCompact(val)
	if type(val) ~= "number" or val ~= val then
		return "0"
	end
	if val == math.huge then
		return "INF"
	end
	local absVal = math.abs(val)
	local ordered = {
		{ 1e33, "Dc" },
		{ 1e30, "No" },
		{ 1e27, "Oc" },
		{ 1e24, "Sp" },
		{ 1e21, "Sx" },
		{ 1e18, "Qi" },
		{ 1e15, "Qa" },
		{ 1e12, "T" },
		{ 1e9, "B" },
		{ 1e6, "M" },
		{ 1e3, "K" },
	}
	for _, item in ipairs(ordered) do
		if absVal >= item[1] then
			local formatted = string.format("%.2f", val / item[1]):gsub("%.?0+$", "")
			return formatted .. item[2]
		end
	end
	if absVal >= 100 then
		return string.format("%.0f", val)
	end
	return string.format("%.2f", val):gsub("%.?0+$", "")
end

local function formatDurationShort(totalSeconds)
	if totalSeconds <= 0 or totalSeconds < 1 then
		return "< 1s"
	end

	local secs = math.floor(totalSeconds)
	local days = math.floor(secs / 86400)
	secs = secs % 86400
	local hours = math.floor(secs / 3600)
	secs = secs % 3600
	local mins = math.floor(secs / 60)
	secs = secs % 60

	local parts = {}
	if days > 0 then
		table.insert(parts, days .. "d")
	end
	if hours > 0 then
		table.insert(parts, hours .. "h")
	end
	if mins > 0 then
		table.insert(parts, mins .. "m")
	end
	if secs > 0 or #parts == 0 then
		table.insert(parts, secs .. "s")
	end

	return table.concat(parts, " ")
end

local function anyAutomationActive()
	return State.AutoMove
		or State.AutoJump
		or State.AutoForward
		or State.AutoSideward
		or State.AutoPunch
		or State.AutoOrb
		or State.AutoBulletPunch
		or State.AutoSoulAttack
		or State.WalkRun
		or State.AuraToggle
		or State.AutoClickerEnabled
		or State.NoClip
end

local function applyTheme()
	local t = currentTheme()
	for _, obj in ipairs(UIRefs.ThemedPrimary) do
		if obj and obj.Parent then
			obj.BackgroundColor3 = t.primary
		end
	end
	for _, obj in ipairs(UIRefs.ThemedSurface) do
		if obj and obj.Parent then
			obj.BackgroundColor3 = t.surface
		end
	end
	for _, obj in ipairs(UIRefs.ThemedControl) do
		if obj and obj.Parent then
			obj.BackgroundColor3 = t.control
		end
	end
	for _, obj in ipairs(UIRefs.ThemedAccentBg) do
		if obj and obj.Parent then
			obj.BackgroundColor3 = t.accent
		end
	end
	for _, s in ipairs(UIRefs.ThemedAccentStroke) do
		if s and s.Parent then
			s.Color = t.accent
		end
	end
	for _, obj in ipairs(UIRefs.ThemedText) do
		if obj and obj.Parent then
			if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
				obj.TextColor3 = t.text
			else
				obj.BackgroundColor3 = t.text
			end
		end
	end
	for _, obj in ipairs(UIRefs.ThemedMuted) do
		if obj and obj.Parent then
			if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
				obj.TextColor3 = t.muted
			end
		end
	end

	if UIRefs.ThemeBtn then
		UIRefs.ThemeBtn.Text = t.name .. " >"
		UIRefs.ThemeBtn.BackgroundColor3 = t.control
		UIRefs.ThemeBtn.TextColor3 = t.text
	end

	for tName, btn in pairs(UIRefs.TabButtons) do
		local selected = (tName == State.ActiveTab)
		btn.BackgroundColor3 = selected and t.accent or t.control
		btn.TextColor3 = selected and t.text or t.muted
		local tg = UIRefs.TabGlows[tName]
		if tg then
			tg.glow.BackgroundColor3 = t.accent
			tg.glow.BackgroundTransparency = selected and 0.80 or 1
			tg.bar.BackgroundColor3 = t.text
			tg.bar.Visible = selected
		end
	end

	for stateKey in pairs(UIRefs.ToggleButtons) do
		styleToggleButton(stateKey, State[stateKey] == true)
	end

	local active = anyAutomationActive()
	for _, led in ipairs(UIRefs.YokeLEDs) do
		if led.core and led.core.Parent then
			led.core.BackgroundColor3 = active and Color3.fromRGB(235, 245, 255) or t.muted
		end
		if led.glow and led.glow.Parent then
			led.glow.BackgroundColor3 = active and Color3.fromRGB(210, 230, 255) or t.accent
			led.glow.BackgroundTransparency = active and 0.35 or 0.85
		end
	end

	if UIRefs.FloatingRingStroke then
		UIRefs.FloatingRingStroke.Color = active and Color3.fromRGB(235, 245, 255) or t.accent
	end
end

local function syncAllScrollFrames()
	if State.ScriptTerminated then
		return
	end
	task.defer(function()
		if State.ScriptTerminated then
			return
		end
		for _, syncFn in ipairs(UIRefs.ScrollSyncFns) do
			pcall(syncFn)
		end
	end)
end

local function applyLightingState()
	if State.FullBright then
		Lighting.GlobalShadows = false
		Lighting.Brightness = 3
		Lighting.ClockTime = 14
		Lighting.Ambient = Color3.fromRGB(220, 220, 220)
		Lighting.OutdoorAmbient = Color3.fromRGB(220, 220, 220)
		Lighting.FogEnd = 1e6
	elseif State.NightMode then
		Lighting.GlobalShadows = true
		Lighting.Brightness = 0.35
		Lighting.ClockTime = 0
		Lighting.Ambient = Color3.fromRGB(20, 24, 30)
		Lighting.OutdoorAmbient = Color3.fromRGB(14, 18, 24)
		Lighting.FogEnd = 250
	else
		Lighting.GlobalShadows = OriginalLighting.GlobalShadows
		Lighting.Brightness = OriginalLighting.Brightness
		Lighting.ClockTime = OriginalLighting.ClockTime
		Lighting.Ambient = OriginalLighting.Ambient
		Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
		Lighting.FogEnd = OriginalLighting.FogEnd
	end
end

local function selectTab(tabId)
	if State.ScriptTerminated then
		return
	end
	if State.DeviceMode == "Lite" and tabId == "Calculator" then
		tabId = "AUTO"
	end
	State.ActiveTab = tabId

	for tName, tPage in pairs(UIRefs.TabPages) do
		tPage.Visible = (tName == tabId)
	end
	applyTheme()
	syncAllScrollFrames()
end

local function applyDualModeLayout()
	if State.ScriptTerminated then
		return
	end
	local isLite = (State.DeviceMode == "Lite")

	if isLite then
		State.AutoForward = false
		State.AutoPunch = false
		State.AutoOrb = false
		State.AutoBulletPunch = false
		State.AutoSoulAttack = false
		State.WalkRun = false
		sendKeyUp(AutoFeatureMeta.WalkRun.actionKey)
		walkRunHeld = false
	end

	local visibleTabs = isLite and { "AUTO", "Settings" } or { "AUTO", "Calculator", "Settings" }
	local tabCount = #visibleTabs
	for i, tabName in ipairs(visibleTabs) do
		local holder = UIRefs.TabHolders[tabName]
		if holder then
			holder.Visible = true
			holder.Size = UDim2.new(1 / tabCount, -8, 1, -6)
			holder.Position = UDim2.new((i - 1) / tabCount, 4, 0, 3)
		end
	end
	if UIRefs.TabHolders["Calculator"] then
		UIRefs.TabHolders["Calculator"].Visible = not isLite
	end

	if isLite and State.ActiveTab == "Calculator" then
		selectTab("AUTO")
	else
		selectTab(State.ActiveTab)
	end

	for key, row in pairs(UIRefs.AutoRows) do
		if row then
			row.Visible = (not isLite) or (LITE_AUTO_KEYS[key] == true)
		end
	end

	for _, row in ipairs(UIRefs.FullOnlySettingsRows) do
		if row then
			row.Visible = not isLite
		end
	end
	for _, row in ipairs(UIRefs.LiteSettingsRows) do
		if row then
			row.Visible = true
		end
	end

	if UIRefs.DeviceModeBtn then
		local t = currentTheme()
		UIRefs.DeviceModeBtn.Text = isLite and "Lite" or "Full"
		UIRefs.DeviceModeBtn.BackgroundColor3 = isLite and t.accent or t.control
	end

	if UIRefs.UiScale then
		if isLite then
			local cam = Workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(854, 480)
			local scaleX = (vp.X * 0.88) / BASE_WIDTH
			local scaleY = (vp.Y * 0.84) / BASE_HEIGHT
			UIRefs.UiScale.Scale = math.clamp(math.min(scaleX, scaleY), 0.56, 0.92)
		else
			UIRefs.UiScale.Scale = 1.0
		end
	end

	if UIRefs.ModeFooterLabel then
		UIRefs.ModeFooterLabel.Text = "MODE: " .. (isLite and "LITE" or "FULL")
	end

	if UIRefs.MainFrame and not splashActive then
		UIRefs.MainFrame.Visible = State.Visible and (not State.Minimized)
	end

	if UIRefs.FloatingBadgeBtn then
		UIRefs.FloatingBadgeBtn.Visible = (not splashActive) and (State.Minimized or (not State.Visible))
	end

	updateClickCursorVisibility()
	syncAllScrollFrames()
end

local function refreshAllVisuals()
	if State.ScriptTerminated then
		return
	end
	for keyId, btn in pairs(UIRefs.KeybindButtons) do
		if keyId == "UiToggle" then
			btn.Text = State.ListeningForUiKey and "[Key...]" or ("Key: " .. State.UiToggleKey.Name)
		end
	end

	for _, frame in ipairs(UIRefs.SkinnableFrames) do
		if frame and frame:IsA("GuiObject") then
			frame.BackgroundTransparency = math.clamp(State.Transparency, 0, 0.80)
		end
	end

	for _, syncFn in ipairs(UIRefs.NumberSyncFns) do
		pcall(syncFn)
	end

	if UIRefs.CalcUpdateFn then
		pcall(UIRefs.CalcUpdateFn)
	end

	if UIRefs.StatusLabel then
		UIRefs.StatusLabel.Text = anyAutomationActive() and "STATUS: ACTIVE" or "STATUS: READY"
	end

	applyTheme()
	applyDualModeLayout()
end

local function setDeviceMode(mode)
	if State.ScriptTerminated then
		return
	end
	State.DeviceMode = (mode == "Lite") and "Lite" or "Full"
	if State.DeviceMode == "Full" then
		State.Minimized = false
		State.Visible = true
		if UIRefs.MainFrame and not splashActive then
			UIRefs.MainFrame.Visible = true
		end
	end
	refreshAllVisuals()
end

local function setPanelMinimized(minimized)
	if State.ScriptTerminated then
		return
	end
	State.Minimized = minimized
	State.Visible = not minimized
	if UIRefs.MainFrame and not splashActive then
		UIRefs.MainFrame.Visible = State.Visible
	end
	applyDualModeLayout()
end

local function setPanelVisible(vis)
	if State.ScriptTerminated then
		return
	end
	State.Visible = vis
	State.Minimized = not vis
	if UIRefs.MainFrame and not splashActive then
		UIRefs.MainFrame.Visible = vis
	end
	applyDualModeLayout()
end

local function onStateToggled(stateKey, value)
	if State.ScriptTerminated then
		return
	end
	State[stateKey] = value

	if stateKey == "FullBright" then
		if value then
			State.NightMode = false
		end
		applyLightingState()
	elseif stateKey == "NightMode" then
		if value then
			State.FullBright = false
		end
		applyLightingState()
	elseif stateKey == "WalkRun" and not value then
		sendKeyUp(AutoFeatureMeta.WalkRun.actionKey)
		walkRunHeld = false
	elseif stateKey == "NoClip" then
		setCharacterCollisions(not value)
	elseif stateKey == "AutoClickerEnabled" then
		updateClickCursorVisibility()
	end

	refreshAllVisuals()
end

local function stopAllAutomations()
	State.AutoMove = false
	State.AutoJump = false
	State.AutoForward = false
	State.AutoSideward = false
	State.AutoPunch = false
	State.AutoOrb = false
	State.AutoBulletPunch = false
	State.AutoSoulAttack = false
	State.WalkRun = false
	State.AuraToggle = false
	State.AutoClickerEnabled = false
	State.NoClip = false
	State.ListeningForUiKey = false
	sendKeyUp(AutoFeatureMeta.WalkRun.actionKey)
	walkRunHeld = false
	setCharacterCollisions(true)
	if not State.ScriptTerminated then
		refreshAllVisuals()
	end
end

local function terminateScript()
	if State.ScriptTerminated then
		return
	end
	State.ScriptTerminated = true
	splashToken += 1
	splashActive = false

	stopAllAutomations()
	State.FullBright = false
	State.NightMode = false
	applyLightingState()

	for _, conn in ipairs(Connections) do
		if conn and conn.Connected then
			pcall(function()
				conn:Disconnect()
			end)
		end
	end
	table.clear(Connections)

	if activeSkipBtn and activeSkipBtn.Parent then
		activeSkipBtn:Destroy()
		activeSkipBtn = nil
	end
	if screenGui and screenGui.Parent then
		screenGui:Destroy()
		screenGui = nil
	end
end

screenGui = Instance.new("ScreenGui")
screenGui.Name = "TheAutopilotGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

-- Draggable Auto Clicker Target
local clickCursor = Instance.new("Frame")
clickCursor.Name = "AutoClickerCursor"
clickCursor.AnchorPoint = Vector2.new(0.5, 0.5)
clickCursor.Size = UDim2.fromOffset(54, 54)
clickCursor.Position = UDim2.fromScale(0.5, 0.5)
clickCursor.BackgroundColor3 = currentTheme().primary
clickCursor.BackgroundTransparency = 0.25
clickCursor.BorderSizePixel = 0
clickCursor.Active = true
clickCursor.Visible = false
clickCursor.ZIndex = 70
clickCursor.Parent = screenGui
UIRefs.ClickCursorFrame = clickCursor
addCorner(clickCursor, 999)
registerThemed(clickCursor, "primary")
applySilverStroke(clickCursor, 2, 0.1)

local cursorInner = Instance.new("Frame")
cursorInner.Size = UDim2.fromOffset(10, 10)
cursorInner.Position = UDim2.fromScale(0.5, 0.5)
cursorInner.AnchorPoint = Vector2.new(0.5, 0.5)
cursorInner.BackgroundColor3 = currentTheme().text
cursorInner.BorderSizePixel = 0
cursorInner.ZIndex = 71
cursorInner.Parent = clickCursor
addCorner(cursorInner, 999)
registerThemed(cursorInner, "text")

local cursorLabel = Instance.new("TextLabel")
cursorLabel.Size = UDim2.new(1, 24, 0, 16)
cursorLabel.Position = UDim2.new(0.5, 0, 1, 4)
cursorLabel.AnchorPoint = Vector2.new(0.5, 0)
cursorLabel.BackgroundColor3 = currentTheme().surface
cursorLabel.BackgroundTransparency = 0.15
cursorLabel.Text = "DRAG"
cursorLabel.TextColor3 = currentTheme().text
cursorLabel.Font = FONT_TITLE
cursorLabel.TextSize = 10
cursorLabel.ZIndex = 71
cursorLabel.Parent = clickCursor
UIRefs.ClickCursorLabel = cursorLabel
addCorner(cursorLabel, 4)
registerThemed(cursorLabel, "surface")
registerThemed(cursorLabel, "text")

attachDrag(clickCursor, clickCursor, nil, function(target)
	local center = target.AbsolutePosition + (target.AbsoluteSize * 0.5)
	State.AutoClickPosX = center.X
	State.AutoClickPosY = center.Y
end)

-- Floating Yoke Badge
local floatingBtn = Instance.new("TextButton")
floatingBtn.Name = "FloatingAutopilotBtn"
floatingBtn.Size = UDim2.fromOffset(60, 60)
floatingBtn.Position = UDim2.new(0, 18, 0.5, -30)
floatingBtn.BackgroundColor3 = currentTheme().surface
floatingBtn.Text = ""
floatingBtn.AutoButtonColor = false
floatingBtn.Visible = false
floatingBtn.ZIndex = 30
floatingBtn.Parent = screenGui
UIRefs.FloatingBadgeBtn = floatingBtn
addCorner(floatingBtn, 16)
registerThemed(floatingBtn, "surface")
local floatingStroke = applySilverStroke(floatingBtn, 2, 0.1)
UIRefs.FloatingRingStroke = floatingStroke

createFlightYokeIcon(floatingBtn, 50, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 31)

local floatingDragged = false
attachDrag(floatingBtn, floatingBtn, function(didMove)
	floatingDragged = didMove
end)

floatingBtn.MouseButton1Click:Connect(function()
	if floatingDragged then
		floatingDragged = false
		return
	end
	setPanelMinimized(false)
end)

-- Main Frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainPanel"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Size = UDim2.fromOffset(BASE_WIDTH, BASE_HEIGHT)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.BackgroundColor3 = currentTheme().primary
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Visible = false
mainFrame.ZIndex = 5
mainFrame.Parent = screenGui
UIRefs.MainFrame = mainFrame
table.insert(UIRefs.SkinnableFrames, mainFrame)
registerThemed(mainFrame, "primary")
addCorner(mainFrame, 14)
applySilverStroke(mainFrame, 2, 0.15)

local uiScale = Instance.new("UIScale")
uiScale.Scale = 1.0
uiScale.Parent = mainFrame
UIRefs.UiScale = uiScale

-- Header (No subtitle, title vertically centered)
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, -24, 0, 62)
header.Position = UDim2.fromOffset(12, 12)
header.BackgroundColor3 = currentTheme().surface
header.BorderSizePixel = 0
header.ZIndex = 7
header.Parent = mainFrame
registerThemed(header, "surface")
addCorner(header, 9)
applySilverStroke(header, 1.2, 0.3)
attachDrag(header, mainFrame)

createFlightYokeIcon(header, 44, UDim2.fromOffset(32, 31), Vector2.new(0.5, 0.5), 8)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -156, 1, 0)
titleLabel.Position = UDim2.fromOffset(64, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "The Autopilot"
titleLabel.TextColor3 = currentTheme().text
titleLabel.Font = FONT_TITLE
titleLabel.TextSize = 21
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextYAlignment = Enum.TextYAlignment.Center
titleLabel.ZIndex = 8
titleLabel.Parent = header
registerThemed(titleLabel, "text")

local minBtn = Instance.new("TextButton")
minBtn.Name = "MinimizeButton"
minBtn.Size = UDim2.fromOffset(32, 32)
minBtn.Position = UDim2.new(1, -80, 0.5, -16)
minBtn.BackgroundColor3 = currentTheme().control
minBtn.BorderSizePixel = 0
minBtn.Text = "—"
minBtn.TextColor3 = currentTheme().text
minBtn.Font = FONT_TITLE
minBtn.TextSize = 15
minBtn.ZIndex = 8
minBtn.Parent = header
registerThemed(minBtn, "control")
registerThemed(minBtn, "text")
addCorner(minBtn, 6)
applySilverStroke(minBtn, 1.1, 0.3)
minBtn.MouseButton1Click:Connect(function()
	setPanelMinimized(true)
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.Size = UDim2.fromOffset(32, 32)
closeBtn.Position = UDim2.new(1, -42, 0.5, -16)
closeBtn.BackgroundColor3 = currentTheme().control
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = currentTheme().text
closeBtn.Font = FONT_TITLE
closeBtn.TextSize = 14
closeBtn.ZIndex = 8
closeBtn.Parent = header
registerThemed(closeBtn, "control")
registerThemed(closeBtn, "text")
addCorner(closeBtn, 6)
applySilverStroke(closeBtn, 1.1, 0.3)
closeBtn.MouseButton1Click:Connect(function()
	setPanelVisible(false)
end)

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(1, -24, 0, 40)
tabBar.Position = UDim2.fromOffset(12, 82)
tabBar.BackgroundColor3 = currentTheme().surface
tabBar.BorderSizePixel = 0
tabBar.ZIndex = 7
tabBar.Parent = mainFrame
registerThemed(tabBar, "surface")
addCorner(tabBar, 9)
applySilverStroke(tabBar, 1.1, 0.35)

local function createTabButton(tabId, displayText, index, total)
	local t = currentTheme()
	local widthScale = 1 / total
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(widthScale, -8, 1, -6)
	holder.Position = UDim2.new((index - 1) * widthScale, 4, 0, 3)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 8
	holder.Parent = tabBar

	local glow = Instance.new("Frame")
	glow.Size = UDim2.new(1, 4, 1, 4)
	glow.Position = UDim2.fromScale(0.5, 0.5)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.BackgroundColor3 = t.accent
	glow.BackgroundTransparency = 1
	glow.BorderSizePixel = 0
	glow.ZIndex = 7
	glow.Parent = holder
	addCorner(glow, 8)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromScale(1, 1)
	btn.BackgroundColor3 = t.control
	btn.BorderSizePixel = 0
	btn.Text = displayText
	btn.TextColor3 = t.muted
	btn.Font = FONT_TITLE
	btn.TextSize = 14
	btn.ZIndex = 9
	btn.Parent = holder
	addCorner(btn, 6)

	local underline = Instance.new("Frame")
	underline.Name = "ActiveBar"
	underline.Size = UDim2.new(0.7, 0, 0, 2)
	underline.Position = UDim2.new(0.15, 0, 1, -3)
	underline.BackgroundColor3 = t.text
	underline.BorderSizePixel = 0
	underline.Visible = false
	underline.ZIndex = 10
	underline.Parent = btn
	addCorner(underline, 1)

	local page = Instance.new("ScrollingFrame")
	page.Name = tabId .. "Page"
	page.Size = UDim2.new(1, -24, 1, -170)
	page.Position = UDim2.fromOffset(12, 130)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 6
	page.ScrollBarImageColor3 = t.accent
	page.ScrollingDirection = Enum.ScrollingDirection.Y
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.fromOffset(0, 1)
	page.ClipsDescendants = true
	page.Visible = false
	page.ZIndex = 8
	page.Parent = mainFrame

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = page

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 3)
	pad.PaddingBottom = UDim.new(0, 24)
	pad.Parent = page

	local function syncCanvas()
		local y = listLayout.AbsoluteContentSize.Y + 28
		page.CanvasSize = UDim2.fromOffset(0, math.max(y, page.AbsoluteSize.Y + 1))
	end
	trackConn(listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCanvas))
	table.insert(UIRefs.ScrollSyncFns, syncCanvas)

	UIRefs.TabHolders[tabId] = holder
	UIRefs.TabPages[tabId] = page
	UIRefs.TabButtons[tabId] = btn
	UIRefs.TabGlows[tabId] = { glow = glow, bar = underline }

	btn.MouseButton1Click:Connect(function()
		selectTab(tabId)
	end)

	return page
end

local function addSectionHeader(parent, text, order)
	local t = currentTheme()
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -10, 0, 24)
	holder.BackgroundTransparency = 1
	holder.LayoutOrder = order
	holder.Parent = parent

	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(4, 15)
	bar.Position = UDim2.fromOffset(2, 4)
	bar.BackgroundColor3 = t.accent
	bar.BorderSizePixel = 0
	bar.Parent = holder
	addCorner(bar, 2)
	registerThemed(bar, "accentBg")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -14, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text:upper()
	lbl.TextColor3 = t.text
	lbl.Font = FONT_TITLE
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = holder
	registerThemed(lbl, "text")
end

local function createConcentricToggle(parent, stateKey)
	local t = currentTheme()
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(94, 40)
	holder.Position = UDim2.new(1, -100, 0.5, -20)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local glow = Instance.new("Frame")
	glow.Size = UDim2.new(1, 4, 1, 4)
	glow.Position = UDim2.fromScale(0.5, 0.5)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.BackgroundColor3 = t.accent
	glow.BackgroundTransparency = 1
	glow.BorderSizePixel = 0
	glow.Parent = holder
	addCorner(glow, 10)

	local outerRing = Instance.new("Frame")
	outerRing.Size = UDim2.new(1, 2, 1, 2)
	outerRing.Position = UDim2.fromScale(0.5, 0.5)
	outerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	outerRing.BackgroundTransparency = 1
	outerRing.Visible = false
	outerRing.Parent = holder
	addCorner(outerRing, 9)
	applySilverStroke(outerRing, 1, 0.4)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(82, 28)
	btn.Position = UDim2.fromScale(0.5, 0.5)
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.BackgroundColor3 = t.control
	btn.BorderSizePixel = 0
	btn.Text = "OFF"
	btn.TextColor3 = t.text
	btn.Font = FONT_TITLE
	btn.TextSize = 12
	btn.Parent = holder
	addCorner(btn, 6)
	applySilverStroke(btn, 1, 0.35)

	UIRefs.ToggleButtons[stateKey] = btn
	UIRefs.ToggleRings[stateKey] = { outer = outerRing, glow = glow }
	return btn
end

local function addAutoFeatureRow(parent, stateKey, order)
	local t = currentTheme()
	local meta = AutoFeatureMeta[stateKey]

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.54, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = meta.label
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	local keyLbl = Instance.new("TextLabel")
	keyLbl.Size = UDim2.fromOffset(76, 26)
	keyLbl.Position = UDim2.new(1, -184, 0.5, -13)
	keyLbl.BackgroundColor3 = t.primary
	keyLbl.BorderSizePixel = 0
	keyLbl.Text = meta.keyLabel
	keyLbl.TextColor3 = t.muted
	keyLbl.Font = FONT_BODY
	keyLbl.TextSize = 12
	keyLbl.Parent = row
	registerThemed(keyLbl, "primary")
	registerThemed(keyLbl, "muted")
	addCorner(keyLbl, 5)
	applySilverStroke(keyLbl, 1, 0.55)

	local btn = createConcentricToggle(row, stateKey)
	btn.MouseButton1Click:Connect(function()
		onStateToggled(stateKey, not State[stateKey])
	end)

	UIRefs.AutoRows[stateKey] = row
	return row
end

local function addToggleRow(parent, labelText, stateKey, order, liteEligible, keyTag)
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.54, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	if keyTag then
		local keyLbl = Instance.new("TextLabel")
		keyLbl.Size = UDim2.fromOffset(76, 26)
		keyLbl.Position = UDim2.new(1, -184, 0.5, -13)
		keyLbl.BackgroundColor3 = t.primary
		keyLbl.BorderSizePixel = 0
		keyLbl.Text = keyTag
		keyLbl.TextColor3 = t.muted
		keyLbl.Font = FONT_BODY
		keyLbl.TextSize = 12
		keyLbl.Parent = row
		registerThemed(keyLbl, "primary")
		registerThemed(keyLbl, "muted")
		addCorner(keyLbl, 5)
		applySilverStroke(keyLbl, 1, 0.55)
	end

	local btn = createConcentricToggle(row, stateKey)
	btn.MouseButton1Click:Connect(function()
		onStateToggled(stateKey, not State[stateKey])
	end)

	if liteEligible then
		table.insert(UIRefs.LiteSettingsRows, row)
	else
		table.insert(UIRefs.FullOnlySettingsRows, row)
	end
	return row
end

local function addEditableNumberRow(parent, labelText, getValueFn, setValueFn, stepAmount, minVal, maxVal, formatTextFn, parseInputFn, order, liteEligible)
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.50, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	local minusBtn = Instance.new("TextButton")
	minusBtn.Size = UDim2.fromOffset(30, 28)
	minusBtn.Position = UDim2.new(1, -166, 0.5, -14)
	minusBtn.BackgroundColor3 = t.control
	minusBtn.BorderSizePixel = 0
	minusBtn.Text = "-"
	minusBtn.TextColor3 = t.text
	minusBtn.Font = FONT_TITLE
	minusBtn.TextSize = 15
	minusBtn.Parent = row
	registerThemed(minusBtn, "control")
	registerThemed(minusBtn, "text")
	addCorner(minusBtn, 5)
	applySilverStroke(minusBtn, 1, 0.4)

	local box = Instance.new("TextBox")
	box.Size = UDim2.fromOffset(94, 28)
	box.Position = UDim2.new(1, -130, 0.5, -14)
	box.BackgroundColor3 = t.primary
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Text = formatTextFn(getValueFn())
	box.TextColor3 = t.text
	box.Font = FONT_BODY
	box.TextSize = 13
	box.Parent = row
	registerThemed(box, "primary")
	registerThemed(box, "text")
	addCorner(box, 5)
	applySilverStroke(box, 1, 0.45)

	local plusBtn = Instance.new("TextButton")
	plusBtn.Size = UDim2.fromOffset(30, 28)
	plusBtn.Position = UDim2.new(1, -32, 0.5, -14)
	plusBtn.BackgroundColor3 = t.accent
	plusBtn.BorderSizePixel = 0
	plusBtn.Text = "+"
	plusBtn.TextColor3 = t.text
	plusBtn.Font = FONT_TITLE
	plusBtn.TextSize = 15
	plusBtn.Parent = row
	registerThemed(plusBtn, "accentBg")
	registerThemed(plusBtn, "text")
	addCorner(plusBtn, 5)

	local function syncBox()
		box.Text = formatTextFn(getValueFn())
	end

	local function applyClamped(num)
		local clamped = math.clamp(num, minVal, maxVal)
		setValueFn(clamped)
		syncBox()
	end

	minusBtn.MouseButton1Click:Connect(function()
		applyClamped(getValueFn() - stepAmount)
	end)

	plusBtn.MouseButton1Click:Connect(function()
		applyClamped(getValueFn() + stepAmount)
	end)

	box.FocusLost:Connect(function()
		local parsed = parseInputFn(box.Text)
		if parsed then
			applyClamped(parsed)
		else
			syncBox()
		end
	end)

	table.insert(UIRefs.NumberSyncFns, syncBox)
	if liteEligible then
		table.insert(UIRefs.LiteSettingsRows, row)
	else
		table.insert(UIRefs.FullOnlySettingsRows, row)
	end
	return row
end

local function addCalcInputRow(parent, labelText, initialText, placeholderText, onChangedFn, order)
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.54, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.43, -10, 0, 28)
	box.Position = UDim2.new(0.56, 0, 0.5, -14)
	box.BackgroundColor3 = t.primary
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.PlaceholderText = placeholderText or ""
	box.PlaceholderColor3 = t.muted
	box.Text = initialText
	box.TextColor3 = t.text
	box.Font = FONT_BODY
	box.TextSize = 13
	box.Parent = row
	registerThemed(box, "primary")
	registerThemed(box, "text")
	addCorner(box, 5)
	applySilverStroke(box, 1, 0.45)

	box.FocusLost:Connect(function()
		onChangedFn(box.Text)
		if UIRefs.CalcUpdateFn then
			pcall(UIRefs.CalcUpdateFn)
		end
	end)

	return box
end

-- Tabs
local autoPage = createTabButton("AUTO", "AUTO", 1, 3)
local calcPage = createTabButton("Calculator", "CALCULATOR", 2, 3)
local settingsPage = createTabButton("Settings", "SETTINGS", 3, 3)

-- AUTO Tab
addSectionHeader(autoPage, "Movements", 1)
addAutoFeatureRow(autoPage, "AutoMove", 2)
addAutoFeatureRow(autoPage, "AutoJump", 3)
addAutoFeatureRow(autoPage, "AutoForward", 4)
addAutoFeatureRow(autoPage, "AutoSideward", 5)

addSectionHeader(autoPage, "Combat", 6)
addAutoFeatureRow(autoPage, "AutoPunch", 7)
addAutoFeatureRow(autoPage, "AutoOrb", 8)
addAutoFeatureRow(autoPage, "AutoBulletPunch", 9)
addAutoFeatureRow(autoPage, "AutoSoulAttack", 10)

addSectionHeader(autoPage, "Toggles", 11)
addAutoFeatureRow(autoPage, "WalkRun", 12)
addAutoFeatureRow(autoPage, "AuraToggle", 13)

-- CALCULATOR Tab (Quick Mode Stat Calculator + Token Per Minute Calculator)
addSectionHeader(calcPage, "Quick Mode Stat Calculator", 1)

local statSelectorBtn = nil
do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 2
	row.Parent = calcPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.45, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Stat"
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	registerThemed(lbl, "text")

	statSelectorBtn = Instance.new("TextButton")
	statSelectorBtn.Size = UDim2.new(0.51, -10, 0, 28)
	statSelectorBtn.Position = UDim2.new(0.48, 0, 0.5, -14)
	statSelectorBtn.BackgroundColor3 = t.control
	statSelectorBtn.BorderSizePixel = 0
	statSelectorBtn.Text = STAT_LIST[State.CalcStatIndex] .. " >"
	statSelectorBtn.TextColor3 = t.text
	statSelectorBtn.Font = FONT_TITLE
	statSelectorBtn.TextSize = 13
	statSelectorBtn.Parent = row
	registerThemed(statSelectorBtn, "control")
	registerThemed(statSelectorBtn, "text")
	addCorner(statSelectorBtn, 5)
	applySilverStroke(statSelectorBtn, 1, 0.35)

	statSelectorBtn.MouseButton1Click:Connect(function()
		State.CalcStatIndex = (State.CalcStatIndex % #STAT_LIST) + 1
		if UIRefs.CalcUpdateFn then
			pcall(UIRefs.CalcUpdateFn)
		end
	end)
end

addCalcInputRow(calcPage, "Gain Per Tick (With Presence)", State.CalcGainRaw, "e.g. 1M, 250K", function(txt)
	State.CalcGainRaw = txt
end, 3)

addCalcInputRow(calcPage, "Current Stat", State.CalcCurrentRaw, "0", function(txt)
	State.CalcCurrentRaw = txt
end, 4)

addCalcInputRow(calcPage, "Target Stat", State.CalcTargetRaw, "e.g. 1M, 1Qa, 1Sx", function(txt)
	State.CalcTargetRaw = txt
end, 5)

local statResultLabel = nil
do
	local t = currentTheme()
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -10, 0, 128)
	card.BackgroundColor3 = t.surface
	card.BorderSizePixel = 0
	card.LayoutOrder = 6
	card.Parent = calcPage
	registerThemed(card, "surface")
	addCorner(card, 8)
	applySilverStroke(card, 1.4, 0.25)

	statResultLabel = Instance.new("TextLabel")
	statResultLabel.Size = UDim2.new(1, -20, 1, -14)
	statResultLabel.Position = UDim2.fromOffset(10, 7)
	statResultLabel.BackgroundTransparency = 1
	statResultLabel.Text = "Calculating..."
	statResultLabel.TextColor3 = t.text
	statResultLabel.Font = FONT_BODY
	statResultLabel.TextSize = 13
	statResultLabel.TextWrapped = true
	statResultLabel.TextXAlignment = Enum.TextXAlignment.Left
	statResultLabel.TextYAlignment = Enum.TextYAlignment.Top
	statResultLabel.Parent = card
	registerThemed(statResultLabel, "text")
end

addSectionHeader(calcPage, "Token Per Minute (TPM) Calculator", 7)

addCalcInputRow(calcPage, "Tokens Per Minute (TPM)", State.CalcTpmRaw, "e.g. 500, 1.2K", function(txt)
	State.CalcTpmRaw = txt
end, 8)

addCalcInputRow(calcPage, "Hours to AFK", State.CalcHoursRaw, "e.g. 8", function(txt)
	State.CalcHoursRaw = txt
end, 9)

local tpmResultLabel = nil
do
	local t = currentTheme()
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -10, 0, 88)
	card.BackgroundColor3 = t.surface
	card.BorderSizePixel = 0
	card.LayoutOrder = 10
	card.Parent = calcPage
	registerThemed(card, "surface")
	addCorner(card, 8)
	applySilverStroke(card, 1.4, 0.25)

	tpmResultLabel = Instance.new("TextLabel")
	tpmResultLabel.Size = UDim2.new(1, -20, 1, -14)
	tpmResultLabel.Position = UDim2.fromOffset(10, 7)
	tpmResultLabel.BackgroundTransparency = 1
	tpmResultLabel.Text = "Calculating..."
	tpmResultLabel.TextColor3 = t.text
	tpmResultLabel.Font = FONT_BODY
	tpmResultLabel.TextSize = 13
	tpmResultLabel.TextWrapped = true
	tpmResultLabel.TextXAlignment = Enum.TextXAlignment.Left
	tpmResultLabel.TextYAlignment = Enum.TextYAlignment.Center
	tpmResultLabel.Parent = card
	registerThemed(tpmResultLabel, "text")
end

UIRefs.CalcUpdateFn = function()
	local statName = STAT_LIST[State.CalcStatIndex] or "FS/BT/PP"
	if statSelectorBtn then
		statSelectorBtn.Text = statName .. " >"
	end

	local tickSeconds = STAT_TICK_SECONDS[statName] or 0.72
	local ticksPerSec = 1 / tickSeconds
	local gainPerTick = parseNumberWithSuffix(State.CalcGainRaw)
	local currentStat = parseNumberWithSuffix(State.CalcCurrentRaw) or 0
	local targetStat = parseNumberWithSuffix(State.CalcTargetRaw) or 0

	if statResultLabel then
		if not gainPerTick or gainPerTick <= 0 then
			statResultLabel.Text = string.format("[%s  %.2fs/t  %.2f t/s]\nEnter A Valid Positive Gain Per Tick (e.g. 1M, 500K, 10T).", statName, tickSeconds, ticksPerSec)
		else
			local remaining = math.max(0, targetStat - currentStat)
			local ticksNeeded = (remaining > 0) and math.ceil(remaining / gainPerTick) or 0
			local totalSeconds = ticksNeeded * tickSeconds

			local perSecond = gainPerTick / tickSeconds
			local perMinute = perSecond * 60
			local perHour = perSecond * 3600

			statResultLabel.Text = string.format(
				"[%s  %.2fs/t  %.2f t/s]  Time: %s\nPer Tick: +%s  |  Per Second: %s  |  Per Minute: %s\nPer Hour: %s  |  Remaining: %s  |  Ticks Needed: %s",
				statName,
				tickSeconds,
				ticksPerSec,
				formatDurationShort(totalSeconds),
				formatCompact(gainPerTick),
				formatCompact(perSecond),
				formatCompact(perMinute),
				formatCompact(perHour),
				formatCompact(remaining),
				formatCompact(ticksNeeded)
			)
		end
	end

	local tpm = parseNumberWithSuffix(State.CalcTpmRaw)
	local hours = parseNumberWithSuffix(State.CalcHoursRaw)
	if tpmResultLabel then
		if not tpm or tpm < 0 or not hours or hours < 0 then
			tpmResultLabel.Text = "Enter valid non-negative numbers for TPM and Hours (e.g., 500 TPM and 8 hours)."
		else
			local perHour = tpm * 60
			local totalTokens = perHour * hours
			tpmResultLabel.Text = string.format(
				"Tokens / Hour:  %s  (%s x 60)\nTotal (%s hr):  %s tokens",
				formatCompact(perHour),
				formatCompact(tpm),
				formatCompact(hours),
				formatCompact(totalTokens)
			)
		end
	end
end

-- SETTINGS Tab
addSectionHeader(settingsPage, "Settings", 1)

-- Theme Picker
do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 2
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)
	table.insert(UIRefs.LiteSettingsRows, row)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.55, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Theme (10 Presets)"
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	registerThemed(lbl, "text")

	local themeBtn = Instance.new("TextButton")
	themeBtn.Size = UDim2.fromOffset(130, 28)
	themeBtn.Position = UDim2.new(1, -140, 0.5, -14)
	themeBtn.BackgroundColor3 = t.control
	themeBtn.BorderSizePixel = 0
	themeBtn.Text = t.name .. " >"
	themeBtn.TextColor3 = t.text
	themeBtn.Font = FONT_TITLE
	themeBtn.TextSize = 13
	themeBtn.Parent = row
	addCorner(themeBtn, 5)
	applySilverStroke(themeBtn, 1, 0.35)
	UIRefs.ThemeBtn = themeBtn

	themeBtn.MouseButton1Click:Connect(function()
		State.ThemeIndex = (State.ThemeIndex % #THEMES) + 1
		applyTheme()
	end)
end

-- Device Mode
do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 3
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)
	table.insert(UIRefs.LiteSettingsRows, row)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.58, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Device Mode (Full / Lite)"
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	registerThemed(lbl, "text")

	local modeBtn = Instance.new("TextButton")
	modeBtn.Size = UDim2.fromOffset(110, 28)
	modeBtn.Position = UDim2.new(1, -120, 0.5, -14)
	modeBtn.BackgroundColor3 = t.control
	modeBtn.BorderSizePixel = 0
	modeBtn.Text = State.DeviceMode
	modeBtn.TextColor3 = t.text
	modeBtn.Font = FONT_TITLE
	modeBtn.TextSize = 13
	modeBtn.Parent = row
	registerThemed(modeBtn, "text")
	addCorner(modeBtn, 5)
	applySilverStroke(modeBtn, 1, 0.35)
	UIRefs.DeviceModeBtn = modeBtn

	modeBtn.MouseButton1Click:Connect(function()
		setDeviceMode((State.DeviceMode == "Full") and "Lite" or "Full")
	end)
end

addToggleRow(settingsPage, "Auto Clicker (Cursor)", "AutoClickerEnabled", 4, true)

addEditableNumberRow(
	settingsPage,
	"Auto Click Interval",
	function() return State.AutoClickInterval end,
	function(v) State.AutoClickInterval = tonumber(string.format("%.2f", v)) or v end,
	0.02,
	0.03,
	5.00,
	function(v) return string.format("%.2fs", v) end,
	function(txt)
		local cleaned = txt:gsub("s", ""):gsub("^%s+", ""):gsub("%s+$", "")
		return tonumber(cleaned)
	end,
	5,
	true
)

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 6
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)
	table.insert(UIRefs.LiteSettingsRows, row)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.62, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Auto Clicker Cursor Position"
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	local centerBtn = Instance.new("TextButton")
	centerBtn.Size = UDim2.fromOffset(110, 28)
	centerBtn.Position = UDim2.new(1, -120, 0.5, -14)
	centerBtn.BackgroundColor3 = t.control
	centerBtn.BorderSizePixel = 0
	centerBtn.Text = "Center"
	centerBtn.TextColor3 = t.text
	centerBtn.Font = FONT_TITLE
	centerBtn.TextSize = 12
	centerBtn.Parent = row
	registerThemed(centerBtn, "control")
	registerThemed(centerBtn, "text")
	addCorner(centerBtn, 5)
	applySilverStroke(centerBtn, 1, 0.35)

	centerBtn.MouseButton1Click:Connect(function()
		State.AutoClickPosX = nil
		State.AutoClickPosY = nil
		syncClickCursorPosition()
		updateClickCursorVisibility()
	end)
end

addEditableNumberRow(
	settingsPage,
	"Move Hold",
	function() return State.MoveHold end,
	function(v) State.MoveHold = tonumber(string.format("%.2f", v)) or v end,
	0.05,
	0.05,
	3.00,
	function(v) return string.format("%.2fs", v) end,
	function(txt)
		local cleaned = txt:gsub("s", ""):gsub("^%s+", ""):gsub("%s+$", "")
		return tonumber(cleaned)
	end,
	7,
	true
)

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 8
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)
	table.insert(UIRefs.LiteSettingsRows, row)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.44, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Jump Interval (Def 0.15s)"
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	local box = Instance.new("TextBox")
	box.Size = UDim2.fromOffset(78, 28)
	box.Position = UDim2.new(1, -200, 0.5, -14)
	box.BackgroundColor3 = t.primary
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Text = string.format("%.2fs", State.JumpInterval)
	box.TextColor3 = t.text
	box.Font = FONT_BODY
	box.TextSize = 13
	box.Parent = row
	registerThemed(box, "primary")
	registerThemed(box, "text")
	addCorner(box, 5)
	applySilverStroke(box, 1, 0.45)

	local okBtn = Instance.new("TextButton")
	okBtn.Size = UDim2.fromOffset(42, 28)
	okBtn.Position = UDim2.new(1, -116, 0.5, -14)
	okBtn.BackgroundColor3 = t.control
	okBtn.BorderSizePixel = 0
	okBtn.Text = "OK"
	okBtn.TextColor3 = t.text
	okBtn.Font = FONT_TITLE
	okBtn.TextSize = 12
	okBtn.Parent = row
	registerThemed(okBtn, "control")
	registerThemed(okBtn, "text")
	addCorner(okBtn, 5)
	applySilverStroke(okBtn, 1, 0.35)

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Size = UDim2.fromOffset(66, 28)
	toggleBtn.Position = UDim2.new(1, -68, 0.5, -14)
	toggleBtn.BackgroundColor3 = t.control
	toggleBtn.BorderSizePixel = 0
	toggleBtn.Text = "OFF"
	toggleBtn.TextColor3 = t.text
	toggleBtn.Font = FONT_TITLE
	toggleBtn.TextSize = 12
	toggleBtn.Parent = row
	registerThemed(toggleBtn, "text")
	addCorner(toggleBtn, 5)

	local function syncJumpIntervalUI()
		local cur = currentTheme()
		box.Text = string.format("%.2fs", State.JumpInterval)
		toggleBtn.Text = State.CustomJumpInterval and "ON" or "OFF"
		toggleBtn.BackgroundColor3 = State.CustomJumpInterval and cur.accent or cur.control
	end

	local function commitJumpInterval()
		local cleaned = box.Text:gsub("s", ""):gsub("^%s+", ""):gsub("%s+$", "")
		local parsed = tonumber(cleaned)
		if parsed then
			State.JumpInterval = tonumber(string.format("%.2f", math.clamp(parsed, 0.05, 5.00))) or State.DefaultJumpInterval
		end
		syncJumpIntervalUI()
	end

	okBtn.MouseButton1Click:Connect(commitJumpInterval)
	box.FocusLost:Connect(commitJumpInterval)

	toggleBtn.MouseButton1Click:Connect(function()
		State.CustomJumpInterval = not State.CustomJumpInterval
		syncJumpIntervalUI()
	end)

	table.insert(UIRefs.NumberSyncFns, syncJumpIntervalUI)
end

addToggleRow(settingsPage, "No Clip", "NoClip", 9, true, State.NoClipKey.Name)
addToggleRow(settingsPage, "Full Bright", "FullBright", 10, true)
addToggleRow(settingsPage, "Night Mode", "NightMode", 11, true)

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 12
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)
	table.insert(UIRefs.FullOnlySettingsRows, row)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.55, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "UI Toggle"
	lbl.TextColor3 = t.text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	registerThemed(lbl, "text")

	local keyBtn = Instance.new("TextButton")
	keyBtn.Size = UDim2.fromOffset(138, 28)
	keyBtn.Position = UDim2.new(1, -148, 0.5, -14)
	keyBtn.BackgroundColor3 = t.control
	keyBtn.BorderSizePixel = 0
	keyBtn.Text = "Key: " .. State.UiToggleKey.Name
	keyBtn.TextColor3 = t.text
	keyBtn.Font = FONT_TITLE
	keyBtn.TextSize = 12
	keyBtn.Parent = row
	registerThemed(keyBtn, "control")
	registerThemed(keyBtn, "text")
	addCorner(keyBtn, 5)
	applySilverStroke(keyBtn, 1, 0.35)

	UIRefs.KeybindButtons["UiToggle"] = keyBtn
	keyBtn.MouseButton1Click:Connect(function()
		State.ListeningForUiKey = not State.ListeningForUiKey
		refreshAllVisuals()
	end)
end

addEditableNumberRow(
	settingsPage,
	"Panel Transparency",
	function() return math.round(State.Transparency * 100) end,
	function(v)
		State.Transparency = math.clamp(v / 100, 0, 0.80)
		refreshAllVisuals()
	end,
	5,
	0,
	80,
	function(v) return tostring(math.round(v)) .. "%" end,
	function(txt)
		local cleaned = txt:gsub("%%", ""):gsub("^%s+", ""):gsub("%s+$", "")
		return tonumber(cleaned)
	end,
	13,
	false
)

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 46)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 14
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)
	table.insert(UIRefs.FullOnlySettingsRows, row)

	local copyBtn = Instance.new("TextButton")
	copyBtn.Size = UDim2.new(1, -16, 0, 32)
	copyBtn.Position = UDim2.fromOffset(8, 7)
	copyBtn.BackgroundColor3 = t.control
	copyBtn.BorderSizePixel = 0
	copyBtn.Text = "Copy Wiki Link (superpowertrainingsimulator.wiki)"
	copyBtn.TextColor3 = t.text
	copyBtn.Font = FONT_TITLE
	copyBtn.TextSize = 13
	copyBtn.Parent = row
	registerThemed(copyBtn, "control")
	registerThemed(copyBtn, "text")
	addCorner(copyBtn, 6)
	applySilverStroke(copyBtn, 1, 0.35)

	copyBtn.MouseButton1Click:Connect(function()
		if CopyToClipboard then
			pcall(function()
				CopyToClipboard(WIKI_CALC_URL)
			end)
			copyBtn.Text = "Copied! Paste Link In Your Browser Tab"
		else
			copyBtn.Text = "Clipboard Unsupported: superpowertrainingsimulator.wiki"
		end
		task.delay(2, function()
			if copyBtn and not State.ScriptTerminated then
				copyBtn.Text = "Copy Wiki Link (superpowertrainingsimulator.wiki)"
			end
		end)
	end)
end

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 46)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 15
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)
	table.insert(UIRefs.FullOnlySettingsRows, row)

	local stopBtn = Instance.new("TextButton")
	stopBtn.Size = UDim2.new(1, -16, 0, 32)
	stopBtn.Position = UDim2.fromOffset(8, 7)
	stopBtn.BackgroundColor3 = t.accent
	stopBtn.BorderSizePixel = 0
	stopBtn.Text = "STOP ALL"
	stopBtn.TextColor3 = t.text
	stopBtn.Font = FONT_TITLE
	stopBtn.TextSize = 13
	stopBtn.Parent = row
	registerThemed(stopBtn, "accentBg")
	registerThemed(stopBtn, "text")
	addCorner(stopBtn, 6)
	applySilverStroke(stopBtn, 1, 0.25)
	stopBtn.MouseButton1Click:Connect(stopAllAutomations)
end

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 46)
	row.BackgroundColor3 = t.surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 16
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applySilverStroke(row, 1, 0.45)
	table.insert(UIRefs.LiteSettingsRows, row)

	local termBtn = Instance.new("TextButton")
	termBtn.Size = UDim2.new(1, -16, 0, 32)
	termBtn.Position = UDim2.fromOffset(8, 7)
	termBtn.BackgroundColor3 = Color3.fromRGB(120, 28, 36)
	termBtn.BorderSizePixel = 0
	termBtn.Text = "TERMINATE SCRIPT"
	termBtn.TextColor3 = Color3.fromRGB(248, 248, 250)
	termBtn.Font = FONT_TITLE
	termBtn.TextSize = 13
	termBtn.Parent = row
	addCorner(termBtn, 6)
	applySilverStroke(termBtn, 1, 0.25)
	termBtn.MouseButton1Click:Connect(terminateScript)
end

-- Footer
local footer = Instance.new("Frame")
footer.Name = "FooterStrip"
footer.Size = UDim2.new(1, -24, 0, 28)
footer.Position = UDim2.new(0, 12, 1, -40)
footer.BackgroundColor3 = currentTheme().surface
footer.BorderSizePixel = 0
footer.ZIndex = 7
footer.Parent = mainFrame
registerThemed(footer, "surface")
addCorner(footer, 7)
applySilverStroke(footer, 1, 0.45)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.45, 0, 1, 0)
statusLbl.Position = UDim2.fromOffset(10, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "STATUS: READY"
statusLbl.TextColor3 = currentTheme().text
statusLbl.Font = FONT_BODY
statusLbl.TextSize = 11
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.ZIndex = 8
statusLbl.Parent = footer
registerThemed(statusLbl, "text")
UIRefs.StatusLabel = statusLbl

local modeLbl = Instance.new("TextLabel")
modeLbl.Size = UDim2.new(0.45, -10, 1, 0)
modeLbl.Position = UDim2.new(0.55, 0, 0, 0)
modeLbl.BackgroundTransparency = 1
modeLbl.Text = "MODE: " .. (State.DeviceMode == "Lite" and "LITE" or "FULL")
modeLbl.TextColor3 = currentTheme().muted
modeLbl.Font = FONT_BODY
modeLbl.TextSize = 11
modeLbl.TextXAlignment = Enum.TextXAlignment.Right
modeLbl.ZIndex = 8
modeLbl.Parent = footer
registerThemed(modeLbl, "muted")
UIRefs.ModeFooterLabel = modeLbl

-- Splash Screen
local function playSplashThenOpen(duration)
	if State.ScriptTerminated then
		return
	end
	local t = currentTheme()
	splashToken += 1
	local myToken = splashToken
	splashActive = true
	mainFrame.Visible = false
	floatingBtn.Visible = false
	updateClickCursorVisibility()

	if activeSkipBtn and activeSkipBtn.Parent then
		activeSkipBtn:Destroy()
		activeSkipBtn = nil
	end

	local splashFrame = Instance.new("Frame")
	splashFrame.Name = "AutopilotSplash"
	splashFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	splashFrame.Size = UDim2.fromOffset(420, 236)
	splashFrame.Position = UDim2.fromScale(0.5, 0.5)
	splashFrame.BackgroundColor3 = t.primary
	splashFrame.BorderSizePixel = 0
	splashFrame.ClipsDescendants = true
	splashFrame.ZIndex = 50
	splashFrame.Parent = screenGui
	addCorner(splashFrame, 14)
	applySilverStroke(splashFrame, 2, 0.15)

	local splashScale = Instance.new("UIScale")
	splashScale.Scale = (State.DeviceMode == "Lite") and 0.80 or 1.0
	splashScale.Parent = splashFrame

	local skipSplashBtn = Instance.new("TextButton")
	skipSplashBtn.Name = "SkipSplashButton"
	skipSplashBtn.AnchorPoint = Vector2.new(0, 1)
	skipSplashBtn.Size = UDim2.fromOffset(78, 30)
	skipSplashBtn.Position = UDim2.new(0.5, 132, 0.5, -126)
	skipSplashBtn.BackgroundColor3 = t.surface
	skipSplashBtn.BorderSizePixel = 0
	skipSplashBtn.Text = "SKIP"
	skipSplashBtn.TextColor3 = t.text
	skipSplashBtn.Font = FONT_TITLE
	skipSplashBtn.TextSize = 12
	skipSplashBtn.ZIndex = 60
	skipSplashBtn.Parent = screenGui
	addCorner(skipSplashBtn, 7)
	applySilverStroke(skipSplashBtn, 1.2, 0.25)
	activeSkipBtn = skipSplashBtn

	local function finishSplash()
		splashToken += 1
		if skipSplashBtn and skipSplashBtn.Parent then
			skipSplashBtn:Destroy()
		end
		if activeSkipBtn == skipSplashBtn then
			activeSkipBtn = nil
		end
		if splashFrame and splashFrame.Parent then
			splashFrame:Destroy()
		end
		splashActive = false
		if State.ScriptTerminated then
			return
		end
		selectTab("AUTO")
		refreshAllVisuals()
	end

	skipSplashBtn.MouseButton1Click:Connect(finishSplash)

	createFlightYokeIcon(splashFrame, 68, UDim2.new(0.5, 0, 0, 56), Vector2.new(0.5, 0.5), 52)

	local splashTitle = Instance.new("TextLabel")
	splashTitle.Size = UDim2.new(1, -32, 0, 32)
	splashTitle.Position = UDim2.new(0.5, 0, 0, 102)
	splashTitle.AnchorPoint = Vector2.new(0.5, 0)
	splashTitle.BackgroundTransparency = 1
	splashTitle.Text = "The Autopilot"
	splashTitle.TextColor3 = t.text
	splashTitle.Font = FONT_TITLE
	splashTitle.TextSize = 24
	splashTitle.TextXAlignment = Enum.TextXAlignment.Center
	splashTitle.ZIndex = 52
	splashTitle.Parent = splashFrame

	local barTrack = Instance.new("Frame")
	barTrack.Size = UDim2.new(1, -56, 0, 12)
	barTrack.Position = UDim2.new(0.5, 0, 0, 156)
	barTrack.AnchorPoint = Vector2.new(0.5, 0)
	barTrack.BackgroundColor3 = t.surface
	barTrack.BorderSizePixel = 0
	barTrack.ClipsDescendants = true
	barTrack.ZIndex = 52
	barTrack.Parent = splashFrame
	addCorner(barTrack, 6)
	applySilverStroke(barTrack, 1, 0.35)

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.BackgroundColor3 = t.accent
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 53
	barFill.Parent = barTrack
	addCorner(barFill, 6)

	local statusText = Instance.new("TextLabel")
	statusText.Size = UDim2.new(0.68, 0, 0, 18)
	statusText.Position = UDim2.new(0, 28, 0, 180)
	statusText.BackgroundTransparency = 1
	statusText.Text = "LOADING... 0%"
	statusText.TextColor3 = t.muted
	statusText.Font = FONT_BODY
	statusText.TextSize = 11
	statusText.TextXAlignment = Enum.TextXAlignment.Left
	statusText.ZIndex = 52
	statusText.Parent = splashFrame

	local timeText = Instance.new("TextLabel")
	timeText.Size = UDim2.new(0.30, 0, 0, 18)
	timeText.Position = UDim2.new(1, -28, 0, 180)
	timeText.AnchorPoint = Vector2.new(1, 0)
	timeText.BackgroundTransparency = 1
	timeText.Text = string.format("%.1fs", duration)
	timeText.TextColor3 = t.text
	timeText.Font = FONT_BODY
	timeText.TextSize = 11
	timeText.TextXAlignment = Enum.TextXAlignment.Right
	timeText.ZIndex = 52
	timeText.Parent = splashFrame

	local elapsed = 0
	while elapsed < duration and splashToken == myToken and not State.ScriptTerminated do
		local dt = task.wait(0.1)
		if State.ScriptTerminated or splashToken ~= myToken then
			break
		end
		elapsed = math.min(duration, elapsed + dt)
		local alpha = elapsed / duration
		barFill.Size = UDim2.new(alpha, 0, 1, 0)
		statusText.Text = string.format("LOADING... %d%%", math.floor(alpha * 100 + 0.5))
		timeText.Text = string.format("%.1fs", math.max(0, duration - elapsed))
	end

	if splashToken == myToken and not State.ScriptTerminated then
		finishSplash()
	end
end

selectTab("AUTO")
refreshAllVisuals()
mainFrame.Visible = false
floatingBtn.Visible = false
updateClickCursorVisibility()

do
	local cam = Workspace.CurrentCamera
	if cam then
		trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if State.ScriptTerminated then
				return
			end
			if State.DeviceMode == "Lite" then
				applyDualModeLayout()
			end
		end))
	end
end

trackConn(LocalPlayer.CharacterAdded:Connect(function(char)
	if State.ScriptTerminated then
		return
	end
	SavedCollisions = {}
	local hum = char:WaitForChild("Humanoid", 5)
	if hum then
		pcall(function()
			hum.AutoRotate = true
		end)
	end
	task.wait(0.25)
	if State.ScriptTerminated then
		return
	end
	if State.NoClip then
		setCharacterCollisions(false)
	end
	if State.WalkRun and State.DeviceMode == "Full" then
		sendKeyDown(AutoFeatureMeta.WalkRun.actionKey)
		walkRunHeld = true
	else
		sendKeyUp(AutoFeatureMeta.WalkRun.actionKey)
		walkRunHeld = false
	end
end))

trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
	if State.ScriptTerminated or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end

	if State.ListeningForUiKey then
		if input.KeyCode ~= Enum.KeyCode.Unknown then
			State.UiToggleKey = input.KeyCode
		end
		State.ListeningForUiKey = false
		refreshAllVisuals()
		return
	end

	if input.KeyCode == State.UiToggleKey then
		setPanelVisible(not State.Visible)
		return
	end

	if gameProcessedEvent then
		return
	end

	if State.DeviceMode == "Lite" then
		return
	end

	if input.KeyCode == State.NoClipKey then
		onStateToggled("NoClip", not State.NoClip)
		return
	end

	for stateKey, meta in pairs(AutoFeatureMeta) do
		if meta.toggleKey and input.KeyCode == meta.toggleKey then
			onStateToggled(stateKey, not State[stateKey])
			return
		end
	end
end))

trackConn(RunService.Stepped:Connect(function()
	if State.ScriptTerminated or not State.NoClip then
		return
	end
	setCharacterCollisions(false)
end))

task.spawn(function()
	local moveIdx = 1
	local sideIdx = 1
	while not State.ScriptTerminated do
		if State.AutoMove then
			local seq = AutoFeatureMeta.AutoMove.actionKeys
			local keyCode = seq[moveIdx]
			moveIdx = (moveIdx % #seq) + 1
			holdKey(keyCode, State.MoveHold)
		elseif State.AutoSideward then
			local seq = AutoFeatureMeta.AutoSideward.actionKeys
			local keyCode = seq[sideIdx]
			sideIdx = (sideIdx % #seq) + 1
			holdKey(keyCode, State.MoveHold)
		elseif State.AutoForward and State.DeviceMode == "Full" then
			holdKey(AutoFeatureMeta.AutoForward.actionKey, State.MoveHold)
		else
			task.wait(0.05)
		end
	end
end)

task.spawn(function()
	while not State.ScriptTerminated do
		if State.AutoJump then
			tapKey(AutoFeatureMeta.AutoJump.actionKey, 0.03)
			local waitTime = State.CustomJumpInterval and State.JumpInterval or State.DefaultJumpInterval
			task.wait(waitTime)
		else
			task.wait(0.05)
		end
	end
end)

task.spawn(function()
	while not State.ScriptTerminated do
		if State.AutoPunch and State.DeviceMode == "Full" then
			tapKey(AutoFeatureMeta.AutoPunch.actionKey, 0.03)
			task.wait(0.08)
		else
			task.wait(0.05)
		end
	end
end)

task.spawn(function()
	while not State.ScriptTerminated do
		if State.AutoOrb and State.DeviceMode == "Full" then
			tapKey(AutoFeatureMeta.AutoOrb.actionKey, 0.03)
			task.wait(0.08)
		else
			task.wait(0.05)
		end
	end
end)

task.spawn(function()
	while not State.ScriptTerminated do
		if State.AutoBulletPunch and State.DeviceMode == "Full" then
			tapKey(AutoFeatureMeta.AutoBulletPunch.actionKey, 0.03)
			task.wait(0.08)
		else
			task.wait(0.05)
		end
	end
end)

task.spawn(function()
	while not State.ScriptTerminated do
		if State.AutoSoulAttack and State.DeviceMode == "Full" then
			tapKey(AutoFeatureMeta.AutoSoulAttack.actionKey, 0.03)
			task.wait(0.08)
		else
			task.wait(0.05)
		end
	end
end)

task.spawn(function()
	while not State.ScriptTerminated do
		if State.WalkRun and State.DeviceMode == "Full" then
			sendKeyDown(AutoFeatureMeta.WalkRun.actionKey)
			walkRunHeld = true
			task.wait(0.20)
		else
			if walkRunHeld then
				sendKeyUp(AutoFeatureMeta.WalkRun.actionKey)
				walkRunHeld = false
			end
			task.wait(0.05)
		end
	end
end)

task.spawn(function()
	while not State.ScriptTerminated do
		if State.AuraToggle then
			tapKey(AutoFeatureMeta.AuraToggle.actionKey, 0.03)
			task.wait(0.25)
		else
			task.wait(0.05)
		end
	end
end)

task.spawn(function()
	while not State.ScriptTerminated do
		if State.AutoClickerEnabled and not splashActive then
			triggerAutoClickAtCurrentTarget()
			task.wait(math.clamp(State.AutoClickInterval, 0.03, 5.00))
		else
			task.wait(0.08)
		end
	end
end)

task.spawn(function()
	playSplashThenOpen(SPLASH_DURATION)
end)
