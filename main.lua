-- ==========================================
-- MTC CHEAT | RAYFIELD EDITION (RESTORED & FIXED)
-- ==========================================

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 0: КОНФИГ (ВСЕ ВЫКЛЮЧЕНО)
-- ==========================================
local Config = {
    RemoveFog = false,
    Freecam = false,
    IgnoreTeam = false,
    
    Player_Box = false,
    Player_Name = false,
    Player_Health = false,
    
    Tank_Glow = false,
    Tank_Name = false,
    ESP_SniperLine = false,
    
    Ballistics_Enabled = false,
    Ballistics_Speed = 500,
    
    MaxDist = 2000,
    Color_Enemy = Color3.fromRGB(255, 50, 50),
    Color_Team = Color3.fromRGB(50, 255, 50),
    Color_Tank = Color3.fromRGB(255, 165, 0),
    Color_Sniper = Color3.fromRGB(255, 0, 0),
    Color_Ballistic = Color3.fromRGB(255, 255, 0)
}
-- [КОНЕЦ] МОДУЛЬ 0

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 1: МЕНЮ RAYFIELD
-- ==========================================
local Window = Rayfield:CreateWindow({
   Name = "MTC Cheat | Restored",
   LoadingTitle = "Загрузка...",
   LoadingSubtitle = "by TPYCbl",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false
})

local VisualsTab = Window:CreateTab("Visuals", nil)
local PlayersTab = Window:CreateTab("Players", nil)
local TanksTab = Window:CreateTab("Tanks", nil)
local BallisticsTab = Window:CreateTab("Ballistics", nil)

VisualsTab:CreateToggle({
   Name = "Убрать туман", CurrentValue = false,
   Callback = function(Value) 
       Config.RemoveFog = Value 
       if Value then
           Lighting.FogEnd = 100000
           Lighting.FogStart = 100000
           for _, v in pairs(Lighting:GetChildren()) do
               if v:IsA("Atmosphere") then v.Density = 0; v.Haze = 0 end
           end
       end
   end,
})

VisualsTab:CreateToggle({
   Name = "Свободная камера (Freecam)", CurrentValue = false,
   Callback = function(Value) Config.Freecam = Value end,
})

VisualsTab:CreateToggle({
   Name = "Игнорировать союзников", CurrentValue = false,
   Callback = function(Value) Config.IgnoreTeam = Value end,
})

PlayersTab:CreateToggle({
   Name = "Квадраты (Box)", CurrentValue = false,
   Callback = function(Value) Config.Player_Box = Value end,
})

PlayersTab:CreateToggle({
   Name = "Имена (Name)", CurrentValue = false,
   Callback = function(Value) Config.Player_Name = Value end,
})

PlayersTab:CreateToggle({
   Name = "Здоровье (HP)", CurrentValue = false,
   Callback = function(Value) Config.Player_Health = Value end,
})

TanksTab:CreateToggle({
   Name = "Фуллбрайт (Glow)", CurrentValue = false,
   Callback = function(Value) Config.Tank_Glow = Value end,
})

TanksTab:CreateToggle({
   Name = "Имена (Name)", CurrentValue = false,
   Callback = function(Value) Config.Tank_Name = Value end,
})

TanksTab:CreateToggle({
   Name = "Луч от ствола (Sniper Line)", CurrentValue = false,
   Callback = function(Value) Config.ESP_SniperLine = Value end,
})

BallisticsTab:CreateToggle({
   Name = "Показ Баллистики", CurrentValue = false,
   Callback = function(Value) Config.Ballistics_Enabled = Value end,
})

BallisticsTab:CreateButton({
   Name = "Сделать калибровочный выстрел",
   Callback = function()
       -- Включаем режим калибровки (ждем выстрел)
       Config.IsCalibrating = true
       -- Текст на экране
       Rayfield:Notify({
           Title = "Калибровка",
           Content = "Стреляй из пушки! Скрипт ловит скорость...",
           Duration = 5,
       })
   end,
})
-- [КОНЕЦ] МОДУЛЬ 1

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 2: FREECAM
-- ==========================================
local freecamPos = Vector3.new(0,0,0)
local freecamRot = CFrame.new(0,0,0)
local ControlsFrozen = false

RunService.RenderStepped:Connect(function()
    if Config.Freecam then
        if not ControlsFrozen then
            local char = LocalPlayer.Character
            if char and char:FindFirstChildOfClass("Humanoid") then
                char:FindFirstChildOfClass("Humanoid").WalkSpeed = 0
                char:FindFirstChildOfClass("Humanoid").JumpPower = 0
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
        
        -- Движение на WASD и Space
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then freecamPos = freecamPos + freecamRot.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then freecamPos = freecamPos - freecamRot.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then freecamPos = freecamPos - freecamRot.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then freecamPos = freecamPos + freecamRot.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then freecamPos = freecamPos + Vector3.new(0, speed, 0) end
        
        -- Вращение камеры при зажатой ЛКМ
        local delta = UserInputService:GetMouseDelta()
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            freecamRot = freecamRot * CFrame.Angles(0, math.rad(-delta.X), 0) * CFrame.Angles(math.rad(-delta.Y), 0, 0)
        end
        
        Camera.CFrame = CFrame.new(freecamPos) * freecamRot
    else
        if ControlsFrozen then
            local char = LocalPlayer.Character
            if char and char:FindFirstChildOfClass("Humanoid") then 
                char:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
                char:FindFirstChildOfClass("Humanoid").JumpPower = 50
            end
            ControlsFrozen = false
        end
        if Camera.CameraType == Enum.CameraType.Scriptable then 
            Camera.CameraType = Enum.CameraType.Custom 
        end
    end
end)
-- [КОНЕЦ] МОДУЛЬ 2

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 3: ESP (ПОЛНЫЙ)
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
        for _, obj in pairs(Drawings[player]) do pcall(function() obj:Remove() end) end
        Drawings[player] = nil
    end
end

Players.PlayerRemoving:Connect(DestroyPlayerVisuals)

local function CreateDraw(class, props)
    local obj = Drawing.new(class)
    for k, v in pairs(props) do obj[k] = v end
    return obj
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

            -- Поиск танка
            local isTank = false
            local tankModel = nil
            for _, v in pairs(char:GetDescendants()) do
                if string.find(string.lower(v.Name), "turret") or v.Name == "Hull" then
                    isTank = true
                    tankModel = v.Parent
                    while tankModel and not tankModel:IsA("Model") do tankModel = tankModel.Parent end
                    break
                end
            end

            local rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
            if rootPart then
                local visible = IsVisible(rootPart)
                local dist = (Camera.CFrame.Position - rootPart.Position).Magnitude
                local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                
                if not onScreen or dist > Config.MaxDist then
                    DestroyPlayerVisuals(player)
                    continue
                end

                if not Drawings[player] then
                    Drawings[player] = {
                        Box = CreateDraw("Square", {Thickness = 1.5, Filled = false, Visible = false}),
                        Glow = CreateDraw("Square", {Thickness = 1, Filled = true, Visible = false}),
                        Name = CreateDraw("Text", {Size = 14, Center = true, Outline = true, Visible = false}),
                        HealthBg = CreateDraw("Square", {Thickness = 1, Color = Color3.fromRGB(0, 0, 0), Filled = true, Visible = false}),
                        HealthBar = CreateDraw("Square", {Thickness = 1, Filled = true, Visible = false}),
                        Distance = CreateDraw("Text", {Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255), Visible = false}),
                        SniperLine = CreateDraw("Line", {Thickness = 2, Visible = false})
                    }
                end
                
                local d = Drawings[player]
                local color = Config.Color_Enemy
                if isTank then color = Config.Color_Tank 
                elseif isTeammate then color = Config.Color_Team end

                local baseHeight, baseWidth = 50, 30
                if isTank then baseHeight, baseWidth = 80, 60 end
                local scaleFactor = math.clamp(300 / dist, 0.5, 2.5) 
                local boxHeight = baseHeight * scaleFactor
                local boxWidth = baseWidth * scaleFactor

                -- Фуллбрайт (Танки)
                if isTank and Config.Tank_Glow then
                    d.Glow.Visible = true
                    d.Glow.Color = color
                    d.Glow.Transparency = visible and 0.4 or 0.8
                    d.Glow.Size = Vector2.new(boxWidth, boxHeight)
                    d.Glow.Position = Vector2.new(pos.X - boxWidth/2, pos.Y - boxHeight/2)
                else d.Glow.Visible = false end

                -- Боксы (Пехота)
                if (not isTank and Config.Player_Box) then
                    d.Box.Visible = true
                    d.Box.Color = color
                    d.Box.Size = Vector2.new(boxWidth, boxHeight)
                    d.Box.Position = Vector2.new(pos.X - boxWidth/2, pos.Y - boxHeight/2)
                else d.Box.Visible = false end

                -- Имена
                local showName = (not isTank and Config.Player_Name) or (isTank and Config.Tank_Name)
                if showName then
                    d.Name.Visible = true
                    local displayName = player.Name
                    if isTank then displayName = "[TANK] " .. player.Name end
                    d.Name.Text, d.Name.Color = displayName, color
                    d.Name.Position = Vector2.new(pos.X, pos.Y - boxHeight/2 - 18)
                else d.Name.Visible = false end

                -- Здоровье (HP)
                local humanoid = char:FindFirstChild("Humanoid")
                if not isTank and Config.Player_Health and humanoid and humanoid.MaxHealth > 0 then
                    d.HealthBg.Visible = true
                    d.HealthBar.Visible = true
                    local hpPerc = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
                    local barHeight = boxHeight * hpPerc
                    d.HealthBg.Size = Vector2.new(3, boxHeight)
                    d.HealthBg.Position = Vector2.new(pos.X - boxWidth/2 - 6, pos.Y - boxHeight/2)
                    d.HealthBar.Size = Vector2.new(3, barHeight)
                    d.HealthBar.Position = Vector2.new(pos.X - boxWidth/2 - 6, pos.Y + boxHeight/2 - barHeight)
                    d.HealthBar.Color = Color3.fromRGB(255 * (1 - hpPerc), 255 * hpPerc, 0)
                else 
                    d.HealthBg.Visible = false 
                    d.HealthBar.Visible = false 
                end

                -- Дистанция
                d.Distance.Visible = true
                d.Distance.Text = "[" .. math.floor(dist) .. "m]"
                d.Distance.Position = Vector2.new(pos.X, pos.Y + boxHeight/2 + 4)

                -- Луч ствола
                if Config.ESP_SniperLine and isTank then
                    local barrel = rootPart
                    if tankModel then barrel = tankModel:FindFirstChild("Turret1Base", true) or rootPart end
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
-- [КОНЕЦ] МОДУЛЬ 3

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 4: БАЛЛИСТИКА (ОТ СТВОЛА)
-- ==========================================
local BallisticLines = {}

-- Ловим снаряд для калибровки
workspace.DescendantAdded:Connect(function(obj)
    if obj.Name == "Tank_Projectile" and obj:IsA("BasePart") then
        task.spawn(function()
            local startPos = nil
            for i = 1, 20 do
                task.wait(0.01)
                if obj and obj.Parent then
                    local pos = obj.Position
                    if math.abs(pos.X) < 100000 and math.abs(pos.Z) < 100000 then
                        startPos = pos
                        break
                    end
                end
            end
            
            if not startPos then return end
            local lastPos = startPos
            task.wait(0.1)
            
            if obj and obj.Parent then
                local newPos = obj.Position
                local dist = (newPos - lastPos).Magnitude
                local realSpeed = dist / 0.1
                
                if realSpeed > 50 and realSpeed < 15000 then
                    Config.CalibratedSpeed = realSpeed
                    print("=== СКОРОСТЬ ОБНОВЛЕНА: " .. math.floor(realSpeed) .. " ===")
                    if Config.IsCalibrating then
                        Config.IsCalibrating = false
                        Rayfield:Notify({
                            Title = "Калибровка завершена!",
                            Content = "Скорость: " .. math.floor(realSpeed) .. " studs/s",
                            Duration = 4,
                        })
                    end
                end
            end
        end)
    end
end)

-- Постоянная отрисовка
RunService.RenderStepped:Connect(function()
    for _, line in ipairs(BallisticLines) do pcall(function() line:Remove() end) end
    BallisticLines = {}

    if not Config.Ballistics_Enabled then return end

    local myChar = LocalPlayer.Character
    if not myChar then return end

    -- 1. Ищем ствол (Turret или Barrel) в радиусе 50 стадов от нас
    local barrel = nil
    local myPos = myChar.HumanoidRootPart.Position
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and (string.find(string.lower(v.Name), "turret") or string.find(string.lower(v.Name), "barrel")) then
            if (v.Position - myPos).Magnitude < 50 then
                barrel = v
                break
            end
        end
    end

    -- 2. Если нашли ствол - старт от него. Если нет - от камеры.
    local startPos = barrel and barrel.Position or Camera.CFrame.Position
    local lookDir = Camera.CFrame.LookVector -- Направление ВСЕГДА от прицела (камеры)
    
    local speed = Config.CalibratedSpeed or 3300
    local timeStep = 0.02
    local currentPos = startPos
    local currentVel = lookDir * speed
    local points = {}

    for i = 1, 300 do
        table.insert(points, currentPos)
        currentVel = currentVel + Vector3.new(0, -196.2 * timeStep, 0)
        local nextPos = currentPos + (currentVel * timeStep)
        
        local rayParams = RaycastParams.new()
        rayParams.FilterDescendantsInstances = {myChar}
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local rayResult = workspace:Raycast(currentPos, nextPos - currentPos, rayParams)
        
        if rayResult then
            table.insert(points, rayResult.Position)
            break
        end
        currentPos = nextPos
    end

    for i = 1, #points - 1 do
        local p1, onScreen1 = Camera:WorldToViewportPoint(points[i])
        local p2, onScreen2 = Camera:WorldToViewportPoint(points[i+1])
        
        if onScreen1 and onScreen2 then
            local line = Drawing.new("Line")
            line.From = Vector2.new(p1.X, p1.Y)
            line.To = Vector2.new(p2.X, p2.Y)
            line.Color = Config.Color_Ballistic
            line.Thickness = 2
            line.Visible = true
            table.insert(BallisticLines, line)
        end
    end
end)
-- [КОНЕЦ] МОДУЛЬ 4
