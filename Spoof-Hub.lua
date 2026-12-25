local Build = loadstring(game:HttpGet("https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Ui-Library.lua"))()

local UI = Build({
    Title = "Spoof Hub, by SpooferedGuy",
    ScriptName = "SpoofHub - WeirdGunGame",
})

-- ============================================
-- AUTO EXECUTE ON TELEPORT
-- ============================================
local queueteleport = (type(queue_on_teleport) == "function" and queue_on_teleport)
    or (syn and syn.queue_on_teleport)
    or (fluxus and fluxus.queue_on_teleport)

local AUTO_EXECUTE_URL = "https://raw.githubusercontent.com/SpooferedGuy/Weird-Gun-Game/refs/heads/main/Spoof-Hub.lua"

local KeepAutoExecute = true
local TeleportCheck = false

game:GetService("Players").LocalPlayer.OnTeleport:Connect(function(State)
    if not KeepAutoExecute or TeleportCheck or not queueteleport then return end
    TeleportCheck = true
    pcall(queueteleport, "loadstring(game:HttpGet('" .. AUTO_EXECUTE_URL .. "'))()")
end)

local SettingsPage
for _, child in ipairs(UI.Main:GetChildren()) do
    if child:IsA("Frame") then
        for _, sub in ipairs(child:GetChildren()) do
            if sub:IsA("ScrollingFrame") then
                for _, page in ipairs(child:GetChildren()) do
                    if page:IsA("ScrollingFrame") then
                        local box = page:FindFirstChildWhichIsA("TextBox", true)
                        if box and box.PlaceholderText == "Enter a configuration name..." then
                            SettingsPage = page
                            break
                        end
                    end
                end
            end
        end
        if SettingsPage then break end
    end
end

if SettingsPage then
    local TweenService = game:GetService("TweenService")
    local THEME = {
        Secondary = Color3.fromRGB(35, 35, 42),
        Tertiary  = Color3.fromRGB(45, 45, 55),
        Accent    = Color3.fromRGB(220, 50, 50),
        Text      = Color3.fromRGB(240, 240, 245),
    }
    local FONT     = Enum.Font.GothamMedium
    local FONTBOLD = Enum.Font.GothamBold

    local state = true
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 45)
    frame.BackgroundColor3 = THEME.Secondary
    frame.BorderSizePixel = 0
    frame.Parent = SettingsPage

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 12)
    pad.PaddingBottom = UDim.new(0, 12)
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -90, 1, 0)
    lbl.Font = FONT
    lbl.Text = "Auto Execute on Teleport"
    lbl.TextColor3 = THEME.Text
    lbl.TextSize = 19
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local switch = Instance.new("TextButton")
    switch.Size = UDim2.fromOffset(60, 30)
    switch.Position = UDim2.new(1, -60, 0.5, -15)
    switch.BackgroundColor3 = THEME.Accent
    switch.BorderSizePixel = 0
    switch.Text = ""
    switch.AutoButtonColor = false
    switch.Parent = frame

    local sCorner = Instance.new("UICorner")
    sCorner.CornerRadius = UDim.new(0, 15)
    sCorner.Parent = switch

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(21, 21)
    knob.Position = UDim2.new(1, -25, 0.5, -10)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = switch

    local kCorner = Instance.new("UICorner")
    kCorner.CornerRadius = UDim.new(0, 11)
    kCorner.Parent = knob

    local function tween(o, t, p)
        TweenService:Create(o,
            TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            p):Play()
    end

    switch.MouseButton1Click:Connect(function()
        state = not state
        KeepAutoExecute = state
        if not state then TeleportCheck = false end
        tween(switch, 0.15, {
            BackgroundColor3 = state and THEME.Accent or THEME.Tertiary
        })
        tween(knob, 0.15, {
            Position = state and UDim2.new(1, -25, 0.5, -10) or UDim2.fromOffset(5, 5)
        })
    end)
end

local CombatTab = UI.CreateTab("Combat🔫")
local PlayerTab = UI.CreateTab("Player👤")
local FarmTab   = UI.CreateTab("Farm⚡")

--==============================================
-- SERVIÇOS
--==============================================
local RunService   = game:GetService("RunService")
local Players      = game:GetService("Players")
local LocalPlayer  = Players.LocalPlayer
local Workspace    = game:GetService("Workspace")
local Camera       = Workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--==============================================
-- CONFIG
--==============================================
local Config = {
    InfiniteAmmo   = false,
    MagazineSize   = math.huge,
    NoSpread       = false,
    InstantReload  = false,
    ReloadTime     = 0,
    FastShoot      = false,
    FireRate       = math.huge,
    NoRecoil       = false,
    AutoFire       = false,
    Aimbot         = false,
}

local Settings = {
    AimbotOn           = false,
    ShowFOV            = true,
    TeamCheck          = true,
    LockRadius         = 100,
    FOVColor           = Color3.fromRGB(255, 255, 255),

    ESPOn              = false,
    OwnTeamColor       = Color3.fromRGB(0, 0, 255),
    OpponentTeamColor  = Color3.fromRGB(255, 0, 0),

    LoopSpeedOn        = false,
    LoopSpeedValue     = 16,
    LoopJumpOn         = false,
    LoopJumpValue      = 50,
}

local targetList = {
    {Name = "Head", Label = "Player"},
}

--==============================================
-- ESP
--==============================================
local createdESPs = {}

local function createESP(target)
    local player = Players:GetPlayerFromCharacter(target.Parent)

    if player == LocalPlayer or not player then
        return
    end

    local teamColor
    if player.Team == LocalPlayer.Team then
        teamColor = Settings.OwnTeamColor
    else
        teamColor = Settings.OpponentTeamColor
    end

    local ESPBillboard = Instance.new("BillboardGui")
    ESPBillboard.Name = "ESPBillboard"
    ESPBillboard.Adornee = target
    ESPBillboard.AlwaysOnTop = true
    ESPBillboard.Size = UDim2.new(0, 100, 0, 100)
    ESPBillboard.Parent = target

    table.insert(createdESPs, ESPBillboard)

    local ESPFrame = Instance.new("Frame")
    ESPFrame.Parent = ESPBillboard
    ESPFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    ESPFrame.BackgroundColor3 = teamColor
    ESPFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    ESPFrame.Size = UDim2.new(0, 5, 0, 5)

    local FrameUICorner = Instance.new("UICorner")
    FrameUICorner.CornerRadius = UDim.new(1, 0)
    FrameUICorner.Parent = ESPFrame

    local FrameUIGradient = Instance.new("UIGradient")
    FrameUIGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.5, 0.5, 0.5))
    FrameUIGradient.Rotation = 90
    FrameUIGradient.Parent = ESPFrame

    local FrameUIStroke = Instance.new("UIStroke")
    FrameUIStroke.Thickness = 2.5
    FrameUIStroke.Parent = ESPFrame

    local ESPLabel = Instance.new("TextLabel")
    ESPLabel.Parent = ESPBillboard
    ESPLabel.AnchorPoint = Vector2.new(0, 0.5)
    ESPLabel.BackgroundTransparency = 1
    ESPLabel.Position = UDim2.new(0, 0, 0.5, 12)
    ESPLabel.Size = UDim2.new(1, 0, 0.1, 0)
    ESPLabel.Text = player and player.Name or "Unknown Player"
    ESPLabel.TextColor3 = teamColor
    ESPLabel.TextScaled = true

    local TextUIStroke = Instance.new("UIStroke")
    TextUIStroke.Thickness = 2.5
    TextUIStroke.Parent = ESPLabel

    if target.Parent and target.Parent:FindFirstChild("Humanoid") then
        local humanoid = target.Parent:FindFirstChild("Humanoid")
        humanoid.Died:Connect(function()
            ESPBillboard:Destroy()
            for i, esp in ipairs(createdESPs) do
                if esp == ESPBillboard then
                    table.remove(createdESPs, i)
                    break
                end
            end
        end)
    end
end

local function removeAllESPs()
    for _, esp in ipairs(createdESPs) do
        esp:Destroy()
    end
    createdESPs = {}
end

local function findTarget(target, childName)
    if childName then
        return target:WaitForChild(childName)
    end
    return target
end

local function scanAndApplyESP()
    if not Settings.ESPOn then return end
    for _, object in ipairs(Workspace:GetDescendants()) do
        if object:IsA("BasePart") or object:IsA("Model") then
            for _, target in ipairs(targetList) do
                if object.Name == target.Name then
                    local targetObject = findTarget(object, target.ChildName)
                    if targetObject then
                        createESP(targetObject)
                    end
                end
            end
        end
    end
end

Workspace.DescendantAdded:Connect(function(descendant)
    if Settings.ESPOn and (descendant:IsA("BasePart") or descendant:IsA("Model")) then
        for _, target in ipairs(targetList) do
            if descendant.Name == target.Name then
                local targetObject = findTarget(descendant, target.ChildName)
                if targetObject then
                    createESP(targetObject)
                end
            end
        end
    end
end)

--==============================================
-- AIMBOT
--==============================================
local CachedTeammates = {}
local CachedEnemies = {}

local function UpdateTeamCaches()
    while true do
        local newTeammates = {}
        local newEnemies = {}

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local isAlly = false
                if LocalPlayer.Team and player.Team then
                    if LocalPlayer.Team == player.Team then
                        isAlly = true
                    end
                end

                if isAlly then
                    newTeammates[player] = true
                else
                    newEnemies[player] = true
                end
            end
        end

        CachedTeammates = newTeammates
        CachedEnemies = newEnemies
        task.wait(1.0)
    end
end

task.spawn(UpdateTeamCaches)

local AimbotSettings = {
    FOV = Settings.LockRadius,
    AimPart = "Head",
    Smoothness = 0.2,
}

local function IsValidTarget(player)
    if not CachedEnemies[player] then return false end
    if not player.Character then return false end

    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    local targetPart = player.Character:FindFirstChild(AimbotSettings.AimPart)

    if not humanoid or humanoid.Health <= 0 then return false end
    if not targetPart then return false end

    local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
    if not onScreen then return false end

    local mousePos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
    local maxFOVRadius = (Camera.ViewportSize.X / 2) * (AimbotSettings.FOV / 90)

    if screenDist > maxFOVRadius then return false end

    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin)

    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    raycastParams.IgnoreWater = true

    local raycastResult = Workspace:Raycast(origin, direction, raycastParams)
    if raycastResult then
        local hitInstance = raycastResult.Instance
        if not hitInstance:IsDescendantOf(targetPart.Parent) then
            return false
        end
    end

    return true
end

RunService.RenderStepped:Connect(function()
    if not Config.Aimbot then return end

    local bestTarget = nil
    local shortestDist = math.huge

    for player, _ in pairs(CachedEnemies) do
        if IsValidTarget(player) then
            local targetPart = player.Character[AimbotSettings.AimPart]
            local screenPos = Camera:WorldToViewportPoint(targetPart.Position)
            local mousePos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude

            if dist < shortestDist then
                shortestDist = dist
                bestTarget = player
            end
        end
    end

    if bestTarget and bestTarget.Character then
        local targetPart = bestTarget.Character:FindFirstChild(AimbotSettings.AimPart)
        if targetPart then
            local targetCFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, AimbotSettings.Smoothness)
        end
    end
end)

--==============================================
-- MODS DE ARMA
--==============================================
local MODDED = {
    InfiniteAmmo   = function() return { magazineSize = Config.MagazineSize, _ammo = Config.MagazineSize } end,
    NoSpread       = function() return { spread = 0, spreadADS = 0 } end,
    InstantReload  = function() return { reloadTime = Config.ReloadTime } end,
    FastShoot      = function() return { rateOfFire = Config.FireRate } end,
    NoRecoil       = function() return { recoilMax = Vector2.new(0, 0), recoilMin = Vector2.new(0, 0) } end,
    AutoFire       = function() return { fireMode = "Auto" } end,
}

local OriginalValues = setmetatable({}, { __mode = "k" })

local function ensureBackup(tool)
    if not OriginalValues[tool] then OriginalValues[tool] = {} end
    return OriginalValues[tool]
end

local function backupAttribute(tool, attr)
    local backup = ensureBackup(tool)
    if backup[attr] == nil then
        local ok, value = pcall(function() return tool:GetAttribute(attr) end)
        if ok then backup[attr] = value end
    end
end

local function restoreAttribute(tool, attr)
    local backup = OriginalValues[tool]
    if not backup or backup[attr] == nil then return end
    pcall(function() tool:SetAttribute(attr, backup[attr]) end)
    backup[attr] = nil
end

local function applyMod(tool, key)
    local modFn = MODDED[key]
    if not modFn then return end
    local mods = modFn()
    for attr, value in pairs(mods) do
        backupAttribute(tool, attr)
        pcall(function() tool:SetAttribute(attr, value) end)
    end
end

local function restoreMod(tool, key)
    local modFn = MODDED[key]
    if not modFn then return end
    local mods = modFn()
    for attr, _ in pairs(mods) do restoreAttribute(tool, attr) end
end

local function refreshTool(tool)
    if not tool or not tool:IsA("Tool") then return end
    for key, enabled in pairs(Config) do
        if MODDED[key] then
            if enabled then applyMod(tool, key) else restoreMod(tool, key) end
        end
    end
end

local function refreshAllTools()
    local char = LocalPlayer.Character
    if char then
        for _, obj in ipairs(char:GetChildren()) do
            if obj:IsA("Tool") then refreshTool(obj) end
        end
    end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        for _, obj in ipairs(bp:GetChildren()) do
            if obj:IsA("Tool") then refreshTool(obj) end
        end
    end
end

local function resetCharacter()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.Health = 0 end) end
end

local function setupCharacter(character)
    for _, obj in ipairs(character:GetChildren()) do
        if obj:IsA("Tool") then refreshTool(obj) end
    end
    character.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then refreshTool(child) end
    end)
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        for _, obj in ipairs(bp:GetChildren()) do
            if obj:IsA("Tool") then refreshTool(obj) end
        end
        bp.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then refreshTool(child) end
        end)
    end
end

if LocalPlayer.Character then setupCharacter(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(setupCharacter)

--==============================================
-- LOOP SPEED & LOOP JUMP POWER
--==============================================
task.spawn(function()
    while true do
        local char = LocalPlayer.Character
        if char then
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if humanoid then
                if Settings.LoopSpeedOn then
                    humanoid.WalkSpeed = Settings.LoopSpeedValue
                end
                if Settings.LoopJumpOn then
                    humanoid.JumpPower = Settings.LoopJumpValue
                    humanoid.UseJumpPower = true
                end
            end
        end
        task.wait(0.1)
    end
end)

--==============================================
-- HITBOXES (somem ao morrer, voltam ao respawnar)
--==============================================
local HitboxEnabled = false
local HITBOX_SIZE = 25
local HITBOX_TRANSPARENCY = 1

local OriginalHeadProps = {}
local DeathConnections = {}

local function saveHeadOriginal(head)
    if not OriginalHeadProps[head] then
        OriginalHeadProps[head] = {
            Size = head.Size,
            Transparency = head.Transparency,
            CanCollide = head.CanCollide,
            Massless = head.Massless,
        }
    end
end

local function applyHeadHitbox(head)
    if not head or not head.Parent then return end
    saveHeadOriginal(head)
    pcall(function()
        head.Size = Vector3.new(HITBOX_SIZE, HITBOX_SIZE, HITBOX_SIZE)
        head.Transparency = HITBOX_TRANSPARENCY
        head.CanCollide = false
        head.Massless = true
    end)
end

local function restoreHead(head)
    local props = OriginalHeadProps[head]
    if not props then return end
    if head and head.Parent then
        pcall(function()
            head.Size = props.Size
            head.Transparency = props.Transparency
            head.CanCollide = props.CanCollide
            head.Massless = props.Massless
        end)
    end
end

local function restoreAllHeads()
    for head, _ in pairs(OriginalHeadProps) do
        restoreHead(head)
    end
    OriginalHeadProps = {}
    for _, conn in pairs(DeathConnections) do
        pcall(function() conn:Disconnect() end)
    end
    DeathConnections = {}
end

local function applyAllHitboxes()
    if not HitboxEnabled then return end

    for _, model in ipairs(Workspace:GetDescendants()) do
        if model:IsA("Model") then
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local head = model:FindFirstChild("Head")
            if humanoid and head and model ~= LocalPlayer.Character then
                if humanoid.Health > 0 then
                    applyHeadHitbox(head)

                    if not DeathConnections[humanoid] then
                        DeathConnections[humanoid] = humanoid.Died:Connect(function()
                            restoreHead(head)
                        end)
                    end
                else
                    restoreHead(head)
                end
            end
        end
    end
end

Workspace.DescendantAdded:Connect(function(descendant)
    if not HitboxEnabled then return end
    if descendant:IsA("Model") then
        local humanoid = descendant:FindFirstChildOfClass("Humanoid")
        local head = descendant:FindFirstChild("Head")
        if humanoid and head and descendant ~= LocalPlayer.Character then
            if humanoid.Health > 0 then
                applyHeadHitbox(head)
                if not DeathConnections[humanoid] then
                    DeathConnections[humanoid] = humanoid.Died:Connect(function()
                        restoreHead(head)
                    end)
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if HitboxEnabled then
            applyAllHitboxes()
        end
    end
end)

--==============================================
-- TOGGLES - COMBAT
--==============================================
CombatTab.AddToggle("ESP", false, function(Value)
    Settings.ESPOn = Value
    if Value then
        scanAndApplyESP()
    else
        removeAllESPs()
    end
end)

CombatTab.AddToggle("Aimbot", false, function(Value)
    Config.Aimbot = Value
end)

CombatTab.AddToggle("Hitboxes", false, function(Value)
    HitboxEnabled = Value
    if Value then
        applyAllHitboxes()
    else
        restoreAllHeads()
    end
end)

CombatTab.AddToggle("Infinite Ammo", false, function(Value)
    Config.InfiniteAmmo = Value
    refreshAllTools()
end)

CombatTab.AddInput("Magazine Size", "inf", function(Value)
    local num = tonumber(Value)
    if num and num > 0 then
        Config.MagazineSize = num
    else
        Config.MagazineSize = math.huge
    end
    if Config.InfiniteAmmo then
        refreshAllTools()
    end
end)

CombatTab.AddToggle("Instant Reload", false, function(Value)
    Config.InstantReload = Value
    refreshAllTools()
end)

CombatTab.AddInput("Reload Time", "0", function(Value)
    local num = tonumber(Value)
    if num and num >= 0 then
        Config.ReloadTime = num
    else
        Config.ReloadTime = 0
    end
    if Config.InstantReload then
        refreshAllTools()
    end
end)

CombatTab.AddToggle("No Spread", false, function(Value) Config.NoSpread = Value; refreshAllTools() end)
CombatTab.AddToggle("No Recoil", false, function(Value) Config.NoRecoil = Value; refreshAllTools() end)

CombatTab.AddToggle("Fast Shoot", false, function(Value)
    Config.FastShoot = Value
    refreshAllTools()
end)

CombatTab.AddInput("Fire Rate", "inf", function(Value)
    local num = tonumber(Value)
    if num and num > 0 then
        Config.FireRate = num
    else
        Config.FireRate = math.huge
    end
    if Config.FastShoot then
        refreshAllTools()
    end
end)

CombatTab.AddToggle("Auto Fire", false, function(Value)
    Config.AutoFire = Value
    refreshAllTools()
    resetCharacter()
end)

--==============================================
-- TOGGLES - PLAYER
--==============================================
PlayerTab.AddToggle("Loop Speed", false, function(Value)
    Settings.LoopSpeedOn = Value
end)

PlayerTab.AddInput("Speed Value", "16", function(Value)
    local num = tonumber(Value)
    if num then
        Settings.LoopSpeedValue = num
    end
end)

PlayerTab.AddToggle("Loop Jump Power", false, function(Value)
    Settings.LoopJumpOn = Value
end)

PlayerTab.AddInput("Jump Power Value", "50", function(Value)
    local num = tonumber(Value)
    if num then
        Settings.LoopJumpValue = num
    end
end)

--==============================================
-- CUSTOM DAMAGE
--==============================================
local CustomDamageIcon = false
local DamageIcon = ""
local DamageRGB = Color3.fromRGB(255, 0, 0)

local damageFolder = nil
pcall(function()
    damageFolder = LocalPlayer.PlayerGui
        :WaitForChild("Universal", 10)
        :WaitForChild("DamageNumbers", 10)
end)

if damageFolder then
    local monitoredLabels = {}

    local function applyDamageStyle(obj)
        if not obj:IsA("TextLabel") then return end
        if CustomDamageIcon then
            obj.Text = DamageIcon
            obj.TextColor3 = DamageRGB
        end
    end

    local function replaceDamageText(obj)
        if not obj:IsA("TextLabel") then return end
        if monitoredLabels[obj] then return end
        monitoredLabels[obj] = true
        applyDamageStyle(obj)
        obj:GetPropertyChangedSignal("Text"):Connect(function()
            if CustomDamageIcon and obj.Text ~= DamageIcon then obj.Text = DamageIcon end
        end)
        obj:GetPropertyChangedSignal("TextColor3"):Connect(function()
            if CustomDamageIcon and obj.TextColor3 ~= DamageRGB then obj.TextColor3 = DamageRGB end
        end)
    end

    for _, obj in ipairs(damageFolder:GetDescendants()) do replaceDamageText(obj) end
    damageFolder.DescendantAdded:Connect(replaceDamageText)

    CombatTab.AddToggle("Custom Damage", false, function(Value)
        CustomDamageIcon = Value
        if Value then
            for _, obj in ipairs(damageFolder:GetDescendants()) do
                replaceDamageText(obj)
                applyDamageStyle(obj)
            end
        end
    end)

    CombatTab.AddInput("Custom Damage Value", "Text/Emoji", function(Value)
        DamageIcon = Value
        if CustomDamageIcon then
            for _, obj in ipairs(damageFolder:GetDescendants()) do applyDamageStyle(obj) end
        end
    end)

    CombatTab.AddInput("Custom Damage RGB", "255, 0, 0", function(Value)
        local r, g, b = Value:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
        r, g, b = tonumber(r), tonumber(g), tonumber(b)
        if r and g and b and r <= 255 and g <= 255 and b <= 255 then
            DamageRGB = Color3.fromRGB(r, g, b)
            if CustomDamageIcon then
                for _, obj in ipairs(damageFolder:GetDescendants()) do applyDamageStyle(obj) end
            end
        end
    end)
end

PlayerTab.AddButton("Fly GUI", function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/SpooferedGuy/Fly-Gui/main/fly-gui.lua"))()
end)

--==============================================
-- FARM ⚡ — KILL TARGET + KILL BOTS + KILL PLAYERS
--           + AFK KILL TARGET + AFK KILL BOTS + AFK KILL PLAYERS
--==============================================
local KillTargetActive    = false
local KillBotsActive      = false
local KillPlayersActive   = false

local AfkKillTargetActive = false
local AfkBotsActive       = false
local AfkPlayersActive    = false

local AutoRespawnActive   = false

local KillTargetThread    = nil
local KillBotsThread      = nil
local KillPlayersThread   = nil

local AfkKillTargetThread = nil
local AfkBotsThread       = nil
local AfkPlayersThread    = nil

local AutoRespawnThread   = nil

-- ==========================================
-- RETORNA A ARMA CUSTOMIZADA EQUIPADA
-- ==========================================
local function getEquippedGun(character)
    if not character then return nil end

    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") and child.Name:match("^" .. LocalPlayer.Name .. "CustomGun_%d+$") then
            return child
        end
    end

    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then
            return child
        end
    end

    return nil
end

-- ==========================================
-- COLETA DE ALVOS
-- ==========================================
local function getTargetNPCs()
    local list = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name == "Target" then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                table.insert(list, hum)
            end
        end
    end
    return list
end

local function getBotTargets()
    local list = {}
    local myTeam = LocalPlayer.Team

    local serverBots = Workspace:FindFirstChild("ServerBots")
    if serverBots then
        for _, bot in ipairs(serverBots:GetChildren()) do
            local hum = bot:FindFirstChildOfClass("Humanoid")
            local botTeam = bot:GetAttribute("BotTeam")
            if hum and hum.Health > 0 and (botTeam == nil or botTeam ~= myTeam) then
                table.insert(list, hum)
            end
        end
    end

    return list
end

local function getPlayerTargets()
    local list = {}
    local myTeam = LocalPlayer.Team

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Team ~= myTeam then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                table.insert(list, hum)
            end
        end
    end

    return list
end

-- ==========================================
-- FUNÇÃO GENÉRICA DE ATIRAR EM ALVOS (toggles normais)
-- ==========================================
local function shootAtTargets(getTargetsFn, isActiveFn, threadRef)
    local events = ReplicatedStorage:WaitForChild("Events")
    local shoot = events:WaitForChild("Shoot")

    while isActiveFn() do
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local gun = getEquippedGun(char)

        if hrp and gun then
            local targets = getTargetsFn()
            for _, target in ipairs(targets) do
                if target and target.Parent and target.Health > 0 then
                    pcall(function()
                        shoot:FireServer(unpack({
                            tick(), gun, hrp.CFrame, true,
                            { ["1"] = { target, false, true, 240 } },
                        }))
                    end)
                end
            end
        end

        task.wait(0.05)
    end

    threadRef[1] = nil
end

-- ==========================================
-- KILL TARGET
-- ==========================================
FarmTab.AddToggle("Kill Target", false, function(Value)
    KillTargetActive = Value
    if Value then
        if not KillTargetThread then
            KillTargetThread = task.spawn(function()
                shootAtTargets(getTargetNPCs, function() return KillTargetActive end, { nil })
                KillTargetThread = nil
            end)
        end
    else
        if KillTargetThread then
            pcall(task.cancel, KillTargetThread)
            KillTargetThread = nil
        end
    end
end)

-- ==========================================
-- KILL BOTS
-- ==========================================
FarmTab.AddToggle("Kill Bots", false, function(Value)
    KillBotsActive = Value
    if Value then
        if not KillBotsThread then
            KillBotsThread = task.spawn(function()
                shootAtTargets(getBotTargets, function() return KillBotsActive end, { nil })
                KillBotsThread = nil
            end)
        end
    else
        if KillBotsThread then
            pcall(task.cancel, KillBotsThread)
            KillBotsThread = nil
        end
    end
end)

-- ==========================================
-- KILL PLAYERS
-- ==========================================
FarmTab.AddToggle("Kill Players", false, function(Value)
    KillPlayersActive = Value
    if Value then
        if not KillPlayersThread then
            KillPlayersThread = task.spawn(function()
                shootAtTargets(getPlayerTargets, function() return KillPlayersActive end, { nil })
                KillPlayersThread = nil
            end)
        end
    else
        if KillPlayersThread then
            pcall(task.cancel, KillPlayersThread)
            KillPlayersThread = nil
        end
    end
end)

-- ==========================================
-- AFK KILL — ENGINE COMPARTILHADA
-- --------------------------------------------------------------
-- Todos os AFK Kill (Target / Bots / Players) compartilham a MESMA
-- "engine" de movimentação (gravidade 0, collision disable, approach,
-- retorno ao spawn). Cada toggle registra sua própria função de coleta
-- de alvos e seu próprio estado. A engine roda enquanto houver pelo
-- menos 1 AFK ativo. Isso evita conflitos quando vários estão ligados.
-- ==========================================

-- Registro dos modos AFK ativos: chave = nome, valor = { active = bool, getTargets = fn }
local AfkModes = {
    Target  = { active = false, getTargets = getTargetNPCs },
    Bots    = { active = false, getTargets = getBotTargets },
    Players = { active = false, getTargets = getPlayerTargets },
}

local afkEngineThread = nil
local afkEngineRunning = false

local function anyAfkActive()
    for _, mode in pairs(AfkModes) do
        if mode.active then return true end
    end
    return false
end

local function collectAllAfkTargets()
    -- Junta os alvos de todos os modos AFK ativos, sem duplicar
    local seen = {}
    local list = {}
    for _, mode in pairs(AfkModes) do
        if mode.active then
            for _, hum in ipairs(mode.getTargets()) do
                if hum and not seen[hum] then
                    seen[hum] = true
                    table.insert(list, hum)
                end
            end
        end
    end
    return list
end

local function startAfkEngine()
    if afkEngineRunning then return end
    afkEngineRunning = true

    afkEngineThread = task.spawn(function()
        local events = ReplicatedStorage:WaitForChild("Events")
        local shoot = events:WaitForChild("Shoot")

        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local gun = getEquippedGun(character)
        local hrp = character:WaitForChild("HumanoidRootPart")
        local originalGravity = Workspace.Gravity

        local function disablePartCollision(part)
            if not part or not part:IsA("BasePart") then return end
            if part:IsDescendantOf(character) then return end
            local parentModel = part.Parent
            if not parentModel or not parentModel:IsA("Model") then return end
            if not parentModel:FindFirstChildOfClass("Humanoid") then return end
            local canCollide = part.CanCollide
            if not canCollide then return end
            part.CanCollide = false
            task.delay(10, function()
                if part and part:IsDescendantOf(Workspace) then
                    part.CanCollide = canCollide
                end
            end)
        end

        hrp.Touched:Connect(function(part)
            if afkEngineRunning then disablePartCollision(part) end
        end)

        local function approachNearest(enemies)
            local nearestRoot, nearestDist = nil, math.huge
            for _, hum in ipairs(enemies) do
                local root = hum.Parent and hum.Parent:FindFirstChild("HumanoidRootPart")
                if root then
                    local d = (root.Position - hrp.Position).Magnitude
                    if d < nearestDist then
                        nearestRoot = root
                        nearestDist = d
                    end
                end
            end

            if not nearestRoot then return end

            while (hrp.Position - nearestRoot.Position).Magnitude > 140 do
                if not afkEngineRunning then return end
                local v5 = hrp.Position + (nearestRoot.Position - hrp.Position).Unit * 8
                local vector = Vector3.new(v5.X, nearestRoot.Position.Y - 75, v5.Z)
                hrp.CFrame = CFrame.new(vector)
                hrp.Velocity = Vector3.new(0, -3, 0)
                hrp.RotVelocity = Vector3.zero
                task.wait(0.125)
                if not nearestRoot or not nearestRoot.Parent then return end
            end
        end

        Workspace.Gravity = 0
        while afkEngineRunning do
            character = LocalPlayer.Character or character
            gun = getEquippedGun(character) or gun
            local currentHrp = character and character:FindFirstChild("HumanoidRootPart")
            if currentHrp then hrp = currentHrp end

            if not anyAfkActive() then
                break
            end

            local enemies = collectAllAfkTargets()

            if #enemies == 0 then
                task.wait(0.1)
            else
                approachNearest(enemies)

                for _, target in ipairs(enemies) do
                    if target and target.Parent and target.Health > 0 and gun and hrp then
                        pcall(function()
                            shoot:FireServer(unpack({
                                tick(), gun, hrp.CFrame, true,
                                { ["1"] = { target, false, true, 240 } },
                            }))
                        end)
                    end
                end

                task.wait(0.05)
            end
        end

        Workspace.Gravity = originalGravity

        -- Retorno ao spawn (apenas se o personagem ainda existir)
        if LocalPlayer.Team and hrp and hrp.Parent then
            local spawnLocations = Workspace:FindFirstChild("SpawnLocations")
            local teamFolder = spawnLocations and spawnLocations:FindFirstChild(LocalPlayer.Team.Name)
            if teamFolder then
                local best, bestDist = nil, math.huge
                for _, v in ipairs(teamFolder:GetChildren()) do
                    if v.Name == "SpawnLocation" and v:IsA("BasePart") then
                        local d = (v.Position - hrp.Position).Magnitude
                        if d < bestDist then
                            best = v
                            bestDist = d
                        end
                    end
                end
                if best then
                    while (hrp.Position - best.Position).Magnitude > 30 do
                        if not hrp or not hrp.Parent then break end
                        local v7 = hrp.Position + (best.Position - hrp.Position).Unit * 8
                        local vec = Vector3.new(v7.X, best.Position.Y + 5, v7.Z)
                        hrp.CFrame = CFrame.new(vec)
                        hrp.Velocity = Vector3.zero
                        hrp.RotVelocity = Vector3.zero
                        task.wait(0.15)
                    end
                    local y = hrp.Position.Y
                    local targetY = best.Position.Y + 5
                    while y < targetY do
                        y = math.min(y + 0.5, targetY)
                        hrp.CFrame = CFrame.new(Vector3.new(hrp.Position.X, y, hrp.Position.Z))
                        hrp.Velocity = Vector3.zero
                        hrp.RotVelocity = Vector3.zero
                        task.wait(0.05)
                    end
                end
            end
            local h = character and character:FindFirstChildOfClass("Humanoid")
            if h then
                pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
        end

        afkEngineRunning = false
        afkEngineThread = nil
    end)
end

local function stopAfkEngine()
    afkEngineRunning = false
    if afkEngineThread then
        pcall(task.cancel, afkEngineThread)
        afkEngineThread = nil
    end
    pcall(function() Workspace.Gravity = 196.2 end)
end

-- ==========================================
-- AFK KILL TARGET
-- ==========================================
FarmTab.AddToggle("AFK Kill Target", false, function(Value)
    AfkModes.Target.active = Value
    if Value then
        startAfkEngine()
    else
        if not anyAfkActive() then
            stopAfkEngine()
        end
    end
end)

-- ==========================================
-- AFK KILL BOTS
-- ==========================================
FarmTab.AddToggle("AFK Kill Bots", false, function(Value)
    AfkModes.Bots.active = Value
    if Value then
        startAfkEngine()
    else
        if not anyAfkActive() then
            stopAfkEngine()
        end
    end
end)

-- ==========================================
-- AFK KILL PLAYERS
-- ==========================================
FarmTab.AddToggle("AFK Kill Players", false, function(Value)
    AfkModes.Players.active = Value
    if Value then
        startAfkEngine()
    else
        if not anyAfkActive() then
            stopAfkEngine()
        end
    end
end)

-- ==========================================
-- AUTO RESPAWN (morreu ou está no lobby)
-- ==========================================
local function isInLobby()
    local char = LocalPlayer.Character
    if not char then return true end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return true end

    if not getEquippedGun(char) then
        return true
    end

    return false
end

local function requestSpawn()
    pcall(function()
        ReplicatedStorage.Events.RequestSpawn:InvokeServer()
    end)
end

local function startAutoRespawn()
    if AutoRespawnThread then return end
    AutoRespawnActive = true

    AutoRespawnThread = task.spawn(function()
        while AutoRespawnActive do
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if hum and hum.Health <= 0 then
                requestSpawn()
                task.wait(1.5)
            elseif isInLobby() then
                requestSpawn()
                task.wait(1.5)
            else
                task.wait(0.5)
            end
        end

        AutoRespawnThread = nil
    end)
end

local function stopAutoRespawn()
    AutoRespawnActive = false
    if AutoRespawnThread then
        task.cancel(AutoRespawnThread)
        AutoRespawnThread = nil
    end
end

FarmTab.AddToggle("Auto Respawn", false, function(Value)
    if Value then
        startAutoRespawn()
    else
        stopAutoRespawn()
    end
end)

--==============================================
-- CHARACTER RESPAWN — reanexa engine AFK se necessário
--==============================================
LocalPlayer.CharacterAdded:Connect(function(newChar)
    task.wait(0.5)
    if anyAfkActive() then
        -- Se a engine ainda está rodando, ela mesma captura o novo HRP.
        -- Só precisamos reiniciar se por algum motivo ela parou.
        if not afkEngineRunning then
            startAfkEngine()
        end
    end
end)