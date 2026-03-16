-- SCRIPT REFEITO PARA TSB (MOBILE)
_G.PerfectBlockEnabled = true
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local vim = game:GetService("VirtualInputManager")

local lp = Players.LocalPlayer

-- Interface Roxo/Preto
local sg = Instance.new("ScreenGui", lp.PlayerGui)
sg.Name = "TSB_AutoBlock"
local btn = Instance.new("TextButton", sg)
btn.Size = UDim2.new(0, 80, 0, 80)
btn.Position = UDim2.new(0.5, -40, 0.05, 0)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 25
btn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 20)

local function update()
    btn.Text = _G.PerfectBlockEnabled and "ON" or "OFF"
    btn.BackgroundColor3 = _G.PerfectBlockEnabled and Color3.fromRGB(138, 43, 226) or Color3.fromRGB(0, 0, 0)
    -- Anti-Lag
    if _G.PerfectBlockEnabled then
        settings().Rendering.QualityLevel = 1
    end
end

btn.MouseButton1Click:Connect(function()
    _G.PerfectBlockEnabled = !_G.PerfectBlockEnabled
    update()
end)
update()

-- Função de Bloqueio via Tecla F (Funciona no TSB Mobile)
local function block(state)
    vim:SendKeyEvent(state, Enum.KeyCode.F, false, game)
end

-- Função de Clique (M1)
local function click()
    vim:SendMouseButtonEvent(0, 0, 0, true, game, 0)
    task.wait(0.05)
    vim:SendMouseButtonEvent(0, 0, 0, false, game, 0)
end

RunService.Heartbeat:Connect(function()
    if not _G.PerfectBlockEnabled then return end
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    for _, enemy in pairs(Players:GetPlayers()) do
        if enemy ~= lp and enemy.Character then
            local eRoot = enemy.Character:FindFirstChild("HumanoidRootPart")
            local eHum = enemy.Character:FindFirstChild("Humanoid")
            
            if eRoot and eHum and (root.Position - eRoot.Position).Magnitude < 15 then
                local anim = eHum:FindFirstChildOfClass("Animator")
                if anim then
                    for _, track in pairs(anim:GetPlayingAnimationTracks()) do
                        -- Detecção de ataque do TSB
                        if track.IsPlaying and track.TimePosition < 0.15 then
                            block(true) -- Aperta F
                            task.wait(0.3)
                            block(false) -- Solta F
                            click() -- Contra-ataca
                            break
                        end
                    end
                end
            end
        end
    end
end)
