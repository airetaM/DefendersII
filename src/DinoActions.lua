-- Dinosaur mission actions: spawning, movement, egg handling, combat triggers

local DinoActions = {}

-- Dino spawn counts and types (set by difficulty)
DinoActions.gallimusCount = 1
DinoActions.gallimusCount2 = 0
DinoActions.gallimusUnit = "gallimussm"
DinoActions.stegoCount = 1
DinoActions.stegoUnit = "stegosaursm"
DinoActions.triceraCount = 1
DinoActions.triceraUnit = "triceratopssm"
DinoActions.alloCount = 1
DinoActions.alloUnit = "allosaurussm"

-- Brachiosaurus settings
DinoActions.brachioDelayTimeMin = 10
DinoActions.brachioDelayTimeMax = 20
DinoActions.brachioUnits = { "brachiosaurus", "brachiosaurus", "brachiosauruslg", "brachiosauruslg", "brachiosaurussm" }

-- Movement tracking
DinoActions.northGallimusTriggered = false
DinoActions.allosaurusTriggered = false
DinoActions.trexAttacked = false
DinoActions.StegoAlert = false
DinoActions.TriceraAlert = false
DinoActions.stegoCount2 = 0
DinoActions.triceraCount2 = 0
DinoActions.stegosSouth = true
DinoActions.triceratopsNorth = true

-- Egg teleportation offset
DinoActions.horizontalOffset = 0
DinoActions.verticalOffset = 0

--- Teleport a captured egg to the capturing player's base area
function DinoActions.TeleportEgg(egg, owner)
    if not Dinos then return end

    local eggPosition = CPos.New(15, 33)
    if owner == Multi0 then eggPosition = CPos.New(16, 23) + CVec.New(DinoActions.horizontalOffset, DinoActions.verticalOffset)
    elseif owner == Multi1 then eggPosition = CPos.New(16, 36) + CVec.New(DinoActions.horizontalOffset, DinoActions.verticalOffset)
    elseif owner == Multi2 then eggPosition = CPos.New(16, 44) + CVec.New(DinoActions.horizontalOffset, DinoActions.verticalOffset)
    elseif owner == Multi3 then eggPosition = CPos.New(16, 64) + CVec.New(DinoActions.horizontalOffset, DinoActions.verticalOffset)
    elseif owner == Multi4 then eggPosition = CPos.New(16, 87) + CVec.New(DinoActions.horizontalOffset, DinoActions.verticalOffset)
    end

    Actor.Create(egg.Type, true, { Location = eggPosition, Owner = owner })
    DinoActions.horizontalOffset = DinoActions.horizontalOffset + 2
    if DinoActions.horizontalOffset > 10 then
        DinoActions.horizontalOffset = 0
        DinoActions.verticalOffset = DinoActions.verticalOffset + 2
    end
end

--- Gallimus income (from south eggs)
function DinoActions.GallimusIncome()
    if not Dinos then return end
    local newGallimus = Actor.Create(DinoActions.gallimusUnit, true, { Location = gallimusway1.Location, Owner = Carnivores })
    local path = { gallimusway2.Location, gallimusway3.Location, gallimusway4.Location, gallimusway5.Location }
    Utils.GroupPatrol({ newGallimus }, path, DateTime.Seconds(0))
    DinoActions.gallimusCount = DinoActions.gallimusCount - 1
    if DinoActions.gallimusCount > 0 then
        Trigger.AfterDelay(DateTime.Seconds(1), function()
            DinoActions.GallimusIncome()
        end)
    end
end

--- Gallimus income from north (triggered)
function DinoActions.GallimusNorthIncome()
    if not Dinos or Difficulty.Level == "easy" then return end
    local newGallimus = Actor.Create(DinoActions.gallimusUnit, true, { Location = gallimusNorthway1.Location, Owner = Carnivores })
    local path = { gallimusNorthway2.Location, gallimusNorthway3.Location }
    Utils.GroupPatrol({ newGallimus }, path, DateTime.Seconds(0))
    DinoActions.gallimusCount2 = DinoActions.gallimusCount2 - 1
    if DinoActions.gallimusCount2 > 0 then
        Trigger.AfterDelay(DateTime.Seconds(1), function()
            DinoActions.GallimusNorthIncome()
        end)
    end
end

--- Brachiosaurus continuous income
function DinoActions.BrachioIncome()
    if not Dinos then return end
    local path = { brachioway1.Location, brachioway2.Location, brachioway3.Location, brachioway4.Location,
        brachioway8.Location, brachioway9.Location, brachioway10.Location }
    local randomUnit = Utils.Random(DinoActions.brachioUnits)
    local brachio = Actor.Create(randomUnit, true, { Location = enemyway4.Location, Owner = Herbivores })
    brachio.Stance = "ReturnFire"
    Utils.MovePatrol({ brachio }, path, DateTime.Seconds(0))
    Trigger.AfterDelay(1, function()
        Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(DinoActions.brachioDelayTimeMin, DinoActions.brachioDelayTimeMax)), function()
            DinoActions.BrachioIncome()
        end)
    end)
end

--- Parasaurus movement command
function DinoActions.ParasaurusMove()
    local actors = Herbivores.GetActors()
    for _, v in pairs(actors) do
        if v.Type == "parasaur" or v.Type == "parasaurlg" or v.Type == "parasaursm" then
            v.Move(parasaurMoveSpot.Location + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3)))
        end
    end
end

-- Dino home-coming functions (when all eggs of a type are captured/killed)
function DinoActions.TriceratopsComeHome()
    if not Dinos or Difficulty.Level == "easy" then return end
    DinoActions.TriceraAlert = true
    local actors = Herbivores.GetActors()
    for _, v in pairs(actors) do
        if v.Type == "triceratops" or v.Type == "triceratopssm" or v.Type == "triceratopslg" then
            v.Stance = "AttackAnything"
            v.AttackMove(triceratopsway1.Location)
        end
    end
end

function DinoActions.ParasaurusComeHome()
    if not Dinos or Difficulty.Level == "easy" then return end
    local actors = Herbivores.GetActors()
    for _, v in pairs(actors) do
        if v.Type == "parasaur" or v.Type == "parasaurlg" or v.Type == "parasaursm" then
            v.Stance = "AttackAnything"
            v.AttackMove(parasaurusway1.Location)
        end
    end
end

function DinoActions.StegosaurusComeHome()
    if not Dinos or Difficulty.Level == "easy" then return end
    DinoActions.StegoAlert = true
    local actors = Herbivores.GetActors()
    for _, v in pairs(actors) do
        if v.Type == "stegosaur" or v.Type == "stegosaursm" or v.Type == "stegosaurlg" then
            v.Stance = "AttackAnything"
            v.AttackMove(stegosaurusway1.Location)
        end
    end
end

function DinoActions.BrachiosaurusGetAngry()
    if not Dinos or Difficulty.Level == "easy" then return end
    local actors = Herbivores.GetActors()
    for _, v in pairs(actors) do
        if v.Type == "brachiosaurus" or v.Type == "brachiosauruslg" or v.Type == "brachiosaurussm" then
            v.Stance = "AttackAnything"
        end
    end
    local angryBrach = Actor.Create("brachiosauruslg", true, { Location = enemyway4.Location, Owner = Herbivores })
    angryBrach.AttackMove(brachioAttackWay.Location)
end

function DinoActions.TrexComeHome()
    if not Dinos or Difficulty.Level == "easy" then return end
    local actors = Carnivores.GetActors()
    for _, v in pairs(actors) do
        if v.Type == "trex" or v.Type == "trexlg" or v.Type == "trexsm" then
            v.Stance = "AttackAnything"
            v.Move(trexway1.Location)
        end
    end
end

--- Trex triggered attack
function DinoActions.TrexAttack()
    if not Dinos or Difficulty.Level == "easy" or DinoActions.trexAttacked then return end
    local trexMoves = { trexMove1, southMove1, southMove2, southMove3, southMove4, southMove5,
        northMove1, northMove2, northMove3, northMove4, northMove5 }
    local randomMove = Utils.Random(trexMoves)
    DinoActions.trexAttacked = true
    local actors = Carnivores.GetActors()
    for _, v in pairs(actors) do
        if v.Type == "tyrex" or v.Type == "tyrexlg" then
            v.Move(randomMove.Location)
        end
    end
end

--- Allosaurus triggered attack
function DinoActions.AlloAttack()
    if not Dinos or Difficulty.Level == "easy" then return end
    local newAllo = Actor.Create(DinoActions.alloUnit, true, { Location = alloWay1.Location, Owner = Carnivores })
    local path = { gallimusway2.Location, gallimusway5.Location, alloWay2.Location, camspot2.Location }
    Utils.GroupPatrol({ newAllo }, path, DateTime.Seconds(15))
    DinoActions.alloCount = DinoActions.alloCount - 1
    if DinoActions.alloCount > 0 then
        Trigger.AfterDelay(DateTime.Seconds(3), function()
            DinoActions.AlloAttack()
        end)
    end
end

--- Load difficulty-dependent dino spawn settings
function DinoActions.LoadDifficultyRules()
    if Difficulty.Level == "easy" then
        playerStartingUnits = {
            germany = { "e7.mission", "medi", "e1", "e1", "e3", "e3", "e3", "e6", "e6" },
            france = { "e7.mission", "medi", "medi", "e1", "e1", "e3", "e3", "e3", "e6" },
            england = { "e7.mission", "medi", "e1", "e1", "e1", "e3", "e3", "e3", "e3", "e6" },
            ukraine = { "volk", "e1", "e1", "e1", "e2", "e2", "e2", "e3", "e3", "e3", "e6" },
            russia = { "volk", "e1", "e1", "e2", "shok", "shok", "shok", "e6" },
        }
        DinoActions.brachioDelayTimeMin = 10
        DinoActions.brachioDelayTimeMax = 20
        DinoActions.gallimusCount = 1; DinoActions.gallimusUnit = "gallimussm"
        DinoActions.stegoCount = 1; DinoActions.stegoUnit = "stegosaursm"
        DinoActions.triceraCount = 1; DinoActions.triceraUnit = "triceratopssm"
        DinoActions.alloCount = 1; DinoActions.alloUnit = "allosaurussm"
    elseif Difficulty.Level == "normal" then
        playerStartingUnits = {
            germany = { "e7.mission", "medi", "e1", "e1", "e3", "e3", "e6", "e6" },
            france = { "e7.mission", "medi", "medi", "e1", "e1", "e3", "e3", "e6" },
            england = { "e7.mission", "medi", "e1", "e1", "e1", "e3", "e3", "e3", "e6" },
            ukraine = { "volk", "e1", "e1", "e2", "e2", "e2", "e3", "e3", "e6", "e6" },
            russia = { "volk", "e1", "e1", "e2", "shok", "shok", "e6" },
        }
        DinoActions.brachioDelayTimeMin = 4; DinoActions.brachioDelayTimeMax = 15
        DinoActions.gallimusCount = 2; DinoActions.gallimusCount2 = 2; DinoActions.gallimusUnit = "gallimus"
        DinoActions.stegoCount = 2; DinoActions.stegoUnit = "stegosaur"
        DinoActions.triceraCount = 2; DinoActions.triceraUnit = "triceratops"
        DinoActions.alloCount = 2; DinoActions.alloUnit = "allosaurus"
    elseif Difficulty.Level == "hard" then
        playerStartingUnits = {
            germany = { "e7.mission", "medi", "e1", "e3", "e6", "e6" },
            france = { "e7.mission", "medi", "medi", "e1", "e3", "e6" },
            england = { "e7.mission", "medi", "e1", "e1", "e3", "e3", "e6" },
            ukraine = { "volk", "e1", "e1", "e2", "e2", "e3", "e3", "e6" },
            russia = { "volk", "e1", "e2", "shok", "e6" },
        }
        DinoActions.brachioDelayTimeMin = 3; DinoActions.brachioDelayTimeMax = 10
        DinoActions.gallimusCount = 3; DinoActions.gallimusCount2 = 3; DinoActions.gallimusUnit = "gallimuslg"
        DinoActions.stegoCount = 3; DinoActions.stegoUnit = "stegosaurlg"
        DinoActions.triceraCount = 3; DinoActions.triceraUnit = "triceratopslg"
        DinoActions.alloCount = 3; DinoActions.alloUnit = "allosauruslg"
    end
end

--- Stegosaurus autonomous movement
function DinoActions.SetStegosaurusMove()
    if not Dinos or DinoActions.StegoAlert then return end
    if DinoActions.stegoCount2 >= 2 then DinoActions.stegosSouth = false end
    if DinoActions.stegoCount2 >= 5 then DinoActions.stegosSouth = true end
    local movePool = DinoActions.stegosSouth and { southMove1, southMove2, southMove3, southMove4, southMove5 }
        or { northMove1, northMove2, northMove3, northMove4, northMove5 }
    local randomMove = Utils.Random(movePool)
    Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(45, 100)), function()
        local actors = Herbivores.GetActors()
        for _, v in pairs(actors) do
            if v.Type == "stegosaur" or v.Type == "stegosaursm" or v.Type == "stegosaurlg" then
                v.Move(randomMove.Location + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3)))
            end
        end
        DinoActions.stegoCount2 = DinoActions.stegoCount2 + 1
        DinoActions.SetStegosaurusMove()
    end)
end

--- Triceratops autonomous movement
function DinoActions.SetTriceratopsMove()
    if not Dinos or DinoActions.TriceraAlert then return end
    if DinoActions.triceraCount2 >= 3 then DinoActions.triceratopsNorth = false end
    if DinoActions.triceraCount2 >= 6 then DinoActions.triceratopsNorth = true end
    local movePool = DinoActions.triceratopsNorth and { northMove1, northMove2, northMove3, northMove4, northMove5 }
        or { southMove1, southMove2, southMove3, southMove4, southMove5 }
    local randomMove = Utils.Random(movePool)
    Trigger.AfterDelay(DateTime.Seconds(Utils.RandomInteger(30, 80)), function()
        local actors = Herbivores.GetActors()
        for _, v in pairs(actors) do
            if v.Type == "triceratops" or v.Type == "triceratopssm" or v.Type == "triceratopslg" then
                v.Move(randomMove.Location + CVec.New(Utils.RandomInteger(-3, 3), Utils.RandomInteger(-3, 3)))
            end
        end
        DinoActions.triceraCount2 = DinoActions.triceraCount2 + 1
        DinoActions.SetTriceratopsMove()
    end)
end

--- Spawn random dinosaurs with eggs after chronoshift
function DinoActions.SpawnRandomDinos()
    local allDinos = { "gallimus", "allosaurus", "triceratops", "stegosaur", "brachiosaurus", "parasaur", "tyrex" }
    local randomDino = Utils.Random(allDinos)

    -- Spawn 3 eggs with capture triggers
    local function spawnEggs(eggType)
        local spawns = { randomEggSpawn1, randomEggSpawn2, randomEggSpawn3 }
        for _, spawn in ipairs(spawns) do
            local egg = Actor.Create(eggType .. "egg", true, { Location = spawn.Location, Owner = Neutral })
            Trigger.OnCapture(egg, function()
                DinoActions.TeleportEgg(egg, egg.Owner)
                egg.Destroy()
            end)
        end
    end

    -- Spawn units at random location
    local function spawnUnit(unitType, stance)
        local unit = Actor.Create(unitType, true, {
            Location = randomUnitSpawn.Location + CVec.New(Utils.RandomInteger(-4, 4), Utils.RandomInteger(-4, 4)),
            Owner = Carnivores
        })
        if stance then unit.Stance = stance end
        if stance == "ReturnFire" then
            Trigger.OnDamaged(unit, function(u)
                if u.Health < u.MaxHealth * 5 / 6 and Difficulty.Level ~= "easy" then
                    u.Stance = "AttackAnything"
                end
            end)
        end
        unit.Scatter()
        return unit
    end

    spawnEggs(randomDino)

    if randomDino == "gallimus" then
        spawnUnit("gallimus"); spawnUnit("gallimuslg"); spawnUnit("gallimus")
        spawnUnit("gallimuslg"); spawnUnit("gallimussm"); spawnUnit("gallimussm")
    elseif randomDino == "allosaurus" then
        spawnUnit("allosaurus"); spawnUnit("allosauruslg"); spawnUnit("allosaurussm")
    elseif randomDino == "triceratops" then
        spawnUnit("triceratops", "ReturnFire"); spawnUnit("triceratopslg", "ReturnFire")
        spawnUnit("triceratopssm", "ReturnFire")
    elseif randomDino == "stegosaur" then
        spawnUnit("stegosaur", "ReturnFire"); spawnUnit("stegosaurlg", "ReturnFire")
        spawnUnit("stegosaursm", "ReturnFire")
    elseif randomDino == "brachiosaurus" then
        spawnUnit("brachiosaurus", "ReturnFire"); spawnUnit("brachiosauruslg", "ReturnFire")
        spawnUnit("brachiosaurussm", "ReturnFire")
    elseif randomDino == "parasaur" then
        spawnUnit("parasaur"); spawnUnit("parasaurlg"); spawnUnit("parasaursm")
    elseif randomDino == "tyrex" then
        spawnUnit("tyrex"); spawnUnit("tyrexlg"); spawnUnit("tyrexsm")
    end
end

return DinoActions
