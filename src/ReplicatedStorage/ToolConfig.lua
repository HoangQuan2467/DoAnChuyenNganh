local ToolConfig = {
	["Basic Sickle"] = {
		Type = "Sickle",
		Name = "Basic Sickle",
		LevelRequired = 1,
		Price = 1,
		SilverMultiplier = 1.0, -- Không tăng thêm tiền
		XPMultiplier = 1.0,     -- Không tăng thêm XP
		ExtraYield = 0,         -- Không tăng sản lượng
		Description = "+20% Havesting Silver\n+10% Havesting Exp\n +1 Havesting Crop",
		Image = "rbxassetid://136083439925534",
	},
	["Advance Sickle"] = {
		Type = "Sickle",
		Name = "Advance Sickle",
		LevelRequired = 2,
		Price = 500,
		SilverMultiplier = 1.2, -- Tăng 25% tiền
		XPMultiplier = 1.2,     -- Tăng 25% XP
		ExtraYield = 0,         -- Thu hoạch thêm 0 quả mỗi ô
		Description = "+20% Havesting Silver\n+10% Havesting Exp",
		Image = "rbxassetid://105553640705162",
	},
	["Scythe"] = {
		Type = "Sickle",
		Name = "Scythe",
		LevelRequired = 3,
		Price = 1000,
		SilverMultiplier = 1.5, -- X1.5 tiền
		XPMultiplier = 1.5,     -- X1.5 XP
		ExtraYield = 1,         -- Thu hoạch thêm 1 quả mỗi ô
		Description = "+20% Havesting Silver\n+10% Havesting Exp\n +1 Havesting Crop",
		Image = "rbxassetid://81081354456697",
	},
	
	["Advance Scythe"] = {
		Type = "Sickle",
		Name = "Advance Scythe",
		LevelRequired = 4,
		Price = 2500,
		SilverMultiplier = 2.0, -- X2 tiền
		XPMultiplier = 2.0,     -- X1.5 XP
		ExtraYield = 1,         -- Thu hoạch thêm 1 quả mỗi ô
		Description = "+20% Havesting Silver\n+10% Havesting Exp\n +1 Havesting Crop",
		Image = "rbxassetid://77717476857779",
	},
	
	-- --- NHÓM BÌNH TƯỚI (WATERING CANS) ---
	["Basic Can"] = {
		Type = "Can",
		Name = "Basic Can",
		LevelRequired = 1,
		Price = 1,
		MaxWater = 10,           -- Chứa tối đa 20 đơn vị nước
		WateringXP = 2,          -- XP nhận được mỗi lần tưới
		GrowthBoost = 0.1,      -- Giảm 10% tổng thời gian mọc mỗi lần tưới
		Description = "Bình tưới nhựa cũ",
		Image = "rbxassetid://134533773483579",
	},
	["Advance Can"] = {
		Type = "Can",
		Name = "Advance Can",
		LevelRequired = 1,
		Price = 1000,
		MaxWater = 25,          -- Chứa nhiều nước hơn, ít phải đi lấy nước
		WateringXP = 5,          -- Tăng XP khi tưới
		GrowthBoost = 0.3,      -- Giảm 30% thời gian (Cực kỳ hiệu quả)
		Description = "Bình tưới inox chuyên nghiệp",
		Image = "rbxassetid://97049320930430",
	}
}

return ToolConfig