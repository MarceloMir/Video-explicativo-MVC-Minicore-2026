param([ValidateSet('Debug', 'Release')][string]$Configuracion = 'Debug')
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path -LiteralPath $vswhere)) { throw 'Instala Visual Studio Build Tools con las herramientas de desarrollo web y el Developer Pack de .NET Framework 4.8.' }
$msbuild = & $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild -find 'MSBuild\Current\Bin\MSBuild.exe' | Select-Object -First 1
if (-not $msbuild) { throw 'No se encontró MSBuild en la instalación de Visual Studio.' }
$proyecto = Join-Path $raiz 'Web\MiniCoreComisiones.vbproj'
& $msbuild $proyecto /restore /t:Build "/p:Configuration=$Configuracion" /p:UseSharedCompilation=false /nologo /verbosity:minimal
if ($LASTEXITCODE -ne 0) { throw "MSBuild terminó con el código $LASTEXITCODE. Comprueba la carga de trabajo de desarrollo web y el Developer Pack de .NET Framework 4.8." }
