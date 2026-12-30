local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetService = game:GetService("AssetService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	return
end

local THEMES = {
	Obsidian = {
		Primary = Color3.fromRGB(16, 16, 20),
		Surface = Color3.fromRGB(24, 24, 30),
		Control = Color3.fromRGB(36, 36, 44),
		Accent = Color3.fromRGB(92, 96, 108),
		Text = Color3.fromRGB(242, 244, 248),
		Muted = Color3.fromRGB(160, 166, 178),
		Border = Color3.fromRGB(4, 4, 6),
	},
	Ivory = {
		Primary = Color3.fromRGB(238, 240, 244),
		Surface = Color3.fromRGB(224, 228, 234),
		Control = Color3.fromRGB(204, 210, 218),
		Accent = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(10, 10, 14),
		Muted = Color3.fromRGB(58, 62, 70),
		Border = Color3.fromRGB(4, 4, 6),
	},
	Crimson = {
		Primary = Color3.fromRGB(178, 24, 38),
		Surface = Color3.fromRGB(132, 18, 28),
		Control = Color3.fromRGB(96, 14, 22),
		Accent = Color3.fromRGB(235, 48, 66),
		Text = Color3.fromRGB(252, 244, 246),
		Muted = Color3.fromRGB(224, 178, 184),
		Border = Color3.fromRGB(4, 4, 6),
	},
	Cobalt = {
		Primary = Color3.fromRGB(28, 92, 212),
		Surface = Color3.fromRGB(20, 68, 162),
		Control = Color3.fromRGB(16, 50, 122),
		Accent = Color3.fromRGB(68, 142, 255),
		Text = Color3.fromRGB(244, 248, 255),
		Muted = Color3.fromRGB(182, 204, 242),
		Border = Color3.fromRGB(4, 4, 6),
	},
	Emerald = {
		Primary = Color3.fromRGB(20, 158, 86),
		Surface = Color3.fromRGB(15, 118, 64),
		Control = Color3.fromRGB(12, 86, 48),
		Accent = Color3.fromRGB(48, 224, 126),
		Text = Color3.fromRGB(242, 255, 248),
		Muted = Color3.fromRGB(174, 228, 198),
		Border = Color3.fromRGB(4, 4, 6),
	},
	Amber = {
		Primary = Color3.fromRGB(218, 116, 18),
		Surface = Color3.fromRGB(168, 88, 14),
		Control = Color3.fromRGB(122, 64, 10),
		Accent = Color3.fromRGB(255, 156, 42),
		Text = Color3.fromRGB(12, 10, 8),
		Muted = Color3.fromRGB(42, 30, 18),
		Border = Color3.fromRGB(4, 4, 6),
	},
	Burgundy = {
		Primary = Color3.fromRGB(116, 20, 42),
		Surface = Color3.fromRGB(86, 14, 32),
		Control = Color3.fromRGB(62, 10, 24),
		Accent = Color3.fromRGB(168, 36, 66),
		Text = Color3.fromRGB(250, 242, 245),
		Muted = Color3.fromRGB(214, 174, 184),
		Border = Color3.fromRGB(4, 4, 6),
	},
	Rose = {
		Primary = Color3.fromRGB(218, 84, 142),
		Surface = Color3.fromRGB(172, 62, 112),
		Control = Color3.fromRGB(126, 44, 82),
		Accent = Color3.fromRGB(255, 134, 186),
		Text = Color3.fromRGB(14, 8, 12),
		Muted = Color3.fromRGB(54, 26, 40),
		Border = Color3.fromRGB(4, 4, 6),
	},
	Midnight = {
		Primary = Color3.fromRGB(86, 36, 188),
		Surface = Color3.fromRGB(62, 26, 142),
		Control = Color3.fromRGB(44, 18, 104),
		Accent = Color3.fromRGB(138, 82, 255),
		Text = Color3.fromRGB(246, 242, 255),
		Muted = Color3.fromRGB(196, 182, 236),
		Border = Color3.fromRGB(4, 4, 6),
	},
	Slate = {
		Primary = Color3.fromRGB(96, 106, 120),
		Surface = Color3.fromRGB(72, 80, 92),
		Control = Color3.fromRGB(52, 58, 68),
		Accent = Color3.fromRGB(146, 158, 174),
		Text = Color3.fromRGB(244, 246, 250),
		Muted = Color3.fromRGB(198, 204, 214),
		Border = Color3.fromRGB(4, 4, 6),
	},
}

local THEME_ORDER = {
	"Obsidian",
	"Ivory",
	"Crimson",
	"Cobalt",
	"Emerald",
	"Amber",
	"Burgundy",
	"Rose",
	"Midnight",
	"Slate",
}

local COLOR_BG = Color3.fromRGB(6, 6, 8)
local COLOR_WHITE = Color3.fromRGB(255, 255, 255)
local COLOR_BLACK = Color3.fromRGB(4, 4, 6)
local COLOR_WALLHOP_ACCENT = Color3.fromRGB(196, 36, 48)

local ROLE_COLORS = {
	Murderer = Color3.fromRGB(235, 28, 38),
	Sheriff = Color3.fromRGB(28, 126, 255),
	Innocent = Color3.fromRGB(32, 235, 102),
	Dead = Color3.fromRGB(255, 255, 255),
}
local GUN_COLOR = Color3.fromRGB(0, 255, 72)
local COIN_COLOR = Color3.fromRGB(235, 214, 112)
local DEAD_CHAT_COLOR = Color3.fromRGB(175, 182, 194)

local PANEL_WIDTH = 294
local PANEL_HEIGHT = 564
local HEADER_HEIGHT = 44

local MAX_COIN_HIGHLIGHTS = 48
local COIN_MAX_COUNT_DEFAULT = 150
local COIN_MAX_COUNT_MAX = 1000
local COIN_RANGE_MIN = 25
local COIN_RANGE_MAX = 600
local COIN_RANGE_DEFAULT = 180
local ROLE_SCAN_INTERVAL = 0.2
local COIN_SORT_INTERVAL = 0.25
local GUN_FALLBACK_INTERVAL = 0.75
local ANTI_FLING_INTERVAL = 0.05
local PLAYER_LIST_REFRESH_INTERVAL = 60
local MAX_SEEN_CHAT_MESSAGES = 500

local WALK_SPEED_MIN = 16
local WALK_SPEED_MAX = 60
local WALK_SPEED_DEFAULT = 16

local JUMP_HEIGHT_MIN = 7.2
local JUMP_HEIGHT_MAX = 60
local JUMP_HEIGHT_DEFAULT = 7.2

local DEFAULT_WALLHOP_POS = { 0.84, 0, 0.70, 0 }
local DEFAULT_WATCHER_POS = { 0.04, 0, 0.16, 0 }

local OriginalLighting = {
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	FogEnd = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
}

local env = (getgenv and getgenv()) or _G
if type(env.UnloadAceEsp) == "function" then
	pcall(env.UnloadAceEsp)
end

local saved = type(env.AceEspSavedState) == "table" and env.AceEspSavedState or {}
local savedPos = type(saved.WallHopBtnPos) == "table" and saved.WallHopBtnPos or DEFAULT_WALLHOP_POS
local savedWatcherPos = type(saved.WatcherBtnPos) == "table" and saved.WatcherBtnPos or DEFAULT_WATCHER_POS
local savedMode = (saved.WallHopMode == "V1" or saved.WallHopMode == "V2") and saved.WallHopMode or "V2"
local savedTheme = THEMES[saved.Theme] and saved.Theme or "Obsidian"

local savedToggleKey = Enum.KeyCode.Delete
if type(saved.UiToggleKeyName) == "string" and Enum.KeyCode[saved.UiToggleKeyName] then
	savedToggleKey = Enum.KeyCode[saved.UiToggleKeyName]
end

local State = {
	ActiveTab = (saved.ActiveTab == "ESP" or saved.ActiveTab == "Character" or saved.ActiveTab == "Teleports" or saved.ActiveTab == "Settings") and saved.ActiveTab or "ESP",
	Theme = savedTheme,
	UiVisible = saved.UiVisible ~= false,
	Minimized = saved.Minimized == true,
	Terminated = false,
	ListeningForToggleKey = false,
	UiToggleKey = savedToggleKey,

	Murderer = saved.Murderer ~= false,
	Sheriff = saved.Sheriff ~= false,
	Innocent = saved.Innocent ~= false,
	Dead = saved.Dead ~= false,
	Chams = saved.Chams ~= false,
	Outlines = saved.Outlines ~= false,
	Names = saved.Names ~= false,
	Lines = saved.Lines == true,
	Box = saved.Box == true,
	Gun = saved.Gun ~= false,
	Coin = saved.Coin ~= false,
	CoinMaxCount = math.clamp(math.round(tonumber(saved.CoinMaxCount) or COIN_MAX_COUNT_DEFAULT), 0, COIN_MAX_COUNT_MAX),
	CoinRange = math.clamp(tonumber(saved.CoinRange) or COIN_RANGE_DEFAULT, COIN_RANGE_MIN, COIN_RANGE_MAX),
	DeadChat = saved.DeadChat == true,
	GhostEsp = saved.GhostEsp ~= false,

	WallHop = saved.WallHop == true,
	WallHopMode = savedMode,
	WallHopBtnPos = {
		tonumber(savedPos[1]) or DEFAULT_WALLHOP_POS[1],
		tonumber(savedPos[2]) or DEFAULT_WALLHOP_POS[2],
		tonumber(savedPos[3]) or DEFAULT_WALLHOP_POS[3],
		tonumber(savedPos[4]) or DEFAULT_WALLHOP_POS[4],
	},
	WatcherBtnPos = {
		tonumber(savedWatcherPos[1]) or DEFAULT_WATCHER_POS[1],
		tonumber(savedWatcherPos[2]) or DEFAULT_WATCHER_POS[2],
		tonumber(savedWatcherPos[3]) or DEFAULT_WATCHER_POS[3],
		tonumber(savedWatcherPos[4]) or DEFAULT_WATCHER_POS[4],
	},
	WalkSpeedEnabled = saved.WalkSpeedEnabled == true,
	WalkSpeed = math.clamp(tonumber(saved.WalkSpeed) or WALK_SPEED_DEFAULT, WALK_SPEED_MIN, WALK_SPEED_MAX),
	JumpHeightEnabled = saved.JumpHeightEnabled == true,
	JumpHeight = math.clamp(tonumber(saved.JumpHeight) or JUMP_HEIGHT_DEFAULT, JUMP_HEIGHT_MIN, JUMP_HEIGHT_MAX),
	AntiFling = saved.AntiFling ~= false,
	TargetPlayerName = type(saved.TargetPlayerName) == "string" and saved.TargetPlayerName or "",
	Spectate = false,

	FullBright = saved.FullBright == true,
	NightMode = saved.NightMode == true,
	UiTransparency = math.clamp(tonumber(saved.UiTransparency) or 0.0, 0, 0.7),
}

local function persistState()
	env.AceEspSavedState = {
		ActiveTab = State.ActiveTab,
		Theme = State.Theme,
		UiVisible = State.UiVisible,
		Minimized = State.Minimized,
		UiToggleKeyName = State.UiToggleKey.Name,
		Murderer = State.Murderer,
		Sheriff = State.Sheriff,
		Innocent = State.Innocent,
		Dead = State.Dead,
		Chams = State.Chams,
		Outlines = State.Outlines,
		Names = State.Names,
		Lines = State.Lines,
		Box = State.Box,
		Gun = State.Gun,
		Coin = State.Coin,
		CoinMaxCount = State.CoinMaxCount,
		CoinRange = State.CoinRange,
		DeadChat = State.DeadChat,
		GhostEsp = State.GhostEsp,
		WallHop = State.WallHop,
		WallHopMode = State.WallHopMode,
		WallHopBtnPos = { State.WallHopBtnPos[1], State.WallHopBtnPos[2], State.WallHopBtnPos[3], State.WallHopBtnPos[4] },
		WatcherBtnPos = { State.WatcherBtnPos[1], State.WatcherBtnPos[2], State.WatcherBtnPos[3], State.WatcherBtnPos[4] },
		WalkSpeedEnabled = State.WalkSpeedEnabled,
		WalkSpeed = State.WalkSpeed,
		JumpHeightEnabled = State.JumpHeightEnabled,
		JumpHeight = State.JumpHeight,
		AntiFling = State.AntiFling,
		TargetPlayerName = State.TargetPlayerName,
		FullBright = State.FullBright,
		NightMode = State.NightMode,
		UiTransparency = State.UiTransparency,
	}
end

local function getGuiParent()
	local ok, pg = pcall(function()
		return LocalPlayer:WaitForChild("PlayerGui", 10)
	end)
	if ok and pg then
		return pg
	end
	if gethui then
		local okH, hui = pcall(gethui)
		if okH and hui then
			return hui
		end
	end
	local okC, cg = pcall(function()
		return game:GetService("CoreGui")
	end)
	return okC and cg or nil
end

local guiParent = getGuiParent()
if not guiParent then
	return
end

local Connections = {}
local PlayerConnections = {}
local PlayerVisuals = {}
local CoinParts = {}
local CoinPool = {}
local CoinCandidates = {}
local GunCandidates = {}
local SeenLegacyMessages = {}
local VisualFolder = nil
local OverlayGui = nil
local GunBillboard = nil
local GunHighlight = nil
local ToggleButtons = {}
local TabPages = {}
local TabButtons = {}
local WallHopModeBtnRef = nil
local ToggleKeyBtnRef = nil
local ThemeDropdownBtnRef = nil
local ThemeDropdownListRef = nil
local PlayerDropdownBtnRef = nil
local PlayerDropdownListRef = nil
local TargetBoxRef = nil
local StatusLabelRef = nil
local CoinRangeUI = nil
local WalkSpeedUI = nil
local JumpHeightUI = nil
local TransparencyUI = nil
local FloatingWallHopBtn = nil
local FloatingWallHopStroke = nil
local FloatingWatcherBtn = nil
local WatcherEyeRuntime = nil
local ScreenGuiRef = nil
local panelRef = nil
local headerRef = nil
local minBtnRef = nil
local closeBtnRef = nil
local rescanScheduled = false
local healingContainers = false
local terminateAll = nil
local ActiveDrags = {}
local SkinnedPanels = {}
local SkinnedRows = {}
local SkinnedControls = {}
local SkinnedInputs = {}
local SkinnedBorders = {}
local SkinnedText = {}
local SkinnedMuted = {}
local SavedPartCollisions = {}
local ActiveFlingTask = nil
local ActiveGrabTask = nil
local ActiveFlingCleanup = nil
local ActiveGrabCleanup = nil
local SpectateTargetPlayer = nil

local function currentTheme()
	return THEMES[State.Theme] or THEMES.Obsidian
end

local function setStatus(msg)
	if StatusLabelRef and StatusLabelRef.Parent then
		StatusLabelRef.Text = tostring(msg)
	end
end

local function trackConn(conn)
	if conn then
		table.insert(Connections, conn)
	end
	return conn
end

local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 6)
	c.Parent = inst
	return c
end

local function addStroke(inst, thickness, transparency, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 1.25
	s.Transparency = transparency or 0
	s.Color = color or COLOR_BLACK
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function getInsetMouse()
	local m = UserInputService:GetMouseLocation()
	local inset = Vector2.zero
	if ScreenGuiRef and not ScreenGuiRef.IgnoreGuiInset then
		local ok, topLeft = pcall(function()
			return GuiService:GetGuiInset()
		end)
		if ok and typeof(topLeft) == "Vector2" then
			inset = topLeft
		end
	end
	return m - inset
end

local function attachDrag(id, handle, target, opts)
	opts = opts or {}
	local dragThreshold = opts.threshold or 4
	local state = {
		target = target,
		threshold = dragThreshold,
		active = false,
		moved = false,
		startMouse = Vector2.zero,
		startPos = target.Position,
		onPress = opts.onPress,
		onMoveStart = opts.onMoveStart,
		onRelease = opts.onRelease,
	}
	ActiveDrags[id] = state

	local function beginDrag(input)
		if State.Terminated then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			state.active = true
			state.moved = false
			state.startMouse = getInsetMouse()
			state.startPos = target.Position
			if state.onPress then
				state.onPress(state)
			end
		end
	end

	trackConn(handle.InputBegan:Connect(beginDrag))
	for _, desc in ipairs(handle:GetDescendants()) do
		if desc:IsA("GuiObject") and desc ~= minBtnRef and desc ~= closeBtnRef then
			trackConn(desc.InputBegan:Connect(beginDrag))
		end
	end

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if not state.active then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			state.active = false
			if state.onRelease then
				state.onRelease(state)
			end
		end
	end))
end

local function stepDrags()
	for id, state in pairs(ActiveDrags) do
		if state.active then
			local target = state.target
			if target and target.Parent then
				local mouseLoc = getInsetMouse()
				local delta = mouseLoc - state.startMouse
				if delta.Magnitude > state.threshold then
					if not state.moved then
						state.moved = true
						if state.onMoveStart then
							state.onMoveStart(state)
						end
					end
					target.Position = UDim2.new(
						state.startPos.X.Scale,
						state.startPos.X.Offset + delta.X,
						state.startPos.Y.Scale,
						state.startPos.Y.Offset + delta.Y
					)
				end
			else
				state.active = false
				ActiveDrags[id] = nil
			end
		end
	end
end

local function applyLighting()
	if State.Terminated then
		Lighting.Ambient = OriginalLighting.Ambient
		Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
		Lighting.Brightness = OriginalLighting.Brightness
		Lighting.ClockTime = OriginalLighting.ClockTime
		Lighting.FogEnd = OriginalLighting.FogEnd
		Lighting.GlobalShadows = OriginalLighting.GlobalShadows
		return
	end
	if State.FullBright then
		Lighting.Ambient = Color3.fromRGB(220, 220, 220)
		Lighting.OutdoorAmbient = Color3.fromRGB(220, 220, 220)
		Lighting.Brightness = 3
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
		if not State.NightMode then
			Lighting.ClockTime = 14
		end
	elseif State.NightMode then
		Lighting.Ambient = Color3.fromRGB(24, 28, 44)
		Lighting.OutdoorAmbient = Color3.fromRGB(18, 22, 36)
		Lighting.Brightness = 0.55
		Lighting.ClockTime = 0
		Lighting.GlobalShadows = true
	else
		Lighting.Ambient = OriginalLighting.Ambient
		Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
		Lighting.Brightness = OriginalLighting.Brightness
		Lighting.ClockTime = OriginalLighting.ClockTime
		Lighting.FogEnd = OriginalLighting.FogEnd
		Lighting.GlobalShadows = OriginalLighting.GlobalShadows
	end
end

local function isPlayerDead(player)
	if not player then
		return false
	end
	local char = player.Character
	if not char or not char.Parent then
		return true
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return not hum or hum.Health <= 0
end

local function rememberLegacyMessage(key)
	if SeenLegacyMessages[key] then
		return false
	end
	if next(SeenLegacyMessages) ~= nil then
		local count = 0
		for _ in pairs(SeenLegacyMessages) do
			count += 1
			if count > MAX_SEEN_CHAT_MESSAGES then
				break
			end
		end
		if count > MAX_SEEN_CHAT_MESSAGES then
			table.clear(SeenLegacyMessages)
		end
	end
	SeenLegacyMessages[key] = true
	return true
end

local function hookChatListeners()
	local hookedChannels = {}
	local function bindChannel(channel)
		if not channel or not channel:IsA("TextChannel") or hookedChannels[channel] then
			return
		end
		hookedChannels[channel] = true
		trackConn(channel.MessageReceived:Connect(function(textChatMessage)
			if State.Terminated or not State.DeadChat or not textChatMessage then
				return
			end
			local source = textChatMessage.TextSource
			local sender = source and Players:GetPlayerByUserId(source.UserId)
			local chName = channel.Name:lower()
			local isDeadChannel = chName:find("dead") or chName:find("spec") or chName:find("ghost")
			if (sender and isPlayerDead(sender)) or isDeadChannel then
				local who = sender and sender.DisplayName or "Unknown"
				local key = tostring(textChatMessage.MessageId or "") .. "|" .. who .. "|" .. tostring(textChatMessage.Text or "")
				if rememberLegacyMessage(key) then
					print("[THE WATCHER][DEAD CHAT][" .. channel.Name .. "] " .. who .. ": " .. tostring(textChatMessage.Text))
				end
			end
		end))
	end

	pcall(function()
		for _, desc in ipairs(TextChatService:GetDescendants()) do
			bindChannel(desc)
		end
		trackConn(TextChatService.DescendantAdded:Connect(function(desc)
			if not State.Terminated then
				bindChannel(desc)
			end
		end))
	end)

	task.spawn(function()
		local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		local onMsg = events and events:FindFirstChild("OnMessageDoneFiltering")
		if onMsg and onMsg:IsA("RemoteEvent") then
			trackConn(onMsg.OnClientEvent:Connect(function(data)
				if State.Terminated or not State.DeadChat or type(data) ~= "table" then
					return
				end
				local speaker = tostring(data.FromSpeaker or "")
				local msg = tostring(data.Message or "")
				local plr = Players:FindFirstChild(speaker)
				if plr and isPlayerDead(plr) and msg ~= "" then
					local key = speaker .. "|" .. msg .. "|" .. tostring(data.ID or "")
					if rememberLegacyMessage(key) then
						print("[THE WATCHER][DEAD CHAT] " .. plr.DisplayName .. ": " .. msg)
					end
				end
			end))
		end
	end)
end

local function containerHasTool(container, matcher)
	if not container then
		return false
	end
	for _, item in ipairs(container:GetChildren()) do
		if item:IsA("Tool") and matcher(item.Name:lower()) then
			return true
		end
	end
	return false
end

local function playerHasKnife(player)
	local char = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	local m = function(n)
		return n:find("knife") or n:find("blade") or n:find("murd")
	end
	return containerHasTool(char, m) or containerHasTool(backpack, m)
end

local function playerHasGun(player)
	local char = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	local m = function(n)
		return n:find("gun") or n:find("revolver") or n:find("pistol") or n:find("sher")
	end
	return containerHasTool(char, m) or containerHasTool(backpack, m)
end

local function isCharacterGhosted(char)
	if not char then
		return false
	end
	local total = 0
	local ghostParts = 0
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			total += 1
			if part.LocalTransparencyModifier >= 0.7 or part.Transparency >= 0.78 then
				ghostParts += 1
			end
		end
	end
	return total > 0 and (ghostParts / total) >= 0.55
end

local function getPlayerRole(player)
	if isPlayerDead(player) then
		return "Dead", false
	end
	if playerHasKnife(player) then
		return "Murderer", false
	end
	if playerHasGun(player) then
		return "Sheriff", false
	end

	local attr = player:GetAttribute("Role")
	if type(attr) == "string" then
		local low = attr:lower()
		if low:find("murd") then
			return "Murderer", false
		elseif low:find("sher") or low:find("hero") then
			return "Sheriff", true
		end
	end

	if player.Team then
		local t = player.Team.Name:lower()
		if t:find("murd") then
			return "Murderer", false
		elseif t:find("sher") or t:find("hero") then
			return "Sheriff", true
		end
	end

	return "Innocent", false
end

local function countKnifeHolders()
	local count = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and not isPlayerDead(plr) and playerHasKnife(plr) then
			count += 1
		end
	end
	return count
end

-- Wall Hop: lower jump height + aggressive flick
local WallHop = {
	Enabled = false,
	HoldingButton = false,
	RayDistance = 4.2,
	HopPower = 47,
	PushSpeed = 20,
	FlickAngleDeg = 108,
	FlickTurnTime = 0.075,
	FlickHoldTime = 0.14,
	Cooldown = 0.16,
	LastHop = 0,
	FlickToken = 0,
	ActiveFlick = nil,
	Conn = nil,
}

local function getWallNormal(rootPart)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { LocalPlayer.Character }
	local dirs = {
		rootPart.CFrame.LookVector,
		rootPart.CFrame.RightVector,
		-rootPart.CFrame.RightVector,
		(rootPart.CFrame.LookVector + rootPart.CFrame.RightVector).Unit,
		(rootPart.CFrame.LookVector - rootPart.CFrame.RightVector).Unit,
	}
	for _, dir in ipairs(dirs) do
		local hit = Workspace:Raycast(rootPart.Position, dir * WallHop.RayDistance, params)
		if hit and hit.Normal.Y < 0.35 then
			return hit.Normal
		end
	end
	return nil
end

local function computeFlickTargetYaw(rootPart, wallNormal)
	local _, startYaw, _ = rootPart.CFrame:ToEulerAnglesYXZ()
	if not wallNormal then
		return startYaw + math.rad(WallHop.FlickAngleDeg), -rootPart.CFrame.LookVector
	end
	local away = Vector3.new(wallNormal.X, 0, wallNormal.Z)
	if away.Magnitude < 0.01 then
		away = -Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z)
	end
	away = away.Unit
	local lookFlat = Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z)
	local sign = 1
	if lookFlat.Magnitude > 0.01 then
		sign = (away:Cross(lookFlat.Unit).Y >= 0) and 1 or -1
	end
	local targetCF = CFrame.lookAt(Vector3.zero, away) * CFrame.Angles(0, math.rad(WallHop.FlickAngleDeg * sign), 0)
	local _, targetY, _ = targetCF:ToEulerAnglesYXZ()
	return targetY, away
end

local function stepWallHopFlick(dt)
	local flick = WallHop.ActiveFlick
	if not flick then
		return
	end
	if State.Terminated or flick.Token ~= WallHop.FlickToken then
		WallHop.ActiveFlick = nil
		return
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Health <= 0 then
		WallHop.ActiveFlick = nil
		return
	end
	flick.Elapsed += dt
	local turnAlpha = math.clamp(flick.Elapsed / math.max(WallHop.FlickTurnTime, 0.01), 0, 1)
	local eased = 1 - ((1 - turnAlpha) ^ 4)
	local deltaYaw = ((flick.TargetYaw - flick.StartYaw + math.pi) % (math.pi * 2)) - math.pi
	root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, flick.StartYaw + deltaYaw * eased, 0)
	if flick.Elapsed >= WallHop.FlickHoldTime then
		hum.AutoRotate = flick.PrevAutoRotate
		WallHop.ActiveFlick = nil
	end
end

local function triggerFlickAnimation(hum, root, normal)
	WallHop.FlickToken += 1
	local token = WallHop.FlickToken
	local _, startYaw, _ = root.CFrame:ToEulerAnglesYXZ()
	local targetYaw, away = computeFlickTargetYaw(root, normal)
	local prevAutoRotate = hum.AutoRotate
	hum.AutoRotate = false
	WallHop.ActiveFlick = {
		Token = token,
		StartYaw = startYaw,
		TargetYaw = targetYaw,
		Elapsed = 0,
		PrevAutoRotate = prevAutoRotate,
	}
	local flickDir = (CFrame.Angles(0, targetYaw, 0)).LookVector
	local pushDir = normal and away or flickDir
	local launchDir = pushDir * 0.72 + flickDir * 0.28
	if launchDir.Magnitude > 0.01 then
		launchDir = launchDir.Unit
	end
	root.AssemblyLinearVelocity = Vector3.new(
		launchDir.X * WallHop.PushSpeed,
		math.max(root.AssemblyLinearVelocity.Y, WallHop.HopPower),
		launchDir.Z * WallHop.PushSpeed
	)
	hum:ChangeState(Enum.HumanoidStateType.Jumping)
end

local function performWallHop(allowAirFallback)
	if State.Terminated then
		return false
	end
	local now = os.clock()
	if (now - WallHop.LastHop) < WallHop.Cooldown then
		return false
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Health <= 0 then
		return false
	end
	local state = hum:GetState()
	if state == Enum.HumanoidStateType.Seated or state == Enum.HumanoidStateType.Dead then
		return false
	end
	local normal = getWallNormal(root)
	if not normal and not allowAirFallback then
		return false
	end
	WallHop.LastHop = now
	triggerFlickAnimation(hum, root, normal)
	return true
end

local function setWallHopEnabled(enabled)
	WallHop.Enabled = enabled == true
	if not WallHop.Enabled then
		WallHop.HoldingButton = false
		WallHop.FlickToken += 1
		if WallHop.ActiveFlick then
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Parent then
				hum.AutoRotate = WallHop.ActiveFlick.PrevAutoRotate
			end
			WallHop.ActiveFlick = nil
		end
	end
	if WallHop.Enabled and not WallHop.Conn then
		WallHop.Conn = trackConn(UserInputService.JumpRequest:Connect(function()
			if not WallHop.Enabled or State.Terminated then
				return
			end
			performWallHop(State.WallHopMode == "V1")
		end))
	elseif not WallHop.Enabled and WallHop.Conn then
		if WallHop.Conn.Connected then
			pcall(function()
				WallHop.Conn:Disconnect()
			end)
		end
		WallHop.Conn = nil
	end
end

-- Anti-Fling, Spectate & Fling
local function applyAntiFling()
	local char = LocalPlayer.Character
	if not char then
		return
	end
	if not State.AntiFling or State.Terminated then
		for part, canCollide in pairs(SavedPartCollisions) do
			if part and part.Parent then
				pcall(function()
					part.CanCollide = canCollide
				end)
			end
		end
		table.clear(SavedPartCollisions)
		return
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			for _, part in ipairs(plr.Character:GetDescendants()) do
				if part:IsA("BasePart") then
					if SavedPartCollisions[part] == nil then
						SavedPartCollisions[part] = part.CanCollide
					end
					if part.CanCollide then
						pcall(function()
							part.CanCollide = false
						end)
					end
				end
			end
		end
	end

	for part in pairs(SavedPartCollisions) do
		if not part or not part.Parent then
			SavedPartCollisions[part] = nil
		end
	end

	local root = char:FindFirstChild("HumanoidRootPart")
	if root and root.AssemblyAngularVelocity.Magnitude > 60 then
		pcall(function()
			root.AssemblyAngularVelocity = Vector3.zero
		end)
	end
end

local function normalizeTargetQuery(queryText)
	local q = string.lower((queryText or ""):gsub("^%s+", ""):gsub("%s+$", ""))
	local parenStart = q:find(" (", 1, true)
	if parenStart then
		q = q:sub(1, parenStart - 1)
	end
	return q
end

local function formatPlayerLabel(player)
	return string.format("%s (%s)", player.Name, player.DisplayName)
end

local function findTargetPlayer(queryText)
	local q = normalizeTargetQuery(queryText)
	if q == "" then
		return nil
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and (plr.Name:lower() == q or plr.DisplayName:lower() == q) then
			return plr
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and (plr.Name:lower():find(q, 1, true) or plr.DisplayName:lower():find(q, 1, true)) then
			return plr
		end
	end
	return nil
end

local function getCharacterRoot(player)
	local char = player and player.Character
	if not char then
		return nil
	end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
end

local function restoreOwnCamera()
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	cam.CameraType = Enum.CameraType.Custom
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		cam.CameraSubject = hum
	end
end

local function applySpectateCamera()
	local cam = Workspace.CurrentCamera
	if not cam or State.Terminated or not State.Spectate then
		return
	end
	local query = (TargetBoxRef and TargetBoxRef.Text) or State.TargetPlayerName
	local target = findTargetPlayer(query)
	if not target then
		SpectateTargetPlayer = nil
		return
	end
	SpectateTargetPlayer = target
	local char = target.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Parent then
		cam.CameraType = Enum.CameraType.Custom
		if cam.CameraSubject ~= hum then
			cam.CameraSubject = hum
		end
	else
		restoreOwnCamera()
	end
end

local function setSpectateEnabled(enabled, silentStatus)
	State.Spectate = enabled == true
	if not State.Spectate then
		SpectateTargetPlayer = nil
		restoreOwnCamera()
		if not silentStatus then
			setStatus("Spectate off")
		end
		return
	end
	local query = (TargetBoxRef and TargetBoxRef.Text) or State.TargetPlayerName
	State.TargetPlayerName = query
	persistState()
	local target = findTargetPlayer(query)
	if not target then
		State.Spectate = false
		SpectateTargetPlayer = nil
		restoreOwnCamera()
		setStatus("Spectate: player not found")
		return
	end
	SpectateTargetPlayer = target
	applySpectateCamera()
	setStatus("Spectating " .. target.DisplayName)
end

local function teleportToCFrame(cf)
	local myRoot = getCharacterRoot(LocalPlayer)
	if not myRoot or not cf then
		return false
	end
	pcall(function()
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		myRoot.CFrame = cf
	end)
	return true
end

local function findMapAnchor()
	local mapFolder = Workspace:FindFirstChild("Map") or Workspace:FindFirstChild("CurrentMap")
	if mapFolder then
		local part = mapFolder:FindFirstChildWhichIsA("BasePart", true)
		if part then
			return part.CFrame + Vector3.new(0, 6, 0)
		end
	end
	for _, inst in ipairs(Workspace:GetChildren()) do
		local n = inst.Name:lower()
		if n:find("map") and not n:find("lobby") then
			local part = inst:FindFirstChildWhichIsA("BasePart", true)
			if part then
				return part.CFrame + Vector3.new(0, 6, 0)
			end
		end
	end
	return nil
end

local function findLobbyAnchor()
	local lobby = Workspace:FindFirstChild("Lobby") or Workspace:FindFirstChild("SpawnLocation")
	if lobby then
		if lobby:IsA("BasePart") then
			return lobby.CFrame + Vector3.new(0, 5, 0)
		end
		local part = lobby:FindFirstChildWhichIsA("BasePart", true)
		if part then
			return part.CFrame + Vector3.new(0, 5, 0)
		end
	end
	return nil
end

local function getAdorneePart(inst)
	if not inst or not inst.Parent then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst
	end
	if inst:IsA("Model") then
		return inst.PrimaryPart
			or inst:FindFirstChild("Handle", true)
			or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	if inst:IsA("Tool") then
		return inst:FindFirstChild("Handle", true)
			or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function isPlayerOwnedInstance(inst)
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if char and inst:IsDescendantOf(char) then
			return true
		end
		local bp = plr:FindFirstChildOfClass("Backpack")
		if bp and inst:IsDescendantOf(bp) then
			return true
		end
	end
	return false
end

local function findDroppedGunPart(allowFallback)
	for inst in pairs(GunCandidates) do
		if not inst.Parent then
			GunCandidates[inst] = nil
		elseif not isPlayerOwnedInstance(inst) then
			local part = getAdorneePart(inst)
			if part then
				return inst, part
			end
		end
	end
	if allowFallback then
		local direct = Workspace:FindFirstChild("GunDrop", true)
		if direct and not isPlayerOwnedInstance(direct) then
			GunCandidates[direct] = true
			local part = getAdorneePart(direct)
			if part then
				return direct, part
			end
		end
	end
	return nil, nil
end

local function triggerGunInteractions(gunInst, gunPart)
	local searchRoots = {}
	if gunInst and gunInst.Parent then
		table.insert(searchRoots, gunInst)
	end
	if gunPart and gunPart.Parent and gunPart ~= gunInst then
		table.insert(searchRoots, gunPart)
	end
	for _, root in ipairs(searchRoots) do
		for _, desc in ipairs(root:GetDescendants()) do
			if desc:IsA("ProximityPrompt") then
				pcall(function()
					fireproximityprompt(desc)
				end)
			elseif desc:IsA("ClickDetector") then
				pcall(function()
					fireclickdetector(desc)
				end)
			end
		end
	end
end

local function grabDroppedGun()
	local gunInst, gunPart = findDroppedGunPart(true)
	if not gunInst or not gunPart then
		setStatus("Grab Gun: no dropped gun found")
		return
	end
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then
		setStatus("Grab Gun: missing root")
		return
	end

	if ActiveGrabTask then
		pcall(task.cancel, ActiveGrabTask)
		ActiveGrabTask = nil
	end
	if ActiveGrabCleanup then
		ActiveGrabCleanup()
	end

	local returnCF = myRoot.CFrame
	setStatus("Grabbing gun...")

	ActiveGrabCleanup = function()
		local r = getCharacterRoot(LocalPlayer)
		if r then
			pcall(function()
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
				r.CFrame = returnCF
			end)
		end
		ActiveGrabTask = nil
		ActiveGrabCleanup = nil
	end

	ActiveGrabTask = task.spawn(function()
		local deadline = os.clock() + 0.85
		while os.clock() < deadline and not State.Terminated do
			local inst, part = findDroppedGunPart(true)
			local r = getCharacterRoot(LocalPlayer)
			if not inst or not part or not r or playerHasGun(LocalPlayer) then
				break
			end
			pcall(function()
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
				r.CFrame = part.CFrame * CFrame.new(0, 0.5, 0)
			end)
			triggerGunInteractions(inst, part)
			RunService.Heartbeat:Wait()
		end

		if ActiveGrabCleanup then
			ActiveGrabCleanup()
		end
		if playerHasGun(LocalPlayer) then
			setStatus("Grabbed gun")
		else
			setStatus("Grab Gun: returned")
		end
	end)
end

local function flingTargetPlayer()
	local target = findTargetPlayer(State.TargetPlayerName)
	if not target then
		setStatus("Fling: player not found")
		return
	end
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local targetRoot = getCharacterRoot(target)
	if not myRoot or not targetRoot then
		setStatus("Fling: missing root")
		return
	end

	if ActiveFlingTask then
		pcall(task.cancel, ActiveFlingTask)
		ActiveFlingTask = nil
	end
	if ActiveFlingCleanup then
		ActiveFlingCleanup()
	end

	local prevCF = myRoot.CFrame
	local prevCollide = {}
	ActiveFlingCleanup = function()
		local r = getCharacterRoot(LocalPlayer)
		if r then
			pcall(function()
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
				r.CFrame = prevCF
			end)
		end
		for p, c in pairs(prevCollide) do
			if p and p.Parent then
				pcall(function()
					p.CanCollide = c
				end)
			end
		end
		ActiveFlingTask = nil
		ActiveFlingCleanup = nil
	end
	for _, p in ipairs(myChar:GetDescendants()) do
		if p:IsA("BasePart") then
			prevCollide[p] = p.CanCollide
			p.CanCollide = true
		end
	end

	pcall(function()
		myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, -1.1)
		myRoot.AssemblyLinearVelocity = Vector3.new(0, 180, 0)
		myRoot.AssemblyAngularVelocity = Vector3.new(9999, 9999, 9999)
	end)

	setStatus("Flinging " .. target.DisplayName .. "...")

	ActiveFlingTask = task.spawn(function()
		local deadline = os.clock() + 1.6
		while os.clock() < deadline and not State.Terminated do
			local tRoot = getCharacterRoot(target)
			local r = getCharacterRoot(LocalPlayer)
			if not tRoot or not r or isPlayerDead(target) then
				break
			end
			pcall(function()
				r.CFrame = tRoot.CFrame * CFrame.new(0, 0, -1.1)
				r.AssemblyLinearVelocity = Vector3.new(0, 180, 0)
				r.AssemblyAngularVelocity = Vector3.new(9999, 9999, 9999)
			end)
			RunService.Heartbeat:Wait()
		end

		if ActiveFlingCleanup then
			ActiveFlingCleanup()
		end
		if State.Spectate then
			applySpectateCamera()
		end
		setStatus("Fling done: " .. target.DisplayName)
	end)
end

local function syncCharacterStats(forceRestore)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	if forceRestore or State.Terminated then
		hum.WalkSpeed = WALK_SPEED_DEFAULT
		hum.JumpHeight = JUMP_HEIGHT_DEFAULT
		return
	end
	local targetSpeed = State.WalkSpeedEnabled and State.WalkSpeed or WALK_SPEED_DEFAULT
	if hum.WalkSpeed ~= targetSpeed then
		hum.WalkSpeed = targetSpeed
	end
	local targetJump = State.JumpHeightEnabled and State.JumpHeight or JUMP_HEIGHT_DEFAULT
	if hum.JumpHeight ~= targetJump then
		hum.JumpHeight = targetJump
	end
end

local function clearPlayerVisual(player)
	local v = PlayerVisuals[player]
	if not v then
		return
	end
	if v.highlight then v.highlight:Destroy() end
	if v.billboard then v.billboard:Destroy() end
	if v.boxFrame then v.boxFrame:Destroy() end
	if v.lineFrame then v.lineFrame:Destroy() end
	PlayerVisuals[player] = nil
end

local function disconnectPlayerHooks(player)
	local list = PlayerConnections[player]
	if list then
		for _, conn in ipairs(list) do
			if conn.Connected then
				pcall(function()
					conn:Disconnect()
				end)
			end
		end
		PlayerConnections[player] = nil
	end
end

local function ensureVisualFolder()
	if VisualFolder and VisualFolder.Parent == guiParent then
		return VisualFolder
	end
	local old = guiParent:FindFirstChild("TheWatcherVisuals")
	if old and old ~= VisualFolder then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "TheWatcherVisuals"
	folder.Parent = guiParent
	VisualFolder = folder
	table.clear(CoinPool)
	GunBillboard = nil
	GunHighlight = nil
	return folder
end

local function ensureOverlayGui()
	if OverlayGui and OverlayGui.Parent == guiParent then
		return OverlayGui
	end
	local old = guiParent:FindFirstChild("TheWatcherOverlay")
	if old and old ~= OverlayGui then
		old:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "TheWatcherOverlay"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = guiParent
	OverlayGui = gui
	return gui
end

local function ensurePlayerVisual(player)
	if player == LocalPlayer or State.Terminated then
		return nil
	end
	local folder = ensureVisualFolder()
	local overlay = ensureOverlayGui()
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not head or not root then
		return nil
	end
	local v = PlayerVisuals[player]
	if v
		and v.highlight and v.highlight.Parent == folder and v.highlight.Adornee == char
		and v.billboard and v.billboard.Parent == folder and v.billboard.Adornee == head
		and v.boxFrame and v.boxFrame.Parent == overlay
		and v.lineFrame and v.lineFrame.Parent == overlay
	then
		return v
	end
	clearPlayerVisual(player)

	local hl = Instance.new("Highlight")
	hl.Name = "RoleHL_" .. player.Name
	hl.Adornee = char
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.FillTransparency = 0.42
	hl.OutlineTransparency = 0.0
	hl.OutlineColor = ROLE_COLORS.Innocent
	hl.Enabled = false
	hl.Parent = folder

	local bb = Instance.new("BillboardGui")
	bb.Name = "RoleTag_" .. player.Name
	bb.Adornee = head
	bb.AlwaysOnTop = true
	bb.MaxDistance = 10000
	bb.Size = UDim2.fromOffset(170, 28)
	bb.StudsOffset = Vector3.new(0, 2.5, 0)
	bb.Enabled = false
	bb.Parent = folder

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.BorderSizePixel = 0
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextStrokeColor3 = COLOR_BG
	lbl.TextStrokeTransparency = 0.1
	lbl.TextColor3 = COLOR_WHITE
	lbl.Parent = bb

	local boxFrame = Instance.new("Frame")
	boxFrame.Name = "RoleBox_" .. player.Name
	boxFrame.BackgroundTransparency = 1
	boxFrame.BorderSizePixel = 0
	boxFrame.Visible = false
	boxFrame.Parent = overlay

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Thickness = 1.5
	boxStroke.Transparency = 0.05
	boxStroke.Color = ROLE_COLORS.Innocent
	boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	boxStroke.Parent = boxFrame

	local lineFrame = Instance.new("Frame")
	lineFrame.Name = "RoleLine_" .. player.Name
	lineFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	lineFrame.BorderSizePixel = 0
	lineFrame.Visible = false
	lineFrame.Parent = overlay

	local role, lostGun = getPlayerRole(player)
	v = {
		highlight = hl,
		billboard = bb,
		label = lbl,
		boxFrame = boxFrame,
		boxStroke = boxStroke,
		lineFrame = lineFrame,
		role = role,
		lostGun = lostGun,
		lastRoleCheck = os.clock(),
	}
	PlayerVisuals[player] = v
	return v
end

local function hookPlayer(player)
	if player == LocalPlayer or State.Terminated then
		return
	end
	disconnectPlayerHooks(player)
	local conns = {}
	table.insert(conns, player.CharacterAdded:Connect(function()
		clearPlayerVisual(player)
		task.defer(function()
			if not State.Terminated then
				ensurePlayerVisual(player)
				if State.Spectate and SpectateTargetPlayer == player then
					applySpectateCamera()
				end
			end
		end)
	end))
	table.insert(conns, player.CharacterRemoving:Connect(function()
		clearPlayerVisual(player)
	end))
	PlayerConnections[player] = conns
	if player.Character then
		ensurePlayerVisual(player)
	end
end

local function isCoinInstance(inst)
	if not inst:IsA("BasePart") and not inst:IsA("Model") then
		return false
	end
	if VisualFolder and inst:IsDescendantOf(VisualFolder) then
		return false
	end
	local n = inst.Name:lower()
	if n == "coin" or n:find("coinserver") or n:find("coin_part") then
		return true
	end
	local parent = inst.Parent
	return parent and parent.Name:lower():find("coin") ~= nil
end

local function trackCoin(inst)
	if State.Terminated or CoinParts[inst] or not isCoinInstance(inst) then
		return
	end
	local part = getAdorneePart(inst)
	if part then
		CoinParts[inst] = part
	end
end

local function isGunCandidate(inst)
	if VisualFolder and inst:IsDescendantOf(VisualFolder) then
		return false
	end
	local n = inst.Name:lower()
	if inst.Name == "GunDrop" or n:find("gundrop") then
		return true
	end
	if inst:IsA("Tool") and (n:find("gun") or n:find("revolver") or n:find("pistol")) then
		return true
	end
	if (inst:IsA("Model") or inst:IsA("BasePart"))
		and (n:find("drop") or n:find("revolver") or n:find("pistol") or n:find("weapon"))
	then
		return true
	end
	return false
end

local function scheduleWorldRescan(clearExisting)
	if State.Terminated then
		return
	end
	if clearExisting then
		table.clear(CoinParts)
		table.clear(GunCandidates)
	end
	if rescanScheduled then
		return
	end
	rescanScheduled = true
	task.delay(0.5, function()
		rescanScheduled = false
		if State.Terminated then
			return
		end
		for _, desc in ipairs(Workspace:GetDescendants()) do
			trackCoin(desc)
			if isGunCandidate(desc) then
				GunCandidates[desc] = true
			end
		end
	end)
end

local function ensureCoinPool()
	local folder = ensureVisualFolder()
	if #CoinPool == MAX_COIN_HIGHLIGHTS and CoinPool[1] and CoinPool[1].Parent == folder then
		return
	end
	table.clear(CoinPool)
	for i = 1, MAX_COIN_HIGHLIGHTS do
		local hl = Instance.new("Highlight")
		hl.Name = "CoinHL_" .. i
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor = COIN_COLOR
		hl.OutlineColor = COIN_COLOR
		hl.FillTransparency = 0.35
		hl.OutlineTransparency = 0.0
		hl.Enabled = false
		hl.Parent = folder
		CoinPool[i] = hl
	end
end

local function clearCoinPool()
	for i = #CoinPool, 1, -1 do
		if CoinPool[i] then
			CoinPool[i]:Destroy()
		end
		CoinPool[i] = nil
	end
end

local function clearGunVisuals()
	if GunHighlight then GunHighlight:Destroy() GunHighlight = nil end
	if GunBillboard then GunBillboard:Destroy() GunBillboard = nil end
end

local function ensureGunVisuals(gunInst, adorneePart)
	local folder = ensureVisualFolder()
	if not adorneePart or not adorneePart.Parent then
		clearGunVisuals()
		return
	end
	if not GunBillboard or not GunBillboard.Parent then
		local bb = Instance.new("BillboardGui")
		bb.Name = "WatcherGunTag"
		bb.AlwaysOnTop = true
		bb.MaxDistance = 10000
		bb.Size = UDim2.fromOffset(92, 30)
		bb.StudsOffset = Vector3.new(0, 1.9, 0)
		bb.Parent = folder

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.BorderSizePixel = 0
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 15
		lbl.Text = "GUN"
		lbl.TextColor3 = GUN_COLOR
		lbl.TextStrokeColor3 = COLOR_BG
		lbl.TextStrokeTransparency = 0.0
		lbl.Parent = bb
		GunBillboard = bb
	end
	GunBillboard.Adornee = adorneePart
	GunBillboard.StudsOffset = Vector3.new(0, 1.85 + 0.22 * math.sin(os.clock() * 6), 0)
	GunBillboard.Enabled = true

	local target = (gunInst and gunInst:IsA("Model") and gunInst ~= Workspace and gunInst) or adorneePart
	if target == Workspace or target == guiParent then
		clearGunVisuals()
		return
	end
	if not GunHighlight or not GunHighlight.Parent then
		local hl = Instance.new("Highlight")
		hl.Name = "WatcherGunHL"
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor = GUN_COLOR
		hl.OutlineColor = GUN_COLOR
		hl.FillTransparency = 1
		hl.OutlineTransparency = 0.0
		hl.Parent = folder
		GunHighlight = hl
	end
	GunHighlight.Adornee = target
	GunHighlight.FillTransparency = 1
	GunHighlight.OutlineColor = GUN_COLOR
	GunHighlight.OutlineTransparency = 0.0
	GunHighlight.Enabled = true
end

local function hash2(x, y, seed)
	local n = math.sin(x * 127.1 + y * 311.7 + seed * 74.7) * 43758.5453123
	return n - math.floor(n)
end

local function valueNoise2(x, y, seed)
	local ix = math.floor(x)
	local iy = math.floor(y)
	local fx = x - ix
	local fy = y - iy
	local ux = fx * fx * (3 - 2 * fx)
	local uy = fy * fy * (3 - 2 * fy)
	local a = hash2(ix, iy, seed)
	local b = hash2(ix + 1, iy, seed)
	local c = hash2(ix, iy + 1, seed)
	local d = hash2(ix + 1, iy + 1, seed)
	return a + (b - a) * ux + (c - a) * uy + (a - b - c + d) * ux * uy
end

local function fbm2(x, y, seed)
	local val = 0
	local amp = 0.55
	local freq = 1
	for _ = 1, 3 do
		val += valueNoise2(x * freq, y * freq, seed) * amp
		freq *= 2.05
		amp *= 0.5
	end
	return val
end

local function rasterizeSmokeEye(editable, w, h, timeSec, blinkAmt)
	local buf = buffer.create(w * h * 4)
	local cx = (w - 1) * 0.5
	local cy = (h - 1) * 0.5
	local rx = w * 0.43
	local ry = h * 0.27
	local irisR = math.min(rx, ry) * 0.88

	for y = 0, h - 1 do
		for x = 0, w - 1 do
			local xAbs = math.abs(x - cx) / rx
			local lidHalf = 0
			if xAbs < 1.04 then
				local pinch = (1 - math.min(xAbs, 1) ^ 2) ^ 0.88
				lidHalf = ry * pinch * (1 - blinkAmt * 0.94)
			end
			local dy = math.abs(y - cy)
			local lidDist = math.abs(dy - lidHalf)
			local insideEye = (xAbs < 1) and (dy < lidHalf)
			local n1 = fbm2(x * 0.085 + timeSec * 0.35, y * 0.085 - timeSec * 0.22, 1.3)
			local n2 = fbm2(x * 0.16 - timeSec * 0.25, y * 0.16 + timeSec * 0.31, 4.7)
			local wisp = (n1 * 0.65 + n2 * 0.35)
			local cornerMask = math.exp(-((xAbs - 0.96) * 7.5) ^ 2) * math.exp(-((y - cy) * 0.22) ^ 2)
			local lidGlow = math.exp(-(lidDist / 3.4) ^ 2) * (0.45 + wisp * 0.95)
			local outerSmoke = math.exp(-((dy - lidHalf) / 9.5) ^ 2) * math.max(0, wisp - 0.38) * 1.35
			if y > cy then
				outerSmoke *= 0.65
			end
			local dxIris = x - cx
			local dyIris = y - cy
			local distIris = math.sqrt(dxIris * dxIris + dyIris * dyIris)
			local irisRing = math.exp(-((distIris - irisR * 0.82) / 2.2) ^ 2) * (0.4 + wisp * 0.7)
			local irisMask = 1 - math.clamp((distIris - irisR * 0.68) / 5.5, 0, 1)
			local lum = lidGlow * 0.95 + cornerMask * 0.85 + outerSmoke * 0.75 + irisRing * 0.55
			if insideEye then
				lum = lum * 0.55 + (wisp * 0.24) * (1 - irisMask * 0.85)
			end
			lum = math.clamp(lum, 0, 1)
			local alpha = math.clamp(lum * 1.15, 0, 0.98)
			if distIris < irisR * 0.62 and insideEye then
				lum = 0.02
				alpha = 0.96
			end
			local idx = (y * w + x) * 4
			local v = math.clamp(math.floor(lum * 245 + 0.5), 0, 255)
			local a = math.clamp(math.floor(alpha * 255 + 0.5), 0, 255)
			buffer.writeu8(buf, idx, v)
			buffer.writeu8(buf, idx + 1, v)
			buffer.writeu8(buf, idx + 2, math.min(255, v + 4))
			buffer.writeu8(buf, idx + 3, a)
		end
	end
	pcall(function()
		editable:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), buf)
	end)
end

local function buildWatcherEyeLogo(parent)
	local W, H = 128, 84
	local editable = nil
	if AssetService and AssetService.CreateEditableImage then
		local ok, img = pcall(function()
			return AssetService:CreateEditableImage({ Size = Vector2.new(W, H) })
		end)
		if ok and img then
			editable = img
		end
	end
	if editable then
		local imgLabel = Instance.new("ImageLabel")
		imgLabel.Name = "WatcherSmokeEye"
		imgLabel.Size = UDim2.fromScale(1, 1)
		imgLabel.BackgroundTransparency = 1
		imgLabel.BorderSizePixel = 0
		imgLabel.Active = false
		imgLabel.ZIndex = 2
		imgLabel.Parent = parent
		if pcall(function()
			imgLabel.ImageContent = Content.fromObject(editable)
		end) then
			rasterizeSmokeEye(editable, W, H, 0, 0)
			WatcherEyeRuntime = { mode = "editable", editable = editable, w = W, h = H, lastRedraw = 0 }
			return
		end
		pcall(function()
			editable:Destroy()
		end)
	end
	local box = Instance.new("Frame")
	box.Size = UDim2.fromScale(1, 1)
	box.BackgroundTransparency = 1
	box.Active = false
	box.Parent = parent
	local mist = Instance.new("Frame")
	mist.AnchorPoint = Vector2.new(0.5, 0.5)
	mist.Position = UDim2.fromScale(0.5, 0.5)
	mist.Size = UDim2.new(0.98, 0, 0.64, 0)
	mist.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
	mist.BackgroundTransparency = 0.25
	mist.Active = false
	mist.Parent = box
	addCorner(mist, 999)
	local mistStroke = addStroke(mist, 2.2, 0.25, Color3.fromRGB(220, 224, 232))
	local iris = Instance.new("Frame")
	iris.AnchorPoint = Vector2.new(0.5, 0.5)
	iris.Position = UDim2.fromScale(0.5, 0.5)
	iris.Size = UDim2.fromOffset(30, 30)
	iris.BackgroundColor3 = Color3.fromRGB(4, 4, 6)
	iris.Active = false
	iris.Parent = mist
	addCorner(iris, 999)
	WatcherEyeRuntime = { mode = "fallback", mist = mist, mistStroke = mistStroke, iris = iris }
end

local function applyThemeAndTransparency()
	local th = currentTheme()
	local t = State.UiTransparency
	local baseTrans = math.clamp(0.04 + t * 0.85, 0, 0.92)
	local hdrTrans = math.clamp(0.08 + t * 0.8, 0, 0.92)

	for _, f in ipairs(SkinnedPanels) do
		if f and f.Parent then
			f.BackgroundColor3 = th.Primary
			f.BackgroundTransparency = (f == headerRef) and hdrTrans or baseTrans
		end
	end
	for _, f in ipairs(SkinnedRows) do
		if f and f.Parent then
			f.BackgroundColor3 = th.Surface
			f.BackgroundTransparency = math.clamp(t * 0.6, 0, 0.75)
		end
	end
	for _, f in ipairs(SkinnedControls) do
		if f and f.Parent then
			f.BackgroundColor3 = th.Control
		end
	end
	for _, f in ipairs(SkinnedInputs) do
		if f and f.Parent then
			f.BackgroundColor3 = COLOR_BLACK
			f.TextColor3 = COLOR_WHITE
		end
	end
	for _, s in ipairs(SkinnedBorders) do
		if s and s.Parent then
			s.Color = th.Border
		end
	end
	for _, lbl in ipairs(SkinnedText) do
		if lbl and lbl.Parent then
			lbl.TextColor3 = th.Text
		end
	end
	for _, lbl in ipairs(SkinnedMuted) do
		if lbl and lbl.Parent then
			lbl.TextColor3 = th.Muted
		end
	end

	if ThemeDropdownBtnRef then
		ThemeDropdownBtnRef.Text = State.Theme
	end

	for key, btn in pairs(ToggleButtons) do
		local active = State[key] == true
		btn.Text = active and "ON" or "OFF"
		btn.BackgroundColor3 = active and th.Accent or th.Control
		btn.TextColor3 = (active and State.Theme == "Ivory") and COLOR_BLACK or th.Text
	end
	for name, btn in pairs(TabButtons) do
		local active = (name == State.ActiveTab)
		btn.BackgroundColor3 = active and th.Accent or th.Control
		btn.TextColor3 = (active and State.Theme == "Ivory") and COLOR_BLACK or th.Text
	end
	if WallHopModeBtnRef then
		local isV2 = State.WallHopMode == "V2"
		WallHopModeBtnRef.Text = State.WallHopMode
		WallHopModeBtnRef.BackgroundColor3 = isV2 and COLOR_WALLHOP_ACCENT or th.Control
		WallHopModeBtnRef.TextColor3 = COLOR_WHITE
	end
	if ToggleKeyBtnRef then
		ToggleKeyBtnRef.Text = State.ListeningForToggleKey and "..." or State.UiToggleKey.Name
	end
	if FloatingWallHopBtn then
		local active = State.WallHop == true
		FloatingWallHopBtn.Text = active and ("WH\n" .. State.WallHopMode .. " ON") or ("WH\n" .. State.WallHopMode)
		FloatingWallHopBtn.BackgroundColor3 = COLOR_WHITE
		FloatingWallHopBtn.BackgroundTransparency = active and 0.12 or 0.35
		FloatingWallHopBtn.TextColor3 = active and COLOR_WALLHOP_ACCENT or COLOR_BLACK
		if FloatingWallHopStroke then
			FloatingWallHopStroke.Color = active and COLOR_WALLHOP_ACCENT or COLOR_BLACK
			FloatingWallHopStroke.Transparency = 0.05
		end
	end
end

local function refreshPlayerDropdownList()
	if not PlayerDropdownListRef then
		return
	end
	for _, child in ipairs(PlayerDropdownListRef:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local label = formatPlayerLabel(plr)
			local item = Instance.new("TextButton")
			item.Size = UDim2.new(1, -4, 0, 24)
			item.BackgroundColor3 = COLOR_BLACK
			item.BorderSizePixel = 0
			item.Text = label
			item.Font = Enum.Font.GothamBold
			item.TextSize = 11
			item.TextTruncate = Enum.TextTruncate.AtEnd
			item.TextColor3 = COLOR_WHITE
			item.Parent = PlayerDropdownListRef
			addCorner(item, 4)
			addStroke(item, 1, 0.25, COLOR_BLACK)
			trackConn(item.MouseButton1Click:Connect(function()
				State.TargetPlayerName = plr.Name
				if TargetBoxRef then
					TargetBoxRef.Text = plr.Name
				end
				if PlayerDropdownBtnRef then
					PlayerDropdownBtnRef.Text = label
				end
				PlayerDropdownListRef.Visible = false
				if State.Spectate then
					applySpectateCamera()
					setStatus("Spectating " .. plr.DisplayName)
				end
				persistState()
			end))
		end
	end
end

local function setTab(tabName)
	State.ActiveTab = tabName
	for name, page in pairs(TabPages) do
		page.Visible = (name == tabName)
	end
	if ThemeDropdownListRef then ThemeDropdownListRef.Visible = false end
	if PlayerDropdownListRef then PlayerDropdownListRef.Visible = false end
	applyThemeAndTransparency()
	persistState()
end

local function setToggle(key, val)
	if State.Terminated then
		return
	end
	State[key] = val
	if key == "Coin" then
		if val and State.CoinMaxCount > 0 then
			ensureCoinPool()
		else
			for _, hl in ipairs(CoinPool) do
				hl.Enabled = false
				hl.Adornee = nil
			end
		end
	elseif key == "WallHop" then
		setWallHopEnabled(val)
	elseif key == "Spectate" then
		setSpectateEnabled(val, false)
	elseif key == "WalkSpeedEnabled" or key == "JumpHeightEnabled" then
		syncCharacterStats(false)
	elseif key == "AntiFling" then
		applyAntiFling()
	elseif key == "FullBright" or key == "NightMode" then
		applyLighting()
	end
	applyThemeAndTransparency()
	persistState()
end

local function applyPanelLayout()
	if State.Terminated or not panelRef or not minBtnRef then
		return
	end
	local showMini = State.UiVisible and State.Minimized
	local showPanel = State.UiVisible and not State.Minimized
	panelRef.Visible = showPanel
	if FloatingWatcherBtn then
		FloatingWatcherBtn.Visible = showMini
	end
end

local function makeSliderWithBox(parent, labelText, minVal, maxVal, initialVal, order, onChanged)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 56)
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	addCorner(row, 5)
	table.insert(SkinnedRows, row)
	table.insert(SkinnedBorders, addStroke(row, 1.5, 0, COLOR_BLACK))

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -92, 0, 20)
	lbl.Position = UDim2.fromOffset(10, 4)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = labelText
	lbl.Parent = row
	table.insert(SkinnedText, lbl)

	local box = Instance.new("TextBox")
	box.Size = UDim2.fromOffset(74, 22)
	box.Position = UDim2.new(1, -82, 0, 4)
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.GothamBold
	box.TextSize = 11
	box.Text = tostring(initialVal)
	box.Parent = row
	addCorner(box, 4)
	table.insert(SkinnedInputs, box)
	table.insert(SkinnedBorders, addStroke(box, 1.25, 0, COLOR_BLACK))

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -20, 0, 8)
	track.Position = UDim2.fromOffset(10, 36)
	track.BackgroundColor3 = COLOR_BLACK
	track.BorderSizePixel = 0
	track.Parent = row
	addCorner(track, 4)
	table.insert(SkinnedBorders, addStroke(track, 1.25, 0, COLOR_BLACK))

	local fill = Instance.new("Frame")
	local initNorm = math.clamp((initialVal - minVal) / math.max(maxVal - minVal, 1e-6), 0, 1)
	fill.Size = UDim2.new(initNorm, 0, 1, 0)
	fill.BackgroundColor3 = COLOR_WHITE
	fill.BorderSizePixel = 0
	fill.Parent = track
	addCorner(fill, 4)

	local function setValue(val, fromBox)
		local clamped = math.clamp(val, minVal, maxVal)
		local norm = (clamped - minVal) / math.max(maxVal - minVal, 1e-6)
		fill.Size = UDim2.new(norm, 0, 1, 0)
		if not fromBox then
			box.Text = tostring(math.round(clamped * 100) / 100)
		end
		onChanged(clamped)
	end

	local sliding = false
	local function updateFromX(x)
		local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local raw = minVal + alpha * (maxVal - minVal)
		setValue(math.round(raw * 10) / 10, false)
	end

	trackConn(track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromX(input.Position.X)
		end
	end))
	trackConn(UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end))
	trackConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end))

	trackConn(box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n then
			setValue(n, true)
			box.Text = tostring(math.clamp(math.round(n * 10) / 10, minVal, maxVal))
		else
			box.Text = tostring(initialVal)
		end
	end))

	return { setValue = setValue, box = box, fill = fill }
end

local function buildUi()
	if ScreenGuiRef and ScreenGuiRef.Parent == guiParent then
		return
	end
	table.clear(ToggleButtons)
	table.clear(TabPages)
	table.clear(TabButtons)
	table.clear(ActiveDrags)
	table.clear(SkinnedPanels)
	table.clear(SkinnedRows)
	table.clear(SkinnedControls)
	table.clear(SkinnedInputs)
	table.clear(SkinnedBorders)
	table.clear(SkinnedText)
	table.clear(SkinnedMuted)
	WallHopModeBtnRef = nil
	ToggleKeyBtnRef = nil
	ThemeDropdownBtnRef = nil
	ThemeDropdownListRef = nil
	PlayerDropdownBtnRef = nil
	PlayerDropdownListRef = nil
	TargetBoxRef = nil
	StatusLabelRef = nil
	CoinRangeUI = nil
	WalkSpeedUI = nil
	JumpHeightUI = nil
	TransparencyUI = nil
	FloatingWallHopBtn = nil
	FloatingWallHopStroke = nil
	FloatingWatcherBtn = nil
	WatcherEyeRuntime = nil

	local gui = Instance.new("ScreenGui")
	gui.Name = "TheWatcherGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = guiParent
	ScreenGuiRef = gui

	local watcherBtn = Instance.new("TextButton")
	watcherBtn.Name = "WatcherFloatingEye"
	watcherBtn.Size = UDim2.fromOffset(128, 84)
	watcherBtn.Position = UDim2.new(State.WatcherBtnPos[1], State.WatcherBtnPos[2], State.WatcherBtnPos[3], State.WatcherBtnPos[4])
	watcherBtn.BackgroundTransparency = 1
	watcherBtn.Text = ""
	watcherBtn.Active = true
	watcherBtn.AutoButtonColor = false
	watcherBtn.Visible = false
	watcherBtn.ZIndex = 25
	watcherBtn.Parent = gui
	buildWatcherEyeLogo(watcherBtn)
	FloatingWatcherBtn = watcherBtn

	attachDrag("WatcherEye", watcherBtn, watcherBtn, {
		threshold = 5,
		onRelease = function(dragState)
			if dragState.moved then
				local p = watcherBtn.Position
				State.WatcherBtnPos = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
				persistState()
			else
				State.Minimized = false
				applyPanelLayout()
				persistState()
			end
		end,
	})

	local wallBtn = Instance.new("TextButton")
	wallBtn.Name = "WallHopFloatingBtn"
	wallBtn.Size = UDim2.fromOffset(54, 54)
	wallBtn.Position = UDim2.new(State.WallHopBtnPos[1], State.WallHopBtnPos[2], State.WallHopBtnPos[3], State.WallHopBtnPos[4])
	wallBtn.BackgroundColor3 = COLOR_WHITE
	wallBtn.BackgroundTransparency = 0.35
	wallBtn.BorderSizePixel = 0
	wallBtn.Text = "WH\n" .. State.WallHopMode
	wallBtn.Font = Enum.Font.GothamBlack
	wallBtn.TextSize = 10
	wallBtn.TextColor3 = COLOR_BLACK
	wallBtn.Active = true
	wallBtn.AutoButtonColor = false
	wallBtn.ZIndex = 20
	wallBtn.Parent = gui
	addCorner(wallBtn, 8)
	FloatingWallHopStroke = addStroke(wallBtn, 1.5, 0.05, COLOR_BLACK)
	FloatingWallHopBtn = wallBtn

	local wallWasOnAtPress = false
	attachDrag("WallHopBox", wallBtn, wallBtn, {
		threshold = 5,
		onPress = function()
			wallWasOnAtPress = State.WallHop == true
			if wallWasOnAtPress then
				WallHop.HoldingButton = true
				performWallHop(State.WallHopMode == "V1")
			end
		end,
		onMoveStart = function()
			WallHop.HoldingButton = false
		end,
		onRelease = function(dragState)
			WallHop.HoldingButton = false
			if dragState.moved then
				local p = wallBtn.Position
				State.WallHopBtnPos = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
				persistState()
			elseif not wallWasOnAtPress then
				setToggle("WallHop", true)
			end
		end,
	})

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Size = UDim2.fromOffset(PANEL_WIDTH, PANEL_HEIGHT)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.BorderSizePixel = 0
	panel.ClipsDescendants = true
	panel.Active = true
	panel.Parent = gui
	addCorner(panel, 8)
	table.insert(SkinnedPanels, panel)
	table.insert(SkinnedBorders, addStroke(panel, 2, 0, COLOR_BLACK))
	panelRef = panel

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, -16, 0, HEADER_HEIGHT)
	header.Position = UDim2.fromOffset(8, 8)
	header.BorderSizePixel = 0
	header.Active = true
	header.Parent = panel
	addCorner(header, 6)
	table.insert(SkinnedPanels, header)
	table.insert(SkinnedBorders, addStroke(header, 1.5, 0, COLOR_BLACK))
	headerRef = header

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -78, 1, 0)
	title.Position = UDim2.fromOffset(10, 0)
	title.BackgroundTransparency = 1
	title.Text = "THE WATCHER"
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = header
	table.insert(SkinnedText, title)

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(26, 26)
	minBtn.Position = UDim2.new(1, -64, 0.5, -13)
	minBtn.BorderSizePixel = 0
	minBtn.Text = "-"
	minBtn.Font = Enum.Font.GothamBlack
	minBtn.TextSize = 15
	minBtn.Parent = header
	addCorner(minBtn, 4)
	table.insert(SkinnedControls, minBtn)
	table.insert(SkinnedText, minBtn)
	table.insert(SkinnedBorders, addStroke(minBtn, 1.25, 0, COLOR_BLACK))
	minBtnRef = minBtn

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(26, 26)
	closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = "X"
	closeBtn.Font = Enum.Font.GothamBlack
	closeBtn.TextSize = 12
	closeBtn.Parent = header
	addCorner(closeBtn, 4)
	table.insert(SkinnedControls, closeBtn)
	table.insert(SkinnedText, closeBtn)
	table.insert(SkinnedBorders, addStroke(closeBtn, 1.25, 0, COLOR_BLACK))
	closeBtnRef = closeBtn

	trackConn(minBtn.MouseButton1Click:Connect(function()
		State.Minimized = true
		applyPanelLayout()
		persistState()
	end))
	trackConn(closeBtn.MouseButton1Click:Connect(function()
		if type(terminateAll) == "function" then
			terminateAll()
		end
	end))
	attachDrag("MainPanel", header, panel, { threshold = 2 })

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, -16, 0, 30)
	tabBar.Position = UDim2.fromOffset(8, 56)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = panel

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 4)
	tabLayout.Parent = tabBar

	local function makeTabPage(name)
		local page = Instance.new("ScrollingFrame")
		page.Name = name .. "Page"
		page.Size = UDim2.new(1, -16, 1, -124)
		page.Position = UDim2.fromOffset(8, 92)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 5
		page.ScrollBarImageColor3 = COLOR_BLACK
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.CanvasSize = UDim2.fromOffset(0, 0)
		page.ClipsDescendants = true
		page.Visible = false
		page.Parent = panel

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page

		local pad = Instance.new("UIPadding")
		pad.PaddingRight = UDim.new(0, 4)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.Parent = page

		TabPages[name] = page
		return page
	end

	for i, tabName in ipairs({ "ESP", "Character", "Teleports", "Settings" }) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0.25, -3, 1, 0)
		btn.LayoutOrder = i
		btn.BorderSizePixel = 0
		btn.Text = tabName
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 10
		btn.Parent = tabBar
		addCorner(btn, 5)
		table.insert(SkinnedBorders, addStroke(btn, 1.5, 0, COLOR_BLACK))
		TabButtons[tabName] = btn
		makeTabPage(tabName)
		trackConn(btn.MouseButton1Click:Connect(function()
			setTab(tabName)
		end))
	end

	local statusBar = Instance.new("TextLabel")
	statusBar.Size = UDim2.new(1, -16, 0, 22)
	statusBar.Position = UDim2.new(0, 8, 1, -28)
	statusBar.BackgroundTransparency = 1
	statusBar.Font = Enum.Font.GothamBold
	statusBar.TextSize = 10
	statusBar.TextXAlignment = Enum.TextXAlignment.Left
	statusBar.Text = "Ready"
	statusBar.Parent = panel
	table.insert(SkinnedMuted, statusBar)
	StatusLabelRef = statusBar

	local function addToggleRow(parent, labelText, key, accentColor, order)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BorderSizePixel = 0
		row.LayoutOrder = order
		row.Parent = parent
		addCorner(row, 5)
		table.insert(SkinnedRows, row)
		table.insert(SkinnedBorders, addStroke(row, 1.5, 0, COLOR_BLACK))

		local pip = Instance.new("Frame")
		pip.Size = UDim2.fromOffset(6, 16)
		pip.Position = UDim2.new(0, 8, 0.5, -8)
		pip.BackgroundColor3 = accentColor
		pip.BorderSizePixel = 0
		pip.Parent = row
		addCorner(pip, 3)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -96, 1, 0)
		lbl.Position = UDim2.fromOffset(22, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row
		table.insert(SkinnedText, lbl)

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(66, 24)
		btn.Position = UDim2.new(1, -74, 0.5, -12)
		btn.BorderSizePixel = 0
		btn.Text = "OFF"
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 11
		btn.Parent = row
		addCorner(btn, 4)
		table.insert(SkinnedBorders, addStroke(btn, 1.25, 0, COLOR_BLACK))

		ToggleButtons[key] = btn
		trackConn(btn.MouseButton1Click:Connect(function()
			setToggle(key, not State[key])
		end))
	end

	-- TAB 1: ESP
	local espPage = TabPages.ESP
	addToggleRow(espPage, "Murderer", "Murderer", ROLE_COLORS.Murderer, 1)
	addToggleRow(espPage, "Sheriff", "Sheriff", ROLE_COLORS.Sheriff, 2)
	addToggleRow(espPage, "Innocent", "Innocent", ROLE_COLORS.Innocent, 3)
	addToggleRow(espPage, "Dead", "Dead", ROLE_COLORS.Dead, 4)
	addToggleRow(espPage, "Ghost ESP", "GhostEsp", ROLE_COLORS.Murderer, 5)
	addToggleRow(espPage, "Chams", "Chams", COLOR_WHITE, 6)
	addToggleRow(espPage, "Outlines", "Outlines", COLOR_WHITE, 7)
	addToggleRow(espPage, "Names", "Names", COLOR_WHITE, 8)
	addToggleRow(espPage, "Lines", "Lines", COLOR_WHITE, 9)
	addToggleRow(espPage, "Box", "Box", COLOR_WHITE, 10)
	addToggleRow(espPage, "GUN", "Gun", GUN_COLOR, 11)
	addToggleRow(espPage, "Coin (Farthest)", "Coin", COIN_COLOR, 12)

	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BorderSizePixel = 0
		row.LayoutOrder = 13
		row.Parent = espPage
		addCorner(row, 5)
		table.insert(SkinnedRows, row)
		table.insert(SkinnedBorders, addStroke(row, 1.5, 0, COLOR_BLACK))

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.58, -10, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "Max Coins"
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row
		table.insert(SkinnedMuted, lbl)

		local box = Instance.new("TextBox")
		box.Size = UDim2.fromOffset(88, 24)
		box.Position = UDim2.new(1, -96, 0.5, -12)
		box.BorderSizePixel = 0
		box.ClearTextOnFocus = false
		box.Text = tostring(State.CoinMaxCount)
		box.Font = Enum.Font.GothamBold
		box.TextSize = 12
		box.Parent = row
		addCorner(box, 4)
		table.insert(SkinnedInputs, box)
		table.insert(SkinnedBorders, addStroke(box, 1.25, 0, COLOR_BLACK))

		trackConn(box.FocusLost:Connect(function()
			local n = tonumber(box.Text)
			if n then
				State.CoinMaxCount = math.clamp(math.round(n), 0, COIN_MAX_COUNT_MAX)
			end
			box.Text = tostring(State.CoinMaxCount)
			persistState()
		end))
	end

	CoinRangeUI = makeSliderWithBox(espPage, "Coin Range", COIN_RANGE_MIN, COIN_RANGE_MAX, State.CoinRange, 14, function(val)
		State.CoinRange = math.clamp(math.round(val), COIN_RANGE_MIN, COIN_RANGE_MAX)
		persistState()
	end)

	addToggleRow(espPage, "Dead Chat", "DeadChat", DEAD_CHAT_COLOR, 15)

	-- TAB 2: CHARACTER
	local charPage = TabPages.Character
	charPage.ClipsDescendants = true
	addToggleRow(charPage, "Wall Hop", "WallHop", COLOR_WALLHOP_ACCENT, 1)

	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BorderSizePixel = 0
		row.LayoutOrder = 2
		row.Parent = charPage
		addCorner(row, 5)
		table.insert(SkinnedRows, row)
		table.insert(SkinnedBorders, addStroke(row, 1.5, 0, COLOR_BLACK))

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -96, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "Wall Hop Mode"
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row
		table.insert(SkinnedText, lbl)

		local modeBtn = Instance.new("TextButton")
		modeBtn.Size = UDim2.fromOffset(66, 24)
		modeBtn.Position = UDim2.new(1, -74, 0.5, -12)
		modeBtn.BorderSizePixel = 0
		modeBtn.Text = State.WallHopMode
		modeBtn.Font = Enum.Font.GothamBlack
		modeBtn.TextSize = 11
		modeBtn.Parent = row
		addCorner(modeBtn, 4)
		table.insert(SkinnedBorders, addStroke(modeBtn, 1.25, 0, COLOR_BLACK))
		WallHopModeBtnRef = modeBtn

		trackConn(modeBtn.MouseButton1Click:Connect(function()
			State.WallHopMode = (State.WallHopMode == "V1") and "V2" or "V1"
			applyThemeAndTransparency()
			persistState()
		end))
	end

	addToggleRow(charPage, "Anti-Fling", "AntiFling", COLOR_WHITE, 3)
	addToggleRow(charPage, "Spectate", "Spectate", ROLE_COLORS.Sheriff, 4)
	addToggleRow(charPage, "WalkSpeed", "WalkSpeedEnabled", COLOR_WHITE, 5)
	WalkSpeedUI = makeSliderWithBox(charPage, "WalkSpeed", WALK_SPEED_MIN, WALK_SPEED_MAX, State.WalkSpeed, 6, function(val)
		State.WalkSpeed = val
		syncCharacterStats(false)
		persistState()
	end)

	addToggleRow(charPage, "Jump Height", "JumpHeightEnabled", COLOR_WHITE, 7)
	JumpHeightUI = makeSliderWithBox(charPage, "Jump Height", JUMP_HEIGHT_MIN, JUMP_HEIGHT_MAX, State.JumpHeight, 8, function(val)
		State.JumpHeight = val
		syncCharacterStats(false)
		persistState()
	end)

	do
		local flingCard = Instance.new("Frame")
		flingCard.Size = UDim2.new(1, -6, 0, 108)
		flingCard.BorderSizePixel = 0
		flingCard.ClipsDescendants = true
		flingCard.LayoutOrder = 9
		flingCard.Parent = charPage
		addCorner(flingCard, 5)
		table.insert(SkinnedRows, flingCard)
		table.insert(SkinnedBorders, addStroke(flingCard, 1.5, 0, COLOR_BLACK))

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -16, 0, 26)
		box.Position = UDim2.fromOffset(8, 8)
		box.BorderSizePixel = 0
		box.ClearTextOnFocus = false
		box.PlaceholderText = "Target username..."
		box.Text = State.TargetPlayerName
		box.Font = Enum.Font.GothamBold
		box.TextSize = 11
		box.Parent = flingCard
		addCorner(box, 4)
		table.insert(SkinnedInputs, box)
		table.insert(SkinnedBorders, addStroke(box, 1.25, 0, COLOR_BLACK))
		TargetBoxRef = box

		trackConn(box.FocusLost:Connect(function()
			State.TargetPlayerName = box.Text
			if State.Spectate then
				applySpectateCamera()
			end
			persistState()
		end))

		local ddBtn = Instance.new("TextButton")
		ddBtn.Size = UDim2.new(1, -16, 0, 26)
		ddBtn.Position = UDim2.fromOffset(8, 40)
		ddBtn.BorderSizePixel = 0
		ddBtn.Text = (State.TargetPlayerName ~= "" and State.TargetPlayerName) or "Select Player"
		ddBtn.Font = Enum.Font.GothamBold
		ddBtn.TextSize = 11
		ddBtn.TextTruncate = Enum.TextTruncate.AtEnd
		ddBtn.Parent = flingCard
		addCorner(ddBtn, 4)
		table.insert(SkinnedControls, ddBtn)
		table.insert(SkinnedText, ddBtn)
		table.insert(SkinnedBorders, addStroke(ddBtn, 1.25, 0, COLOR_BLACK))
		PlayerDropdownBtnRef = ddBtn

		local ddList = Instance.new("ScrollingFrame")
		ddList.Size = UDim2.new(1, -16, 0, 74)
		ddList.Position = UDim2.fromOffset(8, 70)
		ddList.BackgroundColor3 = COLOR_BLACK
		ddList.BorderSizePixel = 0
		ddList.ScrollBarThickness = 4
		ddList.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ddList.CanvasSize = UDim2.fromOffset(0, 0)
		ddList.Visible = false
		ddList.ZIndex = 30
		ddList.Parent = flingCard
		addCorner(ddList, 4)
		addStroke(ddList, 1.5, 0, COLOR_BLACK)
		PlayerDropdownListRef = ddList

		local pLayout = Instance.new("UIListLayout")
		pLayout.Padding = UDim.new(0, 3)
		pLayout.Parent = ddList

		local flingBtn = Instance.new("TextButton")
		flingBtn.Size = UDim2.new(1, -16, 0, 26)
		flingBtn.Position = UDim2.fromOffset(8, 72)
		flingBtn.BackgroundColor3 = COLOR_WALLHOP_ACCENT
		flingBtn.BorderSizePixel = 0
		flingBtn.Text = "Fling"
		flingBtn.Font = Enum.Font.GothamBlack
		flingBtn.TextSize = 11
		flingBtn.TextColor3 = COLOR_WHITE
		flingBtn.Parent = flingCard
		addCorner(flingBtn, 4)
		addStroke(flingBtn, 1.25, 0, COLOR_BLACK)

		trackConn(ddBtn.MouseButton1Click:Connect(function()
			refreshPlayerDropdownList()
			local opening = not ddList.Visible
			ddList.Visible = opening
			flingBtn.Position = opening and UDim2.fromOffset(8, 150) or UDim2.fromOffset(8, 72)
			flingCard.Size = opening and UDim2.new(1, -6, 0, 184) or UDim2.new(1, -6, 0, 108)
		end))
		trackConn(flingBtn.MouseButton1Click:Connect(function()
			State.TargetPlayerName = box.Text
			persistState()
			flingTargetPlayer()
		end))
	end

	do
		local grabBtn = Instance.new("TextButton")
		grabBtn.Size = UDim2.new(1, -6, 0, 34)
		grabBtn.LayoutOrder = 10
		grabBtn.BackgroundColor3 = GUN_COLOR
		grabBtn.BorderSizePixel = 0
		grabBtn.Text = "Grab Gun"
		grabBtn.Font = Enum.Font.GothamBlack
		grabBtn.TextSize = 12
		grabBtn.TextColor3 = COLOR_BLACK
		grabBtn.Parent = charPage
		addCorner(grabBtn, 5)
		addStroke(grabBtn, 1.5, 0, COLOR_BLACK)
		trackConn(grabBtn.MouseButton1Click:Connect(grabDroppedGun))
	end

	-- TAB 3: TELEPORTS (Murderer, Sheriff, Map, Lobby, Player)
	local tpPage = TabPages.Teleports
	local function addTpButton(labelText, order, handler)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -6, 0, 38)
		btn.LayoutOrder = order
		btn.BorderSizePixel = 0
		btn.Text = labelText
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 12
		btn.Parent = tpPage
		addCorner(btn, 5)
		table.insert(SkinnedControls, btn)
		table.insert(SkinnedText, btn)
		table.insert(SkinnedBorders, addStroke(btn, 1.5, 0, COLOR_BLACK))
		trackConn(btn.MouseButton1Click:Connect(handler))
	end

	addTpButton("TP to Murderer", 1, function()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and not isPlayerDead(plr) and getPlayerRole(plr) == "Murderer" then
				local r = getCharacterRoot(plr)
				if r and teleportToCFrame(r.CFrame + Vector3.new(0, 3, 0)) then
					setStatus("TP -> Murderer (" .. plr.DisplayName .. ")")
					return
				end
			end
		end
		setStatus("TP: no Murderer found")
	end)

	addTpButton("TP to Sheriff", 2, function()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and not isPlayerDead(plr) and getPlayerRole(plr) == "Sheriff" then
				local r = getCharacterRoot(plr)
				if r and teleportToCFrame(r.CFrame + Vector3.new(0, 3, 0)) then
					setStatus("TP -> Sheriff (" .. plr.DisplayName .. ")")
					return
				end
			end
		end
		setStatus("TP: no Sheriff found")
	end)

	addTpButton("TP to Map", 3, function()
		local cf = findMapAnchor()
		if cf and teleportToCFrame(cf) then
			setStatus("TP -> Map")
		else
			setStatus("TP: map not found")
		end
	end)

	addTpButton("TP to Lobby", 4, function()
		local cf = findLobbyAnchor()
		if cf and teleportToCFrame(cf) then
			setStatus("TP -> Lobby")
		else
			setStatus("TP: lobby not found")
		end
	end)

	addTpButton("TP to Player", 5, function()
		local query = (TargetBoxRef and TargetBoxRef.Text) or State.TargetPlayerName
		local target = findTargetPlayer(query)
		local r = target and getCharacterRoot(target)
		if r and teleportToCFrame(r.CFrame + Vector3.new(0, 3, 0)) then
			setStatus("TP -> " .. target.DisplayName)
		else
			setStatus("TP: player not found")
		end
	end)

	-- TAB 4: SETTINGS
	local setPage = TabPages.Settings
	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BorderSizePixel = 0
		row.LayoutOrder = 1
		row.Parent = setPage
		addCorner(row, 5)
		table.insert(SkinnedRows, row)
		table.insert(SkinnedBorders, addStroke(row, 1.5, 0, COLOR_BLACK))

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -110, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "UI Toggle Key"
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row
		table.insert(SkinnedText, lbl)

		local keyBtn = Instance.new("TextButton")
		keyBtn.Size = UDim2.fromOffset(92, 24)
		keyBtn.Position = UDim2.new(1, -100, 0.5, -12)
		keyBtn.BorderSizePixel = 0
		keyBtn.Text = State.UiToggleKey.Name
		keyBtn.Font = Enum.Font.GothamBlack
		keyBtn.TextSize = 11
		keyBtn.Parent = row
		addCorner(keyBtn, 4)
		table.insert(SkinnedControls, keyBtn)
		table.insert(SkinnedText, keyBtn)
		table.insert(SkinnedBorders, addStroke(keyBtn, 1.25, 0, COLOR_BLACK))
		ToggleKeyBtnRef = keyBtn

		trackConn(keyBtn.MouseButton1Click:Connect(function()
			State.ListeningForToggleKey = true
			applyThemeAndTransparency()
		end))
	end

	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BorderSizePixel = 0
		row.LayoutOrder = 2
		row.Parent = setPage
		addCorner(row, 5)
		table.insert(SkinnedRows, row)
		table.insert(SkinnedBorders, addStroke(row, 1.5, 0, COLOR_BLACK))

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -126, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "Theme"
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row
		table.insert(SkinnedText, lbl)

		local ddBtn = Instance.new("TextButton")
		ddBtn.Size = UDim2.fromOffset(108, 24)
		ddBtn.Position = UDim2.new(1, -116, 0.5, -12)
		ddBtn.BorderSizePixel = 0
		ddBtn.Text = State.Theme
		ddBtn.Font = Enum.Font.GothamBlack
		ddBtn.TextSize = 11
		ddBtn.Parent = row
		addCorner(ddBtn, 4)
		table.insert(SkinnedControls, ddBtn)
		table.insert(SkinnedText, ddBtn)
		table.insert(SkinnedBorders, addStroke(ddBtn, 1.25, 0, COLOR_BLACK))
		ThemeDropdownBtnRef = ddBtn

		local list = Instance.new("ScrollingFrame")
		list.Size = UDim2.new(1, -6, 0, 150)
		list.LayoutOrder = 3
		list.BackgroundColor3 = COLOR_BLACK
		list.BorderSizePixel = 0
		list.ScrollBarThickness = 4
		list.AutomaticCanvasSize = Enum.AutomaticSize.Y
		list.CanvasSize = UDim2.fromOffset(0, 0)
		list.Visible = false
		list.Parent = setPage
		addCorner(list, 5)
		addStroke(list, 1.5, 0, COLOR_BLACK)
		ThemeDropdownListRef = list

		local tLayout = Instance.new("UIListLayout")
		tLayout.Padding = UDim.new(0, 3)
		tLayout.Parent = list

		for _, themeName in ipairs(THEME_ORDER) do
			local th = THEMES[themeName]
			local opt = Instance.new("TextButton")
			opt.Size = UDim2.new(1, -4, 0, 28)
			opt.BackgroundColor3 = th.Primary
			opt.BorderSizePixel = 0
			opt.Text = themeName
			opt.Font = Enum.Font.GothamBlack
			opt.TextSize = 11
			opt.TextColor3 = th.Text
			opt.Parent = list
			addCorner(opt, 4)
			addStroke(opt, 1.5, 0, COLOR_BLACK)
			trackConn(opt.MouseButton1Click:Connect(function()
				State.Theme = themeName
				list.Visible = false
				applyThemeAndTransparency()
				persistState()
			end))
		end

		trackConn(ddBtn.MouseButton1Click:Connect(function()
			list.Visible = not list.Visible
		end))
	end

	addToggleRow(setPage, "FullBright", "FullBright", COLOR_WHITE, 4)
	addToggleRow(setPage, "Night Mode", "NightMode", COLOR_WHITE, 5)

	TransparencyUI = makeSliderWithBox(setPage, "UI Transparency", 0, 0.7, State.UiTransparency, 6, function(val)
		State.UiTransparency = math.clamp(val, 0, 0.7)
		applyThemeAndTransparency()
		persistState()
	end)

	do
		local rescanBtn = Instance.new("TextButton")
		rescanBtn.Size = UDim2.new(1, -6, 0, 32)
		rescanBtn.LayoutOrder = 7
		rescanBtn.BorderSizePixel = 0
		rescanBtn.Text = "Re-scan Map (Coins & Gun)"
		rescanBtn.Font = Enum.Font.GothamBold
		rescanBtn.TextSize = 11
		rescanBtn.Parent = setPage
		addCorner(rescanBtn, 5)
		table.insert(SkinnedRows, rescanBtn)
		table.insert(SkinnedText, rescanBtn)
		table.insert(SkinnedBorders, addStroke(rescanBtn, 1.5, 0, COLOR_BLACK))
		trackConn(rescanBtn.MouseButton1Click:Connect(function()
			scheduleWorldRescan(true)
			refreshPlayerDropdownList()
			setStatus("Map & players rescanned")
		end))

		local unloadBtn = Instance.new("TextButton")
		unloadBtn.Size = UDim2.new(1, -6, 0, 32)
		unloadBtn.LayoutOrder = 8
		unloadBtn.BackgroundColor3 = COLOR_WALLHOP_ACCENT
		unloadBtn.BorderSizePixel = 0
		unloadBtn.Text = "Unload Script"
		unloadBtn.Font = Enum.Font.GothamBlack
		unloadBtn.TextSize = 11
		unloadBtn.TextColor3 = COLOR_WHITE
		unloadBtn.Parent = setPage
		addCorner(unloadBtn, 5)
		addStroke(unloadBtn, 1.5, 0, COLOR_BLACK)
		trackConn(unloadBtn.MouseButton1Click:Connect(function()
			if type(terminateAll) == "function" then
				terminateAll()
			end
		end))
	end

	refreshPlayerDropdownList()
	setTab(State.ActiveTab)
	applyThemeAndTransparency()
	applyPanelLayout()
end

local function healContainersIfWiped()
	if State.Terminated or healingContainers then
		return
	end
	local needGui = not ScreenGuiRef or ScreenGuiRef.Parent ~= guiParent
	local needFolder = not VisualFolder or VisualFolder.Parent ~= guiParent
	local needOverlay = not OverlayGui or OverlayGui.Parent ~= guiParent
	if not needGui and not needFolder and not needOverlay then
		return
	end
	healingContainers = true
	if needFolder or needOverlay then
		table.clear(PlayerVisuals)
		ensureVisualFolder()
		ensureOverlayGui()
		if State.Coin and State.CoinMaxCount > 0 then
			ensureCoinPool()
		end
	end
	if needGui then
		buildUi()
	end
	healingContainers = false
end

terminateAll = function()
	if State.Terminated then
		return
	end
	State.Terminated = true
	State.Spectate = false
	SpectateTargetPlayer = nil
	restoreOwnCamera()
	if ActiveFlingTask then
		pcall(task.cancel, ActiveFlingTask)
		ActiveFlingTask = nil
	end
	if ActiveFlingCleanup then
		ActiveFlingCleanup()
	end
	if ActiveGrabTask then
		pcall(task.cancel, ActiveGrabTask)
		ActiveGrabTask = nil
	end
	if ActiveGrabCleanup then
		ActiveGrabCleanup()
	end
	setWallHopEnabled(false)
	State.AntiFling = false
	applyAntiFling()
	syncCharacterStats(true)
	applyLighting()
	table.clear(ActiveDrags)
	for _, conn in ipairs(Connections) do
		if conn.Connected then
			pcall(function()
				conn:Disconnect()
			end)
		end
	end
	table.clear(Connections)
	for plr in pairs(PlayerConnections) do
		disconnectPlayerHooks(plr)
	end
	for plr in pairs(PlayerVisuals) do
		clearPlayerVisual(plr)
	end
	table.clear(CoinParts)
	table.clear(GunCandidates)
	clearCoinPool()
	clearGunVisuals()
	if WatcherEyeRuntime and WatcherEyeRuntime.editable then
		pcall(function()
			WatcherEyeRuntime.editable:Destroy()
		end)
	end
	WatcherEyeRuntime = nil
	if VisualFolder then VisualFolder:Destroy() VisualFolder = nil end
	if OverlayGui then OverlayGui:Destroy() OverlayGui = nil end
	if ScreenGuiRef then ScreenGuiRef:Destroy() ScreenGuiRef = nil end
	if env.UnloadAceEsp == terminateAll then
		env.UnloadAceEsp = nil
	end
end

env.UnloadAceEsp = terminateAll

for _, name in ipairs({ "TheWatcherGui", "AceEspGui", "TheWatcherVisuals", "AceEspVisuals", "TheWatcherOverlay", "AceEspOverlay" }) do
	local old = guiParent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

ensureVisualFolder()
ensureOverlayGui()
buildUi()
persistState()
hookChatListeners()
setWallHopEnabled(State.WallHop)
syncCharacterStats(false)
applyLighting()
if State.Coin and State.CoinMaxCount > 0 then
	ensureCoinPool()
end

for _, plr in ipairs(Players:GetPlayers()) do
	hookPlayer(plr)
end

trackConn(Players.PlayerAdded:Connect(function(plr)
	hookPlayer(plr)
	refreshPlayerDropdownList()
end))
trackConn(Players.PlayerRemoving:Connect(function(plr)
	disconnectPlayerHooks(plr)
	clearPlayerVisual(plr)
	if State.Spectate and SpectateTargetPlayer == plr then
		SpectateTargetPlayer = nil
		setStatus("Spectate: target left")
	end
	refreshPlayerDropdownList()
end))

trackConn(Workspace.ChildAdded:Connect(function(child)
	if State.Terminated then
		return
	end
	local n = child.Name:lower()
	if n:find("map") or n:find("coin") or n == "gundrop" or n:find("lobby") then
		scheduleWorldRescan(false)
	end
end))

trackConn(Workspace.ChildRemoved:Connect(function(child)
	if State.Terminated then
		return
	end
	local n = child.Name:lower()
	if n:find("map") or n:find("coin") or n == "gundrop" or n:find("lobby") then
		scheduleWorldRescan(true)
	end
end))

trackConn(Workspace.DescendantAdded:Connect(function(desc)
	if State.Terminated then
		return
	end
	trackCoin(desc)
	if isGunCandidate(desc) then
		GunCandidates[desc] = true
	end
end))

trackConn(Workspace.DescendantRemoving:Connect(function(desc)
	CoinParts[desc] = nil
	GunCandidates[desc] = nil
end))

trackConn(LocalPlayer.CharacterAdded:Connect(function()
	healContainersIfWiped()
	scheduleWorldRescan(false)
	task.defer(function()
		if not State.Terminated then
			syncCharacterStats(false)
			applyAntiFling()
			if State.Spectate then
				applySpectateCamera()
			else
				restoreOwnCamera()
			end
		end
	end)
end))

trackConn(UserInputService.InputBegan:Connect(function(input, processed)
	if State.Terminated or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if State.ListeningForToggleKey then
		State.ListeningForToggleKey = false
		State.UiToggleKey = input.KeyCode
		applyThemeAndTransparency()
		persistState()
		return
	end
	if not processed and input.KeyCode == State.UiToggleKey then
		State.UiVisible = not State.UiVisible
		applyPanelLayout()
		persistState()
	end
end))

scheduleWorldRescan(true)

local coinSortTimer = 0
local gunFallbackTimer = 0
local healTimer = 0
local antiFlingTimer = 0
local playerListTimer = 0
local watcherClock = 0

trackConn(RunService.RenderStepped:Connect(function(dt)
	if State.Terminated then
		return
	end
	stepDrags()

	watcherClock += dt
	if FloatingWatcherBtn and FloatingWatcherBtn.Visible and WatcherEyeRuntime then
		local cycle = watcherClock % 4.8
		local blink = (cycle < 0.14) and math.sin((cycle / 0.14) * math.pi) or 0
		if WatcherEyeRuntime.mode == "editable" and (watcherClock - WatcherEyeRuntime.lastRedraw) >= 0.08 then
			WatcherEyeRuntime.lastRedraw = watcherClock
			rasterizeSmokeEye(WatcherEyeRuntime.editable, WatcherEyeRuntime.w, WatcherEyeRuntime.h, watcherClock, blink)
		elseif WatcherEyeRuntime.mode == "fallback" then
			WatcherEyeRuntime.iris.Size = UDim2.fromOffset(30, math.max(4, 30 * (1 - blink * 0.85)))
		end
	end

	if State.WallHop and WallHop.HoldingButton then
		performWallHop(State.WallHopMode == "V1")
	end
	stepWallHopFlick(dt)

	if State.Spectate and not ActiveFlingTask then
		applySpectateCamera()
	end

	playerListTimer += dt
	if playerListTimer >= PLAYER_LIST_REFRESH_INTERVAL then
		playerListTimer = 0
		refreshPlayerDropdownList()
	end

	healTimer += dt
	if healTimer >= 0.5 then
		healTimer = 0
		healContainersIfWiped()
	end

	antiFlingTimer += dt
	if antiFlingTimer >= ANTI_FLING_INTERVAL then
		antiFlingTimer = 0
		applyAntiFling()
	end
	syncCharacterStats(false)

	local now = os.clock()
	local camera = Workspace.CurrentCamera
	local viewportSize = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	local origin = Vector2.new(viewportSize.X * 0.5, viewportSize.Y)

	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local myPos = myRoot and myRoot.Position

	local knifeHolders = countKnifeHolders()
	local multiKnife = knifeHolders >= 2

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local v = ensurePlayerVisual(plr)
			if v then
				if (now - v.lastRoleCheck) >= ROLE_SCAN_INTERVAL then
					v.lastRoleCheck = now
					local r, lg = getPlayerRole(plr)
					v.role = r
					v.lostGun = lg
				end

				local isDead = (v.role == "Dead") or not hum or hum.Health <= 0 or not char or not char.Parent or not root
				local ghosted = State.GhostEsp and not isDead and isCharacterGhosted(char)

				local enabledForRole = false
				local color = ROLE_COLORS.Innocent
				if isDead then
					enabledForRole = State.Dead
					color = ROLE_COLORS.Dead
				elseif v.role == "Murderer" then
					enabledForRole = State.Murderer
					color = multiKnife and COLOR_WHITE or ROLE_COLORS.Murderer
				elseif v.role == "Sheriff" then
					enabledForRole = State.Sheriff
					color = v.lostGun and COLOR_WHITE or ROLE_COLORS.Sheriff
				else
					enabledForRole = State.Innocent
					color = ROLE_COLORS.Innocent
				end

				local showChams = enabledForRole and State.Chams
				local showOutlines = enabledForRole and State.Outlines
				v.highlight.Enabled = showChams or showOutlines
				v.highlight.FillColor = color
				v.highlight.OutlineColor = color
				v.highlight.FillTransparency = showChams and (ghosted and 0.78 or 0.42) or 1
				v.highlight.OutlineTransparency = showOutlines and 0.0 or 1

				v.billboard.Enabled = enabledForRole and State.Names
				if enabledForRole and State.Names then
					v.label.TextColor3 = color
					v.label.Text = isDead and (plr.DisplayName .. " [DEAD]") or plr.DisplayName
				end

				local screenPos, onScreen = nil, false
				if enabledForRole and camera and (State.Box or State.Lines) then
					screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
					onScreen = onScreen and screenPos.Z > 0
				end

				if enabledForRole and State.Box and onScreen and camera then
					local topPos, topOk = camera:WorldToViewportPoint(root.Position + Vector3.new(0, 2.8, 0))
					local botPos, botOk = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
					if topOk and botOk then
						local height = math.clamp(math.abs(botPos.Y - topPos.Y), 18, 420)
						local width = math.clamp(height * 0.62, 14, 300)
						v.boxFrame.Position = UDim2.fromOffset(screenPos.X - width * 0.5, topPos.Y)
						v.boxFrame.Size = UDim2.fromOffset(width, height)
						v.boxStroke.Color = color
						v.boxStroke.Transparency = ghosted and 0.45 or 0.05
						v.boxFrame.Visible = true
					else
						v.boxFrame.Visible = false
					end
				else
					v.boxFrame.Visible = false
				end

				if enabledForRole and State.Lines and onScreen then
					local target = Vector2.new(screenPos.X, screenPos.Y)
					local delta = target - origin
					local dist = delta.Magnitude
					local mid = (origin + target) * 0.5
					v.lineFrame.Size = UDim2.fromOffset(math.max(dist, 1), 1.5)
					v.lineFrame.Position = UDim2.fromOffset(mid.X, mid.Y)
					v.lineFrame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
					v.lineFrame.BackgroundColor3 = color
					v.lineFrame.BackgroundTransparency = ghosted and 0.55 or 0
					v.lineFrame.Visible = true
				else
					v.lineFrame.Visible = false
				end
			end
		end
	end

	if State.Gun then
		gunFallbackTimer += dt
		local allowFallback = gunFallbackTimer >= GUN_FALLBACK_INTERVAL
		if allowFallback then
			gunFallbackTimer = 0
		end
		local gunInst, gunPart = findDroppedGunPart(allowFallback)
		if gunInst and gunPart then
			ensureGunVisuals(gunInst, gunPart)
		else
			clearGunVisuals()
		end
	else
		gunFallbackTimer = 0
		clearGunVisuals()
	end

	if State.Coin and State.CoinMaxCount > 0 and myPos then
		ensureCoinPool()
		coinSortTimer += dt
		if coinSortTimer >= COIN_SORT_INTERVAL then
			coinSortTimer = 0
			table.clear(CoinCandidates)
			local maxDistSq = State.CoinRange * State.CoinRange

			for inst, part in pairs(CoinParts) do
				if not inst.Parent or not part or not part.Parent then
					CoinParts[inst] = nil
				else
					local d = part.Position - myPos
					local distSq = d.X * d.X + d.Y * d.Y + d.Z * d.Z
					if distSq <= maxDistSq then
						table.insert(CoinCandidates, { inst = inst, distSq = distSq })
					end
				end
			end

			table.sort(CoinCandidates, function(a, b)
				return a.distSq < b.distSq
			end)
			local candidates = CoinCandidates

			local limit = math.min(State.CoinMaxCount, #CoinPool)
			for i, hl in ipairs(CoinPool) do
				local entry = (i <= limit) and candidates[i] or nil
				if entry then
					hl.Adornee = entry.inst
					hl.Enabled = true
				else
					hl.Adornee = nil
					hl.Enabled = false
				end
			end
		end
	else
		for _, hl in ipairs(CoinPool) do
			hl.Enabled = false
			hl.Adornee = nil
		end
	end
end))
