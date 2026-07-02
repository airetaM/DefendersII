-- Dinosaur mission setup: helicopter insertion, chronoshift, triggers

local DinoMission = {}

DinoMission.StartingHeli = "allseetran"
DinoMission.chronoExploded = false
DinoMission.heliInWorld = false
DinoMission.missionTime = false
DinoMission.playerDeadcounter = 0

-- Sound list
DinoMission.allDinoSounds = {
    "AllosaurDeath.aud", "AllosaurVictory.aud", "StegosaurAttackGroan.aud",
    "StegosaurDeath.aud", "StegosaurVictory.aud", "TrexAttackGrowl.aud",
    "TrexDeath.aud", "TrexVictory.aud", "TriceratopsAttackGrunt.aud",
    "TriceratopsDeath.aud"
}

--- Play random dino sounds on loop
function DinoMission.PlayDinoSounds()
    local randomSound = Utils.Random(DinoMission.allDinoSounds)
    Media.PlaySound(randomSound)
    Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(20, 45)), function()
        if Dinos then
            DinoMission.PlayDinoSounds()
        end
    end)
end

--- Initialize the dinosaur mission
function DinoMission.Initialize()
    Media.StopMusic()
    DinoMission.StartDinoMission()
    Media.PlaySpeechNotification(allplayers, "GameLoaded")
    WeatherManager.Light = 0
    turnOn()
    DinoMission.SetRightGaps()
    DinoMission.SendInsertionHelicopter()
    DinoMission.SetDinoTriggers()
    DinoActions.SetStegosaurusMove()
    DinoActions.SetTriceratopsMove()
    DinoActions.LoadDifficultyRules()
    Trigger.AfterDelay(DateTime.Seconds(2), function()
        Media.DisplayMessage(
            "Commanders you must help me protecting my very special Chronosphere, The research being conducted here is very important.\nDifficulty is " ..
            Difficulty.Level .. "", "Materia", Materia.Color)
    end)
    Trigger.AfterDelay(DateTime.Seconds(17), function()
        DinoMission.ChronoshiftAlliedUnits()
    end)
    Trigger.AfterDelay(DateTime.Seconds(7), function()
        Media.PlaySound("ChronoGateOpenSound.aud")
        Trigger.AfterDelay(DateTime.Seconds(5), function()
            Media.PlaySound("ChronoGateSpawnedSound.aud")
            Trigger.AfterDelay(DateTime.Seconds(1), function()
                Media.PlaySound("Chrono.aud")
            end)
        end)
    end)
end

--- Send the insertion helicopter with Materia
function DinoMission.SendInsertionHelicopter()
    materiasTran.Move(Chronosphere.Location)
    DinoMission.heliInWorld = true
    Trigger.OnKilled(materiasTran, function()
        DinoMission.heliInWorld = false
        Lighting.Flash("LightningStrike", Utils.RandomInteger(10, 5))
        DinoMission.ChronoLight()
        Media.PlaySound("ChronoGateSpawnedSound.aud")
        Trigger.AfterDelay(10, function()
            Lighting.Flash("LightningStrike", Utils.RandomInteger(10, 5))
            Trigger.AfterDelay(10, function()
                Lighting.Flash("LightningStrike", Utils.RandomInteger(10, 5))
                RemoveMateriasUnits()
                RemoveEnemysUnits()
                Trigger.AfterDelay(55, function()
                    Lighting.Flash("LightningStrike", Utils.RandomInteger(30, 20))
                    DinoMission.SwitchView()
                    DinoMission.SetLeftGaps()
                    DinoActions.SpawnRandomDinos()
                    DinoActions.BrachioIncome()
                    Trigger.AfterDelay(1, function()
                        DinoMission.SpawnPlayerUnits()
                    end)
                    Trigger.AfterDelay(220, function()
                        DinoMission.missionTime = true
                        Media.DisplayMessage(
                            "The calculated time when you will be chronoed back is " .. Difficulty.DinoTime .. " Minutes",
                            "Materia", Materia.Color)
                        Trigger.AfterDelay(Utils.RandomInteger(100, 300), function()
                            DinoMission.PlayDinoSounds()
                            Media.DisplayMessage(
                                "Maybe our engineers might find something valuable here.",
                                "Materia", Materia.Color)
                        end)
                    end)
                end)
            end)
        end)
    end)
end

--- Spawn player units at their insertion paths
function DinoMission.SpawnPlayerUnits()
    local paths = {
        { HeliHuskSpawn.Location, m0Way.Location },
        { HeliHuskSpawn.Location, m1Way.Location },
        { HeliHuskSpawn.Location, m2Way.Location },
        { HeliHuskSpawn.Location, m3Way.Location },
        { HeliHuskSpawn.Location, m4Way.Location },
    }
    local multiPlayers = { Multi0, Multi1, Multi2, Multi3, Multi4 }
    local names = { "Multi0", "Multi1", "Multi2", "Multi3", "Multi4" }

    for i = 1, 5 do
        local multi = multiPlayers[i]
        if multi then
            local units = Reinforcements.Reinforce(multi, playerStartingUnits[multi.Faction], paths[i])
            Trigger.OnAllKilled(units, function()
                if Dinos then
                    DinoMission.playerDeadcounter = DinoMission.playerDeadcounter + 1
                    Media.DisplayMessage(
                        multi.Name .. " - Your Team has been wiped out.\nPlease wait until the mission is over; the defense game will start afterwards.",
                        "Materia", Materia.Color)
                    if DinoMission.playerDeadcounter >= PlayerManager.PlayingPlayers then
                        allPlayersDead = true
                    end
                end
            end)
        end
    end
end

--- Clean up dino-related actors
function DinoMission.RemoveDinoStuff()
    local dinoTypes = { "td03", "bigmgg", "td10", "td11", "td12", "td13", "td14", "td15", "td17",
        "gallimusegg", "allosaurusegg", "triceratopsegg", "parasauregg", "stegosaurusegg",
        "brachiosaurusegg", "trexegg", "grass" }

    -- Remove from Neutral
    local neutralActors = Neutral.GetActors()
    for _, v in pairs(neutralActors) do
        for _, dt in ipairs(dinoTypes) do
            if v.Type == dt or v.Type:match("^tdd%d%d$") or v.Type:match("^tddd%d%d$") then
                v.Destroy()
                break
            end
        end
    end

    -- Remove enemy units
    local enemyTypes = { "apc", "v2rl", "4tnk", "3tnk", "e4", "shok", "ttnk" }
    local enemyActors = Enemys.GetActors()
    for _, v in pairs(enemyActors) do
        for _, et in ipairs(enemyTypes) do
            if v.Type == et then v.Destroy(); break end
        end
    end

    -- Remove herbivore/carnivore dinos
    local dinoUnitTypes = { "stegosaur", "stegosaurlg", "stegosaursm", "triceratopssm", "triceratops",
        "triceratopslg", "parasaur", "parasaursm", "parasaurlg", "brachiosaurus", "brachiosaurussm",
        "brachiosauruslg", "gallimussm", "gallimuslg", "allosaurussm", "allosauruslg", "tyrex", "tyrexlg" }

    for _, playerName in ipairs({ "Herbivores", "Carnivores" }) do
        local player = _G[playerName]
        if player then
            local actors = player.GetActors()
            for _, v in pairs(actors) do
                for _, dt in ipairs(dinoUnitTypes) do
                    if v.Type == dt then v.Destroy(); break end
                end
            end
        end
    end

    -- Remove player infantry
    local infantryTypes = { "camera", "e7", "medi", "e1", "e3", "e6", "volk", "e2", "shok" }
    for i = 0, 4 do
        local multi = _G["Multi" .. i]
        if multi and _G["M" .. i .. "True"] then
            local actors = multi.GetActors()
            for _, v in pairs(actors) do
                for _, it in ipairs(infantryTypes) do
                    if v.Type == it then v.Destroy(); break end
                end
            end
        end
    end
end

--- Remove Materia's units
function RemoveMateriasUnits()
    local actors = Materia.GetActors()
    for _, v in pairs(actors) do
        if v.HasProperty("Health") and v.Type ~= "td03" then
            if v.HasProperty("Move") then v.Stop() end
            v.Destroy()
        end
    end
end

--- Remove enemy units
function RemoveEnemysUnits()
    local actors = Enemys.GetActors()
    for _, v in pairs(actors) do
        if v.HasProperty("Health") and v.Type ~= "td03" then
            if v.HasProperty("Move") then v.Stop() end
            v.Destroy()
        end
    end
end

--- Start dino mission (create power plants for all players)
function DinoMission.StartDinoMission()
    local players = { Multi0, Multi1, Multi2, Multi3, Multi4, Enemys }
    for _, p in ipairs(players) do
        if p then
            Actor.Create("td03", true, { Location = CPos.New(0, 0), Owner = p })
        end
    end
end

--- Set right-side map gaps
function DinoMission.SetRightGaps()
    Actor.Create("bigmgg", true, { Location = CPos.New(114, 11), Owner = Neutral })
    Actor.Create("bigmgg", true, { Location = CPos.New(114, 32), Owner = Neutral })
    Actor.Create("bigmgg", true, { Location = CPos.New(114, 101), Owner = Neutral })
end

--- Set left-side map gaps
function DinoMission.SetLeftGaps()
    Actor.Create("bigmgg", true, { Location = CPos.New(40, 11), Owner = Neutral })
    Actor.Create("bigmgg", true, { Location = CPos.New(40, 33), Owner = Neutral })
    Actor.Create("bigmgg", true, { Location = CPos.New(40, 68), Owner = Neutral })
    Actor.Create("bigmgg", true, { Location = CPos.New(40, 101), Owner = Neutral })
end

--- Restore missing world actors
function setMissingActors()
    Actor.Create("ctflagra", true, { Location = ctflagraPoint.Location, Owner = Neutral })
    Actor.Create("oilb", true, { Location = oilbPoint.Location, Owner = Neutral })
    Actor.Create("ctflag", true, { Location = ctflagPoint.Location, Owner = Neutral })
    Actor.Create("ctflag", true, { Location = ctflag2Point.Location, Owner = Neutral })
    Actor.Create("ctflag", true, { Location = ctflag3Point.Location, Owner = Neutral })
end

--- Chronoshift allied units
function DinoMission.ChronoshiftAlliedUnits()
    local cells = Utils.ExpandFootprint({ chronoPoint.Location }, false)
    local units = {}
    for i = 1, #cells do
        local unit = Actor.Create("ftrk", true, { Owner = Enemys, Facing = Angle.North })
        Utils.BindActorTriggers(unit)
        units[unit] = cells[i]
    end
    Chronosphere.Chronoshift(units)
end

--- Chrono explosion light effect
function DinoMission.ChronoLight()
    Lighting.Ambient = WeatherManager.Light
    if WeatherManager.Light < 10 then
        WeatherManager.Light = WeatherManager.Light + 0.5
        Trigger.AfterDelay(1, function()
            DinoMission.ChronoLight()
        end)
    elseif not DinoMission.chronoExploded then
        DinoMission.chronoExploded = true
        Lighting.Ambient = 1
        DinoMission.RainbowLight()
        Trigger.AfterDelay(DateTime.Seconds(2), function()
            DinoMission.rainbowTimeOver = true
            Lighting.Red = 1
            Lighting.Green = 1
            Lighting.Blue = 1
            Lighting.Ambient = 1
            WeatherManager.Light = 1
            Lighting.Flash("LightningStrike", 28)
            Trigger.AfterDelay(29, function()
                Lighting.Ambient = 1
            end)
        end)
    end
end

DinoMission.Colours = { "Red", "Yellow", "Blue" }
DinoMission.rainbowTimeOver = false

--- Rainbow light effect
function DinoMission.RainbowLight()
    Lighting.Ambient = Utils.RandomInteger(0, 10)
    if not DinoMission.rainbowTimeOver then
        local colour = Utils.Random(DinoMission.Colours)
        if colour == "Red" then
            Lighting.Red = 1; Lighting.Green = 0; Lighting.Blue = 0
        elseif colour == "Yellow" then
            Lighting.Red = 0; Lighting.Green = 1; Lighting.Blue = 0
        elseif colour == "Blue" then
            Lighting.Red = 0; Lighting.Green = 0; Lighting.Blue = 1
        end
        Trigger.AfterDelay(1, function()
            DinoMission.RainbowLight()
        end)
    end
end

--- Switch camera to burning helicopter
function DinoMission.SwitchView()
    local burningHeli = Actor.Create("tran.husk2", true, { Location = HeliHuskSpawn.Location, Owner = Materia })
    Camera.Position = burningHeli.CenterPosition
end

--- End dino mission and transition to defense
function DinoMission.EndMission()
    Lighting.Flash("LightningStrike", Utils.RandomInteger(30, 20))
    Media.PlaySound("chrotnk1.aud")
    Trigger.AfterDelay(3, function()
        Lighting.Flash("LightningStrike", Utils.RandomInteger(30, 20))
        Media.PlaySound("chrotnk1.aud")
        StartDefendersGame()
        Trigger.AfterDelay(5, function()
            for i = 0, 4 do
                local multi = _G["Multi" .. i]
                if multi and _G["M" .. i .. "True"] and multi.IsLocalPlayer then
                    PlayerManager.SetCamera(multi)
                    break
                end
            end
            Lighting.Flash("LightningStrike", Utils.RandomInteger(30, 20))
            Media.PlaySound("chrotnk1.aud")
        end)
    end)
    Trigger.AfterDelay(DateTime.Seconds(1), function()
        Dinos = false
    end)
    Media.DisplayMessage(
        "The dinos can be built by clicking on the egg, and the large dinos require a service depot and radar to be built.",
        "Materia", TimerColor)
end

--- Set up all dino-related triggers (footprints, capture, egg, herbivore reactions)
function DinoMission.SetDinoTriggers()
    -- Camera trigger
    Trigger.OnEnteredFootprint({ CPos.New(118, 67), CPos.New(118, 68), CPos.New(118, 69), CPos.New(118, 70) },
        function(a, id)
            if a.Owner ~= Herbivores and a.Owner ~= Carnivores and Dinos then
                Trigger.RemoveFootprintTrigger(id)
                local spots = { camspot1, camspot2, camspot3, camspot4 }
                for _, spot in ipairs(spots) do
                    Actor.Create("camera", true, { Location = spot.Location, Owner = a.Owner })
                end
            end
        end)

    -- Stego egg trigger
    Trigger.OnEnteredFootprint(
        { CPos.New(98, 98), CPos.New(98, 99), CPos.New(98, 100), CPos.New(109, 96), CPos.New(109, 97),
          CPos.New(109, 98), CPos.New(109, 99), CPos.New(109, 100) },
        function(a, id)
            if a.Owner ~= Herbivores and a.Owner ~= Carnivores and Dinos then
                Trigger.RemoveFootprintTrigger(id)
                local actors = Herbivores.GetActors()
                for _, v in pairs(actors) do
                    if v.Type == DinoActions.stegoUnit and DinoActions.stegoCount > 0 then
                        v.Stop()
                        v.Stance = "AttackAnything"
                        v.AttackMove(stegosaurusway1.Location)
                        DinoActions.stegoCount = DinoActions.stegoCount - 1
                    end
                end
            end
        end)

    -- Tricera egg trigger
    Trigger.OnEnteredFootprint({ CPos.New(96, 53), CPos.New(96, 54), CPos.New(96, 55) },
        function(a, id)
            if a.Owner ~= Herbivores and a.Owner ~= Carnivores and Dinos then
                Trigger.RemoveFootprintTrigger(id)
                local actors = Herbivores.GetActors()
                for _, v in pairs(actors) do
                    if v.Type == DinoActions.triceraUnit and DinoActions.triceraCount > 0 then
                        v.Stop()
                        v.Stance = "AttackAnything"
                        v.AttackMove(triceratopsway1.Location)
                        DinoActions.triceraCount = DinoActions.triceraCount - 1
                    end
                end
            end
        end)

    -- Allosaurus egg trigger
    Trigger.OnEnteredFootprint({ CPos.New(138, 97), CPos.New(138, 98), CPos.New(138, 99), CPos.New(138, 100) },
        function(a, id)
            if a.Owner ~= Herbivores and a.Owner ~= Carnivores and Dinos
                and Difficulty.Level ~= "easy" and not DinoActions.allosaurusTriggered then
                DinoActions.allosaurusTriggered = true
                Trigger.RemoveFootprintTrigger(id)
                DinoActions.AlloAttack()
            end
        end)

    -- Parasaur attack trigger
    Trigger.OnEnteredFootprint({ CPos.New(87, 67), CPos.New(87, 68) }, function(a, id)
        if a.Owner ~= Herbivores and a.Owner ~= Carnivores and Dinos then
            Trigger.RemoveFootprintTrigger(id)
            local actors = Herbivores.GetActors()
            for _, v in pairs(actors) do
                if v.Type == "parasaur" or v.Type == "parasaurlg" or v.Type == "parasaursm" then
                    v.Stance = "AttackAnything"
                end
            end
        end
    end)

    -- Gallimus north trigger
    Trigger.OnEnteredFootprint({ CPos.New(141, 38), CPos.New(141, 39), CPos.New(141, 40) },
        function(a, id)
            if a.Owner ~= Herbivores and a.Owner ~= Carnivores and Dinos
                and not DinoActions.northGallimusTriggered then
                DinoActions.northGallimusTriggered = true
                Trigger.RemoveFootprintTrigger(id)
                DinoActions.GallimusNorthIncome()
            end
        end)

    -- Brachiosaurus remover
    Trigger.OnEnteredFootprint({ brachioway10.Location }, function(a, id)
        if Dinos then a.Destroy() end
    end)

    -- Herbivore attacked triggers
    local herbActors = Herbivores.GetActors()
    for _, v in pairs(herbActors) do
        if v.Type == "stegosaur" or v.Type == "stegosaursm" or v.Type == "stegosaurlg"
            or v.Type == "triceratops" or v.Type == "triceratopssm" or v.Type == "triceratopslg" then
            Trigger.OnDamaged(v, function(unit)
                if unit.Health < unit.MaxHealth * 5 / 6 and Difficulty.Level ~= "easy" then
                    unit.Stance = "AttackAnything"
                end
            end)
        end
    end

    -- Egg collection triggers
    local eggSets = {
        { "gallimusegg", gallimusegg1, gallimusegg2, gallimusegg3, DinoActions.GallimusIncome },
        { "triceratopsegg", triceratopsegg1, triceratopsegg2, triceratopsegg3, DinoActions.TriceratopsComeHome },
        { "parasauregg", parasauregg1, parasauregg2, parasauregg3, DinoActions.ParasaurusComeHome },
        { "stegosaurusegg", stegosaurusegg1, stegosaurusegg2, stegosaurusegg3, DinoActions.StegosaurusComeHome },
        { "brachiosaurusegg", brachiosaurusegg1, brachiosaurusegg2, brachiosaurusegg4, DinoActions.BrachiosaurusGetAngry },
        { "trexegg", trexegg1, trexegg2, trexegg3, DinoActions.TrexComeHome },
    }

    for _, eggSet in ipairs(eggSets) do
        local eggType, eggs, callback = eggSet[1], { eggSet[2], eggSet[3], eggSet[4] }, eggSet[5]
        Trigger.OnAllKilledOrCaptured(eggs, callback)

        for _, egg in ipairs(eggs) do
            Trigger.OnCapture(egg, function()
                if eggType == "triceratopsegg" or eggType == "stegosaurusegg" then
                    if eggType == "triceratopsegg" then DinoActions.TrexAttack()
                    else DinoActions.AlloAttack() end
                end
                DinoActions.TeleportEgg(egg, egg.Owner)
                egg.Destroy()
            end)
        end
    end
end

return DinoMission
