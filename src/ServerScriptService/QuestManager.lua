local ReplicatedStorage = game:GetService("ReplicatedStorage")
local QuestConfig = require(ReplicatedStorage:WaitForChild("QuestConfig"))
local ClaimQuestEvent = ReplicatedStorage.Events:WaitForChild("ClaimQuest")

-- [HÀM 1: TẠO NHIỆM VỤ MỚI - ĐÃ CẬP NHẬT VÀNG & BẠC]
local function generateQuestData(tier)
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

	-- Tính toán ngẫu nhiên cả hai loại phần thưởng dựa trên Config mới
	local randomSilver = math.random(config.SilverMin, config.SilverMax)
	local randomGold = math.random(config.GoldMin, config.GoldMax)

	return {
		Requirements = selectedItems,
		SilverReward = randomSilver,
		GoldReward = randomGold,
		Tier = tier
	}
end

-- [HÀM 2: CẬP NHẬT DỮ LIỆU VÀO PLAYER - ĐÃ CẬP NHẬT THAY ĐỔI TRƯỜNG VALUE]
local function applyQuestToPlayer(player, slotIndex, questData)
	local qFolder = player.Quests:FindFirstChild("Quest"..slotIndex)
	if not qFolder then return end

	-- Cập nhật giá trị vào 2 Object lưu trữ tương ứng trong Folder của người chơi
	if qFolder:FindFirstChild("SilverReward") then
		qFolder.SilverReward.Value = questData.SilverReward
	end
	if qFolder:FindFirstChild("GoldReward") then
		qFolder.GoldReward.Value = questData.GoldReward
	end

	qFolder.Tier.Value = questData.Tier

	local reqFolder = qFolder.Requirements
	reqFolder:ClearAllChildren()

	for _, item in pairs(questData.Requirements) do
		local val = Instance.new("IntValue", reqFolder)
		val.Name = item.Name
		val.Value = item.Amount
	end
end

-- [HÀM GLOBAL: HỖ TRỢ ADMIN RESET QUEST]
_G.RefreshQuest = function(player, slotIndex)
	local qFolder = player.Quests:FindFirstChild("Quest"..slotIndex)
	if qFolder then
		local currentTier = qFolder.Tier.Value
		local newQuestData = generateQuestData(currentTier)
		applyQuestToPlayer(player, slotIndex, newQuestData)
		return true
	end
	return false
end

-- [HÀM 3: XỬ LÝ NHẬN THƯỞNG - CỘNG ĐỒNG THỜI VÀNG VÀ BẠC]
ClaimQuestEvent.OnServerEvent:Connect(function(player, slotIndex)
	local qFolder = player.Quests:FindFirstChild("Quest"..slotIndex)
	if not qFolder then return end

	local inventory = player:WaitForChild("Inventory")
	local reqFolder = qFolder.Requirements

	-- Kiểm tra điều kiện đủ nông sản
	local canClaim = true
	for _, req in pairs(reqFolder:GetChildren()) do
		if not inventory:FindFirstChild(req.Name) or inventory[req.Name].Value < req.Value then
			canClaim = false
			break
		end
	end

	if canClaim then
		-- 1. Trừ nông sản trong kho đồ người chơi
		for _, req in pairs(reqFolder:GetChildren()) do
			inventory[req.Name].Value -= req.Value
		end

		-- 2. Thực hiện cộng đồng thời Bạc và Vàng vào leaderstats
		local silverAdded = 0
		local goldAdded = 0

		if qFolder:FindFirstChild("SilverReward") and player.leaderstats:FindFirstChild("Silver") then
			player.leaderstats.Silver.Value += qFolder.SilverReward.Value
			silverAdded = qFolder.SilverReward.Value
		end

		if qFolder:FindFirstChild("GoldReward") and player.leaderstats:FindFirstChild("Gold") then
			player.leaderstats.Gold.Value += qFolder.GoldReward.Value
			goldAdded = qFolder.GoldReward.Value
		end

		-- 3. Làm mới nhiệm vụ ở slot hiện tại
		_G.RefreshQuest(player, slotIndex)

		print("✅ " .. player.Name .. " hoàn thành Quest Slot " .. slotIndex .. " | Nhận: " .. silverAdded .. " Bạc & " .. goldAdded .. " Vàng")
	else
		warn("❌ " .. player.Name .. " không đủ nông sản để hoàn thành nhiệm vụ!")
	end
end)