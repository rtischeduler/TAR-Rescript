local remoteEvent = game.Workspace.Game.Signals.Event
local voteEvent = game.ReplicatedStorage.Assets.Signals.Event
local Players = game:GetService("Players")
local intermissionMusic = game.SoundService.Music.Intermission:GetChildren()
local mapsFolder = game.ReplicatedStorage.Assets.Maps
local gamemodesFolder = game.ReplicatedStorage.Assets.Gamemodes
local votingPads = workspace.Game.Specials.VotingPads
local mapVoteBoard = workspace.Game.Specials.MapVoteBoard.UI.Frame
local inSession = workspace.Game.Signals.InSession


local clockActive = game.ReplicatedStorage:FindFirstChild("ClockActive")
if not clockActive then
	clockActive = Instance.new("BoolValue")
	clockActive.Name = "ClockActive"
	clockActive.Value = false
	clockActive.Parent = game.ReplicatedStorage
end

local roundClockActive = game.ReplicatedStorage:FindFirstChild("RoundClockActive")
if not roundClockActive then
	roundClockActive = Instance.new("BoolValue")
	roundClockActive.Name = "RoundClockActive"
	roundClockActive.Value = false
	roundClockActive.Parent = game.ReplicatedStorage
end

local spawnPositions = {
	Vector3.new(44, 64.9, -99),
	Vector3.new(-261, 64.9, -99),
	Vector3.new(-148, 64.9, 167),
	Vector3.new(-148, 64.9, -189),
}

local tornadoesFolder = game.ReplicatedStorage.Assets.Tornadoes
local normalTornadoesFolder = tornadoesFolder:FindFirstChild("Normal")



local gamemodeTexts = {
	["Normal"] = "There's an (EF0-5) tornado! Get to shelter!",
	["Double Trouble"] = "There are two tornadoes! An (EF0-5) and an (EF0-5)!",
	["Triple Threat"] = "There are THREE tornadoes! An (EF0-5), an (EF0-5), and an (EF0-5)!",
	["Unstoppable"] = "This...This is the biggest tornado ever on record!",
	["Toastnado"] = "Toast.",
	["Sharknado"] = "Sharknado is here! Get to shelter!",
	["Deadnado"] = "There's a tornado shooting out zombies! Run!",
	["Firenado"] = "This tornado is on fire! Watch out!",
	["4Nado"] = "There are FOUR tornadoes! An (EF0-5), an (EF0-5), an (EF0-5) and an (EF0-5)!",
	["Low Gravity"] = "There's an (EF0-5) tornado! Get to shelter!",
}


local function generateRoundText(gamemodeName, efNames)
	local template = gamemodeTexts[gamemodeName] or "Survive the Tornado!"
	local efIndex = 1
	
	local result = string.gsub(template, "%(EF0%-5%)", function()
		local name = efNames and efNames[efIndex] or "EF?"
		efIndex = efIndex + 1
		return name
	end)
	return result
end


local function getRandomNormalTornadoes(count)
	local available = {}
	if normalTornadoesFolder then
		for _, tornado in ipairs(normalTornadoesFolder:GetChildren()) do
			if tornado:IsA("Model") then
				table.insert(available, tornado)
			end
		end
	end

	local selected = {}
	for _ = 1, count do
		if #available == 0 then break end
		local j = math.random(1, #available)
		table.insert(selected, available[j])
		table.remove(available, j)
	end
	return selected
end



local function spawnTornadoes(gamemodeName)
	local spawned = {}
	local efNames = {}

	if gamemodeName == "Double Trouble" then
		local tornadoes = getRandomNormalTornadoes(2)
		for i, tornado in ipairs(tornadoes) do
			table.insert(efNames, tornado.Name)
			local clone = tornado:Clone()
			clone.Name = "Tornado" .. i
			clone.Parent = workspace
			table.insert(spawned, clone)
		end
	elseif gamemodeName == "Triple Threat" then
		local tornadoes = getRandomNormalTornadoes(3)
		for i, tornado in ipairs(tornadoes) do
			table.insert(efNames, tornado.Name)
			local clone = tornado:Clone()
			clone.Name = "Tornado" .. i
			clone.Parent = workspace
			table.insert(spawned, clone)
		end
	elseif gamemodeName == "4Nado" then
		local tornadoes = getRandomNormalTornadoes(4)
		for i, tornado in ipairs(tornadoes) do
			table.insert(efNames, tornado.Name)
			local clone = tornado:Clone()
			clone.Name = "Tornado" .. i
			clone.Parent = workspace
			table.insert(spawned, clone)
		end
	else
		
		local specialTornado = tornadoesFolder:FindFirstChild(gamemodeName)
		if specialTornado and specialTornado:IsA("Model") then
			table.insert(efNames, gamemodeName)
			local clone = specialTornado:Clone()
			clone.Name = "Tornado1"
			clone.Parent = workspace
			table.insert(spawned, clone)
		else
			
			local tornadoes = getRandomNormalTornadoes(1)
			for i, tornado in ipairs(tornadoes) do
				table.insert(efNames, tornado.Name)
				local clone = tornado:Clone()
				clone.Name = "Tornado" .. i
				clone.Parent = workspace
				table.insert(spawned, clone)
			end
		end
	end

	return {tornadoes = spawned, efNames = efNames}
end




local function stopAllDestructionMusic()
	local destructionFolder = game.SoundService.Music.Destruction
	if not destructionFolder then return end

	
	for _, child in ipairs(destructionFolder:GetChildren()) do
		if child:IsA("Sound") then
			child:Stop()
		end
	end

	
	local normalFolder = destructionFolder:FindFirstChild("Normal")
	if normalFolder then
		for _, child in ipairs(normalFolder:GetChildren()) do
			if child:IsA("Sound") then
				child:Stop()
			end
		end
	end
end

local function playGamemodeMusic(gamemodeName)
	local normalGamemodes = {
		["Normal"] = true,
		["Double Trouble"] = true,
		["Low Gravity"] = true,
		["Triple Threat"] = true,
		["4Nado"] = true,
	}
	local destructionFolder = game.SoundService.Music.Destruction

	
	stopAllDestructionMusic()

	local track = nil

	if normalGamemodes[gamemodeName] then
		
		local normalMusic = destructionFolder:FindFirstChild("Normal")
		if normalMusic then
			local songs = normalMusic:GetChildren()
			if #songs > 0 then
				track = songs[math.random(1, #songs)]
			end
		end
	else
		
		track = destructionFolder:FindFirstChild(gamemodeName)
	end

	if track and track:IsA("Sound") then
		track.Looped = true
		track:Play()
	end
	return track
end


local playerVotes = {} 