local PlotUtils = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlantConfig = require(ReplicatedStorage:WaitForChild("PlantConfig"))

-- =========================================================================
-- 1. HÀM CẬP NHẬT TRỰC QUAN KHU ĐẤT (Đã sửa lỗi mở khóa tự do)
-- =========================================================================
function PlotUtils.updatePlotVisuals(player, plotModel)
	-- Tìm Folder danh sách ô đất đã mở khóa tự do của người chơi
	local unlockedSlotsList = player:FindFirstChild("UnlockedSlotsList")
	if not unlockedSlotsList then 
		warn("[PlotUtils] Không tìm thấy UnlockedSlotsList của người chơi: " .. player.Name)
		return 
	end

	-- Quét qua toàn bộ số ô đất (Theo code của bạn là 35 ô)
	for i = 1, 35 do
		local slotPart = plotModel:FindFirstChild(tostring(i), true)
		if slotPart then
			local fence = slotPart:FindFirstChild("Fence")
			local unlockPart = slotPart:FindFirstChild("UnlockPart")

			-- 🔥 ĐOẠN ĐIỀU CHỈNH CHÍNH: Ô nào có tên trong danh sách thì coi như đã mở khóa
			local isUnlocked = unlockedSlotsList:FindFirstChild(tostring(i)) ~= nil

			-- Xử lý Hàng rào (Nếu đã mở khóa -> Ẩn hàng rào [Transparency = 1, CanCollide = false])
			if fence then
				if fence:IsA("BasePart") then
					fence.Transparency = isUnlocked and 1 or 0
					fence.CanCollide = not isUnlocked
				end
				for _, part in pairs(fence:GetDescendants()) do
					if part:IsA("BasePart") then
						part.Transparency = isUnlocked and 1 or 0
						part.CanCollide = not isUnlocked
					end
				end
			end

			-- Xử lý Nút/Biển mở khóa (Nếu đã mở khóa -> Ẩn đi và tắt ProximityPrompt)
			if unlockPart then
				-- 1. Ép bản thân UnlockPart luôn tàng hình 100% để ẩn đi theo thiết kế của bạn
				if unlockPart:IsA("BasePart") then
					unlockPart.Transparency = 1
					unlockPart.CanCollide = false
				end

				-- 2. Quét các phần tử con bên trong
				for _, part in pairs(unlockPart:GetDescendants()) do
					if part:IsA("BasePart") then
						part.Transparency = 1 -- Giữ cho các mô hình nút/biển luôn ẩn đi
						part.CanCollide = false
					elseif part:IsA("ProximityPrompt") then
						-- 🔥 CHỈ BẬT CHỨC NĂNG BẤM: Nếu ô đất CHƯA mở khóa (not isUnlocked) thì Enabled = true
						part.Enabled = not isUnlocked
					end
				end
			end
		end
	end
end

-- =========================================================================
-- 2. HÀM SPAWN MÔ HÌNH CÂY TRỒNG (Giữ nguyên logic gốc tối ưu)
-- =========================================================================
function PlotUtils.spawnPlantModel(parentPart, plantName, stage)
	-- Xóa model cũ nếu có
	local oldVisual = parentPart:FindFirstChild("PlantVisual")
	if oldVisual then oldVisual:Destroy() end

	if stage == 0 or not stage or plantName == "" then return end

	local config = PlantConfig[plantName]
	if not config then return end

	local folderName = config.ModelName or plantName
	local modelName = folderName .. tostring(stage)

	local plantModelsFolder = ReplicatedStorage:FindFirstChild("PlantModels")
	if not plantModelsFolder then return end

	local specificPlantFolder = plantModelsFolder:FindFirstChild(folderName)
	if not specificPlantFolder then return end

	local modelTemplate = specificPlantFolder:FindFirstChild(modelName)

	if modelTemplate then
		local plantModel = modelTemplate:Clone()
		plantModel.Name = "PlantVisual"

		-- Thiết lập vị trí
		if plantModel:IsA("Model") then
			if not plantModel.PrimaryPart then
				plantModel.PrimaryPart = plantModel:FindFirstChildWhichIsA("BasePart")
			end
			plantModel:PivotTo(parentPart.CFrame * CFrame.new(0, 0.1, 0))
		else
			plantModel.CFrame = parentPart.CFrame * CFrame.new(0, (plantModel.Size.Y/2 ) + 0.1, 0)
		end

		-- Thiết lập thuộc tính vật lý
		local descendants = plantModel:IsA("Model") and plantModel:GetDescendants() or {plantModel}
		for _, obj in pairs(descendants) do
			if obj:IsA("BasePart") then
				obj.CanCollide = false
				obj.Anchored = true
			end
		end

		plantModel.Parent = parentPart
	end
end

return PlotUtils