-- MenuKiller.lua - list every menu on screen, tap one to remove it
-- Game/Roblox menus are marked; remove only what you want.

local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local containers = {}
pcall(function() if gethui then table.insert(containers, {name = "gethui", obj = gethui()}) end end)
pcall(function() table.insert(containers, {name = "CoreGui", obj = game:GetService("CoreGui")}) end)
local playerGui = lp:FindFirstChild("PlayerGui")
if playerGui then table.insert(containers, {name = "PlayerGui", obj = playerGui}) end

local parent = nil
pcall(function() parent = gethui and gethui() end)
if not parent then parent = playerGui end

local gui = Instance.new("ScreenGui")
gui.Name = "MenuKillerGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = parent

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 300, 0, 380)
main.Position = UDim2.new(0.5, -150, 0.5, -190)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Tap a menu to remove it"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -36, 0, 2)
closeBtn.BackgroundColor3 = Color3.fromRGB(160, 40, 40)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 15
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -16, 1, -48)
list.Position = UDim2.new(0, 8, 0, 40)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.Parent = main
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = list

local count = 0
for _, container in ipairs(containers) do
	for _, obj in ipairs(container.obj:GetChildren()) do
		if obj ~= gui and (obj:IsA("ScreenGui") or obj:IsA("BillboardGui")
			or obj:IsA("SurfaceGui") or obj:IsA("Frame")) then
			count = count + 1
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, -6, 0, 36)
			row.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
			row.TextColor3 = Color3.fromRGB(255, 255, 255)
			row.Font = Enum.Font.Gotham
			row.TextSize = 13
			row.Text = "  " .. obj.Name .. "  [" .. container.name .. "]"
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.Parent = list
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
			row.MouseButton1Click:Connect(function()
				pcall(function() obj:Destroy() end)
				row.Text = "  REMOVED: " .. obj.Name
				row.BackgroundColor3 = Color3.fromRGB(30, 110, 60)
			end)
		end
	end
end
list.CanvasSize = UDim2.new(0, 0, 0, count * 42 + 10)
print("[MenuKiller] menus listed:", count)
