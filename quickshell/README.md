# Dynamic Island e launcher

O launcher faz parte da própria ilha: abrir aplicativos expande o mesmo elemento, usando o estado `launcher` e as transições de tamanho, raio e opacidade existentes.

## Abrir e usar

Com esta configuração do Quickshell em execução, pressione **Super+R** ou clique em **Aplicativos** no relógio expandido. O atalho está em `hypr/modules/binds.lua` e passa a executar `qs ipc call launcher toggle`.

| Controle | Ação |
| --- | --- |
| Digitar | Buscar por nome, descrição, palavra-chave ou ID |
| ↑ / ↓, Tab / Shift+Tab | Selecionar o aplicativo anterior ou seguinte |
| Page Up / Page Down | Avançar por uma página de resultados |
| Ctrl+Home / Ctrl+End | Ir ao primeiro ou último resultado |
| Enter ou clique na linha | Abrir o aplicativo e recolher a ilha |
| Ctrl+D ou estrela | Adicionar/remover o aplicativo dos favoritos |
| Ctrl+1 / Ctrl+2 | Mostrar todos / somente favoritos |
| Ctrl+F | Focar e selecionar o texto da busca |
| Esc, botão fechar, clique fora ou Super+R | Fechar e devolver o teclado à janela anterior |

A busca ignora maiúsculas e acentos e aceita abreviações, como `ffx` para Firefox. Todos os termos precisam corresponder. Sem busca, favoritos aparecem primeiro, seguidos dos recentes e dos demais aplicativos em ordem alfabética. Com busca, a relevância tem prioridade. A aba **Favoritos** limita a lista aos aplicativos marcados.

Ícones vêm do tema do sistema ou de caminhos absolutos indicados pelos aplicativos. Ícones ausentes usam a inicial do nome. As fontes seguem a ilha existente (`SF Pro Display` e `Material Symbols Rounded`), com alternativas quando não estão instaladas.

## IPC

```sh
qs ipc call launcher toggle
qs ipc call launcher open
qs ipc call launcher close
qs ipc call launcher isOpen
```

Esses comandos selecionam a configuração padrão, como o `qs` de `autostart.lua`. Se você iniciar a configuração por outro caminho, use o seletor `-p /caminho/para/shell.qml` correspondente no comando `qs`.

## Comportamento e configuração

- `overlay/Launcher.qml` contém a interface, seleção, favoritos e abertura; `overlay/LauncherSearch.js` concentra a busca e a preparação dos argumentos.
- O catálogo usa `DesktopEntries.applications`, que exclui entradas `Hidden` e `NoDisplay` e acompanha as atualizações fornecidas pelo Quickshell.
- O launcher mantém prioridade sobre volume e notificações enquanto está aberto. A busca não perde foco ao alterar o som. Fechá-lo descarta os contextos temporários e mantém a ilha compacta até o próximo hover.
- A janela da ilha fica na camada `Overlay`. O teclado é exclusivo apenas durante o launcher. Nesse período, a região de entrada cobre a tela para permitir fechar com um clique fora. O OSD de volume tem região de entrada vazia e não captura teclado.
- A ilha continua disponível pelo atalho quando `isBarHidden` estiver ativo; fechar o launcher restaura a visibilidade anterior.
- Favoritos e os últimos 20 aplicativos abertos são salvos em `Quickshell.statePath("launcher.ini")`, fora do repositório. IDs de aplicativos desinstalados não aparecem na lista.
- Entradas com `Terminal=true` usam `terminalCommand: ["foot", "-e"]` em `Launcher.qml`. Ajuste a lista ao trocar de terminal.
- A abertura usa os argumentos já analisados pelo Quickshell e preserva o diretório de trabalho. Não há execução da consulta como comando de shell. As limitações de análise de campos de `DesktopEntry.command` seguem a versão instalada do Quickshell; `execDetached()` não confirma que uma janela foi aberta.

## Verificação

Na raiz do repositório:

```sh
node --test tests/launcher-search.test.cjs
```

Os testes cobrem filtragem, acentos, abreviações, relevância, favoritos, recentes, configurações inválidas, caminhos de ícones e argumentos de abertura de aplicativos gráficos e de terminal.

Para conferir a integração no Hyprland:

1. Abra pelo atalho, digite uma busca, navegue e abra um aplicativo gráfico e um de terminal.
2. Favorite um aplicativo, reinicie o Quickshell e confira a persistência.
3. Altere o volume durante a busca: ela deve continuar aberta e com foco.
4. Feche com Esc e com um clique fora. Confira que a janela anterior recebe o teclado novamente.
5. Altere o volume com o launcher fechado e confira que os cliques atravessam o OSD.

APIs de referência: [DesktopEntries](https://quickshell.org/docs/v0.3.1/types/Quickshell/DesktopEntries/), [DesktopEntry](https://quickshell.org/docs/v0.3.1/types/Quickshell/DesktopEntry/), [IpcHandler](https://quickshell.org/docs/v0.3.1/types/Quickshell.Io/IpcHandler/) e [Qt Settings](https://doc.qt.io/qt-6/qml-qtcore-settings.html).
