-- ==========================================
-- MTC CHEAT | FULL UI + ESP + OPTIMIZATION
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local Config = {
    RemoveFog = true,
    ESP_SniperLine = true,
    Player_Box = true,
    Player_Name = true,
    Player_Health = true,
    Tank_Highlight = true,
    Tank_Name = true,
    Drone_Box = true,
    Drone_Name = true,
    IgnoreTeam = true,
    MaxDist = 2000,
    Color_Enemy = Color3.fromRGB(255, 50, 50),
    Color_Team = Color3.fromRGB(50, 255, 50),
    Color_Tank = Color3.fromRGB(255, 165, 0),
    Color_Drone = Color3.fromRGB(200, 50, 255),
    Color_Sniper = Color3.fromRGB(255, 0, 0)
}

-- Очистка тумана (только при запуске)
if Config.RemoveFog then
    pcall(function()
        Lighting.FogEnd = 100000
        Lighting.FogStart = 100000
        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") then v.Density = 0; v.Haze = 0 end
        end
    end)
end

-- ==========================================
-- UI (МЕНЮ)
-- ==========================================
local UI = { 
    Open = true, Objects = {}, ToggleKey = Enum.KeyCode.RightShift, 
    Tabs = {"Visuals", "Players", "Tanks", "Drones"}, 
    CurrentTab = "Visuals", TabButtons = {}, ContentButtons = {}
}

local function CreateUI(class, props)
    local obj = Drawing.new(class)
    for k, v in pairs(props) do obj[k] = v end
    table.insert(UI.Objects, obj)
    return obj
end

-- Очистка Drawing объектов
local function SafeRemove(obj)
    if obj then 
        pcall(function() obj:Remove() end)
    end
end

local MainFrame = CreateUI("Square", {Size = Vector2.new(500, 360), Color = Color3.fromRGB(15, 15, 20), Filled = true, Visible = true, Transparency = 0.1})
local SideBar = CreateUI("Square", {Size = Vector2.new(120, 360), Color = Color3.fromRGB(20, 20, 28), Filled = true, Visible = true})
local Title = CreateUI("Text", {Text = "MTC Cheat | v1.0", Size = 20, Color = Color3.fromRGB(255, 255, 255), Visible = true, Outline = true})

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

local function UpdateContent()
    for _, btn in pairs(UI.ContentButtons) do
        SafeRemove(btn)
        for i, obj in ipairs(UI.Objects) do
            if obj == btn then table.remove(UI.Objects, i) break end
        end
    end
    UI.ContentButtons = {}

    local startX = MainFrame.Position.X + 140
    local startY = MainFrame.Position.Y + 60
    local spacing = 30

    local function AddToggle(text, key, isEnabled)
        local btn = CreateUI("Text", {
            Text = (isEnabled and "[ ON ] " or "[ OFF ] ") .. text,
            Size = 16,
            Color = isEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50),
            Position = Vector2.new(startX, startY), Visible = true, Outline = true
        })
        btn.Interactable = true
        btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                Config[key] = not Config[key]
                UpdateContent()
            end
        end)
        table.insert(UI.ContentButtons, btn)
        startY = startY + spacing
    end

    if UI.CurrentTab == "Visuals" then
        AddToggle("Убрать туман (Требует перезахода)", "RemoveFog", Config.RemoveFog)
        AddToggle("Луч от ствола", "ESP_SniperLine", Config.ESP_SniperLine)
        AddToggle("Игнор союзников", "IgnoreTeam", Config.IgnoreTeam)
    elseif UI.CurrentTab == "Players" then
        AddToggle("Квадраты (Box)", "Player_Box", Config.Player_Box)
        AddToggle("Имена (Name)", "Player_Name", Config.Player_Name)
        AddToggle("Здоровье (HP)", "Player_Health", Config.Player_Health)
    elseif UI.CurrentTab == "Tanks" then
        AddToggle("Фуллбрайт (Glow)", "Tank_Highlight", Config.Tank_Highlight)
        AddToggle("Имена (Name)", "Tank_Name", Config.Tank_Name)
    elseif UI.CurrentTab == "Drones" then
        AddToggle("Квадраты (Box)", "Drone_Box", Config.Drone_Box)
        AddToggle("Имена (Name)", "Drone_Name", Config.Drone_Name)
    end
end

local tabY = 60
for _, tabName in ipairs(UI.Tabs) do
    local btn = CreateUI("Text", {Text = tabName, Size = 16, Color = Color3.fromRGB(150, 150, 150), Visible = true, Position = MainFrame.Position + Vector2.new(15, tabY), Outline = true})
    if tabName == UI.CurrentTab then btn.Color = Color3.fromRGB(255, 255, 255) end
    tabY = tabY + 30
    btn.Interactable = true
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            for _, tBtn in pairs(UI.TabButtons) do tBtn.Color = Color3.fromRGB(150, 150, 150) end
            btn.Color = Color3.fromRGB(255, 255, 255)
            UI.CurrentTab = tabName
            UpdateContent()
        end
    end)
    table.insert(UI.TabButtons, btn)
end
UpdateContent()

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == UI.ToggleKey then
        UI.Open = not UI.Open
        for _, obj in pairs(UI.Objects) do if obj ~= nil then obj.Visible = UI.Open end end
    end
end)

-- ==========================================
-- ESP + HIGHLIGHT (ОПТИМИЗАЦИЯ)
-- ==========================================
local Drawings = {}
local Highlights = {}

local function IsVisible(targetPart)
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return true end
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {myChar, targetPart.Parent}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    return workspace:Raycast(Camera.CFrame.Position, targetPart.Position - Camera.CFrame.Position, rayParams) == nil
end

-- Уничтожение визуала для конкретного игрока
local function DestroyPlayerVisuals(player)
    if Drawings[player] then
        for _, obj in pairs(Drawings[player]) do SafeRemove(obj) end
        Drawings[player] = nil
    end
    if Highlights[player] then
        pcall(function() Highlights[player]:Destroy() end)
        Highlights[player] = nil
    end
end

Players.PlayerRemoving:Connect(DestroyPlayerVisuals)

-- Главный цикл
RunService.RenderStepped:Connect(function()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local isTeammate = (player.Team == LocalPlayer.Team)
            
            -- Игнор союзников
            if Config.IgnoreTeam and isTeammate then
                DestroyPlayerVisuals(player) -- ПОЛНОЕ УДАЛЕНИЕ
                continue
            end

            local rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
            local isTank = string.find(string.lower(char.Name), "tank") or string.find(string.lower(player.Name), "tank")
            local isDrone = string.find(string.lower(char.Name), "drone") or string.find(string.lower(player.Name), "drone")

            if rootPart then
                local visible = IsVisible(rootPart)
                local dist = (Camera.CFrame.Position - rootPart.Position).Magnitude
                local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                
                -- Проверка, нужно ли вообще что-то рисовать для этого игрока
                local needVisuals = false
                if (isTank and (Config.Tank_Highlight or Config.Tank_Name)) or 
                   (isDrone and (Config.Drone_Box or Config.Drone_Name)) or 
                   (not isTank and not isDrone and (Config.Player_Box or Config.Player_Name or Config.Player_Health)) then
                    needVisuals = true
                end

                -- Если визуалы не нужны или цель вне экрана/далеко - УДАЛЯЕМ
                if not needVisuals or not onScreen or dist > Config.MaxDist then
                    DestroyPlayerVisuals(player)
                    continue
                end

                -- Если нужны - создаем (или обновляем)
                if not Drawings[player] then
                    Drawings[player] = {
                        Box = CreateUI("Square", {Thickness = 1.5, Filled = false, Visible = false}),
                        Name = CreateUI("Text", {Size = 14, Center = true, Outline = true, Visible = false}),
                        HealthBg = CreateUI("Square", {Thickness = 1, Color = Color3.fromRGB(0, 0, 0), Filled = true, Visible = false}),
                        HealthBar = CreateUI("Square", {Thickness = 1, Filled = true, Visible = false}),
                        Distance = CreateUI("Text", {Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255), Visible = false}),
                        SniperLine = CreateUI("Line", {Thickness = 2, Visible = false})
                    }
                end
                
                local d = Drawings[player]
                local color = Config.Color_Enemy
                if isTank then color = Config.Color_Tank 
                elseif isDrone then color = Config.Color_Drone 
                elseif isTeammate then color = Config.Color_Team end

                -- HIGHLIGHT (Танки)
                if isTank and Config.Tank_Highlight then
                    if not Highlights[player] or Highlights[player].Parent ~= char then
                        if Highlights[player] then pcall(function() Highlights[player]:Destroy() end) end
                        Highlights[player] = Instance.new("Highlight")
                        Highlights[player].Parent = char
                    end
                    Highlights[player].Enabled = true
                    Highlights[player].FillColor = color
                    Highlights[player].OutlineColor = color
                    Highlights[player].FillTransparency = visible and 0.2 or 0.85
                    Highlights[player].OutlineTransparency = visible and 0 or 0.5
                elseif Highlights[player] then
                    pcall(function() Highlights[player]:Destroy() end)
                    Highlights[player] = nil
                end

                local boxHeight, boxWidth = 50, 30
                if isTank then boxHeight, boxWidth = 80, 60 end

                -- Боксы (Игроки / Дроны)
                if (not isTank and not isDrone and Config.Player_Box) or (isDrone and Config.Drone_Box) then
                    d.Box.Visible = true
                    d.Box.Color = visible and color or Color3.fromRGB(150, 50, 50)
                    d.Box.Size = Vector2.new(boxWidth, boxHeight)
                    d.Box.Position = Vector2.new(pos.X - boxWidth/2, pos.Y - boxHeight/2)
                else d.Box.Visible = false end

                -- Имена
                local showName = (not isTank and not isDrone and Config.Player_Name) or (isTank and Config.Tank_Name) or (isDrone and Config.Drone_Name)
                if showName then
                    d.Name.Visible = true
                    local displayName = player.Name
                    if isTank then displayName = "[TANK] " .. player.Name
                    elseif isDrone then displayName = "[DRONE] " .. player.Name end
                    d.Name.Text, d.Name.Color = displayName, color
                    d.Name.Position = Vector2.new(pos.X, pos.Y - boxHeight/2 - 18)
                else d.Name.Visible = false end

                -- Здоровье (Только Игроки)
                local humanoid = char:FindFirstChild("Humanoid")
                if not isTank and not isDrone and Config.Player_Health and humanoid then
                    d.HealthBg.Visible = true
                    d.HealthBar.Visible = true
                    local hpPerc = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
                    local barHeight = boxHeight * hpPerc
                    d.HealthBg.Size, d.HealthBg.Position = Vector2.new(3, boxHeight), Vector2.new(pos.X - boxWidth/2 - 6, pos.Y - boxHeight/2)
                    d.HealthBar.Size, d.HealthBar.Position = Vector2.new(3, barHeight), Vector2.new(pos.X - boxWidth/2 - 6, pos.Y + boxHeight/2 - barHeight)
                    d.HealthBar.Color = Color3.fromRGB(255 * (1 - hpPerc), 255 * hpPerc, 0)
                else d.HealthBg.Visible, d.HealthBar.Visible = false, false end

                -- Дистанция
                d.Distance.Visible = true
                d.Distance.Text = "[" .. math.floor(dist) .. "m]"
                d.Distance.Position = Vector2.new(pos.X, pos.Y + boxHeight/2 + 4)

                -- Луч от ствола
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
                    else d.SniperLine.Visible = false end
                else d.SniperLine.Visible = false end

            else
                DestroyPlayerVisuals(player)
            end
        end
    end
end)
