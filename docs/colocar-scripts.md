# Como colocar seu script na WYX

O ponto de entrada é um **LocalScript**. Ele cria a janela, escolhe em qual aba o controle aparece e passa a função do seu módulo no campo `Callback`. Você pode adicionar quantos controles precisar à mesma janela.

## 1. Prepare o projeto

Importe a biblioteca e a demonstração conforme o [guia de instalação](../README.md#abrir-no-studio). No Explorer, abra **StarterPlayer → StarterPlayerScripts → WYX-Demo**. Ali ficam **MeuScript** (ModuleScript) e **WYXDemo** (LocalScript).

## 2. Escreva a função do módulo

Abra **MeuScript**. Neste exemplo ele recebe um número, procura a câmera atual e aplica o campo de visão em graus.

```lua
local MeuScript = {}

function MeuScript.definirFov(valor)
    local camera = workspace.CurrentCamera
    if camera then
        camera.FieldOfView = math.clamp(valor, 40, 100)
    end
end

return MeuScript
```

## 3. Ligue o módulo à interface

Para experimentar uma janela mínima, substitua o conteúdo do **WYXDemo** pelo bloco abaixo. Para ampliar a demonstração existente, acrescente apenas os controles à seção desejada.

```lua
local WYX = require(game:GetService("ReplicatedStorage"):WaitForChild("WYX"))
local MeuScript = require(script.Parent:WaitForChild("MeuScript"))

local janela = WYX:CreateWindow({Overlay = true})
janela:CreateDashboard()
local aba = janela:CreateTab({Name = "Visual", Icon = "sliders"})
local secao = aba:CreateSection("Câmera")

local fov = secao:CreateSlider({
    Name = "Campo de visão",
    Min = 40, Max = 100, Step = 1, Default = 70,
    Callback = MeuScript.definirFov,
})

secao:CreateButton({
    Name = "Usar campo amplo",
    ButtonText = "Aplicar 90°",
    Callback = function()
        fov:Set(90, true)
        MeuScript.definirFov(90)
    end,
})
```

Clique em **Play → Continuar → Visual → Aplicar 90°**. O slider passa a mostrar **90** e a câmera abre o campo de visão. Arraste o slider para escolher outro valor.

## 4. Acrescente sua própria função

Exporte a função no `return` do seu ModuleScript. Se ela se chamar `MeuScript.executar` e dispensar argumentos, passe `Callback = MeuScript.executar` ao botão. Escrever `MeuScript.executar()` nesse campo executaria a função durante a criação do controle. Para fornecer um argumento fixo, use `Callback = function() MeuScript.executar(90) end`.

| Controle | Valor entregue ao callback |
| --- | --- |
| `CreateButton` | Nenhum argumento |
| `CreateToggle` | `true` ao ligar, `false` ao desligar |
| `CreateSlider` | Número no intervalo de `Min` a `Max` |
| `CreateDropdown` | Item escolhido na tabela `Options` |
| `CreateInput` | Texto e indicador de confirmação com Enter |
| `CreateColorPicker` | Cor do tipo `Color3` |
| `CreatePlayerList` | Objeto `Player` selecionado |

Os controles com `Default` exibem o valor inicial sem disparar o callback. Em um slider, `Set(valor, true)` também atualiza a interface em silêncio. Isso permite refletir uma mudança que o seu script já aplicou.

## Personalizar a abertura

Passe `AnimationScale = 0.5` em `CreateWindow` para encurtar as animações. Use `LoginDemo = false` para começar as verificações automaticamente, ou `Startup = false` para abrir diretamente o menu. O botão **Lembrar nesta sessão** reutiliza a escolha entre janelas que recebem a mesma tabela `Settings`. Cada chamada a `janela:Destroy()` encerra a janela e desconecta seus eventos.

A organização janela → aba → seção → controle segue o padrão de integração documentado pelo Rayfield. [Documentação de referência](https://github.com/sirius-menu/rayfield/blob/main/Documentation.md)
