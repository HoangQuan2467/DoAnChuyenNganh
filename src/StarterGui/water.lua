local player = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local toolConfig = require(ReplicatedStorage:WaitForChild("ToolConfig"))

local screenGui = script.Parent
local mainFrame = screenGui:WaitForChild("MainFrame")
local waterLabel = mainFrame:WaitForChild("WaterLabel")
local fillBar = mainFrame:WaitForChild("BarBackground"):WaitForChild("FillBar")

-- Chờ folder dữ liệu của người chơi xuất hiện
local equippedFolder = player:WaitForChild("EquippedTools")
local wateringVal = equippedFolder:WaitForChild("Watering")

local connection = nil

-- Hàm cập nhật UI dựa trên Attribute
local function updateUI(toolName)
	local config = toolConfig[toolName]
	if not config then return end

	local maxWater = config.MaxWater or 5

	local function refresh()
		-- Lấy giá trị nước hiện tại từ Attribute
		local currentWater = wateringVal:GetAttribute("CurrentWater") or 0

		-- Cập nhật chữ
		waterLabel.Text = "Lượng nước: " .. currentWater .. "/" .. maxWater

		-- Cập nhật thanh Bar
		local percentage = math.clamp(currentWater / maxWater, 0, 1)
		fillBar:TweenSize(UDim2.new(percentage, 0, 1, 0), "Out", "Quad", 0.3, true)
	end

	-- Ngắt kết nối cũ nếu có
	if connection then connection:Disconnect() end

	-- Lắng nghe sự thay đổi Attribute từ Server
	connection = wateringVal:GetAttributeChangedSignal("CurrentWater"):Connect(refresh)

	-- Cập nhật ngay lập tức khi vừa cầm bình lên
	refresh()
end

-- Hàm xử lý khi cầm/cất đồ
local function setupCharacter(character)
	character.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			-- Tìm config bằng vòng lặp (vì bạn đã đổi tên có dấu cách)
			local toolData = nil
			for _, data in pairs(toolConfig) do
				if data.Name == child.Name then
					toolData = data
					break
				end
			end

			if toolData and toolData.Type == "Can" then
				screenGui.Enabled = true
				updateUI(toolData.Name) -- Truyền Key/Name vào để lấy MaxWater
			end
		end
	end)

	character.ChildRemoved:Connect(function(child)
		if child:IsA("Tool") then
			-- Tắt UI khi cất bất cứ thứ gì (hoặc kiểm tra nếu là bình tưới)
			screenGui.Enabled = false
			if connection then 
				connection:Disconnect() 
				connection = nil
			end
		end
	end)
end

-- Khởi tạo ban đầu
if player.Character then
	setupCharacter(player.Character)
end

player.CharacterAdded:Connect(function(newCharacter)
	setupCharacter(newCharacter)
end)