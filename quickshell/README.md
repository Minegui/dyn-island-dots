# Quickshell

Configuração para Hyprland/Wayland com Dynamic Island e OSD de volume no tema Gruvbox.

## Executar

Requer Quickshell com o módulo `Quickshell.Services.Pipewire`, PipeWire e WirePlumber. Os atalhos de volume existentes usam `wpctl` (WirePlumber).

Na raiz deste repositório, execute:

```sh
quickshell -p ./quickshell/shell.qml
```

Para usar a inicialização automática, instale o conteúdo desta pasta em `~/.config/quickshell/` (ou `$XDG_CONFIG_HOME/quickshell/`). O módulo `hypr/modules/autostart.lua` inicia `quickshell` na próxima sessão do Hyprland quando instalado como parte desta configuração.

## OSD de volume

- Aparece no centro inferior de cada monitor quando o volume ou o estado de mudo da saída padrão muda, inclusive por outros aplicativos.
- Exibe ícone, porcentagem e barra animada; no mudo, mantém a porcentagem configurada e esvazia a barra.
- Desaparece após 1,8 segundo sem alterações. Novas alterações reiniciam esse prazo.
- Não captura cliques nem foco e não reserva espaço na área de trabalho.
- Aguarda a saída de áudio ficar pronta, sem aparecer na inicialização ou ao trocar de dispositivo. Oculta-se quando a saída fica indisponível.
- Valores acima de 100% continuam visíveis no texto; a barra fica limitada à sua largura.
- Não exige fontes de ícones. O texto usa SF Pro Display, com a substituição padrão do Qt quando ausente.

Os atalhos `XF86AudioRaiseVolume`, `XF86AudioLowerVolume` e `XF86AudioMute` de `hypr/modules/binds.lua` já controlam a saída padrão e acionam o OSD quando alteram seu estado. Uma tecla pressionada no limite de volume não gera uma nova alteração. O atalho de microfone não aciona este OSD de saída.

Personalize `timeout` (milissegundos) e `bottomMargin` (pixels lógicos) em `overlay/VolumeOsd.qml`. As cores vêm de `theme/Colors.qml`.

## Verificação manual

1. Inicie a configuração: o OSD deve começar oculto.
2. Use as teclas de volume e mudo: confira a porcentagem, o ícone e a barra; continue ajustando por mais de dois segundos para conferir o reinício do temporizador.
3. Pare de ajustar: confira a animação de saída após 1,8 segundo e se cliques/foco continuam chegando ao aplicativo atrás do OSD.
4. Troque a saída padrão (por exemplo, fones Bluetooth), espere a conexão e ajuste novamente. A nova saída deve ser acompanhada.
5. Confira os monitores conectados e uma janela em tela cheia; o OSD deve aparecer por cima sem deslocar janelas.

APIs: [PipeWire](https://quickshell.org/docs/v0.2.1/types/Quickshell.Services.Pipewire/), [PanelWindow](https://quickshell.org/docs/v0.2.1/types/Quickshell/PanelWindow/).
