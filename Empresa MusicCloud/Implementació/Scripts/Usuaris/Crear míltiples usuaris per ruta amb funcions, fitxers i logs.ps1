param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = (Join-Path $PSScriptRoot "Dades\usuaris.csv")
)

$ruta = "OU=MusicCloud,DC=musiccloud,DC=local"

$logs = Join-Path $PSScriptRoot "logs"

$fitxer_log = Join-Path $logs "registre_usuaris.log"
$fitxer_warn = Join-Path $logs "avisos_usuaris.warn"
$fitxer_err = Join-Path $logs "errors_usuaris.err"

Import-Module ActiveDirectory