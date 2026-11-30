-- ============================================================
-- THROW FOOD FOR ANIMALS - GOLD & BLACK ESP (DELTA COMPATIBLE)
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Configuration
local Config = {
    Enabled = false,
    Box = true,
    Name = true,
    Distance = true,
    Color = Color3.fromRGB(255, 215, 0), -- Gold
    TextColor = Color3.fromRGB(255, 215, 0),
    OutlineColor = Color3.fromRGB(0, 0, 0)
}

-- ESP Storage
local ESPObjects = {}

-- ============================================================
-- GUI CREATION (Gold & Black, Mobile Friendly)
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AnimalESP_Gold"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 260, 0, 140)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -70)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15) -- Black
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(255, 215, 0) -- Gold
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Title.BorderSizePixel = 1
Title.BorderColor3 = Color3.fromRGB(255, 215, 0)
Title.Text = "ANIMAL ESP"
Title.TextColor3 = Color3.fromRGB(255, 215, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = MainFrame

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0.8, 0, 0, 50)
ToggleButton.Position = UDim2.new(0.1, 0, 0.3, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ToggleButton.BorderSizePixel = 2
ToggleButton.BorderColor3 = Color3.fromRGB(255, 215, 0)
ToggleButton.Text = "ENABLE ESP"
ToggleButton.TextColor3 = Color3.fromRGB(255, 215, 0)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 20
ToggleButton.Parent = MainFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 20)
StatusLabel.Position = UDim2.new(0, 0, 0.75, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status: OFF"
StatusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.Parent = MainFrame

-- ============================================================
-- ESP LOGIC
-- ============================================================

local function CreateESP(player)
    if player == LocalPlayer or ESPObjects[player] then return end

    local Drawings = {
        Box = Drawing.new("Square"),
        Name = Drawing.new("Text"),
        Distance = Drawing.new("Text")
    }

    Drawings.Box.Thickness = 1
    Drawings.Box.Filled = false
    Drawings.Box.Color = Config.Color
    Drawings.Box.Visible = false

    Drawings.Name.Size = 14
    Drawings.Name.Center = true
    Drawings.Name.Outline = true
    Drawings.Name.Color = Config.TextColor
    Drawings.Name.Visible = false

    Drawings.Distance.Size = 12
    Drawings.Distance.Center = true
    Drawings.Distance.Outline = true
    Drawings.Distance.Color = Config.TextColor
    Drawings.Distance.Visible = false

    ESPObjects[player] = Drawings
end

local function RemoveESP(player)
    if ESPObjects[player] then
        for _, drawing in pairs(ESPObjects[player]) do
            drawing:Remove()
        end
        ESPObjects[player] = nil
    end
end

-- Setup existing players
for _, player in pairs(Players:GetPlayers()) do
    CreateESP(player)
end

-- Auto-detect joins
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

-- ============================================================
-- RENDER LOOP
-- ============================================================
RunService.RenderStepped:Connect(function()
    if not Config.Enabled then
        for _, esp in pairs(ESPObjects) do
            for _, drawing in pairs(esp) do
                drawing.Visible = false
            end
        end
        return
    end

    local localChar = LocalPlayer.Character
    if not localChar then return end
    local localHRP = localChar:FindFirstChild("HumanoidRootPart")
    if not localHRP then return end

    for player, esp in pairs(ESPObjects) do
        local character = player.Character
        if not character then
            for _, d in pairs(esp) do d.Visible = false end
            continue
        end

        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")

        if not hrp or not humanoid or humanoid.Health <= 0 then
            for _, d in pairs(esp) do d.Visible = false end
            continue
        end

        -- Project 3D position to 2D screen
        local screenPos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position)
        
        if onScreen then
            -- Calculate box size based on distance (simple scale)
            local distance = (localHRP.Position - hrp.Position).Magnitude
            local height = math.clamp(2000 / distance, 20, 100)
            local width = height * 0.6
            
            local x = screenPos.X
            local y = screenPos.Y

            -- Box
            if Config.Box then
                esp.Box.Size = Vector2.new(width, height)
                esp.Box.Position = Vector2.new(x - width/2, y - height/2)
                esp.Box.Color = Config.Color
                esp.Box.Visible = true
            else
                esp.Box.Visible = false
            end

            -- Name
            if Config.Name then
                esp.Name.Text = player.Name
                esp.Name.Position = Vector2.new(x, y - height/2 - 18)
                esp.Name.Visible = true
            else
                esp.Name.Visible = false
            end

            -- Distance
            if Config.Distance then
                esp.Distance.Text = string.format("%d m", math.floor(distance))
                esp.Distance.Position = Vector2.new(x, y + height/2 + 5)
                esp.Distance.Visible = true
            else
                esp.Distance.Visible = false
            end
        else
            for _, d in pairs(esp) do d.Visible = false end
        end
    end
end)

-- ============================================================
-- BUTTON LOGIC
-- ============================================================
ToggleButton.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    if Config.Enabled then
        ToggleButton.Text = "DISABLE ESP"
        ToggleButton.TextColor3 = Color3.fromRGB(255, 50, 50)
        StatusLabel.Text = "Status: ON"
        StatusLabel.TextColor3 = Color3.fromRGB(50, 255, 50)
    else
        ToggleButton.Text = "ENABLE ESP"
        ToggleButton.TextColor3 = Color3.fromRGB(255, 215, 0)
        StatusLabel.Text = "Status: OFF"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
    end
end)
