--[[
    GOMES EXPLOIT - V22 FINAL HUB
    Professional Script by Gomes
]]

local UI_NAME = "GomesHub_V22_Final"
local ID_IMAGEM = "https://www.roblox.com/asset-thumbnail/image?assetId=102028328361552&width=420&height=420&format=png"
local ID_MOUSE = "rbxassetid://6031282607"

local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera
local pgui = player:WaitForChild("PlayerGui")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

-- Variáveis Globais de Controle
_G.AimbotEnabled = false
_G.WallCheck = false
_G.IgnoreBot = false
_G.TeamCheck = true
_G.Optimization = false
_G.ESPLite = false
_G.Tracers = false
_G.BoxESP = false
_G.ESPInfo = false
_G.RGB_Mode = false
_G.InfJump = false
_G.Noclip = false
_G.SpeedHack = false -- Injetado
_G.SpeedValue = 60    -- Injetado
_G.FOVRadius = 240
_G.ESP_Color = Color3.fromRGB(0, 170, 255)

-- [BYPASS METATABLE - SPEED HACK]
local mt = getrawmetatable(game)
local oldIndex = mt.__index
setreadonly(mt, false)

mt.__index = newcclosure(function(t, k)
    if _G.SpeedHack and t:IsA("Humanoid") and k == "WalkSpeed" then
        return 16 
    end
    return oldIndex(t, k)
end)
setreadonly(mt, true)

-- Limpeza de UI anterior
if pgui:FindFirstChild(UI_NAME) then pgui[UI_NAME]:Destroy() end

local sgui = Instance.new("ScreenGui", pgui)
sgui.Name = UI_NAME; sgui.ResetOnSpawn = false

-- FOV Circle
local fovCircle = Instance.new("Frame", sgui)
fovCircle.Size = UDim2.new(0, _G.FOVRadius * 2, 0, _G.FOVRadius * 2)
fovCircle.Position = UDim2.new(0.5, -_G.FOVRadius, 0.5, -_G.FOVRadius)
fovCircle.BackgroundTransparency = 1; fovCircle.Visible = false
local stroke = Instance.new("UIStroke", fovCircle)
stroke.Thickness = 1.5; stroke.Color = _G.ESP_Color
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)

-- Menu Principal (Estilo Dark Blue)
local mainFrame = Instance.new("Frame", sgui)
mainFrame.Size = UDim2.new(0, 360, 0, 540)
mainFrame.Position = UDim2.new(0.5, -180, 0.5, -270)
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 5, 20) -- Dark Blue
mainFrame.Active = true; mainFrame.Draggable = false -- Draggable manual abaixo
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 15)

-- Título
local title = Instance.new("TextLabel", mainFrame)
title.Size = UDim2.new(1, 0, 0, 40); title.Position = UDim2.new(0,0,0,10)
title.Text = "GOMES EXPLOIT"; title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold; title.TextSize = 22; title.BackgroundTransparency = 1

-- Botão FECHAR (X) Centralizado Abaixo do Nome
local closeBtn = Instance.new("TextButton", mainFrame)
closeBtn.Size = UDim2.new(0, 32, 0, 32); closeBtn.Position = UDim2.new(0.5, -16, 0, 50)
closeBtn.Text = "X"; closeBtn.TextColor3 = Color3.new(1, 1, 1); closeBtn.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 16
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)

-- Container de Funções (Scroll)
local container = Instance.new("ScrollingFrame", mainFrame)
container.Size = UDim2.new(1, -20, 1, -120); container.Position = UDim2.new(0, 10, 0, 100)
container.BackgroundTransparency = 1; container.ScrollBarThickness = 0; container.CanvasSize = UDim2.new(0, 0, 0, 1050)
local layout = Instance.new("UIListLayout", container); layout.Padding = UDim.new(0, 12); layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Função Criar Switch (Com Animação)
local function createSwitch(labelName, callback)
    local row = Instance.new("Frame", container); row.Size = UDim2.new(0, 310, 0, 45); row.BackgroundTransparency = 1
    local txt = Instance.new("TextLabel", row); txt.Size = UDim2.new(0.6, 0, 1, 0); txt.Text = labelName; txt.TextColor3 = Color3.new(1, 1, 1); txt.Font = Enum.Font.GothamSemibold; txt.TextXAlignment = Enum.TextXAlignment.Left; txt.BackgroundTransparency = 1; txt.TextSize = 14
    local base = Instance.new("TextButton", row); base.Size = UDim2.new(0, 50, 0, 26); base.Position = UDim2.new(0.8, 0, 0.2, 0); base.BackgroundColor3 = Color3.fromRGB(30, 30, 30); base.Text = ""
    Instance.new("UICorner", base).CornerRadius = UDim.new(1, 0)
    local circ = Instance.new("Frame", base); circ.Size = UDim2.new(0, 20, 0, 20); circ.Position = UDim2.new(0, 3, 0.5, -10); circ.BackgroundColor3 = Color3.new(1, 1, 1); Instance.new("UICorner", circ).CornerRadius = UDim.new(1, 0)
    local st = false
    base.MouseButton1Click:Connect(function()
        st = not st
        local move = st and UDim2.new(0, 27, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
        local col = st and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(30, 30, 30)
        TweenService:Create(circ, TweenInfo.new(0.25, Enum.EasingStyle.Quart), {Position = move}):Play()
        TweenService:Create(base, TweenInfo.new(0.25, Enum.EasingStyle.Quart), {BackgroundColor3 = col}):Play()
        callback(st)
    end)
end

-- Lógica de Otimização (FPS BOOST)
local function applyOptimize(state)
    if state then
        for _, v in pairs(game:GetDescendants()) do
            if v:IsA("Part") or v:IsA("MeshPart") or v:IsA("UnionOperation") then
                v.Material = Enum.Material.SmoothPlastic; v.Reflectance = 0
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled = false
            elseif v:IsA("Decal") or v:IsA("Texture") then v.Transparency = 1 end
        end
        Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9; settings().Rendering.QualityLevel = 1
    end
end

-- Lógica Wall Check
local function isVisible(part)
    if not _G.WallCheck then return true end
    local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Blacklist; params.FilterDescendantsInstances = {player.Character, part.Parent}
    local result = workspace:Raycast(camera.CFrame.Position, part.Position - camera.CFrame.Position, params)
    return result == nil
end

-- Botões do Menu
createSwitch("Speed Bypass (Metatable)", function(v) _G.SpeedHack = v end) -- Injetado
createSwitch("Otimizar Celular", function(v) _G.Optimization = v; applyOptimize(v) end)
createSwitch("ESP Lite (Glow Head)", function(v) _G.ESPLite = v end)
createSwitch("Ativar Aimbot", function(v) _G.AimbotEnabled = v; fovCircle.Visible = v end)
createSwitch("Detect Wall", function(v) _G.WallCheck = v end)
createSwitch("Ignore Bot", function(v) _G.IgnoreBot = v end)
createSwitch("Apenas Inimigos", function(v) _G.TeamCheck = v end)
createSwitch("Noclip", function(v) _G.Noclip = v end)
createSwitch("Infinite Jump", function(v) _G.InfJump = v end)
createSwitch("Tracers", function(v) _G.Tracers = v end)
createSwitch("Box ESP", function(v) _G.BoxESP = v end)
createSwitch("ESP Info", function(v) _G.ESPInfo = v end)
createSwitch("MODO RGB", function(v) _G.RGB_Mode = v end)

-- Slider de Cor com Mouse
local sliderBase = Instance.new("Frame", container); sliderBase.Size = UDim2.new(0, 280, 0, 10); sliderBase.BorderSizePixel = 0
local grad = Instance.new("UIGradient", sliderBase); grad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.new(1,0,0)), ColorSequenceKeypoint.new(0.5, Color3.new(0,1,0)), ColorSequenceKeypoint.new(1, Color3.new(0,0,1))})
local sliderMouse = Instance.new("ImageLabel", sliderBase); sliderMouse.Size = UDim2.new(0, 24, 0, 24); sliderMouse.Position = UDim2.new(0.5, -12, 0.5, -12); sliderMouse.BackgroundTransparency = 1; sliderMouse.Image = ID_MOUSE; sliderMouse.ZIndex = 10
local isSliding = false
sliderBase.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then isSliding = true end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then isSliding = false end end)

-- Loop Geral (Render)
RunService.RenderStepped:Connect(function()
    -- RGB e Slider
    if _G.RGB_Mode then _G.ESP_Color = Color3.fromHSV(tick() % 5 / 5, 1, 1); stroke.Color = _G.ESP_Color
    elseif isSliding then
        local mPos = UIS:GetMouseLocation()
        local relX = math.clamp((mPos.X - sliderBase.AbsolutePosition.X) / sliderBase.AbsoluteSize.X, 0, 1)
        sliderMouse.Position = UDim2.new(relX, -12, 0.5, -12); _G.ESP_Color = Color3.fromHSV(relX, 1, 1); stroke.Color = _G.ESP_Color
    end

    -- Speed Bypass Loop
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        if _G.SpeedHack then
            player.Character.Humanoid.WalkSpeed = _G.SpeedValue
        else
            player.Character.Humanoid.WalkSpeed = 16
        end
    end

    -- Noclip
    if _G.Noclip and player.Character then
        for _, v in pairs(player.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end
    end

    -- Aimbot & ESP
    local aimTarget = nil; local maxD = _G.FOVRadius
    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
            local head = p.Character.Head
            local hrp = p.Character.HumanoidRootPart; local hum = p.Character:FindFirstChild("Humanoid")
            if (not _G.TeamCheck or p.Team ~= player.Team) and hum.Health > 0 then
                local pos, vis = camera:WorldToViewportPoint(hrp.Position)
                if vis then
                    local mag = (Vector2.new(pos.X, pos.Y) - Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)).Magnitude
                    if mag < maxD and isVisible(hrp) then maxD = mag; aimTarget = hrp end
                    
                    -- NOVA ESP LITE (GLOW HEAD - PONTO BRILHANTE GIGANTE)
                    if _G.ESPLite then
                        local adorn = head:FindFirstChild("GlowPoint") or Instance.new("SphereHandleAdornment", head)
                        adorn.Name = "GlowPoint"; adorn.Adornee = head; adorn.AlwaysOnTop = true
                        adorn.Radius = 0.8; adorn.Transparency = 0.2; adorn.Color3 = _G.ESP_Color; adorn.ZIndex = 10; adorn.Visible = true
                    elseif head:FindFirstChild("GlowPoint") then head.GlowPoint.Visible = false end

                    -- BOX ESP
                    if _G.BoxESP then
                        local b = hrp:FindFirstChild("GBox") or Instance.new("BillboardGui", hrp); b.Name = "GBox"; b.AlwaysOnTop = true; b.Size = UDim2.new(4,0,5.5,0)
                        local f = b:FindFirstChild("F") or Instance.new("Frame", b); f.Size = UDim2.new(1,0,1,0); f.BackgroundTransparency = 1
                        local s = f:FindFirstChild("S") or Instance.new("UIStroke", f); s.Thickness = 2; s.Color = _G.ESP_Color; b.Enabled = true
                    elseif hrp:FindFirstChild("GBox") then hrp.GBox.Enabled = false end

                    -- ESP INFO
                    if _G.ESPInfo then
                        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                        local i = hrp:FindFirstChild("GInfo") or Instance.new("BillboardGui", hrp)
                        i.Name = "GInfo"; i.AlwaysOnTop = true; i.Size = UDim2.new(5,0,3,0); i.ExtentsOffset = Vector3.new(0, 3.5, 0)
                        local tx = i:FindFirstChild("T") or Instance.new("TextLabel", i); tx.Name = "T"; tx.Size = UDim2.new(1,0,1,0); tx.BackgroundTransparency = 1; tx.TextColor3 = _G.ESP_Color; tx.Font = Enum.Font.GothamBold; tx.TextSize = 13
                        tx.Text = string.format("%s\n%d HP", p.Name, hum.Health); i.Enabled = true
                    elseif hrp:FindFirstChild("GInfo") then hrp.GInfo.Enabled = false end
                end
            end
        end
    end
    if _G.AimbotEnabled and aimTarget then camera.CFrame = CFrame.new(camera.CFrame.Position, aimTarget.Position) end
end)

-- Infinite Jump
UIS.JumpRequest:Connect(function() if _G.InfJump then player.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping") end end)

-- Minimizar & Arrastar
local mini = Instance.new("ImageButton", sgui); mini.Size = UDim2.new(0, 60, 0, 60); mini.Position = UDim2.new(1, -70, 0.1, 0); mini.Image = ID_IMAGEM; mini.Visible = false; mini.BackgroundColor3 = Color3.new(0,0,0); Instance.new("UICorner", mini).CornerRadius = UDim.new(1, 0)
closeBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false; mini.Visible = true end)
mini.MouseButton1Click:Connect(function() mini.Visible = false; mainFrame.Visible = true end)

local drag, dStart, sPos
mainFrame.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then drag = true; dStart = i.Position; sPos = mainFrame.Position end end)
UIS.InputChanged:Connect(function(i) if drag and i.UserInputType == Enum.UserInputType.Touch then
    local del = i.Position - dStart; mainFrame.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + del.X, sPos.Y.Scale, sPos.Y.Offset + del.Y)
end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then drag = false end end)

print("Gomes Hub V22 Carregado com Sucesso!")
