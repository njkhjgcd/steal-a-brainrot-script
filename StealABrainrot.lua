--=====================================================
-- Steal a Brainrot Hub - for Delta Executor (Mobile/PC)
-- Game: Steal a Brainrot | PlaceId: 109983668079237
-- No key, no external UI library - everything is built in
-- How to use: paste this whole file in Delta and Execute
--=====================================================

if _G.SABHubRunning then
    _G.SABHubRunning = false
    task.wait(0.3)
end
_G.SABHubRunning = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local function getChar()
    return LocalPlayer and LocalPlayer.Character
end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local c = getChar()
    return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso"))
end

-- Settings
local S = {
    Speed = false, SpeedValue = 32,
    Jump = false, JumpValue = 80,
    Fly = false, FlySpeed = 50,
    Noclip = false,
    InfJump = false,
    InstantPrompt = false,
    PlayerESP = false,
    BrainrotESP = false,
    AutoCollect = false,
    AutoLock = false,
    AntiRagdoll = false,
    StealBoost = false,
    Lagger = false, LaggerSpeed = 50,
}
getgenv().SABSettings = S

local function notify(text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "SAB Hub", Text = tostring(text), Duration = 3
        })
    end)
    print("[SAB Hub] " .. tostring(text))
end

--=====================================================
-- Find my base / plot
-- The game organises bases in different folders depending
-- on the version, so we try several known heuristics.
--=====================================================
local function findMyBase()
    local candidates = {}
    for _, name in ipairs({"Plots", "Bases", "PlayerBases", "Tycoons", "Lots"}) do
        local f = Workspace:FindFirstChild(name)
        if f then table.insert(candidates, f) end
    end
    table.insert(candidates, Workspace)

    for _, parent in ipairs(candidates) do
        for _, obj in ipairs(parent:GetChildren()) do
            if obj:IsA("Model") or obj:IsA("Folder") then
                local owner = obj:GetAttribute("Owner") or obj:GetAttribute("OwnerName") or obj:GetAttribute("Player")
                if owner and (tostring(owner) == LocalPlayer.Name or tostring(owner) == tostring(LocalPlayer.UserId)) then
                    return obj
                end
                local ov = obj:FindFirstChild("Owner", true)
                if ov and ov:IsA("ObjectValue") and ov.Value == LocalPlayer then return obj end
                if ov and (ov:IsA("StringValue") or ov:IsA("IntValue")) and (tostring(ov.Value) == LocalPlayer.Name or tostring(ov.Value) == tostring(LocalPlayer.UserId)) then
                    return obj
                end
                if string.find(string.lower(obj.Name), string.lower(LocalPlayer.Name)) then
                    return obj
                end
            end
        end
    end
    return nil
end

local function getBaseCFrame()
    local base = findMyBase()
    if not base then return nil end
    if base:IsA("Model") and base.PrimaryPart then return base:GetPivot() end
    local part = base:FindFirstChildWhichIsA("BasePart", true)
    if part then return part.CFrame + Vector3.new(0, 5, 0) end
    return nil
end

--=====================================================
-- ProximityPrompt helpers
--=====================================================
local function allPrompts()
    local list = {}
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then table.insert(list, v) end
    end
    return list
end

local function promptText(p)
    return string.lower((p.ActionText or "") .. " " .. (p.ObjectText or "") .. " " .. p.Name)
end

local function firePrompt(p)
    pcall(function()
        if fireproximityprompt then
            fireproximityprompt(p)
        else
            p.HoldDuration = 0
            p:InputHoldBegin()
            task.wait(0.05)
            p:InputHoldEnd()
        end
    end)
end

--=====================================================
-- GUI
--=====================================================
local guiParent = nil
pcall(function() guiParent = gethui and gethui() end)
if not guiParent then guiParent = game:GetService("CoreGui") end
pcall(function() if not guiParent then guiParent = LocalPlayer:WaitForChild("PlayerGui") end end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SABHubGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 300, 0, 380)
Main.Position = UDim2.new(0.5, -150, 0.5, -190)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 0, 36)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "🧠  Steal a Brainrot Hub"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -64, 0, 4)
MinBtn.Text = "-"
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = Main
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -32, 0, 4)
CloseBtn.Text = "X"
CloseBtn.BackgroundColor3 = Color3.fromRGB(170, 40, 40)
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.Parent = Main
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local Body = Instance.new("ScrollingFrame")
Body.Size = UDim2.new(1, -16, 1, -48)
Body.Position = UDim2.new(0, 8, 0, 42)
Body.BackgroundTransparency = 1
Body.ScrollBarThickness = 3
Body.CanvasSize = UDim2.new(0, 0, 0, 0)
Body.AutomaticCanvasSize = Enum.AutomaticSize.Y
Body.Parent = Main
local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.Parent = Body

local function addLabel(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 22)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(255, 200, 80)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = Body
    return l
end

local function addToggle(text, key, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32)
    b.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.Text = "  " .. text .. " : OFF"
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = Body
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        b.Text = "  " .. text .. (S[key] and " : ON" or " : OFF")
        b.BackgroundColor3 = S[key] and Color3.fromRGB(30, 120, 60) or Color3.fromRGB(35, 35, 45)
        if callback then pcall(callback, S[key]) end
    end)
    return b
end

local function addSlider(text, key, minv, maxv, default, step)
    step = step or 5
    S[key] = default
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 44)
    holder.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    holder.Parent = Body
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -10, 0, 20)
    l.Position = UDim2.new(0, 8, 0, 2)
    l.BackgroundTransparency = 1
    l.Text = text .. " : " .. default
    l.TextColor3 = Color3.fromRGB(255, 255, 255)
    l.Font = Enum.Font.Gotham
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = holder
    local minus = Instance.new("TextButton")
    minus.Size = UDim2.new(0, 40, 0, 20)
    minus.Position = UDim2.new(0, 8, 0, 22)
    minus.Text = "-"
    minus.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
    minus.TextColor3 = Color3.fromRGB(255, 255, 255)
    minus.Parent = holder
    local plus = Instance.new("TextButton")
    plus.Size = UDim2.new(0, 40, 0, 20)
    plus.Position = UDim2.new(0, 54, 0, 22)
    plus.Text = "+"
    plus.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
    plus.TextColor3 = Color3.fromRGB(255, 255, 255)
    plus.Parent = holder
    local function upd()
        l.Text = text .. " : " .. S[key]
    end
    minus.MouseButton1Click:Connect(function()
        S[key] = math.max(minv, S[key] - step) upd()
    end)
    plus.MouseButton1Click:Connect(function()
        S[key] = math.min(maxv, S[key] + step) upd()
    end)
    return holder
end

local function addButton(text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32)
    b.BackgroundColor3 = Color3.fromRGB(50, 80, 140)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Text = text
    b.Parent = Body
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function() pcall(callback) end)
    return b
end


--=====================================================
-- Packet Lagger + Speed - PvP
-- Chokes outgoing movement packets in short bursts: opponents
-- see you frozen, then teleporting. Your character is never
-- moved, so there is no physics fling. Speed via WalkSpeed.
--=====================================================
local NetworkClient = game:GetService("NetworkClient")
local laggerConns = {}

local function laggerSetLimit(kbps)
    pcall(function() NetworkClient:SetOutgoingKBPSLimit(kbps) end)
end

local function startLagger()
    local ok = pcall(function() NetworkClient:SetOutgoingKBPSLimit(100000) end)
    if not ok then
        notify("Packet lag not supported on this executor")
        return
    end
    task.spawn(function()
        while S.Lagger and _G.SABHubRunning do
            local strength = S.LaggerStrength or 2
            local choke = ({0.3, 0.5, 0.8})[strength] or 0.5
            local release = ({0.25, 0.2, 0.15})[strength] or 0.2
            laggerSetLimit(1)      -- choke: opponents see you frozen
            task.wait(choke)
            laggerSetLimit(100000) -- release: you teleport for them
            task.wait(release)
        end
        laggerSetLimit(100000)
    end)
    -- speed + anti-fling clamp
    laggerConns.stepped = RunService.Stepped:Connect(function()
        local root, hum = getRoot(), getHum()
        if not root or not hum or hum.Health <= 0 then return end
        -- CFrame-step speed: small steps stay under the game's
        -- speed anti-cheat; WalkSpeed and velocity get reset/flung
        if hum.MoveDirection.Magnitude > 0.1 and S.LaggerSpeed > 16 then
            local extra = (S.LaggerSpeed - 16) / 60
            root.CFrame = root.CFrame + hum.MoveDirection * extra
        end
        local vel = root.AssemblyLinearVelocity
        local horiz = Vector3.new(vel.X, 0, vel.Z)
        local cap = S.LaggerSpeed + 25
        if horiz.Magnitude > cap then
            local scaled = horiz.Unit * cap
            root.AssemblyLinearVelocity = Vector3.new(scaled.X, math.clamp(vel.Y, -50, 50), scaled.Z)
        end
        root.AssemblyAngularVelocity = Vector3.zero
    end)
end

local function stopLagger()
    laggerSetLimit(100000)
    for _, conn in pairs(laggerConns) do
        conn:Disconnect()
    end
    laggerConns = {}
    local hum = getHum()
    if hum and not S.Speed then
        hum.WalkSpeed = 16
    end
end

--=====================================================
-- Menu items
--=====================================================
addLabel("— Main —")
addToggle("Speed Boost (when stealing)", "StealBoost")
addToggle("WalkSpeed", "Speed")
addSlider("WalkSpeed Value", "SpeedValue", 16, 150, 32)
addToggle("JumpPower", "Jump")
addSlider("JumpPower Value", "JumpValue", 50, 250, 80)
addToggle("Fly", "Fly")
addSlider("Fly Speed", "FlySpeed", 10, 200, 50)
addToggle("Noclip", "Noclip")
addToggle("Infinite Jump", "InfJump")
addToggle("Anti Ragdoll", "AntiRagdoll")

addLabel("— PvP —")
addToggle("Packet Lagger + Speed", "Lagger", function(on)
    if on then startLagger() else stopLagger() end
end)
addSlider("Lagger Speed", "LaggerSpeed", 16, 200, 50)
addSlider("Lagger Strength 1-3", "LaggerStrength", 1, 3, 2, 1)

addLabel("— Steal / Base —")
addToggle("Instant Prompt (no hold)", "InstantPrompt")
addToggle("Auto Collect Cash", "AutoCollect")
addToggle("Auto Lock Base", "AutoLock")
addButton("Teleport to My Base", function()
    local cf = getBaseCFrame()
    local root = getRoot()
    if cf and root then
        root.CFrame = cf
        notify("Teleported to base")
    else
        notify("Base not found - walk near your base once and try again")
    end
end)

addLabel("— ESP —")
addToggle("Player ESP", "PlayerESP")
addToggle("Brainrot ESP", "BrainrotESP")

addLabel("— Auto Finder —")
addButton("Open Auto Finder", function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/njkhjgcd/steal-a-brainrot-script/main/AutoFinder.lua"))()
end)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Body.Visible = not minimized
    Main.Size = minimized and UDim2.new(0, 300, 0, 40) or UDim2.new(0, 300, 0, 380)
    MinBtn.Text = minimized and "+" or "-"
end)
CloseBtn.MouseButton1Click:Connect(function()
    stopLagger()
    _G.SABHubRunning = false
    ScreenGui:Destroy()
end)

notify("SAB Hub loaded - Steal a Brainrot")

--=====================================================
-- Logic loops
--=====================================================

-- Speed / Jump
task.spawn(function()
    while _G.SABHubRunning do
        local hum = getHum()
        if hum then
            if S.StealBoost and not S.Speed then
                -- Boost only a bit above default while the toggle is on,
                -- useful to run a stolen brainrot back home faster.
                if hum.WalkSpeed < 40 then hum.WalkSpeed = 40 end
            end
            if S.AntiRagdoll then
                pcall(function()
                    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                    if hum:GetState() == Enum.HumanoidStateType.FallingDown then
                        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                    end
                end)
            end
        end
        task.wait(0.15)
    end
end)

-- Speed bypass: CFrame steps under the anti-cheat threshold
RunService.Stepped:Connect(function()
    if S.Speed and not S.Fly and _G.SABHubRunning then
        local root, hum = getRoot(), getHum()
        if root and hum and hum.Health > 0
            and hum.MoveDirection.Magnitude > 0.1 and S.SpeedValue > 16 then
            local extra = (S.SpeedValue - 16) / 60
            root.CFrame = root.CFrame + hum.MoveDirection * extra
        end
    end
end)

-- Noclip
RunService.Stepped:Connect(function()
    if S.Noclip and _G.SABHubRunning then
        local c = getChar()
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end
end)

-- Infinite Jump
UserInputService.JumpRequest:Connect(function()
    if not _G.SABHubRunning then return end
    local hum, root = getHum(), getRoot()
    if not hum or not root then return end
    if S.Jump then
        -- impulse jump: the game resets JumpPower
        local vel = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(vel.X, S.JumpValue, vel.Z)
    elseif S.InfJump then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Fly: CFrame movement (BodyVelocity gets blocked by the game)
RunService.Stepped:Connect(function()
    if S.Fly and _G.SABHubRunning then
        local root, hum = getRoot(), getHum()
        if root and hum and hum.Health > 0 then
            local step = S.FlySpeed / 60
            local move = hum.MoveDirection * step
            if hum.Jump then
                move = move + Vector3.new(0, step, 0)
            end
            root.CFrame = root.CFrame + move
            local vel = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(vel.X, 0, vel.Z)
        end
    end
end)

-- Instant Prompt: set every prompt's HoldDuration to 0
task.spawn(function()
    while _G.SABHubRunning do
        if S.InstantPrompt then
            for _, p in ipairs(allPrompts()) do
                pcall(function() p.HoldDuration = 0 end)
            end
        end
        task.wait(1)
    end
end)

-- Auto Collect + Auto Lock: fire matching prompts inside MY base only
task.spawn(function()
    while _G.SABHubRunning do
        if S.AutoCollect or S.AutoLock then
            local base = findMyBase()
            local root = getRoot()
            if base and root then
                for _, p in ipairs(base:GetDescendants()) do
                    if p:IsA("ProximityPrompt") then
                        local t = promptText(p)
                        if S.AutoCollect and (string.find(t, "collect") or string.find(t, "cash")) then
                            firePrompt(p)
                        end
                        if S.AutoLock and string.find(t, "lock") then
                            firePrompt(p)
                        end
                    end
                end
            end
        end
        task.wait(2)
    end
end)

--=====================================================
-- ESP
--=====================================================
local espFolder = Instance.new("Folder")
espFolder.Name = "SAB_ESP"
espFolder.Parent = ScreenGui

local function makeBillboard(target, text, color)
    local gui = Instance.new("BillboardGui")
    gui.Name = "SAB_ESP_TAG"
    gui.Size = UDim2.new(0, 160, 0, 36)
    gui.StudsOffset = Vector3.new(0, 3, 0)
    gui.AlwaysOnTop = true
    gui.Adornee = target
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color
    l.Font = Enum.Font.GothamBold
    l.TextSize = 13
    l.TextStrokeTransparency = 0.4
    l.Parent = gui
    gui.Parent = espFolder
    return gui
end

local playerTags = {}
local brainrotTags = {}

task.spawn(function()
    while _G.SABHubRunning do
        -- Player ESP
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local root = plr.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    if S.PlayerESP and not playerTags[plr] then
                        local hl = Instance.new("Highlight")
                        hl.Name = "SAB_ESP_HL"
                        hl.FillColor = Color3.fromRGB(255, 60, 60)
                        hl.FillTransparency = 0.5
                        hl.Parent = plr.Character
                        playerTags[plr] = {hl = hl, tag = makeBillboard(root, plr.DisplayName, Color3.fromRGB(255, 90, 90))}
                    elseif not S.PlayerESP and playerTags[plr] then
                        if playerTags[plr].hl then playerTags[plr].hl:Destroy() end
                        if playerTags[plr].tag then playerTags[plr].tag:Destroy() end
                        playerTags[plr] = nil
                    end
                end
            end
        end

        -- Brainrot ESP: models that carry a ProximityPrompt are the
        -- interactable brainrots in bases and on the conveyor.
        if S.BrainrotESP then
            local seen = {}
            for _, v in ipairs(Workspace:GetDescendants()) do
                if v:IsA("ProximityPrompt") then
                    local model = v:FindFirstAncestorOfClass("Model")
                    if model and model ~= getChar() then
                        local part = v.Parent
                        if part and part:IsA("BasePart") and not brainrotTags[model] and not seen[model] then
                            seen[model] = true
                            local label = v.ObjectText ~= "" and v.ObjectText or model.Name
                            brainrotTags[model] = makeBillboard(part, "🧠 " .. label, Color3.fromRGB(120, 255, 140))
                        end
                    end
                end
            end
        else
            for m, tag in pairs(brainrotTags) do
                if tag then tag:Destroy() end
                brainrotTags[m] = nil
            end
        end
        task.wait(2)
    end
    -- cleanup
    for _, d in pairs(playerTags) do
        if d.hl then d.hl:Destroy() end
        if d.tag then d.tag:Destroy() end
    end
    for _, tag in pairs(brainrotTags) do if tag then tag:Destroy() end end
end)
