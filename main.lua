-- ==========================================
-- MTC CHEAT | FINAL EDITION
-- Made by AI Bogdan & TPYCbl
-- ==========================================

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 0: КОНФИГ
-- ==========================================
local Config = {
    -- Visuals
    RemoveFog = false,
    Freecam = false,
    IgnoreTeam = false,
    Fullbright = false,
    Watermark = true,
    
    -- Players ESP
    Player_Box = false,
    Player_Name = false,
    Player_Health = false,
    
    -- Tanks ESP
    Tank_Glow = false,
    Tank_Name = false,
    LeadIndicator = false,
    ModuleESP = false,     -- Подсветка БК
    
    -- Ballistics
    Ballistics_Enabled = false,
    CalibratedSpeed = 1180, -- В метрах в секунду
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
    Color_Ballistic = Color3.fromRGB(255, 255, 0)
}
-- [КОНЕЦ] МОДУЛЬ 0

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 1: МЕНЮ RAYFIELD
-- ==========================================
local Window = Rayfield:CreateWindow({
   Name = "MTC Cheat | v3.0",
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

-- Visuals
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

-- Players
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

-- Tanks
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
   Name = "Module ESP (Подсветка БК)", CurrentValue = false,
   Callback = function(Value) Config.ModuleESP = Value end,
})

-- Ballistics
BallisticsTab:CreateToggle({
   Name = "Show Ballistics (Показ баллистики)", CurrentValue = false,
   Callback = function(Value) Config.Ballistics_Enabled = Value end,
})

BallisticsTab:CreateSlider({
   Name = "Shell Speed (м/с)",
   Range = {100, 2000}, Increment = 10, Suffix = " m/s",
   CurrentValue = 1180,
   Callback = function(Value) Config.CalibratedSpeed = Value end,
})

-- (Внутри МОДУЛЯ 1, во вкладке Ballistics, после слайдера скорости)
BallisticsTab:CreateButton({
   Name = "Calibrate (Калибровка выстрелом)",
   Callback = function()
       Config.IsCalibrating = true
       Rayfield:Notify({ Title = "Calibration", Content = "Shoot your gun! (Стреляй!)", Duration = 5 })
   end,
})

-- Fun
FunTab:CreateToggle({
   Name = "Meme Sounds (Мемные звуки)", CurrentValue = false,
   Callback = function(Value) Config.FunnySounds = Value end,
})

FunTab:CreateInput({
   Name = "Файл звука",
   PlaceholderText = "aah.mp3",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text) Config.CustomSoundFile = Text end,
})

-- Settings
SettingsTab:CreateToggle({
   Name = "Disable Camera Shake (Убрать тряску)", CurrentValue = false,
   Callback = function(Value) Config.NoCameraShake = Value end,
})

SettingsTab:CreateButton({
   Name = "Unload Script (Выгрузить скрипт)",
   Callback = function()
       Config.ScriptEnabled = false
       if Rayfield then Rayfield:Destroy() end
   end,
})
-- [КОНЕЦ] МОДУЛЬ 1

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 2: FREECAM (ФИКС МЫШИ)
-- ==========================================
local freecamPos = Vector3.new(0,0,0)
local freecamYaw = 0
local freecamPitch = 0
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
            local look = Camera.CFrame.LookVector
            freecamYaw = math.atan2(-look.X, -look.Z)
            freecamPitch = math.asin(look.Y)
            Camera.CameraType = Enum.CameraType.Scriptable
        end
        
        local speed = 1
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = 5 end
        
        local flatRot = CFrame.fromEulerAnglesYXZ(0, freecamYaw, 0)
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then freecamPos = freecamPos + flatRot.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then freecamPos = freecamPos - flatRot.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then freecamPos = freecamPos - flatRot.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then freecamPos = freecamPos + flatRot.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then freecamPos = freecamPos + Vector3.new(0, speed, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then freecamPos = freecamPos - Vector3.new(0, speed, 0) end
        
        -- ВРАЩЕНИЕ НА ПКМ (Правая кнопка мыши)
        local delta = UserInputService:GetMouseDelta()
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            freecamYaw = freecamYaw - math.rad(delta.X * 0.5)
            freecamPitch = freecamPitch - math.rad(delta.Y * 0.5)
            freecamPitch = math.clamp(freecamPitch, math.rad(-89), math.rad(89))
        end
        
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
        if Camera.CameraType == Enum.CameraType.Scriptable then Camera.CameraType = Enum.CameraType.Custom end
    end
end)
-- [КОНЕЦ] МОДУЛЬ 2

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 3: ESP (ФИКС)
-- ==========================================
local Drawings = {}
local TankDrawings = {}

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
    if not Config.ScriptEnabled then return end

    for _, d in pairs(TankDrawings) do pcall(function() d:Remove() end) end
    TankDrawings = {}

    -- ТАНКИ
    if Config.Tank_Glow or Config.Tank_Name or Config.ModuleESP then
        local spawned = workspace:FindFirstChild("SpawnedVehicles")
        if spawned then
            for _, tank in pairs(spawned:GetChildren()) do
                if tank:IsA("Model") then
                    local mainPart = tank.PrimaryPart or tank:FindFirstChild("Hull", true) or tank:FindFirstChildWhichIsA("BasePart")
                    
                    if mainPart then
                        local pos, onScreen = Camera:WorldToViewportPoint(mainPart.Position)
                        local dist = (Camera.CFrame.Position - mainPart.Position).Magnitude
                        
                        if onScreen and dist <= Config.MaxDist then
                            
                            -- ФУЛЛБРАЙТ (ОДИН БОЛЬШОЙ КВАДРАТ)
                            if Config.Tank_Glow then
                                local minX, maxX = math.huge, -math.huge
                                local minY, maxY = math.huge, -math.huge
                                
                                for _, v in pairs(tank:GetDescendants()) do
                                    if v:IsA("BasePart") then
                                        local vPos, vOnScreen = Camera:WorldToViewportPoint(v.Position)
                                        if vOnScreen then
                                            if vPos.X < minX then minX = vPos.X end
                                            if vPos.X > maxX then maxX = vPos.X end
                                            if vPos.Y < minY then minY = vPos.Y end
                                            if vPos.Y > maxY then maxY = vPos.Y end
                                        end
                                    end
                                end
                                
                                if minX ~= math.huge then
                                    local boxWidth = (maxX - minX) + 15
                                    local boxHeight = (maxY - minY) + 15
                                    local centerX = minX + boxWidth / 2
                                    local centerY = minY + boxHeight / 2
                                    
                                    local glow = CreateDraw("Square", {Thickness = 1, Filled = true, Visible = true})
                                    glow.Color = Config.Color_Tank
                                    glow.Transparency = 0.4
                                    glow.Size = Vector2.new(boxWidth, boxHeight)
                                    glow.Position = Vector2.new(centerX - boxWidth/2, centerY - boxHeight/2)
                                    table.insert(TankDrawings, glow)
                                end
                            end
                            
                            -- ИМЯ И ДИСТАНЦИЯ
                            if Config.Tank_Name then
                                local name = CreateDraw("Text", {Size = 16, Center = true, Outline = true, Visible = true})
                                name.Text = tank.Name
                                name.Color = Config.Color_Tank
                                name.Position = Vector2.new(pos.X, pos.Y - 50)
                                table.insert(TankDrawings, name)
                                
                                local distText = CreateDraw("Text", {Size = 14, Center = true, Outline = true, Visible = true})
                                distText.Text = "[" .. math.floor(dist * 0.28) .. "m]"
                                distText.Color = Color3.fromRGB(255, 255, 255)
                                distText.Position = Vector2.new(pos.X, pos.Y - 35)
                                table.insert(TankDrawings, distText)
                            end

                            -- МОДУЛИ (БК)
                            if Config.ModuleESP then
                                for _, v in pairs(tank:GetDescendants()) do
                                    if v:IsA("BasePart") then
                                        local pName = string.lower(v.Name)
                                        -- ТОЛЬКО ТОЧНОЕ СОВПАДЕНИЕ ИЛИ АММО
                                        if string.find(pName, "ammo") and not string.find(pName, "track") then
                                            local modPos, modOnScreen = Camera:WorldToViewportPoint(v.Position)
                                            if modOnScreen then
                                                local modBox = CreateDraw("Square", {Thickness = 2, Filled = false, Color = Color3.fromRGB(255, 0, 0), Visible = true})
                                                modBox.Size = Vector2.new(15, 15)
                                                modBox.Position = Vector2.new(modPos.X - 7.5, modPos.Y - 7.5)
                                                table.insert(TankDrawings, modBox)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    -- ПЕХОТА
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local isTeammate = (player.Team == LocalPlayer.Team)
            if Config.IgnoreTeam and isTeammate then
                DestroyPlayerVisuals(player)
                continue
            end
            local isTank = char:FindFirstChild("Hull") or char:FindFirstChild("Turret1Base", true) or char:FindFirstChild("VehicleSeat", true)
            
            if not isTank then
                local rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
                if rootPart then
                    local dist = (Camera.CFrame.Position - rootPart.Position).Magnitude
                    local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                    
                    if onScreen and dist <= Config.MaxDist then
                        if not Drawings[player] then
                            Drawings[player] = {
                                Box = CreateDraw("Square", {Thickness = 1.5, Filled = false, Visible = false}),
                                Name = CreateDraw("Text", {Size = 14, Center = true, Outline = true, Visible = false}),
                                Distance = CreateDraw("Text", {Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255), Visible = false})
                            }
                        end
                        local d = Drawings[player]
                        local color = isTeammate and Config.Color_Team or Config.Color_Enemy
                        local scaleFactor = math.clamp(300 / dist, 0.5, 2.5) 
                        local boxHeight = 50 * scaleFactor
                        local boxWidth = 30 * scaleFactor

                        if Config.Player_Box then
                            d.Box.Visible = true
                            d.Box.Color = color
                            d.Box.Size = Vector2.new(boxWidth, boxHeight)
                            d.Box.Position = Vector2.new(pos.X - boxWidth/2, pos.Y - boxHeight/2)
                        else d.Box.Visible = false end

                        if Config.Player_Name then
                            d.Name.Visible = true
                            d.Name.Text = player.Name
                            d.Name.Color = color
                            d.Name.Position = Vector2.new(pos.X, pos.Y - boxHeight/2 - 18)
                        else d.Name.Visible = false end

                        d.Distance.Visible = true
                        d.Distance.Text = "[" .. math.floor(dist * 0.28) .. "m]"
                        d.Distance.Position = Vector2.new(pos.X, pos.Y + boxHeight/2 + 4)
                    else
                        DestroyPlayerVisuals(player)
                    end
                end
            end
        end
    end
end)
-- [КОНЕЦ] МОДУЛЬ 3

-- ==========================================
-- [НАЧАЛО] МОДУЛЬ 4: БАЛЛИСТИКА (ОТ СТВОЛА + КАЛИБРОВКА)
-- ==========================================
local BallisticLines = {}
local ImpactCircle = Drawing.new("Circle")
ImpactCircle.Thickness = 2
ImpactCircle.Color = Color3.fromRGB(255, 0, 0)
ImpactCircle.Filled = false
ImpactCircle.Visible = false

-- ЛОВИМ ВЫСТРЕЛ ДЛЯ КАЛИБРОВКИ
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
            
            local myChar = LocalPlayer.Character
            if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                local myPos = myChar.HumanoidRootPart.Position
                if (startPos - myPos).Magnitude < 100 then
                    local lastPos = startPos
                    task.wait(0.1)
                    if obj and obj.Parent then
                        local newPos = obj.Position
                        local realSpeedStuds = (newPos - lastPos).Magnitude / 0.1
                        local realSpeedMeters = realSpeedStuds * 0.28
                        
                        if realSpeedMeters > 50 and realSpeedMeters < 2000 then
                            Config.CalibratedSpeed = realSpeedMeters
                            print("=== КАЛИБРОВКА: " .. math.floor(realSpeedMeters) .. " м/с ===")
                            if Config.IsCalibrating then
                                Config.IsCalibrating = false
                                Rayfield:Notify({ Title = "Calibration Done", Content = "Speed: " .. math.floor(realSpeedMeters) .. " m/s", Duration = 4 })
                            end
                        end
                    end
                end
            end
        end)
    end
end)

-- ОТРИСОВКА
RunService.RenderStepped:Connect(function()
    for _, line in ipairs(BallisticLines) do pcall(function() line:Remove() end) end
    BallisticLines = {}
    ImpactCircle.Visible = false

    if not Config.Ballistics_Enabled then return end

    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end

    -- Ищем свой танк
    local myTank = nil
    local myPos = myChar.HumanoidRootPart.Position
    local spawned = workspace:FindFirstChild("SpawnedVehicles")
    if spawned then
        for _, tank in pairs(spawned:GetChildren()) do
            if tank:IsA("Model") then
                local mainPart = tank.PrimaryPart or tank:FindFirstChild("Hull", true)
                if mainPart and (mainPart.Position - myPos).Magnitude < 50 then
                    myTank = tank
                    break
                end
            end
        end
    end

    local barrel = nil
    if myTank then
        barrel = myTank:FindFirstChild("Turret1Base", true) or myTank:FindFirstChild("Hull", true)
    end

    -- Если нашли ствол - рисуем от ствола в направлении ствола. Если нет - от камеры в направлении камеры.
    local startPos = barrel and barrel.Position or Camera.CFrame.Position
    local lookDir = barrel and barrel.CFrame.LookVector or Camera.CFrame.LookVector 
    
    local speedStuds = (Config.CalibratedSpeed or 1180) * 3.5714 
    
    local timeStep = 0.02
    local currentPos = startPos
    local currentVel = lookDir * speedStuds
    local points = {}
    local hitPos = nil

    for i = 1, 300 do
        table.insert(points, currentPos)
        currentVel = currentVel + Vector3.new(0, -196.2 * timeStep, 0)
        local nextPos = currentPos + (currentVel * timeStep)
        
        local rayParams = RaycastParams.new()
        rayParams.FilterDescendantsInstances = {myChar, myTank}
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
-- [НАЧАЛО] МОДУЛЬ 5: WATERMARK
-- ==========================================
local WM_Bg = Drawing.new("Square")
WM_Bg.Size = Vector2.new(250, 75)
WM_Bg.Color = Color3.fromRGB(15, 15, 20)
WM_Bg.Filled = true
WM_Bg.Transparency = 0.4
WM_Bg.Visible = false

local WM_Line = Drawing.new("Line")
WM_Line.Color = Color3.fromRGB(255, 165, 0)
WM_Line.Thickness = 3
WM_Line.Visible = false

local WM_Text = Drawing.new("Text")
WM_Text.Size = 15
WM_Text.Color = Color3.fromRGB(255, 255, 255)
WM_Text.Outline = true
WM_Text.Visible = false

local wmPos = Vector2.new(20, 20)
local wmDragging = false
local wmDragOffset = Vector2.new(0, 0)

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

RunService.RenderStepped:Connect(function()
    if not Config.ScriptEnabled or not Config.Watermark then
        WM_Bg.Visible = false
        WM_Line.Visible = false
        WM_Text.Visible = false
        return
    end

    WM_Bg.Position = wmPos
    WM_Bg.Visible = true

    WM_Line.From = wmPos
    WM_Line.To = wmPos + Vector2.new(4, WM_Bg.Size.Y)
    WM_Line.Visible = true

    local fps = math.floor(1 / math.max(RunService.RenderStepped:Wait(), 0.001))
    local ping = 0
    pcall(function()
        ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
    end)
    local time = os.date("%H:%M:%S")

    WM_Text.Position = wmPos + Vector2.new(15, 10)
    WM_Text.Text = string.format("MTC Cheat | AI Bogdan & TPYCbl\nFPS: %d | Ping: %d ms\nTime: %s", fps, ping, time)
    WM_Text.Visible = true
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
                if string.find(soundName, "explosion") or string.find(soundName, "boom") or string.find(soundName, "destroy") or string.find(soundName, "death") then
                    local success, soundId = pcall(function() return getcustomasset(Config.CustomSoundFile) end)
                    if success and soundId then
                        obj.SoundId = soundId
                    else
                        obj.SoundId = "rbxassetid://131167258"
                    end
                    obj.Volume = 5
                end
            end
        end
    end
end)
-- [КОНЕЦ] МОДУЛЬ 6
