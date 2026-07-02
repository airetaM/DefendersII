-- ===========================================================================
-- Defenders II: Dinoland [BI-4.4]
-- Mission script entry point
-- ===========================================================================

-- Safe module loader for OpenRA sandbox
local function LoadModule(name)
    local ok, result = pcall(require, name)
    if not ok then
        -- Fallback: try loading relative to map directory
        ok, result = pcall(dofile, "src/" .. name:gsub("%.", "/") .. ".lua")
    end
    return result
end

-- Load all modules
local Utils = LoadModule("src.Utils")
local FlagManager = LoadModule("src.FlagManager")
local MusicManager = LoadModule("src.MusicManager")
local Difficulty = LoadModule("src.Difficulty")
local WaveManager = LoadModule("src.WaveManager")
local EnemyBaseBuilder = LoadModule("src.EnemyBaseBuilder")
local SpecialAttacks = LoadModule("src.SpecialAttacks")
local WeatherManager = LoadModule("src.WeatherManager")
local PlayerManager = LoadModule("src.PlayerManager")
local DinoActions = LoadModule("src.DinoActions")
local DinoMission = LoadModule("src.DinoMission")
local EnemySpawner = LoadModule("src.EnemySpawner")

-- ===========================================================================
-- Global state variables
-- ===========================================================================

TimerColor = HSLColor.Orange
GameIsOver = false
Goodwon = false
allPlayersDead = false
Dinos = false
SneakAttacks = false
SneakMessage = "disabled"
MSiloKilled = false
TripodSpawned = false
BioCount = 0

-- Player flags
M0True = false; M1True = false; M2True = false; M3True = false; M4True = false
M0Dead = false; M1Dead = false; M2Dead = false; M3Dead = false; M4Dead = false

AllEnemyBuildings = 0

-- ===========================================================================
-- Export utility functions to global scope
-- ===========================================================================
GroupPatrol = Utils.GroupPatrol
MovePatrol = Utils.MovePatrol
BindActorTriggers = Utils.BindActorTriggers
IdleHunt = Utils.IdleHunt
joinMyTables = Utils.JoinTables
GetandsetFlags = FlagManager.GetAndSetFlags
GetNearFlag = FlagManager.GetNearFlag

-- ===========================================================================
-- Global income variable defaults
-- ===========================================================================

-- Allied
AllieInfDelayTimemin = 2; AllieInfDelayTimemax = 3
AllieInfUnit = { "e1", "e1" }
AllieVehDelayTimemin = 7; AllieVehDelayTimemax = 10
AllieVehUnit = { "1tnk", "jeep" }
AllieTnkDelayTimemin = 12; AllieTnkDelayTimemax = 14
AllieTnkUnit = { "2tnk", "2tnk" }
AllieArtyDelayTimemin = 15; AllieArtyDelayTimemax = 20
AllieArtyUnit = { "arty", "arty" }
AllieHeliDelayTimemin = 12; AllieHeliDelayTimemax = 14
AllieHeliUnit = { "mh60", "mh60" }

-- Soviet
SovietInfDelayTimemin = 1; SovietInfDelayTimemax = 3
SovietInfUnit = { "dog", "dog" }
SovietVehDelayTimemin = 7; SovietVehDelayTimemax = 10
SovietVehUnit = { "apc", "ftrk" }
SovietTnkDelayTimemin = 12; SovietTnkDelayTimemax = 14
SovietTnkUnit = { "3tnk", "3tnk" }
SovietArtyDelayTimemin = 15; SovietArtyDelayTimemax = 20
SovietArtyUnit = { "v2rl", "v2rl" }
SovietHeliDelayTimemin = 12; SovietHeliDelayTimemax = 14
SovietHeliUnit = { "yak", "yak" }

-- GDI
GdiInfDelayTimemin = 2; GdiInfDelayTimemax = 3
GdiInfUnit = { "e1cnc", "e2cnc" }
GdiVehDelayTimemin = 7; GdiVehDelayTimemax = 10
GdiVehUnit = { "humv", "humv", "humv", "apccnc" }
GdiTnkDelayTimemin = 12; GdiTnkDelayTimemax = 14
GdiTnkUnit = { "mtnk", "mtnk" }
GdiArtyDelayTimemin = 15; GdiArtyDelayTimemax = 17
GdiArtyUnit = { "msam", "msam" }
GdiHeliDelayTimemin = 12; GdiHeliDelayTimemax = 14
GdiHeliUnit = { "orca", "orca" }

-- Nod
NodInfDelayTimemin = 2; NodInfDelayTimemax = 3
NodInfUnit = { "e1cnc", "e4cnc" }
NodVehDelayTimemin = 7; NodVehDelayTimemax = 10
NodVehUnit = { "bike", "bggy" }
NodTnkDelayTimemin = 12; NodTnkDelayTimemax = 14
NodTnkUnit = { "ltnk", "ltnk" }
NodArtyDelayTimemin = 15; NodArtyDelayTimemax = 17
NodArtyUnit = { "artycnc", "artycnc" }
NodHeliDelayTimemin = 12; NodHeliDelayTimemax = 14
NodHeliUnit = { "apache", "apache" }

-- Monsters
MonsterDelayTimemin = 5; MonsterDelayTimemax = 7
EnemyMonsterUnit = { "PVICE", "zombie" }
CustomHeliDelayTimemin = 20; CustomHeliDelayTimemax = 25
EnemyCustomHeliUnit = { "UFO.Beamer", "UFO.Beamer" }
CustomHeavyDelayTimemin = 25; CustomHeavyDelayTimemax = 27
EnemyCustomHeavyUnit = { "mechwarrior", "mechwarrior" }

-- Ants
AntDelayTimemin = 3; AntDelayTimemax = 5
EnemyAntUnit = { "ant", "scoutant" }

-- Dinos
DinoDelayTimemin = 5; DinoDelayTimemax = 9
EnemyDinoUnit = { "gallimussm", "gallimussm", "gallimussm", "gallimus", "gallimus" }
ParasaurusDelayTimemin = 14; ParasaurusDelayTimemax = 22
EnemyParasaurusUnit = { "parasaursm", "parasaursm", "parasaursm", "parasaur" }

-- ===========================================================================
-- Timed condition functions (must be global for trigger callbacks)
-- ===========================================================================

AllieunitsConditions = function()
    AllieInfDelayTimemin = 2; AllieInfDelayTimemax = 3
    AllieInfUnit = { "e1", "e1" }
    AllieInfantryIncome()
    Trigger.AfterDelay(DateTime.Seconds(15), function()
        AllieInfUnit = { "e1", "e1", "e1", "e3" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(1), function()
        AllieInfUnit = { "e1", "e1", "e1", "e3", "e3", "medi" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(2), function()
        AllieVehDelayTimemin = 7; AllieVehDelayTimemax = 10
        AllieVehUnit = { "1tnk", "jeep" }; AllieVehicleIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(4), function()
        AllieInfDelayTimemin = 1; AllieVehDelayTimemin = 6
    end)
    Trigger.AfterDelay(DateTime.Minutes(5), function()
        AllieVehDelayTimemin = 5; AllieVehUnit = { "1tnk", "1tnk", "jeep" }
        AllieTnkDelayTimemin = 12; AllieTnkDelayTimemax = 14
        AllieTnkUnit = { "2tnk", "2tnk" }; AllieTnkIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(6), function()
        AllieInfUnit = { "e1", "e1", "e1", "e3", "e3", "medi", "mech" }
        AllieHeliDelayTimemin = 12; AllieHeliDelayTimemax = 14
        AllieHeliUnit = { "mh60", "mh60" }
        AllieArtyDelayTimemin = 15; AllieArtyDelayTimemax = 20
        AllieArtyUnit = { "arty", "arty" }
        AllieArtyIncome(); AllieHeliIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(8), function()
        AllieHeliUnit = { "heli", "mh60", "mh60" }
        AllieTnkUnit = { "2tnk", "2tnk", "ctnk", "2tnk" }
        AllieTnkDelayTimemin = 10; AllieArtyDelayTimemin = 14
    end)
    Trigger.AfterDelay(DateTime.Minutes(9), function() AllieArtyDelayTimemin = 13 end)
    Trigger.AfterDelay(DateTime.Minutes(10), function()
        AllieHeliUnit = { "heli", "mh60" }
        AllieTnkUnit = { "2tnk", "2tnk", "ctnk", "2tnk", "2tnk", "2tnk" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(11), function()
        AllieVehUnit = { "1tnk", "1tnk", "1tnk", "jeep" }; AllieVehDelayTimemin = 4
    end)
    Trigger.AfterDelay(DateTime.Minutes(12), function()
        AllieTnkDelayTimemin = 7; AllieArtyDelayTimemin = 12
        AllieHeliUnit = { "heli", "heli", "heli", "mh60", "mh60" }
        AllieTnkUnit = { "2tnk", "2tnk", "ctnk", "ctnk", "2tnk", "2tnk" }
    end)
end

SovietunitsConditions = function()
    SovietInfDelayTimemin = 1; SovietInfDelayTimemax = 3
    SovietInfUnit = { "dog", "dog" }; SovietInfantryIncome()
    Trigger.AfterDelay(DateTime.Seconds(15), function()
        SovietInfDelayTimemin = 2; SovietInfUnit = { "e1", "dog", "dog", "dog" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(1), function()
        SovietInfUnit = { "e1", "e1", "e2", "e3", "dog", "dog" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(2), function()
        SovietVehDelayTimemin = 7; SovietVehDelayTimemax = 10
        SovietInfUnit = { "e1", "e1", "e1", "e1", "e2", "e3", "e4", "dog" }
        SovietVehUnit = { "apc", "ftrk" }; SovietVehicleIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(4), function()
        SovietInfDelayTimemin = 1; SovietVehDelayTimemin = 6
    end)
    Trigger.AfterDelay(DateTime.Minutes(5), function()
        SovietInfUnit = { "e1", "e1", "e1", "e2", "e3", "e4", "dog" }
        SovietVehDelayTimemin = 5
        SovietTnkDelayTimemin = 12; SovietTnkDelayTimemax = 14
        SovietTnkUnit = { "3tnk", "3tnk" }; SovietTnkIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(6), function()
        SovietVehUnit = { "apc", "ftrk", "ftrk" }
        SovietHeliDelayTimemin = 12; SovietHeliDelayTimemax = 14
        SovietHeliUnit = { "yak", "yak" }
        SovietArtyDelayTimemin = 15; SovietArtyDelayTimemax = 20
        SovietArtyUnit = { "v2rl", "v2rl" }
        SovietArtyIncome(); SovietHeliIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(8), function()
        SovietInfUnit = { "e1", "e1", "shok", "e2", "e3", "e4", "dog" }
        SovietTnkUnit = { "3tnk", "3tnk", "3tnk", "ttnk", "4tnk" }
        SovietTnkDelayTimemin = 10; SovietArtyDelayTimemin = 14
    end)
    Trigger.AfterDelay(DateTime.Minutes(9), function()
        SovietArtyDelayTimemin = 13; SovietHeliUnit = { "yak", "yak", "yak", "mig" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(10), function()
        SovietTnkUnit = { "3tnk", "3tnk", "ttnk", "4tnk" }
        SovietVehUnit = { "apc", "ftrk", "ftrk", "ftrk" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(11), function()
        SovietInfUnit = { "e1", "shok", "e2", "e3", "e4", "dog" }
        SovietHeliUnit = { "yak", "yak", "mig" }; SovietVehDelayTimemin = 4
    end)
    Trigger.AfterDelay(DateTime.Minutes(12), function()
        SovietTnkDelayTimemin = 7; SovietArtyDelayTimemin = 12
        SovietTnkUnit = { "3tnk", "ttnk", "4tnk" }
    end)
end

GdiunitsConditions = function()
    GdiInfDelayTimemin = 2; GdiInfDelayTimemax = 3
    GdiInfUnit = { "e1cnc", "e2cnc" }; GdiInfantryIncome()
    Trigger.AfterDelay(DateTime.Seconds(15), function()
        GdiInfUnit = { "e1cnc", "e1cnc", "e1cnc", "e2cnc", "e3cnc" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(1), function()
        GdiInfUnit = { "e1cnc", "e1cnc", "e2cnc", "e3cnc" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(2), function()
        GdiVehDelayTimemin = 7; GdiVehDelayTimemax = 10
        GdiVehUnit = { "humv", "humv", "humv", "apccnc" }; GdiVehicleIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(4), function()
        GdiInfDelayTimemin = 1; GdiInfUnit = { "e1cnc", "e2cnc", "e3cnc" }
        GdiVehUnit = { "humv", "humv", "apccnc" }; GdiVehDelayTimemin = 6
    end)
    Trigger.AfterDelay(DateTime.Minutes(5), function()
        GdiVehDelayTimemin = 5; GdiVehUnit = { "humv", "apccnc" }
        GdiTnkDelayTimemin = 12; GdiTnkDelayTimemax = 14
        GdiTnkUnit = { "mtnk", "mtnk" }; GdiTnkIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(6), function()
        GdiInfUnit = { "e1cnc", "e2cnc", "e3cnc", "e1cnc", "e2cnc", "e3cnc", "rmbo" }
        GdiVehUnit = { "humv", "apccnc", "apccnc" }
        GdiHeliDelayTimemin = 12; GdiHeliDelayTimemax = 14
        GdiHeliUnit = { "orca", "orca" }
        GdiArtyDelayTimemin = 15; GdiArtyDelayTimemax = 17
        GdiArtyUnit = { "msam", "msam" }
        GdiArtyIncome(); GdiHeliIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(8), function()
        GdiInfUnit = { "e1cnc", "e2cnc", "e3cnc", "e2cnc", "e3cnc", "rmbo" }
        GdiTnkUnit = { "mtnk", "mtnk", "mtnk", "htnk" }
        GdiTnkDelayTimemin = 10; GdiArtyDelayTimemin = 14
    end)
    Trigger.AfterDelay(DateTime.Minutes(9), function()
        GdiArtyDelayTimemin = 13
        GdiInfUnit = { "e1cnc", "e2cnc", "e3cnc", "e3cnc", "rmbo" }
        GdiTnkUnit = { "mtnk", "mtnk", "htnk" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(10), function()
        GdiInfUnit = { "e1cnc", "e2cnc", "e3cnc", "rmbo" }
        GdiTnkUnit = { "mtnk", "htnk" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(11), function()
        GdiVehUnit = { "humv", "apccnc", "apccnc", "apccnc" }
        GdiVehDelayTimemin = 4; GdiTnkUnit = { "mtnk", "htnk", "htnk" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(12), function()
        GdiTnkDelayTimemin = 7; GdiArtyDelayTimemin = 12
        GdiInfUnit = { "e1cnc", "e2cnc", "e3cnc", "rmbo", "rmbo" }
        GdiTnkUnit = { "mtnk", "htnk", "htnk", "htnk" }
    end)
end

NodunitsConditions = function()
    NodInfDelayTimemin = 2; NodInfDelayTimemax = 3
    NodInfUnit = { "e1cnc", "e4cnc" }; NodInfantryIncome()
    Trigger.AfterDelay(DateTime.Seconds(15), function()
        NodInfUnit = { "e1cnc", "e1cnc", "e1cnc", "e1cnc", "e3cnc", "e4cnc" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(1), function()
        NodInfUnit = { "e1cnc", "e1cnc", "e1cnc", "e3cnc", "e4cnc" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(2), function()
        NodVehDelayTimemin = 7; NodVehDelayTimemax = 10
        NodVehUnit = { "bike", "bggy" }; NodVehicleIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(4), function()
        NodInfDelayTimemin = 1; NodInfUnit = { "e1cnc", "e1cnc", "e3cnc", "e4cnc" }
        NodVehUnit = { "bike", "bggy", "ftnkcnc" }; NodVehDelayTimemin = 6
    end)
    Trigger.AfterDelay(DateTime.Minutes(5), function()
        NodVehDelayTimemin = 5; NodInfUnit = { "e1cnc", "e3cnc", "e4cnc" }
        NodTnkDelayTimemin = 12; NodTnkDelayTimemax = 14
        NodTnkUnit = { "ltnk", "ltnk" }; NodTnkIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(6), function()
        NodInfUnit = { "e1cnc", "e1cnc", "e3cnc", "e3cnc", "e4cnc", "e5cnc" }
        NodVehUnit = { "bike", "bggy", "ftnkcnc", "mlrs" }
        NodHeliDelayTimemin = 12; NodHeliDelayTimemax = 14
        NodHeliUnit = { "apache", "apache" }
        NodArtyDelayTimemin = 15; NodArtyDelayTimemax = 17
        NodArtyUnit = { "artycnc", "artycnc" }
        NodArtyIncome(); NodHeliIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(8), function()
        NodInfUnit = { "e1cnc", "e3cnc", "e3cnc", "e4cnc", "e5cnc" }
        NodTnkUnit = { "ltnk", "ltnk", "stnkcnc" }
        NodTnkDelayTimemin = 10; NodArtyDelayTimemin = 14
    end)
    Trigger.AfterDelay(DateTime.Minutes(9), function()
        NodArtyDelayTimemin = 13; NodInfUnit = { "e1cnc", "e3cnc", "e4cnc", "e5cnc" }
        NodTnkUnit = { "ltnk", "stnkcnc" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(10), function()
        NodInfUnit = { "e1cnc", "e3cnc", "e4cnc", "e4cnc", "e5cnc" }
        NodTnkUnit = { "ltnk", "stnkcnc", "stnkcnc" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(11), function()
        NodInfUnit = { "e1cnc", "e3cnc", "e4cnc", "e4cnc", "e5cnc", "e5cnc" }
        NodVehDelayTimemin = 4
    end)
    Trigger.AfterDelay(DateTime.Minutes(12), function()
        NodTnkDelayTimemin = 7
        NodTnkUnit = { "ltnk", "stnkcnc", "stnkcnc", "stnkcnc" }
        NodArtyDelayTimemin = 12
    end)
end

MonsterConditions = function()
    MonsterDelayTimemin = 5; MonsterDelayTimemax = 7
    EnemyMonsterUnit = { "PVICE", "zombie" }; EnemyMonsterIncome()
    Trigger.AfterDelay(DateTime.Minutes(1), function()
        MonsterDelayTimemin = 6; EnemyMonsterUnit = { "PVICE", "BSPI", "zombie" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(2), function()
        MonsterDelayTimemin = 7; EnemyMonsterUnit = { "PVICE", "IMP", "BSPI", "BSPI", "zombie" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(4), function()
        MonsterDelayTimemin = 8; EnemyMonsterUnit = { "PVICE", "IMP", "IMP", "BSPI", "BSPI", "REVE", "zombie" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(5), function()
        MonsterDelayTimemin = 9; EnemyMonsterUnit = { "PVICE", "IMP", "IMP", "BSPI", "BSPI", "REVE", "REVE", "zombie" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(6), function()
        MonsterDelayTimemin = 8; EnemyMonsterUnit = { "PVICE", "IMP", "IMP", "BSPI", "BSPI", "REVE", "REVE" }
        CustomHeliDelayTimemin = 20; CustomHeliDelayTimemax = 25
        EnemyCustomHeliUnit = { "UFO.Beamer", "UFO.Beamer" }; EnemyCustomHeliIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(8), function()
        MonsterDelayTimemin = 7
        EnemyMonsterUnit = { "PVICE", "IMP", "IMP", "IMP", "REVE", "REVE", "BSPI", "BSPI", "PINKY" }
        EnemyCustomHeliUnit = { "UFO.Beamer", "UFO.Beamer", "UFO.LASER" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(9), function()
        EnemyMonsterUnit = { "PVICE", "IMP", "IMP", "IMP", "REVE", "REVE", "BSPI", "BSPI", "PINKY", "MANC" }
        CustomHeliDelayTimemin = 18
    end)
    Trigger.AfterDelay(DateTime.Minutes(10), function()
        CustomHeliDelayTimemin = 15
        EnemyCustomHeliUnit = { "UFO.Beamer", "UFO.Beamer", "UFO.LASER", "UFO.LASER", "UFO" }
        CustomHeavyDelayTimemin = 25; CustomHeavyDelayTimemax = 27
        EnemyCustomHeavyUnit = { "mechwarrior", "mechwarrior" }; EnemyCustomHeavyIncome()
    end)
    Trigger.AfterDelay(DateTime.Minutes(11), function()
        EnemyMonsterUnit = { "IMP", "IMP", "IMP", "REVE", "REVE", "BSPI", "BSPI", "BSPI", "PINKY", "MANC" }
        CustomHeliDelayTimemin = 13
        EnemyCustomHeliUnit = { "UFO.Beamer", "UFO.Beamer", "UFO.LASER", "UFO.LASER", "UFO" }
        EnemyCustomHeavyUnit = { "mechwarrior", "exciter" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(12), function()
        CustomHeliDelayTimemin = 11
        EnemyCustomHeliUnit = { "UFO.Beamer", "UFO.LASER", "UFO" }
        EnemyCustomHeavyUnit = { "mechwarrior", "exciter" }; MonsterDelayTimemin = 6
    end)
end

AntConditions = function()
    AntDelayTimemin = 3; AntDelayTimemax = 5
    EnemyAntUnit = { "ant", "scoutant" }; EnemyAntIncome()
    Trigger.AfterDelay(DateTime.Minutes(1), function()
        EnemyAntUnit = { "ant", "scoutant", "warriorant" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(2), function()
        EnemyAntUnit = { "ant", "scoutant", "warriorant", "warriorant" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(4), function()
        AntDelayTimemin = 4; BurningConditioner()
        EnemyAntUnit = { "ant", "scoutant", "warriorant", "fireant" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(5), function() AntDelayTimemin = 3 end)
    Trigger.AfterDelay(DateTime.Minutes(6), function()
        AntDelayTimemin = 5
        EnemyAntUnit = { "ant", "scoutant", "warriorant", "fireant", "toxicant" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(8), function()
        EnemyAntUnit = { "ant", "scoutant", "warriorant", "fireant", "toxicant", "electricant" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(9), function()
        AntDelayTimemin = 4
        EnemyAntUnit = { "ant", "scoutant", "warriorant", "fireant", "toxicant", "electricant", "fireant", "toxicant", "electricant" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(10), function()
        AntDelayTimemin = 5
        EnemyAntUnit = { "ant", "scoutant", "warriorant", "fireant", "toxicant", "electricant", "fireant", "toxicant", "electricant", "lavaant" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(11), function()
        AntDelayTimemin = 4
        EnemyAntUnit = { "ant", "scoutant", "warriorant", "fireant", "toxicant", "electricant", "fireant", "toxicant", "electricant", "lavaant", "lavaant" }
    end)
    Trigger.AfterDelay(DateTime.Minutes(12), function()
        AntDelayTimemin = 3
        EnemyAntUnit = { "ant", "scoutant", "warriorant", "fireant", "toxicant", "electricant", "fireant", "toxicant", "electricant", "lavaant", "lavaant", "lavaant" }
    end)
end

DinoConditions = function()
    if Difficulty.Level == "easy" then
        DinoDelayTimemin = 5; DinoDelayTimemax = 9
        EnemyDinoUnit = { "gallimussm", "gallimussm", "gallimussm", "gallimus", "gallimus" }
        EnemyDinoIncome()
    elseif Difficulty.Level == "normal" then
        DinoDelayTimemin = 4; DinoDelayTimemax = 7
        EnemyDinoUnit = { "gallimussm", "gallimussm", "gallimus", "gallimus" }; EnemyDinoIncome()
    elseif Difficulty.Level == "hard" then
        DinoDelayTimemin = 3; DinoDelayTimemax = 6
        EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg" }; EnemyDinoIncome()
    end
    Trigger.AfterDelay(DateTime.Minutes(1), function()
        if Difficulty.Level == "easy" then
            EnemyDinoUnit = { "gallimussm", "gallimussm", "gallimus", "gallimus" }
        elseif Difficulty.Level == "normal" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimus", "gallimuslg" }
            EnemyParasaurusUnit = { "parasaursm", "parasaursm", "parasaursm", "parasaur" }
            ParasaurusDelayTimemin = 12; ParasaurusDelayTimemax = 20; EnemyParasaurusIncome()
        elseif Difficulty.Level == "hard" then
            EnemyDinoUnit = { "gallimus", "gallimus", "gallimuslg" }
            EnemyParasaurusUnit = { "parasaursm", "parasaursm", "parasaur", "parasaur" }
            ParasaurusDelayTimemin = 10; ParasaurusDelayTimemax = 18; EnemyParasaurusIncome()
        end
    end)
    Trigger.AfterDelay(DateTime.Minutes(2), function()
        if Difficulty.Level == "easy" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimus" }
            EnemyParasaurusUnit = { "parasaursm", "parasaursm", "parasaursm", "parasaur" }
            ParasaurusDelayTimemin = 14; ParasaurusDelayTimemax = 22; EnemyParasaurusIncome()
        elseif Difficulty.Level == "normal" then
            ParasaurusDelayTimemin = 11
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimus", "gallimuslg" }
            EnemyParasaurusUnit = { "parasaursm", "parasaursm", "parasaur" }
        elseif Difficulty.Level == "hard" then
            ParasaurusDelayTimemin = 9
            EnemyDinoUnit = { "gallimus", "gallimus", "gallimuslg", "gallimuslg" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur" }
        end
    end)
    Trigger.AfterDelay(DateTime.Minutes(4), function()
        if Difficulty.Level == "easy" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimus", "gallimuslg" }
            EnemyParasaurusUnit = { "parasaursm", "parasaursm", "parasaur" }; ParasaurusDelayTimemin = 13
        elseif Difficulty.Level == "normal" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur" }; ParasaurusDelayTimemin = 10
        elseif Difficulty.Level == "hard" then
            EnemyDinoUnit = { "gallimus", "gallimus", "gallimuslg", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur", "parasaurlg" }; ParasaurusDelayTimemin = 8
        end
    end)
    Trigger.AfterDelay(DateTime.Minutes(5), function()
        if Difficulty.Level == "easy" then
            DinoDelayTimemin = 4
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimus", "stegosaursm", "triceratopssm" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur" }; ParasaurusDelayTimemin = 12
        elseif Difficulty.Level == "normal" then
            DinoDelayTimemin = 3
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur", "parasaurlg" }; ParasaurusDelayTimemin = 9
        elseif Difficulty.Level == "hard" then
            DinoDelayTimemin = 2
            EnemyDinoUnit = { "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur", "parasaurlg", "parasaurlg" }; ParasaurusDelayTimemin = 7
        end
    end)
    Trigger.AfterDelay(DateTime.Minutes(6), function()
        if Difficulty.Level == "easy" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimus", "stegosaursm", "triceratopssm", "triceratops", "stegosaur" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur", "parasaurlg" }; ParasaurusDelayTimemin = 11
        elseif Difficulty.Level == "normal" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur", "parasaurlg", "parasaurlg" }; ParasaurusDelayTimemin = 8
        elseif Difficulty.Level == "hard" then
            EnemyDinoUnit = { "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur", "parasaurlg", "parasaurlg" }; ParasaurusDelayTimemin = 6
        end
    end)
    Trigger.AfterDelay(DateTime.Minutes(8), function()
        if Difficulty.Level == "easy" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimus", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur", "parasaurlg", "parasaurlg" }
        elseif Difficulty.Level == "normal" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "tyrexsm" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur", "parasaurlg", "parasaurlg" }
        elseif Difficulty.Level == "hard" then
            EnemyDinoUnit = { "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "tyrexsm", "tyrex" }
            EnemyParasaurusUnit = { "parasaur", "parasaur", "parasaurlg", "parasaurlg" }
        end
    end)
    Trigger.AfterDelay(DateTime.Minutes(9), function()
        if Difficulty.Level == "easy" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "tyrexsm" }
            EnemyParasaurusUnit = { "parasaursm", "parasaur", "parasaur", "parasaurlg", "parasaurlg" }; ParasaurusDelayTimemin = 10
        elseif Difficulty.Level == "normal" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "tyrexsm", "tyrex" }
            EnemyParasaurusUnit = { "parasaur", "parasaur", "parasaurlg", "parasaurlg" }; ParasaurusDelayTimemin = 7
        elseif Difficulty.Level == "hard" then
            EnemyDinoUnit = { "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "allosauruslg", "tyrexsm", "tyrex", "tyrexlg", "brachiosaurussm" }
            EnemyParasaurusUnit = { "parasaur", "parasaurlg", "parasaurlg" }; ParasaurusDelayTimemin = 5
        end
    end)
    Trigger.AfterDelay(DateTime.Minutes(10), function()
        if Difficulty.Level == "easy" then
            DinoDelayTimemin = 3
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "tyrexsm", "tyrex" }
            EnemyParasaurusUnit = { "parasaur", "parasaur", "parasaurlg", "parasaurlg" }; ParasaurusDelayTimemin = 9
        elseif Difficulty.Level == "normal" then
            DinoDelayTimemin = 2
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "tyrexsm", "tyrex", "tyrexlg", "brachiosaurussm" }
            EnemyParasaurusUnit = { "parasaur", "parasaurlg", "parasaurlg" }; ParasaurusDelayTimemin = 6
        elseif Difficulty.Level == "hard" then
            DinoDelayTimemin = 1
            EnemyDinoUnit = { "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "allosauruslg", "tyrexsm", "tyrex", "tyrexlg", "brachiosaurussm", "brachiosaurus" }
            EnemyParasaurusUnit = { "parasaur", "parasaurlg", "parasaurlg", "parasaurlg" }; ParasaurusDelayTimemin = 4
        end
    end)
    Trigger.AfterDelay(DateTime.Minutes(11), function()
        if Difficulty.Level == "easy" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "tyrexsm", "tyrex", "brachiosaurussm" }
            ParasaurusDelayTimemin = 8
        elseif Difficulty.Level == "normal" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "tyrexsm", "tyrex", "tyrexlg", "brachiosaurussm", "brachiosaurus" }
            ParasaurusDelayTimemin = 5
        elseif Difficulty.Level == "hard" then
            EnemyDinoUnit = { "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "allosauruslg", "tyrexsm", "tyrex", "tyrexlg", "brachiosaurussm", "brachiosaurus", "brachiosauruslg" }
            ParasaurusDelayTimemin = 3
        end
    end)
    Trigger.AfterDelay(DateTime.Minutes(12), function()
        if Difficulty.Level == "easy" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "tyrexsm", "tyrex", "brachiosaurussm", "brachiosaurus" }
            ParasaurusDelayTimemin = 7
        elseif Difficulty.Level == "normal" then
            EnemyDinoUnit = { "gallimussm", "gallimus", "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "allosauruslg", "tyrexsm", "tyrex", "tyrexlg", "brachiosaurussm", "brachiosaurus", "brachiosauruslg" }
            ParasaurusDelayTimemin = 4
        elseif Difficulty.Level == "hard" then
            EnemyDinoUnit = { "gallimuslg", "stegosaursm", "triceratopssm", "triceratops", "stegosaur", "allosaurussm", "allosaurus", "allosauruslg", "tyrexsm", "tyrex", "tyrexlg", "brachiosaurussm", "brachiosaurus", "brachiosauruslg" }
            ParasaurusDelayTimemin = 2
        end
    end)
end

SneakattackConditions = SpecialAttacks.SneakAttackConditions

-- ===========================================================================
-- Weather functions (global for trigger callbacks)
-- ===========================================================================
turnOn = function()
    Lighting.Ambient = WeatherManager.Light
    if WeatherManager.Light < 1 then
        WeatherManager.Light = WeatherManager.Light + 0.02
        Trigger.AfterDelay(1, function() turnOn() end)
    end
end

turnOff = function()
    Lighting.Ambient = WeatherManager.Light
    if WeatherManager.Light > 0.05 then
        WeatherManager.Light = WeatherManager.Light - 0.025
        Trigger.AfterDelay(1, function() turnOff() end)
    end
end

turnOnWeather = function()
    Lighting.Ambient = WeatherManager.Light
    if WeatherManager.Light < WeatherManager.BrightestLight and not GameIsOver then
        WeatherManager.Light = WeatherManager.Light + WeatherManager.RateOfIncrease
        Trigger.AfterDelay(WeatherManager.BrightnessChangeSpeed, function() turnOnWeather() end)
    else
        Trigger.AfterDelay(WeatherManager.DayDuration, function() turnOffWeather() end)
    end
end

turnOffWeather = function()
    if WeatherManager.Light < 0.734 and WeatherManager.Light > 0.733 then
        WeatherManager.DesiredRed = 0.93; WeatherManager.DesiredGreen = 1.07; WeatherManager.DesiredBlue = 1.13
    end
    if WeatherManager.Light < 0.691 and WeatherManager.Light > 0.690 then
        WeatherManager.ThunderManager()
    end
    if WeatherManager.Light > WeatherManager.DarkestLight and not GameIsOver then
        WeatherManager.Light = WeatherManager.Light - WeatherManager.RateOfIncrease
        Trigger.AfterDelay(WeatherManager.BrightnessChangeSpeed, function() turnOffWeather() end)
    else
        Trigger.AfterDelay(WeatherManager.NightDuration, function()
            if WeatherManager.Month == 12 then WeatherManager.NeedleTrees() end
            WeatherManager.SetMonthConditions()
            turnOnWeather()
        end)
    end
    Lighting.Ambient = WeatherManager.Light
end

-- ===========================================================================
-- Game initialization
-- ===========================================================================
function StartDefendersGame()
    Media.PlaySpeechNotification(allplayers, "StartGame")
    Difficulty.LoadConditions()
    PlayerManager.SetupConquestConditions()
    WaveManager.StartAllConditions()
    FlagManager.GetAndSetFlags()
    turnOn()
    PlayerManager.CheckSneakAttacks()
    DinoMission.RemoveDinoStuff()
    Trigger.AfterDelay(3, function()
        RemoveMateriasUnits()
        setMissingActors()
        DinoMission.RemoveDinoStuff()
    end)
    Trigger.AfterDelay(DateTime.Seconds(3), function() StartingMessages() end)
end

StartingMessages = function()
    Media.DisplayMessage("Defend your base against incoming forces and destroy the enemy's base to win the game!", "Materia", TimerColor)
    Trigger.AfterDelay(DateTime.Seconds(8), function()
        Media.DisplayMessage("You can capture oil derricks by stepping close to the flag next to them.", "Materia", TimerColor)
    end)
    Trigger.AfterDelay(DateTime.Seconds(16), function()
        Media.DisplayMessage("Reduced charging times for all superpowers.", "Materia", TimerColor)
    end)
    Trigger.AfterDelay(DateTime.Seconds(24), function()
        Media.DisplayMessage("These are the enemy force amounts.\nAllie units: " .. WaveManager.AllieUnitPercent .. "0%\nSoviet units: " .. WaveManager.SovietUnitPercent .. "0%\nMonsters: " .. WaveManager.MonsterUnitPercent .. "0%\nDinos: " .. WaveManager.DinoUnitPercent .. "0%", "Materia", TimerColor)
    end)
    Trigger.AfterDelay(DateTime.Seconds(29), function()
        Media.DisplayMessage("Difficulty is " .. Difficulty.Level .. "", "Materia", TimerColor)
    end)
    Trigger.AfterDelay(DateTime.Seconds(36), function()
        Media.DisplayMessage("Sneakattacks are " .. SneakMessage .. "", "Materia", TimerColor)
    end)
end

-- ===========================================================================
-- WorldLoaded - entry point called by OpenRA engine
-- ===========================================================================
function WorldLoaded()
    PlayerManager.SetupPlayers()
    Actor.Create("td03", true, { Location = CPos.New(0, 0), Owner = Materia })
    PlayerManager.CheckDinos()
    if Dinos then
        DinoMission.Initialize()
    else
        StartDefendersGame()
    end
    if WeatherManager.Season ~= "noweather" then
        WeatherManager.Initialize()
    end
end

-- ===========================================================================
-- Tick - called every game tick by OpenRA engine
-- ===========================================================================
dinoMissionTime = Difficulty.GetDinoMissionTime()
missionTime = false

Tick = function()
    if Dinos then
        if DinoMission.heliInWorld then
            Camera.Position = materiasTran.CenterPosition
        end
        if missionTime then
            if dinoMissionTime == DateTime.Minutes(1) then DinoActions.ParasaurusMove() end
            if dinoMissionTime > DateTime.Seconds(30) then
                TimerColor = HSLColor.White
            else
                TimerColor = HSLColor.Red
            end
            if dinoMissionTime == DateTime.Seconds(5) then
                Media.PlaySound("ChronoGateSpawnedSound.aud")
                Media.DisplayMessage("You will be chronoed back soon", "Materia", Materia.Color)
            end
            if allPlayersDead then
                UserInterface.SetMissionText(" ", TimerColor)
                missionTime = false
                Media.DisplayMessage("At least some eggs came back from your chrono travel.", "Materia", Materia.Color)
                DinoMission.EndMission()
            end
            if dinoMissionTime >= 0 then
                UserInterface.SetMissionText("Time until chrono back: " .. Utils.FormatTime(dinoMissionTime) .. " Minutes", TimerColor)
                dinoMissionTime = dinoMissionTime - 1
            else
                UserInterface.SetMissionText(" ", TimerColor)
                missionTime = false
                DinoMission.EndMission()
            end
        end
    else
        local function getPlayerText(idx)
            local multi = _G["Multi" .. idx]
            local mTrue = _G["M" .. idx .. "True"]
            local mDead = _G["M" .. idx .. "Dead"]
            local destroyed = EnemyBaseBuilder.DestroyedCounts[idx + 1]
            local building = EnemyBaseBuilder.BuildingCounts[idx + 1]
            if not mTrue and not mDead then return "\n" end
            if mDead then
                return multi.Name .. "   Dead!   " .. destroyed .. " / " .. building .. " Enemy buildings destroyed\n"
            end
            if destroyed < building then
                return multi.Name .. "   " .. destroyed .. " / " .. building .. " Enemy buildings destroyed\n"
            else
                return multi.Name .. "   won!\n"
            end
        end

        local uiText = ""
        for i = 0, 4 do uiText = uiText .. getPlayerText(i) end
        uiText = uiText:gsub("\n$", "")
        UserInterface.SetMissionText(uiText, TimerColor)

        local allDestroyed = 0
        for i = 0, 4 do allDestroyed = allDestroyed + EnemyBaseBuilder.DestroyedCounts[i + 1] end
        if allDestroyed == AllEnemyBuildings and not Goodwon then
            Goodwon = true
            PlayerManager.OnPlayersWin()
        end

        if DateTime.Minutes(1) >= 0 and Difficulty.Level ~= "easy" and BioCount == 0
            and WaveManager.MonsterUnits and not TripodSpawned then
            TripodSpawned = true
            MakeTripod()
        end
    end
end
