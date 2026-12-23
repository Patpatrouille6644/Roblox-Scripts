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

for _, player in ipairs(Players:GetPlayers()) do SetupPlayer(player) end
