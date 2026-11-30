-- ============================================================
-- THROW FOOD FOR ANIMALS - GOLD & BLACK FLY (FIXED)
-- Delta Executor Compatible (Android)
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- Configuration
local Config = {
    Enabled = false,
    Speed = 50,
    Vertical = 0 -- -1 = down, 1 = up, 0 = neutral
}

-- ============================================================
-- GUI CREATION (Gold & Black, Mobile Friendly)
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Fly_Gold"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 260, 0, 260)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -130)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(255, 215, 0)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Title.BorderSizePixel = 1
Title.BorderColor3 = Color3.fromRGB(255, 215, 0)
Title.Text = "FLY"
Title.TextColor3 = Color3.fromRGB(255, 215, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = MainFrame

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0.8, 0, 0, 50)
ToggleButton.Position = UDim2.new(0.1, 0, 0.13, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ToggleButton.BorderSizePixel = 2
ToggleButton.BorderColor3 = Color3.fromRGB(255, 215, 0)
ToggleButton.Text = "ENABLE FLY"
ToggleButton.TextColor3 = Color3.fromRGB(255, 215, 0)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 20
ToggleButton.Parent = MainFrame

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(1, 0, 0, 20)
SpeedLabel.Position = UDim2.new(0, 0, 0.4, 0)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "Fly Speed: 50"
SpeedLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
SpeedLabel.Font = Enum.Font.Gotham
SpeedLabel.TextSize = 14
SpeedLabel.Parent = MainFrame

local SpeedSlider = Instance.new("TextButton")
SpeedSlider.Size = UDim2.new(0.8, 0, 0, 30)
SpeedSlider.Position = UDim2.new(0.1, 0, 0.52, 0)
SpeedSlider.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
SpeedSlider.BorderSizePixel = 2
SpeedSlider.BorderColor3 = Color3.fromRGB(255, 215, 0)
SpeedSlider.Text = "Set Fly Speed: 50"
SpeedSlider.TextColor3 = Color3.fromRGB(255, 215, 0)
SpeedSlider.Font = Enum.Font.Gotham
SpeedSlider.TextSize = 14
SpeedSlider.Parent = MainFrame

-- Vertical control buttons (mobile fix)
local UpButton = Instance.new("TextButton")
UpButton.Size = UDim2.new(0.35, 0, 0, 30)
UpButton.Position = UDim2.new(0.1, 0, 0.68, 0)
UpButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
UpButton.BorderSizePixel = 2
UpButton.BorderColor3 = Color3.fromRGB(255, 215, 0)
UpButton.Text = "▲ UP"
UpButton.TextColor3 = Color3.fromRGB(255, 215, 0)
UpButton.Font = Enum.Font.GothamBold
UpButton.TextSize = 14
UpButton.Parent = MainFrame

local DownButton = Instance.new("TextButton")
DownButton.Size = UDim2.new(0.35, 0, 0, 30)
DownButton.Position = UDim2.new(0.55, 0, 0.68, 0)
DownButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
DownButton.BorderSizePixel = 2
DownButton.BorderColor3 = Color3.fromRGB(255, 215, 0)
DownButton.Text = "▼ DOWN"
DownButton.TextColor3 = Color3.fromRGB(255, 215, 0)
DownButton.Font = Enum.Font.GothamBold
DownButton.TextSize = 14
DownButton.Parent = MainFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 20)
StatusLabel.Position = UDim2.new(0, 0, 0.85, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status: OFF"
StatusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.Parent = MainFrame

-- ============================================================
-- FLY LOGIC
-- ============================================================

local flyConnection = nil
local bodyVelocity = nil

local function stopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    if bodyVelocity then
        bodyVelocity:Destroy()
        bodyVelocity = nil
    end
    Config.Vertical = 0
end

local function startFly()
    stopFly()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = hrp

    flyConnection = RunService.RenderStepped:Connect(function()
        if not Config.Enabled then return end
        if not bodyVelocity or not bodyVelocity.Parent then return end

        local camera = workspace.CurrentCamera
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local moveDir = humanoid and humanoid.MoveDirection or Vector3.zero

        local camCF = camera.CFrame
        local forward = camCF.LookVector
        local right = camCF.RightVector
        local up = Vector3.new(0, 1, 0)

        -- Horizontal movement from joystick (camera-relative)
        local velocity = Vector3.zero
        if moveDir.Magnitude > 0.1 then
            velocity = (forward * moveDir.Z + right * moveDir.X) * Config.Speed
        end

        -- Vertical from UP/DOWN buttons or keyboard
        local vSpeed = Config.Vertical
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vSpeed = 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vSpeed = -1 end
        velocity = velocity + up * (vSpeed * Config.Speed)

        bodyVelocity.Velocity = velocity
    end)
end

-- Apply on spawn / respawn
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    if Config.Enabled then
        startFly()
    end
    -- Auto-stop if character dies
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Died:Connect(function()
            stopFly()
        end)
    end
end)

-- Toggle button
ToggleButton.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    if Config.Enabled then
        ToggleButton.Text = "DISABLE FLY"
        ToggleButton.TextColor3 = Color3.fromRGB(255, 50, 50)
        StatusLabel.Text = "Status: ON"
        StatusLabel.TextColor3 = Color3.fromRGB(50, 255, 50)
        startFly()
    else
        ToggleButton.Text = "ENABLE FLY"
        ToggleButton.TextColor3 = Color3.fromRGB(255, 215, 0)
        StatusLabel.Text = "Status: OFF"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        stopFly()
    end
end)

-- Fly speed cycle
local speedOptions = {25, 50, 75, 100, 150, 200, 300}
local speedIndex = 2 -- start at 50

SpeedSlider.MouseButton1Click:Connect(function()
    speedIndex = speedIndex + 1
    if speedIndex > #speedOptions then speedIndex = 1 end
    Config.Speed = speedOptions[speedIndex]
    SpeedSlider.Text = "Set Fly Speed: " .. Config.Speed
    SpeedLabel.Text = "Fly Speed: " .. Config.Speed
end)

-- Mobile vertical buttons (hold to move up/down)
UpButton.MouseButton1Down:Connect(function()
    Config.Vertical = 1
end)
UpButton.MouseButton1Up:Connect(function()
    if Config.Vertical == 1 then Config.Vertical = 0 end
end)

DownButton.MouseButton1Down:Connect(function()
    Config.Vertical = -1
end)
DownButton.MouseButton1Up:Connect(function()
    if Config.Vertical == -1 then Config.Vertical = 0 end
end)
