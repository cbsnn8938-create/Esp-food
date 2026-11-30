-- ============================================================
-- DRIVING EMPIRE - GOLD & BLACK HIGH JUMP
-- Made by Chandler2i28x
-- Delta Executor Compatible (Android)
-- ============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Configuration
local Config = {
    Enabled = false,
    JumpPower = 150,
    DefaultJumpPower = 50
}

-- ============================================================
-- GUI CREATION (Gold & Black, Mobile Friendly)
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HighJump_Gold"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 260, 0, 240)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -120)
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
Title.Text = "HIGH JUMP - Chandler2i28x"
Title.TextColor3 = Color3.fromRGB(255, 215, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0.8, 0, 0, 50)
ToggleButton.Position = UDim2.new(0.1, 0, 0.17, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ToggleButton.BorderSizePixel = 2
ToggleButton.BorderColor3 = Color3.fromRGB(255, 215, 0)
ToggleButton.Text = "ENABLE JUMP"
ToggleButton.TextColor3 = Color3.fromRGB(255, 215, 0)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 20
ToggleButton.Parent = MainFrame

local PowerLabel = Instance.new("TextLabel")
PowerLabel.Size = UDim2.new(1, 0, 0, 20)
PowerLabel.Position = UDim2.new(0, 0, 0.47, 0)
PowerLabel.BackgroundTransparency = 1
PowerLabel.Text = "Jump Power: 150"
PowerLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
PowerLabel.Font = Enum.Font.Gotham
PowerLabel.TextSize = 14
PowerLabel.Parent = MainFrame

local PowerSlider = Instance.new("TextButton")
PowerSlider.Size = UDim2.new(0.8, 0, 0, 30)
PowerSlider.Position = UDim2.new(0.1, 0, 0.59, 0)
PowerSlider.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
PowerSlider.BorderSizePixel = 2
PowerSlider.BorderColor3 = Color3.fromRGB(255, 215, 0)
PowerSlider.Text = "Set Jump Power: 150"
PowerSlider.TextColor3 = Color3.fromRGB(255, 215, 0)
PowerSlider.Font = Enum.Font.Gotham
PowerSlider.TextSize = 14
PowerSlider.Parent = MainFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 20)
StatusLabel.Position = UDim2.new(0, 0, 0.75, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status: OFF"
StatusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.Parent = MainFrame

local CreditLabel = Instance.new("TextLabel")
CreditLabel.Size = UDim2.new(1, 0, 0, 20)
CreditLabel.Position = UDim2.new(0, 0, 0.88, 0)
CreditLabel.BackgroundTransparency = 1
CreditLabel.Text = "Made by Chandler2i28x"
CreditLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
CreditLabel.Font = Enum.Font.Gotham
CreditLabel.TextSize = 11
CreditLabel.Parent = MainFrame

-- ============================================================
-- JUMP LOGIC
-- ============================================================

local function getHumanoid()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

local function applyJumpPower()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Config.Enabled and Config.JumpPower or Config.DefaultJumpPower
    end
end

-- Reapply on spawn / respawn
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    applyJumpPower()
end)

-- Vehicle boost: when seated and jump pressed, push the vehicle up
local vehicleConnection = nil
local function setupVehicleBoost()
    if vehicleConnection then vehicleConnection:Disconnect() end
    vehicleConnection = UserInputService.JumpRequest:Connect(function()
        if not Config.Enabled then return end
        local char = LocalPlayer.Character
        if not char then return end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        local seat = humanoid.SeatPart
        if seat then
            local vehicle = seat:FindFirstAncestorOfClass("Model")
            if vehicle then
                local primary = vehicle.PrimaryPart or vehicle:FindFirstChild("HumanoidRootPart")
                if primary then
                    local bv = primary:FindFirstChild("JumpBoost") or Instance.new("BodyVelocity")
                    bv.Name = "JumpBoost"
                    bv.MaxForce = Vector3.new(0, 1e6, 0)
                    bv.Velocity = Vector3.new(0, Config.JumpPower / 2, 0)
                    bv.Parent = primary
                    task.delay(0.3, function()
                        if bv and bv.Parent then bv:Destroy() end
                    end)
                end
            end
        end
    end)
end
setupVehicleBoost()

-- Toggle button
ToggleButton.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    if Config.Enabled then
        ToggleButton.Text = "DISABLE JUMP"
        ToggleButton.TextColor3 = Color3.fromRGB(255, 50, 50)
        StatusLabel.Text = "Status: ON"
        StatusLabel.TextColor3 = Color3.fromRGB(50, 255, 50)
    else
        ToggleButton.Text = "ENABLE JUMP"
        ToggleButton.TextColor3 = Color3.fromRGB(255, 215, 0)
        StatusLabel.Text = "Status: OFF"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
    end
    applyJumpPower()
end)

-- Jump power cycle
local powerOptions = {100, 150, 200, 300, 500, 750, 1000}
local powerIndex = 2 -- start at 150

PowerSlider.MouseButton1Click:Connect(function()
    powerIndex = powerIndex + 1
    if powerIndex > #powerOptions then powerIndex = 1 end
    Config.JumpPower = powerOptions[powerIndex]
    PowerSlider.Text = "Set Jump Power: " .. Config.JumpPower
    PowerLabel.Text = "Jump Power: " .. Config.JumpPower
    if Config.Enabled then applyJumpPower() end
end)
