# WYX UI

Biblioteca de interface em Luau para Roblox Studio. A abertura desenha o bode da WYX e transforma o cartão de carregamento no menu. O overlay mostra o perfil, o jogo atual, os FPS e o número de jogadores.

![Modelo do overlay com logo, perfil, jogo, FPS e jogadores](docs/overlay.svg)

## Abrir no Studio

1. Baixe [WYX.rbxmx](dist/WYX.rbxmx?raw=1) e [WYX-Demo.rbxmx](dist/WYX-Demo.rbxmx?raw=1).
2. No Explorer do Studio, clique com o botão direito em **ReplicatedStorage**, escolha **Insert from File…** e selecione **WYX.rbxmx**. O módulo deve se chamar `WYX`.
3. Importe **WYX-Demo.rbxmx** em **StarterPlayer → StarterPlayerScripts**. A pasta contém o LocalScript que monta a janela e o ModuleScript de exemplo.
4. Clique em **Play** e depois em **Continuar**. Em **Geral**, mova o controle **Campo de visão** para ver a câmera mudar. **Restaurar** volta a 70°.

**RightShift** recolhe ou abre o menu. **F8** alterna o overlay. No celular, use o botão **−** no cabeçalho, o botão **WYX +** para voltar e **Visual → Mostrar overlay**.

## Colocar seu script

O tutorial mostra como ligar um ModuleScript a um botão ou slider e como montar uma aba para o seu projeto. [Tutorial em português](docs/colocar-scripts.md) · [Exemplo completo](examples/WYXDemo.client.luau)

## Ver a aparência

Baixe a [prévia interativa em HTML](docs/preview.html?raw=1) e abra o arquivo em um navegador. Ela simula o perfil e o jogo. Os dados reais aparecem na versão do Studio.

## Ícones e jogadores online

A navegação usa quatro [ícones em PNG](assets/icons). Passe `Icon = "home"`, `"sliders"`, `"players"` ou `"settings"` ao criar uma aba. O modelo do Studio inclui os pixels e uma alternativa visual para experiências com imagens editáveis desativadas. Para usar uma textura Roblox própria, importe `assets/icons/atlas.png` (128 × 32) e configure `IconAtlas = "rbxassetid://SEU_ID"` em `CreateWindow`.

Em **Servidor**, pesquise pelo nome de exibição ou pelo @usuário. A lista acompanha as entradas e saídas e mostra a miniatura do avatar Roblox. A prévia HTML usa três retratos ilustrativos para funcionar offline.

## WYX HUB

A integração da versão V2 com os controles nativos da WYX está disponível em [WYX-Hub.rbxmx](dist/WYX-Hub.rbxmx?raw=1). Consulte o [guia do Hub](docs/wyx-hub.md) e o [código-fonte](examples/WYXHub.client.luau). Use esta versão no lugar da demonstração, em uma experiência própria de teste.
