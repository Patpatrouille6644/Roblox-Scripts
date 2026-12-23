# Roblox-Scripts
this is my script:

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local AdminRemotes = ReplicatedStorage:WaitForChild("AdminRemotes")

local FlyEvent = AdminRemotes:WaitForChild("FlyEvent")
local UnflyEvent = AdminRemotes:WaitForChild("UnflyEvent")
local NotifyEvent = AdminRemotes:WaitForChild("NotifyEvent")
local AdminMessage = AdminRemotes:WaitForChild("AdminMessage")
local NotificationEvent = game.ReplicatedStorage:WaitForChild("NotificationEvent")

local GameModule = ServerScriptService:WaitForChild("GameModule")
local ItemFolder = ServerStorage:WaitForChild("ItemFolder")

-- list of admins
local AdminIDs = {
	5176984855,
	5799239983,
	9876543210
}

-- check if player is admin
local function IsAdminID(userId)
	for _, id in ipairs(AdminIDs) do
		if userId == id then
			return true
		end
	end

	return false
end

-- get user id from name
local function GetUserId(name)
	local success, result = pcall(function()
		return Players:GetUserIdFromNameAsync(name)
	end)

	if success then
		return result
	end

	return nil
end

-- convert duration to seconds
local function ConvertDuration(value)
	local amount, unit = value:match("^(%d+)(%a+)$")
	amount = tonumber(amount)

	if not amount then return nil end

	local units = {
		m = 60,
		h = 3600,
		d = 86400,
		mo = 2592000
	}

	if not units[unit] or amount <= 0 then
		return nil
	end

	return amount * units[unit]
end

-- function executed when a player joins the game
local function SetupPlayer(player)

	-- detects messages sent by a player and converts them to lowercase
	player.Chatted:Connect(function(message)
		local msg = message:lower()

		-- check if the player is an admin; if not, send them a warning
		if not IsAdminID(player.UserId) then
			NotificationEvent:FireClient(
				player,
				"Warning",
				"Tu n'a pas le droit"
			)
			return
		end

		-- enable flight
		if msg == "/fly me" then
			FlyEvent:FireClient(player)

			-- disable flight
		elseif msg == "/unfly me" then
			UnflyEvent:FireClient(player)
			
			-- enable flight
		elseif msg:sub(1, 5) == "/fly " then
			local targetName = message:sub(6)
			
			for _, target in ipairs(Players:GetPlayers()) do
				if target.Name:lower() == targetName:lower() then
					FlyEvent:FireClient(target)
					break
				end
			end
			
			-- disable flight
		elseif msg:sub(1, 7) == "/unfly " then
			local targetName = message:sub(8)

			for _, target in ipairs(Players:GetPlayers()) do
				if target.Name:lower() == targetName:lower() then
					UnflyEvent:FireClient(target)
					break
				end
			end

			-- sending out announcements
		elseif msg:sub(1, 8) == "/notify " then
			local announcementText = message:sub(9)

			if announcementText ~= "" then
				NotifyEvent:FireAllClients(announcementText, player.Name)
			end

			-- kill a player
		elseif msg:sub(1, 6) == "/kill " then
			local targetName = message:sub(7)

			for _, target in ipairs(Players:GetPlayers()) do
				if target.Name:lower() == targetName:lower() then

					local humanoid = target.Character
						and target.Character:FindFirstChildOfClass("Humanoid")

					if humanoid then
						humanoid:TakeDamage(100)
					end

					break
				end
			end
			
			-- start event
		elseif msg:sub(1, 9) == "/start_e " then
			local targetEvent = message:sub(10)

			for _, target in ipairs(GameModule:GetDescendants()) do
				if target:IsA("ModuleScript") and target.Name:lower() == targetEvent:lower() then
					
					local Event = require(target)
					NotificationEvent:FireClient(
						player,
						target.Name .. " Started",
						"Event started by " .. player.Name .. ""
					)
					Event.Start()

					break
				end
			end
			
			-- stop event
		elseif msg:sub(1, 8) == "/stop_e " then
			local targetEvent = message:sub(9)

			for _, target in ipairs(GameModule:GetDescendants()) do
				if target:IsA("ModuleScript") and target.Name:lower() == targetEvent:lower() then

					local Event = require(target)
					NotificationEvent:FireClient(
						player,
						target.Name .. " Stopped",
						"Event Stopped by " .. player.Name .. ""
					)

					Event.End()

					break
				end
			end
			
			-- make an object or element contained in a folder appear
		elseif msg:sub(1, 7) == "/spawn " then
			local targetItem = message:sub(8)

			for _, target in ipairs(ItemFolder:GetDescendants()) do
				if target.Name:lower() == targetItem:lower() then

					local clone = target:Clone()
					clone.Parent = workspace.Props

					clone:PivotTo(player.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5))

					break
				end
			end
			
			-- displays the list of administrator commands
		elseif msg == "/help" then
			AdminMessage:FireClient(player, "🇬🇧 English : You can use: « /fly username» to fly, « /unfly username» to stop flying, « /kill username » to kill a player, « /notify message » to send a message to all players, « /freeze username » to freeze a player, « /unfreeze username » to unfreeze a player, « /kick username reason » to kick a player, « /ban username reason » to permanently ban a player, « /tempban username duration reason » to temporarily ban a player, « /unban username » to unban a player, and « /help » to display the list of admin commands. 🇫🇷 Français : Vous pouvez utiliser : « /fly » pour voler, « /unfly » pour arrêter de voler, « /kill username » pour éliminer un joueur, « /notify message » pour envoyer un message à tous les joueurs, « /freeze username » pour immobiliser un joueur, « /unfreeze username » pour libérer un joueur, « /kick username reason » pour expulser un joueur, « /ban username reason » pour bannir définitivement un joueur, « /tempban username duration reason » pour bannir temporairement un joueur, « /unban username » pour débannir un joueur et « /help » pour afficher la liste des commandes d'administration.")
				
			-- immobilizes a player
		elseif msg:sub(1, 8) == "/freeze " then
			local targetName = message:sub(9)
			
			for _, target in ipairs(Players:GetPlayers()) do
				if target.Name:lower() == targetName:lower() then
					local root = target.Character.HumanoidRootPart
					local HL = target.Character:WaitForChild("Highlight")
					if root then
						root.Anchored = true
						HL.FillColor = Color3.new(0, 0.666667, 1)
						HL.FillTransparency = 0.5
					end
				end
			end
			
			-- frees the player
		elseif msg:sub(1, 10) == "/unfreeze " then
			local targetName = message:sub(11)

			for _, target in ipairs(Players:GetPlayers()) do
				if target.Name:lower() == targetName:lower() then
					local root = target.Character.HumanoidRootPart
					local HL = target.Character:WaitForChild("Highlight")
					if root then
						root.Anchored = false
						HL.FillColor = Color3.new(1, 1, 1)
						HL.FillTransparency = 1
					end
				end
			end
			
			-- activate invincible mode
		elseif msg == "/god me" then
			local character = player.Character
			if not character then return end

			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if not humanoid then return end

			if not character:FindFirstChildOfClass("ForceField") then
				local forceField = Instance.new("ForceField")
				forceField.Parent = character
			end

			humanoid.MaxHealth = math.huge
			humanoid.Health = math.huge

			-- disable invincible mode
		elseif msg == "/ungod me" then
			local character = player.Character
			if not character then return end

			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local forceField = character:FindFirstChildOfClass("ForceField")

			if forceField then
				forceField:Destroy()
			end

			if humanoid then
				humanoid.MaxHealth = 100
				humanoid.Health = 100
			end

			
			-- activate invincible mode
		elseif msg:sub(1, 5) == "/god " then
			local targetName = message:sub(6)
			
			for _, target in ipairs(Players:GetPlayers()) do
				if target.Name:lower() == targetName:lower() then
					local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
					local forcefiel = Instance.new("ForceField")
					forcefiel.Parent = target.Character
					if humanoid then
						humanoid.MaxHealth = math.huge
						humanoid.Health = math.huge
					end	
				end
			end
			
			-- disable invincible mode
		elseif msg:sub(1, 7) == "/ungod " then
			local targetName = message:sub(8)

			for _, target in ipairs(Players:GetPlayers()) do
				if target.Name:lower() == targetName:lower() then
					local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
					local forcefiel = target.Character:FindFirstChildOfClass("ForceField")
					if forcefiel then
						forcefiel:Destroy()
					end
					if humanoid then
						humanoid.MaxHealth = 100
						humanoid.Health = 100
					end	
				end
			end	
			
			-- kicks a player from the server
		elseif msg:sub(1, 6) == "/kick " then
			local targetName = message:sub(7)

			for _, target in ipairs(Players:GetPlayers()) do
				if target.Name:lower() == targetName:lower() then
					if IsAdminID(target.UserId) then return end

					target:Kick("Tu as été expulsé par un administrateur.")
					break
				end
			end

			-- permanently bans a player
		elseif msg:sub(1, 5) == "/ban " then
			local targetName, reason =
				message:sub(6):match("^(%S+)%s*(.*)$")

			if not targetName then return end

			local userId = GetUserId(targetName)
			if not userId or IsAdminID(userId) then return end

			local success, err = pcall(function()
				Players:BanAsync({
					UserIds = {userId},
					Duration = -1,
					DisplayReason = reason ~= "" and reason or "Banni par un administrateur",
					PrivateReason = "Banni par " .. player.Name .. " : " .. reason,
					ApplyToUniverse = true
				})
			end)

			if not success then
				warn("Erreur Ban : " .. tostring(err))
			end

			-- temporarily bans a player
		elseif msg:sub(1, 9) == "/tempban " then
			local targetName, durationText, reason =
				message:sub(10):match("^(%S+)%s+(%S+)%s*(.*)$")

			if not targetName or not durationText then return end

			local duration = ConvertDuration(durationText)
			if not duration then return end

			local userId = GetUserId(targetName)
			if not userId or IsAdminID(userId) then return end

			local success, err = pcall(function()
				Players:BanAsync({
					UserIds = {userId},
					Duration = duration,
					DisplayReason = reason ~= "" and reason or "Banni temporairement",
					PrivateReason = "Tempban par " .. player.Name .. " : " .. reason,
					ApplyToUniverse = true
				})
			end)

			if not success then
				warn("Erreur Tempban : " .. tostring(err))
			end

			-- remove a player's ban
		elseif msg:sub(1, 7) == "/unban " then
			local targetName = message:sub(8):match("^%s*(%S+)%s*$")

			if not targetName then return end

			local userId = GetUserId(targetName)

			if not userId then
				warn("Joueur introuvable !")
				return
			end

			local success, err = pcall(function()
				Players:UnbanAsync({
					UserIds = {userId},
					ApplyToUniverse = true
				})
			end)

			if success then
				print(targetName .. " a été débanni !")
			else
				warn("Erreur Unban : " .. tostring(err))
			end
		end
	end)
end

Players.PlayerAdded:Connect(SetupPlayer)

for _, player in ipairs(Players:GetPlayers()) do
	SetupPlayer(player)
end

