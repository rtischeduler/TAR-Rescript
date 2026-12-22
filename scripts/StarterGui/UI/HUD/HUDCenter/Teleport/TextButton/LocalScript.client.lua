local button = script.Parent
local player = game.Players.LocalPlayer
local serverEvent = game.Workspace.Game.Signals.Event

button.MouseButton1Click:Connect(function()
	local v1 = math.random(4)

	
	serverEvent:FireServer("EquipAndTeleport")

	
	if v1 == 1 then
		player.Character:MoveTo(Vector3.new(44, 64.9, -99))
	elseif v1 == 2 then
		player.Character:MoveTo(Vector3.new(-261, 64.9, -99))
	elseif v1 == 3 then
		player.Character:MoveTo(Vector3.new(-148, 64.9, 167))
	elseif v1 == 4 then
		player.Character:MoveTo(Vector3.new(-148, 64.9, -189))
	end

	player.PlayerGui.UI.HUD.HUDCenter.Teleport.Visible = false
end)
