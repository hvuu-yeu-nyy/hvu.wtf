-- ===================================================
-- VŨ MODZ - WALLHOP PRO
-- ✅ Giao diện đẹp tương lai
-- ✅ Đủ chức năng: Thu nhỏ + ẨN/HIỆN hoàn toàn
-- ✅ Tối ưu an toàn, giảm nguy cơ bị khóa
-- ===================================================

-- Dịch vụ hệ thống
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- =====================
-- KHAI BÁO CÀI ĐẶT
-- =====================
local Settings = {
    WallhopEnabled = false,
    AutoFlick = true,
    FlickAngle = 180,
    Velocity = 56,
    Cooldown = 0.05,
    LadderFlick = true,
    
    RayDistance = 2.3,
    MinSpeed = 0.5,
    SafeMode = true,
    LastJump = 0
}

-- Biến điều khiển
local Character, Humanoid, RootPart
local CanWallhop = true
local IsOnLadder = false

-- =====================
-- TẠO GIAO DIỆN VŨ MODZ
-- =====================
local UI = Instance.new("ScreenGui")
UI.Name = "VuModzUI"
UI.Parent = LocalPlayer:WaitForChild("PlayerGui")
UI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
UI.DisplayOrder = 999

-- Nút ẨN/HIỆN (khi menu bị ẩn hoàn toàn, nút này sẽ hiện ra)
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = UI
ToggleButton.BackgroundColor3 = Color3.fromRGB(90, 60, 255)
ToggleButton.Position = UDim2.new(0.02, 0, 0.15, 0)
ToggleButton.Size = UDim2.new(0, 40, 0, 40)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.Text = "V"
ToggleButton.TextColor3 = Color3.new(1,1,1)
ToggleButton.TextSize = 18
ToggleButton.Visible = false -- Mặc định ẩn
Instance.new("UICorner", ToggleButton).CornerRadius = UDim.new(0, 10)

-- Nền chính
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = UI
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 25)
MainFrame.BackgroundTransparency = 0.05
MainFrame.Position = UDim2.new(0.02, 0, 0.15, 0)
MainFrame.Size = UDim2.new(0, 320, 0, 420)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local UIGradient = Instance.new("UIGradient", MainFrame)
UIGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 35, 55)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 14, 28))
}
UIGradient.Rotation = 60

-- Thanh tiêu đề
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Parent = MainFrame
TitleBar.BackgroundColor3 = Color3.fromRGB(90, 60, 255)
TitleBar.Size = UDim2.new(1, 0, 0, 42)
TitleBar.BorderSizePixel = 0
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 14)

-- Sửa góc dưới thanh tiêu đề
local TitleMask = Instance.new("Frame", TitleBar)
TitleMask.BackgroundTransparency = 1
TitleMask.Size = UDim2.new(1,0,1,-9)
TitleMask.Position = UDim2.new(0,0,0,0)
Instance.new("UICorner", TitleMask).CornerRadius = UDim.new(0, 14)

local TitleText = Instance.new("TextLabel")
TitleText.Name = "TitleText"
TitleText.Parent = TitleBar
TitleText.BackgroundTransparency = 1
TitleText.Position = UDim2.new(0, 18, 0, 0)
TitleText.Size = UDim2.new(1, -80, 1, 0)
TitleText.Font = Enum.Font.GothamBold
TitleText.Text = "VŨ MODZ"
TitleText.TextColor3 = Color3.new(1,1,1)
TitleText.TextSize = 17
TitleText.TextXAlignment = Enum.TextXAlignment.Left

-- === NÚT ĐIỀU KHIỂN: THU NHỎ & ẨN ===
-- Nút Thu nhỏ
local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinBtn"
MinBtn.Parent = TitleBar
MinBtn.BackgroundTransparency = 1
MinBtn.Position = UDim2.new(1, -65, 0, 6)
MinBtn.Size = UDim2.new(0, 25, 0, 25)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Text = "−"
MinBtn.TextColor3 = Color3.new(1,1,1)
MinBtn.TextSize = 22

-- Nút ẨN hoàn toàn
local HideBtn = Instance.new("TextButton")
HideBtn.Name = "HideBtn"
HideBtn.Parent = TitleBar
HideBtn.BackgroundTransparency = 1
HideBtn.Position = UDim2.new(1, -38, 0, 6)
HideBtn.Size = UDim2.new(0, 25, 0, 25)
HideBtn.Font = Enum.Font.GothamBold
HideBtn.Text = "×"
HideBtn.TextColor3 = Color3.new(1,1,1)
HideBtn.TextSize = 20

-- Khối nội dung chính
local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Parent = MainFrame
Content.BackgroundTransparency = 1
Content.Position = UDim2.new(0, 0, 0, 45)
Content.Size = UDim2.new(1, 0, 1, -45)
Content.CanvasSize = UDim2.new(0, 0, 0, 360)
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = Color3.fromRGB(90, 60, 255)
Content.BorderSizePixel = 0

local UIListLayout = Instance.new("UIListLayout", Content)
UIListLayout.Padding = UDim.new(0, 12)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- =====================
-- HÀM TẠO CÔNG TẮC & THANH TRƯỢT
-- =====================
local function CreateToggle(name, order, callback)
    local Container = Instance.new("Frame", Content)
    Container.Name = name.."Container"
    Container.BackgroundColor3 = Color3.fromRGB(25, 28, 42)
    Container.Size = UDim2.new(0.92, 0, 0, 52)
    Container.LayoutOrder = order
    Instance.new("UICorner", Container).CornerRadius = UDim.new(0, 8)

    local Text = Instance.new("TextLabel", Container)
    Text.BackgroundTransparency = 1
    Text.Position = UDim2.new(0, 14, 0, 0)
    Text.Size = UDim2.new(0.7, 0, 1, 0)
    Text.Font = Enum.Font.GothamSemibold
    Text.Text = name
    Text.TextColor3 = Color3.new(0.92,0.92,0.92)
    Text.TextSize = 14
    Text.TextXAlignment = Enum.TextXAlignment.Left

    local ToggleBG = Instance.new("Frame", Container)
    ToggleBG.BackgroundColor3 = Color3.fromRGB(50, 53, 70)
    ToggleBG.Position = UDim2.new(1, -48, 0.5, -11)
    ToggleBG.Size = UDim2.new(0, 36, 0, 22)
    Instance.new("UICorner", ToggleBG).CornerRadius = UDim.new(1,0)

    local ToggleCircle = Instance.new("Frame", ToggleBG)
    ToggleCircle.BackgroundColor3 = Color3.new(1,1,1)
    ToggleCircle.Position = UDim2.new(0, 2, 0, 2)
    ToggleCircle.Size = UDim2.new(0, 17, 0, 17)
    Instance.new("UICorner", ToggleCircle).CornerRadius = UDim.new(1,0)

    local TweenOn = TweenService:Create(ToggleBG, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(90, 60, 255)})
    local TweenOff = TweenService:Create(ToggleBG, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(50, 53, 70)})
    local TweenMoveOn = TweenService:Create(ToggleCircle, TweenInfo.new(0.2), {Position = UDim2.new(0, 17, 0, 2)})
    local TweenMoveOff = TweenService:Create(ToggleCircle, TweenInfo.new(0.2), {Position = UDim2.new(0, 2, 0, 2)})

    local Button = Instance.new("TextButton", Container)
    Button.BackgroundTransparency = 1
    Button.Size = UDim2.new(1,0,1,0)
    Button.Text = ""

    local state = false
    Button.MouseButton1Click:Connect(function()
        state = not state
        if state then TweenOn:Play() TweenMoveOn:Play() else TweenOff:Play() TweenMoveOff:Play() end
        callback(state)
    end)
end

local function CreateSlider(name, minVal, maxVal, defaultVal, order, callback)
    local Container = Instance.new("Frame", Content)
    Container.Name = name.."Slider"
    Container.BackgroundColor3 = Color3.fromRGB(25, 28, 42)
    Container.Size = UDim2.new(0.92, 0, 0, 68)
    Container.LayoutOrder = order
    Instance.new("UICorner", Container).CornerRadius = UDim.new(0, 8)

    local Text = Instance.new("TextLabel", Container)
    Text.BackgroundTransparency = 1
    Text.Position = UDim2.new(0, 14, 0, 6)
    Text.Size = UDim2.new(1, -20, 0, 20)
    Text.Font = Enum.Font.GothamSemibold
    Text.Text = name.." : "..defaultVal
    Text.TextColor3 = Color3.new(0.92,0.92,0.92)
    Text.TextSize = 13
    Text.TextXAlignment = Enum.TextXAlignment.Left

    local SliderBG = Instance.new("Frame", Container)
    SliderBG.BackgroundColor3 = Color3.fromRGB(40, 43, 58)
    SliderBG.Position = UDim2.new(0, 14, 0, 38)
    SliderBG.Size = UDim2.new(1, -28, 0, 7)
    Instance.new("UICorner", SliderBG).CornerRadius = UDim.new(1,0)

    local Fill = Instance.new("Frame", SliderBG)
    Fill.BackgroundColor3 = Color3.fromRGB(90, 60, 255)
    Fill.Size = UDim2.new((defaultVal - minVal)/(maxVal - minVal), 0, 1, 0)
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1,0)

    local Button = Instance.new("TextButton", SliderBG)
    Button.BackgroundTransparency = 1
    Button.Size = UDim2.new(1,0,1,0)
    Button.Text = ""

    local function Update(input)
        local pos = math.clamp((input.Position.X - SliderBG.AbsolutePosition.X)/SliderBG.AbsoluteSize.X, 0, 1)
        local val = math.floor(minVal + (maxVal - minVal)*pos + 0.5)
        Fill.Size = UDim2.new(pos,0,1,0)
        Text.Text = name.." : "..val
        callback(val)
    end

    Button.MouseButton1Down:Connect(function() Update(UIS:GetMouseLocation()) end)
    UIS.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            Update(input.Position)
        end
    end)
end

-- =====================
-- TẠO CÁC CHỨC NĂNG
-- =====================
CreateToggle("WALLHOP", 1, function(s) Settings.WallhopEnabled = s end)
CreateToggle("AUTO FLICK", 2, function(s) Settings.AutoFlick = s end)
CreateSlider("FLICK ANGLE", 90, 270, 180, 3, function(v) Settings.FlickAngle = v end)
CreateSlider("VELOCITY", 20, 120, 56, 4, function(v) Settings.Velocity = v end)
CreateSlider("COOLDOWN", 0.01, 0.5, 0.05, 5, function(v) Settings.Cooldown = v end)
CreateToggle("LADDER FLICK", 6, function(s) Settings.LadderFlick = s end)

-- =====================
-- XỬ LÝ THU NHỎ & ẨN
-- =====================
local IsMinimized = false
MinBtn.MouseButton1Click:Connect(function()
    IsMinimized = not IsMinimized
    if IsMinimized then
        Content.Visible = false
        MainFrame.Size = UDim2.new(0,320,0,42)
        MinBtn.Text = "+"
    else
        Content.Visible = true
        MainFrame.Size = UDim2.new(0,320,0,420)
        MinBtn.Text = "−"
    end
end)

local IsHidden = false
HideBtn.MouseButton1Click:Connect(function()
    IsHidden = true
    MainFrame.Visible = false
    ToggleButton.Visible = true -- Hiện nút nhỏ
end)

-- Nhấn nút nhỏ để hiện lại
ToggleButton.MouseButton1Click:Connect(function()
    IsHidden = false
    MainFrame.Visible = true
    ToggleButton.Visible = false
end)

-- Kéo thả menu
local Dragging, DragStart, StartPos
TitleBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = true DragStart = i.Position StartPos = MainFrame.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement and Dragging then
        local d = i.Position - DragStart
        MainFrame.Position = UDim2.new(StartPos.X.Scale, StartPos.X.Offset + d.X, StartPos.Y.Scale, StartPos.Y.Offset + d.Y)
        ToggleButton.Position = MainFrame.Position -- Cùng vị trí khi ẩn
    end
end)
TitleBar.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then Dragging = false end
end)

-- =====================
-- LOGIC WALLHOP
-- =====================
local function SetupCharacter(c)
    Character = c
    Humanoid = c:WaitForChild("Humanoid")
    RootPart = c:WaitForChild("HumanoidRootPart")
    CanWallhop = true
end

local function IsWallDetected()
    if not RootPart or Humanoid.FloorMaterial ~= Enum.Material.Air then return false end
    local dir = Humanoid.MoveDirection
    if dir.Magnitude < Settings.MinSpeed then return false end
    local ray = Ray.new(RootPart.Position, dir * Settings.RayDistance)
    return Workspace:FindPartOnRayWithIgnoreList(ray, {Character, Camera}) ~= nil
end

local function CheckLadder()
    IsOnLadder = Humanoid and Humanoid:GetState() == Enum.HumanoidStateType.Climbing
    return IsOnLadder
end

RunService.RenderStepped:Connect(function()
    if not Settings.WallhopEnabled or not Character or not Humanoid or not RootPart then return end
    if not CanWallhop or tick() - Settings.LastJump < Settings.Cooldown then return end
    if Humanoid.FloorMaterial ~= Enum.Material.Air then return end

    if Settings.LadderFlick and CheckLadder() then
        if Humanoid.Jump then
            RootPart.Velocity = Camera.CFrame.LookVector * (Settings.Velocity/1.8) + Vector3.new(0,12,0)
            Settings.LastJump = tick()
        end
        return
    end

    if IsWallDetected() and Humanoid.Jump then
        CanWallhop = false
        local dir = Humanoid.MoveDirection
        if Settings.AutoFlick then
            local a = math.rad(Settings.FlickAngle)
            dir = Vector3.new(dir.X*math.cos(a)-dir.Z*math.sin(a), 0, dir.X*math.sin(a)+dir.Z*math.cos(a)).Unit
        end
        RootPart.Velocity = dir * Settings.Velocity + Vector3.new(0,10,0)
        task.delay(0.12, function() CanWallhop = true end)
        Settings.LastJump = tick()
    end
end)

LocalPlayer.CharacterAdded:Connect(SetupCharacter)
if LocalPlayer.Character then SetupCharacter(LocalPlayer.Character) end

print("✅ VŨ MODZ | Đã tải thành công!")
