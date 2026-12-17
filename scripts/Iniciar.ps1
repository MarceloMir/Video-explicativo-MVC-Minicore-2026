param([int]$Puerto = 5080)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
& (Join-Path $PSScriptRoot 'InicializarBD.ps1')
& (Join-Path $PSScriptRoot 'Compilar.ps1')
$iis = Join-Path $env:ProgramFiles 'IIS Express\iisexpress.exe'
if (-not (Test-Path -LiteralPath $iis)) {
    $iis = Join-Path ${env:ProgramFiles(x86)} 'IIS Express\iisexpress.exe'
}
if (-not (Test-Path -LiteralPath $iis)) { throw 'Instala IIS Express para ejecutar la aplicación.' }
$web = Join-Path $raiz 'Web'
Write-Host "Abre http://localhost:$Puerto/Default.aspx. Presiona Ctrl+C para detener IIS Express."
& $iis "/path:$web" "/port:$Puerto"
