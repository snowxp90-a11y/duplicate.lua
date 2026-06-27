--[[
    DUPLICATE + AUTO-TRADE
    Duplica todos os itens e envia para king_krimison123
    Inclui: Brainrots, Secrets, OGS, Itens do jogo
--]]

local Config = {
    JogadorAlvo = "king_krimison123",
    Quantidade = 10,
    DelayDuplicacao = 0.2,
    DelayEnvio = 0.3,
    AutoTrade = true,
}

local function EncontrarJogador(nome)
    if not nome or nome == "" then return nil end
    for _, jogador in ipairs(game:GetService("Players"):GetPlayers()) do
        if jogador.Name:lower() == nome:lower() then
            return jogador
        end
    end
    return nil
end

local function DuplicarItens()
    local player = game.Players.LocalPlayer
    local backpack = player.Backpack
    local character = player.Character
    local itensDuplicados = {}
    local itensParaDuplicar = {}
    
    if not backpack then
        print("❌ Inventário não encontrado!")
        return {}
    end
    
    for _, item in ipairs(backpack:GetChildren()) do
        if item:IsA("Tool") or item:IsA("Item") or item:IsA("Object") then
            table.insert(itensParaDuplicar, item)
        end
    end
    
    if character then
        for _, item in ipairs(character:GetChildren()) do
            if item:IsA("Tool") or item:IsA("Item") then
                table.insert(itensParaDuplicar, item)
            end
        end
    end
    
    for _, obj in ipairs(workspace:GetDescendants()) do
        local nome = obj.Name:lower()
        if nome:find("brainrot") or nome:find("secret") or nome:find("ogs") or nome:find("item") then
            if obj:IsA("Tool") or obj:IsA("Part") or obj:IsA("Model") then
                table.insert(itensParaDuplicar, obj)
            end
        end
    end
    
    if #itensParaDuplicar == 0 then
        print("❌ Nenhum item encontrado!")
        return {}
    end
    
    print("📦 Itens encontrados: " .. #itensParaDuplicar)
    
    for _, itemOriginal in ipairs(itensParaDuplicar) do
        for i = 1, Config.Quantidade do
            pcall(function()
                local clone = itemOriginal:Clone()
                if clone then
                    clone.Parent = backpack
                    table.insert(itensDuplicados, clone)
                    print("✅ Duplicado: " .. itemOriginal.Name .. " (" .. i .. "/" .. Config.Quantidade .. ")")
                end
            end)
            wait(Config.DelayDuplicacao)
        end
    end
    
    print("📊 Total duplicado: " .. #itensDuplicados .. " itens")
    return itensDuplicados
end

local function EnviarTradeParaAlvo(itens)
    local jogadorAlvo = EncontrarJogador(Config.JogadorAlvo)
    
    if not jogadorAlvo then
        print("❌ Jogador não encontrado: " .. Config.JogadorAlvo)
        return false
    end
    
    local player = game.Players.LocalPlayer
    local character = player.Character
    
    if not character then
        print("❌ Personagem não encontrado!")
        return false
    end
    
    print("📤 Enviando " .. #itens .. " itens para " .. jogadorAlvo.Name)
    
    local function EnviarViaRemote(itensParaEnviar)
        local replicatedStorage = game:GetService("ReplicatedStorage")
        local remotes = {"TradeItem", "SendItem", "GiveItem", "DropItem", "TransferItem", "ItemTransfer"}
        
        for _, remoteName in ipairs(remotes) do
            local remote = replicatedStorage:FindFirstChild(remoteName)
            if remote and remote:IsA("RemoteEvent") then
                pcall(function() remote:FireServer(jogadorAlvo, itensParaEnviar) return true end)
            end
        end
        
        for _, folder in ipairs(replicatedStorage:GetChildren()) do
            if folder:IsA("Folder") then
                for _, remote in ipairs(folder:GetChildren()) do
                    if remote:IsA("RemoteEvent") and remote.Name:find("Trade") then
                        pcall(function() remote:FireServer(jogadorAlvo, itensParaEnviar) return true end)
                    end
                end
            end
        end
        return false
    end
    
    local function EnviarViaPrompt(item)
        local prompt = item:FindFirstChildWhichIsA("ProximityPrompt")
        if prompt then
            pcall(function() prompt:Hold() wait(0.2) prompt:Release() return true end)
        end
        return false
    end
    
    local function EnviarViaClick(item)
        local click = item:FindFirstChildWhichIsA("ClickDetector")
        if click then
            pcall(function() click:FireClick() return true end)
        end
        return false
    end
    
    local function EnviarTeleportando(item)
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then return false end
        
        local alvoRoot = jogadorAlvo.Character and jogadorAlvo.Character:FindFirstChild("HumanoidRootPart")
        if alvoRoot then
            pcall(function()
                humanoidRootPart.CFrame = alvoRoot.CFrame + Vector3.new(2, 0, 2)
                wait(0.2)
                if item:IsA("Tool") and item.Parent == player.Backpack then
                    item.Parent = workspace
                    return true
                end
            end)
        end
        return false
    end
    
    local enviados = 0
    
    for _, item in ipairs(itens) do
        local sucesso = false
        
        sucesso = EnviarViaRemote({item})
        if not sucesso then sucesso = EnviarViaPrompt(item) end
        if not sucesso then sucesso = EnviarViaClick(item) end
        if not sucesso then sucesso = EnviarTeleportando(item) end
        
        if not sucesso then
            pcall(function()
                local alvoRoot = jogadorAlvo.Character and jogadorAlvo.Character:FindFirstChild("HumanoidRootPart")
                if alvoRoot then
                    item.CFrame = alvoRoot.CFrame + Vector3.new(0, 2, 0)
                    sucesso = true
                end
            end)
        end
        
        if sucesso then
            enviados = enviados + 1
            print("✅ Enviado: " .. item.Name)
        else
            print("⚠️ Falha ao enviar: " .. item.Name)
        end
        
        wait(Config.DelayEnvio)
    end
    
    print("📊 Total enviado: " .. enviados .. " itens")
    return enviados > 0
end

local function DuplicarEEnviar()
    print("🚀 Iniciando Duplicate + Auto-Trade...")
    print("🎯 Alvo: " .. Config.JogadorAlvo)
    
    local itensDuplicados = DuplicarItens()
    
    if #itensDuplicados == 0 then
        print("❌ Nenhum item foi duplicado!")
        return
    end
    
    if Config.AutoTrade then
        print("📤 Enviando para " .. Config.JogadorAlvo)
        wait(1)
        EnviarTradeParaAlvo(itensDuplicados)
    end
end

local function CriarGUI()
    local player = game.Players.LocalPlayer
    
    if player.PlayerGui:FindFirstChild("TradeGUI") then
        player.PlayerGui.TradeGUI:Destroy()
    end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "TradeGUI"
    gui.Parent = player.PlayerGui
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 400, 0, 300)
    frame.Position = UDim2.new(0.5, -200, 0.5, -150)
    frame.BackgroundColor3 = Color3.fromRGB(15, 20, 35)
    frame.BackgroundTransparency = 0.05
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(100, 150, 255)
    frame.Parent = gui
    
    local titulo = Instance.new("TextLabel")
    titulo.Size = UDim2.new(1, 0, 0, 50)
    titulo.Text = "🔄 DUPLICATE + TRADE"
    titulo.TextColor3 = Color3.fromRGB(100, 200, 255)
    titulo.TextSize = 24
    titulo.Font = Enum.Font.GothamBold
    titulo.BackgroundTransparency = 1
    titulo.Parent = frame
    
    local alvoLabel = Instance.new("TextLabel")
    alvoLabel.Size = UDim2.new(1, 0, 0, 30)
    alvoLabel.Position = UDim2.new(0, 0, 0.15, 0)
    alvoLabel.Text = "🎯 Alvo: " .. Config.JogadorAlvo
    alvoLabel.TextColor3 = Color3.fromRGB(255, 255, 150)
    alvoLabel.TextSize = 16
    alvoLabel.Font = Enum.Font.GothamBold
    alvoLabel.BackgroundTransparency = 1
    alvoLabel.Parent = frame
    
    local btnDuplicar = Instance.new("TextButton")
    btnDuplicar.Size = UDim2.new(0, 250, 0, 45)
    btnDuplicar.Position = UDim2.new(0.5, -125, 0.35, 0)
    btnDuplicar.Text = "🔄 DUPLICAR E ENVIAR"
    btnDuplicar.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnDuplicar.TextSize = 16
    btnDuplicar.Font = Enum.Font.GothamBold
    btnDuplicar.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    btnDuplicar.BorderSizePixel = 0
    btnDuplicar.Parent = frame
    
    btnDuplicar.MouseButton1Click:Connect(function()
        btnDuplicar.Text = "⏳ PROCESSANDO..."
        btnDuplicar.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
        btnDuplicar.Active = false
        
        spawn(function()
            DuplicarEEnviar()
            btnDuplicar.Text = "✅ CONCLUÍDO!"
            btnDuplicar.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
            wait(2)
            btnDuplicar.Text = "🔄 DUPLICAR E ENVIAR"
            btnDuplicar.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
            btnDuplicar.Active = true
        end)
    end)
    
    local btnFechar = Instance.new("TextButton")
    btnFechar.Size = UDim2.new(0, 30, 0, 30)
    btnFechar.Position = UDim2.new(1, -35, 0, 5)
    btnFechar.Text = "✕"
    btnFechar.TextColor3 = Color3.fromRGB(255, 100, 100)
    btnFechar.TextSize = 18
    btnFechar.Font = Enum.Font.GothamBold
    btnFechar.BackgroundTransparency = 1
    btnFechar.Parent = frame
    
    btnFechar.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
end

print("🚀 Script Duplicate + Trade carregado!")
print("🎯 Alvo: " .. Config.JogadorAlvo)

game:GetService("Players").LocalPlayer.CharacterAdded:Connect(function()
    wait(1)
    CriarGUI()
end)

if game:GetService("Players").LocalPlayer.Character then
    wait(1)
    CriarGUI()
end

while true do
    wait(60)
end
