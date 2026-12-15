param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = (Join-Path $PSScriptRoot "Dades\ous.csv")
)

$ruta = "OU=MusicCloud,DC=musiccloud,DC=local"

$logs = Join-Path $PSScriptRoot "logs"

$fitxer_log = Join-Path $logs "registre_ous.log"
$fitxer_warn = Join-Path $logs "avisos_ous.warn"
$fitxer_err = Join-Path $logs "errors_ous.err"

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
        $OU = Get-ADObject -Identity $ruta -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

function Comprovar-OU {
    param(
        [Parameter(Mandatory=$true)]
        [string]$nomOU,
        [Parameter(Mandatory=$true)]
        [string]$ruta
    )

    try {
        $OU = Get-ADOrganizationalUnit -Identity "OU=$nomOU,$ruta" -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

function Crear-OU {
    param(
        [Parameter(Mandatory=$true)]
        [string]$nomOU,
        [Parameter(Mandatory=$true)]
        [string]$ruta
    )

    try {
        New-ADOrganizationalUnit -Name $nomOU -Path $ruta -ErrorAction Stop
    }
    catch {
        Registrar-Log "ERR" "$_"
        return
    }

    Registrar-Log "INFO" "UO $nomOU creada a $ruta"
}

function Crear-OU-Si-No-Existeix {
    param(
        [Parameter(Mandatory=$true)]
        [string]$nomOU,
        [Parameter(Mandatory=$true)]
        [string]$ruta
    )

    $OU = Comprovar-OU -nomOU $nomOU -ruta $ruta

    if (-not $OU) {
        Crear-OU -nomOU $nomOU -ruta $ruta
    }

    else {
        Registrar-Log "INFO" "La UO $nomOU ja existeix"
    }
}

function Crear-OUs-Secundaries {
    param(
        [Parameter(Mandatory=$true)]
        [object[]]$nomsOU
    )

    foreach ($nomOU in $nomsOU) {

        $rutaOU = $nomOU.Ruta

        if (-not $rutaOU) {
            $rutaOU = $ruta
        }

        if (Comprovar-Ruta -ruta $rutaOU) {
            Crear-OU-Si-No-Existeix -nomOU $nomOU.Nom -ruta $rutaOU
        }
        else {
            Registrar-Log "WARN" "No existeix la ruta $rutaOU. No s'ha creat la UO $($nomOU.Nom)"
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

$nomsOU = Import-Csv $fitxer | Where-Object { $_.Nom -ne "" }

Crear-OUs-Secundaries -nomsOU $nomsOU

Registrar-Log "INFO" "Final de l'script"