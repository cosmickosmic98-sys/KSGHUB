local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "KSG HUB",
   Icon = 0,
   LoadingTitle = nil,
   LoadingSubtitle = nil,
   ShowText = "Rafa",
   Theme = "Dark",
   ToggleUIKeybind = "K",
   DisableRayfieldPrompts = true,
   DisableBuildWarnings = true,
   ConfigurationSaving = {
      Enabled = false,
      FolderName = "LazixRobloxx",
      FileName = "Ksg script"
   },
   KeySystem = false,
   KeySettings = {
      Title = "Lazix Keys",
      Subtitle = "Key System",
      Note = "No method of obtaining the key is provided",
      FileName = "Lazix Key",
      SaveKey = true,
      GrabKeyFromSite = false,
      Key = {"LazixPlaystyle"}
   }
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- ============================================================
-- NOTIFICATION CONTROL
-- ============================================================
local notificationsDisabled = false
local originalRayfieldNotify = Rayfield.Notify
Rayfield.Notify = function(self, ...)
    if notificationsDisabled then return end
    return originalRayfieldNotify(self, ...)
end

local function applyNotificationBlock()
    local containers = { CoreGui, player:WaitForChild("PlayerGui") }
    for _, parent in ipairs(containers) do
        for _, obj in ipairs(parent:GetDescendants()) do
            if obj:IsA("ScreenGui") and (
                obj.Name:lower():find("rayfield") or
                obj.Name:lower():find("toast") or
                obj.Name:lower():find("notification")
            ) then
                if obj.Name:lower():find("toast") or obj.Name:lower():find("notification") then
                    obj.Enabled = not notificationsDisabled
                end
            end
        end
    end
end

-- ============================================================
-- THEME / COLOR SYSTEM (ModifyTheme – hover też działa)
-- ============================================================
local currentThemeName = "Gray"
local currentCustomColor = ""

local THEMES = {
    Gray       = { bg = Color3.fromRGB(26, 27, 34), panel = Color3.fromRGB(36, 37, 46), button = Color3.fromRGB(48, 49, 60), accent = Color3.fromRGB(120, 122, 135), text = Color3.fromRGB(235, 235, 240) },
    Amethyst   = { bg = Color3.fromRGB(24, 18, 44), panel = Color3.fromRGB(36, 28, 62), button = Color3.fromRGB(52, 40, 86), accent = Color3.fromRGB(138, 43, 226), text = Color3.fromRGB(240, 235, 255) },
    Ocean      = { bg = Color3.fromRGB(14, 24, 40), panel = Color3.fromRGB(22, 36, 58), button = Color3.fromRGB(32, 52, 82), accent = Color3.fromRGB(0, 119, 255), text = Color3.fromRGB(230, 240, 255) },
    Emerald    = { bg = Color3.fromRGB(12, 28, 22), panel = Color3.fromRGB(20, 42, 34), button = Color3.fromRGB(30, 60, 48), accent = Color3.fromRGB(0, 180, 120), text = Color3.fromRGB(225, 250, 240) },
    Crimson    = { bg = Color3.fromRGB(32, 14, 18), panel = Color3.fromRGB(48, 22, 28), button = Color3.fromRGB(68, 30, 38), accent = Color3.fromRGB(220, 40, 60), text = Color3.fromRGB(255, 230, 235) },
    Sunset     = { bg = Color3.fromRGB(48, 20, 8), panel = Color3.fromRGB(70, 32, 14), button = Color3.fromRGB(96, 44, 20), accent = Color3.fromRGB(255, 90, 20), text = Color3.fromRGB(255, 235, 220) },
    Rose       = { bg = Color3.fromRGB(36, 14, 24), panel = Color3.fromRGB(54, 22, 36), button = Color3.fromRGB(76, 30, 50), accent = Color3.fromRGB(255, 80, 140), text = Color3.fromRGB(255, 230, 240) },
    Midnight   = { bg = Color3.fromRGB(10, 10, 22), panel = Color3.fromRGB(18, 18, 36), button = Color3.fromRGB(28, 28, 52), accent = Color3.fromRGB(60, 60, 120), text = Color3.fromRGB(225, 225, 245) },
    Forest     = { bg = Color3.fromRGB(12, 24, 14), panel = Color3.fromRGB(20, 36, 24), button = Color3.fromRGB(30, 52, 36), accent = Color3.fromRGB(40, 140, 60), text = Color3.fromRGB(225, 245, 230) },
    Gold       = { bg = Color3.fromRGB(34, 30, 10), panel = Color3.fromRGB(50, 44, 16), button = Color3.fromRGB(70, 60, 24), accent = Color3.fromRGB(255, 200, 40), text = Color3.fromRGB(255, 250, 225) },
    Ice        = { bg = Color3.fromRGB(12, 24, 32), panel = Color3.fromRGB(20, 38, 50), button = Color3.fromRGB(30, 54, 70), accent = Color3.fromRGB(120, 220, 255), text = Color3.fromRGB(230, 250, 255) },
    Monochrome = { bg = Color3.fromRGB(20, 20, 20), panel = Color3.fromRGB(32, 32, 32), button = Color3.fromRGB(44, 44, 44), accent = Color3.fromRGB(160, 160, 160), text = Color3.fromRGB(235, 235, 235) },
    Lavender   = { bg = Color3.fromRGB(38, 34, 58), panel = Color3.fromRGB(52, 46, 78), button = Color3.fromRGB(70, 62, 104), accent = Color3.fromRGB(200, 160, 255), text = Color3.fromRGB(245, 240, 255) },
    Neon       = { bg = Color3.fromRGB(8, 20, 16), panel = Color3.fromRGB(14, 32, 26), button = Color3.fromRGB(22, 48, 40), accent = Color3.fromRGB(0, 255, 180), text = Color3.fromRGB(220, 255, 245) },
    Dark       = { bg = Color3.fromRGB(8, 8, 8), panel = Color3.fromRGB(18, 18, 18), button = Color3.fromRGB(28, 28, 28), accent = Color3.fromRGB(70, 70, 70), text = Color3.fromRGB(220, 220, 220) },
}

local function getPalette(themeName, customHex)
    local t = THEMES[themeName] or THEMES.Gray
    if customHex and customHex ~= "" then
        local ok, c = pcall(function() return Color3.fromHex(customHex) end)
        if ok and c then
            return { bg = Color3.fromRGB(20,20,24), panel = Color3.fromRGB(32,32,38), button = Color3.fromRGB(44,44,52), accent = c, text = Color3.fromRGB(240,240,245) }
        end
    end
    return t
end

local function modifyTheme(p)
    local accent = p.accent
    local accentDark = accent:Lerp(Color3.new(0,0,0), 0.35)
    local accentLight = accent:Lerp(Color3.new(1,1,1), 0.35)
    local pairsList = {
        {"Background", p.bg},
        {"SecondaryBackground", p.panel},
        {"Button", p.button},
        {"ButtonHover", p.accent},
        {"Tab", p.panel},
        {"TabActive", p.accent},
        {"Text", p.text},
        {"Placeholder", p.text},
        {"Accent", accent},
        {"AccentDark", accentDark},
        {"AccentLight", accentLight},
        {"Toggle", accent},
        {"Slider", accent},
        {"Dropdown", p.button},
        {"Input", p.panel},
        {"Notification", p.panel},
        {"Tooltip", p.panel},
        {"Border", p.panel},
        {"ScrollBar", p.accent},
        {"SecondaryText", p.text},
    }
    for _, pair in ipairs(pairsList) do
        pcall(function()
            Rayfield:ModifyTheme({ { pair[1], pair[2] } })
        end)
    end
end

local function applyTheme(themeName, customHex)
    local p = getPalette(themeName, customHex)
    pcall(function() Rayfield:SetTheme("Dark") end)
    modifyTheme(p)
end

-- ============================================================
-- RESIZE ZA KRAWĘDŹ (bez góry)
-- ============================================================
local MIN_W, MIN_H = 480, 320
local MAX_W, MAX_H = 1600, 1000
local currentW, currentH = 600, 420

local function clampWindowSize(w, h)
    return math.clamp(w, MIN_W, MAX_W), math.clamp(h, MIN_H, MAX_H)
end

local rayfieldGui = nil
local function findRayfieldGui()
    local containers = { CoreGui, player:WaitForChild("PlayerGui") }
    for _, parent in ipairs(containers) do
        for _, obj in ipairs(parent:GetChildren()) do
            if obj:IsA("ScreenGui") and obj.Name:lower():find("rayfield") then
                return obj
            end
        end
    end
    return nil
end

local function findMainFrame()
    rayfieldGui = rayfieldGui or findRayfieldGui()
    if not rayfieldGui then return nil end
    for _, obj in ipairs(rayfieldGui:GetDescendants()) do
        if obj:IsA("Frame") and (obj.Name:lower():find("main") or obj.Name:lower():find("root")) then
            return obj
        end
    end
    return nil
end

local function applyWindowSize(w, h)
    currentW, currentH = clampWindowSize(w, h)
    local frame = findMainFrame()
    if frame then
        pcall(function() frame.Size = UDim2.new(0, currentW, 0, currentH) end)
    end
end

local resizeStripsInstalled = false
local function installEdgeResize()
    if resizeStripsInstalled then return end
    local frame = findMainFrame()
    if not frame then return end
    resizeStripsInstalled = true

    local stripThickness = 6
    local sides = {
        { name = "LeftEdge",  size = UDim2.new(0, stripThickness, 1, 0), pos = UDim2.new(0, 0, 0, 0), dirX = -1, dirY = 0 },
        { name = "RightEdge", size = UDim2.new(0, stripThickness, 1, 0), pos = UDim2.new(1, -stripThickness, 0, 0), dirX = 1, dirY = 0 },
        { name = "BottomEdge",size = UDim2.new(1, 0, 0, stripThickness), pos = UDim2.new(0, 0, 1, -stripThickness), dirX = 0, dirY = 1 },
    }

    for _, s in ipairs(sides) do
        local strip = Instance.new("Frame")
        strip.Name = "KSG_" .. s.name
        strip.Size = s.size
        strip.Position = s.pos
        strip.BackgroundTransparency = 1
        strip.Active = true
        strip.Parent = frame

        local dragging = false
        local startMouse, startSize
        strip.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                startMouse = input.Position
                startSize = frame.AbsoluteSize
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - startMouse
                local newW = startSize.X + delta.X * s.dirX
                local newH = startSize.Y + delta.Y * s.dirY
                applyWindowSize(newW, newH)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end
end

-- ============================================================
-- BRANDING
-- ============================================================
local function replaceBranding()
    local containers = { CoreGui, player:WaitForChild("PlayerGui") }
    for _, parent in ipairs(containers) do
        for _, obj in ipairs(parent:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                pcall(function()
                    if obj.Text == "button" then
                        obj.Text = ""
                    elseif obj.Text:lower():find("rayfield") then
                        obj.Text = "Rafa"
                    end
                end)
            end
            if obj.Name:lower():find("rayfield") then
                if obj:IsA("TextLabel") then
                    pcall(function() obj.Text = "Rafa" end)
                elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                    pcall(function() obj.Image = "" end)
                elseif obj:IsA("Frame") then
                    pcall(function() obj.Visible = false end)
                end
            end
        end
    end
end

-- ============================================================
-- CONFIG SYSTEM
-- ============================================================
local CONFIG_FOLDER = "KSG_HUB"
local slotNames = { "Slot 1", "Slot 2", "Slot 3" }
local selectedSlot = 1
local configName = "My Config"
local slotDropdownRef = nil
local UI_ELEMENTS = {}

local function storeElement(flag, element)
    UI_ELEMENTS[flag] = element
end

local function findTextBox(obj)
    if typeof(obj) == "Instance" then
        if obj:IsA("TextBox") then return obj end
        return obj:FindFirstChildWhichIsA("TextBox", true)
    elseif type(obj) == "table" then
        for _, v in pairs(obj) do
            if typeof(v) == "Instance" then
                local tb = findTextBox(v)
                if tb then return tb end
            end
        end
    end
    return nil
end

local function setElementValue(flag, value)
    local el = UI_ELEMENTS[flag]
    if not el then return end
    local str = tostring(value)
    pcall(function() el:Set(str) end)
    pcall(function() el:SetValue(str) end)
    local tb = findTextBox(el)
    if tb then tb.Text = str end
end

local function ensureFolder()
    if isfolder and not isfolder(CONFIG_FOLDER) then
        pcall(function() makefolder(CONFIG_FOLDER) end)
    end
end

local function getConfigPath(slot)
    ensureFolder()
    if isfolder and isfolder(CONFIG_FOLDER) then
        return CONFIG_FOLDER .. "/config_" .. tostring(slot) .. ".json"
    else
        return "KSG_HUB_config_" .. tostring(slot) .. ".json"
    end
end

-- ==== ZMIENNE STANU ====
local walkSpeedEnabled = false
local walkSpeedValue = 16
local originalWalkSpeed = nil
local speedConnection

local jumpPowerEnabled = false
local jumpPowerValue = 50
local originalJumpPower = nil
local jumpConnection

local hitboxEnabled = false
local hitboxX = 4.521
local hitboxY = 5.73
local hitboxZ = 2.398
local hitboxTransparency = 1

local tackleHitboxEnabled = false
local tackleHitboxX = 2.57
local tackleHitboxY = 5.73
local tackleHitboxZ = 2.064
local tackleHitboxTransparency = 1

local homeGoalHitboxEnabled = false
local awayGoalHitboxEnabled = false
local homeGoalHitboxX = 31.327
local homeGoalHitboxY = 11.278
local homeGoalHitboxZ = 8.289
local awayGoalHitboxX = 31.327
local awayGoalHitboxY = 11.278
local awayGoalHitboxZ = 8.289
local originalHomeGoalHitboxSize = nil
local originalAwayGoalHitboxSize = nil
local homeGoalTransparency = 1
local awayGoalTransparency = 1
local originalHomeGoalTransparency = nil
local originalAwayGoalTransparency = nil

local ballTrajectoryEnabled = false
local trajectoryBall = nil
local trajectoryStateConnection = nil
local lastVelocity = Vector3.zero
local predicting = false
local trajectoryFolder = Instance.new("Folder")
trajectoryFolder.Name = "TrajectoryLine"
trajectoryFolder.Parent = workspace

local KICK_THRESHOLD = 8
local SAMPLE_DELAY = 0.05
local SIM_STEP = 0.05
local SIM_DURATION = 1
local LINE_LIFETIME = 2
local LINE_THICKNESS = 0.15

local originalHitboxSize = nil
local originalHitboxTransparency = nil
local originalTackleHitboxSize = nil
local originalTackleHitboxTransparency = nil

local ballTPEnabled = false
local ballTPKeybind = Enum.KeyCode.LeftControl

local selectedDribble = "Float"
local dribbleEnabled = false
local selectedSideDribble = "Flair Spin"
local sideDribbleEnabled = false
local selectedBallTheme = "Snowball"
local ballThemeEnabled = false

local cameraZoomEnabled = false
local cameraZoomValue = 20

-- ==== FUNKCJE AKTUALIZUJĄCE ====
local function clearTrajectoryLine()
    for _, child in ipairs(trajectoryFolder:GetChildren()) do child:Destroy() end
end

local function updateDribble()
    if dribbleEnabled then player:SetAttribute("EquippedDribble", selectedDribble)
    else player:SetAttribute("EquippedDribble", "None") end
end

local function updateSideDribble()
    if sideDribbleEnabled then player:SetAttribute("EquippedSideDribble", selectedSideDribble)
    else player:SetAttribute("EquippedSideDribble", "None") end
end

local function updateBallTheme()
    if ballThemeEnabled then player:SetAttribute("EquippedBallTheme", selectedBallTheme)
    else player:SetAttribute("EquippedBallTheme", "None") end
end

local function updateHitbox()
    local character = player.Character
    if not character then return end
    local hitbox = character:FindFirstChild("Hitbox")
    if hitbox and hitbox:IsA("BasePart") then
        if hitboxEnabled then
            if not originalHitboxSize then originalHitboxSize = hitbox.Size end
            if not originalHitboxTransparency then originalHitboxTransparency = hitbox.Transparency end
            local hx = tonumber(hitboxX) or 4.521
            local hy = tonumber(hitboxY) or 5.73
            local hz = tonumber(hitboxZ) or 2.398
            local ht = tonumber(hitboxTransparency) or 1
            hitbox.Size = Vector3.new(hx, hy, hz)
            hitbox.Transparency = math.clamp(ht, 0, 1)
        else
            if originalHitboxSize then hitbox.Size = originalHitboxSize end
            if originalHitboxTransparency then hitbox.Transparency = originalHitboxTransparency end
        end
    end
end

local function updateTackleHitbox()
    local character = player.Character
    if not character then return end
    local tackleHitbox = character:FindFirstChild("TackleHitbox")
    if tackleHitbox and tackleHitbox:IsA("BasePart") then
        if tackleHitboxEnabled then
            if not originalTackleHitboxSize then originalTackleHitboxSize = tackleHitbox.Size end
            if not originalTackleHitboxTransparency then originalTackleHitboxTransparency = tackleHitbox.Transparency end
            local tx = tonumber(tackleHitboxX) or 2.57
            local ty = tonumber(tackleHitboxY) or 5.73
            local tz = tonumber(tackleHitboxZ) or 2.064
            local tt = tonumber(tackleHitboxTransparency) or 1
            tackleHitbox.Size = Vector3.new(tx, ty, tz)
            tackleHitbox.Transparency = math.clamp(tt, 0, 1)
        else
            if originalTackleHitboxSize then tackleHitbox.Size = originalTackleHitboxSize end
            if originalTackleHitboxTransparency then tackleHitbox.Transparency = originalTackleHitboxTransparency end
        end
    end
end

local function findStadiumRoot()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name:match("^Stadium") then return obj end
    end
    return nil
end

local function updateHomeGoalHitbox()
    local root = findStadiumRoot()
    if not root then return end
    local teams = root:FindFirstChild("Teams")
    local home = teams and teams:FindFirstChild("Home")
    local goal = home and home:FindFirstChild("Goal")
    local hitbox = goal and goal:FindFirstChild("Hitbox")
    if hitbox and hitbox:IsA("BasePart") then
        if homeGoalHitboxEnabled then
            if not originalHomeGoalHitboxSize then originalHomeGoalHitboxSize = hitbox.Size end
            if not originalHomeGoalTransparency then originalHomeGoalTransparency = hitbox.Transparency end
            local hx = tonumber(homeGoalHitboxX) or 31.327
            local hy = tonumber(homeGoalHitboxY) or 11.278
            local hz = tonumber(homeGoalHitboxZ) or 8.289
            local ht = tonumber(homeGoalTransparency) or 1
            hitbox.Size = Vector3.new(hx, hy, hz)
            hitbox.Transparency = math.clamp(ht, 0, 1)
        else
            if originalHomeGoalHitboxSize then hitbox.Size = originalHomeGoalHitboxSize end
            if originalHomeGoalTransparency then hitbox.Transparency = originalHomeGoalTransparency end
        end
    end
end

local function updateAwayGoalHitbox()
    local root = findStadiumRoot()
    if not root then return end
    local teams = root:FindFirstChild("Teams")
    local away = teams and teams:FindFirstChild("Away")
    local goal = away and away:FindFirstChild("Goal")
    local hitbox = goal and goal:FindFirstChild("Hitbox")
    if hitbox and hitbox:IsA("BasePart") then
        if awayGoalHitboxEnabled then
            if not originalAwayGoalHitboxSize then originalAwayGoalHitboxSize = hitbox.Size end
            if not originalAwayGoalTransparency then originalAwayGoalTransparency = hitbox.Transparency end
            local hx = tonumber(awayGoalHitboxX) or 31.327
            local hy = tonumber(awayGoalHitboxY) or 11.278
            local hz = tonumber(awayGoalHitboxZ) or 8.289
            local ht = tonumber(awayGoalTransparency) or 1
            hitbox.Size = Vector3.new(hx, hy, hz)
            hitbox.Transparency = math.clamp(ht, 0, 1)
        else
            if originalAwayGoalHitboxSize then hitbox.Size = originalAwayGoalHitboxSize end
            if originalAwayGoalTransparency then hitbox.Transparency = originalAwayGoalTransparency end
        end
    end
end

local function updateWalkSpeed()
    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    if not originalWalkSpeed then originalWalkSpeed = humanoid.WalkSpeed end
    if speedConnection then speedConnection:Disconnect(); speedConnection = nil end
    if walkSpeedEnabled then
        local ws = tonumber(walkSpeedValue) or 16
        speedConnection = RunService.RenderStepped:Connect(function()
            if humanoid.Parent and humanoid.WalkSpeed ~= ws then
                humanoid.WalkSpeed = ws
            end
        end)
    else
        humanoid.WalkSpeed = originalWalkSpeed
    end
end

local function updateJumpPower()
    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    if not originalJumpPower then originalJumpPower = humanoid.JumpPower end
    if jumpConnection then jumpConnection:Disconnect(); jumpConnection = nil end
    if jumpPowerEnabled then
        local jp = tonumber(jumpPowerValue) or 50
        jumpConnection = RunService.RenderStepped:Connect(function()
            if humanoid.Parent and humanoid.JumpPower ~= jp then
                humanoid.JumpPower = jp
            end
        end)
    else
        humanoid.JumpPower = originalJumpPower
    end
end

local function updateCameraMaxZoomDistance()
    if cameraZoomEnabled then
        player.CameraMaxZoomDistance = tonumber(cameraZoomValue) or 20
    else
        player.CameraMaxZoomDistance = 20
    end
end

local function collectConfig()
    return {
        ballTPEnabled = ballTPEnabled,
        ballTPKeybind = ballTPKeybind and ballTPKeybind.Name or "LeftControl",
        ballTrajectoryEnabled = ballTrajectoryEnabled,
        walkSpeedEnabled = walkSpeedEnabled,
        walkSpeedValue = tonumber(walkSpeedValue) or 16,
        jumpPowerEnabled = jumpPowerEnabled,
        jumpPowerValue = tonumber(jumpPowerValue) or 50,
        cameraZoomEnabled = cameraZoomEnabled,
        cameraZoomValue = tonumber(cameraZoomValue) or 20,
        hitboxEnabled = hitboxEnabled,
        hitboxX = tonumber(hitboxX) or 4.521,
        hitboxY = tonumber(hitboxY) or 5.73,
        hitboxZ = tonumber(hitboxZ) or 2.398,
        hitboxTransparency = tonumber(hitboxTransparency) or 1,
        tackleHitboxEnabled = tackleHitboxEnabled,
        tackleHitboxX = tonumber(tackleHitboxX) or 2.57,
        tackleHitboxY = tonumber(tackleHitboxY) or 5.73,
        tackleHitboxZ = tonumber(tackleHitboxZ) or 2.064,
        tackleHitboxTransparency = tonumber(tackleHitboxTransparency) or 1,
        homeGoalHitboxEnabled = homeGoalHitboxEnabled,
        homeGoalHitboxX = tonumber(homeGoalHitboxX) or 31.327,
        homeGoalHitboxY = tonumber(homeGoalHitboxY) or 11.278,
        homeGoalHitboxZ = tonumber(homeGoalHitboxZ) or 8.289,
        homeGoalTransparency = tonumber(homeGoalTransparency) or 1,
        awayGoalHitboxEnabled = awayGoalHitboxEnabled,
        awayGoalHitboxX = tonumber(awayGoalHitboxX) or 31.327,
        awayGoalHitboxY = tonumber(awayGoalHitboxY) or 11.278,
        awayGoalHitboxZ = tonumber(awayGoalHitboxZ) or 8.289,
        awayGoalTransparency = tonumber(awayGoalTransparency) or 1,
        dribbleEnabled = dribbleEnabled,
        selectedDribble = selectedDribble,
        sideDribbleEnabled = sideDribbleEnabled,
        selectedSideDribble = selectedSideDribble,
        ballThemeEnabled = ballThemeEnabled,
        selectedBallTheme = selectedBallTheme,
        notificationsDisabled = notificationsDisabled,
        currentThemeName = currentThemeName,
        currentCustomColor = currentCustomColor,
    }
end

local function applyConfig(cfg)
    if type(cfg) ~= "table" then return end
    ballTPEnabled = cfg.ballTPEnabled == true
    if cfg.ballTPKeybind then
        local ok, key = pcall(function() return Enum.KeyCode[cfg.ballTPKeybind] end)
        ballTPKeybind = (ok and key) or Enum.KeyCode.LeftControl
    end
    ballTrajectoryEnabled = cfg.ballTrajectoryEnabled == true
    walkSpeedEnabled = cfg.walkSpeedEnabled == true
    walkSpeedValue = tonumber(cfg.walkSpeedValue) or 16
    jumpPowerEnabled = cfg.jumpPowerEnabled == true
    jumpPowerValue = tonumber(cfg.jumpPowerValue) or 50
    cameraZoomEnabled = cfg.cameraZoomEnabled == true
    cameraZoomValue = tonumber(cfg.cameraZoomValue) or 20
    hitboxEnabled = cfg.hitboxEnabled == true
    hitboxX = tonumber(cfg.hitboxX) or 4.521
    hitboxY = tonumber(cfg.hitboxY) or 5.73
    hitboxZ = tonumber(cfg.hitboxZ) or 2.398
    hitboxTransparency = tonumber(cfg.hitboxTransparency) or 1
    tackleHitboxEnabled = cfg.tackleHitboxEnabled == true
    tackleHitboxX = tonumber(cfg.tackleHitboxX) or 2.57
    tackleHitboxY = tonumber(cfg.tackleHitboxY) or 5.73
    tackleHitboxZ = tonumber(cfg.tackleHitboxZ) or 2.064
    tackleHitboxTransparency = tonumber(cfg.tackleHitboxTransparency) or 1
    homeGoalHitboxEnabled = cfg.homeGoalHitboxEnabled == true
    homeGoalHitboxX = tonumber(cfg.homeGoalHitboxX) or 31.327
    homeGoalHitboxY = tonumber(cfg.homeGoalHitboxY) or 11.278
    homeGoalHitboxZ = tonumber(cfg.homeGoalHitboxZ) or 8.289
    homeGoalTransparency = tonumber(cfg.homeGoalTransparency) or 1
    awayGoalHitboxEnabled = cfg.awayGoalHitboxEnabled == true
    awayGoalHitboxX = tonumber(cfg.awayGoalHitboxX) or 31.327
    awayGoalHitboxY = tonumber(cfg.awayGoalHitboxY) or 11.278
    awayGoalHitboxZ = tonumber(cfg.awayGoalHitboxZ) or 8.289
    awayGoalTransparency = tonumber(cfg.awayGoalTransparency) or 1
    dribbleEnabled = cfg.dribbleEnabled == true
    selectedDribble = cfg.selectedDribble or "Float"
    sideDribbleEnabled = cfg.sideDribbleEnabled == true
    selectedSideDribble = cfg.selectedSideDribble or "Flair Spin"
    ballThemeEnabled = cfg.ballThemeEnabled == true
    selectedBallTheme = cfg.selectedBallTheme or "Snowball"
    notificationsDisabled = cfg.notificationsDisabled == true
    currentThemeName = cfg.currentThemeName or "Gray"
    currentCustomColor = cfg.currentCustomColor or ""

    updateWalkSpeed()
    updateJumpPower()
    updateCameraMaxZoomDistance()
    updateHitbox()
    updateTackleHitbox()
    updateHomeGoalHitbox()
    updateAwayGoalHitbox()
    updateDribble()
    updateSideDribble()
    updateBallTheme()
    applyNotificationBlock()
    applyTheme(currentThemeName, currentCustomColor)

    -- Aktualizacja pól UI
    setElementValue("BallTP", ballTPEnabled)
    setElementValue("BallTrajectoryToggle", ballTrajectoryEnabled)
    setElementValue("WalkspeedToggle", walkSpeedEnabled)
    setElementValue("WalkspeedValue", tostring(walkSpeedValue))
    setElementValue("JumpPowerToggle", jumpPowerEnabled)
    setElementValue("JumpPowerValue", tostring(jumpPowerValue))
    setElementValue("CameraMaxZoomToggle", cameraZoomEnabled)
    setElementValue("CameraMaxZoomValue", tostring(cameraZoomValue))
    setElementValue("HitboxToggle", hitboxEnabled)
    setElementValue("HitboxX", tostring(hitboxX))
    setElementValue("HitboxY", tostring(hitboxY))
    setElementValue("HitboxZ", tostring(hitboxZ))
    setElementValue("HitboxTransparency", tostring(hitboxTransparency))
    setElementValue("TackleHitboxToggle", tackleHitboxEnabled)
    setElementValue("TackleHitboxX", tostring(tackleHitboxX))
    setElementValue("TackleHitboxY", tostring(tackleHitboxY))
    setElementValue("TackleHitboxZ", tostring(tackleHitboxZ))
    setElementValue("TackleHitboxTransparency", tostring(tackleHitboxTransparency))
    setElementValue("HomeGoalHitboxToggle", homeGoalHitboxEnabled)
    setElementValue("HomeGoalHitboxX", tostring(homeGoalHitboxX))
    setElementValue("HomeGoalHitboxY", tostring(homeGoalHitboxY))
    setElementValue("HomeGoalHitboxZ", tostring(homeGoalHitboxZ))
    setElementValue("HomeGoalTransparency", tostring(homeGoalTransparency))
    setElementValue("AwayGoalHitboxToggle", awayGoalHitboxEnabled)
    setElementValue("AwayGoalHitboxX", tostring(awayGoalHitboxX))
    setElementValue("AwayGoalHitboxY", tostring(awayGoalHitboxY))
    setElementValue("AwayGoalHitboxZ", tostring(awayGoalHitboxZ))
    setElementValue("AwayGoalTransparency", tostring(awayGoalTransparency))
    setElementValue("DribblesToggle", dribbleEnabled)
    setElementValue("DribbleDropdown", selectedDribble)
    setElementValue("SideDribblesToggle", sideDribbleEnabled)
    setElementValue("SideDribbleDropdown", selectedSideDribble)
    setElementValue("BallThemeToggle", ballThemeEnabled)
    setElementValue("BallThemeDropdown", selectedBallTheme)
    setElementValue("DisableAllNotifications", notificationsDisabled)
    setElementValue("ThemeDropdown", currentThemeName)
    setElementValue("CustomColorHex", currentCustomColor)

    if Rayfield.SetFlags then
        pcall(function()
            Rayfield:SetFlags({
                BallTP = ballTPEnabled,
                BallTrajectoryToggle = ballTrajectoryEnabled,
                WalkspeedToggle = walkSpeedEnabled,
                WalkspeedValue = tostring(walkSpeedValue),
                JumpPowerToggle = jumpPowerEnabled,
                JumpPowerValue = tostring(jumpPowerValue),
                CameraMaxZoomToggle = cameraZoomEnabled,
                CameraMaxZoomValue = tostring(cameraZoomValue),
                HitboxToggle = hitboxEnabled,
                HitboxX = tostring(hitboxX),
                HitboxY = tostring(hitboxY),
                HitboxZ = tostring(hitboxZ),
                HitboxTransparency = tostring(hitboxTransparency),
                TackleHitboxToggle = tackleHitboxEnabled,
                TackleHitboxX = tostring(tackleHitboxX),
                TackleHitboxY = tostring(tackleHitboxY),
                TackleHitboxZ = tostring(tackleHitboxZ),
                TackleHitboxTransparency = tostring(tackleHitboxTransparency),
                HomeGoalHitboxToggle = homeGoalHitboxEnabled,
                HomeGoalHitboxX = tostring(homeGoalHitboxX),
                HomeGoalHitboxY = tostring(homeGoalHitboxY),
                HomeGoalHitboxZ = tostring(homeGoalHitboxZ),
                HomeGoalTransparency = tostring(homeGoalTransparency),
                AwayGoalHitboxToggle = awayGoalHitboxEnabled,
                AwayGoalHitboxX = tostring(awayGoalHitboxX),
                AwayGoalHitboxY = tostring(awayGoalHitboxY),
                AwayGoalHitboxZ = tostring(awayGoalHitboxZ),
                AwayGoalTransparency = tostring(awayGoalTransparency),
                DribblesToggle = dribbleEnabled,
                DribbleDropdown = {selectedDribble},
                SideDribblesToggle = sideDribbleEnabled,
                SideDribbleDropdown = {selectedSideDribble},
                BallThemeToggle = ballThemeEnabled,
                BallThemeDropdown = {selectedBallTheme},
                DisableAllNotifications = notificationsDisabled,
                ThemeDropdown = {currentThemeName},
                CustomColorHex = currentCustomColor,
            })
        end)
    end
end

local function updateConfigSlotDropdown()
    if not slotDropdownRef then return end
    local opts = { slotNames[1], slotNames[2], slotNames[3] }
    pcall(function() slotDropdownRef.Options = opts end)
    pcall(function() slotDropdownRef:SetOptions(opts) end)
    pcall(function() slotDropdownRef:Refresh() end)
    pcall(function() slotDropdownRef:SetValue(slotNames[selectedSlot]) end)
    pcall(function() slotDropdownRef:Set(slotNames[selectedSlot]) end)
end

local function saveConfigSlot(slot, name)
    ensureFolder()
    local data = {
        name = name or ("Config " .. tostring(slot)),
        savedAt = os.date("%Y-%m-%d %H:%M:%S"),
        settings = collectConfig()
    }
    local ok, encoded = pcall(function() return HttpService:JSONEncode(data) end)
    if not ok then return false, "JSON encoding failed" end
    local path = getConfigPath(slot)
    local writeOk, writeErr = pcall(function() writefile(path, encoded) end)
    if not writeOk then
        return false, "File write failed: " .. tostring(writeErr)
    end
    slotNames[slot] = data.name
    updateConfigSlotDropdown()
    return true, "Saved: " .. data.name
end

local function loadConfigSlot(slot)
    local path = getConfigPath(slot)
    local isFileOk, isFile = pcall(function() return isfile(path) end)
    if not isFileOk or not isFile then
        return false, "No saved config in slot " .. tostring(slot)
    end
    local ok, content = pcall(function() return readfile(path) end)
    if not ok then return false, "File read failed" end
    local decodeOk, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not decodeOk or type(data) ~= "table" then
        return false, "Corrupted config file"
    end
    applyConfig(data.settings or data)
    if data.name then slotNames[slot] = data.name end
    updateConfigSlotDropdown()
    return true, "Loaded: " .. tostring(data.name or ("Slot " .. slot))
end

local function deleteConfigSlot(slot)
    local path = getConfigPath(slot)
    local isFileOk, isFile = pcall(function() return isfile(path) end)
    if not isFileOk or not isFile then
        return false, "Slot is empty"
    end
    local ok, err = pcall(function() delfile(path) end)
    if not ok then return false, "Delete failed: " .. tostring(err) end
    slotNames[slot] = "Slot " .. tostring(slot)
    updateConfigSlotDropdown()
    return true, "Deleted slot " .. tostring(slot)
end

local function getConfigSlotInfo(slot)
    local path = getConfigPath(slot)
    local isFileOk, isFile = pcall(function() return isfile(path) end)
    if not isFileOk or not isFile then return nil end
    local ok, content = pcall(function() return readfile(path) end)
    if not ok then return nil end
    local decodeOk, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not decodeOk or type(data) ~= "table" then return nil end
    return data
end

local function loadSlotNames()
    for i = 1, 3 do
        local info = getConfigSlotInfo(i)
        if info and info.name then slotNames[i] = info.name end
    end
end

-- ============================================================
-- BALL TRAJECTORY + TP
-- ============================================================
local function findTrajectoryFootball()
    local function isFootball(obj)
        return obj:IsA("BasePart") and obj.Name:match("^Football") ~= nil
    end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if isFootball(obj) then return obj end
    end
    return nil
end

local function addTrajectorySegment(pointA, pointB)
    local distance = (pointB - pointA).Magnitude
    if distance < 0.01 then return end
    local segment = Instance.new("Part")
    segment.Anchored = true
    segment.CanCollide = false
    segment.CanQuery = false
    segment.CanTouch = false
    segment.Material = Enum.Material.Neon
    segment.Color = Color3.fromRGB(255,80,0)
    segment.Size = Vector3.new(LINE_THICKNESS, LINE_THICKNESS, distance)
    segment.CFrame = CFrame.new(pointA, pointB) * CFrame.new(0,0,-distance / 2)
    segment.Parent = trajectoryFolder
end

local function drawBallTrajectory(startPosition, startVelocity, acceleration)
    clearTrajectoryLine()
    local previousPoint = startPosition
    local velocity = startVelocity
    local elapsed = 0
    while elapsed < SIM_DURATION do
        elapsed += SIM_STEP
        velocity += acceleration * SIM_STEP
        local nextPoint = previousPoint + velocity * SIM_STEP
        addTrajectorySegment(previousPoint, nextPoint)
        previousPoint = nextPoint
    end
    task.delay(LINE_LIFETIME, function() clearTrajectoryLine() end)
end

local function predictBallTrajectory()
    if predicting then return end
    if not trajectoryBall then return end
    predicting = true
    local position = trajectoryBall.Position
    local velocity = trajectoryBall.AssemblyLinearVelocity
    task.wait(SAMPLE_DELAY)
    if not trajectoryBall or not trajectoryBall.Parent then predicting = false; return end
    local newVelocity = trajectoryBall.AssemblyLinearVelocity
    local acceleration = (newVelocity - velocity) / SAMPLE_DELAY
    drawBallTrajectory(position, velocity, acceleration)
    predicting = false
end

local function connectTrajectoryBall(ball)
    if trajectoryStateConnection then trajectoryStateConnection:Disconnect(); trajectoryStateConnection = nil end
    trajectoryBall = ball
    if not trajectoryBall then return end
    lastVelocity = trajectoryBall.AssemblyLinearVelocity
    local lastState = trajectoryBall:GetAttribute("State")
    trajectoryStateConnection = trajectoryBall:GetAttributeChangedSignal("State"):Connect(function()
        local newState = trajectoryBall:GetAttribute("State")
        if lastState == "Possessed" and newState ~= "Possessed" then
            predictBallTrajectory()
        end
        lastState = newState
    end)
end

local function getFootball()
    local function isFootball(obj)
        return (obj:IsA("BasePart") or obj:IsA("Model")) and obj.Name:match("^Football") ~= nil
    end
    local misc = workspace:FindFirstChild("Misc")
    if misc then
        for _, obj in ipairs(misc:GetChildren()) do
            if isFootball(obj) then return obj end
        end
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name:match("^Stadium") then
            for _, desc in ipairs(obj:GetDescendants()) do
                if isFootball(desc) then return desc end
            end
        end
    end
    local function search(container, depth)
        if depth > 6 then return nil end
        for _, obj in ipairs(container:GetChildren()) do
            if obj:IsA("Camera") or obj:IsA("Terrain") then continue end
            if isFootball(obj) then return obj end
            local found = search(obj, depth + 1)
            if found then return found end
        end
        return nil
    end
    return search(workspace, 0)
end

local function teleportFootball()
    local character = player.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local football = getFootball()
    if not football then return end
    local target = root.CFrame
    if football:IsA("Model") then
        football:PivotTo(target)
        if football.PrimaryPart then
            football.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
            football.PrimaryPart.AssemblyAngularVelocity = Vector3.zero
        end
    elseif football:IsA("BasePart") then
        football.CFrame = target
        football.AssemblyLinearVelocity = Vector3.zero
        football.AssemblyAngularVelocity = Vector3.zero
    end
end

player.CharacterAdded:Connect(function(character)
    originalHitboxSize = nil
    originalTackleHitboxSize = nil
    originalWalkSpeed = nil
    originalJumpPower = nil
    character:WaitForChild("Humanoid", 5)
    updateWalkSpeed()
    updateJumpPower()
    character:WaitForChild("Hitbox", 5)
    character:WaitForChild("TackleHitbox", 5)
    updateHitbox()
    updateTackleHitbox()
    updateHomeGoalHitbox()
    updateAwayGoalHitbox()
end)

-- ============================================================
-- UI
-- ============================================================
local MiscTab = Window:CreateTab("Misc", "list")
local Section = MiscTab:CreateSection("Ball TP")

local ballTPToggle = MiscTab:CreateToggle({
    Name = "Ball TP", CurrentValue = false, Flag = "BallTP",
    Callback = function(Value) ballTPEnabled = Value end,
})
storeElement("BallTP", ballTPToggle)

MiscTab:CreateKeybind({
    Name = "Ball TP Keybind", CurrentKeybind = "LeftControl", HoldToInteract = false, Flag = "BallTPKeybind",
    Callback = function() if ballTPEnabled then teleportFootball() end end,
})

local BallTrajectorySection = MiscTab:CreateSection("Ball Trajectory")

local ballTrajToggle = MiscTab:CreateToggle({
    Name = "Ball Trajectory", CurrentValue = false, Flag = "BallTrajectoryToggle",
    Callback = function(Value) ballTrajectoryEnabled = Value; if not Value then clearTrajectoryLine() end end,
})
storeElement("BallTrajectoryToggle", ballTrajToggle)

local WalkspeedSection = MiscTab:CreateSection("Walkspeed")

local wsToggle = MiscTab:CreateToggle({
    Name = "Walkspeed", CurrentValue = false, Flag = "WalkspeedToggle",
    Callback = function(Value) walkSpeedEnabled = Value; updateWalkSpeed() end,
})
storeElement("WalkspeedToggle", wsToggle)

local wsInput = MiscTab:CreateInput({
    Name = "Walkspeed Value", CurrentValue = tostring(walkSpeedValue), PlaceholderText = "16",
    RemoveTextAfterFocusLost = false, Flag = "WalkspeedValue",
    Callback = function(Text) local value = tonumber(Text); if value then walkSpeedValue = value; updateWalkSpeed() end end,
})
storeElement("WalkspeedValue", wsInput)

local Section = MiscTab:CreateSection("JumpPower")

local jpToggle = MiscTab:CreateToggle({
    Name = "JumpPower", CurrentValue = false, Flag = "JumpPowerToggle",
    Callback = function(Value) jumpPowerEnabled = Value; updateJumpPower() end,
})
storeElement("JumpPowerToggle", jpToggle)

local jpInput = MiscTab:CreateInput({
    Name = "JumpPower Value", CurrentValue = tostring(jumpPowerValue), PlaceholderText = "50",
    RemoveTextAfterFocusLost = false, Flag = "JumpPowerValue",
    Callback = function(Text) local value = tonumber(Text); if value then jumpPowerValue = value; updateJumpPower() end end,
})
storeElement("JumpPowerValue", jpInput)

local CameraZoomSection = MiscTab:CreateSection("Camera Zoom")

local czToggle = MiscTab:CreateToggle({
    Name = "Camera Max Zoom", CurrentValue = false, Flag = "CameraMaxZoomToggle",
    Callback = function(Value) cameraZoomEnabled = Value; updateCameraMaxZoomDistance() end,
})
storeElement("CameraMaxZoomToggle", czToggle)

local czInput = MiscTab:CreateInput({
    Name = "Camera Max Zoom Distance", CurrentValue = tostring(cameraZoomValue), PlaceholderText = "20",
    RemoveTextAfterFocusLost = false, Flag = "CameraMaxZoomValue",
    Callback = function(Text) local value = tonumber(Text); if value and value >= 0 then cameraZoomValue = value; updateCameraMaxZoomDistance() end end,
})
storeElement("CameraMaxZoomValue", czInput)

local HitboxTab = Window:CreateTab("Hitbox", "box")
local HitboxSection = HitboxTab:CreateSection("Hitbox")

local hbToggle = HitboxTab:CreateToggle({
   Name = "Hitbox", CurrentValue = false, Flag = "HitboxToggle",
   Callback = function(Value) hitboxEnabled = Value; updateHitbox() end,
})
storeElement("HitboxToggle", hbToggle)

local hbX = HitboxTab:CreateInput({
   Name = "Hitbox (X)", CurrentValue = tostring(hitboxX), PlaceholderText = "4.521",
   RemoveTextAfterFocusLost = false, Flag = "HitboxX",
   Callback = function(Text) local v = tonumber(Text); if v then hitboxX = v; updateHitbox() end end,
})
storeElement("HitboxX", hbX)

local hbY = HitboxTab:CreateInput({
   Name = "Hitbox (Y)", CurrentValue = tostring(hitboxY), PlaceholderText = "5.73",
   RemoveTextAfterFocusLost = false, Flag = "HitboxY",
   Callback = function(Text) local v = tonumber(Text); if v then hitboxY = v; updateHitbox() end end,
})
storeElement("HitboxY", hbY)

local hbZ = HitboxTab:CreateInput({
   Name = "Hitbox (Z)", CurrentValue = tostring(hitboxZ), PlaceholderText = "2.398",
   RemoveTextAfterFocusLost = false, Flag = "HitboxZ",
   Callback = function(Text) local v = tonumber(Text); if v then hitboxZ = v; updateHitbox() end end,
})
storeElement("HitboxZ", hbZ)

local hbT = HitboxTab:CreateInput({
   Name = "Hitbox Transparency", CurrentValue = tostring(hitboxTransparency), PlaceholderText = "1",
   RemoveTextAfterFocusLost = false, Flag = "HitboxTransparency",
   Callback = function(Text) local v = tonumber(Text); if v and v >= 0 and v <= 1 then hitboxTransparency = v; updateHitbox() end end,
})
storeElement("HitboxTransparency", hbT)

local TackleSection = HitboxTab:CreateSection("TackleHitbox")

local thToggle = HitboxTab:CreateToggle({
   Name = "TackleHitbox", CurrentValue = false, Flag = "TackleHitboxToggle",
   Callback = function(Value) tackleHitboxEnabled = Value; updateTackleHitbox() end,
})
storeElement("TackleHitboxToggle", thToggle)

local thX = HitboxTab:CreateInput({
   Name = "TackleHitbox (X)", CurrentValue = tostring(tackleHitboxX), PlaceholderText = "2.57",
   RemoveTextAfterFocusLost = false, Flag = "TackleHitboxX",
   Callback = function(Text) local v = tonumber(Text); if v then tackleHitboxX = v; updateTackleHitbox() end end,
})
storeElement("TackleHitboxX", thX)

local thY = HitboxTab:CreateInput({
   Name = "TackleHitbox (Y)", CurrentValue = tostring(tackleHitboxY), PlaceholderText = "5.73",
   RemoveTextAfterFocusLost = false, Flag = "TackleHitboxY",
   Callback = function(Text) local v = tonumber(Text); if v then tackleHitboxY = v; updateTackleHitbox() end end,
})
storeElement("TackleHitboxY", thY)

local thZ = HitboxTab:CreateInput({
   Name = "TackleHitbox (Z)", CurrentValue = tostring(tackleHitboxZ), PlaceholderText = "2.064",
   RemoveTextAfterFocusLost = false, Flag = "TackleHitboxZ",
   Callback = function(Text) local v = tonumber(Text); if v then tackleHitboxZ = v; updateTackleHitbox() end end,
})
storeElement("TackleHitboxZ", thZ)

local thT = HitboxTab:CreateInput({
   Name = "TackleHitbox Transparency", CurrentValue = tostring(tackleHitboxTransparency), PlaceholderText = "1",
   RemoveTextAfterFocusLost = false, Flag = "TackleHitboxTransparency",
   Callback = function(Text) local v = tonumber(Text); if v and v >= 0 and v <= 1 then tackleHitboxTransparency = v; updateTackleHitbox() end end,
})
storeElement("TackleHitboxTransparency", thT)

local HomeGoalSection = HitboxTab:CreateSection("Home Goal Hitbox")

local hgToggle = HitboxTab:CreateToggle({
    Name = "Home Goal Hitbox", CurrentValue = false, Flag = "HomeGoalHitboxToggle",
    Callback = function(Value) homeGoalHitboxEnabled = Value; updateHomeGoalHitbox() end,
})
storeElement("HomeGoalHitboxToggle", hgToggle)

local hgX = HitboxTab:CreateInput({
    Name = "Home Goal Hitbox (X)", CurrentValue = tostring(homeGoalHitboxX), PlaceholderText = "31.327",
    RemoveTextAfterFocusLost = false, Flag = "HomeGoalHitboxX",
    Callback = function(Text) local v = tonumber(Text); if v then homeGoalHitboxX = v; updateHomeGoalHitbox() end end,
})
storeElement("HomeGoalHitboxX", hgX)

local hgY = HitboxTab:CreateInput({
    Name = "Home Goal Hitbox (Y)", CurrentValue = tostring(homeGoalHitboxY), PlaceholderText = "11.278",
    RemoveTextAfterFocusLost = false, Flag = "HomeGoalHitboxY",
    Callback = function(Text) local v = tonumber(Text); if v then homeGoalHitboxY = v; updateHomeGoalHitbox() end end,
})
storeElement("HomeGoalHitboxY", hgY)

local hgZ = HitboxTab:CreateInput({
    Name = "Home Goal Hitbox (Z)", CurrentValue = tostring(homeGoalHitboxZ), PlaceholderText = "8.289",
    RemoveTextAfterFocusLost = false, Flag = "HomeGoalHitboxZ",
    Callback = function(Text) local v = tonumber(Text); if v then homeGoalHitboxZ = v; updateHomeGoalHitbox() end end,
})
storeElement("HomeGoalHitboxZ", hgZ)

local hgT = HitboxTab:CreateInput({
    Name = "Home Goal Transparency", CurrentValue = tostring(homeGoalTransparency), PlaceholderText = "1",
    RemoveTextAfterFocusLost = false, Flag = "HomeGoalTransparency",
    Callback = function(Text) local v = tonumber(Text); if v and v >= 0 and v <= 1 then homeGoalTransparency = v; updateHomeGoalHitbox() end end,
})
storeElement("HomeGoalTransparency", hgT)

local AwayGoalSection = HitboxTab:CreateSection("Away Goal Hitbox")

local agToggle = HitboxTab:CreateToggle({
    Name = "Away Goal Hitbox", CurrentValue = false, Flag = "AwayGoalHitboxToggle",
    Callback = function(Value) awayGoalHitboxEnabled = Value; updateAwayGoalHitbox() end,
})
storeElement("AwayGoalHitboxToggle", agToggle)

local agX = HitboxTab:CreateInput({
    Name = "Away Goal Hitbox (X)", CurrentValue = tostring(awayGoalHitboxX), PlaceholderText = "31.327",
    RemoveTextAfterFocusLost = false, Flag = "AwayGoalHitboxX",
    Callback = function(Text) local v = tonumber(Text); if v then awayGoalHitboxX = v; updateAwayGoalHitbox() end end,
})
storeElement("AwayGoalHitboxX", agX)

local agY = HitboxTab:CreateInput({
    Name = "Away Goal Hitbox (Y)", CurrentValue = tostring(awayGoalHitboxY), PlaceholderText = "11.278",
    RemoveTextAfterFocusLost = false, Flag = "AwayGoalHitboxY",
    Callback = function(Text) local v = tonumber(Text); if v then awayGoalHitboxY = v; updateAwayGoalHitbox() end end,
})
storeElement("AwayGoalHitboxY", agY)

local agZ = HitboxTab:CreateInput({
    Name = "Away Goal Hitbox (Z)", CurrentValue = tostring(awayGoalHitboxZ), PlaceholderText = "8.289",
    RemoveTextAfterFocusLost = false, Flag = "AwayGoalHitboxZ",
    Callback = function(Text) local v = tonumber(Text); if v then awayGoalHitboxZ = v; updateAwayGoalHitbox() end end,
})
storeElement("AwayGoalHitboxZ", agZ)

local agT = HitboxTab:CreateInput({
    Name = "Away Goal Transparency", CurrentValue = tostring(awayGoalTransparency), PlaceholderText = "1",
    RemoveTextAfterFocusLost = false, Flag = "AwayGoalTransparency",
    Callback = function(Text) local v = tonumber(Text); if v and v >= 0 and v <= 1 then awayGoalTransparency = v; updateAwayGoalHitbox() end end,
})
storeElement("AwayGoalTransparency", agT)

local CosmeticsTab = Window:CreateTab("Cosmetics", "palette")
local DribblesSection = CosmeticsTab:CreateSection("Dribbles")

local drToggle = CosmeticsTab:CreateToggle({
    Name = "Enable Dribbles", CurrentValue = false, Flag = "DribblesToggle",
    Callback = function(Value) dribbleEnabled = Value; updateDribble() end,
})
storeElement("DribblesToggle", drToggle)

local drDropdown = CosmeticsTab:CreateDropdown({
    Name = "Select Dribble",
    Options = {
        "Float", "Penguin Slide", "Front Flip", "Flip", "WC26 Trophy Dribble",
        "Rainbow Flick", "Rivalry Dribble", "Super Dodge", "Step Over",
        "The Marseille Turn", "Special Rainbow Flick", "Golden Sleigh Dribble",
        "Sleigh Dribble", "Glitch Step", "Rainbow Snowboard Carve",
        "Snowboard Carve", "Sombrero Flick", "Tornado Spin", "None"
    },
    CurrentOption = {"Float"}, MultipleOptions = false, Flag = "DribbleDropdown",
    Callback = function(Options) selectedDribble = Options[1]; updateDribble() end,
})
storeElement("DribbleDropdown", drDropdown)

local SideDribblesSection = CosmeticsTab:CreateSection("Side Dribbles")

local sdrToggle = CosmeticsTab:CreateToggle({
    Name = "Enable Side Dribbles", CurrentValue = false, Flag = "SideDribblesToggle",
    Callback = function(Value) sideDribbleEnabled = Value; updateSideDribble() end,
})
storeElement("SideDribblesToggle", sdrToggle)

local sdrDropdown = CosmeticsTab:CreateDropdown({
    Name = "Select Side Dribble",
    Options = {
        "Flair Spin", "Heel to Ball Roll", "Juke", "Hocus Pocus",
        "Portugal Chop", "Snowboard Juke", "Snowman Dribble", "La Croqueta",
        "Ball Roll", "Stepover Out In", "Stepover In Out", "Elastico",
        "Roulette", "None"
    },
    CurrentOption = {"Flair Spin"}, MultipleOptions = false, Flag = "SideDribbleDropdown",
    Callback = function(Options) selectedSideDribble = Options[1]; updateSideDribble() end,
})
storeElement("SideDribbleDropdown", sdrDropdown)

local BallThemesSection = CosmeticsTab:CreateSection("Ball Themes")

local btToggle = CosmeticsTab:CreateToggle({
    Name = "Enable Ball Theme", CurrentValue = false, Flag = "BallThemeToggle",
    Callback = function(Value) ballThemeEnabled = Value; updateBallTheme() end,
})
storeElement("BallThemeToggle", btToggle)

local btDropdown = CosmeticsTab:CreateDropdown({
    Name = "Select Ball Theme",
    Options = {
        "Snowball", "Fireball", "Celestial Awakening Ball", "Inferno Dragon Ball",
        "Thunder Emperor Ball", "Pumpkin Ball", "The Bomb", "Gumball", "Fishbowl",
        "Spiky", "Disco", "8-Bit", "Void Singularity Soccer Ball", "Riley's Football",
        "Atom Ball", "Laser Ball", "ESP Soccer Ball", "Champion Ball", "BvB Ball",
        "Purple BVB Soccer Ball", "Comet", "Influencer Ball", "WC26 Golden Soccer Ball",
        "Crimson Flame", "adidas Trionda Finals Pro Ball", "Reaper Ball",
        "Halloween Pumpkin Ball", "Innocent Smiley", "Prestige Ball Skin",
        "Sakura Spirit", "Roast Turkey Ball", "Turkey Egg Ball", "Fiery Ball",
        "Magic 8 Ball", "Old TV Ball", "Snowy Ball", "Sun Ball", "Soccer Ball",
        "2027 Ball", "Burger Ball", "Festive Ball", "Jingle Crest Striker",
        "Money Bag Football", "Sunset Palms Ball", "Valor Ball", "Snowman Ball",
        "Snowflake Football", "Cube"
    },
    CurrentOption = {"Snowball"}, MultipleOptions = false, Flag = "BallThemeDropdown",
    Callback = function(Options) selectedBallTheme = Options[1]; updateBallTheme() end,
})
storeElement("BallThemeDropdown", btDropdown)

local SettingsTab = Window:CreateTab("Settings", "settings")
local NotificationsSection = SettingsTab:CreateSection("Notifications")

local notifToggle = SettingsTab:CreateToggle({
    Name = "Disable All Notifications", CurrentValue = false, Flag = "DisableAllNotifications",
    Callback = function(Value) notificationsDisabled = Value; applyNotificationBlock() end,
})
storeElement("DisableAllNotifications", notifToggle)

local AppearanceSection = SettingsTab:CreateSection("Appearance")

local themeDropdown = SettingsTab:CreateDropdown({
    Name = "UI Color Theme",
    Options = {
        "Gray", "Amethyst", "Ocean", "Emerald", "Crimson", "Sunset",
        "Rose", "Midnight", "Forest", "Gold", "Ice",
        "Monochrome", "Lavender", "Neon", "Dark"
    },
    CurrentOption = {"Gray"}, MultipleOptions = false, Flag = "ThemeDropdown",
    Callback = function(Options)
        currentThemeName = Options[1]
        currentCustomColor = ""
        applyTheme(currentThemeName, "")
    end,
})
storeElement("ThemeDropdown", themeDropdown)

local colorInput = SettingsTab:CreateInput({
    Name = "Custom Color (HEX)", CurrentValue = "", PlaceholderText = "#8A2BE2",
    RemoveTextAfterFocusLost = false, Flag = "CustomColorHex",
    Callback = function(Text)
        if Text and Text ~= "" then
            currentCustomColor = Text
            applyTheme(currentThemeName, Text)
        end
    end,
})
storeElement("CustomColorHex", colorInput)

local ConfigTab = Window:CreateTab("Config", "save")
local ConfigSection = ConfigTab:CreateSection("Configuration Saving")

loadSlotNames()

slotDropdownRef = ConfigTab:CreateDropdown({
    Name = "Config Slot",
    Options = { slotNames[1], slotNames[2], slotNames[3] },
    CurrentOption = { slotNames[1] },
    MultipleOptions = false, Flag = "ConfigSlotDropdown",
    Callback = function(Options)
        local chosen = Options[1]
        for i, n in ipairs(slotNames) do
            if n == chosen then selectedSlot = i; break end
        end
    end,
})
storeElement("ConfigSlotDropdown", slotDropdownRef)

ConfigTab:CreateInput({
    Name = "Config Name", CurrentValue = configName, PlaceholderText = "My Config",
    RemoveTextAfterFocusLost = false, Flag = "ConfigNameInput",
    Callback = function(Text) if Text and Text ~= "" then configName = Text end end,
})

ConfigTab:CreateButton({
    Name = "Save Config to Slot",
    Callback = function()
        local ok, msg = saveConfigSlot(selectedSlot, configName)
        if not notificationsDisabled then Rayfield:Notify({Title = "KSG HUB", Content = msg, Duration = 3}) end
        print("[KSG HUB Config] " .. tostring(msg))
    end,
})

ConfigTab:CreateButton({
    Name = "Load Config from Slot",
    Callback = function()
        local ok, msg = loadConfigSlot(selectedSlot)
        if not notificationsDisabled then Rayfield:Notify({Title = "KSG HUB", Content = msg, Duration = 3}) end
        print("[KSG HUB Config] " .. tostring(msg))
    end,
})

ConfigTab:CreateButton({
    Name = "Delete Config from Slot",
    Callback = function()
        local ok, msg = deleteConfigSlot(selectedSlot)
        if not notificationsDisabled then Rayfield:Notify({Title = "KSG HUB", Content = msg, Duration = 3}) end
        print("[KSG HUB Config] " .. tostring(msg))
    end,
})

ConfigTab:CreateButton({
    Name = "Slot Info",
    Callback = function()
        local info = getConfigSlotInfo(selectedSlot)
        local msg
        if info then
            msg = "Slot " .. selectedSlot .. ": " .. tostring(info.name) .. " | saved: " .. tostring(info.savedAt)
        else
            msg = "Slot " .. selectedSlot .. " is empty"
        end
        if not notificationsDisabled then Rayfield:Notify({Title = "KSG HUB - Info", Content = msg, Duration = 4}) end
        print("[KSG HUB Config] " .. tostring(msg))
    end,
})

local AboutTab = Window:CreateTab("About", "info")
local Section = AboutTab:CreateSection("About")

AboutTab:CreateParagraph({
    Title = "About",
    Content = "Developed by LazixRobloxx & Ksg.\n\nBuilt for Roblox sports games.\nRefined through experience.\nMade to stand above the rest.\n\nKSG HUB #1."
})

-- ============================================================
-- POST-UI
-- ============================================================
task.defer(function()
    task.wait(0.5)
    replaceBranding()
    installEdgeResize()
    applyTheme(currentThemeName, currentCustomColor)
end)

-- ============================================================
-- HEARTBEAT
-- ============================================================
RunService.Heartbeat:Connect(function()
    updateHitbox()
    updateTackleHitbox()
    updateHomeGoalHitbox()
    updateAwayGoalHitbox()

    if ballTrajectoryEnabled then
        if not trajectoryBall or not trajectoryBall.Parent then
            local foundBall = findTrajectoryFootball()
            if foundBall then connectTrajectoryBall(foundBall) end
        else
            if trajectoryBall:GetAttribute("State") ~= "Possessed" then
                local currentVelocity = trajectoryBall.AssemblyLinearVelocity
                local velocityDelta = (currentVelocity - lastVelocity).Magnitude
                if velocityDelta > KICK_THRESHOLD and not predicting then
                    predictBallTrajectory()
                end
                lastVelocity = currentVelocity
            end
        end
    end
end)
