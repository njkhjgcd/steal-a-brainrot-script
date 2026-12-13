-- Lagger.lua v2
-- Opponent desync/lagger + speed for Steal a Brainrot (Delta / mobile friendly)
-- Keyless. Run it in Delta, tap Lagger ON.
-- What it does:
--   * Strong desync: opponents see your character teleporting around,
--     their hits do not register and the anti-cheat keeps pulling
--     them back. For them it feels like you are frozen/lagging.
--   * Speed: velocity-based speed (default 100) so you keep running
--     fast without getting stuck or slowed down.
-- Note: no client script can truly freeze another player's character.
-- Scripts that "freeze everyone" lag the whole server, lag you too,
-- and get kicked/banned fast. This is the strong, usable version.
-- Test on an alt account first.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local laggerOn = false
local speed = 100
local connections = {}

local function getParts()
	local char = player.Character
	if not char then return nil, nil, nil end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	return char, hrp, hum
end

-- Desync state
local realCFrame = nil
local realVelocity = nil
local fakeOffset = CFrame.new()
local lastOffsetChange = 0

local function newOffset()
	local angle = math.random() * math.pi * 2
	local radius = math.random(8, 14)
	fakeOffset = CFrame.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		* CFrame.Angles(0, math.random() * math.pi * 2, 0)
end

local function startLagger()
	if laggerOn then return end
	laggerOn = true
	newOffset()

	-- Heartbeat (after physics): replicate a fake position, enforce speed
	connections.heartbeat = RunService.Heartbeat:Connect(function()
		local _, hrp, hum = getParts()
		if not hrp or not hum or hum.Health <= 0 then return end

		-- switch the fake position fast: very choppy for opponents
		if tick() - lastOffsetChange > 0.08 then
			lastOffsetChange = tick()
			newOffset()
		end

		realCFrame = hrp.CFrame
		realVelocity = hrp.AssemblyLinearVelocity
		hrp.CFrame = realCFrame * fakeOffset
		-- velocity spike in the replicated state, restored before physics
		hrp.AssemblyLinearVelocity = Vector3.new(
			math.random(-120, 120), realVelocity.Y, math.random(-120, 120))

		-- speed: keep WalkSpeed up and push velocity so anti-cheat
		-- slowdowns do not stick you in place
		hum.WalkSpeed = speed
	end)

	-- Stepped (before physics): real position/velocity back, so YOU
	-- move and see normally, at full speed
	connections.stepped = RunService.Stepped:Connect(function()
		local _, hrp, hum = getParts()
		if not hrp or not hum then return end
		if realCFrame then
			hrp.CFrame = realCFrame
		end
		local md = hum.MoveDirection
		if md.Magnitude > 0.1 then
			local y = realVelocity and realVelocity.Y or hrp.AssemblyLinearVelocity.Y
			hrp.AssemblyLinearVelocity = Vector3.new(md.X * speed, y, md.Z * speed)
		elseif realVelocity then
			hrp.AssemblyLinearVelocity = realVelocity
		end
	end)
end

local function stopLagger()
	if not laggerOn then return end
	laggerOn = false
	for _, conn in pairs(connections) do
		conn:Disconnect()
	end
	connections = {}
	local _, hrp, hum = getParts()
	if hrp and realCFrame then
		hrp.CFrame = realCFrame
	end
	if hrp and realVelocity then
		hrp.AssemblyLinearVelocity = realVelocity
	end
	if hum then
		hum.WalkSpeed = 16
	end
	realCFrame = nil
	realVelocity = nil
end

-- GUI
local guiParent
local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
if ok and coreGui then
	guiParent = coreGui
else
	guiParent = player:WaitForChild("PlayerGui")
end

local gui = Instance.new("ScreenGui")
gui.Name = "MahyarLagger"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 210, 0, 160)
frame.Position = UDim2.new(0.5, -105, 0.35, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 34)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Lagger"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 34, 0, 34)
closeBtn.Position = UDim2.new(1, -38, 0, 2)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 90, 90)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.Parent = frame
closeBtn.MouseButton1Click:Connect(function()
	stopLagger()
	gui:Destroy()
end)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -20, 0, 48)
toggleBtn.Position = UDim2.new(0, 10, 0, 42)
toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
toggleBtn.BorderSizePixel = 0
toggleBtn.Text = "Lagger: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 18
toggleBtn.Parent = frame
toggleBtn.MouseButton1Click:Connect(function()
	if laggerOn then
		stopLagger()
		toggleBtn.Text = "Lagger: OFF"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	else
		startLagger()
		toggleBtn.Text = "Lagger: ON"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 160, 80)
	end
end)

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -20, 0, 30)
speedLabel.Position = UDim2.new(0, 10, 0, 98)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed: " .. speed
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 16
speedLabel.Parent = frame

local function makeSpeedBtn(text, xPos, delta)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 60, 0, 26)
	btn.Position = UDim2.new(0, xPos, 0, 126)
	btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	btn.BorderSizePixel = 0
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 16
	btn.Parent = frame
	btn.MouseButton1Click:Connect(function()
		speed = math.clamp(speed + delta, 16, 200)
		speedLabel.Text = "Speed: " .. speed
	end)
	return btn
end

makeSpeedBtn("- 10", 10, -10)
makeSpeedBtn("+ 10", 140, 10)
