-- Player management: setup, win/loss conditions, objectives

local PlayerManager = {}

-- Player reference holders
PlayerManager.PlayingPlayers = 0

--- Set up all player references from the game
function PlayerManager.SetupPlayers()
    France = Player.GetPlayer("france")
    Enemys = Player.GetPlayer("Enemys")
    Neutral = Player.GetPlayer("Neutral")
    Materia = Player.GetPlayer("Materia")
    Carnivores = Player.GetPlayer("Carnivores")
    Herbivores = Player.GetPlayer("Herbivores")
    Multi0 = Player.GetPlayer("Multi0")
    Multi1 = Player.GetPlayer("Multi1")
    Multi2 = Player.GetPlayer("Multi2")
    Multi3 = Player.GetPlayer("Multi3")
    Multi4 = Player.GetPlayer("Multi4")

    -- Detect active players and their MCV type
    local players = { Multi0, Multi1, Multi2, Multi3, Multi4 }
    local killedVars = {
        { "factKilled0", "weapKilled0", "apwrKilled0", "fixKilled0", "domeKilled0", "hpadKilled0", "barrKilled0", "afldKilled0", "tentKilled0", "kennKilled0", "weapcncKilled0", "pyleKilled0", "afldcncKilled0", "handKilled0", "hpadnodKilled0", "bioKilled0", "anthillKilled0" },
        { "factKilled1", "weapKilled1", "apwrKilled1", "fixKilled1", "domeKilled1", "hpadKilled1", "barrKilled1", "afldKilled1", "tentKilled1", "kennKilled1", "weapcncKilled1", "pyleKilled1", "afldcncKilled1", "handKilled1", "hpadnodKilled1", "bioKilled1", "anthillKilled1" },
        { "factKilled2", "weapKilled2", "apwrKilled2", "fixKilled2", "domeKilled2", "hpadKilled2", "barrKilled2", "afldKilled2", "tentKilled2", "kennKilled2", "weapcncKilled2", "pyleKilled2", "afldcncKilled2", "handKilled2", "hpadnodKilled2", "bioKilled2", "anthillKilled2" },
        { "factKilled3", "weapKilled3", "apwrKilled3", "fixKilled3", "domeKilled3", "hpadKilled3", "barrKilled3", "afldKilled3", "tentKilled3", "kennKilled3", "weapcncKilled3", "pyleKilled3", "afldcncKilled3", "handKilled3", "hpadnodKilled3", "bioKilled3", "anthillKilled3" },
        { "factKilled4", "weapKilled4", "apwrKilled4", "fixKilled4", "domeKilled4", "hpadKilled4", "barrKilled4", "afldKilled4", "tentKilled4", "kennKilled4", "weapcncKilled4", "pyleKilled4", "afldcncKilled4", "handKilled4", "hpadnodKilled4", "bioKilled4", "anthillKilled4" },
    }

    for idx, player in ipairs(players) do
        if player ~= nil then
            PlayerManager.PlayingPlayers = PlayerManager.PlayingPlayers + 1
            _G["M" .. (idx - 1) .. "True"] = true
            -- Detect MCV type for faction
            local actors = player.GetActors()
            for _, v in pairs(actors) do
                if v.Type == "mcvgdi" then
                    _G["fact" .. (idx - 1)] = "factgdi"
                    v.Destroy()
                    break
                elseif v.Type == "mcvnod" then
                    _G["fact" .. (idx - 1)] = "factnod"
                    v.Destroy()
                    break
                elseif v.Type == "mcv" then
                    _G["fact" .. (idx - 1)] = "fact"
                    v.Destroy()
                    break
                end
            end
        else
            -- Mark all buildings as pre-killed for absent players
            for _, varName in ipairs(killedVars[idx]) do
                _G[varName] = true
            end
            _G["M" .. (idx - 1) .. "True"] = false
        end
    end
end

--- Create player lose function for a given player index
function PlayerManager.CreateLoseFunction(playerIdx)
    local playerName = "_G.Multi" .. playerIdx
    local objectiveVar = "_G.KillEnemysBase" .. playerIdx
    return function()
        local multi = _G["Multi" .. playerIdx]
        local objective = _G["KillEnemysBase" .. playerIdx]
        if multi and objective then
            multi.MarkFailedObjective(objective)
        end
        Media.DisplayMessage(multi.Name .. "'s main base has been destroyed!", "Materia", TimerColor)
        _G["M" .. playerIdx .. "Dead"] = true
        _G["M" .. playerIdx .. "True"] = false
        Trigger.AfterDelay(DateTime.Seconds(3), function()
            local actors = multi.GetActors()
            for _, v in pairs(actors) do
                if v.HasProperty("Health") then
                    v.Stop()
                    v.Kill()
                end
            end
        end)
    end
end

--- Set up conquest win conditions and objectives
function PlayerManager.SetupConquestConditions()
    -- Defense structures
    EnemyBaseBuilder.BuildDefenses(0, 98)
    EnemyBaseBuilder.BuildAA(0, 98)

    KillPlayers = Enemys.AddPrimaryObjective("Destroy all the Players.")

    local playerInfos = {
        { player = "Multi0", idx = 0, factoryPos = CPos.New(13, 24) },
        { player = "Multi1", idx = 1, factoryPos = CPos.New(13, 39) },
        { player = "Multi2", idx = 2, factoryPos = CPos.New(13, 50) },
        { player = "Multi3", idx = 3, factoryPos = CPos.New(13, 66) },
        { player = "Multi4", idx = 4, factoryPos = CPos.New(13, 91) },
    }

    for _, info in ipairs(playerInfos) do
        local multi = _G[info.player]
        local mTrue = _G["M" .. info.idx .. "True"]
        if mTrue and multi then
            EnemyBaseBuilder.BuildBase(info.idx)
            local obj = multi.AddPrimaryObjective("Destroy all enemy buildings.")
            _G["KillEnemysBase" .. info.idx] = obj

            -- Create faction-specific factory
            local faction = multi.Faction
            local factType = "fact"
            if faction == "allies" then factType = "factgdi"
            elseif faction == "soviet" then factType = "factnod" end

            local factory = Actor.Create(factType, true, { Location = info.factoryPos, Owner = multi })
            local loseFn = PlayerManager.CreateLoseFunction(info.idx)
            Trigger.OnKilledOrCaptured(factory, loseFn)
        end
    end

    AllEnemyBuildings = EnemyBaseBuilder.BuildingCounts[1] + EnemyBaseBuilder.BuildingCounts[2] +
        EnemyBaseBuilder.BuildingCounts[3] + EnemyBaseBuilder.BuildingCounts[4] + EnemyBaseBuilder.BuildingCounts[5]
end

--- Player win handler
function PlayerManager.OnPlayersWin()
    GameIsOver = true
    Media.PlaySoundNotification(allplayers, "AlertBuzzer")
    WeatherManager.RateOfIncrease = 0.1
    WeatherManager.BrightnessChangeSpeed = 3
    WeatherManager.BrightestLight = 1.1
    turnOn()

    Media.DisplayMessage("Good job! The enemy is destroyed.", "Materia", TimerColor)

    Trigger.AfterDelay(DateTime.Seconds(4), function()
        for i = 0, 4 do
            local multi = _G["Multi" .. i]
            local mTrue = _G["M" .. i .. "True"]
            local obj = _G["KillEnemysBase" .. i]
            if mTrue and multi and obj then
                multi.MarkCompletedObjective(obj)
            end
        end
        if Enemys and KillPlayers then
            Enemys.MarkFailedObjective(KillPlayers)
        end
    end)
end

--- Check sneak attack prerequisites
function PlayerManager.CheckSneakAttacks()
    local players = Player.GetPlayers(function(p) return true end)
    Utils.Do(players, function(p)
        if p.HasPrerequisites({ "sneakattacks_on" }) then
            SneakAttacks = true
            SneakMessage = "enabled"
        else
            SneakAttacks = false
            SneakMessage = "disabled"
        end
    end)
end

--- Check dino mode prerequisites
function PlayerManager.CheckDinos()
    local players = Player.GetPlayers(function(p) return true end)
    Utils.Do(players, function(p)
        if p.HasPrerequisites({ "dinos_on" }) then
            Dinos = true
        else
            Dinos = false
        end
    end)
end

--- Set camera to a player's base
function PlayerManager.SetCamera(multi)
    local mainbase = multi.GetActorsByType("fact")[1]
    if mainbase ~= nil then
        Camera.Position = mainbase.CenterPosition
    end
end

return PlayerManager
