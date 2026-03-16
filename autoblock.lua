-- Versão Ultra-Compatível para Mobile
_G.PerfectBlockEnabled = true
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")

local lp = Players.LocalPlayer

-- 1. Interface Melhorada
local sg = Instance.new("ScreenGui", lp.PlayerGui)
sg.Name = "AutoBlockUI"
local btn = Instance.new("TextButton", sg)
btn.Size = UDim2.new(0, 80, 0, 80)
btn.Position = UDim2.new(0.5, -40, 0.1, 0)
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 15)

local function update()
    btn.Text = _G.PerfectBlockEnabled and "ON" or "OFF"
    btn.BackgroundColor3 = _G.PerfectBlockEnabled and Color3.fromRGB(138, 43, 226) or Color3.fromRGB(0, 0, 0)
end

btn.MouseButton1Click:Connect(function()
    _G.PerfectBlockEnabled = !_G.PerfectBlockEnabled
    update()
end)
update()

-- 2. Função de Bloqueio Inteligente
local function pressBlock(state)
    -- Tenta clicar no botão da tela
    local names = {"Block", "Guard", "Defense", "Shield", "Button1", "F"}
    for _, name in pairs(names) do
        local b = lp.PlayerGui:FindFirstChild(name, true)
        if b and b:IsA("GuiButton") and b.Visible then
            if state == "Began" then
                -- Simula o toque real no mobile
                VIM:SendMouseButtonEvent(b.AbsolutePosition.X + (b.AbsoluteSize.X/2), b.AbsolutePosition.Y + (b.AbsoluteSize.Y/2), 0, true, game, 0)
            else
                VIM:SendMouseButtonEvent(b.AbsolutePosition.X + (b.AbsoluteSize.X/2), b.AbsolutePosition.Y + (b.AbsoluteSize.Y/2), 0, false, game, 0)
            end
            return
        end
    end
end

-- 3. Loop de Detecção
RunService.Heartbeat:Connect(function()
    if not _G.PerfectBlockEnabled then return end
    local char = lp.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    for _, enemy in pairs(Players:GetPlayers()) do
        if enemy ~= lp and enemy.Character then
            local eRoot = enemy.Character:FindFirstChild("HumanoidRootPart")
            local eHum = enemy.Character:FindFirstChild("Humanoid")
            
            if eRoot and eHum and (char.HumanoidRootPart.Position - eRoot.Position).Magnitude < 15 then
                local anim = eHum:FindFirstChildOfClass("Animator")
                if anim then
                    for _, t in pairs(anim:GetPlayingAnimationTracks()) do
                        -- Detecção de ataque mais sensível
                        if t.IsPlaying and t.TimePosition > 0 and t.TimePosition < 0.2 then
                            pressBlock("Began")
                            task.wait(0.3)
                            pressBlock("Ended")
                            -- Contra-ataque
                            VIM:SendMouseButtonEvent(500, 500, 0, true, game, 0) -- Clique genérico no meio
                            task.wait(0.05)
                            VIM:SendMouseButtonEvent(500, 500, 0, false, game, 0)
                            break
                        end
                    end
                end
            end
        end
    end
end)
