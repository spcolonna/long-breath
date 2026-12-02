# Reglas implementadas: interpretaciones

El documento de diseño deja algunos puntos abiertos. Estas son las decisiones que toma el motor (`lib/domain/combat/combat_engine.dart`). Cada una se puede cambiar.

## Mapa de la run
Murciélago → [Discípulo | Evento] → Santuario → bifurcación [Gólem | Salamandra] → Evento → Fuente → Monje sin Rostro → Eco del Dragón (10 nodos y 8 pasos). Está definido en `assets/data/game_balance.json`.

## Eventos
- Datos en `assets/data/events.json`; textos (nombre, escena, opciones y resultados) en `assets/l10n/content/es.json` → `events`.
- Al entrar a un nodo `event` se sortea uno con el RNG de la run entre los que no salieron (`seenEvents`); si salieron todos, entre todos.
- Cada opción tiene un resultado (`hp` = Vida que se pierde, `heal`, `maxHp`, `gain`) o, si tiene `chance`, un `success` y un `failure`.
- La Vida perdida en un evento nunca baja de 1. Una opción con costo de Vida solo se puede elegir si `hp > costo`. El riesgo no cuenta como costo.
- `maxHp` sube la Vida máxima y cura lo mismo.
- Ganancias: `form` (una forma aprendible; si no queda ninguna, una carta), `talisman` / `rareTalisman` (uno que no se tenga de esa rareza; si no queda, cualquiera), `card` (del pool de recompensas del camino), `upgrade` (+3 a una carta mejorable al azar), `loseStarter` (se va una carta inicial al azar), `rareCards` (elegir 1 de 3 cartas raras o legendarias del pool del camino; si no quedan, de las comunes).
- Fuera de los hilos, ninguna opción cura sin precio en jade (lo vigila un test): la Vida es de la fuente y el té. Las opciones con requisito cobran algo chico (2–3 de Vida o 10–20 de jade).
- Al resolver se vuelve al mapa y queda `lastEvent` con lo que pasó, para mostrarlo.

## Talismanes
- Datos en `assets/data/talismans.json` (efecto y rareza); nombres en `es.json` → `talismans`. El texto del efecto se arma con l10n desde los números.
- El élite (Monje) abre la fase `talisman`: 3 al azar de los que no se tienen. Se elige uno (no se saltea) y después viene la recompensa, que ya estaba sorteada.
- Al empezar el combate: postura inicial, Estructura máxima extra, Aliento del turno 1 (vía `nextTurnBreathMod`) y Vida/Estructura del rival (nunca menos de 1; el máximo del rival no cambia, así se ve la diferencia). Cada uno emite `TalismanTriggered`.
- En combate: Aliento extra por desvío (al turno siguiente) y curación al completar una forma.
- En la run: Vida máxima (al conseguirlo), curación de la fuente (`healOf`) y curación al ganar un combate (no en el jefe final, que termina la run).
- **De jefe con costo:** los efectos pueden ser negativos (`fountainHeal`, `shopDiscountPct`, `structure`, `maxHp`, `handSize`). La fuente nunca cura menos de 0; el texto pone los costos al final («…, pero …»). El jefe ofrece 3 de los 6 de jefe.

## Santuario y caminos
- La run empieza sin camino (`style: null`) con las estadísticas de `novice`.
- Al entrar al santuario se barajan los 3 caminos con el RNG de la run y se ofrecen los primeros `paths.choices` (2). Es reproducible con la misma semilla.
- Hay que tomar uno (no se saltea) y queda fijo hasta el final de la run.
- Las runs guardadas antes de este cambio conservan el camino que tenían.

## Daño del jugador
1. Base de la carta + mejora de la fuente (a la Guardia si la carta tiene Guardia; si no, al daño).
2. Bonus (y costo, y Guardia) de la postura en la que estás al jugarla. Una carta con postura te mueve **después** de aplicar su efecto.
3. Bonus condicionales: Pī Quán (+6 si el enemigo está Desequilibrado), Hǔ Zhǎo (+2 E en mǎbù).
4. Hǔ Xiào: +2 a todo daño a Estructura en ese turno, incluido el de las formas.
5. Enemigo Desequilibrado: daño ×2. Gólem (inamovible) sin desequilibrar: daño ½.
6. La Guardia enemiga absorbe daño, pero no daño a Estructura.

## Desequilibrio del enemigo
- Al llegar a 0 de Estructura en el turno N, ya sea por tu ataque o por un desvío durante su acción, queda Desequilibrado hasta el final de tu turno N+1.
- Pierde su próxima acción y el ciclo sigue desde la acción siguiente.
- Mientras está Desequilibrado no recibe daño a Estructura. Al terminar, recupera la Estructura máxima.

## Guardia y desvío
- La Guardia no se consume entre golpes y vuelve a 0 al empezar tu turno. Su altura es la de la última defensa jugada.
- En un ataque doble, la Guardia se aplica a cada golpe. Como no se consume, si desvía un golpe desvía todos, y el desvío se premia **una vez por acción**: +1 Aliento, +1 extra en xūbù, −3 E al enemigo y los bonus de Tí Xī o Hǔ Bào Tóu.
- Bloqueo con altura incorrecta: absorbe la mitad (redondeo hacia abajo) y el daño a Estructura también se reduce a la mitad.
- Estructura recibida: primero se aplica la mitad por bloqueo, después la mitad de mǎbù, y después el +2 de gōngbù (solo si queda algo).

## Estructura del jugador
Si llega a 0, el próximo turno empieza con −2 de Aliento (mínimo 0) y la Estructura se restablece a 10 en ese momento.

## Formas
- La subida arranca sin formas (`RunState.knownForms` vacío). Al ganar un combate que no es el último, se sortea una forma no aprendida y permitida por el camino (`pool`) como `rewardForm`. Elegir carta (o saltear) la descarta; `chooseForm` la aprende sin sumar carta.
- Con camino elegido, `_shuffleForms` pone primero una forma del camino 2 de cada 3 veces (botín, maestro y `EventGain.form`). `FormDef.isLong` (5+ pasos) marca las formas largas; las tres de camino se abren en 开脉.
- El nodo `disciple` pelea con `ghostFoe(run.ghost)` (`disciple_tiger|snake|crane` si el caído tenía camino; lo arma `CombatController.start`). `isGhostFoe` reconoce cualquier versión para el nombre «nº N», la intro y la carta que suelta.
- El combate solo sigue las formas conocidas (`CombatEngine.start(forms:)`). Las lecciones pasan las suyas en `LessonSetup.forms`.
- Efectos posibles: daño, Estructura, Guardia (+altura), robar, Aliento (`breath`), curar (`heal`, hasta la Vida máxima) y `fistBonus` (+daño a los Puños con daño, acumulable, todo el combate).
- Solo los Puños, Palmas y Patadas pueden interrumpir. Las defensas y técnicas nunca interrumpen, aunque estén en otro paso de la secuencia.
- El efecto de la forma no recibe el bonus de postura; sí le aplican el ×2 por desequilibrio, el ½ del Gólem y Hǔ Xiào.
- Interrumpir del Monje: si no lo desviás, todas las formas vuelven a 0.

## Enemigos
- **Chillido:** al empezar tu próximo turno, después de robar, tenés que descartar 1 carta antes de hacer cualquier otra cosa.
- **Discípulo:** si tu postura al terminar el turno es la misma que al terminar el anterior, el ataque que ejecuta en ese momento suma +5 de daño y +2 a Estructura. El primer turno no cuenta.
- **Gólem:** Carga se acumula para su próximo ataque.
- **Salamandra:** su Guardia dura hasta su siguiente acción.
- **Escamas (Eco del Dragón, 4):** restan su valor a cada golpe (cartas, formas y desvíos), después de la mitad del Inamovible y antes de la Guardia. No cuentan mientras está Desequilibrado. Al desequilibrarse pierde una escama (evento `ScaleShed`), para todo el combate.
- **Eco del Dragón:** al cruzar el 50% de Vida cambia de fase en el acto y el ciclo empieza desde el paso 0. La intención muestra cuántas acciones faltan para el Aliento del Dragón.
- **Fase 3 del Dragón (30%):** las escamas vuelven a 2 si tenía menos (evento `ScalesRegrown`); el ciclo pasa a barrido bajo doble y Aliento. Si un golpe cruza los dos umbrales a la vez, entra directo en la fase 3.

- **Reacciones:** algunos comunes cambian su próxima acción si repetís postura, al recuperarse del desequilibrio o si cae su compañero de escena; después siguen su ciclo donde estaba. El globo muestra «¡Reacciona!».
- **Roles:** con otro en escena, al terminar el turno enemigo el protector le da Guardia a su compañero y el sanador cura al más herido (desequilibrados no).

## Salas y retos
- **Niebla:** en los turnos impares no se ve la intención. **Viento:** las patadas cuestan 1 de Aliento menos. **Puente:** los rivales vienen de a uno. **Campana:** al terminar cada tercer turno golpea a todos (4/6/8 por etapa); tu Guardia cubre; a los rivales no los baja de 1. **Lluvia (雨):** la Guardia de las cartas de defensa rinde 75% (redondeado) y al empezar tu turno conservás la mitad de la que te quedó. **Emboscada (伏, solo en el bosque, peso doble):** los rivales arrancan sin la cobertura del bambú, pero su intención del primer turno no se ve.
- **Retos:** sin perder Vida; rematar al último rival Desequilibrado; ganar en ≤2 turnos; no terminar dos turnos seguidos en la misma postura. Cumplirlo da +10/14/18 de jade.

## Mano
- Al empezar el turno robás el tamaño de mano completo de tu camino; las cartas retenidas son extra y se suman. Las cartas robadas por efectos también pueden superar ese tamaño.
- Retener se elige al terminar el turno (acción `EndTurn(retain: [...])`).
- Bàoquán Lǐ (Saludo marcial) roba 2 y se agota; se puede jugar en cualquier turno (antes era solo el turno 1 y quedaba muerta si la robabas tarde).

## Dificultad
- Se elige al crear la run y se guarda en ella (`RunState.difficulty`; las runs viejas se leen como Normal).
- Vida inicial y curación de la fuente salen de la dificultad.
- Al ganar una subida se guarda la dificultad (`ProgressStorage`, fuera de la run). Shifu está bloqueada hasta tener una victoria en Difícil (o en Shifu).
- Al empezar cada combate de la subida se escalan la Vida y la Estructura del enemigo (redondeo al entero más cercano). El daño de cada ataque (con Carga y castigo incluidos) se escala al anunciarlo y al ejecutarlo, así que la intención muestra el número real.

## Recompensas
- Se ofrecen 3 cartas al azar de los pools de `rewards.pools`.
- Un pool con el nombre de un camino (`tiger`) solo aparece si seguís ese camino. Antes del santuario no sale ninguno.

## Mapa generado
- **Tres tramos por etapa (02/12):** 18 salas: falda (0–5), ladera (6–11), umbral (12–17). Guardián y fuente cierran la falda y la ladera; fuente y jefe cierran el umbral. Cada tramo trae sus escenarios, rivales más duros (`acts[].enemyMods`) y su hora del día. El mapa muestra «Tramo · Sala n de 6» y un cartel al entrar a un tramo nuevo.
- **Historia de etapa (02/12):** Ming (etapa 1), Tie (2) y Shuang (3) hablan al empezar la etapa, al entrar a la ladera y al umbral, y al vencer al jefe. Una vez por subida (`RunState.story`); la primera vez en la partida, entero; después, corto.
- `run.floors` en `game_balance.json`: cada piso tiene un ancho (`width`, fijo o `[min, max]`), tipos con peso (`types`) y enemigos posibles (`enemies`).
- Se genera en `RunEngine.newRun` con la semilla de la run (`lib/domain/run/map_gen.dart`) y se guarda en la run (`RunState.map`). Las subidas guardadas sin mapa se descartan.
- Reglas: al menos un combate en cada piso que los permite; santuario, fuente, mercader y maestro como mucho uno por piso; mercader y maestro aparecen al menos una vez en el mapa; enemigos sin repetir dentro de un piso.
- Conexiones: cada nodo se une con los que le quedan enfrente; entre pisos del mismo ancho se suman diagonales al azar sin cruces.
- **Élite opcional** (`elite` % y `elites` del piso; hoy pisos 5 y 7 al 40%): si el piso tiene más de un lugar, uno de sus combates pasa a ser uno de `elites`, sin escolta ni grupo. Los élites no se repiten en el mapa mientras queden otros (el del piso 9 también evita al opcional). Es élite por su rango, así que da talismán, arma, loto y mercader como cualquier élite.
- Se empieza eligiendo entre los nodos del primer piso (los que no tienen ninguno antes).

## Mapa con memoria
- **Hora del día** (`RunEngine.timeOfDay`): en el primer 40% de la etapa no hay ocaso (pasa a alba) y desde el 70% no hay alba (pasa a ocaso); la niebla, a cualquier hora. No usa la suerte de la subida. El mapa dice «Mañana / Mediodía / Atardecer» junto a la sala y se tiñe de dorado al atardecer.
- **Tablilla** (`Memorial`, `memorialFrom`): si el último discípulo del registro cayó, en la subida siguiente queda una tablilla en la fila y la etapa donde cayó («Aquí cayó el discípulo N ante X»).
- **Revancha** (`NodeMark.revenge`): en esa fila, una pelea del mismo rango pasa a tener al rival que lo venció (si ya estaba en una puerta, esa). Vencerla da +12/16/20 de jade (`run.rooms.revengeJade`, `RunState.revengeJade`, se ve en el botín). No hay revancha contra el Discípulo Perdido.
- **Atajos de Shuang** (`NodeMark.shuang`): con capítulos de su hilo leídos, cada fila (desde la 2.ª y antes de las dos últimas) tiene 12% por capítulo de que una pelea común traiga su marca 霜, con tope de 2 por etapa. Sus rivales arrancan con 25% menos de Vida (`weakenPct` en `CombatEngine.start`).
- Revancha y atajos usan un generador propio derivado del de la subida: el resto de la montaña queda igual.

## Tramos con costo y pistas (27/11)
- **Las puertas no dicen qué son.** Cada puerta muestra una pista del mundo (`DoorSign`) y el tramo para llegar (`PathToll`). Pistas: huellas 迹 (pelea común, 65%) o voces 声 (pelea 35%, evento 50%); humo 烟 (evento 50%, mercader 50%); campanilla 铃 (mercader); estandarte 旗 (élite de la cuesta); puerta sellada 锁 (cofre). Con pista no se ve el premio, el grupo, la condición ni el reto (sí las marcas de la memoria 仇 霜); se ven al entrar.
- **Ver de lejos (02/12):** sobre cada puerta asoma lo que hay en la fila de arriba detrás de ella: estandarte 旗 (élite), puerta sellada 锁 (cofre) y, si ya se conoce a Tío Bao, su campanilla 铃. Es exacto: se calcula igual que al entrar (`RunEngine.beyond`). Quien conoce a Bao ve siempre la campanilla en su puesto (nunca humo), y Bao recuerda la última carta que se le compró.
- **Puntos fijos** (pisos de una sola puerta: santuario, guardián, fuente, jefe; y el maestro): se ven tal cual, sin pista ni tramo.
- **Tramos** (`run.tolls` en `game_balance.json`):
  - Sendero llano: gratis. Pelea común, evento o mercader.
  - Puente de peaje: 20/26/32 de jade por etapa. Una pelea común que paga con **talismán** (el talismán en la tienda cuesta 50/60/85). 30/35/40% por fila desde la fila 2 y antes de las tres últimas, solo si en la fila queda otra pelea común gratis.
  - Cuesta empinada: el élite que se puede esquivar; se empieza la pelea con 1 de Aliento menos (`breathToll` en `CombatEngine.start`). Da talismán y **una llave**.
  - Senda oculta: 1 llave. Una puerta de más (si la fila tiene menos de 3 y no es de pelea obligada), 45% por fila, una por etapa. Lleva al **cofre sellado** (`sealed_chest`, nunca sale al azar): rollo de técnicas raras, sello tallado (talismán raro) o 55 de jade, todo sin costo.
- **Llaves** (`RunState.keys`): +1 por vencer al élite de la cuesta y +1 por la revancha. Se ven en la barra del mapa (钥).
- **Garantía** (`test/domain/tolls_test.dart`): siempre hay un sendero llano; si la fila tiene peleas, una es gratis; cada tramo pago lleva a lo que promete. Retirarse de una pelea a medias devuelve el peaje. Sin jade o llave, la puerta se ve apagada y la tarjeta dice qué falta.
- Usa un generador propio derivado del de la subida (como las condiciones de sala). Los bots ven el tipo real y eligen solo tramos pagables (`RunEngine.enterable`).

## Picos con reglas
- Además de los números, algunos Picos traen una regla (se acumulan): 2, la niebla tapa la intención del primer turno de cada pelea; 4, élites y jefes pelean con campana (si la sala no trae otra condición); 6, cada élite suma su segunda pregunta (`second` en `enemies.json`: espinas, curarse antes de actuar o furia propia); 8, aire fino: 1 de Aliento menos por turno hasta respirar en esa pelea; 10, el jefe tiene una fase más, a la mitad de su último umbral, con su primer ciclo.
- La campana no deja al jefe por debajo del umbral de su próxima fase.
- Ganar en un Pico (Normal o más) con un camino guarda la marca de ese camino: el Pico más alto ganado con él.

## Legado
- Al empezar una subida, si hubo otra antes, `RunEngine.legacyOf(ascents.last)` arma el legado del discípulo anterior (ganó o cayó): su `keepsake` con `upgradePct`% (50) de las mejoras, y `maxHp` (3) si llegó a la etapa `hpStage` (1 = la segunda) o `jade` (15) si no. Datos en `legacy` de `game_balance.json`.
- `newRun(legacy:)` abre la fase `legacy` (pantalla `/legacy`); `chooseLegacy` suma la carta al mazo o los números y sigue con el talismán de los meridianos si había, o al mapa. Si solo tenía iniciales, se ofrece únicamente la opción de números.
- No reemplaza al Discípulo Perdido: ese sigue llevando la carta completa del último caído.

## Jade y mercader
- Cada combate ganado da `jade.common` + 0..`jade.spread` (élite: `jade.elite` + 0..`spread`). El jefe no da (termina la subida).
- El mercader (`merchant` en el balance) ofrece `cards` cartas del pool de recompensas, 1 talismán común que no tengas y dos servicios por visita: quitar una carta y mejorar una carta (+`fountain.upgrade`).
- No se puede comprar sin jade suficiente.
- **Ofrenda:** al terminar la subida (gane o caiga), el jade que sobra da `meridians.lotus.jadePer` (5) de jade por semilla, con el % de loto del árbol (`RunEngine.offeringOf`). Se suma al loto del `Ascent` (`jade` y `offering` quedan aparte para mostrarlo).

## Maestro errante
- Ofrece hasta `master.forms` formas que todavía no sabés y que tu camino permite.
- Se elige una sola cosa: aprender una de ellas o mejorar una carta (+`fountain.upgrade`).

## Desafío diario
- Desde la escuela (cuando ya subió algún discípulo): «Desafío de hoy».
- Misma semilla para todos ese día, en Normal y sin Pico, con el camino del día (Tigre, Serpiente y Grulla se turnan) desde la primera sala. El santuario solo lo confirma.
- No usa nada de la partida: ni meridianos, ni escuela, ni hilos, ni cultivo, ni Discípulo Perdido, ni herencia.
- Un solo intento por día; abandonarlo cuenta como jugado.
- No deja aliento, loto, jade, maestría ni Picos. Guarda jugados, cumbres y piso más alto por camino, y la racha de días seguidos.

## Dominio de la etapa (01/12)
- Cada etapa tiene una barra de dominio: cada pelea ganada suma 1 y el élite, 2 (huir o el jefe, nada); cumplir el reto de la sala suma 1 más y resolver un evento sin pelea (explorar), 1. Al llegar a 4, a 8 y a 11, después del botín, se elige 1 de 3 **bendiciones** del lugar.
- Las bendiciones son talismanes de la etapa (`"rarity": "blessing"`, `"stage": N` en `talismans.json`): 5 por lugar, nunca salen como premio ni cuentan para los hitos de talismanes, y se pierden al subir a la etapa siguiente (el dominio vuelve a 0), salvo **una** que se elige llevar en la fogata del campamento (la que viene de antes no cuenta para los umbrales de la etapa nueva).
  - **Bosque:** Brote de Bambú (curar 3 al ganar), Caña Flexible (desvío daña 5), Sombra del Bosque (conservás 25% de la Guardia), Viento entre las Cañas (+1 Aliento el primer turno), Rocío de la Mañana (+4 Estructura).
  - **Monasterio:** Incienso (forma cura 6), Gong (rival −3 Estructura), Sutra Abierto (robar al quebrar), Quietud Zen (+1 Guardia al cambiar de postura), Cuenco de Limosna (+10 jade por pelea).
  - **Cumbre:** Picada del Águila (+2 a golpes pesados), Nieve Eterna (+5 Estructura), Mar de Nubes (+1 Aliento al encadenar), Sol de la Cumbre (+6 daño con Vida baja), Pino del Risco (conservás 25% de la Guardia).
- Se ve como un anillo rosa alrededor del sello de la regla en la barra del mapa; tocarlo muestra cuánto falta.
- Datos: `run.dominion` en `game_balance.json` (`thresholds`, `win`, `elite`, `choices`).

## Regla propia de cada etapa (01/12)
- Cada etapa trae una regla que vale en todas sus peleas de la subida (no en lecciones). Se ve como sello en la barra del mapa (tocarlo la explica), en la ficha del combate y, al superar una etapa, se anuncia la de la siguiente.
- **Bosque · Bambú (竹):** arrancás cada pelea con 2 de Guardia y cada rival (también los de las oleadas) con 12. Solo cubre el primer golpe de cada lado.
- **Monasterio · Campana (钟):** toda pelea sin otra condición de sala tiene la campana (cada 3 turnos golpea a todos; la Guardia la frena).
- **Cumbre · Aire fino (薄):** 1 de Aliento menos por turno hasta que respirás en esa pelea. Se suma al del Pico 8.
- Datos: `rule` de cada etapa en `run.stages` (`{"id": "bamboo", "value": 2, "enemy": 12}`).


## Preguntas de los élites y momentos de los jefes (01/12)
- El golpe fuerte de cada élite trae una **pregunta** para ese turno (se ve sobre su globo, con el progreso). Tipos: completar una forma, hacerle N de daño, no golpearlo, golpearlo N veces, usar N tipos de ataque, terminar con N de Guardia, respirar, cambiar de postura.
- Respondida al terminar el turno: el golpe no sale, el ciclo sigue y ganás 1 de Flujo. Sin responder: el golpe suma `enemyBreak.askPunish` (4) de daño. Desequilibrado o reaccionando, no pregunta.
- Al entrar en cada fase, el jefe tiene un **momento firma** con nombre y frase: golpe inmediato (la Guardia lo frena), corte de formas, escarcha (robás menos el próximo turno) o rugido (perdés la Guardia y Aliento el próximo turno). Si tiene momento, no gana la Guardia de fase.
