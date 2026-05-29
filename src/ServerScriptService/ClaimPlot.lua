local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlantConfig = require(ReplicatedStorage:WaitForChild("PlantConfig"))
local PlotUtils = require(ReplicatedStorage:WaitForChild("PlotUtils"))

-- 0. HÀM TÍNH TOÁN GIAI ĐOẠN (Dùng chung)
local function calculateStage(plantName, startTime)
	local config = PlantConfig[plantName]
	if not config or startTime == 0 or plantName == "" then return 1 end
	local elapsed = os.time() - startTime
	local totalTime = config.Time or 30
	if elapsed >= totalTime then return 3
	elseif elapsed >= (totalTime / 2) then return 2
	else return 1 end
end

-- 1. HÀM CẬP NHẬT HIỂN THỊ Ô ĐẤT (🔥 ĐÃ SỬA: Sửa lỗi ép hiển thị UnlockPart)
local function refreshSlotVisuals(plotModel, player)
	-- Gọi module PlotUtils để tự động quét danh sách UnlockedSlotsList
	PlotUtils.updatePlotVisuals(player, plotModel)

	local unlockedSlotsList = player:FindFirstChild("UnlockedSlotsList")
	if not unlockedSlotsList then return end

	for i = 1, 35 do
		local slotPart = plotModel:FindFirstChild(tostring(i), true)
		if slotPart and slotPart:IsA("BasePart") then
			local isUnlocked = unlockedSlotsList:FindFirstChild(tostring(i)) ~= nil

			-- Giữ nguyên ô đất chính (SlotPart) hiển thị bình thường
			slotPart.Transparency = 0 
			slotPart.CanTouch = isUnlocked 

			-- 🔥 ĐOẠN SỬA LỖI: Đảm bảo UnlockPart và các phần tử con của nó KHÔNG bị ép hiện ra hình ảnh
			local unlockPart = slotPart:FindFirstChild("UnlockPart")
			if unlockPart then
				-- Tắt ProximityPrompt nếu ô đất này đã được mở khóa thành công
				for _, part in pairs(unlockPart:GetDescendants()) do
					if part:IsA("ProximityPrompt") then
						part.Enabled = not isUnlocked
					end
				end
			end
		end
	end
end

-- 2. KHỞI TẠO DỮ LIỆU NGƯỜI CHƠI
local function SetupPlayerData(player, plotModel)
	if player:FindFirstChild("ClaimedPlotData") then return player.ClaimedPlotData end
	local folder = Instance.new("Folder", player)
	folder.Name = "ClaimedPlotData"

	Instance.new("StringValue", folder).Name = "PlotID"; folder.PlotID.Value = plotModel.Name
	Instance.new("StringValue", folder).Name = "PlotType"; folder.PlotType.Value = "Home"

	for i = 1, 35 do
		local slot = Instance.new("Configuration", folder); slot.Name = "Slot" .. i
		Instance.new("StringValue", slot).Name = "PlantName"
		Instance.new("IntValue", slot).Name = "GrowthStage"
		Instance.new("IntValue", slot).Name = "StartTime"

		local nWater = Instance.new("BoolValue", slot)
		nWater.Name = "NeedsWater"
		nWater.Value = false
	end
	return folder
end

-- HÀM HIỂN THỊ ICON AVATAR VÀ TÊN TRÊN BIỂN BÁO BILLBOARD GUI
local function updatePlotBillboardGuis(plotModel, player)
	local playerGui = plotModel:FindFirstChild("Player", true) 
	local ownerNameGui = plotModel:FindFirstChild("OwnerName", true)

	if playerGui then
		local playerIcon = playerGui:FindFirstChild("PlayerIcon", true)
		if playerIcon and playerIcon:IsA("ImageLabel") then
			task.spawn(function()
				local userId = player.UserId
				local thumbType = Enum.ThumbnailType.HeadShot
				local thumbSize = Enum.ThumbnailSize.Size150x150
				local content, isReady = Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)
				if isReady then
					playerIcon.Image = content
				end
			end)
		end
		playerGui.Enabled = true
	end

	if ownerNameGui then
		local ownerNameText = ownerNameGui:FindFirstChild("OwnerName", true)
		if ownerNameText and ownerNameText:IsA("TextLabel") then
			ownerNameText.Text = player.DisplayName or player.Name
		end
		ownerNameGui.Enabled = true
	end
end

-- 3. HÀM KÍCH HOẠT CLAIM VÀ KHÔI PHỤC DỮ LIỆU CÂY TRỒNG
local function activatePlot(plotModel)
	local claimPart = plotModel:FindFirstChild("ClaimPart")
	if not claimPart then return end

	local initPlayerGui = plotModel:FindFirstChild("Player", true)
	local initOwnerGui = plotModel:FindFirstChild("OwnerName", true)
	if initPlayerGui then initPlayerGui.Enabled = false end
	if initOwnerGui then initOwnerGui.Enabled = false end

	claimPart.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player or plotModel:GetAttribute("Occupied") or player:FindFirstChild("ClaimedPlotData") or claimPart:GetAttribute("Processing") then return end
		if plotModel.Parent.Name ~= "Home" then return end

		claimPart:SetAttribute("Processing", true)
		plotModel:SetAttribute("Occupied", true)
		plotModel:SetAttribute("Owner", player.Name)

		SetupPlayerData(player, plotModel)
		updatePlotBillboardGuis(plotModel, player)

		-- KHÔI PHỤC CÂY TRỒNG TỪ BỘ NHỚ LƯU TRỮ
		local savedData = player:FindFirstChild("SavedData")
		if savedData and savedData.PlotType.Value == "Home" then
			for i = 1, 35 do
				local oldSlot = savedData:FindFirstChild("Slot"..i)
				local currentData = player.ClaimedPlotData:FindFirstChild("Slot"..i)

				if oldSlot and currentData and oldSlot.PlantName.Value ~= "" then
					currentData.PlantName.Value = oldSlot.PlantName.Value
					currentData.StartTime.Value = oldSlot.StartTime.Value

					if oldSlot:FindFirstChild("NeedsWater") then
						currentData.NeedsWater.Value = oldSlot.NeedsWater.Value
					end

					local stage = calculateStage(oldSlot.PlantName.Value, oldSlot.StartTime.Value)
					local part = plotModel:FindFirstChild(tostring(i), true)

					if part then 
						PlotUtils.spawnPlantModel(part, oldSlot.PlantName.Value, stage)

						if part:FindFirstChild("WaterIndicator", true) then
							part.WaterIndicator.Enabled = currentData.NeedsWater.Value
						end
					end
				end
			end
			savedData.PlotType.Value = "" 
		end

		-- Khởi động cập nhật hiển thị
		refreshSlotVisuals(plotModel, player)

		task.wait(1)
		claimPart:SetAttribute("Processing", nil)
	end)
end

-- 4. LOGIC RESET KHU ĐẤT VỀ TRẠNG THÁI TRỐNG KHI CHỦ RỜI GAME
game.Players.PlayerRemoving:Connect(function(player)
	local homeFolder = workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild("Home")
	if homeFolder then
		for _, plotModel in pairs(homeFolder:GetChildren()) do
			if plotModel:IsA("Model") and plotModel:GetAttribute("Owner") == player.Name then

				print("[Server] Chủ đất " .. player.Name .. " đã thoát game. Đang tiến hành RESET toàn bộ ô đất: " .. plotModel.Name)

				plotModel:SetAttribute("Occupied", nil)
				plotModel:SetAttribute("Owner", nil)

				local playerGui = plotModel:FindFirstChild("Player", true)
				local ownerNameGui = plotModel:FindFirstChild("OwnerName", true)

				if playerGui then
					playerGui.Enabled = false
					local playerIcon = playerGui:FindFirstChild("PlayerIcon", true)
					if playerIcon and playerIcon:IsA("ImageLabel") then playerIcon.Image = "" end
				end

				if ownerNameGui then
					ownerNameGui.Enabled = false
					local ownerNameText = ownerNameGui:FindFirstChild("OwnerName", true)
					if ownerNameText and ownerNameText:IsA("TextLabel") then ownerNameText.Text = "" end
				end

				-- RESET THEO DANH SÁCH MẶC ĐỊNH MỚI (1-10 VÀ 26, 27)
				local defaultSlots = {["1"]=true, ["2"]=true, ["3"]=true, ["4"]=true, ["5"]=true, ["6"]=true, ["7"]=true, ["8"]=true, ["9"]=true, ["10"]=true, ["26"]=true, ["27"]=true}

				for i = 1, 35 do
					local slotPart = plotModel:FindFirstChild(tostring(i), true)
					if slotPart and slotPart:IsA("BasePart") then
						local isDefaultUnlocked = defaultSlots[tostring(i)] ~= nil

						slotPart.Transparency = 0 
						slotPart.CanTouch = isDefaultUnlocked

						local fence = slotPart:FindFirstChild("Fence")
						local unlockPart = slotPart:FindFirstChild("UnlockPart")

						if fence then
							if fence:IsA("BasePart") then
								fence.Transparency = isDefaultUnlocked and 1 or 0
								fence.CanCollide = not isDefaultUnlocked
							end
							for _, part in pairs(fence:GetDescendants()) do
								if part:IsA("BasePart") then
									part.Transparency = isDefaultUnlocked and 1 or 0
									part.CanCollide = not isDefaultUnlocked
								end
							end
						end

						-- Khi reset khu đất, giữ cho UnlockPart luôn tàng hình (Transparency = 1)
						if unlockPart then
							if unlockPart:IsA("BasePart") then
								unlockPart.Transparency = 1 -- Luôn tàng hình theo thiết kế của bạn
								unlockPart.CanCollide = false
							end
							for _, part in pairs(unlockPart:GetDescendants()) do
								if part:IsA("BasePart") then
									part.Transparency = 1
									part.CanCollide = false
								elseif part:IsA("ProximityPrompt") then
									part.Enabled = not isDefaultUnlocked
								end
							end
						end

						for _, child in pairs(slotPart:GetChildren()) do
							if child.Name == "PlantVisual" or child:IsA("Model") or child:IsA("Folder") then
								child:Destroy() 
							elseif child:IsA("BillboardGui") and child.Name == "WaterIndicator" then
								child.Enabled = false 
							end
						end
					end
				end

				print("[Server] Đã dọn dẹp sạch sẽ nông sản và khôi phục ô đất " .. plotModel.Name .. " về mặc định!")
				break 
			end
		end
	end
end)

-- KHỞI CHẠY
task.wait(3)
local homeFolder = workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild("Home")
if homeFolder then
	for _, plot in pairs(homeFolder:GetChildren()) do
		if plot:IsA("Model") then activatePlot(plot) end
	end
end