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