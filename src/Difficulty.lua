-- Difficulty configuration and lobby option parsing

local Difficulty = {}

-- Lobby options
Difficulty.Level = Map.LobbyOption("difficulty")
Difficulty.AllieAmount = Map.LobbyOption("allieamount")
Difficulty.SovietAmount = Map.LobbyOption("sovietamount")
Difficulty.MonsterAmount = Map.LobbyOption("monsteramount")
Difficulty.DinoAmount = Map.LobbyOption("dinoamount")
Difficulty.DinoTime = Map.LobbyOption("dinotime")

--- Parse dino mission time from lobby string to DateTime
function Difficulty.GetDinoMissionTime()
    local t = Difficulty.DinoTime
    if t == "5" then return DateTime.Minutes(5)
    elseif t == "6" then return DateTime.Minutes(6)
    elseif t == "7" then return DateTime.Minutes(7)
    elseif t == "8" then return DateTime.Minutes(8)
    elseif t == "9" then return DateTime.Minutes(9)
    elseif t == "10" then return DateTime.Minutes(10)
    elseif t == "11" then return DateTime.Minutes(11)
    elseif t == "12" then return DateTime.Minutes(12)
    else return DateTime.Minutes(8)
    end
end

--- Calculate wave interval from percentage string
function Difficulty.CalcWaveInterval(amountStr)
    local intervals = {
        ["100%"] = 0, ["90%"] = 1, ["80%"] = 2, ["70%"] = 3,
        ["60%"] = 4, ["50%"] = 5, ["40%"] = 6, ["30%"] = 7,
        ["20%"] = 8, ["10%"] = 9, ["0"] = 10
    }
    return intervals[amountStr] or 0
end

--- Get unit percent (10 - interval)
function Difficulty.GetUnitPercent(amountStr)
    return 10 - Difficulty.CalcWaveInterval(amountStr)
end

--- Load difficulty-dependent delay modifiers and special unit compositions
function Difficulty.LoadConditions()
    if Difficulty.Level == "easy" then
        Difficulty.TimerColor = HSLColor.LawnGreen
        Difficulty.AllieInfDelay = 4
        Difficulty.SovietInfDelay = 4
        Difficulty.GdiInfDelay = 3
        Difficulty.NodInfDelay = 3
        Difficulty.AllieVehDelay = 6
        Difficulty.SovietVehDelay = 6
        Difficulty.GdiVehDelay = 5
        Difficulty.NodVehDelay = 5
        Difficulty.AllieTnkDelay = 8
        Difficulty.SovietTnkDelay = 8
        Difficulty.GdiTnkDelay = 8
        Difficulty.NodTnkDelay = 8
        Difficulty.AllieArtyDelay = 10
        Difficulty.SovietArtyDelay = 10
        Difficulty.GdiArtyDelay = 10
        Difficulty.NodArtyDelay = 10
        Difficulty.AllieHeliDelay = 9
        Difficulty.SovietHeliDelay = 9
        Difficulty.GdiHeliDelay = 9
        Difficulty.NodHeliDelay = 9
        Difficulty.MonsterDelay = 7
        Difficulty.AntDelay = 6
        Difficulty.DinoDelay = 8
        Difficulty.ParasaurusDelay = 8
        Difficulty.CustomHeliDelay = 9
        Difficulty.CustomHeavyDelay = 9
        Difficulty.IcDuration = 1
        Difficulty.HeliReinforcements = { "e1", "e3", "e2", "e1" }
        Difficulty.ApcReinforcements = { "e3", "e2", "e1" }
        Difficulty.Tanya = { "e1", "e1", "e3", "medi" }
        Media.PlayMusic("track1")
        Trigger.AfterDelay(DateTime.Minutes(5), function()
            Media.StopMusic()
            Media.PlayMusic("track2")
            Trigger.AfterDelay(DateTime.Minutes(5), function()
                Media.StopMusic()
                Media.PlayMusic("track3")
            end)
        end)
    elseif Difficulty.Level == "normal" then
        Difficulty.TimerColor = HSLColor.Orange
        Difficulty.AllieInfDelay = 2
        Difficulty.SovietInfDelay = 2
        Difficulty.GdiInfDelay = 1
        Difficulty.NodInfDelay = 1
        Difficulty.AllieVehDelay = 3
        Difficulty.SovietVehDelay = 3
        Difficulty.GdiVehDelay = 2
        Difficulty.NodVehDelay = 2
        Difficulty.AllieTnkDelay = 4
        Difficulty.SovietTnkDelay = 4
        Difficulty.GdiTnkDelay = 4
        Difficulty.NodTnkDelay = 4
        Difficulty.AllieArtyDelay = 5
        Difficulty.SovietArtyDelay = 5
        Difficulty.GdiArtyDelay = 5
        Difficulty.NodArtyDelay = 5
        Difficulty.AllieHeliDelay = 4
        Difficulty.SovietHeliDelay = 4
        Difficulty.GdiHeliDelay = 4
        Difficulty.NodHeliDelay = 4
        Difficulty.MonsterDelay = 3
        Difficulty.AntDelay = 3
        Difficulty.DinoDelay = 4
        Difficulty.ParasaurusDelay = 4
        Difficulty.CustomHeliDelay = 3
        Difficulty.CustomHeavyDelay = 3
        Difficulty.IcDuration = 20
        Difficulty.HeliReinforcements = { "e1", "e3", "e2", "e1", "e1", "e4" }
        Difficulty.ApcReinforcements = { "e3", "e2", "e1", "e1" }
        Difficulty.Tanya = { "e7" }
        Media.PlayMusic("track2")
        Trigger.AfterDelay(DateTime.Minutes(5), function()
            Media.StopMusic()
            Media.PlayMusic("track3")
            Trigger.AfterDelay(DateTime.Minutes(5), function()
                Media.StopMusic()
                Media.PlayMusic("track1")
            end)
        end)
    elseif Difficulty.Level == "hard" then
        Difficulty.TimerColor = HSLColor.Red
        Difficulty.AllieInfDelay = 0
        Difficulty.SovietInfDelay = 0
        Difficulty.GdiInfDelay = 0
        Difficulty.NodInfDelay = 0
        Difficulty.AllieVehDelay = 0
        Difficulty.SovietVehDelay = 0
        Difficulty.GdiVehDelay = 0
        Difficulty.NodVehDelay = 0
        Difficulty.AllieTnkDelay = 0
        Difficulty.SovietTnkDelay = 0
        Difficulty.GdiTnkDelay = 0
        Difficulty.NodTnkDelay = 0
        Difficulty.AllieArtyDelay = 1
        Difficulty.SovietArtyDelay = 1
        Difficulty.GdiArtyDelay = 0
        Difficulty.NodArtyDelay = 0
        Difficulty.AllieHeliDelay = 1
        Difficulty.SovietHeliDelay = 1
        Difficulty.GdiHeliDelay = 0
        Difficulty.NodHeliDelay = 0
        Difficulty.MonsterDelay = 0
        Difficulty.AntDelay = 0
        Difficulty.DinoDelay = 0
        Difficulty.ParasaurusDelay = 0
        Difficulty.CustomHeliDelay = 0
        Difficulty.CustomHeavyDelay = 0
        Difficulty.IcDuration = 25
        Difficulty.HeliReinforcements = { "e1", "e3", "e2", "e1", "e1", "e1", "e4" }
        Difficulty.ApcReinforcements = { "e3", "e2", "e1", "e1", "e4" }
        Difficulty.Tanya = { "e7", "medi", "medi", "medi" }
        Media.PlayMusic("track3")
        Trigger.AfterDelay(DateTime.Minutes(5), function()
            Media.StopMusic()
            Media.PlayMusic("track2")
            Trigger.AfterDelay(DateTime.Minutes(5), function()
                Media.StopMusic()
                Media.PlayMusic("track1")
            end)
        end)
    end

    -- Nuke silo for non-easy difficulties
    if Difficulty.Level ~= "easy" then
        local NukePositions = { CPos.New(135, 15), CPos.New(135, 70) }
        local RandomNukePosition = Utils.Random(NukePositions)
        MSilo = Actor.Create("mslo", true, {
            Location = RandomNukePosition + CVec.New(Utils.RandomInteger(0, 10), Utils.RandomInteger(0, 10)),
            Owner = Enemys
        })
        Trigger.OnDamaged(MSilo, function(building)
            if building.Owner == Enemys and building.Health < building.MaxHealth * 3 / 4 and Difficulty.Level ~= "easy" then
                building.StartBuildingRepairs()
            end
        end)
        Trigger.OnKilledOrCaptured(MSilo, function() MSiloKilled = true end)
    end
end

return Difficulty
