-- ============================================================
-- STATS (dokładne ścieżki z Twojego screena)
-- ============================================================
local statsEnabled = false
local statSaves = 0
local statTackles = 0
local statAssists = 0
local statGoals = 0
local statPoints = 0
local statPingMs = 22

-- Ścieżka: Players → PlayerGui → GameGui
local function getGameGui()
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return nil end
    return pg:FindFirstChild("GameGui")
end

-- Ścieżka: GameGui → Leaderboard → LeaderboardEntry[player] (dla gracza używającego skryptu)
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

-- Ustawia Text w danej etykiecie (np. SavesColumnLabel)
local function setEntryLabel(name, value)
    local entry = getLeaderboardEntry()
    if not entry then return end
    local label = entry:FindFirstChild(name)
    if not label then
        -- fallback: szukaj w dzieciach po nazwie zawierającej "ColumnLabel"
        for _, obj in ipairs(entry:GetDescendants()) do
            if obj:IsA("TextLabel") and obj.Name == name then
                label = obj
                break
            end
        end
    end
    if label and label:IsA("TextLabel") then
        label.Text = tostring(value)
    end
end

local function applyStats()
    local entry = getLeaderboardEntry()
    if not entry then return end

    -- Etykiety w LeaderboardEntry[Dla gracza]
    for _, label in ipairs(entry:GetDescendants()) do
        if label:IsA("TextLabel") then
            local n = label.Name
            if n == "SavesColumnLabel" then
                label.Text = tostring(statSaves)
            elseif n == "TacklesColumnLabel" then
                label.Text = tostring(statTackles)
            elseif n == "AssistsColumnLabel" then
                label.Text = tostring(statAssists)
            elseif n == "GoalsColumnLabel" then
                label.Text = tostring(statGoals)
            elseif n == "PointsColumnLabel" then
                label.Text = tostring(statPoints)
            elseif n == "Ping" or n:lower():find("ping") then
                -- Ping z Players[player].Ping (atrybut) lub z wpisanej wartości ms
                local pingAttr = player:GetAttribute("Ping")
                local pingValue
                if pingAttr ~= nil then
                    pingValue = tonumber(pingAttr) or 0
                else
                    pingValue = statPingMs / 1000
                end
                label.Text = string.format("%.3f", pingValue)
            end
        end
    end
end
