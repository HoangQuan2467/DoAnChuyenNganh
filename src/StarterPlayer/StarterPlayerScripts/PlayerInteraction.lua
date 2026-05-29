local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Events = ReplicatedStorage:WaitForChild("Events")

local SoundManager = require(ReplicatedStorage:WaitForChild("SoundManager"))

-- Thiết lập để chuột không bị vướng bởi nhân vật
mouse.TargetFilter = player.Character

mouse.Button1Down:Connect(function()
	local target = mouse.Target
	if not target then return end

	local slotPart = nil
	local slotNumber = nil

	-- 1. TÌM Ô ĐẤT (SLOT PART) BẰNG CÁCH TRUY NGƯỢC CHA
	local current = target
	while current and current ~= workspace do
		local n = tonumber(current.Name)
		if n then
			slotNumber = n
			slotPart = current
			break
		end
		current = current.Parent
	end

	-- 2. NẾU TÌM THẤY Ô ĐẤT VÀ KIỂM TRA CHỦ SỞ HỮU
	if slotPart and slotNumber then
		local plotModel = slotPart.Parent

		if plotModel:GetAttribute("Owner") == player.Name then

			-- =========================================================================
			-- 🔥 ĐOẠN SỬA LỖI QUAN TRỌNG: KIỂM TRA Ô ĐẤT ĐÃ ĐƯỢC MỞ KHÓA CHƯA
			-- =========================================================================
			local unlockedSlotsList = player:FindFirstChild("UnlockedSlotsList")
			if not unlockedSlotsList or not unlockedSlotsList:FindFirstChild(tostring(slotNumber)) then
				print("❌ Ô đất số " .. slotNumber .. " đang bị khóa! Bạn cần mua ô này trước.")
				return -- Chặn đứng hành động, không cho chạy xuống lệnh trồng cây phía dưới
			end
			-- =========================================================================

			local plotData = player:FindFirstChild("ClaimedPlotData") or player:FindFirstChild("ManorPlotData")
			if not plotData then return end

			local slot = plotData:FindFirstChild("Slot" .. slotNumber)
			if not slot then return end

			local character = player.Character
			local holdingTool = character and character:FindFirstChildOfClass("Tool")

			-- 3. PHÂN LOẠI HÀNH ĐỘNG
			if slot.PlantName.Value == "" then
				-- --- TRỒNG CÂY ---
				if holdingTool then
					-- Gửi yêu cầu trồng cây lên Server
					Events.PlantRequest:FireServer(plotModel, slotNumber, holdingTool.Name)
					SoundManager.PlaySFX("Planting")
				else
					print("Bạn cần cầm hạt giống trên tay!")
				end
			else
				-- --- XỬ LÝ KHI Ô ĐẤT ĐÃ CÓ CÂY ---

				-- Trường hợp 1: Đang cầm Bình tưới
				if holdingTool and string.find(holdingTool.Name, "Can") then
					-- Không làm gì ở đây để script 'wateringcan' tự xử lý FireServer(WaterPlantEvent)
					return 

						-- Trường hợp 2: Đang cầm Liềm
				elseif holdingTool and string.find(holdingTool.Name, "Sickle") then
					-- CHỈ FireServer khi chắc chắn đang cầm Liềm
					Events.HarvestRequest:FireServer(plotModel, slotNumber)
					SoundManager.PlaySFX("Harvest")

					-- Trường hợp 3: Tay không hoặc cầm vật phẩm khác
				else
					-- Tuyệt đối KHÔNG FireServer bất cứ thứ gì ở đây
					print("Bạn cần cầm Liềm (Sickle) để thu hoạch!")
				end
			end
		end
	end
end)