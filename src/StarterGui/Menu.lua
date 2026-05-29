local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- 1. CẤU HÌNH VỊ TRÍ
local POSITION_HIDDEN = UDim2.new(0.5, 0, 1.5, 0)
local DEFAULT_CENTER = UDim2.new(0.5, 0, 0.5, 0)
local QUEST_CENTER = UDim2.new(0.4, 0, 0.25, 0) -- Vị trí riêng cho Quest

-- 2. KHAI BÁO ĐƯỜNG DẪN VÀ VỊ TRÍ ĐÍCH
local pages = {
	["Inventory"] = {Frame = playerGui:WaitForChild("InventoryGui"):WaitForChild("MainFrame"), Target = DEFAULT_CENTER},
	["SeedShop"]  = {Frame = playerGui:WaitForChild("ShopGui"):WaitForChild("MainFrame"), Target = DEFAULT_CENTER},
	["ToolShop"]  = {Frame = playerGui:WaitForChild("ToolShopGui"):WaitForChild("MainFrame"), Target = DEFAULT_CENTER},
	["Quest"]     = {Frame = playerGui:WaitForChild("QuestGui"):WaitForChild("MainFrame"), Target = QUEST_CENTER},
}

local menuGui = script.Parent
local mainFrame = menuGui:WaitForChild("MainFrame")
local buttons = {
	["Inventory"] = mainFrame:WaitForChild("InventoryBtn"),
	["SeedShop"]  = mainFrame:WaitForChild("SeedShopBtn"),
	["ToolShop"]  = mainFrame:WaitForChild("ToolShopBtn"),
	["Quest"]     = mainFrame:WaitForChild("QuestBtn"),
}

local TWEEN_TIME = 0.5
local tweenInfoOut = TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local tweenInfoIn = TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

-- 3. HÀM ĐÓNG TẤT CẢ TRANG CON
local function closeAllPages()
	for _, data in pairs(pages) do
		local frame = data.Frame
		if frame.Visible then
			local tween = TweenService:Create(frame, tweenInfoIn, {Position = POSITION_HIDDEN})
			tween:Play()
			tween.Completed:Connect(function()
				if frame.Position == POSITION_HIDDEN then frame.Visible = false end
			end)
		end
	end
end

-- 4. HÀM MỞ/ĐÓNG TRANG CỤ THỂ
local function togglePage(targetName)
	local pageData = pages[targetName]
	if not pageData then return end

	local targetFrame = pageData.Frame
	local targetPos = pageData.Target -- Lấy vị trí center riêng từ bảng cấu trúc

	-- Nếu bấm vào trang đang mở thì đóng nó lại
	if targetFrame.Visible and targetFrame.Position == targetPos then
		local tween = TweenService:Create(targetFrame, tweenInfoIn, {Position = POSITION_HIDDEN})
		tween:Play()
		tween.Completed:Connect(function() targetFrame.Visible = false end)
		return
	end

	-- Nếu mở trang mới
	mainFrame.Visible = false 
	closeAllPages()

	targetFrame.Visible = true
	targetFrame.Position = POSITION_HIDDEN 
	TweenService:Create(targetFrame, tweenInfoOut, {Position = targetPos}):Play()
end

-- 5. HÀM MỞ/ĐÓNG MENU CHÍNH (PHÍM M)
local function toggleMainMenu()
	if mainFrame.Visible then
		mainFrame.Visible = false
	else
		closeAllPages()
		mainFrame.Visible = true
	end
end

-- 6. KẾT NỐI
for name, btn in pairs(buttons) do
	btn.MouseButton1Click:Connect(function()
		togglePage(name)
	end)
end

local MenuBtn = menuGui.MenuBtn

MenuBtn.MouseButton1Click:Connect(function()
	toggleMainMenu()
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.M then
		toggleMainMenu()
	end
end)