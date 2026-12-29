# Project Context — Roube um Memezito

Last updated: 2026-12-29

## Product goal
Build an original Roblox multiplayer collection/tycoon/stealing game inspired by the broad gameplay loop of Steal a Brainrot. Use original creature concepts, names, map layout, UI, and visual identity. The project is developed as text-based Luau source and assembled with Rojo so that scripts can be edited, versioned, reviewed, and installed automatically.

## User workflow and preferences
- Target platform is Roblox; the deliverable must be a real Roblox Studio place, not a web mock-up.
- User uses Windows and PowerShell.
- Prefer one-command setup/build workflows and exact PowerShell commands.
- Keep all source, project configuration, setup scripts, and development notes in this GitHub repository.
- Preserve context in this file when making meaningful architecture, gameplay, testing, or publishing decisions.
- Do not claim the game has been tested in Roblox Studio unless an actual Studio playtest has been performed.
- Distinguish local source/build success from published Roblox experience state. A generated-at-runtime world may look empty in Studio edit mode; the server script must execute in Play mode or a live server.

## Repository and toolchain
- Repository: https://github.com/Dardrilkael/roubeUmMemezito
- Toolchain: Rojo 7.8.1 pinned through Rokit; Roblox Studio plugin for Rojo.
- Project mapping: `default.project.json`.
- Windows setup entry point: `setup.ps1`.
- Build output: `RoubeUmMemezito.rbxlx` (generated locally; should not be committed unless specifically useful).
- Main server script maps to `ServerScriptService`.
- HUD LocalScript maps to `StarterPlayer/StarterPlayerScripts`.

## Current implementation scope
The starter implementation is intended to include:
- Eight automatically assigned player bases.
- A central conveyor belt that continuously spawns meme creatures with weighted rarity.
- ProximityPrompt purchase from the belt.
- Passive cash generation based on the creature collection.
- ProximityPrompt stealing from another player's base.
- Temporary base shield with duration and cooldown.
- Eight storage slots per base.
- Rebirth, cash reset, and permanent income multiplier.
- HUD showing cash, rebirth count, notifications, and rebirth action.
- DataStore persistence for cash, rebirths, and owned creature IDs.
- Procedural creation of arena, conveyor, signs, bases, pads, barriers, and creature models; no external assets required for the starter map.

## Initial creature catalog / balancing baseline
| Creature | Price | Income/sec | Rarity |
|---|---:|---:|---|
| Capivara Cósmica | 50 | 1 | Common |
| Sapo DJ | 140 | 3 | Uncommon |
| Galo Neon | 350 | 9 | Rare |
| Polvo de Chinelo | 950 | 28 | Epic |
| Pão de Queijo Galáctico | 2,800 | 90 | Legendary |
| Dragão do Wi-Fi | 8,500 | 280 | Mythic |

Treat these values as a starting baseline, not immutable balancing decisions.

## Important incident: empty world / server syntax failure
The first generated ZIP had this malformed first-line Lua comment in `src/server/Main.server.lua`:
```lua
--[[]]
```
That does not correctly open a Lua long comment and produces a syntax error before any map-generation code runs. The corrected file must start with:
```lua
--[[
```
A fixed archive was created as `BrainrotHeistRoblox-FIXED.zip`. Its README explicitly calls out the correction. This explains why the initial published experience could show only an empty world: the entire map is created dynamically by the server script, so if the script fails at parse time, there is no generated map.

When diagnosing an empty place:
1. Verify the correct `Main.server.lua` is installed in `ServerScriptService`.
2. Confirm the first comment begins with `--[[`, not `--[[]]`.
3. Start a real Play/server session; edit mode does not execute the server script.
4. Open View → Output and inspect the first red server error.
5. Check that the generated `MemezitoWorld` folder appears under Workspace.
6. Rebuild using Rojo and republish the corrected place file; publishing the source folder alone does not update the online experience.

## Persistence / publishing setup
- Publish the place from Studio.
- For Studio DataStore testing, enable Game Settings → Security → Enable Studio Access to API Services.
- Public access and tester access are configured separately in Creator Dashboard.
- A successful local Rojo build does not publish the experience or change audience permissions.

## Testing checklist
- [ ] Static validation: project mapping and required source files are present.
- [ ] Rojo build produces `RoubeUmMemezito.rbxlx`.
- [ ] In Studio Play mode, Output contains no server/client syntax or runtime errors.
- [ ] Workspace contains `MemezitoWorld`.
- [ ] Player is assigned one of eight bases and teleported to its spawn.
- [ ] Conveyor spawns creatures continuously.
- [ ] Purchase deducts correct cash and moves a creature to the player's base.
- [ ] Passive income increments once per second.
- [ ] Stealing transfers ownership and creature model correctly.
- [ ] Shield blocks theft while active and respects cooldown.
- [ ] Rebirth works only when affordable.
- [ ] Multiplayer test with at least two players.
- [ ] DataStore tested with API access enabled.
- [ ] Corrected build is republished and live link is checked.

## Development guardrails
- All purchases, income, theft, shields, rebirth validation, and persistence must be server-authoritative.
- Never trust client-supplied cash, ownership, price, or creature IDs without server validation.
- Use RemoteEvents only for requests/notifications; validate every request server-side.
- Keep procedural parts/model counts and Heartbeat work under control. Avoid per-frame expensive scans.
- Handle DataStore failures with pcall and sensible defaults; don't prevent world creation if persistence is unavailable.
- Do not make the player experience dependent on Studio-only services.
- Keep scripts and docs in English or Portuguese consistently; player-facing copy currently uses Brazilian Portuguese.

## Current status and next actions
1. Commit the corrected project configuration and complete source files into this repository.
2. Verify the syntax and Rojo build.
3. Run a Studio Play test and fix the first Output error before adding features.
4. Confirm the online experience uses the corrected place version; then retest via its public URL.
5. Improve visuals, gameplay feedback, mobile UI, balancing, and multiplayer edge cases only after the base loop works.

## Conversation history summary
- User asked for a Roblox game inspired by Steal a Brainrot; project named Roube Um Memezito.
- Initial deliverables were ZIP and PowerShell setup script intended to automate extraction, tool installation, Rojo build, and opening Studio.
- User published the experience but found only an empty world.
- Investigation found the malformed opening comment in the old server script; a corrected archive is available.
- User supplied this repository URL specifically as the canonical place to save project source and retain development context. Continue work from this repository and update this document with important changes.
