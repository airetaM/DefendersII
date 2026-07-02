-- Weather and season manager: lighting, tree seasonal changes, thunder

local WeatherManager = {}

WeatherManager.Season = Map.LobbyOption("season")

-- Lighting state
WeatherManager.Light = 0
WeatherManager.RedLight = 1
WeatherManager.GreenLight = 1
WeatherManager.BlueLight = 1
WeatherManager.RateOfIncrease = 0.001

-- Day/night cycle
WeatherManager.BrightnessChangeSpeed = 28
WeatherManager.ColorChangeSpeed = 28
WeatherManager.BrightestLight = 1.0
WeatherManager.DarkestLight = 0.6
WeatherManager.DayDuration = 5000
WeatherManager.NightDuration = 5000

-- Color targets
WeatherManager.DesiredRed = 1
WeatherManager.DesiredGreen = 1
WeatherManager.DesiredBlue = 1

-- Month/year
WeatherManager.Month = 3
WeatherManager.Year = 2022
WeatherManager.MonthName = "Maerz"
WeatherManager.Firstyear = false

-- Thunder
WeatherManager.ThunderRiskfactor = { 1, 2, 3 }
WeatherManager.SmoothThunderstorm = false
WeatherManager.NormalThunderstorm = false
WeatherManager.HardThunderstorm = false

-- Tree type lists
local AllTrees = { "t03", "t10", "t11", "t12", "t13", "t14", "t15", "t17", "tc02", "tc05" }
local AllNeedleTrees = { "t01", "t02", "t05", "t06", "t07", "t08", "t16", "tc01", "tc03", "tc04" }
local AllBuildings = { "v01", "v02", "v03", "v04", "v05", "v06", "v07", "v08", "v09", "v10", "v11", "v12", "v13", "v14", "v15", "v16", "v17", "v18" }

--- Initialize weather based on season
function WeatherManager.Initialize()
    local season = WeatherManager.Season
    if season == "spring" then
        WeatherManager.Month = 3
        WeatherManager.Light = 0.91
        WeatherManager.RedLight = 0.95
        WeatherManager.GreenLight = 1.07
        WeatherManager.BlueLight = 1.07
    elseif season == "summer" then
        WeatherManager.Month = 6
        WeatherManager.Light = 0.93
        WeatherManager.RedLight = 1.09
        WeatherManager.GreenLight = 0.94
        WeatherManager.BlueLight = 0.97
    elseif season == "fall" or season == "defmode" then
        WeatherManager.Month = 9
        WeatherManager.Light = 0.89
        WeatherManager.RedLight = 1.05
        WeatherManager.GreenLight = 0.93
        WeatherManager.BlueLight = 1.04
    elseif season == "winter" then
        WeatherManager.StartingWinter()
        WeatherManager.Month = 12
        WeatherManager.Light = 0.88
        WeatherManager.RedLight = 1.03
        WeatherManager.GreenLight = 1.07
        WeatherManager.BlueLight = 1.08
    end
    WeatherManager.ColorChangeSpeed = 28
    WeatherManager.SetMonthConditions()
    WeatherManager.ColorChanger()
    if WeatherManager.Month > 7 then
        turnOffWeather()
    else
        turnOnWeather()
    end
end

--- Apply tree seasonal conditions
function WeatherManager.ApplySeasonalTrees()
    if WeatherManager.Month == 4 then WeatherManager.AprilTrees()
    elseif WeatherManager.Month == 5 then WeatherManager.MaiTrees()
    elseif WeatherManager.Month == 9 then WeatherManager.SeptemberTrees()
    elseif WeatherManager.Month == 10 then WeatherManager.OktoberTrees()
    elseif WeatherManager.Month == 11 then WeatherManager.NovemberTrees()
    end
end

function WeatherManager.AprilTrees()
    for i = 1, #AllTrees do
        local Trees = Neutral.GetActorsByType(AllTrees[i])
        for p, tree in pairs(Trees) do
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 210)), function()
                if not tree.IsDead and tree.IsInWorld and tree.HasProperty("GrantCondition") and tree.AcceptsCondition("spring2") then
                    tree.GrantCondition("spring2", 0)
                end
            end)
        end
    end
end

function WeatherManager.MaiTrees()
    for i = 1, #AllTrees do
        local Trees = Neutral.GetActorsByType(AllTrees[i])
        for p, tree in pairs(Trees) do
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 380)), function()
                if not tree.IsDead and tree.IsInWorld and tree.HasProperty("GrantCondition") and tree.AcceptsCondition("summer") then
                    tree.GrantCondition("summer", 0)
                end
            end)
        end
    end
end

function WeatherManager.SeptemberTrees()
    for i = 1, #AllTrees do
        local Trees = Neutral.GetActorsByType(AllTrees[i])
        for p, tree in pairs(Trees) do
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 290)), function()
                if not tree.IsDead and tree.IsInWorld and tree.HasProperty("GrantCondition") and tree.AcceptsCondition("fall") then
                    tree.GrantCondition("fall", 0)
                end
            end)
        end
    end
end

function WeatherManager.OktoberTrees()
    for i = 1, #AllTrees do
        local Trees = Neutral.GetActorsByType(AllTrees[i])
        for p, tree in pairs(Trees) do
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 320)), function()
                if not tree.IsDead and tree.IsInWorld and tree.HasProperty("GrantCondition") and tree.AcceptsCondition("fall2") then
                    tree.GrantCondition("fall2", 0)
                end
            end)
        end
    end
end

function WeatherManager.NovemberTrees()
    for i = 1, #AllTrees do
        local Trees = Neutral.GetActorsByType(AllTrees[i])
        for p, tree in pairs(Trees) do
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 30)), function()
                if not tree.IsDead and tree.IsInWorld then
                    Actor.Create(tree.Type .. "winter", true, { Location = tree.Location, Owner = Neutral })
                    tree.Destroy()
                end
            end)
        end
    end
end

function WeatherManager.StartingWinter()
    for i = 1, #AllTrees do
        local Trees = Neutral.GetActorsByType(AllTrees[i])
        for p, tree in pairs(Trees) do
            Actor.Create(tree.Type .. "winter", true, { Location = tree.Location, Owner = Neutral })
            tree.Destroy()
        end
    end
    for i = 1, #AllNeedleTrees do
        local Trees = Neutral.GetActorsByType(AllNeedleTrees[i])
        for p, tree in pairs(Trees) do
            Actor.Create(tree.Type .. "winter", true, { Location = tree.Location, Owner = Neutral })
            tree.Destroy()
        end
    end
    for i = 1, #AllBuildings do
        local Trees = Neutral.GetActorsByType(AllBuildings[i])
        for p, tree in pairs(Trees) do
            Actor.Create(tree.Type .. "winter", true, { Location = tree.Location, Owner = Neutral })
            tree.Destroy()
        end
    end
end

function WeatherManager.NeedleTrees()
    for i = 1, #AllNeedleTrees do
        local Trees = Neutral.GetActorsByType(AllNeedleTrees[i])
        for p, tree in pairs(Trees) do
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 30)), function()
                if not tree.IsDead and tree.IsInWorld then
                    Actor.Create(tree.Type .. "winter", true, { Location = tree.Location, Owner = Neutral })
                    tree.Destroy()
                end
            end)
        end
    end
    for i = 1, #AllBuildings do
        local Trees = Neutral.GetActorsByType(AllBuildings[i])
        for p, tree in pairs(Trees) do
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 30)), function()
                if not tree.IsDead and tree.IsInWorld then
                    Actor.Create(tree.Type .. "winter", true, { Location = tree.Location, Owner = Neutral })
                    tree.Destroy()
                end
            end)
        end
    end
end

--- Spring tree conversion from winter
function WeatherManager.ChangeSpringTrees()
    local AllWinterStufft = { "t01winter", "t02winter", "t03winter", "t05winter", "t06winter", "t07winter", "t08winter", "t10winter", "t11winter", "t12winter", "t13winter", "t14winter", "t15winter", "t16winter", "t17winter" }
    local AllWinterStufftc = { "tc01winter", "tc02winter", "tc03winter", "tc04winter", "tc05winter" }
    local AllWinterStuffv = { "v01winter", "v02winter", "v03winter", "v04winter", "v05winter", "v06winter", "v07winter", "v08winter", "v09winter", "v10winter", "v11winter", "v12winter", "v13winter", "v14winter", "v15winter", "v16winter", "v17winter", "v18winter" }

    local function replaceWinterTree(tree, newType)
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 25)), function()
            if not tree.IsDead and tree.IsInWorld then
                local newTree = Actor.Create(newType, true, { Location = tree.Location, Owner = Neutral })
                if newTree.HasProperty("GrantCondition") and newTree.AcceptsCondition("spring") then
                    newTree.GrantCondition("spring", 0)
                end
                tree.Destroy()
            end
        end)
    end

    for _, winterType in ipairs(AllWinterStufft) do
        local trees = Neutral.GetActorsByType(winterType)
        for _, tree in pairs(trees) do
            local baseName = winterType:gsub("winter", "")
            replaceWinterTree(tree, baseName)
        end
    end
    for _, winterType in ipairs(AllWinterStufftc) do
        local trees = Neutral.GetActorsByType(winterType)
        for _, tree in pairs(trees) do
            local baseName = winterType:gsub("winter", "")
            replaceWinterTree(tree, baseName)
        end
    end
    for _, winterType in ipairs(AllWinterStuffv) do
        local trees = Neutral.GetActorsByType(winterType)
        for _, tree in pairs(trees) do
            local baseName = winterType:gsub("winter", "")
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 25)), function()
                if not tree.IsDead and tree.IsInWorld then
                    Actor.Create(baseName, true, { Location = tree.Location, Owner = Neutral })
                    tree.Destroy()
                end
            end)
        end
    end
end

function WeatherManager.StartingSpringTrees()
    for i = 1, #AllTrees do
        local Trees = Neutral.GetActorsByType(AllTrees[i])
        for p, tree in pairs(Trees) do
            if not tree.IsDead and tree.IsInWorld and tree.HasProperty("GrantCondition") and tree.AcceptsCondition("spring") then
                tree.GrantCondition("spring", 0)
            end
        end
    end
end

--- Set month-specific lighting and timing parameters
function WeatherManager.SetMonthConditions()
    local m = WeatherManager.Month
    local monthParams = {
        { bs = 7, cs = 16, bl = 0.92, dl = 0.55, dd = 5000, nd = 6000, dr = 1, dg = 1, db = 1, mn = "Januar", tr = { 1, 2, 3 }, tc = HSLColor.Cyan },
        { bs = 8, cs = 18, bl = 0.94, dl = 0.58, dd = 5400, nd = 5500, dr = 1.15, dg = 0.91, db = 1.18, mn = "Februar", tr = { 1, 2, 3 }, tc = HSLColor.Blue },
        { bs = 9, cs = 20, bl = 0.96, dl = 0.60, dd = 5800, nd = 5000, dr = 0.97, dg = 1.10, db = 1.05, mn = "Maerz", tr = { 1, 2, 3 }, tc = HSLColor.LawnGreen },
        { bs = 10, cs = 22, bl = 0.98, dl = 0.62, dd = 6300, nd = 4900, dr = 0.97, dg = 1.10, db = 1.05, mn = "April", tr = { 1, 2, 3, 4, 5, 6, 11, 12, 13 }, tc = HSLColor.Green },
        { bs = 11, cs = 25, bl = 1.0, dl = 0.65, dd = 6800, nd = 4300, dr = 0.97, dg = 1.10, db = 1.05, mn = "Mai", tr = { 1, 2, 3, 4, 5, 6, 7, 8, 11, 12, 13 }, tc = HSLColor.LimeGreen },
        { bs = 12, cs = 28, bl = 1.03, dl = 0.68, dd = 7300, nd = 3700, dr = 1.15, dg = 1.15, db = 0.95, mn = "Juni", tr = { 1, 2, 3, 4, 5, 6, 7, 12, 13 }, tc = HSLColor.LightYellow },
        { bs = 12, cs = 26, bl = 1.03, dl = 0.68, dd = 7300, nd = 3700, dr = 1.17, dg = 1.17, db = 0.94, mn = "Juli", tr = { 1, 2, 3, 4, 5, 6, 7, 12, 13 }, tc = HSLColor.Gold },
        { bs = 11, cs = 24, bl = 1.0, dl = 0.65, dd = 6800, nd = 4300, dr = 1.13, dg = 1.1, db = 0.93, mn = "August", tr = { 1, 2, 3, 4, 5, 6, 7, 8, 11, 12, 13 }, tc = HSLColor.DarkRed },
        { bs = 10, cs = 22, bl = 0.98, dl = 0.62, dd = 6300, nd = 4900, dr = 1.08, dg = 1.03, db = 0.94, mn = "September", tr = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13 }, tc = HSLColor.DarkOrange },
        { bs = 9, cs = 20, bl = 0.96, dl = 0.60, dd = 5800, nd = 5000, dr = 1.13, dg = 1, db = 0.97, mn = "Oktober", tr = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 13 }, tc = HSLColor.DarkGray },
        { bs = 8, cs = 18, bl = 0.94, dl = 0.58, dd = 5400, nd = 5500, dr = 1.14, dg = 0.97, db = 1.04, mn = "November", tr = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 }, tc = HSLColor.DarkGray },
        { bs = 7, cs = 15, bl = 0.92, dl = 0.55, dd = 5000, nd = 6000, dr = 1.15, dg = 0.93, db = 1.12, mn = "Dezember", tr = { 1, 2, 3 }, tc = HSLColor.White },
    }

    local p = monthParams[m]
    WeatherManager.BrightnessChangeSpeed = p.bs
    WeatherManager.ColorChangeSpeed = p.cs
    WeatherManager.BrightestLight = p.bl
    WeatherManager.DarkestLight = p.dl
    WeatherManager.DayDuration = p.dd
    WeatherManager.NightDuration = p.nd
    WeatherManager.DesiredRed = p.dr
    WeatherManager.DesiredGreen = p.dg
    WeatherManager.DesiredBlue = p.db
    WeatherManager.MonthName = p.mn
    WeatherManager.ThunderRiskfactor = p.tr
    TimerColor = p.tc

    -- Handle spring tree transitions
    if m == 3 then
        if not WeatherManager.Firstyear then
            WeatherManager.Firstyear = true
            WeatherManager.StartingSpringTrees()
        else
            WeatherManager.ChangeSpringTrees()
        end
    end
    WeatherManager.ApplySeasonalTrees()

    -- Advance month
    Trigger.AfterDelay(5, function()
        WeatherManager.Month = WeatherManager.Month + 1
        if WeatherManager.Month == 13 then
            WeatherManager.Month = 1
            WeatherManager.Year = WeatherManager.Year + 1
        end
    end)
end

--- Gradually shift RGB lighting toward desired values
function WeatherManager.ColorChanger()
    local function lerp(current, desired, step)
        if current < desired then return current + step
        elseif current > desired then return current - step
        else return current
        end
    end
    WeatherManager.RedLight = lerp(WeatherManager.RedLight, WeatherManager.DesiredRed, 0.001)
    WeatherManager.GreenLight = lerp(WeatherManager.GreenLight, WeatherManager.DesiredGreen, 0.001)
    WeatherManager.BlueLight = lerp(WeatherManager.BlueLight, WeatherManager.DesiredBlue, 0.001)
    Lighting.Red = WeatherManager.RedLight
    Lighting.Green = WeatherManager.GreenLight
    Lighting.Blue = WeatherManager.BlueLight
    Trigger.AfterDelay(WeatherManager.ColorChangeSpeed, function()
        WeatherManager.ColorChanger()
    end)
end

--- Thunderstorm manager
function WeatherManager.ThunderManager()
    local risk = Utils.Random(WeatherManager.ThunderRiskfactor)
    if risk == 11 then
        WeatherManager.SmoothThunderstorm = true
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(45, 65)), function()
            WeatherManager.SmoothThunderstorm = false
        end)
    elseif risk == 12 then
        WeatherManager.SmoothThunderstorm = true
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(15, 30)), function()
            WeatherManager.SmoothThunderstorm = false
            WeatherManager.NormalThunderstorm = true
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(30, 60)), function()
                WeatherManager.NormalThunderstorm = false
                WeatherManager.SmoothThunderstorm = true
                Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(15, 30)), function()
                    WeatherManager.SmoothThunderstorm = false
                end)
            end)
        end)
    elseif risk == 13 then
        WeatherManager.SmoothThunderstorm = true
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(15, 30)), function()
            WeatherManager.SmoothThunderstorm = false
            WeatherManager.NormalThunderstorm = true
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(20, 30)), function()
                WeatherManager.NormalThunderstorm = false
                WeatherManager.HardThunderstorm = true
                Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(30, 60)), function()
                    WeatherManager.HardThunderstorm = false
                    WeatherManager.NormalThunderstorm = true
                    Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(15, 30)), function()
                        WeatherManager.NormalThunderstorm = false
                        WeatherManager.SmoothThunderstorm = true
                        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(15, 30)), function()
                            WeatherManager.SmoothThunderstorm = false
                        end)
                    end)
                end)
            end)
        end)
    end
end

return WeatherManager
