param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = (Join-Path $PSScriptRoot "Dades\usuaris.csv")
)

$ruta = "OU=MusicCloud,DC=musiccloud,DC=local"

Import-Module ActiveDirectory

