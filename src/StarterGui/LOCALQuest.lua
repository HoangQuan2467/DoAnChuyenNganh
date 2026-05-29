local player = game.Players.LocalPlayer
local inventory = player:WaitForChild("Inventory")
local questFolder = player:WaitForChild("Quests")
local MainFrame = script.Parent:WaitForChild("MainFrame")
local QuestContainer = MainFrame:WaitForChild("QuestContainer")
local ClaimQuestEvent = game.ReplicatedStorage.Events:WaitForChild("ClaimQuest")

local ITEM_ICONS = {
	["Rice"] = "rbxassetid://6031289529", 
	["Tomato"] = "rbxassetid://6031289529",
	["Corn"] = "rbxassetid://6031289529",
	["Apple"] = "rbxassetid://6031289529",
	["Potato"] = "rbxassetid://6031289529",
	["Pumpkin"] = "rbxassetid://6031289529",
	["GoldenApple"] = "rbxassetid://6031289529",
}

local function updateUI()
	print("--- Đang cập nhật Quest UI ---")
	for i = 1, 3 do
		local questData = questFolder:FindFirstChild("Quest"..i)
		local uiSlot = QuestContainer:FindFirstChild("QuestSlot"..i)

		if questData and uiSlot then
			local reqFolder = questData:WaitForChild("Requirements")
			local iconContainer = uiSlot:FindFirstChild("IconContainer")
			local iconTemplate = iconContainer and iconContainer:FindFirstChild("IconTemplate")

			local displayText = ""
			local allMet = true
			local reqs = reqFolder:GetChildren()

			-- 1. XỬ LÝ ICON
			if iconContainer then
				for _, child in pairs(iconContainer:GetChildren()) do
					if child:IsA("ImageLabel") and child.Name ~= "IconTemplate" then
						child:Destroy()
					end
				end
			end

			-- 2. XỬ LÝ TEXT VÀ LOGIC
			for _, req in pairs(reqs) do
				local itemName = req.Name 
				local target = req.Value 
				local current = inventory:FindFirstChild(itemName) and inventory[itemName].Value or 0

				displayText = displayText .. itemName .. ": " .. current .. "/" .. target .. "\n"
				if current < target then allMet = false end

				-- Tạo Icon
				if iconTemplate then
					local newIcon = iconTemplate:Clone()
					newIcon.Name = "Icon_" .. itemName
					newIcon.Image = ITEM_ICONS[itemName] or ""
					newIcon.Visible = true
					newIcon.Parent = iconContainer
				end
			end

			-- Đổ dữ liệu vào UI
			uiSlot.Progress.Text = displayText

			-- Hiển thị đồng thời cả Vàng và Bạc dựa trên dữ liệu mới từ Server
			local rewardLabel = uiSlot:FindFirstChild("RewardLabel")
			if rewardLabel then
				local silverReward = questData:FindFirstChild("SilverReward") and questData.SilverReward.Value or 0
				local goldReward = questData:FindFirstChild("GoldReward") and questData.GoldReward.Value or 0

				rewardLabel.Text = silverReward .. " Silver | " .. goldReward .. " Gold"
			end

			-- Màu nút Claim
			local claimButton = uiSlot:FindFirstChild("ClaimButton")
			if claimButton then
				claimButton.BackgroundColor3 = allMet and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(150, 150, 150)
			end
		else
			warn("Không tìm thấy uiSlot cho Quest"..i)
		end
	end
end

-- KẾT NỐI SỰ KIỆN
for i = 1, 3 do
	local qFolder = questFolder:WaitForChild("Quest"..i)
	local reqs = qFolder:WaitForChild("Requirements")

	-- Lắng nghe khi Server đổi quest mới
	reqs.ChildAdded:Connect(updateUI)
	reqs.ChildRemoved:Connect(updateUI)

	-- Lắng nghe số lượng thay đổi (dùng DescendantAdded để bắt kịp IntValue mới)
	reqs.DescendantAdded:Connect(function(obj)
		if obj:IsA("ValueBase") then
			obj.Changed:Connect(updateUI)
			updateUI()
		end
	end)

	-- 🛠️ SỬA LỖI INFINITE YIELD TẠI ĐÂY:
	-- Thay vì bắt Script phải đứng đợi bằng WaitForChild bấp bênh, ta chuyển sang lắng nghe an toàn
	local function bindRewardChange(child)
		if child.Name == "SilverReward" or child.Name == "GoldReward" then
			child.Changed:Connect(updateUI)
			updateUI()
		end
	end

	-- Duyệt qua những cái có sẵn trước
	for _, child in pairs(qFolder:GetChildren()) do
		bindRewardChange(child)
	end
	-- Đề phòng lúc mới vào game Server chưa tạo kịp, dùng ChildAdded để đón đầu khi nó xuất hiện
	qFolder.ChildAdded:Connect(bindRewardChange)

	-- Kết nối nút bấm
	local uiSlot = QuestContainer:WaitForChild("QuestSlot"..i)
	uiSlot.ClaimButton.MouseButton1Click:Connect(function()
		ClaimQuestEvent:FireServer(i)
	end)
end

-- Lắng nghe túi đồ
for _, item in pairs(inventory:GetChildren()) do
	item.Changed:Connect(updateUI)
end
inventory.ChildAdded:Connect(function(item)
	item.Changed:Connect(updateUI)
	updateUI()
end)

-- Chờ một chút để dữ liệu từ Server đồng bộ về Client rồi mới vẽ UI lần đầu
task.wait(1.5)
updateUI()

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- Tween Config
local POSITION_HIDDEN = UDim2.new(0.4, 0, 1.5, 0)
local POSITION_CENTER = UDim2.new(0.4, 0, 0.25, 0)
local TWEEN_TIME = 0.5
local isOpen = false

local mainFrame = script.Parent:WaitForChild("MainFrame")
-- Logic đóng mở túi đồ
local function toggleInventory()
	isOpen = not isOpen
	if isOpen then
		mainFrame.Visible = true
		TweenService:Create(mainFrame, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = POSITION_CENTER}):Play()
	else
		local tween = TweenService:Create(mainFrame, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Position = POSITION_HIDDEN})
		tween:Play()
		tween.Completed:Connect(function() 
			if not isOpen then mainFrame.Visible = false end 
		end)
	end
end

MainFrame.x.MouseButton1Click:Connect(function()
	toggleInventory()
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and input.KeyCode == Enum.KeyCode.L then 
		toggleInventory() 
	end
end)