-- ==========================================
-- GRIMMZ HUB V2 - DYNAMIC ISLAND & PASSIVE AURA
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local SettingsFile = "GrimmzHub_V2.json"
local Settings = {
    AuraEnabled = true,
    FastAttack = true,
    NoClip = false,
    WalkSpeed = 16,
    AuraRadius = 35
}

-- Load Settings
if isfile and isfile(SettingsFile) then
    local success, data = pcall(function() return HttpService:JSONDecode(readfile(SettingsFile)) end)
    if success and data then
        for k, v in pairs(data) do Settings[k] = v end
    end
end

local function SaveSettings()
    if writefile then
        pcall(function() writefile(SettingsFile, HttpService:JSONEncode(Settings)) end)
    end
end

-- ==========================================
-- GIAO DIỆN DYNAMIC ISLAND
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GrimmzHubV2"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- 1. Thanh Dynamic Island (Thu nhỏ)
local IslandFrame = Instance.new("TextButton")
IslandFrame.Size = UDim2.new(0, 120, 0, 35)
IslandFrame.Position = UDim2.new(0.5, -60, 0, 10) -- Giữa màn hình trên cùng
IslandFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
IslandFrame.Text = "👑 Grimmz Hub"
IslandFrame.TextColor3 = Color3.fromRGB(255, 255, 255)
IslandFrame.Font = Enum.Font.GothamBold
IslandFrame.TextSize = 14
IslandFrame.Visible = true
IslandFrame.Parent = ScreenGui

local IslandCorner = Instance.new("UICorner")
IslandCorner.CornerRadius = UDim.new(1, 0) -- Bo tròn hoàn toàn
IslandCorner.Parent = IslandFrame

-- 2. Bảng Menu (Mở rộng)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 280, 0, 380)
MainFrame.Position = UDim2.new(0.5, -140, 0, 10)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false -- Ẩn lúc đầu
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 15)
MainCorner.Parent = MainFrame

-- Nút thu nhỏ (Mũi tên)
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 30, 0, 30)
MinimizeBtn.Position = UDim2.new(1, -35, 0, 5)
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Text = "⬆"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 20
MinimizeBtn.Parent = MainFrame

-- Hiệu ứng Tween
local openTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0, 280, 0, 380), BackgroundTransparency = 0})
local closeTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(0, 120, 0, 35), BackgroundTransparency = 1})

IslandFrame.MouseButton1Click:Connect(function()
    IslandFrame.Visible = false
    MainFrame.Size = UDim2.new(0, 120, 0, 35)
    MainFrame.BackgroundTransparency = 1
    MainFrame.Visible = true
    openTween:Play()
end)

MinimizeBtn.MouseButton1Click:Connect(function()
    closeTween:Play()
    task.wait(0.3)
    MainFrame.Visible = false
    IslandFrame.Visible = true
end)

-- Tiêu đề
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "GRIMMZ HUB"
Title.TextColor3 = Color3.fromRGB(180, 0, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.Parent = MainFrame

-- Hàm tạo nút Toggle
local YOffset = 50
local function AddToggle(name, stateKey)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.9, 0, 0, 35)
    Btn.Position = UDim2.new(0.05, 0, 0, YOffset)
    Btn.BackgroundColor3 = Settings[stateKey] and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(60, 0, 0)
    Btn.Text = name .. ": " .. (Settings[stateKey] and "[ ON ]" or "[ OFF ]")
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 14
    Btn.Parent = MainFrame
    
    Btn.MouseButton1Click:Connect(function()
        Settings[stateKey] = not Settings[stateKey]
        Btn.BackgroundColor3 = Settings[stateKey] and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(60, 0, 0)
        Btn.Text = name .. ": " .. (Settings[stateKey] and "[ ON ]" or "[ OFF ]")
        SaveSettings()
    end)
    YOffset = YOffset + 45
end

AddToggle("Passive Aura", "AuraEnabled")
AddToggle("Fast Attack (No CD)", "FastAttack")
AddToggle("NoClip (F8)", "NoClip")

-- WalkSpeed Input
local SpeedBox = Instance.new("TextBox")
SpeedBox.Size = UDim2.new(0.9, 0, 0, 35)
SpeedBox.Position = UDim2.new(0.05, 0, 0, YOffset)
SpeedBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
SpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedBox.PlaceholderText = "Nhập WalkSpeed (Mặc định: 16)"
SpeedBox.Text = tostring(Settings.WalkSpeed)
SpeedBox.Font = Enum.Font.Gotham
SpeedBox.TextSize = 14
SpeedBox.Parent = MainFrame

SpeedBox.FocusLost:Connect(function()
    local speed = tonumber(SpeedBox.Text)
    if speed then
        Settings.WalkSpeed = speed
        SaveSettings()
    end
end)

-- ==========================================
-- LOGIC CHÍNH
-- ==========================================

-- 1. NoClip & Speed Fix
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F8 then -- Đã đổi sang F8
        Settings.NoClip = not Settings.NoClip
        SaveSettings()
    end
end)

RunService.Heartbeat:Connect(function()
    -- Fix Speed (Game Blox Fruits hay reset speed, nên phải ép liên tục)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        if LocalPlayer.Character.Humanoid.WalkSpeed ~= Settings.WalkSpeed and Settings.WalkSpeed ~= 16 then
            LocalPlayer.Character.Humanoid.WalkSpeed = Settings.WalkSpeed
        end
    end

    -- NoClip
    if Settings.NoClip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

-- 2. PASSIVE AURA (Không xoay mặt, tự động trừ máu)
-- Cơ chế: Quét mục tiêu -> Spam Tool:Activate() liên tục -> Hitbox của game tự động ăn dame.
-- Mày đứng yên, không cần xoay mặt, không cần click.
task.spawn(function()
    while task.wait(Settings.FastAttack and 0.01 or 0.1) do 
        if not Settings.AuraEnabled or not LocalPlayer.Character then continue end
        
        local MyRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local EquippedTool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
        
        if not MyRoot or not EquippedTool then continue end
        
        -- Quét mục tiêu
        local TargetFound = false
        for _, Target in pairs(workspace:GetDescendants()) do
            if Target:IsA("Model") and Target ~= LocalPlayer.Character then
                local TargetRoot = Target:FindFirstChild("HumanoidRootPart")
                local TargetHumanoid = Target:FindFirstChild("Humanoid")
                
                if TargetRoot and TargetHumanoid and TargetHumanoid.Health > 0 then
                    local Distance = (TargetRoot.Position - MyRoot.Position).Magnitude
                    if Distance <= Settings.AuraRadius then
                        TargetFound = true
                        break
                    end
                end
            end
        end
        
        -- Nếu có mục tiêu, spam M1 liên tục (Đéo xoay mặt, đéo hiện animation)
        if TargetFound then
            -- Trick ẩn animation: Tắt/Bật Tool liên tục
            EquippedTool.Enabled = false
            EquippedTool:Activate() 
            EquippedTool.Enabled = true
        end
    end
end)

print("Grimmz Hub V2 Loaded! Dynamic Island Active.")
