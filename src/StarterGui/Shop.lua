local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService") -- Thêm TweenService
local PlantConfig = require(ReplicatedStorage:WaitForChild("PlantConfig"))
local RemoteEvent = ReplicatedStorage.Events:WaitForChild("GetPlantTool")

local Player = game.Players.LocalPlayer
local MainFrame = script.Parent:WaitForChild("MainFrame")
local InfoFrame = MainFrame:WaitForChild("InfoFrame")
local Template = script.Parent:WaitForChild("Template")

-- Cấu hình Tween tương tự InventoryGUI của bạn
local POSITION_HIDDEN = UDim2.new(0.5, 0, 1.5, 0)
local POSITION_CENTER = UDim2.new(0.5, 0, 0.5, 0) 
local TWEEN_TIME = 0.5
local isOpen = false

local selectedPlant = nil 

local PlayerLevel = Player:WaitForChild("leaderstats"):WaitForChild("Level")

-- Đặt trạng thái ban đầu cho MainFrame
MainFrame.Position = POSITION_HIDDEN
MainFrame.Visible = false
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)

-- 1. HÀM ĐÓNG/MỞ CÓ TWEEN
local function toggleShop()
	isOpen = not isOpen
	if isOpen then
		MainFrame.Visible = true
		TweenService:Create(MainFrame, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = POSITION_CENTER}):Play()
	else
		local tween = TweenService:Create(MainFrame, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Position = POSITION_HIDDEN})
		tween:Play()
		tween.Completed:Connect(function() 
			if not isOpen then MainFrame.Visible = false end 
		end)
	end
end

local currentSeason = ReplicatedStorage:WaitForChild("CurrentSeason")
-- Hàm kiểm tra mùa (Hỗ trợ cả trường hợp cây mọc nhiều mùa)
local function checkInSeason(plantConfig)
	local s = currentSeason.Value
	if not plantConfig.Season then return true end -- Nếu không ghi mùa thì mặc định mùa nào cũng được

	if type(plantConfig.Season) == "table" then
		return table.find(plantConfig.Season, s) ~= nil
	else
		return plantConfig.Season == s or plantConfig.Season == "All"
	end
end

-- 2. HÀM TẠO CÁC Ô CÂY TRỒNG (Giữ nguyên logic của bạn)
local function refreshShop()
	-- Xóa nội dung cũ
	for _, frame in pairs({MainFrame.CropFrame, MainFrame.TreeFrame}) do
		for _, child in pairs(frame:GetChildren()) do
			if child:IsA("ImageButton") or child:IsA("GuiButton") then child:Destroy() end
		end
	end

	-- 1. CHUYỂN DỮ LIỆU SANG BẢNG ĐỂ SẮP XẾP THEO CẤP ĐỘ
	local sortedItems = {}
	for plantID, config in pairs(PlantConfig) do
		if type(config) == "table" and config.Time then
			-- FIX: Tạo một bảng mới chứa thông tin để không làm hỏng PlantConfig gốc
			table.insert(sortedItems, {
				ID = plantID,
				Config = config,
				LevelRequired = config.LevelRequired or 0
			})
		end
	end

	-- Sắp xếp dựa trên LevelRequired
	table.sort(sortedItems, function(a, b)
		return a.LevelRequired < b.LevelRequired
	end)

	-- 2. TẠO CÁC Ô VẬT PHẨM ĐÃ SẮP XẾP
	for index, item in ipairs(sortedItems) do
		local plantID = item.ID
		local config = item.Config -- Truy xuất ngược lại config gốc

		local clone = Template:Clone()
		-- FIX: Đặt tên có tiền tố số để hỗ trợ sắp xếp theo Name nếu LayoutOrder lỗi
		clone.Name = string.format("%03d_%s", index, plantID)
		clone.Image = config.Icon or ""
		clone.Visible = true

		-- FIX: Ép LayoutOrder theo thứ tự đã sắp xếp
		clone.LayoutOrder = index 

		-- KIỂM TRA ĐIỀU KIỆN MỞ KHÓA
		local isLocked = (config.LevelRequired or 0) > PlayerLevel.Value
		local inSeason = checkInSeason(config)

		-- FIX: Xử lý hiển thị LockIcon
		local lockIcon = clone:FindFirstChild("LockIcon")
		if lockIcon then
			lockIcon.Visible = isLocked
			lockIcon.ZIndex = clone.ZIndex + 10 -- Đảm bảo hiện lên trên cùng
		
		end

		-- HIỂN THỊ VISUAL DỰA TRÊN TRẠNG THÁI
		if isLocked then
			clone.ImageColor3 = Color3.fromRGB(40, 40, 40) -- Tối hơn để nhận biết bị khóa
			clone.BackgroundTransparency = 0.5
		elseif not inSeason then
			clone.ImageColor3 = Color3.fromRGB(120, 120, 120)
			clone.BackgroundTransparency = 0.7
		else
			clone.ImageColor3 = Color3.new(1, 1, 1)
			clone.BackgroundTransparency = 0.2
		end

		clone.Parent = config.IsTree and MainFrame.TreeFrame or MainFrame.CropFrame

		-- SỰ KIỆN CLICK
		clone.MouseButton1Click:Connect(function()
			-- 1. CHẶN HÀNH ĐỘNG NẾU ĐANG BỊ KHÓA
			if isLocked then
				print("🔒 Ô này đang bị khóa! Cấp yêu cầu: " .. (config.LevelRequired or 0))

				-- (Tùy chọn) Hiển thị thông báo nhanh lên InfoFrame để người chơi biết
				InfoFrame.cropimage.Visible = false
				InfoFrame.PlantName.Text = "CHƯA MỞ KHÓA"
				InfoFrame.BuyPrice.Text = "Yêu cầu Cấp: " .. (config.LevelRequired or 0)
				InfoFrame.Reward.Text = ""
				InfoFrame.Time.Text = ""
				InfoFrame.BuyButton.Visible = false

				return -- Dừng hàm tại đây, không cho phép chọn cây hay hiện nút mua
			end

			-- 2. NẾU KHÔNG KHÓA, TIẾP TỤC LOGIC HIỂN THỊ THÔNG TIN
			selectedPlant = plantID

			InfoFrame.cropimage.Image = config.Icon
			InfoFrame.cropimage.Visible = true
			InfoFrame.PlantName.Text = "" .. (config.ProduceName or plantID)
			InfoFrame.BuyPrice.Text = "Giá mua: " .. (config.BuyPrice or 0) .. " Silver"
			InfoFrame.Reward.Text = "Giá bán: " .. (config.RewardSilver or 0) .. " Silver"
			InfoFrame.Time.Text = "Thời gian: " .. (config.Time/60) .. " Phút"

			if InfoFrame:FindFirstChild("LevelText") then
				InfoFrame.LevelText.Text = "Cấp yêu cầu: " .. (config.LevelRequired or 0)
			end

			-- LOGIC NÚT MUA
			if not inSeason then
				InfoFrame.BuyButton.Visible = false
				print("🚫 Trái mùa!")
			else
				InfoFrame.BuyButton.Visible = true
				InfoFrame.BuyButton.TextLabel.Text = "MUA HẠT GIỐNG"
				InfoFrame.BuyButton.BackgroundColor3 = Color3.fromRGB(85, 170, 0)
			end
		end)
	end
end

-- 3. SỰ KIỆN NÚT MUA (XÁC NHẬN LẤY TOOL)
InfoFrame.BuyButton.MouseButton1Click:Connect(function()
	if selectedPlant then
		-- Gửi yêu cầu mua đến Server
		RemoteEvent:FireServer(selectedPlant)

		-- Sau khi mua xong, xóa lựa chọn hiện tại để reset InfoFrame
		selectedPlant = nil 
		InfoFrame.BuyButton.Visible = false
		InfoFrame.cropimage.Visible = false
		InfoFrame.PlantName.Text = "CHỌN CÂY TRỒNG"

		toggleShop() 
		print("Đã gửi yêu cầu lấy hạt giống")
	end
end)

-- 4. ĐÓNG/MỞ VÀ CHUYỂN TAB
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.G then 
		toggleShop() 
	end
end)

MainFrame.TabButtons.CropTab.MouseButton1Click:Connect(function()
	MainFrame.CropFrame.Visible = true
	MainFrame.TreeFrame.Visible = false
end)

MainFrame.TabButtons.TreeTab.MouseButton1Click:Connect(function()
	MainFrame.CropFrame.Visible = false
	MainFrame.TreeFrame.Visible = true
end)

MainFrame.x.MouseButton1Click:Connect(function()
	toggleShop()
end)

currentSeason.Changed:Connect(function()
	print("🌙 Mùa đã đổi, đang cập nhật lại cửa hàng...")
	refreshShop()
	-- Nếu đang chọn một cây mà cây đó bị trái mùa sau khi đổi, ẩn nút mua luôn
	if selectedPlant and not checkInSeason(PlantConfig[selectedPlant]) then
		InfoFrame.BuyButton.Visible = false
	end
end)


PlayerLevel.Changed:Connect(function()
	print("✨ Bạn đã lên cấp, cập nhật danh sách mở khóa!")
	refreshShop()
end)

refreshShop()