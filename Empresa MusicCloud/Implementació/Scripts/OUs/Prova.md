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

He canviat el nom del .csv perquè no ho trobi i en executar-ho s'ha cancel·lat i ha sortit l'error al log:

Line |
 148 |          Registrar-Log "ERR" "$_"
     |          ~~~~~~~~~~~~~~~~~~~~~~~~
     | 2026-12-17 15:52:00 [ERR] No se encuentra la ruta de acceso 'Z:\Empresa MusicCloud\Implementació\Scripts\OUs\Dades\ous.csv' porque no existe.

Prova 5:

Executar l'script amb el domini pero no la UO principal, la de MusicCloud

He executat l'script i s'ha registrat als logs que no s'ha creat, ja que no existia la ruta.