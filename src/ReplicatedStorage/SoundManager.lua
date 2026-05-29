local SoundManager = {}

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local BGM_FOLDER = SoundService:WaitForChild("BGM")
local SFX_FOLDER = SoundService:WaitForChild("SFX")

local currentBGM = nil

-- 1. Hàm phát hiệu ứng âm thanh (SFX) ngắn
function SoundManager.PlaySFX(sfxName, volume)
	local sfx = SFX_FOLDER:FindFirstChild(sfxName)
	if sfx then
		-- Clone ra một bản sao để tránh việc nhiều người cùng phát một âm thanh bị đè nhau
		local soundClone = sfx:Clone()
		soundClone.Volume = volume or sfx.Volume
		soundClone.Parent = SoundService
		soundClone:Play()

		-- Tự động xóa sau khi phát xong để tránh rác bộ nhớ
		soundClone.Ended:Connect(function()
			soundClone:Destroy()
		end)
	else
		warn("Không tìm thấy âm thanh SFX: " .. sfxName)
	end
end

-- 2. Hàm chuyển đổi nhạc nền theo mùa (BGM) có hiệu ứng mờ dần (Fade)
function SoundManager.PlayBGM(seasonName)
	local targetBGM = BGM_FOLDER:FindFirstChild(seasonName .. "Theme")
	if not targetBGM then 
		warn("Không tìm thấy nhạc nền cho mùa: " .. seasonName)
		return 
	end
	if currentBGM == targetBGM then return end -- Nếu đang phát đúng bài thì bỏ qua

	-- Fade out nhạc cũ (Nếu có)
	if currentBGM and currentBGM.IsPlaying then
		local oldBGM = currentBGM
		local tweenOut = TweenService:Create(oldBGM, TweenInfo.new(1.5), {Volume = 0})
		tweenOut:Play()
		tweenOut.Completed:Connect(function()
			oldBGM:Stop()
		end)
	end

	-- Fade in nhạc mới
	currentBGM = targetBGM
	local targetVolume = currentBGM.Volume
	currentBGM.Volume = 0
	currentBGM:Play()

	local tweenIn = TweenService:Create(currentBGM, TweenInfo.new(1.5), {Volume = targetVolume})
	tweenIn:Play()
end

return SoundManager