# Roube um Memezito

An original Roblox collection / tycoon / creature-stealing game, built with Luau and Rojo.

The project creates its map and gameplay objects from server-side code. No external models are required for the starter version.

## Current status

- The corrected project source is stored in this repository.
- The original ZIP had a malformed opening Lua comment in `Main.server.lua` (`--[[]]`), which caused a syntax error before world creation. The corrected script starts with `--[[`.
- The corrected source still needs an in-Studio playtest before it should be treated as fully verified.
- See [PROJECT_CONTEXT.md](docs/PROJECT_CONTEXT.md) for architecture, decisions, known issues, and continuation notes.

## Features

- Eight player bases, assigned automatically.
- A central conveyor that continuously spawns collectible meme creatures.
- Creature purchase through server-validated ProximityPrompts.
- Passive income from owned creatures.
- Creature stealing between player bases.
- Temporary base shields with cooldowns.
- Eight collection slots per base.
- Rebirth progression and income multipliers.
- HUD for cash, rebirths, notifications, and rebirth action.
- DataStore persistence for cash, rebirths, and creature collections.
- Procedurally generated map, bases, creatures, and signs.

## Requirements

- Windows
- Roblox Studio
- [Rokit](https://github.com/rojo-rbx/rokit)
- Rojo 7.8.1 (pinned in `rokit.toml`)

## Build and open

From the repository root in PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.setup.ps1
```

The setup script installs Rokit if necessary, installs the pinned Rojo version and Studio plugin, builds `RoubeUmMemezito.rbxlx`, and opens it in Roblox Studio.

For a manual build:

```powershell
rokit install
rojo plugin install
rojo build -o RoubeUmMemezito.rbxlx
```

Open the resulting `.rbxlx` in Roblox Studio and press **Play**. The server script creates the world at runtime.

## Project structure

```text
.
├── default.project.json
├── rokit.toml
├── setup.ps1
├── src/
│   ├── client/
│   │   └── HUD.client.lua
│   └── server/
│       └── Main.server.lua
└── docs/
    └── PROJECT_CONTEXT.md
```

## DataStore setup

For persistence in Studio, publish the experience and enable **Game Settings → Security → Enable Studio Access to API Services**. Without this setting, gameplay can still be tested, but DataStore writes may fail.

## Multiplayer testing

In Roblox Studio, use the **Test** tab and start a server with at least two players to test stealing, shields, and ownership checks.

## Controls

- Approach a creature on the conveyor and use its purchase prompt.
- Approach a creature in another player's base and hold its steal prompt.
- Use the prompt next to your base to activate its shield.
- Use the **RENASCER** HUD button when you can afford the rebirth cost.

