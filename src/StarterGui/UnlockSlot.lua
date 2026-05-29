local player = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UnlockEvent = ReplicatedStorage:WaitForChild("UnlockSlotRequest")
local PlantConfig = require(ReplicatedStorage:WaitForChild("PlantConfig"))

local gui = script.Parent
local frame = gui:WaitForChild("ConfirmFrame")
local currentSlot = 0

-- Lắng nghe ProximityPrompt trên toàn map
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt, p)
	if p ~= player then return end
	local slotNumber = tonumber(prompt.Parent.Parent.Name) -- Giả sử UnlockPart nằm trong Part tên là số ô
	if slotNumber then
		currentSlot = slotNumber
		local price = PlantConfig.UnlockPrices[slotNumber] or PlantConfig.UnlockPrices.Default
		frame.TextLabel.Text = "Mở khóa ô " .. slotNumber .. " với " .. price.Silver .. " Bạc và " .. price.Gold .. " Vàng" 
		frame.Visible = true
	end
end)

frame.YesButton.MouseButton1Click:Connect(function()
	local success, msg = UnlockEvent:InvokeServer(currentSlot)
	if success then
		frame.Visible = false
		print("Chúc mừng! Đã mở khóa ô " .. currentSlot)
	else
		frame.TextLabel.Text = msg -- Hiện lỗi (Không đủ tiền, v.v.)
	end
end)

frame.NoButton.MouseButton1Click:Connect(function()
	frame.Visible = false
end)