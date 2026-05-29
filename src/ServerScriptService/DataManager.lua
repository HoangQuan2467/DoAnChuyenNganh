local DataStoreService = game:GetService("DataStoreService")
-- Sử dụng v19 để làm mới bộ nhớ lưu trữ ô đất mặc định (1-10, 26, 27)
local MyDataStore = DataStoreService:GetDataStore("FarmData_v19") 
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlantConfig = require(ReplicatedStorage:WaitForChild("PlantConfig"))
local QuestConfig = require(ReplicatedStorage:WaitForChild("QuestConfig"))

-- ==========================================
-- 1. HÀM HỖ TRỢ (HELPERS)
-- ==========================================

local function generateQuest(tier)
	local config = QuestConfig[tier]
	local selectedItems = {}
	local poolCopy = {unpack(config.Pool)}

	for i = 1, config.ItemsCount do
		if #poolCopy == 0 then break end
		local randomIndex = math.random(1, #poolCopy)
		local itemName = table.remove(poolCopy, randomIndex)

		table.insert(selectedItems, {
			Name = itemName,
			Amount = math.random(config.MinAmount, config.MaxAmount)
		})
	end

	local randomSilver = math.random(config.SilverMin, config.SilverMax)
	local randomGold = math.random(config.GoldMin, config.GoldMax)

	return {
		Requirements = selectedItems,
		SilverReward = randomSilver,
		GoldReward = randomGold,
		Tier = tier
	}
end

local function packagePlot(source)
	if not source or not source:FindFirstChild("Slot1") then return nil end
	local hasData = false
	local data = {
		PlotID = source:FindFirstChild("PlotID") and source.PlotID.Value or "",
		PlotType = "Home",
		Slots = {}
	}
	for i = 1, 35 do
		local slot = source:FindFirstChild("Slot"..i)
		if slot then
			if slot.PlantName.Value ~= "" then hasData = true end
			data.Slots["Slot"..i] = {
				PlantName = slot.PlantName.Value,
				GrowthStage = slot.GrowthStage.Value,
				StartTime = slot.StartTime.Value,
				NeedsWater = slot:FindFirstChild("NeedsWater") and slot.NeedsWater.Value or false
			}
		end
	end
	return data
end

local function populateRequirements(reqFolder, itemsTable, isNewQuest)
	reqFolder:ClearAllChildren()
	if isNewQuest then
		for _, itemData in pairs(itemsTable) do
			local val = Instance.new("IntValue", reqFolder)
			val.Name = itemData.Name; val.Value = itemData.Amount
		end
	else
		for itemName, amount in pairs(itemsTable) do
			local val = Instance.new("IntValue", reqFolder)
			val.Name = itemName; val.Value = amount
		end
	end
end

-- ==========================================
-- 2. HÀM LƯU DỮ LIỆU (SAVE)
-- ==========================================

local function saveData(player)
	if not player:FindFirstChild("leaderstats") or not player:FindFirstChild("Inventory") then return end

	local homeActive = player:FindFirstChild("ClaimedPlotData")
	local homeSaved = player:FindFirstChild("SavedData")

	local finalPlotData = packagePlot(homeActive) or packagePlot(homeSaved)

	local dataToSave = {
		Silver = player.leaderstats.Silver.Value,
		Gold = player.leaderstats.Gold.Value,
		Level = player.leaderstats.Level.Value,
		Exp = (player:FindFirstChild("Exp") and player.Exp.Value) or 0,
		XPToLevel = (player:FindFirstChild("XPToLevel") and player.XPToLevel.Value) or 100,
		UnlockedSlotsList = {},
		UnlockedFruitSlots = player.UnlockedFruitSlots.Value,
		Inventory = {},
		MaxStorage = {}, 
		Quests = {},
		PlotData = finalPlotData,
		OwnedTools = {},
		EquippedTools = {},
	}

	if player:FindFirstChild("UnlockedSlotsList") then
		for _, slotVal in pairs(player.UnlockedSlotsList:GetChildren()) do
			dataToSave.UnlockedSlotsList[slotVal.Name] = true
		end
	end

	if player:FindFirstChild("OwnedTools") then
		for _, toolVal in pairs(player.OwnedTools:GetChildren()) do
			dataToSave.OwnedTools[toolVal.Name] = true
		end
	end

	if player:FindFirstChild("EquippedTools") then
		dataToSave.EquippedTools.Harvest = player.EquippedTools.Harvest.Value
		dataToSave.EquippedTools.Watering = player.EquippedTools.Watering.Value

		local wateringVal = player.EquippedTools:FindFirstChild("Watering")
		if wateringVal then
			dataToSave.EquippedTools.CurrentWater = wateringVal:GetAttribute("CurrentWater") or 0
		end
	end

	for _, item in pairs(player.Inventory:GetChildren()) do
		if item:IsA("IntValue") then dataToSave.Inventory[item.Name] = item.Value end
	end

	local maxFolder = player.Inventory:FindFirstChild("MaxStorageValues")
	if maxFolder then
		for _, mVal in pairs(maxFolder:GetChildren()) do
			dataToSave.MaxStorage[mVal.Name] = mVal.Value
		end
	end

	for i = 1, 3 do
		local qFolder = player.Quests:FindFirstChild("Quest"..i)
		if qFolder then
			local questInfo = {
				SilverReward = qFolder.SilverReward.Value,
				GoldReward = qFolder.GoldReward.Value,
				Tier = qFolder.Tier.Value,
				Requirements = {} 
			}
			for _, req in pairs(qFolder.Requirements:GetChildren()) do
				questInfo.Requirements[req.Name] = req.Value
			end
			dataToSave.Quests["Quest"..i] = questInfo
		end
	end

	local success, err = pcall(function()
		MyDataStore:SetAsync(player.UserId, dataToSave)
	end)

	if not success then warn("❌ Lỗi lưu dữ liệu cho " .. player.Name .. ": " .. err) end
end

-- ==========================================
-- 3. HÀM TẢI DỮ LIỆU (LOAD)
-- ==========================================

Players.PlayerAdded:Connect(function(player)
	local ls = Instance.new("Folder", player); ls.Name = "leaderstats"
	Instance.new("IntValue", ls).Name = "Silver"; ls.Silver.Value = 500
	Instance.new("IntValue", ls).Name = "Gold"; ls.Gold.Value = 0
	Instance.new("IntValue", ls).Name = "Level"; ls.Level.Value = 1

	Instance.new("IntValue", player).Name = "Exp"; player.Exp.Value = 0
	Instance.new("IntValue", player).Name = "XPToLevel"; player.XPToLevel.Value = 100
	Instance.new("IntValue", player).Name = "UnlockedFruitSlots"; player.UnlockedFruitSlots.Value = 2

	local unlockedSlotsList = Instance.new("Folder", player)
	unlockedSlotsList.Name = "UnlockedSlotsList"

	local inv = Instance.new("Folder", player); inv.Name = "Inventory"
	local maxFolder = Instance.new("Folder", inv); maxFolder.Name = "MaxStorageValues"
	local ownedFolder = Instance.new("Folder", player); ownedFolder.Name = "OwnedTools"
	local equippedFolder = Instance.new("Folder", player); equippedFolder.Name = "EquippedTools"

	Instance.new("StringValue", equippedFolder).Name = "Harvest"
	Instance.new("StringValue", equippedFolder).Name = "Watering"
	equippedFolder.Watering:SetAttribute("CurrentWater", 0)

	for _, config in pairs(PlantConfig) do
		if config.ProduceName then
			if not inv:FindFirstChild(config.ProduceName) then
				Instance.new("IntValue", inv).Name = config.ProduceName
			end
			if not maxFolder:FindFirstChild(config.ProduceName) then
				local m = Instance.new("IntValue", maxFolder)
				m.Name = config.ProduceName
				m.Value = (PlantConfig.Settings and PlantConfig.Settings.BaseInventoryCapacity) or 20
			end
		end
	end

	local questFolder = Instance.new("Folder", player); questFolder.Name = "Quests"
	for i = 1, 3 do
		local q = Instance.new("Configuration", questFolder); q.Name = "Quest"..i
		Instance.new("Folder", q).Name = "Requirements"
		Instance.new("IntValue", q).Name = "SilverReward"
		Instance.new("IntValue", q).Name = "GoldReward"
		Instance.new("StringValue", q).Name = "Tier"
	end

	local savedData = Instance.new("Folder", player); savedData.Name = "SavedData"
	Instance.new("StringValue", savedData).Name = "PlotID"
	Instance.new("StringValue", savedData).Name = "PlotType"; savedData.PlotType.Value = "Home"
	for i = 1, 35 do
		local s = Instance.new("Configuration", savedData); s.Name = "Slot"..i
		Instance.new("StringValue", s).Name = "PlantName"
		Instance.new("IntValue", s).Name = "GrowthStage"
		Instance.new("IntValue", s).Name = "StartTime"
		Instance.new("BoolValue", s).Name = "NeedsWater"
	end

	-- --- TIẾN HÀNH LOAD ---
	local success, data = pcall(function() return MyDataStore:GetAsync(player.UserId) end)

	if success and data then
		ls.Silver.Value = data.Silver or 500
		ls.Gold.Value = data.Gold or 0
		ls.Level.Value = data.Level or 1
		player.Exp.Value = data.Exp or 0
		player.XPToLevel.Value = data.XPToLevel or 100
		player.UnlockedFruitSlots.Value = data.UnlockedFruitSlots or 2

		-- Nạp danh sách các ô đất đã mở khóa từ dữ liệu cũ
		if data.UnlockedSlotsList and next(data.UnlockedSlotsList) then
			for slotName, _ in pairs(data.UnlockedSlotsList) do
				if not unlockedSlotsList:FindFirstChild(slotName) then
					Instance.new("BoolValue", unlockedSlotsList).Name = slotName
				end
			end
		else
			-- 🔥 ĐIỀU CHỈNH 1: Cấp ô 1-10 và ô 26, 27 cho tài khoản cũ chưa có UnlockedSlotsList
			local defaultSlots = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 26, 27}
			for _, slotNum in pairs(defaultSlots) do
				Instance.new("BoolValue", unlockedSlotsList).Name = tostring(slotNum)
			end
		end

		if data.Inventory then
			for n, v in pairs(data.Inventory) do
				if inv:FindFirstChild(n) then inv[n].Value = v end
			end
		end

		if data.MaxStorage then
			for n, v in pairs(data.MaxStorage) do
				if maxFolder:FindFirstChild(n) then maxFolder[n].Value = v end
			end
		end

		if data.OwnedTools and next(data.OwnedTools) then
			for toolName, _ in pairs(data.OwnedTools) do
				if not ownedFolder:FindFirstChild(toolName) then 
					Instance.new("BoolValue", ownedFolder).Name = toolName
				end
			end
		else
			if not ownedFolder:FindFirstChild("Basic Sickle") then
				Instance.new("BoolValue", ownedFolder).Name = "Basic Sickle"
			end
			if not ownedFolder:FindFirstChild("Basic Can") then
				Instance.new("BoolValue", ownedFolder).Name = "Basic Can"
			end
		end

		if data.EquippedTools then
			equippedFolder.Harvest.Value = data.EquippedTools.Harvest or "Basic Sickle"
			equippedFolder.Watering.Value = data.EquippedTools.Watering or "Basic Can"
			local savedWater = data.EquippedTools.CurrentWater or 0
			equippedFolder.Watering:SetAttribute("CurrentWater", savedWater)
		else
			equippedFolder.Harvest.Value = "Basic Sickle"
			equippedFolder.Watering.Value = "Basic Can"
			equippedFolder.Watering:SetAttribute("CurrentWater", 0)
		end

		for i = 1, 3 do
			local qName = "Quest"..i
			local qFolder = questFolder[qName]
			local savedQuest = data.Quests and data.Quests[qName]

			if savedQuest and savedQuest.Requirements then
				qFolder.SilverReward.Value = savedQuest.SilverReward or savedQuest.Reward or 0
				qFolder.GoldReward.Value = savedQuest.GoldReward or 0
				qFolder.Tier.Value = savedQuest.Tier
				populateRequirements(qFolder.Requirements, savedQuest.Requirements, false)
			else
				local newQ = generateQuest("Tier"..i)
				qFolder.SilverReward.Value = newQ.SilverReward
				qFolder.GoldReward.Value = newQ.GoldReward
				qFolder.Tier.Value = newQ.Tier
				populateRequirements(qFolder.Requirements, newQ.Requirements, true)
			end
		end

		if data.PlotData and data.PlotData.Slots then
			savedData.PlotID.Value = data.PlotData.PlotID or ""
			for i = 1, 35 do
				local s = data.PlotData.Slots["Slot"..i]
				if s then
					savedData["Slot"..i].PlantName.Value = s.PlantName or ""
					savedData["Slot"..i].GrowthStage.Value = s.GrowthStage or 0
					savedData["Slot"..i].StartTime.Value = s.StartTime or 0
					savedData["Slot"..i].NeedsWater.Value = s.NeedsWater or false
				end
			end
		end
		print("✅ Dữ liệu mở rộng tự do của " .. player.Name .. " đã được nạp.")
	else
		-- =========================================================================
		-- 🔥 ĐIỀU CHỈNH 2: KHỞI TẠO CHO NGƯỜI CHƠI MỚI TOÀN DIỆN
		-- Mặc định mở khóa tự do các ô từ 1 đến 10 và 26, 27 cây ăn quả
		-- =========================================================================
		local defaultSlots = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 26, 27}
		for _, slotNum in pairs(defaultSlots) do
			Instance.new("BoolValue", unlockedSlotsList).Name = tostring(slotNum)
		end

		Instance.new("BoolValue", ownedFolder).Name = "Basic Sickle"
		Instance.new("BoolValue", ownedFolder).Name = "Basic Can"
		equippedFolder.Harvest.Value = "Basic Sickle"
		equippedFolder.Watering.Value = "Basic Can"
		equippedFolder.Watering:SetAttribute("CurrentWater", 0)

		for i = 1, 3 do
			local newQ = generateQuest("Tier"..i)
			local qFolder = questFolder["Quest"..i]
			qFolder.SilverReward.Value = newQ.SilverReward
			qFolder.GoldReward.Value = newQ.GoldReward
			qFolder.Tier.Value = newQ.Tier
			populateRequirements(qFolder.Requirements, newQ.Requirements, true)
		end
		print("🆕 Đã khởi tạo dữ liệu mở rộng tự do cho " .. player.Name)
	end
end)

-- ==========================================
-- 4. VÒNG LẶP LƯU & KẾT THÚC
-- ==========================================

Players.PlayerRemoving:Connect(saveData)

game:BindToClose(function()
	for _, p in pairs(Players:GetPlayers()) do
		saveData(p)
	end
end)

task.spawn(function()
	while true do
		task.wait(300)
		for _, p in pairs(Players:GetPlayers()) do
			saveData(p)
		end
	end
end)