--[[
    Football Fusion 3 - QB Aimbot & Ball Magnet
    MOBILE OPTIMIZED for Delta Executor
    Features: Touch controls, low memory usage, mobile-friendly UI
]]

-- Mobile Optimized Settings
local Settings = {
    AimbotEnabled = true,
    MagnetEnabled = true,
    AimSpeed = 0.7,           -- Adjusted for mobile performance
    MagnetStrength = 120,      -- Optimized for mobile
    MagnetRadius = 60,         -- Mobile-friendly range
    ShowESP = false,           -- Disabled by default for mobile FPS
    TeamCheck = true,
    AutoThrow = true,
    Prediction = true,
    MobileMode = true,         -- Enable mobile optimizations
    LowMemoryMode = true,      -- Reduce memory usage
    TouchControls = true,      -- Enable touch buttons
}

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

-- Variables
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Ball = nil
local Target = nil

-- Mobile UI Elements
local MobileUI = nil
local TouchButtons = {}

-- Create Mobile UI (Optimized for small screens)
local function CreateMobileUI()
    if not Settings.TouchControls then return end
    
    -- Create ScreenGui in PlayerGui (better for mobile)
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "MobileScriptUI"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    -- Small toggle button for
  
