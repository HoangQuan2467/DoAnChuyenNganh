local QuestConfig = {
	["Tier1"] = {
		Pool = {"Cabbage"}, 
		ItemsCount = 1, -- Tier 1 chỉ yêu cầu 1 loại
		MinAmount = 5, MaxAmount = 8,

		-- Phần thưởng Tier 1 (Nhiều Bạc, Ít Vàng)
		SilverMin = 50, SilverMax = 75,
		GoldMin = 7, GoldMax = 12
	},
	["Tier2"] = {
		Pool = {"Carrot", "Tomato", "Wheat", "Corn"}, 
		ItemsCount = 2, -- Tier 2 yêu cầu 2 loại ngẫu nhiên
		MinAmount = 5, MaxAmount = 10,

		-- Phần thưởng Tier 2
		SilverMin = 100, SilverMax = 150,
		GoldMin = 15, GoldMax = 25
	},
	["Tier3"] = {
		Pool = {"Pumpkin", "WaterMelon"}, 
		ItemsCount = 1, -- Tier 3 yêu cầu 3 loại ngẫu nhiên
		MinAmount = 5, MaxAmount = 10,

		-- Phần thưởng Tier 3 (Nhiều Vàng và Bạc giá trị cao)
		SilverMin = 200, SilverMax = 300,
		GoldMin = 50, GoldMax = 75
	}
}
return QuestConfig