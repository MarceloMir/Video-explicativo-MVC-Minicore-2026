param([int]$Puerto = 5081)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
& (Join-Path $PSScriptRoot 'InicializarBD.ps1')
& (Join-Path $PSScriptRoot 'Compilar.ps1')
$iis = Join-Path $env:ProgramFiles 'IIS Express\iisexpress.exe'
if (-not (Test-Path -LiteralPath $iis)) { $iis = Join-Path ${env:ProgramFiles(x86)} 'IIS Express\iisexpress.exe' }
if (-not (Test-Path -LiteralPath $iis)) { throw 'No se encontró IIS Express.' }
$reserva = New-Object System.Net.Sockets.TcpListener ([System.Net.IPAddress]::Loopback, $Puerto)
try { $reserva.Start() } finally { $reserva.Stop() }
$web = Join-Path $raiz 'Web'
$proceso = Start-Process -FilePath $iis -ArgumentList @("/path:`"$web`"", "/port:$Puerto") -WindowStyle Hidden -PassThru
try {
    $url = "http://localhost:$Puerto/Default.aspx"
    $pagina = $null
    for ($i = 0; $i -lt 40; $i++) {
        if ($proceso.HasExited) { throw 'IIS Express terminó antes de iniciarse.' }
        try { $pagina = Invoke-WebRequest -Uri $url -UseBasicParsing -SessionVariable sesion -TimeoutSec 5; break }
        catch { Start-Sleep -Milliseconds 500 }
    }
    if (-not $pagina) { throw 'No se pudo cargar la página de prueba.' }
    Add-Type -AssemblyName System.Web
    function Obtener-Formulario($contenido) {
        $campos = @{}
        foreach ($etiqueta in [regex]::Matches($contenido, '<input\b[^>]*type="hidden"[^>]*>')) {
            $nombre = [regex]::Match($etiqueta.Value, 'name="([^"]*)"').Groups[1].Value
            $valor = [regex]::Match($etiqueta.Value, 'value="([^"]*)"').Groups[1].Value
            if ($nombre) { $campos[$nombre] = [System.Web.HttpUtility]::HtmlDecode($valor) }
        }
        return $campos
    }
    function Texto-Filas($contenido) {
        $filas = @()
        foreach ($fila in [regex]::Matches($contenido, '(?s)<tr\b[^>]*>.*?</tr>')) {
            $texto = [System.Web.HttpUtility]::HtmlDecode(($fila.Value -replace '<[^>]+>', ' '))
            $filas += ($texto -replace '\s+', ' ').Trim()
        }
        return $filas -join "`n"
    }
    function Consultar-Rango($desde, $hasta) {
        $formulario = Obtener-Formulario $pagina.Content
        $formulario['txtDesde'] = $desde
        $formulario['txtHasta'] = $hasta
        $formulario['btnBuscar'] = 'Calcular comisiones'
        return Invoke-WebRequest -Uri $url -Method Post -Body $formulario -WebSession $sesion -UseBasicParsing -TimeoutSec 15
    }
    $filas = Texto-Filas $pagina.Content
    if ($filas -notmatch 'Perico.*80[.,]00.*8[.,]00' -or $filas -notmatch 'Lola.*150[.,]00.*12[.,]00' -or $filas -notmatch 'Aquiles.*300[.,]00.*36[.,]00' -or $filas -match 'Marta') {
        throw "El reporte inicial no coincide con los datos de ejemplo: $filas"
    }
    $respuesta = Consultar-Rango '2026-06-02' '2026-06-02'
    $filas = Texto-Filas $respuesta.Content
    if ($filas -notmatch 'Perico.*40[.,]00.*4[.,]00' -or $filas -match 'Lola|Aquiles|Marta') { throw "Falló la prueba del rango inclusivo: $filas" }
    $respuesta = Consultar-Rango '2027-01-01' '2027-01-02'
    if ($respuesta.Content -notmatch 'No hay ventas en el') { throw 'Falló la prueba del rango sin ventas.' }
    $respuesta = Consultar-Rango '2026-06-26' '2026-06-02'
    if ($respuesta.Content -notmatch 'La fecha inicial debe ser anterior') { throw 'Falló la validación de fechas.' }
    Write-Host 'Pruebas HTTP correctas: comisiones, límites inclusivos, rango vacío y fechas invertidas.'
} finally {
    if (-not $proceso.HasExited) { Stop-Process -Id $proceso.Id }
}
