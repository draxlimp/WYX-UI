# WYX HUB — integração nativa

1. Importe [WYX.rbxmx](../dist/WYX.rbxmx?raw=1) em ReplicatedStorage.
2. Importe [WYX-Hub.rbxmx](../dist/WYX-Hub.rbxmx?raw=1) em StarterPlayer > StarterPlayerScripts. Use o Hub **em vez** de WYX-Demo, para evitar duas janelas.
3. Em uma experiência de teste própria, inicie Play e conclua a abertura da WYX.

O Hub usa a biblioteca WYX local, sem baixar Rayfield. A abertura, dashboard, overlay e tema são da WYX. K recolhe/abre o menu; F8 alterna o overlay. O código original da versão V2 foi preservado no núcleo e os controles foram convertidos para a API nativa. As abas Aimbot, Visuals, Servidor e Settings usam os componentes da biblioteca.

- O controle de hitbox conserva o intervalo 1x–20x e a seleção de cabeça/corpo.
- Triggerbot mantém seus modos originais de mira e disparo. No Studio, apenas o modo Tool usa uma API oficial; os demais dependem do ambiente. O jogo precisa implementar uma ferramenta compatível, e o servidor pode rejeitar ações do cliente.
- O perfil é salvo em JSON quando as funções de arquivos locais existem. No Studio padrão, o perfil é mantido em um atributo do PlayerGui durante a sessão, inclusive ao fechar e reabrir o Hub; não persiste após sair da sessão. Persistência entre sessões do Studio requer um serviço de dados no servidor.
- Descarregar ou fechar a janela desconecta eventos, interrompe a atualização e restaura as propriedades modificadas.

O exemplo anterior permanece disponível. O novo código está em [examples/WYXHub.client.luau](../examples/WYXHub.client.luau). A integração foi conferida estaticamente, não executada no Roblox Studio.
