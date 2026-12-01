-- ==========================================
-- MTC CHEAT | FULL UI + ESP (CLEAN VERSION)
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

-- ВСЁ ВЫКЛЮЧЕНО ПО УМОЛЧАНИЮ
local Config = {
    -- Visuals
    RemoveFog = false,
    ESP_SniperLine = false,
    
    -- Players
    Player_Box = false,
    Player_Name = false,
    Player_Health = false,
    
    -- Tanks
    Tank_Highlight = false,
    Tank_Name = false,
    
    -- Drones
    Drone_Box = false,
    Drone_Name = false,
    
    -- Settings
    IgnoreTeam = true, 
    
    MaxDist = 5000,
    Color_Enemy = Color3.fromRGB(255, 50, 50),
    Color_Team = Color3.fromRGB(50, 255, 50),
    Color_Tank = Color3.fromRGB(255, 165, 0),
    Color_Drone = Color3.fromRGB(200, 50, 255),
    Color_Sniper = Color3.fromRGB(255, 0, 0)
}

-- ==========================================
-- UI (МЕНЮ)
-- ==========================================
local UI = { 
    Open = true, Objects = {}, ToggleKey = Enum.KeyCode.RightShift, 
    Tabs = {"Visuals", "Settings"}, 
    CurrentTab = "Visuals", TabButtons = {}, ContentButtons = {},
    MouseX = 0, MouseY = 0, Dragging = false, DragOffset = Vector2.new(0,0),
    ClickCooldown = false
}

local function CreateUI(class, props)
    local obj = Drawing.new(class)
    for k, v in pairs(props) do obj[k] = v end
    table.insert(UI.Objects, obj)
    return obj
end

local function SafeRemove(obj)
    if obj then pcall(function() obj:Remove() end) end
end

-- Красивая менюшка
local MainFrame = CreateUI("Square", {Size = Vector2.new(450, 360), Color = Color3.fromRGB(12, 12, 16), Filled = true, Visible = true, Transparency = 0.1})
local SideBar = CreateUI("Square", {Size = Vector2.new(110, 360), Color = Color3.fromRGB(18, 18, 24), Filled = true, Visible = true})
local Title = CreateUI("Text", {Text = "MTC Cheat", Size = 18, Color = Color3.fromRGB(255, 255, 255), Visible = true, Outline = true})
local TabLine = CreateUI("Line", {Thickness = 2, Color = Color3.fromRGB(50, 50, 60), Visible = true})

MainFrame.Position = Vector2.new(150, 150)
SideBar.Position = MainFrame.Position
Title.Position = MainFrame.Position + Vector2.new(15, 12)
TabLine.From = MainFrame.Position + Vector2.new(110, 0)
TabLine.To = MainFrame.Position + Vector2.new(110, 360)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mPos = input.Position
        if mPos.X >= MainFrame.Position.X and mPos.X <= MainFrame.Position.X + MainFrame.Size.X and
           mPos.Y >= MainFrame.Position.Y and mPos.Y <= MainFrame.Position.Y + 40 then
            UI.Dragging = true
            UI.DragOffset = Vector2.new(mPos.X - MainFrame.Position.X, mPos.Y - MainFrame.Position.Y)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then 
        UI.Dragging = false 
        UI.ClickCooldown = false 
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        UI.MouseX, UI.MouseY = input.Position.X, input.Position.Y
    end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == UI.ToggleKey then
        UI.Open = not UI.Open
        for _, obj in pairs(UI.Objects) do if obj ~= nil then obj.Visible = UI.Open end end
    end
end)

RunService.RenderStepped:Connect(function()
    if UI.Dragging and UI.Open then
        local newPos = Vector2.new(UI.MouseX - UI.DragOffset.X, UI.MouseY - UI.DragOffset.Y)
        local delta = newPos - MainFrame.Position
        MainFrame.Position = newPos
        SideBar.Position = newPos
        Title.Position = newPos + Vector2.new(15, 12)
        TabLine.From = newPos + Vector2.new(110, 0)
        TabLine.To = newPos + Vector2.new(110, 360)
        for _, obj in pairs(UI.Objects) do
            if obj ~= MainFrame and obj ~= SideBar and obj ~= Title and obj ~= TabLine then
                obj.Position = obj.Position + delta
            end
        end
    end
end)

-- Отрисовка контента (теперь всё в одной вкладке)
local function UpdateContent()
    for _, btn in pairs(UI.ContentButtons) do SafeRemove(btn) end
    UI.ContentButtons = {}

    local startX = MainFrame.Position.X + 125
    local startY = MainFrame.Position.Y + 45
    local spacing = 28

    local function AddToggle(text, key)
        local isEnabled = Config[key]
        local btn = CreateUI("Text", {
            Text = (isEnabled and "[ ON ] " or "[ OFF ] ") .. text,
            Size = 14,
            Color = isEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50),
            Position = Vector2.new(startX, startY), Visible = UI.Open, Outline = true
        })
        table.insert(UI.ContentButtons, btn)
        startY = startY + spacing
    end

    if UI.CurrentTab == "Visuals" then
        -- Блок Игроки
        local header1 = CreateUI("Text", {Text = "--- PLAYERS ---", Size = 12, Color = Color3.fromRGB(150, 150, 150), Position = Vector2.new(startX, startY), Visible = UI.Open, Outline = true})
        table.insert(UI.ContentButtons, header1)
        startY = startY + spacing
        
        AddToggle("Квадраты (Box)", "Player_Box")
        AddToggle("Имена (Name)", "Player_Name")
        AddToggle("Здоровье (HP)", "Player_Health")
        
        -- Отступ
        startY = startY + 5
        
        -- Блок Танки
        local header2 = CreateUI("Text", {Text = "--- TANKS ---", Size = 12, Color = Color3.fromRGB(150, 150, 150), Position = Vector2.new(startX, startY), Visible = UI.Open, Outline = true})
        table.insert(UI.ContentButtons, header2)
        startY = startY + spacing
        
        AddToggle("Фуллбрайт (Glow)", "Tank_Highlight")
        AddToggle("Имена (Name)", "Tank_Name")
        
        -- Отступ
        startY = startY + 5
        
        -- Блок Дроны
        local header3 = CreateUI("Text", {Text = "--- DRONES ---", Size = 12, Color = Color3.fromRGB(150, 150, 150), Position = Vector2.new(startX, startY), Visible = UI.Open, Outline = true})
        table.insert(UI.ContentButtons, header3)
        startY = startY + spacing
        
        AddToggle("Квадраты (Box)", "Drone_Box")
        AddToggle("Имена (Name)", "Drone_Name")
        
        -- Отступ
        startY = startY + 5
        
        -- Блок Разное (Туман, Луч)
        local header4 = CreateUI("Text", {Text = "--- MISC ---", Size = 12, Color = Color3.fromRGB(150, 150, 150), Position = Vector2.new(startX, startY), Visible = UI.Open, Outline = true})
        table.insert(UI.ContentButtons, header4)
        startY = startY + spacing
        
        AddToggle("Убрать туман", "RemoveFog")
        AddToggle("Луч от ствола", "ESP_SniperLine")
        
    elseif UI.CurrentTab == "Settings" then
        AddToggle("Игнор союзников", "IgnoreTeam")
    end
end

-- Создание вкладок слева
local tabY = 60
for _, tabName in ipairs(UI.Tabs) do
    local btn = CreateUI("Text", {Text = tabName, Size = 16, Color = Color3.fromRGB(150, 150, 150), Visible = true, Position = MainFrame.Position + Vector2.new(15, tabY), Outline = true})
    if tabName == UI.CurrentTab then btn.Color = Color3.fromRGB(255, 255, 255) end
    tabY = tabY + 35
    table.insert(UI.TabButtons, btn)
end
UpdateContent()

-- Обработка кликов
RunService.RenderStepped:Connect(function()
    if not UI.Open or UI.ClickCooldown then return end
    if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        local mPos = UserInputService:GetMouseLocation()
        
        -- Клики по вкладкам
        for i, btn in ipairs(UI.TabButtons) do
            if mPos.X >= btn.Position.X and mPos.X <= btn.Position.X + btn.TextBounds.X and
               mPos.Y >= btn.Position.Y and mPos.Y <= btn.Position.Y + btn.TextBounds.Y then
                for _, tBtn in pairs(UI.TabButtons) do tBtn.Color = Color3.fromRGB(150, 150, 150) end
                btn.Color = Color3.fromRGB(255, 255, 255)
                UI.CurrentTab = UI.Tabs[i]
                UpdateContent()
                UI.ClickCooldown = true
                return
            end
        end

        -- Клики по кнопкам контента
        for i, btn in ipairs(UI.ContentButtons) do
            if mPos.X >= btn.Position.X and mPos.X <= btn.Position.X + btn.TextBounds.X and
               mPos.Y >= btn.Position.Y and mPos.Y <= btn.Position.Y + btn.TextBounds.Y then
               
                -- Собираем список кнопок для текущей вкладки (пропуская заголовки)
                local keys = {}
                if UI.CurrentTab == "Visuals" then 
                    keys = {"Player_Box", "Player_Name", "Player_Health", "Tank_Highlight", "Tank_Name", "Drone_Box", "Drone_Name", "RemoveFog", "ESP_SniperLine"}
                elseif UI.CurrentTab == "Settings" then 
                    keys = {"IgnoreTeam"} 
                end
                
                -- Ищем нажатую кнопку среди реальных кнопок (не заголовков)
                local keyIndex = 1
                for _, contentBtn in ipairs(UI.ContentButtons) do
                    if contentBtn == btn and not string.find(btn.Text, "---") then
                        if keys[keyIndex] then
                            Config[keys[keyIndex]] = not Config[keys[keyIndex]]
                            UpdateContent()
                            UI.ClickCooldown = true
                            return
                        end
                    end
                    if not string.find(contentBtn.Text, "---") then
                        keyIndex = keyIndex + 1
                    end
                end
            end
        end
    end
end)

-- ==========================================
-- УБИРАЕМ ТУМАН (ЖЕСТКИЙ ФИКС)
-- ==========================================
RunService.RenderStepped:Connect(function()
    if Config.RemoveFog then
        pcall(function()
            Lighting.FogEnd = 100000
            Lighting.FogStart = 100000
            for _, v in pairs(Lighting:GetChildren()) do
                if v:IsA("Atmosphere") then 
                    v.Density = 0 
                    v.Haze = 0 
                end
            end
        end)
    end
end)

-- ==========================================
-- ESP + HIGHLIGHT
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

RunService.RenderStepped:Connect(function()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local isTeammate = (player.Team == LocalPlayer.Team)
            
            if Config.IgnoreTeam and isTeammate then
                DestroyPlayerVisuals(player)
                continue
            end

            local isTank = char:FindFirstChild("VehicleSeat", true) or char:FindFirstChild("Hull") or char:FindFirstChild("Turret1Base")
            local isDrone = char:FindFirstChild("Rotor") or char:FindFirstChild("Propeller") or string.find(string.lower(char.Name), "drone")

            local rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Hull")
            if not rootPart then
                for _, v in pairs(char:GetDescendants()) do
                    if v:IsA("BasePart") and not v:IsA("VehicleSeat") then rootPart = v; break end
                end
            end

            if rootPart then
                local visible = IsVisible(rootPart)
                local dist = (Camera.CFrame.Position - rootPart.Position).Magnitude
                local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                
                local needVisuals = false
                if (isTank and (Config.Tank_Highlight or Config.Tank_Name)) or 
                   (isDrone and (Config.Drone_Box or Config.Drone_Name)) or 
                   (not isTank and not isDrone and (Config.Player_Box or Config.Player_Name or Config.Player_Health)) then
                    needVisuals = true
                end

                if needVisuals and onScreen and dist <= Config.MaxDist then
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

                    if (not isTank and not isDrone and Config.Player_Box) or (isDrone and Config.Drone_Box) then
                        d.Box.Visible = true
                        d.Box.Color = visible and color or Color3.fromRGB(150, 50, 50)
                        d.Box.Size = Vector2.new(boxWidth, boxHeight)
                        d.Box.Position = Vector2.new(pos.X - boxWidth/2, pos.Y - boxHeight/2)
                    else d.Box.Visible = false end

                    local showName = (not isTank and not isDrone and Config.Player_Name) or (isTank and Config.Tank_Name) or (isDrone and Config.Drone_Name)
                    if showName then
                        d.Name.Visible = true
                        local displayName = player.Name
                        if isTank then displayName = "[TANK] " .. player.Name
                        elseif isDrone then displayName = "[DRONE] " .. player.Name end
                        d.Name.Text, d.Name.Color = displayName, color
                        d.Name.Position = Vector2.new(pos.X, pos.Y - boxHeight/2 - 18)
                    else d.Name.Visible = false end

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

                    if Config.ESP_SniperLine and isTank then
                        local turret = char:FindFirstChild("Turret1Base") or char:FindFirstChild("TurretBase") or rootPart
                        local lookDir = turret.CFrame.LookVector
                        local pStart, _ = Camera:WorldToViewportPoint(turret.Position)
                        local pEnd, _ = Camera:WorldToViewportPoint(turret.Position + (lookDir * 1000))
                        local myPos = LocalPlayer.Character and LocalPlayer.Character.HumanoidRootPart.Position or Camera.CFrame.Position
                        local dirToMe = (myPos - turret.Position).Unit
                        
                        if lookDir:Dot(dirToMe) > 0.8 then
                            d.SniperLine.Visible = true
                            d.SniperLine.From = Vector2.new(pStart.X, pStart.Y)
                            d.SniperLine.To = Vector2.new(pEnd.X, pEnd.Y)
                            d.SniperLine.Color = Config.Color_Sniper
                        else d.SniperLine.Visible = false end
                    else d.SniperLine.Visible = false end

                    d.Distance.Visible = true
                    d.Distance.Text = "[" .. math.floor(dist) .. "m]"
                    d.Distance.Position = Vector2.new(pos.X, pos.Y + boxHeight/2 + 4)

                else
                    DestroyPlayerVisuals(player)
                end
            else
                DestroyPlayerVisuals(player)
            end
        end
    end
end)
