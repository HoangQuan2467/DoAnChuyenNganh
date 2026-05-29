local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlantConfig = require(ReplicatedStorage:WaitForChild("PlantConfig"))
local ToolConfig = require(ReplicatedStorage:WaitForChild("ToolConfig"))
local Events = ReplicatedStorage:WaitForChild("Events")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local PlotUtils = require(ReplicatedStorage:WaitForChild("PlotUtils"))

-- HÀM HIỂN THỊ THÔNG BÁO POPUP
local function showFarmingPopup(player, text, color)
	local character = player.Character
	if not character or not character:FindFirstChild("Head") then return end
	local popup = ReplicatedStorage:WaitForChild("FarmingPopup"):Clone()
	popup.MsgLabel.Text = text
	popup.MsgLabel.TextColor3 = color
	popup.Adornee = character.Head 
	popup.Parent = character.Head 
	popup.StudsOffset = Vector3.new(0, 2, 0) 
	local duration = 4
	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local moveTween = TweenService:Create(popup, tweenInfo, {StudsOffset = Vector3.new(0, 4, 0)})
	local fadeTween = TweenService:Create(popup.MsgLabel, tweenInfo, {TextTransparency = 1})
	moveTween:Play()
	fadeTween:Play()
	Debris:AddItem(popup, duration)
end

-- HÀM TÍNH GIAI ĐOẠN PHÁT TRIỂN CỦA CÂY
local function calculateStage(plantName, startTime)
	local config = PlantConfig[plantName]
	if not config or startTime == 0 or plantName == "" then return 0 end
	local elapsed = os.time() - startTime
	local totalTime = config.Time or 30
	if elapsed >= totalTime then return 3
	elseif elapsed >= (totalTime / 2) then return 2
	else return 1 end
end

-- HÀM XỬ LÝ CHÍNH ĐÃ SỬA LỖI ĐỒNG BỘ Ô ĐẤT MỚI
local function HandleFarmingInteraction(player, plotModel, slotNumber, toolName, isHarvestRequest)
	local plotData = player:FindFirstChild("ClaimedPlotData") or player:FindFirstChild("ManorPlotData")
	if not plotData then return end
	local slot = plotData:FindFirstChild("Slot" .. slotNumber)
	if not slot then return end

	local character = player.Character
	local holdingTool = character and character:FindFirstChildOfClass("Tool")

	-- A. LOGIC TRỒNG CÂY (ĐÃ ĐIỀU CHỈNH)
	if slot.PlantName.Value == "" and not isHarvestRequest then
		-- SỬA LỖI: Sử dụng trực tiếp dữ liệu hạt giống gửi từ Client (toolName) để lấy config
		if not toolName or toolName == "" then return end

		-- 🔥 BẢO MẬT SERVER: Kiểm tra xem ô này đã được người chơi mở khóa tự do chưa
		local unlockedSlotsList = player:FindFirstChild("UnlockedSlotsList")
		if not unlockedSlotsList or not unlockedSlotsList:FindFirstChild(tostring(slotNumber)) then
			warn("⚠️ Cảnh báo: Người chơi " .. player.Name .. " cố tình trồng cây vào ô khóa số " .. slotNumber)
			return
		end

		local config = PlantConfig[toolName]
		if not config then return end

		-- Kiểm tra tài chính
		if player.leaderstats.Silver.Value < (config.BuyPrice or 0) then 
			print("Không đủ tiền mua hạt giống!")
			return 
		end

		-- Khấu trừ tiền tài khoản và thiết lập trạng thái ô đất
		player.leaderstats.Silver.Value -= (config.BuyPrice or 0)
		slot.PlantName.Value = toolName
		slot.StartTime.Value = os.time()
		slot.GrowthStage.Value = 1 
		if slot:FindFirstChild("NeedsWater") then slot.NeedsWater.Value = true end

		-- Cộng điểm kinh nghiệm trồng cây
		if _G.addXP then _G.addXP(player, config.PlantingXP or 5) end

		-- Gọi PlotUtils để tạo mô hình cây trực quan hiển thị cho toàn Server
		local slotPart = plotModel:FindFirstChild(tostring(slotNumber), true)
		if slotPart then 
			PlotUtils.spawnPlantModel(slotPart, toolName, 1) 
		end

		showFarmingPopup(player, "+" .. (config.PlantingXP or 5) .. " exp\n- " .. (config.BuyPrice or 0) .. " silver", Color3.fromRGB(170, 255, 127))

		-- B. LOGIC THU HOẠCH
	elseif slot.PlantName.Value ~= "" and isHarvestRequest then
		if not holdingTool then 
			warn("⚠️ Tay không không thể thu hoạch!") 
			return 
		end

		local toolData = ToolConfig[holdingTool.Name]
		if not toolData or toolData.Type ~= "Sickle" then
			warn("⚠️ Công cụ không phải là liềm hợp lệ!")
			return
		end

		local pName = slot.PlantName.Value
		local config = PlantConfig[pName]
		if not config then return end

		local stage = calculateStage(pName, slot.StartTime.Value)

		if stage >= 3 then
			local silverMult = toolData.SilverMultiplier or 1.0
			local xpMult = toolData.XPMultiplier or 1.0
			local extraYield = toolData.ExtraYield or 0

			local finalProduceAmount = (config.ProduceAmount or 1) + extraYield
			local finalSilverReward = math.floor((config.RewardSilver or 10) * silverMult)
			local finalXPReward = math.floor((config.XPReward or 10) * xpMult)

			local inv = player:FindFirstChild("Inventory")
			local itemValue = inv:FindFirstChild(config.ProduceName)
			local maxLimit = inv.MaxStorageValues:FindFirstChild(config.ProduceName)

			local canReceiveItems = true
			local itemMessage = "+" .. finalProduceAmount .. " " .. config.ProduceName

			if itemValue.Value + finalProduceAmount > maxLimit.Value then
				canReceiveItems = false
				itemMessage = "Kho đầy (0 " .. config.ProduceName .. ")"
			end

			if _G.addXP then _G.addXP(player, finalXPReward) end
			player.leaderstats.Silver.Value += finalSilverReward

			if canReceiveItems then
				itemValue.Value += finalProduceAmount
			end

			local popupMessage = string.format("+%d Silver\n+%d XP\n%s", 
				finalSilverReward,
				finalXPReward,
				itemMessage
			)

			local popupColor = canReceiveItems and Color3.fromRGB(255, 255, 0) or Color3.fromRGB(255, 200, 50)
			showFarmingPopup(player, popupMessage, popupColor)

			-- RESET Ô ĐẤT VỀ TRẠNG THÁI TRỐNG
			slot.PlantName.Value = ""
			slot.StartTime.Value = 0
			slot.GrowthStage.Value = 0
			if slot:FindFirstChild("NeedsWater") then slot.NeedsWater.Value = false end

			local slotPart = plotModel:FindFirstChild(tostring(slotNumber), true)
			if slotPart then
				for _, child in pairs(slotPart:GetChildren()) do
					if child.Name == "PlantVisual" or child:IsA("Model") then 
						child:Destroy() 
					end
				end
				if slotPart:FindFirstChild("WaterIndicator") then 
					slotPart.WaterIndicator.Enabled = false 
				end
			end
		else
			print("⏳ Cây chưa chín!")
		end
	end
end

-- LẮNG NGHE YÊU CẦU TỪ CLIENT VỚI THAM SỐ CHUẨN XÁC
Events.PlantRequest.OnServerEvent:Connect(function(player, plotModel, slotNumber, plantName)
	-- Truyền chuẩn tham số plantName vào vị trí xử lý của hàm chính
	HandleFarmingInteraction(player, plotModel, slotNumber, plantName, false)
end)

Events.HarvestRequest.OnServerEvent:Connect(function(player, plotModel, slotNumber)
	HandleFarmingInteraction(player, plotModel, slotNumber, nil, true)
end)