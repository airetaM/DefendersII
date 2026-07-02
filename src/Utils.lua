-- Utility functions shared across modules

local Utils = {}

-- Simple table join helper
Utils.num = 0
function Utils.JoinTables(t1, t2)
    for k, v in ipairs(t2) do
        table.insert(t1, v)
        Utils.num = Utils.num + 1
    end
    return t1
end

-- Bind common AI triggers to an actor (hunt, passenger management)
function Utils.BindActorTriggers(actor)
    if actor.HasProperty("Hunt") then
        if actor.Owner == Enemys then
            Trigger.OnIdle(actor, function(a)
                if a.IsInWorld then
                    a.Hunt()
                end
            end)
        else
            Trigger.OnIdle(actor, function(a)
                if a.IsInWorld then
                    a.AttackMove(CPos.New(12, 20) + CVec.New(Utils.RandomInteger(0, 10), Utils.RandomInteger(0, 75)))
                end
            end)
        end
    end
    if actor.HasProperty("HasPassengers") then
        Trigger.OnPassengerExited(actor, function(t, p)
            Utils.BindActorTriggers(p)
        end)
        Trigger.OnDamaged(actor, function()
            if actor.HasPassengers and actor.Type ~= "tran" then
                actor.Stop()
                actor.UnloadPassengers()
            end
        end)
    end
end

-- Idle hunt trigger
function Utils.IdleHunt(actor)
    Trigger.OnIdle(actor, function(a)
        if a.IsInWorld then
            a.Hunt()
        end
    end)
end

-- Patrol with AttackMove
function Utils.GroupPatrol(units, waypoints, delay)
    local i = 1
    local stop = false
    Utils.Do(units, function(unit)
        Trigger.OnIdle(unit, function()
            if stop then return end
            if unit.Location == waypoints[i] then
                local allIdle = Utils.All(units, function(actor) return actor.IsIdle end)
                if allIdle then
                    stop = true
                    i = i + 1
                    if i > #waypoints then i = 1 end
                    Trigger.AfterDelay(delay, function() stop = false end)
                end
            else
                unit.AttackMove(waypoints[i])
            end
        end)
    end)
end

-- Patrol with Move (no attack)
function Utils.MovePatrol(units, waypoints, delay)
    local i = 1
    local stop = false
    Utils.Do(units, function(unit)
        Trigger.OnIdle(unit, function()
            if stop then return end
            if unit.Location == waypoints[i] then
                local allIdle = Utils.All(units, function(actor) return actor.IsIdle end)
                if allIdle then
                    stop = true
                    i = i + 1
                    if i > #waypoints then i = 1 end
                    Trigger.AfterDelay(delay, function() stop = false end)
                end
            else
                unit.Move(waypoints[i])
            end
        end)
    end)
end

return Utils
