<#
.SYNOPSIS
  Restaura os valores de configuracao dos modulos do Windhawk a partir de
  Settings\windhawk-mods-settings.json.

.DESCRIPTION
  O Windhawk guarda as configuracoes de cada modulo em
  HKLM\SOFTWARE\Windhawk\Engine\Mods\<id>\Settings.
  Este script reaplica esses valores e reinicia o servico do Windhawk para
  que os mods recarreguem com a configuracao nova.

  Rode como administrador (o registro fica em HKLM).

.PARAMETER SettingsFile
  Caminho do JSON. Padrao: windhawk-mods-settings.json nesta pasta.

.PARAMETER SkipRestart
  Nao reinicia o servico do Windhawk (aplicar sem recarregar os mods).

.EXAMPLE
  .\restore-windhawk-settings.ps1
#>
param(
    [string]$SettingsFile = (Join-Path $PSScriptRoot 'windhawk-mods-settings.json'),
    [switch]$SkipRestart
)

$ErrorActionPreference = 'Stop'

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Rode este script como administrador (necessario para escrever em HKLM).'
}

if (-not (Test-Path $SettingsFile)) { throw "Arquivo nao encontrado: $SettingsFile" }

$data = Get-Content $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
$root = 'HKLM:\SOFTWARE\Windhawk\Engine\Mods'
$total = 0

foreach ($mod in $data.PSObject.Properties) {
    $key = Join-Path $root "$($mod.Name)\Settings"
    if (-not (Test-Path $key)) {
        # Modulo diferente dos instalados: cria a chave para nao perder o valor.
        New-Item -Path $key -Force | Out-Null
    }
    foreach ($setting in $mod.Value.PSObject.Properties) {
        $value = $setting.Value.value
        if ($null -eq $value) { continue }
        switch ($setting.Value.type) {
            'dword'        { Set-ItemProperty -Path $key -Name $setting.Name -Value ([int]$value)  -Type DWord }
            'qword'        { Set-ItemProperty -Path $key -Name $setting.Name -Value ([long]$value) -Type QWord }
            'binary'       { Set-ItemProperty -Path $key -Name $setting.Name -Value ([byte[]]$value) -Type Binary }
            'multistring'  { Set-ItemProperty -Path $key -Name $setting.Name -Value ([string[]]$value) -Type MultiString }
            default        { Set-ItemProperty -Path $key -Name $setting.Name -Value ([string]$value) -Type String }
        }
        $total++
    }
}

Write-Output ("Valores aplicados: {0} em {1} modulos" -f $total, $data.PSObject.Properties.Count)

$radius = Get-ItemProperty -Path (Join-Path $root 'custom-corner-radius\Settings') -Name radius -ErrorAction SilentlyContinue
if ($radius) { Write-Output ("Conferencia: custom-corner-radius radius = {0}" -f $radius.radius) }

if (-not $SkipRestart) {
    Write-Output 'Reiniciando o servico do Windhawk para recarregar os mods...'
    Restart-Service -Name 'Windhawk' -Force
    Start-Sleep -Seconds 3
    Write-Output ("Servico Windhawk: {0}" -f (Get-Service Windhawk).Status)
}
