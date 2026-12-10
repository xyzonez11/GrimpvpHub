-- ==========================================
-- GRIMMZ HUB - BLOX FRUITS (TRUE AURA)
-- Tự động lưu Settings (Auto-save)
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- File lưu settings
local SettingsFile = "GrimmzHub_BloxFruits.json"

-- Settings mặc định
local Settings = {
    AuraEnabled = true,
    FastAttack = true,
    NoClip = false,
    WalkSpeed = 16,
    AuraRadius = 35
}

-- Load Settings cũ (nếu có)
if isfile and isfile(SettingsFile) then
    local success, data = pcall(function() return HttpService:JSONDecode(readfile(SettingsFile)) end)
    if success and data then
        for k, v in pairs(data) do Settings[k] = v end
    end
end

-- Hàm Lưu Settings
local function SaveSettings()
    if writefile then
        pcall(function()
            writefile(SettingsFile, HttpService:JSONEncode(Settings))
        end)
    end
end

-- ==========================================
-- XÂY DỰNG GIAO DIỆN (UI)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GrimmzHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 400)
MainFrame.Position = UDim2.new(0, 50, 0, 100)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
Title.Text = "GRIMMZ HUB | BLOX FRUITS"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = MainFrame
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

local YOffset = 50
local function AddToggle(name, stateKey, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.9, 0, 0, 35)
    Btn.Position = UDim2.new(0.05, 0, 0, YOffset)
    Btn.BackgroundColor3 = Settings[stateKey] and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(80, 0, 0)
    Btn.Text = name .. ": " .. (Settings[stateKey] and "[ ON ]" or "[ OFF ]")
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 14
    Btn.Parent = MainFrame
    
    Btn.MouseButton1Click:Connect(function()
        Settings[stateKey] = not Settings[stateKey]
        Btn.BackgroundColor3 = Settings[stateKey] and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(80, 0, 0)
        Btn.Text = name .. ": " .. (Settings[stateKey] and "[ ON ]" or "[ OFF ]")
        SaveSettings()
        if callback then callback(Settings[stateKey]) end
    end)
    YOffset = YOffset + 45
end

AddToggle("Attack Aura", "AuraEnabled")
AddToggle("Fast Attack (No CD)", "FastAttack")
AddToggle("NoClip (F9)", "NoClip")

-- Slider Speed
local SliderLabel = Instance.new("TextLabel")
SliderLabel.Size = UDim2.new(0.9, 0, 0, 20)
SliderLabel.Position = UDim2.new(0.05, 0, 0, YOffset)
SliderLabel.BackgroundTransparency = 1
SliderLabel.Text = "WalkSpeed: " .. Settings.WalkSpeed
SliderLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
SliderLabel.Font = Enum.Font.Gotham
SliderLabel.TextSize = 14
SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
SliderLabel.Parent = MainFrame
YOffset = YOffset + 20

local SliderBtn = Instance.new("TextButton")
SliderBtn.Size = UDim2.new(0.9, 0, 0, 10)
SliderBtn.Position = UDim2.new(0.05, 0, 0, YOffset)
SliderBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
SliderBtn.Text = ""
SliderBtn.Parent = MainFrame

local SliderFill = Instance.new("Frame")
SliderFill.Size = UDim2.new((Settings.WalkSpeed - 16) / (150 - 16), 0, 1, 0) -- Từ 16 đến 150
SliderFill.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
SliderFill.BorderSizePixel = 0
SliderFill.Parent = SliderBtn

SliderBtn.MouseButton1Down:Connect(function()
    local isDragging = true
    local connection
    connection = UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and isDragging then
            local mouseX = input.Position.X
            local relativeX = math.clamp(mouseX - SliderBtn.AbsolutePosition.X, 0, SliderBtn.AbsoluteSize.X)
            local percent = relativeX / SliderBtn.AbsoluteSize.X
            local newSpeed = math.floor(16 + percent * (150 - 16))
            
            SliderFill.Size = UDim2.new(percent, 0, 1, 0)
            SliderLabel.Text = "WalkSpeed: " .. newSpeed
            Settings.WalkSpeed = newSpeed
            
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid.WalkSpeed = newSpeed
            end
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
            if connection then connection:Disconnect() end
            SaveSettings()
        end
    end)
end)

-- Áp dụng Speed cũ nếu có
if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
    LocalPlayer.Character.Humanoid.WalkSpeed = Settings.WalkSpeed
end
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    char:WaitForChild("Humanoid").WalkSpeed = Settings.WalkSpeed
end)

-- ==========================================
-- XỬ LÝ LOGIC (AURA NGẦM & NO CLIP)
-- ==========================================

-- 1. NoClip F9
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F9 then
        Settings.NoClip = not Settings.NoClip
        SaveSettings()
    end
end)

RunService.Stepped:Connect(function()
    if Settings.NoClip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

-- 2. ATTACK AURA & FAST ATTACK (BYPASS CD & ANIMATION)
-- Vòng lặp này chạy liên tục, nếu Aura bật, nó sẽ tìm địch và tự động gây sát thương.
-- Nó KHÔNG dùng click chuột, nên mày vẫn có thể click bắn súng bình thường.
task.spawn(function()
    while task.wait(Settings.FastAttack and 0.05 or 0.2) do 
        if not Settings.AuraEnabled or not LocalPlayer.Character then continue end
        
        local MyRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
        local EquippedTool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
        
        if not MyRoot or not Humanoid or Humanoid.Health <= 0 or not EquippedTool then continue end
        
        -- Quét mục tiêu
        local ClosestTarget = nil
        local ShortestDistance = Settings.AuraRadius
        
        -- Quét NPC và Player
        for _, Target in pairs(workspace:GetDescendants()) do
            if Target:IsA("Model") and Target ~= LocalPlayer.Character then
                local TargetRoot = Target:FindFirstChild("HumanoidRootPart")
                local TargetHumanoid = Target:FindFirstChild("Humanoid")
                
                if TargetRoot and TargetHumanoid and TargetHumanoid.Health > 0 then
                    local Distance = (TargetRoot.Position - MyRoot.Position).Magnitude
                    if Distance <= ShortestDistance then
                        ShortestDistance = Distance
                        ClosestTarget = Target
                    end
                end
            end
        end
        
        -- Nếu tìm thấy địch, kích hoạt sát thương ngầm
        if ClosestTarget then
            -- Xoay mặt về phía mục tiêu (để hitbox nó ăn)
            MyRoot.CFrame = CFrame.lookAt(MyRoot.Position, ClosestTarget.HumanoidRootPart.Position)
            
            -- MẸO BYPASS ANIMATION & COOLDOWN CỦA BLOX FRUITS:
            -- Tắt Tool đi rồi bật lại liên tục (Tool:Activate()) sẽ khiến server nhận sát thương liên tục
            -- mà Client không kịp load animation.
            EquippedTool.Enabled = false
            EquippedTool:Activate() 
            EquippedTool.Enabled = true
        end
    end
end)

print("Grimmz Hub Loaded! True Aura Active.")
