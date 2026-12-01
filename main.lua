-- ==========================================
-- MTC CHEAT | FINAL WORKING VERSION (HULL FIX)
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
    IgnoreTeam = true,
    Freecam = false,
    
    Player_Box = true,
    Player_Name = true,
    Player_Health = true,
    Tank_Glow = true,
    Tank_Name = true,
    Drone_Box = true,
    Drone_Name = true,
    
    Ballistics_Enabled = true,
    Ballistics_Speed = 500, 
    Ballistics_Splash = 15,
    
    MaxDist = 2000,
    Color_Enemy = Color3.fromRGB(255, 50, 50),
    Color_Team = Color3.fromRGB(50, 255, 50),
    Color_Tank = Color3.fromRGB(255, 165, 0),
    Color_Drone = Color3.fromRGB(200, 50, 255),
    Color_Sniper = Color3.fromRGB(255, 0, 0),
    Color_Ballistic = Color3.fromRGB(255, 255, 0)
}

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
    Tabs = {"Visuals", "Players", "Tanks", "Drones", "Ballistics"}, 
    CurrentTab = "Visuals", TabButtons = {}, ContentButtons = {},
    MouseX = 0, MouseY = 0, Dragging = false, DragOffset = Vector2.new(0,0),
    ClickCooldown = 0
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

local MainFrame = CreateUI("Square", {Size = Vector2.new(500, 360), Color = Color3.fromRGB(15, 15, 20), Filled = true, Visible = true, Transparency = 0.1})
local SideBar = CreateUI("Square", {Size = Vector2.new(120, 360), Color = Color3.fromRGB(20, 20, 28), Filled = true, Visible = true})
local Title = CreateUI("Text", {Text = "MTC Cheat | v2.0", Size = 20, Color = Color3.fromRGB(255, 255, 255), Visible = true, Outline = true})

MainFrame.Position = Vector2.new(150, 150)
SideBar.Position = MainFrame.Position
Title.Position = MainFrame.Position + Vector2.new(15, 15)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mPos = input.Position
        if mPos.X >= MainFrame.Position.X and mPos.X <= MainFrame.Position.X + MainFrame.Size.X and
           mPos.Y >= MainFrame.Position.Y and mPos.Y <= MainFrame.Position.Y + MainFrame.Size.Y then
            if mPos.Y <= MainFrame.Position.Y + 30 then
                UI.Dragging = true
                UI.DragOffset = Vector2.new(mPos.X - MainFrame.Position.X, mPos.Y - MainFrame.Position.Y)
            end
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then UI.Dragging = false end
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
        Title.Position = newPos + Vector2.new(15, 15)
        for _, obj in pairs(UI.Objects) do
            if obj ~= MainFrame and obj ~= SideBar and obj ~= Title then
                obj.Position = obj.Position + delta
            end
        end
    end
end)

local function UpdateContent()
    for _, btn in pairs(UI.ContentButtons) do SafeRemove(btn) end
    UI.ContentButtons = {}

    local startX = MainFrame.Position.X + 140
    local startY = MainFrame.Position.Y + 60
    local spacing = 30

    local function AddToggle(text, key, isEnabled)
        local btn = CreateUI("Text", {
            Text = (isEnabled and "[ ON ] " or "[ OFF ] ") .. text,
            Size = 16,
            Color = isEnabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50),
            Position = Vector2.new(startX, startY), Visible = UI.Open, Outline = true
        })
        table.insert(UI.ContentButtons, btn)
        startY = startY + spacing
    end

    local function AddButton(text)
        local btn = CreateUI("Text", {
            Text = text, Size = 16, Color = Color3.fromRGB(100, 150, 255),
            Position = Vector2.new(startX, startY), Visible = UI.Open, Outline = true
        })
        table.insert(UI.ContentButtons, btn)
        startY = startY + spacing
    end

    if UI.CurrentTab == "Visuals" then
        AddToggle("Убрать туман", "RemoveFog", Config.RemoveFog)
        AddToggle("Луч от ствола", "ESP_SniperLine", Config.ESP_SniperLine)
        AddToggle("Игнор союзников", "IgnoreTeam", Config.IgnoreTeam)
        AddToggle("Свободная камера", "Freecam", Config.Freecam)
    elseif UI.CurrentTab == "Players" then
        AddToggle("Квадраты", "Player_Box", Config.Player_Box)
        AddToggle("Имена", "Player_Name", Config.Player_Name)
        AddToggle("Здоровье", "Player_Health", Config.Player_Health)
    elseif UI.CurrentTab == "Tanks" then
        AddToggle("Фуллбрайт", "Tank_Glow", Config.Tank_Glow)
        AddToggle("Имена", "Tank_Name", Config.Tank_Name)
    elseif UI.CurrentTab == "Drones" then
        AddToggle("Квадраты", "Drone_Box", Config.Drone_Box)
        AddToggle("Имена", "Drone_Name", Config.Drone_Name)
    elseif UI.CurrentTab == "Ballistics" then
        AddToggle("Баллистика", "Ballistics_Enabled", Config.Ballistics_Enabled)
        AddButton("Скорость: " .. Config.Ballistics_Speed .. " (+50)")
        AddButton("Радиус: " .. Config.Ballistics_Splash .. " (+5)")
    end
end

local tabY = 60
for _, tabName in ipairs(UI.Tabs) do
    local btn = CreateUI("Text", {Text = tabName, Size = 16, Color = Color3.fromRGB(150, 150, 150), Visible = true, Position = MainFrame.Position + Vector2.new(15, tabY), Outline = true})
    if tabName == UI.CurrentTab then btn.Color = Color3.fromRGB(255, 255, 255) end
    tabY = tabY + 30
    table.insert(UI.TabButtons, btn)
end
UpdateContent()

RunService.RenderStepped:Connect(function()
    if not UI.Open then return end
    if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        if tick() - UI.ClickCooldown < 0.15 then return end
        UI.ClickCooldown = tick()
        
        local mPos = UserInputService:GetMouseLocation()
        
        for i, btn in ipairs(UI.TabButtons) do
            if mPos.X >= btn.Position.X and mPos.X <= btn.Position.X + btn.TextBounds.X and
               mPos.Y >= btn.Position.Y and mPos.Y <= btn.Position.Y + btn.TextBounds.Y then
                for _, tBtn in pairs(UI.TabButtons) do tBtn.Color = Color3.fromRGB(150, 150, 150) end
                btn.Color = Color3.fromRGB(255, 255, 255)
                UI.CurrentTab = UI.Tabs[i]
                UpdateContent()
                return
            end
        end

        for i, btn in ipairs(UI.ContentButtons) do
            if mPos.X >= btn.Position.X and mPos.X <= btn.Position.X + btn.TextBounds.X and
               mPos.Y >= btn.Position.Y and mPos.Y <= btn.Position.Y + btn.TextBounds.Y then
               
                if UI.CurrentTab == "Ballistics" then
                    if i == 1 then Config.Ballistics_Enabled = not Config.Ballistics_Enabled
                    elseif i == 2 then Config.Ballistics_Speed = Config.Ballistics_Speed + 50
                    elseif i == 3 then Config.Ballistics_Splash = Config.Ballistics_Splash + 5 end
                    UpdateContent()
                    return
                end

                local keys = {}
                if UI.CurrentTab == "Visuals" then keys = {"RemoveFog", "ESP_SniperLine", "IgnoreTeam", "Freecam"}
                elseif UI.CurrentTab == "Players" then keys = {"Player_Box", "Player_Name", "Player_Health"}
                elseif UI.CurrentTab == "Tanks" then keys = {"Tank_Glow", "Tank_Name"}
                elseif UI.CurrentTab == "Drones" then keys = {"Drone_Box", "Drone_Name"} end
                
                if keys[i] then
                    Config[keys[i]] = not Config[keys[i]]
                    UpdateContent()
                end
                return
            end
        end
    end
end)

-- ==========================================
-- FREECAM
-- ==========================================
local freecamPos = Vector3.new(0,0,0)
local freecamRot = CFrame.new(0,0,0)
local ControlsFrozen = false

RunService.RenderStepped:Connect(function()
    if Config.Freecam then
        if not ControlsFrozen then
            local char = LocalPlayer.Character
            if char and char:FindFirstChildOfClass("Humanoid") then
                local humanoid = char:FindFirstChildOfClass("Humanoid")
                humanoid.WalkSpeed = 0
                humanoid.JumpPower = 0
            end
            ControlsFrozen = true
        end

        if Camera.CameraType ~= Enum.CameraType.Scriptable then
            freecamPos = Camera.CFrame.Position
            freecamRot = Camera.CFrame.Rotation
            Camera.CameraType = Enum.CameraType.Scriptable
        end
        
        local speed = 1
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = 5 end
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then freecamPos = freecamPos + freecamRot.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then freecamPos = freecamPos - freecamRot.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then freecamPos = freecamPos - freecamRot.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then freecamPos = freecamPos + freecamRot.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then freecamPos = freecamPos + Vector3.new(0, speed, 0) end
        
        local delta = UserInputService:GetMouseDelta()
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            freecamRot = freecamRot * CFrame.Angles(0, math.rad(-delta.X), 0) * CFrame.Angles(math.rad(-delta.Y), 0, 0)
        end
        
        Camera.CFrame = CFrame.new(freecamPos) * freecamRot
    else
        if ControlsFrozen then
            local char = LocalPlayer.Character
            if char and char:FindFirstChildOfClass("Humanoid") then
                local humanoid = char:FindFirstChildOfClass("Humanoid")
                humanoid.WalkSpeed = 16
                humanoid.JumpPower = 50
            end
            ControlsFrozen = false
        end

        if Camera.CameraType == Enum.CameraType.Scriptable then
            Camera.CameraType = Enum.CameraType.Custom
        end
    end
end)

-- ==========================================
-- ESP (ФИКС ПОД HULL)
-- ==========================================
local Drawings = {}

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
end

Players.PlayerRemoving:Connect(DestroyPlayerVisuals)

-- Функция для поиска модели Hull по сиденью Driver
local function GetTankModel(player)
    local char = player.Character
    if not char then return nil end
    
    -- Ищем внутри персонажа сиденье Driver
    local driverSeat = char:FindFirstChild("Driver", true) or char:FindFirstChild("Driver")
    if driverSeat then
        -- Если сиденье есть, родительская модель - это танк
        local model = driverSeat.Parent
        while model and not model:IsA("Model") do
            model = model.Parent
        end
        if model then return model end
    end
    
    -- Если сиденья нет (или мы смотрим на врага), ищем в Workspace по дистанции
    local myChar = LocalPlayer.Character
    if myChar and myChar:FindFirstChild("HumanoidRootPart") then
        local myPos = myChar.HumanoidRootPart.Position
        local closestModel = nil
        local shortestDist = 999999
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Model") and (v.Name == "Hull" or v.Name == "Tank" or v:FindFirstChild("Turret1Base")) then
                local root = v.PrimaryPart or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChildWhichIsA("BasePart")
                if root then
                    local dist = (root.Position - myPos).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        closestModel = v
                    end
                end
            end
        end
        return closestModel
    end
    return nil
end

RunService.RenderStepped:Connect(function()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local isTeammate = (player.Team == LocalPlayer.Team)
            
            if Config.IgnoreTeam and isTeammate then
                DestroyPlayerVisuals(player)
                continue
            end

            -- Пытаемся найти танк
            local tankModel = GetTankModel(player)
            local isTank = (tankModel ~= nil)
            local isDrone = char:FindFirstChild("Drone") or char:FindFirstChild("Rotor")

            local rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
            if not rootPart then
                for _, v in pairs(char:GetDescendants()) do
                    if v:IsA("BasePart") then rootPart = v; break end
                end
            end

            if rootPart then
                local visible = IsVisible(rootPart)
                local dist = (Camera.CFrame.Position - rootPart.Position).Magnitude
                local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                
                local needVisuals = false
                if (isTank and (Config.Tank_Glow or Config.Tank_Name)) or 
                   (isDrone and (Config.Drone_Box or Config.Drone_Name)) or 
                   (not isTank and not isDrone and (Config.Player_Box or Config.Player_Name or Config.Player_Health)) then
                    needVisuals = true
                end

                if not needVisuals or not onScreen or dist > Config.MaxDist then
                    DestroyPlayerVisuals(player)
                    continue
                end

                if not Drawings[player] then
                    Drawings[player] = {
                        Box = CreateUI("Square", {Thickness = 1.5, Filled = false, Visible = false}),
                        Glow = CreateUI("Square", {Thickness = 1, Filled = true, Visible = false}),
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

                local baseHeight, baseWidth = 50, 30
                if isTank then baseHeight, baseWidth = 80, 60 end
                local scaleFactor = math.clamp(300 / dist, 0.5, 2.5) 
                local boxHeight = baseHeight * scaleFactor
                local boxWidth = baseWidth * scaleFactor

                if isTank and Config.Tank_Glow then
                    d.Glow.Visible = true
                    d.Glow.Color = color
                    d.Glow.Transparency = visible and 0.4 or 0.8
                    d.Glow.Size = Vector2.new(boxWidth, boxHeight)
                    d.Glow.Position = Vector2.new(pos.X - boxWidth/2, pos.Y - boxHeight/2)
                else d.Glow.Visible = false end

                if (not isTank and not isDrone and Config.Player_Box) or (isDrone and Config.Drone_Box) then
                    d.Box.Visible = true
                    d.Box.Color = color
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

                d.Distance.Visible = true
                d.Distance.Text = "[" .. math.floor(dist) .. "m]"
                d.Distance.Position = Vector2.new(pos.X, pos.Y + boxHeight/2 + 4)

                if Config.ESP_SniperLine and isTank and tankModel then
                    -- Берем башню из модели Hull
                    local barrel = tankModel:FindFirstChild("Turret1Base", true) or tankModel:FindFirstChild("Turret2Base", true) or tankModel:FindFirstChild("Turret3Base", true) or rootPart
                    local lookDir = barrel.CFrame.LookVector
                    local pStart, _ = Camera:WorldToViewportPoint(barrel.Position)
                    local pEnd, _ = Camera:WorldToViewportPoint(barrel.Position + (lookDir * 150))
                    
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

-- ==========================================
-- БАЛЛИСТИКА (ОТ TURRET1BASE)
-- ==========================================
local BallisticLines = {}
local SplashCircle = CreateUI("Circle", {Thickness = 2, Color = Config.Color_Ballistic, Filled = false, Visible = false})

RunService.RenderStepped:Connect(function()
    for _, line in ipairs(BallisticLines) do SafeRemove(line) end
    BallisticLines = {}

    if not Config.Ballistics_Enabled then 
        SplashCircle.Visible = false
        return 
    end

    local myChar = LocalPlayer.Character
    if not myChar then return end

    -- Ищем модель нашего танка через сиденье Driver
    local driverSeat = myChar:FindFirstChild("Driver", true) or myChar:FindFirstChild("Driver")
    local myTank = nil
    if driverSeat then
        myTank = driverSeat.Parent
        while myTank and not myTank:IsA("Model") do myTank = myTank.Parent end
    end

    local barrel = nil
    if myTank then
        barrel = myTank:FindFirstChild("Turret1Base", true)
    end

    -- Если не нашли башню танка, стреляем от головы по камере
    if not barrel then
        barrel = myChar:FindFirstChild("HumanoidRootPart")
    end
    if not barrel then return end

    -- Если мы нашли башню, стреляем ОТ СТВОЛА, иначе ОТ КАМЕРЫ
    local startPos = barrel.Position
    local lookDir = barrel.CFrame.LookVector 
    if not myTank then
        lookDir = Camera.CFrame.LookVector 
    end
    
    local timeStep = 0.05
    local currentPos = startPos
    local currentVel = lookDir * Config.Ballistics_Speed
    local points = {}
    local hitPos = nil

    for i = 1, 100 do
        table.insert(points, currentPos)
        currentVel = currentVel + Vector3.new(0, -196.2 * timeStep, 0)
        local nextPos = currentPos + (currentVel * timeStep)
        
        local rayParams = RaycastParams.new()
        rayParams.FilterDescendantsInstances = {myChar}
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local rayResult = workspace:Raycast(currentPos, nextPos - currentPos, rayParams)
        
        if rayResult then
            hitPos = rayResult.Position
            table.insert(points, hitPos)
            break
        end
        currentPos = nextPos
    end

    for i = 1, #points - 1 do
        local p1, onScreen1 = Camera:WorldToViewportPoint(points[i])
        local p2, onScreen2 = Camera:WorldToViewportPoint(points[i+1])
        
        if onScreen1 and onScreen2 then
            local line = CreateUI("Line", {
                From = Vector2.new(p1.X, p1.Y),
                To = Vector2.new(p2.X, p2.Y),
                Color = Config.Color_Ballistic,
                Thickness = 1,
                Visible = true
            })
            table.insert(BallisticLines, line)
        end
    end

    if hitPos then
        local screenHit, onScreenHit = Camera:WorldToViewportPoint(hitPos)
        if onScreenHit then
            local edgePos = Camera:WorldToViewportPoint(hitPos + Vector3.new(Config.Ballistics_Splash, 0, 0))
            local screenRadius = math.abs(screenHit.X - edgePos.X)
            
            SplashCircle.Position = Vector2.new(screenHit.X, screenHit.Y)
            SplashCircle.Radius = screenRadius
            SplashCircle.Visible = true
        end
    else
        SplashCircle.Visible = false
    end
end)
