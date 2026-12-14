<#
.SYNOPSIS
  Exporta as configuracoes dos modulos do Windhawk para
  Settings\windhawk-mods-settings.json.

.DESCRIPTION
  Le HKLM\SOFTWARE\Windhawk\Engine\Mods\<id>\Settings de cada modulo instalado
  e grava os valores com o tipo de cada um (dword, string, binary, multistring).
  Rode depois de ajustar qualquer modulo no Windhawk e faca commit do JSON.

  Nao precisa de administrador para ler; se a leitura falhar, rode elevado.

.EXAMPLE
  .\export-windhawk-settings.ps1
#>
param(
    [string]$OutputFile = (Join-Path $PSScriptRoot '..\Settings\windhawk-mods-settings.json')
)

$ErrorActionPreference = 'Stop'
$root = 'HKLM:\SOFTWARE\Windhawk\Engine\Mods'

if (-not (Test-Path $root)) { throw "Chave do Windhawk nao encontrada: $root" }

$out = [ordered]@{}
foreach ($mod in Get-ChildItem $root | Sort-Object PSChildName) {
    $settingsKey = Join-Path $mod.PSPath 'Settings'
    if (-not (Test-Path $settingsKey)) { continue }

    $values = [ordered]@{}
    $props = Get-ItemProperty $settingsKey
    foreach ($p in ($props.PSObject.Properties |
                    Where-Object { $_.Name -notin @('PSPath', 'PSParentPath', 'PSChildName', 'PSDrive', 'PSProvider') } |
                    Sort-Object Name)) {
        $type = switch ($p.Value.GetType().Name) {
            'Int32'    { 'dword' }
            'Int64'    { 'qword' }
            'String'   { 'string' }
            'Byte[]'   { 'binary' }
            'String[]' { 'multistring' }
            default    { 'string' }
        }
        $values[$p.Name] = [ordered]@{ value = $p.Value; type = $type }
    }
    if ($values.Count -eq 0) { continue }
    $out[$mod.PSChildName] = $values
}

$json = $out | ConvertTo-Json -Depth 6
$dir = Split-Path $OutputFile -Parent
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
Set-Content -Path $OutputFile -Value $json -Encoding UTF8

Write-Output ("Modulos com configuracao: {0}" -f $out.Keys.Count)
Write-Output ("Gravado em: {0} ({1} bytes)" -f $OutputFile, (Get-Item $OutputFile).Length)
