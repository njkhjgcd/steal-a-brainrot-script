-- CloseDelta.lua - close ONLY the Delta menu, touch nothing else

local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local containers = {}
pcall(function() if gethui then table.insert(containers, gethui()) end end)
pcall(function() table.insert(containers, game:GetService("CoreGui")) end)
local playerGui = lp:FindFirstChild("PlayerGui")
if playerGui then table.insert(containers, playerGui) end

local closed = 0
for _, container in ipairs(containers) do
	for _, gui in ipairs(container:GetChildren()) do
		if string.find(string.lower(gui.Name), "delta") then
			pcall(function() gui:Destroy() end)
			closed = closed + 1
		end
	end
end

print("[CloseDelta] Delta menu closed:", closed)
