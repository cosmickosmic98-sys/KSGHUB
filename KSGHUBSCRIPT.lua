-- KSG HUB – własny panel (bez Rayfielda w warstwie wizualnej)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- ============================================================
-- MOTYWY (pełne palety)
-- ============================================================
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

local currentThemeName = "Gray"
local currentCustomColor = ""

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
                text = Color3.fromRGB(240, 240, 245),
            }
        end
    end
    return t
end

-- ============================================================
-- STAN
-- ============================================================
local walkSpeedEnabled, walkSpeedValue = false, 16
local originalWalkSpeed, speedConnection
local jumpPowerEnabled, jumpPowerValue = false, 50
local originalJumpPower, jumpConnection
local hitboxEnabled, hitboxX, hitboxY, hitboxZ, hitboxTransparency = false, 4.521, 5.73, 2.398, 1
local tackleHitboxEnabled, tackleHitboxX, tackleHitboxY, tackleHitboxZ, tackleHitboxTransparency = false, 2.57, 5.73, 2.064, 1
local homeGoalHitboxEnabled, awayGoalHitboxEnabled = false, false
local homeGoalHitboxX, homeGoalHitboxY, homeGoalHitboxZ = 31.327, 11.278, 8.289
local awayGoalHitboxX, awayGoalHitboxY, awayGoalHitboxZ = 31.327, 11.278, 8.289
local homeGoalTransparency, awayGoalTransparency = 1, 1
local originalHomeGoalHitboxSize, originalAwayGoalHitboxSize
local originalHomeGoalTransparency, originalAwayGoalTransparency
local ballTrajectoryEnabled = false
local trajectoryBall, trajectoryStateConnection, lastVelocity, predicting = nil, nil, Vector3.zero, false
local trajectoryFolder = Instance.new("Folder"); trajectoryFolder.Name = "TrajectoryLine"; trajectoryFolder.Parent = workspace
local KICK_THRESHOLD, SAMPLE_DELAY, SIM_STEP, SIM_DURATION, LINE_LIFETIME, LINE_THICKNESS = 8, 0.05, 0.05, 1, 2, 0.15
local originalHitboxSize, originalHitboxTransparency
local originalTackleHitboxSize, originalTackleHitboxTransparency
local ballTPEnabled, ballTPKeybind = false, Enum.KeyCode.LeftControl
local selectedDribble, dribbleEnabled = "Float", false
local selectedSideDribble, sideDribbleEnabled = "Flair Spin", false
local selectedBallTheme, ballThemeEnabled = "Snowball", false
local cameraZoomEnabled, cameraZoomValue = false, 20
local notificationsDisabled = false

-- ============================================================
-- FUNKCJE GRY
-- ============================================================
local function clearTrajectoryLine() for _, c in ipairs(trajectoryFolder:GetChildren()) do c:Destroy() end end
local function updateDribble() player:SetAttribute("EquippedDribble", dribbleEnabled and selectedDribble or "None") end
local function updateSideDribble() player:SetAttribute("EquippedSideDribble", sideDribbleEnabled and selectedSideDribble or "None") end
local function updateBallTheme() player:SetAttribute("EquippedBallTheme", ballThemeEnabled and selectedBallTheme or "None") end

local function updateHitbox()
    local ch = player.Character; if not ch then return end
    local hb = ch:FindFirstChild("Hitbox"); if hb and hb:IsA("BasePart") then
        if hitboxEnabled then
            if not originalHitboxSize then originalHitboxSize = hb.Size end
            if not originalHitboxTransparency then originalHitboxTransparency = hb.Transparency end
            hb.Size = Vector3.new(hitboxX, hitboxY, hitboxZ); hb.Transparency = hitboxTransparency
        else
            if originalHitboxSize then hb.Size = originalHitboxSize end
            if originalHitboxTransparency then hb.Transparency = originalHitboxTransparency end
        end
    end
end

local function updateTackleHitbox()
    local ch = player.Character; if not ch then return end
    local hb = ch:FindFirstChild("TackleHitbox"); if hb and hb:IsA("BasePart") then
        if tackleHitboxEnabled then
            if not originalTackleHitboxSize then originalTackleHitboxSize = hb.Size end
            if not originalTackleHitboxTransparency then originalTackleHitboxTransparency = hb.Transparency end
            hb.Size = Vector3.new(tackleHitboxX, tackleHitboxY, tackleHitboxZ); hb.Transparency = tackleHitboxTransparency
        else
            if originalTackleHitboxSize then hb.Size = originalTackleHitboxSize end
            if originalTackleHitboxTransparency then hb.Transparency = originalTackleHitboxTransparency end
        end
    end
end

local function findStadiumRoot()
    for _, o in ipairs(workspace:GetChildren()) do if o.Name:match("^Stadium") then return o end end
end

local function updateHomeGoalHitbox()
    local r = findStadiumRoot(); if not r then return end
    local t = r:FindFirstChild("Teams"); local h = t and t:FindFirstChild("Home"); local g = h and h:FindFirstChild("Goal"); local hb = g and g:FindFirstChild("Hitbox")
    if hb and hb:IsA("BasePart") then
        if homeGoalHitboxEnabled then
            if not originalHomeGoalHitboxSize then originalHomeGoalHitboxSize = hb.Size end
            if not originalHomeGoalTransparency then originalHomeGoalTransparency = hb.Transparency end
            hb.Size = Vector3.new(homeGoalHitboxX, homeGoalHitboxY, homeGoalHitboxZ); hb.Transparency = homeGoalTransparency
        else
            if originalHomeGoalHitboxSize then hb.Size = originalHomeGoalHitboxSize end
            if originalHomeGoalTransparency then hb.Transparency = originalHomeGoalTransparency end
        end
    end
end

local function updateAwayGoalHitbox()
    local r = findStadiumRoot(); if not r then return end
    local t = r:FindFirstChild("Teams"); local a = t and t:FindFirstChild("Away"); local g = a and a:FindFirstChild("Goal"); local hb = g and g:FindFirstChild("Hitbox")
    if hb and hb:IsA("BasePart") then
        if awayGoalHitboxEnabled then
            if not originalAwayGoalHitboxSize then originalAwayGoalHitboxSize = hb.Size end
            if not originalAwayGoalTransparency then originalAwayGoalTransparency = hb.Transparency end
            hb.Size = Vector3.new(awayGoalHitboxX, awayGoalHitboxY, awayGoalHitboxZ); hb.Transparency = awayGoalTransparency
        else
            if originalAwayGoalHitboxSize then hb.Size = originalAwayGoalHitboxSize end
            if originalAwayGoalTransparency then hb.Transparency = originalAwayGoalTransparency end
        end
    end
end

local function updateWalkSpeed()
    local ch = player.Character; if not ch then return end
    local hum = ch:FindFirstChild("Humanoid"); if not hum then return end
    if not originalWalkSpeed then originalWalkSpeed = hum.WalkSpeed end
    if speedConnection then speedConnection:Disconnect(); speedConnection = nil end
    if walkSpeedEnabled then
        speedConnection = RunService.RenderStepped:Connect(function() if hum.Parent and hum.WalkSpeed ~= walkSpeedValue then hum.WalkSpeed = walkSpeedValue end end)
    else hum.WalkSpeed = originalWalkSpeed end
end

local function updateJumpPower()
    local ch = player.Character; if not ch then return end
    local hum = ch:FindFirstChild("Humanoid"); if not hum then return end
    if not originalJumpPower then originalJumpPower = hum.JumpPower end
    if jumpConnection then jumpConnection:Disconnect(); jumpConnection = nil end
    if jumpPowerEnabled then
        jumpConnection = RunService.RenderStepped:Connect(function() if hum.Parent and hum.JumpPower ~= jumpPowerValue then hum.JumpPower = jumpPowerValue end end)
    else hum.JumpPower = originalJumpPower end
end

local function updateCameraMaxZoomDistance()
    player.CameraMaxZoomDistance = cameraZoomEnabled and cameraZoomValue or 20
end

local function findTrajectoryFootball()
    for _, o in ipairs(workspace:GetDescendants()) do if o:IsA("BasePart") and o.Name:match("^Football") then return o end end
end

local function addTrajectorySegment(a, b)
    local d = (b - a).Magnitude; if d < 0.01 then return end
    local s = Instance.new("Part"); s.Anchored = true; s.CanCollide = false; s.CanQuery = false; s.CanTouch = false
    s.Material = Enum.Material.Neon; s.Color = Color3.fromRGB(255,80,0); s.Size = Vector3.new(LINE_THICKNESS, LINE_THICKNESS, d)
    s.CFrame = CFrame.new(a, b) * CFrame.new(0,0,-d/2); s.Parent = trajectoryFolder
end

local function drawBallTrajectory(pos, vel, acc)
    clearTrajectoryLine(); local prev = pos; local v = vel; local elapsed = 0
    while elapsed < SIM_DURATION do elapsed += SIM_STEP; v += acc * SIM_STEP; local nxt = prev + v * SIM_STEP; addTrajectorySegment(prev, nxt); prev = nxt end
    task.delay(LINE_LIFETIME, clearTrajectoryLine)
end

local function predictBallTrajectory()
    if predicting or not trajectoryBall then return end
    predicting = true; local pos = trajectoryBall.Position; local vel = trajectoryBall.AssemblyLinearVelocity
    task.wait(SAMPLE_DELAY); if not trajectoryBall or not trajectoryBall.Parent then predicting = false; return end
    local nv = trajectoryBall.AssemblyLinearVelocity; local acc = (nv - vel) / SAMPLE_DELAY
    drawBallTrajectory(pos, vel, acc); predicting = false
end

local function connectTrajectoryBall(ball)
    if trajectoryStateConnection then trajectoryStateConnection:Disconnect(); trajectoryStateConnection = nil end
    trajectoryBall = ball; if not trajectoryBall then return end
    lastVelocity = trajectoryBall.AssemblyLinearVelocity; local lastState = trajectoryBall:GetAttribute("State")
    trajectoryStateConnection = trajectoryBall:GetAttributeChangedSignal("State"):Connect(function()
        local ns = trajectoryBall:GetAttribute("State"); if lastState == "Possessed" and ns ~= "Possessed" then predictBallTrajectory() end; lastState = ns
    end)
end

local function getFootball()
    local function isF(o) return (o:IsA("BasePart") or o:IsA("Model")) and o.Name:match("^Football") ~= nil end
    local misc = workspace:FindFirstChild("Misc"); if misc then for _, o in ipairs(misc:GetChildren()) do if isF(o) then return o end end end
    for _, o in ipairs(workspace:GetChildren()) do if o.Name:match("^Stadium") then for _, d in ipairs(o:GetDescendants()) do if isF(d) then return d end end end end
    local function search(c, depth) if depth > 6 then return nil end; for _, o in ipairs(c:GetChildren()) do if o:IsA("Camera") or o:IsA("Terrain") then continue end; if isF(o) then return o end; local f = search(o, depth+1); if f then return f end end end
    return search(workspace, 0)
end

local function teleportFootball()
    local ch = player.Character; if not ch then return end
    local r = ch:FindFirstChild("HumanoidRootPart"); if not r then return end
    local f = getFootball(); if not f then return end
    local target = r.CFrame
    if f:IsA("Model") then f:PivotTo(target); if f.PrimaryPart then f.PrimaryPart.AssemblyLinearVelocity = Vector3.zero; f.PrimaryPart.AssemblyAngularVelocity = Vector3.zero end
    elseif f:IsA("BasePart") then f.CFrame = target; f.AssemblyLinearVelocity = Vector3.zero; f.AssemblyAngularVelocity = Vector3.zero end
end

player.CharacterAdded:Connect(function(ch)
    originalHitboxSize = nil; originalTackleHitboxSize = nil; originalWalkSpeed = nil; originalJumpPower = nil
    ch:WaitForChild("Humanoid", 5); updateWalkSpeed(); updateJumpPower(); ch:WaitForChild("Hitbox", 5); ch:WaitForChild("TackleHitbox", 5)
    updateHitbox(); updateTackleHitbox(); updateHomeGoalHitbox(); updateAwayGoalHitbox()
end)

-- ============================================================
-- CONFIG SYSTEM
-- ============================================================
local CONFIG_FOLDER = "KSG_HUB"
local slotNames = { "Slot 1", "Slot 2", "Slot 3" }
local selectedSlot = 1
local configName = "My Config"

local function ensureFolder() if isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end end
local function getConfigPath(slot) return CONFIG_FOLDER .. "/config_" .. tostring(slot) .. ".json" end

local function collectConfig()
    return {
        ballTPEnabled = ballTPEnabled, ballTPKeybind = ballTPKeybind and ballTPKeybind.Name or "LeftControl",
        ballTrajectoryEnabled = ballTrajectoryEnabled,
        walkSpeedEnabled = walkSpeedEnabled, walkSpeedValue = walkSpeedValue,
        jumpPowerEnabled = jumpPowerEnabled, jumpPowerValue = jumpPowerValue,
        cameraZoomEnabled = cameraZoomEnabled, cameraZoomValue = cameraZoomValue,
        hitboxEnabled = hitboxEnabled, hitboxX = hitboxX, hitboxY = hitboxY, hitboxZ = hitboxZ, hitboxTransparency = hitboxTransparency,
        tackleHitboxEnabled = tackleHitboxEnabled, tackleHitboxX = tackleHitboxX, tackleHitboxY = tackleHitboxY, tackleHitboxZ = tackleHitboxZ, tackleHitboxTransparency = tackleHitboxTransparency,
        homeGoalHitboxEnabled = homeGoalHitboxEnabled, homeGoalHitboxX = homeGoalHitboxX, homeGoalHitboxY = homeGoalHitboxY, homeGoalHitboxZ = homeGoalHitboxZ, homeGoalTransparency = homeGoalTransparency,
        awayGoalHitboxEnabled = awayGoalHitboxEnabled, awayGoalHitboxX = awayGoalHitboxX, awayGoalHitboxY = awayGoalHitboxY, awayGoalHitboxZ = awayGoalHitboxZ, awayGoalTransparency = awayGoalTransparency,
        dribbleEnabled = dribbleEnabled, selectedDribble = selectedDribble,
        sideDribbleEnabled = sideDribbleEnabled, selectedSideDribble = selectedSideDribble,
        ballThemeEnabled = ballThemeEnabled, selectedBallTheme = selectedBallTheme,
        notificationsDisabled = notificationsDisabled,
        currentThemeName = currentThemeName, currentCustomColor = currentCustomColor,
    }
end

local function applyConfig(cfg)
    if type(cfg) ~= "table" then return end
    ballTPEnabled = cfg.ballTPEnabled == true
    if cfg.ballTPKeybind then local ok, k = pcall(function() return Enum.KeyCode[cfg.ballTPKeybind] end); ballTPKeybind = (ok and k) or Enum.KeyCode.LeftControl end
    ballTrajectoryEnabled = cfg.ballTrajectoryEnabled == true
    walkSpeedEnabled = cfg.walkSpeedEnabled == true; walkSpeedValue = cfg.walkSpeedValue or 16
    jumpPowerEnabled = cfg.jumpPowerEnabled == true; jumpPowerValue = cfg.jumpPowerValue or 50
    cameraZoomEnabled = cfg.cameraZoomEnabled == true; cameraZoomValue = cfg.cameraZoomValue or 20
    hitboxEnabled = cfg.hitboxEnabled == true; hitboxX = cfg.hitboxX or 4.521; hitboxY = cfg.hitboxY or 5.73; hitboxZ = cfg.hitboxZ or 2.398; hitboxTransparency = cfg.hitboxTransparency or 1
    tackleHitboxEnabled = cfg.tackleHitboxEnabled == true; tackleHitboxX = cfg.tackleHitboxX or 2.57; tackleHitboxY = cfg.tackleHitboxY or 5.73; tackleHitboxZ = cfg.tackleHitboxZ or 2.064; tackleHitboxTransparency = cfg.tackleHitboxTransparency or 1
    homeGoalHitboxEnabled = cfg.homeGoalHitboxEnabled == true; homeGoalHitboxX = cfg.homeGoalHitboxX or 31.327; homeGoalHitboxY = cfg.homeGoalHitboxY or 11.278; homeGoalHitboxZ = cfg.homeGoalHitboxZ or 8.289; homeGoalTransparency = cfg.homeGoalTransparency or 1
    awayGoalHitboxEnabled = cfg.awayGoalHitboxEnabled == true; awayGoalHitboxX = cfg.awayGoalHitboxX or 31.327; awayGoalHitboxY = cfg.awayGoalHitboxY or 11.278; awayGoalHitboxZ = cfg.awayGoalHitboxZ or 8.289; awayGoalTransparency = cfg.awayGoalTransparency or 1
    dribbleEnabled = cfg.dribbleEnabled == true; selectedDribble = cfg.selectedDribble or "Float"
    sideDribbleEnabled = cfg.sideDribbleEnabled == true; selectedSideDribble = cfg.selectedSideDribble or "Flair Spin"
    ballThemeEnabled = cfg.ballThemeEnabled == true; selectedBallTheme = cfg.selectedBallTheme or "Snowball"
    notificationsDisabled = cfg.notificationsDisabled == true
    currentThemeName = cfg.currentThemeName or "Gray"; currentCustomColor = cfg.currentCustomColor or ""
    updateWalkSpeed(); updateJumpPower(); updateCameraMaxZoomDistance(); updateHitbox(); updateTackleHitbox(); updateHomeGoalHitbox(); updateAwayGoalHitbox(); updateDribble(); updateSideDribble(); updateBallTheme()
end

local function saveConfigSlot(slot, name)
    ensureFolder()
    local data = { name = name or ("Config " .. tostring(slot)), savedAt = os.date("%Y-%m-%d %H:%M:%S"), settings = collectConfig() }
    local ok, encoded = pcall(function() return HttpService:JSONEncode(data) end)
    if not ok then return false, "JSON encoding failed" end
    local writeOk, err = pcall(function() writefile(getConfigPath(slot), encoded) end)
    if not writeOk then return false, "File write failed: " .. tostring(err) end
    slotNames[slot] = data.name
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
    return true, "Loaded: " .. tostring(data.name or ("Slot " .. slot))
end

local function deleteConfigSlot(slot)
    ensureFolder()
    local path = getConfigPath(slot)
    if not isfile or not isfile(path) then return false, "Slot is empty" end
    local ok, err = pcall(function() delfile(path) end)
    if not ok then return false, "Delete failed: " .. tostring(err) end
    slotNames[slot] = "Slot " .. tostring(slot)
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
    for i = 1, 3 do local info = getConfigSlotInfo(i); if info and info.name then slotNames[i] = info.name end end
end

-- ============================================================
-- WŁASNY PANEL (ScreenGui)
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "KSG_HUB_Panel"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = (gethui and gethui()) or CoreGui

local MIN_W, MIN_H, MAX_W, MAX_H = 480, 320, 1600, 1000
local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.new(0, 600, 0, 420)
root.Position = UDim2.new(0, 40, 0, 40)
root.BackgroundColor3 = Color3.fromRGB(26, 27, 34)
root.BorderSizePixel = 0
root.ClipsDescendants = true
root.Parent = gui
Instance.new("UICorner", root).CornerRadius = UDim.new(0, 12)

local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.BackgroundColor3 = Color3.fromRGB(36, 37, 46)
titleBar.BorderSizePixel = 0
titleBar.Parent = root

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "KSG HUB"
titleLabel.TextColor3 = Color3.fromRGB(235, 235, 240)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(48, 49, 60)
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(235, 235, 240)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.Parent = titleBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -36)
body.Position = UDim2.new(0, 0, 0, 36)
body.BackgroundTransparency = 1
body.Parent = root

-- przeciąganie
local dragging, dragStart, startPos
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = root.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

-- resize za krawędź (lewa, prawa, dolna – góra wyłączona)
local function installEdgeResize()
    local thickness = 6
    local sides = {
        { size = UDim2.new(0, thickness, 1, 0), pos = UDim2.new(0, 0, 0, 0), dirX = -1, dirY = 0 },
        { size = UDim2.new(0, thickness, 1, 0), pos = UDim2.new(1, -thickness, 0, 0), dirX = 1, dirY = 0 },
        { size = UDim2.new(1, 0, 0, thickness), pos = UDim2.new(0, 0, 1, -thickness), dirX = 0, dirY = 1 },
    }
    for _, s in ipairs(sides) do
        local strip = Instance.new("Frame")
        strip.Size = s.size; strip.Position = s.pos
        strip.BackgroundTransparency = 1; strip.Active = true; strip.Parent = root
        local d, sm, ss
        strip.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                d = true; sm = input.Position; ss = root.AbsoluteSize
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if d and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - sm
                local w = math.clamp(ss.X + delta.X * s.dirX, MIN_W, MAX_W)
                local h = math.clamp(ss.Y + delta.Y * s.dirY, MIN_H, MAX_H)
                root.Size = UDim2.new(0, w, 0, h)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then d = false end
        end)
    end
end

-- ============================================================
-- BUDOWA UI (własne kontrolki)
-- ============================================================
local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, 0, 0, 44)
tabsBar.BackgroundTransparency = 1
tabsBar.Parent = body

local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -24, 1, -56)
content.Position = UDim2.new(0, 12, 0, 50)
content.BackgroundTransparency = 1
content.ScrollBarThickness = 6
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = body

local function clearContent() for _, c in ipairs(content:GetChildren()) do c:Destroy() end end

local function makeRow(label, value, kind, onChange)
    local p = currentPalette()
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = p.panel
    row.Parent = content
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -160, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = p.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 14
    lbl.Parent = row

    if kind == "toggle" then
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 46, 0, 24)
        btn.Position = UDim2.new(1, -58, 0, 7)
        btn.BackgroundColor3 = value and p.accent or p.button
        btn.Text = ""
        btn.Parent = row
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
        local state = value
        btn.MouseButton1Click:Connect(function()
            state = not state
            btn.BackgroundColor3 = state and currentPalette().accent or currentPalette().button
            onChange(state)
        end)
    elseif kind == "input" then
        local box = Instance.new("TextBox")
        box.Size = UDim2.new(0, 90, 0, 24)
        box.Position = UDim2.new(1, -102, 0, 7)
        box.BackgroundColor3 = p.button
        box.Text = tostring(value)
        box.TextColor3 = p.text
        box.Font = Enum.Font.Gotham
        box.TextSize = 13
        box.ClearTextOnFocus = false
        box.Parent = row
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
        box.FocusLost:Connect(function() onChange(box.Text) end)
    elseif kind == "button" then
        row.Size = UDim2.new(1, 0, 0, 36)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 1, 0)
        btn.BackgroundColor3 = p.accent
        btn.Text = label
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 14
        btn.Parent = row
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        btn.MouseButton1Click:Connect(onChange)
    elseif kind == "dropdown" then
        local box = Instance.new("TextButton")
        box.Size = UDim2.new(0, 140, 0, 24)
        box.Position = UDim2.new(1, -152, 0, 7)
        box.BackgroundColor3 = p.button
        box.Text = tostring(value)
        box.TextColor3 = p.text
        box.Font = Enum.Font.Gotham
        box.TextSize = 12
        box.TextTruncate = Enum.TextTruncate.AtEnd
        box.Parent = row
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
        local options = onChange.options or {}
        local idx = 1
        for i, o in ipairs(options) do if o == value then idx = i end end
        box.MouseButton1Click:Connect(function()
            if #options == 0 then return end
            idx = idx % #options + 1
            local chosen = options[idx]
            box.Text = chosen
            onChange(chosen)
        end)
        if onChange.onReady then onChange.onReady(box) end
    end
    return row
end

local DRIBBLES = { "Float","Penguin Slide","Front Flip","Flip","WC26 Trophy Dribble","Rainbow Flick","Rivalry Dribble","Super Dodge","Step Over","The Marseille Turn","Special Rainbow Flick","Golden Sleigh Dribble","Sleigh Dribble","Glitch Step","Rainbow Snowboard Carve","Snowboard Carve","Sombrero Flick","Tornado Spin","None" }
local SIDE_DRIBBLES = { "Flair Spin","Heel to Ball Roll","Juke","Hocus Pocus","Portugal Chop","Snowboard Juke","Snowman Dribble","La Croqueta","Ball Roll","Stepover Out In","Stepover In Out","Elastico","Roulette","None" }
local BALL_THEMES = { "Snowball","Fireball","Celestial Awakening Ball","Inferno Dragon Ball","Thunder Emperor Ball","Pumpkin Ball","The Bomb","Gumball","Fishbowl","Spiky","Disco","8-Bit","Void Singularity Soccer Ball","Riley's Football","Atom Ball","Laser Ball","ESP Soccer Ball","Champion Ball","BvB Ball","Purple BVB Soccer Ball","Comet","Influencer Ball","WC26 Golden Soccer Ball","Crimson Flame","adidas Trionda Finals Pro Ball","Reaper Ball","Halloween Pumpkin Ball","Innocent Smiley","Prestige Ball Skin","Sakura Spirit","Roast Turkey Ball","Turkey Egg Ball","Fiery Ball","Magic 8 Ball","Old TV Ball","Snowy Ball","Sun Ball","Soccer Ball","2027 Ball","Burger Ball","Festive Ball","Jingle Crest Striker","Money Bag Football","Sunset Palms Ball","Valor Ball","Snowman Ball","Snowflake Football","Cube" }

local function renderTab(tabName)
    clearContent()
    local p = currentPalette()
    local y = 0
    local function add(label, value, kind, cb)
        local r = makeRow(label, value, kind, cb)
        r.Position = UDim2.new(0, 0, 0, y)
        y = y + 46
    end

    if tabName == "Misc" then
        add("Ball TP", ballTPEnabled, "toggle", function(v) ballTPEnabled = v end)
        add("Ball TP Keybind", ballTPKeybind.Name, "dropdown", setmetatable({ options = {"LeftControl","RightControl","LeftAlt","RightAlt","F","G","H","Q","E"} }, { __call = function(_, o) ballTPKeybind = Enum.KeyCode[o] end }))
        add("Ball Trajectory", ballTrajectoryEnabled, "toggle", function(v) ballTrajectoryEnabled = v; if not v then clearTrajectoryLine() end end)
        add("Walkspeed", walkSpeedEnabled, "toggle", function(v) walkSpeedEnabled = v; updateWalkSpeed() end)
        add("Walkspeed Value", walkSpeedValue, "input", function(t) local n = tonumber(t); if n then walkSpeedValue = n; updateWalkSpeed() end end)
        add("JumpPower", jumpPowerEnabled, "toggle", function(v) jumpPowerEnabled = v; updateJumpPower() end)
        add("JumpPower Value", jumpPowerValue, "input", function(t) local n = tonumber(t); if n then jumpPowerValue = n; updateJumpPower() end end)
        add("Camera Max Zoom", cameraZoomEnabled, "toggle", function(v) cameraZoomEnabled = v; updateCameraMaxZoomDistance() end)
        add("Camera Max Zoom Distance", cameraZoomValue, "input", function(t) local n = tonumber(t); if n then cameraZoomValue = n; updateCameraMaxZoomDistance() end end)
    elseif tabName == "Hitbox" then
        add("Hitbox", hitboxEnabled, "toggle", function(v) hitboxEnabled = v; updateHitbox() end)
        add("Hitbox X", hitboxX, "input", function(t) local n = tonumber(t); if n then hitboxX = n; updateHitbox() end end)
        add("Hitbox Y", hitboxY, "input", function(t) local n = tonumber(t); if n then hitboxY = n; updateHitbox() end end)
        add("Hitbox Z", hitboxZ, "input", function(t) local n = tonumber(t); if n then hitboxZ = n; updateHitbox() end end)
        add("Hitbox Transparency", hitboxTransparency, "input", function(t) local n = tonumber(t); if n then hitboxTransparency = math.clamp(n,0,1); updateHitbox() end end)
        add("TackleHitbox", tackleHitboxEnabled, "toggle", function(v) tackleHitboxEnabled = v; updateTackleHitbox() end)
        add("TackleHitbox X", tackleHitboxX, "input", function(t) local n = tonumber(t); if n then tackleHitboxX = n; updateTackleHitbox() end end)
        add("TackleHitbox Y", tackleHitboxY, "input", function(t) local n = tonumber(t); if n then tackleHitboxY = n; updateTackleHitbox() end end)
        add("TackleHitbox Z", tackleHitboxZ, "input", function(t) local n = tonumber(t); if n then tackleHitboxZ = n; updateTackleHitbox() end end)
        add("TackleHitbox Transparency", tackleHitboxTransparency, "input", function(t) local n = tonumber(t); if n then tackleHitboxTransparency = math.clamp(n,0,1); updateTackleHitbox() end end)
        add("Home Goal Hitbox", homeGoalHitboxEnabled, "toggle", function(v) homeGoalHitboxEnabled = v; updateHomeGoalHitbox() end)
        add("Home Goal X", homeGoalHitboxX, "input", function(t) local n = tonumber(t); if n then homeGoalHitboxX = n; updateHomeGoalHitbox() end end)
        add("Home Goal Y", homeGoalHitboxY, "input", function(t) local n = tonumber(t); if n then homeGoalHitboxY = n; updateHomeGoalHitbox() end end)
        add("Home Goal Z", homeGoalHitboxZ, "input", function(t) local n = tonumber(t); if n then homeGoalHitboxZ = n; updateHomeGoalHitbox() end end)
        add("Home Goal Transparency", homeGoalTransparency, "input", function(t) local n = tonumber(t); if n then homeGoalTransparency = math.clamp(n,0,1); updateHomeGoalHitbox() end end)
        add("Away Goal Hitbox", awayGoalHitboxEnabled, "toggle", function(v) awayGoalHitboxEnabled = v; updateAwayGoalHitbox() end)
        add("Away Goal X", awayGoalHitboxX, "input", function(t) local n = tonumber(t); if n then awayGoalHitboxX = n; updateAwayGoalHitbox() end end)
        add("Away Goal Y", awayGoalHitboxY, "input", function(t) local n = tonumber(t); if n then awayGoalHitboxY = n; updateAwayGoalHitbox() end end)
        add("Away Goal Z", awayGoalHitboxZ, "input", function(t) local n = tonumber(t); if n then awayGoalHitboxZ = n; updateAwayGoalHitbox() end end)
        add("Away Goal Transparency", awayGoalTransparency, "input", function(t) local n = tonumber(t); if n then awayGoalTransparency = math.clamp(n,0,1); updateAwayGoalHitbox() end end)
    elseif tabName == "Cosmetics" then
        add("Enable Dribbles", dribbleEnabled, "toggle", function(v) dribbleEnabled = v; updateDribble() end)
        add("Select Dribble", selectedDribble, "dropdown", setmetatable({ options = DRIBBLES }, { __call = function(_, o) selectedDribble = o; updateDribble() end }))
        add("Enable Side Dribbles", sideDribbleEnabled, "toggle", function(v) sideDribbleEnabled = v; updateSideDribble() end)
        add("Select Side Dribble", selectedSideDribble, "dropdown", setmetatable({ options = SIDE_DRIBBLES }, { __call = function(_, o) selectedSideDribble = o; updateSideDribble() end }))
        add("Enable Ball Theme", ballThemeEnabled, "toggle", function(v) ballThemeEnabled = v; updateBallTheme() end)
        add("Select Ball Theme", selectedBallTheme, "dropdown", setmetatable({ options = BALL_THEMES }, { __call = function(_, o) selectedBallTheme = o; updateBallTheme() end }))
    elseif tabName == "Settings" then
        add("Disable All Notifications", notificationsDisabled, "toggle", function(v) notificationsDisabled = v end)
        add("UI Color Theme", currentThemeName, "dropdown", setmetatable({ options = {"Gray","Amethyst","Ocean","Emerald","Crimson","Sunset","Rose","Midnight","Forest","Gold","Ice","Monochrome","Lavender","Neon","Dark"} }, { __call = function(_, o) currentThemeName = o; currentCustomColor = ""; applyTheme() end }))
        add("Custom Color (HEX)", currentCustomColor, "input", function(t) currentCustomColor = t; applyTheme() end)
    elseif tabName == "Config" then
        add("Config Slot", slotNames[selectedSlot], "dropdown", setmetatable({ options = {slotNames[1], slotNames[2], slotNames[3]} }, { __call = function(_, o) for i, n in ipairs(slotNames) do if n == o then selectedSlot = i end end end }))
        add("Config Name", configName, "input", function(t) if t ~= "" then configName = t end end)
        add("Save Config to Slot", nil, "button", function() local ok, msg = saveConfigSlot(selectedSlot, configName); print(msg); renderTab("Config") end)
        add("Load Config from Slot", nil, "button", function() local ok, msg = loadConfigSlot(selectedSlot); print(msg); renderTab("Config") end)
        add("Delete Config from Slot", nil, "button", function() local ok, msg = deleteConfigSlot(selectedSlot); print(msg); renderTab("Config") end)
        add("Slot Info", nil, "button", function() local info = getConfigSlotInfo(selectedSlot); print(info and (info.name .. " | " .. info.savedAt) or "empty") end)
    elseif tabName == "About" then
        local row = Instance.new("Frame"); row.Size = UDim2.new(1, 0, 0, 100); row.BackgroundTransparency = 1; row.Parent = content
        local l = Instance.new("TextLabel"); l.Size = UDim2.new(1, 0, 1, 0); l.BackgroundTransparency = 1
        l.Text = "KSG HUB\nDeveloped by LazixRobloxx & Ksg\nRefined through experience.\n\nKSG HUB #1."
        l.TextColor3 = p.text; l.Font = Enum.Font.Gotham; l.TextSize = 14; l.Parent = row
    end
end

local function applyTheme()
    local p = currentPalette()
    root.BackgroundColor3 = p.bg
    titleBar.BackgroundColor3 = p.panel
    titleLabel.TextColor3 = p.text
    for _, d in ipairs(body:GetDescendants()) do
        if d:IsA("Frame") then
            if d.Name == "TitleBar" then d.BackgroundColor3 = p.panel
            elseif d.Parent == content then d.BackgroundColor3 = p.panel
            else d.BackgroundColor3 = p.bg end
        elseif d:IsA("TextButton") then
            d.BackgroundColor3 = p.button; d.TextColor3 = p.text
        elseif d:IsA("TextLabel") then d.TextColor3 = p.text
        elseif d:IsA("TextBox") then d.BackgroundColor3 = p.button; d.TextColor3 = p.text end
    end
    renderTab(currentTab)
end

local tabs = { "Misc", "Hitbox", "Cosmetics", "Settings", "Config", "About" }
local currentTab = "Misc"
for i, name in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 96, 0, 32)
    btn.Position = UDim2.new(0, 8 + (i-1)*100, 0, 6)
    btn.BackgroundColor3 = currentPalette().panel
    btn.Text = name
    btn.TextColor3 = currentPalette().text
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Parent = tabsBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(function()
        currentTab = name
        renderTab(name)
    end)
end

closeBtn.MouseButton1Click:Connect(function() gui.Enabled = false end)
UserInputService.InputBegan:Connect(function(input, gpe)
    if not gpe and input.KeyCode == Enum.KeyCode.K then gui.Enabled = not gui.Enabled end
    if not gpe and input.KeyCode == ballTPKeybind and ballTPEnabled then teleportFootball() end
end)

loadSlotNames()
installEdgeResize()
renderTab("Misc")
applyTheme()

-- ============================================================
-- HEARTBEAT
-- ============================================================
RunService.Heartbeat:Connect(function()
    updateHitbox(); updateTackleHitbox(); updateHomeGoalHitbox(); updateAwayGoalHitbox()
    if ballTrajectoryEnabled then
        if not trajectoryBall or not trajectoryBall.Parent then local f = findTrajectoryFootball(); if f then connectTrajectoryBall(f) end
        elseif trajectoryBall:GetAttribute("State") ~= "Possessed" then
            local cv = trajectoryBall.AssemblyLinearVelocity; local vd = (cv - lastVelocity).Magnitude
            if vd > KICK_THRESHOLD and not predicting then predictBallTrajectory() end; lastVelocity = cv
        end
    end
end)
