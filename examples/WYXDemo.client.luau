local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WYX = require(ReplicatedStorage:WaitForChild("WYX"))
local MeuScript = require(script.Parent:WaitForChild("MeuScript"))
local janela = WYX:CreateWindow({Overlay = true})
janela:CreateDashboard()

local geral = janela:CreateTab({Name = "Geral", Icon = "sliders"})
local camera = geral:CreateSection("Câmera")
local fov = camera:CreateSlider({
    Name = "Campo de visão",
    Min = 40, Max = 100, Step = 1,
    Default = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70,
    Callback = MeuScript.definirFov,
})
camera:CreateButton({
    Name = "Restaurar campo de visão",
    ButtonText = "Restaurar",
    Callback = function()
        fov:Set(70, true)
        MeuScript.definirFov(70)
    end,
})

local servidor = janela:CreateTab({Name = "Servidor", Icon = "players"})
servidor:CreatePlayerList({
    Name = "Jogadores online",
    Callback = function(player)
        janela:CreateNotification({Player = player, Title = player.DisplayName, Content = "@" .. player.Name})
    end,
})

local visual = janela:CreateTab({Name = "Visual", Icon = "settings"})
local hud = visual:CreateToggle({
    Name = "Mostrar overlay",
    Default = janela.overlayEnabled,
    Callback = function(ativo) janela:SetOverlay(ativo) end,
})
janela.scope:Connect(janela.overlay:GetPropertyChangedSignal("Visible"), function()
    hud:Set(janela.overlayEnabled, true)
end)
visual:CreateColorPicker({
    Name = "Cor de destaque",
    Default = janela.Theme.Accent,
    Callback = function(cor)
        janela:SetTheme({Accent = cor, AccentLight = cor:Lerp(Color3.new(1, 1, 1), .32)})
    end,
})
