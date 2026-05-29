local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlantConfig = require(ReplicatedStorage:WaitForChild("PlantConfig"))

local player = Players.LocalPlayer
local inventory = player:WaitForChild("Inventory")
-- Đảm bảo đợi folder MaxStorageValues được tạo từ DataManager
local maxFolder = inventory:WaitForChild("MaxStorageValues")

local mainFrame = script.Parent:WaitForChild("MainFrame")
local itemContainer = mainFrame:WaitForChild("ItemContainer") 
local template = itemContainer:WaitForChild("ItemTemplate")

local POSITION_HIDDEN = UDim2.new(0.5, 0, 1.5, 0)
local POSITION_CENTER = UDim2.new(0.5, 0, 0.5, 0) 
local TWEEN_TIME = 0.5
local isOpen = false

-- ==========================================
-- 1. HÀM CẬP NHẬT HIỂN THỊ ITEM
-- ==========================================
local function updateItemDisplay(itemUI, produceName)
	local itemValueObj = inventory:FindFirstChild(produceName)
	local maxValObj = maxFolder:FindFirstChild(produceName)

	-- Tìm config tương ứng với ProduceName để lấy Icon
	local config = nil
	for _, v in pairs(PlantConfig) do
		if type(v) == "table" and v.ProduceName == produceName then 
			config = v 
			break 
		end
	end

	if config and itemValueObj and maxValObj then
		-- Cập nhật Icon
		if itemUI:FindFirstChild("ImageLabel") then
			itemUI.ImageLabel.Image = config.Icon
		end

		-- Cập nhật nhãn số lượng theo định dạng: x5 (5/20) hoặc (0/20)
		local label = itemUI:FindFirstChild("AmountLabel")
		if label then
			local current = itemValueObj.Value
			local max = maxValObj.Value

			if current > 0 then
				label.Text = "x" .. current .. " (" .. current .. "/" .. max .. ")"
			else
				label.Text = "(" .. current .. "/" .. max .. ")"
			end

			-- Đổi màu chữ sang đỏ nếu kho của loại cây đó đã đầy
			if current >= max then
				label.TextColor3 = Color3.fromRGB(255, 60, 60) -- Màu đỏ cảnh báo
			else
				label.TextColor3 = Color3.fromRGB(255, 255, 255) -- Màu trắng bình thường
			end
		end
	end
end

-- ==========================================
-- 2. KHỞI TẠO GIAO DIỆN KHI VÀO GAME
-- ==========================================
local function initializeUI()
	-- Xóa các item cũ trong container (tránh trùng lặp khi reset UI)
	for _, child in pairs(itemContainer:GetChildren()) do
		if child:IsA("Frame") and child.Name ~= "ItemTemplate" then 
			child:Destroy() 
		end
	end

	local addedProduces = {}

	-- Duyệt PlantConfig để tạo các ô chứa vật phẩm
	for _, config in pairs(PlantConfig) do
		if type(config) == "table" and config.ProduceName then 
			local pName = config.ProduceName

			-- Tránh tạo 2 ô cho cùng 1 loại ProduceName (nếu nhiều cây ra cùng 1 quả)
			if not addedProduces[pName] then
				addedProduces[pName] = true

				local itemUI = template:Clone()
				itemUI.Name = pName
				itemUI.Parent = itemContainer 
				itemUI.Visible = true

				-- Lắng nghe sự thay đổi của cả Số lượng và Giới hạn để cập nhật UI
				local valObj = inventory:WaitForChild(pName)
				local maxObj = maxFolder:WaitForChild(pName)

				valObj.Changed:Connect(function() updateItemDisplay(itemUI, pName) end)
				maxObj.Changed:Connect(function() updateItemDisplay(itemUI, pName) end)

				-- Cập nhật lần đầu
				updateItemDisplay(itemUI, pName)
			end 
		end
	end

	-- Ẩn template gốc
	template.Visible = false
end

-- Gọi hàm khởi tạo
initializeUI()

-- ==========================================
-- 3. LOGIC ĐÓNG/MỞ TÚI ĐỒ (TWEEN)
-- ==========================================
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

-- Phím tắt B để mở Inventory
UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and input.KeyCode == Enum.KeyCode.B then 
		toggleInventory() 
	end
end)

mainFrame.x.MouseButton1Click:Connect(function()
	toggleInventory()
end)	