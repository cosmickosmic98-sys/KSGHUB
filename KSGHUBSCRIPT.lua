local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "KSG HUB",
   Icon = 0,
   LoadingTitle = "Best FSS scripts",
   LoadingSubtitle = "by LazixRobloxx",
   ShowText = "Rayfield",
   Theme = "Amethyst",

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

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- ============================================================
-- CONFIG SYSTEM (własny, trwały, 3 sloty)
-- ============================================================
local CONFIG_FOLDER = "KSG_HUB"
local CONFIG_SLOTS = 3

local function ensureFolder()
    if isfolder and not isfolder(CONFIG_FOLDER) then
        makefolder(CONFIG_FOLDER)
    end
end

local function getConfigPath(slot)
    return CONFIG_FOLDER .. "/config_" .. tostring(slot) .. ".json"
end

-- Zbiera aktualne ustawienia do tabeli
local function collectConfig()
    return {
        -- Ball TP
        ballTPEnabled = ballTPEnabled,
        ballTPKeybind = ballTPKeybind and ballTPKeybind.Name or "LeftControl",

        -- Ball Trajectory
        ballTrajectoryEnabled = ballTrajectoryEnabled,

        -- Walkspeed
        walkSpeedEnabled = walkSpeedEnabled,
        walkSpeedValue = walkSpeedValue,

        -- JumpPower
        jumpPowerEnabled = jumpPowerEnabled,
        jumpPowerValue = jumpPowerValue,

        -- Camera
        cameraZoomEnabled = cameraZoomEnabled,
        cameraZoomValue = cameraZoomValue,

        -- Hitbox
        hitboxEnabled = hitboxEnabled,
        hitboxX = hitboxX,
        hitboxY = hitboxY,
        hitboxZ = hitboxZ,
        hitboxTransparency = hitboxTransparency,

        -- Tackle Hitbox
        tackleHitboxEnabled = tackleHitboxEnabled,
        tackleHitboxX = tackleHitboxX,
        tackleHitboxY = tackleHitboxY,
        tackleHitboxZ = tackleHitboxZ,
        tackleHitboxTransparency = tackleHitboxTransparency,

        -- Goal Hitboxes
        homeGoalHitboxEnabled = homeGoalHitboxEnabled,
        homeGoalHitboxX = homeGoalHitboxX,
        homeGoalHitboxY = homeGoalHitboxY,
        homeGoalHitboxZ = homeGoalHitboxZ,
        homeGoalTransparency = homeGoalTransparency,

        awayGoalHitboxEnabled = awayGoalHitboxEnabled,
        awayGoalHitboxX = awayGoalHitboxX,
        awayGoalHitboxY = awayGoalHitboxY,
        awayGoalHitboxZ = awayGoalHitboxZ,
        awayGoalTransparency = awayGoalTransparency,

        -- Cosmetics
        dribbleEnabled = dribbleEnabled,
        selectedDribble = selectedDribble,
        sideDribbleEnabled = sideDribbleEnabled,
        selectedSideDribble = selectedSideDribble,
        ballThemeEnabled = ballThemeEnabled,
        selectedBallTheme = selectedBallTheme,
    }
end

-- Nakłada konfigurację z tabeli i odświeża wszystko
local function applyConfig(cfg)
    if type(cfg) ~= "table" then
        return
    end

    -- Ball TP
    if cfg.ballTPEnabled ~= nil then
        ballTPEnabled = cfg.ballTPEnabled
    end
    if cfg.ballTPKeybind then
        local ok, key = pcall(function()
            return Enum.KeyCode[cfg.ballTPKeybind]
        end)
        if ok and key then
            ballTPKeybind = key
        end
    end

    -- Ball Trajectory
    if cfg.ballTrajectoryEnabled ~= nil then
        ballTrajectoryEnabled = cfg.ballTrajectoryEnabled
        if not ballTrajectoryEnabled then
            clearTrajectoryLine()
        end
    end

    -- Walkspeed
    if cfg.walkSpeedEnabled ~= nil then
        walkSpeedEnabled = cfg.walkSpeedEnabled
    end
    if cfg.walkSpeedValue ~= nil then
        walkSpeedValue = cfg.walkSpeedValue
    end
    updateWalkSpeed()

    -- JumpPower
    if cfg.jumpPowerEnabled ~= nil then
        jumpPowerEnabled = cfg.jumpPowerEnabled
    end
    if cfg.jumpPowerValue ~= nil then
        jumpPowerValue = cfg.jumpPowerValue
    end
    updateJumpPower()

    -- Camera
    if cfg.cameraZoomEnabled ~= nil then
        cameraZoomEnabled = cfg.cameraZoomEnabled
    end
    if cfg.cameraZoomValue ~= nil then
        cameraZoomValue = cfg.cameraZoomValue
    end
    updateCameraMaxZoomDistance()

    -- Hitbox
    if cfg.hitboxEnabled ~= nil then hitboxEnabled = cfg.hitboxEnabled end
    if cfg.hitboxX ~= nil then hitboxX = cfg.hitboxX end
    if cfg.hitboxY ~= nil then hitboxY = cfg.hitboxY end
    if cfg.hitboxZ ~= nil then hitboxZ = cfg.hitboxZ end
    if cfg.hitboxTransparency ~= nil then hitboxTransparency = cfg.hitboxTransparency end
    updateHitbox()

    -- Tackle Hitbox
    if cfg.tackleHitboxEnabled ~= nil then tackleHitboxEnabled = cfg.tackleHitboxEnabled end
    if cfg.tackleHitboxX ~= nil then tackleHitboxX = cfg.tackleHitboxX end
    if cfg.tackleHitboxY ~= nil then tackleHitboxY = cfg.tackleHitboxY end
    if cfg.tackleHitboxZ ~= nil then tackleHitboxZ = cfg.tackleHitboxZ end
    if cfg.tackleHitboxTransparency ~= nil then tackleHitboxTransparency = cfg.tackleHitboxTransparency end
    updateTackleHitbox()

    -- Home Goal
    if cfg.homeGoalHitboxEnabled ~= nil then homeGoalHitboxEnabled = cfg.homeGoalHitboxEnabled end
    if cfg.homeGoalHitboxX ~= nil then homeGoalHitboxX = cfg.homeGoalHitboxX end
    if cfg.homeGoalHitboxY ~= nil then homeGoalHitboxY = cfg.homeGoalHitboxY end
    if cfg.homeGoalHitboxZ ~= nil then homeGoalHitboxZ = cfg.homeGoalHitboxZ end
    if cfg.homeGoalTransparency ~= nil then homeGoalTransparency = cfg.homeGoalTransparency end
    updateHomeGoalHitbox()

    -- Away Goal
    if cfg.awayGoalHitboxEnabled ~= nil then awayGoalHitboxEnabled = cfg.awayGoalHitboxEnabled end
    if cfg.awayGoalHitboxX ~= nil then awayGoalHitboxX = cfg.awayGoalHitboxX end
    if cfg.awayGoalHitboxY ~= nil then awayGoalHitboxY = cfg.awayGoalHitboxY end
    if cfg.awayGoalHitboxZ ~= nil then awayGoalHitboxZ = cfg.awayGoalHitboxZ end
    if cfg.awayGoalTransparency ~= nil then awayGoalTransparency = cfg.awayGoalTransparency end
    updateAwayGoalHitbox()

    -- Cosmetics
    if cfg.dribbleEnabled ~= nil then dribbleEnabled = cfg.dribbleEnabled end
    if cfg.selectedDribble ~= nil then selectedDribble = cfg.selectedDribble end
    updateDribble()

    if cfg.sideDribbleEnabled ~= nil then sideDribbleEnabled = cfg.sideDribbleEnabled end
    if cfg.selectedSideDribble ~= nil then selectedSideDribble = cfg.selectedSideDribble end
    updateSideDribble()

    if cfg.ballThemeEnabled ~= nil then ballThemeEnabled = cfg.ballThemeEnabled end
    if cfg.selectedBallTheme ~= nil then selectedBallTheme = cfg.selectedBallTheme end
    updateBallTheme()

    -- Odśwież UI (Rayfield ma flagi; ustawiamy je przez Setf/Refresh)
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
            })
        end)
    end
end

-- Zapis do slota
local function saveConfigSlot(slot, name)
    ensureFolder()

    local data = {
        name = name or ("Config " .. tostring(slot)),
        savedAt = os.date("%Y-%m-%d %H:%M:%S"),
        settings = collectConfig()
    }

    local ok, encoded = pcall(function()
        return game:GetService("HttpService"):JSONEncode(data)
    end)

    if not ok then
        return false, "Błąd kodowania JSON"
    end

    local writeOk, writeErr = pcall(function()
        writefile(getConfigPath(slot), encoded)
    end)

    if not writeOk then
        return false, "Błąd zapisu pliku: " .. tostring(writeErr)
    end

    return true, "Zapisano: " .. data.name
end

-- Odczyt slota
local function loadConfigSlot(slot)
    ensureFolder()

    local path = getConfigPath(slot)

    if not isfile or not isfile(path) then
        return false, "Brak zapisanej konfiguracji w slocie " .. tostring(slot)
    end

    local ok, content = pcall(function()
        return readfile(path)
    end)

    if not ok then
        return false, "Błąd odczytu pliku"
    end

    local decodeOk, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(content)
    end)

    if not decodeOk or type(data) ~= "table" then
        return false, "Uszkodzony plik konfiguracji"
    end

    applyConfig(data.settings or data)

    return true, "Wczytano: " .. tostring(data.name or ("Slot " .. slot))
end

-- Usuwanie slota
local function deleteConfigSlot(slot)
    ensureFolder()

    local path = getConfigPath(slot)

    if not isfile or not isfile(path) then
        return false, "Slot jest pusty"
    end

    local ok, err = pcall(function()
        delfile(path)
    end)

    if not ok then
        return false, "Błąd usuwania: " .. tostring(err)
    end

    return true, "Usunięto slot " .. tostring(slot)
end

-- Info o slocie
local function getConfigSlotInfo(slot)
    ensureFolder()

    local path = getConfigPath(slot)

    if not isfile or not isfile(path) then
        return nil
    end

    local ok, content = pcall(function()
        return readfile(path)
    end)

    if not ok then
        return nil
    end

    local decodeOk, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(content)
    end)

    if not decodeOk or type(data) ~= "table" then
        return nil
    end

    return data
end

-- ============================================================
-- RESZTA SKRYPTU (z poprawionym getFootball)
-- ============================================================

-- Walkspeed Settings
local walkSpeedEnabled = false
local walkSpeedValue = 16
local originalWalkSpeed = nil
local speedConnection

-- JumpPower Settings
local jumpPowerEnabled = false
local jumpPowerValue = 50
local originalJumpPower = nil
local jumpConnection

-- Hitbox Settings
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

-- Goal Hitbox Settings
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

-- Ball Trajectory Settings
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

-- BALL TRAJECTORY SYSTEM

local function findTrajectoryFootball()
    local function isFootball(obj)
        return obj:IsA("BasePart") and obj.Name:match("^Football") ~= nil
    end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if isFootball(obj) then
            return obj
        end
    end

    return nil
end

local function clearTrajectoryLine()
    for _, child in ipairs(trajectoryFolder:GetChildren()) do
        child:Destroy()
    end
end

local function addTrajectorySegment(pointA, pointB)
    local distance = (pointB - pointA).Magnitude

    if distance < 0.01 then
        return
    end

    local segment = Instance.new("Part")

    segment.Anchored = true
    segment.CanCollide = false
    segment.CanQuery = false
    segment.CanTouch = false

    segment.Material = Enum.Material.Neon
    segment.Color = Color3.fromRGB(255,80,0)

    segment.Size = Vector3.new(
        LINE_THICKNESS,
        LINE_THICKNESS,
        distance
    )

    segment.CFrame =
        CFrame.new(pointA, pointB)
        * CFrame.new(0,0,-distance / 2)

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

        local nextPoint =
            previousPoint + velocity * SIM_STEP

        addTrajectorySegment(
            previousPoint,
            nextPoint
        )

        previousPoint = nextPoint
    end

    task.delay(LINE_LIFETIME, function()
        clearTrajectoryLine()
    end)
end

local function predictBallTrajectory()
    if predicting then
        return
    end

    if not trajectoryBall then
        return
    end

    predicting = true

    local position =
        trajectoryBall.Position

    local velocity =
        trajectoryBall.AssemblyLinearVelocity

    task.wait(SAMPLE_DELAY)

    if not trajectoryBall
    or not trajectoryBall.Parent then
        predicting = false
        return
    end

    local newVelocity =
        trajectoryBall.AssemblyLinearVelocity

    local acceleration =
        (newVelocity - velocity)
        / SAMPLE_DELAY

    drawBallTrajectory(
        position,
        velocity,
        acceleration
    )

    predicting = false
end

local function connectTrajectoryBall(ball)
    if trajectoryStateConnection then
        trajectoryStateConnection:Disconnect()
        trajectoryStateConnection = nil
    end

    trajectoryBall = ball

    if not trajectoryBall then
        return
    end

    lastVelocity =
        trajectoryBall.AssemblyLinearVelocity

    local lastState =
        trajectoryBall:GetAttribute("State")

    trajectoryStateConnection =
        trajectoryBall:GetAttributeChangedSignal("State"):Connect(function()

            local newState =
                trajectoryBall:GetAttribute("State")

            if lastState == "Possessed"
            and newState ~= "Possessed" then
                predictBallTrajectory()
            end

            lastState = newState

        end)
end

-- Ball TP Settings
local ballTPEnabled = false
local ballTPKeybind = Enum.KeyCode.LeftControl

-- Cosmetics Settings
local selectedDribble = "Float"
local dribbleEnabled = false

local function updateDribble()
    if dribbleEnabled then
        player:SetAttribute("EquippedDribble", selectedDribble)
        print("Equipped Dribble:", selectedDribble)
    end
end

local selectedSideDribble = "Flair Spin"
local sideDribbleEnabled = false

local function updateSideDribble()
    if sideDribbleEnabled then
        player:SetAttribute("EquippedSideDribble", selectedSideDribble)
        print("Equipped Side Dribble:", selectedSideDribble)
    end
end

local selectedBallTheme = "Snowball"
local ballThemeEnabled = false

local function updateBallTheme()
    if ballThemeEnabled then
        player:SetAttribute("EquippedBallTheme", selectedBallTheme)
        print("Equipped Ball Theme:", selectedBallTheme)
    end
end

-- Update Hitbox
local function updateHitbox()
    local character = player.Character

    if not character then
        return
    end

    local hitbox = character:FindFirstChild("Hitbox")

    if hitbox and hitbox:IsA("BasePart") then

        if hitboxEnabled then

            if not originalHitboxSize then
                originalHitboxSize = hitbox.Size
            end

            if not originalHitboxTransparency then
                originalHitboxTransparency = hitbox.Transparency
            end

            hitbox.Size = Vector3.new(
                hitboxX,
                hitboxY,
                hitboxZ
            )

            hitbox.Transparency = hitboxTransparency

        else

            if originalHitboxSize then
                hitbox.Size = originalHitboxSize
            end

            if originalHitboxTransparency then
                hitbox.Transparency = originalHitboxTransparency
            end

        end

    end
end

-- Update TackleHitbox
local function updateTackleHitbox()
    local character = player.Character

    if not character then
        return
    end

    local tackleHitbox = character:FindFirstChild("TackleHitbox")

    if tackleHitbox and tackleHitbox:IsA("BasePart") then

        if tackleHitboxEnabled then

            if not originalTackleHitboxSize then
                originalTackleHitboxSize = tackleHitbox.Size
            end

            if not originalTackleHitboxTransparency then
                originalTackleHitboxTransparency = tackleHitbox.Transparency
            end

            tackleHitbox.Size = Vector3.new(
                tackleHitboxX,
                tackleHitboxY,
                tackleHitboxZ
            )

            tackleHitbox.Transparency = tackleHitboxTransparency

        else

            if originalTackleHitboxSize then
                tackleHitbox.Size = originalTackleHitboxSize
            end

            if originalTackleHitboxTransparency then
                tackleHitbox.Transparency = originalTackleHitboxTransparency
            end

        end

    end
end

local function updateHomeGoalHitbox()
    local hitbox = workspace
        :WaitForChild("Stadium")
        :WaitForChild("Teams")
        :WaitForChild("Home")
        :WaitForChild("Goal")
        :WaitForChild("Hitbox")

    if hitbox and hitbox:IsA("BasePart") then

        if homeGoalHitboxEnabled then

            if not originalHomeGoalHitboxSize then
                originalHomeGoalHitboxSize = hitbox.Size
            end

            if not originalHomeGoalTransparency then
                originalHomeGoalTransparency = hitbox.Transparency
            end

            hitbox.Size = Vector3.new(
                homeGoalHitboxX,
                homeGoalHitboxY,
                homeGoalHitboxZ
            )

            hitbox.Transparency = homeGoalTransparency

        else

            if originalHomeGoalHitboxSize then
                hitbox.Size = originalHomeGoalHitboxSize
            end

            if originalHomeGoalTransparency then
                hitbox.Transparency = originalHomeGoalTransparency
            end

        end

    end
end

local function updateAwayGoalHitbox()
    local hitbox = workspace
        :WaitForChild("Stadium")
        :WaitForChild("Teams")
        :WaitForChild("Away")
        :WaitForChild("Goal")
        :WaitForChild("Hitbox")

    if hitbox and hitbox:IsA("BasePart") then

        if awayGoalHitboxEnabled then

            if not originalAwayGoalHitboxSize then
                originalAwayGoalHitboxSize = hitbox.Size
            end

            if not originalAwayGoalTransparency then
                originalAwayGoalTransparency = hitbox.Transparency
            end

            hitbox.Size = Vector3.new(
                awayGoalHitboxX,
                awayGoalHitboxY,
                awayGoalHitboxZ
            )

            hitbox.Transparency = awayGoalTransparency

        else

            if originalAwayGoalHitboxSize then
                hitbox.Size = originalAwayGoalHitboxSize
            end

            if originalAwayGoalTransparency then
                hitbox.Transparency = originalAwayGoalTransparency
            end

        end

    end
end

-- ODPORNA FUNKCJA SZUKANIA PIŁKI
local function getFootball()
    local function isFootball(obj)
        return (obj:IsA("BasePart") or obj:IsA("Model"))
            and obj.Name:match("^Football") ~= nil
    end

    local misc = workspace:FindFirstChild("Misc")
    if misc then
        for _, obj in ipairs(misc:GetChildren()) do
            if isFootball(obj) then
                return obj
            end
        end
    end

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name:match("^Stadium") then
            for _, desc in ipairs(obj:GetDescendants()) do
                if isFootball(desc) then
                    return desc
                end
            end
        end
    end

    local function search(container, depth)
        if depth > 6 then
            return nil
        end

        for _, obj in ipairs(container:GetChildren()) do
            if obj:IsA("Camera") or obj:IsA("Terrain") then
                continue
            end

            if isFootball(obj) then
                return obj
            end

            local found = search(obj, depth + 1)
            if found then
                return found
            end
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

-- Update Walkspeed
local function updateWalkSpeed()
    local character = player.Character

    if not character then
        return
    end

    local humanoid = character:FindFirstChild("Humanoid")

    if not humanoid then
        return
    end

    if not originalWalkSpeed then
        originalWalkSpeed = humanoid.WalkSpeed
    end

    if speedConnection then
        speedConnection:Disconnect()
        speedConnection = nil
    end

    if walkSpeedEnabled then

        speedConnection = RunService.RenderStepped:Connect(function()
            if humanoid.Parent then
                if humanoid.WalkSpeed ~= walkSpeedValue then
                    humanoid.WalkSpeed = walkSpeedValue
                end
            end
        end)

    else

        humanoid.WalkSpeed = originalWalkSpeed

    end
end

-- Update JumpPower
local function updateJumpPower()
    local character = player.Character

    if not character then
        return
    end

    local humanoid = character:FindFirstChild("Humanoid")

    if not humanoid then
        return
    end

    if not originalJumpPower then
        originalJumpPower = humanoid.JumpPower
    end

    if jumpConnection then
        jumpConnection:Disconnect()
        jumpConnection = nil
    end

    if jumpPowerEnabled then

        jumpConnection = RunService.RenderStepped:Connect(function()
            if humanoid.Parent then
                if humanoid.JumpPower ~= jumpPowerValue then
                    humanoid.JumpPower = jumpPowerValue
                end
            end
        end)

    else

        humanoid.JumpPower = originalJumpPower

    end
end

-- Camera Max Zoom Distance Settings
local cameraZoomEnabled = false
local cameraZoomValue = 20

local function updateCameraMaxZoomDistance()
    if cameraZoomEnabled then
        player.CameraMaxZoomDistance = cameraZoomValue
    else
        player.CameraMaxZoomDistance = 20
    end
end

-- Respawn Support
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

-- Misc Tab
local MiscTab = Window:CreateTab("Misc", "list")

local Section = MiscTab:CreateSection("BallTP")

MiscTab:CreateToggle({
    Name = "Ball TP",
    CurrentValue = false,
    Flag = "BallTP",
    Callback = function(Value)
        ballTPEnabled = Value
    end,
})

local BallTPKeybind = MiscTab:CreateKeybind({
    Name = "Ball TP Keybind",
    CurrentKeybind = "LeftControl",
    HoldToInteract = false,
    Flag = "BallTPKeybind",
    Callback = function(key)
        if ballTPEnabled then
            teleportFootball()
        end
    end,
})

local BallTrajectorySection = MiscTab:CreateSection("Ball Trajectory")

MiscTab:CreateToggle({
    Name = "Ball Trajectory",
    CurrentValue = false,
    Flag = "BallTrajectoryToggle",
    Callback = function(Value)
        ballTrajectoryEnabled = Value

        if not Value then
            clearTrajectoryLine()
        end
    end,
})

local WalkspeedSection = MiscTab:CreateSection("Walkspeed")

MiscTab:CreateToggle({
    Name = "Walkspeed",
    CurrentValue = false,
    Flag = "WalkspeedToggle",
    Callback = function(Value)
        walkSpeedEnabled = Value
        updateWalkSpeed()
    end,
})

MiscTab:CreateInput({
    Name = "Walkspeed Value",
    CurrentValue = tostring(walkSpeedValue),
    PlaceholderText = "16",
    RemoveTextAfterFocusLost = false,
    Flag = "WalkspeedValue",
    Callback = function(Text)
        local value = tonumber(Text)

        if value then
            walkSpeedValue = value
            updateWalkSpeed()
        end
    end,
})

local Section = MiscTab:CreateSection("JumpPower")

MiscTab:CreateToggle({
    Name = "JumpPower",
    CurrentValue = false,
    Flag = "JumpPowerToggle",
    Callback = function(Value)
        jumpPowerEnabled = Value
        updateJumpPower()
    end,
})

MiscTab:CreateInput({
    Name = "JumpPower Value",
    CurrentValue = tostring(jumpPowerValue),
    PlaceholderText = "50",
    RemoveTextAfterFocusLost = false,
    Flag = "JumpPowerValue",
    Callback = function(Text)
        local value = tonumber(Text)

        if value then
            jumpPowerValue = value
            updateJumpPower()
        end
    end,
})

local CameraZoomSection = MiscTab:CreateSection("Camera Zoom")

MiscTab:CreateToggle({
    Name = "Camera Max Zoom",
    CurrentValue = false,
    Flag = "CameraMaxZoomToggle",
    Callback = function(Value)
        cameraZoomEnabled = Value
        updateCameraMaxZoomDistance()
    end,
})

MiscTab:CreateInput({
    Name = "Camera Max Zoom Distance",
    CurrentValue = tostring(cameraZoomValue),
    PlaceholderText = "20",
    RemoveTextAfterFocusLost = false,
    Flag = "CameraMaxZoomValue",
    Callback = function(Text)
        local value = tonumber(Text)

        if value and value >= 0 then
            cameraZoomValue = value
            updateCameraMaxZoomDistance()
        end
    end,
})

-- Hitbox Tab
local HitboxTab = Window:CreateTab("Hitbox", "box")

local HitboxSection = HitboxTab:CreateSection("Hitbox")

HitboxTab:CreateToggle({
   Name = "Hitbox",
   CurrentValue = false,
   Flag = "HitboxToggle",
   Callback = function(Value)
      hitboxEnabled = Value
      updateHitbox()
   end,
})

HitboxTab:CreateInput({
   Name = "Hitbox (X)",
   CurrentValue = tostring(hitboxX),
   PlaceholderText = "4.521",
   RemoveTextAfterFocusLost = false,
   Flag = "HitboxX",
   Callback = function(Text)
      local value = tonumber(Text)

      if value then
         hitboxX = value
         updateHitbox()
      end
   end,
})

HitboxTab:CreateInput({
   Name = "Hitbox (Y)",
   CurrentValue = tostring(hitboxY),
   PlaceholderText = "5.73",
   RemoveTextAfterFocusLost = false,
   Flag = "HitboxY",
   Callback = function(Text)
      local value = tonumber(Text)

      if value then
         hitboxY = value
         updateHitbox()
      end
   end,
})

HitboxTab:CreateInput({
   Name = "Hitbox (Z)",
   CurrentValue = tostring(hitboxZ),
   PlaceholderText = "2.398",
   RemoveTextAfterFocusLost = false,
   Flag = "HitboxZ",
   Callback = function(Text)
      local value = tonumber(Text)

      if value then
         hitboxZ = value
         updateHitbox()
      end
   end,
})

HitboxTab:CreateInput({
   Name = "Hitbox Transparency",
   CurrentValue = tostring(hitboxTransparency),
   PlaceholderText = "1",
   RemoveTextAfterFocusLost = false,
   Flag = "HitboxTransparency",
   Callback = function(Text)
      local value = tonumber(Text)

      if value and value >= 0 and value <= 1 then
         hitboxTransparency = value
         updateHitbox()
      end
   end,
})

local TackleSection = HitboxTab:CreateSection("TackleHitbox")

HitboxTab:CreateToggle({
   Name = "TackleHitbox",
   CurrentValue = false,
   Flag = "TackleHitboxToggle",
   Callback = function(Value)
      tackleHitboxEnabled = Value
      updateTackleHitbox()
   end,
})

HitboxTab:CreateInput({
   Name = "TackleHitbox (X)",
   CurrentValue = tostring(tackleHitboxX),
   PlaceholderText = "2.57",
   RemoveTextAfterFocusLost = false,
   Flag = "TackleHitboxX",
   Callback = function(Text)
      local value = tonumber(Text)

      if value then
         tackleHitboxX = value
         updateTackleHitbox()
      end
   end,
})

HitboxTab:CreateInput({
   Name = "TackleHitbox (Y)",
   CurrentValue = tostring(tackleHitboxY),
   PlaceholderText = "5.73",
   RemoveTextAfterFocusLost = false,
   Flag = "TackleHitboxY",
   Callback = function(Text)
      local value = tonumber(Text)

      if value then
         tackleHitboxY = value
         updateTackleHitbox()
      end
   end,
})

HitboxTab:CreateInput({
   Name = "TackleHitbox (Z)",
   CurrentValue = tostring(tackleHitboxZ),
   PlaceholderText = "2.064",
   RemoveTextAfterFocusLost = false,
   Flag = "TackleHitboxZ",
   Callback = function(Text)
      local value = tonumber(Text)

      if value then
         tackleHitboxZ = value
         updateTackleHitbox()
      end
   end,
})

HitboxTab:CreateInput({
   Name = "TackleHitbox Transparency",
   CurrentValue = tostring(tackleHitboxTransparency),
   PlaceholderText = "1",
   RemoveTextAfterFocusLost = false,
   Flag = "TackleHitboxTransparency",
   Callback = function(Text)
      local value = tonumber(Text)

      if value and value >= 0 and value <= 1 then
         tackleHitboxTransparency = value
         updateTackleHitbox()
      end
   end,
})

local HomeGoalSection = HitboxTab:CreateSection("Home Goal Hitbox")

HitboxTab:CreateToggle({
    Name = "Home Goal Hitbox",
    CurrentValue = false,
    Flag = "HomeGoalHitboxToggle",
    Callback = function(Value)
        homeGoalHitboxEnabled = Value
        updateHomeGoalHitbox()
    end,
})

HitboxTab:CreateInput({
    Name = "Home Goal Hitbox (X)",
    CurrentValue = tostring(homeGoalHitboxX),
    PlaceholderText = "31.327",
    RemoveTextAfterFocusLost = false,
    Flag = "HomeGoalHitboxX",
    Callback = function(Text)
        local value = tonumber(Text)

        if value then
            homeGoalHitboxX = value
            updateHomeGoalHitbox()
        end
    end,
})

HitboxTab:CreateInput({
    Name = "Home Goal Hitbox (Y)",
    CurrentValue = tostring(homeGoalHitboxY),
    PlaceholderText = "11.278",
    RemoveTextAfterFocusLost = false,
    Flag = "HomeGoalHitboxY",
    Callback = function(Text)
        local value = tonumber(Text)

        if value then
            homeGoalHitboxY = value
            updateHomeGoalHitbox()
        end
    end,
})

HitboxTab:CreateInput({
    Name = "Home Goal Hitbox (Z)",
    CurrentValue = tostring(homeGoalHitboxZ),
    PlaceholderText = "8.289",
    RemoveTextAfterFocusLost = false,
    Flag = "HomeGoalHitboxZ",
    Callback = function(Text)
        local value = tonumber(Text)

        if value then
            homeGoalHitboxZ = value
            updateHomeGoalHitbox()
        end
    end,
})

HitboxTab:CreateInput({
    Name = "Home Goal Transparency",
    CurrentValue = tostring(homeGoalTransparency),
    PlaceholderText = "1",
    RemoveTextAfterFocusLost = false,
    Flag = "HomeGoalTransparency",
    Callback = function(Text)
        local value = tonumber(Text)

        if value and value >= 0 and value <= 1 then
            homeGoalTransparency = value
            updateHomeGoalHitbox()
        end
    end,
})

local AwayGoalSection = HitboxTab:CreateSection("Away Goal Hitbox")

HitboxTab:CreateToggle({
    Name = "Away Goal Hitbox",
    CurrentValue = false,
    Flag = "AwayGoalHitboxToggle",
    Callback = function(Value)
        awayGoalHitboxEnabled = Value
        updateAwayGoalHitbox()
    end,
})

HitboxTab:CreateInput({
    Name = "Away Goal Hitbox (X)",
    CurrentValue = tostring(awayGoalHitboxX),
    PlaceholderText = "31.327",
    RemoveTextAfterFocusLost = false,
    Flag = "AwayGoalHitboxX",
    Callback = function(Text)
        local value = tonumber(Text)

        if value then
            awayGoalHitboxX = value
            updateAwayGoalHitbox()
        end
    end,
})

HitboxTab:CreateInput({
    Name = "Away Goal Hitbox (Y)",
    CurrentValue = tostring(awayGoalHitboxY),
    PlaceholderText = "11.278",
    RemoveTextAfterFocusLost = false,
    Flag = "AwayGoalHitboxY",
    Callback = function(Text)
        local value = tonumber(Text)

        if value then
            awayGoalHitboxY = value
            updateAwayGoalHitbox()
        end
    end,
})

HitboxTab:CreateInput({
    Name = "Away Goal Hitbox (Z)",
    CurrentValue = tostring(awayGoalHitboxZ),
    PlaceholderText = "8.289",
    RemoveTextAfterFocusLost = false,
    Flag = "AwayGoalHitboxZ",
    Callback = function(Text)
        local value = tonumber(Text)

        if value then
            awayGoalHitboxZ = value
            updateAwayGoalHitbox()
        end
    end,
})

HitboxTab:CreateInput({
    Name = "Away Goal Transparency",
    CurrentValue = tostring(awayGoalTransparency),
    PlaceholderText = "1",
    RemoveTextAfterFocusLost = false,
    Flag = "AwayGoalTransparency",
    Callback = function(Text)
        local value = tonumber(Text)

        if value and value >= 0 and value <= 1 then
            awayGoalTransparency = value
            updateAwayGoalHitbox()
        end
    end,
})

-- Cosmetics Tab
local CosmeticsTab = Window:CreateTab("Cosmetics", "palette")

local DribblesSection = CosmeticsTab:CreateSection("Dribbles")

CosmeticsTab:CreateToggle({
    Name = "Enable Dribbles",
    CurrentValue = false,
    Flag = "DribblesToggle",
    Callback = function(Value)
        dribbleEnabled = Value
        updateDribble()
    end,
})

CosmeticsTab:CreateDropdown({
    Name = "Select Dribble",
    Options = {
        "Float",
        "Penguin Slide",
        "Front Flip",
        "Flip",
        "WC26 Trophy Dribble",
        "Rainbow Flick",
         "Rivalry Dribble",
         "Super Dodge",
         "Step Over",
         "The Marseille Turn",
         "Special Rainbow Flick",
         "Golden Sleigh Dribble",
         "Sleigh Dribble",
         "Glitch Step",
         "Rainbow Snowboard Carve",
         "Snowboard Carve",
         "Sombrero Flick",
         "Tornado Spin",
         "None"
    },
    CurrentOption = {
        "Float"
    },
    MultipleOptions = false,
    Flag = "DribbleDropdown",
    Callback = function(Options)
        selectedDribble = Options[1]
        updateDribble()
    end,
})

local SideDribblesSection = CosmeticsTab:CreateSection("Side Dribbles")

CosmeticsTab:CreateToggle({
    Name = "Enable Side Dribbles",
    CurrentValue = false,
    Flag = "SideDribblesToggle",
    Callback = function(Value)
        sideDribbleEnabled = Value
        updateSideDribble()
    end,
})

CosmeticsTab:CreateDropdown({
    Name = "Select Side Dribble",
    Options = {
        "Flair Spin",
        "Heel to Ball Roll",
        "Juke",
        "Hocus Pocus",
        "Portugal Chop",
         "Snowboard Juke",
         "Snowman Dribble",
         "La Croqueta",
         "Ball Roll",
         "Stepover Out In",
         "Stepover In Out",
         "Elastico",
         "Roulette",
         "None"
    },
    CurrentOption = {
        "Flair Spin"
    },
    MultipleOptions = false,
    Flag = "SideDribbleDropdown",
    Callback = function(Options)
        selectedSideDribble = Options[1]
        updateSideDribble()
    end,
})

local BallThemesSection = CosmeticsTab:CreateSection("Ball Themes")

CosmeticsTab:CreateToggle({
    Name = "Enable Ball Theme",
    CurrentValue = false,
    Flag = "BallThemeToggle",
    Callback = function(Value)
        ballThemeEnabled = Value
        updateBallTheme()
    end,
})

CosmeticsTab:CreateDropdown({
    Name = "Select Ball Theme",
    Options = {
        "Snowball",
        "Fireball",
        "Celestial Awakening Ball",
        "Inferno Dragon Ball",
        "Thunder Emperor Ball",
        "Pumpkin Ball",
        "The Bomb",
        "Gumball",
        "Fishbowl",
        "Spiky",
        "Disco",
        "8-Bit",
        "Void Singularity Soccer Ball",
        "Riley's Football",
        "Atom Ball",
        "Laser Ball",
        "ESP Soccer Ball",
        "Champion Ball",
        "BvB Ball",
        "Purple BVB Soccer Ball",
        "Comet",
        "Influencer Ball",
        "WC26 Golden Soccer Ball",
        "Crimson Flame",
        "adidas Trionda Finals Pro Ball",
         "Reaper Ball",
         "Halloween Pumpkin Ball",
         "Innocent Smiley",
         "Prestige Ball Skin",
         "Sakura Spirit",
         "Roast Turkey Ball",
         "Turkey Egg Ball",
         "Fiery Ball",
         "Magic 8 Ball",
         "Old TV Ball",
         "Snowy Ball",
         "Sun Ball",
         "Soccer Ball",
         "2027 Ball",
         "Burger Ball",
         "Festive Ball",
         "Jingle Crest Striker",
         "Money Bag Football",
         "Sunset Palms Ball",
         "Valor Ball",
         "Snowman Ball",
         "Snowflake Football",
         "Cube"
    },
    CurrentOption = {
        "Snowball"
    },
    MultipleOptions = false,
    Flag = "BallThemeDropdown",
    Callback = function(Options)
        selectedBallTheme = Options[1]
        updateBallTheme()
    end,
})

-- Settings Tab
local SettingsTab = Window:CreateTab("Settings", "settings")
local Section = SettingsTab:CreateSection("Settings")

-- ============================================================
-- CONFIG TAB (NOWY, DZIAŁAJĄCY)
-- ============================================================
local ConfigTab = Window:CreateTab("Config", "save")
local ConfigSection = ConfigTab:CreateSection("Zapis konfiguracji")

-- Wybór slota
local selectedSlot = 1

ConfigTab:CreateDropdown({
    Name = "Slot konfiguracji",
    Options = {"1", "2", "3"},
    CurrentOption = {"1"},
    MultipleOptions = false,
    Flag = "ConfigSlotDropdown",
    Callback = function(Options)
        selectedSlot = tonumber(Options[1]) or 1
    end,
})

-- Nazwa konfiguracji
local configName = "Moja konfiguracja"

ConfigTab:CreateInput({
    Name = "Nazwa konfiguracji",
    CurrentValue = configName,
    PlaceholderText = "Moja konfiguracja",
    RemoveTextAfterFocusLost = false,
    Flag = "ConfigNameInput",
    Callback = function(Text)
        if Text and Text ~= "" then
            configName = Text
        end
    end,
})

-- Status
local statusLabel = nil

local function setStatus(text)
    if statusLabel and statusLabel.Set then
        pcall(function()
            statusLabel:Set(text)
        end)
    end
    print("[KSG HUB Config] " .. tostring(text))
end

-- Przyciski
ConfigTab:CreateButton({
    Name = "Zapisz konfigurację do slota",
    Callback = function()
        local ok, msg = saveConfigSlot(selectedSlot, configName)
        setStatus(msg)
        if ok then
            Rayfield:Notify({
                Title = "KSG HUB",
                Content = msg,
                Duration = 3,
            })
        else
            Rayfield:Notify({
                Title = "KSG HUB - Błąd",
                Content = msg,
                Duration = 3,
            })
        end
    end,
})

ConfigTab:CreateButton({
    Name = "Wczytaj konfigurację ze slota",
    Callback = function()
        local ok, msg = loadConfigSlot(selectedSlot)
        setStatus(msg)
        Rayfield:Notify({
            Title = "KSG HUB",
            Content = msg,
            Duration = 3,
        })
    end,
})

ConfigTab:CreateButton({
    Name = "Usuń konfigurację ze slota",
    Callback = function()
        local ok, msg = deleteConfigSlot(selectedSlot)
        setStatus(msg)
        Rayfield:Notify({
            Title = "KSG HUB",
            Content = msg,
            Duration = 3,
        })
    end,
})

ConfigTab:CreateButton({
    Name = "Info o slocie",
    Callback = function()
        local info = getConfigSlotInfo(selectedSlot)
        if info then
            local msg = "Slot " .. selectedSlot .. ": " .. tostring(info.name)
                .. " | zapisano: " .. tostring(info.savedAt)
            setStatus(msg)
            Rayfield:Notify({
                Title = "KSG HUB - Info",
                Content = msg,
                Duration = 4,
            })
        else
            local msg = "Slot " .. selectedSlot .. " jest pusty"
            setStatus(msg)
            Rayfield:Notify({
                Title = "KSG HUB - Info",
                Content = msg,
                Duration = 3,
            })
        end
    end,
})

-- About Tab
local AboutTab = Window:CreateTab("About", "info")
local Section = AboutTab:CreateSection("About")

AboutTab:CreateParagraph({
    Title = "About",
    Content = "Developed by LazixRobloxx & Ksg.\n\nBuilt for Roblox sports games.\nRefined through experience.\nMade to stand above the rest.\n\nKSG HUB #1."
})

RunService.Heartbeat:Connect(function()
    updateHitbox()
    updateTackleHitbox()
    updateHomeGoalHitbox()
    updateAwayGoalHitbox()

    if ballTrajectoryEnabled then

        if not trajectoryBall or not trajectoryBall.Parent then

            local foundBall = findTrajectoryFootball()

            if foundBall then
                connectTrajectoryBall(foundBall)
            end

        else

            if trajectoryBall:GetAttribute("State") ~= "Possessed" then

                local currentVelocity =
                    trajectoryBall.AssemblyLinearVelocity

                local velocityDelta =
                    (currentVelocity - lastVelocity).Magnitude

                if velocityDelta > KICK_THRESHOLD
                and not predicting then
                    predictBallTrajectory()
                end

                lastVelocity = currentVelocity

            end

        end

    end
end)
