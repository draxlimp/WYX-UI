-- WYX HUB | Native WYX UI
-- Integration of the V2 hub with the WYX Studio library.

local WYX = require(game:GetService("ReplicatedStorage"):WaitForChild("WYX"))
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer

local Config = {
    Aimbot = false,
    FOV = 150,
    Smoothness = 50,
    ShowFOV = true,
    TeamCheck = true,
    WallCheck = true,
    AimPart = "Head",

    Triggerbot = false,
    TriggerAimMode = "Auto",
    TriggerFireMode = "Auto",
    TriggerInterval = 0.08,
    HitboxExpander = false,
    HitboxPart = "HumanoidRootPart",
    HitboxPreview = true,
    HitboxScale = 2,

    ESP = false,
    Names = true,
    Health = true,
    Distance = true,
    ESPColor = Color3.fromRGB(255, 50, 50),
    FOVColor = Color3.fromRGB(255, 255, 255)
}

local Holding = false
local Running = true
local ESPObjects = {}
local Connections = {}

-- Native WYX settings: JSON in a supported local environment, or PlayerGui
-- attributes for the current Studio session.
local HttpService = game:GetService("HttpService")
local PlayerGui = LP:WaitForChild("PlayerGui")
local ProfileFile = "WYX_HUB_Universal.json"
local ProfileAttribute = "WYXHubProfileV2"
local Bounds = {FOV = {20, 800}, Smoothness = {1, 100}, HitboxScale = {1, 20}}
local Choices = {
    AimPart = {"Head", "HumanoidRootPart"},
    HitboxPart = {"Head", "HumanoidRootPart"},
    TriggerAimMode = {"Auto", "Center", "Mouse"},
    TriggerFireMode = {"Auto", "Mouse", "Tool"}
}
local function DecodeProfile(raw)
    if type(raw) ~= "string" then return end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if not ok or type(data) ~= "table" then return end
    for key, default in pairs(Config) do
        local value = data[key]
        if typeof(default) == "Color3" then
            if type(value) == "string" and value:match("^%x%x%x%x%x%x$") then
                Config[key] = Color3.fromHex(value)
            end
        elseif type(default) == "boolean" and type(value) == "boolean" then
            Config[key] = value
        elseif type(default) == "number" and type(value) == "number" and value == value then
            local bounds = Bounds[key]
            if bounds then Config[key] = math.clamp(value, bounds[1], bounds[2]) end
        elseif type(default) == "string" and Choices[key] and table.find(Choices[key], value) then
            Config[key] = value
        end
    end
end
local raw = PlayerGui:GetAttribute(ProfileAttribute)
if raw == nil and type(readfile) == "function" then
    local ok, value = pcall(readfile, ProfileFile)
    if ok then raw = value end
end
DecodeProfile(raw)
local function SaveProfile()
    local data = {}
    for key, value in pairs(Config) do
        data[key] = typeof(value) == "Color3" and value:ToHex() or value
    end
    local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
    if not ok then return end
    PlayerGui:SetAttribute(ProfileAttribute, encoded)
    if type(writefile) == "function" then
        local saved, err = pcall(writefile, ProfileFile, encoded)
        if not saved then warn("[WYX] Profile file: " .. tostring(err)) end
    end
end

local Window = WYX:CreateWindow({Overlay = true, ToggleKey = Enum.KeyCode.K})
Window:CreateDashboard()

-- Convert the existing control definitions to WYX's native controls.
-- All displayed defaults come from the restored profile.
local FlagKeys = {AimFOV = "FOV"}
local function NewTab(name, icon)
    local tab = Window:CreateTab({Name = name, Icon = icon})
    local section
    local adapter = {}
    function adapter:CreateSection(name)
        section = tab:CreateSection(name)
        return section
    end
    local function add(method, options)
        assert(section, "Create a section before adding controls")
        local key = FlagKeys[options.Flag] or options.Flag
        local default = key and Config[key]
        if key == nil then default = options.CurrentValue end
        local callback = options.Callback
        local native = {
            Name = options.Name or options.Title,
            Title = options.Title,
            Content = options.Content,
            ButtonText = options.ButtonText or "Executar",
            Default = default,
            Options = options.Options,
            Min = options.Range and options.Range[1],
            Max = options.Range and options.Range[2],
            Step = options.Increment,
            Callback = function(value)
                if callback then callback(value) end
                if key then SaveProfile() end
            end,
        }
        return section[method](section, native)
    end
    for _, method in ipairs({"CreateToggle", "CreateSlider", "CreateDropdown", "CreateColorPicker", "CreateButton", "CreateParagraph"}) do
        adapter[method] = function(_, options) return add(method, options) end
    end
    return adapter
end

local AimTab = NewTab("Aimbot", "sliders")
local ESPTab = NewTab("Visuals", "sliders")
local ServerTab = Window:CreateTab({Name = "Servidor", Icon = "players"})
ServerTab:CreatePlayerList({
    Name = "Jogadores online",
    Callback = function(player)
        Window:CreateNotification({Player = player, Title = player.DisplayName, Content = "@" .. player.Name})
    end,
})
local SettingsTab = NewTab("Settings", "settings")


-- FOV CIRCLE

local Gui = Instance.new("ScreenGui")
Gui.Name = "WYX_FOV"
Gui.IgnoreGuiInset = true
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 100
Gui.Parent = LP:WaitForChild("PlayerGui")

local Circle = Instance.new("Frame")
Circle.AnchorPoint = Vector2.new(0.5, 0.5)
Circle.BackgroundTransparency = 1
Circle.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(1, 0)
Corner.Parent = Circle

local Stroke = Instance.new("UIStroke")
Stroke.Thickness = 1.5
Stroke.Color = Config.FOVColor
Stroke.Parent = Circle

-- TARGET CHECK

local function IsEnemy(player)
    if player == LP then
        return false
    end

    if Config.TeamCheck
        and not LP.Neutral
        and not player.Neutral
        and LP.Team
        and player.Team == LP.Team then
        return false
    end

    return true
end

local function IsVisible(character, part)
    if not Config.WallCheck then
        return true
    end

    local Camera = workspace.CurrentCamera

    local Params = RaycastParams.new()
    Params.FilterType = Enum.RaycastFilterType.Exclude

    local Ignore = {Camera}

    if LP.Character then
        table.insert(Ignore, LP.Character)
    end

    Params.FilterDescendantsInstances = Ignore

    local Origin = Camera.CFrame.Position

    local Result = workspace:Raycast(
        Origin,
        part.Position - Origin,
        Params
    )

    return Result == nil
        or Result.Instance:IsDescendantOf(character)
end

local function GetTarget()
    local Camera = workspace.CurrentCamera
    if not Camera then return nil end

    local Mouse = UIS:GetMouseLocation()
    local Closest = nil
    local BestDistance = Config.FOV

    for _, player in ipairs(Players:GetPlayers()) do
        if IsEnemy(player) then
            local Character = player.Character

            if Character then
                local Humanoid =
                    Character:FindFirstChildOfClass("Humanoid")

                local Part =
                    Character:FindFirstChild(Config.AimPart)
                    or Character:FindFirstChild("HumanoidRootPart")

                if Part and Humanoid and Humanoid.Health > 0 then
                    local Position, OnScreen =
                        Camera:WorldToViewportPoint(Part.Position)

                    if OnScreen and Position.Z > 0 then
                        local Distance = (
                            Vector2.new(Position.X, Position.Y)
                            - Mouse
                        ).Magnitude

                        if Distance < BestDistance
                            and IsVisible(Character, Part) then

                            BestDistance = Distance
                            Closest = Part
                        end
                    end
                end
            end
        end
    end

    return Closest
end

-- AIMBOT INPUT

table.insert(Connections, UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        Holding = true
    end
end))

table.insert(Connections, UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        Holding = false
    end
end))

table.insert(Connections, UIS.WindowFocusReleased:Connect(function()
    Holding = false
end))

-- AIMBOT RENDER

RunService:BindToRenderStep(
    "WYX_Aimbot",
    Enum.RenderPriority.Camera.Value + 1,
    function(dt)

        if not Running or not Window.ready then return end

        local Camera = workspace.CurrentCamera
        if not Camera then return end

        local Mouse = UIS:GetMouseLocation()

        Circle.Visible = Config.ShowFOV and Config.Aimbot

        Circle.Position = UDim2.fromOffset(
            Mouse.X,
            Mouse.Y
        )

        Circle.Size = UDim2.fromOffset(
            Config.FOV * 2,
            Config.FOV * 2
        )

        Stroke.Color = Config.FOVColor

        if Config.Aimbot and Holding then
            local Target = GetTarget()

            if Target then
                local Desired = CFrame.lookAt(
                    Camera.CFrame.Position,
                    Target.Position
                )

                local Alpha = 1 - math.exp(
                    -dt * (120 / Config.Smoothness)
                )

                if Config.Smoothness == 1 then
                    Alpha = 1
                end

                Camera.CFrame = Camera.CFrame:Lerp(
                    Desired,
                    math.clamp(Alpha, 0, 1)
                )
            end
        end
    end
)

-- TRIGGERBOT | exact ray hit + mandatory obstruction check.
local TriggerParams = RaycastParams.new()
TriggerParams.FilterType = Enum.RaycastFilterType.Exclude
TriggerParams.IgnoreWater = true
local VisibilityParams = RaycastParams.new()
VisibilityParams.FilterType = Enum.RaycastFilterType.Exclude
VisibilityParams.IgnoreWater = true
local LastShot = -math.huge
local LastTriggerWarning = -math.huge
local WindowFocused = true
local PendingRelease = nil
local TriggerGeneration = 0

local function TriggerWarning(Message)
    if os.clock() - LastTriggerWarning >= 5 then
        LastTriggerWarning = os.clock()
        warn("[WYX Triggerbot] " .. tostring(Message))
    end
end

local function ReleaseTrigger()
    TriggerGeneration = TriggerGeneration + 1
    local Release = PendingRelease
    PendingRelease = nil
    if Release then pcall(Release) end
end

local function PulseTrigger(Press, Release)
    if Release then
        PendingRelease = Release
    end
    local OK, Error = pcall(Press)
    if not OK then
        ReleaseTrigger()
        TriggerWarning(Error)
        return false
    end
    LastShot = os.clock()
    if Release then
        TriggerGeneration = TriggerGeneration + 1
        local Generation = TriggerGeneration
        task.delay(0.035, function()
            if TriggerGeneration == Generation then ReleaseTrigger() end
        end)
    end
    return true
end

local function FireTrigger(Character)
    local Mode = Config.TriggerFireMode
    -- Optional input functions are environment-dependent, not Roblox APIs.
    if Mode ~= "Tool" then
        if type(mouse1press) == "function" and type(mouse1release) == "function" then
            if PulseTrigger(mouse1press, mouse1release) then return true end
        elseif type(mouse1click) == "function" then
            if PulseTrigger(mouse1click, nil) then return true end
        end
        if Mode == "Mouse" then
            TriggerWarning("Mouse input unavailable or failed. Try Auto or Tool.")
            return false
        end
    end
    local Weapon = Character:FindFirstChildOfClass("Tool")
    if Weapon and Weapon.Enabled then
        return PulseTrigger(function() Weapon:Activate() end, function()
            if Weapon.Parent then Weapon:Deactivate() end
        end)
    end
    TriggerWarning("No supported input method or ready equipped Tool.")
    return false
end

local function TriggerTarget(Camera, Character)
    local Point = UIS:GetMouseLocation()
    if Config.TriggerAimMode == "Center" or
        (Config.TriggerAimMode == "Auto" and (
            UIS.MouseBehavior == Enum.MouseBehavior.LockCenter
            or not UIS.MouseIconEnabled
            or (Config.Aimbot and Holding))) then
        Point = Camera.ViewportSize / 2
    end
    local Ray = Camera:ViewportPointToRay(Point.X, Point.Y)
    TriggerParams.FilterDescendantsInstances = {Character, Camera}
    local Hit = workspace:Raycast(Ray.Origin, Ray.Direction * 1000, TriggerParams)
    local Object = Hit and Hit.Instance
    local Target = nil
    while Object and Object ~= workspace do
        if Object:IsA("Model") then
            Target = Players:GetPlayerFromCharacter(Object)
            if Target then break end
        end
        Object = Object.Parent
    end
    local TargetCharacter = Target and Target.Character
    local TargetHumanoid = TargetCharacter and TargetCharacter:FindFirstChildOfClass("Humanoid")
    if not Target or not IsEnemy(Target) or not TargetHumanoid or TargetHumanoid.Health <= 0 then
        return nil
    end
    -- Additional wall check to the real part center: an enlarged part
    -- may protrude in front of an obstacle. Ignore the target itself here.
    local Part = Hit.Instance
    if Part:IsA("BasePart") then
        VisibilityParams.FilterDescendantsInstances = {Character, Camera, TargetCharacter}
        local Direction = Part.Position - Ray.Origin
        if Direction.Magnitude > 0.001 and workspace:Raycast(Ray.Origin, Direction, VisibilityParams) then
            return nil
        end
    end
    return Target
end

table.insert(Connections, UIS.WindowFocusReleased:Connect(function()
    WindowFocused = false
    ReleaseTrigger()
end))
table.insert(Connections, UIS.WindowFocused:Connect(function()
    WindowFocused = true
end))

RunService:BindToRenderStep(
    "WYX_Triggerbot",
    Enum.RenderPriority.Camera.Value + 2,
    function()
        if not Running or not Window.ready or not Config.Triggerbot or not WindowFocused
            or UIS:GetFocusedTextBox() then
            if PendingRelease then ReleaseTrigger() end
            return
        end
        local Camera = workspace.CurrentCamera
        local Character = LP.Character
        local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
        if not Camera or not Humanoid or Humanoid.Health <= 0 then
            if PendingRelease then ReleaseTrigger() end
            return
        end
        if not TriggerTarget(Camera, Character) then
            if PendingRelease then ReleaseTrigger() end
            LastShot = -math.huge
            return
        end
        if PendingRelease or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            or os.clock() - LastShot < Config.TriggerInterval then return end
        FireTrigger(Character)
    end
)

-- HITBOX EXPANDER
-- Client-side; original properties are restored on disable/unload.

local ExpandedHitboxes = {}

local function RestoreHitbox(Player)
    local Data = ExpandedHitboxes[Player]
    if not Data then return end

    ExpandedHitboxes[Player] = nil
    local Part = Data.Part
    if Data.Preview then Data.Preview:Destroy() end
    if not Part.Parent then return end
    Part.Size = Data.Size
    Part.CanCollide = false
    Part.CanQuery = Data.CanQuery
    Part.CanCollide = Data.CanCollide
end

local function ClearHitboxes()
    for Player in pairs(ExpandedHitboxes) do
        RestoreHitbox(Player)
    end
end

local function UpdateHitboxes()
    if not Running or not Window.ready or not Config.HitboxExpander then
        ClearHitboxes()
        return
    end

    for _, Player in ipairs(Players:GetPlayers()) do
        local Character = Player.Character
        local Humanoid = Character
            and Character:FindFirstChildOfClass("Humanoid")
        local Root = Character
            and Character:FindFirstChild(Config.HitboxPart)

        if IsEnemy(Player) and Humanoid and Humanoid.Health > 0
            and Root and Root:IsA("BasePart") then

            local Data = ExpandedHitboxes[Player]
            if Data and Data.Part ~= Root then
                RestoreHitbox(Player)
                Data = nil
            end

            if not Data then
                Data = {
                    Part = Root,
                    Size = Root.Size,
                    CanCollide = Root.CanCollide,
                    CanQuery = Root.CanQuery
                }
                ExpandedHitboxes[Player] = Data
            end

            local Size = Data.Size * Config.HitboxScale
            if Root.Size ~= Size then Root.Size = Size end
            if Root.CanCollide then Root.CanCollide = false end
            if not Root.CanQuery then Root.CanQuery = true end
            if Config.HitboxPreview then
                if not Data.Preview then
                    local Preview = Instance.new("BoxHandleAdornment")
                    Preview.Name = "WYX_HitboxPreview"
                    Preview.Adornee = Root
                    Preview.AlwaysOnTop = false
                    Preview.Color3 = Color3.fromRGB(65, 105, 225)
                    Preview.Transparency = 0.8
                    Preview.Parent = Gui
                    Data.Preview = Preview
                end
                Data.Preview.Size = Root.Size
            elseif Data.Preview then
                Data.Preview:Destroy()
                Data.Preview = nil
            end
        else
            RestoreHitbox(Player)
        end
    end
end

table.insert(Connections,
    Players.PlayerRemoving:Connect(RestoreHitbox)
)

task.spawn(function()
    while Running do
        UpdateHitboxes()
        task.wait(0.15)
    end
end)

-- ESP SYSTEM

local function RemoveESP(player)
    local Data = ESPObjects[player]

    if Data then
        Data.Highlight:Destroy()
        Data.Billboard:Destroy()
        ESPObjects[player] = nil
    end
end

local function ClearESP()
    for player in pairs(ESPObjects) do
        RemoveESP(player)
    end
end

local function CreateESP(player)
    RemoveESP(player)

    local Character = player.Character
    if not Character then return end

    local Head = Character:FindFirstChild("Head")
    if not Head then return end

    local Highlight = Instance.new("Highlight")
    Highlight.Name = "WYX_Highlight"
    Highlight.Adornee = Character
    Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    Highlight.FillTransparency = 0.85
    Highlight.OutlineTransparency = 0
    Highlight.Parent = Character

    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "WYX_ESP"
    Billboard.Adornee = Head
    Billboard.AlwaysOnTop = true
    Billboard.Size = UDim2.fromOffset(220, 65)
    Billboard.StudsOffset = Vector3.new(0, 3, 0)
    Billboard.Parent = Head

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.fromScale(1, 1)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.TextStrokeTransparency = 0
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 13
    Label.Parent = Billboard

    ESPObjects[player] = {
        Character = Character,
        Highlight = Highlight,
        Billboard = Billboard,
        Label = Label
    }
end

table.insert(Connections,
    Players.PlayerRemoving:Connect(RemoveESP)
)

task.spawn(function()
    while Running do
        if Window.ready and Config.ESP then
            for _, player in ipairs(Players:GetPlayers()) do

                local Character = player.Character

                local Humanoid = Character
                    and Character:FindFirstChildOfClass("Humanoid")

                local Root = Character
                    and Character:FindFirstChild("HumanoidRootPart")

                if IsEnemy(player)
                    and Humanoid
                    and Humanoid.Health > 0
                    and Root then

                    local Data = ESPObjects[player]

                    if not Data or Data.Character ~= Character then
                        CreateESP(player)
                        Data = ESPObjects[player]
                    end

                    if Data then
                        Data.Highlight.FillColor = Config.ESPColor
                        Data.Highlight.OutlineColor = Config.ESPColor

                        local Text = {}
                        local Camera = workspace.CurrentCamera

                        if Config.Names then
                            table.insert(Text, player.DisplayName)
                        end

                        if Config.Health then
                            table.insert(Text, string.format(
                                "HP: %d/%d",
                                math.floor(Humanoid.Health),
                                math.floor(Humanoid.MaxHealth)
                            ))
                        end

                        if Config.Distance and Camera then
                            local Distance = (
                                Camera.CFrame.Position - Root.Position
                            ).Magnitude

                            table.insert(Text,
                                math.floor(Distance) .. " studs"
                            )
                        end

                        Data.Label.Text = table.concat(Text, "\n")
                    end
                else
                    RemoveESP(player)
                end
            end
        else
            ClearESP()
        end

        task.wait(0.15)
    end
end)

-- AIMBOT TAB

AimTab:CreateSection("Combat")

AimTab:CreateToggle({
    Name = "Enable Aimbot",
    CurrentValue = false,
    Flag = "Aimbot",
    Callback = function(Value)
        Config.Aimbot = Value
    end
})

AimTab:CreateSlider({
    Name = "Aimbot FOV",
    Range = {20, 800},
    Increment = 5,
    Suffix = "px",
    CurrentValue = 150,
    Flag = "AimFOV",
    Callback = function(Value)
        Config.FOV = Value
    end
})

AimTab:CreateSlider({
    Name = "Smoothness",
    Range = {1, 100},
    Increment = 1,
    Suffix = "%",
    CurrentValue = 50,
    Flag = "Smoothness",
    Callback = function(Value)
        Config.Smoothness = Value
    end
})

AimTab:CreateDropdown({
    Name = "Target Part",
    Options = {"Head", "HumanoidRootPart"},
    CurrentOption = {"Head"},
    MultipleOptions = false,
    Flag = "AimPart",
    Callback = function(Value)
        Config.AimPart = type(Value) == "table"
            and Value[1] or Value
    end
})

AimTab:CreateToggle({
    Name = "Team Check",
    CurrentValue = true,
    Flag = "TeamCheck",
    Callback = function(Value)
        Config.TeamCheck = Value
    end
})

AimTab:CreateToggle({
    Name = "Wall Check",
    CurrentValue = true,
    Flag = "WallCheck",
    Callback = function(Value)
        Config.WallCheck = Value
    end
})

AimTab:CreateSection("Triggerbot")

AimTab:CreateToggle({
    Name = "Enable Triggerbot",
    CurrentValue = Config.Triggerbot,
    Flag = "Triggerbot",
    Callback = function(Value)
        Config.Triggerbot = Value
        LastShot = -math.huge
        if not Value then ReleaseTrigger() end
    end
})

AimTab:CreateDropdown({
    Name = "Trigger Aim Position",
    Options = {"Auto", "Center", "Mouse"},
    CurrentOption = {Config.TriggerAimMode},
    MultipleOptions = false,
    Flag = "TriggerAimMode",
    Callback = function(Value)
        Config.TriggerAimMode = type(Value) == "table" and Value[1] or Value
    end
})

AimTab:CreateDropdown({
    Name = "Trigger Fire Method",
    Options = {"Auto", "Mouse", "Tool"},
    CurrentOption = {Config.TriggerFireMode},
    MultipleOptions = false,
    Flag = "TriggerFireMode",
    Callback = function(Value)
        ReleaseTrigger()
        Config.TriggerFireMode = type(Value) == "table" and Value[1] or Value
        LastShot = -math.huge
    end
})

AimTab:CreateSection("Hitbox Expander")

AimTab:CreateToggle({
    Name = "Enable Hitbox Expander",
    CurrentValue = Config.HitboxExpander,
    Flag = "HitboxExpander",
    Callback = function(Value)
        Config.HitboxExpander = Value
        UpdateHitboxes()
    end
})

AimTab:CreateSlider({
    Name = "Hitbox Size",
    Range = {1, 20},
    Increment = 0.5,
    Suffix = "x",
    CurrentValue = Config.HitboxScale,
    Flag = "HitboxScale",
    Callback = function(Value)
        Config.HitboxScale = math.clamp(Value, 1, 20)
        if Config.HitboxExpander then
            UpdateHitboxes()
        end
    end
})

AimTab:CreateDropdown({
    Name = "Hitbox Part",
    Options = {"HumanoidRootPart", "Head"},
    CurrentOption = {Config.HitboxPart},
    MultipleOptions = false,
    Flag = "HitboxPart",
    Callback = function(Value)
        Config.HitboxPart = type(Value) == "table" and Value[1] or Value
        ClearHitboxes()
        UpdateHitboxes()
    end
})

AimTab:CreateToggle({
    Name = "Show Hitbox Preview",
    CurrentValue = Config.HitboxPreview,
    Flag = "HitboxPreview",
    Callback = function(Value)
        Config.HitboxPreview = Value
        UpdateHitboxes()
    end
})

AimTab:CreateSection("FOV Visuals")

AimTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = true,
    Flag = "ShowFOV",
    Callback = function(Value)
        Config.ShowFOV = Value
    end
})

AimTab:CreateColorPicker({
    Name = "FOV Color",
    Color = Config.FOVColor,
    Flag = "FOVColor",
    Callback = function(Value)
        Config.FOVColor = Value
    end
})

-- ESP TAB

ESPTab:CreateSection("Player ESP")

ESPTab:CreateToggle({
    Name = "Enable ESP",
    CurrentValue = false,
    Flag = "ESP",
    Callback = function(Value)
        Config.ESP = Value

        if not Value then
            ClearESP()
        end
    end
})

ESPTab:CreateToggle({
    Name = "Name ESP",
    CurrentValue = true,
    Flag = "Names",
    Callback = function(Value)
        Config.Names = Value
    end
})

ESPTab:CreateToggle({
    Name = "Health ESP",
    CurrentValue = true,
    Flag = "Health",
    Callback = function(Value)
        Config.Health = Value
    end
})

ESPTab:CreateToggle({
    Name = "Distance ESP",
    CurrentValue = true,
    Flag = "Distance",
    Callback = function(Value)
        Config.Distance = Value
    end
})

ESPTab:CreateColorPicker({
    Name = "ESP Color",
    Color = Config.ESPColor,
    Flag = "ESPColor",
    Callback = function(Value)
        Config.ESPColor = Value
    end
})

-- SETTINGS

SettingsTab:CreateSection("WYX HUB")

SettingsTab:CreateParagraph({
    Title = "WYX Universal",
    Content = "Aimbot & Visuals | RMB to aim | K to toggle UI"
})

-- One cleanup path for the close button and the unload control.
local function Cleanup()
    if not Running then return end
    Running = false
    Holding = false
    RunService:UnbindFromRenderStep("WYX_Aimbot")
    RunService:UnbindFromRenderStep("WYX_Triggerbot")
    ReleaseTrigger()
    for _, Connection in ipairs(Connections) do Connection:Disconnect() end
    ClearESP()
    ClearHitboxes()
    Gui:Destroy()
    SaveProfile()
end
Window.scope:Add(Cleanup)

SettingsTab:CreateToggle({
    Name = "Mostrar overlay",
    CurrentValue = Window.overlayEnabled,
    Callback = function(value) Window:SetOverlay(value) end
})
SettingsTab:CreateButton({
    Name = "Unload Script",
    ButtonText = "Descarregar",
    Callback = function() Window:Destroy() end
})
SettingsTab:CreateParagraph({
    Title = "Compatibilidade",
    Content = "K: menu | F8: overlay | Perfil local quando disponível. No Studio, o perfil permanece nesta sessão."
})

Window:CreateNotification({
    Title = "WYX HUB",
    Content = "Script carregado com sucesso!",
})
