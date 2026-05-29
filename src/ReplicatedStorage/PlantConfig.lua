local PlantConfig = {
	-- Thiết lập chung cho hệ thống
	Settings = {
		PlantingXP = 5,             -- XP khi trồng
		WateringXP = 2,             -- XP khi tưới
		BaseInventoryCapacity = 20, -- Sức chứa mặc định ở Lv1
		CapacityPerLevel = 5       -- Mỗi cấp tăng thêm 5 ô chứa
	},
	
	
	["Cabbage"] = {
		Time = 60,
		BuyPrice = 10,
		RewardSilver = 15,
		ProduceName = "Cabbage",
		XPReward = 5,             
		LevelRequired = 1,
		Season = {"Spring", "Summer", "Autumn", "Winter"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = false, -- Cây hoa màu (Ô 1-20)
		Icon = "rbxassetid://133829919479627",
		ModelName = "Cabbage",
	},
	["Carrot"] = {
		Time = 300, --300
		BuyPrice = 25,
		RewardSilver = 35,
		ProduceName = "Carrot",
		XPReward = 8,             
		LevelRequired = 2,
		Season = {"Spring", "Autumn"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = false, -- Cây hoa màu (Ô 1-20)
		Icon = "rbxassetid://76109982060365",
		ModelName = "Carrot",
	},
	["Tomato"] = {
		Time = 300, --300
		BuyPrice = 25,
		RewardSilver = 35,
		ProduceName = "Tomato",
		XPReward = 8,             
		LevelRequired = 2,
		Season = {"Summer", "Winter"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = false, -- Cây hoa màu (Ô 1-20)
		Icon = "rbxassetid://139849751232926",
		ModelName = "Tomato",
	},
	["Wheat"] = {
		Time = 1800,  --1800
		BuyPrice = 50,
		RewardSilver = 75,
		ProduceName = "Wheat",
		XPReward = 12,             
		LevelRequired = 2,
		Season = {"Spring", "Summer"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = false, -- Cây hoa màu (Ô 1-20)
		Icon = "rbxassetid://85478315748371",
		ModelName = "Wheat",
		
	},
	["Corn"] = {
		Time = 1800,  --1800
		BuyPrice = 50,
		RewardSilver = 75,
		ProduceName = "Corn",
		XPReward = 12,             
		LevelRequired = 2,
		Season = {"Autumn", "Winter"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = false, -- Cây hoa màu (Ô 1-20)
		Icon = "rbxassetid://84903278351566",
		ModelName = "Corn",
	},
	
	["WaterMelon"] = {
		Time = 7200, --7200
		BuyPrice = 100,
		RewardSilver = 150,
		XPReward = 25,             
		LevelRequired = 3,
		ProduceName = "WaterMelon",
		Season = {"Spring", "Summer", "Autumn", "Winter"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = false, -- Cây hoa màu (Ô 1-20)
		Icon = "rbxassetid://86297514555973",
		ModelName = "WaterMelon",
	},
	["Pumkin"] = {
		Time = 7200, --7200
		BuyPrice = 100,
		RewardSilver = 150,
		XPReward = 25,             
		LevelRequired = 3,
		ProduceName = "Pumkin",
		Season = {"Spring", "Summer", "Autumn", "Winter"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = false, -- Cây hoa màu (Ô 1-20)
		Icon = "rbxassetid://107105013055431",
		ModelName = "Pumkin",
	},

	

	-- THÊM CÁC LOẠI CÂY ĂN QUẢ MỚI (Dành cho ô 21-30)
	["Apple"] = {
		Time = 60,             -- 5 phút
		BuyPrice = 25,
		RewardSilver = 40,
		ProduceName = "Apple",
		XPReward = 5,             
		LevelRequired = 1,
		Season = {"Spring", "Summer", "Autumn", "Winter"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = true,          -- CÂY ĂN QUẢ (Bắt buộc ô 21-30)
		Icon = "rbxassetid://119135353300505",
		ModelName = "Apple",
	},

	["Orange"] = {
		Time = 300,             --300
		BuyPrice = 50,
		RewardSilver = 75,
		ProduceName = "Orange",
		XPReward = 8,             
		LevelRequired = 2,
		Season = {"Spring", "Summer"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = true,          -- CÂY ĂN QUẢ (Bắt buộc ô 21-30)
		Icon = "rbxassetid://123677920662334",
		ModelName = "Orange",
	},
	
	["Banana"] = {
		Time = 600, --600
		BuyPrice = 75,
		RewardSilver = 120,
		ProduceName = "Banana",
		XPReward = 12,             
		LevelRequired = 3,
		Season = {"Autumn", "Winter"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = true,          -- CÂY ĂN QUẢ (Bắt buộc ô 21-30)
		Icon = "rbxassetid://94475400369780",
		ModelName = "Banana",
	},
	
	["Bamboo"] = {
		Time = 1200,             -- 1200
		BuyPrice = 100,
		RewardSilver = 135,
		ProduceName = "Bamboo",
		XPReward = 25,             
		LevelRequired = 4,
		Season = {"Spring", "Summer", "Autumn", "Winter"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = true,          -- CÂY ĂN QUẢ (Bắt buộc ô 21-30)
		Icon = "rbxassetid://104978570792224",
		ModelName = "Bamboo",
	},
	
	["Coconut"] = {
		Time = 2880,             -- 2880
		BuyPrice = 150,
		RewardSilver = 200,
		ProduceName = "Coconut",
		XPReward = 50,             
		LevelRequired = 5,
		Season = {"Summer"},
		ProduceAmount = 1,
		DefaultMax = 20,
		IsTree = true,          -- CÂY ĂN QUẢ (Bắt buộc ô 21-30)
		Icon = "rbxassetid://134097080874743",
		ModelName = "Coconut",
	},
	
}

PlantConfig.UnlockPrices = {
	[11] = {Silver = 250, Gold = 25},
	[12] = {Silver = 250, Gold = 25},
	[13] = {Silver = 250, Gold = 25},
	[14] = {Silver = 250, Gold = 25},
	[15] = {Silver = 250, Gold = 25},
	[16] = {Silver = 500, Gold = 50},
	[17] = {Silver = 500, Gold = 50},
	[18] = {Silver = 500, Gold = 50},
	[19] = {Silver = 500, Gold = 50},
	[20] = {Silver = 500, Gold = 50},
	[21] = {Silver = 1000, Gold = 100},
	[22] = {Silver = 1000, Gold = 100},
	[23] = {Silver = 1000, Gold = 100},
	[24] = {Silver = 1000, Gold = 100},
	[25] = {Silver = 1000, Gold = 100},
	

	[28] = {Silver = 250, Gold = 25},
	[29] = {Silver = 250, Gold = 25},
	[30] = {Silver = 250, Gold = 25},
	[31] = {Silver = 500, Gold = 50},
	[32] = {Silver = 500, Gold = 50},
	[33] = {Silver = 500, Gold = 50},
	[34] = {Silver = 500, Gold = 50},
	[35] = {Silver = 500, Gold = 50},
	
	-- Tiếp tục cho đến ô 20...
	["Default"] = {Silver = 2000, Gold = 10} 
}

return PlantConfig