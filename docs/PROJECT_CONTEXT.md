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
- [x] Initialize the GitHub repository on `main`.
- [x] Commit `README.md`, `default.project.json`, `rokit.toml`, and `.gitignore`.
- [x] Commit the complete server source at `src/server/Main.server.lua`; verified through GitHub fetch that it begins with the corrected `--[[` opener.
- [x] Commit the client HUD at `src/client/HUD.client.lua`.
- [x] Commit the one-command Windows setup/build script at `setup.ps1`.
- [x] Commit this project context document.
- [ ] Run the setup/build on the user's Windows machine and confirm Rojo creates `RoubeUmMemezito.rbxlx`.
- [ ] Open the build in Studio, press Play, inspect Output, and confirm `Workspace/MemezitoWorld` is present.
- [ ] Complete the gameplay and multiplayer test checklist above.
- [ ] Republish the verified place and retest the public Roblox URL.

Latest repository initialization commits include the server source commit `5d19d29`, HUD commit `d1bd4b5`, setup script commit `d130fd1`, and README/runtime guidance commit `0e9cff7`. The latest `main` commit at the time of this update is `52a0e34` (gitignore). GitHub fetches confirmed all expected project files are present. These remote checks confirm repository contents only; they do not constitute a Rojo build or Roblox Studio runtime test.

## Conversation history summary
- User asked for a Roblox game inspired by Steal a Brainrot; project named Roube Um Memezito.
- Initial deliverables were ZIP and PowerShell setup script intended to automate extraction, tool installation, Rojo build, and opening Studio.
- User published the experience but found only an empty world.
- Investigation found the malformed opening comment in the old server script; the initial ZIP was broken before the map could be generated.
- The corrected server source and client HUD, Rojo project mapping, pinned tool version, setup script, README, ignore rules, and this project context are now stored in this repository.
- User explicitly designated this GitHub repository as the canonical source and context location. Continue work from this repository and update this document with important changes.


## Follow-up incident: Rojo build succeeds but published experience remains empty (2026-12-29)

User ran `setup.ps1` successfully from `C:\Users\Gabri\Downloads\roubeUmMemezito`; Rokit installed the pinned Rojo version, the Rojo Studio plugin installation command completed, and Rojo built `RoubeUmMemezito.rbxlx`. User reports that after republishing, the live experience still appears empty.

Important distinction: a successful `rojo build` proves only that the local place file was serialized. It does not prove that the server Script executes or that the intended Roblox cloud experience/place was updated.

Reviewed current `default.project.json`: `src/server/Main.server.lua` maps to `ServerScriptService.Main`; `src/client/HUD.client.lua` maps to `StarterPlayer.StarterPlayerScripts.HUD`. This mapping is structurally correct. ServerScriptService scripts should run when enabled; verify the generated/published instance is a Script and its Enabled property is true.

Changes made for diagnosis:
- Removed eager `DataStoreService:GetDataStore` at server-script top level. DataStore acquisition is now lazy and protected by `pcall`, so persistence setup cannot prevent the map from being generated.
- Added startup prints and `Workspace.MemezitoBootStatus` attribute (`Starting` then `Ready`) in Main.
- Added temporary `src/server/BootDiagnostics.server.lua`, mapped as `ServerScriptService.BootDiagnostics`. It waits 8 seconds, checks for ArenaFloor, Conveyor, and Base_1 through Base_8, and prints PASS if present. If not, it creates a diagnostic platform with a red sign instructing the developer to open F9 → Server and copy the first red error.
- This watchdog is temporary and should be removed after diagnosing the deployment.

Current relevant commit sequence:
- `d59b6fa`: lazy DataStore initialization and Main startup logs.
- `b6db2a6`: add BootDiagnostics watchdog.
- `c2abad8`: map BootDiagnostics in Rojo project.
- `44d6842`: use Neon material for shield barrier rather than the ForceField material enum, to keep Part compatibility straightforward.

Next diagnostic workflow:
1. User must `git pull` in their local checkout before running setup again; setup builds the current local checkout, it does not download GitHub changes itself.
2. Run `.\setup.ps1` to build/open the current project.
3. In Explorer, confirm ServerScriptService contains enabled Script instances named Main and BootDiagnostics.
4. Publish the generated `RoubeUmMemezito.rbxlx` to the exact existing Roblox experience and starting place (not a newly created/other experience).
5. Join the live experience and wait 8–10 seconds.
6. If the red diagnostic platform appears, open Developer Console (F9) → Server and copy the first red error plus the BootCheck logs.
7. If the game stays entirely empty and no BootCheck watchdog log appears, the published place likely does not contain these new server scripts, or the wrong experience/place/version is being opened; verify the correct cloud place and ServerScriptService contents.
8. If Studio local Play can be used, also inspect View → Output with Server selected.

Do not claim this follow-up diagnosis is resolved until the map appears in a real Studio server session or published live server. A successful Rojo build alone is not runtime verification.


## Latest user report: still empty after another publish (2026-12-29)

User reports the experience remains empty after the previous troubleshooting. There is not yet evidence that the newly added watchdog was actually included in the place version they opened/published, nor evidence from Explorer or Server Output. Do not assume the user built the latest GitHub commit or published to the intended starting place until verified.

Current verified source state:
- `default.project.json` maps `Main` and `BootDiagnostics` into `ServerScriptService`.
- `Main.server.lua` has the corrected long comment opener, lazy protected DataStore acquisition, and boot logs.
- `BootDiagnostics.server.lua` waits 8 seconds, checks `Workspace.MemezitoWorld`, and should create a visible red diagnostic sign/platform if the world was not created.
- The mapping and files have been fetched from GitHub successfully. This verifies repository contents only; it does not verify what is inside the user's locally opened or cloud-published place.

Next response should stop recommending another blind republish and request one diagnostic capture:
1. Open the exact `.rbxlx` built from the current repo (first ensure `git pull --ff-only`).
2. In Explorer expand `ServerScriptService`. Verify enabled Script children named `Main` and `BootDiagnostics` are present.
3. Open View → Output (or F9 Developer Console) and select Server if available. Start the game if possible and inspect logs.
4. Provide a screenshot showing Explorer with ServerScriptService expanded and the Output/Server errors. If unable to run a Studio session, at minimum send the Explorer screenshot from the exact place file.
5. Interpret:
   - Missing scripts: wrong local file was opened, Rojo mapping/build is stale, or user published/opened a different place.
   - Both scripts present but no watchdog log after 8 seconds: the published server is not executing these Script instances, likely disabled/wrong place/server context; inspect Script.Enabled and place identity.
   - Watchdog log plus red diagnostic platform: Main failed before creating the full world; fix the first red server Output error.
   - Main startup + world generated logs, but live game empty: likely viewing a different experience/place/version, or a later script clears Workspace; check place identity and server logs.
Do not claim resolved until confirmed with Explorer/Output or a visible running world.


## Audit of user-uploaded build artifact `RoubeUmMemezito.rbxlx` (2026-12-29)

Inspected the exact uploaded XML place file (38,610 bytes). It parses as Roblox XML and contains:
- `ServerScriptService/BootDiagnostics` as a `Script`, RunContext token 0 (Legacy); source length 3,180 bytes.
- `ServerScriptService/Main` as a `Script`, RunContext token 0 (Legacy); source length 27,091 bytes; source begins with the corrected `--[[`.
- `StarterPlayer/StarterPlayerScripts/HUD` as a `LocalScript`; source length 6,866 bytes.
- `ReplicatedStorage` and `Workspace` service instances.

Important: the uploaded place file's `Workspace` is empty at edit time. There are no Baseplate, ArenaFloor, Conveyor, Base_1..Base_8 or SpawnLocation instances serialized into the place. This is consistent with the current code design because `Main.server.lua` creates all of those instances at runtime when the server Script executes. Therefore an empty viewport in Studio edit mode is expected for this artifact.

The artifact confirms Rojo did include both server scripts and the HUD LocalScript in this build. It does NOT prove the scripts ran in a Studio server, nor that this exact file was uploaded to the intended Roblox cloud experience/place. There is no evidence in the artifact identifying which Roblox cloud place/version received a subsequent Publish operation.

Next step should not be another blind build. Have the user open this exact uploaded place and check the actual live/runtime behavior:
- If possible, press Play in this local file and inspect Output / F9 → Server.
- If local Studio testing is unavailable, join the published experience and wait 8–10 seconds. Report whether the watchdog's red diagnostic platform appears.
- If no platform appears, the online place likely does not contain or execute the included `BootDiagnostics` Script, suggesting the wrong cloud experience/start place was published/opened, or server scripts are disabled/not executing.
- If platform appears, use F9 → Server and capture the first red error.


## User confirms live published symptom: sky / completely empty world (2026-12-29)

User explicitly confirmed that joining the published experience displays only sky / a completely empty world. This is a live-session symptom, not merely the expected empty edit-mode viewport.

The uploaded `.rbxlx` artifact previously inspected did contain both server Scripts and the HUD LocalScript, but that only verifies the local build. The latest live symptom still leaves two major branches:
1. The cloud-published starting place does not contain the same current scripts / wrong experience or place version was republished.
2. The live server has the scripts but they failed to execute; Main failure should be distinguished from watchdog failure via server logs.

Recommended next step: retrieve live server logs, not rebuild again blindly.
- In live Roblox game, press F9, open Log, switch context to Server. Roblox Creator documentation states server logs are visible in the Developer Console to the experience owner or group members with Edit permission, and F9 or /console opens the console.
- Expected log strings:
  - `[Memezito] Main.server.lua started on the server.`
  - `[Memezito] World generated successfully: 8 bases, conveyor, arena.`
  - `[Memezito BootCheck] Diagnostic watchdog started.`
  - `[Memezito BootCheck] PASS: arena, conveyor, and all eight bases exist.`
  - or `[Memezito BootCheck] FAIL: Main.server.lua did not finish building the world.`
- If F9 does not offer Server logs, use Creator Hub → Creations → select experience → Monitoring → Observability → Server Management (or Sessions → session → View Server logs). Roblox docs: https://create.roblox.com/docs/production/analytics/observability
- Ask user for screenshot/text of server log lines and the first red error. Do not suggest another blind republish until logs or published-place script contents establish where the failure is.


## Confirmed server compile error from live Developer Console (2026-12-29)

User provided the live server log:
```
ServerScriptService.Main:2: Incomplete statement: expected assignment or a function call
```

The current repository's Main server source previously began with a four-line Lua long-comment header:
```lua
--[[
    ROUBE UM MEMEZITO
    Server-authoritative game logic. The world is generated at runtime.
]]
```
That header is valid Lua/Luau. However, the reported line-2 error indicates the *published copy* was not parsing those lines as a long comment; it is consistent with the original malformed header `--[[]]` from the first ZIP, which closes the comment immediately and leaves the title text on line 2 as invalid code. The uploaded/local artifact was a different artifact/version and did not prove that this exact corrected source was the one that reached the cloud.

Preventive source change:
- Commit `c726a9f`: removed the multiline long-comment header entirely, replacing it with ordinary single-line `--` comments and a top-of-file print marker:
  `[Memezito] SERVER SCRIPT BOOTED - 2026-12-29-header-fix-1`.
- The marker must appear in Server Output after the new build is actually running. If it does not appear, the newly built Main script has not reached the live starting place or the server Script isn't being executed.

Next user commands from existing local checkout:
```powershell
git pull --ff-only
.\setup.ps1
```
Then in Studio:
1. Open the newly generated `RoubeUmMemezito.rbxlx`.
2. Confirm `ServerScriptService > Main` begins with ordinary comments, then the boot-marker print. It must not begin with `--[[]]`.
3. Use **File → Publish to Roblox** to publish to the same existing experience and its actual start place. Avoid creating a new experience via Publish As unless intentionally selecting the existing experience and correct start place.
4. Join the live game and inspect F9 → Server. First expected line:
   `[Memezito] SERVER SCRIPT BOOTED - 2026-12-29-header-fix-1`.
5. Then expected:
   `[Memezito] Main.server.lua started on the server.`
   `[Memezito] World generated successfully: 8 bases, conveyor, arena.`
6. If the line-2 error persists, the running cloud place is still using the old Main source. Verify the experience's correct starting place and inspect ServerScriptService.Main.Source in the actual published place version if possible.

Do not claim the game is fixed until the boot marker and world-generated line are observed in live Server Output or the map visibly appears.


Follow-up hardening after the line-2 error:
- Commit `ac3caf3`: updated `setup.ps1` validation to require the new ordinary single-line header and build marker rather than the old `--[[` opener. This prevents the installer from rejecting the hardened source.
- Verified from GitHub that Main begins with:
  `-- ROUBE UM MEMEZITO`
  `-- Server-authoritative game logic. The world is generated at runtime.`
  `-- Build marker: 2026-12-29-header-fix-1`
  followed by the print marker.
- Verified setup.ps1 no longer contains the old StartsWith("--[[") test and checks the new marker.
