-- Lagger.lua v3
-- Opponent desync/lagger + speed for Steal a Brainrot (Delta / mobile friendly)
-- Keyless. Run it in Delta, tap Lagger ON. Tap again or X to turn off.
-- v3 fixes: buttons work on touch (drag only from title bar), no velocity
-- spikes (they were killing the user), smaller desync offset, and state
-- resets on respawn so you never teleport back to where you died.
-- Test on an alt account first.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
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
local stateChar = nil
local fakeOffset = CFrame.new()
local lastOffsetChange = 0

local function newOffset()
	local angle = math.random() * math.pi * 2
	local radius = math.random(3, 5)
	fakeOffset = CFrame.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end

player.CharacterAdded:Connect(function()
	realCFrame = nil
	stateChar = nil
end)

local function startLagger()
	if laggerOn then return end
	laggerOn = true
	newOffset()

	-- Heartbeat (after physics): replicate a slightly offset position
	connections.heartbeat = RunService.Heartbeat:Connect(function()
		local char, hrp, hum = getParts()
		if not hrp or not hum or hum.Health <= 0 then return end

		if tick() - lastOffsetChange > 0.2 then
			lastOffsetChange = tick()
			newOffset()
		end

		stateChar = char
		realCFrame = hrp.CFrame
		hrp.CFrame = realCFrame * fakeOffset
		hum.WalkSpeed = speed
	end)

	-- Stepped (before physics): real position back, speed push
	connections.stepped = RunService.Stepped:Connect(function()
		local char, hrp, hum = getParts()
		if not hrp or not hum or hum.Health <= 0 then return end
		if realCFrame and stateChar == char
			and (hrp.Position - realCFrame.Position).Magnitude < 25 then
			hrp.CFrame = realCFrame
		end
		local md = hum.MoveDirection
		if md.Magnitude > 0.1 then
			local vel = hrp.AssemblyLinearVelocity
			hrp.AssemblyLinearVelocity = Vector3.new(md.X * speed, vel.Y, md.Z * speed)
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
	local char, hrp, hum = getParts()
	if hrp and realCFrame and stateChar == char
		and (hrp.Position - realCFrame.Position).Magnitude < 25 then
		hrp.CFrame = realCFrame
	end
	if hum then
		hum.WalkSpeed = 16
	end
	realCFrame = nil
	stateChar = nil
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
frame.Parent = gui

-- Title bar (drag handle; frame itself is NOT Draggable so buttons
-- stay tappable on touch screens)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.BackgroundTransparency = 1
titleBar.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -44, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Lagger"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

local dragging, dragStart, frameStart
titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		frameStart = frame.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseMovement) then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X,
			frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 36, 0, 36)
closeBtn.Position = UDim2.new(1, -38, 0, 0)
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
