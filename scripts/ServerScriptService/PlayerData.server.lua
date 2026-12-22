local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local GamePassService = game:GetService("GamePassService")

local playerDataStore = DataStoreService:GetDataStore("PlayerData_v2")

local PREMIUM_GAMEPASS_ID = 1840007978
local DOUBLE_VOTE_GAMEPASS_ID = 1841474099
local SECOND_SLOT_GAMEPASS_ID = 980631670

local GAME_EVENT = game.Workspace.Game.Signals.Event
local GAME_FEVENT = game.Workspace.Game.Signals.FEvent
local SERVER_EVENT = game.Workspace.Server:FindFirstChild("Event") 


local AUTO_SAVE_INTERVAL = 120
local lastSaveTime = {}
local dailyBonusCooldowns = {}




local function getDefaultData()
	return {
		Coins = 0,
		Survivals = 0,
		LastDailyBonus = 0,
		Effects = {},       
		Accessories = {},   
		Upgrades = {},      
		Equipped_Effect = "",
		Equipped_Accessory = "",
		Equipped_Accessory2 = "",
		Equipped_Accessory3 = "",
		Equipped_Accessory4 = "",
		Equipped_Accessory5 = "",
		Equipped_Upgrade = "",
		Equipped_Upgrade2 = "",
		HasSecondSlot = false,
	}
end




local function loadPlayerData(userId)
	local success, data = pcall(function()
		return playerDataStore:GetAsync("Player_" .. userId)
	end)
	if success and data then
		
		local default = getDefaultData()
		for key, value in pairs(default) do
			if data[key] == nil then
				data[key] = value
			end
		end
		
		if data.Survivals == 0 and data.Wins and data.Wins > 0 then
			data.Survivals = data.Wins
		end
		return data
	end
	return getDefaultData()
end




local function savePlayerData(player)
	if not player or not player.Parent then return end

	local leaderstats = player:FindFirstChild("leaderstats")
	local inventory = player:FindFirstChild("Inventory")
	if not leaderstats or not inventory then return end

	local data = {
		Coins = (leaderstats:FindFirstChild("Coins") and leaderstats.Coins.Value) or 0,
		Survivals = (leaderstats:FindFirstChild("Survivals") and leaderstats.Survivals.Value) or 0,
		LastDailyBonus = dailyBonusCooldowns[player.UserId] or 0,
		Effects = {},
		Accessories = {},
		Upgrades = {},
		Equipped_Effect = (inventory:FindFirstChild("Equipped_Effect") and inventory.Equipped_Effect.Value) or "",
		Equipped_Accessory = (inventory:FindFirstChild("Equipped_Accessory") and inventory.Equipped_Accessory.Value) or "",
		Equipped_Accessory2 = (inventory:FindFirstChild("Equipped_Accessory2") and inventory.Equipped_Accessory2.Value) or "",
		Equipped_Accessory3 = (inventory:FindFirstChild("Equipped_Accessory3") and inventory.Equipped_Accessory3.Value) or "",
		Equipped_Accessory4 = (inventory:FindFirstChild("Equipped_Accessory4") and inventory.Equipped_Accessory4.Value) or "",
		Equipped_Accessory5 = (inventory:FindFirstChild("Equipped_Accessory5") and inventory.Equipped_Accessory5.Value) or "",
		Equipped_Upgrade = (inventory:FindFirstChild("Equipped_Upgrade") and inventory.Equipped_Upgrade.Value) or "",
		Equipped_Upgrade2 = (inventory:FindFirstChild("Equipped_Upgrade2") and inventory.Equipped_Upgrade2.Value) or "",
		HasSecondSlot = (inventory:FindFirstChild("HasSecondSlot") and inventory.HasSecondSlot.Value) or false,
	}

	
	local effectsFolder = inventory:FindFirstChild("Effects")
	if effectsFolder then
		for _, item in ipairs(effectsFolder:GetChildren()) do
			if item:IsA("ValueBase") then
				table.insert(data.Effects, item.Value)
			end
		end
	end

	local accessoriesFolder = inventory:FindFirstChild("Accessories")
	if accessoriesFolder then
		for _, item in ipairs(accessoriesFolder:GetChildren()) do
			if item:IsA("ValueBase") then
				table.insert(data.Accessories, item.Value)
			end
		end
	end

	local upgradesFolder = inventory:FindFirstChild("Upgrades")
	if upgradesFolder then
		for _, item in ipairs(upgradesFolder:GetChildren()) do
			if item:IsA("ValueBase") then
				table.insert(data.Upgrades, item.Value)
			end
		end
	end

	local success, err = pcall(function()
		playerDataStore:SetAsync("Player_" .. player.UserId, data)
	end)
	if success then
		lastSaveTime[player.UserId] = tick()
	else
		warn("[DataStore] Failed to save data for", player.Name, err)
	end
end




local function createPlayerInstances(player, data)
	
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = data.Coins
	coins.Parent = leaderstats

	local survivals = Instance.new("IntValue")
	survivals.Name = "Survivals"
	survivals.Value = data.Survivals
	survivals.Parent = leaderstats

	
	local inventory = Instance.new("Folder")
	inventory.Name = "Inventory"
	inventory.Parent = player

	
	local effectsFolder = Instance.new("Folder")
	effectsFolder.Name = "Effects"
	effectsFolder.Parent = inventory

	for _, effectId in ipairs(data.Effects) do
		local item = Instance.new("NumberValue")
		item.Name = "2" 
		item.Value = effectId
		item.Parent = effectsFolder
	end

	
	local accessoriesFolder = Instance.new("Folder")
	accessoriesFolder.Name = "Accessories"
	accessoriesFolder.Parent = inventory

	for _, accessoryId in ipairs(data.Accessories) do
		local item = Instance.new("NumberValue")
		item.Name = "1" 
		item.Value = accessoryId
		item.Parent = accessoriesFolder
	end

	
	local upgradesFolder = Instance.new("Folder")
	upgradesFolder.Name = "Upgrades"
	upgradesFolder.Parent = inventory

	for _, upgradeId in ipairs(data.Upgrades) do
		local item = Instance.new("NumberValue")
		item.Name = "3" 
		item.Value = upgradeId
		item.Parent = upgradesFolder
	end

	
	local equippedEffect = Instance.new("StringValue")
	equippedEffect.Name = "Equipped_Effect"
	equippedEffect.Value = data.Equipped_Effect
	equippedEffect.Parent = inventory

	local equippedAccessory = Instance.new("StringValue")
	equippedAccessory.Name = "Equipped_Accessory"
	equippedAccessory.Value = data.Equipped_Accessory
	equippedAccessory.Parent = inventory

	local equippedAccessory2 = Instance.new("StringValue")
	equippedAccessory2.Name = "Equipped_Accessory2"
	equippedAccessory2.Value = data.Equipped_Accessory2
	equippedAccessory2.Parent = inventory

	local equippedAccessory3 = Instance.new("StringValue")
	equippedAccessory3.Name = "Equipped_Accessory3"
	equippedAccessory3.Value = data.Equipped_Accessory3
	equippedAccessory3.Parent = inventory

	local equippedAccessory4 = Instance.new("StringValue")
	equippedAccessory4.Name = "Equipped_Accessory4"
	equippedAccessory4.Value = data.Equipped_Accessory4
	equippedAccessory4.Parent = inventory

	local equippedAccessory5 = Instance.new("StringValue")
	equippedAccessory5.Name = "Equipped_Accessory5"
	equippedAccessory5.Value = data.Equipped_Accessory5
	equippedAccessory5.Parent = inventory

	local equippedUpgrade = Instance.new("StringValue")
	equippedUpgrade.Name = "Equipped_Upgrade"
	equippedUpgrade.Value = data.Equipped_Upgrade
	equippedUpgrade.Parent = inventory

	local equippedUpgrade2 = Instance.new("StringValue")
	equippedUpgrade2.Name = "Equipped_Upgrade2"
	equippedUpgrade2.Value = data.Equipped_Upgrade2
	equippedUpgrade2.Parent = inventory

	local hasSecondSlot = Instance.new("BoolValue")
	hasSecondSlot.Name = "HasSecondSlot"
	hasSecondSlot.Value = data.HasSecondSlot
	hasSecondSlot.Parent = inventory

	
	local survived = Instance.new("BoolValue")
	survived.Name = "survived"
	survived.Value = false
	survived.Parent = player

	
	local isVIP = Instance.new("BoolValue")
	isVIP.Name = "isVIP"
	isVIP.Value = false
	isVIP.Parent = player

	
	local success, hasPremium = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, PREMIUM_GAMEPASS_ID)
	end)
	if success and hasPremium then
		isVIP.Value = true
	end

	
	local hasDoubleVote = Instance.new("BoolValue")
	hasDoubleVote.Name = "hasDoubleVote"
	hasDoubleVote.Value = false
	hasDoubleVote.Parent = player

	
	local dvSuccess, hasDV = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, DOUBLE_VOTE_GAMEPASS_ID)
	end)
	if dvSuccess and hasDV then
		hasDoubleVote.Value = true
	end

	
	local slotSuccess, hasSlot = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, SECOND_SLOT_GAMEPASS_ID)
	end)
	if slotSuccess and hasSlot then
		hasSecondSlot.Value = true
	end

	
	local playerEvents = Instance.new("Folder")
	playerEvents.Name = "PlayerEvents"
	playerEvents.Parent = player

	local clientFolder = Instance.new("Folder")
	clientFolder.Name = "Client"
	clientFolder.Parent = playerEvents

	local inSession = Instance.new("BoolValue")
	inSession.Name = "InSession"
	inSession.Value = false
	inSession.Parent = clientFolder

	
	local function onCharacterAdded(character)
		local inLobby = Instance.new("BoolValue")
		inLobby.Name = "InLobby"
		inLobby.Value = true
		inLobby.Parent = character
	end

	if player.Character then
		onCharacterAdded(player.Character)
	end
	player.CharacterAdded:Connect(onCharacterAdded)
end




local function getItemName(category, itemId)
	local dbFolder = game.ReplicatedStorage.Database:FindFirstChild(category)
	if not dbFolder then return nil end
	for _, item in ipairs(dbFolder:GetChildren()) do
		if item.Value == itemId then
			return item.Name
		end
	end
	return nil
end




local function playerOwnsItem(player, category, itemId)
	local inventory = player:FindFirstChild("Inventory")
	if not inventory then return false end
	local folder = inventory:FindFirstChild(category)
	if not folder then return false end
	for _, item in ipairs(folder:GetChildren()) do
		if item:IsA("ValueBase") and item.Value == itemId then
			return true
		end
	end
	return false
end







GAME_EVENT.OnServerEvent:Connect(function(player, ...)
	local args = {...}
	local action = args[1]

	if action == "ChangeLobbyLight" then
		return
	end

	
	
	
end)




GAME_FEVENT.OnServerInvoke = function(player, action, ...)
	local args = {...}

	if action == "PremiumCheck" then
		local success, hasPass = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, PREMIUM_GAMEPASS_ID)
		end)
		return success and hasPass or false

	elseif action == "PlayerPremiumCheck" then
		
		local targetPlayer = args[1]
		if typeof(targetPlayer) ~= "Instance" or not targetPlayer:IsA("Player") then
			return false
		end
		local success, hasPass = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(targetPlayer.UserId, PREMIUM_GAMEPASS_ID)
		end)
		return success and hasPass or false

	elseif action == "TwoSlotUpgrade" then
		
		local inventory = player:FindFirstChild("Inventory")
		if not inventory then return false end

		local hasSecondSlot = inventory:FindFirstChild("HasSecondSlot")
		if hasSecondSlot and hasSecondSlot.Value then
			return true
		end

		
		local success, hasPass = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, SECOND_SLOT_GAMEPASS_ID)
		end)
		if success and hasPass then
			if hasSecondSlot then
				hasSecondSlot.Value = true
			end
			return true
		end

		return false
	end

	return nil
end




if SERVER_EVENT then
	SERVER_EVENT.OnServerEvent:Connect(function(player, action, ...)
		local args = {...}
		if action == "AddPoints" then
			local amount = args[1]
			if typeof(amount) ~= "number" then return end
			local leaderstats = player:FindFirstChild("leaderstats")
			if not leaderstats then return end
			local coins = leaderstats:FindFirstChild("Coins")
			if coins then
				coins.Value = coins.Value + amount
			end
		elseif action == "ClaimDailyBonus" then
			local now = os.time()
			local lastClaim = dailyBonusCooldowns[player.UserId] or 0
			if now - lastClaim >= 86400 then 
				local leaderstats = player:FindFirstChild("leaderstats")
				if leaderstats then
					local coins = leaderstats:FindFirstChild("Coins")
					local isVIP = player:FindFirstChild("isVIP")
					local rewardAmount = 200
					if isVIP and isVIP.Value then
						rewardAmount = 400
					end
					if coins then
						coins.Value = coins.Value + rewardAmount
					end
					dailyBonusCooldowns[player.UserId] = now
				end
			end
		end
	end)
end




local function onPlayerAdded(player)
	local data = loadPlayerData(player.UserId)
	createPlayerInstances(player, data)
	lastSaveTime[player.UserId] = tick()
	dailyBonusCooldowns[player.UserId] = data.LastDailyBonus or 0

	
	local now = os.time()
	if now - (data.LastDailyBonus or 0) >= 86400 then
		task.delay(5, function()
			if not player.Parent then return end
			local isVIP = player:FindFirstChild("isVIP")
			local vipStatus = isVIP and isVIP.Value or false
			game.ReplicatedStorage.GetClient:FireClient(player, "Reward", vipStatus)
		end)
	end
end




local function onPlayerRemoving(player)
	savePlayerData(player)
	lastSaveTime[player.UserId] = nil
	dailyBonusCooldowns[player.UserId] = nil
end




task.spawn(function()
	while task.wait(AUTO_SAVE_INTERVAL) do
		for _, player in ipairs(Players:GetPlayers()) do
			if lastSaveTime[player.UserId] and tick() - lastSaveTime[player.UserId] >= AUTO_SAVE_INTERVAL then
				savePlayerData(player)
			end
		end
	end
end)




game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		savePlayerData(player)
	end
end)




Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)


for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end





local COIN_PRODUCTS = {
	[92234070] = 500,     
	[92234170] = 2000,    
	[92234237] = 6250,    
	[92234283] = 13000,   
	[92234344] = 27000,   
	[92234377] = 55000,   
}

MarketplaceService.ProcessReceipt = function(receiptInfo)
	local userId = receiptInfo.PlayerId
	local productId = receiptInfo.ProductId

	local player = Players:GetPlayerByUserId(userId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local coins = leaderstats:FindFirstChild("Coins")
	if not coins then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local coinAmount = COIN_PRODUCTS[productId]
	if coinAmount then
		coins.Value = coins.Value + coinAmount
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	return Enum.ProductPurchaseDecision.NotProcessedYet
end
