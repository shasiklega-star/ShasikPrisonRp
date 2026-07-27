-- Prison RP Script v3.0 | by shasik_1488
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")

local states = {
    godmode = false,
    speed = false,
    noclip = false,
    fly = false,
    doors = false,
    antiafk = false,
    universal = false,
    invisible = false
}

local flyConnection = nil
local antiAFKConnection = nil

-- ============================================
-- АНТИ-ОБХОД АНТИЧИТА
-- ============================================
pcall(function()
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("Script") or v:IsA("LocalScript") then
            if v.Name:lower():find("anticheat") or v.Name:lower():find("anti") or v.Name:lower():find("detect") then
                v.Disabled = true
            end
        end
        if v:IsA("RemoteEvent") and v.Name:lower():find("anti") then
            v:Destroy()
        end
    end
    if getgenv then
        getgenv().detected = false
        getgenv().secure = true
    end
    game:GetService("ReplicatedStorage").Ping:Destroy()
    pcall(function()
        game:GetService("ReplicatedStorage").AntiCheat:Destroy()
    end)
    for _, v in pairs(game.CoreGui:GetDescendants()) do
        if v:IsA("ScreenGui") and v.Name:lower():find("anti") then
            v:Destroy()
        end
    end
end)

-- ============================================
-- НЕВИДИМОСТЬ
-- ============================================
function tInvisible()
    states.invisible = not states.invisible
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Transparency = states.invisible and 1 or 0
        end
        if part:IsA("Accessory") or part:IsA("Shirt") or part:IsA("Pants") then
            part:Destroy()
        end
    end
    character.Head.LocalTransparencyModifier = states.invisible and 1 or 0
    notify("Невидимость", states.invisible)
end

-- ============================================
-- ДВЕРИ (УНИВЕРСАЛЬНЫЕ)
-- ============================================
function tUniversalDoors()
    states.universal = not states.universal
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (
            obj.Name:lower():find("door") or
            obj.Name:lower():find("gate") or
            obj.Name:lower():find("cell") or
            obj.Name:lower():find("entrance") or
            obj.Name:lower():find("exit") or
            obj.Name:lower():find("window") or
            obj.Name:lower():find("barrier")
        ) then
            obj.CanCollide = not states.universal
            obj.Transparency = states.universal and 0.5 or 0
            if obj.Parent and obj.Parent:FindFirstChild("ClickDetector") then
                fireclickdetector(obj.Parent:FindFirstChild("ClickDetector"))
            end
            if obj.Parent and obj.Parent:FindFirstChild("Lock") then
                obj.Parent:FindFirstChild("Lock"):Destroy()
            end
        end
    end
    notify("Универсальные двери", states.universal)
end

-- ============================================
-- ФУНКЦИИ
-- ============================================
function tGodmode()
    states.godmode = not states.godmode
    if states.godmode then
        humanoid.MaxHealth = 999999
        humanoid.Health = 999999
        spawn(function()
            while states.godmode do
                if humanoid.Health < 999000 then humanoid.Health = 999999 end
                wait(0.1)
            end
        end)
    else
        humanoid.MaxHealth = 100
        humanoid.Health = 100
    end
    notify("Бессмертие", states.godmode)
end

function tSpeed()
    states.speed = not states.speed
    humanoid.WalkSpeed = states.speed and 100 or 16
    notify("Скорость", states.speed)
end

function tNoClip()
    states.noclip = not states.noclip
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not states.noclip
        end
    end
    notify("No Clip", states.noclip)
end

function tFly()
    states.fly = not states.fly
    if states.fly then
        root.Anchored = true
        notify("Fly", true)
        if flyConnection then flyConnection:Disconnect() end
        flyConnection = game:GetService("RunService").Heartbeat:Connect(function()
            if not states.fly then return end
            local move = Vector3.new(0, 0, 0)
            if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.W) then move = move + Vector3.new(0, 0, -3) end
            if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.S) then move = move + Vector3.new(0, 0, 3) end
            if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.A) then move = move + Vector3.new(-3, 0, 0) end
            if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.D) then move = move + Vector3.new(3, 0, 0) end
            if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 3, 0) end
            if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.LeftShift) then move = move + Vector3.new(0, -3, 0) end
            root.CFrame = root.CFrame + move
        end)
    else
        if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
        root.Anchored = false
        notify("Fly", false)
    end
end

function tAntiAFK()
    states.antiafk = not states.antiafk
    if states.antiafk then
        if antiAFKConnection then antiAFKConnection:Disconnect() end
        antiAFKConnection = game:GetService("RunService").Heartbeat:Connect(function()
            if not states.antiafk then return end
            humanoid.MoveTo(root.Position + Vector3.new(0, 0, 0.1))
        end)
    else
        if antiAFKConnection then antiAFKConnection:Disconnect(); antiAFKConnection = nil end
    end
    notify("Анти-АФК", states.antiafk)
end

function notify(title, state)
    game.StarterGui:SetCore("SendNotification", {
        Title = "PRISON RP",
        Text = state and "✅ " .. title .. " ВКЛ" or "❌ " .. title .. " ВЫКЛ",
        Duration = 2
    })
end

-- ============================================
-- МЕНЮ
-- ============================================
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "ShasikCheat"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 260, 0, 380)
frame.Position = UDim2.new(0.5, -130, 0.5, -190)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "━━━━ PRISON RP ━━━━"
title.TextColor3 = Color3.fromRGB(255, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.SourceSansBold
title.TextSize = 18

local btns = {
    {name = "❤ бессмертие", func = tGodmode, state = "godmode"},
    {name = "⚡ супер скорость", func = tSpeed, state = "speed"},
    {name = "👻 no clip", func = tNoClip, state = "noclip"},
    {name = "✈ fly", func = tFly, state = "fly"},
    {name = "🚪 универсальные двери", func = tUniversalDoors, state = "universal"},
    {name = "🔒 анти-афк", func = tAntiAFK, state = "antiafk"},
    {name = "👀 невидимость", func = tInvisible, state = "invisible"}
}

for i, btn in ipairs(btns) do
    local b = Instance.new("TextButton", frame)
    b.Size = UDim2.new(1, -20, 0, 35)
    b.Position = UDim2.new(0, 10, 0, 40 + (i-1)*40)
    b.Text = btn.name .. "    [❍⊃]"
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    b.Font = Enum.Font.SourceSans
    b.TextSize = 16
    
    b.MouseButton1Click:Connect(function()
        btn.func()
        if states[btn.state] then
            b.Text = btn.name .. "    [⊂❍]"
            b.TextColor3 = Color3.fromRGB(0, 255, 0)
        else
            b.Text = btn.name .. "    [❍⊃]"
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end)
end

local exitBtn = Instance.new("TextButton", frame)
exitBtn.Size = UDim2.new(1, -20, 0, 35)
exitBtn.Position = UDim2.new(0, 10, 0, 40 + #btns*40 + 10)
exitBtn.Text = "── ⛔ выход ──"
exitBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
exitBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
exitBtn.Font = Enum.Font.SourceSansBold
exitBtn.TextSize = 16
exitBtn.MouseButton1Click:Connect(function()
    if flyConnection then flyConnection:Disconnect() end
    if antiAFKConnection then antiAFKConnection:Disconnect() end
    root.Anchored = false
    gui:Destroy()
end)

print("✅ Prison RP Cheat by shasik_1488 готов!")
