-- ROUBE UM MEMEZITO
-- Server-authoritative game logic. The world is generated at runtime.
-- Build marker: 2026-12-29-header-fix-1

print("[Memezito] SERVER SCRIPT BOOTED - 2026-12-29-header-fix-1")


local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local DATASTORE_NAME = "RoubeUmMemezito_v1"
local STARTING_CASH = 250
local MAX_BASES = 8
local MAX_CREATURES = 8
local BELT_START_X = -145
local BELT_END_X = 145
local BELT_SPEED = 8
local SPAWN_INTERVAL = 3.5
local SHIELD_SECONDS = 18
local SHIELD_COOLDOWN = 45
local STEAL_COOLDOWN = 5
local REBIRTH_BASE_COST = 10000
local AUTOSAVE_SECONDS = 90

local CREATURES = {
    { id = "capivara_cosmica", name = "Capivara Cósmica", price = 50, income = 1, rarity = "COMUM", weight = 42, color = Color3.fromRGB(154, 205, 170), accent = Color3.fromRGB(235, 220, 155), shape = Enum.PartType.Ball },
    { id = "sapo_dj", name = "Sapo DJ", price = 140, income = 3, rarity = "INCOMUM", weight = 27, color = Color3.fromRGB(100, 220, 145), accent = Color3.fromRGB(35, 35, 48), shape = Enum.PartType.Block },
    { id = "galo_neon", name = "Galo Neon", price = 350, income = 9, rarity = "RARO", weight = 16, color = Color3.fromRGB(255, 140, 65), accent = Color3.fromRGB(255, 235, 90), shape = Enum.PartType.Ball },
    { id = "polvo_chinelo", name = "Polvo de Chinelo", price = 950, income = 28, rarity = "EPICO", weight = 9, color = Color3.fromRGB(170, 105, 245), accent = Color3.fromRGB(70, 210, 230), shape = Enum.PartType.Ball },
    { id = "pao_queijo_galactico", name = "Pao de Queijo Galactico", price = 2800, income = 90, rarity = "LENDARIO", weight = 5, color = Color3.fromRGB(230, 170, 65), accent = Color3.fromRGB(255, 245, 185), shape = Enum.PartType.Ball },
    { id = "dragao_wifi", name = "Dragao do Wi-Fi", price = 8500, income = 280, rarity = "MITICO", weight = 1, color = Color3.fromRGB(70, 185, 255), accent = Color3.fromRGB(240, 80, 180), shape = Enum.PartType.Block },
}

local BY_ID = {}
for _, creature in ipairs(CREATURES) do
    BY_ID[creature.id] = creature
end

local BASE_POSITIONS = {
    Vector3.new(-120, 0, -66), Vector3.new(-40, 0, -66),
    Vector3.new(40, 0, -66), Vector3.new(120, 0, -66),
    Vector3.new(-120, 0, 66), Vector3.new(-40, 0, 66),
    Vector3.new(40, 0, 66), Vector3.new(120, 0, 66),
}
local BASE_COLORS = {
    Color3.fromRGB(75, 170, 255), Color3.fromRGB(255, 115, 125),
    Color3.fromRGB(120, 220, 145), Color3.fromRGB(205, 135, 255),
    Color3.fromRGB(255, 185, 75), Color3.fromRGB(75, 220, 210),
    Color3.fromRGB(255, 130, 205), Color3.fromRGB(180, 195, 220),
}

local store

local function getDataStore()
    if store then return store end
    local success, result = pcall(function()
        return DataStoreService:GetDataStore(DATASTORE_NAME)
    end)
    if not success then
        warn("[Memezito] DataStore unavailable; continuing without persistence: " .. tostring(result))
        return nil
    end
    store = result
    return store
end
local playerData = {}
local playerBases = {}
local bases = {}
local modelInfo = {}
local beltModels = {}
local stealCooldowns = {}
local shuttingDown = false

local function makePart(parent, name, size, position, color, material, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Color = color or Color3.new(1, 1, 1)
    part.Material = material or Enum.Material.SmoothPlastic
    part.Anchored = true
    part.CanCollide = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    if shape then part.Shape = shape end
    part.Parent = parent
    return part
end

local function makeBillboard(parent, title, subtitle, accent)
    local gui = Instance.new("BillboardGui")
    gui.Name = "CreatureInfo"
    gui.Size = UDim2.fromOffset(190, 58)
    gui.StudsOffset = Vector3.new(0, 2.7, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 100
    gui.Parent = parent

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.BackgroundTransparency = 1
    titleLabel.Size = UDim2.new(1, 0, 0.58, 0)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = Color3.new(1, 1, 1)
    titleLabel.TextStrokeTransparency = 0.3
    titleLabel.TextScaled = true
    titleLabel.Parent = gui

    local subLabel = Instance.new("TextLabel")
    subLabel.Name = "Subtitle"
    subLabel.BackgroundTransparency = 1
    subLabel.Position = UDim2.new(0, 0, 0.58, 0)
    subLabel.Size = UDim2.new(1, 0, 0.42, 0)
    subLabel.Font = Enum.Font.GothamSemibold
    subLabel.Text = subtitle
    subLabel.TextColor3 = accent or Color3.fromRGB(255, 230, 120)
    subLabel.TextStrokeTransparency = 0.4
    subLabel.TextScaled = true
    subLabel.Parent = gui
end

local function makeCreatureModel(definition, position, parent)
    local model = Instance.new("Model")
    model.Name = definition.id

    local root = makePart(model, "Root", Vector3.new(3.4, 3.4, 3.4), position, definition.color, Enum.Material.SmoothPlastic, definition.shape)
    root.CanCollide = false
    model.PrimaryPart = root

    local crown = makePart(model, "Accent", Vector3.new(1.3, 0.8, 1.3), position + Vector3.new(0, 1.55, 0), definition.accent, Enum.Material.Neon, Enum.PartType.Ball)
    crown.CanCollide = false

    for index = 1, 2 do
        local x = index == 1 and -0.62 or 0.62
        local eye = makePart(model, "Eye" .. index, Vector3.new(0.48, 0.58, 0.22), position + Vector3.new(x, 0.25, -1.52), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
        eye.CanCollide = false
        local pupil = makePart(model, "Pupil" .. index, Vector3.new(0.2, 0.25, 0.12), position + Vector3.new(x, 0.22, -1.68), Color3.fromRGB(25, 25, 35), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
        pupil.CanCollide = false
    end

    makeBillboard(root, definition.name, string.format("%s  •  +$%d/s", definition.rarity, definition.income), definition.accent)
    model:PivotTo(CFrame.new(position))
    model.Parent = parent
    return model
end

local function incomeMultiplier(data)
    return 1 + data.rebirths * 0.5
end

local function notify(player, message, kind)
    local folder = ReplicatedStorage:FindFirstChild("MemezitoRemotes")
    local event = folder and folder:FindFirstChild("Notify")
    if event and player and player.Parent == Players then
        event:FireClient(player, message, kind or "info")
    end
end

local function updateStats(player)
    local data = playerData[player]
    local stats = player:FindFirstChild("leaderstats")
    if not data or not stats then return end
    local cash = stats:FindFirstChild("Cash")
    local rebirths = stats:FindFirstChild("Rebirths")
    if cash then cash.Value = math.floor(data.cash) end
    if rebirths then rebirths.Value = data.rebirths end
end

local function createRemotes()
    local folder = ReplicatedStorage:FindFirstChild("MemezitoRemotes")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "MemezitoRemotes"
        folder.Parent = ReplicatedStorage
    end
    local notifyEvent = folder:FindFirstChild("Notify") or Instance.new("RemoteEvent")
    notifyEvent.Name = "Notify"
    notifyEvent.Parent = folder
    local rebirthEvent = folder:FindFirstChild("RequestRebirth") or Instance.new("RemoteEvent")
    rebirthEvent.Name = "RequestRebirth"
    rebirthEvent.Parent = folder
end

local function createWorld()
    local old = workspace:FindFirstChild("MemezitoWorld")
    if old then old:Destroy() end

    local oldBaseplate = workspace:FindFirstChild("Baseplate")
    if oldBaseplate then oldBaseplate:Destroy() end
    local oldSpawn = workspace:FindFirstChild("SpawnLocation")
    if oldSpawn and oldSpawn:IsA("SpawnLocation") then oldSpawn:Destroy() end

    local world = Instance.new("Folder")
    world.Name = "MemezitoWorld"
    world.Parent = workspace

    makePart(world, "ArenaFloor", Vector3.new(370, 2, 190), Vector3.new(0, -1.2, 0), Color3.fromRGB(45, 58, 70), Enum.Material.Slate)
    makePart(world, "Conveyor", Vector3.new(300, 1, 16), Vector3.new(0, 0.2, 0), Color3.fromRGB(34, 39, 48), Enum.Material.Metal)
    for _, z in ipairs({-8.5, 8.5}) do
        local rail = makePart(world, "BeltRail", Vector3.new(300, 2, 0.8), Vector3.new(0, 1.3, z), Color3.fromRGB(75, 205, 230), Enum.Material.Neon)
        rail.CanCollide = false
    end
    for x = -135, 135, 30 do
        local stripe = makePart(world, "BeltStripe", Vector3.new(1.5, 0.12, 12), Vector3.new(x, 0.78, 0), Color3.fromRGB(75, 90, 105), Enum.Material.SmoothPlastic)
        stripe.CanCollide = false
    end

    local lobby = Instance.new("SpawnLocation")
    lobby.Name = "LobbySpawn"
    lobby.Size = Vector3.new(10, 1, 10)
    lobby.Position = Vector3.new(0, 1, 24)
    lobby.Anchored = true
    lobby.Neutral = true
    lobby.Duration = 0
    lobby.Color = Color3.fromRGB(95, 115, 135)
    lobby.Material = Enum.Material.Neon
    lobby.Parent = world

    local startSign = makePart(world, "EntrySign", Vector3.new(2, 10, 12), Vector3.new(-158, 5, 0), Color3.fromRGB(70, 220, 150), Enum.Material.Neon)
    startSign.CanCollide = false
    makeBillboard(startSign, "ESTEIRA", "Escolha seu proximo meme!", Color3.new(0.7, 1, 0.8))
    local endSign = makePart(world, "ExitSign", Vector3.new(2, 10, 12), Vector3.new(158, 5, 0), Color3.fromRGB(255, 125, 95), Enum.Material.Neon)
    endSign.CanCollide = false
    makeBillboard(endSign, "FIM DA LINHA", "Os memes escapam aqui", Color3.new(1, 0.8, 0.6))

    Lighting.ClockTime = 14
    Lighting.Brightness = 2
    Lighting.Ambient = Color3.fromRGB(130, 140, 160)
    Lighting.OutdoorAmbient = Color3.fromRGB(160, 170, 190)
    return world
end

local function createBase(world, index, position)
    local model = Instance.new("Model")
    model.Name = "Base_" .. index
    model.Parent = world

    local color = BASE_COLORS[index]
    local front = position.Z < 0 and 1 or -1
    local floor = makePart(model, "BaseFloor", Vector3.new(70, 1, 42), position, Color3.fromRGB(62, 72, 88), Enum.Material.SmoothPlastic)
    local trim = makePart(model, "BaseTrim", Vector3.new(72, 0.4, 44), position + Vector3.new(0, -0.7, 0), color, Enum.Material.Neon)
    trim.CanCollide = false

    local sign = makePart(model, "OwnerSign", Vector3.new(15, 5, 1), position + Vector3.new(0, 6, -front * 19), color, Enum.Material.Neon)
    sign.CanCollide = false
    makeBillboard(sign, "BASE LIVRE", "Entre e construa seu imperio", Color3.new(1, 1, 1))

    local barrier = makePart(model, "ShieldBarrier", Vector3.new(68, 8, 1), position + Vector3.new(0, 4, front * 20), color, Enum.Material.Neon)
    barrier.Transparency = 1
    barrier.CanCollide = false

    local shieldButton = makePart(model, "ShieldButton", Vector3.new(5, 2, 5), position + Vector3.new(29, 1.5, front * 20), color, Enum.Material.Neon)
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "ShieldPrompt"
    prompt.ActionText = "Ativar escudo"
    prompt.ObjectText = "Protecao da base"
    prompt.HoldDuration = 0.4
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = shieldButton

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "BaseSpawn_" .. index
    spawn.Size = Vector3.new(7, 1, 7)
    spawn.Position = position + Vector3.new(0, 1, -front * 14)
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Duration = 0
    spawn.Color = color
    spawn.Material = Enum.Material.Neon
    spawn.Parent = model

    local slots = {}
    local xs = {-24, -8, 8, 24}
    local zs = {-7, 9}
    for row = 1, 2 do
        for column = 1, 4 do
            local slot = (row - 1) * 4 + column
            local slotPos = position + Vector3.new(xs[column], 1.1, zs[row])
            local pad = makePart(model, "Slot_" .. slot, Vector3.new(12, 0.4, 12), slotPos, Color3.fromRGB(86, 98, 115), Enum.Material.SmoothPlastic)
            pad.CanCollide = false
            slots[slot] = slotPos + Vector3.new(0, 2, 0)
        end
    end

    return {
        model = model, index = index, position = position, color = color,
        sign = sign, barrier = barrier, shieldPrompt = prompt, spawn = spawn,
        slots = slots, owner = nil, shieldUntil = 0, nextShieldAt = 0, creatures = {},
    }
end

local function setBaseOwner(base, player)
    base.owner = player
    local gui = base.sign:FindFirstChild("CreatureInfo")
    local title = gui and gui:FindFirstChild("Title")
    local subtitle = gui and gui:FindFirstChild("Subtitle")
    if title then title.Text = player and (player.DisplayName .. "'S BASE") or "BASE LIVRE" end
    if subtitle then subtitle.Text = player and "Proteja seus memes!" or "Entre e construa seu imperio" end
end

local function freeBase()
    for _, base in ipairs(bases) do
        if not base.owner then return base end
    end
    return nil
end

local function removeFromArray(array, target)
    for index, value in ipairs(array) do
        if value == target then
            table.remove(array, index)
            return true
        end
    end
    return false
end

local function refreshCreaturePositions(base)
    for index, model in ipairs(base.creatures) do
        if model and model.Parent then
            model:PivotTo(CFrame.new(base.slots[index]))
        end
    end
end

local function attachStealPrompt(model, creatureId)
    local definition = BY_ID[creatureId]
    local root = model and model.PrimaryPart
    if not definition or not root then return end

    local oldPrompt = root:FindFirstChild("CreaturePrompt")
    if oldPrompt then oldPrompt:Destroy() end

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "CreaturePrompt"
    prompt.ActionText = "Roubar"
    prompt.ObjectText = definition.name
    prompt.HoldDuration = 1.1
    prompt.MaxActivationDistance = 11
    prompt.RequiresLineOfSight = false
    prompt.Parent = root

    prompt.Triggered:Connect(function(thief)
        local info = modelInfo[model]
        local thiefData = playerData[thief]
        local thiefBase = playerBases[thief]
        if not info or info.onBelt or not thiefData or not thiefBase then return end
        if info.owner == thief then
            notify(thief, "Esse meme ja e seu!", "info")
            return
        end
        local now = os.clock()
        if (stealCooldowns[thief] or 0) > now then
            notify(thief, "Espere antes de roubar novamente.", "warning")
            return
        end
        if #thiefData.creatures >= MAX_CREATURES then
            notify(thief, "Sua base esta cheia!", "warning")
            return
        end
        local oldOwner = info.owner
        local oldBase = info.base
        if not oldOwner or not playerData[oldOwner] or not oldBase then return end
        if oldBase.shieldUntil > now then
            notify(thief, "O escudo dessa base esta ativo!", "warning")
            return
        end

        if not removeFromArray(playerData[oldOwner].creatures, info.id) then return end
        removeFromArray(oldBase.creatures, model)
        refreshCreaturePositions(oldBase)

        table.insert(thiefData.creatures, info.id)
        table.insert(thiefBase.creatures, model)
        info.owner = thief
        info.base = thiefBase
        model.Parent = thiefBase.model
        model:PivotTo(CFrame.new(thiefBase.slots[#thiefBase.creatures]))
        stealCooldowns[thief] = now + STEAL_COOLDOWN

        updateStats(oldOwner)
        updateStats(thief)
        notify(thief, "Voce roubou " .. definition.name .. "!", "success")
        notify(oldOwner, thief.DisplayName .. " roubou um dos seus memes!", "warning")
    end)
end

local function restoreBaseCreatures(base)
    for _, model in ipairs(base.creatures) do
        modelInfo[model] = nil
        if model and model.Parent then model:Destroy() end
    end
    table.clear(base.creatures)

    if not base.owner then return end
    local data = playerData[base.owner]
    if not data then return end

    for _, creatureId in ipairs(data.creatures) do
        local definition = BY_ID[creatureId]
        if definition and #base.creatures < MAX_CREATURES then
            local index = #base.creatures + 1
            local model = makeCreatureModel(definition, base.slots[index], base.model)
            table.insert(base.creatures, model)
            modelInfo[model] = { id = creatureId, owner = base.owner, base = base, onBelt = false }
            attachStealPrompt(model, creatureId)
        end
    end
end

local function placeCreature(player, creatureId, model)
    local base = playerBases[player]
    local data = playerData[player]
    if not base or not data or #data.creatures >= MAX_CREATURES then return false end
    table.insert(data.creatures, creatureId)
    table.insert(base.creatures, model)
    local info = modelInfo[model]
    info.owner = player
    info.base = base
    info.onBelt = false
    beltModels[model] = nil
    model.Parent = base.model
    model:PivotTo(CFrame.new(base.slots[#base.creatures]))
    attachStealPrompt(model, creatureId)
    return true
end

local function assignPlayer(player)
    local base = freeBase()
    if not base then
        notify(player, "Servidor cheio. Tente outro servidor.", "warning")
        return false
    end
    setBaseOwner(base, player)
    playerBases[player] = base
    return true
end

local function cleanPlayerBase(player)
    local base = playerBases[player]
    if not base then return end
    for _, model in ipairs(base.creatures) do
        modelInfo[model] = nil
        if model and model.Parent then model:Destroy() end
    end
    table.clear(base.creatures)
    base.shieldUntil = 0
    base.barrier.Transparency = 1
    base.barrier.CanCollide = false
    setBaseOwner(base, nil)
    playerBases[player] = nil
end

local function sanitizeData(raw)
    local data = { cash = STARTING_CASH, rebirths = 0, creatures = {} }
    if type(raw) ~= "table" then return data end
    if type(raw.cash) == "number" and raw.cash >= 0 then data.cash = math.floor(raw.cash) end
    if type(raw.rebirths) == "number" and raw.rebirths >= 0 then data.rebirths = math.floor(raw.rebirths) end
    if type(raw.creatures) == "table" then
        for _, id in ipairs(raw.creatures) do
            if BY_ID[id] and #data.creatures < MAX_CREATURES then
                table.insert(data.creatures, id)
            end
        end
    end
    return data
end

local function loadData(player)
    local dataStore = getDataStore()
    if not dataStore then return sanitizeData(nil) end
    local success, result = pcall(function()
        return dataStore:GetAsync("user_" .. player.UserId)
    end)
    if not success then
        warn("[Memezito] DataStore load failed for " .. player.Name .. ": " .. tostring(result))
        return sanitizeData(nil)
    end
    return sanitizeData(result)
end

local function saveData(player)
    local data = playerData[player]
    if not data then return end
    local payload = {
        cash = math.floor(data.cash),
        rebirths = data.rebirths,
        creatures = table.clone(data.creatures),
    }
    local dataStore = getDataStore()
    if not dataStore then return end
    local success, err = pcall(function()
        dataStore:SetAsync("user_" .. player.UserId, payload)
    end)
    if not success then
        warn("[Memezito] DataStore save failed for " .. player.Name .. ": " .. tostring(err))
    end
end

local function chooseCreature()
    local total = 0
    for _, item in ipairs(CREATURES) do total += item.weight end
    local roll = math.random() * total
    local cursor = 0
    for _, item in ipairs(CREATURES) do
        cursor += item.weight
        if roll <= cursor then return item end
    end
    return CREATURES[1]
end

local function createBeltCreature(world)
    local definition = chooseCreature()
    local model = makeCreatureModel(definition, Vector3.new(BELT_START_X, 2.4, 0), world)
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "CreaturePrompt"
    prompt.ActionText = "Comprar"
    prompt.ObjectText = string.format("%s • $%d", definition.name, definition.price)
    prompt.HoldDuration = 0.25
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = model.PrimaryPart

    modelInfo[model] = { id = definition.id, owner = nil, base = nil, onBelt = true }
    beltModels[model] = true

    prompt.Triggered:Connect(function(player)
        local info = modelInfo[model]
        local data = playerData[player]
        local base = playerBases[player]
        if not info or not info.onBelt or not data or not base then return end
        if #data.creatures >= MAX_CREATURES then
            notify(player, "Sua base esta cheia!", "warning")
            return
        end
        if data.cash < definition.price then
            notify(player, "Faltam $" .. (definition.price - data.cash) .. " para comprar.", "warning")
            return
        end

        data.cash -= definition.price
        if not placeCreature(player, definition.id, model) then
            data.cash += definition.price
            return
        end
        updateStats(player)
        notify(player, "Comprou " .. definition.name .. "! +$" .. definition.income .. "/s", "success")
    end)

    task.spawn(function()
        while model.Parent and modelInfo[model] and modelInfo[model].onBelt do
            local delta = RunService.Heartbeat:Wait()
            local nextPosition = model:GetPivot().Position + Vector3.new(BELT_SPEED * delta, 0, 0)
            if nextPosition.X >= BELT_END_X then
                modelInfo[model] = nil
                beltModels[model] = nil
                model:Destroy()
                break
            end
            model:PivotTo(CFrame.new(nextPosition))
        end
    end)
end

local function rebirthCost(count)
    return math.floor(REBIRTH_BASE_COST * ((count + 1) ^ 2))
end

local function doRebirth(player)
    local data = playerData[player]
    local base = playerBases[player]
    if not data or not base then return end
    local cost = rebirthCost(data.rebirths)
    if data.cash < cost then
        notify(player, "Faltam $" .. (cost - data.cash) .. " para renascer.", "warning")
        return
    end

    for _, model in ipairs(base.creatures) do
        modelInfo[model] = nil
        if model and model.Parent then model:Destroy() end
    end
    table.clear(base.creatures)
    table.clear(data.creatures)
    data.cash = 0
    data.rebirths += 1
    updateStats(player)
    notify(player, "RENASCIMENTO! Multiplicador de renda x" .. string.format("%.1f", incomeMultiplier(data)), "success")
    saveData(player)
end

-- Create the map before player sessions begin. DataStore access is lazy so
-- persistence configuration can never prevent the world from being generated.
print("[Memezito] Main.server.lua started on the server.")
workspace:SetAttribute("MemezitoBootStatus", "Starting")
createRemotes()
local world = createWorld()
for index, position in ipairs(BASE_POSITIONS) do
    local base = createBase(world, index, position)
    table.insert(bases, base)
    base.shieldPrompt.Triggered:Connect(function(player)
        if base.owner ~= player then
            notify(player, "Essa nao e sua base!", "warning")
            return
        end
        local now = os.clock()
        if now < base.nextShieldAt then
            notify(player, "Escudo recarregando: " .. math.ceil(base.nextShieldAt - now) .. "s.", "warning")
            return
        end
        base.shieldUntil = now + SHIELD_SECONDS
        base.nextShieldAt = now + SHIELD_COOLDOWN
        base.barrier.Transparency = 0.35
        base.barrier.CanCollide = true
        notify(player, "Escudo ativado por " .. SHIELD_SECONDS .. " segundos!", "success")
    end)
end
workspace:SetAttribute("MemezitoBootStatus", "Ready")
print("[Memezito] World generated successfully: 8 bases, conveyor, arena.")
 
local remotes = ReplicatedStorage:WaitForChild("MemezitoRemotes")
remotes.RequestRebirth.OnServerEvent:Connect(doRebirth)

local function onPlayerAdded(player)
    local data = loadData(player)
    playerData[player] = data

    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    local cash = Instance.new("IntValue")
    cash.Name = "Cash"
    cash.Value = math.floor(data.cash)
    cash.Parent = stats
    local rebirths = Instance.new("IntValue")
    rebirths.Name = "Rebirths"
    rebirths.Value = data.rebirths
    rebirths.Parent = stats

    if not assignPlayer(player) then return end
    restoreBaseCreatures(playerBases[player])

    player.CharacterAdded:Connect(function(character)
        local root = character:WaitForChild("HumanoidRootPart", 10)
        local base = playerBases[player]
        if root and base then
            task.wait(0.15)
            character:PivotTo(CFrame.new(base.spawn.Position + Vector3.new(0, 4, 0)))
        end
    end)
    if player.Character then
        player.Character:PivotTo(CFrame.new(playerBases[player].spawn.Position + Vector3.new(0, 4, 0)))
    end
    notify(player, "Bem-vindo! Compre memes na esteira e proteja sua base.", "success")
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
    saveData(player)
    cleanPlayerBase(player)
    playerData[player] = nil
    stealCooldowns[player] = nil
end)

-- Handles players already connected if the script is inserted into a running server.
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(onPlayerAdded, player)
end

task.spawn(function()
    while not shuttingDown do
        task.wait(1)
        for player, data in pairs(playerData) do
            if player.Parent == Players then
                local amount = 0
                for _, id in ipairs(data.creatures) do
                    local item = BY_ID[id]
                    if item then amount += item.income end
                end
                if amount > 0 then
                    data.cash += amount * incomeMultiplier(data)
                    updateStats(player)
                end
            end
        end
    end
end)

task.spawn(function()
    while not shuttingDown do
        createBeltCreature(world)
        task.wait(SPAWN_INTERVAL)
    end
end)

task.spawn(function()
    while not shuttingDown do
        local now = os.clock()
        for _, base in ipairs(bases) do
            if base.shieldUntil > 0 and base.shieldUntil <= now then
                base.shieldUntil = 0
                base.barrier.Transparency = 1
                base.barrier.CanCollide = false
            end
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    while not shuttingDown do
        task.wait(AUTOSAVE_SECONDS)
        for player in pairs(playerData) do saveData(player) end
    end
end)

game:BindToClose(function()
    shuttingDown = true
    for player in pairs(playerData) do saveData(player) end
    task.wait(2)
end)
