Prova 1:

He executat l'script i ha creat tot sense errors.

Prova 2:

He tornat a executar l'script de OUs un cop ja executat i ha funcionat tot be amb els logs correctes, no es creen les OUs ja que ja existeixen.

Prova 3:

He posat espais en el csv per a mirar que el filtre que he posat funcioni correctament i no interrompi l'script:
$nomsOU = Import-Csv $fitxer | Where-Object { $_.Nom -ne "" }

L'script ha passat la prova correctament.

Prova 4:

Que no trobi el fitxer .csv i comprovar que fa les coses bé, que para l'script i ho registra al log.