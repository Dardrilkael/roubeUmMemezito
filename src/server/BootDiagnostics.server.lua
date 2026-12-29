-- Temporary runtime watchdog for the initial public test.
-- Remove this script after the generated world is verified in a live server.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

print("[Memezito BootCheck] Diagnostic watchdog started.")
task.wait(8)

local world = Workspace:FindFirstChild("MemezitoWorld")
local ready = world ~= nil
    and world:FindFirstChild("ArenaFloor") ~= nil
    and world:FindFirstChild("Conveyor") ~= nil

if ready then
    for index = 1, 8 do
        if not world:FindFirstChild("Base_" .. index) then
            ready = false
            break
        end
    end
end

if ready then
    print("[Memezito BootCheck] PASS: arena, conveyor, and all eight bases exist.")
    return
end

warn("[Memezito BootCheck] FAIL: Main.server.lua did not finish building the world.")
warn("[Memezito BootCheck] Check F9 > Server for the first red error from Main.")

Workspace:SetAttribute("MemezitoBootStatus", "Failed")

local oldDiagnostic = Workspace:FindFirstChild("MemezitoBootDiagnostic")
if oldDiagnostic then oldDiagnostic:Destroy() end

local diagnostic = Instance.new("Folder")
diagnostic.Name = "MemezitoBootDiagnostic"
diagnostic.Parent = Workspace

local floor = Instance.new("Part")
floor.Name = "DiagnosticPlatform"
floor.Anchored = true
floor.Size = Vector3.new(100, 2, 100)
floor.Position = Vector3.new(0, -1, 0)
floor.Material = Enum.Material.Slate
floor.Color = Color3.fromRGB(55, 55, 65)
floor.Parent = diagnostic

local sign = Instance.new("Part")
sign.Name = "DiagnosticSign"
sign.Anchored = true
sign.CanCollide = false
sign.Size = Vector3.new(2, 18, 42)
sign.Position = Vector3.new(0, 10, -42)
sign.Material = Enum.Material.Neon
sign.Color = Color3.fromRGB(220, 45, 55)
sign.Parent = diagnostic

local billboard = Instance.new("BillboardGui")
billboard.Name = "BootError"
billboard.Size = UDim2.fromOffset(650, 250)
billboard.StudsOffset = Vector3.new(0, 2, 0)
billboard.AlwaysOnTop = true
billboard.MaxDistance = 1000
billboard.Parent = sign

local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundColor3 = Color3.fromRGB(35, 15, 20)
label.BackgroundTransparency = 0.08
label.TextColor3 = Color3.fromRGB(255, 235, 235)
label.Font = Enum.Font.GothamBold
label.TextScaled = true
label.TextWrapped = true
label.Text = "ROUBE UM MEMEZITO\n\nSERVER STARTUP ERROR\n\nThe main game script did not create the map.\nOpen Developer Console (F9) → Server and send the first red error to the developer."
label.Parent = billboard

local spawn = Instance.new("SpawnLocation")
spawn.Name = "DiagnosticSpawn"
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Size = Vector3.new(10, 1, 10)
spawn.Position = Vector3.new(0, 1, 25)
spawn.Material = Enum.Material.Neon
spawn.Color = Color3.fromRGB(255, 170, 65)
spawn.Parent = diagnostic

for _, player in ipairs(Players:GetPlayers()) do
    local character = player.Character
    if character then
        character:PivotTo(CFrame.new(spawn.Position + Vector3.new(0, 4, 0)))
    end
end

print("[Memezito BootCheck] Diagnostic platform created; the main game script needs its first server error fixed.")
