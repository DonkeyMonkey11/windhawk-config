# Windhawk Backup

Backup dos módulos, fontes e **configurações** do Windhawk do Donkey.

- Windhawk: 1.7.3
- Windows: 10.0.26200 (25H2)

## O que tem aqui

| Pasta / arquivo | O que é |
|---|---|
| `ModsSource/` | Código-fonte (`.wh.cpp`) de cada módulo instalado, na versão que está rodando |
| `Settings/windhawk-mods-settings.json` | Valores de configuração de todos os módulos (o que o Windhawk guarda em `HKLM\SOFTWARE\Windhawk\Engine\Mods\<id>\Settings`) |
| `Settings/restore-windhawk-settings.ps1` | Script que reaplica os valores do JSON e reinicia o Windhawk |
| `mod-storage/` | Dados gravados pelos módulos em `%ProgramData%\Windhawk\Engine\ModsWritable\mod-storage\` (separadores da barra, tema do icon-resource-redirect) |
| ~~`UIData/`~~ | Removido: era só cache do editor do Windhawk (52 MB) |
| `userprofile.json` | Lista de módulos e versões instaladas |

## Módulos instalados (21)

| Módulo | Versão |
|---|---|
| action-center-active-display | 1.1.1 |
| alt-tab-flip-3d | 1.8.0 |
| custom-corner-radius | 1.4 |
| dark-menus | 1.4.2 |
| explorer-details-better-file-sizes | 1.6 |
| file-operation-styler | 1.4.0 |
| icon-resource-redirect | 1.3 |
| instant-taskbar-thumbnail-previews | 1.2.1 |
| internet-status-indicator | 0.8.4 |
| mac-magnifying-cursor | 1.4.7 |
| macos-minimize-animation | 3.2.2 |
| notifications-placement | 1.2.4 |
| pinned-only-on-start-menu | 1.0.1 |
| taskbar-dock-animation | 1.9.2 |
| taskbar-icon-separators | 1.0.35 |
| taskbar-icon-size | 1.3.11 |
| taskbar-volume-control | 1.3.1 |
| windows-11-file-explorer-styler | 1.7.2 |
| windows-11-notification-center-styler | 1.8 |
| windows-11-start-menu-styler | 1.8 |
| windows-11-taskbar-styler | 1.11.2 |

## Como restaurar

1. Instale o Windhawk: https://windhawk.net
2. Instale cada módulo da lista acima pelo próprio Windhawk (a versão pode ser a mais recente, não precisa ser a exata).
3. Restaure os **dados dos módulos**:
   - Copie `mod-storage/` para `%ProgramData%\Windhawk\Engine\ModsWritable\mod-storage\`
4. Restaure as **configurações**, em um PowerShell **como administrador**:
   ```powershell
   .\Settings\restore-windhawk-settings.ps1
   ```
   Isso reaplica todos os valores e reinicia o serviço do Windhawk. Se algum módulo não estiver instalado, a chave é criada e o valor fica guardado para quando instalar.
5. Reinicie o Explorer (ou o PC) para os módulos de shell pegarem.

## Valores importantes para conferir depois de restaurar

| Módulo | Configuração | Valor |
|---|---|---|
| custom-corner-radius | `radius` / `smallRadius` | 14 / 8 (janelas com canto suave; 30 cortava o logo no canto) |
| taskbar-icon-separators | separadores | 5 fixados, estado em `mod-storage/separator-state-v1.bak2.txt` |
| taskbar-icon-size | tamanho dos ícones | ver JSON |

## Como atualizar este backup

Depois de ajustar algum módulo no Windhawk:

1. Copie os fontes novos: `C:\ProgramData\Windhawk\ModsSource\*.wh.cpp` → `ModsSource/`
2. Copie `C:\ProgramData\Windhawk\userprofile.json` → raiz deste repo
3. Regenere `Settings/windhawk-mods-settings.json` (o script `tools/export-windhawk-settings.ps1` faz isso)
4. Copie `%ProgramData%\Windhawk\Engine\ModsWritable\mod-storage\` → `mod-storage/`
