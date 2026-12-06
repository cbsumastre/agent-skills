# Cuando la realidad no coincide con el plan

El plan se hizo con menos información de la que aparece al programar, así que las desviaciones son normales. Lo que importa es que **ninguna pase en silencio**: o se resuelve dentro de lo acordado y se anota, o se para y se decide con el usuario.

## Una tarea es más grande de lo previsto

- **Si sigue cabiendo en el apetito de la rebanada**: pártela (`T3a`, `T3b`), anótalo en el Registro y díselo al usuario en el resumen de la tarea.
- **Si no cabe**: pasa al caso siguiente.

## La rebanada no cabe en su apetito

El apetito es un límite, no una estimación: el tiempo no se estira sin decidirlo. Para y propón **recortar alcance** (lo que Shape Up llama *scope hammering*):

1. Separa lo imprescindible para que la rebanada siga siendo útil y demostrable de lo que es mejora.
2. Propón mover las mejoras a una rebanada nueva `pendiente`, o a Ideas aparcadas.
3. Si recortar deja la rebanada sin sentido, propón volver a `planificar-proyecto` para replantearla.

El usuario decide. Si acepta recortar, cambia solo lo que refleja el avance (ver `references/formato-plan.md`); el cambio de los criterios y de lo que queda fuera se hace con `planificar-proyecto`, o con permiso explícito del usuario y anotándolo en el Registro.

## Algo contradice un ADR

Por ejemplo: la librería elegida no soporta lo que hace falta, o la base de datos decidida no encaja con un requisito.

- No lo implementes en contra del ADR ni lo cambies por tu cuenta: el ADR es un acuerdo con el usuario y probablemente lo usan otras rebanadas.
- Para y explica qué pasa, con la evidencia (el error, la documentación) y las salidas posibles.
- Si hace falta cambiar la decisión, propón un ADR nuevo mediante `planificar-proyecto`, que sustituya al anterior.

## Falta información o algo es ambiguo

- **Si es pequeño y fácil de cambiar** (un texto, un valor por defecto, el nombre de un campo interno): decide lo más razonable, anótalo en el Registro como "decisión menor" y menciónalo en el resumen de la tarea.
- **Si no** (afecta al usuario final, a datos persistentes o a otras rebanadas): pregunta antes de seguir.

## Aparecen ideas o problemas ajenos a la tarea

- **Ideas o mejoras**: apúntalas en Ideas aparcadas de `mapa.md` y sigue. Hacerlas "de paso" rompe el apetito y mezcla cambios en un commit que el usuario revisa como si fuera una sola cosa.
- **Un bug ajeno que no bloquea**: apúntalo también y menciónalo.
- **Un bug ajeno que bloquea** (o tests que ya fallaban antes de empezar): para, explícalo y pregunta si se arregla ahora, como tarea aparte, o se rodea.

## La verificación falla y no sale

Si tras un par de intentos razonables no se resuelve, no sigas probando a ciegas. Para y resume qué has probado, qué hipótesis quedan y qué necesitarías. Si el agente tiene un skill de depuración sistemática (por ejemplo, `systematic-debugging`), úsalo.

Nunca marques una tarea como hecha con la verificación fallando, ni desactives o borres tests para que pase.
