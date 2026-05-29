-- ServerScriptService/LevelService (ModuleScript)
local LevelService = {}

-- Công thức tính Exp cần thiết để lên cấp
function LevelService.GetRequiredExp(currentLevel)
	return currentLevel * 100 -- Ví dụ: Level 1 cần 100, Level 5 cần 500
end

-- Hàm xử lý khi người chơi lên cấp (Tặng thưởng)
function LevelService.OnLevelUp(player, newLevel)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		-- Tặng tiền thưởng khi lên cấp
		local reward = newLevel * 50
		leaderstats.Silver.Value += reward
		print(player.Name .. " lên cấp " .. newLevel .. " và nhận " .. reward .. " Silver!")
	end
	-- Bạn có thể thêm hiệu ứng âm thanh/pháo hoa ở đây
end

-- Hàm cộng Exp chính
function LevelService.AddExp(player, amount)
	local expVal = player:FindFirstChild("Exp")
	local levelVal = player.leaderstats:FindFirstChild("Level")

	if expVal and levelVal then
		expVal.Value += amount

		local required = LevelService.GetRequiredExp(levelVal.Value)
		while expVal.Value >= required do
			expVal.Value -= required
			levelVal.Value += 1
			LevelService.OnLevelUp(player, levelVal.Value)
			required = LevelService.GetRequiredExp(levelVal.Value)
		end
	end
end

return LevelService