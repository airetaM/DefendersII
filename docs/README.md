<github href="https://github.com/DanielGibbs/Defenders_II_BI-4.4_dinoland" text="View on GitHub"></github>
<download href="./Defenders_II_BI-4.4_dinoland.zip" text="Download Map"></download>

<highlight title="Personal note" shadow>
A cooperative survival mission built with <skill>Lua</skill> for <skill>OpenRA</skill>. Originally created to push OpenRA's mission scripting beyond simple attack-wave patterns into territory-based two-phase gameplay with dynamic enemy faction AI, weather systems, and procedurally built bases.
</highlight>

Defenders II: Dinoland is a 1–5 player cooperative mission for OpenRA Red Alert. Phase one chronoshifts players to a dinosaur-infested island where they must capture rare eggs while avoiding hostile dinosaurs within a time limit. Phase two shifts to base defense against escalating waves from four enemy factions — Allies, Soviets, GDI, and Nod — plus monsters and giant ants.

## Tech stack

- **Game engine** — <skill>OpenRA</skill> Red Alert mod, custom map format (152×102)
- **Scripting** — 4,000+ lines of <skill>Lua</skill> across 12 source modules
- **AI systems** — Procedural base builder, multi-faction wave manager, 12 special attack types
- **Content** — 223 asset files (audio, sprites, palettes), 22 YAML configuration files

## Key highlights

- **Two-phase gameplay** — Dino egg hunt transitions into full base defense, keeping the match dynamic from start to finish
- **7 dinosaur types** — Gallimus, Allosaurus, Triceratops, Stegosaurus, Brachiosaurus, Parasaur, and T-Rex, each with unique AI behaviour
- **4+2 enemy factions** — Allies, Soviets, GDI, Nod plus monster and giant ant factions with independent income and escalation curves
- **Procedural base building** — Each enemy base is constructed programmatically at runtime, with buildings placed relative to terrain and expansion logic
- **12 special attacks** — Nukes, chronotanks, iron curtain, paradrops, stealth Tanya assassins, demo truck rushes, and more
- **Dynamic weather** — 12-month seasonal cycle with configurable day/night, RGB lighting, thunderstorms, and seasonal tree changes
- **Full lobby configuration** — Difficulty, season, faction amounts, dino time, all adjustable from the in-game lobby

![Map preview](../map.png)

## Notable architecture decisions

The Lua codebase is modular rather than monolithic: `WaveManager` owns spawn timing and escalation, `EnemyBaseBuilder` handles runtime construction, `SpecialAttacks` is a self-contained registry of 12 attack types, and `WeatherManager` drives a full seasonal cycle. The `Difficulty` module scales every subsystem — spawn rates, attack frequencies, dino aggression — from a single configuration point.

## Lobby options

| Option | Range | Default |
|--------|-------|---------|
| Difficulty | easy / normal / hard | normal |
| Season | 6 weather modes | summer |
| Allied / Soviet / Monster / Dino Amount | 0%–100% | 100% |
| Dino Time | 5–12 min | 8 min |
