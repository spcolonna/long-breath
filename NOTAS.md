# NOTAS — estado del trabajo (para seguir desde un chat nuevo)

Última actualización: 06/11/2026 · rama `main`, pusheado.

## Qué es
Long Breath: roguelike de cartas de kung fu en Flutter (iOS), en español. Subís una montaña de 3 etapas (11 pisos cada una) peleando con cartas de postura.
- Manual de reglas: `docs/manual.md`
- Guía de feel: `docs/feel.md`
- Balance: `docs/balance.md`
- Ideas a futuro: `docs/futuro.md`
- Arte: `docs/arte/` (`prompts.md`, `relevamiento.md`)

## Reglas de trabajo (del usuario)
- **Comunicación:** responder en español, conciso y con el resultado primero. Para investigar código, usar subagentes (Explore/Plan).
- **Commits:** firmar con `git -c user.name=spcolonna -c user.email=spcolonna@gmail.com commit ...`. El mensaje termina con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Después, push.
- **Estilo:** nada oscuro. Feel premium según `docs/feel.md`, con háptica en todo lo nuevo.
- **Ideas a futuro:** van en `docs/futuro.md`.
- **Formato:** nunca correr `dart format` sobre directorios enteros ni sobre `combat_screen.dart`.
- **Arte:**
  - correr `python3 tool/art_status.py` antes de pasar prompts;
  - no pedir imágenes repetidas y avisar si algo es recoloreo;
  - un prompt por imagen.
- **Disco y capturas:**
  - Hay poco disco: borrar capturas, temporales y `build/ios` al terminar.
  - No mirar capturas salvo para verificar algo visual. Si hace falta una, achicarla (`sips -Z 600` o scale 0.5) y hacer zoom a la zona que importa.
  - Para texto y estructura usar logs, tests, `read_page` o `get_page_text`.
  - Nada de capturas, videos ni datos de simulación en el repo: van al scratchpad y se borran al terminar.
  - Si se crean simuladores para una prueba, borrarlos al final.
- **Dónde va lo importante:** los números, conclusiones y decisiones se anotan en este archivo.
- **Al terminar cada tarea:** recomendar la siguiente sin que lo pida.

## Simulador (no perder la partida del usuario)
- **Dispositivo:** `D3BAFB7A-9E93-47CA-ADBC-349354810298`, bundle `com.oraki.longBreath`.
- **No tocar:** el simulador «Sandora Test» (430B221E) corre otra app, ZenGarden.
- **Probar** en partidas distintas de la Partida 1.
- **Antes de instalar, respaldar.** Al reinstalar cambia la ruta del contenedor, así que hay que recalcularla.

```bash
C=$(xcrun simctl get_app_container D3BAFB7A-9E93-47CA-ADBC-349354810298 com.oraki.longBreath data)
cp "$C/Library/Preferences/com.oraki.longBreath.plist" <scratchpad>/backupN.plist
cp -R "$C/Documents/run_logs" <scratchpad>/runlogsN
```

- **Instalar:**

```bash
flutter build ios --simulator --debug
xcrun simctl install D3BAFB7A-9E93-47CA-ADBC-349354810298 build/ios/iphonesimulator/Runner.app
xcrun simctl launch D3BAFB7A-9E93-47CA-ADBC-349354810298 com.oraki.longBreath
```

- **Después:**
  - comparar el plist con `cmp` usando la ruta nueva del contenedor;
  - si cambió, restaurar el respaldo;
  - borrar `build/ios`.
- **No sirve** `simctl spawn defaults` para el guardado.

## Registro de subidas
- **Dónde está:** cada subida queda en texto en `$C/Documents/run_logs/slot<N>/actual.log`. Las anteriores se archivan con fecha y se guardan las últimas 20 por partida.
- **Qué incluye:** camino y alternativas, jugadas, estado por turno, botín, compras y eventos.
- **Desde la app:** el botón «Copiar registro» lo copia.
- **Para revisarlo rápido:**

```bash
grep -E "CAMINO|gana el combate|pierde|compra|evento:|respira|COMBATE" actual.log
```

## Comandos útiles

```bash
flutter analyze
flutter test                          # 306 tests, todos pasan
python3 tool/make_audio.py            # regenera todo el sonido (o: make_audio.py <id>)
dart run tool/simulate.dart --runs 300 --profile promedio --difficulty normal   # ~45 s
dart run tool/simulate.dart --runs 300 --profile experto --difficulty normal
flutter gen-l10n                      # tras editar lib/l10n/app_es.arb
python3 tool/art_status.py
python3 tool/optimize_art.py          # tras agregar PNG de arte
```

macOS no tiene `timeout`.

## Rutas clave
- **Motor de combate:** `lib/domain/combat/combat_engine.dart` y los eventos en `combat_event.dart`.
- **Pantalla de combate:** `lib/delivery/screens/combat_screen.dart` (enorme; no formatear).
- **Efectos visuales:** `lib/delivery/widgets/juice.dart` (Shake, Bounce, ArtBurst…), `hero_sprite.dart` y `enemy_sprite.dart`.
- **Registro:** `lib/delivery/log/run_log.dart`.
- **Datos:** `assets/data/` (`enemies.json`, `cards.json`, `game_balance.json` con pools por piso, `events.json`, `forms.json`, `talismans.json`, `weapons.json`).
- **Textos de UI:** `lib/l10n/app_es.arb`. **Textos de contenido:** `assets/l10n/content/es.json`, que se edita como texto, nunca con `json.dumps`.

## Hecho en esta sesión
- **13/11 — 6 imágenes nuevas (169/169 en `art_status`, sin recoloreos de enemigos):**
  - Retratos `npc/shuang`, `npc/ming` y `npc/tie`: en los eventos (`eventPortrait` en `event_screen.dart`; `NpcPortrait` de 150 con el sello del evento en lugar del círculo con hanzi) y Shuang en sus pergaminos del registro.
  - Élites `dragon_reflection` y `lion_celadon` con arte propio; `VARIANTS` de `tool/recolor_enemies.py` quedó vacío.
  - Ícono `icons/page` (vía `GameIcon(Icons.history_edu)`): en la página que sale del cofre y en los pergaminos `page_*`.
  - Test `test/event_portrait_test.dart`. Prompts marcados ✅ en `docs/arte/prompts.md`.
- **`c0119ca` — cartel de «¡Forma completa!»:**
  - Antes se cortaba porque el slow motion (`timeDilation`) estiraba la animación mientras un timer de reloj lo quitaba.
  - Ahora se quita en `onEnd` de la animación.
  - Muestra un rótulo, el nombre, el hanzi y pinyin, y una píldora con el efecto.
  - Dura 2,6 s, o 3 s si es forma larga, y tiene háptica triple.
  - Los pasos de la forma quedan dorados un momento en el panel.
- **`67f200e` — Respirar:**
  - Con la mano vacía robaba 0 y gastaba Aliento igual.
  - Ahora roba `max(mano, breatheMinDraw)`, con `breatheMinDraw: 3` en `game_balance.json` → `player`.
  - Lleva test, y se actualizaron el tutorial y el manual.
- **`67f200e` — golpe que se veía doble:**
  - `Shake` (en `juice.dart`) devolvía el hijo solo cuando estaba quieto y `Transform` cuando animaba. Ese cambio de árbol rearmaba la arena al empezar y al terminar la sacudida, y se repetían las entradas del héroe y del rival.
  - Pasaba solo con golpes pesados: los que desequilibran, pegan 10 o más, o matan.
  - Ahora siempre devuelve `Transform.translate`.

- **Arte (06/11):** integradas las 6 cartas de cadena de postura (`ma_zhuan_gong`, `gong_zhuan_xu`, `xu_zhuan_ma`, `hu_hui_shen`, `she_zhuan_shen`, `he_luo_di`) y el arte propio de `monk_amber` (Monje del Incienso) y `monk_slate` (Ermitaño de Pizarra), que salieron de `VARIANTS` en `tool/recolor_enemies.py`. 
- **Arte completo (06/11):** integradas las 17 que faltaban (5 de la Grulla y 12 de arma). `art_status.py`: 160 ✅ · 2 🎨 · 0 ❌. `jian_chuanxin` llegó apaisado (1536×1024) y se recortó al contenido y se dejó cuadrado. Los 2 recoloreos (dragon_reflection, lion_celadon) son por diseño.

## Hecho (06/11, antes de la build +3)
- **Sonido:** no había ni un archivo, todo era silencio. `tool/make_audio.py` sintetiza:
  - 109 efectos, con una voz por cada uno de los 49 enemigos;
  - 5 loops de unos 70–80 s y 3 jingles en OGG, unos 11 MB en total.
  - `Sfx` nuevos: `tap`, que suena en cada botón vía `Haptics.tap`, más `scroll_open`, `realm_up`, `achievement`, `heal`, `talisman_trigger` y `weapon_trigger`.
  - `test/audio_assets_test.dart` comprueba que no falte ningún archivo.
- **Trampa de compilación:** después de `flutter build ipa`, el simulador puede quedarse con el `objective_c.framework` de iPhone. Entonces `path_provider` no carga, el audio cae en silencio y el log muestra `audio: Invalid argument… objective_c`. Se arregla con `flutter clean` antes de compilar para el simulador. Si funciona, el log dice `audio: 109 efectos y 8 pistas`.
- **Legibilidad:**
  - `PaperPanel` y `Palette.halo` en santuario, resultado, maestro, recompensa, registro y etapa superada.
  - El beneficio de cada animal se lee entero.
- **Rival en pergamino:** `ScrollFrame` (extraído de `LoreScroll`) y `widgets/enemy_scroll.dart`. Se abre al tocar la placa, el globo o las escamas.
- **Enemigos chicos:**
  - El globo de intención va al frente y es compacto: con un enemigo muestra chips cortos; con dos, «+N».
  - El sprite tiene un mínimo de 112 px con dos enemigos y 150 px con uno, y crece hacia arriba (`OverflowBox`).
  - En el caso de la Dama del Viento con el Murciélago de Escarcha pasó de 58 a 112 px. Lo cubre `test/enemy_size_test.dart`.
- **Mapa y balance:** ver `docs/balance.md` §3j.
  - Máximo 2 lugares seguidos sin combate y mínimo 6 combates por camino.
  - Entre etapas se cura el 40% de lo que falta.
  - Normal: promedio 24% → 16%, experto 56% → 51%.
- **Íconos:**
  - Los 3 de combate (`heart`, `charge`, `stolen`) ya están integrados (`87c25c2`).
  - Los talismanes y el arma siguen como sellos de hanzi, por diseño.

## Análisis de balance (06/11, Normal, Partida 1)

**Registros del usuario:**

| Subida | Final | Detalle |
|---|---|---|
| 1 | Piso 8 | Muere con el gólem: entra con 27 de Vida y lo deja en 18/81. Lo remata un golpe de 21 contra una guardia a la altura equivocada. |
| 2 | Piso 5 | El discípulo del piso 2 (85 de Vida) le baja de 50 a 9. Muere después con gólem y discípulo juntos. |
| 3 | Jefe del piso 11 | Llega con 40/52. Deja al dragón en 17/173 y muere con su golpe de fase 2 (30, recibe 25). |

**Sensación del usuario:** subir hasta el gólem o el jefe es demasiado fácil. Morir con el gólem no le molesta. Decidió **no tocar el gólem**.

**Simulación de referencia** (promedio, Normal, 300 runs): 32% de victorias. Llega a la etapa 2 el 58% y a la etapa 3 el 42%.
- **Comunes de la etapa 1:** unos 3 turnos y entre 3 y 8 de Vida perdida. El murciélago pierde 4,3, el mono 3,1, la salamandra 8,2 y el bandido 7,3.
- **Comunes de la etapa 2:** el murciélago de hielo, el simio de nieve, la espada voladora y el guqin caen en unos 2,2 turnos y quitan menos de 3 de Vida.
- **Los picos** son el discípulo (10,5), el gólem (13,4), el hombre de bronce (15,6), los élites (entre 15 y 17) y los jefes.

**Conclusión:** la dificultad está concentrada en unos pocos picos y los comunes son de trámite. El objetivo de balance es una escuela nueva con promedio cerca del 26% (ver `docs/balance.md`).

## Balance hecho (06/11)
- Más Vida para los comunes débiles y el discípulo fuera del piso 2. Promedio 32% → **26%**, experto 58% → 59% (Normal, 300 runs). Detalle en `docs/balance.md` §3f.
- **Hallazgo:** los comunes de la etapa 3 no se alargan subiendo la Vida (siguen en ~2,6 turnos y quitan ~3 de Vida).
- **Etapa 3 con más daño** (murciélago de hielo, simio de nieve, espada voladora, guqin, buey, discípulo del viento): Vida perdida por pelea ~3,5 → ~4,6; promedio 26% → **23%**, experto 59% (igual). Detalle en `docs/balance.md` §3h. Más números rinden poco: sus golpes son altos y se desvían; lo siguiente sería mecánico.
- **Etapa 3 con mecánica (06/11):** nuevo `"wear": true` en intents (cada golpe gasta la Guardia; ver `docs/balance.md` §3i). Murciélago y guqin desgastan, simio y buey pegan de entrada, la espada cambia de altura. Se devolvió parte del daño crudo. Promedio **24%**, experto **56%**; Vida perdida con esos comunes 4–5 → 6–7,6. Subir estructura no alarga peleas (descartado).

- **13/11 — Relevamiento de salto de calidad:** `docs/salto-de-calidad.md` (solo propuestas, nada implementado). Ejes: pelea viva (Flujo, Respirar recargable, contragolpe, enemigos que reaccionan), romper la estrategia «siempre Vida», etapa en 3 actos con dominio propio, mapa como sendero ilustrado, escuela que crece, historia, lavado de interfaz (tipografías, íconos pintados, shaders) y audio real. Se sugiere empezar por las fases A (lavado visual, 0 arte) y B (pelea viva, 5 imágenes).
  - **Dato del usuario:** la etapa 1 se termina en ≤15 min y eligiendo siempre Vida se llega muy alto sin esfuerzo. El bot promedio (4% sin árbol) **no representa** a una persona: hace falta un bot «prudente» (Vida primero) y comparar con los `run_logs`. El usuario prefiere etapas más largas con progresión dentro de la etapa, no más cortas.

## 13/11 — Aplicando docs/salto-de-calidad.md (fase A en curso)
- Hecho: tipografías (Alegreya cuerpo, Cormorant títulos ≥20 pt, Ma Shan Zheng respaldo de hanzi; `docs/arte/fuentes.md`) y grano de papel por shader (`shaders/paper.frag`, `PaperGrain` en `backdrop`).
- Hecho: rareza de cartas (`CardRarity`, clave `rarity` en `cards.json`): 21 raras y 1 legendaria por camino (hu_pu, jin_she, he_ming); iniciales y armas, comunes. Premios y tienda sortean con peso común 4 / rara 3 / legendaria 1 y recargo en tienda +5 / +15 (`rewards.rarityWeights` y `raritySurcharge` en `game_balance.json`). En la carta: forma del tipo bajo el costo (palma círculo, puño cuadrado, patada triángulo, defensa escudo, técnica rombo), gema de rareza en el adorno del pie y destello de oro que cruza el marco de las legendarias (quieto con movimiento reducido); todo con `Semantics`. Simulación Normal, 300 runs: promedio 4% y experto 23% igual que sin pesos (el bot promedio sigue sin representar al jugador; fase C).
- Sigue en A: bordes de pincel y oro con brillo en el resto de la interfaz, HUD de combate, glosario tocable; antes del HUD, partir `combat_screen.dart`.
- Ojo: no correr `dart format` en archivos viejos (reformatea miles de líneas); hacer cambios mínimos.

## Pendiente
1. Probar la build +2: que suene todo (música por pantalla, toques, golpes) y si la etapa 3 sigue fácil. Seguir juntando registros del usuario y comparar turnos y Vida perdida por piso con la simulación.
2. Probar en el juego la etapa 3 nueva (desgaste, embestida del buey, espada que cambia de altura) y ver si la línea «Cada golpe gasta tu Guardia» se entiende. Las peleas siguen cortas (~2,5 turnos).
3. **TestFlight:** pantalla de carga hecha (`71a2648`, logo sobre papel). Hecho también: solo iPhone y solo vertical, `ITSAppUsesNonExemptEncryption=false` y `ios/Runner/PrivacyInfo.xcprivacy` (UserDefaults, CA92.1; no recopila datos). Ficha, textos de TestFlight y paso a paso en `docs/testflight.md`; política de privacidad en `docs/privacidad.md` (URL de GitHub, repo público). Bundle `com.oraki.longBreath` (iOS y Android). IPA `0.1.0+1` (06/11) con ícono de Flutter e iOS 13. IPA `0.1.0+2` (06/11): ícono propio (fuente en `docs/arte/app_icon.webp`, integrado con `python3 tool/make_app_icon.py icon <png>`) y target mínimo iOS 15.0 (aviso 90068). **Solo se subió el `0.1.0+1`; el +2 y el +3 locales no se subieron. IPA `0.1.0+2` rehecho (06/11) con todo: sonido, legibilidad, pergamino del rival, balance de §3j y los 3 íconos nuevos (Vida, carga, jade robado). El próximo tiene que ser `+3`.** IPA `0.1.0+3` (interfaz nueva, `70bdc98`) **subido el 09/11**; `build/` borrado. IPA `0.1.0+4` (mapa con niebla, tregua, paso de montaña, emboscadas; `8f8a24b`) armado el 09/11 y no subido. IPA `0.1.0+5` (estancias, campamento con votos, sueños del dragón, guardados robustos; `c8f4083`) armado el 10/11: reemplaza a la +4, falta subirlo; borrar `build/` después. IPA `0.1.0+6` rehecho el 12/11 sobre `918238e` (sendero de salas, balance «Duro», enemigo visible, hilos de Shuang y Tío Bao, páginas sueltas y crónica): reemplaza a la +5, falta subirlo; borrar `build/` después. IPA `0.1.0+7` armado el 17/11 sobre `55a5cd9` (fases A, B y C hasta fuente pareja): reemplaza a la +6, falta subirlo; borrar `build/` después. IPA `0.1.0+8` armado el 21/11 sobre `06d9211` (Técnica arreglada, 5 poses, aviso de furia, 14 íconos pintados): reemplaza a la +7, **subido el 21/11**; `build/` borrado. IPA `0.1.0+9` armado el 23/11 (rediseño fase 1: Normal duro, fases de jefe como barreras; arte de la escuela incluido, todavía sin pantalla): falta subirlo; borrar `build/` después. IPA `0.1.0+11` armado el 24/11 (fase 1 + escuela + meridianos ampliados + maestría por camino). IPA `0.1.0+12` armado el 26/11 (lo de la +11 más presentaciones y pantalla de progreso): reemplaza a la +9, +10 y +11 (no hace falta subirlas), falta subirlo; borrar `build/` después. Si el archivado falla con `NativeAssetsManifest ... objective_c`, hacer `flutter clean` y borrar `~/Library/Developer/Xcode/DerivedData/Runner-*`. IPA `0.1.0+13` armado el 27/11 sobre `967296e` (todo lo de la +12 más peleas variadas, mapa con memoria, Picos con reglas, desafío diario e inglés): reemplaza a la +9 a +12, falta subirlo; borrar `build/` después. La próxima es `+14`. IPA `0.1.0+14` armado el 02/12 (tramos, dominio 4/8/11, élites con pregunta, momentos de jefe, historia por etapa, ver de lejos, Bao reconocible, récord por camino) con Xcode 26.4 (vale hasta abril 2027), frameworks verificados arm64/iOS: reemplaza a la +13, falta subirlo con Transporter; borrar `build/` después. La próxima es `+15`. **Aviso 90725 de Apple (volvió en la +13):** desde abril de 2027 hay que compilar con el SDK de iOS 27 (Xcode 27); la +13 se armó con Xcode 26.4. **Antes de armar la +14:** el usuario instala Xcode 27 desde el App Store (macOS no lo ofrece por `softwareupdate`). Después: `sudo xcode-select -s /Applications/Xcode.app`, abrir Xcode una vez (componentes y simulador de iOS 27), `flutter upgrade` si `flutter doctor` se queja, borrar `build/`, `ios/Pods` y `~/Library/Developer/Xcode/DerivedData/Runner-*`, `flutter clean`, `pod install` en `ios/`, correr los tests, probar en el simulador y recién ahí `flutter build ipa`. Para confirmar el SDK: `xcodebuild -version` debe decir 27. El usuario crea la app en App Store Connect.
4. **Interfaz (07/11), va en la +3:** hecho:
   - botones con cuerpo de papel desde el tema;
   - `ScrollPanel` (marco y fundido) en registro, lecciones, meridianos, maestro, mercader y resultado; fundido solo en partidas, evento y etapa superada;
   - barra dorada y rebote global (`GameScrollBehavior`);
   - papel o halo bajo el texto suelto en evento, fuente, legado, talismanes, etapa superada, inicio y mercader.

   - mercader en pestañas (Cartas · Objetos · Servicios), sin «Hay más abajo»;
   - hitos del resultado en una fila de sellos (`HitoSealRow`); tocar uno muestra cómo se cumplió;
   - `ScrollPanel(hug: true)` + `shrinkWrap`: el marco abraza listas cortas (lecciones, meridianos, maestro).
5. **Mapa con niebla (09/11), va en la +4:**
   - Solo se ven las opciones de ahora, lo ya andado y la cumbre (jefe, atenuado): no se puede leer de antemano el camino fácil. Senderos solo entre lugares vistos.
   - Sellos más grandes (60/64/72 px, placa 12,5 px) y pisos más altos (`mapRowH` 126); `_bottom` 250 para que la tarjeta no tape el primer piso.
   - Elegir en dos pasos: tocar un lugar lo agranda y abre una tarjeta abajo (sello, nombre, qué ofrece, «Ir»); tocarlo de nuevo o «Ir» va. Sin elección, pista «Tocá un lugar…». Las opciones nuevas suben de la niebla una tras otra.
   - Falta probarlo en el teléfono (sobre todo si el paso extra molesta o suma).
6. **Cada nodo como un tramo (09/11), va en la +4:** tregua entre oleadas (se llamaba «respiro»; se renombró porque chocaba con el botón Respirar) (`175e101`), paso de montaña con 3 combates y seguir/volver (`a6f2156`) y emboscadas por etapa (ver `docs/futuro.md`). Simulación Normal, 300 runs: antes promedio ~22–24% y experto ~53–58%; con todo, promedio ~26–29% y experto ~61%. Queda un poco fácil: si se confirma en el teléfono, endurecer la emboscada (escabullirse 50%, −6) o la tregua (cura 8%). Falta probar en el teléfono la tarjeta de la tregua y la pantalla del paso.
7. **Estancias (10/11), después de la +4:** todo nodo de pelea (salvo élite fijo y jefe) es una estancia: 2 salas en los pisos 1–2 y 3 más arriba (`rooms` por piso en `game_balance.json`), sin volver al mapa (salir a mitad retoma en la pausa), tregua entre salas (`/stay`, reponerse ya o concentrarse/afilar para la sala siguiente) y cartas **solo en el cofre** del final (decisiones del usuario). El paso de montaña desapareció (los guardados viejos se leen como estancia). Palancas `run.stay`: Vida de comunes por sala 75/70/65%, jade de las salas intermedias 50%, cura entre salas 0. Simulación Normal, 300 runs: promedio **23%**, experto **62%**; subida ganada **~90 min** (meta vieja 45–75; el usuario acepta que sea más larga). Probadas: 4 salas arriba (promedio 14%), Vida 70/65/60 (21/67), cura 5% (35/80), jade 30% (16/51). Pendiente: medir repetición de enemigos y, si cansa, más comunes por etapa o una etapa más.
10. **Sendero de salas y «Duro» (11/11), va en la +6:** pedido del usuario tras jugar la +5: sentir la subida dentro de la etapa, sin curarse en cada sala, eventos y maestro como parte del camino (Hades/Absolum) y que el árbol pese. Hecho:
   - **Enemigo invisible** (`7f22ada`): en la oleada 2 el sprite heredaba la animación de caída (25% más grande, 26 px más arriba, cabeza bajo el globo). Test `enemy_wave_sprite_test`.
   - **Sendero** (`3ef45e8`): se va el mapa de nodos. Etapa = 13 salas que se abren de a una fila al entrar a cada sala (`path_gen.dart`, `RunEngine._openDepth`); 2–3 puertas con sello y **premio a la vista** (`MapNodeDef.reward`). Reglas `run.path`: mín. 8 peleas, máx. 2 salas seguidas sin pelear, maestro antes de la sala 8, mercader como puerta (cada ~4 peleas; en la 10 si no hubo), un desvío de élite por etapa. Sala 11 guardián, 12 fuente, 13 jefe. Barra de altitud (0–1.400 / 2.700 / 3.900 m), ladera que sube, discípulo que trepa; en combate «646 m · 7/13». Sin cura entre oleadas (`breather.healPct` 0). Los guardados viejos siguen con su mapa completo hasta terminar la etapa. Las estancias quedaron sin uso (código de salas y `/stay` por limpiar).
   - **Textos, lección y manual** (`8f060a3`).
   - **Balance «Duro»** (este commit): Normal enemigos 105/106 (Fácil 97/98, Difícil 108/110, Shifu 112/113); árbol con Vida +2/+8, cura al ganar +1/+1, Estructura +2, Aliento primer turno, +1 Respirar, 2 cartas templadas; loto 2 por pelea (élite 5, jefe 10, cumbre 20); reinos ×1,5 (135/375/690/1080/1575). Simulación Normal 300 runs (todo abierto): sin árbol promedio **4%** / experto **26%**; medio árbol **29%**; árbol completo **52% / 83%**. Escuelas (`--section meta`): el promedio gana su primera cumbre en la subida **9** (p25 6, p75 12) y completa el árbol hacia la **26**; el experto, en la 3 y la 18.
   - Ver la pantalla: `test/zz_shot_test.dart` (local, excluido de git) saca una captura de 440×956 con `flutter test test/zz_shot_test.dart --dart-define=OUT=<png> --dart-define=STEPS=6`.
   - Limpieza (12/11): fuera estancias (`RoomDef`, `rooms`, `roomStep`/`roomBoon`, fase `roomBreak`, `/stay`), `map_gen`, `map_layout`/`trail_painter`/`mountain_backdrop` y claves `stay*`. `mapRows` vive en `lib/domain/run/map_rows.dart`. Guardados viejos: la pausa entre salas o el paso siguen por las puertas.
   - Pendiente: probar en el teléfono; música por etapa y resto del plan pro.
9. **Plan «juego pro» (10/11):** `docs/plan-pro.md` (orden y decisiones) y `docs/historia.md` (biblia: nombres, sueños, votos).
   - **Hecho:** paso 1 (caída bien atribuida, guardados robustos, `errors.log` en Documents) y paso 3 parcial (campamento entre etapas con carta del maestro o sueño del dragón y voto opcional; un sueño nuevo en cada caída).
   - **Falta medir con simulación:** si conviene que los bots usen votos (hoy los bots no votan).
   - **Hilos (12/11):** Shuang (5 capítulos de evento, uno por subida, con lazo amable u orgulloso y dos finales) y Tío Bao (se presenta y cuenta un capítulo por subida si le compraste algo; en el 5, 10% de descuento). Marcas en `ProgressStorage.threads`, pergaminos `shuang_*` y `bao_*` en el registro. Detalle en `docs/historia.md`. Simulación sin cambios (promedio 4%, experto 28% sin árbol).
   - **Siguiente:** herido y herrero como hilos; páginas sueltas en el cofre y bestiario (plan pro 1.4).
8. Opcional: un lugar lacrado de la Grulla en el santuario, que muestre «se abre en 筑基 · 58/90».

## Notas técnicas
- Si un widget de animación devuelve `child!` cuando está quieto y lo envuelve cuando anima, el subárbol se remonta. Hay que devolver siempre el mismo tipo de widget.
- Los banners de combate se sacan con `onEnd` de la animación, nunca con timers de reloj, por `timeDilation`.
- El evento `FormCompleted` se emite en `combat_engine.dart` (`_advanceForms`).
- 12/11 Cofre y crónica (base, sin UI todavía): páginas sueltas `page_1..12` (15% por cofre, 1 por subida, marcas en `threads`, pergamino en el registro; motor `_page` con generador aparte) y crónica de enemigos (`chronicle.dart`, clave `bestiary` con victorias/caídas, `bestiaryProvider`, `enemies.<id>.lore` en es.json). **UI hecha (12/11):** la página se lee en reward_screen antes del botín (`_PageFound`) y el registro tiene la 5.ª pestaña «Crónica» (`widgets/chronicle_view.dart`, `/registry?tab=4`). Tests de motor, guardado, datos y pantalla; 311 en verde. Falta probarlo en el simulador/teléfono.

- Fase A (4/n): `combat_screen.dart` partido con `part` en `screens/combat/` (arena, enemy_stage, player, hand, action_bar, end_overlay); el estado (`_CombatScreenState`, ~1570 líneas) queda en el archivo principal. Sin cambios de código: contenido idéntico línea a línea, 314 tests.
- Fase A (5/n): HUD de combate. Placa del héroe (escudo de Guardia, Vida y Estructura en una pieza de papel con filo de oro) y sello de laca de la postura a la derecha: tocarlo es el Paso en T (el botón de la barra se fue; anclas de tutorial `stances`/`dingbu`/`guard` intactas). Abajo: medallón de Aliento con puntos en el arco, Respirar en píldora y Terminar turno grande. La fila de 3 posturas desapareció: la escena gana alto. Lugar previsto para el Flujo (fase B): a la izquierda de la placa. Captura de revisión: `test/zz_combat_shot_test.dart` (excluido de git, `--dart-define=OUT=...`).

### Fase A (6/n): glosario tocable (2026-11-16)
- `lib/delivery/widgets/glossary.dart`: 20 términos (`Term`, cada uno con hanzi y relacionados), explicaciones en `gloss*`/`term*` del ARB.
- `GlossaryText`: subraya en oro punteado los términos dentro de un texto (tabla de patrones en castellano; al traducir hace falta una por idioma). Se usa en el detalle de premio y del mercader.
- `showGlossary`: hoja de papel con sello, explicación y «Ver también»; tocar un relacionado cambia el contenido en el lugar.
- `showCardDetail`: pulsación larga sobre una carta (mano en combate y hoja del mazo) muestra la carta grande, su efecto y pastillas de términos. Antes el efecto solo se leía en premios y tienda.
- Tocables en combate: escudo de Guardia, fila de Estructura, medallón de Aliento y los chips del rival (Guardia, Espinas, Curación, Desequilibrado, Despierto, Abanico, Ladrón). Escamas sigue abriendo el pergamino del rival.
- Descubrimiento: pista en la hoja del mazo y una frase nueva en `tutHand`.
- Tests: `test/glossary_test.dart` (patrones, textos completos, ficha → glosario → relacionado). 319 pasan. No probado en el simulador.

### Fase B (1/n): Flujo (2026-11-16)
- Motor: `CombatState.flow` (0–3, `CombatEngine.flowMax`). Sube +1 al encadenar postura, desviar y cerrar forma; baja −1 con un golpe que entra sin Guardia (`!blocked && taken > 0`) y al terminar un turno sin jugar cartas. Evento `FlowChanged(level, delta, cause)`; también en el registro de subidas.
- Qué da: Flujo ≥1 → ataques +1 (`flowDamage`, va por `_styleDamage`, así la vista previa lo muestra); ≥2 → +1 carta al empezar el turno; 3 → también +1 Aliento. Todavía no hay Técnica del Camino (gasta el Flujo 3) ni capas de música/fondo.
- Vista: medidor 流 con tres tramos (jade, jade, oro) a la izquierda de la placa del héroe; con el máximo se dora. Vibra en cada cambio; cinta «Flujo 3» al llegar al tope. Tocarlo abre el término nuevo del glosario (`Term.flow`). Entra en 375 pt.
- Simulación Normal, 150 runs: promedio 2% → 3%, experto 23% → 27%. Sube algo; el ajuste fino va con la fase C (bot prudente).
- Tests: grupo `Flujo` en `combat_engine_test.dart` (desvío, golpe y turno quieto, tope, beneficios por nivel), medidor en `stance_chain_test.dart`. 323 pasan. No probado en el simulador.

### Fase B (2/n): Respirar recargable con modos (2026-11-16)
- Motor: `breathesLeft` ahora son cargas listas y `CombatState.breathCharge` los pasos hacia la próxima. Un paso al desviar, al cerrar una forma y al terminar el turno con Aliento sin gastar («aliento contenido»). `balance.player`: `breatheChargeAt` 3 pasos por carga, `breatheMax` 2 guardadas (con el tope no avanza). Se empieza con `breathesPerCombat` (1) + 百会 + picos; el Pico 9 ahora es «Empezás sin Respirar cargado» (se puede cargar).
- `Breathe(mode)`: `hand` (como antes: cambia la mano, cuesta `breatheCost`), `breath` (+`breatheBreath` 2 Aliento, gratis), `structure` (+`breatheStructure` 5 E hasta el máximo; `Invalid.structureFull` si está completa). Eventos `BreatheCharged`, `Breathed`, `StructureRecovered`.
- Vista: píldora de Respirar con aro de carga (un arco por paso, cargas al centro, rebota al cargarse); al tocarla, hoja con los tres modos (换 气 稳). En las lecciones solo se habilita cambiar la mano. Cinta «Respirar cargado» al completarse una carga. Textos de «una vez por combate» reescritos (tutorial, lección de formas, glosario, meridiano, pico).
- Bots: `breatheMode` (Estructura si está por romperse, mano si no hay ataque pagable, Aliento si le falta poco para atacar; con el tope gasta).
- Simulación Normal, 150 runs: promedio 3% → 7%, experto 27% → 35%. La ganancia viene casi toda de los modos sobre la carga inicial: con peleas de 2–3 turnos los bots casi no completan una recarga (con `breatheChargeAt` 3, 4 o 99 da igual). En jefes y élites sí pesa. Ajuste con la fase C.
- Tests: grupo `Respirar recargable` en `combat_engine_test.dart` (modos, sin carga, carga por Aliento contenido y desvío, tope); `lessons_flow_test` pasa por la hoja de modos.

### Fase B (3/n): Contragolpe (2026-11-16)
- Motor: cada desvío en el turno del rival deja `CombatState.counterReady` (uno por turno del rival, evento `CounterReady`). En el turno propio se usa con `Counter(mode)`: `free` (la próxima carta no cuesta Aliento: `counterFree`, `costOf` da 0 y se consume al jugarla), `draw` (roba `balance.player.counterDraw` 2), `flow` (+1 Flujo, `FlowCause.counter`; `Invalid.flowFull` al máximo). Sin desvío, `Invalid.noCounter`. Lo que no se usa se pierde al terminar el turno. Evento `Countered`.
- Sin timing ni pausa en el turno del rival: la elección queda para el turno siguiente, así el motor sigue siendo un reductor puro.
- Vista: sello dorado 反 que aparece en la barra (entre Respirar y Terminar turno) y late mientras está listo; al tocarlo, hoja con Golpe libre (免), Leer al rival (读) y Tomar el ritmo (流). Cinta «¡Contragolpe!» al desviar y «Próxima carta gratis» al elegirla. Glosario de Desvío lo menciona; la hoja del glosario ahora se desplaza si el texto no entra.
- Bots planificadores: `counterMode` (Flujo si le falta uno para 3, carta gratis si hay una de costo ≥ 2, si no robar); la búsqueda no explora `Counter`.
- Simulación Normal, 150 runs: promedio 7% → 11%, experto 35% → 41%. Se suma a lo de Respirar; el ajuste fino queda para la fase C.
- Tests: grupo `Contragolpe` en `combat_engine_test.dart` (desvío lo deja listo, sin desvío no hay, golpe libre, robar y Flujo, se pierde al terminar).

### Fase B (4/n): Técnica del Camino (2026-11-16)
- Motor: `CombatState.style` (camino de la subida; null en lecciones y muñecos). Con Flujo 3 se habilita `Technique()`: baja el Flujo a 0 (`FlowCause.technique`), evento `TechniqueUsed(style)` y el remate del camino. Sin Flujo lleno o sin camino, `Invalid.noTechnique`. Gratis (no cuesta Aliento).
- Remates (`balance.player.tech*`): Tigre «Zarpazo del Tigre» 12 de daño + 5 Estructura; Serpiente «Mordida en cadena» 3 golpes de 4 + 2 Estructura; Grulla «Vuelo de la Grulla» golpe de 6, +8 Guardia a la altura actual y roba 2.
- Vista: el sello del camino (虎 蛇 鹤, con su color) aparece y late en la barra mientras el Flujo está lleno; al tocarlo, hoja con qué hace y «Usar la técnica». Al usarla: cinta grande con el nombre, `FinisherSeal` con el hanzi y el color del camino, destello, sacudida y hápticos. La cinta de Flujo 3 ahora dice «Técnica del Camino lista»; el glosario de Flujo la menciona. `_CounterButton` pasó a `_SealButton` (sirve para los dos sellos).
- Bots planificadores: la Grulla la usa al empezar (roba); Tigre y Serpiente al final del turno, después de aprovechar el +1 del Flujo.
- Simulación Normal, 150 runs: promedio 11% → 9%, experto 41% → 42% (ruido). Falta medir % de peleas que llegan a Flujo 3 (meta 30–50%).
- Tests: grupo `Técnica del Camino` en `combat_engine_test.dart` (pide Flujo lleno, Tigre, Serpiente, Grulla).

### Fase B (5/n): presentación del golpe (2026-11-17)
- Squash & stretch: el héroe se estira al salir y se aplasta al contacto (`hero_sprite.dart`); el rival se encoge en el amague, se estira al lanzarse y se aplasta al chocar (`_attackPose` devuelve también `stretch`).
- Estela de tinta (`InkTrail` en `juice.dart`): trazo de pincel con dos hebras secas detrás del héroe (color del camino) y del rival (color del rango) mientras embisten.
- Cámara: `PunchZoom` envuelve la arena; se acerca al rival en el remate (último rival 5 %, élite/jefe 10 %, Técnica del Camino 8 %) y vuelve.
- Muerte: `InkDissolve` + `shaders/ink_dissolve.frag` (máscara de ruido con `ShaderMask`, se deshace de arriba hacia abajo); sin shader o con movimiento reducido, fundido con opacidad. El tinte blanco al morir bajó a 60 %.
- Flujo en la escena: `FlowWind` (pétalos 0/7/15/26 por nivel, ráfagas desde el 2, destellos dorados en el 3), con fundido entre niveles; el reloj se apaga en Flujo 0 y con movimiento reducido no corre.
- Sin arte nuevo. Pendiente: capas de música por Flujo (necesita stems reales, va con la fase G) — las 5 poses llegaron el 20/11 (ver abajo). No probado en el simulador; el shader compila con impellerc.
- Tests: `strike_presentation_test.dart` (zoom, estela, disolución sin shader, pétalos por nivel, reloj que se apaga, movimiento reducido).

### Fase C (1/n): bot prudente (2026-11-17)
- `PrudentBot` en `lib/domain/sim/bots.dart` (perfil `prudente` del simulador): pelea como el promedio, pero elige siempre lo que cura (puerta del té, fuente que cura, opción de evento con más Vida, té de Tío Bao, talismán de Vida) y esquiva élites salvo con más del 90% de Vida. En la ruta (`_route` de `tool/sim/lab.dart`) se cura 83 veces contra 55 del promedio en 30 subidas.
- **Normal, sin árbol, 200 subidas:** promedio 8%, prudente 12%, experto 39%. Llegan a la etapa 3: 16%, 23% y 53%.
- **Con la escuela creciendo** (`--section meta`, 30 escuelas × 30 subidas): prudente 21% → 35% → 46% → 59% → 65% → 71% por tramo de 5 subidas; promedio 20% → 68%; experto 55% → 91%.
- **Lectura:** curarse siempre ayuda (+4 a +10 puntos según el tramo), pero el simulador no lo muestra como estrategia dominante; lo que más pesa es el árbol de meridianos (de 21% a 71%). Los `run_logs` del simulador de iOS son de pruebas, no del teléfono: hace falta pasar los del teléfono para calibrar el prudente contra el usuario.
- Siguiente: sacar Vida de las puertas que compiten con poder y rehacer la fuente con tres opciones parejas, medido con el prudente.

### Fase C (2/n): fuente pareja y puertas sin té (2026-11-17)
- **Puertas:** el té sale de `combatRewards.weights` (peso 0 en las tres etapas); su peso pasa a temple (12/14/17) y talismán (6/8/9). Las puertas ofrecen poder contra poder; la Vida queda en la fuente, el té de Tío Bao, los eventos, el talismán de Vida y la cura entre etapas. `RewardKind.tea` sigue existiendo (pantalla y swap a jade intactos).
- **Fuente, tres opciones:** curar (igual, por dificultad: 20 en Normal), **templar 2 cartas distintas** (+3 cada una; `fountain.temper`), **purificar** = quitar 1 carta **y +4 de Vida máxima y Vida** (`fountain.removeMaxHp`). `fountainUpgrade(r, uids)` toma una lista; `fountainTemperOf` da el tope real; la pantalla elige las cartas de a una («carta 1 de 2»). Bots templan con `bestUpgrades`.
- **Normal, sin árbol, 200 subidas:** promedio 9% (antes 8), prudente 11% (antes 12), experto 41% (antes 39).
- **Escuela creciendo (30×30):** prudente 17/28/35/47/65/71% contra promedio 17/27/31/51/65/70%; experto 54 → 92%. Antes el prudente le sacaba hasta 9 puntos al promedio (subidas 11–15); ahora van parejos: «siempre Vida» dejó de ser ventaja.
- Siguiente: eventos con dos opciones buenas y distintas y un sumidero de jade (sobran ~170 de jade sin gastar en el simulador).

### Fase C (3/n): eventos con dos opciones buenas y la vitrina (2026-11-19)
- **Eventos sin cura gratis:** fuera de los hilos, ninguna opción cura sin pagar jade (test `ningún evento común cura gratis`). Las curas se cambiaron por poder distinto: forma (nido, sabio en el hielo, tambores), carta (peregrino, títeres), elegir qué mejorar (altar y ermitaño por 20 de jade, escama, cantero de la roca por 20), perder una carta inicial (monje de la campana, banderas, juncos) o un poco de Vida máxima (manantial +3, balcón +4). El té practica: elegís 1 de 3 cartas del camino. Rodear el puente y la otra tabla mejoran una carta.
- **Requisitos con costo:** las opciones que abre lo que llevás cobran 2–3 de Vida o 10–20 de jade (templar con el sabio, 20).
- **Sumidero de jade:** la vitrina del anticuario 珍 (monasterio y cumbre): 60 de jade → elegís 1 de 3 cartas raras o legendarias (`EventGain.rareCards`), 25 → elegís qué mejorar, o seguir. Dados fuertes: 40 de jade, 45% un talismán raro.
- **Normal, 200 subidas:** sin cambios (9/11/41%), porque **los bots nunca entran a un evento**: en `_route` (`tool/sim/lab.dart`) un evento puntúa 1 y una pelea 1 + premio. Con `SIM_AVOID=1` (prefieren eventos): antes 8/8/37%, ahora 8/8/36%; el jade sin gastar sigue en ~200, porque el bot valora el jade a 0,15 por punto y no compra la vitrina (60 × 0,15 = 9 > 8).
- Pendiente: que la ruta de los bots pise eventos como una persona y que el valor del jade baje cuando sobra; rehacer metas con eso. Siguiente: desgaste/enfurecimiento en las etapas 2 y 3, filo, votos y élites opcionales.


### Fase C (4/n): simulador que juega como una persona (2026-11-19)
- **Ruta (`_route` en `tool/sim/lab.dart`):** un evento puntúa 1,8 + 1,5 × Vida que falta (antes 1, nunca le ganaba a una pelea); el mercader puntúa 1,5 + (jade − precio de carta)/40, hasta 3,5 (antes 1,5 fijo: lo pisaban 0,7 veces por subida con ~190 de jade sin gastar).
- **Jade (`jadeWorth(r)` en `bots.dart`):** con más de 100 vale la mitad (0,075), para que los bots gasten en la vitrina y los dados. Pesa poco: el cambio grande es ir al mercader.
- `RunLog.healed` y `heals` (Vida curada fuera de pelea y veces). El test del prudente compara veces que se cura, porque las puertas de té ya no existen.
- **Normal, sin árbol, 200 subidas** (promedio/prudente/experto): antes **9/11/41%**; solo con eventos 21/19/52%; con eventos y mercader **46/47/79%**. Mercader 3,4 veces por subida, ~290 de jade gastado y ~85 sin gastar; talismanes 8,4 por subida (antes 2,9).
- **Lectura:** jugado como una persona (entra a eventos y gasta el jade), Normal es fácil, como dice el usuario. Las metas viejas (promedio ~24%, experto ~56%) eran de bots que nunca entraban a eventos ni gastaban jade. Siguiente: desgaste/enfurecimiento en las etapas 2 y 3, filo, votos y élites opcionales, medidos con este simulador, para volver a ~25% del promedio y ~60% del experto. Mirar si el mercader da demasiado (3 visitas con talismán, arma y vitrina).

### Fase C (5/n): furia de la montaña en las etapas 2 y 3 (2026-11-19)
- **Medición previa:** en las etapas 2 y 3 las peleas eran *más cortas* que en la 1 (comunes 2,1 turnos y jefe 3,6 en la etapa 3, contra 3,0 y 4,6 en la 1): el mazo crece más que los rivales y casi todas las muertes del promedio eran en la etapa 1. Un enfurecimiento por turno solo no pesaba (furia 1/2 con la Vida de antes: 43/43/77%).
- **Regla:** `fury` en `enemyMods` de la etapa (`PicoDef.fury`, suma con los Picos). Cada rival guarda `fury` y `furyStep`; después de cada acción `fury += furyStep` y se suma a sus golpes. No se calma al desequilibrarlo; si pierde la acción por Desequilibrio, ese turno no crece. Evento `EnemyFurious`, ficha «Furia de la montaña · +N» y término 狂 en el glosario.
- **Valores:** Monasterio `enemyHp` 14 → 40 y furia 3; Cumbre 22 → 62 y furia 4 (el daño no cambió: 9 y 16).
- **Normal, sin árbol** (promedio/prudente/experto): antes 46/47/79%; ahora **22/26/64%** (300 subidas). Sin furia y con la misma Vida daría 30/39/71%: la furia sola saca ~10 puntos, y más al prudente, que es lo que se buscaba (aguantar no alcanza). Fácil 47/58/83%, Difícil 12/17/44%.
- `FightLog.stage` (etapa de cada pelea) para medir por etapa. Siguiente: filo, votos y élites opcionales; revisar si el mercader da demasiado.

### Fase C (6/n): filo, votos y desvíos con el mejor botín (2026-11-19)
- **Filo 锋:** `TalismanEffect.edgeDamage` (daño de cada ataque) y `edgeBreath` (Aliento al empezar el turno), activos con **el 70% de la Vida o menos** (`CombatEngine.onEdge`). Talismanes nuevos: Filo Mellado 锋 (raro, +3), Brasa Escondida 烬 (raro, +1 Aliento), Borde del Abismo 渊 (de jefe, +4 y +1, −6 Vida máxima) y Voto del filo 险. El talismán se enciende cuando actúa. `talismanCount` (hito de todos los talismanes) 28 → 31.
- **Umbral medido:** con el 50% los bots casi nunca peleaban al filo (llegan al jefe con ~40 de ~55) y el talismán ocupaba el lugar de uno mejor: experto 54% contra 63% sin ellos (y forzando la elección, 49% aun con +5/+2). Con el 70% y valor 5 en el bot queda parejo: semillas 2 y 3, con filo 26/59% y 28/58%, sin filo 22/62% y 27/57% (promedio/experto, 300 subidas).
- **Votos más tentadores:** Silencio +2 Aliento (antes +1), Ayuno 35% (25), Penitencia +15 jade (10), Firmeza 40% (25), Fiereza +3 (2), Loto cura 10 (8), Filo nuevo. **Cumplir el voto** (vencer al jefe de la etapa con él) da +15 de loto (`meridians.lotus.vow`); la fogata lo dice. Los bots ya votan (`Bot.pickVow`: el que planifica, por `vowValue`; el prudente, solo votos que no cuesten Vida). En la simulación los votos pesan poco (sin votos: 23/18/52%).
- **Desvío con el mejor botín** (`RunEngine.atDetour`: élite en un piso con `elite` > 0, no el guardián): talismanes **raros** primero, **+30 de jade** (`jade.detour`) y la vitrina de **cartas raras o legendarias** en vez del premio común (el arma sigue primero si no hay). La puerta lo anuncia (`nodeHintDetour`).
- **Normal, sin árbol, 300 subidas (semilla 1):** promedio **24%**, prudente **22%**, experto **53%** (semillas 2–3: experto 58–59%). Fácil 57/57/84%, Difícil 17/22/44%. Meta ~25/60 cumplida en el promedio; el experto queda ~57%.
- La furia se presenta al superar la etapa (20/11, ver abajo); el mercader se revisó el 20/11.


## Poses (20/11)
- Integradas `player/hero_strike`, `player/hero_guard` y `enemies/{dragon,dragon_azure,monk_gold}_attack` (`art_status.py`: 174 ✅).
- Los jefes cambian a la pose de ataque durante la embestida (`attackPoseArt` en `enemy_sprite.dart`; ambas imágenes quedan montadas).
- El héroe en combate se ve de espaldas y las poses nuevas son de frente (con otra ropa: pantalón azul), así que van como **corte rápido** (`widgets/hero_cut_in.dart`): golpe en la Técnica del Camino, guardia al abrir el Contragolpe, sobre una franja del color del camino. No se vio todavía en el teléfono.

## Mercader revisado (20/11) — sin cambios de datos
- **La cifra de «8,4 talismanes por subida» no era del mercader.** El simulador solo contaba los talismanes de premio. Ahora separa premio, comprados y los que quedan al final. En Normal, sin árbol (promedio/prudente/experto): premio 7,0/6,2/9,9, comprados **0,6/0,5/1,1**, al final 8,7/7,7/12,2. Los talismanes salen de premios, élites, jefes y eventos.
- **Qué aporta cada cosa** (precio 9999 a ese ítem, 200–300 subidas; base 23/25/56%; ruido ±4 pp):
  - sin talismanes ni vitrina: 22/25/56;
  - sin quitar ni mejorar cartas: 23/26/57;
  - sin arma: 25/30/59;
  - sin templar: 20/30/56;
  - sin té: **16/15/46** (el té es lo que más pesa, como se quería: la Vida está en la fuente y el té).
  - Sin cartas el bot deja de ir al mercader (la ruta lo puntúa por el precio de la carta) y cae a 2/1/18%: ahí lo que se mide es que la sala sin pelea vale mucho, no lo que se compra.
- Lectura: el mercader no da de más. Los talismanes en venta casi no mueven la aguja (si se quiere que tienten, bajarles el precio). Sobran ~88 de jade por subida, que se convierten en loto.

## Furia presentada (20/11)
- Al superar el Bosque, la pantalla de etapa superada muestra bajo la presentación del Monasterio «狂 Furia de la montaña · +3 por acción» y explica la regla (aguantar no alcanza). Al pasar a la Cumbre avisa que sube: «+4 por acción, en vez de 3». Cuenta la furia de los Picos, si la hubiera. Test: `test/fury_warning_test.dart`.
- En combate sigue la ficha 狂 con su entrada en el glosario.
- 21/11: build +8 armada (falta subirla y probarla). Pendiente: fases D–H y música real.

## Íconos pintados, tanda 1 (20/11)
- 11 de 14 integrados en `assets/art/icons/` vía `GameIcon` (`lib/delivery/widgets/game_icon.dart`): alturas (↑→↓ en intenciones, cartas, guardia del héroe y leyenda del tutorial), furia (狂 y enfurecido), espinas, escamas, talismán (aviso en combate y opción de evento que pide talismán), élite y jefe (leyenda de la lección del mapa), mejora (maestro, fuente, mercader, evento) y té (mercader).
- `eliteIcon` y `talismanIcon` son íconos de Material de relleno que solo existen para llevar su pintura.
- Los íconos de `node_kit` (fuente, eventos) pasan por `GameIcon`; cuando la opción está apagada se atenúan con opacidad, porque la pintura no toma color.
- Las alturas pintadas tienen color fijo (azul/jade/oro): ya no se tiñen de rojo para ataque o de celeste para guardia. Mirarlo en el teléfono. La ilustración «ataque vs guardia» del tutorial sigue con flechas de sistema porque usa el color para marcar acierto.
- 21/11: mazo (botón del mazo en el mapa y carta ganada en evento), mercader (leyenda y lección del mapa) y candado (lecciones, dificultades, meridianos y forma bloqueada en combate) integrados: 14/14. El candado pintado es dorado y ya no se apaga a gris: mirar en el teléfono si «bloqueado» se sigue leyendo, sobre todo el de 9 px en combate.

## Rediseño de desafío (23/11)
- Registro real de la +8: ganó Normal en la primera subida sin esfuerzo (~40 min, Dragón dormido muerto en 2 turnos con 316 de daño en uno, 278 de jade y 166 de loto sobrantes). El simulador subestima a una persona.
- Decisión: juego de pago único; ganar debe exigir desarrollar varios árboles (meridianos ampliados, maestría por camino, escuela con jade). Plan completo en `docs/rediseno-desafio.md` (fases 1–4). Nueva meta: bot experto sin árbol ≤10% en Normal.
- **Fase 1 hecha (23/11):** fases de jefe como barreras, filo solo al primer ataque, cura entre etapas 25%, Normal 122/128 con etapas +55/+30 y +85/+48 (ver `balance.md` §4a). Experto sin árbol: 2% (antes 49%); primera victoria del experto hacia la subida ~12. Desequilibrado sigue ×2 (lo enseñan las lecciones). Siguiente: build +9 para probar, después fase 2.
- **Fase 2, escuela hecha (23/11):** el jade que sobra ya no se vuelve loto (`meridians.lotus.jadePer: 0`): va al tesoro de la escuela (`schoolJade`) y restaura 5 edificios × 3 niveles (`game_balance.json` → `school`; costos 90/200/350 por edificio, 3200 en total). Pantalla `/monastery` (`monastery_screen.dart`), acceso desde la escuela (línea de jade) y línea nueva en el resultado. Efectos nuevos de `MetaBonus`: `weaponLevel` (forja), `teaHeal` (casa de té, también el té de premio) y `stageHealPct` (enfermería). Textos de cada edificio y nivel en `content/es.json` → `school`. Menú de pruebas: «+100 jade de la escuela». Simulador (`--section meta`, experto, 20×30): primera victoria mediana subida 9 (p75 14), ~43% al final, escuela completa hacia la subida ~35. Falta: meridianos ampliados y maestría por camino; los capítulos de historia por edificio van en la fase 3.
- **Fase 2, meridianos ampliados (24/11):** 36 puntos en 3 ramas de 10 filas; las filas 5 y 10 de cada rama son una elección (`choice` en el nodo; `requires` acepta lista «cualquiera de»). Completo = 30 puntos, ~6950 de loto. Efectos nuevos de combate en `MetaBonus` (`handSize`, `turnBreath`, `retain`, `firstStrike`, `chain`, `enemyHp`, `enemyStructure`) sumados en `CombatEngine.start`. Loto por subida ~×2. Partidas con el árbol viejo recuperan el loto gastado (clave `meridianTree`). «+1 carta por turno» daba 28% solo: se sacó. Simulador (experto, 20×30): primera victoria mediana subida 10, árbol completo hacia la 29, ~80% al final con casi todo. Detalle en `balance.md` §4c. Sin probar en el teléfono. Falta: maestría por camino.
- **Fase 2, maestría por camino (24/11):** cada camino sube 5 niveles con las peleas ganadas (1 por pelea, élite +2, jefe +4, cumbre +10; umbrales 25/60/110/170/240). Abre 4 raras, el cuarto despertar, el nivel 3 del arma y la legendaria de ese camino; lo no abierto va a `locked` junto con el cultivo (`MasteryDef.lockedFor`, `lockedProvider`). Canto de la grulla (`he_ming`) pasó del cultivo a la maestría. Guardado en el slot (`mastery`, `tiger:70`), experiencia de la subida en `RunState.masteryXp` y `Ascent.mastery`. Se ve en la escuela (línea 虎 蛇 鹤 → hoja), en el santuario (nivel por camino) y en el resultado. Menú de pruebas: «+50 maestría en cada camino» (y el loto subió a +200). Simulador (experto, 20×40): maestría completa en los tres hacia la subida 29, a la par del árbol; victoria final ~80–87% (alta: recortar el árbol si se confirma con personas). Detalle en `docs/balance.md` §4d. **Con esto queda la fase 2 completa.**
- **Presentaciones y progreso (26/11):** la primera vez que se abre cada sistema aparece una hoja con quien lo cuida (`SystemIntro` en `widgets/system_intro.dart`): meridianos (maestro Song), escuela (maestro Tie), maestría (Shuang) y progreso (maestro Song). Se guarda por partida en las presentaciones vistas (`intro_*` en `cinematics`, `seenProvider`). Mientras no se vio, el acceso lleva «Nuevo»; en cada pantalla, el botón «?» la repite. Pantalla nueva `/progress` («Camino recorrido», botón 📈 arriba en la escuela tras la primera subida): anillo con el % total (promedio de 7 partes) y tarjetas de cultivo, meridianos, escuela, maestría, cumbres por camino (finales), Picos e historia; las que tienen pantalla llevan a ella. Tests en `test/system_intro_test.dart` (iPhone SE: el botón se ve sin desplazar). Sin probar en el teléfono.
- **Fase 3, parte 1 (26/11): hilos de la escuela y el maestro que comenta.** Hermano Ming (enfermería) y Maestro Tie (forja) cuentan 5 capítulos cada uno en su edificio (`domain/run/school_story.dart`): el capítulo k pide edificio en nivel `[0,1,2,3,3][k-1]`, una subida nueva desde el anterior (se guarda el número del último discípulo bajado al leerlo, clave `schoolStory`) y el 5.º pide `summit`. Quedan como pergaminos `ming_*`/`tie_*` en el registro (con retrato). En /monastery el edificio lleva «Historia» y la hoja tiene «Escuchar a…»; la línea de la escuela late si hay capítulo. Los capítulos 5 siembran el final verdadero: el caldo de Ming y la hoja de escama de Tie «para el que suba con la escuela entera a darle descanso al dragón». El maestro Song comenta la última subida en un globo arriba del discípulo (`MasterRecap`, `masterRecap.*` en el contenido; tocarlo lo cierra). Tests en `test/school_story_test.dart`. Falta de la fase 3: final verdadero con jefe extra y que las revelaciones cambien la montaña.
- **Fase 3, parte 2 (26/11): final verdadero.** `domain/run/true_summit.dart`: con los 3 finales de camino, el Pico 5 ganado (`picoUnlocked > 5`) y la escuela entera (`SchoolDef.isComplete`), y sin haber visto `true_ending`, la subida empieza con `trueSummit` (`trueSummitProvider`, `startClimb`). Al vencer al Dragón Dormido, en vez de victoria: Vida al máximo (el caldo de Ming), `dreamFight` y pantalla `/dream` («El sueño se levanta»; nombra el caldo y la hoja de Tie si se leyeron `ming_5`/`tie_5`) y combate contra `first_disciple` (jefe, 240 Vida, fases Tigre, Serpiente al 66 % y Grulla al 33 % con Aliento del Dragón). Ganarle da victoria y el pergamino `true_ending`; después ya no vuelve («el dragón duerme sin soñar»). Cerrar la app a mitad retoma en `/dream` (`retreat` no lo saca). Va en la crónica al final de la etapa 3. «Camino recorrido» tiene la tarjeta 真 Final verdadero con las tres condiciones (no suma al %). Arte: `first_disciple.webp` propio (integrado 26/11, en el combate y en `/dream`). Voz generada con `tool/make_audio.py enemy_first_disciple`. Tests en `test/domain/true_summit_test.dart`. Sin balancear con el simulador (el bot no llega a esas condiciones); sin probar en el teléfono. Falta de la fase 3: que las revelaciones cambien la montaña (enemigo, evento o diálogo del jefe según lo leído).

## Fase 3, parte 3: revelaciones que cambian la montaña (26/11)
- `lib/domain/run/revelations.dart`: dream_4 revela al Dragón, page_10 al Abad de la Campana, dream_7 a la Dama del Viento, dream_10 al Dragón Dormido.
- Rival revelado: líneas `enemies.<id>.revealed` (intro/reply/defeat/triumph), vuelve a presentarse entero una vez (gate `foe_<id>_rev`) con «Conocés su historia: arranca dudando» y arranca con 50 % de Estructura (`revealedStructurePct`).
- Eventos: `needs: {lore: [...]}` (`EventNeedKind.lore`, usa `RunState.known`). «El ermitaño en la nieve» + «Respirarle dos cortos, uno largo» (dream_2, talismán raro gratis); «Las vigas con nombres» + «Completar la última letra» (dream_9, +8 Vida máx.).
- La subida lleva `known = knownRevelations(lore)` (climb y run_controller).
- 407 tests. Sin ver en el teléfono. Con esto la fase 3 queda completa.

## Peleas comunes con variedad (26/11) — salto de calidad §1.4 y §1.5
- **Condiciones de sala** (`lib/domain/model/room.dart`, `RoomRule`): niebla 雾 (no se ve la intención en los turnos impares; solo en caminos con luz `niebla`), viento 风 (las patadas cuestan 1 menos; las cartas de ataque no tienen altura, por eso no «cartas altas»), puente 桥 (de a uno: `together` queda en false; solo en grupos) y campana 钟 (cada 3 turnos golpea a todos: 4/6/8 por etapa, tu Guardia cubre, a los rivales no los baja de 1). Falta la lluvia.
- **Retos** (`Challenge`): sin un rasguño, remate en quiebre, dos respiros (≤2 turnos), pies inquietos (sin repetir postura). Premio +10/14/18 de jade (`RunState.challengeJade`, se ve en el botín) y contador `Feat.challenges`. Se siguen en vivo en `CombatState.trial` (`ChallengeFailed`/`ChallengeMet`).
- **Asignación:** `RunEngine._assignTrials`, con un generador propio derivado del de la subida (no lo avanza: el resto de la montaña queda igual). Solo salas comunes desde la fila 2 (`run.rooms` en `game_balance.json`: condición 35/45/55%, reto 50/60/70% por etapa). Se guardan en `MapNodeDef` (`rule`, `challenge`).
- **Rivales que reaccionan** (`EnemyDef.reactions`, `EnemyCombat.reaction`): la reacción reemplaza su próxima acción y el ciclo sigue donde estaba. Repetir postura: murciélago, pixiu, murciélago de escarcha (picada BAJA). Al desequilibrarlo (reacciona al recuperarse): salamandra, hombre de bronce, buey de madera. Si cae su compañero: bandido, títere de sombras, simio de nieve.
- **Roles** (`EnemyDef.role`), solo con otro en escena y al terminar el turno enemigo: protectores gólem/guardián del templo/gólem de hielo (+5/7/9 de Guardia al compañero), sanadores lingzhi/monje del incienso/tañedor de guqin (+6/8/10 al más herido). Desequilibrado no hace nada.
- **Interfaz:** marcas en la puerta (carácter de la condición y ★ del reto) y renglones en el panel de la puerta; ficha en el combate (cuenta de la campana, reto ★/✓/✗; tocarla explica); el cartel de inicio nombra los dos; globo «Oculto en la niebla»; etiqueta «¡Reacciona!»; números de Guardia y cura del compañero; campana con temblor. Sonidos nuevos `bell_toll` y `challenge_met` (`tool/make_audio.py`).
- **Simulador:** sección «Salas y retos». Normal, 200 subidas, retos cumplidos promedio/experto **51/58%** (meta 40–60); victorias iguales con y sin la variedad (experto 4%). Fácil 55/69%. Con «en 3 turnos» se cumplía el 84%: pasó a 2.
- Tests: `test/domain/room_trial_test.dart` (18) y `test/room_trial_screen_test.dart` (puerta y combate en iPhone 17 Pro Max y SE). 426 tests. Sin ver en el teléfono.
- Falta de la fase D: lluvia y más condiciones, élites con «pregunta», 3 actos por etapa, dominio y regla por etapa.

## Mapa con memoria (26/11) — salto de calidad §4 (fase E, sin arte)
- **Hora del día:** `RunEngine.timeOfDay` corrige la luz de cada puerta por altura (sin ocaso al pie, sin alba arriba; la niebla, siempre). El título del mapa dice «Sala N de 13 · Mañana/Mediodía/Atardecer» y desde el 70% se tiñe de dorado (`LightWash('ocaso')` al 75%). Como la niebla de sala depende de la luz, cambia apenas cuánto sale.
- **Tablilla:** `lib/domain/run/memorial.dart` (`Memorial`: n, etapa, fila, rival), sacada del último del registro si cayó (`memorialFrom`, la fila sale de `floor` menos las salas de las etapas anteriores). Va en `RunState.memorial` (guardado). En el mapa, `MemorialTablet` debajo de la fila de puertas.
- **Revancha:** `NodeMark.revenge` en `MapNodeDef.mark`. En la fila de la tablilla, la puerta con ese rival o una pelea del mismo rango que pasa a tenerlo. +12/16/20 jade (`run.rooms.revengeJade`), chip 仇 en el botín.
- **Atajos de Shuang:** `NodeMark.shuang` (霜, celeste). 12% por fila y por capítulo leído, tope 2 por etapa, solo peleas comunes; los rivales arrancan con 25% menos de Vida (`weakenPct`). Cuentan también los capítulos leídos en la misma subida.
- Ambas marcas con generador propio (no mueven la semilla). Simulador sin cambios: experto 4%, retos 51/58%.
- Tests: `test/domain/map_memory_test.dart` (6) y `test/map_memory_screen_test.dart` (tablilla y marcas en Pro Max y SE). 433 tests. Sin ver en el teléfono.
- Falta de §4: sendero ilustrado con varias filas a la vista (necesita arte), el puesto de Bao en el mapa, salas visibles de lejos y lluvia.

## Picos con reglas (26/11) — rediseño fase 4.1
- Los Picos suman reglas, no solo números (`PicoDef`: `fog`, `bells`, `eliteSecond`, `thinAir`, `bossPhase`; se acumulan como el resto):
  - **2 · Niebla de altura:** en toda pelea la intención del primer turno no se ve (`Trial.fogOpening`).
  - **4 · Campanas:** élites y jefes pelean con la campana de las salas, salvo que la sala traiga otra condición. La campana ya no le hace saltear una fase al jefe.
  - **6 · Élites con dos preguntas** (reemplaza «1 de Espinas»): cada élite suma su `second` de `enemies.json` (espinas 1, curarse 3 o furia 2; sin dato, 1 espina). Estado nuevo `EnemyCombat.regen`.
  - **8 · Aire fino:** 1 de Aliento menos por turno hasta que respirás en esa pelea (`Trial.thinAir`, ficha 薄 en el combate).
  - **10 · El jefe se levanta una vez más:** `CombatEngine.phasesOf` agrega una fase a la mitad del último umbral con su primer ciclo (`EnemyCombat.extraPhase`).
- **Marcas por camino:** `ProgressStorage.picoMarks` guarda el Pico más alto ganado con cada camino (`picoMarks`, clave de partida). Se ven en «Camino recorrido» (虎 N · 蛇 N · 鹤 N en la tarjeta de Picos) y en el resultado («Marca en el Pico N: Tigre»).
- Simulador (`--section picos`, 150 subidas): los bots sin árbol ya están en 0–3% en todos los Picos, antes y después; no sirve para medirlos. Hay que probarlo con árbol, en el teléfono.
- Tests: `test/domain/pico_rules_test.dart` (6). 439 tests. Sin ver en el teléfono.

## Desafío diario (26/11) — rediseño fase 4.2
- La misma montaña para todos cada día: semilla de la fecha (`dailySeed(aaaammdd)`), Normal, Pico 0 y **sin nada de la partida** (ni meridianos, escuela, hilos, cultivo, Discípulo Perdido, tablilla ni herencia). `RunEngine.newDaily(day)`, dominio en `lib/domain/run/daily.dart`.
- **Camino del día:** los tres se turnan (`dailyStyle`); se sube con él desde el principio y el santuario solo lo confirma.
- **Un intento por día:** se anota al empezar (como empezado) y se corrige al terminar; abandonarlo no da otro.
- **No deja nada en la escuela:** no pasa por `recordAscent` ni abre Picos; la pantalla final va sin número de discípulo ni ofrenda y vuelve a la escuela. Solo suma a la crónica (vistos y caídas).
- **Estadísticas** de todo el juego, no de la partida (`DailyStorage`, clave `long_breath.daily`, 400 días): por camino jugados, cumbres y piso más alto, y la racha de días seguidos. Se ven en la escuela (línea «Desafío de hoy», aparece desde la primera subida) y en «Camino recorrido» (tarjeta 日, cumbres/jugados por camino; no cuenta para el total).
- Pendiente: compartir el resultado (semilla y piso) y una tabla entre jugadores (necesita servidor o Game Center). El piso más alto por camino se guarda pero todavía no se muestra.
- Tests: `test/domain/daily_test.dart` (5). 444 tests. Sin ver en el teléfono.

## Inglés (27/11) — producto
- `assets/l10n/content/en.json` (contenido) y `lib/l10n/app_en.arb` (interfaz, 1017 claves) completos. `Locale('en')` en `app.dart`; `CFBundleLocalizations` es/en en `Info.plist`. El idioma sale del dispositivo; cualquier otro cae en español.
- Terminología fija (guía usada): Aliento→Breath, Respirar→Breathe, Vida→Life, Estructura→Structure (abreviatura **S**, no E), Guardia→Guard, desviar→deflect, Desequilibrado→Staggered, postura→stance, Paso en T→T-Step, Flujo→Flow, Picos→Peaks, Crónica→Chronicle, discípulo→disciple, subida→climb, partida→save slot, run→run. Etapas: Mountain of a Thousand Clouds / Hanging Monastery / Summit of the Sleeping Dragon.
- Glosario tocable con tabla por idioma (`_patternsByLang` en `glossary.dart`); al sumar un idioma hay que agregar su tabla.
- `test/english_test.dart`: el inglés tiene las mismas claves y marcadores que el español (falla si se agrega texto solo en español). `test/flutter_test_config.dart` fija español en los tests (el entorno de prueba es inglés).
- Al agregar textos nuevos: ARB y `es.json` **y** sus pares en inglés.
- Pendiente: verlo en el teléfono en inglés (largos de etiquetas, cortes); nombre y descripción de la tienda en inglés.

## Tramos con costo y pistas (27/11) — pedido del usuario
- Las puertas ya no dicen su tipo: muestran una pista del mundo (huellas, voces, humo, campanilla, estandarte, puerta sellada) y el tramo con su costo: sendero llano (gratis), puente de peaje (jade → pelea con talismán), cuesta empinada (−1 Aliento el primer turno → élite con talismán y llave), senda oculta (llave → cofre sellado). Reglas en `docs/reglas-implementadas.md` → «Tramos con costo y pistas».
- **Garantía pedida por el usuario:** pagar nunca lleva a algo peor que el sendero gratis. Fijada en `test/domain/tolls_test.dart`.
- Decisiones: el premio de las puertas gratis ya no se ve (si no, delataba qué era pelea); el maestro y los pisos de una puerta se ven tal cual. Más adelante, el usuario puede pedir que no se sepa nada hasta llegar (sin pistas).
- Simulación Normal sin árbol, 300 subidas: experto 5% (antes 6%), promedio 0% (igual); llegan a la etapa 2 el 56/20% (antes 50/18%); talismanes +0,6 por subida. Sin cambio de balance que preocupe.
- 455 tests. Falta verlo en el teléfono (largo de la etiqueta del tramo bajo la puerta, puerta apagada sin jade).

## Regla propia por etapa (01/12)
- Bosque: bambú (vos 2 de Guardia, cada rival 12, al empezar). Monasterio: campana en toda pelea sin otra condición. Cumbre: aire fino 1. Motor: `CombatEngine.start(stageRule: true)` (solo la subida y el simulador; lecciones y tests viejos sin regla). Datos: `rule` en cada etapa de `run.stages`. Detalle en `docs/reglas-implementadas.md`.
- Vista: sello en la barra del mapa (`StageRuleSeal`), ficha 竹 en combate, `StageRuleNote` en la etapa superada para la siguiente.
- Simulación Normal, sin árbol, 300 runs (base → con reglas): experto llega a la etapa 2 56% → 61%, a la 3 12% → 12%, gana 5% → 5%; promedio etapa 2 20% → 22%. Con 3 de Guardia para el jugador el bosque quedaba fácil (67%); la cobertura del rival casi no pesa (8 o 12 da igual), la palanca es la del jugador.
- Test: `test/domain/stage_rule_test.dart`. Falta verlo en el teléfono (sello del mapa y ficha 竹).

## Dominio de la etapa (01/12)
- Barra por etapa (`RunState.dominion`): pelea ganada +1, élite +2, huir o jefe 0. Umbrales `[4, 8]` en `run.dominion`; en cada uno, al salir del botín, fase `RunPhase.blessing` (opciones en `talismanOptions`, generador propio) → `chooseBlessing`. Las bendiciones son talismanes `rarity: blessing` con `stage`; `TalismanDef.fleeting` (voto o bendición) las saca de premios e hitos; `advanceStage` las quita y pone el dominio en 0.
- Vista: pantalla `/blessing` (`BlessingScreen`, reusa `TalismanChoice`), anillo rosa en el sello de la regla del mapa y `DominionNote` al tocarlo; chip «Bendición · esta etapa».
- Simulación Normal, sin árbol, 300 runs (sin dominio → umbrales 4/8): experto etapa 2 61% → 68%, etapa 3 12% → 16%, gana 5% → 5%; promedio etapa 2 22% → 31%, etapa 3 3%, gana 1%. Con umbrales 3/6 subía más (experto 71/19/8, promedio 35/4/2). Si se quiere neutral: subir umbrales o vida de rivales de la etapa 1.
- Arreglados de paso dos tests con semilla al azar que fallaban a veces: `path_flow_test` (rival en 1 de Vida con Guardia del bambú) y `app_smoke_test` (entraba a una puerta paga sin jade).
- Test: `test/domain/dominion_test.dart`. Falta: verlo en el teléfono, sumar dominio por retos/exploración y conservar una bendición al cambiar de etapa (propuesta §3.2).


## Élites con pregunta y jefes con momento firma (01/12) — salto §1.4
- **Pregunta del élite:** el golpe fuerte de cada élite (`ask` en la intención, `enemies.json`) pide algo para ese turno: forma (monje), daño 15/18/20 (leones), no golpearlo (abanico, reflejo), 3 tipos de ataque (abad de hierro), respirar (campanero, dama del viento), 12 de Guardia (león de porcelana), golpearlo 3 veces (zorro), cambiar de postura (qilin), forma (sueño del dragón). Respondida: el golpe no sale y +1 Flujo. Si no: pega `enemyBreak.askPunish` (4) más. Se sigue con `TurnTally` (en `CombatState.tally`, se reinicia cada turno).
- **Momento firma:** cada fase de jefe tiene `moment` con efecto (`strike` golpe inmediato, `shatter` corta formas, `frost` robás menos, `roar` sin Guardia y −Aliento) y cartel propio (`enemies.<id>.moments.<fase>` en el contenido). Con momento, el jefe no gana la Guardia de fase. Dragón: golpe 4 / corta formas; Abad de la campana: corta formas / escarcha 1; Dragón dormido: escarcha 1 / rugido 1; Primer discípulo: corta formas / rugido 1.
- Vista: píldora dorada sobre el globo de intención con el progreso («3 tipos · 2/3»), verde «Respondida: no pega»; aviso al responder o fallar; el cartel de fase usa el nombre, la frase y el efecto del momento.
- Simulación Normal, sin árbol, 300 runs (antes → ahora): promedio etapa 2 31% → 29%, etapa 3 3% → 1%, gana 1% → 1%; experto 68/16/5 → 60–65/16–17/4–5 (ruido ±5). Los bots no buscan responder (responden de casualidad), así que para una persona los élites quedan algo más fáciles. Probado y descartado: rugido + golpe 6 en el dragón (promedio etapa 2 al 20%); la escarcha en el dragón pesa mucho para los bots.
- Test: `test/domain/elite_boss_test.dart`.
- **Revisado en pantalla (02/12, capturas de widget a tamaño de iPhone 17 Pro Max):** con dos rivales (abad de hierro + discípulo) la píldora entra sobre el globo del élite en 2 líneas sin tapar al compañero; respondida (abanico) en verde; zorro con «Golpealo 3 veces · 0/3». Cartel del dragón al cruzar el 50%: «¡Segunda fase! El dragón despierta», frase y «Te golpea por 4»; la Vida baja 60 → 56 y el cartel se va solo. Sellos de etapa en combate: Bambú, Campana en 2, Aire fino. Falta jugarlo con la mano en el teléfono.

## Tanda chica: lluvia, emboscadas del bambú y dominio completo (02/12)
- **Lluvia (雨)**, condición de sala nueva (`RoomRule.rain`): la Guardia de las cartas rinde 75% (`run.rooms.rainGuard`) y al empezar tu turno queda la mitad (`rainKeep`). La vista previa de la carta ya muestra lo que rinde. Sale en cualquier etapa.
- **Emboscada del bambú (伏)** (`RoomRule.ambush`): solo en etapas con regla bambú, peso 2 entre las condiciones (`ambushWeight`). Los rivales arrancan sin la cobertura del bambú y su intención del primer turno no se ve. Puerta, panel y ficha salen solos del contenido (`rooms.rain` / `rooms.ambush` en es/en).
- **Dominio:** reto cumplido +1 (`run.dominion.challenge`), evento resuelto sin pelea +1 (`explore`; el evento puede llevar a `/blessing`). `blessingsTaken` cuenta solo las de la etapa actual.
- **Una bendición viaja:** en la fogata del cambio de etapa se elige cuál conservar (`CampPanel`, por defecto la última; `advanceStage(keep:)`); las demás se quedan. El simulador conserva la última.
- Simulación Normal, sin árbol, 300 runs (antes → ahora): promedio 29/1/1 → 27/4/0; experto 60–65/16–17/4–5 → 67/21/8 (sin conservar: 67/21/6). Con umbrales 5/10: 64/21/8, casi igual; quedan 4/8. Sigue bajo la meta del experto (≤10%).
- Tests: `room_trial_test` (lluvia, emboscada, emboscada solo en el bosque) y `dominion_test` (reto, explorar, conservar). 474 tests. Falta verlo en el teléfono (fogata con bendiciones, puertas 雨 y 伏).

## Tres tramos por etapa (02/12) — salto §3.1
- Cada etapa pasa de 13 a **18 salas** en tres tramos (`run.stages[].acts`: falda desde 0, ladera desde 6, umbral desde 12). Falda: 0–3, **guardián** (4), **fuente-campamento** (5). Ladera: 6–9 (desvío de élite en 8), guardián (10), fuente (11). Umbral: 12–15 (desvío en 13), fuente (16), **jefe** (17). Santuario sigue en la sala 3 de la etapa 1.
- Cada tramo tiene sus escenarios (`acts[].scenes`, sin arte nuevo), sus rivales (los pools crecen por tramo) y su hora: falda de mañana, ladera al mediodía, umbral al atardecer (`timeOfDay(act:)`).
- **Dureza por tramo** (`acts[].enemyMods`, se suma a la de la etapa; `CombatEngine.start(act:)`, `RunEngine.actOf`): etapa 1 ladera +8% Vida/+6% daño, umbral +16/+12; etapas 2 y 3 ladera +25/+20, umbral +45/+36.
- Mapa: título «Bambusal · Sala 2 de 6» y, en la primera sala de la ladera y del umbral, cartel con sello, nombre y una línea (contenido `acts.<etapa>.<tramo>` en es/en). Lección de la montaña actualizada (18 salas, tres tramos).
- Regla de descanso: si arriba espera una fuente fija, se fuerza pelea una sala antes (no más de 2 seguidas sin pelear).
- Simulación Normal, sin árbol, 300 runs (antes → ahora): promedio 27/4/0 → 34/5/1; experto 67/21/8 → 68/24/9. Sin la dureza por tramo el juego quedaba fácil (experto 82/49/31): las fuentes extra y los premios pesan. Minutos de una victoria del experto: ~70 → ~93.
- Pendiente: verlo en el teléfono (cartel de tramo, guardián temprano de la falda en la etapa 1). Los umbrales del dominio (4/8) quedaron igual; con etapas más largas se llega antes, evaluar un tercero.

## Historia dentro de cada etapa (02/12) — salto §3.4
- Un acompañante por etapa: **Ming** (bosque), **Tie** (monasterio), **Shuang** (cumbre). Habla en cuatro momentos: apertura (primeras puertas, después de la presentación de la etapa), entrada a la ladera, entrada al umbral y cierre (al vencer al jefe en `StageClearScreen`; en la cumbre, en `ResultScreen` al ganar).
- Hilo: Ming te lleva hasta Tie, Tie te manda con Shuang, y Shuang busca hasta dónde llegó su maestra (la Dama del Viento no la dejó pasar); al final agradece.
- Escena `StoryScene` (`lib/delivery/widgets/story_scene.dart`): velo de papel, retrato con sello, quién habla · lugar y el texto; se toca para seguir (ignora toques los primeros 450 ms). Una vez por subida (`RunState.story`, `<etapa>:<momento>`); la primera vez en la partida el texto entero y después una versión corta (`CinematicGate`, `story_<etapa>_<momento>`).
- Texto en contenido `stageStory.<etapa>.{who, open|ladera|umbral|close.{text, again}}` (es/en). Sin arte nuevo.
- Pendiente: verlo en el teléfono (que el retrato y el texto entren en pantallas chicas).

## Cosas cortas sin arte (02/12)
- **Tercer umbral del dominio:** `dominion.thresholds` 4/8 → **4/8/11** (tercera bendición de las 5 del lugar). Medido con el bot del test (gana todo, 60 semillas): el dominio al cerrar la etapa queda entre 11 y 16, así que la tercera llega cerca del umbral/jefe. Con 12 algunas subidas no llegaban.
- **Ver de lejos (§4):** `RunEngine.beyond(r, id)` calcula las puertas de la fila de arriba de cada puerta igual que `enter` (mismo estado, mismo generador): lo que se muestra es exactamente lo que sale (`test/domain/far_sight_test.dart` lo compara en 20 subidas). Sobre cada puerta, sellos chicos de lo que asoma: 旗 estandarte (élite), 锁 puerta sellada (cofre con llave) y 铃 el puesto de Bao si ya se lo conoce; en la tarjeta de la puerta elegida, «Más allá: …». Solo una fila más (la segunda depende de cómo salga la sala).
- **Puesto de Tío Bao:** quien ya conoce a Bao (`bao_1`) oye siempre su campanilla (铃, «Puesto de Tío Bao») en vez de humo; se reconoce de lejos. Bao se acuerda de la última carta que le compraste (`ProgressStorage.baoLast`, por partida) y lo dice bajo su nombre.
- **Récord por camino:** `ProgressStorage.bestFloors` (clave `bestFloors`, por partida; una partida vieja lo arma con su registro). Se ve en el santuario («Maestría 2/10 · récord: piso 14») y como número en las fichas de camino de Cumbres en Progreso.
- 482 tests. Pendiente: verlo en el teléfono (que los sellos de lejos no choquen con la puerta del medio ni con la barra de arriba).

## Animaciones y música (22/12)
**Música** (antes: motivos al azar; en las peleas un `zip` cortaba la melodía y callaba casi la mitad del tiempo; sin variación, 1,7–2,4 LU).
- Melodías a mano en `tool/music_score.py`, con un tema común («aliento») que vuelve en menú, mapa, pelea y jefe. Instrumentos nuevos en `tool/music_synth.py`: cuerda Karplus-Strong con púa y caja, dizi/xiao/erhu con frases ligadas y vibrato, sheng, tambores por modos. Mezcla circular (loop sin costura), todas a unos −17 LUFS.
- 10 pistas (antes 5): mapa y pelea propios de cada etapa. Élite, jefe y las tres peleas tienen capa `_flow`: sigue al Flujo (`GameAudio.intensity`) y en las fases altas del jefe no baja de 0,6. Las dos capas arrancan en un grupo de voces y la muda sigue corriendo (`setInaudibleBehavior`), si no se desfasa.
- Motor: la música se aparta un instante en golpes fuertes, pausa al ir al fondo, los efectos repetidos varían de tono, y un pedido viejo no pisa al nuevo.
- Peso: música 4,8 → 13 MB.
- **28/12: élite y jefe propios por etapa** (`Music.eliteOf` / `bossOf`), así que cada etapa tiene sus 4 pistas: mapa, pelea, élite y jefe. La 1 conserva `music_elite` y `music_boss`; nuevas `_2` (Monasterio: marcha solemne, campana grave) y `_3` (Cumbre: saltos abiertos; el jefe final cierra con el «aliento» triunfal). Todas con capa de Flujo y a −17 LUFS. Música 13 → 20 MB. Menú y entrenamiento siguen siendo comunes. Falta oírlas.

**Animaciones**
- Héroe: agache en el lugar, arma arriba y contacto **a los 240 ms, junto con el daño** (antes el cuerpo pegaba ~125 ms antes). Sigue siendo un solo empuje, sin ir hacia atrás (pedido viejo del usuario). Al desviar gira y barre con el arma.
- Rival: una embestida por golpe en las ráfagas, se inclina de a poco al desequilibrarse, estrellas que giran, y la pose de ataque de los jefes entra fundida. El contragolpe muestra su número.
- Cámara lenta: una sacudida ya no corta la de una forma larga o un remate. El sello y su sonido comparten reloj; los números no desaparecen de golpe.
- Entrada: el rival cae cuando la ruta ya descubrió la arena; la presentación se funde con ella. Salida: queda la última vista (antes, un indicador de carga).
- Mano: descarte escalonado, giro suave al elegir. Vida y Estructura del rival bajan contando.
- Movimiento reducido: héroe y rival ya no embisten. Rendimiento: `RepaintBoundary` en los dos, y la arena se duerme detrás del cierre.
- Tests: `strike_timing_test` y largo de las capas en `audio_assets_test`. Visto en el simulador: entrada, golpe y turno del rival. **Pendiente en el teléfono:** oír la música (Claude no puede escucharla), ráfaga, desvío, remate de jefe y salida del combate.

## Ambiente, volúmenes y sonidos propios (29/12)
- **Ambiente por etapa** (`Ambience.of`, `tool/ambience.py`): bosque (hojas, arroyo, pájaros), monasterio (viento, campanillas del alero, campana lejos) y cumbre (ráfagas, hielo, halcón). Loops de 48 s, 0,46 MB cada uno, −26 LUFS. En el mapa a 0,5 y en la pelea a 0,22; en menú, escuela y lecciones no hay.
- **Volúmenes** de música, ambiente y efectos por separado (`GameAudio.setVolume`, claves `long_breath.volume.*`; reemplazan a `sfxOn`/`musicOn`, que solo se leen para respetar a quien los tenía apagados). Curva al cuadrado. En 0 la pista se detiene. **Opciones ahora también se abre en el mapa (⋮) y en la pausa del combate**.
- **22 sonidos nuevos** para momentos que usaban uno prestado o no sonaban: parry, reacción, contragolpe, cadena, círculo, remate de cada camino, Flujo al máximo, helada, robo de Aliento, espinas, furia, cura del rival, escamas, quiebre propio, prueba fallida, guardia esquivada, jade robado/gastado, huida y cofre. El momento firma del jefe suena según lo que hace. Lo que deja un golpe suena 130–260 ms después, no encima.
- **Error corregido:** al vaciarse el Flujo, el medidor pedía una sombra de radio negativo y en debug la arena se rompía unos cuadros (`test/flow_gauge_test.dart`).
- Visto en el simulador (grabado): ráfaga, parry, técnica, cambio de fase, remate del jefe final, salida y cofre. **Pendiente:** oírlo en el teléfono. La IPA **0.1.0+15** (30/12, `build/ios/ipa/long_breath.ipa`, reemplaza a la +14) trae todo esto. Se compila con `tool/build_ipa.sh` (limpia, compila y verifica arm64/plataforma 2).

## Auditoría de pantallas (31/12)
- `test/layout_audit_test.dart` recorre unas 200 pantallas por combinación (cada nodo de las 3 etapas, premios, los 44 eventos) en iPhone SE y 17, español e inglés, con la letra del sistema al máximo. Falla si algo se desborda, se corta, usa otra fuente o si un cartel de la izquierda tapa el globo del rival. Tarda ~7 s por combinación.
- Corregido: **letra grande del sistema** (rompía combate y mapa en cualquier iPhone: tope ×1,15, y ×1 en pantallas bajas; `maxTextScale` en `theme.dart`); altura del ataque cortada en el globo con dos rivales; «Terminar turno» cortado en el SE; talismanes desbordados en el SE (ahora se desplazan y Confirmar queda fijo); título del mapa cortado; botones secundarios («Respirar») con la letra del sistema en vez de Alegreya.
- El cartel de la sala va al lado de «Turno»; el chip del camino es solo el sello (虎) y su pasiva («Primer golpe +3») encabeza la ayuda al tocarlo.
- **Rival entero a la vista (02/01/2027):** el globo le tapaba la cabeza en todos los teléfonos (también al Dragón Dormido) y en el SE lo escondía casi entero (8 a 56 px visibles; ahora 70 a 118). La figura ya no se mete bajo el globo; con cartel de sala el globo sube 16 px; en pantallas bajas (`lowScreen` en `theme.dart`) la mano ocupa 42 px menos, sin achicar las cartas con cinco en mano. «Después:» (los que esperan) va sobre papel. El test de pantallas lo vigila (figura de 60 px o más, a lo sumo 10 px bajo el globo).
- La IPA +15 no trae nada de esta sección: va en la **0.1.0+16** (02/01/2027, `build/ios/ipa/long_breath.ipa`, verificada arm64/iOS), que la reemplaza. Falta subirla y probarla en el teléfono.
