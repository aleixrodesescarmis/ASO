param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = (Join-Path $PSScriptRoot "Dades\usuaris.csv")
)

$ruta = "OU=MusicCloud,DC=musiccloud,DC=local"

Import-Module ActiveDirectory

$nomsUsuari = Import-Csv $fitxer

foreach ($usuari in $nomsUsuari) {

    $rutaUsuari = $usuari.Ruta

    New-ADUser -Name "$($usuari.Nom) $($usuari.Cognom)" -GivenName $usuari.Nom -Surname $usuari.Cognom -SamAccountName $usuari.Usuari -UserPrincipalName "$($usuari.Usuari)@musiccloud.local" -Path $rutaUsuari -AccountPassword $clau -ChangePasswordAtLogon $true -Enabled $true

    if ($usuari.Grup) {
        Add-ADGroupMember -Identity $usuari.Grup -Members $usuari.Usuari
    }
}