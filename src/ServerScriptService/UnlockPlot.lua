local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlantConfig = require(ReplicatedStorage:WaitForChild("PlantConfig"))

-- Khởi tạo hoặc lấy RemoteFunction
local UnlockEvent = ReplicatedStorage:FindFirstChild("UnlockSlotRequest") or Instance.new("RemoteFunction", ReplicatedStorage)
UnlockEvent.Name = "UnlockSlotRequest"

local PlotUtils = require(ReplicatedStorage:WaitForChild("PlotUtils"))

-- Xử lý yêu cầu mở khóa từ Client
UnlockEvent.OnServerInvoke = function(player, slotNumber)
	-- Chuyển đổi slotNumber thành string để quản lý tên Object trong Folder
	local slotStr = tostring(slotNumber)

	-- 1. Tìm folder danh sách ô đã mở của người chơi
	local unlockedSlotsList = player:FindFirstChild("UnlockedSlotsList")
	if not unlockedSlotsList then
		return false, "Không tìm thấy dữ liệu ô đất của bạn!"
	end

	-- 2. KIỂM TRA XEM Ô NÀY ĐÃ MỞ CHƯA (Tránh việc người chơi bấm mua lại ô đã có)
	if unlockedSlotsList:FindFirstChild(slotStr) then
		return false, "Ô đất này đã được mở khóa từ trước!"
	end

	-- 3. Lấy cấu hình giá tiền cho ô cụ thể này
	local price = PlantConfig.UnlockPrices[slotNumber] or PlantConfig.UnlockPrices.Default
	local silver = player.leaderstats.Silver
	local gold = player.leaderstats.Gold

	-- 4. Kiểm tra điều kiện tài chính
	if silver.Value >= price.Silver and gold.Value >= price.Gold then
		-- 🔥 ĐOẠN SỬA ĐỔI: Bỏ qua kiểm tra thứ tự, trừ tiền và cấp quyền ngay lập tức
		silver.Value -= price.Silver
		gold.Value -= price.Gold

		-- Ghi nhận ô này đã mở bằng cách tạo một BoolValue mới trong danh sách
		local newSlotVal = Instance.new("BoolValue")
		newSlotVal.Name = slotStr
		newSlotVal.Value = true
		newSlotVal.Parent = unlockedSlotsList

		-- 5. CẬP NHẬT HIỂN THỊ NGAY LẬP TỨC CHO Ô ĐẤT
		local data = player:FindFirstChild("ClaimedPlotData")
		if data then
			local plotID = data.PlotID.Value
			local plotModel = workspace.Plots:FindFirstChild(plotID, true)

			if plotModel then
				-- Gọi hàm cập nhật hình ảnh khu đất
				-- ⚠️ Lưu ý: Bạn cần vào file PlotUtils sửa lại hàm updatePlotVisuals 
				-- sao cho nó kiểm tra bằng lệnh: unlockedSlotsList:FindFirstChild(tostring(i)) 
				-- thay vì so sánh i <= UnlockedSlots.Value cũ.
				PlotUtils.updatePlotVisuals(player, plotModel)
				print("✨ Server đã mở khóa và cập nhật trực quan cho ô tự do số: " .. slotNumber)
			end
		end

		return true, "Thành công!"
	end

	return false, "Không đủ tiền!"
end