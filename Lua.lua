local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")

local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local THEME = {
    Background = Color3.fromRGB(19, 19, 20),
    Sidebar = Color3.fromRGB(25, 25, 26),
    Card = Color3.fromRGB(30, 31, 32),
    TextMain = Color3.fromRGB(227, 227, 227),
    TextSub = Color3.fromRGB(140, 140, 140),
    Accent = Color3.fromRGB(138, 180, 248),
    Red = Color3.fromRGB(255, 85, 85),
    BlurSize = 24
}

local Settings = {
    UnlockFOV = false,
    FOVValue = 90,
    MenuBlur = true,
    
    TargetEnabled = false,
    TargetName = "",

    Esp = false,
    Chams = false,
    Nametags = false,
    Chinahat = false,
    Trails = false,
    NightMode = false,
    JumpCircles = false,
    Point = false,

    ClickTeleport = false,
    Spider = false,

    Speed = false,
    SpeedValue = 16,

    JumpPower = false,
    JumpPowerValue = 50,

    BunnyHop = false,

    MenuMusicID = ""
}

local State = {
    MenuOpen = false,
    IsLoading = true,
    OriginalLighting = {
        Time = Lighting.ClockTime,
        Ambient = Lighting.OutdoorAmbient,
        Brightness = Lighting.Brightness
    }
}

local MenuSound = Instance.new("Sound", workspace)
MenuSound.Name = "MenuSound"
MenuSound.Volume = 1
MenuSound.Looped = true

RunService.Heartbeat:Connect(function()
    if Settings.TargetEnabled and Settings.TargetName ~= "" then
        local targetName = Settings.TargetName:lower()
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Name:lower():sub(1, #targetName) == targetName then
                if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = plr.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                end
                break
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if Settings.Spider and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local Root = LocalPlayer.Character.HumanoidRootPart
        local Hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        
        local raycastParams = RaycastParams.new()
        raycastParams.FilterDescendantsInstances = {LocalPlayer.Character}
        raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
        
        local ray = workspace:Raycast(Root.Position, Root.CFrame.LookVector * 3, raycastParams)
        
        if ray and Hum then
            Root.Velocity = Vector3.new(Root.Velocity.X, 30, Root.Velocity.Z)
        end
    end
end)

local DefaultSpeed = 16
local DefaultJump = 50

RunService.RenderStepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    if not hum then return end

    if Settings.BunnyHop then
        hum.WalkSpeed = 20
        if hum.FloorMaterial ~= Enum.Material.Air then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    elseif Settings.Speed then
        hum.WalkSpeed = tonumber(Settings.SpeedValue) or DefaultSpeed
    else
        hum.WalkSpeed = DefaultSpeed
    end

    if Settings.JumpPower then
        hum.JumpPower = tonumber(Settings.JumpPowerValue) or DefaultJump
    else
        hum.JumpPower = DefaultJump
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if Settings.ClickTeleport and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        local pos = UserInputService:GetMouseLocation()
        local ray = Camera:ViewportPointToRay(pos.X, pos.Y)
        local raycastResult = workspace:Raycast(ray.Origin, ray.Direction * 1000)
        
        if raycastResult and LocalPlayer.Character then
            LocalPlayer.Character:MoveTo(raycastResult.Position)
        end
    end
end)

if CoreGui:FindFirstChild("DeltaUI") then CoreGui.DeltaUI:Destroy() end
if CoreGui:FindFirstChild("DeltaVisuals") then CoreGui.DeltaVisuals:Destroy() end

local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "DeltaUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local VisualsFolder = Instance.new("Folder", CoreGui)
VisualsFolder.Name = "DeltaVisuals"

local MenuBlur = Instance.new("BlurEffect", Lighting)
MenuBlur.Name = "DeltaBlur"
MenuBlur.Size = 0

local function AddCorner(instance, radius)
    local corner = Instance.new("UICorner", instance)
    corner.CornerRadius = UDim.new(0, radius)
    return corner
end

local function AddStroke(instance, color, thickness)
    local stroke = Instance.new("UIStroke", instance)
    stroke.Color = color or THEME.Accent
    stroke.Thickness = thickness or 1
    stroke.Transparency = 0.8
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    return stroke
end

local function AddGeminiGradient(instance)
    local gradient = Instance.new("UIGradient", instance)
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(78, 164, 246)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(206, 126, 227))
    })
    return gradient
end

local function UpdateNightMode(bool)
    if bool then
        State.OriginalLighting.Time = Lighting.ClockTime
        Lighting.ClockTime = 0 
        Lighting.Brightness = 2
        Lighting.OutdoorAmbient = Color3.fromRGB(50, 40, 70) 
        Lighting.GlobalShadows = true
        if not Lighting:FindFirstChild("DeltaBloom") then
            local bloom = Instance.new("BloomEffect", Lighting)
            bloom.Name = "DeltaBloom"
            bloom.Intensity = 0.6
            bloom.Size = 30
            bloom.Threshold = 0.8
        end
        if not Lighting:FindFirstChild("DeltaCC") then
            local cc = Instance.new("ColorCorrectionEffect", Lighting)
            cc.Name = "DeltaCC"
            cc.Saturation = 0.1
            cc.Contrast = 0.1
        end
    else
        Lighting.ClockTime = State.OriginalLighting.Time or 14
        Lighting.OutdoorAmbient = State.OriginalLighting.Ambient or Color3.fromRGB(127, 127, 127)
        Lighting.Brightness = State.OriginalLighting.Brightness or 2
        if Lighting:FindFirstChild("DeltaBloom") then Lighting.DeltaBloom:Destroy() end
        if Lighting:FindFirstChild("DeltaCC") then Lighting.DeltaCC:Destroy() end
    end
end

local function SpawnJumpCircle(position)
    if not Settings.JumpCircles then return end
    local Part = Instance.new("Part", VisualsFolder)
    Part.Name = "JumpRing"
    Part.Anchored = true
    Part.CanCollide = false
    Part.Transparency = 1
    Part.Size = Vector3.new(2, 0.1, 2)
    Part.Position = position - Vector3.new(0, 2.7, 0)
    Part.Orientation = Vector3.new(0, 0, 0)
    local SGui = Instance.new("SurfaceGui", Part)
    SGui.Face = Enum.NormalId.Top
    SGui.AlwaysOnTop = true
    SGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
    SGui.CanvasSize = Vector2.new(500, 500)
    local Frame = Instance.new("Frame", SGui)
    Frame.Size = UDim2.fromScale(1, 1)
    Frame.BackgroundTransparency = 1
    local Corner = Instance.new("UICorner", Frame)
    Corner.CornerRadius = UDim.new(1, 0)
    local Stroke = Instance.new("UIStroke", Frame)
    Stroke.Thickness = 45 
    Stroke.Transparency = 0
    Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    Stroke.Color = Color3.new(1,1,1)
    local grad = Instance.new("UIGradient", Stroke)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(78, 164, 246)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(206, 126, 227))
    })
    TweenService:Create(Part, TweenInfo.new(1.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = Vector3.new(14, 0.1, 14)}):Play()
    TweenService:Create(Stroke, TweenInfo.new(1.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Transparency = 1, Thickness = 0}):Play()
    Debris:AddItem(Part, 1.3)
end

LocalPlayer.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid")
    hum.StateChanged:Connect(function(old, new)
        if new == Enum.HumanoidStateType.Jumping and Settings.JumpCircles then
            SpawnJumpCircle(char.HumanoidRootPart.Position)
        end
    end)
end)

if LocalPlayer.Character then
    local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
    if hum then
        hum.StateChanged:Connect(function(old, new)
            if new == Enum.HumanoidStateType.Jumping and Settings.JumpCircles then
                SpawnJumpCircle(LocalPlayer.Character.HumanoidRootPart.Position)
            end
        end)
    end
end

local function ClearVisuals(char)
    if not char then return end
    if char:FindFirstChild("DeltaHighlight") then char.DeltaHighlight:Destroy() end
    if char:FindFirstChild("DeltaHat") then char.DeltaHat:Destroy() end
    if char:FindFirstChild("DeltaTrail") then char.DeltaTrail:Destroy() end
    local head = char:FindFirstChild("Head")
    if head and head:FindFirstChild("DeltaNametag") then head.DeltaNametag:Destroy() end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root then
        if root:FindFirstChild("DeltaESP") then root.DeltaESP:Destroy() end
        if root:FindFirstChild("DeltaTrailAtt1") then root.DeltaTrailAtt1:Destroy() end
        if root:FindFirstChild("DeltaTrailAtt2") then root.DeltaTrailAtt2:Destroy() end
    end
end

local function UpdatePlayerVisuals(player)
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")
    if not (head and root and hum) then return end
    ClearVisuals(char)
    local isMe = (player == LocalPlayer)
    if not isMe then 
        if Settings.Chams then
            local hl = Instance.new("Highlight", char)
            hl.Name = "DeltaHighlight"
            hl.FillColor = THEME.Accent
            hl.OutlineColor = Color3.new(1,1,1)
            hl.FillTransparency = 0.5
            hl.OutlineTransparency = 0
        end
        if Settings.Nametags then
            local bg = Instance.new("BillboardGui", head)
            bg.Name = "DeltaNametag"
            bg.Size = UDim2.new(0, 100, 0, 50)
            bg.StudsOffset = Vector3.new(0, 3, 0)
            bg.AlwaysOnTop = true
            local txt = Instance.new("TextLabel", bg)
            txt.Size = UDim2.new(1, 0, 1, 0)
            txt.BackgroundTransparency = 1
            txt.Text = player.Name .. "\n[" .. math.floor(hum.Health) .. " HP]"
            txt.TextColor3 = THEME.Accent
            txt.Font = Enum.Font.GothamBold
            txt.TextSize = 14
        end
        if Settings.Esp then
            local bg = Instance.new("BillboardGui", root)
            bg.Name = "DeltaESP"
            bg.Size = UDim2.new(4, 0, 5.5, 0)
            bg.AlwaysOnTop = true
            local frame = Instance.new("Frame", bg)
            frame.Size = UDim2.new(1, 0, 1, 0)
            frame.BackgroundTransparency = 1
            local stroke = Instance.new("UIStroke", frame)
            stroke.Color = THEME.Accent
            stroke.Thickness = 1.5
        end
    end
    if isMe then 
        if Settings.Chinahat then
            local hat = Instance.new("Part", char)
            hat.Name = "DeltaHat"
            hat.Size = Vector3.new(1, 1, 1)
            hat.CanCollide = false
            hat.Massless = true
            hat.Color = Color3.fromRGB(138, 180, 248)
            hat.Material = Enum.Material.SmoothPlastic
            hat.Transparency = 0.4 
            local mesh = Instance.new("SpecialMesh", hat)
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = "rbxassetid://1033714"
            mesh.Scale = Vector3.new(3.5, 1.8, 3.5) 
            local weld = Instance.new("Weld", hat)
            weld.Part0 = head
            weld.Part1 = hat
            weld.C0 = CFrame.new(0, 1.1, 0)
        end
        if Settings.Trails then
            local att1 = Instance.new("Attachment", root)
            local att2 = Instance.new("Attachment", root)
            att1.Name = "DeltaTrailAtt1"
            att1.Position = Vector3.new(0, -1, 0)
            att2.Name = "DeltaTrailAtt2"
            att2.Position = Vector3.new(0, 1, 0)
            local trail = Instance.new("Trail", char)
            trail.Name = "DeltaTrail"
            trail.Attachment0 = att1
            trail.Attachment1 = att2
            trail.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.Accent),
                ColorSequenceKeypoint.new(1, Color3.new(0,0,0))
            })
            trail.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.5),
                NumberSequenceKeypoint.new(1, 1)
            })
            trail.Lifetime = 0.6
        end
    end
end

local function RefreshAllVisuals()
    for _, plr in pairs(Players:GetPlayers()) do UpdatePlayerVisuals(plr) end
    UpdateNightMode(Settings.NightMode)
end

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function() wait(1) UpdatePlayerVisuals(plr) end)
end)
for _, plr in pairs(Players:GetPlayers()) do
    plr.CharacterAdded:Connect(function() wait(1) UpdatePlayerVisuals(plr) end)
end

local function RunLoadingScreen()
    local LoadFrame = Instance.new("Frame", ScreenGui)
    LoadFrame.Size = UDim2.new(0, 400, 0, 220)
    LoadFrame.Position = UDim2.new(0.5, 0, 0.4, 0)
    LoadFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    LoadFrame.BackgroundColor3 = THEME.Background
    LoadFrame.BorderSizePixel = 0
    AddCorner(LoadFrame, 20)
    AddStroke(LoadFrame, THEME.Accent, 1)
    local Icon = Instance.new("ImageLabel", LoadFrame)
    Icon.Size = UDim2.new(0, 60, 0, 60)
    Icon.Position = UDim2.new(0.5, 0, 0, 20)
    Icon.AnchorPoint = Vector2.new(0.5, 0)
    Icon.BackgroundTransparency = 1
    Icon.Image = "rbxthumb://type=Asset&id=16021024651&w=420&h=420"
    Icon.ScaleType = Enum.ScaleType.Fit
    local WelcomeText = Instance.new("TextLabel", LoadFrame)
    WelcomeText.Text = "Welcome to Delta, " .. LocalPlayer.Name
    WelcomeText.Size = UDim2.new(1, 0, 0, 30)
    WelcomeText.Position = UDim2.new(0, 0, 0, 90)
    WelcomeText.BackgroundTransparency = 1
    WelcomeText.TextColor3 = THEME.TextMain
    WelcomeText.Font = Enum.Font.GothamBold
    WelcomeText.TextSize = 18
    local StatusText = Instance.new("TextLabel", LoadFrame)
    StatusText.Text = "Delta Is Loading Now Please Wait"
    StatusText.Size = UDim2.new(1, 0, 0, 20)
    StatusText.Position = UDim2.new(0, 0, 0, 115)
    StatusText.BackgroundTransparency = 1
    StatusText.TextColor3 = THEME.TextSub
    StatusText.Font = Enum.Font.Gotham
    StatusText.TextSize = 14
    local BarBg = Instance.new("Frame", LoadFrame)
    BarBg.Size = UDim2.new(0.8, 0, 0, 6)
    BarBg.Position = UDim2.new(0.5, 0, 0, 160)
    BarBg.AnchorPoint = Vector2.new(0.5, 0)
    BarBg.BackgroundColor3 = Color3.fromRGB(40, 40, 42)
    AddCorner(BarBg, 10)
    local BarFill = Instance.new("Frame", BarBg)
    BarFill.Size = UDim2.new(0, 0, 1, 0)
    BarFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    BarFill.BorderSizePixel = 0
    AddCorner(BarFill, 10)
    AddGeminiGradient(BarFill)
    TweenService:Create(BarFill, TweenInfo.new(3.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play()
    wait(3.8)
    TweenService:Create(LoadFrame, TweenInfo.new(0.5), {Position = UDim2.new(0.5, 0, 0.45, 0), BackgroundTransparency = 1}):Play()
    for _, v in pairs(LoadFrame:GetDescendants()) do
        if v:IsA("ImageLabel") then TweenService:Create(v, TweenInfo.new(0.5), {ImageTransparency = 1}):Play() end
        if v:IsA("TextLabel") then TweenService:Create(v, TweenInfo.new(0.5), {TextTransparency = 1}):Play() end
        if v:IsA("Frame") then TweenService:Create(v, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play() end
    end
    wait(0.5)
    LoadFrame:Destroy()
    State.IsLoading = false
end
spawn(RunLoadingScreen)

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 550, 0, 350)
MainFrame.Position = UDim2.new(0.5, -275, 0, -350)
MainFrame.BackgroundColor3 = THEME.Background
MainFrame.Visible = false
MainFrame.ClipsDescendants = true
AddCorner(MainFrame, 16)
AddStroke(MainFrame)

local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 140, 1, 0)
Sidebar.BackgroundColor3 = THEME.Sidebar
AddCorner(Sidebar, 16)

local Logo = Instance.new("TextLabel", Sidebar)
Logo.RichText = true
Logo.Text = "<font color='#8AB4F8'>Delta</font> 1.4"
Logo.Font = Enum.Font.GothamBold
Logo.TextSize = 20
Logo.TextColor3 = Color3.fromRGB(255,255,255)
Logo.Size = UDim2.new(1, 0, 0, 60)
Logo.BackgroundTransparency = 1

local TabContainer = Instance.new("Frame", Sidebar)
TabContainer.Size = UDim2.new(1, 0, 1, -60)
TabContainer.Position = UDim2.new(0, 0, 0, 60)
TabContainer.BackgroundTransparency = 1
local TabList = Instance.new("UIListLayout", TabContainer)
TabList.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabList.Padding = UDim.new(0, 5)

local PagesFolder = Instance.new("Frame", MainFrame)
PagesFolder.Size = UDim2.new(1, -160, 1, -20)
PagesFolder.Position = UDim2.new(0, 150, 0, 10)
PagesFolder.BackgroundTransparency = 1

local Pages = {}
local TogglesUI = {}

local function CreateTab(name)
    local Btn = Instance.new("TextButton", TabContainer)
    Btn.Size = UDim2.new(0.9, 0, 0, 35)
    Btn.Text = name
    Btn.Font = Enum.Font.GothamMedium
    Btn.TextColor3 = THEME.TextSub
    Btn.BackgroundColor3 = THEME.Card
    Btn.BackgroundTransparency = 1
    AddCorner(Btn, 8)
    local Page = Instance.new("ScrollingFrame", PagesFolder)
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.Visible = false
    Page.ScrollBarThickness = 2
    Page.ScrollBarImageColor3 = THEME.Accent
    if name ~= "Configs" and name ~= "MainMenuMusic" then 
        local list = Instance.new("UIListLayout", Page)
        list.Padding = UDim.new(0, 8) 
    end
    Pages[name] = {Button = Btn, Frame = Page}
    Btn.MouseButton1Click:Connect(function()
        for _, v in pairs(Pages) do
            TweenService:Create(v.Button, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextColor3 = THEME.TextSub}):Play()
            v.Frame.Visible = false
        end
        TweenService:Create(Btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.8, TextColor3 = THEME.TextMain}):Play()
        Page.Visible = true
    end)
    return Page
end

local function CreateToggle(parent, text, key, callback)
    local Frame = Instance.new("Frame", parent)
    Frame.Size = UDim2.new(1, -10, 0, 40)
    Frame.BackgroundColor3 = THEME.Card
    AddCorner(Frame, 8)
    local Lbl = Instance.new("TextLabel", Frame)
    Lbl.Text = "  " .. text
    Lbl.TextColor3 = THEME.TextMain
    Lbl.Font = Enum.Font.GothamMedium
    Lbl.Size = UDim2.new(0.5, 0, 1, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    local Switch = Instance.new("TextButton", Frame)
    Switch.Size = UDim2.new(0, 40, 0, 20)
    Switch.Position = UDim2.new(1, -50, 0.5, -10)
    Switch.Text = ""
    AddCorner(Switch, 10)
    local Circle = Instance.new("Frame", Switch)
    Circle.Size = UDim2.new(0, 16, 0, 16)
    Circle.Position = UDim2.new(0, 2, 0.5, -8)
    AddCorner(Circle, 10)
    local function UpdateUI()
        local enabled = Settings[key]
        TweenService:Create(Switch, TweenInfo.new(0.3), {BackgroundColor3 = enabled and THEME.Accent or Color3.fromRGB(60,60,60)}):Play()
        TweenService:Create(Circle, TweenInfo.new(0.3), {Position = enabled and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)}):Play()
    end
    TogglesUI[key] = UpdateUI
    UpdateUI()
    Switch.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        UpdateUI()
        if callback then callback(Settings[key]) end
    end)
end

local CombatPage = CreateTab("Combat")
CreateToggle(CombatPage, "Target", "TargetEnabled", nil)
local TargetInput = Instance.new("TextBox", CombatPage)
TargetInput.Size = UDim2.new(1, -10, 0, 35)
TargetInput.BackgroundColor3 = THEME.Card
TargetInput.TextColor3 = THEME.TextMain
TargetInput.PlaceholderText = "Enter Username/Part..."
TargetInput.PlaceholderColor3 = THEME.TextSub
TargetInput.Font = Enum.Font.Gotham
TargetInput.TextSize = 14
TargetInput.Text = ""
AddCorner(TargetInput, 8)
AddStroke(TargetInput, THEME.Accent, 1)
TargetInput.FocusLost:Connect(function()
    Settings.TargetName = TargetInput.Text
end)

local SettingsPage = CreateTab("Settings")
CreateToggle(SettingsPage, "Unlock Custom FOV", "UnlockFOV", function(v) Camera.FieldOfView = v and Settings.FOVValue or 70 end)
CreateToggle(SettingsPage, "Menu Blur", "MenuBlur", function(v) if State.MenuOpen then MenuBlur.Size = v and THEME.BlurSize or 0 end end)

local VisualsPage = CreateTab("Visuals")
CreateToggle(VisualsPage, "ESP Box (Others)", "Esp", RefreshAllVisuals)
CreateToggle(VisualsPage, "Chams (Others)", "Chams", RefreshAllVisuals)
CreateToggle(VisualsPage, "Nametags (Others)", "Nametags", RefreshAllVisuals)
CreateToggle(VisualsPage, "Chinahat (Self)", "Chinahat", RefreshAllVisuals)
CreateToggle(VisualsPage, "Trails (Self)", "Trails", RefreshAllVisuals)
CreateToggle(VisualsPage, "Jump Circles (Self)", "JumpCircles", function() end)
CreateToggle(VisualsPage, "Night Mode (Vibe)", "NightMode", function(v) UpdateNightMode(v) end)

local PointStrip
local PointScrollFrame
local PointMarkers = {}
local PointCurrentIndex = 1
local Expanded = false
local Dragging = false
local DragStart
local StartPos

local function UpdatePointMarker(i)
    if PointMarkers[i] and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local dist = (LocalPlayer.Character.HumanoidRootPart.Position - PointMarkers[i].marker.Position).Magnitude
        PointMarkers[i].distLabel.Text = math.floor(dist) .. " studs"
    end
end

RunService.RenderStepped:Connect(function()
    if Settings.Point then
        for i = 1, 6 do
            UpdatePointMarker(i)
        end
    end
end)

CreateToggle(VisualsPage, "Point", "Point", function(state)
    if state then
        if not PointStrip then
            PointStrip = Instance.new("Frame", ScreenGui)
            PointStrip.Size = UDim2.new(0, 200, 0, 40)
            PointStrip.Position = UDim2.new(0.5, -100, 0.05, 0)
            PointStrip.BackgroundColor3 = THEME.Background
            AddCorner(PointStrip, 8)
            AddStroke(PointStrip)
            
            local bindsLabel = Instance.new("TextLabel", PointStrip)
            bindsLabel.Size = UDim2.new(0.8, 0, 1, 0)
            bindsLabel.BackgroundTransparency = 1
            bindsLabel.Text = "Binds"
            bindsLabel.TextColor3 = THEME.TextMain
            bindsLabel.Font = Enum.Font.GothamBold
            bindsLabel.TextSize = 18
            bindsLabel.TextXAlignment = Enum.TextXAlignment.Left
            
            local toggleBtn = Instance.new("TextButton", PointStrip)
            toggleBtn.Size = UDim2.new(0.2, 0, 1, 0)
            toggleBtn.Position = UDim2.new(0.8, 0, 0, 0)
            toggleBtn.BackgroundTransparency = 1
            toggleBtn.Text = "\/"
            toggleBtn.TextColor3 = THEME.TextMain
            toggleBtn.Font = Enum.Font.GothamBold
            toggleBtn.TextSize = 18
            
            PointScrollFrame = Instance.new("ScrollingFrame", PointStrip)
            PointScrollFrame.Size = UDim2.new(1, 0, 0, 100)
            PointScrollFrame.Position = UDim2.new(0, 0, 1, 0)
            PointScrollFrame.BackgroundColor3 = THEME.Card
            PointScrollFrame.ScrollBarThickness = 2
            PointScrollFrame.Visible = false
            AddCorner(PointScrollFrame, 8)
            local list = Instance.new("UIListLayout", PointScrollFrame)
            list.Padding = UDim.new(0, 5)
            
            local setPointBtn = Instance.new("TextButton", PointScrollFrame)
            setPointBtn.Size = UDim2.new(1, 0, 0, 30)
            setPointBtn.BackgroundColor3 = THEME.Card
            setPointBtn.Text = "Set Point"
            setPointBtn.TextColor3 = THEME.TextMain
            AddCorner(setPointBtn, 6)
            AddStroke(setPointBtn)
            setPointBtn.MouseButton1Click:Connect(function()
                local viewport = Camera.ViewportSize
                local ray = Camera:ViewportPointToRay(viewport.X / 2, viewport.Y / 2)
                local raycastResult = workspace:Raycast(ray.Origin, ray.Direction * 1000)
                
                if raycastResult then
                    local index = PointCurrentIndex
                    if PointMarkers[index] then PointMarkers[index].marker:Destroy() end
                    local marker = Instance.new("Part", workspace)
                    marker.Anchored = true
                    marker.CanCollide = false
                    marker.Transparency = 1
                    marker.Position = raycastResult.Position
                    marker.Name = "DeltaPointMarker" .. index
                    local bg = Instance.new("BillboardGui", marker)
                    bg.Size = UDim2.new(0, 100, 0, 50)
                    bg.StudsOffset = Vector3.new(0, 3, 0)
                    bg.AlwaysOnTop = true
                    local dLabel = Instance.new("TextLabel", bg)
                    dLabel.Size = UDim2.new(1, 0, 0.5, 0)
                    dLabel.BackgroundTransparency = 1
                    dLabel.Text = "D" .. index
                    dLabel.TextColor3 = THEME.Accent
                    dLabel.Font = Enum.Font.GothamBold
                    dLabel.TextSize = 24
                    local distLabel = Instance.new("TextLabel", bg)
                    distLabel.Size = UDim2.new(1, 0, 0.5, 0)
                    distLabel.Position = UDim2.new(0, 0, 0.5, 0)
                    distLabel.BackgroundTransparency = 1
                    distLabel.Text = "0 studs"
                    distLabel.TextColor3 = THEME.TextMain
                    distLabel.Font = Enum.Font.Gotham
                    distLabel.TextSize = 14
                    PointMarkers[index] = {marker = marker, distLabel = distLabel}
                    PointCurrentIndex = (PointCurrentIndex % 6) + 1
                end
            end)
            
            toggleBtn.MouseButton1Click:Connect(function()
                Expanded = not Expanded
                toggleBtn.Text = Expanded and "/\\" or "\\/"
                PointScrollFrame.Visible = Expanded
            end)
            
            PointStrip.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 and State.MenuOpen then
                    Dragging = true
                    DragStart = input.Position
                    StartPos = PointStrip.Position
                end
            end)
            
            PointStrip.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement and Dragging and State.MenuOpen then
                    local Delta = input.Position - DragStart
                    PointStrip.Position = UDim2.new(StartPos.X.Scale, StartPos.X.Offset + Delta.X, StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y)
                end
            end)
            
            PointStrip.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Dragging = false
                end
            end)
        end
        PointStrip.Visible = true
    else
        if PointStrip then PointStrip.Visible = false end
        for _, pm in pairs(PointMarkers) do
            if pm and pm.marker then pm.marker:Destroy() end
        end
        PointMarkers = {}
        PointCurrentIndex = 1
    end
end)

local MiscPage = CreateTab("Misc")
CreateToggle(MiscPage, "Click Teleport", "ClickTeleport", nil)
CreateToggle(MiscPage, "Spider", "Spider", nil)

local SpeedBox, JumpBox
CreateToggle(MiscPage, "Speed", "Speed", function(state)
    if SpeedBox then SpeedBox.Visible = state end
end)

SpeedBox = Instance.new("TextBox", MiscPage)
SpeedBox.Size = UDim2.new(1, -10, 0, 35)
SpeedBox.Position = UDim2.new(0, 5, 0, 0)
SpeedBox.BackgroundColor3 = THEME.Card
SpeedBox.TextColor3 = THEME.TextMain
SpeedBox.PlaceholderText = "Speed value (default 16)"
SpeedBox.Text = tostring(Settings.SpeedValue)
SpeedBox.Visible = false
AddCorner(SpeedBox, 8)
AddStroke(SpeedBox, THEME.Accent, 1)
SpeedBox.FocusLost:Connect(function()
    Settings.SpeedValue = tonumber(SpeedBox.Text) or Settings.SpeedValue
end)

CreateToggle(MiscPage, "JumpPower", "JumpPower", function(state)
    if JumpBox then JumpBox.Visible = state end
end)

JumpBox = Instance.new("TextBox", MiscPage)
JumpBox.Size = UDim2.new(1, -10, 0, 35)
JumpBox.Position = UDim2.new(0, 5, 0, 0)
JumpBox.BackgroundColor3 = THEME.Card
JumpBox.TextColor3 = THEME.TextMain
JumpBox.PlaceholderText = "JumpPower value (default 50)"
JumpBox.Text = tostring(Settings.JumpPowerValue)
JumpBox.Visible = false
AddCorner(JumpBox, 8)
AddStroke(JumpBox, THEME.Accent, 1)
JumpBox.FocusLost:Connect(function()
    Settings.JumpPowerValue = tonumber(JumpBox.Text) or Settings.JumpPowerValue
end)

CreateToggle(MiscPage, "BunnyHop", "BunnyHop", nil)

local MusicPage = CreateTab("MainMenuMusic")

local MusicInput = Instance.new("TextBox", MusicPage)
MusicInput.Size = UDim2.new(1, -10, 0, 35)
MusicInput.Position = UDim2.new(0, 5, 0, 5)
MusicInput.BackgroundColor3 = THEME.Card
MusicInput.TextColor3 = THEME.TextMain
MusicInput.PlaceholderText = "Sound ID (numbers only)"
MusicInput.Text = ""
AddCorner(MusicInput, 8)
AddStroke(MusicInput, THEME.Accent, 1)

local AddMusic = Instance.new("TextButton", MusicPage)
AddMusic.Size = UDim2.new(1, -10, 0, 35)
AddMusic.Position = UDim2.new(0, 5, 0, 45)
AddMusic.Text = "Add"
AddMusic.Font = Enum.Font.GothamBold
AddMusic.TextColor3 = THEME.TextMain
AddMusic.BackgroundColor3 = THEME.Card
AddCorner(AddMusic, 8)
AddStroke(AddMusic, THEME.Accent, 1)

local MusicList = Instance.new("ScrollingFrame", MusicPage)
MusicList.Size = UDim2.new(1, -10, 1, -90)
MusicList.Position = UDim2.new(0, 5, 0, 85)
MusicList.BackgroundTransparency = 1
MusicList.ScrollBarThickness = 3
local MusicListLayout = Instance.new("UIListLayout", MusicList)
MusicListLayout.Padding = UDim.new(0, 5)
MusicListLayout.SortOrder = Enum.SortOrder.LayoutOrder

AddMusic.MouseButton1Click:Connect(function()
    local id = tonumber(MusicInput.Text)
    if not id then return end

    local btn = Instance.new("TextButton", MusicList)
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = THEME.Card
    btn.TextColor3 = THEME.TextMain
    btn.Text = "Set as Menu Music: " .. tostring(id)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    AddCorner(btn, 6)
    AddStroke(btn, THEME.Accent, 1)

    btn.MouseButton1Click:Connect(function()
        Settings.MenuMusicID = tostring(id)
        if State.MenuOpen then
            MenuSound.SoundId = "rbxassetid://" .. tostring(id)
            MenuSound:Play()
        end
        for _, b in pairs(MusicList:GetChildren()) do
            if b:IsA("TextButton") then
                b.BackgroundColor3 = THEME.Card
            end
        end
        btn.BackgroundColor3 = THEME.Accent
    end)
end)

local ConfigFolder = "DeltaConfigs"
if not isfolder(ConfigFolder) then makefolder(ConfigFolder) end
local ConfigPage = CreateTab("Configs")
local ConfigButtons = Instance.new("Frame", ConfigPage)
ConfigButtons.Size = UDim2.new(1, 0, 0, 45)
ConfigButtons.BackgroundTransparency = 1
local BtnLayout = Instance.new("UIListLayout", ConfigButtons)
BtnLayout.FillDirection = Enum.FillDirection.Horizontal
BtnLayout.Padding = UDim.new(0, 10)
local CreateBtn = Instance.new("TextButton", ConfigButtons)
CreateBtn.Size = UDim2.new(0.5, -5, 1, 0)
CreateBtn.BackgroundColor3 = THEME.Accent
CreateBtn.Text = "Create"
CreateBtn.Font = Enum.Font.GothamBold
CreateBtn.TextColor3 = Color3.new(0,0,0)
AddCorner(CreateBtn, 8)
local DeleteBtn = Instance.new("TextButton", ConfigButtons)
DeleteBtn.Size = UDim2.new(0.5, -5, 1, 0)
DeleteBtn.BackgroundColor3 = THEME.Red
DeleteBtn.Text = "Del Last"
DeleteBtn.Font = Enum.Font.GothamBold
DeleteBtn.TextColor3 = Color3.new(1,1,1)
AddCorner(DeleteBtn, 8)
local ConfigList = Instance.new("ScrollingFrame", ConfigPage)
ConfigList.Size = UDim2.new(1, 0, 1, -55)
ConfigList.Position = UDim2.new(0, 0, 0, 55)
ConfigList.BackgroundTransparency = 1
ConfigList.ScrollBarThickness = 3
ConfigList.ScrollBarImageColor3 = THEME.Accent
Instance.new("UIListLayout", ConfigList).Padding = UDim.new(0, 5)

local function LoadConfig(name)
    local path = ConfigFolder .. "/" .. name
    if isfile(path) then
        local data = HttpService:JSONDecode(readfile(path))
        for k, v in pairs(data) do
            Settings[k] = v
            if TogglesUI[k] then TogglesUI[k]() end
        end
        RefreshAllVisuals()
    end
end

local function RefreshConfigList()
    for _, child in pairs(ConfigList:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
    local files = listfiles(ConfigFolder)
    for _, file in pairs(files) do
        local name = file:gsub(ConfigFolder .. "\\", ""):gsub(ConfigFolder .. "/", "")
        local Btn = Instance.new("TextButton", ConfigList)
        Btn.Size = UDim2.new(1, -5, 0, 30)
        Btn.BackgroundColor3 = Color3.fromRGB(45, 45, 48)
        Btn.Text = "  " .. name
        Btn.TextColor3 = THEME.TextMain
        Btn.TextXAlignment = Enum.TextXAlignment.Left
        AddCorner(Btn, 6)
        Btn.MouseButton1Click:Connect(function() LoadConfig(name) end)
    end
end
CreateBtn.MouseButton1Click:Connect(function()
    local name = "Cfg_" .. tostring(math.random(1000,9999)) .. ".json"
    writefile(ConfigFolder .. "/" .. name, HttpService:JSONEncode(Settings))
    RefreshConfigList()
end)
DeleteBtn.MouseButton1Click:Connect(function()
    local files = listfiles(ConfigFolder)
    if #files > 0 then table.sort(files); delfile(files[#files]); RefreshConfigList() end
end)
RefreshConfigList()

local ToggleBtn = Instance.new("ImageButton", ScreenGui)
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(0, 30, 0.5, -25)
ToggleBtn.BackgroundColor3 = THEME.Background
ToggleBtn.Image = "rbxthumb://type=Asset&id=16021024651&w=420&h=420"
ToggleBtn.Visible = false
AddCorner(ToggleBtn, 15)
AddStroke(ToggleBtn)

ToggleBtn.MouseButton1Down:Connect(function()
    TweenService:Create(ToggleBtn, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 60, 0, 60), Position = UDim2.new(0, 25, 0.5, -30)}):Play()
end)

ToggleBtn.MouseButton1Up:Connect(function()
    TweenService:Create(ToggleBtn, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(0, 30, 0.5, -25)}):Play()
end)

spawn(function()
    while true do
        if not State.IsLoading then ToggleBtn.Visible = true; break end
        wait(0.5)
    end
end)

ToggleBtn.MouseButton1Click:Connect(function()
    if State.IsLoading then return end
    State.MenuOpen = not State.MenuOpen
    if State.MenuOpen then
        MainFrame.Visible = true
        TweenService:Create(MainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Position = UDim2.new(0.5, -275, 0.5, -175)}):Play()
        if Settings.MenuBlur then TweenService:Create(MenuBlur, TweenInfo.new(0.5), {Size = THEME.BlurSize}):Play() end
        if Settings.MenuMusicID ~= "" then
            MenuSound.SoundId = "rbxassetid://" .. Settings.MenuMusicID
            MenuSound:Play()
        end
    else
        TweenService:Create(MainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Position = UDim2.new(0.5, -275, 0, -350)}):Play()
        TweenService:Create(MenuBlur, TweenInfo.new(0.5), {Size = 0}):Play()
        MenuSound:Stop()
        wait(0.5)
        MainFrame.Visible = false
    end
end)

RefreshAllVisuals()
