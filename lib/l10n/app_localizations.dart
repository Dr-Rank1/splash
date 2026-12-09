import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sw.dart';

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
    Locale('sw'),
  ];

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'ACCURACY'**
  String get accuracy;

  /// No description provided for @achBilliardDesc.
  ///
  /// In en, this message translates to:
  /// **'Score bullseye via mirror or bumper bank.'**
  String get achBilliardDesc;

  /// No description provided for @achBilliardTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank Wizard'**
  String get achBilliardTitle;

  /// No description provided for @achBlitzDesc.
  ///
  /// In en, this message translates to:
  /// **'Clear 4+ targets in one 60s Blitz.'**
  String get achBlitzDesc;

  /// No description provided for @achBlitzTitle.
  ///
  /// In en, this message translates to:
  /// **'Blitz Sprinter'**
  String get achBlitzTitle;

  /// No description provided for @achChampionDesc.
  ///
  /// In en, this message translates to:
  /// **'Earn every campaign star.'**
  String get achChampionDesc;

  /// No description provided for @achChampionTitle.
  ///
  /// In en, this message translates to:
  /// **'Grand Champion'**
  String get achChampionTitle;

  /// No description provided for @achievementChipCoins.
  ///
  /// In en, this message translates to:
  /// **'{title} (+{coins})'**
  String achievementChipCoins(String title, int coins);

  /// No description provided for @achComboDesc.
  ///
  /// In en, this message translates to:
  /// **'Hold 25x bullseyes in one streak.'**
  String get achComboDesc;

  /// No description provided for @achComboTitle.
  ///
  /// In en, this message translates to:
  /// **'Melody Streak'**
  String get achComboTitle;

  /// No description provided for @achDailyDesc.
  ///
  /// In en, this message translates to:
  /// **'Beat any Daily Seed Challenge.'**
  String get achDailyDesc;

  /// No description provided for @achDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Regular'**
  String get achDailyTitle;

  /// No description provided for @achGentlemanDesc.
  ///
  /// In en, this message translates to:
  /// **'Win a closed-lid stage cleanly without hitting the lid.'**
  String get achGentlemanDesc;

  /// No description provided for @achGentlemanTitle.
  ///
  /// In en, this message translates to:
  /// **'Lid Gentleman'**
  String get achGentlemanTitle;

  /// No description provided for @achSniperDesc.
  ///
  /// In en, this message translates to:
  /// **'100% accuracy & 0 floor spill win.'**
  String get achSniperDesc;

  /// No description provided for @achSniperTitle.
  ///
  /// In en, this message translates to:
  /// **'Sniper Clean'**
  String get achSniperTitle;

  /// No description provided for @achStealthDesc.
  ///
  /// In en, this message translates to:
  /// **'Clear a Stealth round under 40% noise.'**
  String get achStealthDesc;

  /// No description provided for @achStealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Silent Ninja'**
  String get achStealthTitle;

  /// No description provided for @adSpin.
  ///
  /// In en, this message translates to:
  /// **'Ad Spin'**
  String get adSpin;

  /// No description provided for @allowPortrait.
  ///
  /// In en, this message translates to:
  /// **'Allow Portrait Play'**
  String get allowPortrait;

  /// No description provided for @allowPortraitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock one-handed portrait screen orientation'**
  String get allowPortraitSubtitle;

  /// No description provided for @appTheme.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get appTheme;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Splash!'**
  String get appTitle;

  /// No description provided for @arcadeModes.
  ///
  /// In en, this message translates to:
  /// **'Arcade Modes'**
  String get arcadeModes;

  /// No description provided for @blitz60s.
  ///
  /// In en, this message translates to:
  /// **'60s Blitz'**
  String get blitz60s;

  /// No description provided for @blitzBadge.
  ///
  /// In en, this message translates to:
  /// **'Blitz #{cleared} • {sec}s'**
  String blitzBadge(int cleared, int sec);

  /// No description provided for @blitzSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick target—fill fast before time runs out!'**
  String get blitzSubtitle;

  /// No description provided for @blitzTitle.
  ///
  /// In en, this message translates to:
  /// **'Blitz #{n} • {title}'**
  String blitzTitle(int n, String title);

  /// No description provided for @bonusPrizeWheel.
  ///
  /// In en, this message translates to:
  /// **'Bonus Prize Wheel'**
  String get bonusPrizeWheel;

  /// No description provided for @bossRush.
  ///
  /// In en, this message translates to:
  /// **'Boss Rush'**
  String get bossRush;

  /// No description provided for @bossRushTitle.
  ///
  /// In en, this message translates to:
  /// **'Boss #{n} • {title}'**
  String bossRushTitle(int n, String title);

  /// No description provided for @brandSplash.
  ///
  /// In en, this message translates to:
  /// **'SPLASH!'**
  String get brandSplash;

  /// No description provided for @bullseye.
  ///
  /// In en, this message translates to:
  /// **'BULLSEYE'**
  String get bullseye;

  /// No description provided for @burst.
  ///
  /// In en, this message translates to:
  /// **'Burst'**
  String get burst;

  /// No description provided for @burst1Hint.
  ///
  /// In en, this message translates to:
  /// **'Charge & release into the Blue Portal!'**
  String get burst1Hint;

  /// No description provided for @burst1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Hold FLOW to charge a concentrated water burst, release to teleport!'**
  String get burst1Subtitle;

  /// No description provided for @burst1Title.
  ///
  /// In en, this message translates to:
  /// **'Burst #{n} • Portal Shot'**
  String burst1Title(int n);

  /// No description provided for @burst2Hint.
  ///
  /// In en, this message translates to:
  /// **'Charge power & release toward the top mirror!'**
  String get burst2Hint;

  /// No description provided for @burst2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Charge a tight burst and ricochet cleanly off the top Mirror!'**
  String get burst2Subtitle;

  /// No description provided for @burst2Title.
  ///
  /// In en, this message translates to:
  /// **'Burst #{n} • Mirror Bank'**
  String burst2Title(int n);

  /// No description provided for @burst3Hint.
  ///
  /// In en, this message translates to:
  /// **'Hold FLOW to charge, release near the vortex rim!'**
  String get burst3Hint;

  /// No description provided for @burst3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Charge burst through the Zero-G Vortex to curve behind blocks!'**
  String get burst3Subtitle;

  /// No description provided for @burst3Title.
  ///
  /// In en, this message translates to:
  /// **'Burst #{n} • Vortex Curve'**
  String burst3Title(int n);

  /// No description provided for @burstBadge.
  ///
  /// In en, this message translates to:
  /// **'Burst #{n}'**
  String burstBadge(int n);

  /// No description provided for @calloutBankBullseye.
  ///
  /// In en, this message translates to:
  /// **'BANK BULLSEYE!'**
  String get calloutBankBullseye;

  /// No description provided for @calloutBankShot.
  ///
  /// In en, this message translates to:
  /// **'BANK SHOT!'**
  String get calloutBankShot;

  /// No description provided for @calloutBubblePop.
  ///
  /// In en, this message translates to:
  /// **'+{count} POP!'**
  String calloutBubblePop(int count);

  /// No description provided for @calloutBullseye.
  ///
  /// In en, this message translates to:
  /// **'BULLSEYE 1.5x'**
  String get calloutBullseye;

  /// No description provided for @calloutCoins.
  ///
  /// In en, this message translates to:
  /// **'+{count} COINS!'**
  String calloutCoins(int count);

  /// No description provided for @calloutExtraTime.
  ///
  /// In en, this message translates to:
  /// **'+40% TIME!'**
  String get calloutExtraTime;

  /// No description provided for @calloutKnock.
  ///
  /// In en, this message translates to:
  /// **'+2 KNOCK!'**
  String get calloutKnock;

  /// No description provided for @calloutLockOpened.
  ///
  /// In en, this message translates to:
  /// **'LOCK OPENED!'**
  String get calloutLockOpened;

  /// No description provided for @calloutMeow.
  ///
  /// In en, this message translates to:
  /// **'MEOW!'**
  String get calloutMeow;

  /// No description provided for @calloutReserveTank.
  ///
  /// In en, this message translates to:
  /// **'+30% TANK!'**
  String get calloutReserveTank;

  /// No description provided for @calloutSensorStunned.
  ///
  /// In en, this message translates to:
  /// **'SENSOR STUNNED!'**
  String get calloutSensorStunned;

  /// No description provided for @calloutShatter.
  ///
  /// In en, this message translates to:
  /// **'SHATTER!'**
  String get calloutShatter;

  /// No description provided for @calloutSoapDecoy.
  ///
  /// In en, this message translates to:
  /// **'SOAP DECOY!'**
  String get calloutSoapDecoy;

  /// No description provided for @calloutSpongeSaturated.
  ///
  /// In en, this message translates to:
  /// **'SATURATED!'**
  String get calloutSpongeSaturated;

  /// No description provided for @calloutSquawk.
  ///
  /// In en, this message translates to:
  /// **'SQUAWK!'**
  String get calloutSquawk;

  /// No description provided for @calloutSteadyAim.
  ///
  /// In en, this message translates to:
  /// **'STEADY AIM!'**
  String get calloutSteadyAim;

  /// No description provided for @calloutStealthSilent.
  ///
  /// In en, this message translates to:
  /// **'SHH... SILENT!'**
  String get calloutStealthSilent;

  /// No description provided for @calloutSteamBullseye.
  ///
  /// In en, this message translates to:
  /// **'STEAM OUT 1.5x!'**
  String get calloutSteamBullseye;

  /// No description provided for @calloutWindFlipped.
  ///
  /// In en, this message translates to:
  /// **'WIND FLIPPED!'**
  String get calloutWindFlipped;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @chapter1.
  ///
  /// In en, this message translates to:
  /// **'Ch.1 Outdoors'**
  String get chapter1;

  /// No description provided for @chapter2.
  ///
  /// In en, this message translates to:
  /// **'Ch.2 Coast & Craft'**
  String get chapter2;

  /// No description provided for @chapter3.
  ///
  /// In en, this message translates to:
  /// **'Ch.3 Wild & Extreme'**
  String get chapter3;

  /// No description provided for @chapter4.
  ///
  /// In en, this message translates to:
  /// **'Ch.4 Pro Finale'**
  String get chapter4;

  /// No description provided for @chapter5.
  ///
  /// In en, this message translates to:
  /// **'Ch.5 Trick & Dual'**
  String get chapter5;

  /// No description provided for @chapter6.
  ///
  /// In en, this message translates to:
  /// **'Ch.6 Gadgets & Bosses'**
  String get chapter6;

  /// No description provided for @chapterAccuracy.
  ///
  /// In en, this message translates to:
  /// **'CHAPTER ACCURACY'**
  String get chapterAccuracy;

  /// No description provided for @charge.
  ///
  /// In en, this message translates to:
  /// **'CHARGE'**
  String get charge;

  /// No description provided for @charging.
  ///
  /// In en, this message translates to:
  /// **'CHARGING!'**
  String get charging;

  /// No description provided for @claimReward.
  ///
  /// In en, this message translates to:
  /// **'Claim Reward'**
  String get claimReward;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @coins.
  ///
  /// In en, this message translates to:
  /// **'COINS'**
  String get coins;

  /// No description provided for @coinsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Coins'**
  String coinsCount(int count);

  /// No description provided for @continueExtraLife.
  ///
  /// In en, this message translates to:
  /// **'Continue (+1 Life • {cost})'**
  String continueExtraLife(int cost);

  /// No description provided for @controlsThemeSection.
  ///
  /// In en, this message translates to:
  /// **'CONTROLS & THEME'**
  String get controlsThemeSection;

  /// No description provided for @customizeDyeColor.
  ///
  /// In en, this message translates to:
  /// **'Customize Dye Color'**
  String get customizeDyeColor;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @dailyHint.
  ///
  /// In en, this message translates to:
  /// **'Daily seeded run! Snag the coin ring on your way down.'**
  String get dailyHint;

  /// No description provided for @dailyStreak.
  ///
  /// In en, this message translates to:
  /// **'Daily {count}d'**
  String dailyStreak(int count);

  /// No description provided for @dailyStageLine.
  ///
  /// In en, this message translates to:
  /// **'Daily • {title}'**
  String dailyStageLine(String title);

  /// No description provided for @dailySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily seeded challenge! Clear once today for 2x Coins.'**
  String get dailySubtitle;

  /// No description provided for @dailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily {date} • {world}'**
  String dailyTitle(String date, String world);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @duel2p.
  ///
  /// In en, this message translates to:
  /// **'2P Duel'**
  String get duel2p;

  /// No description provided for @duelFillLine.
  ///
  /// In en, this message translates to:
  /// **'P1 {p1}% vs P2 {p2}%'**
  String duelFillLine(int p1, int p2);

  /// No description provided for @duelHint.
  ///
  /// In en, this message translates to:
  /// **'Left vs Right simultaneously—first player to fill 100% wins!'**
  String get duelHint;

  /// No description provided for @duelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Both players race at once from Left & Right to fill the Center Fountain!'**
  String get duelSubtitle;

  /// No description provided for @duelTitle.
  ///
  /// In en, this message translates to:
  /// **'2P Fountain Duel'**
  String get duelTitle;

  /// No description provided for @endless.
  ///
  /// In en, this message translates to:
  /// **'Endless'**
  String get endless;

  /// No description provided for @endlessBadge.
  ///
  /// In en, this message translates to:
  /// **'#{n} • {score}'**
  String endlessBadge(int n, int score);

  /// No description provided for @endlessTitle.
  ///
  /// In en, this message translates to:
  /// **'Endless #{n} • {world}'**
  String endlessTitle(int n, String world);

  /// No description provided for @failClockExpiredBodyBlitz.
  ///
  /// In en, this message translates to:
  /// **'You cleared {count} Blitz targets before time ran out!'**
  String failClockExpiredBodyBlitz(int count);

  /// No description provided for @failClockExpiredBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'60-second Blitz clock ran out!'**
  String get failClockExpiredBodyGeneric;

  /// No description provided for @failClockExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Clock Expired!'**
  String get failClockExpiredTitle;

  /// No description provided for @failFocusLostBody.
  ///
  /// In en, this message translates to:
  /// **'You waited too long without flowing and lost focus.'**
  String get failFocusLostBody;

  /// No description provided for @failFocusLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus Lost!'**
  String get failFocusLostTitle;

  /// No description provided for @failOopsBody.
  ///
  /// In en, this message translates to:
  /// **'Give it another shot.'**
  String get failOopsBody;

  /// No description provided for @failOopsTitle.
  ///
  /// In en, this message translates to:
  /// **'Oops!'**
  String get failOopsTitle;

  /// No description provided for @failOutOfSteamBody.
  ///
  /// In en, this message translates to:
  /// **'Your tank ran dry before the target reached 100%.'**
  String get failOutOfSteamBody;

  /// No description provided for @failOutOfSteamTitle.
  ///
  /// In en, this message translates to:
  /// **'Out of Steam!'**
  String get failOutOfSteamTitle;

  /// No description provided for @failTooMuchMessBody.
  ///
  /// In en, this message translates to:
  /// **'Too many stray splashes missed the target!'**
  String get failTooMuchMessBody;

  /// No description provided for @failTooMuchMessTitle.
  ///
  /// In en, this message translates to:
  /// **'Too Much Mess!'**
  String get failTooMuchMessTitle;

  /// No description provided for @failWokeSleeperBody.
  ///
  /// In en, this message translates to:
  /// **'Loud rim hits & spills woke the sleeping buddy!'**
  String get failWokeSleeperBody;

  /// No description provided for @failWokeSleeperTitle.
  ///
  /// In en, this message translates to:
  /// **'Shhh—They Woke Up!'**
  String get failWokeSleeperTitle;

  /// No description provided for @floorCleanBonus.
  ///
  /// In en, this message translates to:
  /// **'Floor Squeaky Clean! +5 Coins Bonus!'**
  String get floorCleanBonus;

  /// No description provided for @flow.
  ///
  /// In en, this message translates to:
  /// **'FLOW'**
  String get flow;

  /// No description provided for @flowing.
  ///
  /// In en, this message translates to:
  /// **'FLOWING!'**
  String get flowing;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @gamePaused.
  ///
  /// In en, this message translates to:
  /// **'Game Paused'**
  String get gamePaused;

  /// No description provided for @gaugeBasin.
  ///
  /// In en, this message translates to:
  /// **'BASIN'**
  String get gaugeBasin;

  /// No description provided for @gaugeBath.
  ///
  /// In en, this message translates to:
  /// **'BATH'**
  String get gaugeBath;

  /// No description provided for @gaugeBoat.
  ///
  /// In en, this message translates to:
  /// **'BOAT'**
  String get gaugeBoat;

  /// No description provided for @gaugeBottle.
  ///
  /// In en, this message translates to:
  /// **'BOTTLE'**
  String get gaugeBottle;

  /// No description provided for @gaugeBowl.
  ///
  /// In en, this message translates to:
  /// **'BOWL'**
  String get gaugeBowl;

  /// No description provided for @gaugeBucket.
  ///
  /// In en, this message translates to:
  /// **'BUCKET'**
  String get gaugeBucket;

  /// No description provided for @gaugeBush.
  ///
  /// In en, this message translates to:
  /// **'BUSH'**
  String get gaugeBush;

  /// No description provided for @gaugeCrater.
  ///
  /// In en, this message translates to:
  /// **'CRATER'**
  String get gaugeCrater;

  /// No description provided for @gaugeCup.
  ///
  /// In en, this message translates to:
  /// **'CUP'**
  String get gaugeCup;

  /// No description provided for @gaugeDrain.
  ///
  /// In en, this message translates to:
  /// **'DRAIN'**
  String get gaugeDrain;

  /// No description provided for @gaugeFire.
  ///
  /// In en, this message translates to:
  /// **'FIRE'**
  String get gaugeFire;

  /// No description provided for @gaugeFloat.
  ///
  /// In en, this message translates to:
  /// **'FLOAT'**
  String get gaugeFloat;

  /// No description provided for @gaugeHatch.
  ///
  /// In en, this message translates to:
  /// **'HATCH'**
  String get gaugeHatch;

  /// No description provided for @gaugeHoop.
  ///
  /// In en, this message translates to:
  /// **'HOOP'**
  String get gaugeHoop;

  /// No description provided for @gaugeOasis.
  ///
  /// In en, this message translates to:
  /// **'OASIS'**
  String get gaugeOasis;

  /// No description provided for @gaugePond.
  ///
  /// In en, this message translates to:
  /// **'POND'**
  String get gaugePond;

  /// No description provided for @gaugeSink.
  ///
  /// In en, this message translates to:
  /// **'SINK'**
  String get gaugeSink;

  /// No description provided for @gaugeSnow.
  ///
  /// In en, this message translates to:
  /// **'SNOW'**
  String get gaugeSnow;

  /// No description provided for @gaugeSpring.
  ///
  /// In en, this message translates to:
  /// **'SPRING'**
  String get gaugeSpring;

  /// No description provided for @gaugeTank.
  ///
  /// In en, this message translates to:
  /// **'TANK'**
  String get gaugeTank;

  /// No description provided for @gaugeThrone.
  ///
  /// In en, this message translates to:
  /// **'THRONE'**
  String get gaugeThrone;

  /// No description provided for @gaugeTrophy.
  ///
  /// In en, this message translates to:
  /// **'TROPHY'**
  String get gaugeTrophy;

  /// No description provided for @gaugeTrough.
  ///
  /// In en, this message translates to:
  /// **'TROUGH'**
  String get gaugeTrough;

  /// No description provided for @gaugeUrinal.
  ///
  /// In en, this message translates to:
  /// **'URINAL'**
  String get gaugeUrinal;

  /// No description provided for @gfxAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get gfxAuto;

  /// No description provided for @gfxHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get gfxHigh;

  /// No description provided for @gfxLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get gfxLow;

  /// No description provided for @gfxMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get gfxMedium;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got It'**
  String get gotIt;

  /// No description provided for @graphicsQuality.
  ///
  /// In en, this message translates to:
  /// **'Graphics Quality'**
  String get graphicsQuality;

  /// No description provided for @guide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get guide;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get hapticFeedback;

  /// No description provided for @hapticFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtle vibrations on rim hits & lid snaps'**
  String get hapticFeedbackSubtitle;

  /// No description provided for @hatCrownDesc.
  ///
  /// In en, this message translates to:
  /// **'Golden monarch crown anywhere.'**
  String get hatCrownDesc;

  /// No description provided for @hatCrownTitle.
  ///
  /// In en, this message translates to:
  /// **'Royal Crown'**
  String get hatCrownTitle;

  /// No description provided for @hatDefaultDesc.
  ///
  /// In en, this message translates to:
  /// **'Uses each stage’s native headgear.'**
  String get hatDefaultDesc;

  /// No description provided for @hatDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Stage Outfit'**
  String get hatDefaultTitle;

  /// No description provided for @hatDiverDesc.
  ///
  /// In en, this message translates to:
  /// **'Retro brass deep-sea porthole helm.'**
  String get hatDiverDesc;

  /// No description provided for @hatDiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Brass Diver'**
  String get hatDiverTitle;

  /// No description provided for @hatDuckDesc.
  ///
  /// In en, this message translates to:
  /// **'Cheerful sunny yellow bath band.'**
  String get hatDuckDesc;

  /// No description provided for @hatDuckTitle.
  ///
  /// In en, this message translates to:
  /// **'Duck Bandana'**
  String get hatDuckTitle;

  /// No description provided for @hatPropellerDesc.
  ///
  /// In en, this message translates to:
  /// **'Spinning rainbow beanie blade.'**
  String get hatPropellerDesc;

  /// No description provided for @hatPropellerTitle.
  ///
  /// In en, this message translates to:
  /// **'Propeller Cap'**
  String get hatPropellerTitle;

  /// No description provided for @hatWizardDesc.
  ///
  /// In en, this message translates to:
  /// **'Starry sapphire arcana hat.'**
  String get hatWizardDesc;

  /// No description provided for @hatWizardTitle.
  ///
  /// In en, this message translates to:
  /// **'Wizard Cone'**
  String get hatWizardTitle;

  /// No description provided for @heat.
  ///
  /// In en, this message translates to:
  /// **'Heat'**
  String get heat;

  /// No description provided for @heatCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Heat Challenge Cards (+30% Coins)'**
  String get heatCardsTitle;

  /// No description provided for @heatCount.
  ///
  /// In en, this message translates to:
  /// **'Heat ({count})'**
  String heatCount(int count);

  /// No description provided for @heatFogDesc.
  ///
  /// In en, this message translates to:
  /// **'Target fades behind mist; watch ripples!'**
  String get heatFogDesc;

  /// No description provided for @heatFogTitle.
  ///
  /// In en, this message translates to:
  /// **'Blindfold Fog'**
  String get heatFogTitle;

  /// No description provided for @heatHeavyDesc.
  ///
  /// In en, this message translates to:
  /// **'Stronger gravity pulls arcs down fast.'**
  String get heatHeavyDesc;

  /// No description provided for @heatHeavyTitle.
  ///
  /// In en, this message translates to:
  /// **'2x Heavy Drop'**
  String get heatHeavyTitle;

  /// No description provided for @heatMicroDesc.
  ///
  /// In en, this message translates to:
  /// **'Shrinks target width by 30%.'**
  String get heatMicroDesc;

  /// No description provided for @heatMicroTitle.
  ///
  /// In en, this message translates to:
  /// **'Micro Target'**
  String get heatMicroTitle;

  /// No description provided for @heatMonsoonDesc.
  ///
  /// In en, this message translates to:
  /// **'Doubles wind drift and frequent shifts.'**
  String get heatMonsoonDesc;

  /// No description provided for @heatMonsoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Gust Storm'**
  String get heatMonsoonTitle;

  /// No description provided for @hideReplay.
  ///
  /// In en, this message translates to:
  /// **'Hide Replay'**
  String get hideReplay;

  /// No description provided for @hitBreakdown.
  ///
  /// In en, this message translates to:
  /// **'{bullseye} Bullseye • {normal} In • {rim} Rim • {mess} Spill'**
  String hitBreakdown(int bullseye, int normal, int rim, int mess);

  /// No description provided for @holdToStream.
  ///
  /// In en, this message translates to:
  /// **'Hold to stream'**
  String get holdToStream;

  /// No description provided for @howToPlayTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Play Splash!'**
  String get howToPlayTitle;

  /// No description provided for @hud2nd.
  ///
  /// In en, this message translates to:
  /// **'2ND'**
  String get hud2nd;

  /// No description provided for @hudSurge.
  ///
  /// In en, this message translates to:
  /// **'SURGE'**
  String get hudSurge;

  /// No description provided for @hudSway.
  ///
  /// In en, this message translates to:
  /// **'SWAY'**
  String get hudSway;

  /// No description provided for @hudWindLeft.
  ///
  /// In en, this message translates to:
  /// **'←WIND'**
  String get hudWindLeft;

  /// No description provided for @hudWindRight.
  ///
  /// In en, this message translates to:
  /// **'WIND→'**
  String get hudWindRight;

  /// No description provided for @hudMess.
  ///
  /// In en, this message translates to:
  /// **'MESS'**
  String get hudMess;

  /// No description provided for @hudNoise.
  ///
  /// In en, this message translates to:
  /// **'NOISE'**
  String get hudNoise;

  /// No description provided for @hudTank.
  ///
  /// In en, this message translates to:
  /// **'TANK'**
  String get hudTank;

  /// No description provided for @kitLabel.
  ///
  /// In en, this message translates to:
  /// **'Kit {n}'**
  String kitLabel(int n);

  /// No description provided for @kitSave.
  ///
  /// In en, this message translates to:
  /// **'+ Save {n}'**
  String kitSave(int n);

  /// No description provided for @lab.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get lab;

  /// No description provided for @labImportHint.
  ///
  /// In en, this message translates to:
  /// **'Paste SPLASH1:...'**
  String get labImportHint;

  /// No description provided for @labImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Lab Code'**
  String get labImportTitle;

  /// No description provided for @labShareText.
  ///
  /// In en, this message translates to:
  /// **'Try my Splash! custom Physics Lab stage:\n{code}'**
  String labShareText(String code);

  /// No description provided for @labShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Lab Course'**
  String get labShareTitle;

  /// No description provided for @labSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Custom course & physics lab'**
  String get labSubtitle;

  /// No description provided for @labTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab • {world}'**
  String labTitle(String world);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageKiswahili.
  ///
  /// In en, this message translates to:
  /// **'Kiswahili'**
  String get languageKiswahili;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @level_10_hint.
  ///
  /// In en, this message translates to:
  /// **'Track the gliding marble fountain across the plaza!'**
  String get level_10_hint;

  /// No description provided for @level_10_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Tiptoe high and lead a moving marble fountain basin!'**
  String get level_10_subtitle;

  /// No description provided for @level_10_title.
  ///
  /// In en, this message translates to:
  /// **'Plaza Fountain'**
  String get level_10_title;

  /// No description provided for @level_11_hint.
  ///
  /// In en, this message translates to:
  /// **'You are shivering! Counter the icy headwind & wobble.'**
  String get level_11_hint;

  /// No description provided for @level_11_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Shivering in alpine snow! Hit the snow target in icy gusts.'**
  String get level_11_subtitle;

  /// No description provided for @level_11_title.
  ///
  /// In en, this message translates to:
  /// **'Blizzard Meltdown'**
  String get level_11_title;

  /// No description provided for @level_12_hint.
  ///
  /// In en, this message translates to:
  /// **'Bounce off the kitchen Mirror or clear the counter!'**
  String get level_12_hint;

  /// No description provided for @level_12_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Bank past hanging pans into the stainless kitchen sink!'**
  String get level_12_subtitle;

  /// No description provided for @level_12_title.
  ///
  /// In en, this message translates to:
  /// **'Kitchen Sink Trick'**
  String get level_12_title;

  /// No description provided for @level_13_hint.
  ///
  /// In en, this message translates to:
  /// **'Wide trough, but both you and the cart are moving!'**
  String get level_13_hint;

  /// No description provided for @level_13_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Dizzy crowd energy + rolling trough cart—stay on target!'**
  String get level_13_subtitle;

  /// No description provided for @level_13_title.
  ///
  /// In en, this message translates to:
  /// **'Festival Trough'**
  String get level_13_title;

  /// No description provided for @level_14_hint.
  ///
  /// In en, this message translates to:
  /// **'Low Moon gravity & floating suit! Use gentle force.'**
  String get level_14_hint;

  /// No description provided for @level_14_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Floating in lunar gravity! Ultra-floaty stream arcs far.'**
  String get level_14_subtitle;

  /// No description provided for @level_14_title.
  ///
  /// In en, this message translates to:
  /// **'Moon Crater Zero-G'**
  String get level_14_title;

  /// No description provided for @level_15_hint.
  ///
  /// In en, this message translates to:
  /// **'Watch the Conditions pill when storm gusts shift!'**
  String get level_15_hint;

  /// No description provided for @level_15_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Shifting alley squalls change wind & pressure every 3.5s!'**
  String get level_15_subtitle;

  /// No description provided for @level_15_title.
  ///
  /// In en, this message translates to:
  /// **'Stormy Alley Drain'**
  String get level_15_title;

  /// No description provided for @level_16_hint.
  ///
  /// In en, this message translates to:
  /// **'Lift the golden lid, clear the velvet curtain!'**
  String get level_16_hint;

  /// No description provided for @level_16_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Closed golden lid, royal curtains, moving dais & surges!'**
  String get level_16_subtitle;

  /// No description provided for @level_16_title.
  ///
  /// In en, this message translates to:
  /// **'Royal Throne Hall'**
  String get level_16_title;

  /// No description provided for @level_17_hint.
  ///
  /// In en, this message translates to:
  /// **'Thermal tailwind & steam updrafts carry far—keep a low angle!'**
  String get level_17_hint;

  /// No description provided for @level_17_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Geothermal updrafts make your stream float across basalt rocks!'**
  String get level_17_subtitle;

  /// No description provided for @level_17_title.
  ///
  /// In en, this message translates to:
  /// **'Volcano Hot Spring'**
  String get level_17_title;

  /// No description provided for @level_18_hint.
  ///
  /// In en, this message translates to:
  /// **'Small golf cup on the green—watch the gentle headwind!'**
  String get level_18_hint;

  /// No description provided for @level_18_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Crouch on the golf green and sink a tight sniper shot in the cup!'**
  String get level_18_subtitle;

  /// No description provided for @level_18_title.
  ///
  /// In en, this message translates to:
  /// **'Fairway Birdie Cup'**
  String get level_18_title;

  /// No description provided for @level_19_hint.
  ///
  /// In en, this message translates to:
  /// **'Track the pink floatie gliding across the pool!'**
  String get level_19_hint;

  /// No description provided for @level_19_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Aim into a drifting inflatable ring across the turquoise pool!'**
  String get level_19_subtitle;

  /// No description provided for @level_19_title.
  ///
  /// In en, this message translates to:
  /// **'Flamingo Pool Float'**
  String get level_19_title;

  /// No description provided for @level_1_hint.
  ///
  /// In en, this message translates to:
  /// **'Drag to aim, hold FLOW, hit the gold center!'**
  String get level_1_hint;

  /// No description provided for @level_1_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Bright loft, calm air. Hit the gold bullseye for 1.5x fill!'**
  String get level_1_subtitle;

  /// No description provided for @level_1_title.
  ///
  /// In en, this message translates to:
  /// **'Morning Bathroom'**
  String get level_1_title;

  /// No description provided for @level_20_hint.
  ///
  /// In en, this message translates to:
  /// **'Swish directly from above OR bank off the backboard!'**
  String get level_20_hint;

  /// No description provided for @level_20_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Bank cleanly off the elevated glass backboard into the net!'**
  String get level_20_subtitle;

  /// No description provided for @level_20_title.
  ///
  /// In en, this message translates to:
  /// **'Streetball Hoop Bank'**
  String get level_20_title;

  /// No description provided for @level_21_hint.
  ///
  /// In en, this message translates to:
  /// **'Time the gallery curtain to top up the fishbowl!'**
  String get level_21_hint;

  /// No description provided for @level_21_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Elevated glass fishbowl behind a swaying gallery curtain!'**
  String get level_21_subtitle;

  /// No description provided for @level_21_title.
  ///
  /// In en, this message translates to:
  /// **'Aquarium Fishbowl'**
  String get level_21_title;

  /// No description provided for @level_22_hint.
  ///
  /// In en, this message translates to:
  /// **'Rocking deck + gale-force squalls—watch the wind arrows!'**
  String get level_22_hint;

  /// No description provided for @level_22_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Rocking steel sub deck in fierce sea squalls and surging wind!'**
  String get level_22_subtitle;

  /// No description provided for @level_22_title.
  ///
  /// In en, this message translates to:
  /// **'Submarine Hatch'**
  String get level_22_title;

  /// No description provided for @level_23_hint.
  ///
  /// In en, this message translates to:
  /// **'Swaying branch shifts your launch height—stay steady!'**
  String get level_23_hint;

  /// No description provided for @level_23_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Aim high from a swaying tree branch into a distant birdbath!'**
  String get level_23_subtitle;

  /// No description provided for @level_23_title.
  ///
  /// In en, this message translates to:
  /// **'Canopy Treehouse'**
  String get level_23_title;

  /// No description provided for @level_24_hint.
  ///
  /// In en, this message translates to:
  /// **'The Grand Championship—sink it cleanly to claim the trophy!'**
  String get level_24_hint;

  /// No description provided for @level_24_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Championship trophy cup, moving dais, banners, wind & surges!'**
  String get level_24_subtitle;

  /// No description provided for @level_24_title.
  ///
  /// In en, this message translates to:
  /// **'Grand Stadium Finale'**
  String get level_24_title;

  /// No description provided for @level_25_hint.
  ///
  /// In en, this message translates to:
  /// **'Bounce off bumpers for combo points—or lob high through the coin ring!'**
  String get level_25_hint;

  /// No description provided for @level_25_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Ricochet off bouncy brass bumpers & thread the gold coin ring!'**
  String get level_25_subtitle;

  /// No description provided for @level_25_title.
  ///
  /// In en, this message translates to:
  /// **'Pinball Courtyard'**
  String get level_25_title;

  /// No description provided for @level_26_hint.
  ///
  /// In en, this message translates to:
  /// **'Pour onto the spinning brass wheel first—or tap the lid directly!'**
  String get level_26_hint;

  /// No description provided for @level_26_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Spin the overhead brass waterwheel to pop the royal latch open!'**
  String get level_26_subtitle;

  /// No description provided for @level_26_title.
  ///
  /// In en, this message translates to:
  /// **'Waterwheel Lock'**
  String get level_26_title;

  /// No description provided for @level_27_hint.
  ///
  /// In en, this message translates to:
  /// **'Dual targets! Split your stream smoothly between the birdbath and bush.'**
  String get level_27_hint;

  /// No description provided for @level_27_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Dual-target lawn! Fill both the leafy bush and birdbath 50/50.'**
  String get level_27_subtitle;

  /// No description provided for @level_27_title.
  ///
  /// In en, this message translates to:
  /// **'Twin Flower Basins'**
  String get level_27_title;

  /// No description provided for @level_28_hint.
  ///
  /// In en, this message translates to:
  /// **'Arc high above the strutting cat into the storm drain!'**
  String get level_28_hint;

  /// No description provided for @level_28_subtitle.
  ///
  /// In en, this message translates to:
  /// **'A sassy cat patrols the alley—time your arc cleanly overhead!'**
  String get level_28_subtitle;

  /// No description provided for @level_28_title.
  ///
  /// In en, this message translates to:
  /// **'Alley Cat Patrol'**
  String get level_28_title;

  /// No description provided for @level_29_hint.
  ///
  /// In en, this message translates to:
  /// **'Aim high into the overhead mirror to bank a clean swish!'**
  String get level_29_hint;

  /// No description provided for @level_29_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Low blocker seals the lane—bank off the high mirror into the hoop!'**
  String get level_29_subtitle;

  /// No description provided for @level_29_title.
  ///
  /// In en, this message translates to:
  /// **'Mirror Swish Studio'**
  String get level_29_title;

  /// No description provided for @level_2_hint.
  ///
  /// In en, this message translates to:
  /// **'Low crouch stance! Lob right into the leafy green bush.'**
  String get level_2_hint;

  /// No description provided for @level_2_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Crouch behind the park bench and aim cleanly into the bush!'**
  String get level_2_subtitle;

  /// No description provided for @level_2_title.
  ///
  /// In en, this message translates to:
  /// **'Park Hedge Bush'**
  String get level_2_title;

  /// No description provided for @level_30_hint.
  ///
  /// In en, this message translates to:
  /// **'Dodge the seagull, ride the buoy bounce, and splash the boat!'**
  String get level_30_hint;

  /// No description provided for @level_30_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Swooping seagull, pinball buoy & twin coin rings over rough waves!'**
  String get level_30_subtitle;

  /// No description provided for @level_30_title.
  ///
  /// In en, this message translates to:
  /// **'Pier Seagull Finale'**
  String get level_30_title;

  /// No description provided for @level_31_hint.
  ///
  /// In en, this message translates to:
  /// **'Shoot into the Blue Portal to warp directly behind the wall!'**
  String get level_31_hint;

  /// No description provided for @level_31_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Shoot forward through the Blue Portal to rain from the Orange Portal behind the vault wall!'**
  String get level_31_subtitle;

  /// No description provided for @level_31_title.
  ///
  /// In en, this message translates to:
  /// **'Portal Vault'**
  String get level_31_title;

  /// No description provided for @level_32_hint.
  ///
  /// In en, this message translates to:
  /// **'Aim through the floor fan plume to lift cleanly into the urinal!'**
  String get level_32_hint;

  /// No description provided for @level_32_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Ride the upward floor turbine fan & pop drifting soap bubbles for bonus coins!'**
  String get level_32_subtitle;

  /// No description provided for @level_32_title.
  ///
  /// In en, this message translates to:
  /// **'Turbine & Soap Bubbles'**
  String get level_32_title;

  /// No description provided for @level_33_hint.
  ///
  /// In en, this message translates to:
  /// **'Orbit above the Vortex OR melt through the Ice Cube barrier!'**
  String get level_33_hint;

  /// No description provided for @level_33_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the Zero-G Purple Vortex to curve around & melt the Ice Barrier!'**
  String get level_33_subtitle;

  /// No description provided for @level_33_title.
  ///
  /// In en, this message translates to:
  /// **'Cryo Gravity Vortex'**
  String get level_33_title;

  /// No description provided for @level_34_hint.
  ///
  /// In en, this message translates to:
  /// **'Hit the Weathervane first to reverse wind—avoid soaking the sponge!'**
  String get level_34_hint;

  /// No description provided for @level_34_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Splash the brass weathervane to flip fierce headwinds into tailwinds!'**
  String get level_34_subtitle;

  /// No description provided for @level_34_title.
  ///
  /// In en, this message translates to:
  /// **'Weathervane & Sponge'**
  String get level_34_title;

  /// No description provided for @level_35_hint.
  ///
  /// In en, this message translates to:
  /// **'BOSS: Splash the red Sensor Eye above the toilet to lock the lid open!'**
  String get level_35_hint;

  /// No description provided for @level_35_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-sensor slams the lid every 3.5s! Splash its glowing red eye to stun it!'**
  String get level_35_subtitle;

  /// No description provided for @level_35_title.
  ///
  /// In en, this message translates to:
  /// **'BOSS: Sensor-Lid Bot'**
  String get level_35_title;

  /// No description provided for @level_36_hint.
  ///
  /// In en, this message translates to:
  /// **'BOSS: Watch which bowl glows Gold and dodge the foamy decoys!'**
  String get level_36_hint;

  /// No description provided for @level_36_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Three rotating bowls! Pour into the shimmering Gold Dish—avoid foaming Soap Bowls!'**
  String get level_36_subtitle;

  /// No description provided for @level_36_title.
  ///
  /// In en, this message translates to:
  /// **'BOSS: Dish Carousel'**
  String get level_36_title;

  /// No description provided for @level_3_hint.
  ///
  /// In en, this message translates to:
  /// **'High pressure! Ease back on power to splash the pond.'**
  String get level_3_hint;

  /// No description provided for @level_3_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Land your arc on the lilypad pond across the meadow.'**
  String get level_3_subtitle;

  /// No description provided for @level_3_title.
  ///
  /// In en, this message translates to:
  /// **'Forest Duck Pond'**
  String get level_3_title;

  /// No description provided for @level_4_hint.
  ///
  /// In en, this message translates to:
  /// **'Heavy gravity & rising steam drafts—douse the logs!'**
  String get level_4_hint;

  /// No description provided for @level_4_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Extinguish the crackling embers under the starry pines!'**
  String get level_4_subtitle;

  /// No description provided for @level_4_title.
  ///
  /// In en, this message translates to:
  /// **'Douse the Campfire'**
  String get level_4_title;

  /// No description provided for @level_5_hint.
  ///
  /// In en, this message translates to:
  /// **'Narrow mouth! Feather pressure smoothly on FLOW for less splash-back.'**
  String get level_5_hint;

  /// No description provided for @level_5_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Tight highway rest stop! Feather gentle pressure into the bottle.'**
  String get level_5_subtitle;

  /// No description provided for @level_5_title.
  ///
  /// In en, this message translates to:
  /// **'Road-Trip Bottle'**
  String get level_5_title;

  /// No description provided for @level_6_hint.
  ///
  /// In en, this message translates to:
  /// **'Sea headwind + rocking boat! Aim slightly farther forward.'**
  String get level_6_hint;

  /// No description provided for @level_6_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Balance on the dock, grab the coin ring & fill the drifting boat!'**
  String get level_6_subtitle;

  /// No description provided for @level_6_title.
  ///
  /// In en, this message translates to:
  /// **'Bobbing Rowboat'**
  String get level_6_title;

  /// No description provided for @level_7_hint.
  ///
  /// In en, this message translates to:
  /// **'Elevated on a crate—lob cleanly over the steel beam!'**
  String get level_7_hint;

  /// No description provided for @level_7_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Stand tall on a crate and lob over a girder into the bucket!'**
  String get level_7_subtitle;

  /// No description provided for @level_7_title.
  ///
  /// In en, this message translates to:
  /// **'Job-Site Bucket'**
  String get level_7_title;

  /// No description provided for @level_8_hint.
  ///
  /// In en, this message translates to:
  /// **'Elevated wall target! Time the gap past the stall door.'**
  String get level_8_hint;

  /// No description provided for @level_8_subtitle.
  ///
  /// In en, this message translates to:
  /// **'High wall-mounted urinal behind a moving stall panel!'**
  String get level_8_subtitle;

  /// No description provided for @level_8_title.
  ///
  /// In en, this message translates to:
  /// **'Wall Urinal Dash'**
  String get level_8_title;

  /// No description provided for @level_9_hint.
  ///
  /// In en, this message translates to:
  /// **'Lob over the boulder OR bank off the sunlit Mirror!'**
  String get level_9_hint;

  /// No description provided for @level_9_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Bank off a canyon sandstone mirror into the desert spring!'**
  String get level_9_subtitle;

  /// No description provided for @level_9_title.
  ///
  /// In en, this message translates to:
  /// **'Desert Cactus Oasis'**
  String get level_9_title;

  /// No description provided for @lid.
  ///
  /// In en, this message translates to:
  /// **'LID'**
  String get lid;

  /// No description provided for @life.
  ///
  /// In en, this message translates to:
  /// **'life'**
  String get life;

  /// No description provided for @liftLid.
  ///
  /// In en, this message translates to:
  /// **'LIFT LID'**
  String get liftLid;

  /// No description provided for @liveTour.
  ///
  /// In en, this message translates to:
  /// **'Live Tour'**
  String get liveTour;

  /// No description provided for @lives.
  ///
  /// In en, this message translates to:
  /// **'lives'**
  String get lives;

  /// No description provided for @livesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} life left} other{{count} lives left}}'**
  String livesLeft(int count);

  /// No description provided for @load.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get load;

  /// No description provided for @luckySpin.
  ///
  /// In en, this message translates to:
  /// **'Lucky Spin'**
  String get luckySpin;

  /// No description provided for @mainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main Menu'**
  String get mainMenu;

  /// No description provided for @masteryBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get masteryBronze;

  /// No description provided for @masteryGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get masteryGold;

  /// No description provided for @masteryRookie.
  ///
  /// In en, this message translates to:
  /// **'Rookie'**
  String get masteryRookie;

  /// No description provided for @masterySilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get masterySilver;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @modes.
  ///
  /// In en, this message translates to:
  /// **'Modes'**
  String get modes;

  /// No description provided for @mopHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe to mop spills ({pct}%)  +5'**
  String mopHint(int pct);

  /// No description provided for @newRun.
  ///
  /// In en, this message translates to:
  /// **'New Run'**
  String get newRun;

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next Level'**
  String get nextLevel;

  /// No description provided for @oneThumbAutoFlow.
  ///
  /// In en, this message translates to:
  /// **'One-Thumb Auto-Flow'**
  String get oneThumbAutoFlow;

  /// No description provided for @oneThumbAutoFlowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stream automatically while dragging to aim'**
  String get oneThumbAutoFlowSubtitle;

  /// No description provided for @p1Flow.
  ///
  /// In en, this message translates to:
  /// **'P1 FLOW'**
  String get p1Flow;

  /// No description provided for @p2Flow.
  ///
  /// In en, this message translates to:
  /// **'P2 FLOW'**
  String get p2Flow;

  /// No description provided for @painterBankMirror.
  ///
  /// In en, this message translates to:
  /// **'BANK MIRROR'**
  String get painterBankMirror;

  /// No description provided for @painterSleepAlert.
  ///
  /// In en, this message translates to:
  /// **'!?'**
  String get painterSleepAlert;

  /// No description provided for @painterSleepHey.
  ///
  /// In en, this message translates to:
  /// **'HEY!'**
  String get painterSleepHey;

  /// No description provided for @painterSleepZzz.
  ///
  /// In en, this message translates to:
  /// **'Zzz'**
  String get painterSleepZzz;

  /// No description provided for @painterTapToLift.
  ///
  /// In en, this message translates to:
  /// **'TAP TO LIFT!'**
  String get painterTapToLift;

  /// No description provided for @party2p.
  ///
  /// In en, this message translates to:
  /// **'2P Party'**
  String get party2p;

  /// No description provided for @partyP1Short.
  ///
  /// In en, this message translates to:
  /// **'Player 1 fell short! Player 2, finish cleanly to win!'**
  String get partyP1Short;

  /// No description provided for @partyStageLine.
  ///
  /// In en, this message translates to:
  /// **'{turn} • {title}'**
  String partyStageLine(String turn, String title);

  /// No description provided for @partyP1Wins.
  ///
  /// In en, this message translates to:
  /// **'Player 1 Wins! ({p1}% vs {p2}%)'**
  String partyP1Wins(String p1, String p2);

  /// No description provided for @partyP2Wins.
  ///
  /// In en, this message translates to:
  /// **'Player 2 Wins! ({p2}% vs {p1}%)'**
  String partyP2Wins(String p2, String p1);

  /// No description provided for @passPhoneP2.
  ///
  /// In en, this message translates to:
  /// **'Pass Phone to Player 2!'**
  String get passPhoneP2;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @pauseBody.
  ///
  /// In en, this message translates to:
  /// **'Take a breather—the target is waiting.'**
  String get pauseBody;

  /// No description provided for @perfOverlayLocked.
  ///
  /// In en, this message translates to:
  /// **'Perf overlay locked'**
  String get perfOverlayLocked;

  /// No description provided for @perfOverlayUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Perf overlay unlocked'**
  String get perfOverlayUnlocked;

  /// No description provided for @petCatDesc.
  ///
  /// In en, this message translates to:
  /// **'Covers eyes on floor spills!'**
  String get petCatDesc;

  /// No description provided for @petCatTitle.
  ///
  /// In en, this message translates to:
  /// **'Dorm Cat'**
  String get petCatTitle;

  /// No description provided for @petCrabDesc.
  ///
  /// In en, this message translates to:
  /// **'Snappy beach crab waving claws.'**
  String get petCrabDesc;

  /// No description provided for @petCrabTitle.
  ///
  /// In en, this message translates to:
  /// **'Pier Crab'**
  String get petCrabTitle;

  /// No description provided for @petDuckDesc.
  ///
  /// In en, this message translates to:
  /// **'Bouncy rubber duck cheering combos.'**
  String get petDuckDesc;

  /// No description provided for @petDuckTitle.
  ///
  /// In en, this message translates to:
  /// **'Quack Buddy'**
  String get petDuckTitle;

  /// No description provided for @petFrogDesc.
  ///
  /// In en, this message translates to:
  /// **'Green frog that hops on bullseyes.'**
  String get petFrogDesc;

  /// No description provided for @petFrogTitle.
  ///
  /// In en, this message translates to:
  /// **'Pond Frog'**
  String get petFrogTitle;

  /// No description provided for @petNoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Clean stage without a sidekick.'**
  String get petNoneDesc;

  /// No description provided for @petNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Solo Mode'**
  String get petNoneTitle;

  /// No description provided for @pickCustomStreamColor.
  ///
  /// In en, this message translates to:
  /// **'Pick Custom Stream Color'**
  String get pickCustomStreamColor;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'PLAY'**
  String get play;

  /// No description provided for @procClosedLid.
  ///
  /// In en, this message translates to:
  /// **'Closed Lid'**
  String get procClosedLid;

  /// No description provided for @procHeadwind.
  ///
  /// In en, this message translates to:
  /// **'Headwind'**
  String get procHeadwind;

  /// No description provided for @procHeavyDrop.
  ///
  /// In en, this message translates to:
  /// **'Heavy Drop'**
  String get procHeavyDrop;

  /// No description provided for @procHighPressure.
  ///
  /// In en, this message translates to:
  /// **'High Pressure'**
  String get procHighPressure;

  /// No description provided for @procLowGravity.
  ///
  /// In en, this message translates to:
  /// **'Low Gravity'**
  String get procLowGravity;

  /// No description provided for @procMovingTarget.
  ///
  /// In en, this message translates to:
  /// **'Moving Target'**
  String get procMovingTarget;

  /// No description provided for @procTailwind.
  ///
  /// In en, this message translates to:
  /// **'Tailwind'**
  String get procTailwind;

  /// No description provided for @procWideScatter.
  ///
  /// In en, this message translates to:
  /// **'Wide Scatter'**
  String get procWideScatter;

  /// No description provided for @procWildcard.
  ///
  /// In en, this message translates to:
  /// **'Wildcard round!'**
  String get procWildcard;

  /// No description provided for @quickRetry.
  ///
  /// In en, this message translates to:
  /// **'Quick Retry'**
  String get quickRetry;

  /// No description provided for @realClockSky.
  ///
  /// In en, this message translates to:
  /// **'Real-Clock Sky Sync'**
  String get realClockSky;

  /// No description provided for @realClockSkySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Match window sky lighting to morning/sunset/night hours'**
  String get realClockSkySubtitle;

  /// No description provided for @reducedMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduced Motion'**
  String get reducedMotion;

  /// No description provided for @reducedMotionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Minimize ambient clouds, fan spin & pulses'**
  String get reducedMotionSubtitle;

  /// No description provided for @rememberLastAim.
  ///
  /// In en, this message translates to:
  /// **'Remember Last Aim'**
  String get rememberLastAim;

  /// No description provided for @rememberLastAimSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep previous angle & force on quick retries'**
  String get rememberLastAimSubtitle;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @resetCampaignBody.
  ///
  /// In en, this message translates to:
  /// **'This clears your unlocked levels, stars, and Endless high scores while keeping your settings.'**
  String get resetCampaignBody;

  /// No description provided for @resetCampaignTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Campaign & Scores?'**
  String get resetCampaignTitle;

  /// No description provided for @resetStats.
  ///
  /// In en, this message translates to:
  /// **'Reset Stats'**
  String get resetStats;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @restartFromLevel1.
  ///
  /// In en, this message translates to:
  /// **'Restart From Level 1'**
  String get restartFromLevel1;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @rewardCoins25Body.
  ///
  /// In en, this message translates to:
  /// **'Reward added to your supply bag.'**
  String get rewardCoins25Body;

  /// No description provided for @rewardCoins25Title.
  ///
  /// In en, this message translates to:
  /// **'+25 Coins'**
  String get rewardCoins25Title;

  /// No description provided for @roomThemeAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Follows each chapter palette.'**
  String get roomThemeAutoDesc;

  /// No description provided for @roomThemeAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto Chapter'**
  String get roomThemeAutoTitle;

  /// No description provided for @roomThemeBlueprintDesc.
  ///
  /// In en, this message translates to:
  /// **'Technical blueprint paper.'**
  String get roomThemeBlueprintDesc;

  /// No description provided for @roomThemeBlueprintTitle.
  ///
  /// In en, this message translates to:
  /// **'Blueprint'**
  String get roomThemeBlueprintTitle;

  /// No description provided for @roomThemeCitrusDesc.
  ///
  /// In en, this message translates to:
  /// **'Zesty citrus sorbet pop.'**
  String get roomThemeCitrusDesc;

  /// No description provided for @roomThemeCitrusTitle.
  ///
  /// In en, this message translates to:
  /// **'Citrus Sorbet'**
  String get roomThemeCitrusTitle;

  /// No description provided for @roomThemeMatchaDesc.
  ///
  /// In en, this message translates to:
  /// **'Garden green court.'**
  String get roomThemeMatchaDesc;

  /// No description provided for @roomThemeMatchaTitle.
  ///
  /// In en, this message translates to:
  /// **'Matcha Court'**
  String get roomThemeMatchaTitle;

  /// No description provided for @roomThemeMoonDesc.
  ///
  /// In en, this message translates to:
  /// **'Deep midnight glow.'**
  String get roomThemeMoonDesc;

  /// No description provided for @roomThemeMoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Moonlight'**
  String get roomThemeMoonTitle;

  /// No description provided for @roomThemeNordicDesc.
  ///
  /// In en, this message translates to:
  /// **'Scandi wood & soft whites.'**
  String get roomThemeNordicDesc;

  /// No description provided for @roomThemeNordicTitle.
  ///
  /// In en, this message translates to:
  /// **'Nordic Wood'**
  String get roomThemeNordicTitle;

  /// No description provided for @roomThemePastelDesc.
  ///
  /// In en, this message translates to:
  /// **'Retro pastel diner vibe.'**
  String get roomThemePastelDesc;

  /// No description provided for @roomThemePastelTitle.
  ///
  /// In en, this message translates to:
  /// **'Pastel Arcade'**
  String get roomThemePastelTitle;

  /// No description provided for @roomThemeSunnyDesc.
  ///
  /// In en, this message translates to:
  /// **'Warm bright loft tiles.'**
  String get roomThemeSunnyDesc;

  /// No description provided for @roomThemeSunnyTitle.
  ///
  /// In en, this message translates to:
  /// **'Sunny Loft'**
  String get roomThemeSunnyTitle;

  /// No description provided for @roomThemeZenDesc.
  ///
  /// In en, this message translates to:
  /// **'Cool calm spa blues.'**
  String get roomThemeZenDesc;

  /// No description provided for @roomThemeZenTitle.
  ///
  /// In en, this message translates to:
  /// **'Zen Spa'**
  String get roomThemeZenTitle;

  /// No description provided for @runOver.
  ///
  /// In en, this message translates to:
  /// **'Run Over!'**
  String get runOver;

  /// No description provided for @scratchBonusReady.
  ///
  /// In en, this message translates to:
  /// **'BONUS SCRATCH TICKET READY'**
  String get scratchBonusReady;

  /// No description provided for @scratchComeBack.
  ///
  /// In en, this message translates to:
  /// **'Unlock another ticket or check back tomorrow.'**
  String get scratchComeBack;

  /// No description provided for @scratchDailyClaimed.
  ///
  /// In en, this message translates to:
  /// **'DAILY TICKET CLAIMED'**
  String get scratchDailyClaimed;

  /// No description provided for @scratchFreeDaily.
  ///
  /// In en, this message translates to:
  /// **'FREE DAILY BONUS TICKET'**
  String get scratchFreeDaily;

  /// No description provided for @scratchNewTicket.
  ///
  /// In en, this message translates to:
  /// **'New Ticket'**
  String get scratchNewTicket;

  /// No description provided for @scratchNextTicket.
  ///
  /// In en, this message translates to:
  /// **'Next ticket awaits!'**
  String get scratchNextTicket;

  /// No description provided for @scratchPrizeCoins20.
  ///
  /// In en, this message translates to:
  /// **'+20 Coins'**
  String get scratchPrizeCoins20;

  /// No description provided for @scratchPrizeCoins35.
  ///
  /// In en, this message translates to:
  /// **'+35 Coins'**
  String get scratchPrizeCoins35;

  /// No description provided for @scratchPrizeExtraTime.
  ///
  /// In en, this message translates to:
  /// **'+1 Extra Time & +10 Coins'**
  String get scratchPrizeExtraTime;

  /// No description provided for @scratchPrizeJackpot50.
  ///
  /// In en, this message translates to:
  /// **'+50 Coins Jackpot!'**
  String get scratchPrizeJackpot50;

  /// No description provided for @scratchPrizeReserveTank.
  ///
  /// In en, this message translates to:
  /// **'+1 Reserve Tank & +10 Coins'**
  String get scratchPrizeReserveTank;

  /// No description provided for @scratchPrizeSteadyHand.
  ///
  /// In en, this message translates to:
  /// **'+1 Steady Hand & +10 Coins'**
  String get scratchPrizeSteadyHand;

  /// No description provided for @scratchQuickScratch.
  ///
  /// In en, this message translates to:
  /// **'Quick Scratch'**
  String get scratchQuickScratch;

  /// No description provided for @scratchRubFoil.
  ///
  /// In en, this message translates to:
  /// **'Rub the metallic foil to reveal your reward.'**
  String get scratchRubFoil;

  /// No description provided for @scratchTicketScratched.
  ///
  /// In en, this message translates to:
  /// **'Ticket Scratched!'**
  String get scratchTicketScratched;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareClearedLevel.
  ///
  /// In en, this message translates to:
  /// **'Cleared Lv.{level} on Splash! with {pct}% accuracy!'**
  String shareClearedLevel(int level, int pct);

  /// No description provided for @shareClearedLevelFallback.
  ///
  /// In en, this message translates to:
  /// **'I cleared Level {level} in Splash! with {pct}% accuracy!'**
  String shareClearedLevelFallback(int level, int pct);

  /// No description provided for @sharePostcard.
  ///
  /// In en, this message translates to:
  /// **'Share Postcard'**
  String get sharePostcard;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @slideFlowPressure.
  ///
  /// In en, this message translates to:
  /// **'Slide FLOW for Pressure'**
  String get slideFlowPressure;

  /// No description provided for @slideFlowPressureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Drag up/down on FLOW pill to adjust water pressure'**
  String get slideFlowPressureSubtitle;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get soundEffects;

  /// No description provided for @soundEffectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Splashes, porcelain clinks & flush chimes'**
  String get soundEffectsSubtitle;

  /// No description provided for @spin.
  ///
  /// In en, this message translates to:
  /// **'Spin!'**
  String get spin;

  /// No description provided for @spinning.
  ///
  /// In en, this message translates to:
  /// **'Spinning...'**
  String get spinning;

  /// No description provided for @stageLine.
  ///
  /// In en, this message translates to:
  /// **'Stage {n} • {title}'**
  String stageLine(int n, String title);

  /// No description provided for @stages.
  ///
  /// In en, this message translates to:
  /// **'Stages'**
  String get stages;

  /// No description provided for @startP2Turn.
  ///
  /// In en, this message translates to:
  /// **'Start Player 2 Turn'**
  String get startP2Turn;

  /// No description provided for @startStream.
  ///
  /// In en, this message translates to:
  /// **'Start stream'**
  String get startStream;

  /// No description provided for @statBlitzBest.
  ///
  /// In en, this message translates to:
  /// **'60s Blitz Best'**
  String get statBlitzBest;

  /// No description provided for @statBlitzBestValue.
  ///
  /// In en, this message translates to:
  /// **'{n} Targets'**
  String statBlitzBestValue(int n);

  /// No description provided for @statBossRush.
  ///
  /// In en, this message translates to:
  /// **'Boss Rush Best'**
  String get statBossRush;

  /// No description provided for @statBossRushValue.
  ///
  /// In en, this message translates to:
  /// **'{n} Cleared'**
  String statBossRushValue(int n);

  /// No description provided for @statCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get statCoins;

  /// No description provided for @statDailyStreak.
  ///
  /// In en, this message translates to:
  /// **'Daily Streak'**
  String get statDailyStreak;

  /// No description provided for @statDailyStreakValue.
  ///
  /// In en, this message translates to:
  /// **'{n} Days'**
  String statDailyStreakValue(int n);

  /// No description provided for @statEndlessScore.
  ///
  /// In en, this message translates to:
  /// **'Endless Best Score'**
  String get statEndlessScore;

  /// No description provided for @statEndlessStreak.
  ///
  /// In en, this message translates to:
  /// **'Endless Best Streak'**
  String get statEndlessStreak;

  /// No description provided for @statEndlessStreakValue.
  ///
  /// In en, this message translates to:
  /// **'{n} Rounds'**
  String statEndlessStreakValue(int n);

  /// No description provided for @statFlushes.
  ///
  /// In en, this message translates to:
  /// **'Total Clean Flushes'**
  String get statFlushes;

  /// No description provided for @statHighestLevel.
  ///
  /// In en, this message translates to:
  /// **'Highest Level Unlocked'**
  String get statHighestLevel;

  /// No description provided for @statHighestLevelValue.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String statHighestLevelValue(int n);

  /// No description provided for @statStars.
  ///
  /// In en, this message translates to:
  /// **'Stars Earned'**
  String get statStars;

  /// No description provided for @statStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers Earned'**
  String get statStickers;

  /// No description provided for @statStickersValue.
  ///
  /// In en, this message translates to:
  /// **'{earned}/{total}'**
  String statStickersValue(int earned, int total);

  /// No description provided for @statsSection.
  ///
  /// In en, this message translates to:
  /// **'STATS'**
  String get statsSection;

  /// No description provided for @statsSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'PROFILE & SETTINGS'**
  String get statsSettingsTitle;

  /// No description provided for @stealth.
  ///
  /// In en, this message translates to:
  /// **'Stealth'**
  String get stealth;

  /// No description provided for @stealthHint.
  ///
  /// In en, this message translates to:
  /// **'Stealth mode! Center bullseyes stay silent; misses make noise.'**
  String get stealthHint;

  /// No description provided for @stealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shhh! Aim dead-center water. Floor spills & rim hits wake the sleeper!'**
  String get stealthSubtitle;

  /// No description provided for @stealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Stealth #{n} • {title}'**
  String stealthTitle(int n, String title);

  /// No description provided for @stickerEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get stickerEarned;

  /// No description provided for @stockCount.
  ///
  /// In en, this message translates to:
  /// **'Stock: {current}/{max}'**
  String stockCount(int current, int max);

  /// No description provided for @stopStream.
  ///
  /// In en, this message translates to:
  /// **'Stop stream'**
  String get stopStream;

  /// No description provided for @streamChampagneDesc.
  ///
  /// In en, this message translates to:
  /// **'Rich warm fizz with sparkle rings.'**
  String get streamChampagneDesc;

  /// No description provided for @streamChampagneTitle.
  ///
  /// In en, this message translates to:
  /// **'Champagne'**
  String get streamChampagneTitle;

  /// No description provided for @streamClassicDesc.
  ///
  /// In en, this message translates to:
  /// **'Crisp signature golden arc.'**
  String get streamClassicDesc;

  /// No description provided for @streamClassicTitle.
  ///
  /// In en, this message translates to:
  /// **'Golden Classic'**
  String get streamClassicTitle;

  /// No description provided for @streamCustomDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick any custom liquid color.'**
  String get streamCustomDesc;

  /// No description provided for @streamCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Dye'**
  String get streamCustomTitle;

  /// No description provided for @streamFrostDesc.
  ///
  /// In en, this message translates to:
  /// **'Chilled ice-blue shimmer.'**
  String get streamFrostDesc;

  /// No description provided for @streamFrostTitle.
  ///
  /// In en, this message translates to:
  /// **'Frost Slush'**
  String get streamFrostTitle;

  /// No description provided for @streamRainbowDesc.
  ///
  /// In en, this message translates to:
  /// **'Clean cycling pastel rainbow drops.'**
  String get streamRainbowDesc;

  /// No description provided for @streamRainbowTitle.
  ///
  /// In en, this message translates to:
  /// **'Pastel Prism'**
  String get streamRainbowTitle;

  /// No description provided for @streamSodaDesc.
  ///
  /// In en, this message translates to:
  /// **'Clear bubbly fizz droplets.'**
  String get streamSodaDesc;

  /// No description provided for @streamSodaTitle.
  ///
  /// In en, this message translates to:
  /// **'Sparkling Soda'**
  String get streamSodaTitle;

  /// No description provided for @streamStardustDesc.
  ///
  /// In en, this message translates to:
  /// **'Cobalt & gold comet sparkles.'**
  String get streamStardustDesc;

  /// No description provided for @streamStardustTitle.
  ///
  /// In en, this message translates to:
  /// **'Azure Stardust'**
  String get streamStardustTitle;

  /// No description provided for @supplyBag.
  ///
  /// In en, this message translates to:
  /// **'Supply Bag'**
  String get supplyBag;

  /// No description provided for @supplyExtraChanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Grants +1 Heart or continues a failed run.'**
  String get supplyExtraChanceDesc;

  /// No description provided for @supplyExtraChanceShort.
  ///
  /// In en, this message translates to:
  /// **'+1 Life'**
  String get supplyExtraChanceShort;

  /// No description provided for @supplyExtraChanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Extra Chance'**
  String get supplyExtraChanceTitle;

  /// No description provided for @supplyExtraTimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Adds +40% Focus immediately mid-round.'**
  String get supplyExtraTimeDesc;

  /// No description provided for @supplyExtraTimeShort.
  ///
  /// In en, this message translates to:
  /// **'+Time'**
  String get supplyExtraTimeShort;

  /// No description provided for @supplyExtraTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Extra Time'**
  String get supplyExtraTimeTitle;

  /// No description provided for @supplyReserveTankDesc.
  ///
  /// In en, this message translates to:
  /// **'Refills +30% tank capacity mid-round for calibration.'**
  String get supplyReserveTankDesc;

  /// No description provided for @supplyReserveTankShort.
  ///
  /// In en, this message translates to:
  /// **'+Tank'**
  String get supplyReserveTankShort;

  /// No description provided for @supplyReserveTankTitle.
  ///
  /// In en, this message translates to:
  /// **'Reserve Tank'**
  String get supplyReserveTankTitle;

  /// No description provided for @supplySteadyAimDesc.
  ///
  /// In en, this message translates to:
  /// **'Cuts aim wobble & stream spray by 50% for the round.'**
  String get supplySteadyAimDesc;

  /// No description provided for @supplySteadyAimShort.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get supplySteadyAimShort;

  /// No description provided for @supplySteadyAimTitle.
  ///
  /// In en, this message translates to:
  /// **'Steady Aim'**
  String get supplySteadyAimTitle;

  /// No description provided for @survival.
  ///
  /// In en, this message translates to:
  /// **'Survival'**
  String get survival;

  /// No description provided for @tabScratch.
  ///
  /// In en, this message translates to:
  /// **'Scratch'**
  String get tabScratch;

  /// No description provided for @tabStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get tabStickers;

  /// No description provided for @tabSupplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get tabSupplies;

  /// No description provided for @tabThemes.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get tabThemes;

  /// No description provided for @tabWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get tabWardrobe;

  /// No description provided for @tapFieldAutoAim.
  ///
  /// In en, this message translates to:
  /// **'Tap Field Auto-Aim'**
  String get tapFieldAutoAim;

  /// No description provided for @tapFieldAutoAimSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap playfield to solve arc directly toward finger'**
  String get tapFieldAutoAimSubtitle;

  /// No description provided for @tapToToggleFlow.
  ///
  /// In en, this message translates to:
  /// **'Tap-to-Toggle Flow'**
  String get tapToToggleFlow;

  /// No description provided for @tapToToggleFlowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap FLOW once to start/stop instead of holding'**
  String get tapToToggleFlowSubtitle;

  /// No description provided for @targetMastery.
  ///
  /// In en, this message translates to:
  /// **'TARGET MASTERY'**
  String get targetMastery;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @tiltPhoneToAim.
  ///
  /// In en, this message translates to:
  /// **'Tilt Phone to Aim'**
  String get tiltPhoneToAim;

  /// No description provided for @tiltPhoneToAimSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use device tilt sensor to steer stream angle'**
  String get tiltPhoneToAimSubtitle;

  /// No description provided for @timesUp.
  ///
  /// In en, this message translates to:
  /// **'Time’s Up!'**
  String get timesUp;

  /// No description provided for @tipAimBody.
  ///
  /// In en, this message translates to:
  /// **'Drag the glowing arrow tip (or drag anywhere on screen) to set angle and stream power. Turn on One-Thumb Auto-Flow in Settings to stream automatically while dragging!'**
  String get tipAimBody;

  /// No description provided for @tipAimTitle.
  ///
  /// In en, this message translates to:
  /// **'Aim & Adjust Force'**
  String get tipAimTitle;

  /// No description provided for @tipBullseyeBody.
  ///
  /// In en, this message translates to:
  /// **'Landing dead-center inside the gold target ring fills the bowl 1.5x faster and builds Streak Combos.'**
  String get tipBullseyeBody;

  /// No description provided for @tipBullseyeTitle.
  ///
  /// In en, this message translates to:
  /// **'Hit the Gold Bullseye (1.5x Fill!)'**
  String get tipBullseyeTitle;

  /// No description provided for @tipLidsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a closed toilet lid to flip it up first. On trick levels, bounce off angled Bank Mirrors for bonus points!'**
  String get tipLidsBody;

  /// No description provided for @tipLidsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap Closed Lids & Bank Mirrors'**
  String get tipLidsTitle;

  /// No description provided for @tipPhysicsBody.
  ///
  /// In en, this message translates to:
  /// **'Watch for Gravity, Pressure, Spray, Air Drafts, Portals, and Physics Props.'**
  String get tipPhysicsBody;

  /// No description provided for @tipPhysicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stage Physics'**
  String get tipPhysicsTitle;

  /// No description provided for @tourBadgeBody.
  ///
  /// In en, this message translates to:
  /// **'Track lives, score, and active bullseye streaks.'**
  String get tourBadgeBody;

  /// No description provided for @tourBadgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Stage & Combos'**
  String get tourBadgeTitle;

  /// No description provided for @tourFlowBody.
  ///
  /// In en, this message translates to:
  /// **'Hold to pour (or drag vertically to adjust pressure!).'**
  String get tourFlowBody;

  /// No description provided for @tourFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'FLOW Valve'**
  String get tourFlowTitle;

  /// No description provided for @tourMetersBody.
  ///
  /// In en, this message translates to:
  /// **'Monitor fill meter, tank pressure & open quick boosts here.'**
  String get tourMetersBody;

  /// No description provided for @tourMetersTitle.
  ///
  /// In en, this message translates to:
  /// **'Bowl & Supply Pouch'**
  String get tourMetersTitle;

  /// No description provided for @tourPhysicsBody.
  ///
  /// In en, this message translates to:
  /// **'Watch Gravity (G), Pressure (P), Spread (S) & wind gusts here.'**
  String get tourPhysicsBody;

  /// No description provided for @tourPhysicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Physics Readout'**
  String get tourPhysicsTitle;

  /// No description provided for @trainingSightDots.
  ///
  /// In en, this message translates to:
  /// **'Training Sight Dots'**
  String get trainingSightDots;

  /// No description provided for @trainingSightDotsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show initial 0.22s arc dots from nozzle'**
  String get trainingSightDotsSubtitle;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @useExtraChanceBag.
  ///
  /// In en, this message translates to:
  /// **'Use Extra Chance ({count} in bag)'**
  String useExtraChanceBag(int count);

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Splash! {version}'**
  String versionLabel(String version);

  /// No description provided for @virtualThumbstick.
  ///
  /// In en, this message translates to:
  /// **'Virtual Thumbstick'**
  String get virtualThumbstick;

  /// No description provided for @virtualThumbstickSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show on-screen analog stick for fine aim & force'**
  String get virtualThumbstickSubtitle;

  /// No description provided for @wardrobeHats.
  ///
  /// In en, this message translates to:
  /// **'HATS'**
  String get wardrobeHats;

  /// No description provided for @wardrobeLoadoutTitle.
  ///
  /// In en, this message translates to:
  /// **'QUICK LOADOUT KITS (SAVE & SWAP)'**
  String get wardrobeLoadoutTitle;

  /// No description provided for @wardrobePets.
  ///
  /// In en, this message translates to:
  /// **'SIDEKICK PETS'**
  String get wardrobePets;

  /// No description provided for @wardrobeStreams.
  ///
  /// In en, this message translates to:
  /// **'STREAM STYLES'**
  String get wardrobeStreams;

  /// No description provided for @watchAdLife.
  ///
  /// In en, this message translates to:
  /// **'Watch Short Ad -> Free +1 Life'**
  String get watchAdLife;

  /// No description provided for @wheelBonusTitle.
  ///
  /// In en, this message translates to:
  /// **'Wheel Bonus!'**
  String get wheelBonusTitle;

  /// No description provided for @wheelPrizeCoins15.
  ///
  /// In en, this message translates to:
  /// **'+15 Coins'**
  String get wheelPrizeCoins15;

  /// No description provided for @wheelPrizeCoins30.
  ///
  /// In en, this message translates to:
  /// **'+30 Coins'**
  String get wheelPrizeCoins30;

  /// No description provided for @wheelPrizeCoins50Jackpot.
  ///
  /// In en, this message translates to:
  /// **'+50 Jackpot'**
  String get wheelPrizeCoins50Jackpot;

  /// No description provided for @wheelPrizeExtraTime.
  ///
  /// In en, this message translates to:
  /// **'+1 Extra Time'**
  String get wheelPrizeExtraTime;

  /// No description provided for @wheelPrizeReserveTank.
  ///
  /// In en, this message translates to:
  /// **'+1 Reserve Tank'**
  String get wheelPrizeReserveTank;

  /// No description provided for @wheelPrizeSteadyHand.
  ///
  /// In en, this message translates to:
  /// **'+1 Steady Hand'**
  String get wheelPrizeSteadyHand;

  /// No description provided for @win2pMatchComplete.
  ///
  /// In en, this message translates to:
  /// **'2P Match Complete'**
  String get win2pMatchComplete;

  /// No description provided for @winAllStagesMastered.
  ///
  /// In en, this message translates to:
  /// **'All Stages Mastered'**
  String get winAllStagesMastered;

  /// No description provided for @winBlitzComplete.
  ///
  /// In en, this message translates to:
  /// **'Blitz Complete ({n})'**
  String winBlitzComplete(int n);

  /// No description provided for @winBossDefeated.
  ///
  /// In en, this message translates to:
  /// **'Boss Defeated'**
  String get winBossDefeated;

  /// No description provided for @winBurstComplete.
  ///
  /// In en, this message translates to:
  /// **'Burst Complete'**
  String get winBurstComplete;

  /// No description provided for @winCleanSplash.
  ///
  /// In en, this message translates to:
  /// **'Clean Splash'**
  String get winCleanSplash;

  /// No description provided for @winDailyCleared.
  ///
  /// In en, this message translates to:
  /// **'Daily Cleared'**
  String get winDailyCleared;

  /// No description provided for @winStageClear.
  ///
  /// In en, this message translates to:
  /// **'Stage {n} Clear'**
  String winStageClear(int n);

  /// No description provided for @winStealthClear.
  ///
  /// In en, this message translates to:
  /// **'Stealth Clear'**
  String get winStealthClear;

  /// No description provided for @wonPrize.
  ///
  /// In en, this message translates to:
  /// **'Won {prize}!'**
  String wonPrize(String prize);

  /// No description provided for @world01.
  ///
  /// In en, this message translates to:
  /// **'Sunny Bathroom'**
  String get world01;

  /// No description provided for @world02.
  ///
  /// In en, this message translates to:
  /// **'City Park'**
  String get world02;

  /// No description provided for @world03.
  ///
  /// In en, this message translates to:
  /// **'Forest Lake'**
  String get world03;

  /// No description provided for @world04.
  ///
  /// In en, this message translates to:
  /// **'Pine Camp'**
  String get world04;

  /// No description provided for @world05.
  ///
  /// In en, this message translates to:
  /// **'Highway Stop'**
  String get world05;

  /// No description provided for @world06.
  ///
  /// In en, this message translates to:
  /// **'Ocean Pier'**
  String get world06;

  /// No description provided for @world07.
  ///
  /// In en, this message translates to:
  /// **'Job Site'**
  String get world07;

  /// No description provided for @world08.
  ///
  /// In en, this message translates to:
  /// **'Subway Tile'**
  String get world08;

  /// No description provided for @world09.
  ///
  /// In en, this message translates to:
  /// **'Red Desert'**
  String get world09;

  /// No description provided for @world10.
  ///
  /// In en, this message translates to:
  /// **'Marble Plaza'**
  String get world10;

  /// No description provided for @world11.
  ///
  /// In en, this message translates to:
  /// **'Snowy Peak'**
  String get world11;

  /// No description provided for @world12.
  ///
  /// In en, this message translates to:
  /// **'Home Kitchen'**
  String get world12;

  /// No description provided for @world13.
  ///
  /// In en, this message translates to:
  /// **'Music Fest'**
  String get world13;

  /// No description provided for @world14.
  ///
  /// In en, this message translates to:
  /// **'Lunar Surface'**
  String get world14;

  /// No description provided for @world15.
  ///
  /// In en, this message translates to:
  /// **'Rainy Alley'**
  String get world15;

  /// No description provided for @world16.
  ///
  /// In en, this message translates to:
  /// **'Royal Hall'**
  String get world16;

  /// No description provided for @world17.
  ///
  /// In en, this message translates to:
  /// **'Volcano Rim'**
  String get world17;

  /// No description provided for @world18.
  ///
  /// In en, this message translates to:
  /// **'Golf Fairway'**
  String get world18;

  /// No description provided for @world19.
  ///
  /// In en, this message translates to:
  /// **'Pool Party'**
  String get world19;

  /// No description provided for @world20.
  ///
  /// In en, this message translates to:
  /// **'Street Court'**
  String get world20;

  /// No description provided for @world21.
  ///
  /// In en, this message translates to:
  /// **'Sunlit Gallery'**
  String get world21;

  /// No description provided for @world22.
  ///
  /// In en, this message translates to:
  /// **'Submarine Deck'**
  String get world22;

  /// No description provided for @world23.
  ///
  /// In en, this message translates to:
  /// **'Canopy Branch'**
  String get world23;

  /// No description provided for @world24.
  ///
  /// In en, this message translates to:
  /// **'Grand Stadium'**
  String get world24;

  /// No description provided for @world25.
  ///
  /// In en, this message translates to:
  /// **'Pinball Patio'**
  String get world25;

  /// No description provided for @world26.
  ///
  /// In en, this message translates to:
  /// **'Millstream Lock'**
  String get world26;

  /// No description provided for @world27.
  ///
  /// In en, this message translates to:
  /// **'Twin Meadow'**
  String get world27;

  /// No description provided for @world28.
  ///
  /// In en, this message translates to:
  /// **'Backstreet Cat'**
  String get world28;

  /// No description provided for @world29.
  ///
  /// In en, this message translates to:
  /// **'Bank Shot Gym'**
  String get world29;

  /// No description provided for @world30.
  ///
  /// In en, this message translates to:
  /// **'Seagull Pier'**
  String get world30;

  /// No description provided for @world31.
  ///
  /// In en, this message translates to:
  /// **'Portal Vault'**
  String get world31;

  /// No description provided for @world32.
  ///
  /// In en, this message translates to:
  /// **'Turbine Wash'**
  String get world32;

  /// No description provided for @world33.
  ///
  /// In en, this message translates to:
  /// **'Cryo Crater'**
  String get world33;

  /// No description provided for @world34.
  ///
  /// In en, this message translates to:
  /// **'Gale Sponge'**
  String get world34;

  /// No description provided for @world35.
  ///
  /// In en, this message translates to:
  /// **'Sensor Bot'**
  String get world35;

  /// No description provided for @world36.
  ///
  /// In en, this message translates to:
  /// **'Carousel Boss'**
  String get world36;

  /// No description provided for @worldFallback.
  ///
  /// In en, this message translates to:
  /// **'World #{index}'**
  String worldFallback(int index);

  /// No description provided for @bounceBankMirror.
  ///
  /// In en, this message translates to:
  /// **'Bank Mirror'**
  String get bounceBankMirror;

  /// No description provided for @bossRushHudBadge.
  ///
  /// In en, this message translates to:
  /// **'Boss Rush #{n}'**
  String bossRushHudBadge(int n);

  /// No description provided for @burstHudBadge.
  ///
  /// In en, this message translates to:
  /// **'Burst #{n}'**
  String burstHudBadge(int n);

  /// No description provided for @campaignStageBadge.
  ///
  /// In en, this message translates to:
  /// **'{n}. {title}'**
  String campaignStageBadge(int n, String title);

  /// No description provided for @dailyHudPrefix.
  ///
  /// In en, this message translates to:
  /// **'Daily • {title}'**
  String dailyHudPrefix(String title);

  /// No description provided for @labAddBumper.
  ///
  /// In en, this message translates to:
  /// **'+Bumper'**
  String get labAddBumper;

  /// No description provided for @labAddCups.
  ///
  /// In en, this message translates to:
  /// **'+Cups'**
  String get labAddCups;

  /// No description provided for @labAddDuck.
  ///
  /// In en, this message translates to:
  /// **'+Duck'**
  String get labAddDuck;

  /// No description provided for @labAddMirror.
  ///
  /// In en, this message translates to:
  /// **'+Mirror'**
  String get labAddMirror;

  /// No description provided for @labClearProps.
  ///
  /// In en, this message translates to:
  /// **'Clear props'**
  String get labClearProps;

  /// No description provided for @labCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get labCopyCode;

  /// No description provided for @labDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get labDraft;

  /// No description provided for @labExitLab.
  ///
  /// In en, this message translates to:
  /// **'Exit Lab'**
  String get labExitLab;

  /// No description provided for @labGravity.
  ///
  /// In en, this message translates to:
  /// **'Gravity'**
  String get labGravity;

  /// No description provided for @labLoadCode.
  ///
  /// In en, this message translates to:
  /// **'Load Code'**
  String get labLoadCode;

  /// No description provided for @labPanelChip.
  ///
  /// In en, this message translates to:
  /// **'LAB'**
  String get labPanelChip;

  /// No description provided for @labPressure.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get labPressure;

  /// No description provided for @labResetTarget.
  ///
  /// In en, this message translates to:
  /// **'Reset Target'**
  String get labResetTarget;

  /// No description provided for @labSightChip.
  ///
  /// In en, this message translates to:
  /// **'SIGHT'**
  String get labSightChip;

  /// No description provided for @labSpray.
  ///
  /// In en, this message translates to:
  /// **'Spray'**
  String get labSpray;

  /// No description provided for @labStreamDye.
  ///
  /// In en, this message translates to:
  /// **'Stream Color Dye'**
  String get labStreamDye;

  /// No description provided for @labStreamDyeTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab Stream Dye'**
  String get labStreamDyeTitle;

  /// No description provided for @labWorldChip.
  ///
  /// In en, this message translates to:
  /// **'WORLD'**
  String get labWorldChip;

  /// No description provided for @partyP1Scored.
  ///
  /// In en, this message translates to:
  /// **'Player 1 scored {pct}% in {sec}s. Beat it!'**
  String partyP1Scored(int pct, String sec);

  /// No description provided for @partyTurnPlayer.
  ///
  /// In en, this message translates to:
  /// **'P{n}'**
  String partyTurnPlayer(int n);

  /// No description provided for @stealthHudBadge.
  ///
  /// In en, this message translates to:
  /// **'Stealth #{n}'**
  String stealthHudBadge(int n);

  /// No description provided for @stickerUnlockedNamed.
  ///
  /// In en, this message translates to:
  /// **'Sticker Unlocked: {name}'**
  String stickerUnlockedNamed(String name);

  /// No description provided for @stickersUnlockedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Stickers Unlocked'**
  String stickersUnlockedCount(int count);

  /// No description provided for @wheelPrizeCoins50.
  ///
  /// In en, this message translates to:
  /// **'+50 Jackpot'**
  String get wheelPrizeCoins50;

  /// No description provided for @arcade.
  ///
  /// In en, this message translates to:
  /// **'Arcade'**
  String get arcade;

  /// No description provided for @arcadeBlitzRules.
  ///
  /// In en, this message translates to:
  /// **'Fill as many targets as you can in 60 seconds'**
  String get arcadeBlitzRules;

  /// No description provided for @arcadeBossRushRules.
  ///
  /// In en, this message translates to:
  /// **'Chain boss stages back-to-back'**
  String get arcadeBossRushRules;

  /// No description provided for @arcadeBurstRules.
  ///
  /// In en, this message translates to:
  /// **'One charged shot — make it count'**
  String get arcadeBurstRules;

  /// No description provided for @arcadeHowBlitz.
  ///
  /// In en, this message translates to:
  /// **'A 60-second clock. Each fill advances to a new target. Chase your clear count.'**
  String get arcadeHowBlitz;

  /// No description provided for @arcadeHowBossRush.
  ///
  /// In en, this message translates to:
  /// **'Fight gadget bosses in sequence. Survive as far as you can.'**
  String get arcadeHowBossRush;

  /// No description provided for @arcadeHowBurst.
  ///
  /// In en, this message translates to:
  /// **'Charge one powerful stream. Puzzle gadgets decide the shot.'**
  String get arcadeHowBurst;

  /// No description provided for @arcadeHowParty.
  ///
  /// In en, this message translates to:
  /// **'Player 1 runs first. Pass the phone. Player 2 must beat that score.'**
  String get arcadeHowParty;

  /// No description provided for @arcadeHowStealth.
  ///
  /// In en, this message translates to:
  /// **'Bullseyes stay silent. Misses raise noise. Fill the target before noise maxes out.'**
  String get arcadeHowStealth;

  /// No description provided for @arcadeHowSurvival.
  ///
  /// In en, this message translates to:
  /// **'You get a small pool of lives. Fail a stage and lose one. Clear stages to climb.'**
  String get arcadeHowSurvival;

  /// No description provided for @arcadePartyRules.
  ///
  /// In en, this message translates to:
  /// **'Pass the phone — Player 2 must beat Player 1'**
  String get arcadePartyRules;

  /// No description provided for @arcadeStealthRules.
  ///
  /// In en, this message translates to:
  /// **'Stay quiet or the sleeper wakes'**
  String get arcadeStealthRules;

  /// No description provided for @arcadeSurvivalRules.
  ///
  /// In en, this message translates to:
  /// **'Limited lives — clear stages without running dry'**
  String get arcadeSurvivalRules;

  /// No description provided for @dailyChest.
  ///
  /// In en, this message translates to:
  /// **'Daily reward'**
  String get dailyChest;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyParty.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get difficultyParty;

  /// No description provided for @eventBannerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Events coming soon'**
  String get eventBannerPlaceholder;

  /// No description provided for @homeQuip1.
  ///
  /// In en, this message translates to:
  /// **'Aim true. Flush clean.'**
  String get homeQuip1;

  /// No description provided for @homeQuip2.
  ///
  /// In en, this message translates to:
  /// **'One more bullseye?'**
  String get homeQuip2;

  /// No description provided for @homeQuip3.
  ///
  /// In en, this message translates to:
  /// **'Keep the floor dry!'**
  String get homeQuip3;

  /// No description provided for @homeQuip4.
  ///
  /// In en, this message translates to:
  /// **'Gold ring = glory.'**
  String get homeQuip4;

  /// No description provided for @homeQuip5.
  ///
  /// In en, this message translates to:
  /// **'Bank it or sink it.'**
  String get homeQuip5;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorks;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get howToPlay;

  /// No description provided for @modeArcadeDesc.
  ///
  /// In en, this message translates to:
  /// **'Survival, Stealth, Blitz & more'**
  String get modeArcadeDesc;

  /// No description provided for @modeBestRecord.
  ///
  /// In en, this message translates to:
  /// **'Best {value}'**
  String modeBestRecord(String value);

  /// No description provided for @modeDailyCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resets in {hours}h'**
  String modeDailyCountdown(int hours);

  /// No description provided for @modeDailyDesc.
  ///
  /// In en, this message translates to:
  /// **'One seeded run each day'**
  String get modeDailyDesc;

  /// No description provided for @modeDailyReady.
  ///
  /// In en, this message translates to:
  /// **'Ready now'**
  String get modeDailyReady;

  /// No description provided for @modeDailyStreakChip.
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String modeDailyStreakChip(int count);

  /// No description provided for @modeDuelDesc.
  ///
  /// In en, this message translates to:
  /// **'Race a friend on one device'**
  String get modeDuelDesc;

  /// No description provided for @modeEndlessDesc.
  ///
  /// In en, this message translates to:
  /// **'How far can you go?'**
  String get modeEndlessDesc;

  /// No description provided for @modeLabDesc.
  ///
  /// In en, this message translates to:
  /// **'Sandbox physics playground'**
  String get modeLabDesc;

  /// No description provided for @modeStagesDesc.
  ///
  /// In en, this message translates to:
  /// **'Campaign chapters & stars'**
  String get modeStagesDesc;

  /// No description provided for @modeStagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stages'**
  String get modeStagesTitle;

  /// No description provided for @physicsLab.
  ///
  /// In en, this message translates to:
  /// **'Physics Lab'**
  String get physicsLab;

  /// No description provided for @playStageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stage {n} · {title}'**
  String playStageSubtitle(int n, String title);

  /// No description provided for @playerStars.
  ///
  /// In en, this message translates to:
  /// **'{earned}/{total}'**
  String playerStars(int earned, int total);

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @splitDuel.
  ///
  /// In en, this message translates to:
  /// **'Split Duel'**
  String get splitDuel;

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get badgeNew;

  /// No description provided for @badgeLocked.
  ///
  /// In en, this message translates to:
  /// **'LOCKED'**
  String get badgeLocked;

  /// No description provided for @starProgress.
  ///
  /// In en, this message translates to:
  /// **'{earned}/{total}'**
  String starProgress(int earned, int total);

  /// No description provided for @chapterStarsProgress.
  ///
  /// In en, this message translates to:
  /// **'{earned}/{total} stars'**
  String chapterStarsProgress(int earned, int total);

  /// No description provided for @clearStageToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Clear stage {n} to unlock'**
  String clearStageToUnlock(int n);

  /// No description provided for @stageCardHintLabel.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get stageCardHintLabel;

  /// No description provided for @targetMasteryLabel.
  ///
  /// In en, this message translates to:
  /// **'{target} · {rank}'**
  String targetMasteryLabel(String target, String rank);

  /// No description provided for @starReq1.
  ///
  /// In en, this message translates to:
  /// **'Clear the stage'**
  String get starReq1;

  /// No description provided for @starReq2.
  ///
  /// In en, this message translates to:
  /// **'Accuracy ≥ 68% and mess ≤ 45%'**
  String get starReq2;

  /// No description provided for @starReq3.
  ///
  /// In en, this message translates to:
  /// **'Accuracy ≥ 82%, mess ≤ 24%, time ≤ 18s'**
  String get starReq3;

  /// No description provided for @bestAccuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'Best accuracy {pct}%'**
  String bestAccuracyLabel(int pct);

  /// No description provided for @bestScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Best {stars}★ clear'**
  String bestScoreLabel(int stars);

  /// No description provided for @ghostArcAvailable.
  ///
  /// In en, this message translates to:
  /// **'Ghost arc available'**
  String get ghostArcAvailable;

  /// No description provided for @heatBonusTotal.
  ///
  /// In en, this message translates to:
  /// **'+{percent}% coins'**
  String heatBonusTotal(int percent);

  /// No description provided for @heatCardsTray.
  ///
  /// In en, this message translates to:
  /// **'Heat Cards'**
  String get heatCardsTray;

  /// No description provided for @claimChest.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get claimChest;

  /// No description provided for @chestClaimed.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get chestClaimed;

  /// No description provided for @chestRewardCoins.
  ///
  /// In en, this message translates to:
  /// **'+{coins} coins'**
  String chestRewardCoins(int coins);

  /// No description provided for @chestRewardCoinsSupply.
  ///
  /// In en, this message translates to:
  /// **'+{coins} coins + {supply}'**
  String chestRewardCoinsSupply(int coins, String supply);

  /// No description provided for @chapterChestMid.
  ///
  /// In en, this message translates to:
  /// **'{n}★ chest'**
  String chapterChestMid(int n);

  /// No description provided for @chapterChestFull.
  ///
  /// In en, this message translates to:
  /// **'{n}★ chest'**
  String chapterChestFull(int n);

  /// No description provided for @previousChapter.
  ///
  /// In en, this message translates to:
  /// **'Previous chapter'**
  String get previousChapter;

  /// No description provided for @nextChapter.
  ///
  /// In en, this message translates to:
  /// **'Next chapter'**
  String get nextChapter;

  /// No description provided for @playStage.
  ///
  /// In en, this message translates to:
  /// **'PLAY'**
  String get playStage;

  /// No description provided for @lockedStage.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get lockedStage;

  /// No description provided for @currentStage.
  ///
  /// In en, this message translates to:
  /// **'Current stage'**
  String get currentStage;

  /// No description provided for @completedStage.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedStage;

  /// No description provided for @heatFlipOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get heatFlipOn;

  /// No description provided for @heatFlipOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get heatFlipOff;

  /// No description provided for @supplyPouch.
  ///
  /// In en, this message translates to:
  /// **'Supply pouch'**
  String get supplyPouch;

  /// No description provided for @quickToggles.
  ///
  /// In en, this message translates to:
  /// **'Quick toggles'**
  String get quickToggles;

  /// No description provided for @quitToMenu.
  ///
  /// In en, this message translates to:
  /// **'Quit to menu'**
  String get quitToMenu;

  /// No description provided for @leftHandedHud.
  ///
  /// In en, this message translates to:
  /// **'Left-handed HUD'**
  String get leftHandedHud;

  /// No description provided for @leftHandedHudSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mirror meters and FLOW for left-hand play'**
  String get leftHandedHudSubtitle;

  /// No description provided for @hudScale.
  ///
  /// In en, this message translates to:
  /// **'HUD size'**
  String get hudScale;

  /// No description provided for @hudScaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scale in-game HUD from 80% to 130%'**
  String get hudScaleSubtitle;

  /// No description provided for @pauseBestStars.
  ///
  /// In en, this message translates to:
  /// **'Best: {stars}★'**
  String pauseBestStars(int stars);

  /// No description provided for @pauseBestStats.
  ///
  /// In en, this message translates to:
  /// **'Best: {stars}★ · {accuracy}% accuracy'**
  String pauseBestStats(int stars, int accuracy);

  /// No description provided for @gadgetTipPortalTitle.
  ///
  /// In en, this message translates to:
  /// **'Portals'**
  String get gadgetTipPortalTitle;

  /// No description provided for @gadgetTipPortalBody.
  ///
  /// In en, this message translates to:
  /// **'Drops warp cleanly between linked portal rings.'**
  String get gadgetTipPortalBody;

  /// No description provided for @gadgetTipMirrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank mirrors'**
  String get gadgetTipMirrorTitle;

  /// No description provided for @gadgetTipMirrorBody.
  ///
  /// In en, this message translates to:
  /// **'Bounce off mirrors to bank the stream into the target.'**
  String get gadgetTipMirrorBody;

  /// No description provided for @gadgetTipIceTitle.
  ///
  /// In en, this message translates to:
  /// **'Ice blocks'**
  String get gadgetTipIceTitle;

  /// No description provided for @gadgetTipIceBody.
  ///
  /// In en, this message translates to:
  /// **'Warm droplets crack and shatter ice barriers.'**
  String get gadgetTipIceBody;

  /// No description provided for @gadgetTipVentTitle.
  ///
  /// In en, this message translates to:
  /// **'Air vents'**
  String get gadgetTipVentTitle;

  /// No description provided for @gadgetTipVentBody.
  ///
  /// In en, this message translates to:
  /// **'Turbines shove passing drops — ride or dodge the draft.'**
  String get gadgetTipVentBody;

  /// No description provided for @gadgetTipGravityOrbTitle.
  ///
  /// In en, this message translates to:
  /// **'Gravity orbs'**
  String get gadgetTipGravityOrbTitle;

  /// No description provided for @gadgetTipGravityOrbBody.
  ///
  /// In en, this message translates to:
  /// **'Orbs bend nearby droplets into curved paths.'**
  String get gadgetTipGravityOrbBody;

  /// No description provided for @gadgetTipWindVaneTitle.
  ///
  /// In en, this message translates to:
  /// **'Wind vane'**
  String get gadgetTipWindVaneTitle;

  /// No description provided for @gadgetTipWindVaneBody.
  ///
  /// In en, this message translates to:
  /// **'Watch the vane — wind direction shifts the stream.'**
  String get gadgetTipWindVaneBody;

  /// No description provided for @gadgetTipSpongeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sponge pad'**
  String get gadgetTipSpongeTitle;

  /// No description provided for @gadgetTipSpongeBody.
  ///
  /// In en, this message translates to:
  /// **'Sponges soak mess and can save a messy run.'**
  String get gadgetTipSpongeBody;

  /// No description provided for @gadgetTipBumperTitle.
  ///
  /// In en, this message translates to:
  /// **'Bumpers'**
  String get gadgetTipBumperTitle;

  /// No description provided for @gadgetTipBumperBody.
  ///
  /// In en, this message translates to:
  /// **'Pinball bumpers fling drops — plan the bounce chain.'**
  String get gadgetTipBumperBody;

  /// No description provided for @gadgetTipBlockerTitle.
  ///
  /// In en, this message translates to:
  /// **'Moving blocker'**
  String get gadgetTipBlockerTitle;

  /// No description provided for @gadgetTipBlockerBody.
  ///
  /// In en, this message translates to:
  /// **'Time your shot around the sliding barrier.'**
  String get gadgetTipBlockerBody;

  /// No description provided for @gadgetTipWaterwheelTitle.
  ///
  /// In en, this message translates to:
  /// **'Waterwheel'**
  String get gadgetTipWaterwheelTitle;

  /// No description provided for @gadgetTipWaterwheelBody.
  ///
  /// In en, this message translates to:
  /// **'Spin the wheel to fling drops along a new arc.'**
  String get gadgetTipWaterwheelBody;

  /// No description provided for @gadgetTipBossTitle.
  ///
  /// In en, this message translates to:
  /// **'Boss stage'**
  String get gadgetTipBossTitle;

  /// No description provided for @gadgetTipBossBody.
  ///
  /// In en, this message translates to:
  /// **'Boss gadgets react — keep filling while they move.'**
  String get gadgetTipBossBody;

  /// No description provided for @retryNow.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryNow;

  /// No description provided for @hintChipLabel.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hintChipLabel;

  /// No description provided for @hintChipCoins.
  ///
  /// In en, this message translates to:
  /// **'{coins} coins'**
  String hintChipCoins(int coins);

  /// No description provided for @hintChipWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get hintChipWatchAd;

  /// No description provided for @assistSuggestTitle.
  ///
  /// In en, this message translates to:
  /// **'Try Relaxed play?'**
  String get assistSuggestTitle;

  /// No description provided for @assistSuggestBody.
  ///
  /// In en, this message translates to:
  /// **'A gentler pace with a clearer aim trail. Stars cap at 2 while it\'s on — no shame, just splash.'**
  String get assistSuggestBody;

  /// No description provided for @assistKeepTrying.
  ///
  /// In en, this message translates to:
  /// **'Keep trying'**
  String get assistKeepTrying;

  /// No description provided for @assistEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable Relaxed play'**
  String get assistEnable;

  /// No description provided for @assistMode.
  ///
  /// In en, this message translates to:
  /// **'Relaxed play'**
  String get assistMode;

  /// No description provided for @assistModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Slower focus drain, wider target, more mess room. Stars capped at 2.'**
  String get assistModeSubtitle;

  /// No description provided for @aimSchemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Aim style'**
  String get aimSchemeTitle;

  /// No description provided for @aimSchemeKnob.
  ///
  /// In en, this message translates to:
  /// **'Knob'**
  String get aimSchemeKnob;

  /// No description provided for @aimSchemeSlingshot.
  ///
  /// In en, this message translates to:
  /// **'Slingshot'**
  String get aimSchemeSlingshot;

  /// No description provided for @aimSchemeTapToAim.
  ///
  /// In en, this message translates to:
  /// **'Tap to aim'**
  String get aimSchemeTapToAim;

  /// No description provided for @aimSchemeJoystick.
  ///
  /// In en, this message translates to:
  /// **'Joystick'**
  String get aimSchemeJoystick;

  /// No description provided for @aimSnap.
  ///
  /// In en, this message translates to:
  /// **'Angle snap'**
  String get aimSnap;

  /// No description provided for @aimSnapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Soft detent at 0° and 45°'**
  String get aimSnapSubtitle;

  /// No description provided for @aimSensitivity.
  ///
  /// In en, this message translates to:
  /// **'Aim sensitivity'**
  String get aimSensitivity;

  /// No description provided for @aimSmoothing.
  ///
  /// In en, this message translates to:
  /// **'Aim smoothing'**
  String get aimSmoothing;

  /// No description provided for @colorModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Color mode'**
  String get colorModeTitle;

  /// No description provided for @colorModeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get colorModeNormal;

  /// No description provided for @colorModeDeuteranopia.
  ///
  /// In en, this message translates to:
  /// **'Deuteranopia'**
  String get colorModeDeuteranopia;

  /// No description provided for @colorModeProtanopia.
  ///
  /// In en, this message translates to:
  /// **'Protanopia'**
  String get colorModeProtanopia;

  /// No description provided for @colorModeTritanopia.
  ///
  /// In en, this message translates to:
  /// **'Tritanopia'**
  String get colorModeTritanopia;

  /// No description provided for @highContrastHud.
  ///
  /// In en, this message translates to:
  /// **'High-contrast HUD'**
  String get highContrastHud;

  /// No description provided for @highContrastHudSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stronger borders and ink on meters'**
  String get highContrastHudSubtitle;

  /// No description provided for @hapticIntensityTitle.
  ///
  /// In en, this message translates to:
  /// **'Haptic intensity'**
  String get hapticIntensityTitle;

  /// No description provided for @hapticOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get hapticOff;

  /// No description provided for @hapticLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get hapticLow;

  /// No description provided for @hapticNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get hapticNormal;

  /// No description provided for @hapticStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get hapticStrong;

  /// No description provided for @hatCowboyTitle.
  ///
  /// In en, this message translates to:
  /// **'Trail Cowboy'**
  String get hatCowboyTitle;

  /// No description provided for @hatCowboyDesc.
  ///
  /// In en, this message translates to:
  /// **'Wide brim and a jaunty red bandana.'**
  String get hatCowboyDesc;

  /// No description provided for @hatPartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Party Cone'**
  String get hatPartyTitle;

  /// No description provided for @hatPartyDesc.
  ///
  /// In en, this message translates to:
  /// **'Polka-dot celebration cone that wobbles.'**
  String get hatPartyDesc;

  /// No description provided for @hatSnorkelTitle.
  ///
  /// In en, this message translates to:
  /// **'Snorkel Mask'**
  String get hatSnorkelTitle;

  /// No description provided for @hatSnorkelDesc.
  ///
  /// In en, this message translates to:
  /// **'Aqua mask with a curly breathing tube.'**
  String get hatSnorkelDesc;

  /// No description provided for @hatFlowerTitle.
  ///
  /// In en, this message translates to:
  /// **'Blossom Crown'**
  String get hatFlowerTitle;

  /// No description provided for @hatFlowerDesc.
  ///
  /// In en, this message translates to:
  /// **'Soft petals and leafy glow ring.'**
  String get hatFlowerDesc;

  /// No description provided for @streamLavaTitle.
  ///
  /// In en, this message translates to:
  /// **'Lava Glow'**
  String get streamLavaTitle;

  /// No description provided for @streamLavaDesc.
  ///
  /// In en, this message translates to:
  /// **'Molten orange-red ember stream.'**
  String get streamLavaDesc;

  /// No description provided for @streamMintTitle.
  ///
  /// In en, this message translates to:
  /// **'Mint Tea'**
  String get streamMintTitle;

  /// No description provided for @streamMintDesc.
  ///
  /// In en, this message translates to:
  /// **'Cool green tea droplets.'**
  String get streamMintDesc;

  /// No description provided for @streamNeonTitle.
  ///
  /// In en, this message translates to:
  /// **'Neon Pulse'**
  String get streamNeonTitle;

  /// No description provided for @streamNeonDesc.
  ///
  /// In en, this message translates to:
  /// **'Electric magenta arc pulses.'**
  String get streamNeonDesc;

  /// No description provided for @petPenguinTitle.
  ///
  /// In en, this message translates to:
  /// **'Chill Penguin'**
  String get petPenguinTitle;

  /// No description provided for @petPenguinDesc.
  ///
  /// In en, this message translates to:
  /// **'Waddles and flaps when you combo.'**
  String get petPenguinDesc;

  /// No description provided for @petOtterTitle.
  ///
  /// In en, this message translates to:
  /// **'River Otter'**
  String get petOtterTitle;

  /// No description provided for @petOtterDesc.
  ///
  /// In en, this message translates to:
  /// **'Floats on its back with a shiny pebble.'**
  String get petOtterDesc;

  /// No description provided for @petPigeonTitle.
  ///
  /// In en, this message translates to:
  /// **'City Pigeon'**
  String get petPigeonTitle;

  /// No description provided for @petPigeonDesc.
  ///
  /// In en, this message translates to:
  /// **'Pecks the floor and coos on bullseyes.'**
  String get petPigeonDesc;

  /// No description provided for @roomThemeCoralTitle.
  ///
  /// In en, this message translates to:
  /// **'Coral Reef'**
  String get roomThemeCoralTitle;

  /// No description provided for @roomThemeCoralDesc.
  ///
  /// In en, this message translates to:
  /// **'Warm reef pinks and teal mats.'**
  String get roomThemeCoralDesc;

  /// No description provided for @roomThemeNoirTitle.
  ///
  /// In en, this message translates to:
  /// **'Ink Noir'**
  String get roomThemeNoirTitle;

  /// No description provided for @roomThemeNoirDesc.
  ///
  /// In en, this message translates to:
  /// **'Moody ink-dark bathroom night.'**
  String get roomThemeNoirDesc;

  /// No description provided for @shopTabFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get shopTabFeatured;

  /// No description provided for @shopTabBoosts.
  ///
  /// In en, this message translates to:
  /// **'Boosts'**
  String get shopTabBoosts;

  /// No description provided for @shopTabCosmetics.
  ///
  /// In en, this message translates to:
  /// **'Cosmetics'**
  String get shopTabCosmetics;

  /// No description provided for @shopTabCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get shopTabCoins;

  /// No description provided for @shopTabFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get shopTabFree;

  /// No description provided for @shopFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily featured'**
  String get shopFeaturedTitle;

  /// No description provided for @shopFeaturedCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resets in {time}'**
  String shopFeaturedCountdown(String time);

  /// No description provided for @shopBoostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Boosts'**
  String get shopBoostsTitle;

  /// No description provided for @shopFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free rewards'**
  String get shopFreeTitle;

  /// No description provided for @shopThemesTab.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get shopThemesTab;

  /// No description provided for @shopNewBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get shopNewBadge;

  /// No description provided for @shopOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get shopOwned;

  /// No description provided for @shopEquipped.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get shopEquipped;

  /// No description provided for @shopBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get shopBuy;

  /// No description provided for @shopEquip.
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get shopEquip;

  /// No description provided for @shopGetCoins.
  ///
  /// In en, this message translates to:
  /// **'Get coins'**
  String get shopGetCoins;

  /// No description provided for @shopSelectItem.
  ///
  /// In en, this message translates to:
  /// **'Select an item'**
  String get shopSelectItem;

  /// No description provided for @shopCoinsSoon.
  ///
  /// In en, this message translates to:
  /// **'Coin packs coming soon.'**
  String get shopCoinsSoon;

  /// No description provided for @shopRewardedCoinsHint.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad for +{coins} coins.'**
  String shopRewardedCoinsHint(int coins);

  /// No description provided for @lockerTitle.
  ///
  /// In en, this message translates to:
  /// **'Locker'**
  String get lockerTitle;

  /// No description provided for @lockerLoadouts.
  ///
  /// In en, this message translates to:
  /// **'Loadouts'**
  String get lockerLoadouts;

  /// No description provided for @lockerStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get lockerStickers;

  /// No description provided for @lockerThemeCycle.
  ///
  /// In en, this message translates to:
  /// **'Theme: {name} — tap to cycle'**
  String lockerThemeCycle(String name);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @newBest.
  ///
  /// In en, this message translates to:
  /// **'NEW BEST'**
  String get newBest;

  /// No description provided for @bonusSpin.
  ///
  /// In en, this message translates to:
  /// **'Bonus spin'**
  String get bonusSpin;

  /// No description provided for @watchReplay.
  ///
  /// In en, this message translates to:
  /// **'Watch replay'**
  String get watchReplay;

  /// No description provided for @doubleCoinsAd.
  ///
  /// In en, this message translates to:
  /// **'2× coins · {total}'**
  String doubleCoinsAd(int total);

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get scoreLabel;

  /// No description provided for @bestCombo.
  ///
  /// In en, this message translates to:
  /// **'COMBO'**
  String get bestCombo;

  /// No description provided for @statTime.
  ///
  /// In en, this message translates to:
  /// **'TIME'**
  String get statTime;

  /// No description provided for @statMess.
  ///
  /// In en, this message translates to:
  /// **'MESS'**
  String get statMess;

  /// No description provided for @restartStage.
  ///
  /// In en, this message translates to:
  /// **'Restart stage'**
  String get restartStage;

  /// No description provided for @chapterUnlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Chapter unlocked!'**
  String get chapterUnlockedTitle;

  /// No description provided for @chapterUnlockedBody.
  ///
  /// In en, this message translates to:
  /// **'{title} is now open.'**
  String chapterUnlockedBody(String title);

  /// No description provided for @resultCausePatience.
  ///
  /// In en, this message translates to:
  /// **'Patience'**
  String get resultCausePatience;

  /// No description provided for @resultCauseMess.
  ///
  /// In en, this message translates to:
  /// **'Mess'**
  String get resultCauseMess;

  /// No description provided for @resultCauseTank.
  ///
  /// In en, this message translates to:
  /// **'Tank'**
  String get resultCauseTank;

  /// No description provided for @resultCauseNoise.
  ///
  /// In en, this message translates to:
  /// **'Noise'**
  String get resultCauseNoise;

  /// No description provided for @resultCauseTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get resultCauseTime;

  /// No description provided for @resultTipPatience.
  ///
  /// In en, this message translates to:
  /// **'Tap FLOW sooner — waiting drains focus fast.'**
  String get resultTipPatience;

  /// No description provided for @resultTipMess.
  ///
  /// In en, this message translates to:
  /// **'Aim for the bowl center; rim shots still spill.'**
  String get resultTipMess;

  /// No description provided for @resultTipTank.
  ///
  /// In en, this message translates to:
  /// **'Shorter, accurate bursts beat a long empty stream.'**
  String get resultTipTank;

  /// No description provided for @resultTipNoise.
  ///
  /// In en, this message translates to:
  /// **'Center bullseyes stay quiet; misses wake the sleeper.'**
  String get resultTipNoise;

  /// No description provided for @resultTipBlitz.
  ///
  /// In en, this message translates to:
  /// **'Clear targets faster — every second counts.'**
  String get resultTipBlitz;

  /// No description provided for @resultTipMessSponge.
  ///
  /// In en, this message translates to:
  /// **'Steer spills toward the sponge pad to soak mess.'**
  String get resultTipMessSponge;

  /// No description provided for @resultTipMessBumper.
  ///
  /// In en, this message translates to:
  /// **'Plan bumper bounces so drops land in the bowl.'**
  String get resultTipMessBumper;

  /// No description provided for @resultTipTankPortals.
  ///
  /// In en, this message translates to:
  /// **'Warp through portals for a direct fill path.'**
  String get resultTipTankPortals;

  /// No description provided for @resultTipTankMirrors.
  ///
  /// In en, this message translates to:
  /// **'Bank off mirrors to reach the target cleanly.'**
  String get resultTipTankMirrors;

  /// No description provided for @resultTipTankIce.
  ///
  /// In en, this message translates to:
  /// **'Warm shots crack ice — clear a lane, then fill.'**
  String get resultTipTankIce;

  /// No description provided for @resultTipTankBlocker.
  ///
  /// In en, this message translates to:
  /// **'Time the shot when the blocker slides clear.'**
  String get resultTipTankBlocker;

  /// No description provided for @resultTipNoiseVent.
  ///
  /// In en, this message translates to:
  /// **'Ride vents carefully — wild drafts make noise.'**
  String get resultTipNoiseVent;

  /// No description provided for @resultTipBoss.
  ///
  /// In en, this message translates to:
  /// **'Keep filling while boss gadgets move — don\'t freeze.'**
  String get resultTipBoss;

  /// No description provided for @profileRail.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileRail;

  /// No description provided for @settingsGameplay.
  ///
  /// In en, this message translates to:
  /// **'Gameplay'**
  String get settingsGameplay;

  /// No description provided for @settingsControls.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get settingsControls;

  /// No description provided for @settingsAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get settingsAudio;

  /// No description provided for @settingsDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get settingsDisplay;

  /// No description provided for @settingsAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get settingsAccessibility;

  /// No description provided for @settingsLanguageCat.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageCat;

  /// No description provided for @settingsDataPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data & Privacy'**
  String get settingsDataPrivacy;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @profileRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get profileRecords;

  /// No description provided for @profileAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy by chapter'**
  String get profileAccuracy;

  /// No description provided for @profileMastery.
  ///
  /// In en, this message translates to:
  /// **'Target Mastery'**
  String get profileMastery;

  /// No description provided for @profileStreakHeatmap.
  ///
  /// In en, this message translates to:
  /// **'Daily activity'**
  String get profileStreakHeatmap;

  /// No description provided for @profileAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get profileAchievements;

  /// No description provided for @profilePlayTime.
  ///
  /// In en, this message translates to:
  /// **'Play time'**
  String get profilePlayTime;

  /// No description provided for @profilePlayTimeValue.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String profilePlayTimeValue(int hours, int minutes);

  /// No description provided for @profileJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get profileJoined;

  /// No description provided for @profileDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get profileDisplayNameHint;

  /// No description provided for @profileHitsToNext.
  ///
  /// In en, this message translates to:
  /// **'{n} to next'**
  String profileHitsToNext(int n);

  /// No description provided for @profileMasteryMax.
  ///
  /// In en, this message translates to:
  /// **'Max rank'**
  String get profileMasteryMax;

  /// No description provided for @volumeMaster.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get volumeMaster;

  /// No description provided for @volumeMasterHint.
  ///
  /// In en, this message translates to:
  /// **'Overall volume multiplier'**
  String get volumeMasterHint;

  /// No description provided for @volumeMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get volumeMusic;

  /// No description provided for @volumeMusicHint.
  ///
  /// In en, this message translates to:
  /// **'Background music level'**
  String get volumeMusicHint;

  /// No description provided for @volumeSfx.
  ///
  /// In en, this message translates to:
  /// **'SFX'**
  String get volumeSfx;

  /// No description provided for @volumeSfxHint.
  ///
  /// In en, this message translates to:
  /// **'Game and UI sound effects'**
  String get volumeSfxHint;

  /// No description provided for @volumeAmbience.
  ///
  /// In en, this message translates to:
  /// **'Ambience'**
  String get volumeAmbience;

  /// No description provided for @volumeAmbienceHint.
  ///
  /// In en, this message translates to:
  /// **'Room tone and ambience'**
  String get volumeAmbienceHint;

  /// No description provided for @exportProgress.
  ///
  /// In en, this message translates to:
  /// **'Export progress'**
  String get exportProgress;

  /// No description provided for @exportProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Share a backup JSON of your save'**
  String get exportProgressHint;

  /// No description provided for @importProgress.
  ///
  /// In en, this message translates to:
  /// **'Import progress'**
  String get importProgress;

  /// No description provided for @importProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Load a backup JSON from a file'**
  String get importProgressHint;

  /// No description provided for @importMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Import progress'**
  String get importMergeTitle;

  /// No description provided for @importMergeBody.
  ///
  /// In en, this message translates to:
  /// **'Merge with your current save, or replace it entirely?'**
  String get importMergeBody;

  /// No description provided for @importMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get importMerge;

  /// No description provided for @importReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get importReplace;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read that progress file.'**
  String get importFailed;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Progress imported.'**
  String get importSuccess;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Progress shared.'**
  String get exportSuccess;

  /// No description provided for @resetTypeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset stats'**
  String get resetTypeConfirmTitle;

  /// No description provided for @resetTypeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Type RESET to clear campaign progress. Settings are kept.'**
  String get resetTypeConfirmBody;

  /// No description provided for @resetTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type RESET'**
  String get resetTypeHint;

  /// No description provided for @analyticsConsent.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsConsent;

  /// No description provided for @analyticsConsentHint.
  ///
  /// In en, this message translates to:
  /// **'Help improve Splash with anonymous usage data'**
  String get analyticsConsentHint;

  /// No description provided for @cloudBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up your progress'**
  String get cloudBackupTitle;

  /// No description provided for @cloudBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save across reinstalls with Google'**
  String get cloudBackupSubtitle;

  /// No description provided for @cloudBackupCta.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get cloudBackupCta;

  /// No description provided for @cloudBackupUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup isn’t set up on this build.'**
  String get cloudBackupUnavailable;

  /// No description provided for @cloudBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sign in. Try again later.'**
  String get cloudBackupFailed;

  /// No description provided for @cloudBackupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Progress backed up.'**
  String get cloudBackupSuccess;

  /// No description provided for @cloudBackupSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup on'**
  String get cloudBackupSignedIn;

  /// No description provided for @cloudBackupSignedInHint.
  ///
  /// In en, this message translates to:
  /// **'Your progress syncs when you pause or win'**
  String get cloudBackupSignedInHint;

  /// No description provided for @cloudBackupLinkGoogle.
  ///
  /// In en, this message translates to:
  /// **'Link Google account'**
  String get cloudBackupLinkGoogle;

  /// No description provided for @cloudBackupSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out of backup'**
  String get cloudBackupSignOut;

  /// No description provided for @chooseProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose progress'**
  String get chooseProgressTitle;

  /// No description provided for @chooseProgressBody.
  ///
  /// In en, this message translates to:
  /// **'This device and the cloud have very different saves. Which should we keep?'**
  String get chooseProgressBody;

  /// No description provided for @chooseProgressLocalSummary.
  ///
  /// In en, this message translates to:
  /// **'This device — stage {level}, {stars}★, {coins} coins'**
  String chooseProgressLocalSummary(int level, int stars, int coins);

  /// No description provided for @chooseProgressCloudSummary.
  ///
  /// In en, this message translates to:
  /// **'Cloud — stage {level}, {stars}★, {coins} coins'**
  String chooseProgressCloudSummary(int level, int stars, int coins);

  /// No description provided for @chooseProgressKeepLocal.
  ///
  /// In en, this message translates to:
  /// **'Keep this device'**
  String get chooseProgressKeepLocal;

  /// No description provided for @chooseProgressTakeCloud.
  ///
  /// In en, this message translates to:
  /// **'Use cloud save'**
  String get chooseProgressTakeCloud;

  /// No description provided for @leaderboards.
  ///
  /// In en, this message translates to:
  /// **'Leaderboards'**
  String get leaderboards;

  /// No description provided for @leaderboardsHint.
  ///
  /// In en, this message translates to:
  /// **'Compare Endless, Blitz, and more'**
  String get leaderboardsHint;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'Please install the latest Splash! to keep playing.'**
  String get forceUpdateBody;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyHint.
  ///
  /// In en, this message translates to:
  /// **'How we handle your data'**
  String get privacyPolicyHint;

  /// No description provided for @supportLink.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportLink;

  /// No description provided for @supportLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Report bugs and get help'**
  String get supportLinkHint;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get aboutLicenses;

  /// No description provided for @aboutLicensesHint.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get aboutLicensesHint;

  /// No description provided for @aboutCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get aboutCredits;

  /// No description provided for @aboutCreditsHint.
  ///
  /// In en, this message translates to:
  /// **'People and tools behind Splash'**
  String get aboutCreditsHint;

  /// No description provided for @aboutCreditsBody.
  ///
  /// In en, this message translates to:
  /// **'Splash! by Dr Rank.\nBuilt with Flutter.\nPhysics, paint, and polish by the Splash team.'**
  String get aboutCreditsBody;

  /// No description provided for @aboutBuild.
  ///
  /// In en, this message translates to:
  /// **'Build {build}'**
  String aboutBuild(String build);

  /// No description provided for @achievementLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get achievementLocked;

  /// No description provided for @achievementProgress.
  ///
  /// In en, this message translates to:
  /// **'{current}/{goal}'**
  String achievementProgress(int current, int goal);

  /// No description provided for @autoAdvance.
  ///
  /// In en, this message translates to:
  /// **'Auto-advance'**
  String get autoAdvance;

  /// No description provided for @autoAdvanceHint.
  ///
  /// In en, this message translates to:
  /// **'Jump to the next stage after a clear'**
  String get autoAdvanceHint;

  /// No description provided for @onboardingSkipAll.
  ///
  /// In en, this message translates to:
  /// **'Skip all'**
  String get onboardingSkipAll;

  /// No description provided for @onboardingLogoTagline.
  ///
  /// In en, this message translates to:
  /// **'Aim. Flow. Splash!'**
  String get onboardingLogoTagline;

  /// No description provided for @onboardingCardAimTitle.
  ///
  /// In en, this message translates to:
  /// **'Aim'**
  String get onboardingCardAimTitle;

  /// No description provided for @onboardingCardAimBody.
  ///
  /// In en, this message translates to:
  /// **'Pull, drag, or tap to set your shot angle and power.'**
  String get onboardingCardAimBody;

  /// No description provided for @onboardingCardFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Flow'**
  String get onboardingCardFlowTitle;

  /// No description provided for @onboardingCardFlowBody.
  ///
  /// In en, this message translates to:
  /// **'Hold FLOW to pour. Ease off to stop. Timing is everything.'**
  String get onboardingCardFlowBody;

  /// No description provided for @onboardingCardScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get onboardingCardScoreTitle;

  /// No description provided for @onboardingCardScoreBody.
  ///
  /// In en, this message translates to:
  /// **'Hit the gold center for bullseyes, stars, and clean flushes.'**
  String get onboardingCardScoreBody;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s play'**
  String get onboardingStart;

  /// No description provided for @onboardingCoachAimTitle.
  ///
  /// In en, this message translates to:
  /// **'Aim your shot'**
  String get onboardingCoachAimTitle;

  /// No description provided for @onboardingCoachAimBody.
  ///
  /// In en, this message translates to:
  /// **'Move the aim to line up with the bowl.'**
  String get onboardingCoachAimBody;

  /// No description provided for @onboardingCoachFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Start the flow'**
  String get onboardingCoachFlowTitle;

  /// No description provided for @onboardingCoachFlowBody.
  ///
  /// In en, this message translates to:
  /// **'Press and hold FLOW to pour into the target.'**
  String get onboardingCoachFlowBody;

  /// No description provided for @onboardingCoachBullseyeTitle.
  ///
  /// In en, this message translates to:
  /// **'Hit the gold center'**
  String get onboardingCoachBullseyeTitle;

  /// No description provided for @onboardingCoachBullseyeBody.
  ///
  /// In en, this message translates to:
  /// **'Steer into the bright gold bullseye for bonus score.'**
  String get onboardingCoachBullseyeBody;

  /// No description provided for @onboardingCoachSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Nice flush!'**
  String get onboardingCoachSuccessTitle;

  /// No description provided for @onboardingCoachSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Fill the bowl to clear the stage. You\'ve got this.'**
  String get onboardingCoachSuccessBody;

  /// No description provided for @onboardingControlsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your aim style'**
  String get onboardingControlsTitle;

  /// No description provided for @onboardingControlsBody.
  ///
  /// In en, this message translates to:
  /// **'Try the one that feels natural. You can change this later in Settings.'**
  String get onboardingControlsBody;

  /// No description provided for @onboardingA11yTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it comfortable'**
  String get onboardingA11yTitle;

  /// No description provided for @onboardingA11yBody.
  ///
  /// In en, this message translates to:
  /// **'Quick picks you can tweak anytime in Settings.'**
  String get onboardingA11yBody;

  /// No description provided for @onboardingA11yLargerHud.
  ///
  /// In en, this message translates to:
  /// **'Larger HUD'**
  String get onboardingA11yLargerHud;

  /// No description provided for @onboardingA11yLargerHudHint.
  ///
  /// In en, this message translates to:
  /// **'Scale meters and buttons up a bit'**
  String get onboardingA11yLargerHudHint;

  /// No description provided for @onboardingA11yHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get onboardingA11yHaptics;

  /// No description provided for @onboardingA11yHapticsHint.
  ///
  /// In en, this message translates to:
  /// **'Feel soft taps when you score'**
  String get onboardingA11yHapticsHint;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @replayTutorial.
  ///
  /// In en, this message translates to:
  /// **'Replay tutorial'**
  String get replayTutorial;

  /// No description provided for @comboOnFire.
  ///
  /// In en, this message translates to:
  /// **'ON FIRE!'**
  String get comboOnFire;

  /// No description provided for @comboHeatingUp.
  ///
  /// In en, this message translates to:
  /// **'HEATING UP!'**
  String get comboHeatingUp;

  /// No description provided for @comboBlazing.
  ///
  /// In en, this message translates to:
  /// **'BLAZING!'**
  String get comboBlazing;

  /// No description provided for @comboLegendary.
  ///
  /// In en, this message translates to:
  /// **'LEGENDARY!'**
  String get comboLegendary;

  /// No description provided for @metaLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String metaLevelLabel(int level);

  /// No description provided for @metaXpGain.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String metaXpGain(int xp);

  /// No description provided for @metaLevelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Level up!'**
  String get metaLevelUpTitle;

  /// No description provided for @metaLevelReached.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String metaLevelReached(int level);

  /// No description provided for @metaRewardCoins.
  ///
  /// In en, this message translates to:
  /// **'+{coins} coins'**
  String metaRewardCoins(int coins);

  /// No description provided for @metaRewardSupply.
  ///
  /// In en, this message translates to:
  /// **'Supply pack'**
  String get metaRewardSupply;

  /// No description provided for @metaRewardCosmetic.
  ///
  /// In en, this message translates to:
  /// **'Cosmetic unlock'**
  String get metaRewardCosmetic;

  /// No description provided for @metaNice.
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get metaNice;

  /// No description provided for @metaMissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missions'**
  String get metaMissionsTitle;

  /// No description provided for @metaMissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily and weekly goals with coin rewards'**
  String get metaMissionsSubtitle;

  /// No description provided for @metaDailyMissions.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get metaDailyMissions;

  /// No description provided for @metaWeeklyMissions.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get metaWeeklyMissions;

  /// No description provided for @metaClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get metaClaim;

  /// No description provided for @metaClaimed.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get metaClaimed;

  /// No description provided for @metaReroll.
  ///
  /// In en, this message translates to:
  /// **'Reroll'**
  String get metaReroll;

  /// No description provided for @metaRerollUsed.
  ///
  /// In en, this message translates to:
  /// **'Already rerolled today'**
  String get metaRerollUsed;

  /// No description provided for @metaRerollNeedCoins.
  ///
  /// In en, this message translates to:
  /// **'Need more coins'**
  String get metaRerollNeedCoins;

  /// No description provided for @metaMissionBullseyes.
  ///
  /// In en, this message translates to:
  /// **'Land {count} bullseyes'**
  String metaMissionBullseyes(int count);

  /// No description provided for @metaMissionClearLowMess.
  ///
  /// In en, this message translates to:
  /// **'Clear {count} stages with ≤20% mess'**
  String metaMissionClearLowMess(int count);

  /// No description provided for @metaMissionPlayBlitz.
  ///
  /// In en, this message translates to:
  /// **'Play Blitz {count} time(s)'**
  String metaMissionPlayBlitz(int count);

  /// No description provided for @metaMissionReachCombo.
  ///
  /// In en, this message translates to:
  /// **'Reach combo {count}'**
  String metaMissionReachCombo(int count);

  /// No description provided for @metaMissionCollectRings.
  ///
  /// In en, this message translates to:
  /// **'Collect {count} coin rings'**
  String metaMissionCollectRings(int count);

  /// No description provided for @metaMissionWinNoSupplies.
  ///
  /// In en, this message translates to:
  /// **'Win {count} stages without supplies'**
  String metaMissionWinNoSupplies(int count);

  /// No description provided for @metaMissionClearStages.
  ///
  /// In en, this message translates to:
  /// **'Clear {count} stages'**
  String metaMissionClearStages(int count);

  /// No description provided for @metaMissionEarnStars.
  ///
  /// In en, this message translates to:
  /// **'Earn {count} stars'**
  String metaMissionEarnStars(int count);

  /// No description provided for @metaLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily login'**
  String get metaLoginTitle;

  /// No description provided for @metaLoginStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak {count}'**
  String metaLoginStreak(int count);

  /// No description provided for @metaLoginFreeze.
  ///
  /// In en, this message translates to:
  /// **'Streak freezes: {count}'**
  String metaLoginFreeze(int count);

  /// No description provided for @metaClaimLogin.
  ///
  /// In en, this message translates to:
  /// **'Claim today'**
  String get metaClaimLogin;

  /// No description provided for @metaBuyFreeze.
  ///
  /// In en, this message translates to:
  /// **'Buy freeze ({cost})'**
  String metaBuyFreeze(int cost);

  /// No description provided for @metaSideQuestBank.
  ///
  /// In en, this message translates to:
  /// **'Bank shot'**
  String get metaSideQuestBank;

  /// No description provided for @metaSideQuestPar.
  ///
  /// In en, this message translates to:
  /// **'Under par time'**
  String get metaSideQuestPar;

  /// No description provided for @metaSideQuestCombo.
  ///
  /// In en, this message translates to:
  /// **'Combo 12+'**
  String get metaSideQuestCombo;

  /// No description provided for @metaSideQuestLid.
  ///
  /// In en, this message translates to:
  /// **'No lid hits'**
  String get metaSideQuestLid;

  /// No description provided for @metaSideQuestRings.
  ///
  /// In en, this message translates to:
  /// **'All rings'**
  String get metaSideQuestRings;

  /// No description provided for @metaSideQuestMess.
  ///
  /// In en, this message translates to:
  /// **'Mess under 10%'**
  String get metaSideQuestMess;

  /// No description provided for @metaMedalToast.
  ///
  /// In en, this message translates to:
  /// **'Side quest medal!'**
  String get metaMedalToast;

  /// No description provided for @metaNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get metaNotifTitle;

  /// No description provided for @metaNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Your Splash! streak is waiting — jump in for a quick flush.'**
  String get metaNotifBody;

  /// No description provided for @metaNotifStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Streak at risk'**
  String get metaNotifStreakTitle;

  /// No description provided for @metaNotifStreakBody.
  ///
  /// In en, this message translates to:
  /// **'Claim today’s login or play a stage to keep your streak.'**
  String get metaNotifStreakBody;

  /// No description provided for @metaNotifEnable.
  ///
  /// In en, this message translates to:
  /// **'Daily play reminders'**
  String get metaNotifEnable;

  /// No description provided for @metaNotifEnableHint.
  ///
  /// In en, this message translates to:
  /// **'Opt-in local reminder at your chosen time'**
  String get metaNotifEnableHint;

  /// No description provided for @metaNotifTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get metaNotifTime;

  /// No description provided for @metaNotifPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications permission was denied'**
  String get metaNotifPermissionDenied;

  /// No description provided for @level_37_title.
  ///
  /// In en, this message translates to:
  /// **'Matatu Stage'**
  String get level_37_title;

  /// No description provided for @level_37_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Thread the bounce pad and fill the roadside jerrycan!'**
  String get level_37_subtitle;

  /// No description provided for @level_37_hint.
  ///
  /// In en, this message translates to:
  /// **'Bank off the bounce pad into the jerrycan mouth.'**
  String get level_37_hint;

  /// No description provided for @world37.
  ///
  /// In en, this message translates to:
  /// **'Matatu Stage'**
  String get world37;

  /// No description provided for @level_38_title.
  ///
  /// In en, this message translates to:
  /// **'Shamba at Dawn'**
  String get level_38_title;

  /// No description provided for @level_38_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Drift through the shimmering slow-mo bubble into the maize row.'**
  String get level_38_subtitle;

  /// No description provided for @level_38_hint.
  ///
  /// In en, this message translates to:
  /// **'Enter the bubble to slow your arc, then tip into the maize.'**
  String get level_38_hint;

  /// No description provided for @world38.
  ///
  /// In en, this message translates to:
  /// **'Shamba Dawn'**
  String get world38;

  /// No description provided for @level_39_title.
  ///
  /// In en, this message translates to:
  /// **'Nairobi Rooftop'**
  String get level_39_title;

  /// No description provided for @level_39_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Ride the wind tunnel across the roof into the water tank.'**
  String get level_39_subtitle;

  /// No description provided for @level_39_hint.
  ///
  /// In en, this message translates to:
  /// **'Aim into the tunnel so it carries you to the tank.'**
  String get level_39_hint;

  /// No description provided for @world39.
  ///
  /// In en, this message translates to:
  /// **'Nairobi Roof'**
  String get world39;

  /// No description provided for @level_40_title.
  ///
  /// In en, this message translates to:
  /// **'Savannah Acacia'**
  String get level_40_title;

  /// No description provided for @level_40_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Flip gravity in the violet strip to loft under the acacia canopy.'**
  String get level_40_subtitle;

  /// No description provided for @level_40_hint.
  ///
  /// In en, this message translates to:
  /// **'Pass through the flip strip to curve upward into the tree.'**
  String get level_40_hint;

  /// No description provided for @world40.
  ///
  /// In en, this message translates to:
  /// **'Savannah Acacia'**
  String get world40;

  /// No description provided for @level_41_title.
  ///
  /// In en, this message translates to:
  /// **'Jiko Kitchen'**
  String get level_41_title;

  /// No description provided for @level_41_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Weight the pressure switch to drop the gate, then steam-quench the jiko.'**
  String get level_41_subtitle;

  /// No description provided for @level_41_hint.
  ///
  /// In en, this message translates to:
  /// **'Soak the floor switch first so the gate drops open.'**
  String get level_41_hint;

  /// No description provided for @world41.
  ///
  /// In en, this message translates to:
  /// **'Jiko Kitchen'**
  String get world41;

  /// No description provided for @level_42_title.
  ///
  /// In en, this message translates to:
  /// **'Mombasa Dhow'**
  String get level_42_title;

  /// No description provided for @level_42_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Time the rotating paddle and splash the harbor dhow.'**
  String get level_42_subtitle;

  /// No description provided for @level_42_hint.
  ///
  /// In en, this message translates to:
  /// **'Bank off the paddle when it faces the dhow.'**
  String get level_42_hint;

  /// No description provided for @world42.
  ///
  /// In en, this message translates to:
  /// **'Mombasa Dhow'**
  String get world42;

  /// No description provided for @level_43_title.
  ///
  /// In en, this message translates to:
  /// **'Bounce Primer'**
  String get level_43_title;

  /// No description provided for @level_43_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn the spring pad — energy×1.15 into a classic bowl.'**
  String get level_43_subtitle;

  /// No description provided for @level_43_hint.
  ///
  /// In en, this message translates to:
  /// **'Chain both bounce pads into the fountain.'**
  String get level_43_hint;

  /// No description provided for @world43.
  ///
  /// In en, this message translates to:
  /// **'Bounce Primer'**
  String get world43;

  /// No description provided for @level_44_title.
  ///
  /// In en, this message translates to:
  /// **'Prism Fan'**
  String get level_44_title;

  /// No description provided for @level_44_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Split once — three beams share one droplet of progress.'**
  String get level_44_subtitle;

  /// No description provided for @level_44_hint.
  ///
  /// In en, this message translates to:
  /// **'Hit the prism so the middle beam finds the crater.'**
  String get level_44_hint;

  /// No description provided for @world44.
  ///
  /// In en, this message translates to:
  /// **'Prism Fan'**
  String get world44;

  /// No description provided for @level_45_title.
  ///
  /// In en, this message translates to:
  /// **'Slow Tunnel'**
  String get level_45_title;

  /// No description provided for @level_45_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Slow-mo bubble into a fierce wind tunnel.'**
  String get level_45_subtitle;

  /// No description provided for @level_45_hint.
  ///
  /// In en, this message translates to:
  /// **'Slow down, then let the tunnel shove you into the drain.'**
  String get level_45_hint;

  /// No description provided for @world45.
  ///
  /// In en, this message translates to:
  /// **'Slow Tunnel'**
  String get world45;

  /// No description provided for @level_46_title.
  ///
  /// In en, this message translates to:
  /// **'Switch & Gate'**
  String get level_46_title;

  /// No description provided for @level_46_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Open the sealed gate with the pressure plate.'**
  String get level_46_subtitle;

  /// No description provided for @level_46_hint.
  ///
  /// In en, this message translates to:
  /// **'Fill the switch, then shoot through the open gate.'**
  String get level_46_hint;

  /// No description provided for @world46.
  ///
  /// In en, this message translates to:
  /// **'Switch Gate'**
  String get world46;

  /// No description provided for @level_47_title.
  ///
  /// In en, this message translates to:
  /// **'Paddle Flip'**
  String get level_47_title;

  /// No description provided for @level_47_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Rotating paddle plus a gravity flip strip.'**
  String get level_47_subtitle;

  /// No description provided for @level_47_hint.
  ///
  /// In en, this message translates to:
  /// **'Bank the paddle, then ride the flip strip into the trough.'**
  String get level_47_hint;

  /// No description provided for @world47.
  ///
  /// In en, this message translates to:
  /// **'Paddle Flip'**
  String get world47;

  /// No description provided for @level_48_title.
  ///
  /// In en, this message translates to:
  /// **'BOSS: Gadget Gauntlet'**
  String get level_48_title;

  /// No description provided for @level_48_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Finale — prism, tunnel, paddle, and pad in one wild boss mix!'**
  String get level_48_subtitle;

  /// No description provided for @level_48_hint.
  ///
  /// In en, this message translates to:
  /// **'BOSS: Survive the gadget chain and crown the trophy!'**
  String get level_48_hint;

  /// No description provided for @world48.
  ///
  /// In en, this message translates to:
  /// **'Gadget Boss'**
  String get world48;

  /// No description provided for @chapter7.
  ///
  /// In en, this message translates to:
  /// **'Ch.7 Jambo Journey'**
  String get chapter7;

  /// No description provided for @chapter8.
  ///
  /// In en, this message translates to:
  /// **'Ch.8 Gadget Gauntlet'**
  String get chapter8;

  /// No description provided for @labAddBouncePad.
  ///
  /// In en, this message translates to:
  /// **'Bounce Pad'**
  String get labAddBouncePad;

  /// No description provided for @labAddSplitter.
  ///
  /// In en, this message translates to:
  /// **'Prism'**
  String get labAddSplitter;

  /// No description provided for @labAddSlowMo.
  ///
  /// In en, this message translates to:
  /// **'Slow-Mo'**
  String get labAddSlowMo;

  /// No description provided for @labAddWindTunnel.
  ///
  /// In en, this message translates to:
  /// **'Tunnel'**
  String get labAddWindTunnel;

  /// No description provided for @gaugeJerrycan.
  ///
  /// In en, this message translates to:
  /// **'CAN'**
  String get gaugeJerrycan;

  /// No description provided for @gaugeMaize.
  ///
  /// In en, this message translates to:
  /// **'MAIZE'**
  String get gaugeMaize;

  /// No description provided for @gaugeWaterTank.
  ///
  /// In en, this message translates to:
  /// **'TANK'**
  String get gaugeWaterTank;

  /// No description provided for @gaugeAcacia.
  ///
  /// In en, this message translates to:
  /// **'TREE'**
  String get gaugeAcacia;

  /// No description provided for @gaugeJiko.
  ///
  /// In en, this message translates to:
  /// **'JIKO'**
  String get gaugeJiko;

  /// No description provided for @gaugeDhow.
  ///
  /// In en, this message translates to:
  /// **'DHOW'**
  String get gaugeDhow;

  /// No description provided for @gauntlet.
  ///
  /// In en, this message translates to:
  /// **'Gauntlet'**
  String get gauntlet;

  /// No description provided for @gauntletWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly Gauntlet'**
  String get gauntletWeekly;

  /// No description provided for @arcadeGauntletRules.
  ///
  /// In en, this message translates to:
  /// **'12-round roguelite: 3 lives, pick perks between rounds'**
  String get arcadeGauntletRules;

  /// No description provided for @arcadeWeeklyGauntletRules.
  ///
  /// In en, this message translates to:
  /// **'Same seed all week — climb the shared ladder'**
  String get arcadeWeeklyGauntletRules;

  /// No description provided for @arcadeHowGauntlet.
  ///
  /// In en, this message translates to:
  /// **'Clear endless-style rounds. Every 4th is a boss. Between rounds pick a perk. Risky Deal trades a curse for a legendary perk or double coins. One life pool for the whole run.'**
  String get arcadeHowGauntlet;

  /// No description provided for @arcadeHowWeeklyGauntlet.
  ///
  /// In en, this message translates to:
  /// **'Identical to Gauntlet, but the run seed is fixed to this ISO week so everyone faces the same sequence.'**
  String get arcadeHowWeeklyGauntlet;

  /// No description provided for @gauntletHudBadge.
  ///
  /// In en, this message translates to:
  /// **'Gauntlet {round}/{max}'**
  String gauntletHudBadge(int round, int max);

  /// No description provided for @gauntletRound.
  ///
  /// In en, this message translates to:
  /// **'R{round}/{max}'**
  String gauntletRound(int round, int max);

  /// No description provided for @gauntletBossRound.
  ///
  /// In en, this message translates to:
  /// **'BOSS {round}/{max}'**
  String gauntletBossRound(int round, int max);

  /// No description provided for @gauntletPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a Perk'**
  String get gauntletPickTitle;

  /// No description provided for @gauntletPickSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cards reshape the next rounds of your run.'**
  String get gauntletPickSubtitle;

  /// No description provided for @gauntletRiskyTitle.
  ///
  /// In en, this message translates to:
  /// **'Risky Deal'**
  String get gauntletRiskyTitle;

  /// No description provided for @gauntletRiskyDesc.
  ///
  /// In en, this message translates to:
  /// **'Accept curse: {curse}'**
  String gauntletRiskyDesc(String curse);

  /// No description provided for @gauntletRiskyLegendary.
  ///
  /// In en, this message translates to:
  /// **'Curse → Legendary'**
  String get gauntletRiskyLegendary;

  /// No description provided for @gauntletRiskyDouble.
  ///
  /// In en, this message translates to:
  /// **'Curse → 2× coins'**
  String get gauntletRiskyDouble;

  /// No description provided for @gauntletSkipPerk.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get gauntletSkipPerk;

  /// No description provided for @gauntletVictoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Gauntlet Cleared!'**
  String get gauntletVictoryTitle;

  /// No description provided for @gauntletDefeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Run Over'**
  String get gauntletDefeatTitle;

  /// No description provided for @gauntletDepthLabel.
  ///
  /// In en, this message translates to:
  /// **'Depth'**
  String get gauntletDepthLabel;

  /// No description provided for @gauntletScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get gauntletScoreLabel;

  /// No description provided for @gauntletCoinsLabel.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get gauntletCoinsLabel;

  /// No description provided for @gauntletBestLabel.
  ///
  /// In en, this message translates to:
  /// **'Best depth'**
  String get gauntletBestLabel;

  /// No description provided for @gauntletWeeklyBestLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly best'**
  String get gauntletWeeklyBestLabel;

  /// No description provided for @gauntletPerksUsed.
  ///
  /// In en, this message translates to:
  /// **'Perks'**
  String get gauntletPerksUsed;

  /// No description provided for @gauntletRetry.
  ///
  /// In en, this message translates to:
  /// **'New Run'**
  String get gauntletRetry;

  /// No description provided for @perkRarityCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get perkRarityCommon;

  /// No description provided for @perkRarityRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get perkRarityRare;

  /// No description provided for @perkRarityLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get perkRarityLegendary;

  /// No description provided for @perk_wide_bowl_title.
  ///
  /// In en, this message translates to:
  /// **'Wide Bowl'**
  String get perk_wide_bowl_title;

  /// No description provided for @perk_wide_bowl_desc.
  ///
  /// In en, this message translates to:
  /// **'+12% target width'**
  String get perk_wide_bowl_desc;

  /// No description provided for @perk_steady_hands_title.
  ///
  /// In en, this message translates to:
  /// **'Steady Hands'**
  String get perk_steady_hands_title;

  /// No description provided for @perk_steady_hands_desc.
  ///
  /// In en, this message translates to:
  /// **'−25% aim tremor'**
  String get perk_steady_hands_desc;

  /// No description provided for @perk_deep_tank_title.
  ///
  /// In en, this message translates to:
  /// **'Deep Tank'**
  String get perk_deep_tank_title;

  /// No description provided for @perk_deep_tank_desc.
  ///
  /// In en, this message translates to:
  /// **'+20% bladder capacity'**
  String get perk_deep_tank_desc;

  /// No description provided for @perk_bank_bonus_title.
  ///
  /// In en, this message translates to:
  /// **'Bank Bonus'**
  String get perk_bank_bonus_title;

  /// No description provided for @perk_bank_bonus_desc.
  ///
  /// In en, this message translates to:
  /// **'+0.5 fill on banked hits'**
  String get perk_bank_bonus_desc;

  /// No description provided for @perk_second_wind_title.
  ///
  /// In en, this message translates to:
  /// **'Second Wind'**
  String get perk_second_wind_title;

  /// No description provided for @perk_second_wind_desc.
  ///
  /// In en, this message translates to:
  /// **'+1 life for the run'**
  String get perk_second_wind_desc;

  /// No description provided for @perk_lucky_rings_title.
  ///
  /// In en, this message translates to:
  /// **'Lucky Rings'**
  String get perk_lucky_rings_title;

  /// No description provided for @perk_lucky_rings_desc.
  ///
  /// In en, this message translates to:
  /// **'Coin rings pay ×2'**
  String get perk_lucky_rings_desc;

  /// No description provided for @perk_slow_drain_title.
  ///
  /// In en, this message translates to:
  /// **'Slow Drain'**
  String get perk_slow_drain_title;

  /// No description provided for @perk_slow_drain_desc.
  ///
  /// In en, this message translates to:
  /// **'−20% patience drain'**
  String get perk_slow_drain_desc;

  /// No description provided for @perk_magnet_mouth_title.
  ///
  /// In en, this message translates to:
  /// **'Magnet Mouth'**
  String get perk_magnet_mouth_title;

  /// No description provided for @perk_magnet_mouth_desc.
  ///
  /// In en, this message translates to:
  /// **'+8px catch radius'**
  String get perk_magnet_mouth_desc;

  /// No description provided for @perk_combo_keeper_title.
  ///
  /// In en, this message translates to:
  /// **'Combo Keeper'**
  String get perk_combo_keeper_title;

  /// No description provided for @perk_combo_keeper_desc.
  ///
  /// In en, this message translates to:
  /// **'First miss keeps your combo'**
  String get perk_combo_keeper_desc;

  /// No description provided for @perk_big_spender_title.
  ///
  /// In en, this message translates to:
  /// **'Big Spender'**
  String get perk_big_spender_title;

  /// No description provided for @perk_big_spender_desc.
  ///
  /// In en, this message translates to:
  /// **'×1.2 coins this run'**
  String get perk_big_spender_desc;

  /// No description provided for @perk_ice_breaker_title.
  ///
  /// In en, this message translates to:
  /// **'Ice Breaker'**
  String get perk_ice_breaker_title;

  /// No description provided for @perk_ice_breaker_desc.
  ///
  /// In en, this message translates to:
  /// **'Ice HP −50%'**
  String get perk_ice_breaker_desc;

  /// No description provided for @perk_wind_whisper_title.
  ///
  /// In en, this message translates to:
  /// **'Wind Whisperer'**
  String get perk_wind_whisper_title;

  /// No description provided for @perk_wind_whisper_desc.
  ///
  /// In en, this message translates to:
  /// **'−25% wind'**
  String get perk_wind_whisper_desc;

  /// No description provided for @perk_bullseye_boost_title.
  ///
  /// In en, this message translates to:
  /// **'Bullseye Boost'**
  String get perk_bullseye_boost_title;

  /// No description provided for @perk_bullseye_boost_desc.
  ///
  /// In en, this message translates to:
  /// **'+20% bullseye radius'**
  String get perk_bullseye_boost_desc;

  /// No description provided for @perk_last_drop_title.
  ///
  /// In en, this message translates to:
  /// **'Last Drop'**
  String get perk_last_drop_title;

  /// No description provided for @perk_last_drop_desc.
  ///
  /// In en, this message translates to:
  /// **'One free tank refill'**
  String get perk_last_drop_desc;

  /// No description provided for @perk_fast_fingers_title.
  ///
  /// In en, this message translates to:
  /// **'Fast Fingers'**
  String get perk_fast_fingers_title;

  /// No description provided for @perk_fast_fingers_desc.
  ///
  /// In en, this message translates to:
  /// **'+10% flow; bladder cost compensated'**
  String get perk_fast_fingers_desc;

  /// No description provided for @perk_lucky_seven_title.
  ///
  /// In en, this message translates to:
  /// **'Lucky Seven'**
  String get perk_lucky_seven_title;

  /// No description provided for @perk_lucky_seven_desc.
  ///
  /// In en, this message translates to:
  /// **'Every 7th droplet counts double'**
  String get perk_lucky_seven_desc;

  /// No description provided for @curse_gusty_title.
  ///
  /// In en, this message translates to:
  /// **'Gusty'**
  String get curse_gusty_title;

  /// No description provided for @curse_gusty_desc.
  ///
  /// In en, this message translates to:
  /// **'Wind +25%'**
  String get curse_gusty_desc;

  /// No description provided for @curse_leaky_title.
  ///
  /// In en, this message translates to:
  /// **'Leaky Tank'**
  String get curse_leaky_title;

  /// No description provided for @curse_leaky_desc.
  ///
  /// In en, this message translates to:
  /// **'Tank −15%'**
  String get curse_leaky_desc;

  /// No description provided for @curse_skinny_title.
  ///
  /// In en, this message translates to:
  /// **'Skinny Rim'**
  String get curse_skinny_title;

  /// No description provided for @curse_skinny_desc.
  ///
  /// In en, this message translates to:
  /// **'Target −10%'**
  String get curse_skinny_desc;

  /// No description provided for @shopCoinsOffersTitle.
  ///
  /// In en, this message translates to:
  /// **'Coins & Offers'**
  String get shopCoinsOffersTitle;

  /// No description provided for @shopStarterPack.
  ///
  /// In en, this message translates to:
  /// **'Starter Pack'**
  String get shopStarterPack;

  /// No description provided for @shopRemoveAds.
  ///
  /// In en, this message translates to:
  /// **'Remove Ads'**
  String get shopRemoveAds;

  /// No description provided for @shopAdsRemoved.
  ///
  /// In en, this message translates to:
  /// **'Ads removed'**
  String get shopAdsRemoved;

  /// No description provided for @shopCoinPackTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} coins'**
  String shopCoinPackTitle(int count);

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @restorePurchasesHint.
  ///
  /// In en, this message translates to:
  /// **'Reload Remove Ads / Starter Pack entitlements'**
  String get restorePurchasesHint;

  /// No description provided for @purchasesRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored'**
  String get purchasesRestored;

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Purchase pending…'**
  String get purchasePending;

  /// No description provided for @umpConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Ad personalization (UMP)'**
  String get umpConsentTitle;

  /// No description provided for @umpConsentUnknownHint.
  ///
  /// In en, this message translates to:
  /// **'Consent form placeholder — wire Google UMP next'**
  String get umpConsentUnknownHint;

  /// No description provided for @umpConsentStatusHint.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String umpConsentStatusHint(String status);

  /// No description provided for @umpConsentSaved.
  ///
  /// In en, this message translates to:
  /// **'Privacy preference saved (placeholder)'**
  String get umpConsentSaved;

  /// No description provided for @acceptChallenge.
  ///
  /// In en, this message translates to:
  /// **'Accept challenge'**
  String get acceptChallenge;

  /// No description provided for @recentChallenges.
  ///
  /// In en, this message translates to:
  /// **'Recent challenges'**
  String get recentChallenges;

  /// No description provided for @raceMyGhost.
  ///
  /// In en, this message translates to:
  /// **'Race my ghost'**
  String get raceMyGhost;

  /// No description provided for @timeAttack.
  ///
  /// In en, this message translates to:
  /// **'Time Attack'**
  String get timeAttack;

  /// No description provided for @studioVerifyBeforeShare.
  ///
  /// In en, this message translates to:
  /// **'Verify the level once before sharing.'**
  String get studioVerifyBeforeShare;

  /// No description provided for @studioShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share {emoji} {name}'**
  String studioShareTitle(String emoji, String name);

  /// No description provided for @studioTestPlay.
  ///
  /// In en, this message translates to:
  /// **'Test play'**
  String get studioTestPlay;

  /// No description provided for @studioVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get studioVerify;

  /// No description provided for @studioShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get studioShare;

  /// No description provided for @studioRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get studioRename;

  /// No description provided for @studioNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get studioNew;

  /// No description provided for @studioOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get studioOpen;

  /// No description provided for @studioSavedToMyLevels.
  ///
  /// In en, this message translates to:
  /// **'Saved to My Levels'**
  String get studioSavedToMyLevels;

  /// No description provided for @studioSaveCopy.
  ///
  /// In en, this message translates to:
  /// **'Save copy'**
  String get studioSaveCopy;

  /// No description provided for @studioPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get studioPlay;

  /// No description provided for @studioScene.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get studioScene;

  /// No description provided for @studioTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get studioTarget;

  /// No description provided for @studioPhysics.
  ///
  /// In en, this message translates to:
  /// **'Physics'**
  String get studioPhysics;

  /// No description provided for @challengeShort.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get challengeShort;

  /// No description provided for @designGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Design Gallery'**
  String get designGalleryTitle;

  /// No description provided for @designGalleryHint.
  ///
  /// In en, this message translates to:
  /// **'Debug only'**
  String get designGalleryHint;

  /// No description provided for @labCustomCourseTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab • {label}'**
  String labCustomCourseTitle(String label);

  /// No description provided for @labCustomCourseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Custom course & physics lab'**
  String get labCustomCourseSubtitle;

  /// No description provided for @shopPricesLocalHint.
  ///
  /// In en, this message translates to:
  /// **'Prices in your local currency. Restore anytime.'**
  String get shopPricesLocalHint;

  /// No description provided for @shopOfferTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m left'**
  String shopOfferTimeLeft(int hours, int minutes);

  /// No description provided for @shopStarterPackBody.
  ///
  /// In en, this message translates to:
  /// **'{coins} coins · epic hat · supplies · {price}'**
  String shopStarterPackBody(int coins, String price);

  /// No description provided for @shopBuyStarterPack.
  ///
  /// In en, this message translates to:
  /// **'Buy Starter Pack'**
  String get shopBuyStarterPack;

  /// No description provided for @shopRemoveAdsBody.
  ///
  /// In en, this message translates to:
  /// **'No interstitials or banners. Rewarded ads stay optional. {price}'**
  String shopRemoveAdsBody(String price);

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed: {reason}'**
  String purchaseFailed(String reason);

  /// No description provided for @noChallengesYet.
  ///
  /// In en, this message translates to:
  /// **'No challenges yet — clear a stage and tap Challenge.'**
  String get noChallengesYet;

  /// No description provided for @bestTimeSec.
  ///
  /// In en, this message translates to:
  /// **'Best: {time}s'**
  String bestTimeSec(String time);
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
      <String>['en', 'sw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sw':
      return AppLocalizationsSw();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
