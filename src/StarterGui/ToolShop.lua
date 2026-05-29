local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ToolConfig = require(ReplicatedStorage:WaitForChild("ToolConfig"))

-- Remote Events
local Events = ReplicatedStorage:WaitForChild("Events")
local BuyEvent = Events:WaitForChild("BuyToolRequest")
local EquipEvent = Events:WaitForChild("EquipToolRequest")

local Player = game.Players.LocalPlayer
local MainFrame = script.Parent:WaitForChild("MainFrame")
local InfoFrame = MainFrame:WaitForChild("InfoFrame")
local Template = script.Parent:WaitForChild("Template")

-- Cấu hình Tween
local POSITION_HIDDEN = UDim2.new(0.5, 0, 1.5, 0)
local POSITION_CENTER = UDim2.new(0.5, 0, 0.5, 0) 
local TWEEN_TIME = 0.5
local isOpen = false

local selectedTool = nil 
local PlayerLevel = Player:WaitForChild("leaderstats"):WaitForChild("Level")

-- Thiết lập ban đầu
MainFrame.Position = POSITION_HIDDEN
MainFrame.Visible = false
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)

-- ==========================================
-- HÀM KIỂM TRA TRẠNG THÁI
-- ==========================================

-- 1. Đã sở hữu (Nằm trong thư mục OwnedTools trên Server đã đồng bộ về Player)
local function isOwned(toolName)
	local ownedFolder = Player:FindFirstChild("OwnedTools")
	return ownedFolder and ownedFolder:FindFirstChild(toolName) ~= nil
end

-- 2. Đang trang bị (Nằm trong Backpack hoặc đang cầm trên tay Character)
local function isEquipped(toolName)
	if Player.Backpack:FindFirstChild(toolName) then return true end
	local character = Player.Character
	if character and character:FindFirstChild(toolName) then return true end
	return false
end

-- ==========================================
-- HÀM CẬP NHẬT GIAO DIỆN
-- ==========================================

local function updateInfoFrame(toolID)
	local config = ToolConfig[toolID]
	if not config then return end

	selectedTool = toolID
	InfoFrame.image.Image = config.Image or ""
	InfoFrame.ToolName.Text = config.Name or toolID
	InfoFrame.Description.Text = config.Description or ""

	local buyButton = InfoFrame.BuyButton
	local textLabel = buyButton:FindFirstChildOfClass("TextLabel") or buyButton

	-- KIỂM TRA ĐIỀU KIỆN CẤP ĐỘ (LOCKED)
	local isLocked = (config.LevelRequired or 0) > PlayerLevel.Value

	if isLocked then
		-- TRẠNG THÁI 0: CHƯA MỞ KHÓA
		textLabel.Text = "LOCKED"
		buyButton.BackgroundColor3 = Color3.fromRGB(170, 0, 0) -- Màu đỏ tối
		InfoFrame.BuyPrice.Text = "Required Level: " .. config.LevelRequired
		buyButton.AutoButtonColor = false -- Tắt hiệu ứng đổi màu khi di chuột
		InfoFrame.Description.Text = ""
	elseif isEquipped(toolID) then
		-- TRẠNG THÁI 1: ĐANG TRANG BỊ
		textLabel.Text = "EQUIPPED"
		buyButton.BackgroundColor3 = Color3.fromRGB(150, 150, 150) -- Màu xám
		buyButton.AutoButtonColor = true
		InfoFrame.image.Image = config.Image
		InfoFrame.image.Visible = true
		InfoFrame.ToolName.Text = config.Name or toolID
		InfoFrame.BuyPrice.Text = "Giá: " .. (config.Price or 0) .. " Silver"
		InfoFrame.Description.Text = config.Description or ""
	elseif isOwned(toolID) then
		-- TRẠNG THÁI 2: ĐÃ SỞ HỮU (CHƯA CẦM)
		textLabel.Text = "EQUIP"
		buyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255) -- Màu xanh dương
		buyButton.AutoButtonColor = true
		InfoFrame.image.Image = config.Image
		InfoFrame.image.Visible = true
		InfoFrame.ToolName.Text = config.Name or toolID
		InfoFrame.Description.Text = config.Description or ""
	else
		-- TRẠNG THÁI 3: CHƯA SỞ HỮU
		textLabel.Text = "BUY"
		buyButton.BackgroundColor3 = Color3.fromRGB(85, 170, 0) -- Màu xanh lá
		InfoFrame.BuyPrice.Text = "Price: " .. (config.Price or 0) .. " Silver"
		buyButton.AutoButtonColor = true
		InfoFrame.image.Image = config.Image
		InfoFrame.image.Visible = true
		InfoFrame.ToolName.Text = config.Name or toolID
		InfoFrame.BuyPrice.Text = "Giá: " .. (config.Price or 0) .. " Silver"
		InfoFrame.Description.Text = config.Description or ""
	end
end

local function refreshShop()
	for _, frame in pairs({MainFrame.SickleFrame, MainFrame.CanFrame}) do
		for _, child in pairs(frame:GetChildren()) do
			if child:IsA("ImageButton") or child:IsA("GuiButton") then child:Destroy() end
		end
	end

	local sortedTools = {}
	for toolID, config in pairs(ToolConfig) do
		table.insert(sortedTools, {ID = toolID, Config = config})
	end

	table.sort(sortedTools, function(a, b)
		return (a.Config.LevelRequired or 0) < (b.Config.LevelRequired or 0)
	end)

	for index, item in ipairs(sortedTools) do
		local toolID = item.ID
		local config = item.Config
		local clone = Template:Clone()

		clone.Name = toolID
		clone.Image = config.Image or ""
		clone.Visible = true
		clone.LayoutOrder = index 

		-- Kiểm tra khóa Level
		local isLocked = (config.LevelRequired or 0) > PlayerLevel.Value
		if clone:FindFirstChild("LockIcon") then
			clone.LockIcon.Visible = isLocked
		end

		clone.ImageColor3 = isLocked and Color3.fromRGB(100, 100, 100) or Color3.new(1, 1, 1)

		-- Phân loại vào Frame
		if config.Type == "Sickle" then
			clone.Parent = MainFrame.SickleFrame
		else
			clone.Parent = MainFrame.CanFrame
		end

		clone.MouseButton1Click:Connect(function()
			updateInfoFrame(toolID)
		end)
	end
end

-- ==========================================
-- SỰ KIỆN NÚT MUA / TRANG BỊ
-- ==========================================

InfoFrame.BuyButton.MouseButton1Click:Connect(function()
	if not selectedTool then return end

	local config = ToolConfig[selectedTool]
	-- Chặn nếu chưa đủ Level
	if config and (config.LevelRequired or 0) > PlayerLevel.Value then
		print("You need a higher level to unlock this!")
		return 
	end

	if isEquipped(selectedTool) then
		-- Đã trang bị rồi thì không làm gì
	elseif isOwned(selectedTool) then
		-- Đã sở hữu -> Gửi yêu cầu Trang bị
		EquipEvent:FireServer(selectedTool)
	else
		-- Chưa sở hữu -> Gửi yêu cầu Mua
		BuyEvent:FireServer(selectedTool)
	end

	task.wait(0.2)
	updateInfoFrame(selectedTool)
end)

-- ==========================================
-- ĐIỀU KHIỂN ĐÓNG MỞ & TAB
-- ==========================================

local function toggleShop()
	isOpen = not isOpen
	if isOpen then
		refreshShop() -- Refresh mỗi khi mở để cập nhật trạng thái mới nhất
		MainFrame.Visible = true
		TweenService:Create(MainFrame, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = POSITION_CENTER}):Play()
	else
		local tween = TweenService:Create(MainFrame, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Position = POSITION_HIDDEN})
		tween:Play()
		tween.Completed:Connect(function() if not isOpen then MainFrame.Visible = false end end)
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.H then toggleShop() end
end)

MainFrame.TabButtons.SickleTab.MouseButton1Click:Connect(function()
	MainFrame.SickleFrame.Visible = true
	MainFrame.CanFrame.Visible = false
end)

MainFrame.TabButtons.CanTab.MouseButton1Click:Connect(function()
	MainFrame.SickleFrame.Visible = false
	MainFrame.CanFrame.Visible = true
end)

MainFrame.x.MouseButton1Click:Connect(function()
	toggleShop()
end)

-- Tự động cập nhật lại UI nếu túi đồ thay đổi (Trang bị/Tháo đồ)
Player.Backpack.ChildAdded:Connect(function() if selectedTool then updateInfoFrame(selectedTool) end end)
Player.Backpack.ChildRemoved:Connect(function() if selectedTool then updateInfoFrame(selectedTool) end end)

refreshShop()