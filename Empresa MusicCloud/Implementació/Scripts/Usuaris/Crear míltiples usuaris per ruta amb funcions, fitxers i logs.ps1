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
        [Parameter(Mandatory=$true)]
        [string]$missatge,

        [Parameter(Mandatory=$true)]
        [string]$tipus
    )

    $data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $linia = "[$data] [$tipus] $missatge"

    if ($tipus -eq "INFO") {
        Add-Content -Path $fitxer_log -Value $linia
    }
    elseif ($tipus -eq "WARN") {
        Add-Content -Path $fitxer_warn -Value $linia
    }
    elseif ($tipus -eq "ERR") {
        Write-Error $linia 2>> $fitxer_err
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

function Comprovar-Usuari {
    param(
        [Parameter(Mandatory=$true)]
        [string]$usuari
    )

    try {
        $objecte = Get-ADUser -Identity $usuari -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

function Crear-Usuari {
    param(
        [Parameter(Mandatory=$true)]
        [string]$nom,

        [Parameter(Mandatory=$true)]
        [string]$cognom,

        [Parameter(Mandatory=$true)]
        [string]$usuari,

        [Parameter(Mandatory=$true)]
        [string]$contrasenya,

        [Parameter(Mandatory=$true)]
        [string]$ruta
    )

    try {
        New-ADUser -Name "$nom $cognom" -GivenName $nom -Surname $cognom -SamAccountName $usuari -UserPrincipalName "$usuari@musiccloud.local" -Path $ruta -AccountPassword (ConvertTo-SecureString $contrasenya -AsPlainText -Force) -ChangePasswordAtLogon $true -Enabled $true -ErrorAction Stop
        Registrar-Log -missatge "Usuari creat: $usuari ($ruta)" -tipus "INFO"
    }
    catch {
        Registrar-Log -missatge "Error en crear l'usuari $usuari ($ruta): $($_.Exception.Message)" -tipus "ERR"
    }
}

function Crear-Usuari-Si-No-Existeix {
    param(
        [Parameter(Mandatory=$true)]
        [string]$nom,

        [Parameter(Mandatory=$true)]
        [string]$cognom,

        [Parameter(Mandatory=$true)]
        [string]$usuari,

        [Parameter(Mandatory=$true)]
        [string]$contrasenya,

        [Parameter(Mandatory=$true)]
        [string]$ruta
    )

    $existeix = Comprovar-Usuari -usuari $usuari

    if (-not $existeix) {
        Crear-Usuari -nom $nom -cognom $cognom -usuari $usuari -contrasenya $contrasenya -ruta $ruta
    }
    else {
        Registrar-Log -missatge "L'usuari ja existeix: $usuari" -tipus "WARN"
    }
}

function Afegir-Usuari-Grup {
    param(
        [Parameter(Mandatory=$true)]
        [string]$usuari,

        [Parameter(Mandatory=$true)]
        [string]$grup
    )

    try {
        Add-ADGroupMember -Identity $grup -Members $usuari -ErrorAction Stop
        Registrar-Log -missatge "Usuari afegit al grup: $usuari ($grup)" -tipus "INFO"
    }
    catch {
        Registrar-Log -missatge "Error en afegir l'usuari $usuari al grup ($grup): $($_.Exception.Message)" -tipus "ERR"
    }
}

function Crear-Usuaris {
    param(
        [Parameter(Mandatory=$true)]
        [object[]]$nomsUsuari
    )

    foreach ($usuari in $nomsUsuari) {

        $rutaUsuari = $usuari.Ruta

        if (Comprovar-Ruta -ruta $rutaUsuari) {
            Crear-Usuari-Si-No-Existeix -nom $usuari.Nom -cognom $usuari.Cognom -usuari $usuari.Usuari -contrasenya $usuari.Contrasenya -ruta $rutaUsuari

            if ($usuari.Grup) {
                Afegir-Usuari-Grup -usuari $usuari.Usuari -grup $usuari.Grup
            }
        }
        else {
            Registrar-Log -missatge "La ruta no existeix per a l'usuari $($usuari.Usuari): $rutaUsuari" -tipus "ERR"
        }
    }
}

function Comprovar-Fitxer {
    try {
        Get-Item $fitxer -ErrorAction Stop | Out-Null
    }
    catch {
        Registrar-Log -missatge "No s'ha trobat el fitxer: $fitxer" -tipus "ERR"
        exit
    }
}

Preparar-Logs

Registrar-Log -missatge "Execució de l'script" -tipus "INFO"

Comprovar-Fitxer

$nomsUsuari = Import-Csv $fitxer

Crear-Usuaris -nomsUsuari $nomsUsuari

Registrar-Log -missatge "Final de l'script" -tipus "INFO"