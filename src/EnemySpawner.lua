-- Enemy unit spawner: handles all faction income functions
-- Each faction has infantry, vehicle, tank, artillery, and helicopter income

local EnemySpawner = {}

-- ===========================================================================
-- Shared attack path generation (used by all infantry income functions)
-- ===========================================================================
local function GenerateAttackPaths()
    local paths = {}
    for i = 0, 4 do
        local baseY = { 1, 30, 44, 58, 87 }
        paths[i] = {
            CPos.New(8, 22) + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3)),
            CPos.New(8, 50) + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3)),
            CPos.New(8, 91) + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3)),
        }
    end
    return paths
end

-- ===========================================================================
-- Generic infantry income factory
-- ===========================================================================
local function CreateInfantryIncome(faction, peaceFlag, delayMin, delayMax, unitList, killedFlags)
    local function income()
        if not _G[peaceFlag] then
            local paths = GenerateAttackPaths()
            local randomPos = Utils.RandomInteger(0, 13)
            local randomUnit = Utils.Random(unitList)

            -- Set max delay based on unit type
            local uDelayMax = delayMax
            -- Unit-specific delay adjustments are handled by the caller

            local tentPositions = {
                { y = 1, killed = killedFlags[0] },
                { y = 30, killed = killedFlags[1] },
                { y = 44, killed = killedFlags[2] },
                { y = 58, killed = killedFlags[3] },
                { y = 87, killed = killedFlags[4] },
            }

            for idx, pos in ipairs(tentPositions) do
                if not pos.killed then
                    local unit = Actor.Create(randomUnit, true, {
                        Location = CPos.New(150, pos.y) + CVec.New(0, randomPos),
                        Owner = Enemys
                    })
                    Utils.GroupPatrol({ unit }, paths[idx - 1], DateTime.Seconds(1))
                end
            end
        end

        Trigger.AfterDelay(1, function()
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(delayMin, delayMax)), function()
                income()
            end)
        end)
    end
    return income
end

-- ===========================================================================
-- Generic vehicle/unit income factory
-- ===========================================================================
local function CreateGenericIncome(peaceFlag, unitList, delayMin, delayMax, killedFlags, useMovePatrol)
    local function income()
        if not _G[peaceFlag] then
            local paths = GenerateAttackPaths()
            local randomPos = Utils.RandomInteger(0, 13)
            local randomUnit = Utils.Random(unitList)
            local tentPositions = {
                { y = 1, killed = killedFlags[0] },
                { y = 30, killed = killedFlags[1] },
                { y = 44, killed = killedFlags[2] },
                { y = 58, killed = killedFlags[3] },
                { y = 87, killed = killedFlags[4] },
            }

            for idx, pos in ipairs(tentPositions) do
                if not pos.killed then
                    local unit = Actor.Create(randomUnit, true, {
                        Location = CPos.New(150, pos.y) + CVec.New(0, randomPos),
                        Owner = Enemys
                    })
                    if useMovePatrol then
                        Utils.MovePatrol({ unit }, paths[idx - 1], DateTime.Seconds(1))
                    else
                        Utils.GroupPatrol({ unit }, paths[idx - 1], DateTime.Seconds(1))
                    end
                end
            end
        end

        Trigger.AfterDelay(1, function()
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(delayMin, delayMax)), function()
                income()
            end)
        end)
    end
    return income
end

-- ===========================================================================
-- ALLIE FACTION
-- ===========================================================================

-- Infantry
AllieInfantryIncome = function()
    if not WaveManager.AlliePeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(AllieInfUnit)
        -- Adjust delay based on unit type
        if randomUnit == "e1" then AllieInfDelayTimemax = 5
        elseif randomUnit == "e3" then AllieInfDelayTimemax = 6
        elseif randomUnit == "medi" then AllieInfDelayTimemax = 4
        elseif randomUnit == "mech" then AllieInfDelayTimemax = 6 end
        local killedFlags = { tentKilled0, tentKilled1, tentKilled2, tentKilled3, tentKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.GroupPatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(AllieInfDelayTimemin + Difficulty.AllieInfDelay, AllieInfDelayTimemax + Difficulty.AllieInfDelay)), function()
            AllieInfantryIncome()
        end)
    end)
end

-- Vehicle
AllieVehicleIncome = function()
    if not WaveManager.AlliePeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(AllieVehUnit)
        local killedFlags = { tentKilled0, tentKilled1, tentKilled2, tentKilled3, tentKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(AllieVehDelayTimemin + Difficulty.AllieVehDelay, AllieVehDelayTimemax + Difficulty.AllieVehDelay)), function()
            AllieVehicleIncome()
        end)
    end)
end

-- Tank income
AllieTnkIncome = function()
    if not WaveManager.AlliePeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(AllieTnkUnit)
        local killedFlags = { tentKilled0, tentKilled1, tentKilled2, tentKilled3, tentKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(AllieTnkDelayTimemin + Difficulty.AllieTnkDelay, AllieTnkDelayTimemax + Difficulty.AllieTnkDelay)), function()
            AllieTnkIncome()
        end)
    end)
end

-- Artillery income
AllieArtyIncome = function()
    if not WaveManager.AlliePeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(AllieArtyUnit)
        local killedFlags = { tentKilled0, tentKilled1, tentKilled2, tentKilled3, tentKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(AllieArtyDelayTimemin + Difficulty.AllieArtyDelay, AllieArtyDelayTimemax + Difficulty.AllieArtyDelay)), function()
            AllieArtyIncome()
        end)
    end)
end

-- Heli income
AllieHeliIncome = function()
    if not WaveManager.AlliePeaceTime then
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(AllieHeliUnit)
        local killedFlags = { hpadKilled0, hpadKilled1, hpadKilled2, hpadKilled3, hpadKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                unit.AttackMove(CPos.New(10, 50))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(AllieHeliDelayTimemin + Difficulty.AllieHeliDelay, AllieHeliDelayTimemax + Difficulty.AllieHeliDelay)), function()
            AllieHeliIncome()
        end)
    end)
end

-- ===========================================================================
-- SOVIET FACTION
-- ===========================================================================

SovietInfantryIncome = function()
    if not WaveManager.SovietPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(SovietInfUnit)
        if randomUnit == "e1" then SovietInfDelayTimemax = 5
        elseif randomUnit == "e2" then SovietInfDelayTimemax = 4
        elseif randomUnit == "e3" then SovietInfDelayTimemax = 6
        elseif randomUnit == "e4" then SovietInfDelayTimemax = 9
        elseif randomUnit == "shok" then SovietInfDelayTimemax = 10
        elseif randomUnit == "dog" then SovietInfDelayTimemax = 4 end
        local killedFlags = { barrKilled0, barrKilled1, barrKilled2, barrKilled3, barrKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.GroupPatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(SovietInfDelayTimemin + Difficulty.SovietInfDelay, SovietInfDelayTimemax + Difficulty.SovietInfDelay)), function()
            SovietInfantryIncome()
        end)
    end)
end

SovietVehicleIncome = function()
    if not WaveManager.SovietPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(SovietVehUnit)
        local killedFlags = { barrKilled0, barrKilled1, barrKilled2, barrKilled3, barrKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(SovietVehDelayTimemin + Difficulty.SovietVehDelay, SovietVehDelayTimemax + Difficulty.SovietVehDelay)), function()
            SovietVehicleIncome()
        end)
    end)
end

SovietTnkIncome = function()
    if not WaveManager.SovietPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(SovietTnkUnit)
        local killedFlags = { barrKilled0, barrKilled1, barrKilled2, barrKilled3, barrKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(SovietTnkDelayTimemin + Difficulty.SovietTnkDelay, SovietTnkDelayTimemax + Difficulty.SovietTnkDelay)), function()
            SovietTnkIncome()
        end)
    end)
end

SovietArtyIncome = function()
    if not WaveManager.SovietPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(SovietArtyUnit)
        local killedFlags = { barrKilled0, barrKilled1, barrKilled2, barrKilled3, barrKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(SovietArtyDelayTimemin + Difficulty.SovietArtyDelay, SovietArtyDelayTimemax + Difficulty.SovietArtyDelay)), function()
            SovietArtyIncome()
        end)
    end)
end

SovietHeliIncome = function()
    if not WaveManager.SovietPeaceTime then
        local killedFlags = { hpadKilled0, hpadKilled1, hpadKilled2, hpadKilled3, hpadKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local randomUnit = Utils.Random(SovietHeliUnit)
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, Utils.RandomInteger(0, 13)), Owner = Enemys })
                unit.AttackMove(CPos.New(10, 50))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(SovietHeliDelayTimemin + Difficulty.SovietHeliDelay, SovietHeliDelayTimemax + Difficulty.SovietHeliDelay)), function()
            SovietHeliIncome()
        end)
    end)
end

-- ===========================================================================
-- GDI FACTION
-- ===========================================================================

GdiInfantryIncome = function()
    if not WaveManager.GdiPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(GdiInfUnit)
        if randomUnit == "e1cnc" then GdiInfDelayTimemax = 5
        elseif randomUnit == "e2cnc" then GdiInfDelayTimemax = 4
        elseif randomUnit == "e3cnc" then GdiInfDelayTimemax = 6
        elseif randomUnit == "gnrl" then GdiInfDelayTimemax = 10 end
        local killedFlags = { pyleKilled0, pyleKilled1, pyleKilled2, pyleKilled3, pyleKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.GroupPatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(GdiInfDelayTimemin + Difficulty.GdiInfDelay, GdiInfDelayTimemax + Difficulty.GdiInfDelay)), function()
            GdiInfantryIncome()
        end)
    end)
end

GdiVehicleIncome = function()
    if not WaveManager.GdiPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(GdiVehUnit)
        local killedFlags = { pyleKilled0, pyleKilled1, pyleKilled2, pyleKilled3, pyleKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(GdiVehDelayTimemin + Difficulty.GdiVehDelay, GdiVehDelayTimemax + Difficulty.GdiVehDelay)), function()
            GdiVehicleIncome()
        end)
    end)
end

GdiTnkIncome = function()
    if not WaveManager.GdiPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(GdiTnkUnit)
        local killedFlags = { pyleKilled0, pyleKilled1, pyleKilled2, pyleKilled3, pyleKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(GdiTnkDelayTimemin + Difficulty.GdiTnkDelay, GdiTnkDelayTimemax + Difficulty.GdiTnkDelay)), function()
            GdiTnkIncome()
        end)
    end)
end

GdiArtyIncome = function()
    if not WaveManager.GdiPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(GdiArtyUnit)
        local killedFlags = { pyleKilled0, pyleKilled1, pyleKilled2, pyleKilled3, pyleKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(GdiArtyDelayTimemin + Difficulty.GdiArtyDelay, GdiArtyDelayTimemax + Difficulty.GdiArtyDelay)), function()
            GdiArtyIncome()
        end)
    end)
end

GdiHeliIncome = function()
    if not WaveManager.GdiPeaceTime then
        local killedFlags = { hpadnodKilled0, hpadnodKilled1, hpadnodKilled2, hpadnodKilled3, hpadnodKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local randomUnit = Utils.Random(GdiHeliUnit)
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, Utils.RandomInteger(0, 13)), Owner = Enemys })
                unit.AttackMove(CPos.New(10, 50))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(GdiHeliDelayTimemin + Difficulty.GdiHeliDelay, GdiHeliDelayTimemax + Difficulty.GdiHeliDelay)), function()
            GdiHeliIncome()
        end)
    end)
end

-- ===========================================================================
-- NOD FACTION
-- ===========================================================================

NodInfantryIncome = function()
    if not WaveManager.NodPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(NodInfUnit)
        if randomUnit == "e1cnc" then NodInfDelayTimemax = 5
        elseif randomUnit == "e3cnc" then NodInfDelayTimemax = 6
        elseif randomUnit == "e4cnc" then NodInfDelayTimemax = 7
        elseif randomUnit == "e5cnc" then NodInfDelayTimemax = 8 end
        local killedFlags = { handKilled0, handKilled1, handKilled2, handKilled3, handKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.GroupPatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(NodInfDelayTimemin + Difficulty.NodInfDelay, NodInfDelayTimemax + Difficulty.NodInfDelay)), function()
            NodInfantryIncome()
        end)
    end)
end

NodVehicleIncome = function()
    if not WaveManager.NodPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(NodVehUnit)
        local killedFlags = { handKilled0, handKilled1, handKilled2, handKilled3, handKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(NodVehDelayTimemin + Difficulty.NodVehDelay, NodVehDelayTimemax + Difficulty.NodVehDelay)), function()
            NodVehicleIncome()
        end)
    end)
end

NodTnkIncome = function()
    if not WaveManager.NodPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(NodTnkUnit)
        local killedFlags = { handKilled0, handKilled1, handKilled2, handKilled3, handKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(NodTnkDelayTimemin + Difficulty.NodTnkDelay, NodTnkDelayTimemax + Difficulty.NodTnkDelay)), function()
            NodTnkIncome()
        end)
    end)
end

NodArtyIncome = function()
    if not WaveManager.NodPeaceTime then
        local paths = GenerateAttackPaths()
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(NodArtyUnit)
        local killedFlags = { handKilled0, handKilled1, handKilled2, handKilled3, handKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.MovePatrol({ unit }, paths[idx], DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(NodArtyDelayTimemin + Difficulty.NodArtyDelay, NodArtyDelayTimemax + Difficulty.NodArtyDelay)), function()
            NodArtyIncome()
        end)
    end)
end

NodHeliIncome = function()
    if not WaveManager.NodPeaceTime then
        local killedFlags = { hpadnodKilled0, hpadnodKilled1, hpadnodKilled2, hpadnodKilled3, hpadnodKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local randomUnit = Utils.Random(NodHeliUnit)
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, Utils.RandomInteger(0, 13)), Owner = Enemys })
                unit.AttackMove(CPos.New(10, 50))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(NodHeliDelayTimemin + Difficulty.NodHeliDelay, NodHeliDelayTimemax + Difficulty.NodHeliDelay)), function()
            NodHeliIncome()
        end)
    end)
end

-- ===========================================================================
-- MONSTER INCOME
-- ===========================================================================

EnemyMonsterIncome = function()
    if not WaveManager.MonsterPeaceTime then
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(EnemyMonsterUnit)
        local killedFlags = { bioKilled0, bioKilled1, bioKilled2, bioKilled3, bioKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.GroupPatrol({ unit }, { CPos.New(8, 22), CPos.New(8, 50), CPos.New(8, 91) }, DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(MonsterDelayTimemin + Difficulty.MonsterDelay, MonsterDelayTimemax + Difficulty.MonsterDelay)), function()
            EnemyMonsterIncome()
        end)
    end)
end

EnemyCustomHeliIncome = function()
    if not WaveManager.MonsterPeaceTime then
        local killedFlags = { bioKilled0, bioKilled1, bioKilled2, bioKilled3, bioKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local randomUnit = Utils.Random(EnemyCustomHeliUnit)
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, Utils.RandomInteger(0, 13)), Owner = Enemys })
                unit.AttackMove(CPos.New(10, 50))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(CustomHeliDelayTimemin + Difficulty.CustomHeliDelay, CustomHeliDelayTimemax + Difficulty.CustomHeliDelay)), function()
            EnemyCustomHeliIncome()
        end)
    end)
end

EnemyCustomHeavyIncome = function()
    if not WaveManager.MonsterPeaceTime then
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(EnemyCustomHeavyUnit)
        local killedFlags = { bioKilled0, bioKilled1, bioKilled2, bioKilled3, bioKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                unit.AttackMove(CPos.New(10, 50))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(CustomHeavyDelayTimemin + Difficulty.CustomHeavyDelay, CustomHeavyDelayTimemax + Difficulty.CustomHeavyDelay)), function()
            EnemyCustomHeavyIncome()
        end)
    end)
end

-- ===========================================================================
-- ANT INCOME
-- ===========================================================================

EnemyAntIncome = function()
    if not WaveManager.AntPeaceTime then
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(EnemyAntUnit)
        local killedFlags = { anthillKilled0, anthillKilled1, anthillKilled2, anthillKilled3, anthillKilled4 }
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            if not killedFlags[idx] then
                local unit = Actor.Create(randomUnit, true, {
                    Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
                Utils.GroupPatrol({ unit }, { CPos.New(8, 22), CPos.New(8, 50), CPos.New(8, 91) }, DateTime.Seconds(1))
            end
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(AntDelayTimemin + Difficulty.AntDelay, AntDelayTimemax + Difficulty.AntDelay)), function()
            EnemyAntIncome()
        end)
    end)
end

-- ===========================================================================
-- DINO INCOME
-- ===========================================================================

EnemyDinoIncome = function()
    if not WaveManager.DinoPeaceTime then
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(EnemyDinoUnit)
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            local unit = Actor.Create(randomUnit, true, {
                Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
            Utils.GroupPatrol({ unit }, { CPos.New(8, 22), CPos.New(8, 50), CPos.New(8, 91) }, DateTime.Seconds(1))
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(DinoDelayTimemin + Difficulty.DinoDelay, DinoDelayTimemax + Difficulty.DinoDelay)), function()
            EnemyDinoIncome()
        end)
    end)
end

EnemyParasaurusIncome = function()
    if not WaveManager.DinoPeaceTime then
        local randomPos = Utils.RandomInteger(0, 13)
        local randomUnit = Utils.Random(EnemyParasaurusUnit)
        local tentPositions = { 1, 30, 44, 58, 87 }
        for idx, pos in ipairs(tentPositions) do
            local unit = Actor.Create(randomUnit, true, {
                Location = CPos.New(150, pos) + CVec.New(0, randomPos), Owner = Enemys })
            Utils.GroupPatrol({ unit }, { CPos.New(8, 22), CPos.New(8, 50), CPos.New(8, 91) }, DateTime.Seconds(1))
        end
    end
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(ParasaurusDelayTimemin + Difficulty.ParasaurusDelay, ParasaurusDelayTimemax + Difficulty.ParasaurusDelay)), function()
            EnemyParasaurusIncome()
        end)
    end)
end

-- ===========================================================================
-- Burning conditioner for fire ants
-- ===========================================================================

BurningConditioner = function()
    local function applyFire(unitType)
        local units = Enemys.GetActorsByType(unitType)
        for _, u in pairs(units) do
            Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(1, 10)), function()
                if u.IsInWorld then u.GrantCondition("fireon", Utils.RandomInteger(43, 235)) end
            end)
        end
    end
    applyFire("fireant")
    applyFire("lavaant")
    applyFire("fireant")
    applyFire("lavaant")
    Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(12, 18)), function()
        BurningConditioner()
    end)
end

-- ===========================================================================
-- Tripod spawner
-- ===========================================================================

MakeTripod = function()
    local tripod = Actor.Create("tripod", true, {
        Location = CPos.New(150, 1) + CVec.New(0, Utils.RandomInteger(0, 99)),
        Owner = Enemys
    })
    tripod.AttackMove(CPos.New(10, 50))
end

return EnemySpawner
