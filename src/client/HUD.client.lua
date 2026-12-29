-- ROUBE UM MEMEZITO — client HUD

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("MemezitoRemotes")
local notifyEvent = remotes:WaitForChild("Notify")
local rebirthEvent = remotes:WaitForChild("RequestRebirth")

local gui = Instance.new("ScreenGui")
gui.Name = "MemezitoHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local function makeLabel(parent, name, text, position, size, fontSize, color)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.BackgroundTransparency = 1
    label.Position = position
    label.Size = size
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = color or Color3.new(1, 1, 1)
    label.TextSize = fontSize
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextStrokeTransparency = 0.8
    label.Parent = parent
    return label
end

local panel = Instance.new("Frame")
panel.Name = "StatsPanel"
panel.Position = UDim2.fromOffset(18, 18)
panel.Size = UDim2.fromOffset(270, 128)
panel.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui
local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 14)
panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(65, 205, 180)
panelStroke.Thickness = 2
panelStroke.Parent = panel

makeLabel(panel, "GameTitle", "ROUBE UM MEMEZITO", UDim2.fromOffset(14, 9), UDim2.new(1, -25, 0, 24), 17, Color3.fromRGB(105, 240, 205))
local cashLabel = makeLabel(panel, "Cash", "$ 250", UDim2.fromOffset(14, 40), UDim2.new(1, -25, 0, 30), 24, Color3.fromRGB(255, 225, 105))
local rebirthLabel = makeLabel(panel, "Rebirths", "Renascimentos: 0  •  Multiplicador x1.0", UDim2.fromOffset(14, 76), UDim2.new(1, -25, 0, 20), 12, Color3.fromRGB(205, 215, 230))

local help = Instance.new("Frame")
help.Name = "HelpPanel"
help.AnchorPoint = Vector2.new(0.5, 1)
help.Position = UDim2.new(0.5, 0, 1, -18)
help.Size = UDim2.fromOffset(475, 58)
help.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
help.BackgroundTransparency = 0.12
help.BorderSizePixel = 0
help.Parent = gui
local helpCorner = Instance.new("UICorner")
helpCorner.CornerRadius = UDim.new(0, 12)
helpCorner.Parent = help
local helpText = makeLabel(help, "Instructions", "COMPRE na esteira  •  GANHE dinheiro  •  ROUBE outras bases", UDim2.fromOffset(12, 5), UDim2.new(1, -24, 1, -10), 14, Color3.fromRGB(235, 240, 250))
helpText.TextXAlignment = Enum.TextXAlignment.Center
helpText.TextWrapped = true

local rebirthButton = Instance.new("TextButton")
rebirthButton.Name = "RebirthButton"
rebirthButton.AnchorPoint = Vector2.new(1, 0)
rebirthButton.Position = UDim2.new(1, -18, 0, 18)
rebirthButton.Size = UDim2.fromOffset(185, 56)
rebirthButton.BackgroundColor3 = Color3.fromRGB(140, 85, 235)
rebirthButton.BorderSizePixel = 0
rebirthButton.Font = Enum.Font.GothamBold
rebirthButton.Text = "RENASCER"
rebirthButton.TextColor3 = Color3.new(1, 1, 1)
rebirthButton.TextSize = 18
rebirthButton.AutoButtonColor = true
rebirthButton.Parent = gui
local rebirthCorner = Instance.new("UICorner")
rebirthCorner.CornerRadius = UDim.new(0, 12)
rebirthCorner.Parent = rebirthButton
local rebirthStroke = Instance.new("UIStroke")
rebirthStroke.Color = Color3.fromRGB(205, 175, 255)
rebirthStroke.Thickness = 2
rebirthStroke.Parent = rebirthButton

local toast = Instance.new("TextLabel")
toast.Name = "Notification"
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 24)
toast.Size = UDim2.fromOffset(420, 48)
toast.BackgroundColor3 = Color3.fromRGB(25, 32, 45)
toast.BackgroundTransparency = 1
toast.BorderSizePixel = 0
toast.Font = Enum.Font.GothamBold
toast.Text = ""
toast.TextColor3 = Color3.new(1, 1, 1)
toast.TextSize = 16
toast.TextTransparency = 1
toast.TextWrapped = true
toast.Visible = false
toast.Parent = gui
local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 12)
toastCorner.Parent = toast

local function formatNumber(number)
    local formatted = tostring(math.floor(number))
    while true do
        local replaced, count = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1.%2")
        formatted = replaced
        if count == 0 then break end
    end
    return formatted
end

local function updateStats()
    local stats = player:FindFirstChild("leaderstats")
    if not stats then return end
    local cash = stats:FindFirstChild("Cash")
    local rebirths = stats:FindFirstChild("Rebirths")
    if not cash or not rebirths then return end

    cashLabel.Text = "$ " .. formatNumber(cash.Value)
    local multiplier = 1 + rebirths.Value * 0.5
    rebirthLabel.Text = string.format("Renascimentos: %d  •  Multiplicador x%.1f", rebirths.Value, multiplier)
    local cost = 10000 * ((rebirths.Value + 1) ^ 2)
    rebirthButton.Text = "RENASCER  •  $" .. formatNumber(cost)
end

task.spawn(function()
    local stats = player:WaitForChild("leaderstats", 30)
    if not stats then
        warn("[MemezitoHUD] leaderstats did not replicate within 30 seconds.")
        return
    end
    local cash = stats:WaitForChild("Cash", 15)
    local rebirths = stats:WaitForChild("Rebirths", 15)
    if not cash or not rebirths then
        warn("[MemezitoHUD] Cash/Rebirths values are missing.")
        return
    end
    cash.Changed:Connect(updateStats)
    rebirths.Changed:Connect(updateStats)
    updateStats()
end)

rebirthButton.Activated:Connect(function()
    rebirthEvent:FireServer()
end)

local toastToken = 0
notifyEvent.OnClientEvent:Connect(function(message, kind)
    toastToken += 1
    local token = toastToken
    if kind == "success" then
        toast.TextColor3 = Color3.fromRGB(145, 255, 190)
    elseif kind == "warning" then
        toast.TextColor3 = Color3.fromRGB(255, 190, 115)
    else
        toast.TextColor3 = Color3.fromRGB(235, 240, 255)
    end
    toast.Text = tostring(message)
    toast.Visible = true
    toast.BackgroundTransparency = 0.08
    toast.TextTransparency = 0
    toast.Position = UDim2.new(0.5, 0, 0, 18)

    local enter = TweenService:Create(toast, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0, 28),
    })
    enter:Play()

    task.delay(2.7, function()
        if token ~= toastToken then return end
        local fade = TweenService:Create(toast, TweenInfo.new(0.25), {
            BackgroundTransparency = 1,
            TextTransparency = 1,
        })
        fade:Play()
        fade.Completed:Wait()
        if token == toastToken then toast.Visible = false end
    end)
end)
