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
    -- Visuals
    RemoveFog = false,
    Freecam = false,
    IgnoreTeam = false,
    Fullbright = false,
    Watermark = true, -- Инфо-панель
    
    -- Players ESP
    Player_Box = false,
    Player_Name = false,
    Player_Health = false,
    
    -- Tanks ESP
    Tank_Glow = false,
    Tank_Name = false,
    ESP_SniperLine = false,
    LeadIndicator = false,
    ReloadTracker = false, -- Таймер КД
    ReloadTime = 7,        -- Время КД в секундах
    ModuleESP = false,     -- Подсветка БК/Двигателя
    
    -- Ballistics
    Ballistics_Enabled = false,
    Ballistics_Speed = 500,
    CalibratedSpeed = 3300, 
    IsCalibrating = false,  
    
    -- Settings / Effects
    NoCameraShake = false,
    NoEffects = false,
    ScriptEnabled = true,
    
    -- FUN (Звуки)
    FunnySounds = false,
    CustomSoundFile = "aah.mp3",
    
    -- Distance & Colors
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
   Name = "MTC Cheat | v2.0",
   LoadingTitle = "Загрузка...",
   LoadingSubtitle = "Made by AI Bogdan & TPYCbl",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false
})

local VisualsTab = Window:CreateTab("Visuals", nil)
local PlayersTab = Window:CreateTab("Players", nil)
local TanksTab = Window:CreateTab("Tanks", nil)
local BallisticsTab = Window:CreateTab("Ballistics", nil)
local FunTab = Window:CreateTab("Fun", nil)
local SettingsTab = Window:CreateTab("Settings", nil)

-- Визуал
VisualsTab:CreateToggle({
   Name = "Remove Fog (Убрать туман)", CurrentValue = false,
   Callback = function(Value) 
       Config.RemoveFog = Value 
       if Value then
           Lighting.FogEnd = 100000
           Lighting.FogStart = 100000
           for _, v in pairs(Lighting:GetChildren()) do
               if v:IsA("Atmosphere") then v.Density = 0; v.Haze = 0 end
           end
       else
           Lighting.FogEnd = 1000
           Lighting.FogStart = 0
       end
   end,
})

VisualsTab:CreateToggle({
   Name = "Freecam (Свободная камера)", CurrentValue = false,
   Callback = function(Value) Config.Freecam = Value end,
})

VisualsTab:CreateToggle({
   Name = "Fullbright (Полная яркость)", CurrentValue = false,
   Callback = function(Value) 
       if Value then
           Lighting.Brightness = 2
           Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
           Lighting.Ambient = Color3.fromRGB(200, 200, 200)
       else
           Lighting.Brightness = 1
           Lighting.OutdoorAmbient = Color3.fromRGB(100, 100, 100)
           Lighting.Ambient = Color3.fromRGB(50, 50, 50)
       end
   end,
})

VisualsTab:CreateToggle({
   Name = "Ignore Team (Игнорировать союзников)", CurrentValue = false,
   Callback = function(Value) Config.IgnoreTeam = Value end,
})

VisualsTab:CreateToggle({
   Name = "Watermark (Инфо-панель)", CurrentValue = true,
   Callback = function(Value) Config.Watermark = Value end,
})

-- Игроки
PlayersTab:CreateSlider({
   Name = "ESP Max Distance (Дальность в метрах)",
   Range = {50, 2000}, Increment = 50, Suffix = "m",
   CurrentValue = 1000,
   Callback = function(Value) Config.MaxDist = Value / 0.28 end,
})

PlayersTab:CreateToggle({
   Name = "Player Box (Квадраты пехоты)", CurrentValue = false,
   Callback = function(Value) Config.Player_Box = Value end,
})

PlayersTab:CreateToggle({
   Name = "Player Name (Имена пехоты)", CurrentValue = false,
   Callback = function(Value) Config.Player_Name = Value end,
})

PlayersTab:CreateToggle({
   Name = "Player Health (Здоровье пехоты)", CurrentValue = false,
   Callback = function(Value) Config.Player_Health = Value end,
})

-- Танки
TanksTab:CreateToggle({
   Name = "Tank Glow (Фуллбрайт танков)", CurrentValue = false,
   Callback = function(Value) Config.Tank_Glow = Value end,
})

TanksTab:CreateToggle({
   Name = "Tank Name (Имена танков)", CurrentValue = false,
   Callback = function(Value) Config.Tank_Name = Value end,
})

TanksTab:CreateToggle({
   Name = "Lead Indicator (Упреждение)", CurrentValue = false,
   Callback = function(Value) Config.LeadIndicator = Value end,
})

TanksTab:CreateToggle({
   Name = "Reload Tracker (Таймер КД)", CurrentValue = false,
   Callback = function(Value) Config.ReloadTracker = Value end,
})

TanksTab:CreateToggle({
   Name = "Module ESP (Подсветка БК)", CurrentValue = false,
   Callback = function(Value) Config.ModuleESP = Value end,
})

-- Баллистика
BallisticsTab:CreateToggle({
   Name = "Show Ballistics (Показ баллистики)", CurrentValue = false,
   Callback = function(Value) Config.Ballistics_Enabled = Value end,
})

BallisticsTab:CreateSlider({
   Name = "Shell Speed (Скорость снаряда)",
   Range = {100, 15000}, Increment = 10, Suffix = " studs/s",
   CurrentValue = 3300,
   Callback = function(Value) Config.CalibratedSpeed = Value end,
})

BallisticsTab:CreateButton({
   Name = "Calibrate (Калибровка выстрелом)",
   Callback = function()
       Config.IsCalibrating = true
       Rayfield:Notify({ Title = "Calibration", Content = "Shoot your gun! (Стреляй!)", Duration = 5 })
   end,
})

-- Фан (Звуки)
FunTab:CreateToggle({
   Name = "Meme Sounds (Мемные звуки)", CurrentValue = false,
   Callback = function(Value) Config.FunnySounds = Value end,
})

FunTab:CreateInput({
   Name = "Файл звука (например aah.mp3)",
   PlaceholderText = "aah.mp3",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
       Config.CustomSoundFile = Text
   end,
})

-- Настройки
SettingsTab:CreateToggle({
   Name = "Disable Camera Shake (Убрать тряску)", CurrentValue = false,
   Callback = function(Value) Config.NoCameraShake = Value end,
})

SettingsTab:CreateToggle({
   Name = "Disable Effects (Убрать эффекты)", CurrentValue = false,
   Callback = function(Value) Config.NoEffects = Value end,
})

SettingsTab:CreateButton({
   Name = "Unload Script (Выгрузить скрипт)",
   Callback = function()
       Config.ScriptEnabled = false
       if Rayfield then Rayfield:Destroy() end
       print("Script unloaded.")
   end,
})
-- [КОНЕЦ] МОДУЛЬ 1

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 2: FREECAM (ГОРИЗОНТАЛЬНЫЙ)
-- ==========================================
local freecamPos = Vector3.new(0,0,0)
local freecamYaw = 0
local freecamPitch = 0
local ControlsFrozen = false

RunService.RenderStepped:Connect(function()
    if Config.Freecam then
        -- Замораживаем персонажа
        if not ControlsFrozen then
            local char = LocalPlayer.Character
            if char and char:FindFirstChildOfClass("Humanoid") then
                char:FindFirstChildOfClass("Humanoid").WalkSpeed = 0
                char:FindFirstChildOfClass("Humanoid").JumpPower = 0
            end
            ControlsFrozen = true
        end

        -- Инициализация
        if Camera.CameraType ~= Enum.CameraType.Scriptable then
            freecamPos = Camera.CFrame.Position
            local look = Camera.CFrame.LookVector
            freecamYaw = math.atan2(-look.X, -look.Z)
            freecamPitch = math.asin(look.Y)
            Camera.CameraType = Enum.CameraType.Scriptable
        end
        
        -- Движение на WASD (ВСЕГДА ГОРИЗОНТАЛЬНО)
        local speed = 1
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = 5 end
        
        -- Создаем горизонтальный вектор (игнорируем наклон камеры)
        local flatRot = CFrame.fromEulerAnglesYXZ(0, freecamYaw, 0)
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then freecamPos = freecamPos + flatRot.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then freecamPos = freecamPos - flatRot.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then freecamPos = freecamPos - flatRot.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then freecamPos = freecamPos + flatRot.RightVector * speed end
        
        -- Вертикальное движение (Space и Ctrl)
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then freecamPos = freecamPos + Vector3.new(0, speed, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then freecamPos = freecamPos - Vector3.new(0, speed, 0) end
        
        -- Вращение мышкой (ЛКМ)
        local delta = UserInputService:GetMouseDelta()
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            freecamYaw = freecamYaw - math.rad(delta.X * 0.5)
            freecamPitch = freecamPitch - math.rad(delta.Y * 0.5)
            
            -- Ограничиваем наклон (чтобы не переворачивалась)
            freecamPitch = math.clamp(freecamPitch, math.rad(-89), math.rad(89))
        end
        
        -- Применяем позицию и вращение
        Camera.CFrame = CFrame.new(freecamPos) * CFrame.fromEulerAnglesYXZ(freecamPitch, freecamYaw, 0)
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
-- [НАЧАЛО] МОДУЛЬ 3: ESP (ВИЗУАЛЫ + КД + МОДУЛИ)
-- ==========================================
local Drawings = {}
local TankLastShot = {}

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

-- Отслеживаем выстрелы для таймера
workspace.DescendantAdded:Connect(function(obj)
    if obj.Name == "Tank_Projectile" and obj:IsA("BasePart") then
        task.spawn(function()
            for i = 1, 15 do
                task.wait(0.01)
                if obj and obj.Parent then
                    local p = obj.Position
                    if math.abs(p.X) < 100000 then
                        for _, player in pairs(Players:GetPlayers()) do
                            if player.Character then
                                for _, v in pairs(player.Character:GetDescendants()) do
                                    if v:IsA("BasePart") and string.find(string.lower(v.Name), "turret") then
                                        if (v.Position - p).Magnitude < 30 then
                                            TankLastShot[player] = tick()
                                            break
                                        end
                                    end
                                end
                            end
                        end
                        break
                    end
                end
            end
        end)
    end
end)

RunService.RenderStepped:Connect(function()
    if not Config.ScriptEnabled then return end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local isTeammate = (player.Team == LocalPlayer.Team)
            
            if Config.IgnoreTeam and isTeammate then
                DestroyPlayerVisuals(player)
                continue
            end

            local isTank = false
            local tankModel = nil
            for _, v in pairs(char:GetDescendants()) do
                if string.find(string.lower(v.Name), "turret") or v.Name == "Hull" then
                    isTank = true
                    tankModel = v.Parent
                    break
                end
            end

            local rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
            if rootPart then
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
                        Outline = CreateDraw("Square", {Thickness = 2, Filled = false, Visible = false}),
                        Name = CreateDraw("Text", {Size = 14, Center = true, Outline = true, Visible = false}),
                        HealthBg = CreateDraw("Square", {Thickness = 1, Color = Color3.fromRGB(0, 0, 0), Filled = true, Visible = false}),
                        HealthBar = CreateDraw("Square", {Thickness = 1, Filled = true, Visible = false}),
                        Distance = CreateDraw("Text", {Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255), Visible = false}),
                        ReloadText = CreateDraw("Text", {Size = 16, Center = true, Outline = true, Visible = false}),
                        ModuleBox = CreateDraw("Square", {Thickness = 2, Filled = false, Color = Color3.fromRGB(255, 50, 50), Visible = false})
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

                -- Фуллбрайт
                if isTank and Config.Tank_Glow then
                    d.Glow.Visible = true
                    d.Glow.Color = color
                    d.Glow.Transparency = 0.3
                    d.Glow.Size = Vector2.new(boxWidth, boxHeight)
                    d.Glow.Position = Vector2.new(pos.X - boxWidth/2, pos.Y - boxHeight/2)
                    
                    d.Outline.Visible = true
                    d.Outline.Color = color
                    d.Outline.Size = Vector2.new(boxWidth + 2, boxHeight + 2)
                    d.Outline.Position = Vector2.new(pos.X - boxWidth/2 - 1, pos.Y - boxHeight/2 - 1)
                else 
                    d.Glow.Visible = false 
                    d.Outline.Visible = false
                end

                -- Бокс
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
                    if isTank and tankModel then displayName = "[" .. tankModel.Name .. "] " .. player.Name end
                    d.Name.Text, d.Name.Color = displayName, color
                    d.Name.Position = Vector2.new(pos.X, pos.Y - boxHeight/2 - 18)
                else d.Name.Visible = false end

                -- Здоровье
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
                d.Distance.Text = "[" .. math.floor(dist * 0.28) .. "m]"
                d.Distance.Position = Vector2.new(pos.X, pos.Y + boxHeight/2 + 4)

                -- ТАЙМЕР ПЕРЕЗАРЯДКИ
                if isTank and Config.ReloadTracker then
                    local lastShot = TankLastShot[player]
                    if lastShot then
                        local timePassed = tick() - lastShot
                        if timePassed < Config.ReloadTime then
                            local timeLeft = Config.ReloadTime - timePassed
                            d.ReloadText.Visible = true
                            d.ReloadText.Text = string.format("RELOAD: %.1fs", timeLeft)
                            d.ReloadText.Color = Color3.fromRGB(255 * (timePassed / Config.ReloadTime), 255 * (1 - (timePassed / Config.ReloadTime)), 0)
                            d.ReloadText.Position = Vector2.new(pos.X, pos.Y - boxHeight/2 - 38)
                        else
                            d.ReloadText.Visible = true
                            d.ReloadText.Text = "[ DANGER ]"
                            d.ReloadText.Color = Color3.fromRGB(255, 0, 0)
                            d.ReloadText.Position = Vector2.new(pos.X, pos.Y - boxHeight/2 - 38)
                        end
                    else
                        d.ReloadText.Visible = true
                        d.ReloadText.Text = "[ DANGER ]"
                        d.ReloadText.Color = Color3.fromRGB(255, 0, 0)
                        d.ReloadText.Position = Vector2.new(pos.X, pos.Y - boxHeight/2 - 38)
                    end
                else
                    d.ReloadText.Visible = false
                end

                -- ПОДСВЕТКА МОДУЛЕЙ (БК, Двигатель)
                d.ModuleBox.Visible = false
                if isTank and Config.ModuleESP and tankModel then
                    for _, v in pairs(tankModel:GetDescendants()) do
                        if v:IsA("BasePart") and (string.find(string.lower(v.Name), "ammo") or string.find(string.lower(v.Name), "engine")) then
                            local modPos, modOnScreen = Camera:WorldToViewportPoint(v.Position)
                            if modOnScreen then
                                -- Рисуем красный квадрат вокруг модуля
                                d.ModuleBox.Visible = true
                                d.ModuleBox.Size = Vector2.new(15, 15) -- Размер квадрата
                                d.ModuleBox.Position = Vector2.new(modPos.X - 7.5, modPos.Y - 7.5)
                                break -- Рисуем только первый найденный (чтобы не спамило)
                            end
                        end
                    end
                end

            else
                DestroyPlayerVisuals(player)
            end
        end
    end
end)
-- [КОНЕЦ] МОДУЛЬ 3

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 4: БАЛЛИСТИКА
-- ==========================================
local BallisticLines = {}
local ImpactCircle = Drawing.new("Circle")
ImpactCircle.Thickness = 2
ImpactCircle.Color = Color3.fromRGB(255, 0, 0)
ImpactCircle.Filled = false
ImpactCircle.Visible = false

-- Ловим снаряд (Авто-калибровка + Трекер КД)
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
            
            -- 1. АВТО-КАЛИБРОВКА (если снаряд наш)
            local myChar = LocalPlayer.Character
            if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                local myPos = myChar.HumanoidRootPart.Position
                if (startPos - myPos).Magnitude < 100 then
                    local lastPos = startPos
                    task.wait(0.1)
                    if obj and obj.Parent then
                        local newPos = obj.Position
                        local realSpeed = (newPos - lastPos).Magnitude / 0.1
                        if realSpeed > 50 and realSpeed < 15000 then
                            Config.CalibratedSpeed = realSpeed
                        end
                    end
                end
            end
        end)
    end
end)

-- Отрисовка баллистики
RunService.RenderStepped:Connect(function()
    for _, line in ipairs(BallisticLines) do pcall(function() line:Remove() end) end
    BallisticLines = {}
    ImpactCircle.Visible = false

    if not Config.Ballistics_Enabled then return end

    local myChar = LocalPlayer.Character
    if not myChar then return end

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

    local startPos = barrel and barrel.Position or Camera.CFrame.Position
    local lookDir = Camera.CFrame.LookVector 
    local speed = Config.CalibratedSpeed or 3300
    
    local timeStep = 0.02
    local currentPos = startPos
    local currentVel = lookDir * speed
    local points = {}
    local hitPos = nil

    for i = 1, 300 do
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
            local line = Drawing.new("Line")
            line.From = Vector2.new(p1.X, p1.Y)
            line.To = Vector2.new(p2.X, p2.Y)
            line.Color = Config.Color_Ballistic
            line.Thickness = 2
            line.Visible = true
            table.insert(BallisticLines, line)
        end
    end

    if hitPos then
        local hitScreen, onScreen = Camera:WorldToViewportPoint(hitPos)
        if onScreen then
            local edgeScreen, _ = Camera:WorldToViewportPoint(hitPos + Vector3.new(5, 0, 0))
            ImpactCircle.Position = Vector2.new(hitScreen.X, hitScreen.Y)
            ImpactCircle.Radius = math.abs(hitScreen.X - edgeScreen.X)
            ImpactCircle.Visible = true
        end
    end
end)
-- [КОНЕЦ] МОДУЛЬ 4

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 5: EFFECTS & RELOAD
-- ==========================================
-- Скрываем эффекты выстрелов (частицы, следы)
workspace.DescendantAdded:Connect(function(obj)
    if not Config.ScriptEnabled then return end
    if Config.NoEffects then
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") then
            task.delay(0.1, function()
                if obj and obj.Parent then
                    obj.Enabled = false
                end
            end)
        end
    end
end)

-- Отображение перезарядки над танком (очень грубо, по таймеру)
-- ВНИМАНИЕ: Мы не знаем реальную перезарядку, поэтому ставим 5 секунд после выстрела.
local ReloadText = Drawing.new("Text")
ReloadText.Size = 16
ReloadText.Color = Color3.fromRGB(255, 100, 100)
ReloadText.Outline = true
ReloadText.Visible = false

local lastShotTime = 0
-- Ловим выстрел (свой или чужой)
workspace.DescendantAdded:Connect(function(obj)
    if obj.Name == "Tank_Projectile" then
        lastShotTime = tick()
    end
end)

RunService.RenderStepped:Connect(function()
    if not Config.ScriptEnabled then return end
    
    -- Показываем перезарядку, если с последнего выстрела прошло меньше 5 секунд
    if tick() - lastShotTime < 5 then
        local myChar = LocalPlayer.Character
        if myChar and myChar:FindFirstChild("HumanoidRootPart") then
            local pos = myChar.HumanoidRootPart.Position + Vector3.new(0, 3, 0)
            local screenPos, onScreen = Camera:WorldToViewportPoint(pos)
            if onScreen then
                ReloadText.Position = Vector2.new(screenPos.X, screenPos.Y - 30)
                ReloadText.Text = "RELOADING: " .. string.format("%.1f", 5 - (tick() - lastShotTime)) .. "s"
                ReloadText.Visible = true
            else
                ReloadText.Visible = false
            end
        end
    else
        ReloadText.Visible = false
    end
end)
-- [КОНЕЦ] МОДУЛЬ 5

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 6: FUN (ЗВУКИ)
-- ==========================================
workspace.DescendantAdded:Connect(function(obj)
    if not Config.ScriptEnabled then return end
    if Config.FunnySounds then
        if obj:IsA("Sound") then
            task.wait(0.05)
            
            if obj and obj.Parent then
                local soundName = string.lower(obj.Name)
                if string.find(soundName, "explosion") or 
                   string.find(soundName, "boom") or 
                   string.find(soundName, "destroy") or
                   string.find(soundName, "death") then
                   
                    -- Пытаемся загрузить локальный файл
                    local success, soundId = pcall(function()
                        return getcustomasset(Config.CustomSoundFile)
                    end)
                    
                    if success and soundId then
                        obj.SoundId = soundId
                    else
                        -- Если файл не найден, ставим стандартный Vine Boom
                        obj.SoundId = "rbxassetid://131167258"
                        print("Файл " .. Config.CustomSoundFile .. " не найден в папке экзекутора!")
                    end
                    
                    obj.Volume = 5
                    obj.PlaybackSpeed = 1
                end
            end
        end
    end
end)
-- [КОНЕЦ] МОДУЛЬ 6

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 7: WATERMARK (ИНФО-ПАНЕЛЬ)
-- ==========================================
local WM_Bg = Drawing.new("Square")
WM_Bg.Size = Vector2.new(220, 75)
WM_Bg.Color = Color3.fromRGB(15, 15, 20)
WM_Bg.Filled = true
WM_Bg.Transparency = 0.4
WM_Bg.Visible = false

local WM_Line = Drawing.new("Line")
WM_Line.Color = Color3.fromRGB(255, 165, 0) -- Оранжевая полоска как на иконке
WM_Line.Thickness = 3
WM_Line.Visible = false

local WM_Text = Drawing.new("Text")
WM_Text.Size = 16
WM_Text.Color = Color3.fromRGB(255, 255, 255)
WM_Text.Outline = true
WM_Text.Visible = false

local wmPos = Vector2.new(20, 20) -- Начальная позиция
local wmDragging = false
local wmDragOffset = Vector2.new(0, 0)

-- Перетаскивание Watermark
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe or not Config.Watermark then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mPos = input.Position
        if mPos.X >= wmPos.X and mPos.X <= wmPos.X + WM_Bg.Size.X and
           mPos.Y >= wmPos.Y and mPos.Y <= wmPos.Y + WM_Bg.Size.Y then
            wmDragging = true
            wmDragOffset = Vector2.new(mPos.X - wmPos.X, mPos.Y - wmPos.Y)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        wmDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        if wmDragging then
            local mPos = input.Position
            wmPos = Vector2.new(mPos.X - wmDragOffset.X, mPos.Y - wmDragOffset.Y)
        end
    end
end)

-- Обновление текста каждый кадр
RunService.RenderStepped:Connect(function()
    if not Config.ScriptEnabled or not Config.Watermark then
        WM_Bg.Visible = false
        WM_Line.Visible = false
        WM_Text.Visible = false
        return
    end

    WM_Bg.Position = wmPos
    WM_Bg.Visible = true

    WM_Line.From = wmPos + Vector2.new(0, 0)
    WM_Line.To = wmPos + Vector2.new(4, WM_Bg.Size.Y)
    WM_Line.Visible = true

    -- Получаем пинг и FPS
    local fps = math.floor(1 / RunService.RenderStepped:Wait())
    -- ВАЖНО: Wait() в RenderStepped может подлагивать, используем встроенный метод
    local realFps = math.floor(workspace:GetRealPhysicsFPS())
    local ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
    
    -- Время
    local time = os.date("%H:%M:%S")

    WM_Text.Position = wmPos + Vector2.new(15, 10)
    WM_Text.Text = string.format("MTC Cheat | AI Bogdan & TPYCbl\nFPS: %d | Ping: %d ms\nTime: %s", realFps, ping, time)
    WM_Text.Visible = true
end)
-- [КОНЕЦ] МОДУЛЬ 7
