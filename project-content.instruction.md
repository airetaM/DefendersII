# Project Documentation Template

This file defines the structure and standards for project documentation.
Use this as a reference when creating or updating documentation for game mod projects.

---

## Documentation Sections

### 1. Overview
Brief description of the project, its purpose, and the game/mod it belongs to.

### 2. Project Structure
Directory tree showing the layout of source code, assets, and configuration files.

### 3. Architecture
High-level description of the code architecture, including module dependencies and data flow.

### 4. Modules
One subsection per source module, describing:
- Purpose and responsibility
- Key functions and their signatures
- Dependencies on other modules
- Global state managed by the module

### 5. Configuration
Description of YAML configuration files and their roles.

### 6. Gameplay Mechanics
Explanation of how the mission works from a player's perspective.

### 7. Lobby Options
Table of all lobby-configurable settings and their effects.

### 8. Asset Inventory
Categorized listing of all assets (audio, sprites, palettes).

### 9. API Reference
Quick-reference table of all globally accessible functions and variables.

---

## Formatting Standards
- Use Markdown with ATX-style headers (`#`, `##`, `###`)
- Code blocks use triple backticks with language tag (` ```lua `)
- Tables use standard Markdown table syntax
- File paths use backticks
- Function names use backticks with parentheses: `FunctionName()`
