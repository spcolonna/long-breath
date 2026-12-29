// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Long Breath';

  @override
  String get newRun => 'Nueva run';

  @override
  String get continueRun => 'Continuar la subida';

  @override
  String get styleTitle => 'Elegí tu camino';

  @override
  String get homeTagline =>
      'Subís como novicio. El camino se elige en la montaña.';

  @override
  String get shrineNode => 'Santuario';

  @override
  String get shrineTitle => 'Santuario de los animales';

  @override
  String get shrineHint =>
      'Dos espíritus te esperan. El camino que tomes tiñe tu túnica y cambia cómo peleás, hasta el final de la subida.';

  @override
  String get shrineConfirm => 'Tomar este camino';

  @override
  String styleSummary(int draw, int breath, int retain) {
    return 'Robás $draw · Aliento $breath · Retenés $retain';
  }

  @override
  String styleTileStats(int draw, int retain) {
    return 'Robás $draw · Retenés $retain';
  }

  @override
  String get styleBenefitTiger =>
      'Golpe primero: el primer ataque de cada turno pega +3. Robás 5 cartas por turno, una más que los otros. Te salen las cartas del tigre y el Puño del Tigre.';

  @override
  String get styleBenefitSnake =>
      'Cadena: cada ataque pega +1 por cada ataque que ya jugaste en el turno. Retenés hasta 2 cartas. Te salen las cartas de la serpiente y el Puño de la Serpiente.';

  @override
  String get styleBenefitCrane =>
      'Paciencia: retenés hasta 3 cartas y las retenidas cuestan 1 menos el turno siguiente. Te salen las cartas de la grulla y el Puño de la Grulla.';

  @override
  String styleChipRetain(String hanzi, int count) {
    return '$hanzi Retenés $count';
  }

  @override
  String styleChipDraw(String hanzi, int count) {
    return '$hanzi Robás $count';
  }

  @override
  String get styleBenefitPick => 'Tocá un camino para ver qué te da.';

  @override
  String stanceDeltaDamage(String value) {
    return '$value daño';
  }

  @override
  String stanceDeltaStructure(String value) {
    return '$value Estructura';
  }

  @override
  String stanceDeltaGuard(String value) {
    return '$value guardia';
  }

  @override
  String stanceDeltaCost(String value) {
    return '$value costo';
  }

  @override
  String stanceDeltaBy(String changes, String stance) {
    return '$changes por $stance';
  }

  @override
  String formsMissingCards(String forms) {
    return 'Te faltan cartas para: $forms';
  }

  @override
  String effHeal(int n) {
    return 'Curás $n';
  }

  @override
  String effGuard(int n) {
    return '+$n Guardia';
  }

  @override
  String effFistBonus(int n) {
    return 'Tus puños pegan +$n el resto del combate';
  }

  @override
  String get formScroll => 'Forma · 套路';

  @override
  String get formScrollLong => 'Forma larga · 大套路';

  @override
  String get formLong => 'Forma larga';

  @override
  String get formScrollHint =>
      'Aprenderla reemplaza a la carta. Al jugar sus pasos en orden se dispara:';

  @override
  String formLearned(String name) {
    return '¡Aprendiste $name!';
  }

  @override
  String get formStepOwned => 'Ya tenés esta carta';

  @override
  String get formStepMissing => 'Te falta esta carta';

  @override
  String get fistBonusTitle => '¡Puños encadenados!';

  @override
  String fistBonusNow(int n) {
    return 'Tus puños pegan +$n todo el combate';
  }

  @override
  String get life => 'Vida';

  @override
  String get structure => 'Estructura';

  @override
  String get guard => 'Guardia';

  @override
  String get breath => 'Aliento';

  @override
  String get deck => 'Mazo';

  @override
  String deckCount(int count) {
    return 'Mazo: $count';
  }

  @override
  String get fountain => 'Fuente de meditación';

  @override
  String get fountainDry => 'La fuente está seca: no cura nada.';

  @override
  String fountainHeal(int amount) {
    return 'Curar $amount de Vida';
  }

  @override
  String fountainRemove(int maxHp) {
    return 'Purificar: quitar 1 carta y +$maxHp de Vida máxima';
  }

  @override
  String get fountainNoUpgrade => 'No tenés cartas para templar.';

  @override
  String get fountainRemovePick => 'Elegí la carta que se lleva el agua';

  @override
  String fountainUpgradePick(int n, int count) {
    return 'Templar: elegí la carta $n de $count';
  }

  @override
  String fountainUpgrade(int count, int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartas',
      one: '1 carta',
    );
    return 'Templar: mejorar $_temp0 (+$amount)';
  }

  @override
  String get chooseCard => 'Elegí una carta';

  @override
  String get rewardTitle => 'Recompensa';

  @override
  String get rewardHint =>
      'Elegí 1 carta o aprendé la forma, o salteá. Un mazo chico es más predecible.';

  @override
  String get skip => 'Saltear';

  @override
  String get breathe => 'Respirar';

  @override
  String get endTurn => 'Terminar turno';

  @override
  String get confirm => 'Confirmar';

  @override
  String get cancel => 'Cancelar';

  @override
  String drawPile(int count) {
    return 'Por robar: $count';
  }

  @override
  String discardPile(int count) {
    return 'Descarte: $count';
  }

  @override
  String retainHint(int count) {
    return 'Tocá hasta $count carta(s) para retener';
  }

  @override
  String get discardHint => 'Chillido: elegí 1 carta para descartar';

  @override
  String get tapAgain => 'Tocá de nuevo para jugar';

  @override
  String get victory => 'Victoria';

  @override
  String get defeat => 'Derrota';

  @override
  String get continueLabel => 'Continuar';

  @override
  String discipleN(int n) {
    return 'Discípulo nº $n';
  }

  @override
  String resultFellAt(String place) {
    return 'El aliento se te escapa en $place.';
  }

  @override
  String resultFellTo(String enemy) {
    return '$enemy queda de pie entre la niebla.';
  }

  @override
  String resultFellNo(int n) {
    return 'El Discípulo nº $n no volvió a la escuela.';
  }

  @override
  String resultSummitAt(String place) {
    return 'Subiste entre las nubes hasta $place.';
  }

  @override
  String resultSummitTo(String enemy) {
    return '$enemy se deshace en aliento dorado.';
  }

  @override
  String resultSummitNo(int n) {
    return 'El Discípulo nº $n llegó a la cumbre.';
  }

  @override
  String get tabletNovice => 'Novicio sin camino';

  @override
  String tabletPath(String style) {
    return 'Camino de $style';
  }

  @override
  String tabletFloor(int floor, int floors) {
    return 'Sala $floor de $floors';
  }

  @override
  String tabletStats(int hp, int deck) {
    return 'Vida máx. $hp · Mazo $deck';
  }

  @override
  String get loreNew => 'Pergamino nuevo';

  @override
  String get relayLine => 'La escuela envía a otro novicio.';

  @override
  String get relaySummit => 'La escuela pide que suba el siguiente.';

  @override
  String relayButton(int n) {
    return 'Subir como Discípulo nº $n';
  }

  @override
  String get backSchool => 'Volver a la escuela';

  @override
  String get tapToSkip => 'Tocá para seguir';

  @override
  String get registryTitle => 'Registro de la escuela';

  @override
  String get registryAscents => 'Subidas';

  @override
  String get registryScrolls => 'Pergaminos';

  @override
  String get registryEmpty => 'Todavía no terminó ninguna subida.';

  @override
  String registryFell(String enemy) {
    return 'Cayó ante $enemy';
  }

  @override
  String get registryFellEarly => 'Cayó en la montaña';

  @override
  String get registrySummit => 'Llegó a la cumbre';

  @override
  String registrySummary(int fallen, int summits) {
    return '$fallen caídos · $summits en la cumbre';
  }

  @override
  String get scrollSealed => 'Lacrado';

  @override
  String get prologueClimb => 'Subir';

  @override
  String get runWon => 'Llegaste a la cumbre';

  @override
  String get runLost => 'Caíste en la montaña';

  @override
  String get tryAgain => 'Empezar de nuevo';

  @override
  String get backHome => 'Volver al inicio';

  @override
  String get staggered => 'Desequilibrado';

  @override
  String get losesAction => 'Pierde su acción';

  @override
  String get deflect => '¡Desvío!';

  @override
  String get broken => '¡Desequilibrio!';

  @override
  String get playerBroken => 'Estructura rota';

  @override
  String turn(int n) {
    return 'Turno $n';
  }

  @override
  String get abandon => 'Abandonar run';

  @override
  String get typeFist => 'Puño';

  @override
  String get typePalm => 'Palma';

  @override
  String get typeKick => 'Patada';

  @override
  String get typeDefense => 'Defensa';

  @override
  String get typeTechnique => 'Técnica';

  @override
  String get heightHigh => 'alto';

  @override
  String get heightMid => 'medio';

  @override
  String get heightLow => 'bajo';

  @override
  String get rankCommon => 'Rival común';

  @override
  String get rankElite => 'Élite';

  @override
  String get enemyInfoHp => 'Vida';

  @override
  String get enemyInfoStructure => 'Estructura';

  @override
  String get enemyInfoScales => 'Escamas';

  @override
  String get enemyInfoRule => 'SU ESTILO';

  @override
  String get enemyInfoNow => 'LO QUE PREPARA';

  @override
  String get enemyInfoClose => 'Tocá para enrollar';

  @override
  String get intentTagInterrupt => 'Corta formas';

  @override
  String get intentTagSameStance => 'Castiga repetir';

  @override
  String get intentTagWear => 'Gasta Guardia';

  @override
  String intentTagDrain(int n) {
    return '−$n Aliento';
  }

  @override
  String intentTagFreeze(int n) {
    return '−$n robo';
  }

  @override
  String get rankBoss => 'Guardián';

  @override
  String waveOf(int index, int total) {
    return '$index de $total';
  }

  @override
  String waveGroupTitle(int n) {
    return 'Grupo de $n';
  }

  @override
  String get waveGroupSub =>
      'Vienen uno tras otro: cuando cae uno, entra el siguiente';

  @override
  String get waveNext => 'Después:';

  @override
  String get merchantMore => 'Hay más abajo';

  @override
  String get resultCopyLog => 'Copiar registro';

  @override
  String get resultLogCopied => 'Registro de la subida copiado';

  @override
  String lootTotal(int before, int after) {
    return 'Llevás $before → $after';
  }

  @override
  String get comboHits => 'golpes';

  @override
  String get merchantWandering => 'Un mercader ambulante se cruza en el camino';

  @override
  String get fountainNode => 'Fuente';

  @override
  String intentAttack(String height) {
    return 'Ataque $height';
  }

  @override
  String intentNamedAttack(String name, String height) {
    return '$name ($height)';
  }

  @override
  String get intentCharge => 'Carga';

  @override
  String intentChargeDetail(int n) {
    return 'Próximo ataque +$n';
  }

  @override
  String get intentDiscard => 'Descarte';

  @override
  String intentDiscardDetail(int n) {
    return 'Descartás $n';
  }

  @override
  String get intentInterrupt => 'Interrumpe tus formas si no lo desviás';

  @override
  String get intentSameStance => 'Si terminás en esta postura: +4 daño, +2 E';

  @override
  String get countdown => 'turnos';

  @override
  String get staggeredDouble => 'Desequilibrado · daño ×2';

  @override
  String previewThen(String stance) {
    return 'después $stance';
  }

  @override
  String previewDamage(int n) {
    return '$n daño';
  }

  @override
  String previewStructure(int n) {
    return '$n E';
  }

  @override
  String previewCompletes(String name) {
    return '¡completa $name!';
  }

  @override
  String previewAdvances(String name) {
    return 'avanza $name';
  }

  @override
  String previewInterrupts(String name) {
    return '⚠ interrumpe $name';
  }

  @override
  String get stanceHintMabu =>
      'Puños y palmas +2 · E recibida ½ · patadas +1 costo';

  @override
  String get stanceHintGongbu => 'Puños +3 daño y +1 E · recibís +2 E';

  @override
  String get stanceHintXubu =>
      'Patadas −1 costo y +2 · desvío +1 Aliento · defensas −2';

  @override
  String changeStance(String breath) {
    return 'Cambiar postura · 1 $breath';
  }

  @override
  String get formsInterrupted => 'Formas interrumpidas';

  @override
  String get enemyPhase2 => '¡Segunda fase!';

  @override
  String get enemyPhase3 => '¡Última fase!';

  @override
  String get formCompleted => '¡Forma completa!';

  @override
  String effStance(String name) {
    return 'Pasás a $name';
  }

  @override
  String effDraw(int n) {
    return 'Robás $n';
  }

  @override
  String effBreath(int n) {
    return '+$n Aliento';
  }

  @override
  String effBonusStaggered(int n) {
    return '+$n si el enemigo está Desequilibrado';
  }

  @override
  String effDeflectDamage(int n) {
    return 'Si desviás, $n de daño';
  }

  @override
  String effDeflectStructure(int n) {
    return 'Si desviás, el enemigo pierde $n E extra';
  }

  @override
  String effStanceStructure(String name, int n) {
    return 'En $name, +$n E';
  }

  @override
  String get effClearGuard => 'Perdés toda tu Guardia';

  @override
  String effTurnStructure(int n) {
    return 'Este turno, todo daño a Estructura +$n';
  }

  @override
  String get effFirstTurn => 'Solo en el primer turno';

  @override
  String get effExhaust => 'Agotar';

  @override
  String get invalidCombatOver => 'El combate terminó';

  @override
  String get invalidMustDiscard => 'Elegí una carta para descartar';

  @override
  String get invalidNotInHand => 'La carta no está en la mano';

  @override
  String get invalidFirstTurnOnly => 'Solo en el primer turno';

  @override
  String get invalidNoBreath => 'Aliento insuficiente';

  @override
  String get invalidDingbuUsed => 'Ya cambiaste de postura este turno';

  @override
  String get invalidSameStance => 'Ya estás en esa postura';

  @override
  String get invalidBreatheUsed => 'Respirar no está cargado';

  @override
  String get invalidStructureFull => 'Tu Estructura ya está completa';

  @override
  String get breatheModeTitle => '¿Cómo respirás?';

  @override
  String get breatheModeHand => 'Cambiar la mano';

  @override
  String breatheModeHandSub(int n) {
    return 'Descartás todo y robás $n o más';
  }

  @override
  String get breatheModeBreath => 'Recuperar Aliento';

  @override
  String breatheModeBreathSub(int n) {
    return '+$n Aliento ahora';
  }

  @override
  String get breatheModeStructure => 'Recuperar Estructura';

  @override
  String breatheModeStructureSub(int n) {
    return '+$n Estructura';
  }

  @override
  String breatheCharges(int charges, int progress, int at) {
    return 'Respirar: $charges cargas, $progress de $at hacia la próxima';
  }

  @override
  String get breatheReady => 'Respirar cargado';

  @override
  String get invalidNoCounter => 'No tenés un Contragolpe listo';

  @override
  String get invalidFlowFull => 'Tu Flujo ya está al máximo';

  @override
  String get counter => 'Contragolpe';

  @override
  String get counterTitle => 'Contragolpe';

  @override
  String get counterSub =>
      'Desviaste: elegí tu respuesta. Si no la usás, se pierde al terminar el turno.';

  @override
  String get counterFree => 'Golpe libre';

  @override
  String get counterFreeSub => 'La próxima carta que juegues no cuesta Aliento';

  @override
  String get counterDraw => 'Leer al rival';

  @override
  String counterDrawSub(int n) {
    return 'Robás $n cartas';
  }

  @override
  String get counterFlow => 'Tomar el ritmo';

  @override
  String get counterFlowSub => '+1 Flujo';

  @override
  String get counterReady => '¡Contragolpe!';

  @override
  String get counterFreeActive => 'Próxima carta gratis';

  @override
  String get invalidNoTechnique => 'Necesitás el Flujo lleno';

  @override
  String get technique => 'Técnica del Camino';

  @override
  String get techniqueSub => 'Gasta todo tu Flujo en el remate de tu camino.';

  @override
  String get techniqueUse => 'Usar la técnica';

  @override
  String get techTiger => 'Zarpazo del Tigre';

  @override
  String techTigerSub(int d, int s) {
    return 'Un golpe de $d de daño y $s de Estructura';
  }

  @override
  String get techSnake => 'Mordida en cadena';

  @override
  String techSnakeSub(int n, int d, int s) {
    return '$n golpes de $d de daño y $s de Estructura cada uno';
  }

  @override
  String get techCrane => 'Vuelo de la Grulla';

  @override
  String techCraneSub(int d, int g, int n) {
    return 'Golpe de $d, +$g Guardia y robás $n cartas';
  }

  @override
  String get invalidRetainTooMany => 'Retenés demasiadas cartas';

  @override
  String get invalidNoDiscard => 'No hay que descartar';

  @override
  String get invalidBadTarget => 'A ese no se le puede apuntar';

  @override
  String get chestTitle => 'El cofre de la sala';

  @override
  String get invalidMustBreathe => 'Primero elegí qué hacer en la tregua';

  @override
  String get invalidNoBreather => 'Ahora no hay tregua';

  @override
  String get breatherTitle => 'Tregua';

  @override
  String breatherSub(String name) {
    return 'Antes de que llegue $name';
  }

  @override
  String get breatherRest => 'Reponerte';

  @override
  String breatherRestHint(int count) {
    return 'Recuperás $count de Vida.';
  }

  @override
  String get breatherFocus => 'Concentrarte';

  @override
  String breatherFocusHint(int draw, int breath) {
    return 'Robás $draw cartas y sumás $breath de aliento.';
  }

  @override
  String get breatherFist => 'Afilar los puños';

  @override
  String breatherFistHint(int count) {
    return '+$count al daño de tus puños en este combate.';
  }

  @override
  String get partOfForm => 'Parte de una forma';

  @override
  String get tutStart => 'Empezar entrenamiento';

  @override
  String get tutSkipToRun => 'Ya sé jugar: nueva run';

  @override
  String get tutReplay => 'Repetir entrenamiento';

  @override
  String get tutSkip => 'Saltear';

  @override
  String get tutNext => 'Siguiente';

  @override
  String get tutMaster => 'Maestro';

  @override
  String get tutGo => '¡Vamos!';

  @override
  String get tutClimb => 'Empezar la subida';

  @override
  String get tutHome => 'Volver al inicio';

  @override
  String get tutWelcome =>
      'Bienvenido al patio de la escuela del Dragón Dormido. Antes de subir la montaña vas a practicar con el muñeco de madera. Yo te guío.';

  @override
  String get tutIntent =>
      'Este globo es lo que el muñeco va a hacer en su turno: un golpe ALTO (flecha arriba) de 4 de daño y 2 a tu Estructura (E). El enemigo siempre avisa antes de actuar.';

  @override
  String get tutEnemy =>
      'Su Vida (roja) y su Estructura (violeta). Llevá la Vida a 0 para ganar. Si le vaciás la Estructura, queda Desequilibrado: pierde su acción y recibe el doble de daño.';

  @override
  String get tutPlayer =>
      'Este sos vos: tu Vida, tu Estructura, tu postura actual (Caballo) y tu Guardia, el escudo de la derecha.';

  @override
  String get tutHand =>
      'Tu mano. El número de arriba a la izquierda de cada carta es su costo en Aliento. Tenés 3 por turno y lo que no gastes se pierde. Mantené apretada una carta para leerla; las palabras subrayadas se tocan.';

  @override
  String get tutPlayFist =>
      'Tocá Puñetazo a fondo una vez para ver qué hace y otra vez para jugarla.';

  @override
  String get tutDefend =>
      'Ahora defendete. El muñeco va a pegar ALTO y Paso atrás da Guardia alta. Si la altura coincide y la Guardia alcanza, desviás el golpe. Jugala con dos toques.';

  @override
  String get tutKick =>
      'Quedaste en postura Vacía, donde las patadas cuestan 1 menos: Patada látigo ahora es gratis. Jugala.';

  @override
  String get tutForms =>
      'Puñetazo a fondo y Patada látigo son los dos primeros pasos del Pequeño Puño Rojo. Si completás una forma en orden, se desata un golpe grande. Las defensas no la interrumpen.';

  @override
  String get tutEndTurn =>
      'Tu Guardia está lista. Terminá el turno y mirá qué pasa.';

  @override
  String get tutDeflect =>
      '¡Desvío! No recibiste daño, el muñeco perdió Estructura y quedó Desequilibrado: pierde su acción y recibe el doble. Además, el desvío te da Aliento extra para este turno.';

  @override
  String get tutActions =>
      'Dos ayudas: Paso en T te cambia de postura por 1 de Aliento, una vez por turno. Respirar se carga al desviar, al cerrar una forma o al terminar el turno con Aliento sin gastar; al usarlo elegís: cambiar la mano, recuperar Aliento o recuperar Estructura.';

  @override
  String get tutFree =>
      'Ahora rematalo vos. Mientras esté Desequilibrado, cada golpe cuenta doble.';

  @override
  String get tutDone =>
      '¡Bien hecho! En la montaña, después de cada combate sumás una carta a tu mazo. La Vida no se recupera sola, solo en la fuente. A mitad de camino, el Santuario te ofrece dos caminos. Y mirá siempre el globo antes de jugar.';

  @override
  String get blocked => 'Bloqueado';

  @override
  String get yourTurn => 'Tu turno';

  @override
  String endSummaryWon(int turns, int hp, int maxHp) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'En $turns turnos',
      one: 'En 1 turno',
    );
    return '$_temp0 · Vida $hp/$maxHp';
  }

  @override
  String endSummaryLost(String name, int hp) {
    return '$name resistió con $hp de Vida';
  }

  @override
  String get fightStart => '¡En guardia!';

  @override
  String get soundEffects => 'Efectos';

  @override
  String get ambience => 'Ambiente';

  @override
  String get music => 'Música';

  @override
  String get options => 'Opciones';

  @override
  String get vibration => 'Vibración';

  @override
  String get motionTitle => 'Movimiento';

  @override
  String get motionSystem => 'Como el sistema';

  @override
  String get motionFull => 'Completo';

  @override
  String get motionReduced => 'Reducido';

  @override
  String get motionHint =>
      'Reducido quita sacudidas, partículas, transiciones especiales y animaciones en bucle.';

  @override
  String get menuLearn => 'Aprender a jugar';

  @override
  String menuLearnProgress(int done, int total) {
    return '$done de $total lecciones';
  }

  @override
  String get menuStartHere => 'Empezá acá';

  @override
  String get difficultyTitle => '¿Cómo querés subir?';

  @override
  String get difficultySubtitle =>
      'Queda fija para esta partida. Para jugar otra, usá otra partida.';

  @override
  String get difficultyEasy => 'Fácil';

  @override
  String get difficultyNormal => 'Normal';

  @override
  String get difficultyHard => 'Difícil';

  @override
  String get difficultyShifu => 'Shifu';

  @override
  String get difficultyEasyDesc =>
      'Para conocer la montaña sin apuro. Más Vida y rivales más blandos.';

  @override
  String get difficultyNormalDesc => 'La subida tal como fue pensada.';

  @override
  String get difficultyHardDesc =>
      'Rivales más duros y una fuente que cura menos.';

  @override
  String get difficultyShifuDesc =>
      'Para maestros: menos Vida y cada error se paga.';

  @override
  String get difficultyLocked => 'Bloqueada';

  @override
  String get difficultyShifuLocked =>
      'Se desbloquea al ganar una subida en Difícil.';

  @override
  String difficultyStats(int hp, int heal, int enemy) {
    return 'Vida $hp · Fuente +$heal · Rivales $enemy%';
  }

  @override
  String scales(int count) {
    return 'Escamas $count · −$count por golpe';
  }

  @override
  String get scaleShed => '¡Escama arrancada!';

  @override
  String get scalesRegrown => '¡Le crecen escamas!';

  @override
  String scalesNow(int count) {
    return 'Ahora tiene $count';
  }

  @override
  String scalesLeft(int count) {
    return 'Le quedan $count';
  }

  @override
  String get menuClimb => 'La subida';

  @override
  String get menuClimbSubtitle => 'Montaña de las Mil Nubes';

  @override
  String get menuReplaceRunTitle => '¿Empezar una subida nueva?';

  @override
  String get menuReplaceRunBody =>
      'Tenés una subida guardada. Si empezás otra, se pierde.';

  @override
  String get menuReplaceRunOk => 'Empezar de nuevo';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get lessonsTitle => 'Aprender a jugar';

  @override
  String get lessonsIntro =>
      'Lecciones cortas con el maestro. Cada una se habilita al terminar la anterior y podés repetirlas cuando quieras.';

  @override
  String get lessonLocked => 'Completá la lección anterior';

  @override
  String lessonMinutes(int n) {
    return '$n min';
  }

  @override
  String lessonNumber(int n) {
    return 'Lección $n';
  }

  @override
  String get lessonDoneTitle => 'Lección completa';

  @override
  String get lessonNext => 'Siguiente lección';

  @override
  String get lessonBackToList => 'Volver a las lecciones';

  @override
  String get lessonRetry => 'Reintentar';

  @override
  String get lessonLostHint => 'No pasa nada: es práctica. Probá de nuevo.';

  @override
  String get lessonAllDone =>
      '¡Terminaste el entrenamiento! Ya podés subir la montaña.';

  @override
  String get lesStrikeTitle => 'Tu primer golpe';

  @override
  String get lesStrikeBlurb =>
      'La pantalla, las cartas, el Aliento y cómo atacar.';

  @override
  String get lesStrikeDone =>
      'Aprendiste a leer una carta, a usar tu Aliento y a atacar.';

  @override
  String get lesDefendTitle => 'El rival avisa';

  @override
  String get lesDefendBlurb =>
      'Leer el globo del rival, la Guardia, las alturas y el desvío.';

  @override
  String get lesDefendDone =>
      'Aprendiste a leer al rival y a defenderte a la altura justa.';

  @override
  String get lesStancesTitle => 'Posturas';

  @override
  String get lesStancesBlurb =>
      'Caballo, Arco y Vacía: preparar la postura antes de pegar.';

  @override
  String get lesStancesDone =>
      'Aprendiste a preparar tu postura antes de pegar.';

  @override
  String get lesStructureTitle => 'Estructura';

  @override
  String get lesStructureBlurb =>
      'Desequilibrar al rival y cuidar tu propio equilibrio.';

  @override
  String get lesStructureDone =>
      'Aprendiste a desequilibrar al rival para pegarle el doble.';

  @override
  String get lesFormsTitle => 'Formas';

  @override
  String get lesFormsBlurb =>
      'Encadenar pasos para un golpe extra, y Respirar.';

  @override
  String get lesFormsDone =>
      'Aprendiste a completar una forma y a usar Respirar.';

  @override
  String get lesClimbTitle => 'La subida';

  @override
  String get lesClimbBlurb =>
      'El sendero, las puertas, los premios, la fuente y los caminos.';

  @override
  String get pauseTitle => 'Pausa';

  @override
  String get pauseResume => 'Seguir peleando';

  @override
  String get pauseHowTo => 'Cómo se juega';

  @override
  String get pauseToMenu => 'Volver al menú';

  @override
  String get pauseToMenuHint =>
      'La subida queda guardada: con \"Continuar\" volvés a las puertas, antes de este combate.';

  @override
  String get pauseRestartLesson => 'Reiniciar lección';

  @override
  String get pauseExitLesson => 'Salir a las lecciones';

  @override
  String get mapHome => 'Menú principal';

  @override
  String get mapMore => 'Más opciones';

  @override
  String get abandonConfirmTitle => '¿Abandonar la subida?';

  @override
  String get abandonConfirmBody => 'Se pierde todo el progreso de esta subida.';

  @override
  String get illCardTitle => 'Cómo se lee una carta';

  @override
  String get illCost => 'Costo en Aliento';

  @override
  String get illType => 'Tipo';

  @override
  String get illName => 'Nombre';

  @override
  String get illStatsDamage => 'daño a la Vida';

  @override
  String get illStatsStructure => 'daño a la Estructura';

  @override
  String get nodeCombat => 'Combate';

  @override
  String get illStance => 'Postura en la que te deja, después de actuar';

  @override
  String get illGuard => 'Guardia y su altura';

  @override
  String get illIntentTitle => 'El globo del rival';

  @override
  String get illIntentAttack =>
      'Ataque: la flecha es la altura, el número el daño y E el daño a tu Estructura.';

  @override
  String get illIntentGuard =>
      'Se cubre: gana Guardia contra tus próximos golpes.';

  @override
  String get illIntentCharge =>
      'Carga: junta fuerza, su próximo golpe pega más.';

  @override
  String get illIntentDiscard => 'Chillido: te hace descartar cartas.';

  @override
  String get illHeightsTitle => 'Alturas';

  @override
  String get illHeightsSame =>
      'Misma altura: la Guardia absorbe todo. Si alcanza, desviás el golpe (化).';

  @override
  String get illHeightsOther =>
      'Otra altura: la Guardia absorbe solo la mitad.';

  @override
  String get illHigh => 'Alto';

  @override
  String get illMid => 'Medio';

  @override
  String get illLow => 'Bajo';

  @override
  String get illStancesTitle => 'Posturas';

  @override
  String get illStanceMabuPro =>
      'Puños y palmas +2. Recibís la mitad de daño a la Estructura.';

  @override
  String get illStanceMabuCon => 'Las patadas cuestan 1 más.';

  @override
  String get illStanceGongbuPro => 'Puños +3 de daño y +1 de Estructura.';

  @override
  String get illStanceGongbuCon => 'Recibís 2 más de daño a la Estructura.';

  @override
  String get illStanceXubuPro =>
      'Patadas: cuestan 1 menos y pegan +2. Desviar da +1 Aliento extra.';

  @override
  String get illStanceXubuCon => 'Las defensas dan 2 menos de Guardia.';

  @override
  String get illTurnTitle => 'Orden de un turno';

  @override
  String get illTurn1 =>
      'Tu Guardia vuelve a 0, robás cartas y recuperás el Aliento.';

  @override
  String get illTurn2 =>
      'Jugás cartas: tocá una para ver qué hace y otra vez para jugarla.';

  @override
  String get illTurn3 =>
      'Terminás el turno: las cartas que quedan se descartan.';

  @override
  String get illTurn4 =>
      'El rival hace lo que anunció en su globo y anuncia lo próximo.';

  @override
  String get illBrokenTitle => 'Desequilibrado';

  @override
  String get illBroken =>
      'Si la Estructura del rival llega a 0, pierde su próxima acción y recibe el doble de daño hasta el final de tu próximo turno. Si te pasa a vos, empezás el turno siguiente con 2 de Aliento menos.';

  @override
  String get illFormsTitle => 'Formas';

  @override
  String get illForms =>
      'Secuencias fijas de cartas. Si las jugás en orden, el último paso dispara el efecto de la forma (un golpe, Aliento, curación…). Un ataque fuera de orden la interrumpe; las defensas y técnicas no. En la subida se aprenden como recompensa.';

  @override
  String get lesStrike1 =>
      'Bienvenido. Esto es un combate por turnos: vos sos el de la izquierda y el muñeco de madera es tu rival. En tu turno jugás cartas; después el rival hace lo suyo. Te voy a explicar todo, paso a paso.';

  @override
  String get lesStrike2 =>
      'Esto sos vos. La barra verde es tu Vida: si llega a 0, perdés. La violeta es tu Estructura, tu equilibrio: más adelante vas a ver para qué sirve.';

  @override
  String get lesStrike3 =>
      'Este es el rival: su nombre, su Vida (roja) y su Estructura (violeta). Para ganar, llevá su Vida a 0.';

  @override
  String get lesStrike4 =>
      'Estas son tus cartas: tu mano. Cada turno robás 5 cartas nuevas de tu mazo.';

  @override
  String get lesStrike5 =>
      'Así se lee una carta. Arriba a la izquierda, lo que cuesta; a la derecha, su tipo. En el centro, el nombre en español con el dibujo del movimiento (o su nombre chino). Abajo, lo que hace: el rayo rojo es el daño a la Vida y el hexágono violeta, el daño a la Estructura. Si dice → y una postura, te deja en esa postura después de actuar.';

  @override
  String get lesStrike6 =>
      'Estos puntos son tu Aliento, la energía del turno. Tenés 3 y cada carta cuesta lo que dice su círculo. Lo que no gastes se pierde al terminar el turno.';

  @override
  String get lesStrike7 => 'Tocá Puñetazo firme UNA sola vez.';

  @override
  String get lesStrike8 =>
      'Esta es la vista previa: muestra exactamente lo que va a pasar, con todos los bonus ya sumados. Para jugar la carta, tocala otra vez.';

  @override
  String get lesStrike9 =>
      '¡Golpe! Le sacaste 7 de Vida (5 de la carta + 2 por estar en postura Caballo) y 2 de Estructura. Mirá cómo bajaron sus barras. Tu Aliento bajó de 3 a 2.';

  @override
  String get lesStrike10 =>
      'Ahora Empujón de palma: hace poco daño pero le saca mucha Estructura. Tocala dos veces.';

  @override
  String get lesStrike11 =>
      'Te queda 1 de Aliento: jugá el otro Puñetazo firme.';

  @override
  String get lesStrike12 =>
      'Te quedaste sin Aliento. Las cartas que no podés pagar se ven apagadas: Patada látigo cuesta 2 en postura Caballo. Las que no jugaste se descartan al terminar el turno.';

  @override
  String get lesStrike13 =>
      'Antes de terminar, mirá este globo: es lo que el rival va a hacer en su turno. La flecha → es la altura (MEDIA), 5 es el daño a tu Vida y E 2 el daño a tu Estructura. El rival siempre avisa antes de actuar.';

  @override
  String get lesStrike14 =>
      'Todavía no tenés defensas, así que te va a pegar. Tocá Terminar turno y mirá.';

  @override
  String get lesStrike15 =>
      'Te pegó: el número rojo fue el daño a tu Vida, 5. Tu Estructura bajó solo 1 porque en Caballo recibís la mitad. En la próxima lección aprendés a defenderte.';

  @override
  String get lesStrike16 =>
      'Empezó tu turno 2: robaste 5 cartas nuevas y tu Aliento volvió a 3. Así empieza cada turno.';

  @override
  String get lesStrike17 =>
      'Al muñeco le quedan 10 de Vida. Rematalo vos: elegí las cartas que quieras.';

  @override
  String get lesDefend1 =>
      'Lo más importante del juego: leer el globo del rival. La flecha es la ALTURA del golpe: ↑ alto, → medio, ↓ bajo. El número es el daño y E el daño a tu Estructura.';

  @override
  String get lesDefend2 =>
      'Las cartas de Defensa te dan Guardia: un escudo que absorbe el golpe del rival. Cada defensa protege una ALTURA. El muñeco va a pegar ALTO, y Bloqueo alto protege arriba con 9 de Guardia.';

  @override
  String get lesDefend3 => 'Jugala: dos toques.';

  @override
  String get lesDefend4 =>
      'Esta es tu Guardia: 9, alta. Si el golpe llega a la misma altura y tu Guardia alcanza para cubrirlo, lo DESVIÁS (化): no recibís nada, el rival pierde 3 de Estructura y ganás 1 de Aliento para tu próximo turno.';

  @override
  String get lesDefend5 =>
      'Con el Aliento que te queda, pegale: Puñetazo firme.';

  @override
  String get lesDefend6 => 'Terminá el turno y mirá.';

  @override
  String get lesDefend7 =>
      '¡Desvío! No recibiste daño y su Estructura bajó 3. Esto es pelear bien: mirar el globo y responder a la altura justa.';

  @override
  String get lesDefend8 =>
      'Tu Guardia volvió a 0: dura solo el turno del rival, así que hay que defenderse cada turno. Y fijate que tenés 4 de Aliento: +1 por el desvío.';

  @override
  String get lesDefend9 =>
      'Ahora viene MEDIO (→) con 6 de daño, y la única defensa que tenés es BAJA.';

  @override
  String get lesDefend10 =>
      'Jugá Bloqueo bajo igual, para ver qué pasa con la altura equivocada.';

  @override
  String get lesDefend11 => 'Terminá el turno.';

  @override
  String get lesDefend12 =>
      'Altura equivocada: la Guardia absorbió solo la mitad y recibiste 3 de daño. La altura importa tanto como el número.';

  @override
  String get lesDefend13 =>
      'Cada rival tiene una regla propia. Tocá el nombre del rival cuando quieras leerla.';

  @override
  String get lesDefend14 =>
      'Ahora viene BAJO (↓) y tenés Bloqueo bajo. Defendete bien y rematalo.';

  @override
  String get lesStances1 =>
      'Siempre estás en una de tres posturas: Caballo 马步, Arco 弓步 o Vacía 虚步. Ahora estás en Caballo. La postura en la que ESTÁS cambia cuánto pegan y cuánto cuestan tus cartas.';

  @override
  String get lesStances2 =>
      'Esto da cada postura. Lo podés volver a ver cuando quieras desde la pausa, en \"Cómo se juega\".';

  @override
  String get lesStances3 =>
      'Tocá Puñetazo a fondo una vez y mirá la vista previa.';

  @override
  String get lesStances4 =>
      'Fijate el daño: 8 con un ▲ verde. La carta base hace 6, pero pegás desde Caballo, que suma +2 a los puños: el ▲ marca lo que te suma la postura y arriba dice \"+2 daño por Mǎbù\". Si una postura te resta, vas a ver un ▼ rojo. Lo de abajo, → Arco, es la postura en la que te deja DESPUÉS de pegar. Jugala.';

  @override
  String get lesStances5 =>
      'Ahora estás en Arco: los puños pegan +3 y sacan +1 de Estructura. Esa ventaja no la usó la carta que te trajo: la aprovecha la PRÓXIMA.';

  @override
  String get lesStances6 =>
      'Mirá Puñetazo firme: antes marcaba 7 de daño y 2 de Estructura; ahora, 8 y 3. Los números de tus cartas siempre muestran lo que pegan desde la postura en la que estás. Pega desde Arco y después te deja en Caballo. Jugalo.';

  @override
  String get lesStances7 =>
      'Ese es el truco: una carta con → te prepara la siguiente. Antes de jugar, pensá el orden: primero la que te deja en la postura que la otra aprovecha.';

  @override
  String get lesStances8 =>
      'Si ninguna carta te deja en la postura que necesitás, Paso en T te cambia YA, por 1 de Aliento, una vez por turno. Las patadas rinden en Vacía: tocalo y elegí Vacía.';

  @override
  String get lesStances9 =>
      'En Vacía las patadas cuestan 1 menos y pegan +2: Patada látigo ahora cuesta 0 (el costo se pone verde) y hace 7 ▲. Jugala.';

  @override
  String get lesStances10 =>
      'Terminá el combate como quieras. Antes de cada carta, mirá en qué postura estás y en cuál te deja.';

  @override
  String get lesStructure1 =>
      'Este muñeco tiene poca Estructura: 8. Cada ataque tiene dos números: el rayo rojo es el daño a la Vida y el hexágono violeta, el daño a la Estructura. Si la Estructura del rival llega a 0, queda DESEQUILIBRADO.';

  @override
  String get lesStructure2 =>
      'Empujón de palma casi no hace daño, pero saca 4 de Estructura. Jugalo.';

  @override
  String get lesStructure3 => 'Otra vez: le quedan 4.';

  @override
  String get lesStructure4 =>
      '¡Desequilibrado! Mirá las estrellas. Pierde la acción que había anunciado y recibe el DOBLE de daño hasta el final de tu próximo turno.';

  @override
  String get lesStructure5 =>
      'Aprovechá: Puñetazo firme. En la vista previa el daño ya sale doble.';

  @override
  String get lesStructure6 =>
      'Su globo decía que se iba a cubrir (la Guardia del rival absorbe el daño a la Vida de tus golpes, pero no la Estructura). Ahora está apagado: esa acción la pierde.';

  @override
  String get lesStructure7 =>
      'Vos también tenés Estructura. Si el rival te la vacía, empezás tu próximo turno con 2 de Aliento menos. Defenderte bien la protege.';

  @override
  String get lesStructure8 => 'Terminá el turno.';

  @override
  String get lesStructure9 =>
      'Perdió su acción. Ahora anuncia Carga (el ícono del rayo): en su turno no te ataca, junta fuerza y su próximo golpe hará 4 más. Cuando veas una carga, preparate.';

  @override
  String get lesStructure10 =>
      'Sigue desequilibrado todo este turno: tus golpes cuentan doble. Terminalo.';

  @override
  String get lesForms1 =>
      'Una forma (套路) es una secuencia fija de cartas. Si las jugás en orden, al completar el último paso se suma un golpe extra. Esta es el Pequeño Puño Rojo: Puñetazo a fondo → Patada látigo → Bloqueo y contragolpe → Paso atrás.';

  @override
  String get lesForms2 => 'Primer paso: Puñetazo a fondo.';

  @override
  String get lesForms3 => 'Segundo paso: Patada látigo.';

  @override
  String get lesForms4 =>
      'Dos pasos marcados. El progreso no se pierde al terminar el turno: la forma te espera.';

  @override
  String get lesForms5 => 'Tocá Empujón de palma UNA vez, sin jugarla.';

  @override
  String get lesForms6 =>
      'Mirá el triángulo de aviso: un ataque (puño, palma o patada) que no es el próximo paso INTERRUMPE la forma y hay que empezar de nuevo. Las defensas y las técnicas nunca la interrumpen.';

  @override
  String get lesForms7 =>
      'El tercer paso cuesta 2 y te queda 1 de Aliento. Terminá el turno: la forma te espera.';

  @override
  String get lesForms8 =>
      'Tercer paso: Bloqueo y contragolpe, una defensa que además pega.';

  @override
  String get lesForms8b =>
      'Te queda 1 de Aliento: no alcanza para Respirar y jugar Paso atrás. Terminá el turno; la forma te espera.';

  @override
  String get lesForms9 =>
      'Falta Paso atrás y no está en tu mano. Tocá Respirar y elegí «Cambiar la mano»: descarta tu mano y roba la misma cantidad de cartas (al menos 3) por 1 de Aliento. Gasta una carga; se vuelve a cargar al desviar, cerrar formas o guardar Aliento. Usalo.';

  @override
  String get lesForms10 => '¡Ahí está! Último paso: Paso atrás.';

  @override
  String get lesForms11 =>
      '¡Forma completa! Además del efecto de la carta: 14 de daño, 6 de Estructura y robás 2 cartas. En la subida, las formas se aprenden como recompensa al ganar combates.';

  @override
  String get lesForms12 => 'Terminá el combate.';

  @override
  String get lesClimbSlide1Title => 'La montaña';

  @override
  String get lesClimbSlide1 =>
      'Cada etapa es un sendero de 18 salas montaña arriba, en tres tramos: falda, ladera y umbral. Al terminar cada sala elegís entre dos o tres puertas, y cada pelea muestra qué premio hay del otro lado. La barra de altitud dice cuánto subiste y dónde esperan los guardianes, las fuentes y el jefe.';

  @override
  String get lesClimbSlide2Title => 'Las puertas';

  @override
  String get lesClimbSlide2 =>
      'Cada sello es un lugar: una pelea común (武), el guardián o un desvío con un rival fuerte que deja talismán (精), el jefe (龙), la fuente (泉), el santuario (庙), un evento (缘), el maestro errante (师) y el mercader (商). Las peleas no se pueden esquivar todas: el sendero siempre te pone rivales.';

  @override
  String get lesClimbSlide3Title => 'El cofre';

  @override
  String get lesClimbSlide3 =>
      'Al ganar una sala se abre su cofre, con el premio que mostraba la puerta. Si son pergaminos, elegís UNA cosa: 1 de 3 cartas para tu mazo, aprender la forma que te ofrecen, o nada. Arrancás sin formas: cada una que aprendas queda para toda la subida y tiene su efecto propio (golpe, Aliento, curación…). Un mazo más grande no siempre es mejor: tus mejores cartas salen menos seguido.';

  @override
  String get lesClimbSlide4Title => 'Vida y Estructura';

  @override
  String get lesClimbSlide4 =>
      'Tu Vida NO se recupera entre salas: cuidala. Curan la fuente, el té (premio de algunas puertas o del mercader), algunos talismanes y respirar hondo al superar la etapa. La Estructura sí vuelve completa en cada combate.';

  @override
  String get lesClimbSlide5Title => 'El santuario';

  @override
  String get lesClimbSlide5 =>
      'A mitad de camino elegís un camino: Tigre, Serpiente o Grulla. El Tigre roba más cartas y tiene cartas propias y el Puño del Tigre, que solo te salen de recompensa si seguís su camino. La Serpiente y la Grulla pueden RETENER cartas al terminar el turno: esas cartas se guardan y además robás la mano completa. A la Serpiente se le ofrece además el Puño de la Serpiente.';

  @override
  String get lesClimbSlide6Title => '¡A subir!';

  @override
  String get lesClimbSlide6 =>
      'Si perdés toda la Vida, ese discípulo no vuelve: la escuela manda a otro novicio, que empieza de cero. Mirá siempre el globo del rival antes de jugar. ¡Suerte!';

  @override
  String get eventNode => 'Evento';

  @override
  String get combatNode => 'Camino';

  @override
  String get optionalEliteTag => 'Desvío';

  @override
  String get mapPickHint => 'Elegí por dónde seguir subiendo';

  @override
  String pathTitle(int n, int total) {
    return 'Sala $n de $total';
  }

  @override
  String pathReward(String kind) {
    return 'Del otro lado: $kind.';
  }

  @override
  String combatAltitude(String meters, int n, int total) {
    return '$meters · $n/$total';
  }

  @override
  String get mapGo => 'Ir';

  @override
  String get nodeHintCommon => 'Un rival del camino.';

  @override
  String get nodeHintElite =>
      'El guardián de la etapa: más riesgo, y un talismán.';

  @override
  String get nodeHintDetour =>
      'Un desvío con un rival fuerte. Podés esquivarlo, pero paga como ninguno: talismán raro, cartas raras y jade.';

  @override
  String get nodeHintBoss => 'El guardián de la cumbre.';

  @override
  String nodeHintPack(int count) {
    return 'Vienen $count rivales.';
  }

  @override
  String get nodeHintFountain =>
      'Agua clara: curás Vida, templás dos cartas o purificás el mazo.';

  @override
  String get nodeHintShrine => 'Un animal sagrado te ofrece su bendición.';

  @override
  String get nodeHintEvent =>
      'Un encuentro en el sendero. Puede ayudarte o costarte algo.';

  @override
  String get nodeHintMerchant =>
      'Cartas, objetos y servicios a cambio de jade.';

  @override
  String get nodeHintMaster => 'Un maestro te enseña una forma nueva.';

  @override
  String get formMissingShort => 'Faltan cartas';

  @override
  String eventCost(int n) {
    return '−$n Vida';
  }

  @override
  String eventHeal(int n) {
    return '+$n Vida';
  }

  @override
  String eventMaxHp(int n) {
    return '+$n Vida máxima';
  }

  @override
  String get eventGainForm => 'aprendés una forma';

  @override
  String get eventGainTalisman => 'un talismán';

  @override
  String get eventGainRareTalisman => 'un talismán raro';

  @override
  String get eventGainCard => 'una carta nueva al azar';

  @override
  String get eventGainUpgrade => 'mejorás una carta al azar';

  @override
  String get eventGainLoseStarter => 'perdés una carta inicial al azar';

  @override
  String get eventGainPathCards => 'elegís 1 de 3 cartas de tu camino';

  @override
  String get eventGainRareCards => 'elegís 1 de 3 cartas raras o legendarias';

  @override
  String get eventGainPickUpgrade => 'elegís qué carta mejorar';

  @override
  String get eventGainPathTalisman => 'el talismán de tu camino';

  @override
  String eventDuel(String enemy) {
    return 'Duelo con $enemy · si ganás: talismán a elegir y jade';
  }

  @override
  String get eventDuelGo => '¡A pelear!';

  @override
  String get eventChoose => 'Elegir';

  @override
  String get eventPathTiger => 'Prueba del Tigre';

  @override
  String get eventPathSnake => 'Prueba de la Serpiente';

  @override
  String get eventPathCrane => 'Prueba de la Grulla';

  @override
  String get eventNothing => 'sin cambios';

  @override
  String get eventGainFight => 'te toca pelear';

  @override
  String get eventGainTemper => 'templar tu arma';

  @override
  String get eventGainMark => 'sigue más arriba';

  @override
  String eventNeedWith(String name) {
    return 'Con $name';
  }

  @override
  String get eventBack => 'Un viejo conocido';

  @override
  String eventResultTemper(String name, int n) {
    return 'Templada: $name (nivel $n)';
  }

  @override
  String get eventResultMark => 'Esto sigue más arriba';

  @override
  String eventChance(int pct, String ok, String fail) {
    return '$pct%: $ok · si no: $fail';
  }

  @override
  String get eventCantPay => 'No te alcanza la Vida';

  @override
  String eventJade(int n) {
    return '+$n jade';
  }

  @override
  String eventJadeSpent(int n) {
    return '−$n jade';
  }

  @override
  String eventPrice(int n) {
    return 'Pagás $n jade';
  }

  @override
  String get eventContinue => 'Seguir subiendo';

  @override
  String eventResultTalisman(String name) {
    return 'Talismán: $name';
  }

  @override
  String eventResultCard(String name) {
    return 'Carta nueva: $name';
  }

  @override
  String eventResultForm(String name) {
    return 'Forma aprendida: $name';
  }

  @override
  String eventResultUpgrade(String name) {
    return 'Mejorada: $name';
  }

  @override
  String eventResultLost(String name) {
    return 'Se fue del mazo: $name';
  }

  @override
  String get eventLucky => '¡Salió bien!';

  @override
  String get eventUnlucky => 'Salió mal…';

  @override
  String get talismanPickTitle => 'Elegí un talismán';

  @override
  String get talismanPickHint =>
      'Vale para toda la subida y actúa solo. Los raros brillan en oro y los del jefe, en laca.';

  @override
  String get talismanRare => 'Raro';

  @override
  String get cardRare => 'Carta rara';

  @override
  String get cardLegendary => 'Carta legendaria';

  @override
  String cardTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'fist': 'Puño',
      'palm': 'Palma',
      'kick': 'Patada',
      'defense': 'Defensa',
      'technique': 'Técnica',
      'other': 'Carta',
    });
    return '$_temp0';
  }

  @override
  String get talismanVow => 'Voto · una etapa';

  @override
  String get campTitle => 'El campamento';

  @override
  String get campLetter =>
      'Entre tus cosas aparece una carta que no habías visto.';

  @override
  String get campDream => 'La fogata se apaga despacio. Esa noche soñaste.';

  @override
  String get campQuiet =>
      'La fogata cruje y el dragón duerme sin sueños. Mañana se sigue.';

  @override
  String get campVowTitle => '¿Hacés un voto para la etapa que viene?';

  @override
  String campVowHint(int lotus) {
    return 'Una ventaja con un costo, hasta la próxima fogata. Si vencés al jefe de la etapa con el voto, lo cumplís: +$lotus de loto. Podés no votar.';
  }

  @override
  String get campClimbVow => 'Subir con el voto';

  @override
  String get campClimbFree => 'Seguir sin voto';

  @override
  String get talismanBoss => 'De jefe';

  @override
  String talismanGained(String name) {
    return '¡$name!';
  }

  @override
  String get talismansTitle => 'Talismanes';

  @override
  String get talismansHint =>
      'Objetos que te acompañan toda la subida y actúan solos.';

  @override
  String get talismansNone =>
      'Todavía no tenés talismanes. Se consiguen en los eventos y al vencer al élite.';

  @override
  String talEffStance(String stance) {
    return 'Empezás cada combate en $stance.';
  }

  @override
  String talEffFirstBreath(int n) {
    return '+$n de Aliento en el primer turno de cada combate.';
  }

  @override
  String talEffStructure(int n) {
    return '+$n de Estructura en cada combate.';
  }

  @override
  String talEffEnemyHp(int n) {
    return 'El rival empieza cada combate con $n de Vida menos.';
  }

  @override
  String talEffEnemyStructure(int n) {
    return 'El rival empieza cada combate con $n de Estructura menos.';
  }

  @override
  String talEffMaxHp(int n) {
    return '+$n de Vida máxima.';
  }

  @override
  String talEffFountain(int n) {
    return 'La fuente cura $n más.';
  }

  @override
  String talEffWinHeal(int n) {
    return 'Ganar un combate cura $n.';
  }

  @override
  String talEffDeflect(int n) {
    return 'Cada desvío da +$n de Aliento.';
  }

  @override
  String talEffFormHeal(int n) {
    return 'Cada forma completa cura $n.';
  }

  @override
  String talEffStanceGuard(int n) {
    return 'Cada vez que cambiás de postura, +$n de Guardia.';
  }

  @override
  String talEffDingbu(String move) {
    return 'El $move no cuesta Aliento.';
  }

  @override
  String talEffWinJade(int n) {
    return 'Ganar un combate da +$n de jade.';
  }

  @override
  String talEffFirstCard(int n) {
    return 'La primera carta de cada turno cuesta $n menos.';
  }

  @override
  String talEffBreakDraw(int n) {
    return 'Desequilibrar a un rival roba $n cartas.';
  }

  @override
  String talEffDeflectDamage(int n) {
    return 'Cada desvío le devuelve $n de daño.';
  }

  @override
  String talEffTurnBreath(int n) {
    return '+$n de Aliento en cada turno,';
  }

  @override
  String talEffHandLess(int n) {
    return 'pero robás $n carta menos.';
  }

  @override
  String talEffMaxHpLess(int n) {
    return 'pero perdés $n de Vida máxima.';
  }

  @override
  String talEffFountainLess(int n) {
    return 'pero la fuente cura $n menos.';
  }

  @override
  String talEffShopMarkup(int n) {
    return 'pero el mercader te cobra un $n% más.';
  }

  @override
  String talEffStructureLess(int n) {
    return 'pero tenés $n de Estructura menos.';
  }

  @override
  String talEffGuardKeep(int n) {
    return 'Al empezar tu turno conservás el $n% de tu Guardia.';
  }

  @override
  String talEffHandMore(int n) {
    return '+$n carta en cada mano.';
  }

  @override
  String talEffAttackStructure(int n) {
    return 'Tus ataques quitan $n más de Estructura.';
  }

  @override
  String talEffGuardPierce(int n) {
    return 'Tus ataques atraviesan $n de la Guardia del rival, sin gastarla.';
  }

  @override
  String talEffHeavyDamage(int n) {
    return 'Los ataques que cuestan 2 o más de Aliento pegan +$n.';
  }

  @override
  String talEffEdgeDamage(int n) {
    return 'Al filo (con el 70% de la Vida o menos), tus ataques pegan +$n.';
  }

  @override
  String talEffEdgeBreath(int n) {
    return 'Al filo (con el 70% de la Vida o menos), empezás cada turno con +$n de Aliento.';
  }

  @override
  String get weaponPickTitle => 'Elegí un arma';

  @override
  String get weaponPickHint =>
      'Una sola por subida: suma sus técnicas al botín y se templa hasta el nivel III.';

  @override
  String get weaponForgeTitle => 'Templar el arma';

  @override
  String get weaponForgeHint =>
      'Tu arma sube un nivel: más fuerte y con una técnica nueva en el botín.';

  @override
  String weaponLevel(int n) {
    return 'Nivel $n';
  }

  @override
  String weaponLevelUp(int from, int to) {
    return 'Nivel $from → $to';
  }

  @override
  String weaponAffinity(String bonus) {
    return 'Afín a tu camino: $bonus';
  }

  @override
  String weaponCards(String names) {
    return 'Técnicas: $names';
  }

  @override
  String weaponGained(String name) {
    return '¡$name!';
  }

  @override
  String weaponForged(String name, int n) {
    return '¡$name, nivel $n!';
  }

  @override
  String get weaponNone => 'Sin arma. El primer élite te deja elegir una.';

  @override
  String get weaponTitle => 'Arma';

  @override
  String get lootKindWeapon => 'Arma';

  @override
  String get merchantWeapon => 'Armería';

  @override
  String merchantForge(String name, int n) {
    return 'Templar $name (nivel $n)';
  }

  @override
  String masterForge(String name, int from, int to) {
    return 'Templar $name (nivel $from → $to)';
  }

  @override
  String get masterForgeMax =>
      'El maestro templa hasta el nivel II; el III lo da el botín o el mercader.';

  @override
  String talEffBreakDamage(int n) {
    return 'Desequilibrar a un rival le pega un golpe de $n, que entra doble.';
  }

  @override
  String talEffThirdAttackDraw(int n) {
    return 'El tercer ataque de cada turno roba $n carta.';
  }

  @override
  String talEffRetainedGuard(int n) {
    return 'Al empezar tu turno, +$n de Guardia por cada carta retenida.';
  }

  @override
  String talEffShopDiscount(int n) {
    return 'El mercader te cobra un $n% menos.';
  }

  @override
  String awEffFirstStrike(int n) {
    return 'El primer ataque del turno pega +$n.';
  }

  @override
  String awEffChain(int n) {
    return 'Cada ataque pega +$n por cada ataque anterior del turno.';
  }

  @override
  String awEffRetain(int n) {
    return 'Podés retener $n carta más.';
  }

  @override
  String awEffDraw(int n) {
    return 'Robás $n carta más por turno.';
  }

  @override
  String awEffRetainedDiscount(int n) {
    return 'Las cartas retenidas cuestan $n menos.';
  }

  @override
  String awEffFirstStrikeStructure(int n) {
    return 'El primer ataque del turno quita +$n de Estructura.';
  }

  @override
  String awEffFirstStrikeDiscount(int n) {
    return 'El primer ataque del turno cuesta $n menos.';
  }

  @override
  String awEffBreakDraw(int n) {
    return 'Al desequilibrar al rival, robás $n.';
  }

  @override
  String awEffChainStructure(int n) {
    return 'Cada ataque quita +$n de Estructura por cada ataque anterior del turno.';
  }

  @override
  String awEffThirdAttackDraw(int n) {
    return 'Al jugar el tercer ataque del turno, robás $n.';
  }

  @override
  String awEffRetainedDamage(int n) {
    return 'Los ataques retenidos pegan +$n.';
  }

  @override
  String awEffDeflectBreath(int n) {
    return 'Cada desvío da +$n de Aliento.';
  }

  @override
  String awEffCircle(int breath, int draw) {
    return 'Al cerrar el círculo de posturas, ganás +$breath de Aliento y robás $draw más.';
  }

  @override
  String awEffGuardBonus(int n) {
    return 'Tus defensas dan +$n de Guardia.';
  }

  @override
  String get awakeningTitle => 'DESPERTAR';

  @override
  String get awakeningHint =>
      'El espíritu de tu camino te enseña algo más. Elegí uno: te acompaña el resto de la subida.';

  @override
  String get awakeningPick => 'Elegí un despertar';

  @override
  String get awakeningConfirm => 'Despertar y seguir subiendo';

  @override
  String get awakeningsLabel => 'Despertares';

  @override
  String get lesClimbSlideEventsTitle => 'Eventos y talismanes';

  @override
  String get lesClimbSlideEvents =>
      'El ícono rosa es un evento: una escena con una decisión (pagar Vida por algo, arriesgarse o ir a lo seguro). Ahí y al vencer al élite conseguís talismanes: objetos que actúan solos toda la subida, como empezar en Arco o curarte al ganar. Los ves arriba en el mapa y en el combate; tocalos para leerlos.';

  @override
  String get talismanTapHint =>
      'Tocá tus talismanes arriba para volver a ver qué hacen.';

  @override
  String get merchantNode => 'Mercader';

  @override
  String get masterNode => 'Maestro errante';

  @override
  String jadeGained(int n) {
    return '+$n de jade';
  }

  @override
  String get merchantTitle => 'Mercader de pergaminos';

  @override
  String get merchantBao => 'Tío Bao, el del fardo';

  @override
  String get merchantTale =>
      'Tío Bao deja el fardo en el suelo y se sienta un momento.';

  @override
  String get merchantTaleGo => 'Ver la mercancía';

  @override
  String get merchantHint =>
      'Cambiá jade por cartas, un talismán o un servicio. Lo que no gastes te queda para después.';

  @override
  String get merchantCards => 'Cartas';

  @override
  String get merchantTalisman => 'Talismán';

  @override
  String get merchantServices => 'Servicios';

  @override
  String get merchantTabItems => 'Objetos';

  @override
  String get merchantShowcase => 'Vitrina';

  @override
  String get merchantRareTag => 'Selecto';

  @override
  String get merchantRemove => 'Quitar 1 carta del mazo';

  @override
  String merchantUpgrade(int amount) {
    return 'Mejorar 1 carta (+$amount)';
  }

  @override
  String get merchantUsed => 'Ya usado';

  @override
  String merchantSale(int pct) {
    return 'Oferta −$pct%';
  }

  @override
  String merchantTea(int n) {
    return 'Té de jengibre (+$n Vida)';
  }

  @override
  String merchantTeaDetail(int n) {
    return 'Un tazón caliente que te devuelve $n de Vida. Una vez por visita.';
  }

  @override
  String get merchantNoJade => 'Te falta jade';

  @override
  String get merchantBought => '¡Comprado!';

  @override
  String get merchantPickRemove => 'Elegí la carta que querés quitar';

  @override
  String get merchantPickUpgrade => 'Elegí la carta que querés mejorar';

  @override
  String get merchantEmpty => 'No queda nada en venta.';

  @override
  String get masterTitle => 'Maestro errante';

  @override
  String get masterText =>
      'Un anciano practica en el sendero. Te ve llegar, sonríe y te ofrece una sola lección.';

  @override
  String get masterTeach => 'Aprender una forma';

  @override
  String get masterTeachHint => 'Tocá la que quieras aprender.';

  @override
  String masterUpgrade(int amount) {
    return 'Mejorar 1 carta (+$amount)';
  }

  @override
  String get masterUpgradeHint => 'Elegí la carta que el maestro va a pulir.';

  @override
  String get masterNoForms => 'Ya sabés todas las formas que te puede enseñar.';

  @override
  String get masterOr => 'o';

  @override
  String masterUpgraded(String name, int n) {
    return '¡$name +$n!';
  }

  @override
  String get lesClimbSlideShopTitle => 'Jade, mercader y maestro';

  @override
  String get lesClimbSlideShop =>
      'Cada combate ganado te da jade (玉); el élite, más. Cada tantos combates se cruza un mercader ambulante: ahí lo cambiás por cartas, un talismán, quitar una carta o mejorar una. El maestro errante no cobra: te enseña una forma o te mejora una carta, pero solo una de las dos.';

  @override
  String effChain(int n) {
    return '+$n de daño por cada ataque que ya jugaste en el turno';
  }

  @override
  String effRetained(int n) {
    return 'Si la retuviste, +$n de daño';
  }

  @override
  String effChainStructure(int n) {
    return '+$n de Estructura por cada ataque que ya jugaste en el turno';
  }

  @override
  String effRetainedStructure(int n) {
    return 'Si la retuviste, +$n de Estructura';
  }

  @override
  String effComboDraw(int at, int n) {
    return 'Si ya jugaste $at ataques en el turno, robás $n';
  }

  @override
  String effComboBreath(int at, int n) {
    return 'Si ya jugaste $at ataques en el turno, +$n Aliento';
  }

  @override
  String effRetainedDraw(int n) {
    return 'Si la retuviste, robás $n';
  }

  @override
  String effRetainedBreath(int n) {
    return 'Si la retuviste, +$n Aliento';
  }

  @override
  String effBreakDraw(int n) {
    return 'Si lo desequilibra, robás $n';
  }

  @override
  String effBreakBreath(int n) {
    return 'Si lo desequilibra, +$n Aliento';
  }

  @override
  String styleChipFirstStrike(String hanzi, int n) {
    return '$hanzi Primer golpe +$n';
  }

  @override
  String styleChipChain(String hanzi, int n) {
    return '$hanzi Cadena +$n';
  }

  @override
  String styleChipRetained(String hanzi, int n) {
    return '$hanzi Retenidas −$n';
  }

  @override
  String get retainedTag => 'Retenida';

  @override
  String styleDeltaDamage(int n) {
    return '+$n daño por tu camino';
  }

  @override
  String retainedCheaper(int n) {
    return '−$n costo por retenida';
  }

  @override
  String get picosTitle => 'Picos';

  @override
  String get picosDesc =>
      'Normal con reglas extra. Cada Pico suma una más a las anteriores.';

  @override
  String get picosLocked => 'Ganá una subida en Normal para abrir el Pico 1.';

  @override
  String picoName(int n) {
    return 'Pico $n';
  }

  @override
  String picoNew(String rule) {
    return 'Nueva: $rule';
  }

  @override
  String get picoStackedOne => 'Más la regla del Pico 1.';

  @override
  String picoStacked(int n) {
    return 'Más las reglas de los Picos 1 a $n.';
  }

  @override
  String get picoLower => 'Bajar de Pico';

  @override
  String get picoHigher => 'Subir de Pico';

  @override
  String picoOpened(int n) {
    return '¡Se abrió el Pico $n!';
  }

  @override
  String get picoTop => 'Coronaste el último Pico.';

  @override
  String get picoRule1 => 'Élites +15% de Vida';

  @override
  String get picoRule2 =>
      'El mercader cobra 20% más y la niebla tapa el primer turno de cada pelea';

  @override
  String get picoRule3 => 'Los rivales arrancan con 3 de Guardia';

  @override
  String get picoRule4 =>
      'Rivales +5% de daño, y élites y jefes pelean con campana';

  @override
  String get picoRule5 =>
      'Empezás con 5 de Vida menos y la fuente cura 5 menos';

  @override
  String get picoRule6 =>
      'Los élites traen una segunda pregunta: espinas, curarse o furia';

  @override
  String get picoRule7 => 'Rivales +5% de daño y +5% de Estructura';

  @override
  String get picoRule8 =>
      'Élites y jefe +10% de Vida, y aire fino: 1 de Aliento menos por turno hasta que respirás';

  @override
  String get picoRule9 => 'Empezás sin Respirar cargado';

  @override
  String get picoRule10 =>
      'Rivales +5% de daño, +8% de Vida y +5% de Estructura, y el jefe se levanta una vez más';

  @override
  String wrathChip(int n) {
    return 'Despierto · +$n por golpe';
  }

  @override
  String furyChip(int n) {
    return 'Furia de la montaña · +$n';
  }

  @override
  String stageFuryTitle(int n) {
    return '狂 Furia de la montaña · +$n por acción';
  }

  @override
  String stageFuryNew(int n) {
    return 'Desde acá la montaña enfurece a los rivales: después de cada acción sus golpes suman $n más, y no se calma. Aguantar no alcanza: vencelos rápido.';
  }

  @override
  String stageFuryMore(int n, int prev) {
    return 'Más arriba enfurece más: cada acción suma $n a sus golpes, en vez de $prev. Vencelos rápido.';
  }

  @override
  String get wrathCalmed => 'Se vuelve a dormir';

  @override
  String get parryChip => 'Abanico listo';

  @override
  String get parried => '¡Abanico!';

  @override
  String previewParried(int n) {
    return 'Abanico: 0 daño, te devuelve $n';
  }

  @override
  String parriedDetail(int n) {
    return 'Desvía tu golpe y te devuelve $n';
  }

  @override
  String stolenChip(int n) {
    return 'Te robó $n de jade';
  }

  @override
  String get intentFlee => 'Se escapa';

  @override
  String intentFleeDetail(int n) {
    return 'con $n de jade';
  }

  @override
  String get fledTitle => 'Se escapó';

  @override
  String endSummaryFled(String name, int n) {
    return '$name se escapó con $n de jade';
  }

  @override
  String jadeLost(int n) {
    return '−$n de jade · se lo llevó';
  }

  @override
  String get stageCleared => 'ETAPA SUPERADA';

  @override
  String get stageBreath => 'Respirás hondo antes de seguir';

  @override
  String get stageClimb => 'Seguir subiendo';

  @override
  String mapStage(int n, int total) {
    return 'Etapa $n de $total';
  }

  @override
  String thornsChip(int n) {
    return 'Espinas · −$n por carta';
  }

  @override
  String get thornsHurt => 'Espinas';

  @override
  String regenChip(int n) {
    return 'Se cura $n al actuar';
  }

  @override
  String guardOnly(String type, int n) {
    return 'Guardia $n · solo frena $type';
  }

  @override
  String guardOnlyChip(int n, String type) {
    return 'Guardia $n · solo $type';
  }

  @override
  String get guardBypassed => '¡Esquivaste su guardia!';

  @override
  String get guardBypassedDetail => 'Era otro tipo de golpe';

  @override
  String intentDrain(int n) {
    return 'Si no lo desviás: −$n Aliento';
  }

  @override
  String intentFreeze(int n) {
    return 'Si no lo desviás: robás $n menos';
  }

  @override
  String get intentWear => 'Cada golpe gasta tu Guardia';

  @override
  String previewWear(int n, int hits) {
    return '⚠ cada golpe gasta tu Guardia: cubre $n de $hits';
  }

  @override
  String get breathDrained => 'Repique';

  @override
  String breathDrainedDetail(int n) {
    return '−$n Aliento el próximo turno';
  }

  @override
  String get handFrozen => 'Escarcha';

  @override
  String handFrozenDetail(int n) {
    return 'Robás $n carta menos';
  }

  @override
  String previewThorns(int n) {
    return 'Espinas: te quita $n';
  }

  @override
  String get previewGuardMiss => 'Esquiva su guardia';

  @override
  String get previewGuardHit => 'Su guardia lo frena';

  @override
  String get previewCovers => '✓ cubre su golpe';

  @override
  String previewHalfCover(String height) {
    return '⚠ su golpe es $height: cubre la mitad';
  }

  @override
  String get realmLabel => 'Reino';

  @override
  String breathTotal(int n) {
    return '$n de aliento';
  }

  @override
  String breathToNext(int n) {
    return '$n para el próximo reino';
  }

  @override
  String get breathMax => 'Reino más alto';

  @override
  String breathEarned(int n) {
    return '+$n de aliento para la escuela';
  }

  @override
  String get breathEarnedHint =>
      'Gane o caiga, cada discípulo deja su aliento.';

  @override
  String get realmUp => 'La escuela sube de reino';

  @override
  String get realmOpened => 'Se abrió';

  @override
  String get realmLocked => 'Cerrado';

  @override
  String realmNeeds(int n) {
    return 'Con $n de aliento';
  }

  @override
  String get registryTabCultivation => 'Cultivo';

  @override
  String get registryHitos => 'Hitos';

  @override
  String get hitosSummary =>
      'Cada hito se cumple una vez por partida y deja aliento a la escuela.';

  @override
  String get hitoNew => 'NUEVO';

  @override
  String hitoBreath(int n) {
    return '+$n 气';
  }

  @override
  String get lootTitle => 'Botín';

  @override
  String get lootOpenHint => 'Tocá el cofre para abrirlo';

  @override
  String get lootKindCards => 'Pergaminos';

  @override
  String get lootKindJade => 'Bolsa de jade';

  @override
  String get lootKindLotus => 'Semillas de loto';

  @override
  String get lootKindUpgrade => 'Temple';

  @override
  String get lootKindTea => 'Té de montaña';

  @override
  String get lootKindTalisman => 'Talismán';

  @override
  String get lootHintCards =>
      'Sumá una técnica a tu mazo o aprendé la forma. Un mazo chico es más predecible.';

  @override
  String lootHintJade(int n) {
    return '$n de jade para el mercader del camino.';
  }

  @override
  String lootHintLotus(int n) {
    return '$n semillas que vuelven con vos a la escuela, aunque caigas. Abren puntos del árbol de meridianos.';
  }

  @override
  String lootHintUpgrade(int n) {
    return 'Elegí una carta: gana +$n para toda la subida.';
  }

  @override
  String lootHintTea(int n) {
    return 'Recuperás $n de Vida.';
  }

  @override
  String get lootHintTalisman => 'Elegí uno: vale para toda la subida.';

  @override
  String get lootTake => 'Tomar';

  @override
  String get lootDrink => 'Beber';

  @override
  String get lootTemper => 'Templar';

  @override
  String lootReroll(int n) {
    return 'Volver a tirar ($n)';
  }

  @override
  String lotusGained(int n) {
    return '+$n de loto';
  }

  @override
  String get legacyTitle => 'Legado';

  @override
  String legacyHint(int n) {
    return 'El discípulo nº $n te dejó algo para el camino. Elegí una herencia.';
  }

  @override
  String get legacyCard => 'Su carta';

  @override
  String legacyCardUp(String card, int n) {
    return '$card +$n';
  }

  @override
  String get legacyStat => 'Lo que alcanzó';

  @override
  String legacyHp(int n) {
    return '+$n de Vida máxima';
  }

  @override
  String legacyJade(int n) {
    return '+$n de jade';
  }

  @override
  String legacyGained(String what) {
    return 'Heredado: $what';
  }

  @override
  String get talismanStartTitle => 'Don de la escuela';

  @override
  String get talismanStartHint =>
      'Los meridianos te acompañan: elegí un talismán para esta subida.';

  @override
  String get stageLootTitle => 'Botín de la etapa';

  @override
  String get stageLootWins => 'Combates ganados';

  @override
  String get stageLootJade => 'Jade ganado';

  @override
  String get stageLootLotus => 'Semillas de loto';

  @override
  String get meridiansTitle => 'Árbol de meridianos';

  @override
  String get meridiansButton => 'Meridianos';

  @override
  String get meridiansHint =>
      'Cada subida trae semillas de loto, ganes o caigas. Con ellas la escuela abre puntos que ayudan a todos los discípulos que vienen.';

  @override
  String meridiansBalance(int n) {
    return '$n semillas';
  }

  @override
  String get meridiansRealmGifts => 'Dones del reino';

  @override
  String get meridiansRealmGiftsHint =>
      'Cada reino del cultivo regala un don, sin gastar loto.';

  @override
  String get meridianBranchBody => 'Cuerpo';

  @override
  String get meridianBranchSpirit => 'Espíritu';

  @override
  String get meridianBranchTechnique => 'Técnica';

  @override
  String meridianOpen(int n) {
    return 'Abrir punto · $n';
  }

  @override
  String get meridianOpened => 'Abierto';

  @override
  String meridianNeedsRealm(String realm) {
    return 'Requiere $realm';
  }

  @override
  String get meridianNeedsPrev => 'Primero abrí el punto anterior';

  @override
  String meridianNeedsLotus(int n) {
    return 'Faltan $n semillas';
  }

  @override
  String get meridianNextRun => 'Vale desde la próxima subida.';

  @override
  String bonusMaxHp(int n) {
    return '+$n de Vida máxima';
  }

  @override
  String bonusFountainHeal(int n) {
    return 'La fuente cura $n más';
  }

  @override
  String bonusWinHeal(int n) {
    return 'Curás $n al ganar cada combate';
  }

  @override
  String bonusStructure(int n) {
    return '+$n de Estructura en cada combate';
  }

  @override
  String bonusStartJade(int n) {
    return 'Empezás con $n de jade';
  }

  @override
  String bonusUpgradedStarters(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas iniciales empiezan templadas',
      one: 'Una carta inicial empieza templada',
    );
    return '$_temp0';
  }

  @override
  String get bonusStartTalisman => 'Elegís un talismán al empezar';

  @override
  String bonusMerchantDiscount(int n) {
    return 'El mercader cobra $n% menos';
  }

  @override
  String bonusRewardChoices(int n) {
    return '+$n carta para elegir en los pergaminos';
  }

  @override
  String bonusTalismanChoices(int n) {
    return '+$n talismán para elegir en el élite';
  }

  @override
  String bonusRerolls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Podés volver a tirar los pergaminos $n veces por subida',
      one: 'Podés volver a tirar los pergaminos una vez por subida',
    );
    return '$_temp0';
  }

  @override
  String bonusLotusPct(int n) {
    return '+$n% de semillas de loto';
  }

  @override
  String bonusFirstTurnBreath(int n) {
    return '+$n de Aliento en el primer turno';
  }

  @override
  String bonusBreathes(int n) {
    return '+$n carga de Respirar al empezar';
  }

  @override
  String bonusWeaponLevel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Las armas llegan con $n niveles de temple más',
      one: 'Las armas llegan con un nivel de temple más',
    );
    return '$_temp0';
  }

  @override
  String bonusTeaHeal(int n) {
    return 'El té cura $n más';
  }

  @override
  String bonusStageHealPct(int n) {
    return 'Al pasar de etapa curás $n% más de lo que falta';
  }

  @override
  String bonusHandSize(int n) {
    return 'Robás $n carta más cada turno';
  }

  @override
  String bonusTurnBreath(int n) {
    return '+$n de Aliento en cada turno';
  }

  @override
  String bonusRetain(int n) {
    return 'Podés guardar $n carta más al terminar el turno';
  }

  @override
  String bonusFirstStrike(int n) {
    return 'El primer ataque de cada turno hace +$n de daño';
  }

  @override
  String bonusChain(int n) {
    return 'Cada ataque hace +$n de daño por cada ataque anterior del turno';
  }

  @override
  String bonusEnemyHp(int n) {
    return 'Los rivales empiezan con $n de Vida menos';
  }

  @override
  String bonusEnemyStructure(int n) {
    return 'Los rivales empiezan con $n de Estructura menos';
  }

  @override
  String get meridianChoice =>
      'Elegí uno de los dos: el otro se cierra para siempre';

  @override
  String get meridianChosenOther => 'Elegiste el otro punto';

  @override
  String get meridianOr => 'o';

  @override
  String resultLotus(int n, int total) {
    return '+$n semillas de loto · la escuela tiene $total';
  }

  @override
  String resultOffering(int jade, int n) {
    return '$jade de jade sobrante, ofrendado a la escuela: +$n';
  }

  @override
  String get resultToMeridians => 'Abrir meridianos';

  @override
  String get schoolButton => 'Restaurar la escuela';

  @override
  String get schoolTitle => 'La escuela';

  @override
  String get schoolHint =>
      'El jade que sobra de cada subida, ganes o caigas, queda en la escuela. Con él se restauran los edificios, y cada nivel ayuda a todos los discípulos que vienen.';

  @override
  String schoolLevel(int n, int max) {
    return 'Nivel $n de $max';
  }

  @override
  String get schoolRuined => 'En ruinas';

  @override
  String schoolRestore(int n) {
    return 'Restaurar · $n';
  }

  @override
  String schoolNeedsJade(int n) {
    return 'Faltan $n de jade';
  }

  @override
  String get schoolDone => 'Restaurado del todo';

  @override
  String get schoolNext => 'Próximo nivel';

  @override
  String get schoolGives => 'Ya da';

  @override
  String schoolProgress(int n, int max) {
    return '$n de $max niveles restaurados';
  }

  @override
  String resultSchoolJade(int jade) {
    return '$jade de jade sobrante queda en la escuela para restaurarla';
  }

  @override
  String get cinematicSkip => 'Tocá para saltar';

  @override
  String get introBoss => 'Guardián de la etapa';

  @override
  String get introElite => 'Élite del camino';

  @override
  String introEscort(String name) {
    return 'Élite con escolta: $name';
  }

  @override
  String get menuPlay => 'Jugar';

  @override
  String menuPlaySubtitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n partidas guardadas',
      one: '1 partida guardada',
      zero: 'Tres partidas, cada una con su dificultad',
    );
    return '$_temp0';
  }

  @override
  String get slotsTitle => 'Partidas';

  @override
  String get slotsSubtitle =>
      'Cada partida tiene su escuela, su registro y una dificultad fija.';

  @override
  String get slotsChange => 'Cambiar de partida';

  @override
  String slotName(int n) {
    return 'Partida $n';
  }

  @override
  String get slotNew => 'Nueva partida';

  @override
  String get slotNewHint =>
      'Elegís la dificultad una vez y queda para toda la partida.';

  @override
  String slotAscents(int n, int wins) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n subidas',
      one: '1 subida',
      zero: 'sin subidas',
    );
    String _temp1 = intl.Intl.pluralLogic(
      wins,
      locale: localeName,
      other: ' · $wins cumbres',
      one: ' · 1 cumbre',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String slotClimbing(String stage, int floor) {
    return 'Subiendo: $stage, sala $floor';
  }

  @override
  String get slotResting => 'En la escuela, sin subida en curso';

  @override
  String get slotOptions => 'Opciones de la partida';

  @override
  String get slotRestart => 'Empezar de cero';

  @override
  String get slotDelete => 'Borrar partida';

  @override
  String slotDeleteTitle(int n) {
    return '¿Borrar la Partida $n?';
  }

  @override
  String get slotDeleteBody =>
      'Se pierde todo lo de esta partida: discípulos, registro, lotos, meridianos y la subida en curso. Las lecciones y el sonido no se tocan.';

  @override
  String get slotDeleteOk => 'Borrar';

  @override
  String get slotDeleteSureTitle => '¿Seguro?';

  @override
  String slotDeleteSureBody(int n) {
    return 'La Partida $n desaparece para siempre. No se puede deshacer.';
  }

  @override
  String get slotDeleteSureOk => 'Sí, borrar para siempre';

  @override
  String get picoNone => 'Sin Pico';

  @override
  String ghostName(int n) {
    return 'Discípulo Perdido nº $n';
  }

  @override
  String ghostIntro(int n, int floor) {
    return 'Fui el nº $n. Caí en la sala $floor y la niebla no me deja bajar.';
  }

  @override
  String ghostIntroPath(int n, String path, int floor) {
    return 'Fui el nº $n, mi camino era $path. Caí en la sala $floor y la niebla no me deja bajar.';
  }

  @override
  String get ghostRank => 'Caído de la escuela';

  @override
  String get foeKnown => 'Conocés su historia: arranca dudando';

  @override
  String get ghostReply => 'Vine a llevarte de vuelta a la escuela.';

  @override
  String ghostDrop(int n) {
    return 'El nº $n te deja su carta';
  }

  @override
  String schoolLastFallen(int n) {
    return 'Último caído: nº $n';
  }

  @override
  String schoolFellTo(String enemy, int floor) {
    return '$enemy · sala $floor';
  }

  @override
  String schoolFellAt(int floor) {
    return 'Cayó en la sala $floor';
  }

  @override
  String get schoolGhostWaits => 'Su cinta te espera';

  @override
  String get schoolNoFallen => 'Nadie cayó todavía';

  @override
  String get schoolNoFallenSub => 'La escuela entera te mira subir';

  @override
  String schoolNextHito(int breath) {
    return 'Hito · +$breath aliento';
  }

  @override
  String get schoolAllHitos => 'Todos los hitos cumplidos';

  @override
  String schoolHitoBest(String name, int have, int need) {
    return '$name · mejor $have/$need';
  }

  @override
  String effFrom(String name, String bonus) {
    return 'Desde $name: $bonus';
  }

  @override
  String get chainedTag => 'Encadena';

  @override
  String get chainedFloat => '¡Cadena!';

  @override
  String talEffChainBreath(int n) {
    return 'Cada carta que encadena desde su postura da +$n de Aliento.';
  }

  @override
  String get circleTag => 'Cierra el círculo';

  @override
  String get circleFloat => '¡Círculo cerrado!';

  @override
  String circleSub(int breath, int draw) {
    return '+$breath de Aliento · robás $draw';
  }

  @override
  String get chestPage => 'Entre el botín, una página suelta.';

  @override
  String get chestPageGo => 'Guardarla y ver el botín';

  @override
  String get registryChronicle => 'Crónica';

  @override
  String get chronicleSummary =>
      'La crónica de la montaña: cada rival que cruzás deja su ficha.';

  @override
  String get chronicleSealed => 'Todavía no lo cruzaste.';

  @override
  String get chronicleLost => 'Sin etapa';

  @override
  String chronicleCount(int wins, int falls) {
    return 'Vencido $wins · Te venció $falls';
  }

  @override
  String get glossTitle => 'Glosario';

  @override
  String get glossRelated => 'Ver también';

  @override
  String get glossCardHint => 'Mantené apretada una carta para leerla';

  @override
  String get glossGuard =>
      'Escudo que absorbe el golpe del rival. Cada defensa cubre una altura: a la misma altura absorbe todo, a otra solo la mitad. Dura hasta el final del turno del rival.';

  @override
  String get glossHeight =>
      'Cada golpe y cada Guardia tienen altura: ↑ alta, → media, ↓ baja. Mirá la flecha del globo del rival y defendete a la misma altura.';

  @override
  String get glossDeflect =>
      'Si tu Guardia está a la altura del golpe y alcanza para cubrirlo, lo desviás (化): no recibís nada, el rival pierde Estructura y ganás Aliento para tu próximo turno. Además te deja un Contragolpe: en tu turno elegís una carta gratis, robar o +1 Flujo.';

  @override
  String get glossStructure =>
      'El equilibrio de cada luchador. Los golpes con el hexágono violeta la bajan. Si llega a 0, queda Desequilibrado.';

  @override
  String get glossStaggered =>
      'Con la Estructura en 0, el rival pierde su próxima acción y recibe el doble de daño hasta el final de tu próximo turno. Si te pasa a vos, empezás el turno siguiente con 2 de Aliento menos.';

  @override
  String get glossBreath =>
      'Con Aliento pagás las cartas: el número de arriba a la izquierda es su costo. Se renueva al empezar cada turno y lo que no gastás se pierde.';

  @override
  String get glossBreathe =>
      'Gastás una carga para cambiar la mano, recuperar Aliento o recuperar Estructura. Se carga al desviar, al cerrar una forma y al terminar el turno con Aliento sin gastar (tres pasos por carga, hasta dos guardadas).';

  @override
  String get glossStance =>
      'Caballo, Arco o Vacía. Cada postura cambia lo que hacen tus cartas, y algunas cartas te mueven de una a otra.';

  @override
  String get glossDingbu =>
      'Cambiás de postura pagando Aliento, una vez por turno. Tocá el sello de tu postura para usarlo.';

  @override
  String get glossChain =>
      'La carta rinde más si la jugás desde la postura que indica («Desde…»).';

  @override
  String get glossCircle =>
      'Si en un mismo turno encadenás desde las tres posturas, cerrás el círculo: ganás Aliento y robás cartas.';

  @override
  String get glossRetain =>
      'Al terminar el turno podés guardar algunas cartas en la mano en vez de descartarlas. Algunas rinden más si las retuviste.';

  @override
  String get glossExhaust =>
      'Al jugarla sale del combate y no vuelve hasta la próxima pelea.';

  @override
  String get glossForm =>
      'Una secuencia de cartas jugadas en orden. Si la completás, se desata un golpe grande. Las defensas no la interrumpen.';

  @override
  String get glossThorns =>
      'Cada carta tuya que le hace daño te quita esa Vida (las formas no). No funciona mientras está Desequilibrado.';

  @override
  String get glossRegen =>
      'Antes de cada acción recupera esa Vida. Si está Desequilibrado y pierde la acción, tampoco se cura.';

  @override
  String get glossFury =>
      'Más arriba la montaña enfurece a los rivales: después de cada acción sus golpes suman un poco más, y no se calma. Aguantar no alcanza: hay que vencerlos rápido. Desequilibrado, el rival pierde la acción y ese turno no se enfurece.';

  @override
  String get glossWrath =>
      'Después de cada acción sus golpes suman ese daño, y se acumula. Desequilibrarlo lo vuelve a dormir.';

  @override
  String get glossParry =>
      'El primer golpe con daño de cada turno no le hace daño y te devuelve un poco. No funciona mientras está Desequilibrado.';

  @override
  String get glossSteal =>
      'Cada golpe que te hace daño te roba jade. Si se escapa, se lo lleva; si lo vencés, lo recuperás.';

  @override
  String get glossScales =>
      'Cada golpe pierde ese daño, salvo con el rival Desequilibrado. Cada vez que lo desequilibrás pierde una escama.';

  @override
  String get termHeight => 'Altura';

  @override
  String get termDeflect => 'Desvío';

  @override
  String get termStaggered => 'Desequilibrado';

  @override
  String get termStance => 'Postura';

  @override
  String get termChain => 'Encadenar';

  @override
  String get termCircle => 'Círculo';

  @override
  String get termFlow => 'Flujo';

  @override
  String get glossFlow =>
      'Tu ritmo en la pelea, de 0 a 3. Sube al encadenar, desviar y cerrar formas; baja si un golpe te entra sin Guardia o terminás el turno sin jugar. Con 1, tus ataques pegan +1; con 2, robás una carta más; con 3, también un Aliento más y podés gastarlo entero en la Técnica del Camino.';

  @override
  String flowLevel(int level, int max) {
    return 'Flujo $level de $max';
  }

  @override
  String flowUp(int level) {
    return 'Flujo $level';
  }

  @override
  String get flowMaxSub => 'Técnica del Camino lista';

  @override
  String get termRetain => 'Retener';

  @override
  String get termExhaust => 'Agotar';

  @override
  String get termForm => 'Forma';

  @override
  String get termThorns => 'Espinas';

  @override
  String get termRegen => 'Curación';

  @override
  String get termFury => 'Furia de la montaña';

  @override
  String get termWrath => 'Despierto';

  @override
  String get termParry => 'Abanico';

  @override
  String get termSteal => 'Ladrón';

  @override
  String get termScales => 'Escamas';

  @override
  String get masteryButton => 'Maestría de los caminos';

  @override
  String get masteryTitle => 'Maestría de los caminos';

  @override
  String get masteryHint =>
      'Cada camino sube de nivel con las peleas que ganás con él: las élites, los jefes y la cumbre dan más. Cada nivel abre algo de ese camino para las próximas subidas.';

  @override
  String masteryLevel(int n, int max) {
    return 'Nivel $n de $max';
  }

  @override
  String masteryXp(int xp, int next) {
    return '$xp de $next de experiencia';
  }

  @override
  String get masteryFull => 'Maestría completa';

  @override
  String masteryAwakening(String name) {
    return 'Despertar $name';
  }

  @override
  String masteryWeapon(String name) {
    return '$name nivel 3';
  }

  @override
  String masteryShrine(int n, int max) {
    return 'Maestría $n/$max';
  }

  @override
  String masteryGained(String path, int xp, int n) {
    return '$path: +$xp de maestría · nivel $n';
  }

  @override
  String masteryUp(String list) {
    return 'Se abre: $list';
  }

  @override
  String get introOk => 'Entendido';

  @override
  String get introNew => 'Nuevo';

  @override
  String get introHelp => 'Cómo funciona';

  @override
  String get introWhoMaster => 'MAESTRO SONG';

  @override
  String get introWhoTie => 'MAESTRO TIE';

  @override
  String get introWhoShuang => 'SHUANG, DEL AVE AZUL';

  @override
  String get introMeridiansQuote =>
      '«El aliento se ordena de a poco, punto por punto. Lo que abras acá lo hereda cada discípulo que suba después de vos.»';

  @override
  String get introMeridians1 =>
      'Cada subida trae semillas de loto, ganes o caigas.';

  @override
  String get introMeridians2 =>
      'Con ellas abrís puntos en tres ramas: Cuerpo, Espíritu y Técnica. Cada punto pide el anterior.';

  @override
  String get introMeridians3 =>
      'En algunas filas hay que elegir uno de dos puntos: el otro se cierra para siempre.';

  @override
  String get introMeridians4 =>
      'Los puntos de más arriba piden un reino del cultivo: se llega subiendo más alto.';

  @override
  String get introSchoolQuote =>
      '«Traeme jade y la escuela vuelve a ponerse de pie. El martillo se acuerda solo.»';

  @override
  String get introSchool1 =>
      'El jade que te sobra al terminar una subida queda en la escuela, ganes o caigas.';

  @override
  String get introSchool2 =>
      'Con él se restauran cinco edificios de tres niveles: enfermería, casa de té, forja, biblioteca y patio.';

  @override
  String get introSchool3 =>
      'Cada nivel le da un don a todos los discípulos que suban después.';

  @override
  String get introMasteryQuote =>
      '«Te vi pelear. Un camino no se aprende mirando: se aprende ganando con él.»';

  @override
  String get introMastery1 =>
      'Tigre, Serpiente y Grulla suben de nivel por separado, con las peleas que ganás con cada uno.';

  @override
  String get introMastery2 =>
      'Las élites, los jefes y la cumbre dan más experiencia. Escapar no da nada.';

  @override
  String get introMastery3 =>
      'Cada nivel abre algo de ese camino para las próximas subidas: cartas raras, el cuarto despertar, el arma a nivel 3 y la carta legendaria.';

  @override
  String get introProgressQuote =>
      '«Mirá cuánto creció la escuela desde que llegaste, y cuánto falta todavía.»';

  @override
  String get introProgress1 =>
      'Acá ves todo de un vistazo: el cultivo, los meridianos, la escuela, la maestría, las cumbres y la historia.';

  @override
  String get introProgress2 => 'Tocá cada parte para ir a verla.';

  @override
  String get introProgress3 => 'Ganar con cada camino cuenta su propio final.';

  @override
  String get progressTitle => 'Camino recorrido';

  @override
  String progressTotal(int pct) {
    return '$pct% del camino';
  }

  @override
  String get progressRealm => 'Cultivo';

  @override
  String progressRealmSub(String name, int n, int max) {
    return '$name · reino $n de $max';
  }

  @override
  String progressMeridiansSub(int n, int max) {
    return '$n de $max puntos abiertos';
  }

  @override
  String progressMasterySub(int n, int max) {
    return '$n de $max niveles entre los tres caminos';
  }

  @override
  String get progressSummits => 'Cumbres';

  @override
  String progressSummitsSub(int n, int max) {
    return '$n de $max caminos llegaron a la cumbre';
  }

  @override
  String get progressPicos => 'Picos';

  @override
  String progressPicosSub(int n, int max) {
    return 'Pico $n de $max abierto';
  }

  @override
  String get progressPicosNone => 'Se abren al ganar en Normal';

  @override
  String get progressStory => 'Historia';

  @override
  String progressStorySub(int n, int max) {
    return '$n de $max pergaminos';
  }

  @override
  String get storyNew => 'Historia';

  @override
  String storyTitle(String who) {
    return 'Historia de $who';
  }

  @override
  String storyCount(int n, int max) {
    return '$n de $max';
  }

  @override
  String storyListen(String who) {
    return 'Escuchar a $who';
  }

  @override
  String get storyDone => 'Ya te contó todo.';

  @override
  String get storyWaitAscent => 'Sigue contando después de tu próxima subida.';

  @override
  String storyWaitLevel(int level) {
    return 'Sigue contando con el edificio en nivel $level.';
  }

  @override
  String get storyWaitSummit =>
      'El último capítulo lo cuenta después de que hagas cumbre.';

  @override
  String get recapWho => 'El maestro Song';

  @override
  String get dreamTitle => 'El sueño se levanta';

  @override
  String get dreamCalm =>
      'El Dragón Dormido cierra los ojos. Sobre la nieve, su aliento toma la forma de un muchacho con una cinta como la tuya.';

  @override
  String get dreamBroth => 'Bebés el caldo de Ming: la Vida vuelve entera.';

  @override
  String get dreamBreath => 'Respirás hondo: la Vida vuelve entera.';

  @override
  String get dreamBlade => 'La hoja de escama de Tie zumba en tu mano.';

  @override
  String get dreamGo => 'Enfrentar al Primer Discípulo';

  @override
  String get progressTrue => 'Final verdadero';

  @override
  String progressTrueSub(int pico) {
    return 'Los tres finales, el Pico $pico ganado y la escuela entera restaurada.';
  }

  @override
  String get progressTrueReady =>
      'Todo listo: en la próxima subida, algo más espera en la cumbre.';

  @override
  String get progressTrueDone => 'Lo viste: el dragón duerme sin soñar.';

  @override
  String trialChallenge(String text, int jade) {
    return 'Reto: $text (+$jade jade)';
  }

  @override
  String get trialMet => '¡Reto cumplido!';

  @override
  String get trialFailed => 'Reto perdido';

  @override
  String trialSpoils(int jade) {
    return 'Reto cumplido: +$jade jade';
  }

  @override
  String get intentHidden => 'Oculto en la niebla';

  @override
  String get reactionTag => '¡Reacciona!';

  @override
  String bellIn(int n) {
    return 'Campana en $n';
  }

  @override
  String get bellNow => 'Repica al terminar';

  @override
  String get bellTolled => '¡Campana!';

  @override
  String bellTolledDetail(int taken, int damage) {
    return '−$taken a vos, −$damage a cada rival';
  }

  @override
  String get allyShielded => 'Cubre a su compañero';

  @override
  String get allyHealed => 'Cura a su compañero';

  @override
  String markRevenge(String enemy, int n, int jade) {
    return 'Revancha: $enemy venció aquí al discípulo $n. Vencelo: +$jade jade';
  }

  @override
  String markShuang(int pct) {
    return 'Atajo de Shuang: ella ya pasó por acá y los rivales arrancan con $pct% menos de Vida';
  }

  @override
  String memorialHere(int n) {
    return 'Aquí cayó el discípulo $n';
  }

  @override
  String memorialFoe(String enemy) {
    return 'ante $enemy';
  }

  @override
  String revengeSpoils(int jade) {
    return 'Revancha: +$jade jade';
  }

  @override
  String get dayMorning => 'Mañana';

  @override
  String get dayNoon => 'Mediodía';

  @override
  String get dayDusk => 'Atardecer';

  @override
  String get thinAirName => 'Aire fino';

  @override
  String thinAirLine(int n) {
    return 'Aire fino: $n de Aliento menos por turno hasta que respires.';
  }

  @override
  String picoMark(String path, int n) {
    return 'Marca en el Pico $n: $path';
  }

  @override
  String get dailyTitle => 'Desafío de hoy';

  @override
  String dailySub(String path) {
    return '$path · la misma montaña para todos';
  }

  @override
  String get dailyGo => 'Subir';

  @override
  String dailyDone(int floor, int floors) {
    return 'Hecho: piso $floor de $floors';
  }

  @override
  String get dailyWon => 'Hecho: llegaste a la cumbre';

  @override
  String get dailyStarted => 'Empezado: hay un solo intento por día';

  @override
  String get dailyTomorrow => 'Mañana, otra montaña';

  @override
  String get dailyStartTitle => 'Desafío de hoy';

  @override
  String dailyStartBody(String path) {
    return 'Subís con el $path desde el principio, en Normal y sin nada de la escuela: ni meridianos, ni edificios, ni hilos. Hay un solo intento por día y no deja nada en la partida.';
  }

  @override
  String get dailyStartOk => 'Subir';

  @override
  String get dailyTablet => 'Desafío diario';

  @override
  String get dailyRelay => 'Mañana la montaña será otra.';

  @override
  String get dailyBack => 'Volver a la escuela';

  @override
  String dailyStreak(int n) {
    return 'Racha de $n días';
  }

  @override
  String get progressDaily => 'Desafío diario';

  @override
  String get progressDailyNone => 'Todavía no jugaste ninguno';

  @override
  String progressDailySub(int played, int won, int streak) {
    return '$played jugados · $won cumbres · racha de $streak';
  }

  @override
  String get tollFree => 'Sendero llano';

  @override
  String get tollFreeCost => 'Gratis';

  @override
  String get tollJade => 'Puente de peaje';

  @override
  String get tollBreath => 'Cuesta empinada';

  @override
  String tollBreathCost(int n) {
    return '−$n Aliento';
  }

  @override
  String get tollKey => 'Senda oculta';

  @override
  String tollKeyCost(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n llaves',
      one: '1 llave',
    );
    return '$_temp0';
  }

  @override
  String tollJadeLine(int n) {
    return 'Pagás $n de jade. Del otro lado, la pelea paga con talismán.';
  }

  @override
  String tollBreathLine(int n) {
    return 'Llegás sin aire: empezás con $n de Aliento menos. Un rival fuerte que da talismán y una llave.';
  }

  @override
  String get tollKeyLine =>
      'Usás una llave. Del otro lado, un cofre sellado, sin pelea.';

  @override
  String get tollNoJade => 'Te falta jade para el peaje.';

  @override
  String get tollNoKey => 'Necesitás una llave.';

  @override
  String keysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n llaves',
      one: '1 llave',
    );
    return '$_temp0';
  }

  @override
  String keyGained(int n) {
    return '+$n llave';
  }

  @override
  String get signTracks => 'Huellas frescas';

  @override
  String get signVoices => 'Voces';

  @override
  String get signSmoke => 'Humo';

  @override
  String get signBells => 'Campanilla';

  @override
  String get signBanner => 'Estandarte rasgado';

  @override
  String get signSeal => 'Puerta sellada';

  @override
  String get signTracksHint => 'Pisadas en el barro, recientes.';

  @override
  String get signVoicesHint =>
      'Se oyen voces más adelante. No se entiende qué dicen.';

  @override
  String get signSmokeHint =>
      'Sube humo entre los árboles: alguien encendió un fuego.';

  @override
  String get signBellsHint => 'Suena una campanilla, como de mulas cargadas.';

  @override
  String get signBannerHint =>
      'Un estandarte rasgado marca el paso de alguien fuerte.';

  @override
  String get signSealHint =>
      'Entre las rocas, una puerta de piedra con cerradura.';

  @override
  String get bambooName => 'Bambú';

  @override
  String bambooLine(int n) {
    return 'Bambú: arrancás la pelea con $n de Guardia; cada rival, todavía más cubierto.';
  }

  @override
  String stageRuleTitle(String name) {
    return 'Regla de la etapa · $name';
  }

  @override
  String stageRuleBamboo(int n) {
    return 'Vos y los rivales arrancan cada pelea cubiertos por el bambú: vos con $n de Guardia, ellos con mucha más. Usá el primer turno para prepararte; tus golpes rinden más desde el segundo.';
  }

  @override
  String stageRuleBells(int n) {
    return 'En las peleas repica una campana cada $n turnos y golpea a todos. Tené Guardia cuando suene.';
  }

  @override
  String stageRuleThinAir(int n) {
    return 'Cada pelea arranca con $n de Aliento menos por turno, hasta que respirás. Respirar temprano rinde.';
  }

  @override
  String get blessingTitle => 'El lugar te bendice';

  @override
  String get blessingHint =>
      'Dominaste este tramo de la montaña. Elegí una bendición: dura hasta que dejes la etapa.';

  @override
  String get talismanBlessing => 'Bendición · esta etapa';

  @override
  String get dominionTitle => 'Dominio del lugar';

  @override
  String dominionLine(int n, int next) {
    return 'Dominio $n de $next.';
  }

  @override
  String get dominionFull =>
      'Dominio completo: ya tenés las bendiciones de esta etapa.';

  @override
  String get dominionHow =>
      'Cada pelea ganada suma 1 y el élite, 2. En cada umbral elegís una bendición del lugar, que dura hasta dejar la etapa.';

  @override
  String get askTag => 'Pregunta';

  @override
  String askVariety(int n) {
    return 'Golpeá con $n tipos distintos';
  }

  @override
  String askDamage(int n) {
    return 'Hacele $n de daño';
  }

  @override
  String get askStill => 'No lo golpees';

  @override
  String askFlurry(int n) {
    return 'Golpealo $n veces';
  }

  @override
  String askGuard(int n) {
    return 'Terminá con $n de Guardia';
  }

  @override
  String get askBreathe => 'Respirá';

  @override
  String get askShift => 'Cambiá de postura';

  @override
  String get askForm => 'Completá una forma';

  @override
  String get askAnswered => 'Respondida: no pega';

  @override
  String get askAnsweredPop => '¡Respondida!';

  @override
  String get askFailedPop => 'Sin responder';

  @override
  String askHint(int n) {
    return 'Pregunta del élite: si la respondés en este turno, su golpe no sale y ganás Flujo. Si no, pega $n más.';
  }

  @override
  String momentRoar(int n) {
    return 'Perdés la Guardia y $n de Aliento el próximo turno';
  }

  @override
  String get momentShatter => 'Tus formas en curso vuelven a 0';

  @override
  String momentFrost(int n) {
    return 'Robás $n cartas menos el próximo turno';
  }

  @override
  String momentStrike(int n) {
    return 'Te golpea por $n';
  }

  @override
  String get campKeepTitle => 'Una bendición viaja con vos';

  @override
  String get campKeepHint =>
      'Las demás se quedan en este lugar. Elegí cuál te llevás a la etapa siguiente.';

  @override
  String actTitle(String act, int n, int total) {
    return '$act · Sala $n de $total';
  }

  @override
  String actLabel(int n) {
    return 'Tramo $n';
  }

  @override
  String pathRecord(int floor) {
    return 'récord: piso $floor';
  }

  @override
  String get baoStall => 'Puesto de Tío Bao';

  @override
  String get baoStallHint =>
      'Se oye la campanilla de Tío Bao: su puesto está abierto.';

  @override
  String mapBeyond(String what) {
    return 'Más allá: $what.';
  }

  @override
  String baoRemembers(String card) {
    return '«¿Te sirvió $card? Me acuerdo de lo que llevás.»';
  }
}
