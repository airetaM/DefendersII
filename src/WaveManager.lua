-- Wave interruption manager -- pauses enemy spawning at intervals based on difficulty

local WaveManager = {}

-- Faction-enabled flags (set by lobby)
WaveManager.AllieUnits = true
WaveManager.SovietUnits = true
WaveManager.GdiUnits = false
WaveManager.NodUnits = false
WaveManager.MonsterUnits = true
WaveManager.AntUnits = false
WaveManager.DinoUnits = true

-- Peace time flags
WaveManager.AlliePeaceTime = false
WaveManager.SovietPeaceTime = false
WaveManager.GdiPeaceTime = false
WaveManager.NodPeaceTime = false
WaveManager.MonsterPeaceTime = false
WaveManager.AntPeaceTime = false
WaveManager.DinoPeaceTime = false

-- Wave intervals (set by lobby percentage)
WaveManager.AllieWaveInterval = 0
WaveManager.SovietWaveInterval = 0
WaveManager.GdiWaveInterval = 0
WaveManager.NodWaveInterval = 0
WaveManager.MonsterWaveInterval = 0
WaveManager.AntWaveInterval = 0
WaveManager.DinoWaveInterval = 0

-- Unit percentages (10 - interval)
WaveManager.AllieUnitPercent = 10
WaveManager.SovietUnitPercent = 10
WaveManager.GdiUnitPercent = 10
WaveManager.NodUnitPercent = 10
WaveManager.MonsterUnitPercent = 10
WaveManager.AntUnitPercent = 10
WaveManager.DinoUnitPercent = 10

--- Generic wave interrupter factory
local function CreateWaveInterrupter(peaceFlag, interval, factionName)
    return function()
        peaceFlag = true
        Trigger.AfterDelay(DateTime.Seconds(interval), function()
            peaceFlag = false
        end)
        Trigger.AfterDelay(DateTime.Seconds(10), function()
            CreateWaveInterrupter(peaceFlag, interval, factionName)()
        end)
    end
end

WaveManager.AllieWaveInterrupter = function()
    WaveManager.AlliePeaceTime = true
    if WaveManager.AllieWaveInterval == 0 then WaveManager.AlliePeaceTime = false end
    Trigger.AfterDelay(DateTime.Seconds(WaveManager.AllieWaveInterval), function()
        WaveManager.AlliePeaceTime = false
    end)
    Trigger.AfterDelay(DateTime.Seconds(10), function()
        WaveManager.AllieWaveInterrupter()
    end)
end

WaveManager.SovietWaveInterrupter = function()
    WaveManager.SovietPeaceTime = true
    if WaveManager.SovietWaveInterval == 0 then WaveManager.SovietPeaceTime = false end
    Trigger.AfterDelay(DateTime.Seconds(WaveManager.SovietWaveInterval), function()
        WaveManager.SovietPeaceTime = false
    end)
    Trigger.AfterDelay(DateTime.Seconds(10), function()
        WaveManager.SovietWaveInterrupter()
    end)
end

WaveManager.GdiWaveInterrupter = function()
    WaveManager.GdiPeaceTime = true
    if WaveManager.GdiWaveInterval == 0 then WaveManager.GdiPeaceTime = false end
    Trigger.AfterDelay(DateTime.Seconds(WaveManager.GdiWaveInterval), function()
        WaveManager.GdiPeaceTime = false
    end)
    Trigger.AfterDelay(DateTime.Seconds(10), function()
        WaveManager.GdiWaveInterrupter()
    end)
end

WaveManager.NodWaveInterrupter = function()
    WaveManager.NodPeaceTime = true
    if WaveManager.NodWaveInterval == 0 then WaveManager.NodPeaceTime = false end
    Trigger.AfterDelay(DateTime.Seconds(WaveManager.NodWaveInterval), function()
        WaveManager.NodPeaceTime = false
    end)
    Trigger.AfterDelay(DateTime.Seconds(10), function()
        WaveManager.NodWaveInterrupter()
    end)
end

WaveManager.MonsterWaveInterrupter = function()
    WaveManager.MonsterPeaceTime = true
    if WaveManager.MonsterWaveInterval == 0 then WaveManager.MonsterPeaceTime = false end
    Trigger.AfterDelay(DateTime.Seconds(WaveManager.MonsterWaveInterval), function()
        WaveManager.MonsterPeaceTime = false
    end)
    Trigger.AfterDelay(DateTime.Seconds(10), function()
        WaveManager.MonsterWaveInterrupter()
    end)
end

WaveManager.AntWaveInterrupter = function()
    WaveManager.AntPeaceTime = true
    if WaveManager.AntWaveInterval == 0 then WaveManager.AntPeaceTime = false end
    Trigger.AfterDelay(DateTime.Seconds(WaveManager.AntWaveInterval), function()
        WaveManager.AntPeaceTime = false
    end)
    Trigger.AfterDelay(DateTime.Seconds(10), function()
        WaveManager.AntWaveInterrupter()
    end)
end

WaveManager.DinoWaveInterrupter = function()
    WaveManager.DinoPeaceTime = true
    if WaveManager.DinoWaveInterval == 0 then WaveManager.DinoPeaceTime = false end
    Trigger.AfterDelay(DateTime.Seconds(WaveManager.DinoWaveInterval), function()
        WaveManager.DinoPeaceTime = false
    end)
    Trigger.AfterDelay(DateTime.Seconds(10), function()
        WaveManager.DinoWaveInterrupter()
    end)
end

--- Parse lobby amounts into intervals and percentages
function WaveManager.ParseAmounts()
    local function parseAmount(amountStr, factionName)
        local intervals = {
            ["100%"] = 0, ["90%"] = 1, ["80%"] = 2, ["70%"] = 3,
            ["60%"] = 4, ["50%"] = 5, ["40%"] = 6, ["30%"] = 7,
            ["20%"] = 8, ["10%"] = 9, ["0"] = 10
        }
        return intervals[amountStr] or 0
    end

    WaveManager.AllieWaveInterval = parseAmount(Difficulty.AllieAmount)
    WaveManager.AllieUnitPercent = 10 - WaveManager.AllieWaveInterval
    if WaveManager.AllieWaveInterval == 10 then WaveManager.AllieUnits = false end

    WaveManager.SovietWaveInterval = parseAmount(Difficulty.SovietAmount)
    WaveManager.SovietUnitPercent = 10 - WaveManager.SovietWaveInterval
    if WaveManager.SovietWaveInterval == 10 then WaveManager.SovietUnits = false end

    WaveManager.MonsterWaveInterval = parseAmount(Difficulty.MonsterAmount)
    WaveManager.MonsterUnitPercent = 10 - WaveManager.MonsterWaveInterval
    if WaveManager.MonsterWaveInterval == 10 then WaveManager.MonsterUnits = false end

    WaveManager.DinoWaveInterval = parseAmount(Difficulty.DinoAmount)
    WaveManager.DinoUnitPercent = 10 - WaveManager.DinoWaveInterval
    if WaveManager.DinoWaveInterval == 10 then WaveManager.DinoUnits = false end
end

--- Start all enabled faction conditions in sequence
function WaveManager.StartAllConditions()
    WaveManager.ParseAmounts()

    Trigger.AfterDelay(1, function()
        if WaveManager.AllieUnits then
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(5, 15)), function()
                AllieunitsConditions()
                Trigger.AfterDelay(DateTime.Seconds(3), function()
                    WaveManager.AllieWaveInterrupter()
                end)
            end)
        end
        if WaveManager.SovietUnits then
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(5, 15)), function()
                SovietunitsConditions()
                Trigger.AfterDelay(DateTime.Seconds(3), function()
                    WaveManager.SovietWaveInterrupter()
                end)
            end)
        end
        if WaveManager.GdiUnits then
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(5, 15)), function()
                GdiunitsConditions()
                Trigger.AfterDelay(DateTime.Seconds(3), function()
                    WaveManager.GdiWaveInterrupter()
                end)
            end)
        end
        if WaveManager.NodUnits then
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(5, 15)), function()
                NodunitsConditions()
                Trigger.AfterDelay(DateTime.Seconds(3), function()
                    WaveManager.NodWaveInterrupter()
                end)
            end)
        end
        if WaveManager.MonsterUnits then
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(5, 15)), function()
                MonsterConditions()
                Trigger.AfterDelay(DateTime.Seconds(3), function()
                    WaveManager.MonsterWaveInterrupter()
                end)
            end)
        end
        if WaveManager.AntUnits then
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(5, 15)), function()
                AntConditions()
                Trigger.AfterDelay(DateTime.Seconds(3), function()
                    WaveManager.AntWaveInterrupter()
                end)
            end)
        end
        if WaveManager.DinoUnits then
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(5, 15)), function()
                DinoConditions()
                Trigger.AfterDelay(DateTime.Seconds(3), function()
                    WaveManager.DinoWaveInterrupter()
                end)
            end)
        end
        if SneakAttacks then
            SneakattackConditions()
        end
    end)
end

return WaveManager
