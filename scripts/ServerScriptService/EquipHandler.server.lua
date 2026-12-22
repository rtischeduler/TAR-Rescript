local GAME_EVENT = game.Workspace.Game.Signals.Event
local GAME_FEVENT = game.Workspace.Game.Signals.FEvent
local Players = game:GetService("Players")




local function equipPlayerAssets(player)
	local character = player.Character
	if not character then return end

	local inventory = player:FindFirstChild("Inventory")
	if not inventory then return end

	local backpack = player:FindFirstChild("Backpack")

	
	local accessoriesFolder = game.ReplicatedStorage:FindFirstChild("Accessories")
	if accessoriesFolder then
		for i = 1, 5 do
			local slotName = i == 1 and "Equipped_Accessory" or ("Equipped_Accessory" .. i)
			local equipped = inventory:FindFirstChild(slotName)
			if equipped and equipped.Value ~= "" then
				local toolName = equipped.Value
				
				local alreadyExists = false
				if backpack then
					for _, item in ipairs(backpack:GetChildren()) do
						if item:IsA("Tool") and item.Name == toolName then
							alreadyExists = true
							break
						end
					end
				end
				if not alreadyExists then
					for _, item in ipairs(character:GetChildren()) do
						if item:IsA("Tool") and item.Name == toolName then
							alreadyExists = true
							break
						end
					end
				end
				if not alreadyExists then
					local toolTemplate = accessoriesFolder:FindFirstChild(toolName)
					if toolTemplate then
						local tool = toolTemplate:Clone()
						tool.Parent = backpack
					end
				end
			end
		end
	end

	
	local effectsFolder = game.ReplicatedStorage:FindFirstChild("Effects")
	if effectsFolder then
		local equippedEffect = inventory:FindFirstChild("Equipped_Effect")
		if equippedEffect and equippedEffect.Value ~= "" then
			local effectName = equippedEffect.Value
			local upperTorso = character:FindFirstChild("UpperTorso")
			if upperTorso then
				
				local alreadyExists = false
				for _, child in ipairs(upperTorso:GetChildren()) do
					if child.Name == effectName then
						alreadyExists = true
						break
					end
				end
				if not alreadyExists then
					local effectTemplate = effectsFolder:FindFirstChild(effectName)
					if effectTemplate then
						local effect = effectTemplate:Clone()
						effect.Parent = upperTorso
					end
				end
			end
		end
	end

	
	local function applyUpgrade(upgradeName)
		if upgradeName == "" then return end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end

		if upgradeName == "Super Jump" then
			humanoid.JumpPower = 80
		elseif upgradeName == "Speed Demon" then
			humanoid.WalkSpeed = 32
		elseif upgradeName == "Thick Skinned" then
			humanoid.MaxHealth = 200
			humanoid.Health = 200
		elseif upgradeName == "Strong Bones" then
			humanoid.MaxHealth = 150
			humanoid.Health = 150
		elseif upgradeName == "Anti-Creature" then
			
			local tag = Instance.new("BoolValue")
			tag.Name = "AntiCreature"
			tag.Value = true
			tag.Parent = character
		end
	end

	local equippedUpgrade = inventory:FindFirstChild("Equipped_Upgrade")
	if equippedUpgrade then
		applyUpgrade(equippedUpgrade.Value)
	end
	local equippedUpgrade2 = inventory:FindFirstChild("Equipped_Upgrade2")
	if equippedUpgrade2 then
		applyUpgrade(equippedUpgrade2.Value)
	end
end




local function unequipPlayerAssets(player)
	local character = player.Character
	if not character then return end

	local inventory = player:FindFirstChild("Inventory")
	if not inventory then return end

	
	local backpack = player:FindFirstChild("Backpack")
	local accessoriesFolder = game.ReplicatedStorage:FindFirstChild("Accessories")
	if accessoriesFolder then
		for i = 1, 5 do
			local slotName = i == 1 and "Equipped_Accessory" or ("Equipped_Accessory" .. i)
			local equipped = inventory:FindFirstChild(slotName)
			if equipped and equipped.Value ~= "" then
				local toolName = equipped.Value
				
				if backpack then
					for _, item in ipairs(backpack:GetChildren()) do
						if item:IsA("Tool") and item.Name == toolName then
							item.Parent = nil
							break
						end
					end
				end
				
				for _, item in ipairs(character:GetChildren()) do
					if item:IsA("Tool") and item.Name == toolName then
						item.Parent = nil
						break
					end
				end
			end
		end
	end

	
	local upperTorso = character:FindFirstChild("UpperTorso")
	if upperTorso then
		local effectsFolder = game.ReplicatedStorage:FindFirstChild("Effects")
		if effectsFolder then
			for _, effect in ipairs(upperTorso:GetChildren()) do
				if effectsFolder:FindFirstChild(effect.Name) then
					effect.Parent = nil
				end
			end
		end
	end

	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 16
		humanoid.JumpPower = 50
		humanoid.MaxHealth = 100
		humanoid.Health = math.min(humanoid.Health, 100)
	end

	
	local antiCreature = character:FindFirstChild("AntiCreature")
	if antiCreature then
		antiCreature.Parent = nil
	end
end




GAME_EVENT.OnServerEvent:Connect(function(player, ...)
	local args = {...}
	local action = args[1]

	if action == "EquipAndTeleport" then
		
		if player.Character then
			local inLobby = player.Character:FindFirstChild("InLobby")
			if inLobby and inLobby:IsA("ValueBase") then
				inLobby.Value = false
			end
		end

	elseif action == "LoadPerk" then
		
		local perkName = args[2]
		if typeof(perkName) ~= "string" then return end

		local inventory = player:FindFirstChild("Inventory")
		if not inventory then return end

		local upgradesFolder = inventory:FindFirstChild("Upgrades")
		if not upgradesFolder then return end

		
		local dbFolder = game.ReplicatedStorage.Database:FindFirstChild("Upgrades")
		if dbFolder then
			local dbItem = dbFolder:FindFirstChild(perkName)
			if dbItem then
				local owned = false
				for _, item in ipairs(upgradesFolder:GetChildren()) do
					if item:IsA("ValueBase") and item.Value == dbItem.Value then
						owned = true
						break
					end
				end
				if not owned then return end
			end
		end

		
		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				if perkName == "Super Jump" then
					humanoid.JumpPower = 80
				elseif perkName == "Speed Demon" then
					humanoid.WalkSpeed = 32
				elseif perkName == "Thick Skinned" then
					humanoid.MaxHealth = 200
					humanoid.Health = 200
				elseif perkName == "Strong Bones" then
					humanoid.MaxHealth = 150
					humanoid.Health = 150
				elseif perkName == "Anti-Creature" then
					local tag = character:FindFirstChild("AntiCreature")
					if not tag then
						tag = Instance.new("BoolValue")
						tag.Name = "AntiCreature"
						tag.Value = true
						tag.Parent = character
					end
				end
			end
		end

	elseif action == "ExitLobby" then
		if player.Character then
			local inLobby = player.Character:FindFirstChild("InLobby")
			if inLobby and inLobby:IsA("ValueBase") then
				inLobby.Value = false
			end
		end

	elseif action == "BuyItem" then
		
		local category = args[2]
		local tierId = args[3]
		local itemId = args[4]
		local cost = args[5]

		if typeof(category) ~= "string" or typeof(itemId) ~= "number" or typeof(cost) ~= "number" then
			return
		end

		local leaderstats = player:FindFirstChild("leaderstats")
		local inventory = player:FindFirstChild("Inventory")
		if not leaderstats or not inventory then return end

		local coins = leaderstats:FindFirstChild("Coins")
		if not coins then return end

		
		local BONUS_IDS = {
			[101] = "Flood",
			[102] = "Hurricane",
			[103] = "Meteors",
			[104] = "Zombie Invasion",
			[105] = "Atomic Bomb",
		}
		local bonusName = BONUS_IDS[itemId]
		if bonusName then
			if coins.Value + cost < 0 then return end

			if bonusName == "Zombie Invasion" then
				local isVIP = player:FindFirstChild("isVIP")
				local hasPremium = isVIP and isVIP.Value
				if not hasPremium then
					local MarketplaceService = game:GetService("MarketplaceService")
					local success, ownsPass = pcall(function()
						return MarketplaceService:UserOwnsGamePassAsync(player.UserId, 1840007978)
					end)
					hasPremium = success and ownsPass
				end
				if not hasPremium then return end
			end

			coins.Value = coins.Value + cost

			local queued = player:FindFirstChild("QueuedBonus")
			if not queued then
				queued = Instance.new("StringValue")
				queued.Name = "QueuedBonus"
				queued.Parent = player
			end
			queued.Value = bonusName
			return
		end

		if coins.Value + cost < 0 then return end

		
		local alreadyOwned = false
		local folder = inventory:FindFirstChild(category)
		if folder then
			for _, item in ipairs(folder:GetChildren()) do
				if item:IsA("ValueBase") and item.Value == itemId then
					alreadyOwned = true
					break
				end
			end
		end

		if alreadyOwned then return end

		
		coins.Value = coins.Value + cost

		
		if folder then
			local item = Instance.new("NumberValue")
			if category == "Effects" then
				item.Name = "2"
			elseif category == "Accessories" then
				item.Name = "1"
			elseif category == "Upgrades" then
				item.Name = "3"
			else
				item.Name = "0"
			end
			item.Value = itemId
			item.Parent = folder
		end

		
		


	elseif action == "EquipAsset" then
		local assetType = args[2]
		local assetName = args[3]

		if typeof(assetType) ~= "string" or typeof(assetName) ~= "string" then return end

		local inventory = player:FindFirstChild("Inventory")
		if not inventory then return end

		if assetType == "Effect" then
			local equipped = inventory:FindFirstChild("Equipped_Effect")
			if equipped then
				equipped.Value = assetName
			end
		elseif assetType == "Accessory" then
			local equipped = inventory:FindFirstChild("Equipped_Accessory")
			if equipped then
				equipped.Value = assetName
			end
		elseif assetType == "Upgrade" then
			local equipped = inventory:FindFirstChild("Equipped_Upgrade")
			if equipped then
				equipped.Value = assetName
			end
		end

	elseif action == "EquipAssetSlot" then
		
		
		local slotName = args[2]
		local assetName = args[3]

		if typeof(slotName) ~= "string" or typeof(assetName) ~= "string" then return end

		local inventory = player:FindFirstChild("Inventory")
		if not inventory then return end

		local validSlots = {
			Equipped_Accessory = true,
			Equipped_Accessory2 = true,
			Equipped_Accessory3 = true,
			Equipped_Accessory4 = true,
			Equipped_Accessory5 = true,
			Equipped_Effect = true,
			Equipped_Upgrade = true,
			Equipped_Upgrade2 = true,
		}

		if validSlots[slotName] then
			local sv = inventory:FindFirstChild(slotName)
			if sv then
				sv.Value = assetName
			end
		end

	elseif action == "UnEquipAsset" then
		local slotType = args[2]

		if typeof(slotType) ~= "string" then return end

		local inventory = player:FindFirstChild("Inventory")
		if not inventory then return end

		if slotType == "Effect" then
			local equipped = inventory:FindFirstChild("Equipped_Effect")
			if equipped then equipped.Value = "" end
		elseif slotType == "Accessory" then
			local equipped = inventory:FindFirstChild("Equipped_Accessory")
			if equipped then equipped.Value = "" end
		elseif slotType == "Accessory2" then
			local equipped = inventory:FindFirstChild("Equipped_Accessory2")
			if equipped then equipped.Value = "" end
		elseif slotType == "Accessory3" then
			local equipped = inventory:FindFirstChild("Equipped_Accessory3")
			if equipped then equipped.Value = "" end
		elseif slotType == "Accessory4" then
			local equipped = inventory:FindFirstChild("Equipped_Accessory4")
			if equipped then equipped.Value = "" end
		elseif slotType == "Accessory5" then
			local equipped = inventory:FindFirstChild("Equipped_Accessory5")
			if equipped then equipped.Value = "" end
		elseif slotType == "Upgrade" then
			local equipped = inventory:FindFirstChild("Equipped_Upgrade")
			if equipped then equipped.Value = "" end
		elseif slotType == "Upgrade2" then
			local equipped = inventory:FindFirstChild("Equipped_Upgrade2")
			if equipped then equipped.Value = "" end
		end

	elseif action == "AddPoints" then
		local amount = args[2]
		if typeof(amount) ~= "number" then return end

		local leaderstats = player:FindFirstChild("leaderstats")
		if not leaderstats then return end

		local coins = leaderstats:FindFirstChild("Coins")
		if coins then
			coins.Value = coins.Value + amount
		end

	elseif action == "ResetCharacter" then
		if player.Character then
			local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.Health = 0
			end
		end

	elseif action == "ChangeLobbyLight" then
		return
	end
end)




local function setupCharacterTracking(player, character)
	
	local inLobby = character:FindFirstChild("InLobby")
	if not inLobby then
		inLobby = character:WaitForChild("InLobby", 5)
	end
	if not inLobby then return end

	
	if inLobby.Value == false then
		equipPlayerAssets(player)
	end

	
	inLobby.Changed:Connect(function(newValue)
		if newValue == false then
			equipPlayerAssets(player)
		else
			unequipPlayerAssets(player)
		end
	end)
end

local function trackPlayer(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(0.5) 
		setupCharacterTracking(player, character)
	end)

	
	if player.Character then
		task.spawn(setupCharacterTracking, player, player.Character)
	end
end

Players.PlayerAdded:Connect(trackPlayer)
for _, player in Players:GetPlayers() do
	task.spawn(trackPlayer, player)
end