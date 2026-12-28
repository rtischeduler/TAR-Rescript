local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local ui = player:WaitForChild("PlayerGui"):WaitForChild("UI")
local hud = ui:WaitForChild("HUD")
local center = hud:WaitForChild("HUDCenter")
local signals = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Signals")
local event = signals:WaitForChild("Event")
local gameSignals = workspace:WaitForChild("Game"):WaitForChild("Signals")
local fEvent = gameSignals:WaitForChild("FEvent")

local TIPS = {
	"Please stay indoors during a tornado!",
	"Hold LEFT SHIFT to sprint away from a tornado.",
	"Want to betray your friends? Spawn bonus disasters in the shop!",
	"Many maps hold secret areas that can save you.",
	"This game is constantly updated!",
}

local voteConnection = nil
local currentVote = nil
local bonusToken = 0

local function stopVoting()
	if voteConnection then
		voteConnection:Disconnect()
		voteConnection = nil
	end
	currentVote = nil
end

local function padUnderPlayer()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(root.Position, Vector3.new(0, -20, 0), params)
	if result then
		return tonumber(string.match(result.Instance.Name, "^VotingPad(%d)$"))
	end
	return nil
end

local function startVoting()
	stopVoting()
	local elapsed = 0
	voteConnection = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.15 then
			return
		end
		elapsed = 0
		local pad = padUnderPlayer()
		if pad == currentVote then
			return
		end
		currentVote = pad
		if pad then
			event:FireServer({ reason = "voteOnMap", itemNum = pad })
		else
			event:FireServer({ reason = "removeFromVote" })
		end
	end)
end

local function fade(visible)
	local frame = ui:FindFirstChild("Fade")
	if not frame then
		return
	end
	frame.Visible = true
	frame.BackgroundTransparency = visible and 1 or 0
	local tween = TweenService:Create(frame, TweenInfo.new(1), { BackgroundTransparency = visible and 0 or 1 })
	tween:Play()
	if not visible then
		tween.Completed:Connect(function()
			frame.Visible = false
		end)
	end
end

local function playMusic(name, playing)
	local music = SoundService.Music
	local sounds = {}
	if name == "Intermission" then
		sounds = music.Intermission:GetChildren()
	elseif name == "StormForming" then
		sounds = music.StormForming:GetChildren()
	elseif name == "Destruction_Normal" then
		sounds = music.Destruction.Normal:GetChildren()
	else
		local trackName = string.match(name, "^Destruction_(.+)$")
		if not trackName then
			local bonus = string.match(name, "^Bonus_(.+)$")
			trackName = bonus and (bonus .. "_Bonus")
		end
		local sound = trackName and music.Destruction:FindFirstChild(trackName)
		if sound then
			sounds = { sound }
		end
	end
	for _, sound in sounds do
		sound:Stop()
	end
	if playing and #sounds > 0 then
		sounds[math.random(#sounds)]:Play()
	end
end

local function playUISound(name, playing)
	local sound = SoundService.UI_Sound:FindFirstChild(name)
	if not sound then
		return
	end
	if playing then
		sound:Play()
	else
		sound:Stop()
	end
end

local function roundLoading(data)
	local frame = center:FindFirstChild("RoundLoad")
	if not frame then
		return
	end
	if not data.A then
		if frame.Visible then
			fade(false)
		end
		frame.Visible = false
		frame.Offer.Visible = false
		return
	end
	frame.Visible = true
	frame.Body.Message.Text = TIPS[math.random(#TIPS)]
	frame.Map.MapImage.Image = data.B.mapImage
	frame.Map.MapName.Text = data.B.mapName
	frame.Gamemode.GamemodeImage.Image = data.C.gamemodeImage
	if math.random(4) == 1 then
		local offers = { "Offer_GravityCoil", "Offer_BloxsterPRL" }
		frame.Offer.Offer.Image = "rbxgameasset://Images/" .. offers[math.random(#offers)]
		frame.Offer.Visible = true
	end
end

-- ROBLOXian Weather Service banner. Positions are pixels on a 680px-tall screen.
local banner = nil

-- Upload weather_service_banner.png and paste its ID here ("rbxassetid://123").
-- While this is empty, the same banner is built from frames.
local BANNER_IMAGE = ""
-- Texture already used by this game's "ROBLOX Logo" effect
local LOGO_IMAGE = "rbxassetid://869345461"
local TIMER_HIDDEN = UDim2.fromOffset(153, 49) -- tucked behind the banner
local TIMER_SHOWN = UDim2.fromOffset(153, 78)

local function make(className, parent, x, y, w, h, color)
	local item = Instance.new(className)
	item.Position = UDim2.fromOffset(x, y)
	item.Size = UDim2.fromOffset(w, h)
	item.BorderSizePixel = 0
	if color then
		item.BackgroundColor3 = color
	else
		item.BackgroundTransparency = 1
	end
	item.Parent = parent
	return item
end

local function label(parent, x, y, w, h, textSize, color, background)
	local item = make("TextLabel", parent, x, y, w, h, background)
	item.Font = Enum.Font.SourceSansBold
	item.TextColor3 = color or Color3.new(1, 1, 1)
	item.TextScaled = true
	item.Text = ""
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = textSize
	limit.Parent = item
	return item
end

local function round(item, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = item
end

local function buildBanner()
	local playerGui = player:WaitForChild("PlayerGui")
	local old = playerGui:FindFirstChild("WeatherService")
	if old then
		old:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "WeatherService"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 5
	gui.Enabled = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local root = make("Frame", gui, 0, 0, 640, 108)
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.Position = UDim2.new(0.5, 0, 0, 0)
	local scale = Instance.new("UIScale")
	scale.Parent = root
	local camera = workspace.CurrentCamera
	local function resize()
		local size = camera.ViewportSize
		scale.Scale = math.min(size.Y / 680, size.X / 700)
	end
	resize()
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)

	local blue = Color3.fromRGB(0, 153, 238)
	local light = Color3.fromRGB(50, 166, 236)
	if BANNER_IMAGE ~= "" then
		make("ImageLabel", root, 0, 0, 640, 78).Image = BANNER_IMAGE
	else
		local body = make("Frame", root, 0, 0, 640, 78, blue)
		round(body, 10)
		local header = make("Frame", root, 0, 0, 640, 25, Color3.fromRGB(23, 96, 141))
		label(header, 0, 0, 640, 20, 16, Color3.fromRGB(20, 36, 140)).Text = "ROBLOXian Weather Service"

		local badge = make("Frame", root, 3, 32, 46, 46, Color3.fromRGB(105, 183, 232))
		round(badge, 23)
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(80, 110, 135)
		stroke.Thickness = 2
		stroke.Parent = badge
		label(badge, 3, 17, 40, 10, 10).Text = "WEATHER"
		label(badge, 3, 25, 40, 10, 10).Text = "SERVICE"
		label(root, 237, 40, 384, 16, 14).Text = "WEATHER STATEMENTS:"
	end
	make("ImageLabel", root, 18, 35, 16, 16).Image = LOGO_IMAGE

	local items = { gui = gui, timerShown = false }
	items.weather = label(root, 96, 45, 128, 32, 26, nil, light)
	items.statement = label(root, 237, 55, 384, 22, 19, nil, light)
	items.timer = label(root, 153, 49, 320, 29, 24, nil, Color3.fromRGB(0, 116, 240))
	items.timer.ZIndex = 0 -- draws behind the banner
	round(items.timer, 6)

	gui.Parent = playerGui
	return items
end

local function weatherReport(data)
	banner = banner or buildBanner()
	banner.gui.Enabled = data.A == true
	if not data.A then
		banner.timerShown = false
		banner.timer.Position = TIMER_HIDDEN
		return
	end
	banner.weather.Text = data.weather
	banner.statement.Text = data.statement
	if data.timeLeft then
		banner.timer.Text = "Time left: " .. data.timeLeft .. " seconds"
	end
	local show = data.timeLeft ~= nil
	if show ~= banner.timerShown then
		banner.timerShown = show
		local target = show and TIMER_SHOWN or TIMER_HIDDEN
		TweenService:Create(banner.timer, TweenInfo.new(0.6, Enum.EasingStyle.Quad), { Position = target }):Play()
	end
end

local function roundResults(show)
	local results = center:FindFirstChild("RoundResults")
	if not results then
		return
	end
	if not show then
		results.Visible = false
		results.Offer.Visible = false
		return
	end
	local list = results.Body.Survivors
	for _, child in list:GetChildren() do
		if child.Name == "SurvivorLabel" then
			child:Destroy()
		end
	end
	local offset = 0
	local survivors = {}
	for _, other in Players:GetPlayers() do
		local survived = other:FindFirstChild("survived")
		if survived and survived.Value then
			table.insert(survivors, other)
		end
	end
	list.NoSurvivors.Visible = #survivors == 0
	results.Visible = true
	for _, other in survivors do
		local vip = other:FindFirstChild("isVIP")
		local isVIP = vip ~= nil and vip.Value
		local label = list.Template:Clone()
		label.Name = "SurvivorLabel"
		label.SurvivorName.Text = other.Name
		label.Coins.Text = isVIP and "+200 Coins" or "+100 Coins"
		label.Premium.Visible = isVIP
		label.Position = UDim2.new(0, 0, offset, 0)
		label.Visible = true
		label.Parent = list
		offset += 0.05
		if other == player and math.random(4) == 1 then
			results.Offer.Visible = true
		end
	end
end

local function bonusWarning()
	local frame = hud:FindFirstChild("BonusWarning", true) or ui:FindFirstChild("BonusWarning")
	playUISound("Boom", true)
	if not frame then
		return
	end
	bonusToken += 1
	local token = bonusToken
	frame.Visible = true
	frame:TweenPosition(UDim2.new(0, 0, 2, 0), "Out", "Quad", 1, true)
	task.delay(5, function()
		if token ~= bonusToken or not frame.Parent then
			return
		end
		frame:TweenPosition(UDim2.new(-5, 0, 2, 0), "Out", "Quad", 1, true)
		task.wait(1)
		if token == bonusToken then
			frame.Visible = false
		end
	end)
end

local handlers = {
	startVoting = startVoting,
	endVoting = stopVoting,
	RoundLoading = roundLoading,
	Weather = weatherReport,
	BonusWarning = bonusWarning,
	Fade = function(data)
		fade(data.A)
	end,
	CountdownClock = function(data)
		local isIntermission = data.A == true and data.D == true
		local intermission = center:FindFirstChild("Intermission")
		if intermission then
			intermission.Visible = isIntermission
		end
		local clock = center:FindFirstChild("Clock")
		if clock then
			-- During intermission, drop the "storm is coming" header and move
			-- the timer below the intermission image.
			clock.Frame.Visible = not isIntermission
			clock.Position = UDim2.new(-3.5, 0, isIntermission and 1.1 or 0, 0)
			clock.Visible = data.A == true
			if data.A then
				clock.Clock.Text = data.B
			end
		end
		if data.C then
			playUISound("Boom", true)
		end
	end,
	PlayMusic = function(data)
		playMusic(data.A, data.B)
	end,
	PlaySound = function(data)
		playUISound(data.B, data.A)
	end,
	RoundResults = function(data)
		roundResults(data.A)
	end,
}

event.OnClientEvent:Connect(function(data)
	local handler = type(data) == "table" and handlers[data.reason]
	if handler then
		handler(data)
	end
end)

startVoting()

local entrance = workspace:WaitForChild("PremiumEntrance", 30)
if entrance and fEvent:InvokeServer("PremiumCheck") then
	entrance.CanCollide = false
end
