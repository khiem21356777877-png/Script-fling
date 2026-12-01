local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local targetPlayer = nil
local savedTargetUserId = nil
local lastHitboxPlayer = nil
local originalHitboxData = {}
local playerButtons = {}

local followDistance = 2.5
local maxSafeTeleportDist = 2500
local orbitSpeed = 4.5
local orbitAngle = 0
local isMinimized = false
local autoResetEnabled = true
local autoRagdollEnabled = true
local hitboxEnabled = false
local orbitAroundTarget = true -- Mặc định quay vòng quanh target như bản gốc
local scriptStopped = false

local masterEnabled = true
local hitboxSize = Vector3.new(10, 10, 10)
local attackDelay = 0.015
local swapDelay = 0.035
local hairPullDelay = 0.25
local ragdollCooldown = 0.8
local lastAttackTime = 0
local lastSwapTime = 0
local lastHairPullTime = 0
local lastRagdollTime = 0
local comboStep = 1

-- 1. TẠO GIAO DIỆN NHỎ GỌN, DỄ VUỐT
local oldGui = playerGui:FindFirstChild("TargetFollowGui")
if oldGui then
	oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TargetFollowGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local fullSize = UDim2.new(0, 186, 0, 314)
local miniSize = UDim2.new(0, 186, 0, 28)

local mainFrame = Instance.new("Frame")
mainFrame.Size = fullSize
mainFrame.Position = UDim2.new(1, -196, 0.5, -157)
mainFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 7)
uiCorner.Parent = mainFrame

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 28)
titleBar.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 7)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -30, 1, 0)
titleLabel.Position = UDim2.new(0, 8, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Baddies Fast"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 11
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 20, 0, 20)
toggleBtn.Position = UDim2.new(1, -24, 0, 4)
toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
toggleBtn.Text = "-"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 14
toggleBtn.Parent = titleBar

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 5)
toggleCorner.Parent = toggleBtn

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, 0, 1, -28)
contentFrame.Position = UDim2.new(0, 0, 0, 28)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

local masterToggleBtn = Instance.new("TextButton")
masterToggleBtn.Size = UDim2.new(0.46, 0, 0, 24)
masterToggleBtn.Position = UDim2.new(0.03, 0, 0, 4)
masterToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 155, 85)
masterToggleBtn.Text = "ON"
masterToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
masterToggleBtn.Font = Enum.Font.GothamBold
masterToggleBtn.TextSize = 11
masterToggleBtn.Parent = contentFrame

local masterCorner = Instance.new("UICorner")
masterCorner.CornerRadius = UDim.new(0, 5)
masterCorner.Parent = masterToggleBtn

local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.new(0.46, 0, 0, 24)
refreshBtn.Position = UDim2.new(0.51, 0, 0, 4)
refreshBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
refreshBtn.Text = "Refresh"
refreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.TextSize = 11
refreshBtn.Parent = contentFrame

local refCorner = Instance.new("UICorner")
refCorner.CornerRadius = UDim.new(0, 5)
refCorner.Parent = refreshBtn

local orbitToggleBtn = Instance.new("TextButton")
orbitToggleBtn.Size = UDim2.new(0.46, 0, 0, 22)
orbitToggleBtn.Position = UDim2.new(0.03, 0, 0, 31)
orbitToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 145, 175)
orbitToggleBtn.Text = "Quay quanh: ON"
orbitToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
orbitToggleBtn.Font = Enum.Font.GothamBold
orbitToggleBtn.TextSize = 10
orbitToggleBtn.Parent = contentFrame

local orbitCorner = Instance.new("UICorner")
orbitCorner.CornerRadius = UDim.new(0, 5)
orbitCorner.Parent = orbitToggleBtn

local stopScriptBtn = Instance.new("TextButton")
stopScriptBtn.Size = UDim2.new(0.46, 0, 0, 22)
stopScriptBtn.Position = UDim2.new(0.51, 0, 0, 31)
stopScriptBtn.BackgroundColor3 = Color3.fromRGB(200, 45, 45)
stopScriptBtn.Text = "Dừng"
stopScriptBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopScriptBtn.Font = Enum.Font.GothamBold
stopScriptBtn.TextSize = 10
stopScriptBtn.Parent = contentFrame

local stopCorner = Instance.new("UICorner")
stopCorner.CornerRadius = UDim.new(0, 5)
stopCorner.Parent = stopScriptBtn

local autoResetBtn = Instance.new("TextButton")
autoResetBtn.Size = UDim2.new(0.30, 0, 0, 20)
autoResetBtn.Position = UDim2.new(0.03, 0, 0, 56)
autoResetBtn.BackgroundColor3 = Color3.fromRGB(0, 185, 95)
autoResetBtn.Text = "Reset: ON"
autoResetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
autoResetBtn.Font = Enum.Font.GothamBold
autoResetBtn.TextSize = 9
autoResetBtn.Parent = contentFrame

local resetCorner = Instance.new("UICorner")
resetCorner.CornerRadius = UDim.new(0, 5)
resetCorner.Parent = autoResetBtn

local autoRagdollBtn = Instance.new("TextButton")
autoRagdollBtn.Size = UDim2.new(0.30, 0, 0, 20)
autoRagdollBtn.Position = UDim2.new(0.35, 0, 0, 56)
autoRagdollBtn.BackgroundColor3 = Color3.fromRGB(130, 85, 220)
autoRagdollBtn.Text = "Rag: ON"
autoRagdollBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
autoRagdollBtn.Font = Enum.Font.GothamBold
autoRagdollBtn.TextSize = 9
autoRagdollBtn.Parent = contentFrame

local ragdollBtnCorner = Instance.new("UICorner")
ragdollBtnCorner.CornerRadius = UDim.new(0, 5)
ragdollBtnCorner.Parent = autoRagdollBtn

local hitboxToggleBtn = Instance.new("TextButton")
hitboxToggleBtn.Size = UDim2.new(0.30, 0, 0, 20)
hitboxToggleBtn.Position = UDim2.new(0.67, 0, 0, 56)
hitboxToggleBtn.BackgroundColor3 = Color3.fromRGB(95, 95, 105)
hitboxToggleBtn.Text = "HB: OFF"
hitboxToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hitboxToggleBtn.Font = Enum.Font.GothamBold
hitboxToggleBtn.TextSize = 9
hitboxToggleBtn.Parent = contentFrame

local hitboxBtnCorner = Instance.new("UICorner")
hitboxBtnCorner.CornerRadius = UDim.new(0, 5)
hitboxBtnCorner.Parent = hitboxToggleBtn

-- Slider Khoảng cách
local sliderLabel = Instance.new("TextLabel")
sliderLabel.Size = UDim2.new(0.94, 0, 0, 13)
sliderLabel.Position = UDim2.new(0.03, 0, 0, 78)
sliderLabel.BackgroundTransparency = 1
sliderLabel.Text = "Xa: " .. string.format("%.1f", followDistance) .. " studs"
sliderLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
sliderLabel.Font = Enum.Font.GothamBold
sliderLabel.TextSize = 10
sliderLabel.TextXAlignment = Enum.TextXAlignment.Left
sliderLabel.Parent = contentFrame

local sliderTrack = Instance.new("Frame")
sliderTrack.Size = UDim2.new(0.94, 0, 0, 9)
sliderTrack.Position = UDim2.new(0.03, 0, 0, 91)
sliderTrack.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
sliderTrack.BorderSizePixel = 0
sliderTrack.Parent = contentFrame

local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(1, 0)
trackCorner.Parent = sliderTrack

local minDist = 1
local maxDist = 12
local initRatio = math.clamp((followDistance - minDist) / (maxDist - minDist), 0, 1)

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(initRatio, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(0, 165, 255)
sliderFill.BorderSizePixel = 0
sliderFill.Parent = sliderTrack

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = sliderFill

local sliderKnob = Instance.new("TextButton")
sliderKnob.Size = UDim2.new(0, 13, 0, 13)
sliderKnob.Position = UDim2.new(initRatio, -6.5, 0.5, -6.5)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderKnob.Text = ""
sliderKnob.Parent = sliderTrack

local knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(1, 0)
knobCorner.Parent = sliderKnob

-- Slider Kích thước Hitbox (4 -> 25)
local hbLabel = Instance.new("TextLabel")
hbLabel.Size = UDim2.new(0.94, 0, 0, 13)
hbLabel.Position = UDim2.new(0.03, 0, 0, 103)
hbLabel.BackgroundTransparency = 1
hbLabel.Text = "Hitbox Size: " .. tostring(math.floor(hitboxSize.X))
hbLabel.TextColor3 = Color3.fromRGB(255, 205, 120)
hbLabel.Font = Enum.Font.GothamBold
hbLabel.TextSize = 10
hbLabel.TextXAlignment = Enum.TextXAlignment.Left
hbLabel.Parent = contentFrame

local hbTrack = Instance.new("Frame")
hbTrack.Size = UDim2.new(0.94, 0, 0, 9)
hbTrack.Position = UDim2.new(0.03, 0, 0, 116)
hbTrack.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
hbTrack.BorderSizePixel = 0
hbTrack.Parent = contentFrame

local hbTrackCorner = Instance.new("UICorner")
hbTrackCorner.CornerRadius = UDim.new(1, 0)
hbTrackCorner.Parent = hbTrack

local minHb = 4
local maxHb = 25
local initHbRatio = math.clamp((hitboxSize.X - minHb) / (maxHb - minHb), 0, 1)

local hbFill = Instance.new("Frame")
hbFill.Size = UDim2.new(initHbRatio, 0, 1, 0)
hbFill.BackgroundColor3 = Color3.fromRGB(240, 140, 35)
hbFill.BorderSizePixel = 0
hbFill.Parent = hbTrack

local hbFillCorner = Instance.new("UICorner")
hbFillCorner.CornerRadius = UDim.new(1, 0)
hbFillCorner.Parent = hbFill

local hbKnob = Instance.new("TextButton")
hbKnob.Size = UDim2.new(0, 13, 0, 13)
hbKnob.Position = UDim2.new(initHbRatio, -6.5, 0.5, -6.5)
hbKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
hbKnob.Text = ""
hbKnob.Parent = hbTrack

local hbKnobCorner = Instance.new("UICorner")
hbKnobCorner.CornerRadius = UDim.new(1, 0)
hbKnobCorner.Parent = hbKnob

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(0.94, 0, 1, -132)
scrollFrame.Position = UDim2.new(0.03, 0, 0, 129)
scrollFrame.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 5
scrollFrame.ScrollingDirection = Enum.ScrollingDirection.Y
scrollFrame.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.Parent = contentFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.Name
listLayout.Parent = scrollFrame

local listPadding = Instance.new("UIPadding")
listPadding.PaddingTop = UDim.new(0, 4)
listPadding.PaddingLeft = UDim.new(0, 4)
listPadding.PaddingRight = UDim.new(0, 4)
listPadding.PaddingBottom = UDim.new(0, 4)
listPadding.Parent = scrollFrame

-- 2. KIỂM TRA TRẠNG THÁI PVP CỦA NGƯỜI CHƠI
local function isOffText(str)
	if type(str) ~= "string" then return false end
	local v = string.lower(str)
	if v == "false" or v == "off" or v == "disabled" or v == "safe" or v == "pvp off" or v == "pvpoff" then
		return true
	end
	if string.find(v, "pvp", 1, true) and (string.find(v, "off", 1, true) or string.find(v, "disable", 1, true) or string.find(v, "tắt", 1, true)) then
		return true
	end
	if string.find(v, "safezone", 1, true) or string.find(v, "passive", 1, true) then
		return true
	end
	return false
end

local function checkContainerForPvpOff(container)
	if not container then return false end

	local okAttr, attrs = pcall(function()
		return container:GetAttributes()
	end)
	if okAttr and type(attrs) == "table" then
		for attrName, attrVal in pairs(attrs) do
			local lowerName = string.lower(tostring(attrName))
			if string.find(lowerName, "pvp", 1, true) or string.find(lowerName, "safe", 1, true) or string.find(lowerName, "passive", 1, true) or string.find(lowerName, "combat", 1, true) then
				if type(attrVal) == "boolean" then
					if string.find(lowerName, "off", 1, true) or string.find(lowerName, "disable", 1, true) or string.find(lowerName, "safe", 1, true) or string.find(lowerName, "passive", 1, true) then
						if attrVal == true then return true end
					else
						if attrVal == false then return true end
					end
				elseif type(attrVal) == "string" and isOffText(attrVal) then
					return true
				end
			end
		end
	end

	local okDesc, desc = pcall(function()
		return container:GetDescendants()
	end)
	if okDesc and type(desc) == "table" then
		for _, obj in ipairs(desc) do
			local lowerObjName = string.lower(obj.Name or "")
			if obj:IsA("BoolValue") then
				if string.find(lowerObjName, "pvp", 1, true) or string.find(lowerObjName, "combat", 1, true) then
					if string.find(lowerObjName, "off", 1, true) or string.find(lowerObjName, "disable", 1, true) then
						if obj.Value == true then return true end
					else
						if obj.Value == false then return true end
					end
				elseif string.find(lowerObjName, "safe", 1, true) or string.find(lowerObjName, "passive", 1, true) then
					if obj.Value == true then return true end
				end
			elseif obj:IsA("StringValue") then
				if string.find(lowerObjName, "pvp", 1, true) or string.find(lowerObjName, "safe", 1, true) or string.find(lowerObjName, "passive", 1, true) then
					if isOffText(obj.Value) then return true end
				end
			elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then
				if obj.Visible and isOffText(obj.Text) then
					return true
				end
			end
		end
	end

	return false
end

local function isPvpOff(player)
	if not player then return false end

	if checkContainerForPvpOff(player) then
		return true
	end

	local char = player.Character
	if char then
		if checkContainerForPvpOff(char) then
			return true
		end

		local ff = char:FindFirstChildOfClass("ForceField")
		if ff and ff.Visible then
			return true
		end
	end

	return false
end

-- 3. QUẢN LÝ HITBOX
local function restoreHitbox()
	for part, size in pairs(originalHitboxData) do
		if part and part.Parent then
			pcall(function()
				part.Size = size
				part.Transparency = 1
				part.CanCollide = false
			end)
		end
	end
	table.clear(originalHitboxData)
	lastHitboxPlayer = nil
end

local function updateTargetHitbox(player)
	if scriptStopped or not masterEnabled or not hitboxEnabled or not player or not player.Character or isPvpOff(player) then
		restoreHitbox()
		return
	end

	if lastHitboxPlayer ~= player then
		restoreHitbox()
		lastHitboxPlayer = player
	end

	local root = player.Character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		if originalHitboxData[root] == nil then
			originalHitboxData[root] = root.Size
		end
		pcall(function()
			root.Size = hitboxSize
			root.Transparency = 1
			root.CanCollide = false
		end)
	end
end

-- 4. HÀM DỊCH CHUYỂN QUAY VÒNG QUANH NGƯỜI BỊ TARGET
local function isValidPos(pos)
	if typeof(pos) ~= "Vector3" then return false end
	if pos.X ~= pos.X or pos.Y ~= pos.Y or pos.Z ~= pos.Z then return false end
	if math.abs(pos.Y) > 1500 or math.abs(pos.X) > 2500 or math.abs(pos.Z) > 2500 then
		return false
	end
	return true
end

local function isTargetRagdolledOrPulled(char, hum, root)
	if not char or not hum or not root then return false end
	if hum.Health <= 0 or hum.PlatformStand then return true end

	local state = hum:GetState()
	if state == Enum.HumanoidStateType.Ragdoll
		or state == Enum.HumanoidStateType.FallingDown
		or state == Enum.HumanoidStateType.Physics
		or state == Enum.HumanoidStateType.Dead then
		return true
	end

	if math.abs(root.CFrame.UpVector.Y) < 0.45 then
		return true
	end

	if root.AssemblyLinearVelocity.Magnitude > 65 then
		return true
	end

	return false
end

local function getSafeGroundY(x, fallbackY, z, ignoreChars)
	local rayOrigin = Vector3.new(x, fallbackY + 8, z)
	local rayDir = Vector3.new(0, -45, 0)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = false

	local filterList = {}
	for _, ch in ipairs(ignoreChars) do
		if ch then
			table.insert(filterList, ch)
		end
	end
	params.FilterDescendantsInstances = filterList

	local ok, result = pcall(function()
		return Workspace:Raycast(rayOrigin, rayDir, params)
	end)
	if ok and result then
		return math.max(fallbackY, result.Position.Y + 2.5)
	end
	return fallbackY
end

local function moveToTarget(character, myRoot, myHumanoid, targetChar, dt)
	if not character or not myRoot or not myHumanoid or not targetChar then return false end
	if myHumanoid.Health <= 0 then return false end
	if targetPlayer and isPvpOff(targetPlayer) then return false end

	local targetRoot = targetChar:FindFirstChild("HumanoidRootPart") or targetChar:FindFirstChild("Torso") or targetChar:FindFirstChild("UpperTorso")
	if not targetRoot or not targetRoot:IsA("BasePart") then return false end

	local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
	local targetHead = targetChar:FindFirstChild("Head")
	local ragdolled = isTargetRagdolledOrPulled(targetChar, targetHum, targetRoot)

	local anchorPos = (ragdolled and targetHead and targetHead:IsA("BasePart") and isValidPos(targetHead.Position))
		and targetHead.Position
		or targetRoot.Position

	if not isValidPos(anchorPos) then return false end

	orbitAngle = (orbitAngle + orbitSpeed * (dt or 0.016)) % (math.pi * 2)

	local desiredPos
	if ragdolled then
		local offsetX = math.cos(orbitAngle) * 1.15
		local offsetZ = math.sin(orbitAngle) * 1.15
		local px = anchorPos.X + offsetX
		local pz = anchorPos.Z + offsetZ
		local safeY = getSafeGroundY(px, anchorPos.Y + 1.15, pz, { character, targetChar })
		desiredPos = Vector3.new(px, safeY, pz)
	elseif orbitAroundTarget then
		local radius = math.max(followDistance, 1.0)
		local offsetX = math.cos(orbitAngle) * radius
		local offsetZ = math.sin(orbitAngle) * radius
		local px = anchorPos.X + offsetX
		local pz = anchorPos.Z + offsetZ
		local safeY = getSafeGroundY(px, anchorPos.Y, pz, { character, targetChar })
		desiredPos = Vector3.new(px, safeY, pz)
	else
		local radius = math.max(followDistance, 1.0)
		local backVec = -targetRoot.CFrame.LookVector
		local flatBack = Vector3.new(backVec.X, 0, backVec.Z)
		if flatBack.Magnitude < 0.05 then
			flatBack = Vector3.new(math.cos(orbitAngle), 0, math.sin(orbitAngle))
		else
			flatBack = flatBack.Unit
		end
		local px = anchorPos.X + flatBack.X * radius
		local pz = anchorPos.Z + flatBack.Z * radius
		local safeY = getSafeGroundY(px, anchorPos.Y, pz, { character, targetChar })
		desiredPos = Vector3.new(px, safeY, pz)
	end

	if not isValidPos(desiredPos) then return false end
	if (desiredPos - targetRoot.Position).Magnitude > maxSafeTeleportDist then return false end

	local lookPos = Vector3.new(anchorPos.X, desiredPos.Y, anchorPos.Z)
	local desiredCFrame = CFrame.new(desiredPos, lookPos)

	pcall(function()
		myHumanoid.PlatformStand = false
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		myRoot.CFrame = desiredCFrame
		character:PivotTo(desiredCFrame)
	end)

	return ragdolled
end

-- 5. AUTO RAGDOLL AN TOÀN CHO NHÂN VẬT
local lastKnownHealth = nil
local function checkAutoRagdoll(character, myRoot, myHumanoid)
	if not autoRagdollEnabled or not character or not myRoot or not myHumanoid or myHumanoid.Health <= 0 then
		lastKnownHealth = nil
		return
	end

	local now = os.clock()
	if lastKnownHealth == nil then
		lastKnownHealth = myHumanoid.Health
		return
	end

	local hpDrop = lastKnownHealth - myHumanoid.Health
	lastKnownHealth = myHumanoid.Health

	local pulledHard = myRoot.AssemblyLinearVelocity.Magnitude > 85
	local heavyHit = hpDrop >= (myHumanoid.MaxHealth * 0.16)

	if (pulledHard or heavyHit) and (now - lastRagdollTime >= ragdollCooldown) then
		lastRagdollTime = now
		pcall(function()
			myRoot.AssemblyLinearVelocity = Vector3.zero
			myHumanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
		end)
		pcall(function()
			for _, gui in ipairs(playerGui:GetChildren()) do
				if gui:IsA("ScreenGui") and gui.Name ~= "TargetFollowGui" then
					for _, btn in ipairs(gui:GetChildren()) do
						if btn:IsA("GuiButton") and btn.Visible then
							local t = string.lower(btn.Text or "")
							local n = string.lower(btn.Name or "")
							if string.find(t, "ragdoll", 1, true) or string.find(n, "ragdoll", 1, true) then
								if typeof(firesignal) == "function" then
									pcall(function() firesignal(btn.MouseButton1Click) end)
									pcall(function() firesignal(btn.Activated) end)
								end
							end
						end
					end
				end
			end
		end)
	end
end

local function updatePlayerButtonVisual(player, btn)
	if not btn or not btn.Parent or not player then return end
	local pvpDisabled = isPvpOff(player)
	local isSelected = (targetPlayer == player)

	if pvpDisabled then
		btn.Text = "[OFF PVP] " .. player.DisplayName
		btn.BackgroundColor3 = Color3.fromRGB(95, 50, 50)
		btn.TextColor3 = Color3.fromRGB(255, 195, 195)
	else
		btn.Text = player.DisplayName .. " (@" .. player.Name .. ")"
		btn.BackgroundColor3 = isSelected and Color3.fromRGB(40, 160, 80) or Color3.fromRGB(58, 58, 68)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
end

local function refreshAllButtonVisuals()
	for player, btn in pairs(playerButtons) do
		if player and player.Parent and btn and btn.Parent then
			updatePlayerButtonVisual(player, btn)
		end
	end
end

local function setTarget(player, keepSavedUserId)
	if targetPlayer ~= player then
		restoreHitbox()
		targetPlayer = player
	end

	if player then
		savedTargetUserId = player.UserId
	elseif not keepSavedUserId then
		savedTargetUserId = nil
	end

	refreshAllButtonVisuals()

	if masterEnabled and targetPlayer and not isPvpOff(targetPlayer) and targetPlayer.Character and localPlayer.Character then
		local char = localPlayer.Character
		local root = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if root and hum then
			moveToTarget(char, root, hum, targetPlayer.Character, 0.016)
		end
	end
end

-- 6. THANH KÉO KHOẢNG CÁCH, HITBOX & KÉO THẢ BẢNG
local slidingDist = false
local slidingHb = false
local dragging = false
local dragStart = nil
local startPos = nil

local function setDistanceFromInputX(inputX)
	local absPos = sliderTrack.AbsolutePosition.X
	local absSize = sliderTrack.AbsoluteSize.X
	if absSize <= 0 then return end

	local ratio = math.clamp((inputX - absPos) / absSize, 0, 1)
	local rawVal = minDist + ratio * (maxDist - minDist)
	local snapped = math.floor(rawVal * 10 + 0.5) / 10

	followDistance = snapped
	local clampedRatio = math.clamp((followDistance - minDist) / (maxDist - minDist), 0, 1)
	sliderFill.Size = UDim2.new(clampedRatio, 0, 1, 0)
	sliderKnob.Position = UDim2.new(clampedRatio, -6.5, 0.5, -6.5)
	sliderLabel.Text = "Xa: " .. string.format("%.1f", followDistance) .. " studs"
end

local function setHitboxFromInputX(inputX)
	local absPos = hbTrack.AbsolutePosition.X
	local absSize = hbTrack.AbsoluteSize.X
	if absSize <= 0 then return end

	local ratio = math.clamp((inputX - absPos) / absSize, 0, 1)
	local rawVal = minHb + ratio * (maxHb - minHb)
	local snapped = math.floor(rawVal + 0.5)

	hitboxSize = Vector3.new(snapped, snapped, snapped)
	local clampedRatio = math.clamp((snapped - minHb) / (maxHb - minHb), 0, 1)
	hbFill.Size = UDim2.new(clampedRatio, 0, 1, 0)
	hbKnob.Position = UDim2.new(clampedRatio, -6.5, 0.5, -6.5)
	hbLabel.Text = "Hitbox Size: " .. tostring(snapped)

	if targetPlayer and masterEnabled and hitboxEnabled then
		updateTargetHitbox(targetPlayer)
	end
end

local function isPointerInput(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

sliderTrack.InputBegan:Connect(function(input)
	if scriptStopped then return end
	if isPointerInput(input) then
		dragging = false
		slidingHb = false
		slidingDist = true
		setDistanceFromInputX(input.Position.X)
	end
end)

sliderKnob.InputBegan:Connect(function(input)
	if scriptStopped then return end
	if isPointerInput(input) then
		dragging = false
		slidingHb = false
		slidingDist = true
		setDistanceFromInputX(input.Position.X)
	end
end)

hbTrack.InputBegan:Connect(function(input)
	if scriptStopped then return end
	if isPointerInput(input) then
		dragging = false
		slidingDist = false
		slidingHb = true
		setHitboxFromInputX(input.Position.X)
	end
end)

hbKnob.InputBegan:Connect(function(input)
	if scriptStopped then return end
	if isPointerInput(input) then
		dragging = false
		slidingDist = false
		slidingHb = true
		setHitboxFromInputX(input.Position.X)
	end
end)

titleBar.InputBegan:Connect(function(input)
	if scriptStopped then return end
	if isPointerInput(input) then
		slidingDist = false
		slidingHb = false
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if scriptStopped then return end
	if isPointerMove(input) then
		if slidingDist then
			setDistanceFromInputX(input.Position.X)
		elseif slidingHb then
			setHitboxFromInputX(input.Position.X)
		elseif dragging and dragStart and startPos then
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if isPointerInput(input) then
		slidingDist = false
		slidingHb = false
		dragging = false
		dragStart = nil
		startPos = nil
	end
end)

-- 7. THU GỌN / MỞ RỘNG & DANH SÁCH NGƯỜI CHƠI
toggleBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		mainFrame.Size = miniSize
		contentFrame.Visible = false
		toggleBtn.Text = "+"
	else
		mainFrame.Size = fullSize
		contentFrame.Visible = true
		toggleBtn.Text = "-"
	end
end)

local function refreshPlayerList()
	if scriptStopped then return end
	table.clear(playerButtons)
	for _, child in ipairs(scrollFrame:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer then
			if not targetPlayer and savedTargetUserId and player.UserId == savedTargetUserId then
				targetPlayer = player
			end

			local btn = Instance.new("TextButton")
			btn.Name = player.Name
			btn.Size = UDim2.new(1, -4, 0, 26)
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 10
			btn.TextTruncate = Enum.TextTruncate.AtEnd
			btn.Parent = scrollFrame

			local btnCorner = Instance.new("UICorner")
			btnCorner.CornerRadius = UDim.new(0, 5)
			btnCorner.Parent = btn

			playerButtons[player] = btn
			updatePlayerButtonVisual(player, btn)

			btn.MouseButton1Click:Connect(function()
				setTarget(player)
			end)
		end
	end
end

refreshBtn.MouseButton1Click:Connect(refreshPlayerList)

orbitToggleBtn.MouseButton1Click:Connect(function()
	orbitAroundTarget = not orbitAroundTarget
	if orbitAroundTarget then
		orbitToggleBtn.Text = "Quay quanh: ON"
		orbitToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 145, 175)
	else
		orbitToggleBtn.Text = "Quay quanh: OFF"
		orbitToggleBtn.BackgroundColor3 = Color3.fromRGB(165, 105, 35)
	end
end)

masterToggleBtn.MouseButton1Click:Connect(function()
	masterEnabled = not masterEnabled
	if masterEnabled then
		masterToggleBtn.Text = "ON"
		masterToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 155, 85)
	else
		masterToggleBtn.Text = "OFF"
		masterToggleBtn.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
		restoreHitbox()
	end
end)

hitboxToggleBtn.MouseButton1Click:Connect(function()
	hitboxEnabled = not hitboxEnabled
	if hitboxEnabled then
		hitboxToggleBtn.Text = "HB: ON"
		hitboxToggleBtn.BackgroundColor3 = Color3.fromRGB(220, 130, 30)
		if targetPlayer and masterEnabled then
			updateTargetHitbox(targetPlayer)
		end
	else
		hitboxToggleBtn.Text = "HB: OFF"
		hitboxToggleBtn.BackgroundColor3 = Color3.fromRGB(95, 95, 105)
		restoreHitbox()
	end
end)

autoResetBtn.MouseButton1Click:Connect(function()
	autoResetEnabled = not autoResetEnabled
	if autoResetEnabled then
		autoResetBtn.Text = "Reset: ON"
		autoResetBtn.BackgroundColor3 = Color3.fromRGB(0, 185, 95)
	else
		autoResetBtn.Text = "Reset: OFF"
		autoResetBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	end
end)

autoRagdollBtn.MouseButton1Click:Connect(function()
	autoRagdollEnabled = not autoRagdollEnabled
	if autoRagdollEnabled then
		autoRagdollBtn.Text = "Rag: ON"
		autoRagdollBtn.BackgroundColor3 = Color3.fromRGB(130, 85, 220)
	else
		autoRagdollBtn.Text = "Rag: OFF"
		autoRagdollBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 110)
	end
end)

local heartbeatConn = nil
local addedConn = nil
local removingConn = nil
local charAddedConn = nil
local healthChangedConn = nil

stopScriptBtn.MouseButton1Click:Connect(function()
	scriptStopped = true
	masterEnabled = false
	hitboxEnabled = false
	slidingDist = false
	slidingHb = false
	dragging = false
	targetPlayer = nil
	savedTargetUserId = nil
	restoreHitbox()

	if heartbeatConn then heartbeatConn:Disconnect() end
	if addedConn then addedConn:Disconnect() end
	if removingConn then removingConn:Disconnect() end
	if charAddedConn then charAddedConn:Disconnect() end
	if healthChangedConn then healthChangedConn:Disconnect() end

	if screenGui then
		screenGui:Destroy()
	end
end)

addedConn = Players.PlayerAdded:Connect(function(player)
	if scriptStopped then return end
	if savedTargetUserId and player.UserId == savedTargetUserId then
		setTarget(player, true)
	end
	refreshPlayerList()
end)

removingConn = Players.PlayerRemoving:Connect(function(player)
	playerButtons[player] = nil
	if targetPlayer == player then
		setTarget(nil, true)
	end
	task.wait(0.1)
	refreshPlayerList()
end)

refreshPlayerList()

-- 8. TỰ RESET KHI MÁU <= 1/4
local function bindHealthReset(character)
	if healthChangedConn then
		healthChangedConn:Disconnect()
		healthChangedConn = nil
	end
	if not character then return end

	local humanoid = character:WaitForChild("Humanoid", 5)
	if not humanoid then return end

	healthChangedConn = humanoid.HealthChanged:Connect(function(health)
		if scriptStopped then return end
		if autoResetEnabled and health > 0 and health <= (humanoid.MaxHealth / 4) then
			restoreHitbox()
			pcall(function()
				humanoid.Health = 0
			end)
		end
	end)
end

bindHealthReset(localPlayer.Character)
charAddedConn = localPlayer.CharacterAdded:Connect(function(newChar)
	if scriptStopped then return end
	lastKnownHealth = nil
	task.wait(0.5)
	bindHealthReset(newChar)
end)

-- 9. TỰ ẤN KÉO TÓC KHÔNG CƯỚP THAO TÁC VUỐT MÀN HÌNH
local function clickMatchingActionButton(keywords)
	pcall(function()
		for _, gui in ipairs(playerGui:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Name ~= "TargetFollowGui" then
				for _, obj in ipairs(gui:GetDescendants()) do
					if obj:IsA("GuiButton") and obj.Visible then
						local matched = false
						local checkTexts = { string.lower(obj.Name or "") }

						if obj:IsA("TextButton") then
							table.insert(checkTexts, string.lower(obj.Text or ""))
						end
						for _, child in ipairs(obj:GetDescendants()) do
							if child:IsA("TextLabel") or child:IsA("TextButton") then
								table.insert(checkTexts, string.lower(child.Text or ""))
							end
						end

						for _, s in ipairs(checkTexts) do
							for _, kw in ipairs(keywords) do
								if string.find(s, kw, 1, true) then
									matched = true
									break
								end
							end
							if matched then break end
						end

						if matched and typeof(firesignal) == "function" then
							pcall(function() firesignal(obj.MouseButton1Click) end)
							pcall(function() firesignal(obj.Activated) end)
						end
					end
				end
			end
		end
	end)
end

local function triggerHairPullAction()
	if not targetPlayer or isPvpOff(targetPlayer) then return end

	local now = os.clock()
	if now - lastHairPullTime < hairPullDelay then return end
	lastHairPullTime = now

	clickMatchingActionButton({ "kéo tóc", "keo toc", "hairpull", "hair pull", "hair" })

	local character = localPlayer.Character
	if character then
		for _, item in ipairs(character:GetChildren()) do
			if item:IsA("Tool") then
				local n = string.lower(item.Name)
				if string.find(n, "hair", 1, true) or string.find(n, "pull", 1, true) or string.find(n, "tóc", 1, true) then
					pcall(function() item:Activate() end)
				end
			end
		end
	end
end

-- 10. LUÂN PHIÊN CHẢO + NẮM ĐẤM VÀ ĐÁNH SIÊU NHANH
local function collectTools(character)
	local allTools = {}
	for _, item in ipairs(character:GetChildren()) do
		if item:IsA("Tool") then
			table.insert(allTools, item)
		end
	end
	local backpack = localPlayer:FindFirstChildOfClass("Backpack")
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") then
				table.insert(allTools, item)
			end
		end
	end
	return allTools
end

local function findPanAndPunch(character)
	local tools = collectTools(character)
	local panTool = nil
	local punchTool = nil

	for _, tool in ipairs(tools) do
		local nameLower = string.lower(tool.Name)
		if string.find(nameLower, "pan", 1, true) then
			panTool = panTool or tool
		elseif string.find(nameLower, "punch", 1, true) or string.find(nameLower, "fist", 1, true) then
			punchTool = punchTool or tool
		end
	end

	if not punchTool then
		for _, tool in ipairs(tools) do
			if tool ~= panTool then
				punchTool = tool
				break
			end
		end
	end

	return panTool, punchTool
end

local function autoCycleAndAttack(character, humanoid)
	if not targetPlayer or isPvpOff(targetPlayer) then return end

	local now = os.clock()
	local panTool, punchTool = findPanAndPunch(character)

	if panTool and punchTool and (now - lastSwapTime >= swapDelay) then
		lastSwapTime = now
		local desiredTool = (comboStep == 1) and panTool or punchTool
		comboStep = (comboStep == 1) and 2 or 1

		if desiredTool.Parent ~= character then
			pcall(function()
				humanoid:EquipTool(desiredTool)
			end)
		end
	elseif not character:FindFirstChildOfClass("Tool") then
		local fallback = panTool or punchTool
		if fallback then
			pcall(function()
				humanoid:EquipTool(fallback)
			end)
		end
	end

	if now - lastAttackTime < attackDelay then return end
	lastAttackTime = now

	local equippedTool = character:FindFirstChildOfClass("Tool")
	if equippedTool then
		pcall(function()
			equippedTool:Activate()
			equippedTool:Activate()
		end)
	end
	if panTool and panTool.Parent == character then
		pcall(function() panTool:Activate() end)
	end
	if punchTool and punchTool.Parent == character then
		pcall(function() punchTool:Activate() end)
	end
end

-- 11. VÒNG LẶP CHÍNH
local lastVisualTick = 0
heartbeatConn = RunService.Heartbeat:Connect(function(dt)
	if scriptStopped then return end

	local now = os.clock()
	if now - lastVisualTick >= 0.25 then
		lastVisualTick = now
		refreshAllButtonVisuals()
	end

	local character = localPlayer.Character
	if targetPlayer and targetPlayer.Character and character then
		if isPvpOff(targetPlayer) then
			restoreHitbox()
			updatePlayerButtonVisual(targetPlayer, playerButtons[targetPlayer])
			return
		end

		local myRoot = character:FindFirstChild("HumanoidRootPart")
		local myHumanoid = character:FindFirstChildOfClass("Humanoid")

		if myRoot and myHumanoid and myHumanoid.Health > 0 then
			checkAutoRagdoll(character, myRoot, myHumanoid)

			if masterEnabled then
				if isPvpOff(targetPlayer) then
					restoreHitbox()
					return
				end

				updateTargetHitbox(targetPlayer)

				local ragdolled = moveToTarget(character, myRoot, myHumanoid, targetPlayer.Character, dt)
				if not isPvpOff(targetPlayer) then
					autoCycleAndAttack(character, myHumanoid)
					if ragdolled then
						triggerHairPullAction()
					end
				end
			else
				restoreHitbox()
			end
		end
	else
		restoreHitbox()
	end
end)
