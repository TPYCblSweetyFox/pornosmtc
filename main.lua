-- ==========================================
-- MTC CHEAT | FULL UI + ESP + SNIPER + WALLCHECK
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

-- ==========================================
-- УБИРАЕМ ТУМАН (FOG)
-- ==========================================
pcall(function()
    Lighting.FogEnd = 100000
    Lighting.FogStart = 100000
    Lighting.FogColor = Color3.fromRGB(0, 0, 0)
    -- Если используется Atmosphere (Атмосфера)
    for _, v in pairs(Lighting:GetChildren()) do
        if v:IsA("Atmosphere") then
            v.Density = 0
            v.Haze = 0
        end
    end
end)

local Config = {
    Enabled = true,
    IgnoreTeam = true,
    MaxDist = 2000,
    
    ESP_Players = true,
    ESP_Tanks = true,
    ESP_Drones = true,
    
    ESP_Box = true,
    ESP_Highlight = true,
    ESP_Name = true,
    ESP_Health = true,
    ESP_Distance = true,
    ESP_SniperLine = true,
    
    -- ТУСКНЕЕ ЗА СТЕНОЙ
    ESP_WallCheck = true, -- Включить проверку стен
    
    Color_Enemy = Color3.fromRGB(255, 50, 50),
    Color_Team = Color3.fromRGB(50, 255, 50),
    Color_Tank = Color3.fromRGB(255, 165, 0),
    Color_Drone = Color3.fromRGB(200, 50, 255),
    Color_Sniper = Color3.fromRGB(255, 0, 0)
}

-- ==========================================
-- UI (МЕНЮ)
-- ==========================================
local UI = { Open = true, Objects = {}, ToggleKey = Enum.KeyCode.RightShift, Tabs = {"Visuals", "Players", "Tanks", "Drones"}, CurrentTab = "Visuals", ActiveTabBtn = nil }

local function CreateUI(class, props)
    local obj = Drawing.new(class)
    for k, v in pairs(props) do obj[k] = v end
    table.insert(UI.Objects, obj)
    return obj
end

local MainFrame = CreateUI("Square", {Size = Vector2.new(480, 340), Color = Color3.fromRGB(15, 15, 20), Filled = true, Visible = true, Transparency = 0.1})
local SideBar = CreateUI("Square", {Size = Vector2.new(120, 340), Color = Color3.fromRGB(20, 20, 28), Filled = true, Visible = true})
local Title = CreateUI("Text", {Text = "MTC Cheat", Size = 20, Color = Color3.fromRGB(255, 255, 255), Visible = true, Outline = true})

MainFrame.Position = Vector2.new(150, 150)
SideBar.Position = MainFrame.Position
Title.Position = MainFrame.Position + Vector2.new(15, 15)

local dragging, dragStart, startPos = false, nil, nil
MainFrame.Interactable = true
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging, dragStart, startPos = true, input.Position, MainFrame.Position end
end)
MainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
RunService.RenderStepped:Connect(function()
    if dragging and dragStart then
        local delta = game:GetService("UserInputService"):GetMouseDelta()
        local newPos = startPos + delta
        MainFrame.Position, SideBar.Position, Title.Position = newPos, newPos, newPos + Vector2.new(15, 15)
        for _, obj in pairs(UI.Objects) do
            if obj ~= MainFrame and obj ~= SideBar and obj ~= Title then obj.Position = obj.Position + (newPos - startPos) end
        end
        startPos = newPos
    end
end)

local tabY = 60
for _, tabName in ipairs(UI.Tabs) do
    local btn = CreateUI("Text", {Text = tabName, Size = 16, Color = Color3.fromRGB(150, 150, 150), Visible = true, Position = MainFrame.Position + Vector2.new(15, tabY), Outline = true})
    if tabName == UI.CurrentTab then btn.Color, UI.ActiveTabBtn = Color3.fromRGB(255, 255, 255), btn end
    tabY = tabY + 30
    btn.Interactable = true
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if UI.ActiveTabBtn then UI.ActiveTabBtn.Color = Color3.fromRGB(150, 150, 150) end
            UI.ActiveTabBtn, btn.Color, UI.CurrentTab = btn, Color3.fromRGB(255, 255, 255), tabName
        end
    end)
end

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == UI.ToggleKey then
        UI.Open = not UI.Open
        for _, obj in pairs(UI.Objects) do if obj ~= nil then obj.Visible = UI.Open end end
    end
end)

-- ==========================================
-- ESP + HIGHLIGHT + SNIPER + WALLCHECK
-- ==========================================
local Drawings = {}
local Highlights = {}

-- Функция проверки: есть ли стена между мной и врагом?
local function IsVisible(targetPart)
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return true end
    
    -- Луч от моей камеры к цели
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin)
    
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {myChar, targetPart.Parent}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    
    local rayResult = workspace:Raycast(origin, direction, rayParams)
    
    -- Если луч во что-то врезался (стена, земля) до цели - значит цель за стеной
    if rayResult then
        return false -- За стеной
    end
    return true -- Виден
end

local function InitDrawings(player)
    if Drawings[player] then return end
    Drawings[player] = {
        Box = CreateUI("Square", {Thickness = 1.5, Filled = false, Visible = false}),
        Name = CreateUI("Text", {Size = 14, Center = true, Outline = true, Visible = false}),
        HealthBg = CreateUI("Square", {Thickness = 1, Color = Color3.fromRGB(0, 0, 0), Filled = true, Visible = false}),
        HealthBar = CreateUI("Square", {Thickness = 1, Filled = true, Visible = false}),
        Distance = CreateUI("Text", {Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255), Visible = false}),
        SniperLine = CreateUI("Line", {Thickness = 2, Visible = false})
    }
end

Players.PlayerRemoving:Connect(function(player)
    if Drawings[player] then for _, obj in pairs(Drawings[player]) do obj:Remove() end Drawings[player] = nil end
    if Highlights[player] then Highlights[player]:Destroy() Highlights[player] = nil end
end)

RunService.RenderStepped:Connect(function()
    if not Config.Enabled then
        for _, d in pairs(Drawings) do for _, obj in pairs(d) do obj.Visible = false end end
        return
    end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local isTeammate = (player.Team == LocalPlayer.Team)
            
            if Config.IgnoreTeam and isTeammate then
                if Drawings[player] then for _, obj in pairs(Drawings[player]) do obj.Visible = false end end
                if Highlights[player] then Highlights[player].Enabled = false end
                continue
            end

            local rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
            local isTank = string.find(string.lower(char.Name), "tank") or string.find(string.lower(player.Name), "tank")
            local isDrone = string.find(string.lower(char.Name), "drone") or string.find(string.lower(player.Name), "drone")

            if (isTank and not Config.ESP_Tanks) or (isDrone and not Config.ESP_Drones) or (not isTank and not isDrone and not Config.ESP_Players) then
                if Drawings[player] then for _, obj in pairs(Drawings[player]) do obj.Visible = false end end
                if Highlights[player] then Highlights[player].Enabled = false end
                continue
            end

            if rootPart then
                InitDrawings(player)
                local d = Drawings[player]
                
                local color = Config.Color_Enemy
                if isTank then color = Config.Color_Tank 
                elseif isDrone then color = Config.Color_Drone 
                elseif isTeammate then color = Config.Color_Team end

                -- ПРОВЕРКА НА СТЕНУ
                local visible = true
                if Config.ESP_WallCheck then
                    visible = IsVisible(rootPart)
                end

                -- 1. HIGHLIGHT (Фуллбрайт)
                if Config.ESP_Highlight then
                    if not Highlights[player] or Highlights[player].Parent ~= char then
                        if Highlights[player] then Highlights[player]:Destroy() end
                        Highlights[player] = Instance.new("Highlight")
                        Highlights[player].Parent = char
                    end
                    Highlights[player].Enabled = true
                    Highlights[player].FillColor = color
                    Highlights[player].OutlineColor = color
                    
                    -- ЕСЛИ ЗА СТЕНОЙ - ДЕЛАЕМ ТУСКЛЫМ (Прозрачность 0.85), ЕСЛИ ВИДЕН - ЯРКИМ (0.2)
                    if visible then
                        Highlights[player].FillTransparency = 0.2 
                        Highlights[player].OutlineTransparency = 0
                    else
                        Highlights[player].FillTransparency = 0.85
                        Highlights[player].OutlineTransparency = 0.5
                    end
                else
                    if Highlights[player] then Highlights[player].Enabled = false end
                end

                -- 2. DRAWING
                local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                local dist = (Camera.CFrame.Position - rootPart.Position).Magnitude
                
                if onScreen and dist < Config.MaxDist then
                    local boxHeight, boxWidth = 50, 30
                    if isTank then boxHeight, boxWidth = 80, 60 end

                    if Config.ESP_Box and not isTank then
                        d.Box.Visible = true
                        d.Box.Color = visible and color or Color3.fromRGB(150, 50, 50) -- Если за стеной, квадрат тоже тусклее
                        d.Box.Size = Vector2.new(boxWidth, boxHeight)
                        d.Box.Position = Vector2.new(pos.X - boxWidth/2, pos.Y - boxHeight/2)
                    else d.Box.Visible = false end

                    if Config.ESP_Name then
                        d.Name.Visible = true
                        local displayName = player.Name
                        if isTank then displayName = "[TANK] " .. player.Name
                        elseif isDrone then displayName = "[DRONE] " .. player.Name end
                        d.Name.Text, d.Name.Color = displayName, color
                        d.Name.Position = Vector2.new(pos.X, pos.Y - boxHeight/2 - 18)
                    else d.Name.Visible = false end

                    local humanoid = char:FindFirstChild("Humanoid")
                    if Config.ESP_Health and humanoid then
                        d.HealthBg.Visible = true
                        d.HealthBar.Visible = true
                        local hpPerc = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
                        local barHeight = boxHeight * hpPerc
                        d.HealthBg.Size, d.HealthBg.Position = Vector2.new(3, boxHeight), Vector2.new(pos.X - boxWidth/2 - 6, pos.Y - boxHeight/2)
                        d.HealthBar.Size, d.HealthBar.Position = Vector2.new(3, barHeight), Vector2.new(pos.X - boxWidth/2 - 6, pos.Y + boxHeight/2 - barHeight)
                        d.HealthBar.Color = Color3.fromRGB(255 * (1 - hpPerc), 255 * hpPerc, 0)
                    else d.HealthBg.Visible, d.HealthBar.Visible = false, false end

                    if Config.ESP_Distance then
                        d.Distance.Visible = true
                        d.Distance.Text = "[" .. math.floor(dist) .. "m]"
                        d.Distance.Position = Vector2.new(pos.X, pos.Y + boxHeight/2 + 4)
                    else d.Distance.Visible = false end

                    -- 3. SNIPER LINE
                    if Config.ESP_SniperLine and isTank then
                        local barrel = char:FindFirstChild("Barrel") or char:FindFirstChild("Gun") or char:FindFirstChild("Cannon") or rootPart
                        local lookDir = barrel.CFrame.LookVector
                        local pStart, _ = Camera:WorldToViewportPoint(barrel.Position)
                        local pEnd, _ = Camera:WorldToViewportPoint(barrel.Position + (lookDir * 1000))
                        
                        local myPos = LocalPlayer.Character and LocalPlayer.Character.HumanoidRootPart.Position or Camera.CFrame.Position
                        local dirToMe = (myPos - barrel.Position).Unit
                        
                        if lookDir:Dot(dirToMe) > 0.8 then
                            d.SniperLine.Visible = true
                            d.SniperLine.From = Vector2.new(pStart.X, pStart.Y)
                            d.SniperLine.To = Vector2.new(pEnd.X, pEnd.Y)
                            d.SniperLine.Color = Config.Color_Sniper
                        else
                            d.SniperLine.Visible = false
                        end
                    else d.SniperLine.Visible = false end

                else
                    for _, obj in pairs(d) do obj.Visible = false end
                end
            end
        end
    end
end)
