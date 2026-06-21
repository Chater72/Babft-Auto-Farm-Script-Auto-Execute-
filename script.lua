-- Исправленный автофарм (на базе твоего первого кода) + GUI + счётчик золота

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local farming = true
local totalFarmed = 0
local lastGold = 0

local flyHeight = 15
local chestHeight = 2.8
local tweenSpeed = 410
local waitAfterStage = 0.28

local stages = {"CaveStage1","CaveStage2","CaveStage3","CaveStage4","CaveStage5","CaveStage6","CaveStage7","CaveStage8","CaveStage9","CaveStage10"}

-- ==================== GUI ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 290, 0, 170)
Frame.Position = UDim2.new(1, -310, 0, 30)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "🚤 Cave AutoFarm"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Frame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 32, 0, 32)
CloseBtn.Position = UDim2.new(1, -38, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.TextScaled = true
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = Frame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

local StartBtn = Instance.new("TextButton")
StartBtn.Size = UDim2.new(0.88, 0, 0, 48)
StartBtn.Position = UDim2.new(0.06, 0, 0, 52)
StartBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
StartBtn.Text = "⏹  ОСТАНОВИТЬ ФАРМ"
StartBtn.TextColor3 = Color3.new(1,1,1)
StartBtn.TextScaled = true
StartBtn.Font = Enum.Font.GothamBold
StartBtn.Parent = Frame
Instance.new("UICorner", StartBtn).CornerRadius = UDim.new(0, 10)

local GoldLabel = Instance.new("TextLabel")
GoldLabel.Size = UDim2.new(0.9, 0, 0, 40)
GoldLabel.Position = UDim2.new(0.05, 0, 0, 115)
GoldLabel.BackgroundTransparency = 1
GoldLabel.Text = "Нафармлено: 0"
GoldLabel.TextColor3 = Color3.fromRGB(255, 220, 0)
GoldLabel.TextScaled = true
GoldLabel.Font = Enum.Font.GothamSemibold
GoldLabel.Parent = Frame

-- ==================== ФУНКЦИИ ====================

local function getCurrentGold()
    return (player:FindFirstChild("Data") and player.Data:FindFirstChild("Gold")) and player.Data.Gold.Value or 0
end

local function createAntiFall(hrp)
    if hrp:FindFirstChild("AntiFallBV") then hrp.AntiFallBV:Destroy() end
    if hrp:FindFirstChild("AntiFallBG") then hrp.AntiFallBG:Destroy() end

    local bv = Instance.new("BodyVelocity")
    bv.Name = "AntiFallBV"
    bv.MaxForce = Vector3.new(0, math.huge, 0)
    bv.Velocity = Vector3.new(0, 9, 0)
    bv.Parent = hrp

    local bg = Instance.new("BodyGyro")
    bg.Name = "AntiFallBG"
    bg.MaxTorque = Vector3.new(math.huge, 0, math.huge)
    bg.P = 12000
    bg.Parent = hrp

    RunService.Heartbeat:Connect(function()
        if hrp and bv and bg and hrp.Parent then
            bv.Velocity = Vector3.new(0, 9, 0)
            bg.CFrame = CFrame.new(hrp.Position)
        end
    end)
end

local function getDarknessPart(name)
    local ns = workspace.BoatStages and workspace.BoatStages:FindFirstChild("NormalStages")
    if not ns then return nil end
    local stage = ns:FindFirstChild(name)
    if not stage then return nil end
    return stage:FindFirstChild("DarknessPart")
end

local function teleportTo(part, hrp, customHeight)
    if not part or not hrp then return end
    local height = customHeight or flyHeight
    local target = part.CFrame * CFrame.new(0, height, 0)
    
    local distance = (hrp.Position - target.Position).Magnitude
    local time = distance / tweenSpeed
   
    local tween = TweenService:Create(hrp, TweenInfo.new(time, Enum.EasingStyle.Linear), {CFrame = target})
    tween:Play()
    tween.Completed:Wait()
    task.wait(waitAfterStage)
end

local function touchGoldenChest(hrp)
    local theEnd = workspace.BoatStages.NormalStages:FindFirstChild("TheEnd")
    if not theEnd then return end
    local chest = theEnd:FindFirstChild("GoldenChest")
    if not chest then return end
    local trigger = chest:FindFirstChild("Trigger")
    if not trigger then return end
   
    teleportTo(trigger, hrp, chestHeight)
   
    for i = 1, 10 do
        firetouchinterest(hrp, trigger, 0)
        task.wait(0.035)
        firetouchinterest(hrp, trigger, 1)
        task.wait(0.025)
    end
end

local function doReset(humanoid)
    if humanoid then
        humanoid.Health = 0
    end
end

local function jumpOnSpawn(character)
    local humanoid = character:WaitForChild("Humanoid", 3)
    if humanoid then
        task.wait(0.6)
        humanoid.Jump = true
    end
end

local function startFarm()
    local character = player.Character or player.CharacterAdded:Wait()
    character:WaitForChild("HumanoidRootPart", 5)
    character:WaitForChild("Humanoid", 5)
    
    jumpOnSpawn(character)  -- важно для разблокировки движения после спавна

    local hrp = character:WaitForChild("HumanoidRootPart")
    local humanoid = character:WaitForChild("Humanoid")
    
    createAntiFall(hrp)
    
    print("🚤 Фарм перезапущен после респавна")
    
    while farming do
        for _, stageName in ipairs(stages) do
            if not farming then break end
            local part = getDarknessPart(stageName)
            if part then
                teleportTo(part, hrp)
            end
        end
        
        if not farming then break end
        
        touchGoldenChest(hrp)
        task.wait(0.9)
        doReset(humanoid)
        
        task.wait(3.0)  -- увеличенная пауза
    end
end

-- Обновление счётчика золота
RunService.Heartbeat:Connect(function()
    if not farming then return end
    local current = getCurrentGold()
    if current > lastGold then
        totalFarmed = totalFarmed + (current - lastGold)
        lastGold = current
    else
        lastGold = current
    end
    GoldLabel.Text = "Нафармлено: " .. totalFarmed
end)

-- Кнопки GUI
StartBtn.MouseButton1Click:Connect(function()
    farming = not farming
    if farming then
        StartBtn.Text = "⏹  ОСТАНОВИТЬ ФАРМ"
        StartBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
        task.spawn(startFarm)
    else
        StartBtn.Text = "▶  НАЧАТЬ ФАРМ"
        StartBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 80)
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    farming = false
    ScreenGui:Destroy()
end)

-- Автозапуск
print("✅ Исправленный автофарм запущен!")
lastGold = getCurrentGold()

player.CharacterAdded:Connect(function(char)
    task.wait(2.2)
    if farming then
        task.spawn(startFarm)
    end
end)

if player.Character then
    task.spawn(startFarm)
end
