# Defenders II: Dinoland [BI-4.4]

> A cooperative survival mission for OpenRA Red Alert — two-phase gameplay with dinosaurs, four enemy factions, monsters, and giant ants.

[![Mod](https://img.shields.io/badge/mod-OpenRA%20Red%20Alert-red)](https://www.openra.net/)
[![Map](https://img.shields.io/badge/map-152%C3%97102-blue)](./map.yaml)
[![Players](https://img.shields.io/badge/players-1%E2%80%935-green)](./map.yaml)
[![Lines](https://img.shields.io/badge/code-4%2C016%20lines%20Lua-orange)](./src/)

---

## Overview

Defenders II: Dinoland is a two-phase cooperative mission for 1–5 players. First, survive a dinosaur-infested island to collect rare eggs. Then, defend your base against escalating waves from four enemy factions, monsters, and giant ants.

| Phase 1 | Phase 2 |
|----------|----------|
| Chronoshift to dino island | Base defense against 4 factions |
| Capture dinosaur eggs | Destroy all enemy buildings |
| Avoid hostile dinosaurs | Survive special attacks |
| Time-limited (5–12 min) | Win by total destruction |

---

## Quick Start

1. Install [OpenRA](https://www.openra.net/download/) (Red Alert mod)
2. Copy this folder to your OpenRA maps directory:
   - **Windows:** `%APPDATA%\OpenRA\maps\ra\`
   - **macOS:** `~/Library/Application Support/OpenRA/maps/ra/`
   - **Linux:** `~/.config/openra/maps/ra/`
3. Launch OpenRA → **Multiplayer** → **Create Game** → select **Defenders II dinoland**
4. Configure lobby options and invite friends

---

## Lobby Options

| Option | Values | Default |
|--------|--------|---------|
| **Difficulty** | `easy` / `normal` / `hard` | `normal` |
| **Season** | `spring` / `summer` / `fall` / `winter` / `defmode` / `noweather` | `summer` |
| **Allied Amount** | `0%`–`100%` | `100%` |
| **Soviet Amount** | `0%`–`100%` | `100%` |
| **Monster Amount** | `0%`–`100%` | `100%` |
| **Dino Amount** | `0%`–`100%` | `100%` |
| **Dino Time** | `5`–`12` min | `8` |

---

## Project Structure

```
├── Defend.lua                    # Entry point (761 lines)
├── README.md
├── project-content.instruction.md
├── map.yaml / map.bin / map.png  # OpenRA map files
│
├── src/                          # 12 Lua modules (3,255 lines)
│   ├── Utils.lua                 # Shared helpers & AI triggers
│   ├── Difficulty.lua            # Difficulty configuration
│   ├── WaveManager.lua           # Wave spawning control
│   ├── EnemySpawner.lua          # 7-faction unit income (743 lines)
│   ├── EnemyBaseBuilder.lua      # Programmatic base construction
│   ├── SpecialAttacks.lua        # 12 special attack types
│   ├── DinoMission.lua           # Dino phase setup & chronoshift
│   ├── DinoActions.lua           # Dino AI & egg mechanics
│   ├── PlayerManager.lua         # Players, objectives, win/loss
│   ├── WeatherManager.lua        # Seasons, day/night, thunder
│   ├── FlagManager.lua           # Oil derrick capture
│   └── MusicManager.lua          # Track rotation
│
├── assets/                       # 223 files (123 audios, 90 sprites, 10 palettes)
├── docs/                         # Full documentation
└── *.yaml                        # 22 OpenRA config files
```

---

## Features

- **Two-phase gameplay** — Dino egg hunt → base defense
- **7 dinosaur types** — Gallimus, Allosaurus, Triceratops, Stegosaurus, Brachiosaurus, Parasaur, T-Rex
- **4 enemy factions** — Allies, Soviets, GDI, Nod with escalating unit waves
- **Monster faction** — Imps, Revenants, Mancubi, Pinkies, UFOs, Tripods, MechWarriors
- **Giant ant faction** — Scout, warrior, fire, toxic, electric, and lava ants
- **12 special attacks** — Nukes, chronotanks, iron curtain, paradrops, stealth Tanya, demo trucks
- **Dynamic weather** — 12-month seasonal cycle with day/night, RGB lighting, thunderstorms, tree changes
- **5-lane defense** — One enemy base per active player, procedurally built
- **Oil derrick capture** — CTF-style flag proximity system
- **Music rotation** — 3-track shuffle with no-repeat logic

---

## Documentation

Full architecture, module API reference, gameplay mechanics, and asset inventory in **[docs/project-documentation.md](./docs/project-documentation.md)**.

---

## Author

**Materia** — map design, scripting, and custom assets.

---

## License

Custom assets and scripts © Materia. Distributed for use with OpenRA.
