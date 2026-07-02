-- Enemy base builder module
-- Handles construction of all 5 enemy base lanes (M0 through M4)

local EnemyBaseBuilder = {}

-- Base position tables
local basePositions = {
    {
        fact = CPos.New(144, 3), weap = CPos.New(139, 4), apwr = CPos.New(144, 10),
        fix = CPos.New(139, 9), dome = CPos.New(135, 4), hpad = CPos.New(131, 4),
        barr = CPos.New(129, 9), afld = CPos.New(133, 9), tent = CPos.New(127, 4),
        kenn = CPos.New(126, 10), weapcnc = CPos.New(120, 4), pyle = CPos.New(116, 4),
        afldcnc = CPos.New(120, 9), hand = CPos.New(116, 9), hpadnod = CPos.New(112, 4),
        bio = CPos.New(123, 9), monsteregg = CPos.New(107, 9),
        anthill = CPos.New(107, 4), queen = CPos.New(100, 4),
    },
    {
        fact = CPos.New(144, 32), weap = CPos.New(139, 33), apwr = CPos.New(144, 40),
        fix = CPos.New(139, 38), dome = CPos.New(135, 33), hpad = CPos.New(131, 33),
        barr = CPos.New(129, 38), afld = CPos.New(133, 38), tent = CPos.New(127, 33),
        kenn = CPos.New(126, 40), weapcnc = CPos.New(120, 33), pyle = CPos.New(116, 33),
        afldcnc = CPos.New(120, 38), hand = CPos.New(116, 38), hpadnod = CPos.New(112, 33),
        bio = CPos.New(123, 38), monsteregg = CPos.New(107, 38),
        anthill = CPos.New(107, 33), queen = CPos.New(101, 33),
    },
    {
        fact = CPos.New(144, 46), weap = CPos.New(139, 47), apwr = CPos.New(144, 53),
        fix = CPos.New(139, 52), dome = CPos.New(135, 47), hpad = CPos.New(131, 47),
        barr = CPos.New(129, 52), afld = CPos.New(133, 52), tent = CPos.New(127, 47),
        kenn = CPos.New(126, 53), weapcnc = CPos.New(120, 47), pyle = CPos.New(116, 47),
        afldcnc = CPos.New(120, 52), hand = CPos.New(116, 52), hpadnod = CPos.New(112, 47),
        bio = CPos.New(123, 52), monsteregg = CPos.New(107, 52),
        anthill = CPos.New(107, 47), queen = CPos.New(100, 47),
    },
    {
        fact = CPos.New(144, 60), weap = CPos.New(139, 61), apwr = CPos.New(144, 67),
        fix = CPos.New(139, 66), dome = CPos.New(135, 61), hpad = CPos.New(131, 61),
        barr = CPos.New(129, 66), afld = CPos.New(133, 66), tent = CPos.New(127, 61),
        kenn = CPos.New(126, 67), weapcnc = CPos.New(120, 61), pyle = CPos.New(116, 61),
        afldcnc = CPos.New(120, 66), hand = CPos.New(116, 66), hpadnod = CPos.New(112, 61),
        bio = CPos.New(123, 66), monsteregg = CPos.New(107, 66),
        anthill = CPos.New(107, 61), queen = CPos.New(100, 61),
    },
    {
        fact = CPos.New(144, 89), weap = CPos.New(139, 90), apwr = CPos.New(144, 96),
        fix = CPos.New(139, 95), dome = CPos.New(135, 90), hpad = CPos.New(131, 90),
        barr = CPos.New(129, 95), afld = CPos.New(133, 95), tent = CPos.New(127, 90),
        kenn = CPos.New(126, 96), weapcnc = CPos.New(120, 90), pyle = CPos.New(116, 90),
        afldcnc = CPos.New(120, 95), hand = CPos.New(116, 95), hpadnod = CPos.New(112, 90),
        bio = CPos.New(123, 95), monsteregg = CPos.New(107, 95),
        anthill = CPos.New(107, 90), queen = CPos.New(100, 90),
    },
}

-- Faction toggles
local AlliesTrue = true
local SovietsTrue = true
local GDITrue = false
local NODTrue = false
local MonstersTrue = true
local DinosTrue = false
local AntsTrue = false

-- Building counters (global, indexed by base number 0-4)
EnemyBaseBuilder.BuildingCounts = { 0, 0, 0, 0, 0 }
EnemyBaseBuilder.DestroyedCounts = { 0, 0, 0, 0, 0 }

--- Creates a building with repair trigger
local function CreateBuilding(btype, pos, baseIdx, killedVarName)
    local building = Actor.Create(btype, true, {
        Location = pos + CVec.New(Utils.RandomInteger(0, 1), Utils.RandomInteger(0, 1)),
        Owner = Enemys
    })
    Trigger.OnDamaged(building, function(b)
        if b.Owner == Enemys and b.Health < b.MaxHealth * 3 / 4 and Difficulty.Level ~= "easy" then
            b.StartBuildingRepairs()
        end
    end)
    Trigger.OnKilledOrCaptured(building, function()
        EnemyBaseBuilder.DestroyedCounts[baseIdx + 1] = EnemyBaseBuilder.DestroyedCounts[baseIdx + 1] + 1
        if killedVarName then
            _G[killedVarName] = true
        end
    end)
    EnemyBaseBuilder.BuildingCounts[baseIdx + 1] = EnemyBaseBuilder.BuildingCounts[baseIdx + 1] + 1
    return building
end

--- Creates a building without repair (bio lab, etc.)
local function CreateSimpleBuilding(btype, pos, baseIdx, onKilled)
    local building = Actor.Create(btype, true, {
        Location = pos + CVec.New(Utils.RandomInteger(0, 1), Utils.RandomInteger(0, 1)),
        Owner = Enemys
    })
    Trigger.OnKilledOrCaptured(building, function()
        EnemyBaseBuilder.DestroyedCounts[baseIdx + 1] = EnemyBaseBuilder.DestroyedCounts[baseIdx + 1] + 1
        if onKilled then onKilled() end
    end)
    EnemyBaseBuilder.BuildingCounts[baseIdx + 1] = EnemyBaseBuilder.BuildingCounts[baseIdx + 1] + 1
    return building
end

--- Build a single enemy base at the given index (0-4)
function EnemyBaseBuilder.BuildBase(baseIdx)
    local bp = basePositions[baseIdx + 1]
    if not bp then return end

    -- Core buildings (always)
    CreateBuilding("fact", bp.fact, baseIdx, "factKilled" .. baseIdx)
    CreateBuilding("weap", bp.weap, baseIdx, "weapKilled" .. baseIdx)

    -- Power/fix/dome (not on easy)
    if Difficulty.Level ~= "easy" then
        CreateBuilding("much.apwr", bp.apwr, baseIdx, "apwrKilled" .. baseIdx)
        CreateBuilding("fix", bp.fix, baseIdx, "fixKilled" .. baseIdx)
        CreateBuilding("dome", bp.dome, baseIdx, "domeKilled" .. baseIdx)
    end

    -- Allies
    if AlliesTrue then
        CreateBuilding("hpad", bp.hpad, baseIdx, "hpadKilled" .. baseIdx)
        CreateBuilding("barr", bp.barr, baseIdx, "barrKilled" .. baseIdx)
    end

    -- Soviets
    if SovietsTrue then
        CreateBuilding("afld", bp.afld, baseIdx, "afldKilled" .. baseIdx)
        CreateBuilding("tent", bp.tent, baseIdx, "tentKilled" .. baseIdx)
        CreateBuilding("kenn", bp.kenn, baseIdx, "kennKilled" .. baseIdx)
    end

    -- GDI
    if GDITrue then
        CreateBuilding("weapcnc", bp.weapcnc, baseIdx, "weapcncKilled" .. baseIdx)
        CreateBuilding("pyle", bp.pyle, baseIdx, "pyleKilled" .. baseIdx)
    end

    -- Nod
    if NODTrue then
        CreateBuilding("afldcnc", bp.afldcnc, baseIdx, "afldcncKilled" .. baseIdx)
        CreateBuilding("hand", bp.hand, baseIdx, "handKilled" .. baseIdx)
    end

    -- Shared GDI/Nod
    if GDITrue or NODTrue then
        CreateBuilding("hpadnod", bp.hpadnod, baseIdx, "hpadnodKilled" .. baseIdx)
    end

    -- Monsters
    if MonstersTrue then
        CreateSimpleBuilding("bio", bp.bio, baseIdx, function()
            BioCount = BioCount - 1
            _G["bioKilled" .. baseIdx] = true
        end)
        BioCount = BioCount + 1
    end

    -- Dinos
    if DinosTrue then
        Actor.Create("monsteregg", true, {
            Location = bp.monsteregg + CVec.New(Utils.RandomInteger(0, 1), Utils.RandomInteger(0, 1)),
            Owner = Enemys
        })
    end

    -- Ants
    if AntsTrue then
        CreateBuilding("anthill", bp.anthill, baseIdx, "anthillKilled" .. baseIdx)
        Actor.Create("queen", true, {
            Location = bp.queen + CVec.New(Utils.RandomInteger(0, 1), Utils.RandomInteger(0, 1)),
            Owner = Enemys
        })
    end
end

--- Build all enabled bases
function EnemyBaseBuilder.BuildAllBases()
    if M0True then EnemyBaseBuilder.BuildBase(0) end
    if M1True then EnemyBaseBuilder.BuildBase(1) end
    if M2True then EnemyBaseBuilder.BuildBase(2) end
    if M3True then EnemyBaseBuilder.BuildBase(3) end
    if M4True then EnemyBaseBuilder.BuildBase(4) end
end

--- Recursive defense structure builder
local defenseActors1 = { "tsla", "pbox", "ftur", "hbox", "gun" }
local defenseActors2 = { "sam", "agun" }

function EnemyBaseBuilder.BuildDefenses(count, maxCount)
    if count >= maxCount then return end
    local actorType = Utils.Random(defenseActors1)
    local newActor = Actor.Create(actorType, true, {
        Location = CPos.New(118, 2) + CVec.New(0, count),
        Owner = Enemys
    })
    Trigger.OnDamaged(newActor, function(building)
        if building.Owner == Enemys and building.Health < building.MaxHealth * 3 / 4 and Difficulty.Level ~= "easy" then
            building.StartBuildingRepairs()
        end
    end)
    EnemyBaseBuilder.BuildDefenses(count + 2, maxCount)
end

function EnemyBaseBuilder.BuildAA(count, maxCount)
    if count >= maxCount then return end
    local actorType = Utils.Random(defenseActors2)
    local newActor = Actor.Create(actorType, true, {
        Location = CPos.New(120, 2) + CVec.New(0, count),
        Owner = Enemys
    })
    Trigger.OnDamaged(newActor, function(building)
        if building.Owner == Enemys and building.Health < building.MaxHealth * 3 / 4 and Difficulty.Level ~= "easy" then
            building.StartBuildingRepairs()
        end
    end)
    EnemyBaseBuilder.BuildAA(count + 5, maxCount)
end

return EnemyBaseBuilder
