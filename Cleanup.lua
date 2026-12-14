-- Cleanup.lua v3 - remove script menus only, keep game UI
-- Run this before executing a new script.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local lp = Players.LocalPlayer

-- 1) Kill our hub / finder / bot loops
_G.SABHubRunning = false
_G.SABFinderRunning = false
_G.SABBotRunning = false
pcall(function() getgenv().SABSettings = nil end)

-- 2) Restore packet limit (in case a packet lagger choked it)
pcall(function()
	game:GetService("NetworkClient"):SetOutgoingKBPSLimit(100000)
end)

-- 3) Destroy executor GUIs (gethui holds script menus, not game UI)
pcall(function()
	if gethui then
		for _, gui in ipairs(gethui():GetChildren()) do
			pcall(function() gui:Destroy() end)
		end
	end
end)

-- 4) Remove script menus only, including ones with no X button.
-- Script menus live in gethui/CoreGui; game UI lives in PlayerGui
-- and is left alone, except known script names there.
local knownGuis = {
	SABHubGui = true, MahyarLagger = true, SABFinderGui = true,
	SABBotGui = true, ViolettePacketLagger = true, BlindPacketLagger = true,
}
pcall(function()
	for _, gui in ipairs(game:GetService("CoreGui"):GetChildren()) do
		if gui:IsA("ScreenGui") or gui:IsA("BillboardGui")
			or gui:IsA("SurfaceGui") or gui:IsA("Frame") then
			pcall(function() gui:Destroy() end)
		end
	end
end)
local playerGui = lp:FindFirstChild("PlayerGui")
if playerGui then
	for _, gui in ipairs(playerGui:GetChildren()) do
		if knownGuis[gui.Name] then
			pcall(function() gui:Destroy() end)
		end
	end
end

-- 5) Remove ESP tags/highlights scripts added to the world
for _, obj in ipairs(workspace:GetDescendants()) do
	if obj.Name == "SAB_ESP_TAG" or obj.Name == "SAB_ESP_HL" then
		pcall(function() obj:Destroy() end)
	end
end

-- 6) Reset character to normal
local char = lp.Character
if char then
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if hum then
		hum.WalkSpeed = 16
		hum.UseJumpPower = false
		hum.JumpHeight = 7.2
		hum.PlatformStand = false
		hum.AutoRotate = true
		pcall(function()
			hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
			hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
		end)
	end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = true
			part.Anchored = false
			part.Massless = false
		elseif part:IsA("BodyMover") then
			pcall(function() part:Destroy() end)
		end
	end
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
end

-- 7) Reset camera
local cam = workspace.CurrentCamera
if cam then
	cam.CameraType = Enum.CameraType.Custom
	if char and char:FindFirstChildOfClass("Humanoid") then
		cam.CameraSubject = char:FindFirstChildOfClass("Humanoid")
	end
end

pcall(function()
	StarterGui:SetCore("SendNotification", {
		Title = "Cleanup done",
		Text = "Scripts stopped, everything normal. Run the new script now.",
		Duration = 4,
	})
end)
print("[Cleanup] Scripts stopped, everything reset to normal.")
