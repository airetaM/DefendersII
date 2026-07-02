-- Special attack manager: paradrops, airstrikes, nukes, chronotanks, etc.

local SpecialAttacks = {}

SpecialAttacks.ICTime = false

--- Send parabombs airstrike
function SpecialAttacks.SendParabombs()
    local detPoint = Actor.Create("waypoint", true, {
        Location = CPos.New(10, 17) + CVec.New(Utils.RandomInteger(0, 15), Utils.RandomInteger(0, 80)),
        Owner = Neutral
    })
    local proxy = Actor.Create("powerproxy.parabombs", false, { Owner = Enemys })
    proxy.TargetAirstrike(detPoint.CenterPosition)
end

--- Send helicopter airstrike
function SpecialAttacks.TargetAirstrikeHelis()
    local detPoint = Actor.Create("waypoint", true, {
        Location = CPos.New(10, 17) + CVec.New(Utils.RandomInteger(0, 15), Utils.RandomInteger(0, 80)),
        Owner = Neutral
    })
    local proxy = Actor.Create("powerproxy.parahelis", false, { Owner = Enemys })
    proxy.TargetAirstrike(detPoint.CenterPosition)
end

--- Send yak airstrike
function SpecialAttacks.TargetAirstrikeYaks()
    local detPoint = Actor.Create("waypoint", true, {
        Location = CPos.New(10, 17) + CVec.New(Utils.RandomInteger(0, 15), Utils.RandomInteger(0, 80)),
        Owner = Neutral
    })
    local proxy = Actor.Create("powerproxy.parayaks", false, { Owner = Enemys })
    proxy.TargetAirstrike(detPoint.CenterPosition)
end

--- Send paratroopers
function SpecialAttacks.SendParatroopers()
    local detPoint = Actor.Create("waypoint", true, {
        Location = CPos.New(10, 17) + CVec.New(Utils.RandomInteger(0, 15), Utils.RandomInteger(0, 80)),
        Owner = Neutral
    })
    local proxy = Actor.Create("powerproxy.paratroopers", false, { Owner = Enemys })
    local units = proxy.TargetParatroopers(detPoint.CenterPosition)
    Utils.Do(units, function(a)
        Trigger.OnPassengerExited(a, function(t, p)
            Utils.IdleHunt(p)
        end)
    end)
end

--- Send parazombies
function SpecialAttacks.SendParazombies()
    local detPoint = Actor.Create("waypoint", true, {
        Location = CPos.New(10, 17) + CVec.New(Utils.RandomInteger(0, 15), Utils.RandomInteger(0, 80)),
        Owner = Neutral
    })
    local proxy = Actor.Create("powerproxy.parazombies", false, { Owner = Enemys })
    local units = proxy.TargetParatroopers(detPoint.CenterPosition)
    Utils.Do(units, function(a)
        Trigger.OnPassengerExited(a, function(t, p)
            Utils.IdleHunt(p)
        end)
    end)
end

--- Sneak helicopter insertion
function SpecialAttacks.SneakHelis()
    local units = Reinforcements.ReinforceWithTransport(Enemys, "tran",
        Difficulty.HeliReinforcements,
        { CPos.New(150, 1) + CVec.New(0, Utils.RandomInteger(0, 99)),
          CPos.New(10, 17) + CVec.New(Utils.RandomInteger(0, 15), Utils.RandomInteger(0, 80)) },
        { CPos.New(150, 1) + CVec.New(0, Utils.RandomInteger(0, 99)) }
    )[2]
    Utils.Do(units, function(unit)
        Utils.BindActorTriggers(unit)
    end)
end

--- Sneak APC insertion
function SpecialAttacks.SneakApcs()
    local units = Reinforcements.ReinforceWithTransport(Enemys, "apc",
        Difficulty.ApcReinforcements,
        { CPos.New(150, 1) + CVec.New(0, Utils.RandomInteger(0, 99)),
          CPos.New(10, 17) + CVec.New(Utils.RandomInteger(0, 15), Utils.RandomInteger(0, 80)) },
        { CPos.New(150, 1) + CVec.New(0, Utils.RandomInteger(0, 99)) }
    )[2]
    Utils.Do(units, function(unit)
        Utils.BindActorTriggers(unit)
    end)
end

--- Iron Curtain power
function SpecialAttacks.IronCurtain()
    SpecialAttacks.ICTime = true
    Media.PlaySound("ironcur9.aud")
    Trigger.AfterDelay(DateTime.Seconds(Difficulty.IcDuration), function()
        SpecialAttacks.ICTime = false
    end)
end

--- Stealth tank with Tanya
function SpecialAttacks.StealthTanya()
    local units = Reinforcements.ReinforceWithTransport(Enemys, "stnk",
        Difficulty.Tanya,
        { CPos.New(150, 1) + CVec.New(0, Utils.RandomInteger(0, 99)),
          CPos.New(10, 17) + CVec.New(Utils.RandomInteger(0, 15), Utils.RandomInteger(0, 80)) },
        { CPos.New(150, 1) + CVec.New(0, Utils.RandomInteger(0, 99)) }
    )[2]
    Utils.Do(units, function(unit)
        Utils.BindActorTriggers(unit)
    end)
end

--- Chrono tank attack
function SpecialAttacks.Chronotanks()
    local chronoPoint = Actor.Create("waypoint", true, {
        Location = CPos.New(4, 20) + CVec.New(Utils.RandomInteger(0, 6), Utils.RandomInteger(0, 72)),
        Owner = Neutral
    })

    local function spawnChrono()
        local tank = Actor.Create("CTNK", true, {
            Location = chronoPoint.Location + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3)),
            Owner = Enemys
        })
        tank.Scatter()
        tank.Hunt()
        Media.PlaySound("chrotnk1.aud")
    end

    Trigger.AfterDelay(Utils.RandomInteger(1, 88), spawnChrono)
    Trigger.AfterDelay(Utils.RandomInteger(1, 88), spawnChrono)

    if Difficulty.Level ~= "easy" then
        Trigger.AfterDelay(Utils.RandomInteger(1, 88), spawnChrono)
    end
    if Difficulty.Level == "hard" then
        Trigger.AfterDelay(Utils.RandomInteger(1, 88), spawnChrono)
    end

    Trigger.AfterDelay(Utils.RandomInteger(100, 120), function()
        Media.PlaySpeechNotification(allplayers, "ChronosphereTestSuccessful")
        chronoPoint.Destroy()
    end)
end

--- Demo truck income
function SpecialAttacks.DemoTruckIncome()
    local path = {
        CPos.New(8, 50) + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3)),
        CPos.New(8, 22) + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3)),
        CPos.New(8, 91) + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3))
    }
    local demoTruck = Actor.Create("dtrk", true, {
        Location = CPos.New(150, 1) + CVec.New(0, Utils.RandomInteger(0, 99)),
        Owner = Enemys
    })
    Utils.MovePatrol({ demoTruck }, path, DateTime.Seconds(3))
end

--- Nuclear missile launch
function SpecialAttacks.DropBomb()
    if not MSiloKilled then
        local detPoint = Actor.Create("waypoint", true, {
            Location = CPos.New(5, 20) + CVec.New(Utils.RandomInteger(0, 15), Utils.RandomInteger(0, 70)),
            Owner = Neutral
        })
        MSilo.ActivateNukePower(detPoint.Location)
        Media.PlaySpeechNotification(allplayers, "AbombLaunchDetected")
    end
end

-- Attack dispatch table
SpecialAttacks.AttackFunctions = {
    [1] = SpecialAttacks.SendParabombs,
    [2] = SpecialAttacks.TargetAirstrikeHelis,
    [3] = SpecialAttacks.TargetAirstrikeYaks,
    [4] = SpecialAttacks.SendParatroopers,
    [5] = SpecialAttacks.SendParazombies,
    [6] = SpecialAttacks.SneakHelis,
    [7] = SpecialAttacks.SneakApcs,
    [8] = SpecialAttacks.StealthTanya,
    [9] = SpecialAttacks.IronCurtain,
    [10] = SpecialAttacks.Chronotanks,
    [11] = SpecialAttacks.DemoTruckIncome,
    [12] = SpecialAttacks.DropBomb,
}

--- Execute a random special attack from the pool
function SpecialAttacks.Execute(minTime, maxTime, attackPool)
    Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(minTime, maxTime)), function()
        if GameIsOver then return end
        local attackId = Utils.Random(attackPool)
        local attackFn = SpecialAttacks.AttackFunctions[attackId]
        if attackFn then
            attackFn()
        end
        Trigger.AfterDelay(DateTime.Seconds(10), function()
            SpecialAttacks.Execute(minTime, maxTime, attackPool)
        end)
    end)
end

--- Sneak attack conditions (timed difficulty ramp)
function SpecialAttacks.SneakAttackConditions()
    -- Minute 3: hard only
    Trigger.AfterDelay(DateTime.Minutes(3), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(35, 45, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 6 })
        end
    end)
    -- Minute 4
    Trigger.AfterDelay(DateTime.Minutes(4), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(30, 35, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7 })
        elseif Difficulty.Level == "normal" then
            SpecialAttacks.Execute(35, 45, { 1, 2, 3, 4, 5 })
        end
    end)
    -- Minute 5
    Trigger.AfterDelay(DateTime.Minutes(5), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(25, 30, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7 })
        elseif Difficulty.Level == "normal" then
            SpecialAttacks.Execute(30, 35, { 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 6 })
        elseif Difficulty.Level == "easy" then
            SpecialAttacks.Execute(40, 50, { 1, 2, 3, 4, 5 })
        end
    end)
    -- Minute 6
    Trigger.AfterDelay(DateTime.Minutes(6), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(22, 27, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8 })
        elseif Difficulty.Level == "normal" then
            SpecialAttacks.Execute(27, 33, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7 })
        elseif Difficulty.Level == "easy" then
            SpecialAttacks.Execute(37, 48, { 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 6 })
        end
    end)
    -- Minute 7
    Trigger.AfterDelay(DateTime.Minutes(7), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(20, 25, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8, 6, 7, 8, 6, 7, 8, 9, 10 })
        elseif Difficulty.Level == "normal" then
            SpecialAttacks.Execute(25, 30, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8 })
        elseif Difficulty.Level == "easy" then
            SpecialAttacks.Execute(35, 45, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7 })
        end
    end)
    -- Minute 8
    Trigger.AfterDelay(DateTime.Minutes(8), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(19, 24, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8, 9, 10, 11, 6, 7, 8, 9, 10, 11, 6, 7, 8, 9, 10, 11 })
        elseif Difficulty.Level == "normal" then
            SpecialAttacks.Execute(22, 28, { 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 6, 7, 8, 6, 7, 8, 9, 10 })
        elseif Difficulty.Level == "easy" then
            SpecialAttacks.Execute(33, 40, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8 })
        end
    end)
    -- Minute 9
    Trigger.AfterDelay(DateTime.Minutes(9), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(18, 23, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8, 9, 10, 11, 6, 7, 8, 9, 10, 11, 6, 7, 8, 9, 10, 11 })
        elseif Difficulty.Level == "normal" then
            SpecialAttacks.Execute(20, 25, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8, 9, 10, 6, 7, 8, 9, 10, 11 })
        elseif Difficulty.Level == "easy" then
            SpecialAttacks.Execute(31, 39, { 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 6, 7, 8, 6, 7, 8, 9, 10 })
        end
    end)
    -- Minute 10
    Trigger.AfterDelay(DateTime.Minutes(10), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(17, 22, { 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8, 9, 10, 11, 6, 7, 8, 9, 10, 11, 6, 7, 8, 9, 10, 11, 12 })
        elseif Difficulty.Level == "normal" then
            SpecialAttacks.Execute(18, 23, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8, 9, 10, 6, 7, 8, 9, 10, 11, 6, 7, 8, 9, 10, 11 })
        elseif Difficulty.Level == "easy" then
            SpecialAttacks.Execute(28, 36, { 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 6, 7, 8, 6, 7, 8, 9, 10, 6, 7, 8, 6, 7, 8, 9, 10 })
        end
    end)
    -- Minute 11
    Trigger.AfterDelay(DateTime.Minutes(11), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(16, 21, { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 })
        elseif Difficulty.Level == "normal" then
            SpecialAttacks.Execute(17, 22, { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 5, 6, 5, 6, 7, 4, 5, 6, 7, 8, 9, 10, 6, 7, 8, 9, 10, 11, 6, 7, 8, 9, 10, 11, 12 })
        elseif Difficulty.Level == "easy" then
            SpecialAttacks.Execute(25, 35, { 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 6, 7, 8, 6, 7, 8, 9, 10, 6, 7, 8, 6, 7, 8, 9, 10, 6, 7, 8, 6, 7, 8, 9, 10 })
        end
    end)
    -- Minute 12
    Trigger.AfterDelay(DateTime.Minutes(12), function()
        if Difficulty.Level == "hard" then
            SpecialAttacks.Execute(13, 18, { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 6, 7, 8, 9, 10, 11, 12 })
        elseif Difficulty.Level == "normal" then
            SpecialAttacks.Execute(16, 21, { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 })
        elseif Difficulty.Level == "easy" then
            SpecialAttacks.Execute(22, 33, { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 })
        end
    end)
end

return SpecialAttacks
