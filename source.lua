local Player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")

local estados = {avanzar = false, afk = false, moto = false, cajas = false, min = false}
local puntosCajas = {{pos = Vector3.new(-1979.5, -120.4, -7474.5)}, {pos = Vector3.new(-1881.4, -120.4, -7418.3)}}

-- [INTERFAZ]
local sg = Instance.new("ScreenGui", Player:WaitForChild("PlayerGui"))
sg.Name = "RideStorm_V_STEALTH_FINAL"
sg.ResetOnSpawn = false

local main = Instance.new("Frame", sg)
main.Size, main.Position = UDim2.new(0, 240, 0, 360), UDim2.new(0.5, -120, 0.2, 0)
main.BackgroundColor3, main.Active, main.Draggable = Color3.fromRGB(15, 15, 15), true, true
Instance.new("UICorner", main)

local title = Instance.new("TextLabel", main)
title.Size, title.Position = UDim2.new(1, -40, 0, 40), UDim2.new(0, 10, 0, 0)
title.Text, title.TextColor3, title.Font, title.TextSize = "Ride storm (Farm)", Color3.new(1, 1, 1), "SourceSansBold", 18
title.BackgroundTransparency, title.TextXAlignment = 1, 0

local minBtn = Instance.new("TextButton", main)
minBtn.Size, minBtn.Position = UDim2.new(0, 30, 0, 30), UDim2.new(1, -35, 0, 5)
minBtn.Text, minBtn.BackgroundColor3, minBtn.TextColor3 = "-", Color3.fromRGB(40, 40, 40), Color3.new(1, 1, 1)
Instance.new("UICorner", minBtn)

local container = Instance.new("Frame", main)
container.Size, container.Position, container.BackgroundTransparency = UDim2.new(1, 0, 1, -40), UDim2.new(0, 0, 0, 40), 1

local function crearBtn(txt, y)
    local b = Instance.new("TextButton", container)
    b.Size, b.Position = UDim2.new(0.9, 0, 0, 40), UDim2.new(0.05, 0, 0, y)
    b.BackgroundColor3, b.Text, b.TextColor3, b.Font = Color3.fromRGB(50, 50, 50), txt, Color3.new(1, 1, 1), "SourceSansBold"
    b.TextSize = 14
    Instance.new("UICorner", b)
    return b
end

-- CREACIÓN DE BOTONES CON TEXTOS INICIALES
local bAvanzar = crearBtn("Auto Avanzar (OFF)", 10)
local bCajas = crearBtn("Farm Cajas (OFF)", 60)
local bAFK = crearBtn("Anti-AFK (OFF)", 110)

local warn = Instance.new("TextLabel", container)
warn.Size, warn.Position = UDim2.new(0.9, 0, 0, 40), UDim2.new(0.05, 0, 0, 155)
warn.Text = "[IMPORTANTE] Montarse en la moto y ponerla en Automático antes de activar"
warn.TextColor3, warn.Font, warn.TextSize = Color3.fromRGB(255, 50, 50), "SourceSansBold", 11
warn.TextWrapped, warn.BackgroundTransparency = true, 1

local bMoto = crearBtn("Moto FlyFarm (OFF)", 205)

local footer = Instance.new("TextLabel", container)
footer.Size, footer.Position = UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 250)
footer.Text, footer.TextColor3, footer.BackgroundTransparency = "Tiktok:el_mini_scripter", Color3.fromRGB(150, 150, 150), 1
footer.Font, footer.TextSize = "SourceSansItalic", 14

-- [NOCLIP]
local noclipConn
local function toggleNoclip(on)
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    if on then
        noclipConn = RunService.Stepped:Connect(function()
            if Player.Character then
                for _, v in pairs(Player.Character:GetDescendants()) do
                    if v:IsA("BasePart") then v.CanCollide = false end
                end
            end
        end)
    end
end

-- [LÓGICA AUTO AVANZAR - MODO HOLD (SIN CLICKS REPETIDOS)]
bAvanzar.MouseButton1Click:Connect(function()
    estados.avanzar = not estados.avanzar
    bAvanzar.BackgroundColor3 = estados.avanzar and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(50, 50, 50)
    bAvanzar.Text = estados.avanzar and "Auto Avanzar (ON)" or "Auto Avanzar (OFF)"
    
    local vs = workspace.CurrentCamera.ViewportSize
    local x, y = vs.X * 0.95, vs.Y * 0.82
    
    if estados.avanzar then
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0) -- Mantiene presionado
    else
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0) -- Suelta el botón
    end
end)

-- [LÓGICA MOTO FLY]
bMoto.MouseButton1Click:Connect(function()
    estados.moto = not estados.moto
    bMoto.BackgroundColor3 = estados.moto and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(50, 50, 50)
    bMoto.Text = estados.moto and "Moto FlyFarm (ON)" or "Moto FlyFarm (OFF)"
    
    if estados.moto then
        task.spawn(function()
            local char = Player.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local seat = hum and hum.SeatPart
            if not seat then 
                estados.moto = false
                bMoto.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
                bMoto.Text = "Moto FlyFarm (OFF)"
                return 
            end

            toggleNoclip(true)
            local att0, att1 = Instance.new("Attachment", seat), Instance.new("Attachment", workspace.Terrain)
            local ap, ao = Instance.new("AlignPosition", seat), Instance.new("AlignOrientation", seat)
            ap.Attachment0, ap.Attachment1 = att0, att1
            ap.MaxForce, ap.MaxVelocity, ap.Responsiveness = math.huge, 190, 50
            ao.Attachment0, ao.Attachment1 = att0, att1
            ao.MaxTorque, ao.Responsiveness = math.huge, 50

            local altVuelo = seat.Position + Vector3.new(0, 190, 0)
            att1.WorldPosition = altVuelo
            att1.WorldCFrame = seat.CFrame

            local fSit = RunService.Stepped:Connect(function()
                if estados.moto and seat and hrp then
                    hrp.CFrame = seat.CFrame
                    if hum.SeatPart ~= seat then seat:Sit(hum) end
                end
            end)

            while estados.moto do
                local p1, p2 = altVuelo + Vector3.new(0,0,800), altVuelo + Vector3.new(0,0,-800)
                att1.WorldPosition = p1
                repeat task.wait() until (seat.Position - p1).Magnitude < 35 or not estados.moto
                if not estados.moto then break end
                task.wait(0.5)
                att1.WorldPosition = p2
                att1.WorldPosition = p2
                repeat task.wait() until (seat.Position - p2).Magnitude < 35 or not estados.moto
                if not estados.moto then break end
                task.wait(0.5)
            end

            fSit:Disconnect()
            ap:Destroy(); ao:Destroy()
            toggleNoclip(false)
            if Player.Character then Player.Character:BreakJoints() end 
        end)
    end
end)

-- [FARM CAJAS]
bCajas.MouseButton1Click:Connect(function()
    estados.cajas = not estados.cajas
    bCajas.BackgroundColor3 = estados.cajas and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(50, 50, 50)
    bCajas.Text = estados.cajas and "Farm Cajas (ON)" or "Farm Cajas (OFF)"
    if estados.cajas then task.spawn(function()
        while estados.cajas do
            for _, p in ipairs(puntosCajas) do
                if not estados.cajas then break end
                local hrp = Player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    toggleNoclip(true)
                    local t = TweenService:Create(hrp, TweenInfo.new(2), {CFrame = CFrame.new(p.pos)})
                    t:Play(); t.Completed:Wait(); task.wait(0.5)
                    for _, v in pairs(workspace:GetDescendants()) do
                        if v:IsA("ProximityPrompt") and (hrp.Position - v.Parent:GetPivot().Position).Magnitude < 15 then fireproximityprompt(v) end
                    end
                    toggleNoclip(false)
                end
            end
            task.wait(1.5)
        end
    end) end
end)

-- [ANTI AFK]
bAFK.MouseButton1Click:Connect(function()
    estados.afk = not estados.afk
    bAFK.BackgroundColor3 = estados.afk and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(50, 50, 50)
    bAFK.Text = estados.afk and "Anti-AFK (ON)" or "Anti-AFK (OFF)"
end)

Player.Idled:Connect(function()
    if estados.afk then game:GetService("VirtualUser"):Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame) end
end)

-- [MINIMIZAR]
minBtn.MouseButton1Click:Connect(function()
    estados.min = not estados.min
    main:TweenSize(estados.min and UDim2.new(0, 240, 0, 40) or UDim2.new(0, 240, 0, 360), "Out", "Quart", 0.3, true)
    container.Visible = not estados.min
    minBtn.Text = estados.min and "+" or "-"
end)
