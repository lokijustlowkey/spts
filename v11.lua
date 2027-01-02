local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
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
local hasDrawing = (typeof(Drawing) == "table" and typeof(Drawing.new) == "function")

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

local RUNE_ORDER = {
	"Void Rune",
	"Soul Rune",
	"Moon Rune",
	"Nature Rune",
	"Abyss Rune",
	"Blood Rune",
	"Ash Rune",
	"Arcane Rune",
	"Plague Rune",
	"Domination Rune",
	"Bastion Rune",
	"Astral Rune",
	"Forge Rune",
	"Relic Rune",
}

local COLOR_BORDER = Color3.fromRGB(4, 4, 6)

local THEMES = {
	["Void Rune"] = {
		sigil = "🕳️",
		Primary = Color3.fromRGB(10, 10, 12),
		Surface = Color3.fromRGB(18, 18, 22),
		Control = Color3.fromRGB(28, 28, 34),
		Accent = Color3.fromRGB(82, 84, 94),
		Text = Color3.fromRGB(224, 226, 232),
		Muted = Color3.fromRGB(116, 120, 132),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(130, 134, 146),
		soulActiveText = false,
	},
	["Soul Rune"] = {
		sigil = "👻",
		Primary = Color3.fromRGB(232, 234, 238),
		Surface = Color3.fromRGB(214, 218, 224),
		Control = Color3.fromRGB(194, 199, 207),
		Accent = Color3.fromRGB(250, 252, 255),
		Text = Color3.fromRGB(10, 10, 14),
		Muted = Color3.fromRGB(64, 68, 76),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(26, 28, 34),
		soulActiveText = true,
	},
	["Moon Rune"] = {
		sigil = "🌙",
		Primary = Color3.fromRGB(18, 20, 26),
		Surface = Color3.fromRGB(28, 31, 39),
		Control = Color3.fromRGB(40, 44, 54),
		Accent = Color3.fromRGB(154, 166, 184),
		Text = Color3.fromRGB(228, 232, 240),
		Muted = Color3.fromRGB(134, 142, 156),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(186, 196, 212),
		soulActiveText = false,
	},
	["Nature Rune"] = {
		sigil = "🌿",
		Primary = Color3.fromRGB(10, 18, 14),
		Surface = Color3.fromRGB(16, 28, 22),
		Control = Color3.fromRGB(24, 40, 31),
		Accent = Color3.fromRGB(54, 128, 82),
		Text = Color3.fromRGB(214, 228, 219),
		Muted = Color3.fromRGB(114, 138, 124),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(96, 168, 122),
		soulActiveText = false,
	},
	["Abyss Rune"] = {
		sigil = "🌊",
		Primary = Color3.fromRGB(9, 14, 24),
		Surface = Color3.fromRGB(14, 22, 36),
		Control = Color3.fromRGB(20, 32, 52),
		Accent = Color3.fromRGB(44, 96, 158),
		Text = Color3.fromRGB(212, 224, 240),
		Muted = Color3.fromRGB(108, 130, 156),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(84, 142, 206),
		soulActiveText = false,
	},
	["Blood Rune"] = {
		sigil = "🩸",
		Primary = Color3.fromRGB(22, 9, 12),
		Surface = Color3.fromRGB(34, 13, 18),
		Control = Color3.fromRGB(48, 18, 25),
		Accent = Color3.fromRGB(164, 34, 48),
		Text = Color3.fromRGB(234, 214, 218),
		Muted = Color3.fromRGB(146, 114, 122),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(198, 68, 82),
		soulActiveText = false,
	},
	["Ash Rune"] = {
		sigil = "🔥",
		Primary = Color3.fromRGB(24, 13, 8),
		Surface = Color3.fromRGB(36, 20, 12),
		Control = Color3.fromRGB(52, 28, 16),
		Accent = Color3.fromRGB(182, 84, 30),
		Text = Color3.fromRGB(238, 220, 208),
		Muted = Color3.fromRGB(152, 126, 110),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(214, 118, 64),
		soulActiveText = false,
	},
	["Arcane Rune"] = {
		sigil = "🔮",
		Primary = Color3.fromRGB(16, 10, 24),
		Surface = Color3.fromRGB(25, 16, 38),
		Control = Color3.fromRGB(36, 23, 54),
		Accent = Color3.fromRGB(118, 64, 174),
		Text = Color3.fromRGB(228, 218, 242),
		Muted = Color3.fromRGB(132, 118, 152),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(156, 106, 214),
		soulActiveText = false,
	},
	["Plague Rune"] = {
		sigil = "☣️",
		Primary = Color3.fromRGB(22, 19, 9),
		Surface = Color3.fromRGB(34, 29, 13),
		Control = Color3.fromRGB(48, 41, 18),
		Accent = Color3.fromRGB(166, 138, 38),
		Text = Color3.fromRGB(236, 228, 206),
		Muted = Color3.fromRGB(146, 138, 108),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(204, 174, 72),
		soulActiveText = false,
	},
	["Domination Rune"] = {
		sigil = "👑",
		Primary = Color3.fromRGB(18, 8, 11),
		Surface = Color3.fromRGB(28, 12, 17),
		Control = Color3.fromRGB(40, 17, 24),
		Accent = Color3.fromRGB(114, 26, 42),
		Text = Color3.fromRGB(228, 212, 216),
		Muted = Color3.fromRGB(132, 110, 116),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(156, 54, 72),
		soulActiveText = false,
	},
	["Bastion Rune"] = {
		sigil = "🛡️",
		Primary = Color3.fromRGB(14, 15, 17),
		Surface = Color3.fromRGB(22, 24, 27),
		Control = Color3.fromRGB(32, 35, 39),
		Accent = Color3.fromRGB(98, 106, 118),
		Text = Color3.fromRGB(220, 224, 230),
		Muted = Color3.fromRGB(118, 124, 134),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(144, 152, 166),
		soulActiveText = false,
	},
	["Astral Rune"] = {
		sigil = "☄️",
		Primary = Color3.fromRGB(11, 12, 26),
		Surface = Color3.fromRGB(18, 20, 40),
		Control = Color3.fromRGB(26, 29, 56),
		Accent = Color3.fromRGB(78, 92, 186),
		Text = Color3.fromRGB(218, 222, 244),
		Muted = Color3.fromRGB(116, 122, 158),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(124, 138, 224),
		soulActiveText = false,
	},
	["Forge Rune"] = {
		sigil = "⚒️",
		Primary = Color3.fromRGB(23, 12, 9),
		Surface = Color3.fromRGB(35, 18, 14),
		Control = Color3.fromRGB(50, 26, 20),
		Accent = Color3.fromRGB(156, 66, 36),
		Text = Color3.fromRGB(234, 216, 208),
		Muted = Color3.fromRGB(146, 118, 108),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(196, 102, 68),
		soulActiveText = false,
	},
	["Relic Rune"] = {
		sigil = "🦴",
		Primary = Color3.fromRGB(216, 210, 198),
		Surface = Color3.fromRGB(198, 191, 178),
		Control = Color3.fromRGB(178, 170, 156),
		Accent = Color3.fromRGB(238, 233, 224),
		Text = Color3.fromRGB(16, 14, 12),
		Muted = Color3.fromRGB(76, 70, 62),
		Border = COLOR_BORDER,
		Ring = Color3.fromRGB(44, 38, 32),
		soulActiveText = false,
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
	AuraToggle = true,
}

local HERO_TITLES = {
	["protector"] = true, ["guardian"] = true, ["superhero"] = true, ["punisher"] = true,
	["lightbringer"] = true, ["saint"] = true, ["paragon"] = true, ["lionheart"] = true,
	["chosen one"] = true, ["liberator"] = true, ["one with glory"] = true, ["wonderbringer"] = true,
	["benefactor"] = true, ["executioner"] = true, ["morningstar"] = true, ["flames of fire"] = true,
	["blinding lights"] = true, ["peace dominion"] = true, ["constellations"] = true,
	["supreme unknown"] = true, ["eternal life"] = true, ["savior of worlds"] = true,
}

local VILLAIN_TITLES = {
	["lawbreaker"] = true, ["criminal"] = true, ["supervillain"] = true, ["devilish"] = true,
	["satanic"] = true, ["hellish"] = true, ["death"] = true, ["archdemon"] = true,
	["the devourer"] = true, ["wicked revengers"] = true, ["soulcounter"] = true,
	["the dark sun"] = true, ["infernal judge"] = true, ["the last nemesis"] = true,
	["minister of chaos"] = true, ["great disaster"] = true, ["ruler of all evil"] = true,
	["inferno furies"] = true, ["warmaster"] = true, ["lord of calamity"] = true,
	["false god"] = true, ["harbinger of doom"] = true,
}

local PLAYER_COLORS = {
	Innocent = Color3.fromRGB(220, 220, 225),
	Hero = Color3.fromRGB(65, 145, 255),
	Villain = Color3.fromRGB(240, 60, 65),
}

local NPC_COLORS = {
	Quest = Color3.fromRGB(250, 215, 55),
	Seller = Color3.fromRGB(60, 215, 110),
	Enemy = Color3.fromRGB(175, 85, 255),
	Event = Color3.fromRGB(255, 130, 55),
}

local QUEST_NPCS = { "Sath", "Frost Wraith", "Christmas Event" }
local SELLER_NPCS = { "Shop Keeper", "Shard Collector", "Demon Broker" }
local EVENT_NPCS = { "Krampus" }

local NPC_LOD_DISTANCE = 200
local ZONE_MATCH_RADIUS = 260
local ANCHOR_GRACE_SECONDS = 1.2
local NPC_SCAN_INTERVAL = 3.0
local MAX_NPC_HIGHLIGHTS = 24
local OFF_SCREEN = Vector2.new(-9999, -9999)

local ZONE_TIERS = {
	{ tier = "T1", gang = "Bully", tp = "65M", pos = Vector3.new(548, 249, 642) },
	{ tier = "T2", gang = "Gangster", tp = "12B", pos = Vector3.new(-360, 251, -113) },
	{ tier = "T3", gang = "Crusher", tp = "1.03T", pos = Vector3.new(-326, 250, -660) },
	{ tier = "T4", gang = "Scarface", tp = "7.8T", pos = Vector3.new(-2270, 246, 657) },
	{ tier = "T5", gang = "The Bolt", tp = "420T", pos = Vector3.new(-2300, 246, 1465) },
	{ tier = "T6", gang = "Primal", tp = "41.5Qa", pos = Vector3.new(780, 2678, -2916) },
	{ tier = "T7", gang = "Rogue", tp = "21.5Qi", pos = Vector3.new(975, 248, -2318) },
	{ tier = "T8", gang = "Slayer", tp = "490Qi", pos = Vector3.new(861, 248, -2483) },
	{ tier = "T9", gang = "Champion", tp = "605Sx", pos = Vector3.new(-2219, 244, -1856) },
	{ tier = "T10", gang = "Overlord", tp = "204Sp", pos = Vector3.new(-2022, 244, -1821) },
}

local ENEMY_TIERS = {}
local ZONE_BY_TIER = {}
local MISSING_TIMER = {}
for _, z in ipairs(ZONE_TIERS) do
	local label = string.format("%s: %s (%s TP)", z.tier, z.gang, z.tp)
	table.insert(ENEMY_TIERS, label)
	ZONE_BY_TIER[z.tier] = z
	MISSING_TIMER[z.tier] = ANCHOR_GRACE_SECONDS
end

local DEMON_BROKER_POS = Vector3.new(-2642, 5571, -424)
local KRAMPUS_ZONE_POS = Vector3.new(80, 249, 1352)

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
	local staleEsp = guiParent:FindFirstChild("SptsEspHubGui")
	if staleEsp then
		staleEsp:Destroy()
	end
end

local function detectInitialDeviceMode()
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Lite"
	end
	return "Full"
end

local env = (getgenv and getgenv()) or _G
local saved = type(env.AutopilotDesignState) == "table" and env.AutopilotDesignState or {}
local savedTheme = saved.Theme
local resolvedTheme = THEMES[savedTheme] and savedTheme or "Void Rune"

local initialMode = detectInitialDeviceMode()
local splashActive = true
local splashToken = 0
local walkRunHeld = false
local Connections = {}
local ActiveDrags = {}
local activeSkipBtn = nil
local screenGui = nil

local State = {
	DeviceMode = initialMode,
	ActiveTab = "AUTO",
	Theme = resolvedTheme,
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

	-- Player ESP defaults (start ON)
	ShowInnocent = true,
	ShowHero = true,
	ShowVillain = true,
	PlayerChams = true,
	PlayerOutlines = true,
	PlayerNames = true,
	PlayerTracers = false,
	PlayerBoxes = false,

	-- NPC ESP filters
	QuestEnabled = {},
	SellerEnabled = {},
	EnemyTierEnabled = {},
	EventEnabled = {},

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

for _, name in ipairs(QUEST_NPCS) do State.QuestEnabled[name] = false end
for _, name in ipairs(SELLER_NPCS) do State.SellerEnabled[name] = false end
for _, label in ipairs(ENEMY_TIERS) do State.EnemyTierEnabled[label] = false end
for _, name in ipairs(EVENT_NPCS) do State.EventEnabled[name] = false end

local PlayerEsp = {}
local NpcEsp = {}
local AnchorDiamonds = {}
local NpcRegistry = {}
local npcDirty = true
local lastNpcScan = NPC_SCAN_INTERVAL

local function persistDesignState()
	env.AutopilotDesignState = {
		Theme = State.Theme,
		WatcherBtnPos = saved.WatcherBtnPos,
	}
end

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
	AutoKeyLabels = {},
	SectionHeaders = {},
	LiteSettingsRows = {},
	FullOnlySettingsRows = {},
	NoClipKeyLabel = nil,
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
	ThemedBorderStroke = {},
	ThemedRingStroke = {},
	ThemedText = {},
	ThemedMuted = {},
	YokeLEDs = {},
	Emblems = {},
	NumberSyncFns = {},
	ScrollSyncFns = {},
	EspChecklistRefreshFns = {},
	MainFrame = nil,
	UiScale = nil,
	FloatingBadgeBtn = nil,
	FloatingRingStroke = nil,
	FloatingEmblem = nil,
	WatermarkEmblem = nil,
	DeviceModeBtn = nil,
	ThemeDropdownBtn = nil,
	ThemeDropdownList = nil,
	StatusLabel = nil,
	ModeFooterLabel = nil,
	CalcUpdateFn = nil,
}

local function currentTheme()
	return THEMES[State.Theme] or THEMES["Void Rune"]
end

local function formatThemeLabel(themeName, theme)
	return string.format("%s  %s", theme.sigil, themeName)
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

local function applyStroke(instance, thickness, transparency, role)
	local t = currentTheme()
	local stroke = instance:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Thickness = thickness or 1.3
	stroke.Transparency = transparency or 0.1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	if role == "ring" then
		stroke.Color = t.Ring
		table.insert(UIRefs.ThemedRingStroke, stroke)
	else
		stroke.Color = t.Border
		table.insert(UIRefs.ThemedBorderStroke, stroke)
	end
	stroke.Parent = instance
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

local function buildFiveLayerEmblem(parent, sizePx, zBase, alphaMultiplier)
	local holder = Instance.new("Frame")
	holder.Name = "RuneSigilEmblem"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(sizePx, sizePx)
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Active = false
	holder.ZIndex = zBase
	holder.Parent = parent

	local outerRing = Instance.new("Frame")
	outerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	outerRing.Position = UDim2.fromScale(0.5, 0.5)
	outerRing.Size = UDim2.fromScale(0.96, 0.96)
	outerRing.BackgroundTransparency = 1
	outerRing.BorderSizePixel = 0
	outerRing.Active = false
	outerRing.ZIndex = zBase + 1
	outerRing.Parent = holder
	addCorner(outerRing, 999)
	local outerStroke = Instance.new("UIStroke")
	outerStroke.Thickness = 1.5
	outerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outerStroke.Parent = outerRing

	local hexFrame = Instance.new("Frame")
	hexFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	hexFrame.Position = UDim2.fromScale(0.5, 0.5)
	hexFrame.Size = UDim2.fromScale(0.66, 0.66)
	hexFrame.Rotation = 45
	hexFrame.BackgroundTransparency = 1
	hexFrame.BorderSizePixel = 0
	hexFrame.Active = false
	hexFrame.ZIndex = zBase + 2
	hexFrame.Parent = holder
	addCorner(hexFrame, 6)
	local hexStroke = Instance.new("UIStroke")
	hexStroke.Thickness = 1.35
	hexStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	hexStroke.Parent = hexFrame

	local innerCircle = Instance.new("Frame")
	innerCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	innerCircle.Position = UDim2.fromScale(0.5, 0.5)
	innerCircle.Size = UDim2.fromScale(0.46, 0.46)
	innerCircle.BackgroundTransparency = 1
	innerCircle.BorderSizePixel = 0
	innerCircle.Active = false
	innerCircle.ZIndex = zBase + 3
	innerCircle.Parent = holder
	addCorner(innerCircle, 999)
	local innerStroke = Instance.new("UIStroke")
	innerStroke.Thickness = 1
	innerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	innerStroke.Parent = innerCircle

	local barA = Instance.new("Frame")
	barA.AnchorPoint = Vector2.new(0.5, 0.5)
	barA.Position = UDim2.fromScale(0.5, 0.5)
	barA.Size = UDim2.new(0.76, 0, 0, 1)
	barA.Rotation = 30
	barA.BorderSizePixel = 0
	barA.Active = false
	barA.ZIndex = zBase + 3
	barA.Parent = holder

	local barB = Instance.new("Frame")
	barB.AnchorPoint = Vector2.new(0.5, 0.5)
	barB.Position = UDim2.fromScale(0.5, 0.5)
	barB.Size = UDim2.new(0.76, 0, 0, 1)
	barB.Rotation = -30
	barB.BorderSizePixel = 0
	barB.Active = false
	barB.ZIndex = zBase + 3
	barB.Parent = holder

	local sigilLbl = Instance.new("TextLabel")
	sigilLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	sigilLbl.Position = UDim2.fromScale(0.5, 0.5)
	sigilLbl.Size = UDim2.fromScale(0.62, 0.62)
	sigilLbl.BackgroundTransparency = 1
	sigilLbl.Font = FONT_TITLE
	sigilLbl.TextScaled = true
	sigilLbl.Text = "🕳️"
	sigilLbl.Active = false
	sigilLbl.ZIndex = zBase + 4
	sigilLbl.Parent = holder

	local accents = {}
	local offsets = {
		UDim2.new(0.5, 0, 0, 1),
		UDim2.new(0.5, 0, 1, -1),
		UDim2.new(0, 1, 0.5, 0),
		UDim2.new(1, -1, 0.5, 0),
	}
	for _, pos in ipairs(offsets) do
		local mark = Instance.new("Frame")
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = pos
		mark.Size = UDim2.fromOffset(4, 4)
		mark.Rotation = 45
		mark.BorderSizePixel = 0
		mark.Active = false
		mark.ZIndex = zBase + 5
		mark.Parent = holder
		table.insert(accents, mark)
	end

	local emblem = {
		holder = holder,
		outerStroke = outerStroke,
		hexStroke = hexStroke,
		innerStroke = innerStroke,
		barA = barA,
		barB = barB,
		sigilLbl = sigilLbl,
		accents = accents,
		alphaMultiplier = alphaMultiplier or 1,
	}
	table.insert(UIRefs.Emblems, emblem)
	return emblem
end

local function applyEmblemStyle(emblem, rune)
	if not emblem or not emblem.holder or not emblem.holder.Parent then
		return
	end
	local mult = emblem.alphaMultiplier or 1
	emblem.outerStroke.Color = rune.Ring
	emblem.outerStroke.Transparency = math.clamp(1 - (0.9 * mult), 0, 1)
	emblem.hexStroke.Color = rune.Accent
	emblem.hexStroke.Transparency = math.clamp(1 - (0.85 * mult), 0, 1)
	emblem.innerStroke.Color = rune.Muted
	emblem.innerStroke.Transparency = math.clamp(1 - (0.65 * mult), 0, 1)
	emblem.barA.BackgroundColor3 = rune.Muted
	emblem.barA.BackgroundTransparency = math.clamp(1 - (0.45 * mult), 0, 1)
	emblem.barB.BackgroundColor3 = rune.Muted
	emblem.barB.BackgroundTransparency = math.clamp(1 - (0.45 * mult), 0, 1)
	emblem.sigilLbl.Text = rune.sigil
	emblem.sigilLbl.TextColor3 = rune.Text
	emblem.sigilLbl.TextTransparency = math.clamp(1 - mult, 0, 1)
	for _, m in ipairs(emblem.accents) do
		m.BackgroundColor3 = rune.Accent
		m.BackgroundTransparency = math.clamp(1 - mult, 0, 1)
	end
end

local function createFlightYokeIcon(parent, size, pos, anchor, zIndex)
	local t = currentTheme()
	local holder = Instance.new("Frame")
	holder.Name = "FlightYokeIcon"
	holder.Size = UDim2.fromOffset(size, size)
	holder.Position = pos or UDim2.fromScale(0.5, 0.5)
	holder.AnchorPoint = anchor or Vector2.new(0.5, 0.5)
	holder.BackgroundColor3 = t.Primary
	holder.BorderSizePixel = 0
	holder.Active = false
	holder.ZIndex = zIndex or 6
	holder.Parent = parent
	addCorner(holder, math.max(6, math.floor(size * 0.24)))
	registerThemed(holder, "primary")
	local outerStroke = applyStroke(holder, 1.5, 0.05, "ring")

	local function makePart(name, sizeScale, posScale, rot, zOffset, role, cornerRadius)
		local part = Instance.new("Frame")
		part.Name = name
		part.Size = sizeScale
		part.Position = posScale
		part.AnchorPoint = Vector2.new(0.5, 0.5)
		part.Rotation = rot or 0
		part.BackgroundColor3 = role == "control" and t.Control or t.Text
		part.BorderSizePixel = 0
		part.Active = false
		part.ZIndex = zIndex + zOffset
		part.Parent = holder
		addCorner(part, cornerRadius or 99)
		registerThemed(part, role or "text")
		return part
	end

	makePart("Crossbar", UDim2.fromScale(0.68, 0.14), UDim2.fromScale(0.5, 0.58), 0, 2, "text", 99)
	makePart("Column", UDim2.fromScale(0.14, 0.34), UDim2.fromScale(0.5, 0.72), 0, 1, "text", 3)
	makePart("LeftGrip", UDim2.fromScale(0.16, 0.46), UDim2.fromScale(0.20, 0.44), -12, 2, "text", 99)
	makePart("RightGrip", UDim2.fromScale(0.16, 0.46), UDim2.fromScale(0.80, 0.44), 12, 2, "text", 99)

	local hub = makePart("Hub", UDim2.fromScale(0.32, 0.32), UDim2.fromScale(0.5, 0.54), 0, 3, "control", 999)
	applyStroke(hub, 1.1, 0.15, "ring")

	local ledGlow = Instance.new("Frame")
	ledGlow.Name = "YokeLedGlow"
	ledGlow.Size = UDim2.fromScale(0.26, 0.26)
	ledGlow.Position = UDim2.fromScale(0.5, 0.54)
	ledGlow.AnchorPoint = Vector2.new(0.5, 0.5)
	ledGlow.BackgroundColor3 = t.Ring
	ledGlow.BackgroundTransparency = 0.78
	ledGlow.BorderSizePixel = 0
	ledGlow.Active = false
	ledGlow.ZIndex = zIndex + 4
	ledGlow.Parent = holder
	addCorner(ledGlow, 999)

	local ledCore = Instance.new("Frame")
	ledCore.Name = "YokeLedCore"
	ledCore.Size = UDim2.fromScale(0.14, 0.14)
	ledCore.Position = UDim2.fromScale(0.5, 0.54)
	ledCore.AnchorPoint = Vector2.new(0.5, 0.5)
	ledCore.BackgroundColor3 = t.Muted
	ledCore.BorderSizePixel = 0
	ledCore.Active = false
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
		btn.BackgroundColor3 = enabled and t.Accent or t.Control
		if enabled and t.soulActiveText then
			btn.TextColor3 = COLOR_BORDER
		else
			btn.TextColor3 = t.Text
		end
	end
	if rings then
		if rings.outer then
			rings.outer.Visible = enabled and (State.DeviceMode == "Full")
		end
		if rings.glow then
			rings.glow.BackgroundColor3 = t.Ring
			rings.glow.BackgroundTransparency = (enabled and State.DeviceMode == "Full") and 0.75 or 1
		end
	end
end

local function getInsetMouse()
	local m = UserInputService:GetMouseLocation()
	local inset = Vector2.zero
	if screenGui and not screenGui.IgnoreGuiInset then
		local ok, topLeft = pcall(function()
			return GuiService:GetGuiInset()
		end)
		if ok and typeof(topLeft) == "Vector2" then
			inset = topLeft
		end
	end
	return m - inset
end

local function isExcludedDragDescendant(root, inst, excludeMap)
	if not excludeMap then
		return false
	end
	local cur = inst
	while cur and cur ~= root do
		if excludeMap[cur] then
			return true
		end
		cur = cur.Parent
	end
	return false
end

local function attachDrag(id, handle, target, opts)
	opts = opts or {}
	local threshold = opts.threshold or 4
	local excludeMap = opts.exclude or {}
	local onRelease = opts.onRelease

	local function beginPress(input)
		if State.ScriptTerminated then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		ActiveDrags[id] = {
			active = true,
			moved = false,
			input = input,
			startMouse = getInsetMouse(),
			startPos = target.Position,
		}
	end

	trackConn(handle.InputBegan:Connect(function(input)
		beginPress(input)
	end))

	for _, desc in ipairs(handle:GetDescendants()) do
		if desc:IsA("GuiObject") and not excludeMap[desc] then
			if not desc:IsA("TextButton") and not desc:IsA("ImageButton") and not desc:IsA("TextBox") then
				desc.Active = false
			end
			trackConn(desc.InputBegan:Connect(function(input)
				if isExcludedDragDescendant(handle, desc, excludeMap) then
					return
				end
				beginPress(input)
			end))
		end
	end

	trackConn(UserInputService.InputChanged:Connect(function(input)
		local state = ActiveDrags[id]
		if State.ScriptTerminated or not state or not state.active then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if state.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.Touch then
			return
		end

		local delta = getInsetMouse() - state.startMouse
		if delta.Magnitude > threshold then
			state.moved = true
		end
		if state.moved then
			local p = state.startPos
			target.Position = UDim2.new(
				p.X.Scale,
				p.X.Offset + delta.X,
				p.Y.Scale,
				p.Y.Offset + delta.Y
			)
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input)
		local state = ActiveDrags[id]
		if not state or not state.active then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		state.active = false
		ActiveDrags[id] = nil
		if onRelease then
			onRelease(state)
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

-- ESP Helpers (fixed from PDF)
local function compactKey(s)
	return tostring(s or ""):lower():gsub("[%s_%-]", "")
end

local function normalizeText(s)
	return tostring(s or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
end

local function hideAnchorDiamond(tier)
	local d = AnchorDiamonds[tier]
	if not d then
		return
	end
	pcall(function()
		if d.poly then
			d.poly.Visible = false
			d.poly.PointA = OFF_SCREEN
			d.poly.PointB = OFF_SCREEN
			d.poly.PointC = OFF_SCREEN
			d.poly.PointD = OFF_SCREEN
		end
		if d.label then
			d.label.Visible = false
			d.label.Position = OFF_SCREEN
		end
	end)
end

local function hideAllAnchorDiamonds()
	for tier in pairs(AnchorDiamonds) do
		hideAnchorDiamond(tier)
	end
end

local function destroyAnchorDiamond(tier)
	local d = AnchorDiamonds[tier]
	if not d then
		return
	end
	pcall(function()
		if d.poly then
			d.poly:Remove()
		end
	end)
	pcall(function()
		if d.label then
			d.label:Remove()
		end
	end)
	AnchorDiamonds[tier] = nil
end

local function cleanupAnchorDiamonds()
	for tier in pairs(AnchorDiamonds) do
		destroyAnchorDiamond(tier)
	end
end

local function getPlayerSide(player)
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		for _, v in ipairs(ls:GetChildren()) do
			if v.Name:lower():find("rep") and v:IsA("ValueBase") then
				local rep = tonumber(v.Value)
				if rep then
					if rep > 0 then
						return "Hero"
					elseif rep < 0 then
						return "Villain"
					end
					return "Innocent"
				end
			end
		end
	end
	for _, attrName in ipairs({ "Reputation", "Rep", "REP" }) do
		local rep = tonumber(player:GetAttribute(attrName))
		if rep then
			if rep > 0 then
				return "Hero"
			elseif rep < 0 then
				return "Villain"
			end
			return "Innocent"
		end
	end
	local char = player.Character
	if char then
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Text ~= "" then
				local txt = normalizeText(desc.Text)
				if HERO_TITLES[txt] then
					return "Hero"
				end
				if VILLAIN_TITLES[txt] then
					return "Villain"
				end
			end
		end
	end
	if player.Team then
		local tName = player.Team.Name:lower()
		if tName:find("hero") or tName:find("good") then
			return "Hero"
		end
		if tName:find("villain") or tName:find("bad") then
			return "Villain"
		end
	end
	return "Innocent"
end

local function shouldShowPlayerSide(side)
	if side == "Hero" then
		return State.ShowHero
	elseif side == "Villain" then
		return State.ShowVillain
	end
	return State.ShowInnocent
end

local function getModelAdornee(model)
	if not model or not model.Parent then
		return nil
	end
	if model:IsA("Model") then
		return model:FindFirstChild("Head")
			or model:FindFirstChild("HumanoidRootPart")
			or model.PrimaryPart
			or model:FindFirstChildWhichIsA("BasePart", true)
	elseif model:IsA("BasePart") then
		return model
	end
	return nil
end

local function getZoneEntry(pos)
	if not pos then
		return nil
	end
	local best, bestDist = nil, ZONE_MATCH_RADIUS
	for _, z in ipairs(ZONE_TIERS) do
		local d = (pos - z.pos).Magnitude
		if d <= bestDist then
			bestDist = d
			best = z
		end
	end
	return best
end

local function isRealNpcModel(model)
	if not model:IsA("Model") then
		return false
	end
	if Players:GetPlayerFromCharacter(model) then
		return false
	end
	local localChar = LocalPlayer.Character
	if localChar and model:IsDescendantOf(localChar) then
		return false
	end
	return model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function matchNpcModel(model, rootName)
	if not isRealNpcModel(model) then
		return nil
	end
	local keyName = compactKey(model.Name)
	local adornee = getModelAdornee(model)
	local pos = adornee and adornee.Position
	if keyName:find("demonbroker", 1, true) or keyName:find("demon", 1, true) or (pos and (pos - DEMON_BROKER_POS).Magnitude <= 120) then
		return "Seller", "[S] Demon Broker", "Demon Broker", nil
	end
	if keyName:find("shopkeeper", 1, true) then
		return "Seller", "[S] Shop Keeper", "Shop Keeper", nil
	end
	if keyName:find("shardcollector", 1, true) or keyName:find("shard", 1, true) then
		return "Seller", "[S] Shard Collector", "Shard Collector", nil
	end
	if keyName:find("sath", 1, true) then
		return "Quest", "[Q] Sath", "Sath", nil
	end
	if keyName:find("frostwraith", 1, true) or keyName:find("frost", 1, true) then
		return "Quest", "[Q] Frost Wraith", "Frost Wraith", nil
	end
	if keyName:find("krampusking", 1, true) or keyName:find("santaclaus", 1, true)
		or keyName:find("candyreaper", 1, true) or keyName:find("mrflurry", 1, true)
		or keyName:find("piptheelf", 1, true) or keyName:find("coachcrumb", 1, true)
		or keyName:find("merryyeti", 1, true) or keyName:find("xmas", 1, true)
		or keyName:find("christmas", 1, true) then
		return "Quest", "[Q] " .. model.Name, "Christmas Event", nil
	end
	if keyName:find("krampus", 1, true) or (pos and (pos - KRAMPUS_ZONE_POS).Magnitude <= ZONE_MATCH_RADIUS) then
		return "Event", string.format("[EV] %s", model.Name), "Krampus", nil
	end
	if rootName == "Monsters" or rootName == "MonsterSpawns" then
		local z = getZoneEntry(pos)
		if z then
			local key = string.format("%s: %s (%s TP)", z.tier, z.gang, z.tp)
			return "Enemy", string.format("[E:%s %s | %s TP] %s", z.tier, z.gang, z.tp, model.Name), key, z.tier
		end
	end
	return nil
end

local function isNpcFilterEnabled(group, key)
	if group == "Quest" then
		return State.QuestEnabled[key] == true
	elseif group == "Seller" then
		return State.SellerEnabled[key] == true
	elseif group == "Enemy" then
		return State.EnemyTierEnabled[key] == true
	elseif group == "Event" then
		return State.EventEnabled[key] == true
	end
	return false
end

local function cleanupPlayer(player)
	local obj = PlayerEsp[player]
	if not obj then
		return
	end
	if obj.highlight then
		pcall(function() obj.highlight:Destroy() end)
	end
	if obj.billboard then
		pcall(function() obj.billboard:Destroy() end)
	end
	if obj.tracer then
		pcall(function() obj.tracer:Remove() end)
	end
	if obj.box then
		pcall(function() obj.box:Remove() end)
	end
	PlayerEsp[player] = nil
end

local function cleanupNpc(model)
	local obj = NpcEsp[model]
	if not obj then
		return
	end
	if obj.highlight then
		pcall(function() obj.highlight:Destroy() end)
	end
	if obj.billboard then
		pcall(function() obj.billboard:Destroy() end)
	end
	if obj.tracer then
		pcall(function() obj.tracer:Remove() end)
	end
	if obj.box then
		pcall(function() obj.box:Remove() end)
	end
	NpcEsp[model] = nil
end

local function clearAllEspVisuals()
	for player in pairs(PlayerEsp) do
		cleanupPlayer(player)
	end
	for model in pairs(NpcEsp) do
		cleanupNpc(model)
	end
	cleanupAnchorDiamonds()
	table.clear(NpcRegistry)
	npcDirty = true
end

local function ensureAnchorDiamond(tier)
	if not hasDrawing then
		return nil
	end
	local d = AnchorDiamonds[tier]
	if not d then
		local poly = Drawing.new("Quad")
		poly.Thickness = 2
		poly.Filled = true
		poly.Color = NPC_COLORS.Enemy
		poly.Transparency = 0.85
		poly.Visible = false
		poly.PointA = OFF_SCREEN
		poly.PointB = OFF_SCREEN
		poly.PointC = OFF_SCREEN
		poly.PointD = OFF_SCREEN

		local label = Drawing.new("Text")
		label.Size = 13
		label.Center = true
		label.Outline = true
		label.Color = Color3.fromRGB(245, 225, 255)
		label.Visible = false
		label.Position = OFF_SCREEN

		d = { poly = poly, label = label }
		AnchorDiamonds[tier] = d
	end
	return d
end

local function ensurePlayerObjects(player)
	local obj = PlayerEsp[player]
	if not obj then
		obj = {}
		if hasDrawing then
			local tr = Drawing.new("Line")
			tr.Thickness = 1.25
			tr.Transparency = 1
			tr.Visible = false
			obj.tracer = tr

			local bx = Drawing.new("Square")
			bx.Thickness = 1.25
			bx.Filled = false
			bx.Transparency = 1
			bx.Visible = false
			obj.box = bx
		end
		PlayerEsp[player] = obj
	end

	local char = player.Character
	if char then
		if not obj.highlight or obj.highlight.Parent ~= char then
			if obj.highlight then
				pcall(function() obj.highlight:Destroy() end)
			end
			local hl = Instance.new("Highlight")
			hl.Name = "PlayerEspHighlight"
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Enabled = false
			hl.Parent = char
			obj.highlight = hl
		end

		local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if head and (not obj.billboard or obj.billboard.Parent ~= head) then
			if obj.billboard then
				pcall(function() obj.billboard:Destroy() end)
			end
			local bb = Instance.new("BillboardGui")
			bb.Name = "PlayerEspTag"
			bb.AlwaysOnTop = true
			bb.Size = UDim2.fromOffset(190, 22)
			bb.StudsOffset = Vector3.new(0, 2.8, 0)
			bb.Enabled = false
			bb.Parent = head

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 13
			lbl.TextStrokeTransparency = 0.25
			lbl.TextColor3 = PLAYER_COLORS.Innocent
			lbl.Text = player.DisplayName
			lbl.Parent = bb

			obj.billboard = bb
			obj.nameLabel = lbl
		end
	end
	return obj
end

local function ensureNpcObjects(entry)
	local model = entry.model
	local adornee = entry.adornee
	local obj = NpcEsp[model]
	if not obj then
		obj = {}
		if hasDrawing then
			local tr = Drawing.new("Line")
			tr.Thickness = 1.25
			tr.Transparency = 1
			tr.Visible = false
			obj.tracer = tr

			local bx = Drawing.new("Square")
			bx.Thickness = 1.25
			bx.Filled = false
			bx.Transparency = 1
			bx.Visible = false
			obj.box = bx
		end
		NpcEsp[model] = obj
	end

	if model:IsA("Model") and (not obj.highlight or obj.highlight.Parent ~= model) then
		if obj.highlight then
			pcall(function() obj.highlight:Destroy() end)
		end
		local hl = Instance.new("Highlight")
		hl.Name = "NpcEspHighlight"
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillTransparency = 0.65
		hl.OutlineTransparency = 0
		hl.Enabled = false
		hl.Parent = model
		obj.highlight = hl
	end

	if adornee and (not obj.billboard or obj.billboard.Parent ~= adornee) then
		if obj.billboard then
			pcall(function() obj.billboard:Destroy() end)
		end
		local bb = Instance.new("BillboardGui")
		bb.Name = "NpcEspTag"
		bb.AlwaysOnTop = true
		bb.Size = UDim2.fromOffset(230, 22)
		bb.StudsOffset = Vector3.new(0, 3.0, 0)
		bb.Enabled = false
		bb.Parent = adornee

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 13
		lbl.TextStrokeTransparency = 0.25
		lbl.Parent = bb

		obj.billboard = bb
		obj.nameLabel = lbl
	end
	return obj
end

local function getNpcRoots()
	local roots = {}
	local mapFolder = Workspace:FindFirstChild("Map")
	local questFolder = mapFolder and mapFolder:FindFirstChild("QuestNPC")
	local specialFolder = Workspace:FindFirstChild("Special Npcs")
	local monstersFolder = Workspace:FindFirstChild("Monsters")
	local spawnsFolder = Workspace:FindFirstChild("MonsterSpawns")
	if questFolder then table.insert(roots, questFolder) end
	if specialFolder then table.insert(roots, specialFolder) end
	if monstersFolder then table.insert(roots, monstersFolder) end
	if spawnsFolder then table.insert(roots, spawnsFolder) end
	return roots
end

local function rebuildNpcRegistry()
	table.clear(NpcRegistry)
	local seen = {}
	for _, root in ipairs(getNpcRoots()) do
		local candidates = (root.Name == "Monsters" or root.Name == "MonsterSpawns")
			and root:GetChildren()
			or root:GetDescendants()
		for _, desc in ipairs(candidates) do
			if desc:IsA("Model") and not seen[desc] then
				local group, label, key, tier = matchNpcModel(desc, root.Name)
				if group then
					local adornee = getModelAdornee(desc)
					if adornee then
						seen[desc] = true
						table.insert(NpcRegistry, {
							model = desc,
							adornee = adornee,
							group = group,
							label = label,
							key = key,
							tier = tier,
						})
					end
				end
			end
		end
	end
end

local function bindNpcWatchers()
	for _, root in ipairs(getNpcRoots()) do
		trackConn(root.DescendantAdded:Connect(function(desc)
			if desc:IsA("Model") or desc:IsA("BasePart") then
				npcDirty = true
			end
		end))
	end
end

local function anyEspActive()
	if State.DeviceMode == "Lite" then
		return false
	end
	if State.ShowInnocent or State.ShowHero or State.ShowVillain or State.PlayerChams or State.PlayerOutlines or State.PlayerNames or State.PlayerTracers or State.PlayerBoxes then
		return true
	end
	for _, v in pairs(State.QuestEnabled) do if v then return true end end
	for _, v in pairs(State.SellerEnabled) do if v then return true end end
	for _, v in pairs(State.EnemyTierEnabled) do if v then return true end end
	for _, v in pairs(State.EventEnabled) do if v then return true end end
	return false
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
		or State.NoClip
		or anyEspActive()
end

local function applyTheme()
	local t = currentTheme()
	for _, obj in ipairs(UIRefs.ThemedPrimary) do
		if obj and obj.Parent then
			obj.BackgroundColor3 = t.Primary
		end
	end
	for _, obj in ipairs(UIRefs.ThemedSurface) do
		if obj and obj.Parent then
			obj.BackgroundColor3 = t.Surface
		end
	end
	for _, obj in ipairs(UIRefs.ThemedControl) do
		if obj and obj.Parent then
			obj.BackgroundColor3 = t.Control
		end
	end
	for _, obj in ipairs(UIRefs.ThemedAccentBg) do
		if obj and obj.Parent then
			obj.BackgroundColor3 = t.Accent
		end
	end
	for _, s in ipairs(UIRefs.ThemedBorderStroke) do
		if s and s.Parent then
			s.Color = t.Border
		end
	end
	for _, s in ipairs(UIRefs.ThemedRingStroke) do
		if s and s.Parent then
			s.Color = t.Ring
		end
	end
	for _, obj in ipairs(UIRefs.ThemedText) do
		if obj and obj.Parent then
			if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
				obj.TextColor3 = t.Text
			else
				obj.BackgroundColor3 = t.Text
			end
		end
	end
	for _, obj in ipairs(UIRefs.ThemedMuted) do
		if obj and obj.Parent then
			if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
				obj.TextColor3 = t.Muted
			end
		end
	end

	for _, emblem in ipairs(UIRefs.Emblems) do
		applyEmblemStyle(emblem, t)
	end

	if UIRefs.ThemeDropdownBtn then
		UIRefs.ThemeDropdownBtn.Text = formatThemeLabel(State.Theme, t) .. " v"
		UIRefs.ThemeDropdownBtn.BackgroundColor3 = t.Control
		UIRefs.ThemeDropdownBtn.TextColor3 = t.Text
	end

	for tName, btn in pairs(UIRefs.TabButtons) do
		local selected = (tName == State.ActiveTab)
		btn.BackgroundColor3 = selected and t.Accent or t.Control
		if selected and t.soulActiveText then
			btn.TextColor3 = COLOR_BORDER
		else
			btn.TextColor3 = selected and t.Text or t.Muted
		end
		local tg = UIRefs.TabGlows[tName]
		if tg then
			tg.glow.BackgroundColor3 = t.Ring
			tg.glow.BackgroundTransparency = selected and 0.80 or 1
			tg.bar.BackgroundColor3 = (selected and t.soulActiveText) and COLOR_BORDER or t.Text
			tg.bar.Visible = selected
		end
	end

	for stateKey in pairs(UIRefs.ToggleButtons) do
		styleToggleButton(stateKey, State[stateKey] == true)
	end

	for _, refreshFn in ipairs(UIRefs.EspChecklistRefreshFns) do
		pcall(refreshFn)
	end

	local active = anyAutomationActive()
	for _, led in ipairs(UIRefs.YokeLEDs) do
		if led.core and led.core.Parent then
			led.core.BackgroundColor3 = active and t.Ring or t.Muted
		end
		if led.glow and led.glow.Parent then
			led.glow.BackgroundColor3 = t.Ring
			led.glow.BackgroundTransparency = active and 0.30 or 0.85
		end
	end

	if UIRefs.FloatingRingStroke then
		UIRefs.FloatingRingStroke.Color = active and t.Text or t.Ring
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
	if State.DeviceMode == "Lite" and (tabId == "ESP" or tabId == "Calculator") then
		tabId = "AUTO"
	end
	State.ActiveTab = tabId

	if UIRefs.ThemeDropdownList then
		UIRefs.ThemeDropdownList.Visible = false
	end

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
		State.AutoSideward = false
		State.AutoPunch = false
		State.AutoOrb = false
		State.AutoBulletPunch = false
		State.AutoSoulAttack = false
		State.WalkRun = false
		sendKeyUp(AutoFeatureMeta.WalkRun.actionKey)
		walkRunHeld = false
		clearAllEspVisuals()
	end

	local visibleTabs = isLite and { "AUTO", "Settings" } or { "AUTO", "ESP", "Calculator", "Settings" }
	local tabCount = #visibleTabs
	for i, tabName in ipairs(visibleTabs) do
		local holder = UIRefs.TabHolders[tabName]
		if holder then
			holder.Visible = true
			holder.Size = UDim2.new(1 / tabCount, -8, 1, -6)
			holder.Position = UDim2.new((i - 1) / tabCount, 4, 0, 3)
		end
	end
	if UIRefs.TabHolders["ESP"] then
		UIRefs.TabHolders["ESP"].Visible = not isLite
	end
	if UIRefs.TabHolders["Calculator"] then
		UIRefs.TabHolders["Calculator"].Visible = not isLite
	end

	if isLite and (State.ActiveTab == "ESP" or State.ActiveTab == "Calculator") then
		selectTab("AUTO")
	else
		selectTab(State.ActiveTab)
	end

	for key, row in pairs(UIRefs.AutoRows) do
		if row then
			row.Visible = (not isLite) or (LITE_AUTO_KEYS[key] == true)
		end
	end

	for key, lbl in pairs(UIRefs.AutoKeyLabels) do
		if lbl then
			lbl.Visible = not isLite
		end
	end

	if UIRefs.NoClipKeyLabel then
		UIRefs.NoClipKeyLabel.Visible = not isLite
	end

	for _, sec in ipairs(UIRefs.SectionHeaders) do
		local anyVisible = false
		for _, row in ipairs(sec.rows) do
			if row and row.Visible then
				anyVisible = true
				break
			end
		end
		sec.holder.Visible = anyVisible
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
		UIRefs.DeviceModeBtn.BackgroundColor3 = isLite and t.Accent or t.Control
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
	if not vis then
		hideAllAnchorDiamonds()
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
	State.NoClip = false
	State.ListeningForUiKey = false

	-- Stop all ESP toggles + visuals
	State.ShowInnocent = false
	State.ShowHero = false
	State.ShowVillain = false
	State.PlayerChams = false
	State.PlayerOutlines = false
	State.PlayerNames = false
	State.PlayerTracers = false
	State.PlayerBoxes = false
	for k in pairs(State.QuestEnabled) do State.QuestEnabled[k] = false end
	for k in pairs(State.SellerEnabled) do State.SellerEnabled[k] = false end
	for k in pairs(State.EnemyTierEnabled) do State.EnemyTierEnabled[k] = false end
	for k in pairs(State.EventEnabled) do State.EventEnabled[k] = false end
	clearAllEspVisuals()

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
	table.clear(ActiveDrags)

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
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

-- Floating Yoke Badge
local initialBadgePos = UDim2.new(0, 18, 0.5, -32)
if type(saved.WatcherBtnPos) == "table" then
	initialBadgePos = UDim2.new(
		saved.WatcherBtnPos.xs or 0,
		saved.WatcherBtnPos.xo or 18,
		saved.WatcherBtnPos.ys or 0.5,
		saved.WatcherBtnPos.yo or -32
	)
end

local floatingBtn = Instance.new("TextButton")
floatingBtn.Name = "FloatingAutopilotBtn"
floatingBtn.Size = UDim2.fromOffset(64, 64)
floatingBtn.Position = initialBadgePos
floatingBtn.BackgroundColor3 = currentTheme().Surface
floatingBtn.Text = ""
floatingBtn.AutoButtonColor = false
floatingBtn.Active = true
floatingBtn.Modal = false
floatingBtn.Visible = false
floatingBtn.ZIndex = 60
floatingBtn.Parent = screenGui
UIRefs.FloatingBadgeBtn = floatingBtn
addCorner(floatingBtn, 16)
registerThemed(floatingBtn, "surface")
local floatingStroke = applyStroke(floatingBtn, 2.2, 0.05, "ring")
UIRefs.FloatingRingStroke = floatingStroke

local floatingEmblem = buildFiveLayerEmblem(floatingBtn, 56, 61, 0.95)
UIRefs.FloatingEmblem = floatingEmblem

attachDrag("WatcherRune", floatingBtn, floatingBtn, {
	threshold = 5,
	onRelease = function(state)
		if state.moved then
			saved.WatcherBtnPos = {
				xs = floatingBtn.Position.X.Scale,
				xo = math.round(floatingBtn.Position.X.Offset),
				ys = floatingBtn.Position.Y.Scale,
				yo = math.round(floatingBtn.Position.Y.Offset),
			}
			persistDesignState()
		else
			setPanelMinimized(false)
		end
	end,
})

-- Main Frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainPanel"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Size = UDim2.fromOffset(BASE_WIDTH, BASE_HEIGHT)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.BackgroundColor3 = currentTheme().Primary
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.Visible = false
mainFrame.ZIndex = 5
mainFrame.Parent = screenGui
UIRefs.MainFrame = mainFrame
table.insert(UIRefs.SkinnableFrames, mainFrame)
registerThemed(mainFrame, "primary")
addCorner(mainFrame, 14)
applyStroke(mainFrame, 2, 0.05, "border")

-- Background 5-layer Rune Sigil Watermark
local watermarkHolder = Instance.new("Frame")
watermarkHolder.Name = "RuneWatermark"
watermarkHolder.AnchorPoint = Vector2.new(0.5, 0.5)
watermarkHolder.Position = UDim2.fromScale(0.5, 0.54)
watermarkHolder.Size = UDim2.fromOffset(260, 260)
watermarkHolder.BackgroundTransparency = 1
watermarkHolder.BorderSizePixel = 0
watermarkHolder.Active = false
watermarkHolder.ZIndex = 6
watermarkHolder.Parent = mainFrame
UIRefs.WatermarkEmblem = buildFiveLayerEmblem(watermarkHolder, 260, 6, 0.16)

local uiScale = Instance.new("UIScale")
uiScale.Scale = 1.0
uiScale.Parent = mainFrame
UIRefs.UiScale = uiScale

-- Header
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, -24, 0, 62)
header.Position = UDim2.fromOffset(12, 12)
header.BackgroundColor3 = currentTheme().Surface
header.BorderSizePixel = 0
header.ZIndex = 7
header.Parent = mainFrame
registerThemed(header, "surface")
addCorner(header, 9)
applyStroke(header, 1.3, 0.1, "border")

createFlightYokeIcon(header, 44, UDim2.fromOffset(32, 31), Vector2.new(0.5, 0.5), 8)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -156, 1, 0)
titleLabel.Position = UDim2.fromOffset(64, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "The Autopilot"
titleLabel.TextColor3 = currentTheme().Text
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
minBtn.BackgroundColor3 = currentTheme().Control
minBtn.BorderSizePixel = 0
minBtn.Text = "—"
minBtn.TextColor3 = currentTheme().Text
minBtn.Font = FONT_TITLE
minBtn.TextSize = 15
minBtn.ZIndex = 8
minBtn.Parent = header
registerThemed(minBtn, "control")
registerThemed(minBtn, "text")
addCorner(minBtn, 6)
applyStroke(minBtn, 1.1, 0.1, "border")
minBtn.MouseButton1Click:Connect(function()
	setPanelMinimized(true)
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.Size = UDim2.fromOffset(32, 32)
closeBtn.Position = UDim2.new(1, -42, 0.5, -16)
closeBtn.BackgroundColor3 = currentTheme().Control
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = currentTheme().Text
closeBtn.Font = FONT_TITLE
closeBtn.TextSize = 14
closeBtn.ZIndex = 8
closeBtn.Parent = header
registerThemed(closeBtn, "control")
registerThemed(closeBtn, "text")
addCorner(closeBtn, 6)
applyStroke(closeBtn, 1.1, 0.1, "border")
closeBtn.MouseButton1Click:Connect(function()
	setPanelVisible(false)
end)

attachDrag("MainPanel", header, mainFrame, {
	threshold = 2,
	exclude = {
		[minBtn] = true,
		[closeBtn] = true,
	},
})

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(1, -24, 0, 40)
tabBar.Position = UDim2.fromOffset(12, 82)
tabBar.BackgroundColor3 = currentTheme().Surface
tabBar.BorderSizePixel = 0
tabBar.ZIndex = 7
tabBar.Parent = mainFrame
registerThemed(tabBar, "surface")
addCorner(tabBar, 9)
applyStroke(tabBar, 1.2, 0.1, "border")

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
	glow.BackgroundColor3 = t.Ring
	glow.BackgroundTransparency = 1
	glow.BorderSizePixel = 0
	glow.ZIndex = 7
	glow.Parent = holder
	addCorner(glow, 8)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromScale(1, 1)
	btn.BackgroundColor3 = t.Control
	btn.BorderSizePixel = 0
	btn.Text = displayText
	btn.TextColor3 = t.Muted
	btn.Font = FONT_TITLE
	btn.TextSize = 13
	btn.ZIndex = 9
	btn.Parent = holder
	addCorner(btn, 6)
	applyStroke(btn, 1, 0.15, "border")

	local underline = Instance.new("Frame")
	underline.Name = "ActiveBar"
	underline.Size = UDim2.new(0.7, 0, 0, 2)
	underline.Position = UDim2.new(0.15, 0, 1, -3)
	underline.BackgroundColor3 = t.Text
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
	page.ScrollBarImageColor3 = t.Ring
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

local function addSectionHeader(parent, text, order, trackedRows)
	local t = currentTheme()
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -10, 0, 24)
	holder.BackgroundTransparency = 1
	holder.LayoutOrder = order
	holder.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -8, 1, 0)
	lbl.Position = UDim2.fromOffset(4, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text:upper()
	lbl.TextColor3 = t.Text
	lbl.Font = FONT_TITLE
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = holder
	registerThemed(lbl, "text")

	if trackedRows then
		table.insert(UIRefs.SectionHeaders, { holder = holder, rows = trackedRows })
	end
	return holder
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
	glow.BackgroundColor3 = t.Ring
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
	applyStroke(outerRing, 1.1, 0.15, "ring")

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(82, 28)
	btn.Position = UDim2.fromScale(0.5, 0.5)
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.BackgroundColor3 = t.Control
	btn.BorderSizePixel = 0
	btn.Text = "OFF"
	btn.TextColor3 = t.Text
	btn.Font = FONT_TITLE
	btn.TextSize = 12
	btn.Parent = holder
	addCorner(btn, 6)
	applyStroke(btn, 1, 0.15, "border")

	UIRefs.ToggleButtons[stateKey] = btn
	UIRefs.ToggleRings[stateKey] = { outer = outerRing, glow = glow }
	return btn
end

local function addAutoFeatureRow(parent, stateKey, order)
	local t = currentTheme()
	local meta = AutoFeatureMeta[stateKey]

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.54, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = meta.label
	lbl.TextColor3 = t.Text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	local keyLbl = Instance.new("TextLabel")
	keyLbl.Size = UDim2.fromOffset(76, 26)
	keyLbl.Position = UDim2.new(1, -184, 0.5, -13)
	keyLbl.BackgroundColor3 = t.Primary
	keyLbl.BorderSizePixel = 0
	keyLbl.Text = meta.keyLabel
	keyLbl.TextColor3 = t.Muted
	keyLbl.Font = FONT_BODY
	keyLbl.TextSize = 12
	keyLbl.Parent = row
	registerThemed(keyLbl, "primary")
	registerThemed(keyLbl, "muted")
	addCorner(keyLbl, 5)
	applyStroke(keyLbl, 1, 0.25, "border")
	UIRefs.AutoKeyLabels[stateKey] = keyLbl

	local btn = createConcentricToggle(row, stateKey)
	btn.MouseButton1Click:Connect(function()
		onStateToggled(stateKey, not State[stateKey])
	end)

	UIRefs.AutoRows[stateKey] = row
	return row
end

local function addEspToggleRow(parent, labelText, stateKey, order, tagColor)
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.72, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = tagColor or t.Text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	if not tagColor then
		registerThemed(lbl, "text")
	end

	local btn = createConcentricToggle(row, stateKey)
	btn.MouseButton1Click:Connect(function()
		onStateToggled(stateKey, not State[stateKey])
	end)
	return row
end

local function addEspChecklistDrawer(parent, headerTitle, accentColor, items, mapTable, order)
	local t = currentTheme()
	local expanded = false

	local drawerHolder = Instance.new("Frame")
	drawerHolder.Size = UDim2.new(1, -10, 0, 44)
	drawerHolder.BackgroundTransparency = 1
	drawerHolder.LayoutOrder = order
	drawerHolder.Parent = parent

	local headerBtn = Instance.new("TextButton")
	headerBtn.Size = UDim2.new(1, 0, 0, 44)
	headerBtn.BackgroundColor3 = t.Surface
	headerBtn.BorderSizePixel = 0
	headerBtn.Text = ""
	headerBtn.AutoButtonColor = false
	headerBtn.Parent = drawerHolder
	registerThemed(headerBtn, "surface")
	addCorner(headerBtn, 7)
	applyStroke(headerBtn, 1, 0.15, "border")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -48, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = headerTitle
	lbl.TextColor3 = accentColor
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = headerBtn

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.fromOffset(28, 28)
	arrow.Position = UDim2.new(1, -36, 0.5, -14)
	arrow.BackgroundColor3 = t.Control
	arrow.BorderSizePixel = 0
	arrow.Text = "+"
	arrow.TextColor3 = t.Text
	arrow.Font = FONT_TITLE
	arrow.TextSize = 14
	arrow.Parent = headerBtn
	registerThemed(arrow, "control")
	registerThemed(arrow, "text")
	addCorner(arrow, 5)
	applyStroke(arrow, 1, 0.15, "border")

	local drawer = Instance.new("Frame")
	drawer.Size = UDim2.new(1, 0, 0, #items * 34 + 10)
	drawer.Position = UDim2.fromOffset(0, 50)
	drawer.BackgroundColor3 = t.Primary
	drawer.BorderSizePixel = 0
	drawer.Visible = false
	drawer.Parent = drawerHolder
	registerThemed(drawer, "primary")
	addCorner(drawer, 7)
	applyStroke(drawer, 1, 0.15, "border")

	local dList = Instance.new("UIListLayout", drawer)
	dList.Padding = UDim.new(0, 4)
	dList.SortOrder = Enum.SortOrder.LayoutOrder

	local dPad = Instance.new("UIPadding", drawer)
	dPad.PaddingTop = UDim.new(0, 5)
	dPad.PaddingBottom = UDim.new(0, 5)
	dPad.PaddingLeft = UDim.new(0, 5)
	dPad.PaddingRight = UDim.new(0, 5)

	local rowRefreshers = {}
	for idx, itemName in ipairs(items) do
		local cur = currentTheme()
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, 0, 0, 30)
		row.LayoutOrder = idx
		row.BackgroundColor3 = cur.Control
		row.BorderSizePixel = 0
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = drawer
		registerThemed(row, "control")
		addCorner(row, 5)
		applyStroke(row, 1, 0.20, "border")

		local box = Instance.new("TextLabel")
		box.Size = UDim2.fromOffset(20, 20)
		box.Position = UDim2.fromOffset(6, 5)
		box.Font = FONT_TITLE
		box.TextSize = 12
		box.Parent = row
		addCorner(box, 4)

		local itemLbl = Instance.new("TextLabel")
		itemLbl.Size = UDim2.new(1, -36, 1, 0)
		itemLbl.Position = UDim2.fromOffset(32, 0)
		itemLbl.BackgroundTransparency = 1
		itemLbl.Text = itemName
		itemLbl.TextColor3 = cur.Text
		itemLbl.Font = FONT_BODY
		itemLbl.TextSize = 12
		itemLbl.TextXAlignment = Enum.TextXAlignment.Left
		itemLbl.Parent = row
		registerThemed(itemLbl, "text")

		local function refreshRow()
			local c = currentTheme()
			local on = mapTable[itemName] == true
			box.Text = on and "✓" or ""
			box.BackgroundColor3 = on and accentColor or c.Primary
			box.TextColor3 = c.Border
		end

		trackConn(row.MouseButton1Click:Connect(function()
			mapTable[itemName] = not mapTable[itemName]
			npcDirty = true
			refreshRow()
			if mapTable == State.EnemyTierEnabled and not mapTable[itemName] then
				local tierPrefix = itemName:match("^(T%d+)")
				if tierPrefix then
					destroyAnchorDiamond(tierPrefix)
				end
			end
			refreshAllVisuals()
		end))
		refreshRow()
		table.insert(rowRefreshers, refreshRow)
	end

	local function syncDrawer()
		drawer.Visible = expanded
		arrow.Text = expanded and "-" or "+"
		drawerHolder.Size = UDim2.new(1, -10, 0, expanded and (56 + #items * 34 + 10) or 44)
		for _, fn in ipairs(rowRefreshers) do
			fn()
		end
		syncAllScrollFrames()
	end

	trackConn(headerBtn.MouseButton1Click:Connect(function()
		expanded = not expanded
		syncDrawer()
	end))

	table.insert(UIRefs.EspChecklistRefreshFns, syncDrawer)
	return drawerHolder
end

local function addToggleRow(parent, labelText, stateKey, order, liteEligible, keyTag)
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.54, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = t.Text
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
		keyLbl.BackgroundColor3 = t.Primary
		keyLbl.BorderSizePixel = 0
		keyLbl.Text = keyTag
		keyLbl.TextColor3 = t.Muted
		keyLbl.Font = FONT_BODY
		keyLbl.TextSize = 12
		keyLbl.Parent = row
		registerThemed(keyLbl, "primary")
		registerThemed(keyLbl, "muted")
		addCorner(keyLbl, 5)
		applyStroke(keyLbl, 1, 0.25, "border")
		if stateKey == "NoClip" then
			UIRefs.NoClipKeyLabel = keyLbl
		end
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
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.50, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = t.Text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	local minusBtn = Instance.new("TextButton")
	minusBtn.Size = UDim2.fromOffset(30, 28)
	minusBtn.Position = UDim2.new(1, -166, 0.5, -14)
	minusBtn.BackgroundColor3 = t.Control
	minusBtn.BorderSizePixel = 0
	minusBtn.Text = "-"
	minusBtn.TextColor3 = t.Text
	minusBtn.Font = FONT_TITLE
	minusBtn.TextSize = 15
	minusBtn.Parent = row
	registerThemed(minusBtn, "control")
	registerThemed(minusBtn, "text")
	addCorner(minusBtn, 5)
	applyStroke(minusBtn, 1, 0.15, "border")

	local box = Instance.new("TextBox")
	box.Size = UDim2.fromOffset(94, 28)
	box.Position = UDim2.new(1, -130, 0.5, -14)
	box.BackgroundColor3 = t.Primary
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Text = formatTextFn(getValueFn())
	box.TextColor3 = t.Text
	box.Font = FONT_BODY
	box.TextSize = 13
	box.Parent = row
	registerThemed(box, "primary")
	registerThemed(box, "text")
	addCorner(box, 5)
	applyStroke(box, 1, 0.15, "border")

	local plusBtn = Instance.new("TextButton")
	plusBtn.Size = UDim2.fromOffset(30, 28)
	plusBtn.Position = UDim2.new(1, -32, 0.5, -14)
	plusBtn.BackgroundColor3 = t.Accent
	plusBtn.BorderSizePixel = 0
	plusBtn.Text = "+"
	plusBtn.TextColor3 = t.Text
	plusBtn.Font = FONT_TITLE
	plusBtn.TextSize = 15
	plusBtn.Parent = row
	registerThemed(plusBtn, "accentBg")
	registerThemed(plusBtn, "text")
	addCorner(plusBtn, 5)
	applyStroke(plusBtn, 1, 0.15, "border")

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
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.54, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = t.Text
	lbl.Font = FONT_BODY
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.43, -10, 0, 28)
	box.Position = UDim2.new(0.56, 0, 0.5, -14)
	box.BackgroundColor3 = t.Primary
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.PlaceholderText = placeholderText or ""
	box.PlaceholderColor3 = t.Muted
	box.Text = initialText
	box.TextColor3 = t.Text
	box.Font = FONT_BODY
	box.TextSize = 13
	box.Parent = row
	registerThemed(box, "primary")
	registerThemed(box, "text")
	addCorner(box, 5)
	applyStroke(box, 1, 0.15, "border")

	box.FocusLost:Connect(function()
		onChangedFn(box.Text)
		if UIRefs.CalcUpdateFn then
			pcall(UIRefs.CalcUpdateFn)
		end
	end)

	return box
end

-- Tabs (AUTO -> ESP -> CALCULATOR -> SETTINGS)
local autoPage = createTabButton("AUTO", "AUTO", 1, 4)
local espPage = createTabButton("ESP", "ESP", 2, 4)
local calcPage = createTabButton("Calculator", "CALCULATOR", 3, 4)
local settingsPage = createTabButton("Settings", "SETTINGS", 4, 4)

-- AUTO Tab
local moveRow = addAutoFeatureRow(autoPage, "AutoMove", 2)
local jumpRow = addAutoFeatureRow(autoPage, "AutoJump", 3)
local forwardRow = addAutoFeatureRow(autoPage, "AutoForward", 4)
local sidewardRow = addAutoFeatureRow(autoPage, "AutoSideward", 5)
addSectionHeader(autoPage, "Movements", 1, { moveRow, jumpRow, forwardRow, sidewardRow })

local punchRow = addAutoFeatureRow(autoPage, "AutoPunch", 7)
local orbRow = addAutoFeatureRow(autoPage, "AutoOrb", 8)
local bulletRow = addAutoFeatureRow(autoPage, "AutoBulletPunch", 9)
local soulRow = addAutoFeatureRow(autoPage, "AutoSoulAttack", 10)
addSectionHeader(autoPage, "Combat", 6, { punchRow, orbRow, bulletRow, soulRow })

local walkRunRow = addAutoFeatureRow(autoPage, "WalkRun", 12)
local auraRow = addAutoFeatureRow(autoPage, "AuraToggle", 13)
addSectionHeader(autoPage, "Toggles", 11, { walkRunRow, auraRow })

-- ESP Tab (styled identically to The Autopilot)
addSectionHeader(espPage, "Player ESP", 1)
addEspToggleRow(espPage, "Show Innocents (Gray)", "ShowInnocent", 2, PLAYER_COLORS.Innocent)
addEspToggleRow(espPage, "Show Heroes (Blue)", "ShowHero", PLAYER_COLORS.Hero)
addEspToggleRow(espPage, "Show Villains (Red)", "ShowVillain", PLAYER_COLORS.Villain)
addEspToggleRow(espPage, "Character Chams", "PlayerChams", 3)
addEspToggleRow(espPage, "Outlines", "PlayerOutlines", 4)
addEspToggleRow(espPage, "Names (Default ON)", "PlayerNames", 5)
addEspToggleRow(espPage, "Tracers" .. (hasDrawing and "" or " (N/A)"), "PlayerTracers", 6)
addEspToggleRow(espPage, "2D Boxes" .. (hasDrawing and "" or " (N/A)"), "PlayerBoxes", 7)

addSectionHeader(espPage, "NPC ESP", 8)
addEspChecklistDrawer(espPage, "Quest Givers (Yellow)", NPC_COLORS.Quest, QUEST_NPCS, State.QuestEnabled, 9)
addEspChecklistDrawer(espPage, "Sellers (Green)", NPC_COLORS.Seller, SELLER_NPCS, State.SellerEnabled, 10)
addEspChecklistDrawer(espPage, "Enemies/Gangs (Purple)", NPC_COLORS.Enemy, ENEMY_TIERS, State.EnemyTierEnabled, 11)
addEspChecklistDrawer(espPage, "Event Bosses (Orange)", NPC_COLORS.Event, EVENT_NPCS, State.EventEnabled, 12)

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 46)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 13
	row.Parent = espPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")

	local refreshBtn = Instance.new("TextButton")
	refreshBtn.Size = UDim2.new(1, -16, 0, 32)
	refreshBtn.Position = UDim2.fromOffset(8, 7)
	refreshBtn.BackgroundColor3 = t.Control
	refreshBtn.BorderSizePixel = 0
	refreshBtn.Text = "Refresh NPCs"
	refreshBtn.TextColor3 = t.Text
	refreshBtn.Font = FONT_TITLE
	refreshBtn.TextSize = 13
	refreshBtn.Parent = row
	registerThemed(refreshBtn, "control")
	registerThemed(refreshBtn, "text")
	addCorner(refreshBtn, 6)
	applyStroke(refreshBtn, 1, 0.15, "border")

	refreshBtn.MouseButton1Click:Connect(function()
		npcDirty = true
		rebuildNpcRegistry()
		refreshBtn.Text = "NPCs Refreshed!"
		task.delay(1.2, function()
			if refreshBtn and not State.ScriptTerminated then
				refreshBtn.Text = "Refresh NPCs"
			end
		end)
	end)
end

-- CALCULATOR Tab
addSectionHeader(calcPage, "Quick Mode Stat Calculator", 1)

local statSelectorBtn = nil
do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 2
	row.Parent = calcPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.45, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Stat"
	lbl.TextColor3 = t.Text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	registerThemed(lbl, "text")

	statSelectorBtn = Instance.new("TextButton")
	statSelectorBtn.Size = UDim2.new(0.51, -10, 0, 28)
	statSelectorBtn.Position = UDim2.new(0.48, 0, 0.5, -14)
	statSelectorBtn.BackgroundColor3 = t.Control
	statSelectorBtn.BorderSizePixel = 0
	statSelectorBtn.Text = STAT_LIST[State.CalcStatIndex] .. " >"
	statSelectorBtn.TextColor3 = t.Text
	statSelectorBtn.Font = FONT_TITLE
	statSelectorBtn.TextSize = 13
	statSelectorBtn.Parent = row
	registerThemed(statSelectorBtn, "control")
	registerThemed(statSelectorBtn, "text")
	addCorner(statSelectorBtn, 5)
	applyStroke(statSelectorBtn, 1, 0.15, "border")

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
	card.BackgroundColor3 = t.Surface
	card.BorderSizePixel = 0
	card.LayoutOrder = 6
	card.Parent = calcPage
	registerThemed(card, "surface")
	addCorner(card, 8)
	applyStroke(card, 1.4, 0.1, "border")

	statResultLabel = Instance.new("TextLabel")
	statResultLabel.Size = UDim2.new(1, -20, 1, -14)
	statResultLabel.Position = UDim2.fromOffset(10, 7)
	statResultLabel.BackgroundTransparency = 1
	statResultLabel.Text = "Calculating..."
	statResultLabel.TextColor3 = t.Text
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
	card.BackgroundColor3 = t.Surface
	card.BorderSizePixel = 0
	card.LayoutOrder = 10
	card.Parent = calcPage
	registerThemed(card, "surface")
	addCorner(card, 8)
	applyStroke(card, 1.4, 0.1, "border")

	tpmResultLabel = Instance.new("TextLabel")
	tpmResultLabel.Size = UDim2.new(1, -20, 1, -14)
	tpmResultLabel.Position = UDim2.fromOffset(10, 7)
	tpmResultLabel.BackgroundTransparency = 1
	tpmResultLabel.Text = "Calculating..."
	tpmResultLabel.TextColor3 = t.Text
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

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 2
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")
	table.insert(UIRefs.LiteSettingsRows, row)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.46, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Theme"
	lbl.TextColor3 = t.Text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	registerThemed(lbl, "text")

	local ddBtn = Instance.new("TextButton")
	ddBtn.Size = UDim2.new(0.50, -10, 0, 28)
	ddBtn.Position = UDim2.new(0.49, 0, 0.5, -14)
	ddBtn.BackgroundColor3 = t.Control
	ddBtn.BorderSizePixel = 0
	ddBtn.Text = formatThemeLabel(State.Theme, t) .. " v"
	ddBtn.TextColor3 = t.Text
	ddBtn.Font = FONT_TITLE
	ddBtn.TextSize = 12
	ddBtn.TextTruncate = Enum.TextTruncate.AtEnd
	ddBtn.Parent = row
	addCorner(ddBtn, 5)
	applyStroke(ddBtn, 1, 0.15, "border")
	UIRefs.ThemeDropdownBtn = ddBtn

	local list = Instance.new("ScrollingFrame")
	list.Name = "ThemeDropdownList"
	list.Size = UDim2.new(1, -10, 0, 196)
	list.BackgroundColor3 = COLOR_BORDER
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 5
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.fromOffset(0, 0)
	list.Visible = false
	list.LayoutOrder = 3
	list.ZIndex = 20
	list.Parent = settingsPage
	addCorner(list, 7)
	applyStroke(list, 1.4, 0.05, "border")
	UIRefs.ThemeDropdownList = list
	table.insert(UIRefs.LiteSettingsRows, list)

	local tLayout = Instance.new("UIListLayout")
	tLayout.Padding = UDim.new(0, 4)
	tLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tLayout.Parent = list

	local tPad = Instance.new("UIPadding")
	tPad.PaddingTop = UDim.new(0, 4)
	tPad.PaddingBottom = UDim.new(0, 4)
	tPad.PaddingLeft = UDim.new(0, 4)
	tPad.PaddingRight = UDim.new(0, 4)
	tPad.Parent = list

	for idx, themeName in ipairs(RUNE_ORDER) do
		local th = THEMES[themeName]
		local opt = Instance.new("TextButton")
		opt.Size = UDim2.new(1, 0, 0, 30)
		opt.LayoutOrder = idx
		opt.BackgroundColor3 = th.Primary
		opt.BorderSizePixel = 0
		opt.Text = formatThemeLabel(themeName, th)
		opt.Font = FONT_TITLE
		opt.TextSize = 12
		opt.TextColor3 = th.Text
		opt.ZIndex = 21
		opt.Parent = list
		addCorner(opt, 5)
		applyStroke(opt, 1.1, 0.15, "border")
		trackConn(opt.MouseButton1Click:Connect(function()
			State.Theme = themeName
			persistDesignState()
			list.Visible = false
			applyTheme()
			syncAllScrollFrames()
		end))
	end

	trackConn(ddBtn.MouseButton1Click:Connect(function()
		list.Visible = not list.Visible
		syncAllScrollFrames()
	end))
end

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 4
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")
	table.insert(UIRefs.LiteSettingsRows, row)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.58, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Device Mode (Full / Lite)"
	lbl.TextColor3 = t.Text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	registerThemed(lbl, "text")

	local modeBtn = Instance.new("TextButton")
	modeBtn.Size = UDim2.fromOffset(110, 28)
	modeBtn.Position = UDim2.new(1, -120, 0.5, -14)
	modeBtn.BackgroundColor3 = t.Control
	modeBtn.BorderSizePixel = 0
	modeBtn.Text = State.DeviceMode
	modeBtn.TextColor3 = t.Text
	modeBtn.Font = FONT_TITLE
	modeBtn.TextSize = 13
	modeBtn.Parent = row
	registerThemed(modeBtn, "text")
	addCorner(modeBtn, 5)
	applyStroke(modeBtn, 1, 0.15, "border")
	UIRefs.DeviceModeBtn = modeBtn

	modeBtn.MouseButton1Click:Connect(function()
		setDeviceMode((State.DeviceMode == "Full") and "Lite" or "Full")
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
	5,
	true
)

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 6
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")
	table.insert(UIRefs.LiteSettingsRows, row)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.44, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Jump Interval (Def 0.15s)"
	lbl.TextColor3 = t.Text
	lbl.Font = FONT_BODY
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	registerThemed(lbl, "text")

	local box = Instance.new("TextBox")
	box.Size = UDim2.fromOffset(78, 28)
	box.Position = UDim2.new(1, -200, 0.5, -14)
	box.BackgroundColor3 = t.Primary
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Text = string.format("%.2fs", State.JumpInterval)
	box.TextColor3 = t.Text
	box.Font = FONT_BODY
	box.TextSize = 13
	box.Parent = row
	registerThemed(box, "primary")
	registerThemed(box, "text")
	addCorner(box, 5)
	applyStroke(box, 1, 0.15, "border")

	local okBtn = Instance.new("TextButton")
	okBtn.Size = UDim2.fromOffset(42, 28)
	okBtn.Position = UDim2.new(1, -116, 0.5, -14)
	okBtn.BackgroundColor3 = t.Control
	okBtn.BorderSizePixel = 0
	okBtn.Text = "OK"
	okBtn.TextColor3 = t.Text
	okBtn.Font = FONT_TITLE
	okBtn.TextSize = 12
	okBtn.Parent = row
	registerThemed(okBtn, "control")
	registerThemed(okBtn, "text")
	addCorner(okBtn, 5)
	applyStroke(okBtn, 1, 0.15, "border")

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Size = UDim2.fromOffset(66, 28)
	toggleBtn.Position = UDim2.new(1, -68, 0.5, -14)
	toggleBtn.BackgroundColor3 = t.Control
	toggleBtn.BorderSizePixel = 0
	toggleBtn.Text = "OFF"
	toggleBtn.TextColor3 = t.Text
	toggleBtn.Font = FONT_TITLE
	toggleBtn.TextSize = 12
	toggleBtn.Parent = row
	registerThemed(toggleBtn, "text")
	addCorner(toggleBtn, 5)
	applyStroke(toggleBtn, 1, 0.15, "border")

	local function syncJumpIntervalUI()
		local cur = currentTheme()
		box.Text = string.format("%.2fs", State.JumpInterval)
		toggleBtn.Text = State.CustomJumpInterval and "ON" or "OFF"
		toggleBtn.BackgroundColor3 = State.CustomJumpInterval and cur.Accent or cur.Control
		if State.CustomJumpInterval and cur.soulActiveText then
			toggleBtn.TextColor3 = COLOR_BORDER
		else
			toggleBtn.TextColor3 = cur.Text
		end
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

addToggleRow(settingsPage, "No Clip", "NoClip", 7, true, State.NoClipKey.Name)
addToggleRow(settingsPage, "Full Bright", "FullBright", 8, true)
addToggleRow(settingsPage, "Night Mode", "NightMode", 9, true)

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 44)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 10
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")
	table.insert(UIRefs.FullOnlySettingsRows, row)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.55, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = "UI Toggle"
	lbl.TextColor3 = t.Text
	lbl.Font = FONT_BODY
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	registerThemed(lbl, "text")

	local keyBtn = Instance.new("TextButton")
	keyBtn.Size = UDim2.fromOffset(138, 28)
	keyBtn.Position = UDim2.new(1, -148, 0.5, -14)
	keyBtn.BackgroundColor3 = t.Control
	keyBtn.BorderSizePixel = 0
	keyBtn.Text = "Key: " .. State.UiToggleKey.Name
	keyBtn.TextColor3 = t.Text
	keyBtn.Font = FONT_TITLE
	keyBtn.TextSize = 12
	keyBtn.Parent = row
	registerThemed(keyBtn, "control")
	registerThemed(keyBtn, "text")
	addCorner(keyBtn, 5)
	applyStroke(keyBtn, 1, 0.15, "border")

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
	11,
	false
)

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 46)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 12
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")
	table.insert(UIRefs.FullOnlySettingsRows, row)

	local copyBtn = Instance.new("TextButton")
	copyBtn.Size = UDim2.new(1, -16, 0, 32)
	copyBtn.Position = UDim2.fromOffset(8, 7)
	copyBtn.BackgroundColor3 = t.Control
	copyBtn.BorderSizePixel = 0
	copyBtn.Text = "Copy Wiki Link (superpowertrainingsimulator.wiki)"
	copyBtn.TextColor3 = t.Text
	copyBtn.Font = FONT_TITLE
	copyBtn.TextSize = 13
	copyBtn.Parent = row
	registerThemed(copyBtn, "control")
	registerThemed(copyBtn, "text")
	addCorner(copyBtn, 6)
	applyStroke(copyBtn, 1, 0.15, "border")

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
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 13
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")
	table.insert(UIRefs.FullOnlySettingsRows, row)

	local stopBtn = Instance.new("TextButton")
	stopBtn.Size = UDim2.new(1, -16, 0, 32)
	stopBtn.Position = UDim2.fromOffset(8, 7)
	stopBtn.BackgroundColor3 = t.Accent
	stopBtn.BorderSizePixel = 0
	stopBtn.Text = "STOP ALL"
	stopBtn.TextColor3 = t.Text
	stopBtn.Font = FONT_TITLE
	stopBtn.TextSize = 13
	stopBtn.Parent = row
	registerThemed(stopBtn, "accentBg")
	registerThemed(stopBtn, "text")
	addCorner(stopBtn, 6)
	applyStroke(stopBtn, 1, 0.15, "border")
	stopBtn.MouseButton1Click:Connect(stopAllAutomations)
end

do
	local t = currentTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 46)
	row.BackgroundColor3 = t.Surface
	row.BorderSizePixel = 0
	row.LayoutOrder = 14
	row.Parent = settingsPage
	registerThemed(row, "surface")
	addCorner(row, 7)
	applyStroke(row, 1, 0.15, "border")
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
	applyStroke(termBtn, 1, 0.15, "border")
	termBtn.MouseButton1Click:Connect(terminateScript)
end

-- Footer
local footer = Instance.new("Frame")
footer.Name = "FooterStrip"
footer.Size = UDim2.new(1, -24, 0, 28)
footer.Position = UDim2.new(0, 12, 1, -40)
footer.BackgroundColor3 = currentTheme().Surface
footer.BorderSizePixel = 0
footer.ZIndex = 7
footer.Parent = mainFrame
registerThemed(footer, "surface")
addCorner(footer, 7)
applyStroke(footer, 1, 0.15, "border")

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.45, 0, 1, 0)
statusLbl.Position = UDim2.fromOffset(10, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "STATUS: READY"
statusLbl.TextColor3 = currentTheme().Text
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
modeLbl.TextColor3 = currentTheme().Muted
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

	if activeSkipBtn and activeSkipBtn.Parent then
		activeSkipBtn:Destroy()
		activeSkipBtn = nil
	end

	local splashFrame = Instance.new("Frame")
	splashFrame.Name = "AutopilotSplash"
	splashFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	splashFrame.Size = UDim2.fromOffset(420, 236)
	splashFrame.Position = UDim2.fromScale(0.5, 0.5)
	splashFrame.BackgroundColor3 = t.Primary
	splashFrame.BorderSizePixel = 0
	splashFrame.ClipsDescendants = true
	splashFrame.ZIndex = 50
	splashFrame.Parent = screenGui
	addCorner(splashFrame, 14)
	applyStroke(splashFrame, 2, 0.05, "border")

	local splashScale = Instance.new("UIScale")
	splashScale.Scale = (State.DeviceMode == "Lite") and 0.80 or 1.0
	splashScale.Parent = splashFrame

	local skipSplashBtn = Instance.new("TextButton")
	skipSplashBtn.Name = "SkipSplashButton"
	skipSplashBtn.AnchorPoint = Vector2.new(1, 1)
	skipSplashBtn.Size = UDim2.fromOffset(76, 22)
	skipSplashBtn.Position = UDim2.new(0.5, 210, 0.5, -128)
	skipSplashBtn.BackgroundColor3 = t.Surface
	skipSplashBtn.BackgroundTransparency = 0.82
	skipSplashBtn.BorderSizePixel = 0
	skipSplashBtn.Text = "SKIP ⏭"
	skipSplashBtn.TextColor3 = t.Text
	skipSplashBtn.TextTransparency = 0.42
	skipSplashBtn.Font = FONT_TITLE
	skipSplashBtn.TextSize = 10
	skipSplashBtn.ZIndex = 60
	skipSplashBtn.Parent = screenGui
	addCorner(skipSplashBtn, 6)
	applyStroke(skipSplashBtn, 1, 0.78, "border")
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
	splashTitle.TextColor3 = t.Text
	splashTitle.Font = FONT_TITLE
	splashTitle.TextSize = 24
	splashTitle.TextXAlignment = Enum.TextXAlignment.Center
	splashTitle.ZIndex = 52
	splashTitle.Parent = splashFrame

	local barTrack = Instance.new("Frame")
	barTrack.Size = UDim2.new(1, -56, 0, 12)
	barTrack.Position = UDim2.new(0.5, 0, 0, 156)
	barTrack.AnchorPoint = Vector2.new(0.5, 0)
	barTrack.BackgroundColor3 = t.Surface
	barTrack.BorderSizePixel = 0
	barTrack.ClipsDescendants = true
	barTrack.ZIndex = 52
	barTrack.Parent = splashFrame
	addCorner(barTrack, 6)
	applyStroke(barTrack, 1, 0.15, "border")

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.BackgroundColor3 = t.Accent
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 53
	barFill.Parent = barTrack
	addCorner(barFill, 6)

	local statusText = Instance.new("TextLabel")
	statusText.Size = UDim2.new(0.68, 0, 0, 18)
	statusText.Position = UDim2.new(0, 28, 0, 180)
	statusText.BackgroundTransparency = 1
	statusText.Text = "LOADING... 0%"
	statusText.TextColor3 = t.Muted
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
	timeText.TextColor3 = t.Text
	timeText.Font = FONT_BODY
	timeText.TextSize = 11
	timeText.TextXAlignment = Enum.TextXAlignment.Right
	timeText.ZIndex = 52
	timeText.Parent = splashFrame

	local elapsed = 0
	while elapsed < duration and splashToken == myToken and not State.ScriptTerminated do
		local dt = task.wait(0.08)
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

npcDirty = true
bindNpcWatchers()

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

trackConn(Players.PlayerRemoving:Connect(function(player)
	cleanupPlayer(player)
end))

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

-- ESP RenderStepped Loop (Full mode only)
trackConn(RunService.RenderStepped:Connect(function(dt)
	if State.ScriptTerminated or State.DeviceMode == "Lite" then
		hideAllAnchorDiamonds()
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end

	local vp = cam.ViewportSize
	local bottomCenter = Vector2.new(vp.X * 0.5, vp.Y - 6)
	local camPos = cam.CFrame.Position
	local espAllowed = (not splashActive) and State.Visible

	-- Player ESP
	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer then
			continue
		end
		local obj = ensurePlayerObjects(player)
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not espAllowed or not char or not hrp or not hum or hum.Health <= 0 then
			if obj.highlight then obj.highlight.Enabled = false end
			if obj.billboard then obj.billboard.Enabled = false end
			if obj.tracer then obj.tracer.Visible = false end
			if obj.box then obj.box.Visible = false end
			continue
		end

		local side = getPlayerSide(player)
		local show = shouldShowPlayerSide(side)
		local color = PLAYER_COLORS[side] or PLAYER_COLORS.Innocent

		if obj.highlight then
			obj.highlight.Enabled = show and (State.PlayerChams or State.PlayerOutlines)
			obj.highlight.FillColor = color
			obj.highlight.OutlineColor = color
			obj.highlight.FillTransparency = State.PlayerChams and 0.6 or 1
			obj.highlight.OutlineTransparency = State.PlayerOutlines and 0 or 1
		end

		if obj.billboard and obj.nameLabel then
			obj.billboard.Enabled = show and State.PlayerNames
			obj.nameLabel.Text = string.format("%s [%s]", player.DisplayName, side)
			obj.nameLabel.TextColor3 = color
		end

		if hasDrawing and (obj.tracer or obj.box) then
			local pos, onScreen = cam:WorldToViewportPoint(hrp.Position)
			if show and onScreen and pos.Z > 0 then
				if obj.tracer then
					obj.tracer.Visible = State.PlayerTracers
					obj.tracer.From = bottomCenter
					obj.tracer.To = Vector2.new(pos.X, pos.Y)
					obj.tracer.Color = color
				end
				if obj.box then
					local topPos = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
					local botPos = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
					local h = math.max(10, math.abs(botPos.Y - topPos.Y))
					local w = h * 0.55
					obj.box.Visible = State.PlayerBoxes
					obj.box.Size = Vector2.new(w, h)
					obj.box.Position = Vector2.new(pos.X - w * 0.5, topPos.Y)
					obj.box.Color = color
				end
			else
				if obj.tracer then obj.tracer.Visible = false end
				if obj.box then obj.box.Visible = false end
			end
		end
	end

	-- NPC ESP
	lastNpcScan += dt
	if npcDirty or lastNpcScan >= NPC_SCAN_INTERVAL then
		lastNpcScan = 0
		npcDirty = false
		rebuildNpcRegistry()
	end

	local matched = {}
	local liveTierCounts = {}
	if espAllowed then
		for _, entry in ipairs(NpcRegistry) do
			local model = entry.model
			if model and model.Parent and isNpcFilterEnabled(entry.group, entry.key) then
				local adornee = entry.adornee
				if not adornee or not adornee.Parent then
					adornee = getModelAdornee(model)
					entry.adornee = adornee
				end
				if adornee then
					local dist = (adornee.Position - camPos).Magnitude
					table.insert(matched, { entry = entry, adornee = adornee, dist = dist })
					if entry.tier then
						liveTierCounts[entry.tier] = (liveTierCounts[entry.tier] or 0) + 1
					end
				end
			end
		end
	end

	table.sort(matched, function(a, b)
		return a.dist < b.dist
	end)

	local activeSet = {}
	local highlightCount = 0
	for _, item in ipairs(matched) do
		local entry = item.entry
		local model = entry.model
		local adornee = item.adornee
		local dist = item.dist
		activeSet[model] = true

		local obj = ensureNpcObjects(entry)
		local col = NPC_COLORS[entry.group]
		local isNear = (dist <= NPC_LOD_DISTANCE)

		if obj.highlight then
			if isNear and highlightCount < MAX_NPC_HIGHLIGHTS then
				highlightCount += 1
				obj.highlight.Enabled = true
				obj.highlight.FillColor = col
				obj.highlight.OutlineColor = col
				obj.highlight.FillTransparency = 0.65
				obj.highlight.OutlineTransparency = 0
			else
				obj.highlight.Enabled = false
			end
		end

		if obj.billboard and obj.nameLabel then
			obj.billboard.Enabled = isNear
			obj.nameLabel.Text = entry.label
			obj.nameLabel.TextColor3 = col
		end

		if hasDrawing and (obj.tracer or obj.box) then
			local pos, onScreen = cam:WorldToViewportPoint(adornee.Position)
			local showFar = (not isNear) and onScreen and (pos.Z > 0)
			if obj.tracer then
				obj.tracer.Visible = showFar
				if showFar then
					obj.tracer.From = bottomCenter
					obj.tracer.To = Vector2.new(pos.X, pos.Y)
					obj.tracer.Color = col
				end
			end
			if obj.box then
				obj.box.Visible = showFar
				if showFar then
					local topPos = cam:WorldToViewportPoint(adornee.Position + Vector3.new(0, 3, 0))
					local botPos = cam:WorldToViewportPoint(adornee.Position - Vector3.new(0, 3, 0))
					local h = math.max(10, math.abs(botPos.Y - topPos.Y))
					local w = h * 0.55
					obj.box.Size = Vector2.new(w, h)
					obj.box.Position = Vector2.new(pos.X - w * 0.5, topPos.Y)
					obj.box.Color = col
				end
			end
		end
	end

	for model in pairs(NpcEsp) do
		if not activeSet[model] then
			cleanupNpc(model)
		end
	end

	-- Purple anchor diamonds for toggled-on enemy tiers with no streamed mobs
	for _, z in ipairs(ZONE_TIERS) do
		local key = string.format("%s: %s (%s TP)", z.tier, z.gang, z.tp)
		local enabled = espAllowed and (State.EnemyTierEnabled[key] == true)
		local hasLive = (liveTierCounts[z.tier] or 0) > 0
		if hasLive then
			MISSING_TIMER[z.tier] = 0
		else
			MISSING_TIMER[z.tier] = (MISSING_TIMER[z.tier] or 0) + dt
		end

		if not enabled or hasLive or MISSING_TIMER[z.tier] < ANCHOR_GRACE_SECONDS then
			hideAnchorDiamond(z.tier)
		else
			local d = ensureAnchorDiamond(z.tier)
			if d then
				local screenPos, onScreen = cam:WorldToViewportPoint(z.pos)
				if onScreen and screenPos.Z > 0 then
					local r = 10
					local cx, cy = screenPos.X, screenPos.Y
					pcall(function()
						d.poly.PointA = Vector2.new(cx, cy - r)
						d.poly.PointB = Vector2.new(cx + r, cy)
						d.poly.PointC = Vector2.new(cx, cy + r)
						d.poly.PointD = Vector2.new(cx - r, cy)
						d.poly.Visible = true

						local distStuds = math.floor((z.pos - camPos).Magnitude)
						d.label.Text = string.format("%s %s (%s TP) [%d]", z.tier, z.gang, z.tp, distStuds)
						d.label.Position = Vector2.new(cx, cy + r + 3)
						d.label.Visible = true
					end)
				else
					hideAnchorDiamond(z.tier)
				end
			end
		end
	end
end))

-- Automation loops
task.spawn(function()
	local moveIdx = 1
	local sideIdx = 1
	while not State.ScriptTerminated do
		if State.AutoMove then
			local seq = AutoFeatureMeta.AutoMove.actionKeys
			local keyCode = seq[moveIdx]
			moveIdx = (moveIdx % #seq) + 1
			holdKey(keyCode, State.MoveHold)
		elseif State.AutoSideward and State.DeviceMode == "Full" then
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
	playSplashThenOpen(SPLASH_DURATION)
end)
