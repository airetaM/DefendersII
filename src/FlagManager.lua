-- Flag capture system for CTF-style oil derrick mechanics

local FlagManager = {}

FlagManager.FlagTypes = { "ctflag", "ctflagra" }
FlagManager.CaptureBuildings = { "oilb" }

--- Set up a proximity trigger for a flag to allow capture
function FlagManager.GetNearFlag(flag)
    local flagActors = Map.ActorsInCircle(flag.CenterPosition, WDist.FromCells(10), function(bld)
        return bld.Type == FlagManager.CaptureBuildings[1]
    end)

    Trigger.OnEnteredProximityTrigger(flag.CenterPosition, WDist.FromCells(3), function(a, id)
        local mine = flag.Owner
        local yours = a.Owner
        if mine ~= yours and mine.IsAlliedWith(yours) ~= true
            and yours ~= Player.GetPlayer("Neutral")
            and yours ~= Player.GetPlayer("Creeps")
            and Actor.CruiseAltitude(a.Type) == 0
            and a.Type ~= "camera"
            and a.Type ~= "camera.paradrop"
            and a.Type ~= "camera.spyplane"
            and a.MaxHealth ~= 17500 then
            flag.Owner = yours
            if flagActors ~= nil then
                for i, v in ipairs(flagActors) do
                    if v ~= nil then
                        v.Owner = yours
                    end
                end
            end
        end
    end)
end

--- Discover all CTF flags on the map and set up their capture triggers
function FlagManager.GetAndSetFlags()
    local CTFlags = {}
    Trigger.AfterDelay(DateTime.Seconds(1), function()
        local neut = Player.GetPlayer("Neutral")
        for i = 1, #FlagManager.FlagTypes do
            local T1 = neut.GetActorsByType(FlagManager.FlagTypes[i])
            if T1 ~= nil then
                Utils.JoinTables(CTFlags, T1)
            end
        end
    end)

    Trigger.AfterDelay(DateTime.Seconds(2), function()
        for k, v in ipairs(CTFlags) do
            FlagManager.GetNearFlag(v)
        end
        return CTFlags
    end)
end

return FlagManager
