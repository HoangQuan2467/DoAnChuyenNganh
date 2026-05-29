local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Yêu cầu các Module và Events
local PlantConfig = require(ReplicatedStorage:WaitForChild("PlantConfig"))
local WaterPlantEvent = ReplicatedStorage.Events:WaitForChild("WaterPlantEvent")
local HarvestPlantEvent = ReplicatedStorage.Events:WaitForChild("HarvestPlantEvent") 

local PlotUtils = require(ReplicatedStorage:WaitForChild("PlotUtils"))

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local ToolConfig = require(ReplicatedStorage:WaitForChild("ToolConfig"))

local function showFarmingPopup(player, text, color)
	local character = player.Character
	if not character or not character:FindFirstChild("Head") then return end
	local popup = ReplicatedStorage:WaitForChild("FarmingPopup"):Clone()
	popup.MsgLabel.Text = text
	popup.MsgLabel.TextColor3 = color
	popup.Adornee = character.Head 
	popup.Parent = character.Head 
	popup.StudsOffset = Vector3.new(0, 2, 0) 
	local duration = 6
	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local moveTween = TweenService:Create(popup, tweenInfo, {StudsOffset = Vector3.new(0, 4, 0)})
	local fadeTween = TweenService:Create(popup.MsgLabel, tweenInfo, {TextTransparency = 1})
	moveTween:Play()
	fadeTween:Play()
	Debris:AddItem(popup, duration)
end


-- ==========================================
-- 1. HÀM HỖ TRỢ HỆ THỐNG XP & LEVEL
-- ==========================================
local function addXP(player, amount) -- Đảm bảo có tham số 'amount' ở đây
	local amount = amount or 0 -- Nếu không truyền amount, mặc định là 0
	local level = player.leaderstats:FindFirstChild("Level")
	local exp = player:FindFirstChild("Exp")
	local xpToLevel = player:FindFirstChild("XPToLevel")

	local inventory = player:FindFirstChild("Inventory")
	local maxFolder = inventory and inventory:FindFirstChild("MaxStorageValues")

	if not level or not exp or not xpToLevel then return end

	exp.Value += amount

	-- Vòng lặp kiểm tra lên cấp
	while exp.Value >= xpToLevel.Value do
		exp.Value -= xpToLevel.Value
		level.Value += 1

		-- Tăng độ khó: Cấp sau cần nhiều XP hơn cấp trước 30%
		xpToLevel.Value = math.floor(xpToLevel.Value * 1.3)

		-- Tăng sức chứa RIÊNG BIỆT cho mỗi loại cây khi lên cấp
		if maxFolder then
			local bonus = PlantConfig.Settings.CapacityPerLevel or 5
			for _, maxVal in pairs(maxFolder:GetChildren()) do
				if maxVal:IsA("IntValue") then
					maxVal.Value += bonus
				end
			end
		end

		print("✨ " .. player.Name .. " LÊN CẤP " .. level.Value .. "!")
	end
end
_G.addXP = addXP

-- ==========================================
-- 2. HÀM TÍNH TOÁN GIAI ĐOẠN TRƯỞNG THÀNH (Giữ nguyên)
-- ==========================================
local function calculateStage(plantName, startTime)
	if plantName == "" or startTime == 0 then return 0 end
	local config = PlantConfig[plantName]
	if not config then return 0 end

	local elapsed = os.time() - startTime
	local totalTime = config.Time or 30

	if elapsed >= totalTime then return 3 -- Chín
	elseif elapsed >= (totalTime / 2) then return 2 -- Đang lớn
	else return 1 end -- Mầm
end

-- ==========================================
-- 3. XỬ LÝ SỰ KIỆN TƯỚI NƯỚC (ĐÃ FIX LỖI GIÁ TRỊ NƯỚC)
-- ==========================================
WaterPlantEvent.OnServerEvent:Connect(function(player, slot)
	local char = player.Character
	local tool = char and char:FindFirstChildOfClass("Tool")

	-- 1. KIỂM TRA TOOL TRÊN TAY
	if not tool then return end

	-- 2. LẤY DỮ LIỆU TỪ TOOLCONFIG (Dùng Name để khớp với Explorer)
	local toolData = nil
	for _, config in pairs(ToolConfig) do
		if config.Name == tool.Name then
			toolData = config
			break
		end
	end

	if not toolData or toolData.Type ~= "Can" then return end

	-- 3. KIỂM TRA LƯỢNG NƯỚC QUA ATTRIBUTE TRÊN SERVER
	-- Lưu ý: Kiểm tra đúng tên folder dữ liệu của bạn (EquippedTools hoặc ManorPlotData tùy cấu trúc)
	local equippedFolder = player:FindFirstChild("EquippedTools")
	local wateringVal = equippedFolder and equippedFolder:FindFirstChild("Watering")

	if not wateringVal then 
		warn("Không tìm thấy dữ liệu Watering của người chơi!")
		return 
	end

	local currentWater = wateringVal:GetAttribute("CurrentWater") or 0

	if currentWater <= 0 then 
		if showFarmingPopup then
			showFarmingPopup(player, "Hết nước! Hãy đi bơm thêm", Color3.fromRGB(255, 85, 85))
		end
		return 
	end

	-- 4. LOGIC TƯỚI NƯỚC CHÍNH
	if slot and slot:FindFirstChild("NeedsWater") and slot.NeedsWater.Value == true then
		-- TRỪ NƯỚC TRONG ATTRIBUTE (Dữ liệu gốc)
		currentWater -= 1
		wateringVal:SetAttribute("CurrentWater", currentWater)

		-- Đồng bộ ngược lại vào Tool nếu bạn vẫn muốn giữ Instance (Tùy chọn)
		-- Ở đây ta ưu tiên Attribute vì nó được lưu bởi DataManager

		slot.NeedsWater.Value = false

		-- Lấy chỉ số thưởng từ Config
		local xpGain = toolData.WateringXP or 2
		local boostPercent = toolData.GrowthBoost or 0.1

		-- Cộng XP
		if _G.addXP then _G.addXP(player, xpGain) end

		-- 5. XỬ LÝ HIỆU ỨNG TRÊN WORKSPACE (WaterIndicator)
		local dataFolder = player:FindFirstChild("ClaimedPlotData") or player:FindFirstChild("ManorPlotData")
		local plotID = dataFolder and dataFolder:FindFirstChild("PlotID") and dataFolder.PlotID.Value

		if plotID and plotID ~= "" then
			local plotModel = workspace.Plots:FindFirstChild(plotID, true)
			if plotModel then
				local slotNumber = slot.Name:match("%d+")
				local slotPart = plotModel:FindFirstChild(slotNumber, true)
				if slotPart and slotPart:FindFirstChild("WaterIndicator") then
					slotPart.WaterIndicator.Enabled = false
				end
			end
		end

		-- 6. GIẢM THỜI GIAN SINH TRƯỞNG
		local plantName = slot.PlantName.Value
		local plantConfig = PlantConfig[plantName]

		if plantConfig then
			local reduction = math.floor(plantConfig.Time * boostPercent)
			slot.StartTime.Value -= reduction

			if showFarmingPopup then
				showFarmingPopup(player, "+" .. xpGain .. " XP\n💧 Giảm " .. reduction .. "s mọc", Color3.fromRGB(85, 255, 255))
			end
		end
	end
end)

-- ==========================================
-- 4. VÒNG LẶP CẬP NHẬT TRẠNG THÁI (VISUAL - ĐÃ TỐI ƯU)
-- ==========================================
task.spawn(function()
	while true do
		task.wait(2)
		for _, player in pairs(Players:GetPlayers()) do
			local plotFolders = {
				player:FindFirstChild("ClaimedPlotData"),
				player:FindFirstChild("ManorPlotData")
			}

			for _, data in pairs(plotFolders) do
				if not data then continue end
				local plotModel = workspace.Plots:FindFirstChild(data.PlotID.Value, true)

				if plotModel then
					for i = 1, 35 do
						local slot = data:FindFirstChild("Slot" .. i)
						local slotPart = plotModel:FindFirstChild(tostring(i), true)

						if slot and slotPart then
							-- Tính toán Stage thực tế hiện tại trước để làm điều kiện
							local realStage = 0
							if slot.PlantName.Value ~= "" then
								realStage = calculateStage(slot.PlantName.Value, slot.StartTime.Value)
							end

							-- Cập nhật giọt nước (Thêm điều kiện: Ẩn khi cây chín - realStage == 3)
							local indicator = slotPart:FindFirstChild("WaterIndicator")
							local HarvestIndicatror = slotPart:FindFirstChild("Harvestndicator")
							if indicator then
								if slot.PlantName.Value ~= "" and slot.NeedsWater.Value == true and realStage < 3 then
									indicator.Enabled = true
									--HarvestIndicatror.Enabled =false
								else
									indicator.Enabled = false
									--HarvestIndicatror.Enabled =true
								end
							end
							
							if HarvestIndicatror then
								if realStage == 3 then
									HarvestIndicatror.Enabled = true
								else
									HarvestIndicatror.Enabled = false
								end
							end	
								
							-- Cập nhật Model cây
							if slot.PlantName.Value ~= "" then
								if realStage ~= slot.GrowthStage.Value then
									slot.GrowthStage.Value = realStage
									-- Gọi từ Module
									PlotUtils.spawnPlantModel(slotPart, slot.PlantName.Value, realStage)
								end
							else
								-- Nếu ô đất trống, đảm bảo xóa Model thừa (đề phòng lỗi)
								local visual = slotPart:FindFirstChild("PlantVisual")
								if visual then visual:Destroy() end
								
							end
						end
					end
				end
			end
		end
	end
end)




