import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Long Breath'**
  String get appTitle;

  /// No description provided for @newRun.
  ///
  /// In es, this message translates to:
  /// **'Nueva run'**
  String get newRun;

  /// No description provided for @continueRun.
  ///
  /// In es, this message translates to:
  /// **'Continuar la subida'**
  String get continueRun;

  /// No description provided for @styleTitle.
  ///
  /// In es, this message translates to:
  /// **'Elegí tu camino'**
  String get styleTitle;

  /// No description provided for @homeTagline.
  ///
  /// In es, this message translates to:
  /// **'Subís como novicio. El camino se elige en la montaña.'**
  String get homeTagline;

  /// No description provided for @shrineNode.
  ///
  /// In es, this message translates to:
  /// **'Santuario'**
  String get shrineNode;

  /// No description provided for @shrineTitle.
  ///
  /// In es, this message translates to:
  /// **'Santuario de los animales'**
  String get shrineTitle;

  /// No description provided for @shrineHint.
  ///
  /// In es, this message translates to:
  /// **'Dos espíritus te esperan. El camino que tomes tiñe tu túnica y cambia cómo peleás, hasta el final de la subida.'**
  String get shrineHint;

  /// No description provided for @shrineConfirm.
  ///
  /// In es, this message translates to:
  /// **'Tomar este camino'**
  String get shrineConfirm;

  /// No description provided for @styleSummary.
  ///
  /// In es, this message translates to:
  /// **'Robás {draw} · Aliento {breath} · Retenés {retain}'**
  String styleSummary(int draw, int breath, int retain);

  /// No description provided for @styleTileStats.
  ///
  /// In es, this message translates to:
  /// **'Robás {draw} · Retenés {retain}'**
  String styleTileStats(int draw, int retain);

  /// No description provided for @styleBenefitTiger.
  ///
  /// In es, this message translates to:
  /// **'Golpe primero: el primer ataque de cada turno pega +3. Robás 5 cartas por turno, una más que los otros. Te salen las cartas del tigre y el Puño del Tigre.'**
  String get styleBenefitTiger;

  /// No description provided for @styleBenefitSnake.
  ///
  /// In es, this message translates to:
  /// **'Cadena: cada ataque pega +1 por cada ataque que ya jugaste en el turno. Retenés hasta 2 cartas. Te salen las cartas de la serpiente y el Puño de la Serpiente.'**
  String get styleBenefitSnake;

  /// No description provided for @styleBenefitCrane.
  ///
  /// In es, this message translates to:
  /// **'Paciencia: retenés hasta 3 cartas y las retenidas cuestan 1 menos el turno siguiente. Te salen las cartas de la grulla y el Puño de la Grulla.'**
  String get styleBenefitCrane;

  /// No description provided for @styleChipRetain.
  ///
  /// In es, this message translates to:
  /// **'{hanzi} Retenés {count}'**
  String styleChipRetain(String hanzi, int count);

  /// No description provided for @styleChipDraw.
  ///
  /// In es, this message translates to:
  /// **'{hanzi} Robás {count}'**
  String styleChipDraw(String hanzi, int count);

  /// No description provided for @styleBenefitPick.
  ///
  /// In es, this message translates to:
  /// **'Tocá un camino para ver qué te da.'**
  String get styleBenefitPick;

  /// No description provided for @stanceDeltaDamage.
  ///
  /// In es, this message translates to:
  /// **'{value} daño'**
  String stanceDeltaDamage(String value);

  /// No description provided for @stanceDeltaStructure.
  ///
  /// In es, this message translates to:
  /// **'{value} Estructura'**
  String stanceDeltaStructure(String value);

  /// No description provided for @stanceDeltaGuard.
  ///
  /// In es, this message translates to:
  /// **'{value} guardia'**
  String stanceDeltaGuard(String value);

  /// No description provided for @stanceDeltaCost.
  ///
  /// In es, this message translates to:
  /// **'{value} costo'**
  String stanceDeltaCost(String value);

  /// No description provided for @stanceDeltaBy.
  ///
  /// In es, this message translates to:
  /// **'{changes} por {stance}'**
  String stanceDeltaBy(String changes, String stance);

  /// No description provided for @formsMissingCards.
  ///
  /// In es, this message translates to:
  /// **'Te faltan cartas para: {forms}'**
  String formsMissingCards(String forms);

  /// No description provided for @effHeal.
  ///
  /// In es, this message translates to:
  /// **'Curás {n}'**
  String effHeal(int n);

  /// No description provided for @effGuard.
  ///
  /// In es, this message translates to:
  /// **'+{n} Guardia'**
  String effGuard(int n);

  /// No description provided for @effFistBonus.
  ///
  /// In es, this message translates to:
  /// **'Tus puños pegan +{n} el resto del combate'**
  String effFistBonus(int n);

  /// No description provided for @formScroll.
  ///
  /// In es, this message translates to:
  /// **'Forma · 套路'**
  String get formScroll;

  /// No description provided for @formScrollLong.
  ///
  /// In es, this message translates to:
  /// **'Forma larga · 大套路'**
  String get formScrollLong;

  /// No description provided for @formLong.
  ///
  /// In es, this message translates to:
  /// **'Forma larga'**
  String get formLong;

  /// No description provided for @formScrollHint.
  ///
  /// In es, this message translates to:
  /// **'Aprenderla reemplaza a la carta. Al jugar sus pasos en orden se dispara:'**
  String get formScrollHint;

  /// No description provided for @formLearned.
  ///
  /// In es, this message translates to:
  /// **'¡Aprendiste {name}!'**
  String formLearned(String name);

  /// No description provided for @formStepOwned.
  ///
  /// In es, this message translates to:
  /// **'Ya tenés esta carta'**
  String get formStepOwned;

  /// No description provided for @formStepMissing.
  ///
  /// In es, this message translates to:
  /// **'Te falta esta carta'**
  String get formStepMissing;

  /// No description provided for @fistBonusTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Puños encadenados!'**
  String get fistBonusTitle;

  /// No description provided for @fistBonusNow.
  ///
  /// In es, this message translates to:
  /// **'Tus puños pegan +{n} todo el combate'**
  String fistBonusNow(int n);

  /// No description provided for @life.
  ///
  /// In es, this message translates to:
  /// **'Vida'**
  String get life;

  /// No description provided for @structure.
  ///
  /// In es, this message translates to:
  /// **'Estructura'**
  String get structure;

  /// No description provided for @guard.
  ///
  /// In es, this message translates to:
  /// **'Guardia'**
  String get guard;

  /// No description provided for @breath.
  ///
  /// In es, this message translates to:
  /// **'Aliento'**
  String get breath;

  /// No description provided for @deck.
  ///
  /// In es, this message translates to:
  /// **'Mazo'**
  String get deck;

  /// No description provided for @deckCount.
  ///
  /// In es, this message translates to:
  /// **'Mazo: {count}'**
  String deckCount(int count);

  /// No description provided for @fountain.
  ///
  /// In es, this message translates to:
  /// **'Fuente de meditación'**
  String get fountain;

  /// No description provided for @fountainDry.
  ///
  /// In es, this message translates to:
  /// **'La fuente está seca: no cura nada.'**
  String get fountainDry;

  /// No description provided for @fountainHeal.
  ///
  /// In es, this message translates to:
  /// **'Curar {amount} de Vida'**
  String fountainHeal(int amount);

  /// No description provided for @fountainRemove.
  ///
  /// In es, this message translates to:
  /// **'Purificar: quitar 1 carta y +{maxHp} de Vida máxima'**
  String fountainRemove(int maxHp);

  /// No description provided for @fountainNoUpgrade.
  ///
  /// In es, this message translates to:
  /// **'No tenés cartas para templar.'**
  String get fountainNoUpgrade;

  /// No description provided for @fountainRemovePick.
  ///
  /// In es, this message translates to:
  /// **'Elegí la carta que se lleva el agua'**
  String get fountainRemovePick;

  /// No description provided for @fountainUpgradePick.
  ///
  /// In es, this message translates to:
  /// **'Templar: elegí la carta {n} de {count}'**
  String fountainUpgradePick(int n, int count);

  /// No description provided for @fountainUpgrade.
  ///
  /// In es, this message translates to:
  /// **'Templar: mejorar {count, plural, =1{1 carta} other{{count} cartas}} (+{amount})'**
  String fountainUpgrade(int count, int amount);

  /// No description provided for @chooseCard.
  ///
  /// In es, this message translates to:
  /// **'Elegí una carta'**
  String get chooseCard;

  /// No description provided for @rewardTitle.
  ///
  /// In es, this message translates to:
  /// **'Recompensa'**
  String get rewardTitle;

  /// No description provided for @rewardHint.
  ///
  /// In es, this message translates to:
  /// **'Elegí 1 carta o aprendé la forma, o salteá. Un mazo chico es más predecible.'**
  String get rewardHint;

  /// No description provided for @skip.
  ///
  /// In es, this message translates to:
  /// **'Saltear'**
  String get skip;

  /// No description provided for @breathe.
  ///
  /// In es, this message translates to:
  /// **'Respirar'**
  String get breathe;

  /// No description provided for @endTurn.
  ///
  /// In es, this message translates to:
  /// **'Terminar turno'**
  String get endTurn;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @drawPile.
  ///
  /// In es, this message translates to:
  /// **'Por robar: {count}'**
  String drawPile(int count);

  /// No description provided for @discardPile.
  ///
  /// In es, this message translates to:
  /// **'Descarte: {count}'**
  String discardPile(int count);

  /// No description provided for @retainHint.
  ///
  /// In es, this message translates to:
  /// **'Tocá hasta {count} carta(s) para retener'**
  String retainHint(int count);

  /// No description provided for @discardHint.
  ///
  /// In es, this message translates to:
  /// **'Chillido: elegí 1 carta para descartar'**
  String get discardHint;

  /// No description provided for @tapAgain.
  ///
  /// In es, this message translates to:
  /// **'Tocá de nuevo para jugar'**
  String get tapAgain;

  /// No description provided for @victory.
  ///
  /// In es, this message translates to:
  /// **'Victoria'**
  String get victory;

  /// No description provided for @defeat.
  ///
  /// In es, this message translates to:
  /// **'Derrota'**
  String get defeat;

  /// No description provided for @continueLabel.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueLabel;

  /// No description provided for @discipleN.
  ///
  /// In es, this message translates to:
  /// **'Discípulo nº {n}'**
  String discipleN(int n);

  /// No description provided for @resultFellAt.
  ///
  /// In es, this message translates to:
  /// **'El aliento se te escapa en {place}.'**
  String resultFellAt(String place);

  /// No description provided for @resultFellTo.
  ///
  /// In es, this message translates to:
  /// **'{enemy} queda de pie entre la niebla.'**
  String resultFellTo(String enemy);

  /// No description provided for @resultFellNo.
  ///
  /// In es, this message translates to:
  /// **'El Discípulo nº {n} no volvió a la escuela.'**
  String resultFellNo(int n);

  /// No description provided for @resultSummitAt.
  ///
  /// In es, this message translates to:
  /// **'Subiste entre las nubes hasta {place}.'**
  String resultSummitAt(String place);

  /// No description provided for @resultSummitTo.
  ///
  /// In es, this message translates to:
  /// **'{enemy} se deshace en aliento dorado.'**
  String resultSummitTo(String enemy);

  /// No description provided for @resultSummitNo.
  ///
  /// In es, this message translates to:
  /// **'El Discípulo nº {n} llegó a la cumbre.'**
  String resultSummitNo(int n);

  /// No description provided for @tabletNovice.
  ///
  /// In es, this message translates to:
  /// **'Novicio sin camino'**
  String get tabletNovice;

  /// No description provided for @tabletPath.
  ///
  /// In es, this message translates to:
  /// **'Camino de {style}'**
  String tabletPath(String style);

  /// No description provided for @tabletFloor.
  ///
  /// In es, this message translates to:
  /// **'Sala {floor} de {floors}'**
  String tabletFloor(int floor, int floors);

  /// No description provided for @tabletStats.
  ///
  /// In es, this message translates to:
  /// **'Vida máx. {hp} · Mazo {deck}'**
  String tabletStats(int hp, int deck);

  /// No description provided for @loreNew.
  ///
  /// In es, this message translates to:
  /// **'Pergamino nuevo'**
  String get loreNew;

  /// No description provided for @relayLine.
  ///
  /// In es, this message translates to:
  /// **'La escuela envía a otro novicio.'**
  String get relayLine;

  /// No description provided for @relaySummit.
  ///
  /// In es, this message translates to:
  /// **'La escuela pide que suba el siguiente.'**
  String get relaySummit;

  /// No description provided for @relayButton.
  ///
  /// In es, this message translates to:
  /// **'Subir como Discípulo nº {n}'**
  String relayButton(int n);

  /// No description provided for @backSchool.
  ///
  /// In es, this message translates to:
  /// **'Volver a la escuela'**
  String get backSchool;

  /// No description provided for @tapToSkip.
  ///
  /// In es, this message translates to:
  /// **'Tocá para seguir'**
  String get tapToSkip;

  /// No description provided for @registryTitle.
  ///
  /// In es, this message translates to:
  /// **'Registro de la escuela'**
  String get registryTitle;

  /// No description provided for @registryAscents.
  ///
  /// In es, this message translates to:
  /// **'Subidas'**
  String get registryAscents;

  /// No description provided for @registryScrolls.
  ///
  /// In es, this message translates to:
  /// **'Pergaminos'**
  String get registryScrolls;

  /// No description provided for @registryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no terminó ninguna subida.'**
  String get registryEmpty;

  /// No description provided for @registryFell.
  ///
  /// In es, this message translates to:
  /// **'Cayó ante {enemy}'**
  String registryFell(String enemy);

  /// No description provided for @registryFellEarly.
  ///
  /// In es, this message translates to:
  /// **'Cayó en la montaña'**
  String get registryFellEarly;

  /// No description provided for @registrySummit.
  ///
  /// In es, this message translates to:
  /// **'Llegó a la cumbre'**
  String get registrySummit;

  /// No description provided for @registrySummary.
  ///
  /// In es, this message translates to:
  /// **'{fallen} caídos · {summits} en la cumbre'**
  String registrySummary(int fallen, int summits);

  /// No description provided for @scrollSealed.
  ///
  /// In es, this message translates to:
  /// **'Lacrado'**
  String get scrollSealed;

  /// No description provided for @prologueClimb.
  ///
  /// In es, this message translates to:
  /// **'Subir'**
  String get prologueClimb;

  /// No description provided for @runWon.
  ///
  /// In es, this message translates to:
  /// **'Llegaste a la cumbre'**
  String get runWon;

  /// No description provided for @runLost.
  ///
  /// In es, this message translates to:
  /// **'Caíste en la montaña'**
  String get runLost;

  /// No description provided for @tryAgain.
  ///
  /// In es, this message translates to:
  /// **'Empezar de nuevo'**
  String get tryAgain;

  /// No description provided for @backHome.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio'**
  String get backHome;

  /// No description provided for @staggered.
  ///
  /// In es, this message translates to:
  /// **'Desequilibrado'**
  String get staggered;

  /// No description provided for @losesAction.
  ///
  /// In es, this message translates to:
  /// **'Pierde su acción'**
  String get losesAction;

  /// No description provided for @deflect.
  ///
  /// In es, this message translates to:
  /// **'¡Desvío!'**
  String get deflect;

  /// No description provided for @broken.
  ///
  /// In es, this message translates to:
  /// **'¡Desequilibrio!'**
  String get broken;

  /// No description provided for @playerBroken.
  ///
  /// In es, this message translates to:
  /// **'Estructura rota'**
  String get playerBroken;

  /// No description provided for @turn.
  ///
  /// In es, this message translates to:
  /// **'Turno {n}'**
  String turn(int n);

  /// No description provided for @abandon.
  ///
  /// In es, this message translates to:
  /// **'Abandonar run'**
  String get abandon;

  /// No description provided for @typeFist.
  ///
  /// In es, this message translates to:
  /// **'Puño'**
  String get typeFist;

  /// No description provided for @typePalm.
  ///
  /// In es, this message translates to:
  /// **'Palma'**
  String get typePalm;

  /// No description provided for @typeKick.
  ///
  /// In es, this message translates to:
  /// **'Patada'**
  String get typeKick;

  /// No description provided for @typeDefense.
  ///
  /// In es, this message translates to:
  /// **'Defensa'**
  String get typeDefense;

  /// No description provided for @typeTechnique.
  ///
  /// In es, this message translates to:
  /// **'Técnica'**
  String get typeTechnique;

  /// No description provided for @heightHigh.
  ///
  /// In es, this message translates to:
  /// **'alto'**
  String get heightHigh;

  /// No description provided for @heightMid.
  ///
  /// In es, this message translates to:
  /// **'medio'**
  String get heightMid;

  /// No description provided for @heightLow.
  ///
  /// In es, this message translates to:
  /// **'bajo'**
  String get heightLow;

  /// No description provided for @rankCommon.
  ///
  /// In es, this message translates to:
  /// **'Rival común'**
  String get rankCommon;

  /// No description provided for @rankElite.
  ///
  /// In es, this message translates to:
  /// **'Élite'**
  String get rankElite;

  /// No description provided for @enemyInfoHp.
  ///
  /// In es, this message translates to:
  /// **'Vida'**
  String get enemyInfoHp;

  /// No description provided for @enemyInfoStructure.
  ///
  /// In es, this message translates to:
  /// **'Estructura'**
  String get enemyInfoStructure;

  /// No description provided for @enemyInfoScales.
  ///
  /// In es, this message translates to:
  /// **'Escamas'**
  String get enemyInfoScales;

  /// No description provided for @enemyInfoRule.
  ///
  /// In es, this message translates to:
  /// **'SU ESTILO'**
  String get enemyInfoRule;

  /// No description provided for @enemyInfoNow.
  ///
  /// In es, this message translates to:
  /// **'LO QUE PREPARA'**
  String get enemyInfoNow;

  /// No description provided for @enemyInfoClose.
  ///
  /// In es, this message translates to:
  /// **'Tocá para enrollar'**
  String get enemyInfoClose;

  /// No description provided for @intentTagInterrupt.
  ///
  /// In es, this message translates to:
  /// **'Corta formas'**
  String get intentTagInterrupt;

  /// No description provided for @intentTagSameStance.
  ///
  /// In es, this message translates to:
  /// **'Castiga repetir'**
  String get intentTagSameStance;

  /// No description provided for @intentTagWear.
  ///
  /// In es, this message translates to:
  /// **'Gasta Guardia'**
  String get intentTagWear;

  /// No description provided for @intentTagDrain.
  ///
  /// In es, this message translates to:
  /// **'−{n} Aliento'**
  String intentTagDrain(int n);

  /// No description provided for @intentTagFreeze.
  ///
  /// In es, this message translates to:
  /// **'−{n} robo'**
  String intentTagFreeze(int n);

  /// No description provided for @rankBoss.
  ///
  /// In es, this message translates to:
  /// **'Guardián'**
  String get rankBoss;

  /// No description provided for @waveOf.
  ///
  /// In es, this message translates to:
  /// **'{index} de {total}'**
  String waveOf(int index, int total);

  /// No description provided for @waveGroupTitle.
  ///
  /// In es, this message translates to:
  /// **'Grupo de {n}'**
  String waveGroupTitle(int n);

  /// No description provided for @waveGroupSub.
  ///
  /// In es, this message translates to:
  /// **'Vienen uno tras otro: cuando cae uno, entra el siguiente'**
  String get waveGroupSub;

  /// No description provided for @waveNext.
  ///
  /// In es, this message translates to:
  /// **'Después:'**
  String get waveNext;

  /// No description provided for @merchantMore.
  ///
  /// In es, this message translates to:
  /// **'Hay más abajo'**
  String get merchantMore;

  /// No description provided for @resultCopyLog.
  ///
  /// In es, this message translates to:
  /// **'Copiar registro'**
  String get resultCopyLog;

  /// No description provided for @resultLogCopied.
  ///
  /// In es, this message translates to:
  /// **'Registro de la subida copiado'**
  String get resultLogCopied;

  /// No description provided for @lootTotal.
  ///
  /// In es, this message translates to:
  /// **'Llevás {before} → {after}'**
  String lootTotal(int before, int after);

  /// No description provided for @comboHits.
  ///
  /// In es, this message translates to:
  /// **'golpes'**
  String get comboHits;

  /// No description provided for @merchantWandering.
  ///
  /// In es, this message translates to:
  /// **'Un mercader ambulante se cruza en el camino'**
  String get merchantWandering;

  /// No description provided for @fountainNode.
  ///
  /// In es, this message translates to:
  /// **'Fuente'**
  String get fountainNode;

  /// No description provided for @intentAttack.
  ///
  /// In es, this message translates to:
  /// **'Ataque {height}'**
  String intentAttack(String height);

  /// No description provided for @intentNamedAttack.
  ///
  /// In es, this message translates to:
  /// **'{name} ({height})'**
  String intentNamedAttack(String name, String height);

  /// No description provided for @intentCharge.
  ///
  /// In es, this message translates to:
  /// **'Carga'**
  String get intentCharge;

  /// No description provided for @intentChargeDetail.
  ///
  /// In es, this message translates to:
  /// **'Próximo ataque +{n}'**
  String intentChargeDetail(int n);

  /// No description provided for @intentDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descarte'**
  String get intentDiscard;

  /// No description provided for @intentDiscardDetail.
  ///
  /// In es, this message translates to:
  /// **'Descartás {n}'**
  String intentDiscardDetail(int n);

  /// No description provided for @intentInterrupt.
  ///
  /// In es, this message translates to:
  /// **'Interrumpe tus formas si no lo desviás'**
  String get intentInterrupt;

  /// No description provided for @intentSameStance.
  ///
  /// In es, this message translates to:
  /// **'Si terminás en esta postura: +4 daño, +2 E'**
  String get intentSameStance;

  /// No description provided for @countdown.
  ///
  /// In es, this message translates to:
  /// **'turnos'**
  String get countdown;

  /// No description provided for @staggeredDouble.
  ///
  /// In es, this message translates to:
  /// **'Desequilibrado · daño ×2'**
  String get staggeredDouble;

  /// No description provided for @previewThen.
  ///
  /// In es, this message translates to:
  /// **'después {stance}'**
  String previewThen(String stance);

  /// No description provided for @previewDamage.
  ///
  /// In es, this message translates to:
  /// **'{n} daño'**
  String previewDamage(int n);

  /// No description provided for @previewStructure.
  ///
  /// In es, this message translates to:
  /// **'{n} E'**
  String previewStructure(int n);

  /// No description provided for @previewCompletes.
  ///
  /// In es, this message translates to:
  /// **'¡completa {name}!'**
  String previewCompletes(String name);

  /// No description provided for @previewAdvances.
  ///
  /// In es, this message translates to:
  /// **'avanza {name}'**
  String previewAdvances(String name);

  /// No description provided for @previewInterrupts.
  ///
  /// In es, this message translates to:
  /// **'⚠ interrumpe {name}'**
  String previewInterrupts(String name);

  /// No description provided for @stanceHintMabu.
  ///
  /// In es, this message translates to:
  /// **'Puños y palmas +2 · E recibida ½ · patadas +1 costo'**
  String get stanceHintMabu;

  /// No description provided for @stanceHintGongbu.
  ///
  /// In es, this message translates to:
  /// **'Puños +3 daño y +1 E · recibís +2 E'**
  String get stanceHintGongbu;

  /// No description provided for @stanceHintXubu.
  ///
  /// In es, this message translates to:
  /// **'Patadas −1 costo y +2 · desvío +1 Aliento · defensas −2'**
  String get stanceHintXubu;

  /// No description provided for @changeStance.
  ///
  /// In es, this message translates to:
  /// **'Cambiar postura · 1 {breath}'**
  String changeStance(String breath);

  /// No description provided for @formsInterrupted.
  ///
  /// In es, this message translates to:
  /// **'Formas interrumpidas'**
  String get formsInterrupted;

  /// No description provided for @enemyPhase2.
  ///
  /// In es, this message translates to:
  /// **'¡Segunda fase!'**
  String get enemyPhase2;

  /// No description provided for @enemyPhase3.
  ///
  /// In es, this message translates to:
  /// **'¡Última fase!'**
  String get enemyPhase3;

  /// No description provided for @formCompleted.
  ///
  /// In es, this message translates to:
  /// **'¡Forma completa!'**
  String get formCompleted;

  /// No description provided for @effStance.
  ///
  /// In es, this message translates to:
  /// **'Pasás a {name}'**
  String effStance(String name);

  /// No description provided for @effDraw.
  ///
  /// In es, this message translates to:
  /// **'Robás {n}'**
  String effDraw(int n);

  /// No description provided for @effBreath.
  ///
  /// In es, this message translates to:
  /// **'+{n} Aliento'**
  String effBreath(int n);

  /// No description provided for @effBonusStaggered.
  ///
  /// In es, this message translates to:
  /// **'+{n} si el enemigo está Desequilibrado'**
  String effBonusStaggered(int n);

  /// No description provided for @effDeflectDamage.
  ///
  /// In es, this message translates to:
  /// **'Si desviás, {n} de daño'**
  String effDeflectDamage(int n);

  /// No description provided for @effDeflectStructure.
  ///
  /// In es, this message translates to:
  /// **'Si desviás, el enemigo pierde {n} E extra'**
  String effDeflectStructure(int n);

  /// No description provided for @effStanceStructure.
  ///
  /// In es, this message translates to:
  /// **'En {name}, +{n} E'**
  String effStanceStructure(String name, int n);

  /// No description provided for @effClearGuard.
  ///
  /// In es, this message translates to:
  /// **'Perdés toda tu Guardia'**
  String get effClearGuard;

  /// No description provided for @effTurnStructure.
  ///
  /// In es, this message translates to:
  /// **'Este turno, todo daño a Estructura +{n}'**
  String effTurnStructure(int n);

  /// No description provided for @effFirstTurn.
  ///
  /// In es, this message translates to:
  /// **'Solo en el primer turno'**
  String get effFirstTurn;

  /// No description provided for @effExhaust.
  ///
  /// In es, this message translates to:
  /// **'Agotar'**
  String get effExhaust;

  /// No description provided for @invalidCombatOver.
  ///
  /// In es, this message translates to:
  /// **'El combate terminó'**
  String get invalidCombatOver;

  /// No description provided for @invalidMustDiscard.
  ///
  /// In es, this message translates to:
  /// **'Elegí una carta para descartar'**
  String get invalidMustDiscard;

  /// No description provided for @invalidNotInHand.
  ///
  /// In es, this message translates to:
  /// **'La carta no está en la mano'**
  String get invalidNotInHand;

  /// No description provided for @invalidFirstTurnOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo en el primer turno'**
  String get invalidFirstTurnOnly;

  /// No description provided for @invalidNoBreath.
  ///
  /// In es, this message translates to:
  /// **'Aliento insuficiente'**
  String get invalidNoBreath;

  /// No description provided for @invalidDingbuUsed.
  ///
  /// In es, this message translates to:
  /// **'Ya cambiaste de postura este turno'**
  String get invalidDingbuUsed;

  /// No description provided for @invalidSameStance.
  ///
  /// In es, this message translates to:
  /// **'Ya estás en esa postura'**
  String get invalidSameStance;

  /// No description provided for @invalidBreatheUsed.
  ///
  /// In es, this message translates to:
  /// **'Respirar no está cargado'**
  String get invalidBreatheUsed;

  /// No description provided for @invalidStructureFull.
  ///
  /// In es, this message translates to:
  /// **'Tu Estructura ya está completa'**
  String get invalidStructureFull;

  /// No description provided for @breatheModeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo respirás?'**
  String get breatheModeTitle;

  /// No description provided for @breatheModeHand.
  ///
  /// In es, this message translates to:
  /// **'Cambiar la mano'**
  String get breatheModeHand;

  /// No description provided for @breatheModeHandSub.
  ///
  /// In es, this message translates to:
  /// **'Descartás todo y robás {n} o más'**
  String breatheModeHandSub(int n);

  /// No description provided for @breatheModeBreath.
  ///
  /// In es, this message translates to:
  /// **'Recuperar Aliento'**
  String get breatheModeBreath;

  /// No description provided for @breatheModeBreathSub.
  ///
  /// In es, this message translates to:
  /// **'+{n} Aliento ahora'**
  String breatheModeBreathSub(int n);

  /// No description provided for @breatheModeStructure.
  ///
  /// In es, this message translates to:
  /// **'Recuperar Estructura'**
  String get breatheModeStructure;

  /// No description provided for @breatheModeStructureSub.
  ///
  /// In es, this message translates to:
  /// **'+{n} Estructura'**
  String breatheModeStructureSub(int n);

  /// No description provided for @breatheCharges.
  ///
  /// In es, this message translates to:
  /// **'Respirar: {charges} cargas, {progress} de {at} hacia la próxima'**
  String breatheCharges(int charges, int progress, int at);

  /// No description provided for @breatheReady.
  ///
  /// In es, this message translates to:
  /// **'Respirar cargado'**
  String get breatheReady;

  /// No description provided for @invalidNoCounter.
  ///
  /// In es, this message translates to:
  /// **'No tenés un Contragolpe listo'**
  String get invalidNoCounter;

  /// No description provided for @invalidFlowFull.
  ///
  /// In es, this message translates to:
  /// **'Tu Flujo ya está al máximo'**
  String get invalidFlowFull;

  /// No description provided for @counter.
  ///
  /// In es, this message translates to:
  /// **'Contragolpe'**
  String get counter;

  /// No description provided for @counterTitle.
  ///
  /// In es, this message translates to:
  /// **'Contragolpe'**
  String get counterTitle;

  /// No description provided for @counterSub.
  ///
  /// In es, this message translates to:
  /// **'Desviaste: elegí tu respuesta. Si no la usás, se pierde al terminar el turno.'**
  String get counterSub;

  /// No description provided for @counterFree.
  ///
  /// In es, this message translates to:
  /// **'Golpe libre'**
  String get counterFree;

  /// No description provided for @counterFreeSub.
  ///
  /// In es, this message translates to:
  /// **'La próxima carta que juegues no cuesta Aliento'**
  String get counterFreeSub;

  /// No description provided for @counterDraw.
  ///
  /// In es, this message translates to:
  /// **'Leer al rival'**
  String get counterDraw;

  /// No description provided for @counterDrawSub.
  ///
  /// In es, this message translates to:
  /// **'Robás {n} cartas'**
  String counterDrawSub(int n);

  /// No description provided for @counterFlow.
  ///
  /// In es, this message translates to:
  /// **'Tomar el ritmo'**
  String get counterFlow;

  /// No description provided for @counterFlowSub.
  ///
  /// In es, this message translates to:
  /// **'+1 Flujo'**
  String get counterFlowSub;

  /// No description provided for @counterReady.
  ///
  /// In es, this message translates to:
  /// **'¡Contragolpe!'**
  String get counterReady;

  /// No description provided for @counterFreeActive.
  ///
  /// In es, this message translates to:
  /// **'Próxima carta gratis'**
  String get counterFreeActive;

  /// No description provided for @invalidNoTechnique.
  ///
  /// In es, this message translates to:
  /// **'Necesitás el Flujo lleno'**
  String get invalidNoTechnique;

  /// No description provided for @technique.
  ///
  /// In es, this message translates to:
  /// **'Técnica del Camino'**
  String get technique;

  /// No description provided for @techniqueSub.
  ///
  /// In es, this message translates to:
  /// **'Gasta todo tu Flujo en el remate de tu camino.'**
  String get techniqueSub;

  /// No description provided for @techniqueUse.
  ///
  /// In es, this message translates to:
  /// **'Usar la técnica'**
  String get techniqueUse;

  /// No description provided for @techTiger.
  ///
  /// In es, this message translates to:
  /// **'Zarpazo del Tigre'**
  String get techTiger;

  /// No description provided for @techTigerSub.
  ///
  /// In es, this message translates to:
  /// **'Un golpe de {d} de daño y {s} de Estructura'**
  String techTigerSub(int d, int s);

  /// No description provided for @techSnake.
  ///
  /// In es, this message translates to:
  /// **'Mordida en cadena'**
  String get techSnake;

  /// No description provided for @techSnakeSub.
  ///
  /// In es, this message translates to:
  /// **'{n} golpes de {d} de daño y {s} de Estructura cada uno'**
  String techSnakeSub(int n, int d, int s);

  /// No description provided for @techCrane.
  ///
  /// In es, this message translates to:
  /// **'Vuelo de la Grulla'**
  String get techCrane;

  /// No description provided for @techCraneSub.
  ///
  /// In es, this message translates to:
  /// **'Golpe de {d}, +{g} Guardia y robás {n} cartas'**
  String techCraneSub(int d, int g, int n);

  /// No description provided for @invalidRetainTooMany.
  ///
  /// In es, this message translates to:
  /// **'Retenés demasiadas cartas'**
  String get invalidRetainTooMany;

  /// No description provided for @invalidNoDiscard.
  ///
  /// In es, this message translates to:
  /// **'No hay que descartar'**
  String get invalidNoDiscard;

  /// No description provided for @invalidBadTarget.
  ///
  /// In es, this message translates to:
  /// **'A ese no se le puede apuntar'**
  String get invalidBadTarget;

  /// No description provided for @chestTitle.
  ///
  /// In es, this message translates to:
  /// **'El cofre de la sala'**
  String get chestTitle;

  /// No description provided for @invalidMustBreathe.
  ///
  /// In es, this message translates to:
  /// **'Primero elegí qué hacer en la tregua'**
  String get invalidMustBreathe;

  /// No description provided for @invalidNoBreather.
  ///
  /// In es, this message translates to:
  /// **'Ahora no hay tregua'**
  String get invalidNoBreather;

  /// No description provided for @breatherTitle.
  ///
  /// In es, this message translates to:
  /// **'Tregua'**
  String get breatherTitle;

  /// No description provided for @breatherSub.
  ///
  /// In es, this message translates to:
  /// **'Antes de que llegue {name}'**
  String breatherSub(String name);

  /// No description provided for @breatherRest.
  ///
  /// In es, this message translates to:
  /// **'Reponerte'**
  String get breatherRest;

  /// No description provided for @breatherRestHint.
  ///
  /// In es, this message translates to:
  /// **'Recuperás {count} de Vida.'**
  String breatherRestHint(int count);

  /// No description provided for @breatherFocus.
  ///
  /// In es, this message translates to:
  /// **'Concentrarte'**
  String get breatherFocus;

  /// No description provided for @breatherFocusHint.
  ///
  /// In es, this message translates to:
  /// **'Robás {draw} cartas y sumás {breath} de aliento.'**
  String breatherFocusHint(int draw, int breath);

  /// No description provided for @breatherFist.
  ///
  /// In es, this message translates to:
  /// **'Afilar los puños'**
  String get breatherFist;

  /// No description provided for @breatherFistHint.
  ///
  /// In es, this message translates to:
  /// **'+{count} al daño de tus puños en este combate.'**
  String breatherFistHint(int count);

  /// No description provided for @partOfForm.
  ///
  /// In es, this message translates to:
  /// **'Parte de una forma'**
  String get partOfForm;

  /// No description provided for @tutStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar entrenamiento'**
  String get tutStart;

  /// No description provided for @tutSkipToRun.
  ///
  /// In es, this message translates to:
  /// **'Ya sé jugar: nueva run'**
  String get tutSkipToRun;

  /// No description provided for @tutReplay.
  ///
  /// In es, this message translates to:
  /// **'Repetir entrenamiento'**
  String get tutReplay;

  /// No description provided for @tutSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltear'**
  String get tutSkip;

  /// No description provided for @tutNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get tutNext;

  /// No description provided for @tutMaster.
  ///
  /// In es, this message translates to:
  /// **'Maestro'**
  String get tutMaster;

  /// No description provided for @tutGo.
  ///
  /// In es, this message translates to:
  /// **'¡Vamos!'**
  String get tutGo;

  /// No description provided for @tutClimb.
  ///
  /// In es, this message translates to:
  /// **'Empezar la subida'**
  String get tutClimb;

  /// No description provided for @tutHome.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio'**
  String get tutHome;

  /// No description provided for @tutWelcome.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido al patio de la escuela del Dragón Dormido. Antes de subir la montaña vas a practicar con el muñeco de madera. Yo te guío.'**
  String get tutWelcome;

  /// No description provided for @tutIntent.
  ///
  /// In es, this message translates to:
  /// **'Este globo es lo que el muñeco va a hacer en su turno: un golpe ALTO (flecha arriba) de 4 de daño y 2 a tu Estructura (E). El enemigo siempre avisa antes de actuar.'**
  String get tutIntent;

  /// No description provided for @tutEnemy.
  ///
  /// In es, this message translates to:
  /// **'Su Vida (roja) y su Estructura (violeta). Llevá la Vida a 0 para ganar. Si le vaciás la Estructura, queda Desequilibrado: pierde su acción y recibe el doble de daño.'**
  String get tutEnemy;

  /// No description provided for @tutPlayer.
  ///
  /// In es, this message translates to:
  /// **'Este sos vos: tu Vida, tu Estructura, tu postura actual (Caballo) y tu Guardia, el escudo de la derecha.'**
  String get tutPlayer;

  /// No description provided for @tutHand.
  ///
  /// In es, this message translates to:
  /// **'Tu mano. El número de arriba a la izquierda de cada carta es su costo en Aliento. Tenés 3 por turno y lo que no gastes se pierde. Mantené apretada una carta para leerla; las palabras subrayadas se tocan.'**
  String get tutHand;

  /// No description provided for @tutPlayFist.
  ///
  /// In es, this message translates to:
  /// **'Tocá Puñetazo a fondo una vez para ver qué hace y otra vez para jugarla.'**
  String get tutPlayFist;

  /// No description provided for @tutDefend.
  ///
  /// In es, this message translates to:
  /// **'Ahora defendete. El muñeco va a pegar ALTO y Paso atrás da Guardia alta. Si la altura coincide y la Guardia alcanza, desviás el golpe. Jugala con dos toques.'**
  String get tutDefend;

  /// No description provided for @tutKick.
  ///
  /// In es, this message translates to:
  /// **'Quedaste en postura Vacía, donde las patadas cuestan 1 menos: Patada látigo ahora es gratis. Jugala.'**
  String get tutKick;

  /// No description provided for @tutForms.
  ///
  /// In es, this message translates to:
  /// **'Puñetazo a fondo y Patada látigo son los dos primeros pasos del Pequeño Puño Rojo. Si completás una forma en orden, se desata un golpe grande. Las defensas no la interrumpen.'**
  String get tutForms;

  /// No description provided for @tutEndTurn.
  ///
  /// In es, this message translates to:
  /// **'Tu Guardia está lista. Terminá el turno y mirá qué pasa.'**
  String get tutEndTurn;

  /// No description provided for @tutDeflect.
  ///
  /// In es, this message translates to:
  /// **'¡Desvío! No recibiste daño, el muñeco perdió Estructura y quedó Desequilibrado: pierde su acción y recibe el doble. Además, el desvío te da Aliento extra para este turno.'**
  String get tutDeflect;

  /// No description provided for @tutActions.
  ///
  /// In es, this message translates to:
  /// **'Dos ayudas: Paso en T te cambia de postura por 1 de Aliento, una vez por turno. Respirar se carga al desviar, al cerrar una forma o al terminar el turno con Aliento sin gastar; al usarlo elegís: cambiar la mano, recuperar Aliento o recuperar Estructura.'**
  String get tutActions;

  /// No description provided for @tutFree.
  ///
  /// In es, this message translates to:
  /// **'Ahora rematalo vos. Mientras esté Desequilibrado, cada golpe cuenta doble.'**
  String get tutFree;

  /// No description provided for @tutDone.
  ///
  /// In es, this message translates to:
  /// **'¡Bien hecho! En la montaña, después de cada combate sumás una carta a tu mazo. La Vida no se recupera sola, solo en la fuente. A mitad de camino, el Santuario te ofrece dos caminos. Y mirá siempre el globo antes de jugar.'**
  String get tutDone;

  /// No description provided for @blocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado'**
  String get blocked;

  /// No description provided for @yourTurn.
  ///
  /// In es, this message translates to:
  /// **'Tu turno'**
  String get yourTurn;

  /// No description provided for @endSummaryWon.
  ///
  /// In es, this message translates to:
  /// **'{turns, plural, =1{En 1 turno} other{En {turns} turnos}} · Vida {hp}/{maxHp}'**
  String endSummaryWon(int turns, int hp, int maxHp);

  /// No description provided for @endSummaryLost.
  ///
  /// In es, this message translates to:
  /// **'{name} resistió con {hp} de Vida'**
  String endSummaryLost(String name, int hp);

  /// No description provided for @fightStart.
  ///
  /// In es, this message translates to:
  /// **'¡En guardia!'**
  String get fightStart;

  /// No description provided for @soundEffects.
  ///
  /// In es, this message translates to:
  /// **'Efectos'**
  String get soundEffects;

  /// No description provided for @ambience.
  ///
  /// In es, this message translates to:
  /// **'Ambiente'**
  String get ambience;

  /// No description provided for @music.
  ///
  /// In es, this message translates to:
  /// **'Música'**
  String get music;

  /// No description provided for @options.
  ///
  /// In es, this message translates to:
  /// **'Opciones'**
  String get options;

  /// No description provided for @vibration.
  ///
  /// In es, this message translates to:
  /// **'Vibración'**
  String get vibration;

  /// No description provided for @motionTitle.
  ///
  /// In es, this message translates to:
  /// **'Movimiento'**
  String get motionTitle;

  /// No description provided for @motionSystem.
  ///
  /// In es, this message translates to:
  /// **'Como el sistema'**
  String get motionSystem;

  /// No description provided for @motionFull.
  ///
  /// In es, this message translates to:
  /// **'Completo'**
  String get motionFull;

  /// No description provided for @motionReduced.
  ///
  /// In es, this message translates to:
  /// **'Reducido'**
  String get motionReduced;

  /// No description provided for @motionHint.
  ///
  /// In es, this message translates to:
  /// **'Reducido quita sacudidas, partículas, transiciones especiales y animaciones en bucle.'**
  String get motionHint;

  /// No description provided for @menuLearn.
  ///
  /// In es, this message translates to:
  /// **'Aprender a jugar'**
  String get menuLearn;

  /// No description provided for @menuLearnProgress.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} lecciones'**
  String menuLearnProgress(int done, int total);

  /// No description provided for @menuStartHere.
  ///
  /// In es, this message translates to:
  /// **'Empezá acá'**
  String get menuStartHere;

  /// No description provided for @difficultyTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo querés subir?'**
  String get difficultyTitle;

  /// No description provided for @difficultySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Queda fija para esta partida. Para jugar otra, usá otra partida.'**
  String get difficultySubtitle;

  /// No description provided for @difficultyEasy.
  ///
  /// In es, this message translates to:
  /// **'Fácil'**
  String get difficultyEasy;

  /// No description provided for @difficultyNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get difficultyNormal;

  /// No description provided for @difficultyHard.
  ///
  /// In es, this message translates to:
  /// **'Difícil'**
  String get difficultyHard;

  /// No description provided for @difficultyShifu.
  ///
  /// In es, this message translates to:
  /// **'Shifu'**
  String get difficultyShifu;

  /// No description provided for @difficultyEasyDesc.
  ///
  /// In es, this message translates to:
  /// **'Para conocer la montaña sin apuro. Más Vida y rivales más blandos.'**
  String get difficultyEasyDesc;

  /// No description provided for @difficultyNormalDesc.
  ///
  /// In es, this message translates to:
  /// **'La subida tal como fue pensada.'**
  String get difficultyNormalDesc;

  /// No description provided for @difficultyHardDesc.
  ///
  /// In es, this message translates to:
  /// **'Rivales más duros y una fuente que cura menos.'**
  String get difficultyHardDesc;

  /// No description provided for @difficultyShifuDesc.
  ///
  /// In es, this message translates to:
  /// **'Para maestros: menos Vida y cada error se paga.'**
  String get difficultyShifuDesc;

  /// No description provided for @difficultyLocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueada'**
  String get difficultyLocked;

  /// No description provided for @difficultyShifuLocked.
  ///
  /// In es, this message translates to:
  /// **'Se desbloquea al ganar una subida en Difícil.'**
  String get difficultyShifuLocked;

  /// No description provided for @difficultyStats.
  ///
  /// In es, this message translates to:
  /// **'Vida {hp} · Fuente +{heal} · Rivales {enemy}%'**
  String difficultyStats(int hp, int heal, int enemy);

  /// No description provided for @scales.
  ///
  /// In es, this message translates to:
  /// **'Escamas {count} · −{count} por golpe'**
  String scales(int count);

  /// No description provided for @scaleShed.
  ///
  /// In es, this message translates to:
  /// **'¡Escama arrancada!'**
  String get scaleShed;

  /// No description provided for @scalesRegrown.
  ///
  /// In es, this message translates to:
  /// **'¡Le crecen escamas!'**
  String get scalesRegrown;

  /// No description provided for @scalesNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora tiene {count}'**
  String scalesNow(int count);

  /// No description provided for @scalesLeft.
  ///
  /// In es, this message translates to:
  /// **'Le quedan {count}'**
  String scalesLeft(int count);

  /// No description provided for @menuClimb.
  ///
  /// In es, this message translates to:
  /// **'La subida'**
  String get menuClimb;

  /// No description provided for @menuClimbSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Montaña de las Mil Nubes'**
  String get menuClimbSubtitle;

  /// No description provided for @menuReplaceRunTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Empezar una subida nueva?'**
  String get menuReplaceRunTitle;

  /// No description provided for @menuReplaceRunBody.
  ///
  /// In es, this message translates to:
  /// **'Tenés una subida guardada. Si empezás otra, se pierde.'**
  String get menuReplaceRunBody;

  /// No description provided for @menuReplaceRunOk.
  ///
  /// In es, this message translates to:
  /// **'Empezar de nuevo'**
  String get menuReplaceRunOk;

  /// No description provided for @cancelAction.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelAction;

  /// No description provided for @lessonsTitle.
  ///
  /// In es, this message translates to:
  /// **'Aprender a jugar'**
  String get lessonsTitle;

  /// No description provided for @lessonsIntro.
  ///
  /// In es, this message translates to:
  /// **'Lecciones cortas con el maestro. Cada una se habilita al terminar la anterior y podés repetirlas cuando quieras.'**
  String get lessonsIntro;

  /// No description provided for @lessonLocked.
  ///
  /// In es, this message translates to:
  /// **'Completá la lección anterior'**
  String get lessonLocked;

  /// No description provided for @lessonMinutes.
  ///
  /// In es, this message translates to:
  /// **'{n} min'**
  String lessonMinutes(int n);

  /// No description provided for @lessonNumber.
  ///
  /// In es, this message translates to:
  /// **'Lección {n}'**
  String lessonNumber(int n);

  /// No description provided for @lessonDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Lección completa'**
  String get lessonDoneTitle;

  /// No description provided for @lessonNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente lección'**
  String get lessonNext;

  /// No description provided for @lessonBackToList.
  ///
  /// In es, this message translates to:
  /// **'Volver a las lecciones'**
  String get lessonBackToList;

  /// No description provided for @lessonRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get lessonRetry;

  /// No description provided for @lessonLostHint.
  ///
  /// In es, this message translates to:
  /// **'No pasa nada: es práctica. Probá de nuevo.'**
  String get lessonLostHint;

  /// No description provided for @lessonAllDone.
  ///
  /// In es, this message translates to:
  /// **'¡Terminaste el entrenamiento! Ya podés subir la montaña.'**
  String get lessonAllDone;

  /// No description provided for @lesStrikeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu primer golpe'**
  String get lesStrikeTitle;

  /// No description provided for @lesStrikeBlurb.
  ///
  /// In es, this message translates to:
  /// **'La pantalla, las cartas, el Aliento y cómo atacar.'**
  String get lesStrikeBlurb;

  /// No description provided for @lesStrikeDone.
  ///
  /// In es, this message translates to:
  /// **'Aprendiste a leer una carta, a usar tu Aliento y a atacar.'**
  String get lesStrikeDone;

  /// No description provided for @lesDefendTitle.
  ///
  /// In es, this message translates to:
  /// **'El rival avisa'**
  String get lesDefendTitle;

  /// No description provided for @lesDefendBlurb.
  ///
  /// In es, this message translates to:
  /// **'Leer el globo del rival, la Guardia, las alturas y el desvío.'**
  String get lesDefendBlurb;

  /// No description provided for @lesDefendDone.
  ///
  /// In es, this message translates to:
  /// **'Aprendiste a leer al rival y a defenderte a la altura justa.'**
  String get lesDefendDone;

  /// No description provided for @lesStancesTitle.
  ///
  /// In es, this message translates to:
  /// **'Posturas'**
  String get lesStancesTitle;

  /// No description provided for @lesStancesBlurb.
  ///
  /// In es, this message translates to:
  /// **'Caballo, Arco y Vacía: preparar la postura antes de pegar.'**
  String get lesStancesBlurb;

  /// No description provided for @lesStancesDone.
  ///
  /// In es, this message translates to:
  /// **'Aprendiste a preparar tu postura antes de pegar.'**
  String get lesStancesDone;

  /// No description provided for @lesStructureTitle.
  ///
  /// In es, this message translates to:
  /// **'Estructura'**
  String get lesStructureTitle;

  /// No description provided for @lesStructureBlurb.
  ///
  /// In es, this message translates to:
  /// **'Desequilibrar al rival y cuidar tu propio equilibrio.'**
  String get lesStructureBlurb;

  /// No description provided for @lesStructureDone.
  ///
  /// In es, this message translates to:
  /// **'Aprendiste a desequilibrar al rival para pegarle el doble.'**
  String get lesStructureDone;

  /// No description provided for @lesFormsTitle.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get lesFormsTitle;

  /// No description provided for @lesFormsBlurb.
  ///
  /// In es, this message translates to:
  /// **'Encadenar pasos para un golpe extra, y Respirar.'**
  String get lesFormsBlurb;

  /// No description provided for @lesFormsDone.
  ///
  /// In es, this message translates to:
  /// **'Aprendiste a completar una forma y a usar Respirar.'**
  String get lesFormsDone;

  /// No description provided for @lesClimbTitle.
  ///
  /// In es, this message translates to:
  /// **'La subida'**
  String get lesClimbTitle;

  /// No description provided for @lesClimbBlurb.
  ///
  /// In es, this message translates to:
  /// **'El sendero, las puertas, los premios, la fuente y los caminos.'**
  String get lesClimbBlurb;

  /// No description provided for @pauseTitle.
  ///
  /// In es, this message translates to:
  /// **'Pausa'**
  String get pauseTitle;

  /// No description provided for @pauseResume.
  ///
  /// In es, this message translates to:
  /// **'Seguir peleando'**
  String get pauseResume;

  /// No description provided for @pauseHowTo.
  ///
  /// In es, this message translates to:
  /// **'Cómo se juega'**
  String get pauseHowTo;

  /// No description provided for @pauseToMenu.
  ///
  /// In es, this message translates to:
  /// **'Volver al menú'**
  String get pauseToMenu;

  /// No description provided for @pauseToMenuHint.
  ///
  /// In es, this message translates to:
  /// **'La subida queda guardada: con \"Continuar\" volvés a las puertas, antes de este combate.'**
  String get pauseToMenuHint;

  /// No description provided for @pauseRestartLesson.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar lección'**
  String get pauseRestartLesson;

  /// No description provided for @pauseExitLesson.
  ///
  /// In es, this message translates to:
  /// **'Salir a las lecciones'**
  String get pauseExitLesson;

  /// No description provided for @mapHome.
  ///
  /// In es, this message translates to:
  /// **'Menú principal'**
  String get mapHome;

  /// No description provided for @mapMore.
  ///
  /// In es, this message translates to:
  /// **'Más opciones'**
  String get mapMore;

  /// No description provided for @abandonConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Abandonar la subida?'**
  String get abandonConfirmTitle;

  /// No description provided for @abandonConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se pierde todo el progreso de esta subida.'**
  String get abandonConfirmBody;

  /// No description provided for @illCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo se lee una carta'**
  String get illCardTitle;

  /// No description provided for @illCost.
  ///
  /// In es, this message translates to:
  /// **'Costo en Aliento'**
  String get illCost;

  /// No description provided for @illType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get illType;

  /// No description provided for @illName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get illName;

  /// No description provided for @illStatsDamage.
  ///
  /// In es, this message translates to:
  /// **'daño a la Vida'**
  String get illStatsDamage;

  /// No description provided for @illStatsStructure.
  ///
  /// In es, this message translates to:
  /// **'daño a la Estructura'**
  String get illStatsStructure;

  /// No description provided for @nodeCombat.
  ///
  /// In es, this message translates to:
  /// **'Combate'**
  String get nodeCombat;

  /// No description provided for @illStance.
  ///
  /// In es, this message translates to:
  /// **'Postura en la que te deja, después de actuar'**
  String get illStance;

  /// No description provided for @illGuard.
  ///
  /// In es, this message translates to:
  /// **'Guardia y su altura'**
  String get illGuard;

  /// No description provided for @illIntentTitle.
  ///
  /// In es, this message translates to:
  /// **'El globo del rival'**
  String get illIntentTitle;

  /// No description provided for @illIntentAttack.
  ///
  /// In es, this message translates to:
  /// **'Ataque: la flecha es la altura, el número el daño y E el daño a tu Estructura.'**
  String get illIntentAttack;

  /// No description provided for @illIntentGuard.
  ///
  /// In es, this message translates to:
  /// **'Se cubre: gana Guardia contra tus próximos golpes.'**
  String get illIntentGuard;

  /// No description provided for @illIntentCharge.
  ///
  /// In es, this message translates to:
  /// **'Carga: junta fuerza, su próximo golpe pega más.'**
  String get illIntentCharge;

  /// No description provided for @illIntentDiscard.
  ///
  /// In es, this message translates to:
  /// **'Chillido: te hace descartar cartas.'**
  String get illIntentDiscard;

  /// No description provided for @illHeightsTitle.
  ///
  /// In es, this message translates to:
  /// **'Alturas'**
  String get illHeightsTitle;

  /// No description provided for @illHeightsSame.
  ///
  /// In es, this message translates to:
  /// **'Misma altura: la Guardia absorbe todo. Si alcanza, desviás el golpe (化).'**
  String get illHeightsSame;

  /// No description provided for @illHeightsOther.
  ///
  /// In es, this message translates to:
  /// **'Otra altura: la Guardia absorbe solo la mitad.'**
  String get illHeightsOther;

  /// No description provided for @illHigh.
  ///
  /// In es, this message translates to:
  /// **'Alto'**
  String get illHigh;

  /// No description provided for @illMid.
  ///
  /// In es, this message translates to:
  /// **'Medio'**
  String get illMid;

  /// No description provided for @illLow.
  ///
  /// In es, this message translates to:
  /// **'Bajo'**
  String get illLow;

  /// No description provided for @illStancesTitle.
  ///
  /// In es, this message translates to:
  /// **'Posturas'**
  String get illStancesTitle;

  /// No description provided for @illStanceMabuPro.
  ///
  /// In es, this message translates to:
  /// **'Puños y palmas +2. Recibís la mitad de daño a la Estructura.'**
  String get illStanceMabuPro;

  /// No description provided for @illStanceMabuCon.
  ///
  /// In es, this message translates to:
  /// **'Las patadas cuestan 1 más.'**
  String get illStanceMabuCon;

  /// No description provided for @illStanceGongbuPro.
  ///
  /// In es, this message translates to:
  /// **'Puños +3 de daño y +1 de Estructura.'**
  String get illStanceGongbuPro;

  /// No description provided for @illStanceGongbuCon.
  ///
  /// In es, this message translates to:
  /// **'Recibís 2 más de daño a la Estructura.'**
  String get illStanceGongbuCon;

  /// No description provided for @illStanceXubuPro.
  ///
  /// In es, this message translates to:
  /// **'Patadas: cuestan 1 menos y pegan +2. Desviar da +1 Aliento extra.'**
  String get illStanceXubuPro;

  /// No description provided for @illStanceXubuCon.
  ///
  /// In es, this message translates to:
  /// **'Las defensas dan 2 menos de Guardia.'**
  String get illStanceXubuCon;

  /// No description provided for @illTurnTitle.
  ///
  /// In es, this message translates to:
  /// **'Orden de un turno'**
  String get illTurnTitle;

  /// No description provided for @illTurn1.
  ///
  /// In es, this message translates to:
  /// **'Tu Guardia vuelve a 0, robás cartas y recuperás el Aliento.'**
  String get illTurn1;

  /// No description provided for @illTurn2.
  ///
  /// In es, this message translates to:
  /// **'Jugás cartas: tocá una para ver qué hace y otra vez para jugarla.'**
  String get illTurn2;

  /// No description provided for @illTurn3.
  ///
  /// In es, this message translates to:
  /// **'Terminás el turno: las cartas que quedan se descartan.'**
  String get illTurn3;

  /// No description provided for @illTurn4.
  ///
  /// In es, this message translates to:
  /// **'El rival hace lo que anunció en su globo y anuncia lo próximo.'**
  String get illTurn4;

  /// No description provided for @illBrokenTitle.
  ///
  /// In es, this message translates to:
  /// **'Desequilibrado'**
  String get illBrokenTitle;

  /// No description provided for @illBroken.
  ///
  /// In es, this message translates to:
  /// **'Si la Estructura del rival llega a 0, pierde su próxima acción y recibe el doble de daño hasta el final de tu próximo turno. Si te pasa a vos, empezás el turno siguiente con 2 de Aliento menos.'**
  String get illBroken;

  /// No description provided for @illFormsTitle.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get illFormsTitle;

  /// No description provided for @illForms.
  ///
  /// In es, this message translates to:
  /// **'Secuencias fijas de cartas. Si las jugás en orden, el último paso dispara el efecto de la forma (un golpe, Aliento, curación…). Un ataque fuera de orden la interrumpe; las defensas y técnicas no. En la subida se aprenden como recompensa.'**
  String get illForms;

  /// No description provided for @lesStrike1.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido. Esto es un combate por turnos: vos sos el de la izquierda y el muñeco de madera es tu rival. En tu turno jugás cartas; después el rival hace lo suyo. Te voy a explicar todo, paso a paso.'**
  String get lesStrike1;

  /// No description provided for @lesStrike2.
  ///
  /// In es, this message translates to:
  /// **'Esto sos vos. La barra verde es tu Vida: si llega a 0, perdés. La violeta es tu Estructura, tu equilibrio: más adelante vas a ver para qué sirve.'**
  String get lesStrike2;

  /// No description provided for @lesStrike3.
  ///
  /// In es, this message translates to:
  /// **'Este es el rival: su nombre, su Vida (roja) y su Estructura (violeta). Para ganar, llevá su Vida a 0.'**
  String get lesStrike3;

  /// No description provided for @lesStrike4.
  ///
  /// In es, this message translates to:
  /// **'Estas son tus cartas: tu mano. Cada turno robás 5 cartas nuevas de tu mazo.'**
  String get lesStrike4;

  /// No description provided for @lesStrike5.
  ///
  /// In es, this message translates to:
  /// **'Así se lee una carta. Arriba a la izquierda, lo que cuesta; a la derecha, su tipo. En el centro, el nombre en español con el dibujo del movimiento (o su nombre chino). Abajo, lo que hace: el rayo rojo es el daño a la Vida y el hexágono violeta, el daño a la Estructura. Si dice → y una postura, te deja en esa postura después de actuar.'**
  String get lesStrike5;

  /// No description provided for @lesStrike6.
  ///
  /// In es, this message translates to:
  /// **'Estos puntos son tu Aliento, la energía del turno. Tenés 3 y cada carta cuesta lo que dice su círculo. Lo que no gastes se pierde al terminar el turno.'**
  String get lesStrike6;

  /// No description provided for @lesStrike7.
  ///
  /// In es, this message translates to:
  /// **'Tocá Puñetazo firme UNA sola vez.'**
  String get lesStrike7;

  /// No description provided for @lesStrike8.
  ///
  /// In es, this message translates to:
  /// **'Esta es la vista previa: muestra exactamente lo que va a pasar, con todos los bonus ya sumados. Para jugar la carta, tocala otra vez.'**
  String get lesStrike8;

  /// No description provided for @lesStrike9.
  ///
  /// In es, this message translates to:
  /// **'¡Golpe! Le sacaste 7 de Vida (5 de la carta + 2 por estar en postura Caballo) y 2 de Estructura. Mirá cómo bajaron sus barras. Tu Aliento bajó de 3 a 2.'**
  String get lesStrike9;

  /// No description provided for @lesStrike10.
  ///
  /// In es, this message translates to:
  /// **'Ahora Empujón de palma: hace poco daño pero le saca mucha Estructura. Tocala dos veces.'**
  String get lesStrike10;

  /// No description provided for @lesStrike11.
  ///
  /// In es, this message translates to:
  /// **'Te queda 1 de Aliento: jugá el otro Puñetazo firme.'**
  String get lesStrike11;

  /// No description provided for @lesStrike12.
  ///
  /// In es, this message translates to:
  /// **'Te quedaste sin Aliento. Las cartas que no podés pagar se ven apagadas: Patada látigo cuesta 2 en postura Caballo. Las que no jugaste se descartan al terminar el turno.'**
  String get lesStrike12;

  /// No description provided for @lesStrike13.
  ///
  /// In es, this message translates to:
  /// **'Antes de terminar, mirá este globo: es lo que el rival va a hacer en su turno. La flecha → es la altura (MEDIA), 5 es el daño a tu Vida y E 2 el daño a tu Estructura. El rival siempre avisa antes de actuar.'**
  String get lesStrike13;

  /// No description provided for @lesStrike14.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tenés defensas, así que te va a pegar. Tocá Terminar turno y mirá.'**
  String get lesStrike14;

  /// No description provided for @lesStrike15.
  ///
  /// In es, this message translates to:
  /// **'Te pegó: el número rojo fue el daño a tu Vida, 5. Tu Estructura bajó solo 1 porque en Caballo recibís la mitad. En la próxima lección aprendés a defenderte.'**
  String get lesStrike15;

  /// No description provided for @lesStrike16.
  ///
  /// In es, this message translates to:
  /// **'Empezó tu turno 2: robaste 5 cartas nuevas y tu Aliento volvió a 3. Así empieza cada turno.'**
  String get lesStrike16;

  /// No description provided for @lesStrike17.
  ///
  /// In es, this message translates to:
  /// **'Al muñeco le quedan 10 de Vida. Rematalo vos: elegí las cartas que quieras.'**
  String get lesStrike17;

  /// No description provided for @lesDefend1.
  ///
  /// In es, this message translates to:
  /// **'Lo más importante del juego: leer el globo del rival. La flecha es la ALTURA del golpe: ↑ alto, → medio, ↓ bajo. El número es el daño y E el daño a tu Estructura.'**
  String get lesDefend1;

  /// No description provided for @lesDefend2.
  ///
  /// In es, this message translates to:
  /// **'Las cartas de Defensa te dan Guardia: un escudo que absorbe el golpe del rival. Cada defensa protege una ALTURA. El muñeco va a pegar ALTO, y Bloqueo alto protege arriba con 9 de Guardia.'**
  String get lesDefend2;

  /// No description provided for @lesDefend3.
  ///
  /// In es, this message translates to:
  /// **'Jugala: dos toques.'**
  String get lesDefend3;

  /// No description provided for @lesDefend4.
  ///
  /// In es, this message translates to:
  /// **'Esta es tu Guardia: 9, alta. Si el golpe llega a la misma altura y tu Guardia alcanza para cubrirlo, lo DESVIÁS (化): no recibís nada, el rival pierde 3 de Estructura y ganás 1 de Aliento para tu próximo turno.'**
  String get lesDefend4;

  /// No description provided for @lesDefend5.
  ///
  /// In es, this message translates to:
  /// **'Con el Aliento que te queda, pegale: Puñetazo firme.'**
  String get lesDefend5;

  /// No description provided for @lesDefend6.
  ///
  /// In es, this message translates to:
  /// **'Terminá el turno y mirá.'**
  String get lesDefend6;

  /// No description provided for @lesDefend7.
  ///
  /// In es, this message translates to:
  /// **'¡Desvío! No recibiste daño y su Estructura bajó 3. Esto es pelear bien: mirar el globo y responder a la altura justa.'**
  String get lesDefend7;

  /// No description provided for @lesDefend8.
  ///
  /// In es, this message translates to:
  /// **'Tu Guardia volvió a 0: dura solo el turno del rival, así que hay que defenderse cada turno. Y fijate que tenés 4 de Aliento: +1 por el desvío.'**
  String get lesDefend8;

  /// No description provided for @lesDefend9.
  ///
  /// In es, this message translates to:
  /// **'Ahora viene MEDIO (→) con 6 de daño, y la única defensa que tenés es BAJA.'**
  String get lesDefend9;

  /// No description provided for @lesDefend10.
  ///
  /// In es, this message translates to:
  /// **'Jugá Bloqueo bajo igual, para ver qué pasa con la altura equivocada.'**
  String get lesDefend10;

  /// No description provided for @lesDefend11.
  ///
  /// In es, this message translates to:
  /// **'Terminá el turno.'**
  String get lesDefend11;

  /// No description provided for @lesDefend12.
  ///
  /// In es, this message translates to:
  /// **'Altura equivocada: la Guardia absorbió solo la mitad y recibiste 3 de daño. La altura importa tanto como el número.'**
  String get lesDefend12;

  /// No description provided for @lesDefend13.
  ///
  /// In es, this message translates to:
  /// **'Cada rival tiene una regla propia. Tocá el nombre del rival cuando quieras leerla.'**
  String get lesDefend13;

  /// No description provided for @lesDefend14.
  ///
  /// In es, this message translates to:
  /// **'Ahora viene BAJO (↓) y tenés Bloqueo bajo. Defendete bien y rematalo.'**
  String get lesDefend14;

  /// No description provided for @lesStances1.
  ///
  /// In es, this message translates to:
  /// **'Siempre estás en una de tres posturas: Caballo 马步, Arco 弓步 o Vacía 虚步. Ahora estás en Caballo. La postura en la que ESTÁS cambia cuánto pegan y cuánto cuestan tus cartas.'**
  String get lesStances1;

  /// No description provided for @lesStances2.
  ///
  /// In es, this message translates to:
  /// **'Esto da cada postura. Lo podés volver a ver cuando quieras desde la pausa, en \"Cómo se juega\".'**
  String get lesStances2;

  /// No description provided for @lesStances3.
  ///
  /// In es, this message translates to:
  /// **'Tocá Puñetazo a fondo una vez y mirá la vista previa.'**
  String get lesStances3;

  /// No description provided for @lesStances4.
  ///
  /// In es, this message translates to:
  /// **'Fijate el daño: 8 con un ▲ verde. La carta base hace 6, pero pegás desde Caballo, que suma +2 a los puños: el ▲ marca lo que te suma la postura y arriba dice \"+2 daño por Mǎbù\". Si una postura te resta, vas a ver un ▼ rojo. Lo de abajo, → Arco, es la postura en la que te deja DESPUÉS de pegar. Jugala.'**
  String get lesStances4;

  /// No description provided for @lesStances5.
  ///
  /// In es, this message translates to:
  /// **'Ahora estás en Arco: los puños pegan +3 y sacan +1 de Estructura. Esa ventaja no la usó la carta que te trajo: la aprovecha la PRÓXIMA.'**
  String get lesStances5;

  /// No description provided for @lesStances6.
  ///
  /// In es, this message translates to:
  /// **'Mirá Puñetazo firme: antes marcaba 7 de daño y 2 de Estructura; ahora, 8 y 3. Los números de tus cartas siempre muestran lo que pegan desde la postura en la que estás. Pega desde Arco y después te deja en Caballo. Jugalo.'**
  String get lesStances6;

  /// No description provided for @lesStances7.
  ///
  /// In es, this message translates to:
  /// **'Ese es el truco: una carta con → te prepara la siguiente. Antes de jugar, pensá el orden: primero la que te deja en la postura que la otra aprovecha.'**
  String get lesStances7;

  /// No description provided for @lesStances8.
  ///
  /// In es, this message translates to:
  /// **'Si ninguna carta te deja en la postura que necesitás, Paso en T te cambia YA, por 1 de Aliento, una vez por turno. Las patadas rinden en Vacía: tocalo y elegí Vacía.'**
  String get lesStances8;

  /// No description provided for @lesStances9.
  ///
  /// In es, this message translates to:
  /// **'En Vacía las patadas cuestan 1 menos y pegan +2: Patada látigo ahora cuesta 0 (el costo se pone verde) y hace 7 ▲. Jugala.'**
  String get lesStances9;

  /// No description provided for @lesStances10.
  ///
  /// In es, this message translates to:
  /// **'Terminá el combate como quieras. Antes de cada carta, mirá en qué postura estás y en cuál te deja.'**
  String get lesStances10;

  /// No description provided for @lesStructure1.
  ///
  /// In es, this message translates to:
  /// **'Este muñeco tiene poca Estructura: 8. Cada ataque tiene dos números: el rayo rojo es el daño a la Vida y el hexágono violeta, el daño a la Estructura. Si la Estructura del rival llega a 0, queda DESEQUILIBRADO.'**
  String get lesStructure1;

  /// No description provided for @lesStructure2.
  ///
  /// In es, this message translates to:
  /// **'Empujón de palma casi no hace daño, pero saca 4 de Estructura. Jugalo.'**
  String get lesStructure2;

  /// No description provided for @lesStructure3.
  ///
  /// In es, this message translates to:
  /// **'Otra vez: le quedan 4.'**
  String get lesStructure3;

  /// No description provided for @lesStructure4.
  ///
  /// In es, this message translates to:
  /// **'¡Desequilibrado! Mirá las estrellas. Pierde la acción que había anunciado y recibe el DOBLE de daño hasta el final de tu próximo turno.'**
  String get lesStructure4;

  /// No description provided for @lesStructure5.
  ///
  /// In es, this message translates to:
  /// **'Aprovechá: Puñetazo firme. En la vista previa el daño ya sale doble.'**
  String get lesStructure5;

  /// No description provided for @lesStructure6.
  ///
  /// In es, this message translates to:
  /// **'Su globo decía que se iba a cubrir (la Guardia del rival absorbe el daño a la Vida de tus golpes, pero no la Estructura). Ahora está apagado: esa acción la pierde.'**
  String get lesStructure6;

  /// No description provided for @lesStructure7.
  ///
  /// In es, this message translates to:
  /// **'Vos también tenés Estructura. Si el rival te la vacía, empezás tu próximo turno con 2 de Aliento menos. Defenderte bien la protege.'**
  String get lesStructure7;

  /// No description provided for @lesStructure8.
  ///
  /// In es, this message translates to:
  /// **'Terminá el turno.'**
  String get lesStructure8;

  /// No description provided for @lesStructure9.
  ///
  /// In es, this message translates to:
  /// **'Perdió su acción. Ahora anuncia Carga (el ícono del rayo): en su turno no te ataca, junta fuerza y su próximo golpe hará 4 más. Cuando veas una carga, preparate.'**
  String get lesStructure9;

  /// No description provided for @lesStructure10.
  ///
  /// In es, this message translates to:
  /// **'Sigue desequilibrado todo este turno: tus golpes cuentan doble. Terminalo.'**
  String get lesStructure10;

  /// No description provided for @lesForms1.
  ///
  /// In es, this message translates to:
  /// **'Una forma (套路) es una secuencia fija de cartas. Si las jugás en orden, al completar el último paso se suma un golpe extra. Esta es el Pequeño Puño Rojo: Puñetazo a fondo → Patada látigo → Bloqueo y contragolpe → Paso atrás.'**
  String get lesForms1;

  /// No description provided for @lesForms2.
  ///
  /// In es, this message translates to:
  /// **'Primer paso: Puñetazo a fondo.'**
  String get lesForms2;

  /// No description provided for @lesForms3.
  ///
  /// In es, this message translates to:
  /// **'Segundo paso: Patada látigo.'**
  String get lesForms3;

  /// No description provided for @lesForms4.
  ///
  /// In es, this message translates to:
  /// **'Dos pasos marcados. El progreso no se pierde al terminar el turno: la forma te espera.'**
  String get lesForms4;

  /// No description provided for @lesForms5.
  ///
  /// In es, this message translates to:
  /// **'Tocá Empujón de palma UNA vez, sin jugarla.'**
  String get lesForms5;

  /// No description provided for @lesForms6.
  ///
  /// In es, this message translates to:
  /// **'Mirá el triángulo de aviso: un ataque (puño, palma o patada) que no es el próximo paso INTERRUMPE la forma y hay que empezar de nuevo. Las defensas y las técnicas nunca la interrumpen.'**
  String get lesForms6;

  /// No description provided for @lesForms7.
  ///
  /// In es, this message translates to:
  /// **'El tercer paso cuesta 2 y te queda 1 de Aliento. Terminá el turno: la forma te espera.'**
  String get lesForms7;

  /// No description provided for @lesForms8.
  ///
  /// In es, this message translates to:
  /// **'Tercer paso: Bloqueo y contragolpe, una defensa que además pega.'**
  String get lesForms8;

  /// No description provided for @lesForms8b.
  ///
  /// In es, this message translates to:
  /// **'Te queda 1 de Aliento: no alcanza para Respirar y jugar Paso atrás. Terminá el turno; la forma te espera.'**
  String get lesForms8b;

  /// No description provided for @lesForms9.
  ///
  /// In es, this message translates to:
  /// **'Falta Paso atrás y no está en tu mano. Tocá Respirar y elegí «Cambiar la mano»: descarta tu mano y roba la misma cantidad de cartas (al menos 3) por 1 de Aliento. Gasta una carga; se vuelve a cargar al desviar, cerrar formas o guardar Aliento. Usalo.'**
  String get lesForms9;

  /// No description provided for @lesForms10.
  ///
  /// In es, this message translates to:
  /// **'¡Ahí está! Último paso: Paso atrás.'**
  String get lesForms10;

  /// No description provided for @lesForms11.
  ///
  /// In es, this message translates to:
  /// **'¡Forma completa! Además del efecto de la carta: 14 de daño, 6 de Estructura y robás 2 cartas. En la subida, las formas se aprenden como recompensa al ganar combates.'**
  String get lesForms11;

  /// No description provided for @lesForms12.
  ///
  /// In es, this message translates to:
  /// **'Terminá el combate.'**
  String get lesForms12;

  /// No description provided for @lesClimbSlide1Title.
  ///
  /// In es, this message translates to:
  /// **'La montaña'**
  String get lesClimbSlide1Title;

  /// No description provided for @lesClimbSlide1.
  ///
  /// In es, this message translates to:
  /// **'Cada etapa es un sendero de 18 salas montaña arriba, en tres tramos: falda, ladera y umbral. Al terminar cada sala elegís entre dos o tres puertas, y cada pelea muestra qué premio hay del otro lado. La barra de altitud dice cuánto subiste y dónde esperan los guardianes, las fuentes y el jefe.'**
  String get lesClimbSlide1;

  /// No description provided for @lesClimbSlide2Title.
  ///
  /// In es, this message translates to:
  /// **'Las puertas'**
  String get lesClimbSlide2Title;

  /// No description provided for @lesClimbSlide2.
  ///
  /// In es, this message translates to:
  /// **'Cada sello es un lugar: una pelea común (武), el guardián o un desvío con un rival fuerte que deja talismán (精), el jefe (龙), la fuente (泉), el santuario (庙), un evento (缘), el maestro errante (师) y el mercader (商). Las peleas no se pueden esquivar todas: el sendero siempre te pone rivales.'**
  String get lesClimbSlide2;

  /// No description provided for @lesClimbSlide3Title.
  ///
  /// In es, this message translates to:
  /// **'El cofre'**
  String get lesClimbSlide3Title;

  /// No description provided for @lesClimbSlide3.
  ///
  /// In es, this message translates to:
  /// **'Al ganar una sala se abre su cofre, con el premio que mostraba la puerta. Si son pergaminos, elegís UNA cosa: 1 de 3 cartas para tu mazo, aprender la forma que te ofrecen, o nada. Arrancás sin formas: cada una que aprendas queda para toda la subida y tiene su efecto propio (golpe, Aliento, curación…). Un mazo más grande no siempre es mejor: tus mejores cartas salen menos seguido.'**
  String get lesClimbSlide3;

  /// No description provided for @lesClimbSlide4Title.
  ///
  /// In es, this message translates to:
  /// **'Vida y Estructura'**
  String get lesClimbSlide4Title;

  /// No description provided for @lesClimbSlide4.
  ///
  /// In es, this message translates to:
  /// **'Tu Vida NO se recupera entre salas: cuidala. Curan la fuente, el té (premio de algunas puertas o del mercader), algunos talismanes y respirar hondo al superar la etapa. La Estructura sí vuelve completa en cada combate.'**
  String get lesClimbSlide4;

  /// No description provided for @lesClimbSlide5Title.
  ///
  /// In es, this message translates to:
  /// **'El santuario'**
  String get lesClimbSlide5Title;

  /// No description provided for @lesClimbSlide5.
  ///
  /// In es, this message translates to:
  /// **'A mitad de camino elegís un camino: Tigre, Serpiente o Grulla. El Tigre roba más cartas y tiene cartas propias y el Puño del Tigre, que solo te salen de recompensa si seguís su camino. La Serpiente y la Grulla pueden RETENER cartas al terminar el turno: esas cartas se guardan y además robás la mano completa. A la Serpiente se le ofrece además el Puño de la Serpiente.'**
  String get lesClimbSlide5;

  /// No description provided for @lesClimbSlide6Title.
  ///
  /// In es, this message translates to:
  /// **'¡A subir!'**
  String get lesClimbSlide6Title;

  /// No description provided for @lesClimbSlide6.
  ///
  /// In es, this message translates to:
  /// **'Si perdés toda la Vida, ese discípulo no vuelve: la escuela manda a otro novicio, que empieza de cero. Mirá siempre el globo del rival antes de jugar. ¡Suerte!'**
  String get lesClimbSlide6;

  /// No description provided for @eventNode.
  ///
  /// In es, this message translates to:
  /// **'Evento'**
  String get eventNode;

  /// No description provided for @combatNode.
  ///
  /// In es, this message translates to:
  /// **'Camino'**
  String get combatNode;

  /// No description provided for @optionalEliteTag.
  ///
  /// In es, this message translates to:
  /// **'Desvío'**
  String get optionalEliteTag;

  /// No description provided for @mapPickHint.
  ///
  /// In es, this message translates to:
  /// **'Elegí por dónde seguir subiendo'**
  String get mapPickHint;

  /// No description provided for @pathTitle.
  ///
  /// In es, this message translates to:
  /// **'Sala {n} de {total}'**
  String pathTitle(int n, int total);

  /// No description provided for @pathReward.
  ///
  /// In es, this message translates to:
  /// **'Del otro lado: {kind}.'**
  String pathReward(String kind);

  /// No description provided for @combatAltitude.
  ///
  /// In es, this message translates to:
  /// **'{meters} · {n}/{total}'**
  String combatAltitude(String meters, int n, int total);

  /// No description provided for @mapGo.
  ///
  /// In es, this message translates to:
  /// **'Ir'**
  String get mapGo;

  /// No description provided for @nodeHintCommon.
  ///
  /// In es, this message translates to:
  /// **'Un rival del camino.'**
  String get nodeHintCommon;

  /// No description provided for @nodeHintElite.
  ///
  /// In es, this message translates to:
  /// **'El guardián de la etapa: más riesgo, y un talismán.'**
  String get nodeHintElite;

  /// No description provided for @nodeHintDetour.
  ///
  /// In es, this message translates to:
  /// **'Un desvío con un rival fuerte. Podés esquivarlo, pero paga como ninguno: talismán raro, cartas raras y jade.'**
  String get nodeHintDetour;

  /// No description provided for @nodeHintBoss.
  ///
  /// In es, this message translates to:
  /// **'El guardián de la cumbre.'**
  String get nodeHintBoss;

  /// No description provided for @nodeHintPack.
  ///
  /// In es, this message translates to:
  /// **'Vienen {count} rivales.'**
  String nodeHintPack(int count);

  /// No description provided for @nodeHintFountain.
  ///
  /// In es, this message translates to:
  /// **'Agua clara: curás Vida, templás dos cartas o purificás el mazo.'**
  String get nodeHintFountain;

  /// No description provided for @nodeHintShrine.
  ///
  /// In es, this message translates to:
  /// **'Un animal sagrado te ofrece su bendición.'**
  String get nodeHintShrine;

  /// No description provided for @nodeHintEvent.
  ///
  /// In es, this message translates to:
  /// **'Un encuentro en el sendero. Puede ayudarte o costarte algo.'**
  String get nodeHintEvent;

  /// No description provided for @nodeHintMerchant.
  ///
  /// In es, this message translates to:
  /// **'Cartas, objetos y servicios a cambio de jade.'**
  String get nodeHintMerchant;

  /// No description provided for @nodeHintMaster.
  ///
  /// In es, this message translates to:
  /// **'Un maestro te enseña una forma nueva.'**
  String get nodeHintMaster;

  /// No description provided for @formMissingShort.
  ///
  /// In es, this message translates to:
  /// **'Faltan cartas'**
  String get formMissingShort;

  /// No description provided for @eventCost.
  ///
  /// In es, this message translates to:
  /// **'−{n} Vida'**
  String eventCost(int n);

  /// No description provided for @eventHeal.
  ///
  /// In es, this message translates to:
  /// **'+{n} Vida'**
  String eventHeal(int n);

  /// No description provided for @eventMaxHp.
  ///
  /// In es, this message translates to:
  /// **'+{n} Vida máxima'**
  String eventMaxHp(int n);

  /// No description provided for @eventGainForm.
  ///
  /// In es, this message translates to:
  /// **'aprendés una forma'**
  String get eventGainForm;

  /// No description provided for @eventGainTalisman.
  ///
  /// In es, this message translates to:
  /// **'un talismán'**
  String get eventGainTalisman;

  /// No description provided for @eventGainRareTalisman.
  ///
  /// In es, this message translates to:
  /// **'un talismán raro'**
  String get eventGainRareTalisman;

  /// No description provided for @eventGainCard.
  ///
  /// In es, this message translates to:
  /// **'una carta nueva al azar'**
  String get eventGainCard;

  /// No description provided for @eventGainUpgrade.
  ///
  /// In es, this message translates to:
  /// **'mejorás una carta al azar'**
  String get eventGainUpgrade;

  /// No description provided for @eventGainLoseStarter.
  ///
  /// In es, this message translates to:
  /// **'perdés una carta inicial al azar'**
  String get eventGainLoseStarter;

  /// No description provided for @eventGainPathCards.
  ///
  /// In es, this message translates to:
  /// **'elegís 1 de 3 cartas de tu camino'**
  String get eventGainPathCards;

  /// No description provided for @eventGainRareCards.
  ///
  /// In es, this message translates to:
  /// **'elegís 1 de 3 cartas raras o legendarias'**
  String get eventGainRareCards;

  /// No description provided for @eventGainPickUpgrade.
  ///
  /// In es, this message translates to:
  /// **'elegís qué carta mejorar'**
  String get eventGainPickUpgrade;

  /// No description provided for @eventGainPathTalisman.
  ///
  /// In es, this message translates to:
  /// **'el talismán de tu camino'**
  String get eventGainPathTalisman;

  /// No description provided for @eventDuel.
  ///
  /// In es, this message translates to:
  /// **'Duelo con {enemy} · si ganás: talismán a elegir y jade'**
  String eventDuel(String enemy);

  /// No description provided for @eventDuelGo.
  ///
  /// In es, this message translates to:
  /// **'¡A pelear!'**
  String get eventDuelGo;

  /// No description provided for @eventChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir'**
  String get eventChoose;

  /// No description provided for @eventPathTiger.
  ///
  /// In es, this message translates to:
  /// **'Prueba del Tigre'**
  String get eventPathTiger;

  /// No description provided for @eventPathSnake.
  ///
  /// In es, this message translates to:
  /// **'Prueba de la Serpiente'**
  String get eventPathSnake;

  /// No description provided for @eventPathCrane.
  ///
  /// In es, this message translates to:
  /// **'Prueba de la Grulla'**
  String get eventPathCrane;

  /// No description provided for @eventNothing.
  ///
  /// In es, this message translates to:
  /// **'sin cambios'**
  String get eventNothing;

  /// No description provided for @eventGainFight.
  ///
  /// In es, this message translates to:
  /// **'te toca pelear'**
  String get eventGainFight;

  /// No description provided for @eventGainTemper.
  ///
  /// In es, this message translates to:
  /// **'templar tu arma'**
  String get eventGainTemper;

  /// No description provided for @eventGainMark.
  ///
  /// In es, this message translates to:
  /// **'sigue más arriba'**
  String get eventGainMark;

  /// No description provided for @eventNeedWith.
  ///
  /// In es, this message translates to:
  /// **'Con {name}'**
  String eventNeedWith(String name);

  /// No description provided for @eventBack.
  ///
  /// In es, this message translates to:
  /// **'Un viejo conocido'**
  String get eventBack;

  /// No description provided for @eventResultTemper.
  ///
  /// In es, this message translates to:
  /// **'Templada: {name} (nivel {n})'**
  String eventResultTemper(String name, int n);

  /// No description provided for @eventResultMark.
  ///
  /// In es, this message translates to:
  /// **'Esto sigue más arriba'**
  String get eventResultMark;

  /// No description provided for @eventChance.
  ///
  /// In es, this message translates to:
  /// **'{pct}%: {ok} · si no: {fail}'**
  String eventChance(int pct, String ok, String fail);

  /// No description provided for @eventCantPay.
  ///
  /// In es, this message translates to:
  /// **'No te alcanza la Vida'**
  String get eventCantPay;

  /// No description provided for @eventJade.
  ///
  /// In es, this message translates to:
  /// **'+{n} jade'**
  String eventJade(int n);

  /// No description provided for @eventJadeSpent.
  ///
  /// In es, this message translates to:
  /// **'−{n} jade'**
  String eventJadeSpent(int n);

  /// No description provided for @eventPrice.
  ///
  /// In es, this message translates to:
  /// **'Pagás {n} jade'**
  String eventPrice(int n);

  /// No description provided for @eventContinue.
  ///
  /// In es, this message translates to:
  /// **'Seguir subiendo'**
  String get eventContinue;

  /// No description provided for @eventResultTalisman.
  ///
  /// In es, this message translates to:
  /// **'Talismán: {name}'**
  String eventResultTalisman(String name);

  /// No description provided for @eventResultCard.
  ///
  /// In es, this message translates to:
  /// **'Carta nueva: {name}'**
  String eventResultCard(String name);

  /// No description provided for @eventResultForm.
  ///
  /// In es, this message translates to:
  /// **'Forma aprendida: {name}'**
  String eventResultForm(String name);

  /// No description provided for @eventResultUpgrade.
  ///
  /// In es, this message translates to:
  /// **'Mejorada: {name}'**
  String eventResultUpgrade(String name);

  /// No description provided for @eventResultLost.
  ///
  /// In es, this message translates to:
  /// **'Se fue del mazo: {name}'**
  String eventResultLost(String name);

  /// No description provided for @eventLucky.
  ///
  /// In es, this message translates to:
  /// **'¡Salió bien!'**
  String get eventLucky;

  /// No description provided for @eventUnlucky.
  ///
  /// In es, this message translates to:
  /// **'Salió mal…'**
  String get eventUnlucky;

  /// No description provided for @talismanPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Elegí un talismán'**
  String get talismanPickTitle;

  /// No description provided for @talismanPickHint.
  ///
  /// In es, this message translates to:
  /// **'Vale para toda la subida y actúa solo. Los raros brillan en oro y los del jefe, en laca.'**
  String get talismanPickHint;

  /// No description provided for @talismanRare.
  ///
  /// In es, this message translates to:
  /// **'Raro'**
  String get talismanRare;

  /// No description provided for @cardRare.
  ///
  /// In es, this message translates to:
  /// **'Carta rara'**
  String get cardRare;

  /// No description provided for @cardLegendary.
  ///
  /// In es, this message translates to:
  /// **'Carta legendaria'**
  String get cardLegendary;

  /// No description provided for @cardTypeName.
  ///
  /// In es, this message translates to:
  /// **'{type, select, fist{Puño} palm{Palma} kick{Patada} defense{Defensa} technique{Técnica} other{Carta}}'**
  String cardTypeName(String type);

  /// No description provided for @talismanVow.
  ///
  /// In es, this message translates to:
  /// **'Voto · una etapa'**
  String get talismanVow;

  /// No description provided for @campTitle.
  ///
  /// In es, this message translates to:
  /// **'El campamento'**
  String get campTitle;

  /// No description provided for @campLetter.
  ///
  /// In es, this message translates to:
  /// **'Entre tus cosas aparece una carta que no habías visto.'**
  String get campLetter;

  /// No description provided for @campDream.
  ///
  /// In es, this message translates to:
  /// **'La fogata se apaga despacio. Esa noche soñaste.'**
  String get campDream;

  /// No description provided for @campQuiet.
  ///
  /// In es, this message translates to:
  /// **'La fogata cruje y el dragón duerme sin sueños. Mañana se sigue.'**
  String get campQuiet;

  /// No description provided for @campVowTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Hacés un voto para la etapa que viene?'**
  String get campVowTitle;

  /// No description provided for @campVowHint.
  ///
  /// In es, this message translates to:
  /// **'Una ventaja con un costo, hasta la próxima fogata. Si vencés al jefe de la etapa con el voto, lo cumplís: +{lotus} de loto. Podés no votar.'**
  String campVowHint(int lotus);

  /// No description provided for @campClimbVow.
  ///
  /// In es, this message translates to:
  /// **'Subir con el voto'**
  String get campClimbVow;

  /// No description provided for @campClimbFree.
  ///
  /// In es, this message translates to:
  /// **'Seguir sin voto'**
  String get campClimbFree;

  /// No description provided for @talismanBoss.
  ///
  /// In es, this message translates to:
  /// **'De jefe'**
  String get talismanBoss;

  /// No description provided for @talismanGained.
  ///
  /// In es, this message translates to:
  /// **'¡{name}!'**
  String talismanGained(String name);

  /// No description provided for @talismansTitle.
  ///
  /// In es, this message translates to:
  /// **'Talismanes'**
  String get talismansTitle;

  /// No description provided for @talismansHint.
  ///
  /// In es, this message translates to:
  /// **'Objetos que te acompañan toda la subida y actúan solos.'**
  String get talismansHint;

  /// No description provided for @talismansNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tenés talismanes. Se consiguen en los eventos y al vencer al élite.'**
  String get talismansNone;

  /// No description provided for @talEffStance.
  ///
  /// In es, this message translates to:
  /// **'Empezás cada combate en {stance}.'**
  String talEffStance(String stance);

  /// No description provided for @talEffFirstBreath.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Aliento en el primer turno de cada combate.'**
  String talEffFirstBreath(int n);

  /// No description provided for @talEffStructure.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Estructura en cada combate.'**
  String talEffStructure(int n);

  /// No description provided for @talEffEnemyHp.
  ///
  /// In es, this message translates to:
  /// **'El rival empieza cada combate con {n} de Vida menos.'**
  String talEffEnemyHp(int n);

  /// No description provided for @talEffEnemyStructure.
  ///
  /// In es, this message translates to:
  /// **'El rival empieza cada combate con {n} de Estructura menos.'**
  String talEffEnemyStructure(int n);

  /// No description provided for @talEffMaxHp.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Vida máxima.'**
  String talEffMaxHp(int n);

  /// No description provided for @talEffFountain.
  ///
  /// In es, this message translates to:
  /// **'La fuente cura {n} más.'**
  String talEffFountain(int n);

  /// No description provided for @talEffWinHeal.
  ///
  /// In es, this message translates to:
  /// **'Ganar un combate cura {n}.'**
  String talEffWinHeal(int n);

  /// No description provided for @talEffDeflect.
  ///
  /// In es, this message translates to:
  /// **'Cada desvío da +{n} de Aliento.'**
  String talEffDeflect(int n);

  /// No description provided for @talEffFormHeal.
  ///
  /// In es, this message translates to:
  /// **'Cada forma completa cura {n}.'**
  String talEffFormHeal(int n);

  /// No description provided for @talEffStanceGuard.
  ///
  /// In es, this message translates to:
  /// **'Cada vez que cambiás de postura, +{n} de Guardia.'**
  String talEffStanceGuard(int n);

  /// No description provided for @talEffDingbu.
  ///
  /// In es, this message translates to:
  /// **'El {move} no cuesta Aliento.'**
  String talEffDingbu(String move);

  /// No description provided for @talEffWinJade.
  ///
  /// In es, this message translates to:
  /// **'Ganar un combate da +{n} de jade.'**
  String talEffWinJade(int n);

  /// No description provided for @talEffFirstCard.
  ///
  /// In es, this message translates to:
  /// **'La primera carta de cada turno cuesta {n} menos.'**
  String talEffFirstCard(int n);

  /// No description provided for @talEffBreakDraw.
  ///
  /// In es, this message translates to:
  /// **'Desequilibrar a un rival roba {n} cartas.'**
  String talEffBreakDraw(int n);

  /// No description provided for @talEffDeflectDamage.
  ///
  /// In es, this message translates to:
  /// **'Cada desvío le devuelve {n} de daño.'**
  String talEffDeflectDamage(int n);

  /// No description provided for @talEffTurnBreath.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Aliento en cada turno,'**
  String talEffTurnBreath(int n);

  /// No description provided for @talEffHandLess.
  ///
  /// In es, this message translates to:
  /// **'pero robás {n} carta menos.'**
  String talEffHandLess(int n);

  /// No description provided for @talEffMaxHpLess.
  ///
  /// In es, this message translates to:
  /// **'pero perdés {n} de Vida máxima.'**
  String talEffMaxHpLess(int n);

  /// No description provided for @talEffFountainLess.
  ///
  /// In es, this message translates to:
  /// **'pero la fuente cura {n} menos.'**
  String talEffFountainLess(int n);

  /// No description provided for @talEffShopMarkup.
  ///
  /// In es, this message translates to:
  /// **'pero el mercader te cobra un {n}% más.'**
  String talEffShopMarkup(int n);

  /// No description provided for @talEffStructureLess.
  ///
  /// In es, this message translates to:
  /// **'pero tenés {n} de Estructura menos.'**
  String talEffStructureLess(int n);

  /// No description provided for @talEffGuardKeep.
  ///
  /// In es, this message translates to:
  /// **'Al empezar tu turno conservás el {n}% de tu Guardia.'**
  String talEffGuardKeep(int n);

  /// No description provided for @talEffHandMore.
  ///
  /// In es, this message translates to:
  /// **'+{n} carta en cada mano.'**
  String talEffHandMore(int n);

  /// No description provided for @talEffAttackStructure.
  ///
  /// In es, this message translates to:
  /// **'Tus ataques quitan {n} más de Estructura.'**
  String talEffAttackStructure(int n);

  /// No description provided for @talEffGuardPierce.
  ///
  /// In es, this message translates to:
  /// **'Tus ataques atraviesan {n} de la Guardia del rival, sin gastarla.'**
  String talEffGuardPierce(int n);

  /// No description provided for @talEffHeavyDamage.
  ///
  /// In es, this message translates to:
  /// **'Los ataques que cuestan 2 o más de Aliento pegan +{n}.'**
  String talEffHeavyDamage(int n);

  /// No description provided for @talEffEdgeDamage.
  ///
  /// In es, this message translates to:
  /// **'Al filo (con el 70% de la Vida o menos), tus ataques pegan +{n}.'**
  String talEffEdgeDamage(int n);

  /// No description provided for @talEffEdgeBreath.
  ///
  /// In es, this message translates to:
  /// **'Al filo (con el 70% de la Vida o menos), empezás cada turno con +{n} de Aliento.'**
  String talEffEdgeBreath(int n);

  /// No description provided for @weaponPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Elegí un arma'**
  String get weaponPickTitle;

  /// No description provided for @weaponPickHint.
  ///
  /// In es, this message translates to:
  /// **'Una sola por subida: suma sus técnicas al botín y se templa hasta el nivel III.'**
  String get weaponPickHint;

  /// No description provided for @weaponForgeTitle.
  ///
  /// In es, this message translates to:
  /// **'Templar el arma'**
  String get weaponForgeTitle;

  /// No description provided for @weaponForgeHint.
  ///
  /// In es, this message translates to:
  /// **'Tu arma sube un nivel: más fuerte y con una técnica nueva en el botín.'**
  String get weaponForgeHint;

  /// No description provided for @weaponLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {n}'**
  String weaponLevel(int n);

  /// No description provided for @weaponLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Nivel {from} → {to}'**
  String weaponLevelUp(int from, int to);

  /// No description provided for @weaponAffinity.
  ///
  /// In es, this message translates to:
  /// **'Afín a tu camino: {bonus}'**
  String weaponAffinity(String bonus);

  /// No description provided for @weaponCards.
  ///
  /// In es, this message translates to:
  /// **'Técnicas: {names}'**
  String weaponCards(String names);

  /// No description provided for @weaponGained.
  ///
  /// In es, this message translates to:
  /// **'¡{name}!'**
  String weaponGained(String name);

  /// No description provided for @weaponForged.
  ///
  /// In es, this message translates to:
  /// **'¡{name}, nivel {n}!'**
  String weaponForged(String name, int n);

  /// No description provided for @weaponNone.
  ///
  /// In es, this message translates to:
  /// **'Sin arma. El primer élite te deja elegir una.'**
  String get weaponNone;

  /// No description provided for @weaponTitle.
  ///
  /// In es, this message translates to:
  /// **'Arma'**
  String get weaponTitle;

  /// No description provided for @lootKindWeapon.
  ///
  /// In es, this message translates to:
  /// **'Arma'**
  String get lootKindWeapon;

  /// No description provided for @merchantWeapon.
  ///
  /// In es, this message translates to:
  /// **'Armería'**
  String get merchantWeapon;

  /// No description provided for @merchantForge.
  ///
  /// In es, this message translates to:
  /// **'Templar {name} (nivel {n})'**
  String merchantForge(String name, int n);

  /// No description provided for @masterForge.
  ///
  /// In es, this message translates to:
  /// **'Templar {name} (nivel {from} → {to})'**
  String masterForge(String name, int from, int to);

  /// No description provided for @masterForgeMax.
  ///
  /// In es, this message translates to:
  /// **'El maestro templa hasta el nivel II; el III lo da el botín o el mercader.'**
  String get masterForgeMax;

  /// No description provided for @talEffBreakDamage.
  ///
  /// In es, this message translates to:
  /// **'Desequilibrar a un rival le pega un golpe de {n}, que entra doble.'**
  String talEffBreakDamage(int n);

  /// No description provided for @talEffThirdAttackDraw.
  ///
  /// In es, this message translates to:
  /// **'El tercer ataque de cada turno roba {n} carta.'**
  String talEffThirdAttackDraw(int n);

  /// No description provided for @talEffRetainedGuard.
  ///
  /// In es, this message translates to:
  /// **'Al empezar tu turno, +{n} de Guardia por cada carta retenida.'**
  String talEffRetainedGuard(int n);

  /// No description provided for @talEffShopDiscount.
  ///
  /// In es, this message translates to:
  /// **'El mercader te cobra un {n}% menos.'**
  String talEffShopDiscount(int n);

  /// No description provided for @awEffFirstStrike.
  ///
  /// In es, this message translates to:
  /// **'El primer ataque del turno pega +{n}.'**
  String awEffFirstStrike(int n);

  /// No description provided for @awEffChain.
  ///
  /// In es, this message translates to:
  /// **'Cada ataque pega +{n} por cada ataque anterior del turno.'**
  String awEffChain(int n);

  /// No description provided for @awEffRetain.
  ///
  /// In es, this message translates to:
  /// **'Podés retener {n} carta más.'**
  String awEffRetain(int n);

  /// No description provided for @awEffDraw.
  ///
  /// In es, this message translates to:
  /// **'Robás {n} carta más por turno.'**
  String awEffDraw(int n);

  /// No description provided for @awEffRetainedDiscount.
  ///
  /// In es, this message translates to:
  /// **'Las cartas retenidas cuestan {n} menos.'**
  String awEffRetainedDiscount(int n);

  /// No description provided for @awEffFirstStrikeStructure.
  ///
  /// In es, this message translates to:
  /// **'El primer ataque del turno quita +{n} de Estructura.'**
  String awEffFirstStrikeStructure(int n);

  /// No description provided for @awEffFirstStrikeDiscount.
  ///
  /// In es, this message translates to:
  /// **'El primer ataque del turno cuesta {n} menos.'**
  String awEffFirstStrikeDiscount(int n);

  /// No description provided for @awEffBreakDraw.
  ///
  /// In es, this message translates to:
  /// **'Al desequilibrar al rival, robás {n}.'**
  String awEffBreakDraw(int n);

  /// No description provided for @awEffChainStructure.
  ///
  /// In es, this message translates to:
  /// **'Cada ataque quita +{n} de Estructura por cada ataque anterior del turno.'**
  String awEffChainStructure(int n);

  /// No description provided for @awEffThirdAttackDraw.
  ///
  /// In es, this message translates to:
  /// **'Al jugar el tercer ataque del turno, robás {n}.'**
  String awEffThirdAttackDraw(int n);

  /// No description provided for @awEffRetainedDamage.
  ///
  /// In es, this message translates to:
  /// **'Los ataques retenidos pegan +{n}.'**
  String awEffRetainedDamage(int n);

  /// No description provided for @awEffDeflectBreath.
  ///
  /// In es, this message translates to:
  /// **'Cada desvío da +{n} de Aliento.'**
  String awEffDeflectBreath(int n);

  /// No description provided for @awEffCircle.
  ///
  /// In es, this message translates to:
  /// **'Al cerrar el círculo de posturas, ganás +{breath} de Aliento y robás {draw} más.'**
  String awEffCircle(int breath, int draw);

  /// No description provided for @awEffGuardBonus.
  ///
  /// In es, this message translates to:
  /// **'Tus defensas dan +{n} de Guardia.'**
  String awEffGuardBonus(int n);

  /// No description provided for @awakeningTitle.
  ///
  /// In es, this message translates to:
  /// **'DESPERTAR'**
  String get awakeningTitle;

  /// No description provided for @awakeningHint.
  ///
  /// In es, this message translates to:
  /// **'El espíritu de tu camino te enseña algo más. Elegí uno: te acompaña el resto de la subida.'**
  String get awakeningHint;

  /// No description provided for @awakeningPick.
  ///
  /// In es, this message translates to:
  /// **'Elegí un despertar'**
  String get awakeningPick;

  /// No description provided for @awakeningConfirm.
  ///
  /// In es, this message translates to:
  /// **'Despertar y seguir subiendo'**
  String get awakeningConfirm;

  /// No description provided for @awakeningsLabel.
  ///
  /// In es, this message translates to:
  /// **'Despertares'**
  String get awakeningsLabel;

  /// No description provided for @lesClimbSlideEventsTitle.
  ///
  /// In es, this message translates to:
  /// **'Eventos y talismanes'**
  String get lesClimbSlideEventsTitle;

  /// No description provided for @lesClimbSlideEvents.
  ///
  /// In es, this message translates to:
  /// **'El ícono rosa es un evento: una escena con una decisión (pagar Vida por algo, arriesgarse o ir a lo seguro). Ahí y al vencer al élite conseguís talismanes: objetos que actúan solos toda la subida, como empezar en Arco o curarte al ganar. Los ves arriba en el mapa y en el combate; tocalos para leerlos.'**
  String get lesClimbSlideEvents;

  /// No description provided for @talismanTapHint.
  ///
  /// In es, this message translates to:
  /// **'Tocá tus talismanes arriba para volver a ver qué hacen.'**
  String get talismanTapHint;

  /// No description provided for @merchantNode.
  ///
  /// In es, this message translates to:
  /// **'Mercader'**
  String get merchantNode;

  /// No description provided for @masterNode.
  ///
  /// In es, this message translates to:
  /// **'Maestro errante'**
  String get masterNode;

  /// No description provided for @jadeGained.
  ///
  /// In es, this message translates to:
  /// **'+{n} de jade'**
  String jadeGained(int n);

  /// No description provided for @merchantTitle.
  ///
  /// In es, this message translates to:
  /// **'Mercader de pergaminos'**
  String get merchantTitle;

  /// No description provided for @merchantBao.
  ///
  /// In es, this message translates to:
  /// **'Tío Bao, el del fardo'**
  String get merchantBao;

  /// No description provided for @merchantTale.
  ///
  /// In es, this message translates to:
  /// **'Tío Bao deja el fardo en el suelo y se sienta un momento.'**
  String get merchantTale;

  /// No description provided for @merchantTaleGo.
  ///
  /// In es, this message translates to:
  /// **'Ver la mercancía'**
  String get merchantTaleGo;

  /// No description provided for @merchantHint.
  ///
  /// In es, this message translates to:
  /// **'Cambiá jade por cartas, un talismán o un servicio. Lo que no gastes te queda para después.'**
  String get merchantHint;

  /// No description provided for @merchantCards.
  ///
  /// In es, this message translates to:
  /// **'Cartas'**
  String get merchantCards;

  /// No description provided for @merchantTalisman.
  ///
  /// In es, this message translates to:
  /// **'Talismán'**
  String get merchantTalisman;

  /// No description provided for @merchantServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get merchantServices;

  /// No description provided for @merchantTabItems.
  ///
  /// In es, this message translates to:
  /// **'Objetos'**
  String get merchantTabItems;

  /// No description provided for @merchantShowcase.
  ///
  /// In es, this message translates to:
  /// **'Vitrina'**
  String get merchantShowcase;

  /// No description provided for @merchantRareTag.
  ///
  /// In es, this message translates to:
  /// **'Selecto'**
  String get merchantRareTag;

  /// No description provided for @merchantRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar 1 carta del mazo'**
  String get merchantRemove;

  /// No description provided for @merchantUpgrade.
  ///
  /// In es, this message translates to:
  /// **'Mejorar 1 carta (+{amount})'**
  String merchantUpgrade(int amount);

  /// No description provided for @merchantUsed.
  ///
  /// In es, this message translates to:
  /// **'Ya usado'**
  String get merchantUsed;

  /// No description provided for @merchantSale.
  ///
  /// In es, this message translates to:
  /// **'Oferta −{pct}%'**
  String merchantSale(int pct);

  /// No description provided for @merchantTea.
  ///
  /// In es, this message translates to:
  /// **'Té de jengibre (+{n} Vida)'**
  String merchantTea(int n);

  /// No description provided for @merchantTeaDetail.
  ///
  /// In es, this message translates to:
  /// **'Un tazón caliente que te devuelve {n} de Vida. Una vez por visita.'**
  String merchantTeaDetail(int n);

  /// No description provided for @merchantNoJade.
  ///
  /// In es, this message translates to:
  /// **'Te falta jade'**
  String get merchantNoJade;

  /// No description provided for @merchantBought.
  ///
  /// In es, this message translates to:
  /// **'¡Comprado!'**
  String get merchantBought;

  /// No description provided for @merchantPickRemove.
  ///
  /// In es, this message translates to:
  /// **'Elegí la carta que querés quitar'**
  String get merchantPickRemove;

  /// No description provided for @merchantPickUpgrade.
  ///
  /// In es, this message translates to:
  /// **'Elegí la carta que querés mejorar'**
  String get merchantPickUpgrade;

  /// No description provided for @merchantEmpty.
  ///
  /// In es, this message translates to:
  /// **'No queda nada en venta.'**
  String get merchantEmpty;

  /// No description provided for @masterTitle.
  ///
  /// In es, this message translates to:
  /// **'Maestro errante'**
  String get masterTitle;

  /// No description provided for @masterText.
  ///
  /// In es, this message translates to:
  /// **'Un anciano practica en el sendero. Te ve llegar, sonríe y te ofrece una sola lección.'**
  String get masterText;

  /// No description provided for @masterTeach.
  ///
  /// In es, this message translates to:
  /// **'Aprender una forma'**
  String get masterTeach;

  /// No description provided for @masterTeachHint.
  ///
  /// In es, this message translates to:
  /// **'Tocá la que quieras aprender.'**
  String get masterTeachHint;

  /// No description provided for @masterUpgrade.
  ///
  /// In es, this message translates to:
  /// **'Mejorar 1 carta (+{amount})'**
  String masterUpgrade(int amount);

  /// No description provided for @masterUpgradeHint.
  ///
  /// In es, this message translates to:
  /// **'Elegí la carta que el maestro va a pulir.'**
  String get masterUpgradeHint;

  /// No description provided for @masterNoForms.
  ///
  /// In es, this message translates to:
  /// **'Ya sabés todas las formas que te puede enseñar.'**
  String get masterNoForms;

  /// No description provided for @masterOr.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get masterOr;

  /// No description provided for @masterUpgraded.
  ///
  /// In es, this message translates to:
  /// **'¡{name} +{n}!'**
  String masterUpgraded(String name, int n);

  /// No description provided for @lesClimbSlideShopTitle.
  ///
  /// In es, this message translates to:
  /// **'Jade, mercader y maestro'**
  String get lesClimbSlideShopTitle;

  /// No description provided for @lesClimbSlideShop.
  ///
  /// In es, this message translates to:
  /// **'Cada combate ganado te da jade (玉); el élite, más. Cada tantos combates se cruza un mercader ambulante: ahí lo cambiás por cartas, un talismán, quitar una carta o mejorar una. El maestro errante no cobra: te enseña una forma o te mejora una carta, pero solo una de las dos.'**
  String get lesClimbSlideShop;

  /// No description provided for @effChain.
  ///
  /// In es, this message translates to:
  /// **'+{n} de daño por cada ataque que ya jugaste en el turno'**
  String effChain(int n);

  /// No description provided for @effRetained.
  ///
  /// In es, this message translates to:
  /// **'Si la retuviste, +{n} de daño'**
  String effRetained(int n);

  /// No description provided for @effChainStructure.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Estructura por cada ataque que ya jugaste en el turno'**
  String effChainStructure(int n);

  /// No description provided for @effRetainedStructure.
  ///
  /// In es, this message translates to:
  /// **'Si la retuviste, +{n} de Estructura'**
  String effRetainedStructure(int n);

  /// No description provided for @effComboDraw.
  ///
  /// In es, this message translates to:
  /// **'Si ya jugaste {at} ataques en el turno, robás {n}'**
  String effComboDraw(int at, int n);

  /// No description provided for @effComboBreath.
  ///
  /// In es, this message translates to:
  /// **'Si ya jugaste {at} ataques en el turno, +{n} Aliento'**
  String effComboBreath(int at, int n);

  /// No description provided for @effRetainedDraw.
  ///
  /// In es, this message translates to:
  /// **'Si la retuviste, robás {n}'**
  String effRetainedDraw(int n);

  /// No description provided for @effRetainedBreath.
  ///
  /// In es, this message translates to:
  /// **'Si la retuviste, +{n} Aliento'**
  String effRetainedBreath(int n);

  /// No description provided for @effBreakDraw.
  ///
  /// In es, this message translates to:
  /// **'Si lo desequilibra, robás {n}'**
  String effBreakDraw(int n);

  /// No description provided for @effBreakBreath.
  ///
  /// In es, this message translates to:
  /// **'Si lo desequilibra, +{n} Aliento'**
  String effBreakBreath(int n);

  /// No description provided for @styleChipFirstStrike.
  ///
  /// In es, this message translates to:
  /// **'{hanzi} Primer golpe +{n}'**
  String styleChipFirstStrike(String hanzi, int n);

  /// No description provided for @styleChipChain.
  ///
  /// In es, this message translates to:
  /// **'{hanzi} Cadena +{n}'**
  String styleChipChain(String hanzi, int n);

  /// No description provided for @styleChipRetained.
  ///
  /// In es, this message translates to:
  /// **'{hanzi} Retenidas −{n}'**
  String styleChipRetained(String hanzi, int n);

  /// No description provided for @retainedTag.
  ///
  /// In es, this message translates to:
  /// **'Retenida'**
  String get retainedTag;

  /// No description provided for @styleDeltaDamage.
  ///
  /// In es, this message translates to:
  /// **'+{n} daño por tu camino'**
  String styleDeltaDamage(int n);

  /// No description provided for @retainedCheaper.
  ///
  /// In es, this message translates to:
  /// **'−{n} costo por retenida'**
  String retainedCheaper(int n);

  /// No description provided for @picosTitle.
  ///
  /// In es, this message translates to:
  /// **'Picos'**
  String get picosTitle;

  /// No description provided for @picosDesc.
  ///
  /// In es, this message translates to:
  /// **'Normal con reglas extra. Cada Pico suma una más a las anteriores.'**
  String get picosDesc;

  /// No description provided for @picosLocked.
  ///
  /// In es, this message translates to:
  /// **'Ganá una subida en Normal para abrir el Pico 1.'**
  String get picosLocked;

  /// No description provided for @picoName.
  ///
  /// In es, this message translates to:
  /// **'Pico {n}'**
  String picoName(int n);

  /// No description provided for @picoNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva: {rule}'**
  String picoNew(String rule);

  /// No description provided for @picoStackedOne.
  ///
  /// In es, this message translates to:
  /// **'Más la regla del Pico 1.'**
  String get picoStackedOne;

  /// No description provided for @picoStacked.
  ///
  /// In es, this message translates to:
  /// **'Más las reglas de los Picos 1 a {n}.'**
  String picoStacked(int n);

  /// No description provided for @picoLower.
  ///
  /// In es, this message translates to:
  /// **'Bajar de Pico'**
  String get picoLower;

  /// No description provided for @picoHigher.
  ///
  /// In es, this message translates to:
  /// **'Subir de Pico'**
  String get picoHigher;

  /// No description provided for @picoOpened.
  ///
  /// In es, this message translates to:
  /// **'¡Se abrió el Pico {n}!'**
  String picoOpened(int n);

  /// No description provided for @picoTop.
  ///
  /// In es, this message translates to:
  /// **'Coronaste el último Pico.'**
  String get picoTop;

  /// No description provided for @picoRule1.
  ///
  /// In es, this message translates to:
  /// **'Élites +15% de Vida'**
  String get picoRule1;

  /// No description provided for @picoRule2.
  ///
  /// In es, this message translates to:
  /// **'El mercader cobra 20% más y la niebla tapa el primer turno de cada pelea'**
  String get picoRule2;

  /// No description provided for @picoRule3.
  ///
  /// In es, this message translates to:
  /// **'Los rivales arrancan con 3 de Guardia'**
  String get picoRule3;

  /// No description provided for @picoRule4.
  ///
  /// In es, this message translates to:
  /// **'Rivales +5% de daño, y élites y jefes pelean con campana'**
  String get picoRule4;

  /// No description provided for @picoRule5.
  ///
  /// In es, this message translates to:
  /// **'Empezás con 5 de Vida menos y la fuente cura 5 menos'**
  String get picoRule5;

  /// No description provided for @picoRule6.
  ///
  /// In es, this message translates to:
  /// **'Los élites traen una segunda pregunta: espinas, curarse o furia'**
  String get picoRule6;

  /// No description provided for @picoRule7.
  ///
  /// In es, this message translates to:
  /// **'Rivales +5% de daño y +5% de Estructura'**
  String get picoRule7;

  /// No description provided for @picoRule8.
  ///
  /// In es, this message translates to:
  /// **'Élites y jefe +10% de Vida, y aire fino: 1 de Aliento menos por turno hasta que respirás'**
  String get picoRule8;

  /// No description provided for @picoRule9.
  ///
  /// In es, this message translates to:
  /// **'Empezás sin Respirar cargado'**
  String get picoRule9;

  /// No description provided for @picoRule10.
  ///
  /// In es, this message translates to:
  /// **'Rivales +5% de daño, +8% de Vida y +5% de Estructura, y el jefe se levanta una vez más'**
  String get picoRule10;

  /// No description provided for @wrathChip.
  ///
  /// In es, this message translates to:
  /// **'Despierto · +{n} por golpe'**
  String wrathChip(int n);

  /// No description provided for @furyChip.
  ///
  /// In es, this message translates to:
  /// **'Furia de la montaña · +{n}'**
  String furyChip(int n);

  /// No description provided for @stageFuryTitle.
  ///
  /// In es, this message translates to:
  /// **'狂 Furia de la montaña · +{n} por acción'**
  String stageFuryTitle(int n);

  /// No description provided for @stageFuryNew.
  ///
  /// In es, this message translates to:
  /// **'Desde acá la montaña enfurece a los rivales: después de cada acción sus golpes suman {n} más, y no se calma. Aguantar no alcanza: vencelos rápido.'**
  String stageFuryNew(int n);

  /// No description provided for @stageFuryMore.
  ///
  /// In es, this message translates to:
  /// **'Más arriba enfurece más: cada acción suma {n} a sus golpes, en vez de {prev}. Vencelos rápido.'**
  String stageFuryMore(int n, int prev);

  /// No description provided for @wrathCalmed.
  ///
  /// In es, this message translates to:
  /// **'Se vuelve a dormir'**
  String get wrathCalmed;

  /// No description provided for @parryChip.
  ///
  /// In es, this message translates to:
  /// **'Abanico listo'**
  String get parryChip;

  /// No description provided for @parried.
  ///
  /// In es, this message translates to:
  /// **'¡Abanico!'**
  String get parried;

  /// No description provided for @previewParried.
  ///
  /// In es, this message translates to:
  /// **'Abanico: 0 daño, te devuelve {n}'**
  String previewParried(int n);

  /// No description provided for @parriedDetail.
  ///
  /// In es, this message translates to:
  /// **'Desvía tu golpe y te devuelve {n}'**
  String parriedDetail(int n);

  /// No description provided for @stolenChip.
  ///
  /// In es, this message translates to:
  /// **'Te robó {n} de jade'**
  String stolenChip(int n);

  /// No description provided for @intentFlee.
  ///
  /// In es, this message translates to:
  /// **'Se escapa'**
  String get intentFlee;

  /// No description provided for @intentFleeDetail.
  ///
  /// In es, this message translates to:
  /// **'con {n} de jade'**
  String intentFleeDetail(int n);

  /// No description provided for @fledTitle.
  ///
  /// In es, this message translates to:
  /// **'Se escapó'**
  String get fledTitle;

  /// No description provided for @endSummaryFled.
  ///
  /// In es, this message translates to:
  /// **'{name} se escapó con {n} de jade'**
  String endSummaryFled(String name, int n);

  /// No description provided for @jadeLost.
  ///
  /// In es, this message translates to:
  /// **'−{n} de jade · se lo llevó'**
  String jadeLost(int n);

  /// No description provided for @stageCleared.
  ///
  /// In es, this message translates to:
  /// **'ETAPA SUPERADA'**
  String get stageCleared;

  /// No description provided for @stageBreath.
  ///
  /// In es, this message translates to:
  /// **'Respirás hondo antes de seguir'**
  String get stageBreath;

  /// No description provided for @stageClimb.
  ///
  /// In es, this message translates to:
  /// **'Seguir subiendo'**
  String get stageClimb;

  /// No description provided for @mapStage.
  ///
  /// In es, this message translates to:
  /// **'Etapa {n} de {total}'**
  String mapStage(int n, int total);

  /// No description provided for @thornsChip.
  ///
  /// In es, this message translates to:
  /// **'Espinas · −{n} por carta'**
  String thornsChip(int n);

  /// No description provided for @thornsHurt.
  ///
  /// In es, this message translates to:
  /// **'Espinas'**
  String get thornsHurt;

  /// No description provided for @regenChip.
  ///
  /// In es, this message translates to:
  /// **'Se cura {n} al actuar'**
  String regenChip(int n);

  /// No description provided for @guardOnly.
  ///
  /// In es, this message translates to:
  /// **'Guardia {n} · solo frena {type}'**
  String guardOnly(String type, int n);

  /// No description provided for @guardOnlyChip.
  ///
  /// In es, this message translates to:
  /// **'Guardia {n} · solo {type}'**
  String guardOnlyChip(int n, String type);

  /// No description provided for @guardBypassed.
  ///
  /// In es, this message translates to:
  /// **'¡Esquivaste su guardia!'**
  String get guardBypassed;

  /// No description provided for @guardBypassedDetail.
  ///
  /// In es, this message translates to:
  /// **'Era otro tipo de golpe'**
  String get guardBypassedDetail;

  /// No description provided for @intentDrain.
  ///
  /// In es, this message translates to:
  /// **'Si no lo desviás: −{n} Aliento'**
  String intentDrain(int n);

  /// No description provided for @intentFreeze.
  ///
  /// In es, this message translates to:
  /// **'Si no lo desviás: robás {n} menos'**
  String intentFreeze(int n);

  /// No description provided for @intentWear.
  ///
  /// In es, this message translates to:
  /// **'Cada golpe gasta tu Guardia'**
  String get intentWear;

  /// No description provided for @previewWear.
  ///
  /// In es, this message translates to:
  /// **'⚠ cada golpe gasta tu Guardia: cubre {n} de {hits}'**
  String previewWear(int n, int hits);

  /// No description provided for @breathDrained.
  ///
  /// In es, this message translates to:
  /// **'Repique'**
  String get breathDrained;

  /// No description provided for @breathDrainedDetail.
  ///
  /// In es, this message translates to:
  /// **'−{n} Aliento el próximo turno'**
  String breathDrainedDetail(int n);

  /// No description provided for @handFrozen.
  ///
  /// In es, this message translates to:
  /// **'Escarcha'**
  String get handFrozen;

  /// No description provided for @handFrozenDetail.
  ///
  /// In es, this message translates to:
  /// **'Robás {n} carta menos'**
  String handFrozenDetail(int n);

  /// No description provided for @previewThorns.
  ///
  /// In es, this message translates to:
  /// **'Espinas: te quita {n}'**
  String previewThorns(int n);

  /// No description provided for @previewGuardMiss.
  ///
  /// In es, this message translates to:
  /// **'Esquiva su guardia'**
  String get previewGuardMiss;

  /// No description provided for @previewGuardHit.
  ///
  /// In es, this message translates to:
  /// **'Su guardia lo frena'**
  String get previewGuardHit;

  /// No description provided for @previewCovers.
  ///
  /// In es, this message translates to:
  /// **'✓ cubre su golpe'**
  String get previewCovers;

  /// No description provided for @previewHalfCover.
  ///
  /// In es, this message translates to:
  /// **'⚠ su golpe es {height}: cubre la mitad'**
  String previewHalfCover(String height);

  /// No description provided for @realmLabel.
  ///
  /// In es, this message translates to:
  /// **'Reino'**
  String get realmLabel;

  /// No description provided for @breathTotal.
  ///
  /// In es, this message translates to:
  /// **'{n} de aliento'**
  String breathTotal(int n);

  /// No description provided for @breathToNext.
  ///
  /// In es, this message translates to:
  /// **'{n} para el próximo reino'**
  String breathToNext(int n);

  /// No description provided for @breathMax.
  ///
  /// In es, this message translates to:
  /// **'Reino más alto'**
  String get breathMax;

  /// No description provided for @breathEarned.
  ///
  /// In es, this message translates to:
  /// **'+{n} de aliento para la escuela'**
  String breathEarned(int n);

  /// No description provided for @breathEarnedHint.
  ///
  /// In es, this message translates to:
  /// **'Gane o caiga, cada discípulo deja su aliento.'**
  String get breathEarnedHint;

  /// No description provided for @realmUp.
  ///
  /// In es, this message translates to:
  /// **'La escuela sube de reino'**
  String get realmUp;

  /// No description provided for @realmOpened.
  ///
  /// In es, this message translates to:
  /// **'Se abrió'**
  String get realmOpened;

  /// No description provided for @realmLocked.
  ///
  /// In es, this message translates to:
  /// **'Cerrado'**
  String get realmLocked;

  /// No description provided for @realmNeeds.
  ///
  /// In es, this message translates to:
  /// **'Con {n} de aliento'**
  String realmNeeds(int n);

  /// No description provided for @registryTabCultivation.
  ///
  /// In es, this message translates to:
  /// **'Cultivo'**
  String get registryTabCultivation;

  /// No description provided for @registryHitos.
  ///
  /// In es, this message translates to:
  /// **'Hitos'**
  String get registryHitos;

  /// No description provided for @hitosSummary.
  ///
  /// In es, this message translates to:
  /// **'Cada hito se cumple una vez por partida y deja aliento a la escuela.'**
  String get hitosSummary;

  /// No description provided for @hitoNew.
  ///
  /// In es, this message translates to:
  /// **'NUEVO'**
  String get hitoNew;

  /// No description provided for @hitoBreath.
  ///
  /// In es, this message translates to:
  /// **'+{n} 气'**
  String hitoBreath(int n);

  /// No description provided for @lootTitle.
  ///
  /// In es, this message translates to:
  /// **'Botín'**
  String get lootTitle;

  /// No description provided for @lootOpenHint.
  ///
  /// In es, this message translates to:
  /// **'Tocá el cofre para abrirlo'**
  String get lootOpenHint;

  /// No description provided for @lootKindCards.
  ///
  /// In es, this message translates to:
  /// **'Pergaminos'**
  String get lootKindCards;

  /// No description provided for @lootKindJade.
  ///
  /// In es, this message translates to:
  /// **'Bolsa de jade'**
  String get lootKindJade;

  /// No description provided for @lootKindLotus.
  ///
  /// In es, this message translates to:
  /// **'Semillas de loto'**
  String get lootKindLotus;

  /// No description provided for @lootKindUpgrade.
  ///
  /// In es, this message translates to:
  /// **'Temple'**
  String get lootKindUpgrade;

  /// No description provided for @lootKindTea.
  ///
  /// In es, this message translates to:
  /// **'Té de montaña'**
  String get lootKindTea;

  /// No description provided for @lootKindTalisman.
  ///
  /// In es, this message translates to:
  /// **'Talismán'**
  String get lootKindTalisman;

  /// No description provided for @lootHintCards.
  ///
  /// In es, this message translates to:
  /// **'Sumá una técnica a tu mazo o aprendé la forma. Un mazo chico es más predecible.'**
  String get lootHintCards;

  /// No description provided for @lootHintJade.
  ///
  /// In es, this message translates to:
  /// **'{n} de jade para el mercader del camino.'**
  String lootHintJade(int n);

  /// No description provided for @lootHintLotus.
  ///
  /// In es, this message translates to:
  /// **'{n} semillas que vuelven con vos a la escuela, aunque caigas. Abren puntos del árbol de meridianos.'**
  String lootHintLotus(int n);

  /// No description provided for @lootHintUpgrade.
  ///
  /// In es, this message translates to:
  /// **'Elegí una carta: gana +{n} para toda la subida.'**
  String lootHintUpgrade(int n);

  /// No description provided for @lootHintTea.
  ///
  /// In es, this message translates to:
  /// **'Recuperás {n} de Vida.'**
  String lootHintTea(int n);

  /// No description provided for @lootHintTalisman.
  ///
  /// In es, this message translates to:
  /// **'Elegí uno: vale para toda la subida.'**
  String get lootHintTalisman;

  /// No description provided for @lootTake.
  ///
  /// In es, this message translates to:
  /// **'Tomar'**
  String get lootTake;

  /// No description provided for @lootDrink.
  ///
  /// In es, this message translates to:
  /// **'Beber'**
  String get lootDrink;

  /// No description provided for @lootTemper.
  ///
  /// In es, this message translates to:
  /// **'Templar'**
  String get lootTemper;

  /// No description provided for @lootReroll.
  ///
  /// In es, this message translates to:
  /// **'Volver a tirar ({n})'**
  String lootReroll(int n);

  /// No description provided for @lotusGained.
  ///
  /// In es, this message translates to:
  /// **'+{n} de loto'**
  String lotusGained(int n);

  /// No description provided for @legacyTitle.
  ///
  /// In es, this message translates to:
  /// **'Legado'**
  String get legacyTitle;

  /// No description provided for @legacyHint.
  ///
  /// In es, this message translates to:
  /// **'El discípulo nº {n} te dejó algo para el camino. Elegí una herencia.'**
  String legacyHint(int n);

  /// No description provided for @legacyCard.
  ///
  /// In es, this message translates to:
  /// **'Su carta'**
  String get legacyCard;

  /// No description provided for @legacyCardUp.
  ///
  /// In es, this message translates to:
  /// **'{card} +{n}'**
  String legacyCardUp(String card, int n);

  /// No description provided for @legacyStat.
  ///
  /// In es, this message translates to:
  /// **'Lo que alcanzó'**
  String get legacyStat;

  /// No description provided for @legacyHp.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Vida máxima'**
  String legacyHp(int n);

  /// No description provided for @legacyJade.
  ///
  /// In es, this message translates to:
  /// **'+{n} de jade'**
  String legacyJade(int n);

  /// No description provided for @legacyGained.
  ///
  /// In es, this message translates to:
  /// **'Heredado: {what}'**
  String legacyGained(String what);

  /// No description provided for @talismanStartTitle.
  ///
  /// In es, this message translates to:
  /// **'Don de la escuela'**
  String get talismanStartTitle;

  /// No description provided for @talismanStartHint.
  ///
  /// In es, this message translates to:
  /// **'Los meridianos te acompañan: elegí un talismán para esta subida.'**
  String get talismanStartHint;

  /// No description provided for @stageLootTitle.
  ///
  /// In es, this message translates to:
  /// **'Botín de la etapa'**
  String get stageLootTitle;

  /// No description provided for @stageLootWins.
  ///
  /// In es, this message translates to:
  /// **'Combates ganados'**
  String get stageLootWins;

  /// No description provided for @stageLootJade.
  ///
  /// In es, this message translates to:
  /// **'Jade ganado'**
  String get stageLootJade;

  /// No description provided for @stageLootLotus.
  ///
  /// In es, this message translates to:
  /// **'Semillas de loto'**
  String get stageLootLotus;

  /// No description provided for @meridiansTitle.
  ///
  /// In es, this message translates to:
  /// **'Árbol de meridianos'**
  String get meridiansTitle;

  /// No description provided for @meridiansButton.
  ///
  /// In es, this message translates to:
  /// **'Meridianos'**
  String get meridiansButton;

  /// No description provided for @meridiansHint.
  ///
  /// In es, this message translates to:
  /// **'Cada subida trae semillas de loto, ganes o caigas. Con ellas la escuela abre puntos que ayudan a todos los discípulos que vienen.'**
  String get meridiansHint;

  /// No description provided for @meridiansBalance.
  ///
  /// In es, this message translates to:
  /// **'{n} semillas'**
  String meridiansBalance(int n);

  /// No description provided for @meridiansRealmGifts.
  ///
  /// In es, this message translates to:
  /// **'Dones del reino'**
  String get meridiansRealmGifts;

  /// No description provided for @meridiansRealmGiftsHint.
  ///
  /// In es, this message translates to:
  /// **'Cada reino del cultivo regala un don, sin gastar loto.'**
  String get meridiansRealmGiftsHint;

  /// No description provided for @meridianBranchBody.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo'**
  String get meridianBranchBody;

  /// No description provided for @meridianBranchSpirit.
  ///
  /// In es, this message translates to:
  /// **'Espíritu'**
  String get meridianBranchSpirit;

  /// No description provided for @meridianBranchTechnique.
  ///
  /// In es, this message translates to:
  /// **'Técnica'**
  String get meridianBranchTechnique;

  /// No description provided for @meridianOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir punto · {n}'**
  String meridianOpen(int n);

  /// No description provided for @meridianOpened.
  ///
  /// In es, this message translates to:
  /// **'Abierto'**
  String get meridianOpened;

  /// No description provided for @meridianNeedsRealm.
  ///
  /// In es, this message translates to:
  /// **'Requiere {realm}'**
  String meridianNeedsRealm(String realm);

  /// No description provided for @meridianNeedsPrev.
  ///
  /// In es, this message translates to:
  /// **'Primero abrí el punto anterior'**
  String get meridianNeedsPrev;

  /// No description provided for @meridianNeedsLotus.
  ///
  /// In es, this message translates to:
  /// **'Faltan {n} semillas'**
  String meridianNeedsLotus(int n);

  /// No description provided for @meridianNextRun.
  ///
  /// In es, this message translates to:
  /// **'Vale desde la próxima subida.'**
  String get meridianNextRun;

  /// No description provided for @bonusMaxHp.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Vida máxima'**
  String bonusMaxHp(int n);

  /// No description provided for @bonusFountainHeal.
  ///
  /// In es, this message translates to:
  /// **'La fuente cura {n} más'**
  String bonusFountainHeal(int n);

  /// No description provided for @bonusWinHeal.
  ///
  /// In es, this message translates to:
  /// **'Curás {n} al ganar cada combate'**
  String bonusWinHeal(int n);

  /// No description provided for @bonusStructure.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Estructura en cada combate'**
  String bonusStructure(int n);

  /// No description provided for @bonusStartJade.
  ///
  /// In es, this message translates to:
  /// **'Empezás con {n} de jade'**
  String bonusStartJade(int n);

  /// No description provided for @bonusUpgradedStarters.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Una carta inicial empieza templada} other{{n} cartas iniciales empiezan templadas}}'**
  String bonusUpgradedStarters(int n);

  /// No description provided for @bonusStartTalisman.
  ///
  /// In es, this message translates to:
  /// **'Elegís un talismán al empezar'**
  String get bonusStartTalisman;

  /// No description provided for @bonusMerchantDiscount.
  ///
  /// In es, this message translates to:
  /// **'El mercader cobra {n}% menos'**
  String bonusMerchantDiscount(int n);

  /// No description provided for @bonusRewardChoices.
  ///
  /// In es, this message translates to:
  /// **'+{n} carta para elegir en los pergaminos'**
  String bonusRewardChoices(int n);

  /// No description provided for @bonusTalismanChoices.
  ///
  /// In es, this message translates to:
  /// **'+{n} talismán para elegir en el élite'**
  String bonusTalismanChoices(int n);

  /// No description provided for @bonusRerolls.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Podés volver a tirar los pergaminos una vez por subida} other{Podés volver a tirar los pergaminos {n} veces por subida}}'**
  String bonusRerolls(int n);

  /// No description provided for @bonusLotusPct.
  ///
  /// In es, this message translates to:
  /// **'+{n}% de semillas de loto'**
  String bonusLotusPct(int n);

  /// No description provided for @bonusFirstTurnBreath.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Aliento en el primer turno'**
  String bonusFirstTurnBreath(int n);

  /// No description provided for @bonusBreathes.
  ///
  /// In es, this message translates to:
  /// **'+{n} carga de Respirar al empezar'**
  String bonusBreathes(int n);

  /// No description provided for @bonusWeaponLevel.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Las armas llegan con un nivel de temple más} other{Las armas llegan con {n} niveles de temple más}}'**
  String bonusWeaponLevel(int n);

  /// No description provided for @bonusTeaHeal.
  ///
  /// In es, this message translates to:
  /// **'El té cura {n} más'**
  String bonusTeaHeal(int n);

  /// No description provided for @bonusStageHealPct.
  ///
  /// In es, this message translates to:
  /// **'Al pasar de etapa curás {n}% más de lo que falta'**
  String bonusStageHealPct(int n);

  /// No description provided for @bonusHandSize.
  ///
  /// In es, this message translates to:
  /// **'Robás {n} carta más cada turno'**
  String bonusHandSize(int n);

  /// No description provided for @bonusTurnBreath.
  ///
  /// In es, this message translates to:
  /// **'+{n} de Aliento en cada turno'**
  String bonusTurnBreath(int n);

  /// No description provided for @bonusRetain.
  ///
  /// In es, this message translates to:
  /// **'Podés guardar {n} carta más al terminar el turno'**
  String bonusRetain(int n);

  /// No description provided for @bonusFirstStrike.
  ///
  /// In es, this message translates to:
  /// **'El primer ataque de cada turno hace +{n} de daño'**
  String bonusFirstStrike(int n);

  /// No description provided for @bonusChain.
  ///
  /// In es, this message translates to:
  /// **'Cada ataque hace +{n} de daño por cada ataque anterior del turno'**
  String bonusChain(int n);

  /// No description provided for @bonusEnemyHp.
  ///
  /// In es, this message translates to:
  /// **'Los rivales empiezan con {n} de Vida menos'**
  String bonusEnemyHp(int n);

  /// No description provided for @bonusEnemyStructure.
  ///
  /// In es, this message translates to:
  /// **'Los rivales empiezan con {n} de Estructura menos'**
  String bonusEnemyStructure(int n);

  /// No description provided for @meridianChoice.
  ///
  /// In es, this message translates to:
  /// **'Elegí uno de los dos: el otro se cierra para siempre'**
  String get meridianChoice;

  /// No description provided for @meridianChosenOther.
  ///
  /// In es, this message translates to:
  /// **'Elegiste el otro punto'**
  String get meridianChosenOther;

  /// No description provided for @meridianOr.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get meridianOr;

  /// No description provided for @resultLotus.
  ///
  /// In es, this message translates to:
  /// **'+{n} semillas de loto · la escuela tiene {total}'**
  String resultLotus(int n, int total);

  /// No description provided for @resultOffering.
  ///
  /// In es, this message translates to:
  /// **'{jade} de jade sobrante, ofrendado a la escuela: +{n}'**
  String resultOffering(int jade, int n);

  /// No description provided for @resultToMeridians.
  ///
  /// In es, this message translates to:
  /// **'Abrir meridianos'**
  String get resultToMeridians;

  /// No description provided for @schoolButton.
  ///
  /// In es, this message translates to:
  /// **'Restaurar la escuela'**
  String get schoolButton;

  /// No description provided for @schoolTitle.
  ///
  /// In es, this message translates to:
  /// **'La escuela'**
  String get schoolTitle;

  /// No description provided for @schoolHint.
  ///
  /// In es, this message translates to:
  /// **'El jade que sobra de cada subida, ganes o caigas, queda en la escuela. Con él se restauran los edificios, y cada nivel ayuda a todos los discípulos que vienen.'**
  String get schoolHint;

  /// No description provided for @schoolLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {n} de {max}'**
  String schoolLevel(int n, int max);

  /// No description provided for @schoolRuined.
  ///
  /// In es, this message translates to:
  /// **'En ruinas'**
  String get schoolRuined;

  /// No description provided for @schoolRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar · {n}'**
  String schoolRestore(int n);

  /// No description provided for @schoolNeedsJade.
  ///
  /// In es, this message translates to:
  /// **'Faltan {n} de jade'**
  String schoolNeedsJade(int n);

  /// No description provided for @schoolDone.
  ///
  /// In es, this message translates to:
  /// **'Restaurado del todo'**
  String get schoolDone;

  /// No description provided for @schoolNext.
  ///
  /// In es, this message translates to:
  /// **'Próximo nivel'**
  String get schoolNext;

  /// No description provided for @schoolGives.
  ///
  /// In es, this message translates to:
  /// **'Ya da'**
  String get schoolGives;

  /// No description provided for @schoolProgress.
  ///
  /// In es, this message translates to:
  /// **'{n} de {max} niveles restaurados'**
  String schoolProgress(int n, int max);

  /// No description provided for @resultSchoolJade.
  ///
  /// In es, this message translates to:
  /// **'{jade} de jade sobrante queda en la escuela para restaurarla'**
  String resultSchoolJade(int jade);

  /// No description provided for @cinematicSkip.
  ///
  /// In es, this message translates to:
  /// **'Tocá para saltar'**
  String get cinematicSkip;

  /// No description provided for @introBoss.
  ///
  /// In es, this message translates to:
  /// **'Guardián de la etapa'**
  String get introBoss;

  /// No description provided for @introElite.
  ///
  /// In es, this message translates to:
  /// **'Élite del camino'**
  String get introElite;

  /// No description provided for @introEscort.
  ///
  /// In es, this message translates to:
  /// **'Élite con escolta: {name}'**
  String introEscort(String name);

  /// No description provided for @menuPlay.
  ///
  /// In es, this message translates to:
  /// **'Jugar'**
  String get menuPlay;

  /// No description provided for @menuPlaySubtitle.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Tres partidas, cada una con su dificultad} =1{1 partida guardada} other{{n} partidas guardadas}}'**
  String menuPlaySubtitle(int n);

  /// No description provided for @slotsTitle.
  ///
  /// In es, this message translates to:
  /// **'Partidas'**
  String get slotsTitle;

  /// No description provided for @slotsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cada partida tiene su escuela, su registro y una dificultad fija.'**
  String get slotsSubtitle;

  /// No description provided for @slotsChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de partida'**
  String get slotsChange;

  /// No description provided for @slotName.
  ///
  /// In es, this message translates to:
  /// **'Partida {n}'**
  String slotName(int n);

  /// No description provided for @slotNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva partida'**
  String get slotNew;

  /// No description provided for @slotNewHint.
  ///
  /// In es, this message translates to:
  /// **'Elegís la dificultad una vez y queda para toda la partida.'**
  String get slotNewHint;

  /// No description provided for @slotAscents.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{sin subidas} =1{1 subida} other{{n} subidas}}{wins, plural, =0{} =1{ · 1 cumbre} other{ · {wins} cumbres}}'**
  String slotAscents(int n, int wins);

  /// No description provided for @slotClimbing.
  ///
  /// In es, this message translates to:
  /// **'Subiendo: {stage}, sala {floor}'**
  String slotClimbing(String stage, int floor);

  /// No description provided for @slotResting.
  ///
  /// In es, this message translates to:
  /// **'En la escuela, sin subida en curso'**
  String get slotResting;

  /// No description provided for @slotOptions.
  ///
  /// In es, this message translates to:
  /// **'Opciones de la partida'**
  String get slotOptions;

  /// No description provided for @slotRestart.
  ///
  /// In es, this message translates to:
  /// **'Empezar de cero'**
  String get slotRestart;

  /// No description provided for @slotDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar partida'**
  String get slotDelete;

  /// No description provided for @slotDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar la Partida {n}?'**
  String slotDeleteTitle(int n);

  /// No description provided for @slotDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Se pierde todo lo de esta partida: discípulos, registro, lotos, meridianos y la subida en curso. Las lecciones y el sonido no se tocan.'**
  String get slotDeleteBody;

  /// No description provided for @slotDeleteOk.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get slotDeleteOk;

  /// No description provided for @slotDeleteSureTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro?'**
  String get slotDeleteSureTitle;

  /// No description provided for @slotDeleteSureBody.
  ///
  /// In es, this message translates to:
  /// **'La Partida {n} desaparece para siempre. No se puede deshacer.'**
  String slotDeleteSureBody(int n);

  /// No description provided for @slotDeleteSureOk.
  ///
  /// In es, this message translates to:
  /// **'Sí, borrar para siempre'**
  String get slotDeleteSureOk;

  /// No description provided for @picoNone.
  ///
  /// In es, this message translates to:
  /// **'Sin Pico'**
  String get picoNone;

  /// No description provided for @ghostName.
  ///
  /// In es, this message translates to:
  /// **'Discípulo Perdido nº {n}'**
  String ghostName(int n);

  /// No description provided for @ghostIntro.
  ///
  /// In es, this message translates to:
  /// **'Fui el nº {n}. Caí en la sala {floor} y la niebla no me deja bajar.'**
  String ghostIntro(int n, int floor);

  /// No description provided for @ghostIntroPath.
  ///
  /// In es, this message translates to:
  /// **'Fui el nº {n}, mi camino era {path}. Caí en la sala {floor} y la niebla no me deja bajar.'**
  String ghostIntroPath(int n, String path, int floor);

  /// No description provided for @ghostRank.
  ///
  /// In es, this message translates to:
  /// **'Caído de la escuela'**
  String get ghostRank;

  /// No description provided for @foeKnown.
  ///
  /// In es, this message translates to:
  /// **'Conocés su historia: arranca dudando'**
  String get foeKnown;

  /// No description provided for @ghostReply.
  ///
  /// In es, this message translates to:
  /// **'Vine a llevarte de vuelta a la escuela.'**
  String get ghostReply;

  /// No description provided for @ghostDrop.
  ///
  /// In es, this message translates to:
  /// **'El nº {n} te deja su carta'**
  String ghostDrop(int n);

  /// No description provided for @schoolLastFallen.
  ///
  /// In es, this message translates to:
  /// **'Último caído: nº {n}'**
  String schoolLastFallen(int n);

  /// No description provided for @schoolFellTo.
  ///
  /// In es, this message translates to:
  /// **'{enemy} · sala {floor}'**
  String schoolFellTo(String enemy, int floor);

  /// No description provided for @schoolFellAt.
  ///
  /// In es, this message translates to:
  /// **'Cayó en la sala {floor}'**
  String schoolFellAt(int floor);

  /// No description provided for @schoolGhostWaits.
  ///
  /// In es, this message translates to:
  /// **'Su cinta te espera'**
  String get schoolGhostWaits;

  /// No description provided for @schoolNoFallen.
  ///
  /// In es, this message translates to:
  /// **'Nadie cayó todavía'**
  String get schoolNoFallen;

  /// No description provided for @schoolNoFallenSub.
  ///
  /// In es, this message translates to:
  /// **'La escuela entera te mira subir'**
  String get schoolNoFallenSub;

  /// No description provided for @schoolNextHito.
  ///
  /// In es, this message translates to:
  /// **'Hito · +{breath} aliento'**
  String schoolNextHito(int breath);

  /// No description provided for @schoolAllHitos.
  ///
  /// In es, this message translates to:
  /// **'Todos los hitos cumplidos'**
  String get schoolAllHitos;

  /// No description provided for @schoolHitoBest.
  ///
  /// In es, this message translates to:
  /// **'{name} · mejor {have}/{need}'**
  String schoolHitoBest(String name, int have, int need);

  /// No description provided for @effFrom.
  ///
  /// In es, this message translates to:
  /// **'Desde {name}: {bonus}'**
  String effFrom(String name, String bonus);

  /// No description provided for @chainedTag.
  ///
  /// In es, this message translates to:
  /// **'Encadena'**
  String get chainedTag;

  /// No description provided for @chainedFloat.
  ///
  /// In es, this message translates to:
  /// **'¡Cadena!'**
  String get chainedFloat;

  /// No description provided for @talEffChainBreath.
  ///
  /// In es, this message translates to:
  /// **'Cada carta que encadena desde su postura da +{n} de Aliento.'**
  String talEffChainBreath(int n);

  /// No description provided for @circleTag.
  ///
  /// In es, this message translates to:
  /// **'Cierra el círculo'**
  String get circleTag;

  /// No description provided for @circleFloat.
  ///
  /// In es, this message translates to:
  /// **'¡Círculo cerrado!'**
  String get circleFloat;

  /// No description provided for @circleSub.
  ///
  /// In es, this message translates to:
  /// **'+{breath} de Aliento · robás {draw}'**
  String circleSub(int breath, int draw);

  /// No description provided for @chestPage.
  ///
  /// In es, this message translates to:
  /// **'Entre el botín, una página suelta.'**
  String get chestPage;

  /// No description provided for @chestPageGo.
  ///
  /// In es, this message translates to:
  /// **'Guardarla y ver el botín'**
  String get chestPageGo;

  /// No description provided for @registryChronicle.
  ///
  /// In es, this message translates to:
  /// **'Crónica'**
  String get registryChronicle;

  /// No description provided for @chronicleSummary.
  ///
  /// In es, this message translates to:
  /// **'La crónica de la montaña: cada rival que cruzás deja su ficha.'**
  String get chronicleSummary;

  /// No description provided for @chronicleSealed.
  ///
  /// In es, this message translates to:
  /// **'Todavía no lo cruzaste.'**
  String get chronicleSealed;

  /// No description provided for @chronicleLost.
  ///
  /// In es, this message translates to:
  /// **'Sin etapa'**
  String get chronicleLost;

  /// No description provided for @chronicleCount.
  ///
  /// In es, this message translates to:
  /// **'Vencido {wins} · Te venció {falls}'**
  String chronicleCount(int wins, int falls);

  /// No description provided for @glossTitle.
  ///
  /// In es, this message translates to:
  /// **'Glosario'**
  String get glossTitle;

  /// No description provided for @glossRelated.
  ///
  /// In es, this message translates to:
  /// **'Ver también'**
  String get glossRelated;

  /// No description provided for @glossCardHint.
  ///
  /// In es, this message translates to:
  /// **'Mantené apretada una carta para leerla'**
  String get glossCardHint;

  /// No description provided for @glossGuard.
  ///
  /// In es, this message translates to:
  /// **'Escudo que absorbe el golpe del rival. Cada defensa cubre una altura: a la misma altura absorbe todo, a otra solo la mitad. Dura hasta el final del turno del rival.'**
  String get glossGuard;

  /// No description provided for @glossHeight.
  ///
  /// In es, this message translates to:
  /// **'Cada golpe y cada Guardia tienen altura: ↑ alta, → media, ↓ baja. Mirá la flecha del globo del rival y defendete a la misma altura.'**
  String get glossHeight;

  /// No description provided for @glossDeflect.
  ///
  /// In es, this message translates to:
  /// **'Si tu Guardia está a la altura del golpe y alcanza para cubrirlo, lo desviás (化): no recibís nada, el rival pierde Estructura y ganás Aliento para tu próximo turno. Además te deja un Contragolpe: en tu turno elegís una carta gratis, robar o +1 Flujo.'**
  String get glossDeflect;

  /// No description provided for @glossStructure.
  ///
  /// In es, this message translates to:
  /// **'El equilibrio de cada luchador. Los golpes con el hexágono violeta la bajan. Si llega a 0, queda Desequilibrado.'**
  String get glossStructure;

  /// No description provided for @glossStaggered.
  ///
  /// In es, this message translates to:
  /// **'Con la Estructura en 0, el rival pierde su próxima acción y recibe el doble de daño hasta el final de tu próximo turno. Si te pasa a vos, empezás el turno siguiente con 2 de Aliento menos.'**
  String get glossStaggered;

  /// No description provided for @glossBreath.
  ///
  /// In es, this message translates to:
  /// **'Con Aliento pagás las cartas: el número de arriba a la izquierda es su costo. Se renueva al empezar cada turno y lo que no gastás se pierde.'**
  String get glossBreath;

  /// No description provided for @glossBreathe.
  ///
  /// In es, this message translates to:
  /// **'Gastás una carga para cambiar la mano, recuperar Aliento o recuperar Estructura. Se carga al desviar, al cerrar una forma y al terminar el turno con Aliento sin gastar (tres pasos por carga, hasta dos guardadas).'**
  String get glossBreathe;

  /// No description provided for @glossStance.
  ///
  /// In es, this message translates to:
  /// **'Caballo, Arco o Vacía. Cada postura cambia lo que hacen tus cartas, y algunas cartas te mueven de una a otra.'**
  String get glossStance;

  /// No description provided for @glossDingbu.
  ///
  /// In es, this message translates to:
  /// **'Cambiás de postura pagando Aliento, una vez por turno. Tocá el sello de tu postura para usarlo.'**
  String get glossDingbu;

  /// No description provided for @glossChain.
  ///
  /// In es, this message translates to:
  /// **'La carta rinde más si la jugás desde la postura que indica («Desde…»).'**
  String get glossChain;

  /// No description provided for @glossCircle.
  ///
  /// In es, this message translates to:
  /// **'Si en un mismo turno encadenás desde las tres posturas, cerrás el círculo: ganás Aliento y robás cartas.'**
  String get glossCircle;

  /// No description provided for @glossRetain.
  ///
  /// In es, this message translates to:
  /// **'Al terminar el turno podés guardar algunas cartas en la mano en vez de descartarlas. Algunas rinden más si las retuviste.'**
  String get glossRetain;

  /// No description provided for @glossExhaust.
  ///
  /// In es, this message translates to:
  /// **'Al jugarla sale del combate y no vuelve hasta la próxima pelea.'**
  String get glossExhaust;

  /// No description provided for @glossForm.
  ///
  /// In es, this message translates to:
  /// **'Una secuencia de cartas jugadas en orden. Si la completás, se desata un golpe grande. Las defensas no la interrumpen.'**
  String get glossForm;

  /// No description provided for @glossThorns.
  ///
  /// In es, this message translates to:
  /// **'Cada carta tuya que le hace daño te quita esa Vida (las formas no). No funciona mientras está Desequilibrado.'**
  String get glossThorns;

  /// No description provided for @glossRegen.
  ///
  /// In es, this message translates to:
  /// **'Antes de cada acción recupera esa Vida. Si está Desequilibrado y pierde la acción, tampoco se cura.'**
  String get glossRegen;

  /// No description provided for @glossFury.
  ///
  /// In es, this message translates to:
  /// **'Más arriba la montaña enfurece a los rivales: después de cada acción sus golpes suman un poco más, y no se calma. Aguantar no alcanza: hay que vencerlos rápido. Desequilibrado, el rival pierde la acción y ese turno no se enfurece.'**
  String get glossFury;

  /// No description provided for @glossWrath.
  ///
  /// In es, this message translates to:
  /// **'Después de cada acción sus golpes suman ese daño, y se acumula. Desequilibrarlo lo vuelve a dormir.'**
  String get glossWrath;

  /// No description provided for @glossParry.
  ///
  /// In es, this message translates to:
  /// **'El primer golpe con daño de cada turno no le hace daño y te devuelve un poco. No funciona mientras está Desequilibrado.'**
  String get glossParry;

  /// No description provided for @glossSteal.
  ///
  /// In es, this message translates to:
  /// **'Cada golpe que te hace daño te roba jade. Si se escapa, se lo lleva; si lo vencés, lo recuperás.'**
  String get glossSteal;

  /// No description provided for @glossScales.
  ///
  /// In es, this message translates to:
  /// **'Cada golpe pierde ese daño, salvo con el rival Desequilibrado. Cada vez que lo desequilibrás pierde una escama.'**
  String get glossScales;

  /// No description provided for @termHeight.
  ///
  /// In es, this message translates to:
  /// **'Altura'**
  String get termHeight;

  /// No description provided for @termDeflect.
  ///
  /// In es, this message translates to:
  /// **'Desvío'**
  String get termDeflect;

  /// No description provided for @termStaggered.
  ///
  /// In es, this message translates to:
  /// **'Desequilibrado'**
  String get termStaggered;

  /// No description provided for @termStance.
  ///
  /// In es, this message translates to:
  /// **'Postura'**
  String get termStance;

  /// No description provided for @termChain.
  ///
  /// In es, this message translates to:
  /// **'Encadenar'**
  String get termChain;

  /// No description provided for @termCircle.
  ///
  /// In es, this message translates to:
  /// **'Círculo'**
  String get termCircle;

  /// No description provided for @termFlow.
  ///
  /// In es, this message translates to:
  /// **'Flujo'**
  String get termFlow;

  /// No description provided for @glossFlow.
  ///
  /// In es, this message translates to:
  /// **'Tu ritmo en la pelea, de 0 a 3. Sube al encadenar, desviar y cerrar formas; baja si un golpe te entra sin Guardia o terminás el turno sin jugar. Con 1, tus ataques pegan +1; con 2, robás una carta más; con 3, también un Aliento más y podés gastarlo entero en la Técnica del Camino.'**
  String get glossFlow;

  /// No description provided for @flowLevel.
  ///
  /// In es, this message translates to:
  /// **'Flujo {level} de {max}'**
  String flowLevel(int level, int max);

  /// No description provided for @flowUp.
  ///
  /// In es, this message translates to:
  /// **'Flujo {level}'**
  String flowUp(int level);

  /// No description provided for @flowMaxSub.
  ///
  /// In es, this message translates to:
  /// **'Técnica del Camino lista'**
  String get flowMaxSub;

  /// No description provided for @termRetain.
  ///
  /// In es, this message translates to:
  /// **'Retener'**
  String get termRetain;

  /// No description provided for @termExhaust.
  ///
  /// In es, this message translates to:
  /// **'Agotar'**
  String get termExhaust;

  /// No description provided for @termForm.
  ///
  /// In es, this message translates to:
  /// **'Forma'**
  String get termForm;

  /// No description provided for @termThorns.
  ///
  /// In es, this message translates to:
  /// **'Espinas'**
  String get termThorns;

  /// No description provided for @termRegen.
  ///
  /// In es, this message translates to:
  /// **'Curación'**
  String get termRegen;

  /// No description provided for @termFury.
  ///
  /// In es, this message translates to:
  /// **'Furia de la montaña'**
  String get termFury;

  /// No description provided for @termWrath.
  ///
  /// In es, this message translates to:
  /// **'Despierto'**
  String get termWrath;

  /// No description provided for @termParry.
  ///
  /// In es, this message translates to:
  /// **'Abanico'**
  String get termParry;

  /// No description provided for @termSteal.
  ///
  /// In es, this message translates to:
  /// **'Ladrón'**
  String get termSteal;

  /// No description provided for @termScales.
  ///
  /// In es, this message translates to:
  /// **'Escamas'**
  String get termScales;

  /// No description provided for @masteryButton.
  ///
  /// In es, this message translates to:
  /// **'Maestría de los caminos'**
  String get masteryButton;

  /// No description provided for @masteryTitle.
  ///
  /// In es, this message translates to:
  /// **'Maestría de los caminos'**
  String get masteryTitle;

  /// No description provided for @masteryHint.
  ///
  /// In es, this message translates to:
  /// **'Cada camino sube de nivel con las peleas que ganás con él: las élites, los jefes y la cumbre dan más. Cada nivel abre algo de ese camino para las próximas subidas.'**
  String get masteryHint;

  /// No description provided for @masteryLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {n} de {max}'**
  String masteryLevel(int n, int max);

  /// No description provided for @masteryXp.
  ///
  /// In es, this message translates to:
  /// **'{xp} de {next} de experiencia'**
  String masteryXp(int xp, int next);

  /// No description provided for @masteryFull.
  ///
  /// In es, this message translates to:
  /// **'Maestría completa'**
  String get masteryFull;

  /// No description provided for @masteryAwakening.
  ///
  /// In es, this message translates to:
  /// **'Despertar {name}'**
  String masteryAwakening(String name);

  /// No description provided for @masteryWeapon.
  ///
  /// In es, this message translates to:
  /// **'{name} nivel 3'**
  String masteryWeapon(String name);

  /// No description provided for @masteryShrine.
  ///
  /// In es, this message translates to:
  /// **'Maestría {n}/{max}'**
  String masteryShrine(int n, int max);

  /// No description provided for @masteryGained.
  ///
  /// In es, this message translates to:
  /// **'{path}: +{xp} de maestría · nivel {n}'**
  String masteryGained(String path, int xp, int n);

  /// No description provided for @masteryUp.
  ///
  /// In es, this message translates to:
  /// **'Se abre: {list}'**
  String masteryUp(String list);

  /// No description provided for @introOk.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get introOk;

  /// No description provided for @introNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get introNew;

  /// No description provided for @introHelp.
  ///
  /// In es, this message translates to:
  /// **'Cómo funciona'**
  String get introHelp;

  /// No description provided for @introWhoMaster.
  ///
  /// In es, this message translates to:
  /// **'MAESTRO SONG'**
  String get introWhoMaster;

  /// No description provided for @introWhoTie.
  ///
  /// In es, this message translates to:
  /// **'MAESTRO TIE'**
  String get introWhoTie;

  /// No description provided for @introWhoShuang.
  ///
  /// In es, this message translates to:
  /// **'SHUANG, DEL AVE AZUL'**
  String get introWhoShuang;

  /// No description provided for @introMeridiansQuote.
  ///
  /// In es, this message translates to:
  /// **'«El aliento se ordena de a poco, punto por punto. Lo que abras acá lo hereda cada discípulo que suba después de vos.»'**
  String get introMeridiansQuote;

  /// No description provided for @introMeridians1.
  ///
  /// In es, this message translates to:
  /// **'Cada subida trae semillas de loto, ganes o caigas.'**
  String get introMeridians1;

  /// No description provided for @introMeridians2.
  ///
  /// In es, this message translates to:
  /// **'Con ellas abrís puntos en tres ramas: Cuerpo, Espíritu y Técnica. Cada punto pide el anterior.'**
  String get introMeridians2;

  /// No description provided for @introMeridians3.
  ///
  /// In es, this message translates to:
  /// **'En algunas filas hay que elegir uno de dos puntos: el otro se cierra para siempre.'**
  String get introMeridians3;

  /// No description provided for @introMeridians4.
  ///
  /// In es, this message translates to:
  /// **'Los puntos de más arriba piden un reino del cultivo: se llega subiendo más alto.'**
  String get introMeridians4;

  /// No description provided for @introSchoolQuote.
  ///
  /// In es, this message translates to:
  /// **'«Traeme jade y la escuela vuelve a ponerse de pie. El martillo se acuerda solo.»'**
  String get introSchoolQuote;

  /// No description provided for @introSchool1.
  ///
  /// In es, this message translates to:
  /// **'El jade que te sobra al terminar una subida queda en la escuela, ganes o caigas.'**
  String get introSchool1;

  /// No description provided for @introSchool2.
  ///
  /// In es, this message translates to:
  /// **'Con él se restauran cinco edificios de tres niveles: enfermería, casa de té, forja, biblioteca y patio.'**
  String get introSchool2;

  /// No description provided for @introSchool3.
  ///
  /// In es, this message translates to:
  /// **'Cada nivel le da un don a todos los discípulos que suban después.'**
  String get introSchool3;

  /// No description provided for @introMasteryQuote.
  ///
  /// In es, this message translates to:
  /// **'«Te vi pelear. Un camino no se aprende mirando: se aprende ganando con él.»'**
  String get introMasteryQuote;

  /// No description provided for @introMastery1.
  ///
  /// In es, this message translates to:
  /// **'Tigre, Serpiente y Grulla suben de nivel por separado, con las peleas que ganás con cada uno.'**
  String get introMastery1;

  /// No description provided for @introMastery2.
  ///
  /// In es, this message translates to:
  /// **'Las élites, los jefes y la cumbre dan más experiencia. Escapar no da nada.'**
  String get introMastery2;

  /// No description provided for @introMastery3.
  ///
  /// In es, this message translates to:
  /// **'Cada nivel abre algo de ese camino para las próximas subidas: cartas raras, el cuarto despertar, el arma a nivel 3 y la carta legendaria.'**
  String get introMastery3;

  /// No description provided for @introProgressQuote.
  ///
  /// In es, this message translates to:
  /// **'«Mirá cuánto creció la escuela desde que llegaste, y cuánto falta todavía.»'**
  String get introProgressQuote;

  /// No description provided for @introProgress1.
  ///
  /// In es, this message translates to:
  /// **'Acá ves todo de un vistazo: el cultivo, los meridianos, la escuela, la maestría, las cumbres y la historia.'**
  String get introProgress1;

  /// No description provided for @introProgress2.
  ///
  /// In es, this message translates to:
  /// **'Tocá cada parte para ir a verla.'**
  String get introProgress2;

  /// No description provided for @introProgress3.
  ///
  /// In es, this message translates to:
  /// **'Ganar con cada camino cuenta su propio final.'**
  String get introProgress3;

  /// No description provided for @progressTitle.
  ///
  /// In es, this message translates to:
  /// **'Camino recorrido'**
  String get progressTitle;

  /// No description provided for @progressTotal.
  ///
  /// In es, this message translates to:
  /// **'{pct}% del camino'**
  String progressTotal(int pct);

  /// No description provided for @progressRealm.
  ///
  /// In es, this message translates to:
  /// **'Cultivo'**
  String get progressRealm;

  /// No description provided for @progressRealmSub.
  ///
  /// In es, this message translates to:
  /// **'{name} · reino {n} de {max}'**
  String progressRealmSub(String name, int n, int max);

  /// No description provided for @progressMeridiansSub.
  ///
  /// In es, this message translates to:
  /// **'{n} de {max} puntos abiertos'**
  String progressMeridiansSub(int n, int max);

  /// No description provided for @progressMasterySub.
  ///
  /// In es, this message translates to:
  /// **'{n} de {max} niveles entre los tres caminos'**
  String progressMasterySub(int n, int max);

  /// No description provided for @progressSummits.
  ///
  /// In es, this message translates to:
  /// **'Cumbres'**
  String get progressSummits;

  /// No description provided for @progressSummitsSub.
  ///
  /// In es, this message translates to:
  /// **'{n} de {max} caminos llegaron a la cumbre'**
  String progressSummitsSub(int n, int max);

  /// No description provided for @progressPicos.
  ///
  /// In es, this message translates to:
  /// **'Picos'**
  String get progressPicos;

  /// No description provided for @progressPicosSub.
  ///
  /// In es, this message translates to:
  /// **'Pico {n} de {max} abierto'**
  String progressPicosSub(int n, int max);

  /// No description provided for @progressPicosNone.
  ///
  /// In es, this message translates to:
  /// **'Se abren al ganar en Normal'**
  String get progressPicosNone;

  /// No description provided for @progressStory.
  ///
  /// In es, this message translates to:
  /// **'Historia'**
  String get progressStory;

  /// No description provided for @progressStorySub.
  ///
  /// In es, this message translates to:
  /// **'{n} de {max} pergaminos'**
  String progressStorySub(int n, int max);

  /// No description provided for @storyNew.
  ///
  /// In es, this message translates to:
  /// **'Historia'**
  String get storyNew;

  /// No description provided for @storyTitle.
  ///
  /// In es, this message translates to:
  /// **'Historia de {who}'**
  String storyTitle(String who);

  /// No description provided for @storyCount.
  ///
  /// In es, this message translates to:
  /// **'{n} de {max}'**
  String storyCount(int n, int max);

  /// No description provided for @storyListen.
  ///
  /// In es, this message translates to:
  /// **'Escuchar a {who}'**
  String storyListen(String who);

  /// No description provided for @storyDone.
  ///
  /// In es, this message translates to:
  /// **'Ya te contó todo.'**
  String get storyDone;

  /// No description provided for @storyWaitAscent.
  ///
  /// In es, this message translates to:
  /// **'Sigue contando después de tu próxima subida.'**
  String get storyWaitAscent;

  /// No description provided for @storyWaitLevel.
  ///
  /// In es, this message translates to:
  /// **'Sigue contando con el edificio en nivel {level}.'**
  String storyWaitLevel(int level);

  /// No description provided for @storyWaitSummit.
  ///
  /// In es, this message translates to:
  /// **'El último capítulo lo cuenta después de que hagas cumbre.'**
  String get storyWaitSummit;

  /// No description provided for @recapWho.
  ///
  /// In es, this message translates to:
  /// **'El maestro Song'**
  String get recapWho;

  /// No description provided for @dreamTitle.
  ///
  /// In es, this message translates to:
  /// **'El sueño se levanta'**
  String get dreamTitle;

  /// No description provided for @dreamCalm.
  ///
  /// In es, this message translates to:
  /// **'El Dragón Dormido cierra los ojos. Sobre la nieve, su aliento toma la forma de un muchacho con una cinta como la tuya.'**
  String get dreamCalm;

  /// No description provided for @dreamBroth.
  ///
  /// In es, this message translates to:
  /// **'Bebés el caldo de Ming: la Vida vuelve entera.'**
  String get dreamBroth;

  /// No description provided for @dreamBreath.
  ///
  /// In es, this message translates to:
  /// **'Respirás hondo: la Vida vuelve entera.'**
  String get dreamBreath;

  /// No description provided for @dreamBlade.
  ///
  /// In es, this message translates to:
  /// **'La hoja de escama de Tie zumba en tu mano.'**
  String get dreamBlade;

  /// No description provided for @dreamGo.
  ///
  /// In es, this message translates to:
  /// **'Enfrentar al Primer Discípulo'**
  String get dreamGo;

  /// No description provided for @progressTrue.
  ///
  /// In es, this message translates to:
  /// **'Final verdadero'**
  String get progressTrue;

  /// No description provided for @progressTrueSub.
  ///
  /// In es, this message translates to:
  /// **'Los tres finales, el Pico {pico} ganado y la escuela entera restaurada.'**
  String progressTrueSub(int pico);

  /// No description provided for @progressTrueReady.
  ///
  /// In es, this message translates to:
  /// **'Todo listo: en la próxima subida, algo más espera en la cumbre.'**
  String get progressTrueReady;

  /// No description provided for @progressTrueDone.
  ///
  /// In es, this message translates to:
  /// **'Lo viste: el dragón duerme sin soñar.'**
  String get progressTrueDone;

  /// No description provided for @trialChallenge.
  ///
  /// In es, this message translates to:
  /// **'Reto: {text} (+{jade} jade)'**
  String trialChallenge(String text, int jade);

  /// No description provided for @trialMet.
  ///
  /// In es, this message translates to:
  /// **'¡Reto cumplido!'**
  String get trialMet;

  /// No description provided for @trialFailed.
  ///
  /// In es, this message translates to:
  /// **'Reto perdido'**
  String get trialFailed;

  /// No description provided for @trialSpoils.
  ///
  /// In es, this message translates to:
  /// **'Reto cumplido: +{jade} jade'**
  String trialSpoils(int jade);

  /// No description provided for @intentHidden.
  ///
  /// In es, this message translates to:
  /// **'Oculto en la niebla'**
  String get intentHidden;

  /// No description provided for @reactionTag.
  ///
  /// In es, this message translates to:
  /// **'¡Reacciona!'**
  String get reactionTag;

  /// No description provided for @bellIn.
  ///
  /// In es, this message translates to:
  /// **'Campana en {n}'**
  String bellIn(int n);

  /// No description provided for @bellNow.
  ///
  /// In es, this message translates to:
  /// **'Repica al terminar'**
  String get bellNow;

  /// No description provided for @bellTolled.
  ///
  /// In es, this message translates to:
  /// **'¡Campana!'**
  String get bellTolled;

  /// No description provided for @bellTolledDetail.
  ///
  /// In es, this message translates to:
  /// **'−{taken} a vos, −{damage} a cada rival'**
  String bellTolledDetail(int taken, int damage);

  /// No description provided for @allyShielded.
  ///
  /// In es, this message translates to:
  /// **'Cubre a su compañero'**
  String get allyShielded;

  /// No description provided for @allyHealed.
  ///
  /// In es, this message translates to:
  /// **'Cura a su compañero'**
  String get allyHealed;

  /// No description provided for @markRevenge.
  ///
  /// In es, this message translates to:
  /// **'Revancha: {enemy} venció aquí al discípulo {n}. Vencelo: +{jade} jade'**
  String markRevenge(String enemy, int n, int jade);

  /// No description provided for @markShuang.
  ///
  /// In es, this message translates to:
  /// **'Atajo de Shuang: ella ya pasó por acá y los rivales arrancan con {pct}% menos de Vida'**
  String markShuang(int pct);

  /// No description provided for @memorialHere.
  ///
  /// In es, this message translates to:
  /// **'Aquí cayó el discípulo {n}'**
  String memorialHere(int n);

  /// No description provided for @memorialFoe.
  ///
  /// In es, this message translates to:
  /// **'ante {enemy}'**
  String memorialFoe(String enemy);

  /// No description provided for @revengeSpoils.
  ///
  /// In es, this message translates to:
  /// **'Revancha: +{jade} jade'**
  String revengeSpoils(int jade);

  /// No description provided for @dayMorning.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get dayMorning;

  /// No description provided for @dayNoon.
  ///
  /// In es, this message translates to:
  /// **'Mediodía'**
  String get dayNoon;

  /// No description provided for @dayDusk.
  ///
  /// In es, this message translates to:
  /// **'Atardecer'**
  String get dayDusk;

  /// No description provided for @thinAirName.
  ///
  /// In es, this message translates to:
  /// **'Aire fino'**
  String get thinAirName;

  /// No description provided for @thinAirLine.
  ///
  /// In es, this message translates to:
  /// **'Aire fino: {n} de Aliento menos por turno hasta que respires.'**
  String thinAirLine(int n);

  /// No description provided for @picoMark.
  ///
  /// In es, this message translates to:
  /// **'Marca en el Pico {n}: {path}'**
  String picoMark(String path, int n);

  /// No description provided for @dailyTitle.
  ///
  /// In es, this message translates to:
  /// **'Desafío de hoy'**
  String get dailyTitle;

  /// No description provided for @dailySub.
  ///
  /// In es, this message translates to:
  /// **'{path} · la misma montaña para todos'**
  String dailySub(String path);

  /// No description provided for @dailyGo.
  ///
  /// In es, this message translates to:
  /// **'Subir'**
  String get dailyGo;

  /// No description provided for @dailyDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho: piso {floor} de {floors}'**
  String dailyDone(int floor, int floors);

  /// No description provided for @dailyWon.
  ///
  /// In es, this message translates to:
  /// **'Hecho: llegaste a la cumbre'**
  String get dailyWon;

  /// No description provided for @dailyStarted.
  ///
  /// In es, this message translates to:
  /// **'Empezado: hay un solo intento por día'**
  String get dailyStarted;

  /// No description provided for @dailyTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Mañana, otra montaña'**
  String get dailyTomorrow;

  /// No description provided for @dailyStartTitle.
  ///
  /// In es, this message translates to:
  /// **'Desafío de hoy'**
  String get dailyStartTitle;

  /// No description provided for @dailyStartBody.
  ///
  /// In es, this message translates to:
  /// **'Subís con el {path} desde el principio, en Normal y sin nada de la escuela: ni meridianos, ni edificios, ni hilos. Hay un solo intento por día y no deja nada en la partida.'**
  String dailyStartBody(String path);

  /// No description provided for @dailyStartOk.
  ///
  /// In es, this message translates to:
  /// **'Subir'**
  String get dailyStartOk;

  /// No description provided for @dailyTablet.
  ///
  /// In es, this message translates to:
  /// **'Desafío diario'**
  String get dailyTablet;

  /// No description provided for @dailyRelay.
  ///
  /// In es, this message translates to:
  /// **'Mañana la montaña será otra.'**
  String get dailyRelay;

  /// No description provided for @dailyBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a la escuela'**
  String get dailyBack;

  /// No description provided for @dailyStreak.
  ///
  /// In es, this message translates to:
  /// **'Racha de {n} días'**
  String dailyStreak(int n);

  /// No description provided for @progressDaily.
  ///
  /// In es, this message translates to:
  /// **'Desafío diario'**
  String get progressDaily;

  /// No description provided for @progressDailyNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no jugaste ninguno'**
  String get progressDailyNone;

  /// No description provided for @progressDailySub.
  ///
  /// In es, this message translates to:
  /// **'{played} jugados · {won} cumbres · racha de {streak}'**
  String progressDailySub(int played, int won, int streak);

  /// No description provided for @tollFree.
  ///
  /// In es, this message translates to:
  /// **'Sendero llano'**
  String get tollFree;

  /// No description provided for @tollFreeCost.
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get tollFreeCost;

  /// No description provided for @tollJade.
  ///
  /// In es, this message translates to:
  /// **'Puente de peaje'**
  String get tollJade;

  /// No description provided for @tollBreath.
  ///
  /// In es, this message translates to:
  /// **'Cuesta empinada'**
  String get tollBreath;

  /// No description provided for @tollBreathCost.
  ///
  /// In es, this message translates to:
  /// **'−{n} Aliento'**
  String tollBreathCost(int n);

  /// No description provided for @tollKey.
  ///
  /// In es, this message translates to:
  /// **'Senda oculta'**
  String get tollKey;

  /// No description provided for @tollKeyCost.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 llave} other{{n} llaves}}'**
  String tollKeyCost(int n);

  /// No description provided for @tollJadeLine.
  ///
  /// In es, this message translates to:
  /// **'Pagás {n} de jade. Del otro lado, la pelea paga con talismán.'**
  String tollJadeLine(int n);

  /// No description provided for @tollBreathLine.
  ///
  /// In es, this message translates to:
  /// **'Llegás sin aire: empezás con {n} de Aliento menos. Un rival fuerte que da talismán y una llave.'**
  String tollBreathLine(int n);

  /// No description provided for @tollKeyLine.
  ///
  /// In es, this message translates to:
  /// **'Usás una llave. Del otro lado, un cofre sellado, sin pelea.'**
  String get tollKeyLine;

  /// No description provided for @tollNoJade.
  ///
  /// In es, this message translates to:
  /// **'Te falta jade para el peaje.'**
  String get tollNoJade;

  /// No description provided for @tollNoKey.
  ///
  /// In es, this message translates to:
  /// **'Necesitás una llave.'**
  String get tollNoKey;

  /// No description provided for @keysCount.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 llave} other{{n} llaves}}'**
  String keysCount(int n);

  /// No description provided for @keyGained.
  ///
  /// In es, this message translates to:
  /// **'+{n} llave'**
  String keyGained(int n);

  /// No description provided for @signTracks.
  ///
  /// In es, this message translates to:
  /// **'Huellas frescas'**
  String get signTracks;

  /// No description provided for @signVoices.
  ///
  /// In es, this message translates to:
  /// **'Voces'**
  String get signVoices;

  /// No description provided for @signSmoke.
  ///
  /// In es, this message translates to:
  /// **'Humo'**
  String get signSmoke;

  /// No description provided for @signBells.
  ///
  /// In es, this message translates to:
  /// **'Campanilla'**
  String get signBells;

  /// No description provided for @signBanner.
  ///
  /// In es, this message translates to:
  /// **'Estandarte rasgado'**
  String get signBanner;

  /// No description provided for @signSeal.
  ///
  /// In es, this message translates to:
  /// **'Puerta sellada'**
  String get signSeal;

  /// No description provided for @signTracksHint.
  ///
  /// In es, this message translates to:
  /// **'Pisadas en el barro, recientes.'**
  String get signTracksHint;

  /// No description provided for @signVoicesHint.
  ///
  /// In es, this message translates to:
  /// **'Se oyen voces más adelante. No se entiende qué dicen.'**
  String get signVoicesHint;

  /// No description provided for @signSmokeHint.
  ///
  /// In es, this message translates to:
  /// **'Sube humo entre los árboles: alguien encendió un fuego.'**
  String get signSmokeHint;

  /// No description provided for @signBellsHint.
  ///
  /// In es, this message translates to:
  /// **'Suena una campanilla, como de mulas cargadas.'**
  String get signBellsHint;

  /// No description provided for @signBannerHint.
  ///
  /// In es, this message translates to:
  /// **'Un estandarte rasgado marca el paso de alguien fuerte.'**
  String get signBannerHint;

  /// No description provided for @signSealHint.
  ///
  /// In es, this message translates to:
  /// **'Entre las rocas, una puerta de piedra con cerradura.'**
  String get signSealHint;

  /// No description provided for @bambooName.
  ///
  /// In es, this message translates to:
  /// **'Bambú'**
  String get bambooName;

  /// No description provided for @bambooLine.
  ///
  /// In es, this message translates to:
  /// **'Bambú: arrancás la pelea con {n} de Guardia; cada rival, todavía más cubierto.'**
  String bambooLine(int n);

  /// No description provided for @stageRuleTitle.
  ///
  /// In es, this message translates to:
  /// **'Regla de la etapa · {name}'**
  String stageRuleTitle(String name);

  /// No description provided for @stageRuleBamboo.
  ///
  /// In es, this message translates to:
  /// **'Vos y los rivales arrancan cada pelea cubiertos por el bambú: vos con {n} de Guardia, ellos con mucha más. Usá el primer turno para prepararte; tus golpes rinden más desde el segundo.'**
  String stageRuleBamboo(int n);

  /// No description provided for @stageRuleBells.
  ///
  /// In es, this message translates to:
  /// **'En las peleas repica una campana cada {n} turnos y golpea a todos. Tené Guardia cuando suene.'**
  String stageRuleBells(int n);

  /// No description provided for @stageRuleThinAir.
  ///
  /// In es, this message translates to:
  /// **'Cada pelea arranca con {n} de Aliento menos por turno, hasta que respirás. Respirar temprano rinde.'**
  String stageRuleThinAir(int n);

  /// No description provided for @blessingTitle.
  ///
  /// In es, this message translates to:
  /// **'El lugar te bendice'**
  String get blessingTitle;

  /// No description provided for @blessingHint.
  ///
  /// In es, this message translates to:
  /// **'Dominaste este tramo de la montaña. Elegí una bendición: dura hasta que dejes la etapa.'**
  String get blessingHint;

  /// No description provided for @talismanBlessing.
  ///
  /// In es, this message translates to:
  /// **'Bendición · esta etapa'**
  String get talismanBlessing;

  /// No description provided for @dominionTitle.
  ///
  /// In es, this message translates to:
  /// **'Dominio del lugar'**
  String get dominionTitle;

  /// No description provided for @dominionLine.
  ///
  /// In es, this message translates to:
  /// **'Dominio {n} de {next}.'**
  String dominionLine(int n, int next);

  /// No description provided for @dominionFull.
  ///
  /// In es, this message translates to:
  /// **'Dominio completo: ya tenés las bendiciones de esta etapa.'**
  String get dominionFull;

  /// No description provided for @dominionHow.
  ///
  /// In es, this message translates to:
  /// **'Cada pelea ganada suma 1 y el élite, 2. En cada umbral elegís una bendición del lugar, que dura hasta dejar la etapa.'**
  String get dominionHow;

  /// No description provided for @askTag.
  ///
  /// In es, this message translates to:
  /// **'Pregunta'**
  String get askTag;

  /// No description provided for @askVariety.
  ///
  /// In es, this message translates to:
  /// **'Golpeá con {n} tipos distintos'**
  String askVariety(int n);

  /// No description provided for @askDamage.
  ///
  /// In es, this message translates to:
  /// **'Hacele {n} de daño'**
  String askDamage(int n);

  /// No description provided for @askStill.
  ///
  /// In es, this message translates to:
  /// **'No lo golpees'**
  String get askStill;

  /// No description provided for @askFlurry.
  ///
  /// In es, this message translates to:
  /// **'Golpealo {n} veces'**
  String askFlurry(int n);

  /// No description provided for @askGuard.
  ///
  /// In es, this message translates to:
  /// **'Terminá con {n} de Guardia'**
  String askGuard(int n);

  /// No description provided for @askBreathe.
  ///
  /// In es, this message translates to:
  /// **'Respirá'**
  String get askBreathe;

  /// No description provided for @askShift.
  ///
  /// In es, this message translates to:
  /// **'Cambiá de postura'**
  String get askShift;

  /// No description provided for @askForm.
  ///
  /// In es, this message translates to:
  /// **'Completá una forma'**
  String get askForm;

  /// No description provided for @askAnswered.
  ///
  /// In es, this message translates to:
  /// **'Respondida: no pega'**
  String get askAnswered;

  /// No description provided for @askAnsweredPop.
  ///
  /// In es, this message translates to:
  /// **'¡Respondida!'**
  String get askAnsweredPop;

  /// No description provided for @askFailedPop.
  ///
  /// In es, this message translates to:
  /// **'Sin responder'**
  String get askFailedPop;

  /// No description provided for @askHint.
  ///
  /// In es, this message translates to:
  /// **'Pregunta del élite: si la respondés en este turno, su golpe no sale y ganás Flujo. Si no, pega {n} más.'**
  String askHint(int n);

  /// No description provided for @momentRoar.
  ///
  /// In es, this message translates to:
  /// **'Perdés la Guardia y {n} de Aliento el próximo turno'**
  String momentRoar(int n);

  /// No description provided for @momentShatter.
  ///
  /// In es, this message translates to:
  /// **'Tus formas en curso vuelven a 0'**
  String get momentShatter;

  /// No description provided for @momentFrost.
  ///
  /// In es, this message translates to:
  /// **'Robás {n} cartas menos el próximo turno'**
  String momentFrost(int n);

  /// No description provided for @momentStrike.
  ///
  /// In es, this message translates to:
  /// **'Te golpea por {n}'**
  String momentStrike(int n);

  /// No description provided for @campKeepTitle.
  ///
  /// In es, this message translates to:
  /// **'Una bendición viaja con vos'**
  String get campKeepTitle;

  /// No description provided for @campKeepHint.
  ///
  /// In es, this message translates to:
  /// **'Las demás se quedan en este lugar. Elegí cuál te llevás a la etapa siguiente.'**
  String get campKeepHint;

  /// No description provided for @actTitle.
  ///
  /// In es, this message translates to:
  /// **'{act} · Sala {n} de {total}'**
  String actTitle(String act, int n, int total);

  /// No description provided for @actLabel.
  ///
  /// In es, this message translates to:
  /// **'Tramo {n}'**
  String actLabel(int n);

  /// Piso más alto al que se llegó con un camino (en el santuario).
  ///
  /// In es, this message translates to:
  /// **'récord: piso {floor}'**
  String pathRecord(int floor);

  /// No description provided for @baoStall.
  ///
  /// In es, this message translates to:
  /// **'Puesto de Tío Bao'**
  String get baoStall;

  /// No description provided for @baoStallHint.
  ///
  /// In es, this message translates to:
  /// **'Se oye la campanilla de Tío Bao: su puesto está abierto.'**
  String get baoStallHint;

  /// En la tarjeta de la puerta elegida: lo que se ve de lejos detrás de ella.
  ///
  /// In es, this message translates to:
  /// **'Más allá: {what}.'**
  String mapBeyond(String what);

  /// Tío Bao recuerda la última carta que se le compró.
  ///
  /// In es, this message translates to:
  /// **'«¿Te sirvió {card}? Me acuerdo de lo que llevás.»'**
  String baoRemembers(String card);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
