param()
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
[xml]$configuracion = Get-Content -LiteralPath (Join-Path $raiz 'Web\Web.config') -Raw
$cadena = ($configuracion.configuration.connectionStrings.add | Where-Object { $_.name -eq 'ComisionesDb' }).connectionString
if (-not $cadena) { throw 'No se encontró ComisionesDb en Web.config.' }
$destino = New-Object System.Data.SqlClient.SqlConnectionStringBuilder $cadena
$nombre = $destino.InitialCatalog
if (-not $nombre) { throw 'La conexión debe indicar Initial Catalog.' }
$servidor = New-Object System.Data.SqlClient.SqlConnectionStringBuilder $cadena
$servidor['Initial Catalog'] = 'master'
$conexion = New-Object System.Data.SqlClient.SqlConnection $servidor.ConnectionString
try {
    $conexion.Open()
    $comando = $conexion.CreateCommand()
    $comando.CommandText = 'SELECT DB_ID(@nombre)'
    [void]$comando.Parameters.Add('@nombre', [System.Data.SqlDbType]::NVarChar, 128)
    $comando.Parameters['@nombre'].Value = $nombre
    $id = $comando.ExecuteScalar()
    if ($id -is [DBNull]) {
        $constructor = New-Object System.Data.SqlClient.SqlCommandBuilder
        $comando.CommandText = 'CREATE DATABASE ' + $constructor.QuoteIdentifier($nombre)
        $comando.Parameters.Clear()
        [void]$comando.ExecuteNonQuery()
        Write-Host "Base de datos creada: $nombre"
    }
} finally {
    $conexion.Dispose()
}
$conexion = New-Object System.Data.SqlClient.SqlConnection $destino.ConnectionString
try {
    $conexion.Open()
    $comando = $conexion.CreateCommand()
    $comando.CommandTimeout = 60
    $comando.CommandText = Get-Content -LiteralPath (Join-Path $raiz 'BaseDatos\Inicializar.sql') -Raw -Encoding UTF8
    [void]$comando.ExecuteNonQuery()
    Write-Host "Esquema y datos de ejemplo listos en $nombre."
} finally {
    $conexion.Dispose()
}
