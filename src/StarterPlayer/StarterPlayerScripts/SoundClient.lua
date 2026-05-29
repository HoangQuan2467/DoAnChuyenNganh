local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundManager = require(ReplicatedStorage:WaitForChild("SoundManager"))
local ChangeSeasonEvent = ReplicatedStorage.Events:WaitForChild("ChangeSeasonEvent")

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local leaderstats = localPlayer:WaitForChild("leaderstats")
local levelValue = leaderstats:WaitForChild("Level")

-- Lắng nghe tín hiệu đổi mùa gửi từ Server về
ChangeSeasonEvent.OnClientEvent:Connect(function(newSeason)
	print("[Client] Đã nhận tín hiệu đổi nhạc nền sang mùa: " .. newSeason)
	-- Gọi hàm phát nhạc từ ModuleScript SoundManager đã viết từ trước
	SoundManager.PlayBGM(newSeason)
end)

levelValue.Changed:Connect(function(newLevel)
	-- Tránh việc phát âm thanh khi mới vào game (level từ 0 lên cấp hiện tại)
	if newLevel > 1 then
		print("[Client] Chúc mừng! Bạn đã đạt cấp độ mới: " .. newLevel)

		-- 1. Phát âm thanh lên cấp (Nên thiết lập Volume to hơn một chút để tạo sự phấn khích)
		SoundManager.PlaySFX("LevelUp", 0.7) 

		-- 2. Bạn có thể thêm code mở hiệu ứng UI pháo hoa/chúc mừng ở đây nếu có
	end
end)