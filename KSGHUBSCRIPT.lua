-- KSG HUB – Rayfield Gen2 (pełny skrypt)
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Window = Rayfield:CreateWindow({
    name = "KSG HUB",
    subtitle = "by LazixRobloxx",
    sidebarLayout = false,
    showName = "",
    showIcon = 0,
    showIconOnly = true,
    theme = "default",
    configuration = {
        autoSave = false,
        autoLoad = false,
        fileName = "KSG_HUB",
    },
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
-- THEME SYSTEM
-- ============================================================
local currentTheme = "default"
local currentAccent = nil

local function applyTheme(themeName, accentColor)
    if accentColor then
        currentAccent = accentColor
        pcall(function()
            Window:ChangeTheme({
                AccentColor = accentColor,
                AccentStroke = accentColor,
            })
        end)
    else
        currentAccent = nil
        pcall(function()
            Window:ChangeTheme(themeName or "default")
        end)
    end
end

-- ============================================================
-- RAYFIELD UI: MAIN FRAME + UKRYWANIE KULKI
-- ============================================================
local rayfieldScreen = nil
local mainFrame = nil

local function findRayfieldUI()
    local containers = { CoreGui, player:WaitForChild("PlayerGui") }
    for _, parent in ipairs(containers) do
        for _, obj in ipairs(parent:GetChildren()) do
            if obj:IsA("ScreenGui") and obj.Name:lower():find("rayfield") then
                rayfieldScreen = obj
                break
            end
        end
    end
    if not rayfieldScreen then return end
    for _, obj in ipairs(rayfieldScreen:GetDescendants()) do
        if obj:IsA("Frame") and (
            obj.Name:lower():find("main") or
            obj.Name:lower():find("window") or
            obj.Name:lower():find("root")
        ) then
            mainFrame = obj
            break
        end
    end
end

local function hideCollapsedPill()
    if not rayfieldScreen then findRayfieldUI() end
    if not rayfieldScreen then return end
    for _, obj in ipairs(rayfieldScreen:GetDescendants()) do
        if obj ~= mainFrame and not obj:IsDescendantOf(mainFrame) then
            if obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("ImageButton") or obj:IsA("TextLabel") or obj:IsA("ImageLabel") then
                pcall(function()
                    if obj.Visible then obj.Visible = false end
                    if obj.Active then obj.Active = false end
                end)
            end
        end
    end
end

local function replaceBranding()
    local containers = { CoreGui, player:WaitForChild("PlayerGui") }
    for _, parent in ipairs(containers) do
        for _, obj in ipairs(parent:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                pcall(function()
                    local t = obj.Text
                    if t == "button" then
                        obj.Text = ""
                    elseif t:lower():find("rayfield") or t:lower():find("tap to show") then
                        obj.Text = ""
                        obj.Visible = false
                    end
                end)
            end
        end
    end
end

-- ============================================================
-- RESIZE (za krawędź)
-- ============================================================
local MIN_W, MIN_H = 480, 320
local MAX_W, MAX_H = 1600, 1000
local currentW, currentH = 600, 420

local function installEdgeResize()
    findRayfieldUI()
    if not mainFrame then return end
    if mainFrame:GetAttribute("KSG_ResizeInstalled") then return end
    mainFrame:SetAttribute("KSG_ResizeInstalled", true)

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
        strip.Parent = mainFrame
        local dragging = false
        local startMouse, startSize
        strip.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                startMouse = input.Position
                startSize = mainFrame.AbsoluteSize
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - startMouse
                local w = math.clamp(startSize.X + delta.X * s.dirX, MIN_W, MAX_W)
                local h = math.clamp(startSize.Y + delta.Y * s.dirY, MIN_H, MAX_H)
                currentW, currentH = w, h
                pcall(function() mainFrame.Size = UDim2.new(0, w, 0, h) end)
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
-- STAN
-- ============================================================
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

local autoLoadEnabled = false

-- ============================================================
-- STATS (puste = nie nadpisuj, ping z pola ms)
-- ============================================================
local statsEnabled = false
local statSaves = nil
local statTackles = nil
local statAssists = nil
local statGoals = nil
local statPoints = nil
local statPingMs = nil

local function getGameGui()
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return nil end
    return pg:FindFirstChild("GameGui")
end

local function getLeaderboardEntry()
    local gg = getGameGui()
    if not gg then return nil end
    local leaderboard = gg:FindFirstChild("Leaderboard")
    if not leaderboard then return nil end
    local content = leaderboard:FindFirstChild("Content") or leaderboard
    local entry = content:FindFirstChild("LeaderboardEntry[" .. player.Name .. "]")
    if not entry then
        for _, obj in ipairs(content:GetChildren()) do
            if obj.Name:lower():find("leaderboardentry") and obj.Name:find(player.Name, 1, true) then
                entry = obj
                break
            end
        end
    end
    return entry
end

local function applyStats()
    local entry = getLeaderboardEntry()
    if not entry then return end

    for _, label in ipairs(entry:GetDescendants()) do
        if label:IsA("TextLabel") then
            local n = label.Name
            if n == "SavesColumnLabel" and statSaves ~= nil then
                label.Text = tostring(statSaves)
            elseif n == "TacklesColumnLabel" and statTackles ~= nil then
                label.Text = tostring(statTackles)
            elseif n == "AssistsColumnLabel" and statAssists ~= nil then
                label.Text = tostring(statAssists)
            elseif n == "GoalsColumnLabel" and statGoals ~= nil then
                label.Text = tostring(statGoals)
            elseif n == "PointsColumnLabel" and statPoints ~= nil then
                label.Text = tostring(statPoints)
            elseif (n == "Ping" or n:lower():find("ping")) and statPingMs ~= nil then
                local pingSeconds = statPingMs / 1000
                label.Text = string.format("%.3f", pingSeconds)
            end
        end
    end
end

-- ============================================================
-- FUNKCJE GRY
-- ============================================================
local function clearTrajectoryLine()
    for _, child in ipairs(trajectoryFolder:GetChildren()) do child:Destroy() end
end

local function updateDribble()
    if dribbleEnabled then player:SetAttribute("EquippedDribble", selectedDribble) end
end

local function updateSideDribble()
    if sideDribbleEnabled then player:SetAttribute("EquippedSideDribble", selectedSideDribble) end
end

local function updateBallTheme()
    if ballThemeEnabled then player:SetAttribute("EquippedBallTheme", selectedBallTheme) end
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
-- UI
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
    numeric = true,
    min = 0, max = 500,
    flag = "WalkspeedValue",
    callback = function(value)
        local v = tonumber(value)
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
    numeric = true,
    min = 0, max = 500,
    flag = "JumpPowerValue",
    callback = function(value)
        local v = tonumber(value)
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
    numeric = true,
    min = 0, max = 500,
    flag = "CameraMaxZoomValue",
    callback = function(value)
        local v = tonumber(value)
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
    numeric = true,
    min = 0, max = 100,
    flag = "HitboxX",
    callback = function(value)
        local v = tonumber(value)
        if v then hitboxX = v; updateHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Hitbox (Y)",
    value = tostring(hitboxY),
    numeric = true,
    min = 0, max = 100,
    flag = "HitboxY",
    callback = function(value)
        local v = tonumber(value)
        if v then hitboxY = v; updateHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Hitbox (Z)",
    value = tostring(hitboxZ),
    numeric = true,
    min = 0, max = 100,
    flag = "HitboxZ",
    callback = function(value)
        local v = tonumber(value)
        if v then hitboxZ = v; updateHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Hitbox Transparency",
    value = tostring(hitboxTransparency),
    numeric = true,
    min = 0, max = 1,
    flag = "HitboxTransparency",
    callback = function(value)
        local v = tonumber(value)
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
    numeric = true,
    min = 0, max = 100,
    flag = "TackleHitboxX",
    callback = function(value)
        local v = tonumber(value)
        if v then tackleHitboxX = v; updateTackleHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "TackleHitbox (Y)",
    value = tostring(tackleHitboxY),
    numeric = true,
    min = 0, max = 100,
    flag = "TackleHitboxY",
    callback = function(value)
        local v = tonumber(value)
        if v then tackleHitboxY = v; updateTackleHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "TackleHitbox (Z)",
    value = tostring(tackleHitboxZ),
    numeric = true,
    min = 0, max = 100,
    flag = "TackleHitboxZ",
    callback = function(value)
        local v = tonumber(value)
        if v then tackleHitboxZ = v; updateTackleHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "TackleHitbox Transparency",
    value = tostring(tackleHitboxTransparency),
    numeric = true,
    min = 0, max = 1,
    flag = "TackleHitboxTransparency",
    callback = function(value)
        local v = tonumber(value)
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
    numeric = true,
    min = 0, max = 200,
    flag = "HomeGoalHitboxX",
    callback = function(value)
        local v = tonumber(value)
        if v then homeGoalHitboxX = v; updateHomeGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Home Goal Hitbox (Y)",
    value = tostring(homeGoalHitboxY),
    numeric = true,
    min = 0, max = 200,
    flag = "HomeGoalHitboxY",
    callback = function(value)
        local v = tonumber(value)
        if v then homeGoalHitboxY = v; updateHomeGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Home Goal Hitbox (Z)",
    value = tostring(homeGoalHitboxZ),
    numeric = true,
    min = 0, max = 200,
    flag = "HomeGoalHitboxZ",
    callback = function(value)
        local v = tonumber(value)
        if v then homeGoalHitboxZ = v; updateHomeGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Home Goal Transparency",
    value = tostring(homeGoalTransparency),
    numeric = true,
    min = 0, max = 1,
    flag = "HomeGoalTransparency",
    callback = function(value)
        local v = tonumber(value)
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
    numeric = true,
    min = 0, max = 200,
    flag = "AwayGoalHitboxX",
    callback = function(value)
        local v = tonumber(value)
        if v then awayGoalHitboxX = v; updateAwayGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Away Goal Hitbox (Y)",
    value = tostring(awayGoalHitboxY),
    numeric = true,
    min = 0, max = 200,
    flag = "AwayGoalHitboxY",
    callback = function(value)
        local v = tonumber(value)
        if v then awayGoalHitboxY = v; updateAwayGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Away Goal Hitbox (Z)",
    value = tostring(awayGoalHitboxZ),
    numeric = true,
    min = 0, max = 200,
    flag = "AwayGoalHitboxZ",
    callback = function(value)
        local v = tonumber(value)
        if v then awayGoalHitboxZ = v; updateAwayGoalHitbox() end
    end,
})

HitboxTab:CreateInput({
    name = "Away Goal Transparency",
    value = tostring(awayGoalTransparency),
    numeric = true,
    min = 0, max = 1,
    flag = "AwayGoalTransparency",
    callback = function(value)
        local v = tonumber(value)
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
    value = "Float",
    flag = "DribbleDropdown",
    callback = function(selected)
        selectedDribble = selected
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
    value = "Flair Spin",
    flag = "SideDribbleDropdown",
    callback = function(selected)
        selectedSideDribble = selected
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
    value = "Snowball",
    flag = "BallThemeDropdown",
    callback = function(selected)
        selectedBallTheme = selected
        updateBallTheme()
    end,
})

-- ============================================================
-- STATS TAB
-- ============================================================
local StatsTab = Window:CreateTab({ name = "Stats" })
StatsTab:CreateSection({ name = "Stats Override" })

StatsTab:CreateToggle({
    name = "Enable Stats Override",
    value = false,
    flag = "StatsOverrideToggle",
    callback = function(value)
        statsEnabled = value
        if statsEnabled then
            applyStats()
        end
    end,
})

StatsTab:CreateInput({
    name = "Saves",
    value = "",
    numeric = true,
    min = 0, max = 1000000,
    flag = "StatSaves",
    callback = function(value)
        local v = tonumber(value)
        if v then
            statSaves = math.floor(v)
        else
            statSaves = nil
        end
        if statsEnabled then applyStats() end
    end,
})

StatsTab:CreateInput({
    name = "Tackles",
    value = "",
    numeric = true,
    min = 0, max = 1000000,
    flag = "StatTackles",
    callback = function(value)
        local v = tonumber(value)
        if v then
            statTackles = math.floor(v)
        else
            statTackles = nil
        end
        if statsEnabled then applyStats() end
    end,
})

StatsTab:CreateInput({
    name = "Assists",
    value = "",
    numeric = true,
    min = 0, max = 1000000,
    flag = "StatAssists",
    callback = function(value)
        local v = tonumber(value)
        if v then
            statAssists = math.floor(v)
        else
            statAssists = nil
        end
        if statsEnabled then applyStats() end
    end,
})

StatsTab:CreateInput({
    name = "Goals",
    value = "",
    numeric = true,
    min = 0, max = 1000000,
    flag = "StatGoals",
    callback = function(value)
        local v = tonumber(value)
        if v then
            statGoals = math.floor(v)
        else
            statGoals = nil
        end
        if statsEnabled then applyStats() end
    end,
})

StatsTab:CreateInput({
    name = "Points",
    value = "",
    numeric = true,
    min = 0, max = 1000000,
    flag = "StatPoints",
    callback = function(value)
        local v = tonumber(value)
        if v then
            statPoints = math.floor(v)
        else
            statPoints = nil
        end
        if statsEnabled then applyStats() end
    end,
})

StatsTab:CreateInput({
    name = "Ping (ms)",
    value = "",
    numeric = true,
    min = 0, max = 100000,
    flag = "StatPingMs",
    callback = function(value)
        local v = tonumber(value)
        if v then
            statPingMs = math.floor(v)
        else
            statPingMs = nil
        end
        if statsEnabled then applyStats() end
    end,
})

-- ============================================================
-- SETTINGS TAB
-- ============================================================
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
    name = "UI Theme",
    options = { "Default", "Cobalt", "Ember", "Amethyst", "Frost", "Rose" },
    value = "Default",
    flag = "ThemeDropdown",
    callback = function(selected)
        currentTheme = string.lower(selected)
        applyTheme(currentTheme, nil)
    end,
})

SettingsTab:CreateColorPicker({
    name = "Accent Color",
    color = Color3.fromRGB(120, 122, 135),
    flag = "AccentColor",
    callback = function(color, alpha)
        applyTheme(currentTheme, color)
    end,
})

-- ============================================================
-- CONFIG TAB
-- ============================================================
local ConfigTab = Window:CreateTab({ name = "Config" })
ConfigTab:CreateSection({ name = "Configurations" })

local configDropdown = nil
local configNameInput = nil
local selectedConfigName = ""

local function getConfigList()
    local list = {}
    local ok, result = pcall(function() return Window:ListConfigs() end)
    if ok and type(result) == "table" then
        for _, name in ipairs(result) do
            table.insert(list, name)
        end
    end
    if #list == 0 then
        table.insert(list, "default")
    end
    return list
end

local function refreshConfigDropdown()
    if not configDropdown then return end
    local list = getConfigList()
    pcall(function() configDropdown:SetOptions(list) end)
end

local function ensureSelectedConfig()
    if selectedConfigName == "" then
        local list = getConfigList()
        selectedConfigName = list[1] or "default"
    end
    return selectedConfigName
end

configDropdown = ConfigTab:CreateDropdown({
    name = "Saved Configurations",
    options = getConfigList(),
    value = getConfigList()[1],
    flag = "SavedConfigurations",
    callback = function(selected)
        selectedConfigName = selected
        pcall(function() Window:Load(selectedConfigName) end)
        if configNameInput then
            pcall(function() configNameInput:Set(selectedConfigName) end)
        end
    end,
})

configNameInput = ConfigTab:CreateInput({
    name = "Configuration Name",
    value = "",
    placeholder = "e.g. PvP Loadout",
    flag = "ConfigurationName",
    callback = function(text)
    end,
})

ConfigTab:CreateButton({
    name = "Save",
    callback = function()
        local name = ensureSelectedConfig()
        local ok, err = pcall(function() Window:Save(name) end)
        if ok then
            print("[KSG HUB] Saved: " .. name)
            refreshConfigDropdown()
        else
            warn("[KSG HUB] Save failed: " .. tostring(err))
        end
    end,
})

ConfigTab:CreateButton({
    name = "Load",
    callback = function()
        local name = ensureSelectedConfig()
        local ok, err = pcall(function() Window:Load(name) end)
        if ok then
            print("[KSG HUB] Loaded: " .. name)
        else
            warn("[KSG HUB] Load failed: " .. tostring(err))
        end
    end,
})

ConfigTab:CreateButton({
    name = "Delete",
    callback = function()
        local name = ensureSelectedConfig()
        local ok, err = pcall(function() Window:DeleteConfig(name) end)
        if ok then
            print("[KSG HUB] Deleted: " .. name)
            refreshConfigDropdown()
        else
            warn("[KSG HUB] Delete failed: " .. tostring(err))
        end
    end,
})

ConfigTab:CreateButton({
    name = "Reset to defaults",
    callback = function()
        pcall(function()
            Window:Set("BallTP", false)
            Window:Set("BallTrajectoryToggle", false)
            Window:Set("WalkspeedToggle", false)
            Window:Set("WalkspeedValue", "16")
            Window:Set("JumpPowerToggle", false)
            Window:Set("JumpPowerValue", "50")
            Window:Set("CameraMaxZoomToggle", false)
            Window:Set("CameraMaxZoomValue", "20")
            Window:Set("HitboxToggle", false)
            Window:Set("HitboxX", "4.521")
            Window:Set("HitboxY", "5.73")
            Window:Set("HitboxZ", "2.398")
            Window:Set("HitboxTransparency", "1")
            Window:Set("TackleHitboxToggle", false)
            Window:Set("TackleHitboxX", "2.57")
            Window:Set("TackleHitboxY", "5.73")
            Window:Set("TackleHitboxZ", "2.064")
            Window:Set("TackleHitboxTransparency", "1")
            Window:Set("HomeGoalHitboxToggle", false)
            Window:Set("HomeGoalHitboxX", "31.327")
            Window:Set("HomeGoalHitboxY", "11.278")
            Window:Set("HomeGoalHitboxZ", "8.289")
            Window:Set("HomeGoalTransparency", "1")
            Window:Set("AwayGoalHitboxToggle", false)
            Window:Set("AwayGoalHitboxX", "31.327")
            Window:Set("AwayGoalHitboxY", "11.278")
            Window:Set("AwayGoalHitboxZ", "8.289")
            Window:Set("AwayGoalTransparency", "1")
            Window:Set("DribblesToggle", false)
            Window:Set("DribbleDropdown", "Float")
            Window:Set("SideDribblesToggle", false)
            Window:Set("SideDribbleDropdown", "Flair Spin")
            Window:Set("BallThemeToggle", false)
            Window:Set("BallThemeDropdown", "Snowball")
            Window:Set("DisableAllNotifications", false)
            Window:Set("ThemeDropdown", "Default")
            Window:Set("AccentColor", Color3.fromRGB(120, 122, 135))
            Window:Set("StatsOverrideToggle", false)
            Window:Set("StatSaves", "")
            Window:Set("StatTackles", "")
            Window:Set("StatAssists", "")
            Window:Set("StatGoals", "")
            Window:Set("StatPoints", "")
            Window:Set("StatPingMs", "")
        end)
        print("[KSG HUB] Reset to defaults")
    end,
})

ConfigTab:CreateToggle({
    name = "Auto-Load Config",
    value = false,
    flag = "AutoLoadConfig",
    callback = function(value)
        autoLoadEnabled = value
        if value then
            local name = ensureSelectedConfig()
            pcall(function() Window:Load(name) end)
        end
    end,
})

-- ============================================================
-- ABOUT TAB
-- ============================================================
local AboutTab = Window:CreateTab({ name = "About" })
AboutTab:CreateSection({ name = "About" })

AboutTab:CreateText({
    name = "About",
    text = "Developed by LazixRobloxx & Ksg.\n\nBuilt for Roblox sports games.\nRefined through experience.\nMade to stand above the rest.\n\nKSG HUB #1."
})

-- ============================================================
-- POST-UI
-- ============================================================
task.defer(function()
    task.wait(0.5)
    findRayfieldUI()
    replaceBranding()
    installEdgeResize()
    hideCollapsedPill()
    applyTheme(currentTheme, nil)
    pcall(function()
        local flagVal = Window:Get("AutoLoadConfig")
        if flagVal == true then
            autoLoadEnabled = true
            local name = ensureSelectedConfig()
            pcall(function() Window:Load(name) end)
        end
    end)
end)

local function toggleMainWindow()
    findRayfieldUI()
    if not mainFrame then return end
    mainFrame.Visible = not mainFrame.Visible
    if mainFrame.Visible then
        task.wait()
        hideCollapsedPill()
    else
        task.wait()
        hideCollapsedPill()
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.K then
        toggleMainWindow()
    end
end)

-- ============================================================
-- HEARTBEAT
-- ============================================================
RunService.Heartbeat:Connect(function()
    updateHitbox()
    updateTackleHitbox()
    updateHomeGoalHitbox()
    updateAwayGoalHitbox()

    if statsEnabled then
        applyStats()
    end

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
