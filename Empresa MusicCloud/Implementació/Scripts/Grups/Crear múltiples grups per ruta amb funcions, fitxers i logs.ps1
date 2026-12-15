param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = (Join-Path $PSScriptRoot "Dades\grups.csv")
)

$ruta = "OU=MusicCloud,DC=musiccloud,DC=local"

$logs = Join-Path $PSScriptRoot "logs"

$fitxer_log = Join-Path $logs "registre_grups.log"
$fitxer_warn = Join-Path $logs "avisos_grups.warn"
$fitxer_err = Join-Path $logs "errors_grups.err"

Import-Module ActiveDirectory

function Preparar-Logs {

    if (-not (Test-Path $logs)) {
        New-Item -ItemType Directory -Path $logs | Out-Null
    }

    if (-not (Test-Path $fitxer_log)) {
        New-Item -ItemType File -Path $fitxer_log | Out-Null
    }

    if (-not (Test-Path $fitxer_warn)) {
        New-Item -ItemType File -Path $fitxer_warn | Out-Null
    }

    if (-not (Test-Path $fitxer_err)) {
        New-Item -ItemType File -Path $fitxer_err | Out-Null
    }
}

function Registrar-Log {
    param(
        [string]$nivell,
        [string]$missatge
    )

    $data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    switch ($nivell) {
        "INFO" { Write-Information "$data [INFO] $missatge" 6>> $fitxer_log }
        "WARN" { Write-Warning "$data [WARN] $missatge" 3>> $fitxer_warn }
        "ERR" { Write-Error "$data [ERR] $missatge" 2>> $fitxer_err }
    }
}

function Comprovar-Ruta {
    param(
        [Parameter(Mandatory=$true)]
        [string]$ruta
    )

    try {
        $objecte = Get-ADObject -Identity $ruta -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

function Comprovar-Grup {
    param(
        [Parameter(Mandatory=$true)]
        [string]$nomGrup,

        [Parameter(Mandatory=$true)]
        [string]$ruta
    )

    try {
        $grup = Get-ADGroup -Identity "CN=$nomGrup,$ruta" -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

function Crear-Grup {
    param(
        [Parameter(Mandatory=$true)]
        [string]$nomGrup,

        [Parameter(Mandatory=$true)]
        [string]$ruta
    )

    try {
        New-ADGroup -Name $nomGrup -Path $ruta -GroupScope Global -GroupCategory Security -ErrorAction Stop
    }
    catch {
        Registrar-Log "ERR" "$_"
        return
    }

    Registrar-Log "INFO" "Grup $nomGrup creat a $ruta"
}

function Crear-Grup-Si-No-Existeix {
    param(
        [Parameter(Mandatory=$true)]
        [string]$nomGrup,

        [Parameter(Mandatory=$true)]
        [string]$ruta
    )

    $grup = Comprovar-Grup -nomGrup $nomGrup -ruta $ruta

    if (-not $grup) {
        Crear-Grup -nomGrup $nomGrup -ruta $ruta
    }
    else {
        Registrar-Log "INFO" "El grup $nomGrup ja existeix"
    }
}

function Crear-Grups-Secundaris {
    param(
        [Parameter(Mandatory=$true)]
        [object[]]$nomsGrup
    )

    foreach ($nomGrup in $nomsGrup) {

        $rutaGrup = $nomGrup.Ruta

        if (-not $rutaGrup) {
            $rutaGrup = $ruta
        }

        if (Comprovar-Ruta -ruta $rutaGrup) {
            Crear-Grup-Si-No-Existeix -nomGrup $nomGrup.Nom -ruta $rutaGrup
        }
        else {
            Registrar-Log "WARN" "No existeix la ruta $rutaGrup. No s'ha creat el grup $($nomGrup.Nom)"
        }
    }
}

function Comprovar-Fitxer {
    try {
        Get-Item $fitxer -ErrorAction Stop | Out-Null
    }
    catch {
        Registrar-Log "ERR" "$_"
        exit
    }
}

Preparar-Logs

Registrar-Log "INFO" "Execució de l'script"

Comprovar-Fitxer

$nomsGrup = Import-Csv $fitxer | Where-Object { $_.Nom -ne "" }

Crear-Grups-Secundaris -nomsGrup $nomsGrup

Registrar-Log "INFO" "Final de l'script"