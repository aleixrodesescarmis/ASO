Prova 1:

He executat l'script i no m'ha donat errors.

Prova 2:

He executat un altre cop l'script havent-lo executat un cop i no ha donat errors, en els logs s'ha registrat que no s'han creat els grups ja que ja hi eren.

Prova 3:

He posat espais en el csv per a mirar que el filtre que he posat funcioni correctament i no interrompi l'script:
$nomsOU = Import-Csv $fitxer | Where-Object { $_.Nom -ne "" }

L'script ha passat la prova correctament.

Prova 4:

Que no trobi el fitxer .csv i comprovar que fa les coses bé, que para l'script i ho registra al log.

He canviat el nom del .csv perquè no ho trobi i en executar-ho s'ha cancel·lat i ha sortit l'error al log:

Registrar-Log: Z:\Empresa MusicCloud\Implementació\Scripts\Grups\Crear múltiples grups per ruta amb funcions, fitxers i logs.ps1:150:9
Line |
 150 |          Registrar-Log "ERR" "$_"
     |          ~~~~~~~~~~~~~~~~~~~~~~~~
     | 2026-12-17 15:57:52 [ERR] No se encuentra la ruta de acceso 'Z:\Empresa MusicCloud\Implementació\Scripts\Grups\Dades\grups.csv' porque no existe.

Prova 5:

Executar l'script amb el domini pero no la UO principal, la de MusicCloud

He executat l'script i s'ha registrat als logs que no s'ha creat, ja que no existia la ruta.