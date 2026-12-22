local l__LocalPlayer__1 = game.Players.LocalPlayer;
local l__UI__2 = l__LocalPlayer__1:WaitForChild("PlayerGui"):WaitForChild("UI");
local l__Assets__3 = game.ReplicatedStorage.Assets;
local l__Maps__4 = l__Assets__3.Maps;
local l__Signals__5 = l__Assets__3.Signals;
local l__Event__6 = l__Signals__5.Event;
local l__Game__7 = workspace.Game;
local l__Stats__8 = l__Game__7.Stats;
local l__PremiumEntrance__9 = workspace.PremiumEntrance;
local u1 = {
	currentVote = nil, 
	services = {}
};
local u2 = l__LocalPlayer__1.Character or l__LocalPlayer__1.CharacterAdded:wait();
local u3 = l__Signals__5.FEvent;
l__Event__6.OnClientEvent:connect(function(p1)
	if p1.reason == "startVoting" then
		table.insert(u1.services, game:GetService("RunService").RenderStepped:connect(function()
			local v10 = workspace:FindPartOnRay(Ray.new(u2.PrimaryPart.CFrame.p, Vector3.new(0, -1000, 0)), u2, false, false);
			if v10 and v10.Name:match("VotingPad") then
				local v11 = nil;
				v11 = tonumber(v10.Name:match("%d+"));
				if u1.currentVote == nil then
					u1.currentVote = v11;
					l__Event__6:FireServer({
						reason = "voteOnMap", 
						itemNum = v11
					});
					return;
				end;
				if u1.currentVote ~= v11 then
					u1.currentVote = v11;
					l__Event__6:FireServer({
						reason = "voteOnMap", 
						itemNum = v11
					});
					return;
				end;
			elseif u1.currentVote ~= nil then
				u1.currentVote = nil;
				l__Event__6:FireServer({
					reason = "removeFromVote"
				});
			end;
		end));
	elseif p1.reason == "endVoting" then
		for v12, v13 in pairs(u1.services) do
			v13:disconnect();
		end;
		u1.services = {};
	end;
	if p1.reason == "UIMessage" then
		l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter[p1.A].Text.Image = "rbxgameasset://Images/" .. p1.B;
		if p1.C == true then
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter[p1.A]:TweenPosition(UDim2.new(-3.5, 0, 0, 0), "Out", "Bounce", 1);
		else
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter[p1.A]:TweenPosition(UDim2.new(-3.5, 0, -10, 0), "Out", "Quad", 1);
		end;
	end;
	if p1.reason == "Fade" then
		if p1.A == true then
			l__LocalPlayer__1.PlayerGui.UI.Fade.BackgroundTransparency = 1;
			l__LocalPlayer__1.PlayerGui.UI.Fade.Visible = true;
			for v14 = 1, 100 do
				l__LocalPlayer__1.PlayerGui.UI.Fade.BackgroundTransparency = l__LocalPlayer__1.PlayerGui.UI.Fade.BackgroundTransparency - 0.01;
				wait();
			end;
			l__LocalPlayer__1.PlayerGui.UI.Fade.BackgroundTransparency = 0;
		else
			l__LocalPlayer__1.PlayerGui.UI.Fade.BackgroundTransparency = 0;
			for v15 = 1, 100 do
				l__LocalPlayer__1.PlayerGui.UI.Fade.BackgroundTransparency = l__LocalPlayer__1.PlayerGui.UI.Fade.BackgroundTransparency + 0.01;
				wait();
			end;
			l__LocalPlayer__1.PlayerGui.UI.Fade.BackgroundTransparency = 1;
			l__LocalPlayer__1.PlayerGui.UI.Fade.Visible = false;
		end;
	end;
	if p1.reason == "NewPlayer" then

	end;
	if p1.reason == "CharacterLoad" then
		l__LocalPlayer__1.Character.Humanoid.Health = 0;
	end;
	if p1.reason == "RoundLoading" then
		if p1.A == true then
			local v16 = { "Follow me on Twitter! @1billybob1TV.", "This game is constantly updated! Be ready for updates!", "Enjoy the new update!", "Please report any bugs to 1billybob1.", "Stay indoors during any potential hurricanes...", "TIP: You can sprint by holding LEFT SHIFT. This is handy when running from a tornado!", "Want to betray your friends? Spawn bonus disasters in the shop!", "TIP: Many maps hold secret areas that are super beneficial if you find them!", "Join the official group in the description!" };
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundLoad.Visible = true;
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundLoad.Body.Message.Text = v16[math.random(1, #v16)];
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundLoad.Map.MapImage.Image = p1.B.mapImage;
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundLoad.Map.MapName.Text = p1.B.mapName;
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundLoad.Gamemode.GamemodeImage.Image = p1.C.gamemodeImage;
			local v17 = { "Offer_GravityCoil", "Offer_BloxsterPRL" };
			if math.random(4) == 1 then
				l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundLoad.Offer.Offer.Image = "rbxgameasset://Images/" .. v17[math.random(1, #v17)];
				l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundLoad.Offer.Visible = true;
			end;
		else
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundLoad.Visible = false;
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundLoad.Offer.Visible = false;
		end;
	end;
	if p1.reason == "CountdownClock" then
		if p1.A == true then
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.Clock.Visible = true;
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.Clock.Clock.Text = p1.B;
		else
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.Clock.Visible = false;
		end;
		if p1.C == true then
			game.SoundService.UI_Sound.Boom:Play();
		end;
	end;
	if p1.reason == "PlayMusic" then
		if p1.A == "Intermission" then
			if p1.B == true then
				local v18 = game.SoundService.Music.Intermission:GetChildren()[math.random(1, #game.SoundService.Music.Intermission:GetChildren())]:Play();
			else
				local v19, v20, v21 = pairs(game.SoundService.Music.Intermission:GetChildren());
				while true do
					local v22, v23 = v19(v20, v21);
					if not v22 then
						break;
					end;
					for v24 = 1, 10 do
						v23.Volume = v23.Volume - 0.1;
						wait();
					end;
					v23:Stop();
					v23.Volume = 1;				
				end;
			end;
		end;
		if p1.A == "StormForming" then
			if p1.B == true then
				local v25 = game.SoundService.Music.StormForming:GetChildren()[math.random(1, #game.SoundService.Music.StormForming:GetChildren())]:Play();
			else
				for v26, v27 in pairs(game.SoundService.Music.StormForming:GetChildren()) do
					v27:Stop();
				end;
			end;
		end;
		if p1.A == "Destruction_Normal" then
			if p1.B == true then
				local v28 = game.SoundService.Music.Destruction.Normal:GetChildren()[math.random(1, #game.SoundService.Music.StormForming:GetChildren())]:Play();
			else
				for v29, v30 in pairs(game.SoundService.Music.Destruction.Normal:GetChildren()) do
					v30:Stop();
				end;
			end;
		end;
		if p1.A == "Destruction_Sharknado" then
			if p1.B == true then
				game.SoundService.Music.Destruction.Sharknado:Play();
			else
				game.SoundService.Music.Destruction.Sharknado:Stop();
			end;
		end;
		if p1.A == "Destruction_Toastnado" then
			if p1.B == true then
				game.SoundService.Music.Destruction.Toastnado:Play();
			else
				game.SoundService.Music.Destruction.Toastnado:Stop();
			end;
		end;
		if p1.A == "Destruction_Unstoppable" then
			if p1.B == true then
				game.SoundService.Music.Destruction.Unstoppable:Play();
			else
				game.SoundService.Music.Destruction.Unstoppable:Stop();
			end;
		end;
		if p1.A == "Destruction_Firenado" then
			if p1.B == true then
				game.SoundService.Music.Destruction.Firenado:Play();
			else
				game.SoundService.Music.Destruction.Firenado:Stop();
			end;
		end;
		if p1.A == "Destruction_Deadnado" then
			if p1.B == true then
				game.SoundService.Music.Destruction.Deadnado:Play();
			else
				game.SoundService.Music.Destruction.Deadnado:Stop();
			end;
		end;
		if p1.A == "Bonus_Meteors" then
			if p1.B == true then
				game.SoundService.Music.Destruction.Meteors_Bonus:Play();
			else
				game.SoundService.Music.Destruction.Meteors_Bonus:Stop();
			end;
		end;
		if p1.A == "Bonus_Flood" then
			if p1.B == true then
				game.SoundService.Music.Destruction.Flood_Bonus:Play();
			else
				game.SoundService.Music.Destruction.Flood_Bonus:Stop();
			end;
		end;
		if p1.A == "Bonus_Hurricane" then
			if p1.B == true then
				game.SoundService.Music.Destruction.Hurricane_Bonus:Play();
			else
				game.SoundService.Music.Destruction.Hurricane_Bonus:Stop();
			end;
		end;
		if p1.A == "Bonus_AtomicBomb" then
			if p1.B == true then
				game.SoundService.Music.Destruction.AtomicBomb_Bonus:Play();
			else
				game.SoundService.Music.Destruction.AtomicBomb_Bonus:Stop();
			end;
		end;
		if p1.A == "Bonus_ZombieInvasion" then
			if p1.B == true then
				game.SoundService.Music.Destruction.ZombieInvasion_Bonus:Play();
			else
				game.SoundService.Music.Destruction.ZombieInvasion_Bonus:Stop();
			end;
		end;
	end;
	if p1.reason == "PlaySound" then
		if p1.A == true then
			game.SoundService.UI_Sound[p1.B]:Play();
		else
			game.SoundService.UI_Sound[p1.B]:Stop();
		end;
	end;
	if p1.reason == "StormWarning" then
		if p1.A == true then
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.StormWarning.Visible = true;
			if tonumber(p1.B) then
				l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.StormWarning.Frame.Text.Image = "rbxassetid://" .. p1.B;
			else
				l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.StormWarning.Frame.Text.Image = "rbxgameasset://Images/" .. p1.B;
			end;
		else
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.StormWarning.Visible = false;
		end;
	end;
	if p1.reason == "GameClock" then
		if p1.A == true then
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundClock.Visible = true;
		else
			l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundClock.Visible = false;
		end;
		l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundClock.Frame.Message.Text = p1.B;
		l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundClock.Clock.Text = p1.C;
	end;
	if p1.reason == "RoundResults" then
		local l__RoundResults__31 = l__LocalPlayer__1.PlayerGui.UI.HUD.HUDCenter.RoundResults;
		if p1.A == true then
			local v32 = l__RoundResults__31.Body.Survivors:GetChildren();
			for v33 = 1, #v32 do
				if v32[v33].Name == "SurvivorLabel" then
					v32[v33]:Remove();
				end;
			end;
			local l__Template__34 = l__RoundResults__31.Body.Survivors.Template;
			local l__NoSurvivors__34 = l__RoundResults__31.Body.Survivors.NoSurvivors;
			local v35 = 0;
			local hasSurvivors = false;
			l__RoundResults__31.Visible = true;
			for v36, v37 in pairs((game.Players:GetChildren())) do
				if v37:FindFirstChild("survived") and v37.survived.Value == true then
					hasSurvivors = true;
					if v37.Name == l__LocalPlayer__1.Name and math.random(4) == 1 then
						l__RoundResults__31.Offer.Visible = true;
					end;
					local v38 = l__Template__34:Clone();
					v38.Parent = l__Template__34.Parent;
					v38.Name = "SurvivorLabel";
					v38.SurvivorName.Text = v37.Name;
					v38.Coins.Text = "+100 Coins";
					v38.Position = UDim2.new(0, 0, v35, 0);
					v35 = v35 + 0.05;
					v38.Visible = true;
					u3 = game.Workspace.Game.Signals.FEvent;
					if u3:InvokeServer("PlayerPremiumCheck", v37) == true then
						v38.Coins.Text = "+200 Coins";
						v38.Premium.Visible = true;
					end;
				end;
			end;
			if hasSurvivors then
				l__NoSurvivors__34.Visible = false;
			else
				l__NoSurvivors__34.Visible = true;
			end;
		else
			l__RoundResults__31.Visible = false;
			l__RoundResults__31.Offer.Visible = false;
		end;
	end;
	if p1.reason == "BonusWarning" then
		l__LocalPlayer__1.PlayerGui.UI.HUD.HUDLeft.BonusWarning.Visible = true;
		l__LocalPlayer__1.PlayerGui.UI.HUD.HUDLeft.BonusWarning:TweenPosition(UDim2.new(0, 0, 2, 0), "Out", "Quad", 3);
		game.SoundService.UI_Sound.Boom:Play();
		wait(5);
		l__LocalPlayer__1.PlayerGui.UI.HUD.HUDLeft.BonusWarning:TweenPosition(UDim2.new(-5, 0, 2, 0), "Out", "Quad", 3);
		wait(4);
		l__LocalPlayer__1.PlayerGui.UI.HUD.HUDLeft.BonusWarning.Visible = true;
	end;
	if p1.reason == "Reset" then
		l__Event__6:FireServer("ResetCharacter");
	end;
end);
object = game.Workspace.PremiumEntrance;
if l__Game__7.Signals.FEvent:InvokeServer("PremiumCheck") then
	object.CanCollide = false;
end;
