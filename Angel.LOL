--! ANGEL.LOL 3.0 Executor Version (No Prediction)

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

-- Variables
local lock = false
local target = nil
local dragging = false
local dragOffset = Vector2.new()

-- HSV rainbow
local function HSV(h, s, v)
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p = v * (1 - s)
    local q = v * (1 - f * s)
    local t = v * (1 - (1 - f) * s)
    i = i % 6
    if i == 0 then return Color3.new(v, t, p)
    elseif i == 1 then return Color3.new(q, v, p)
    elseif i == 2 then return Color3.new(p, v, t)
    elseif i == 3 then return Color3.new(p, q, v)
    elseif i == 4 then return Color3.new(t, p, v)
    else return Color3.new(v, p, q)
    end
end

-- Intro
local function PlayIntro()
    local IntroGui = Instance.new("ScreenGui")
    IntroGui.Name = "ANGEL_INTRO"
    IntroGui.ResetOnSpawn = false
    IntroGui.Parent = PlayerGui

    local Frame = Instance.new("Frame", IntroGui)
    Frame.Size = UDim2.new(1,0,1,0)
    Frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
    Frame.BorderSizePixel = 5
    Frame.BorderColor3 = Color3.fromRGB(0,100,255)

    local IntroText = Instance.new("TextLabel", Frame)
    IntroText.AnchorPoint = Vector2.new(0.5,0.5)
    IntroText.Position = UDim2.new(0.5,0,0.5,0)
    IntroText.Size = UDim2.new(0.8,0,0.3,0)
    IntroText.Font = Enum.Font.GothamBlack
    IntroText.TextScaled = true
    IntroText.BackgroundTransparency = 1
    IntroText.Text = ""
    IntroText.TextTransparency = 1

    -- Step 1: Fade in "Introducing" with rainbow
    IntroText.Text = "Introducing"
    local hue = 0
    local conn
    conn = RunService.RenderStepped:Connect(function(dt)
        hue = (hue + dt*0.5) % 1
        IntroText.TextColor3 = HSV(hue, 1, 1)
        if IntroText.TextTransparency > 0 then
            IntroText.TextTransparency = IntroText.TextTransparency - 0.05
        end
    end)
    task.wait(1)
    conn:Disconnect()

    -- Step 2: Fade out "Introducing"
    conn = RunService.RenderStepped:Connect(function(dt)
        hue = (hue + dt*0.5) % 1
        IntroText.TextColor3 = HSV(hue, 1, 1)
    end)
    for i = 0,1,0.05 do
        IntroText.TextTransparency = i
        task.wait(0.05)
    end
    conn:Disconnect()

    task.wait(0.5)

    -- Step 3: Show "Angel.LOL" with rainbow
    IntroText.Text = "Angel.LOL"
    IntroText.TextTransparency = 0
    hue = 0
    conn = RunService.RenderStepped:Connect(function(dt)
        hue = (hue + dt*0.5) % 1
        IntroText.TextColor3 = HSV(hue,1,1)
    end)
    task.wait(3)
    conn:Disconnect()

    -- Step 4: Fade out "Angel.LOL"
    for i = 0,1,0.05 do
        IntroText.TextTransparency = i
        task.wait(0.05)
    end

    IntroGui:Destroy()

    -- Keybind hint
    local KeyGui = Instance.new("ScreenGui")
    KeyGui.ResetOnSpawn = false
    KeyGui.Parent = PlayerGui

    local KeyText = Instance.new("TextLabel", KeyGui)
    KeyText.AnchorPoint = Vector2.new(0.5,0.5)
    KeyText.Position = UDim2.new(0.5,0,0.5,0)
    KeyText.Size = UDim2.new(0.6,0,0.1,0)
    KeyText.Font = Enum.Font.GothamBold
    KeyText.TextScaled = true
    KeyText.BackgroundTransparency = 0.5
    KeyText.BackgroundColor3 = Color3.fromRGB(0,0,0)
    KeyText.BorderSizePixel = 2
    KeyText.BorderColor3 = Color3.fromRGB(0,100,255)
    KeyText.TextColor3 = Color3.fromRGB(255,255,255)
    KeyText.Text = "Press Q to Lock/Unlock"
    task.wait(2)
    KeyGui:Destroy()
end

-- Helpers
local function IsAlive(player)
    if not player or not player.Character then return false end
    local hum = player.Character:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function GetTargetOnCrosshair()
    local closest, closestDist
    local vp = Camera.ViewportSize
    local screenCenter = Vector2.new(vp.X/2, vp.Y/2)
    for _,plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and IsAlive(plr) then
            local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local screenPos,onScreen = Camera:WorldToViewportPoint(root.Position)
                if onScreen then
                    local pos2D = Vector2.new(screenPos.X, screenPos.Y)
                    local dist = (pos2D - screenCenter).Magnitude
                    if not closestDist or dist < closestDist then
                        closest = plr
                        closestDist = dist
                    end
                end
            end
        end
    end
    return closest
end

-- GUI
local function CreateMainGUI()
    local MainGui = Instance.new("ScreenGui")
    MainGui.Name = "ANGELL_GUI"
    MainGui.ResetOnSpawn = false
    MainGui.Parent = PlayerGui

    local Button = Instance.new("TextButton", MainGui)
    Button.Name = "LockButton"
    Button.Size = UDim2.new(0,180,0,40)
    Button.Position = UDim2.new(0,12,0,12)
    Button.BackgroundColor3 = Color3.fromRGB(20,20,20)
    Button.BorderSizePixel = 2
    Button.BorderColor3 = Color3.fromRGB(0,100,255)
    Button.Font = Enum.Font.GothamBlack
    Button.TextSize = 18
    Button.Text = "ANGEL.LOL"
    Button.TextColor3 = Color3.fromRGB(255,255,255)

    local NameLabel = Instance.new("TextLabel", Button)
    NameLabel.AnchorPoint = Vector2.new(0,1)
    NameLabel.Size = UDim2.new(1,-10,0,16)
    NameLabel.Position = UDim2.new(0,5,1,-4)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = "No target"
    NameLabel.Font = Enum.Font.GothamMedium
    NameLabel.TextSize = 12
    NameLabel.TextColor3 = Color3.fromRGB(200,200,200)

    -- Drag logic
    Button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragOffset = input.Position - Button.AbsolutePosition
        end
    end)
    Button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local newPos = input.Position - dragOffset
            Button.Position = UDim2.new(0,newPos.X,0,newPos.Y)
        end
    end)

    -- Toggle lock
    local function ToggleLock()
        lock = not lock
        target = nil
        if lock then
            target = GetTargetOnCrosshair()
            NameLabel.Text = target and ("Target: "..target.Name) or "No valid target"
        else
            NameLabel.Text = "No target"
        end
    end
    Button.MouseButton1Click:Connect(ToggleLock)

    -- Keybind Q
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.Q then
            ToggleLock()
        end
    end)

    -- Camera lock
    RunService.RenderStepped:Connect(function()
        local h = (tick()*0.25)%1
        if Button then Button.TextColor3 = HSV(h,1,1) end
        if NameLabel then NameLabel.TextColor3 = HSV((h+0.2)%1,1,1) end

        if lock and target and IsAlive(target) then
            local aimPart = target.Character and (target.Character:FindFirstChild("UpperTorso") or target.Character:FindFirstChild("Head"))
            if aimPart then
                local hum = target.Character:FindFirstChildOfClass("Humanoid")
                local fallOffset = Vector3.new(0,-0.4392,0)

                local smooth = 0.4
                if hum and hum:GetState() == Enum.HumanoidStateType.Freefall then
                    smooth = 0.1
                end

                local targetPos = aimPart.Position + fallOffset
                local camPos = Camera.CFrame.Position
                Camera.CFrame = CFrame.new(camPos, targetPos:Lerp(aimPart.Position + fallOffset, smooth))
            end
        else
            target = lock and GetTargetOnCrosshair() or nil
            if target then
                NameLabel.Text = "Target: "..target.Name
            else
                NameLabel.Text = "No target"
            end
        end
    end)
end

-- Execute
PlayIntro()
CreateMainGUI()