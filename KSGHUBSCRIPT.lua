local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Window = Rayfield:CreateWindow({
    name = "KSG HUB",
    subtitle = "by LazixRobloxx",
    sidebarLayout = false,
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- ============================================================
-- NOTIFICATION CONTROL (best effort)
-- ============================================================
local notificationsDisabled = false

local function applyNotificationBlock()
    -- Gen2 może mieć własny system; próbujemy ukryć ewentualne toasty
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
-- THEME SYSTEM (Gen2 – próby SetTheme/ModifyTheme)
-- ============================================================
local currentThemeName = "Gray"
local currentCustomColor = ""

local THEME_MAP = {
    Gray       = "Dark",
    Amethyst   = "Amethyst",
    Ocean      = "Ocean",
    Emerald    = "Green",
    Crimson    = "Crimson",
    Sunset     = "Orange",
    Rose       = "Pink",
    Midnight   = "Midnight",
    Forest     = "Green",
    Gold       = "Yellow",
    Ice        = "Cyan",
    Monochrome = "Monochrome",
    Lavender   = "Violet",
    Neon       = "Cyan",
    Dark       = "Dark",
}

local function applyTheme(themeName, customHex)
    local mapped = THEME_MAP[themeName] or "Dark"
    pcall(function() Rayfield:SetTheme(mapped) end)
    pcall(function() Window:SetTheme(mapped) end)
    if customHex and customHex ~= "" then
        local ok, color = pcall(function() return Color3.fromHex(customHex) end)
        if ok and color then
            pcall(function()
                if Rayfield.ModifyTheme then
                    Rayfield:ModifyTheme({
                        {"Accent", color},
                        {"AccentDark", color:Lerp(Color3.new(0,0,0), 0.35)},
                        {"AccentLight", color:Lerp(Color3.new(1,1,1), 0.35)},
                    })
                elseif Window.ModifyTheme then
                    Window:ModifyTheme({
                        {"Accent", color},
                        {"AccentDark", color:Lerp(Color3.new(0,0,0), 0.35)},
                        {"AccentLight", color:Lerp(Color3.new(1,1,1), 0.35)},
                    })
                end
            end)
        end
    end
end

-- ============================================================
-- BRANDING / RESIZE (best effort)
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
        end
    end
end

local MIN_W, MIN_H = 480, 320
local MAX_W, MAX_H = 1600, 1000
local currentW, currentH = 600, 420

local function findMainFrame()
    local containers = { CoreGui, player:WaitForChild("PlayerGui") }
    for _, parent in ipairs(containers) do
        for _, obj in ipairs(parent:GetDescendants()) do
            if obj:IsA("Frame") and (
                obj.Name:lower():find("main") or
                obj.Name:lower():find("root") or
                obj.Name:lower():find("window")
            ) then
                return obj
            end
        end
    end
    return nil
end

local function installEdgeResize()
    local frame = findMainFrame()
    if not frame then return end
    if frame:GetAttribute("KSG_ResizeInstalled") then return end
    frame:SetAttribute("KSG_ResizeInstalled", true)

    local thickness = 6
    local sides = {
        { size = UDim2.new(0, thickness, 1, 0), pos = UDim2.new(0, 0, 0, 0), dirX = -1, dirY = 0 },
        { size = UDim2.new(0, thickness, 1, 0), pos = UDim2.new(1, -thickness, 0, 0), dirX = 1, dirY = 0 },
        { size = UDim2.new(1, 0, 0, thickness), pos = UDim2.new(0, 0, 1, -thickness), dirX = 0, dirY = 1 },
    }
    for _, s in ipairs(sides) do
        local strip = Instance.new("Frame")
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
                local w = math.clamp(startSize.X + delta.X * s.dirX, MIN_W, MAX_W)
                local h = math.clamp(startSize.Y + delta.Y * s.dirY, MIN_H, MAX_H)
                currentW, currentH = w, h
                pcall(function() frame.Size = UDim2.new(0, w, 0, h) end)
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
-- CONFIG SYSTEM (flagi Gen2 + własne pliki JSON)
-- ============================================================
local CONFIG_FOLDER = "KSG_HUB"
local slotNames = { "Slot 1", "Slot 2", "Slot 3" }
local selectedSlot = 1
local configName = "My Config"
local slotDropdown = nil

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
-- CONFIG COLLECT / APPLY / SYNC (flagi Gen2)
-- ============================================================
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

local function syncUI()
    local function safeSet(flag, value)
        pcall(function() Window:Set(flag, value) end)
    end
    safeSet("BallTP", ballTPEnabled)
    safeSet("BallTPKeybind", ballTPKeybind)
    safeSet("BallTrajectoryToggle", ballTrajectoryEnabled)
    safeSet("WalkspeedToggle", walkSpeedEnabled)
    safeSet("WalkspeedValue", tostring(walkSpeedValue))
    safeSet("JumpPowerToggle", jumpPowerEnabled)
    safeSet("JumpPowerValue", tostring(jumpPowerValue))
    safeSet("CameraMaxZoomToggle", cameraZoomEnabled)
    safeSet("CameraMaxZoomValue", tostring(cameraZoomValue))
    safeSet("HitboxToggle", hitboxEnabled)
    safeSet("HitboxX", tostring(hitboxX))
    safeSet("HitboxY", tostring(hitboxY))
    safeSet("HitboxZ", tostring(hitboxZ))
    safeSet("HitboxTransparency", tostring(hitboxTransparency))
    safeSet("TackleHitboxToggle", tackleHitboxEnabled)
    safeSet("TackleHitboxX", tostring(tackleHitboxX))
    safeSet("TackleHitboxY", tostring(tackleHitboxY))
    safeSet("TackleHitboxZ", tostring(tackleHitboxZ))
    safeSet("TackleHitboxTransparency", tostring(tackleHitboxTransparency))
    safeSet("HomeGoalHitboxToggle", homeGoalHitboxEnabled)
    safeSet("HomeGoalHitboxX", tostring(homeGoalHitboxX))
    safeSet("HomeGoalHitboxY", tostring(homeGoalHitboxY))
    safeSet("HomeGoalHitboxZ", tostring(homeGoalHitboxZ))
    safeSet("HomeGoalTransparency", tostring(homeGoalTransparency))
    safeSet("AwayGoalHitboxToggle", awayGoalHitboxEnabled)
    safeSet("AwayGoalHitboxX", tostring(awayGoalHitboxX))
    safeSet("AwayGoalHitboxY", tostring(awayGoalHitboxY))
    safeSet("AwayGoalHitboxZ", tostring(awayGoalHitboxZ))
    safeSet("AwayGoalTransparency", tostring(awayGoalTransparency))
    safeSet("DribblesToggle", dribbleEnabled)
    safeSet("DribbleDropdown", {selectedDribble})
    safeSet("SideDribblesToggle", sideDribbleEnabled)
    safeSet("SideDribbleDropdown", {selectedSideDribble})
    safeSet("BallThemeToggle", ballThemeEnabled)
    safeSet("BallThemeDropdown", {selectedBallTheme})
    safeSet("DisableAllNotifications", notificationsDisabled)
    safeSet("ThemeDropdown", {currentThemeName})
    safeSet("CustomColorHex", currentCustomColor)
    safeSet("ConfigSlotDropdown", {slotNames[selectedSlot]})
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
    syncUI()
end

local function updateSlotDropdownOptions()
    local opts = { slotNames[1], slotNames[2], slotNames[3] }
    if slotDropdown then
        pcall(function() slotDropdown:SetOptions(opts) end)
        pcall(function() slotDropdown.options = opts end)
        pcall(function() slotDropdown:Refresh() end)
    end
    pcall(function() Window:Set("ConfigSlotDropdown", {slotNames[selectedSlot]}) end)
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
    if not writeOk then return false, "File write failed: " .. tostring(writeErr) end
    slotNames[slot] = data.name
    updateSlotDropdownOptions()
    return true, "Saved: " .. data.name
end

local function loadConfigSlot(slot)
    local path = getConfigPath(slot)
    local isFileOk, isFile = pcall(function() return isfile(path) end)
    if not isFileOk or not isFile then return false, "No saved config in slot " .. tostring(slot) end
    local ok, content = pcall(function() return readfile(path) end)
    if not ok then return false, "File read failed" end
    local decodeOk, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not decodeOk or type(data) ~= "table" then return false, "Corrupted config file" end
    applyConfig(data.settings or data)
    if data.name then slotNames[slot] = data.name end
    updateSlotDropdownOptions()
    return true, "Loaded: " .. tostring(data.name or ("Slot " .. slot))
end

local function deleteConfigSlot(slot)
    local path = getConfigPath(slot)
    local isFileOk, isFile = pcall(function() return isfile(path) end)
    if not isFileOk or not isFile then return false, "Slot is empty" end
    local ok, err = pcall(function() delfile(path) end)
    if not ok then return false, "Delete failed: " .. tostring(err) end
    slotNames[slot] = "Slot " .. tostring(slot)
    updateSlotDropdownOptions()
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
-- UI (Rayfield Gen2)
-- ============================================================
local MiscTab = Window:CreateTab({ name = "Misc" })
MiscTab:CreateSection({ name = "Ball TP" })

MiscTab:CreateToggle({
    name = "Ball TP",
    value = false,
    flag = "BallTP",
    callback = function(value) ballTPEnabled = value end,
})

MiscTab:CreateKeybind({
    name = "Ball TP Keybind",
    value = "LeftControl",
    flag = "BallTPKeybind",
    callback = function(key)
        if ballTPEnabled then teleportFootball() end
    end,
})

MiscTab:CreateSection({ name = "Ball Trajectory" })

MiscTab:CreateToggle({
    name = "Ball Trajectory",
    value = false,
    flag = "BallTrajectoryToggle",
    callback = function(value)
        ballTrajectoryEnabled = value
        if not value then clearTrajectoryLine() end
    end,
})

MiscTab:CreateSection({ name = "Walkspeed" })

MiscTab:CreateToggle({
    name = "Walkspeed",
    value = false,
    flag = "WalkspeedToggle",
    callback = function(value)
        walkSpeedEnabled = value
        updateWalkSpeed()
    end,
})

MiscTab:CreateInput({
    name = "Walkspeed Value",
    value = tostring(walkSpeedValue),
    min = 0, max = 500,
    flag = "WalkspeedValue",
    callback = function(text)
        local v = tonumber(text)
        if v then
            walkSpeedValue = v
            updateWalkSpeed()
        end
    end,
})

MiscTab:CreateSection({ name = "JumpPower" })

MiscTab:CreateToggle({
    name = "JumpPower",
    value = false,
    flag = "JumpPowerToggle",
    callback = function(value)
        jumpPowerEnabled = value
        updateJumpPower()
    end,
})

MiscTab:CreateInput({
    name = "JumpPower Value",
    value = tostring(jumpPowerValue),
    min = 0, max = 500,
    flag = "JumpPowerValue",
    callback = function(text)
        local v = tonumber(text)
        if v then
            jumpPowerValue = v
            updateJumpPower()
        end
    end,
})

MiscTab:CreateSection({ name = "Camera Zoom" })

MiscTab:CreateToggle({
    name = "Camera Max Zoom",
    value = false,
    flag = "CameraMaxZoomToggle",
    callback = function(value)
        cameraZoomEnabled = value
        updateCameraMaxZoomDistance()
    end,
})

MiscTab:CreateInput({
    name = "Camera Max Zoom Distance",
    value = tostring(cameraZoomValue),
    min = 0, max = 500,
    flag = "CameraMaxZoomValue",
    callback = function(text)
        local v = tonumber(text)
        if v and v >= 0 then
            cameraZoomValue = v
            updateCameraMaxZoomDistance()
        end
    end,
})

local HitboxTab = Window:CreateTab({ name = "Hitbox" })
HitboxTab:CreateSection({ name = "Hitbox" })

HitboxTab:CreateToggle({
    name = "Hitbox",
    value = false,
    flag = "HitboxToggle",
    callback = function(value) hitboxEnabled = value; updateHitbox() end,
})

HitboxTab:CreateInput({
    name = "Hitbox (X)",
    value = tostring(hitboxX),
    min = 0, max = 100,
    flag = "HitboxX",
    callback = function(text)
        local v = tonumber(text)
        if v then hitboxX = v; updateHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Hitbox (Y)",
    value = tostring(hitboxY),
    min = 0, max = 100,
    flag = "HitboxY",
    callback = function(text)
        local v = tonumber(text)
        if v then hitboxY = v; updateHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Hitbox (Z)",
    value = tostring(hitboxZ),
    min = 0, max = 100,
    flag = "HitboxZ",
    callback = function(text)
        local v = tonumber(text)
        if v then hitboxZ = v; updateHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Hitbox Transparency",
    value = tostring(hitboxTransparency),
    min = 0, max = 1,
    flag = "HitboxTransparency",
    callback = function(text)
        local v = tonumber(text)
        if v and v >= 0 and v <= 1 then hitboxTransparency = v; updateHitbox() end
    end,
})

HitboxTab:CreateSection({ name = "TackleHitbox" })

HitboxTab:CreateToggle({
    name = "TackleHitbox",
    value = false,
    flag = "TackleHitboxToggle",
    callback = function(value) tackleHitboxEnabled = value; updateTackleHitbox() end,
})

HitboxTab:CreateInput({
    name = "TackleHitbox (X)",
    value = tostring(tackleHitboxX),
    min = 0, max = 100,
    flag = "TackleHitboxX",
    callback = function(text)
        local v = tonumber(text)
        if v then tackleHitboxX = v; updateTackleHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "TackleHitbox (Y)",
    value = tostring(tackleHitboxY),
    min = 0, max = 100,
    flag = "TackleHitboxY",
    callback = function(text)
        local v = tonumber(text)
        if v then tackleHitboxY = v; updateTackleHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "TackleHitbox (Z)",
    value = tostring(tackleHitboxZ),
    min = 0, max = 100,
    flag = "TackleHitboxZ",
    callback = function(text)
        local v = tonumber(text)
        if v then tackleHitboxZ = v; updateTackleHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "TackleHitbox Transparency",
    value = tostring(tackleHitboxTransparency),
    min = 0, max = 1,
    flag = "TackleHitboxTransparency",
    callback = function(text)
        local v = tonumber(text)
        if v and v >= 0 and v <= 1 then tackleHitboxTransparency = v; updateTackleHitbox() end
    end,
})

HitboxTab:CreateSection({ name = "Home Goal Hitbox" })

HitboxTab:CreateToggle({
    name = "Home Goal Hitbox",
    value = false,
    flag = "HomeGoalHitboxToggle",
    callback = function(value) homeGoalHitboxEnabled = value; updateHomeGoalHitbox() end,
})

HitboxTab:CreateInput({
    name = "Home Goal Hitbox (X)",
    value = tostring(homeGoalHitboxX),
    min = 0, max = 200,
    flag = "HomeGoalHitboxX",
    callback = function(text)
        local v = tonumber(text)
        if v then homeGoalHitboxX = v; updateHomeGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Home Goal Hitbox (Y)",
    value = tostring(homeGoalHitboxY),
    min = 0, max = 200,
    flag = "HomeGoalHitboxY",
    callback = function(text)
        local v = tonumber(text)
        if v then homeGoalHitboxY = v; updateHomeGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Home Goal Hitbox (Z)",
    value = tostring(homeGoalHitboxZ),
    min = 0, max = 200,
    flag = "HomeGoalHitboxZ",
    callback = function(text)
        local v = tonumber(text)
        if v then homeGoalHitboxZ = v; updateHomeGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Home Goal Transparency",
    value = tostring(homeGoalTransparency),
    min = 0, max = 1,
    flag = "HomeGoalTransparency",
    callback = function(text)
        local v = tonumber(text)
        if v and v >= 0 and v <= 1 then homeGoalTransparency = v; updateHomeGoalHitbox() end
    end,
})

HitboxTab:CreateSection({ name = "Away Goal Hitbox" })

HitboxTab:CreateToggle({
    name = "Away Goal Hitbox",
    value = false,
    flag = "AwayGoalHitboxToggle",
    callback = function(value) awayGoalHitboxEnabled = value; updateAwayGoalHitbox() end,
})

HitboxTab:CreateInput({
    name = "Away Goal Hitbox (X)",
    value = tostring(awayGoalHitboxX),
    min = 0, max = 200,
    flag = "AwayGoalHitboxX",
    callback = function(text)
        local v = tonumber(text)
        if v then awayGoalHitboxX = v; updateAwayGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Away Goal Hitbox (Y)",
    value = tostring(awayGoalHitboxY),
    min = 0, max = 200,
    flag = "AwayGoalHitboxY",
    callback = function(text)
        local v = tonumber(text)
        if v then awayGoalHitboxY = v; updateAwayGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Away Goal Hitbox (Z)",
    value = tostring(awayGoalHitboxZ),
    min = 0, max = 200,
    flag = "AwayGoalHitboxZ",
    callback = function(text)
        local v = tonumber(text)
        if v then awayGoalHitboxZ = v; updateAwayGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Away Goal Transparency",
    value = tostring(awayGoalTransparency),
    min = 0, max = 1,
    flag = "AwayGoalTransparency",
    callback = function(text)
        local v = tonumber(text)
        if v and v >= 0 and v <= 1 then awayGoalTransparency = v; updateAwayGoalHitbox() end
    end,
})

local CosmeticsTab = Window:CreateTab({ name = "Cosmetics" })
CosmeticsTab:CreateSection({ name = "Dribbles" })

CosmeticsTab:CreateToggle({
    name = "Enable Dribbles",
    value = false,
    flag = "DribblesToggle",
    callback = function(value) dribbleEnabled = value; updateDribble() end,
})

CosmeticsTab:CreateDropdown({
    name = "Select Dribble",
    options = {
        "Float", "Penguin Slide", "Front Flip", "Flip", "WC26 Trophy Dribble",
        "Rainbow Flick", "Rivalry Dribble", "Super Dodge", "Step Over",
        "The Marseille Turn", "Special Rainbow Flick", "Golden Sleigh Dribble",
        "Sleigh Dribble", "Glitch Step", "Rainbow Snowboard Carve",
        "Snowboard Carve", "Sombrero Flick", "Tornado Spin", "None"
    },
    value = {"Float"},
    multiple = false,
    flag = "DribbleDropdown",
    callback = function(selected)
        local val = type(selected) == "table" and selected[1] or selected
        selectedDribble = val
        updateDribble()
    end,
})

CosmeticsTab:CreateSection({ name = "Side Dribbles" })

CosmeticsTab:CreateToggle({
    name = "Enable Side Dribbles",
    value = false,
    flag = "SideDribblesToggle",
    callback = function(value) sideDribbleEnabled = value; updateSideDribble() end,
})

CosmeticsTab:CreateDropdown({
    name = "Select Side Dribble",
    options = {
        "Flair Spin", "Heel to Ball Roll", "Juke", "Hocus Pocus",
        "Portugal Chop", "Snowboard Juke", "Snowman Dribble", "La Croqueta",
        "Ball Roll", "Stepover Out In", "Stepover In Out", "Elastico",
        "Roulette", "None"
    },
    value = {"Flair Spin"},
    multiple = false,
    flag = "SideDribbleDropdown",
    callback = function(selected)
        local val = type(selected) == "table" and selected[1] or selected
        selectedSideDribble = val
        updateSideDribble()
    end,
})

CosmeticsTab:CreateSection({ name = "Ball Themes" })

CosmeticsTab:CreateToggle({
    name = "Enable Ball Theme",
    value = false,
    flag = "BallThemeToggle",
    callback = function(value) ballThemeEnabled = value; updateBallTheme() end,
})

CosmeticsTab:CreateDropdown({
    name = "Select Ball Theme",
    options = {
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
    value = {"Snowball"},
    multiple = false,
    flag = "BallThemeDropdown",
    callback = function(selected)
        local val = type(selected) == "table" and selected[1] or selected
        selectedBallTheme = val
        updateBallTheme()
    end,
})

local SettingsTab = Window:CreateTab({ name = "Settings" })
SettingsTab:CreateSection({ name = "Notifications" })

SettingsTab:CreateToggle({
    name = "Disable All Notifications",
    value = false,
    flag = "DisableAllNotifications",
    callback = function(value)
        notificationsDisabled = value
        applyNotificationBlock()
    end,
})

SettingsTab:CreateSection({ name = "Appearance" })

SettingsTab:CreateDropdown({
    name = "UI Color Theme",
    options = {
        "Gray", "Amethyst", "Ocean", "Emerald", "Crimson", "Sunset",
        "Rose", "Midnight", "Forest", "Gold", "Ice",
        "Monochrome", "Lavender", "Neon", "Dark"
    },
    value = {"Gray"},
    multiple = false,
    flag = "ThemeDropdown",
    callback = function(selected)
        local val = type(selected) == "table" and selected[1] or selected
        currentThemeName = val
        currentCustomColor = ""
        applyTheme(currentThemeName, "")
    end,
})

SettingsTab:CreateInput({
    name = "Custom Color (HEX)",
    value = "",
    flag = "CustomColorHex",
    callback = function(text)
        if text and text ~= "" then
            currentCustomColor = text
            applyTheme(currentThemeName, text)
        end
    end,
})

local ConfigTab = Window:CreateTab({ name = "Config" })
ConfigTab:CreateSection({ name = "Configuration Saving" })

loadSlotNames()

slotDropdown = ConfigTab:CreateDropdown({
    name = "Config Slot",
    options = { slotNames[1], slotNames[2], slotNames[3] },
    value = { slotNames[selectedSlot] },
    multiple = false,
    flag = "ConfigSlotDropdown",
    callback = function(selected)
        local chosen = type(selected) == "table" and selected[1] or selected
        for i, n in ipairs(slotNames) do
            if n == chosen then selectedSlot = i; break end
        end
    end,
})

ConfigTab:CreateInput({
    name = "Config Name",
    value = configName,
    flag = "ConfigNameInput",
    callback = function(text)
        if text and text ~= "" then configName = text end
    end,
})

ConfigTab:CreateButton({
    name = "Save Config to Slot",
    callback = function()
        local ok, msg = saveConfigSlot(selectedSlot, configName)
        print("[KSG HUB Config] " .. tostring(msg))
    end,
})

ConfigTab:CreateButton({
    name = "Load Config from Slot",
    callback = function()
        local ok, msg = loadConfigSlot(selectedSlot)
        print("[KSG HUB Config] " .. tostring(msg))
    end,
})

ConfigTab:CreateButton({
    name = "Delete Config from Slot",
    callback = function()
        local ok, msg = deleteConfigSlot(selectedSlot)
        print("[KSG HUB Config] " .. tostring(msg))
    end,
})

ConfigTab:CreateButton({
    name = "Slot Info",
    callback = function()
        local info = getConfigSlotInfo(selectedSlot)
        local msg
        if info then
            msg = "Slot " .. selectedSlot .. ": " .. tostring(info.name) .. " | saved: " .. tostring(info.savedAt)
        else
            msg = "Slot " .. selectedSlot .. " is empty"
        end
        print("[KSG HUB Config] " .. tostring(msg))
    end,
})

local AboutTab = Window:CreateTab({ name = "About" })
AboutTab:CreateSection({ name = "About" })

AboutTab:CreateText({
    title = "About",
    content = "Developed by LazixRobloxx & Ksg.\n\nBuilt for Roblox sports games.\nRefined through experience.\nMade to stand above the rest.\n\nKSG HUB #1."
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
