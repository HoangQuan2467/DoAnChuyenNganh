local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local currentSeason = ReplicatedStorage:WaitForChild("CurrentSeason")

local function updateAtmosphere(season)
	if season == "Spring" then
		Lighting.OutdoorAmbient = Color3.fromRGB(200, 255, 200) -- Hơi xanh lá
		Lighting.Brightness = 2
	elseif season == "Summer" then
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 200) -- Vàng nắng
		Lighting.Brightness = 3
	elseif season == "Autumn" then
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 200, 150) -- Cam nhạt
		Lighting.Brightness = 2
	elseif season == "Winter" then
		Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 255) -- Xanh lạnh
		Lighting.Brightness = 1.5
		-- Có thể thêm hiệu ứng tuyết ở đây
	end
end

currentSeason.Changed:Connect(updateAtmosphere)
updateAtmosphere(currentSeason.Value) -- Chạy lần đầu khi vào game