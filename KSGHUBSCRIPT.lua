local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "KSG HUB",
   Icon = 0,
   LoadingTitle = nil,
   LoadingSubtitle = nil,
   ShowText = "Rafa",
   Theme = "Gray",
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
-- THEME / COLOR SYSTEM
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

local function currentPalette()
    local t = THEMES[currentThemeName] or THEMES.Gray
    if currentCustomColor ~= "" then
        local ok, c = pcall(function() return Color3.fromHex(currentCustomColor) end)
        if ok and c then
            return {
                bg = Color3.fromRGB(20, 20, 24),
                panel = Color3.fromRGB(32, 32, 38),
                button = Color3.fromRGB(44, 44, 52),
                accent = c,
                text = Color3.fromRGB(240, 240, 245)
            }
        end
    end
    return t
end

local function paintObject(obj, p)
    if obj:IsA("Frame") then
        local n = obj.Name:lower()
        if n:find("main") or n:find("root") or n:find("container") then
            pcall(function() obj.BackgroundColor3 = p.bg end)
        elseif n:find("tab") or n:find("section") or n:find("element") or n:find("card") then
            pcall(function() obj.BackgroundColor3 = p.panel end)
        elseif n:find("button") or n:find("btn") or n:find("toggle") then
            pcall(function() obj.BackgroundColor3 = p.button end)
        end
    elseif obj:IsA("TextButton") or obj:IsA("ImageButton") then
        if obj.BackgroundTransparency < 1 then
            pcall(function() obj.BackgroundColor3 = p.button end)
        end
        pcall(function() obj.TextColor3 = p.text end)
        local isAccent = false
        pcall(function() isAccent = obj:GetAttribute("RayfieldAccent") == true end)
        if isAccent then pcall(function() obj.BackgroundColor3 = p.accent end) end
    elseif obj:IsA("TextLabel") then
        pcall(function() obj.TextColor3 = p.text end)
        local isAccent = false
        pcall(function() isAccent = obj:GetAttribute("RayfieldAccent") == true end)
        if isAccent then pcall(function() obj.TextColor3 = p.accent end) end
    elseif obj:IsA("TextBox") then
        pcall(function()
            obj.BackgroundColor3 = p.panel
            obj.TextColor3 = p.text
        end)
    end
end

local function applyThemeToUI()
    local p = currentPalette()
    local containers = { CoreGui, player:WaitForChild("PlayerGui") }
    for _, parent in ipairs(containers) do
        for _, obj in ipairs(parent:GetDescendants()) do
            paintObject(obj, p)
        end
    end
    if currentThemeName and currentThemeName ~= "" then
        pcall(function() Rayfield:SetTheme(currentThemeName) end)
    end
    if currentCustomColor ~= "" then
        local ok, c = pcall(function() return Color3.fromHex(currentCustomColor) end)
        if ok and c then
            pcall(function()
                if Rayfield.ModifyTheme then
                    Rayfield:ModifyTheme({
                        { "Accent", c },
                        { "AccentDark", c:Lerp(Color3.new(0,0,0), 0.35) },
                        { "AccentLight", c:Lerp(Color3.new(1,1,1), 0.35) },
                    })
                end
            end)
        end
    end
end

-- ============================================================
-- RESIZE ZA KRAWĘDŹ (bez góry) – brak widocznego uchwytu
-- ============================================================
local MIN_W, MIN_H = 480, 320
local MAX_W, MAX_H = 1600, 1000
local currentW, currentH = 600, 420

local function clampWindowSize(w, h)
    return math.clamp(w, MIN_W, MAX_W), math.clamp(h, MIN_H, MAX_H)
end

local function findMainFrame()
    local containers = { CoreGui, player:WaitForChild("PlayerGui") }
    for _, parent in ipairs(containers) do
        for _, obj in ipairs(parent:GetDescendants()) do
            if obj:IsA("Frame") and (
                obj.Name:lower():find("main") or
                obj.Name:lower():find("rayfield")
            ) then
                return obj
            end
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

local function ensureFolder()
    if isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
end
local function getConfigPath(slot)
    return CONFIG_FOLDER .. "/config_" .. tostring(slot) .. ".json"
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
            hitbox.Size = Vector3.new(hitboxX, hitboxY, hitboxZ)
            hitbox.Transparency = hitboxTransparency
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
            tackleHitbox.Size = Vector3.new(tackleHitboxX, tackleHitboxY, tackleHitboxZ)
            tackleHitbox.Transparency = tackleHitboxTransparency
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
            hitbox.Size = Vector3.new(homeGoalHitboxX, homeGoalHitboxY, homeGoalHitboxZ)
            hitbox.Transparency = homeGoalTransparency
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
            hitbox.Size = Vector3.new(awayGoalHitboxX, awayGoalHitboxY, awayGoalHitboxZ)
            hitbox.Transparency = awayGoalTransparency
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
        speedConnection = RunService.RenderStepped:Connect(function()
            if humanoid.Parent and humanoid.WalkSpeed ~= walkSpeedValue then
                humanoid.WalkSpeed = walkSpeedValue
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
        jumpConnection = RunService.RenderStepped:Connect(function()
            if humanoid.Parent and humanoid.JumpPower ~= jumpPowerValue then
                humanoid.JumpPower = jumpPowerValue
            end
        end)
    else
        humanoid.JumpPower = originalJumpPower
    end
end

local function updateCameraMaxZoomDistance()
    if cameraZoomEnabled then player.CameraMaxZoomDistance = cameraZoomValue
    else player.CameraMaxZoomDistance = 20 end
end

local function collectConfig()
    return {
        ballTPEnabled = ballTPEnabled,
        ballTPKeybind = ballTPKeybind and ballTPKeybind.Name or "LeftControl",
        ballTrajectoryEnabled = ballTrajectoryEnabled,
        walkSpeedEnabled = walkSpeedEnabled,
        walkSpeedValue = walkSpeedValue,
        jumpPowerEnabled = jumpPowerEnabled,
        jumpPowerValue = jumpPowerValue,
        cameraZoomEnabled = cameraZoomEnabled,
        cameraZoomValue = cameraZoomValue,
        hitboxEnabled = hitboxEnabled,
        hitboxX = hitboxX, hitboxY = hitboxY, hitboxZ = hitboxZ,
        hitboxTransparency = hitboxTransparency,
        tackleHitboxEnabled = tackleHitboxEnabled,
        tackleHitboxX = tackleHitboxX, tackleHitboxY = tackleHitboxY, tackleHitboxZ = tackleHitboxZ,
        tackleHitboxTransparency = tackleHitboxTransparency,
        homeGoalHitboxEnabled = homeGoalHitboxEnabled,
        homeGoalHitboxX = homeGoalHitboxX, homeGoalHitboxY = homeGoalHitboxY, homeGoalHitboxZ = homeGoalHitboxZ,
        homeGoalTransparency = homeGoalTransparency,
        awayGoalHitboxEnabled = awayGoalHitboxEnabled,
        awayGoalHitboxX = awayGoalHitboxX, awayGoalHitboxY = awayGoalHitboxY, awayGoalHitboxZ = awayGoalHitboxZ,
        awayGoalTransparency = awayGoalTransparency,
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
    -- wczytujemy dokładnie to, co jest w pliku – nie mieszamy ze starymi wartościami!
    ballTPEnabled = cfg.ballTPEnabled ~= nil and cfg.ballTPEnabled or false
    if cfg.ballTPKeybind ~= nil then
        local ok, key = pcall(function() return Enum.KeyCode[cfg.ballTPKeybind] end)
        ballTPKeybind = (ok and key) or Enum.KeyCode.LeftControl
    end
    ballTrajectoryEnabled = cfg.ballTrajectoryEnabled ~= nil and cfg.ballTrajectoryEnabled or false
    walkSpeedEnabled = cfg.walkSpeedEnabled ~= nil and cfg.walkSpeedEnabled or false
    walkSpeedValue = cfg.walkSpeedValue or 16
    jumpPowerEnabled = cfg.jumpPowerEnabled ~= nil and cfg.jumpPowerEnabled or false
    jumpPowerValue = cfg.jumpPowerValue or 50
    cameraZoomEnabled = cfg.cameraZoomEnabled ~= nil and cfg.cameraZoomEnabled or false
    cameraZoomValue = cfg.cameraZoomValue or 20
    hitboxEnabled = cfg.hitboxEnabled ~= nil and cfg.hitboxEnabled or false
    hitboxX = cfg.hitboxX or 4.521
    hitboxY = cfg.hitboxY or 5.73
    hitboxZ = cfg.hitboxZ or 2.398
    hitboxTransparency = cfg.hitboxTransparency or 1
    tackleHitboxEnabled = cfg.tackleHitboxEnabled ~= nil and cfg.tackleHitboxEnabled or false
    tackleHitboxX = cfg.tackleHitboxX or 2.57
    tackleHitboxY = cfg.tackleHitboxY or 5.73
    tackleHitboxZ = cfg.tackleHitboxZ or 2.064
    tackleHitboxTransparency = cfg.tackleHitboxTransparency or 1
    homeGoalHitboxEnabled = cfg.homeGoalHitboxEnabled ~= nil and cfg.homeGoalHitboxEnabled or false
    homeGoalHitboxX = cfg.homeGoalHitboxX or 31.327
    homeGoalHitboxY = cfg.homeGoalHitboxY or 11.278
    homeGoalHitboxZ = cfg.homeGoalHitboxZ or 8.289
    homeGoalTransparency = cfg.homeGoalTransparency or 1
    awayGoalHitboxEnabled = cfg.awayGoalHitboxEnabled ~= nil and cfg.awayGoalHitboxEnabled or false
    awayGoalHitboxX = cfg.awayGoalHitboxX or 31.327
    awayGoalHitboxY = cfg.awayGoalHitboxY or 11.278
    awayGoalHitboxZ = cfg.awayGoalHitboxZ or 8.289
    awayGoalTransparency = cfg.awayGoalTransparency or 1
    dribbleEnabled = cfg.dribbleEnabled ~= nil and cfg.dribbleEnabled or false
    selectedDribble = cfg.selectedDribble or "Float"
    sideDribbleEnabled = cfg.sideDribbleEnabled ~= nil and cfg.sideDribbleEnabled or false
    selectedSideDribble = cfg.selectedSideDribble or "Flair Spin"
    ballThemeEnabled = cfg.ballThemeEnabled ~= nil and cfg.ballThemeEnabled or false
    selectedBallTheme = cfg.selectedBallTheme or "Snowball"
    notificationsDisabled = cfg.notificationsDisabled ~= nil and cfg.notificationsDisabled or false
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
    applyThemeToUI()

    -- wymuś odświeżenie UI Rayfielda (SetFlags)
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

-- odświeżanie tylko aktywnego slota
local function refreshSlotDropdown()
    if slotDropdownRef then
        pcall(function() slotDropdownRef:SetValue(slotNames[selectedSlot]) end)
    end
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
    local writeOk, writeErr = pcall(function() writefile(getConfigPath(slot), encoded) end)
    if not writeOk then return false, "File write failed: " .. tostring(writeErr) end
    slotNames[slot] = data.name
    refreshSlotDropdown()
    return true, "Saved: " .. data.name
end

local function loadConfigSlot(slot)
    ensureFolder()
    local path = getConfigPath(slot)
    if not isfile or not isfile(path) then return false, "No saved config in slot " .. tostring(slot) end
    local ok, content = pcall(function() return readfile(path) end)
    if not ok then return false, "File read failed" end
    local decodeOk, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not decodeOk or type(data) ~= "table" then return false, "Corrupted config file" end
    applyConfig(data.settings or data)
    if data.name then slotNames[slot] = data.name end
    refreshSlotDropdown()
    return true, "Loaded: " .. tostring(data.name or ("Slot " .. slot))
end

local function deleteConfigSlot(slot)
    ensureFolder()
    local path = getConfigPath(slot)
    if not isfile or not isfile(path) then return false, "Slot is empty" end
    local ok, err = pcall(function() delfile(path) end)
    if not ok then return false, "Delete failed: " .. tostring(err) end
    slotNames[slot] = "Slot " .. tostring(slot)
    refreshSlotDropdown()
    return true, "Deleted slot " .. tostring(slot)
end

local function getConfigSlotInfo(slot)
    ensureFolder()
    local path = getConfigPath(slot)
    if not isfile or not isfile(path) then return nil end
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

MiscTab:CreateToggle({
    Name = "Ball TP", CurrentValue = false, Flag = "BallTP",
    Callback = function(Value) ballTPEnabled = Value end,
})

MiscTab:CreateKeybind({
    Name = "Ball TP Keybind", CurrentKeybind = "LeftControl", HoldToInteract = false, Flag = "BallTPKeybind",
    Callback = function() if ballTPEnabled then teleportFootball() end end,
})

local BallTrajectorySection = MiscTab:CreateSection("Ball Trajectory")

MiscTab:CreateToggle({
    Name = "Ball Trajectory", CurrentValue = false, Flag = "BallTrajectoryToggle",
    Callback = function(Value) ballTrajectoryEnabled = Value; if not Value then clearTrajectoryLine() end end,
})

local WalkspeedSection = MiscTab:CreateSection("Walkspeed")

MiscTab:CreateToggle({
    Name = "Walkspeed", CurrentValue = false, Flag = "WalkspeedToggle",
    Callback = function(Value) walkSpeedEnabled = Value; updateWalkSpeed() end,
})

MiscTab:CreateInput({
    Name = "Walkspeed Value", CurrentValue = tostring(walkSpeedValue), PlaceholderText = "16",
    RemoveTextAfterFocusLost = false, Flag = "WalkspeedValue",
    Callback = function(Text) local value = tonumber(Text); if value then walkSpeedValue = value; updateWalkSpeed() end end,
})

local Section = MiscTab:CreateSection("JumpPower")

MiscTab:CreateToggle({
    Name = "JumpPower", CurrentValue = false, Flag = "JumpPowerToggle",
    Callback = function(Value) jumpPowerEnabled = Value; updateJumpPower() end,
})

MiscTab:CreateInput({
    Name = "JumpPower Value", CurrentValue = tostring(jumpPowerValue), PlaceholderText = "50",
    RemoveTextAfterFocusLost = false, Flag = "JumpPowerValue",
    Callback = function(Text) local value = tonumber(Text); if value then jumpPowerValue = value; updateJumpPower() end end,
})

local CameraZoomSection = MiscTab:CreateSection("Camera Zoom")

MiscTab:CreateToggle({
    Name = "Camera Max Zoom", CurrentValue = false, Flag = "CameraMaxZoomToggle",
    Callback = function(Value) cameraZoomEnabled = Value; updateCameraMaxZoomDistance() end,
})

MiscTab:CreateInput({
    Name = "Camera Max Zoom Distance", CurrentValue = tostring(cameraZoomValue), PlaceholderText = "20",
    RemoveTextAfterFocusLost = false, Flag = "CameraMaxZoomValue",
    Callback = function(Text) local value = tonumber(Text); if value and value >= 0 then cameraZoomValue = value; updateCameraMaxZoomDistance() end end,
})

local HitboxTab = Window:CreateTab("Hitbox", "box")
local HitboxSection = HitboxTab:CreateSection("Hitbox")

HitboxTab:CreateToggle({
   Name = "Hitbox", CurrentValue = false, Flag = "HitboxToggle",
   Callback = function(Value) hitboxEnabled = Value; updateHitbox() end,
})

HitboxTab:CreateInput({
   Name = "Hitbox (X)", CurrentValue = tostring(hitboxX), PlaceholderText = "4.521",
   RemoveTextAfterFocusLost = false, Flag = "HitboxX",
   Callback = function(Text) local v = tonumber(Text); if v then hitboxX = v; updateHitbox() end end,
})

HitboxTab:CreateInput({
   Name = "Hitbox (Y)", CurrentValue = tostring(hitboxY), PlaceholderText = "5.73",
   RemoveTextAfterFocusLost = false, Flag = "HitboxY",
   Callback = function(Text) local v = tonumber(Text); if v then hitboxY = v; updateHitbox() end end,
})

HitboxTab:CreateInput({
   Name = "Hitbox (Z)", CurrentValue = tostring(hitboxZ), PlaceholderText = "2.398",
   RemoveTextAfterFocusLost = false, Flag = "HitboxZ",
   Callback = function(Text) local v = tonumber(Text); if v then hitboxZ = v; updateHitbox() end end,
})

HitboxTab:CreateInput({
   Name = "Hitbox Transparency", CurrentValue = tostring(hitboxTransparency), PlaceholderText = "1",
   RemoveTextAfterFocusLost = false, Flag = "HitboxTransparency",
   Callback = function(Text) local v = tonumber(Text); if v and v >= 0 and v <= 1 then hitboxTransparency = v; updateHitbox() end end,
})

local TackleSection = HitboxTab:CreateSection("TackleHitbox")

HitboxTab:CreateToggle({
   Name = "TackleHitbox", CurrentValue = false, Flag = "TackleHitboxToggle",
   Callback = function(Value) tackleHitboxEnabled = Value; updateTackleHitbox() end,
})

HitboxTab:CreateInput({
   Name = "TackleHitbox (X)", CurrentValue = tostring(tackleHitboxX), PlaceholderText = "2.57",
   RemoveTextAfterFocusLost = false, Flag = "TackleHitboxX",
   Callback = function(Text) local v = tonumber(Text); if v then tackleHitboxX = v; updateTackleHitbox() end end,
})

HitboxTab:CreateInput({
   Name = "TackleHitbox (Y)", CurrentValue = tostring(tackleHitboxY), PlaceholderText = "5.73",
   RemoveTextAfterFocusLost = false, Flag = "TackleHitboxY",
   Callback = function(Text) local v = tonumber(Text); if v then tackleHitboxY = v; updateTackleHitbox() end end,
})

HitboxTab:CreateInput({
   Name = "TackleHitbox (Z)", CurrentValue = tostring(tackleHitboxZ), PlaceholderText = "2.064",
   RemoveTextAfterFocusLost = false, Flag = "TackleHitboxZ",
   Callback = function(Text) local v = tonumber(Text); if v then tackleHitboxZ = v; updateTackleHitbox() end end,
})

HitboxTab:CreateInput({
   Name = "TackleHitbox Transparency", CurrentValue = tostring(tackleHitboxTransparency), PlaceholderText = "1",
   RemoveTextAfterFocusLost = false, Flag = "TackleHitboxTransparency",
   Callback = function(Text) local v = tonumber(Text); if v and v >= 0 and v <= 1 then tackleHitboxTransparency = v; updateTackleHitbox() end end,
})

local HomeGoalSection = HitboxTab:CreateSection("Home Goal Hitbox")

HitboxTab:CreateToggle({
    Name = "Home Goal Hitbox", CurrentValue = false, Flag = "HomeGoalHitboxToggle",
    Callback = function(Value) homeGoalHitboxEnabled = Value; updateHomeGoalHitbox() end,
})

HitboxTab:CreateInput({
    Name = "Home Goal Hitbox (X)", CurrentValue = tostring(homeGoalHitboxX), PlaceholderText = "31.327",
    RemoveTextAfterFocusLost = false, Flag = "HomeGoalHitboxX",
    Callback = function(Text) local v = tonumber(Text); if v then homeGoalHitboxX = v; updateHomeGoalHitbox() end end,
})

HitboxTab:CreateInput({
    Name = "Home Goal Hitbox (Y)", CurrentValue = tostring(homeGoalHitboxY), PlaceholderText = "11.278",
    RemoveTextAfterFocusLost = false, Flag = "HomeGoalHitboxY",
    Callback = function(Text) local v = tonumber(Text); if v then homeGoalHitboxY = v; updateHomeGoalHitbox() end end,
})

HitboxTab:CreateInput({
    Name = "Home Goal Hitbox (Z)", CurrentValue = tostring(homeGoalHitboxZ), PlaceholderText = "8.289",
    RemoveTextAfterFocusLost = false, Flag = "HomeGoalHitboxZ",
    Callback = function(Text) local v = tonumber(Text); if v then homeGoalHitboxZ = v; updateHomeGoalHitbox() end end,
})

HitboxTab:CreateInput({
    Name = "Home Goal Transparency", CurrentValue = tostring(homeGoalTransparency), PlaceholderText = "1",
    RemoveTextAfterFocusLost = false, Flag = "HomeGoalTransparency",
    Callback = function(Text) local v = tonumber(Text); if v and v >= 0 and v <= 1 then homeGoalTransparency = v; updateHomeGoalHitbox() end end,
})

local AwayGoalSection = HitboxTab:CreateSection("Away Goal Hitbox")

HitboxTab:CreateToggle({
    Name = "Away Goal Hitbox", CurrentValue = false, Flag = "AwayGoalHitboxToggle",
    Callback = function(Value) awayGoalHitboxEnabled = Value; updateAwayGoalHitbox() end,
})

HitboxTab:CreateInput({
    Name = "Away Goal Hitbox (X)", CurrentValue = tostring(awayGoalHitboxX), PlaceholderText = "31.327",
    RemoveTextAfterFocusLost = false, Flag = "AwayGoalHitboxX",
    Callback = function(Text) local v = tonumber(Text); if v then awayGoalHitboxX = v; updateAwayGoalHitbox() end end,
})

HitboxTab:CreateInput({
    Name = "Away Goal Hitbox (Y)", CurrentValue = tostring(awayGoalHitboxY), PlaceholderText = "11.278",
    RemoveTextAfterFocusLost = false, Flag = "AwayGoalHitboxY",
    Callback = function(Text) local v = tonumber(Text); if v then awayGoalHitboxY = v; updateAwayGoalHitbox() end end,
})

HitboxTab:CreateInput({
    Name = "Away Goal Hitbox (Z)", CurrentValue = tostring(awayGoalHitboxZ), PlaceholderText = "8.289",
    RemoveTextAfterFocusLost = false, Flag = "AwayGoalHitboxZ",
    Callback = function(Text) local v = tonumber(Text); if v then awayGoalHitboxZ = v; updateAwayGoalHitbox() end end,
})

HitboxTab:CreateInput({
    Name = "Away Goal Transparency", CurrentValue = tostring(awayGoalTransparency), PlaceholderText = "1",
    RemoveTextAfterFocusLost = false, Flag = "AwayGoalTransparency",
    Callback = function(Text) local v = tonumber(Text); if v and v >= 0 and v <= 1 then awayGoalTransparency = v; updateAwayGoalHitbox() end end,
})

local CosmeticsTab = Window:CreateTab("Cosmetics", "palette")
local DribblesSection = CosmeticsTab:CreateSection("Dribbles")

CosmeticsTab:CreateToggle({
    Name = "Enable Dribbles", CurrentValue = false, Flag = "DribblesToggle",
    Callback = function(Value) dribbleEnabled = Value; updateDribble() end,
})

CosmeticsTab:CreateDropdown({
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

local SideDribblesSection = CosmeticsTab:CreateSection("Side Dribbles")

CosmeticsTab:CreateToggle({
    Name = "Enable Side Dribbles", CurrentValue = false, Flag = "SideDribblesToggle",
    Callback = function(Value) sideDribbleEnabled = Value; updateSideDribble() end,
})

CosmeticsTab:CreateDropdown({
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

local BallThemesSection = CosmeticsTab:CreateSection("Ball Themes")

CosmeticsTab:CreateToggle({
    Name = "Enable Ball Theme", CurrentValue = false, Flag = "BallThemeToggle",
    Callback = function(Value) ballThemeEnabled = Value; updateBallTheme() end,
})

CosmeticsTab:CreateDropdown({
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

local SettingsTab = Window:CreateTab("Settings", "settings")
local NotificationsSection = SettingsTab:CreateSection("Notifications")

SettingsTab:CreateToggle({
    Name = "Disable All Notifications", CurrentValue = false, Flag = "DisableAllNotifications",
    Callback = function(Value) notificationsDisabled = Value; applyNotificationBlock() end,
})

local AppearanceSection = SettingsTab:CreateSection("Appearance")

SettingsTab:CreateDropdown({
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
        applyThemeToUI()
    end,
})

SettingsTab:CreateInput({
    Name = "Custom Color (HEX)", CurrentValue = "", PlaceholderText = "#8A2BE2",
    RemoveTextAfterFocusLost = false, Flag = "CustomColorHex",
    Callback = function(Text)
        if Text and Text ~= "" then
            currentCustomColor = Text
            applyThemeToUI()
        end
    end,
})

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
    applyThemeToUI()
end)

task.spawn(function()
    while true do
        task.wait(1)
        replaceBranding()
        applyThemeToUI()
    end
end)

-- Nasłuch nowo dodanych elementów UI (przemalowanie na bieżąco)
local function watchNewUI(parent)
    parent.DescendantAdded:Connect(function(obj)
        task.defer(function()
            local p = currentPalette()
            paintObject(obj, p)
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                pcall(function()
                    if obj.Text:lower():find("rayfield") then obj.Text = "Rafa" end
                    if obj.Text == "button" then obj.Text = "" end
                end)
            end
        end)
    end)
end
pcall(function() watchNewUI(CoreGui) end)
pcall(function() watchNewUI(player:WaitForChild("PlayerGui")) end)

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
