// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accuracy => 'ACCURACY';

  @override
  String get achBilliardDesc => 'Score bullseye via mirror or bumper bank.';

  @override
  String get achBilliardTitle => 'Bank Wizard';

  @override
  String get achBlitzDesc => 'Clear 4+ targets in one 60s Blitz.';

  @override
  String get achBlitzTitle => 'Blitz Sprinter';

  @override
  String get achChampionDesc => 'Earn every campaign star.';

  @override
  String get achChampionTitle => 'Grand Champion';

  @override
  String achievementChipCoins(String title, int coins) {
    return '$title (+$coins)';
  }

  @override
  String get achComboDesc => 'Hold 25x bullseyes in one streak.';

  @override
  String get achComboTitle => 'Melody Streak';

  @override
  String get achDailyDesc => 'Beat any Daily Seed Challenge.';

  @override
  String get achDailyTitle => 'Daily Regular';

  @override
  String get achGentlemanDesc =>
      'Win a closed-lid stage cleanly without hitting the lid.';

  @override
  String get achGentlemanTitle => 'Lid Gentleman';

  @override
  String get achSniperDesc => '100% accuracy & 0 floor spill win.';

  @override
  String get achSniperTitle => 'Sniper Clean';

  @override
  String get achStealthDesc => 'Clear a Stealth round under 40% noise.';

  @override
  String get achStealthTitle => 'Silent Ninja';

  @override
  String get adSpin => 'Ad Spin';

  @override
  String get allowPortrait => 'Allow Portrait Play';

  @override
  String get allowPortraitSubtitle =>
      'Unlock one-handed portrait screen orientation';

  @override
  String get appTheme => 'App Theme';

  @override
  String get appTitle => 'Splash!';

  @override
  String get arcadeModes => 'Arcade Modes';

  @override
  String get blitz60s => '60s Blitz';

  @override
  String blitzBadge(int cleared, int sec) {
    return 'Blitz #$cleared • ${sec}s';
  }

  @override
  String get blitzSubtitle => 'Quick target—fill fast before time runs out!';

  @override
  String blitzTitle(int n, String title) {
    return 'Blitz #$n • $title';
  }

  @override
  String get bonusPrizeWheel => 'Bonus Prize Wheel';

  @override
  String get bossRush => 'Boss Rush';

  @override
  String bossRushTitle(int n, String title) {
    return 'Boss #$n • $title';
  }

  @override
  String get brandSplash => 'SPLASH!';

  @override
  String get bullseye => 'BULLSEYE';

  @override
  String get burst => 'Burst';

  @override
  String get burst1Hint => 'Charge & release into the Blue Portal!';

  @override
  String get burst1Subtitle =>
      'Hold FLOW to charge a concentrated water burst, release to teleport!';

  @override
  String burst1Title(int n) {
    return 'Burst #$n • Portal Shot';
  }

  @override
  String get burst2Hint => 'Charge power & release toward the top mirror!';

  @override
  String get burst2Subtitle =>
      'Charge a tight burst and ricochet cleanly off the top Mirror!';

  @override
  String burst2Title(int n) {
    return 'Burst #$n • Mirror Bank';
  }

  @override
  String get burst3Hint => 'Hold FLOW to charge, release near the vortex rim!';

  @override
  String get burst3Subtitle =>
      'Charge burst through the Zero-G Vortex to curve behind blocks!';

  @override
  String burst3Title(int n) {
    return 'Burst #$n • Vortex Curve';
  }

  @override
  String burstBadge(int n) {
    return 'Burst #$n';
  }

  @override
  String get calloutBankBullseye => 'BANK BULLSEYE!';

  @override
  String get calloutBankShot => 'BANK SHOT!';

  @override
  String calloutBubblePop(int count) {
    return '+$count POP!';
  }

  @override
  String get calloutBullseye => 'BULLSEYE 1.5x';

  @override
  String calloutCoins(int count) {
    return '+$count COINS!';
  }

  @override
  String get calloutExtraTime => '+40% TIME!';

  @override
  String get calloutKnock => '+2 KNOCK!';

  @override
  String get calloutLockOpened => 'LOCK OPENED!';

  @override
  String get calloutMeow => 'MEOW!';

  @override
  String get calloutReserveTank => '+30% TANK!';

  @override
  String get calloutSensorStunned => 'SENSOR STUNNED!';

  @override
  String get calloutShatter => 'SHATTER!';

  @override
  String get calloutSoapDecoy => 'SOAP DECOY!';

  @override
  String get calloutSpongeSaturated => 'SATURATED!';

  @override
  String get calloutSquawk => 'SQUAWK!';

  @override
  String get calloutSteadyAim => 'STEADY AIM!';

  @override
  String get calloutStealthSilent => 'SHH... SILENT!';

  @override
  String get calloutSteamBullseye => 'STEAM OUT 1.5x!';

  @override
  String get calloutWindFlipped => 'WIND FLIPPED!';

  @override
  String get cancel => 'Cancel';

  @override
  String get chapter1 => 'Ch.1 Outdoors';

  @override
  String get chapter2 => 'Ch.2 Coast & Craft';

  @override
  String get chapter3 => 'Ch.3 Wild & Extreme';

  @override
  String get chapter4 => 'Ch.4 Pro Finale';

  @override
  String get chapter5 => 'Ch.5 Trick & Dual';

  @override
  String get chapter6 => 'Ch.6 Gadgets & Bosses';

  @override
  String get chapterAccuracy => 'CHAPTER ACCURACY';

  @override
  String get charge => 'CHARGE';

  @override
  String get charging => 'CHARGING!';

  @override
  String get claimReward => 'Claim Reward';

  @override
  String get close => 'Close';

  @override
  String get coins => 'COINS';

  @override
  String coinsCount(int count) {
    return '$count Coins';
  }

  @override
  String continueExtraLife(int cost) {
    return 'Continue (+1 Life • $cost)';
  }

  @override
  String get controlsThemeSection => 'CONTROLS & THEME';

  @override
  String get customizeDyeColor => 'Customize Dye Color';

  @override
  String get daily => 'Daily';

  @override
  String get dailyHint =>
      'Daily seeded run! Snag the coin ring on your way down.';

  @override
  String dailyStreak(int count) {
    return 'Daily ${count}d';
  }

  @override
  String dailyStageLine(String title) {
    return 'Daily • $title';
  }

  @override
  String get dailySubtitle =>
      'Daily seeded challenge! Clear once today for 2x Coins.';

  @override
  String dailyTitle(String date, String world) {
    return 'Daily $date • $world';
  }

  @override
  String get done => 'Done';

  @override
  String get duel2p => '2P Duel';

  @override
  String duelFillLine(int p1, int p2) {
    return 'P1 $p1% vs P2 $p2%';
  }

  @override
  String get duelHint =>
      'Left vs Right simultaneously—first player to fill 100% wins!';

  @override
  String get duelSubtitle =>
      'Both players race at once from Left & Right to fill the Center Fountain!';

  @override
  String get duelTitle => '2P Fountain Duel';

  @override
  String get endless => 'Endless';

  @override
  String endlessBadge(int n, int score) {
    return '#$n • $score';
  }

  @override
  String endlessTitle(int n, String world) {
    return 'Endless #$n • $world';
  }

  @override
  String failClockExpiredBodyBlitz(int count) {
    return 'You cleared $count Blitz targets before time ran out!';
  }

  @override
  String get failClockExpiredBodyGeneric => '60-second Blitz clock ran out!';

  @override
  String get failClockExpiredTitle => 'Clock Expired!';

  @override
  String get failFocusLostBody =>
      'You waited too long without flowing and lost focus.';

  @override
  String get failFocusLostTitle => 'Focus Lost!';

  @override
  String get failOopsBody => 'Give it another shot.';

  @override
  String get failOopsTitle => 'Oops!';

  @override
  String get failOutOfSteamBody =>
      'Your tank ran dry before the target reached 100%.';

  @override
  String get failOutOfSteamTitle => 'Out of Steam!';

  @override
  String get failTooMuchMessBody =>
      'Too many stray splashes missed the target!';

  @override
  String get failTooMuchMessTitle => 'Too Much Mess!';

  @override
  String get failWokeSleeperBody =>
      'Loud rim hits & spills woke the sleeping buddy!';

  @override
  String get failWokeSleeperTitle => 'Shhh—They Woke Up!';

  @override
  String get floorCleanBonus => 'Floor Squeaky Clean! +5 Coins Bonus!';

  @override
  String get flow => 'FLOW';

  @override
  String get flowing => 'FLOWING!';

  @override
  String get full => 'Full';

  @override
  String get gamePaused => 'Game Paused';

  @override
  String get gaugeBasin => 'BASIN';

  @override
  String get gaugeBath => 'BATH';

  @override
  String get gaugeBoat => 'BOAT';

  @override
  String get gaugeBottle => 'BOTTLE';

  @override
  String get gaugeBowl => 'BOWL';

  @override
  String get gaugeBucket => 'BUCKET';

  @override
  String get gaugeBush => 'BUSH';

  @override
  String get gaugeCrater => 'CRATER';

  @override
  String get gaugeCup => 'CUP';

  @override
  String get gaugeDrain => 'DRAIN';

  @override
  String get gaugeFire => 'FIRE';

  @override
  String get gaugeFloat => 'FLOAT';

  @override
  String get gaugeHatch => 'HATCH';

  @override
  String get gaugeHoop => 'HOOP';

  @override
  String get gaugeOasis => 'OASIS';

  @override
  String get gaugePond => 'POND';

  @override
  String get gaugeSink => 'SINK';

  @override
  String get gaugeSnow => 'SNOW';

  @override
  String get gaugeSpring => 'SPRING';

  @override
  String get gaugeTank => 'TANK';

  @override
  String get gaugeThrone => 'THRONE';

  @override
  String get gaugeTrophy => 'TROPHY';

  @override
  String get gaugeTrough => 'TROUGH';

  @override
  String get gaugeUrinal => 'URINAL';

  @override
  String get gfxAuto => 'Auto';

  @override
  String get gfxHigh => 'High';

  @override
  String get gfxLow => 'Low';

  @override
  String get gfxMedium => 'Medium';

  @override
  String get gotIt => 'Got It';

  @override
  String get graphicsQuality => 'Graphics Quality';

  @override
  String get guide => 'Guide';

  @override
  String get hapticFeedback => 'Haptic Feedback';

  @override
  String get hapticFeedbackSubtitle =>
      'Subtle vibrations on rim hits & lid snaps';

  @override
  String get hatCrownDesc => 'Golden monarch crown anywhere.';

  @override
  String get hatCrownTitle => 'Royal Crown';

  @override
  String get hatDefaultDesc => 'Uses each stage’s native headgear.';

  @override
  String get hatDefaultTitle => 'Stage Outfit';

  @override
  String get hatDiverDesc => 'Retro brass deep-sea porthole helm.';

  @override
  String get hatDiverTitle => 'Brass Diver';

  @override
  String get hatDuckDesc => 'Cheerful sunny yellow bath band.';

  @override
  String get hatDuckTitle => 'Duck Bandana';

  @override
  String get hatPropellerDesc => 'Spinning rainbow beanie blade.';

  @override
  String get hatPropellerTitle => 'Propeller Cap';

  @override
  String get hatWizardDesc => 'Starry sapphire arcana hat.';

  @override
  String get hatWizardTitle => 'Wizard Cone';

  @override
  String get heat => 'Heat';

  @override
  String get heatCardsTitle => 'Heat Challenge Cards (+30% Coins)';

  @override
  String heatCount(int count) {
    return 'Heat ($count)';
  }

  @override
  String get heatFogDesc => 'Target fades behind mist; watch ripples!';

  @override
  String get heatFogTitle => 'Blindfold Fog';

  @override
  String get heatHeavyDesc => 'Stronger gravity pulls arcs down fast.';

  @override
  String get heatHeavyTitle => '2x Heavy Drop';

  @override
  String get heatMicroDesc => 'Shrinks target width by 30%.';

  @override
  String get heatMicroTitle => 'Micro Target';

  @override
  String get heatMonsoonDesc => 'Doubles wind drift and frequent shifts.';

  @override
  String get heatMonsoonTitle => 'Gust Storm';

  @override
  String get hideReplay => 'Hide Replay';

  @override
  String hitBreakdown(int bullseye, int normal, int rim, int mess) {
    return '$bullseye Bullseye • $normal In • $rim Rim • $mess Spill';
  }

  @override
  String get holdToStream => 'Hold to stream';

  @override
  String get howToPlayTitle => 'How to Play Splash!';

  @override
  String get hud2nd => '2ND';

  @override
  String get hudSurge => 'SURGE';

  @override
  String get hudSway => 'SWAY';

  @override
  String get hudWindLeft => '←WIND';

  @override
  String get hudWindRight => 'WIND→';

  @override
  String get hudMess => 'MESS';

  @override
  String get hudNoise => 'NOISE';

  @override
  String get hudTank => 'TANK';

  @override
  String kitLabel(int n) {
    return 'Kit $n';
  }

  @override
  String kitSave(int n) {
    return '+ Save $n';
  }

  @override
  String get lab => 'Lab';

  @override
  String get labImportHint => 'Paste SPLASH1:...';

  @override
  String get labImportTitle => 'Import Lab Code';

  @override
  String labShareText(String code) {
    return 'Try my Splash! custom Physics Lab stage:\n$code';
  }

  @override
  String get labShareTitle => 'Share Lab Course';

  @override
  String get labSubtitle => 'Custom course & physics lab';

  @override
  String labTitle(String world) {
    return 'Lab • $world';
  }

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKiswahili => 'Kiswahili';

  @override
  String get languageSystem => 'System';

  @override
  String get level_10_hint =>
      'Track the gliding marble fountain across the plaza!';

  @override
  String get level_10_subtitle =>
      'Tiptoe high and lead a moving marble fountain basin!';

  @override
  String get level_10_title => 'Plaza Fountain';

  @override
  String get level_11_hint =>
      'You are shivering! Counter the icy headwind & wobble.';

  @override
  String get level_11_subtitle =>
      'Shivering in alpine snow! Hit the snow target in icy gusts.';

  @override
  String get level_11_title => 'Blizzard Meltdown';

  @override
  String get level_12_hint =>
      'Bounce off the kitchen Mirror or clear the counter!';

  @override
  String get level_12_subtitle =>
      'Bank past hanging pans into the stainless kitchen sink!';

  @override
  String get level_12_title => 'Kitchen Sink Trick';

  @override
  String get level_13_hint =>
      'Wide trough, but both you and the cart are moving!';

  @override
  String get level_13_subtitle =>
      'Dizzy crowd energy + rolling trough cart—stay on target!';

  @override
  String get level_13_title => 'Festival Trough';

  @override
  String get level_14_hint =>
      'Low Moon gravity & floating suit! Use gentle force.';

  @override
  String get level_14_subtitle =>
      'Floating in lunar gravity! Ultra-floaty stream arcs far.';

  @override
  String get level_14_title => 'Moon Crater Zero-G';

  @override
  String get level_15_hint =>
      'Watch the Conditions pill when storm gusts shift!';

  @override
  String get level_15_subtitle =>
      'Shifting alley squalls change wind & pressure every 3.5s!';

  @override
  String get level_15_title => 'Stormy Alley Drain';

  @override
  String get level_16_hint => 'Lift the golden lid, clear the velvet curtain!';

  @override
  String get level_16_subtitle =>
      'Closed golden lid, royal curtains, moving dais & surges!';

  @override
  String get level_16_title => 'Royal Throne Hall';

  @override
  String get level_17_hint =>
      'Thermal tailwind & steam updrafts carry far—keep a low angle!';

  @override
  String get level_17_subtitle =>
      'Geothermal updrafts make your stream float across basalt rocks!';

  @override
  String get level_17_title => 'Volcano Hot Spring';

  @override
  String get level_18_hint =>
      'Small golf cup on the green—watch the gentle headwind!';

  @override
  String get level_18_subtitle =>
      'Crouch on the golf green and sink a tight sniper shot in the cup!';

  @override
  String get level_18_title => 'Fairway Birdie Cup';

  @override
  String get level_19_hint => 'Track the pink floatie gliding across the pool!';

  @override
  String get level_19_subtitle =>
      'Aim into a drifting inflatable ring across the turquoise pool!';

  @override
  String get level_19_title => 'Flamingo Pool Float';

  @override
  String get level_1_hint => 'Drag to aim, hold FLOW, hit the gold center!';

  @override
  String get level_1_subtitle =>
      'Bright loft, calm air. Hit the gold bullseye for 1.5x fill!';

  @override
  String get level_1_title => 'Morning Bathroom';

  @override
  String get level_20_hint =>
      'Swish directly from above OR bank off the backboard!';

  @override
  String get level_20_subtitle =>
      'Bank cleanly off the elevated glass backboard into the net!';

  @override
  String get level_20_title => 'Streetball Hoop Bank';

  @override
  String get level_21_hint =>
      'Time the gallery curtain to top up the fishbowl!';

  @override
  String get level_21_subtitle =>
      'Elevated glass fishbowl behind a swaying gallery curtain!';

  @override
  String get level_21_title => 'Aquarium Fishbowl';

  @override
  String get level_22_hint =>
      'Rocking deck + gale-force squalls—watch the wind arrows!';

  @override
  String get level_22_subtitle =>
      'Rocking steel sub deck in fierce sea squalls and surging wind!';

  @override
  String get level_22_title => 'Submarine Hatch';

  @override
  String get level_23_hint =>
      'Swaying branch shifts your launch height—stay steady!';

  @override
  String get level_23_subtitle =>
      'Aim high from a swaying tree branch into a distant birdbath!';

  @override
  String get level_23_title => 'Canopy Treehouse';

  @override
  String get level_24_hint =>
      'The Grand Championship—sink it cleanly to claim the trophy!';

  @override
  String get level_24_subtitle =>
      'Championship trophy cup, moving dais, banners, wind & surges!';

  @override
  String get level_24_title => 'Grand Stadium Finale';

  @override
  String get level_25_hint =>
      'Bounce off bumpers for combo points—or lob high through the coin ring!';

  @override
  String get level_25_subtitle =>
      'Ricochet off bouncy brass bumpers & thread the gold coin ring!';

  @override
  String get level_25_title => 'Pinball Courtyard';

  @override
  String get level_26_hint =>
      'Pour onto the spinning brass wheel first—or tap the lid directly!';

  @override
  String get level_26_subtitle =>
      'Spin the overhead brass waterwheel to pop the royal latch open!';

  @override
  String get level_26_title => 'Waterwheel Lock';

  @override
  String get level_27_hint =>
      'Dual targets! Split your stream smoothly between the birdbath and bush.';

  @override
  String get level_27_subtitle =>
      'Dual-target lawn! Fill both the leafy bush and birdbath 50/50.';

  @override
  String get level_27_title => 'Twin Flower Basins';

  @override
  String get level_28_hint =>
      'Arc high above the strutting cat into the storm drain!';

  @override
  String get level_28_subtitle =>
      'A sassy cat patrols the alley—time your arc cleanly overhead!';

  @override
  String get level_28_title => 'Alley Cat Patrol';

  @override
  String get level_29_hint =>
      'Aim high into the overhead mirror to bank a clean swish!';

  @override
  String get level_29_subtitle =>
      'Low blocker seals the lane—bank off the high mirror into the hoop!';

  @override
  String get level_29_title => 'Mirror Swish Studio';

  @override
  String get level_2_hint =>
      'Low crouch stance! Lob right into the leafy green bush.';

  @override
  String get level_2_subtitle =>
      'Crouch behind the park bench and aim cleanly into the bush!';

  @override
  String get level_2_title => 'Park Hedge Bush';

  @override
  String get level_30_hint =>
      'Dodge the seagull, ride the buoy bounce, and splash the boat!';

  @override
  String get level_30_subtitle =>
      'Swooping seagull, pinball buoy & twin coin rings over rough waves!';

  @override
  String get level_30_title => 'Pier Seagull Finale';

  @override
  String get level_31_hint =>
      'Shoot into the Blue Portal to warp directly behind the wall!';

  @override
  String get level_31_subtitle =>
      'Shoot forward through the Blue Portal to rain from the Orange Portal behind the vault wall!';

  @override
  String get level_31_title => 'Portal Vault';

  @override
  String get level_32_hint =>
      'Aim through the floor fan plume to lift cleanly into the urinal!';

  @override
  String get level_32_subtitle =>
      'Ride the upward floor turbine fan & pop drifting soap bubbles for bonus coins!';

  @override
  String get level_32_title => 'Turbine & Soap Bubbles';

  @override
  String get level_33_hint =>
      'Orbit above the Vortex OR melt through the Ice Cube barrier!';

  @override
  String get level_33_subtitle =>
      'Use the Zero-G Purple Vortex to curve around & melt the Ice Barrier!';

  @override
  String get level_33_title => 'Cryo Gravity Vortex';

  @override
  String get level_34_hint =>
      'Hit the Weathervane first to reverse wind—avoid soaking the sponge!';

  @override
  String get level_34_subtitle =>
      'Splash the brass weathervane to flip fierce headwinds into tailwinds!';

  @override
  String get level_34_title => 'Weathervane & Sponge';

  @override
  String get level_35_hint =>
      'BOSS: Splash the red Sensor Eye above the toilet to lock the lid open!';

  @override
  String get level_35_subtitle =>
      'Auto-sensor slams the lid every 3.5s! Splash its glowing red eye to stun it!';

  @override
  String get level_35_title => 'BOSS: Sensor-Lid Bot';

  @override
  String get level_36_hint =>
      'BOSS: Watch which bowl glows Gold and dodge the foamy decoys!';

  @override
  String get level_36_subtitle =>
      'Three rotating bowls! Pour into the shimmering Gold Dish—avoid foaming Soap Bowls!';

  @override
  String get level_36_title => 'BOSS: Dish Carousel';

  @override
  String get level_3_hint =>
      'High pressure! Ease back on power to splash the pond.';

  @override
  String get level_3_subtitle =>
      'Land your arc on the lilypad pond across the meadow.';

  @override
  String get level_3_title => 'Forest Duck Pond';

  @override
  String get level_4_hint =>
      'Heavy gravity & rising steam drafts—douse the logs!';

  @override
  String get level_4_subtitle =>
      'Extinguish the crackling embers under the starry pines!';

  @override
  String get level_4_title => 'Douse the Campfire';

  @override
  String get level_5_hint =>
      'Narrow mouth! Feather pressure smoothly on FLOW for less splash-back.';

  @override
  String get level_5_subtitle =>
      'Tight highway rest stop! Feather gentle pressure into the bottle.';

  @override
  String get level_5_title => 'Road-Trip Bottle';

  @override
  String get level_6_hint =>
      'Sea headwind + rocking boat! Aim slightly farther forward.';

  @override
  String get level_6_subtitle =>
      'Balance on the dock, grab the coin ring & fill the drifting boat!';

  @override
  String get level_6_title => 'Bobbing Rowboat';

  @override
  String get level_7_hint =>
      'Elevated on a crate—lob cleanly over the steel beam!';

  @override
  String get level_7_subtitle =>
      'Stand tall on a crate and lob over a girder into the bucket!';

  @override
  String get level_7_title => 'Job-Site Bucket';

  @override
  String get level_8_hint =>
      'Elevated wall target! Time the gap past the stall door.';

  @override
  String get level_8_subtitle =>
      'High wall-mounted urinal behind a moving stall panel!';

  @override
  String get level_8_title => 'Wall Urinal Dash';

  @override
  String get level_9_hint =>
      'Lob over the boulder OR bank off the sunlit Mirror!';

  @override
  String get level_9_subtitle =>
      'Bank off a canyon sandstone mirror into the desert spring!';

  @override
  String get level_9_title => 'Desert Cactus Oasis';

  @override
  String get lid => 'LID';

  @override
  String get life => 'life';

  @override
  String get liftLid => 'LIFT LID';

  @override
  String get liveTour => 'Live Tour';

  @override
  String get lives => 'lives';

  @override
  String livesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lives left',
      one: '$count life left',
    );
    return '$_temp0';
  }

  @override
  String get load => 'Load';

  @override
  String get luckySpin => 'Lucky Spin';

  @override
  String get mainMenu => 'Main Menu';

  @override
  String get masteryBronze => 'Bronze';

  @override
  String get masteryGold => 'Gold';

  @override
  String get masteryRookie => 'Rookie';

  @override
  String get masterySilver => 'Silver';

  @override
  String get menu => 'Menu';

  @override
  String get modes => 'Modes';

  @override
  String mopHint(int pct) {
    return 'Swipe to mop spills ($pct%)  +5';
  }

  @override
  String get newRun => 'New Run';

  @override
  String get nextLevel => 'Next Level';

  @override
  String get oneThumbAutoFlow => 'One-Thumb Auto-Flow';

  @override
  String get oneThumbAutoFlowSubtitle =>
      'Stream automatically while dragging to aim';

  @override
  String get p1Flow => 'P1 FLOW';

  @override
  String get p2Flow => 'P2 FLOW';

  @override
  String get painterBankMirror => 'BANK MIRROR';

  @override
  String get painterSleepAlert => '!?';

  @override
  String get painterSleepHey => 'HEY!';

  @override
  String get painterSleepZzz => 'Zzz';

  @override
  String get painterTapToLift => 'TAP TO LIFT!';

  @override
  String get party2p => '2P Party';

  @override
  String get partyP1Short =>
      'Player 1 fell short! Player 2, finish cleanly to win!';

  @override
  String partyStageLine(String turn, String title) {
    return '$turn • $title';
  }

  @override
  String partyP1Wins(String p1, String p2) {
    return 'Player 1 Wins! ($p1% vs $p2%)';
  }

  @override
  String partyP2Wins(String p2, String p1) {
    return 'Player 2 Wins! ($p2% vs $p1%)';
  }

  @override
  String get passPhoneP2 => 'Pass Phone to Player 2!';

  @override
  String get pause => 'Pause';

  @override
  String get pauseBody => 'Take a breather—the target is waiting.';

  @override
  String get perfOverlayLocked => 'Perf overlay locked';

  @override
  String get perfOverlayUnlocked => 'Perf overlay unlocked';

  @override
  String get petCatDesc => 'Covers eyes on floor spills!';

  @override
  String get petCatTitle => 'Dorm Cat';

  @override
  String get petCrabDesc => 'Snappy beach crab waving claws.';

  @override
  String get petCrabTitle => 'Pier Crab';

  @override
  String get petDuckDesc => 'Bouncy rubber duck cheering combos.';

  @override
  String get petDuckTitle => 'Quack Buddy';

  @override
  String get petFrogDesc => 'Green frog that hops on bullseyes.';

  @override
  String get petFrogTitle => 'Pond Frog';

  @override
  String get petNoneDesc => 'Clean stage without a sidekick.';

  @override
  String get petNoneTitle => 'Solo Mode';

  @override
  String get pickCustomStreamColor => 'Pick Custom Stream Color';

  @override
  String get play => 'PLAY';

  @override
  String get procClosedLid => 'Closed Lid';

  @override
  String get procHeadwind => 'Headwind';

  @override
  String get procHeavyDrop => 'Heavy Drop';

  @override
  String get procHighPressure => 'High Pressure';

  @override
  String get procLowGravity => 'Low Gravity';

  @override
  String get procMovingTarget => 'Moving Target';

  @override
  String get procTailwind => 'Tailwind';

  @override
  String get procWideScatter => 'Wide Scatter';

  @override
  String get procWildcard => 'Wildcard round!';

  @override
  String get quickRetry => 'Quick Retry';

  @override
  String get realClockSky => 'Real-Clock Sky Sync';

  @override
  String get realClockSkySubtitle =>
      'Match window sky lighting to morning/sunset/night hours';

  @override
  String get reducedMotion => 'Reduced Motion';

  @override
  String get reducedMotionSubtitle =>
      'Minimize ambient clouds, fan spin & pulses';

  @override
  String get rememberLastAim => 'Remember Last Aim';

  @override
  String get rememberLastAimSubtitle =>
      'Keep previous angle & force on quick retries';

  @override
  String get replay => 'Replay';

  @override
  String get reset => 'Reset';

  @override
  String get resetCampaignBody =>
      'This clears your unlocked levels, stars, and Endless high scores while keeping your settings.';

  @override
  String get resetCampaignTitle => 'Reset Campaign & Scores?';

  @override
  String get resetStats => 'Reset Stats';

  @override
  String get restart => 'Restart';

  @override
  String get restartFromLevel1 => 'Restart From Level 1';

  @override
  String get resume => 'Resume';

  @override
  String get rewardCoins25Body => 'Reward added to your supply bag.';

  @override
  String get rewardCoins25Title => '+25 Coins';

  @override
  String get roomThemeAutoDesc => 'Follows each chapter palette.';

  @override
  String get roomThemeAutoTitle => 'Auto Chapter';

  @override
  String get roomThemeBlueprintDesc => 'Technical blueprint paper.';

  @override
  String get roomThemeBlueprintTitle => 'Blueprint';

  @override
  String get roomThemeCitrusDesc => 'Zesty citrus sorbet pop.';

  @override
  String get roomThemeCitrusTitle => 'Citrus Sorbet';

  @override
  String get roomThemeMatchaDesc => 'Garden green court.';

  @override
  String get roomThemeMatchaTitle => 'Matcha Court';

  @override
  String get roomThemeMoonDesc => 'Deep midnight glow.';

  @override
  String get roomThemeMoonTitle => 'Moonlight';

  @override
  String get roomThemeNordicDesc => 'Scandi wood & soft whites.';

  @override
  String get roomThemeNordicTitle => 'Nordic Wood';

  @override
  String get roomThemePastelDesc => 'Retro pastel diner vibe.';

  @override
  String get roomThemePastelTitle => 'Pastel Arcade';

  @override
  String get roomThemeSunnyDesc => 'Warm bright loft tiles.';

  @override
  String get roomThemeSunnyTitle => 'Sunny Loft';

  @override
  String get roomThemeZenDesc => 'Cool calm spa blues.';

  @override
  String get roomThemeZenTitle => 'Zen Spa';

  @override
  String get runOver => 'Run Over!';

  @override
  String get scratchBonusReady => 'BONUS SCRATCH TICKET READY';

  @override
  String get scratchComeBack => 'Unlock another ticket or check back tomorrow.';

  @override
  String get scratchDailyClaimed => 'DAILY TICKET CLAIMED';

  @override
  String get scratchFreeDaily => 'FREE DAILY BONUS TICKET';

  @override
  String get scratchNewTicket => 'New Ticket';

  @override
  String get scratchNextTicket => 'Next ticket awaits!';

  @override
  String get scratchPrizeCoins20 => '+20 Coins';

  @override
  String get scratchPrizeCoins35 => '+35 Coins';

  @override
  String get scratchPrizeExtraTime => '+1 Extra Time & +10 Coins';

  @override
  String get scratchPrizeJackpot50 => '+50 Coins Jackpot!';

  @override
  String get scratchPrizeReserveTank => '+1 Reserve Tank & +10 Coins';

  @override
  String get scratchPrizeSteadyHand => '+1 Steady Hand & +10 Coins';

  @override
  String get scratchQuickScratch => 'Quick Scratch';

  @override
  String get scratchRubFoil => 'Rub the metallic foil to reveal your reward.';

  @override
  String get scratchTicketScratched => 'Ticket Scratched!';

  @override
  String get settings => 'Settings';

  @override
  String get share => 'Share';

  @override
  String shareClearedLevel(int level, int pct) {
    return 'Cleared Lv.$level on Splash! with $pct% accuracy!';
  }

  @override
  String shareClearedLevelFallback(int level, int pct) {
    return 'I cleared Level $level in Splash! with $pct% accuracy!';
  }

  @override
  String get sharePostcard => 'Share Postcard';

  @override
  String get skip => 'Skip';

  @override
  String get slideFlowPressure => 'Slide FLOW for Pressure';

  @override
  String get slideFlowPressureSubtitle =>
      'Drag up/down on FLOW pill to adjust water pressure';

  @override
  String get soundEffects => 'Sound Effects';

  @override
  String get soundEffectsSubtitle =>
      'Splashes, porcelain clinks & flush chimes';

  @override
  String get spin => 'Spin!';

  @override
  String get spinning => 'Spinning...';

  @override
  String stageLine(int n, String title) {
    return 'Stage $n • $title';
  }

  @override
  String get stages => 'Stages';

  @override
  String get startP2Turn => 'Start Player 2 Turn';

  @override
  String get startStream => 'Start stream';

  @override
  String get statBlitzBest => '60s Blitz Best';

  @override
  String statBlitzBestValue(int n) {
    return '$n Targets';
  }

  @override
  String get statBossRush => 'Boss Rush Best';

  @override
  String statBossRushValue(int n) {
    return '$n Cleared';
  }

  @override
  String get statCoins => 'Coins';

  @override
  String get statDailyStreak => 'Daily Streak';

  @override
  String statDailyStreakValue(int n) {
    return '$n Days';
  }

  @override
  String get statEndlessScore => 'Endless Best Score';

  @override
  String get statEndlessStreak => 'Endless Best Streak';

  @override
  String statEndlessStreakValue(int n) {
    return '$n Rounds';
  }

  @override
  String get statFlushes => 'Total Clean Flushes';

  @override
  String get statHighestLevel => 'Highest Level Unlocked';

  @override
  String statHighestLevelValue(int n) {
    return 'Level $n';
  }

  @override
  String get statStars => 'Stars Earned';

  @override
  String get statStickers => 'Stickers Earned';

  @override
  String statStickersValue(int earned, int total) {
    return '$earned/$total';
  }

  @override
  String get statsSection => 'STATS';

  @override
  String get statsSettingsTitle => 'PROFILE & SETTINGS';

  @override
  String get stealth => 'Stealth';

  @override
  String get stealthHint =>
      'Stealth mode! Center bullseyes stay silent; misses make noise.';

  @override
  String get stealthSubtitle =>
      'Shhh! Aim dead-center water. Floor spills & rim hits wake the sleeper!';

  @override
  String stealthTitle(int n, String title) {
    return 'Stealth #$n • $title';
  }

  @override
  String get stickerEarned => 'Earned';

  @override
  String stockCount(int current, int max) {
    return 'Stock: $current/$max';
  }

  @override
  String get stopStream => 'Stop stream';

  @override
  String get streamChampagneDesc => 'Rich warm fizz with sparkle rings.';

  @override
  String get streamChampagneTitle => 'Champagne';

  @override
  String get streamClassicDesc => 'Crisp signature golden arc.';

  @override
  String get streamClassicTitle => 'Golden Classic';

  @override
  String get streamCustomDesc => 'Pick any custom liquid color.';

  @override
  String get streamCustomTitle => 'Custom Dye';

  @override
  String get streamFrostDesc => 'Chilled ice-blue shimmer.';

  @override
  String get streamFrostTitle => 'Frost Slush';

  @override
  String get streamRainbowDesc => 'Clean cycling pastel rainbow drops.';

  @override
  String get streamRainbowTitle => 'Pastel Prism';

  @override
  String get streamSodaDesc => 'Clear bubbly fizz droplets.';

  @override
  String get streamSodaTitle => 'Sparkling Soda';

  @override
  String get streamStardustDesc => 'Cobalt & gold comet sparkles.';

  @override
  String get streamStardustTitle => 'Azure Stardust';

  @override
  String get supplyBag => 'Supply Bag';

  @override
  String get supplyExtraChanceDesc =>
      'Grants +1 Heart or continues a failed run.';

  @override
  String get supplyExtraChanceShort => '+1 Life';

  @override
  String get supplyExtraChanceTitle => 'Extra Chance';

  @override
  String get supplyExtraTimeDesc => 'Adds +40% Focus immediately mid-round.';

  @override
  String get supplyExtraTimeShort => '+Time';

  @override
  String get supplyExtraTimeTitle => 'Extra Time';

  @override
  String get supplyReserveTankDesc =>
      'Refills +30% tank capacity mid-round for calibration.';

  @override
  String get supplyReserveTankShort => '+Tank';

  @override
  String get supplyReserveTankTitle => 'Reserve Tank';

  @override
  String get supplySteadyAimDesc =>
      'Cuts aim wobble & stream spray by 50% for the round.';

  @override
  String get supplySteadyAimShort => 'Steady';

  @override
  String get supplySteadyAimTitle => 'Steady Aim';

  @override
  String get survival => 'Survival';

  @override
  String get tabScratch => 'Scratch';

  @override
  String get tabStickers => 'Stickers';

  @override
  String get tabSupplies => 'Supplies';

  @override
  String get tabThemes => 'Themes';

  @override
  String get tabWardrobe => 'Wardrobe';

  @override
  String get tapFieldAutoAim => 'Tap Field Auto-Aim';

  @override
  String get tapFieldAutoAimSubtitle =>
      'Tap playfield to solve arc directly toward finger';

  @override
  String get tapToToggleFlow => 'Tap-to-Toggle Flow';

  @override
  String get tapToToggleFlowSubtitle =>
      'Tap FLOW once to start/stop instead of holding';

  @override
  String get targetMastery => 'TARGET MASTERY';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get tiltPhoneToAim => 'Tilt Phone to Aim';

  @override
  String get tiltPhoneToAimSubtitle =>
      'Use device tilt sensor to steer stream angle';

  @override
  String get timesUp => 'Time’s Up!';

  @override
  String get tipAimBody =>
      'Drag the glowing arrow tip (or drag anywhere on screen) to set angle and stream power. Turn on One-Thumb Auto-Flow in Settings to stream automatically while dragging!';

  @override
  String get tipAimTitle => 'Aim & Adjust Force';

  @override
  String get tipBullseyeBody =>
      'Landing dead-center inside the gold target ring fills the bowl 1.5x faster and builds Streak Combos.';

  @override
  String get tipBullseyeTitle => 'Hit the Gold Bullseye (1.5x Fill!)';

  @override
  String get tipLidsBody =>
      'Tap a closed toilet lid to flip it up first. On trick levels, bounce off angled Bank Mirrors for bonus points!';

  @override
  String get tipLidsTitle => 'Tap Closed Lids & Bank Mirrors';

  @override
  String get tipPhysicsBody =>
      'Watch for Gravity, Pressure, Spray, Air Drafts, Portals, and Physics Props.';

  @override
  String get tipPhysicsTitle => 'Stage Physics';

  @override
  String get tourBadgeBody =>
      'Track lives, score, and active bullseye streaks.';

  @override
  String get tourBadgeTitle => 'Stage & Combos';

  @override
  String get tourFlowBody =>
      'Hold to pour (or drag vertically to adjust pressure!).';

  @override
  String get tourFlowTitle => 'FLOW Valve';

  @override
  String get tourMetersBody =>
      'Monitor fill meter, tank pressure & open quick boosts here.';

  @override
  String get tourMetersTitle => 'Bowl & Supply Pouch';

  @override
  String get tourPhysicsBody =>
      'Watch Gravity (G), Pressure (P), Spread (S) & wind gusts here.';

  @override
  String get tourPhysicsTitle => 'Physics Readout';

  @override
  String get trainingSightDots => 'Training Sight Dots';

  @override
  String get trainingSightDotsSubtitle =>
      'Show initial 0.22s arc dots from nozzle';

  @override
  String get tryAgain => 'Try Again';

  @override
  String useExtraChanceBag(int count) {
    return 'Use Extra Chance ($count in bag)';
  }

  @override
  String versionLabel(String version) {
    return 'Splash! $version';
  }

  @override
  String get virtualThumbstick => 'Virtual Thumbstick';

  @override
  String get virtualThumbstickSubtitle =>
      'Show on-screen analog stick for fine aim & force';

  @override
  String get wardrobeHats => 'HATS';

  @override
  String get wardrobeLoadoutTitle => 'QUICK LOADOUT KITS (SAVE & SWAP)';

  @override
  String get wardrobePets => 'SIDEKICK PETS';

  @override
  String get wardrobeStreams => 'STREAM STYLES';

  @override
  String get watchAdLife => 'Watch Short Ad -> Free +1 Life';

  @override
  String get wheelBonusTitle => 'Wheel Bonus!';

  @override
  String get wheelPrizeCoins15 => '+15 Coins';

  @override
  String get wheelPrizeCoins30 => '+30 Coins';

  @override
  String get wheelPrizeCoins50Jackpot => '+50 Jackpot';

  @override
  String get wheelPrizeExtraTime => '+1 Extra Time';

  @override
  String get wheelPrizeReserveTank => '+1 Reserve Tank';

  @override
  String get wheelPrizeSteadyHand => '+1 Steady Hand';

  @override
  String get win2pMatchComplete => '2P Match Complete';

  @override
  String get winAllStagesMastered => 'All Stages Mastered';

  @override
  String winBlitzComplete(int n) {
    return 'Blitz Complete ($n)';
  }

  @override
  String get winBossDefeated => 'Boss Defeated';

  @override
  String get winBurstComplete => 'Burst Complete';

  @override
  String get winCleanSplash => 'Clean Splash';

  @override
  String get winDailyCleared => 'Daily Cleared';

  @override
  String winStageClear(int n) {
    return 'Stage $n Clear';
  }

  @override
  String get winStealthClear => 'Stealth Clear';

  @override
  String wonPrize(String prize) {
    return 'Won $prize!';
  }

  @override
  String get world01 => 'Sunny Bathroom';

  @override
  String get world02 => 'City Park';

  @override
  String get world03 => 'Forest Lake';

  @override
  String get world04 => 'Pine Camp';

  @override
  String get world05 => 'Highway Stop';

  @override
  String get world06 => 'Ocean Pier';

  @override
  String get world07 => 'Job Site';

  @override
  String get world08 => 'Subway Tile';

  @override
  String get world09 => 'Red Desert';

  @override
  String get world10 => 'Marble Plaza';

  @override
  String get world11 => 'Snowy Peak';

  @override
  String get world12 => 'Home Kitchen';

  @override
  String get world13 => 'Music Fest';

  @override
  String get world14 => 'Lunar Surface';

  @override
  String get world15 => 'Rainy Alley';

  @override
  String get world16 => 'Royal Hall';

  @override
  String get world17 => 'Volcano Rim';

  @override
  String get world18 => 'Golf Fairway';

  @override
  String get world19 => 'Pool Party';

  @override
  String get world20 => 'Street Court';

  @override
  String get world21 => 'Sunlit Gallery';

  @override
  String get world22 => 'Submarine Deck';

  @override
  String get world23 => 'Canopy Branch';

  @override
  String get world24 => 'Grand Stadium';

  @override
  String get world25 => 'Pinball Patio';

  @override
  String get world26 => 'Millstream Lock';

  @override
  String get world27 => 'Twin Meadow';

  @override
  String get world28 => 'Backstreet Cat';

  @override
  String get world29 => 'Bank Shot Gym';

  @override
  String get world30 => 'Seagull Pier';

  @override
  String get world31 => 'Portal Vault';

  @override
  String get world32 => 'Turbine Wash';

  @override
  String get world33 => 'Cryo Crater';

  @override
  String get world34 => 'Gale Sponge';

  @override
  String get world35 => 'Sensor Bot';

  @override
  String get world36 => 'Carousel Boss';

  @override
  String worldFallback(int index) {
    return 'World #$index';
  }

  @override
  String get bounceBankMirror => 'Bank Mirror';

  @override
  String bossRushHudBadge(int n) {
    return 'Boss Rush #$n';
  }

  @override
  String burstHudBadge(int n) {
    return 'Burst #$n';
  }

  @override
  String campaignStageBadge(int n, String title) {
    return '$n. $title';
  }

  @override
  String dailyHudPrefix(String title) {
    return 'Daily • $title';
  }

  @override
  String get labAddBumper => '+Bumper';

  @override
  String get labAddCups => '+Cups';

  @override
  String get labAddDuck => '+Duck';

  @override
  String get labAddMirror => '+Mirror';

  @override
  String get labClearProps => 'Clear props';

  @override
  String get labCopyCode => 'Copy Code';

  @override
  String get labDraft => 'Draft';

  @override
  String get labExitLab => 'Exit Lab';

  @override
  String get labGravity => 'Gravity';

  @override
  String get labLoadCode => 'Load Code';

  @override
  String get labPanelChip => 'LAB';

  @override
  String get labPressure => 'Pressure';

  @override
  String get labResetTarget => 'Reset Target';

  @override
  String get labSightChip => 'SIGHT';

  @override
  String get labSpray => 'Spray';

  @override
  String get labStreamDye => 'Stream Color Dye';

  @override
  String get labStreamDyeTitle => 'Lab Stream Dye';

  @override
  String get labWorldChip => 'WORLD';

  @override
  String partyP1Scored(int pct, String sec) {
    return 'Player 1 scored $pct% in ${sec}s. Beat it!';
  }

  @override
  String partyTurnPlayer(int n) {
    return 'P$n';
  }

  @override
  String stealthHudBadge(int n) {
    return 'Stealth #$n';
  }

  @override
  String stickerUnlockedNamed(String name) {
    return 'Sticker Unlocked: $name';
  }

  @override
  String stickersUnlockedCount(int count) {
    return '$count Stickers Unlocked';
  }

  @override
  String get wheelPrizeCoins50 => '+50 Jackpot';

  @override
  String get arcade => 'Arcade';

  @override
  String get arcadeBlitzRules =>
      'Fill as many targets as you can in 60 seconds';

  @override
  String get arcadeBossRushRules => 'Chain boss stages back-to-back';

  @override
  String get arcadeBurstRules => 'One charged shot — make it count';

  @override
  String get arcadeHowBlitz =>
      'A 60-second clock. Each fill advances to a new target. Chase your clear count.';

  @override
  String get arcadeHowBossRush =>
      'Fight gadget bosses in sequence. Survive as far as you can.';

  @override
  String get arcadeHowBurst =>
      'Charge one powerful stream. Puzzle gadgets decide the shot.';

  @override
  String get arcadeHowParty =>
      'Player 1 runs first. Pass the phone. Player 2 must beat that score.';

  @override
  String get arcadeHowStealth =>
      'Bullseyes stay silent. Misses raise noise. Fill the target before noise maxes out.';

  @override
  String get arcadeHowSurvival =>
      'You get a small pool of lives. Fail a stage and lose one. Clear stages to climb.';

  @override
  String get arcadePartyRules => 'Pass the phone — Player 2 must beat Player 1';

  @override
  String get arcadeStealthRules => 'Stay quiet or the sleeper wakes';

  @override
  String get arcadeSurvivalRules =>
      'Limited lives — clear stages without running dry';

  @override
  String get dailyChest => 'Daily reward';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyParty => 'Party';

  @override
  String get eventBannerPlaceholder => 'Events coming soon';

  @override
  String get homeQuip1 => 'Aim true. Flush clean.';

  @override
  String get homeQuip2 => 'One more bullseye?';

  @override
  String get homeQuip3 => 'Keep the floor dry!';

  @override
  String get homeQuip4 => 'Gold ring = glory.';

  @override
  String get homeQuip5 => 'Bank it or sink it.';

  @override
  String get howItWorks => 'How it works';

  @override
  String get howToPlay => 'How to Play';

  @override
  String get modeArcadeDesc => 'Survival, Stealth, Blitz & more';

  @override
  String modeBestRecord(String value) {
    return 'Best $value';
  }

  @override
  String modeDailyCountdown(int hours) {
    return 'Resets in ${hours}h';
  }

  @override
  String get modeDailyDesc => 'One seeded run each day';

  @override
  String get modeDailyReady => 'Ready now';

  @override
  String modeDailyStreakChip(int count) {
    return '$count day streak';
  }

  @override
  String get modeDuelDesc => 'Race a friend on one device';

  @override
  String get modeEndlessDesc => 'How far can you go?';

  @override
  String get modeLabDesc => 'Sandbox physics playground';

  @override
  String get modeStagesDesc => 'Campaign chapters & stars';

  @override
  String get modeStagesTitle => 'Stages';

  @override
  String get physicsLab => 'Physics Lab';

  @override
  String playStageSubtitle(int n, String title) {
    return 'Stage $n · $title';
  }

  @override
  String playerStars(int earned, int total) {
    return '$earned/$total';
  }

  @override
  String get shop => 'Shop';

  @override
  String get splitDuel => 'Split Duel';

  @override
  String get badgeNew => 'NEW';

  @override
  String get badgeLocked => 'LOCKED';

  @override
  String starProgress(int earned, int total) {
    return '$earned/$total';
  }

  @override
  String chapterStarsProgress(int earned, int total) {
    return '$earned/$total stars';
  }

  @override
  String clearStageToUnlock(int n) {
    return 'Clear stage $n to unlock';
  }

  @override
  String get stageCardHintLabel => 'Hint';

  @override
  String targetMasteryLabel(String target, String rank) {
    return '$target · $rank';
  }

  @override
  String get starReq1 => 'Clear the stage';

  @override
  String get starReq2 => 'Accuracy ≥ 68% and mess ≤ 45%';

  @override
  String get starReq3 => 'Accuracy ≥ 82%, mess ≤ 24%, time ≤ 18s';

  @override
  String bestAccuracyLabel(int pct) {
    return 'Best accuracy $pct%';
  }

  @override
  String bestScoreLabel(int stars) {
    return 'Best $stars★ clear';
  }

  @override
  String get ghostArcAvailable => 'Ghost arc available';

  @override
  String heatBonusTotal(int percent) {
    return '+$percent% coins';
  }

  @override
  String get heatCardsTray => 'Heat Cards';

  @override
  String get claimChest => 'Claim';

  @override
  String get chestClaimed => 'Claimed';

  @override
  String chestRewardCoins(int coins) {
    return '+$coins coins';
  }

  @override
  String chestRewardCoinsSupply(int coins, String supply) {
    return '+$coins coins + $supply';
  }

  @override
  String chapterChestMid(int n) {
    return '$n★ chest';
  }

  @override
  String chapterChestFull(int n) {
    return '$n★ chest';
  }

  @override
  String get previousChapter => 'Previous chapter';

  @override
  String get nextChapter => 'Next chapter';

  @override
  String get playStage => 'PLAY';

  @override
  String get lockedStage => 'Locked';

  @override
  String get currentStage => 'Current stage';

  @override
  String get completedStage => 'Completed';

  @override
  String get heatFlipOn => 'On';

  @override
  String get heatFlipOff => 'Off';

  @override
  String get supplyPouch => 'Supply pouch';

  @override
  String get quickToggles => 'Quick toggles';

  @override
  String get quitToMenu => 'Quit to menu';

  @override
  String get leftHandedHud => 'Left-handed HUD';

  @override
  String get leftHandedHudSubtitle =>
      'Mirror meters and FLOW for left-hand play';

  @override
  String get hudScale => 'HUD size';

  @override
  String get hudScaleSubtitle => 'Scale in-game HUD from 80% to 130%';

  @override
  String pauseBestStars(int stars) {
    return 'Best: $stars★';
  }

  @override
  String pauseBestStats(int stars, int accuracy) {
    return 'Best: $stars★ · $accuracy% accuracy';
  }

  @override
  String get gadgetTipPortalTitle => 'Portals';

  @override
  String get gadgetTipPortalBody =>
      'Drops warp cleanly between linked portal rings.';

  @override
  String get gadgetTipMirrorTitle => 'Bank mirrors';

  @override
  String get gadgetTipMirrorBody =>
      'Bounce off mirrors to bank the stream into the target.';

  @override
  String get gadgetTipIceTitle => 'Ice blocks';

  @override
  String get gadgetTipIceBody =>
      'Warm droplets crack and shatter ice barriers.';

  @override
  String get gadgetTipVentTitle => 'Air vents';

  @override
  String get gadgetTipVentBody =>
      'Turbines shove passing drops — ride or dodge the draft.';

  @override
  String get gadgetTipGravityOrbTitle => 'Gravity orbs';

  @override
  String get gadgetTipGravityOrbBody =>
      'Orbs bend nearby droplets into curved paths.';

  @override
  String get gadgetTipWindVaneTitle => 'Wind vane';

  @override
  String get gadgetTipWindVaneBody =>
      'Watch the vane — wind direction shifts the stream.';

  @override
  String get gadgetTipSpongeTitle => 'Sponge pad';

  @override
  String get gadgetTipSpongeBody =>
      'Sponges soak mess and can save a messy run.';

  @override
  String get gadgetTipBumperTitle => 'Bumpers';

  @override
  String get gadgetTipBumperBody =>
      'Pinball bumpers fling drops — plan the bounce chain.';

  @override
  String get gadgetTipBlockerTitle => 'Moving blocker';

  @override
  String get gadgetTipBlockerBody =>
      'Time your shot around the sliding barrier.';

  @override
  String get gadgetTipWaterwheelTitle => 'Waterwheel';

  @override
  String get gadgetTipWaterwheelBody =>
      'Spin the wheel to fling drops along a new arc.';

  @override
  String get gadgetTipBossTitle => 'Boss stage';

  @override
  String get gadgetTipBossBody =>
      'Boss gadgets react — keep filling while they move.';

  @override
  String get retryNow => 'Retry';

  @override
  String get hintChipLabel => 'Hint';

  @override
  String hintChipCoins(int coins) {
    return '$coins coins';
  }

  @override
  String get hintChipWatchAd => 'Watch ad';

  @override
  String get assistSuggestTitle => 'Try Relaxed play?';

  @override
  String get assistSuggestBody =>
      'A gentler pace with a clearer aim trail. Stars cap at 2 while it\'s on — no shame, just splash.';

  @override
  String get assistKeepTrying => 'Keep trying';

  @override
  String get assistEnable => 'Enable Relaxed play';

  @override
  String get assistMode => 'Relaxed play';

  @override
  String get assistModeSubtitle =>
      'Slower focus drain, wider target, more mess room. Stars capped at 2.';

  @override
  String get aimSchemeTitle => 'Aim style';

  @override
  String get aimSchemeKnob => 'Knob';

  @override
  String get aimSchemeSlingshot => 'Slingshot';

  @override
  String get aimSchemeTapToAim => 'Tap to aim';

  @override
  String get aimSchemeJoystick => 'Joystick';

  @override
  String get aimSnap => 'Angle snap';

  @override
  String get aimSnapSubtitle => 'Soft detent at 0° and 45°';

  @override
  String get aimSensitivity => 'Aim sensitivity';

  @override
  String get aimSmoothing => 'Aim smoothing';

  @override
  String get colorModeTitle => 'Color mode';

  @override
  String get colorModeNormal => 'Normal';

  @override
  String get colorModeDeuteranopia => 'Deuteranopia';

  @override
  String get colorModeProtanopia => 'Protanopia';

  @override
  String get colorModeTritanopia => 'Tritanopia';

  @override
  String get highContrastHud => 'High-contrast HUD';

  @override
  String get highContrastHudSubtitle => 'Stronger borders and ink on meters';

  @override
  String get hapticIntensityTitle => 'Haptic intensity';

  @override
  String get hapticOff => 'Off';

  @override
  String get hapticLow => 'Low';

  @override
  String get hapticNormal => 'Normal';

  @override
  String get hapticStrong => 'Strong';

  @override
  String get hatCowboyTitle => 'Trail Cowboy';

  @override
  String get hatCowboyDesc => 'Wide brim and a jaunty red bandana.';

  @override
  String get hatPartyTitle => 'Party Cone';

  @override
  String get hatPartyDesc => 'Polka-dot celebration cone that wobbles.';

  @override
  String get hatSnorkelTitle => 'Snorkel Mask';

  @override
  String get hatSnorkelDesc => 'Aqua mask with a curly breathing tube.';

  @override
  String get hatFlowerTitle => 'Blossom Crown';

  @override
  String get hatFlowerDesc => 'Soft petals and leafy glow ring.';

  @override
  String get streamLavaTitle => 'Lava Glow';

  @override
  String get streamLavaDesc => 'Molten orange-red ember stream.';

  @override
  String get streamMintTitle => 'Mint Tea';

  @override
  String get streamMintDesc => 'Cool green tea droplets.';

  @override
  String get streamNeonTitle => 'Neon Pulse';

  @override
  String get streamNeonDesc => 'Electric magenta arc pulses.';

  @override
  String get petPenguinTitle => 'Chill Penguin';

  @override
  String get petPenguinDesc => 'Waddles and flaps when you combo.';

  @override
  String get petOtterTitle => 'River Otter';

  @override
  String get petOtterDesc => 'Floats on its back with a shiny pebble.';

  @override
  String get petPigeonTitle => 'City Pigeon';

  @override
  String get petPigeonDesc => 'Pecks the floor and coos on bullseyes.';

  @override
  String get roomThemeCoralTitle => 'Coral Reef';

  @override
  String get roomThemeCoralDesc => 'Warm reef pinks and teal mats.';

  @override
  String get roomThemeNoirTitle => 'Ink Noir';

  @override
  String get roomThemeNoirDesc => 'Moody ink-dark bathroom night.';

  @override
  String get shopTabFeatured => 'Featured';

  @override
  String get shopTabBoosts => 'Boosts';

  @override
  String get shopTabCosmetics => 'Cosmetics';

  @override
  String get shopTabCoins => 'Coins';

  @override
  String get shopTabFree => 'Free';

  @override
  String get shopFeaturedTitle => 'Daily featured';

  @override
  String shopFeaturedCountdown(String time) {
    return 'Resets in $time';
  }

  @override
  String get shopBoostsTitle => 'Boosts';

  @override
  String get shopFreeTitle => 'Free rewards';

  @override
  String get shopThemesTab => 'Themes';

  @override
  String get shopNewBadge => 'NEW';

  @override
  String get shopOwned => 'Owned';

  @override
  String get shopEquipped => 'Equipped';

  @override
  String get shopBuy => 'Buy';

  @override
  String get shopEquip => 'Equip';

  @override
  String get shopGetCoins => 'Get coins';

  @override
  String get shopSelectItem => 'Select an item';

  @override
  String get shopCoinsSoon => 'Coin packs coming soon.';

  @override
  String shopRewardedCoinsHint(int coins) {
    return 'Watch a short ad for +$coins coins.';
  }

  @override
  String get lockerTitle => 'Locker';

  @override
  String get lockerLoadouts => 'Loadouts';

  @override
  String get lockerStickers => 'Stickers';

  @override
  String lockerThemeCycle(String name) {
    return 'Theme: $name — tap to cycle';
  }

  @override
  String get home => 'Home';

  @override
  String get newBest => 'NEW BEST';

  @override
  String get bonusSpin => 'Bonus spin';

  @override
  String get watchReplay => 'Watch replay';

  @override
  String doubleCoinsAd(int total) {
    return '2× coins · $total';
  }

  @override
  String get scoreLabel => 'SCORE';

  @override
  String get bestCombo => 'COMBO';

  @override
  String get statTime => 'TIME';

  @override
  String get statMess => 'MESS';

  @override
  String get restartStage => 'Restart stage';

  @override
  String get chapterUnlockedTitle => 'Chapter unlocked!';

  @override
  String chapterUnlockedBody(String title) {
    return '$title is now open.';
  }

  @override
  String get resultCausePatience => 'Patience';

  @override
  String get resultCauseMess => 'Mess';

  @override
  String get resultCauseTank => 'Tank';

  @override
  String get resultCauseNoise => 'Noise';

  @override
  String get resultCauseTime => 'Time';

  @override
  String get resultTipPatience =>
      'Tap FLOW sooner — waiting drains focus fast.';

  @override
  String get resultTipMess => 'Aim for the bowl center; rim shots still spill.';

  @override
  String get resultTipTank =>
      'Shorter, accurate bursts beat a long empty stream.';

  @override
  String get resultTipNoise =>
      'Center bullseyes stay quiet; misses wake the sleeper.';

  @override
  String get resultTipBlitz => 'Clear targets faster — every second counts.';

  @override
  String get resultTipMessSponge =>
      'Steer spills toward the sponge pad to soak mess.';

  @override
  String get resultTipMessBumper =>
      'Plan bumper bounces so drops land in the bowl.';

  @override
  String get resultTipTankPortals =>
      'Warp through portals for a direct fill path.';

  @override
  String get resultTipTankMirrors =>
      'Bank off mirrors to reach the target cleanly.';

  @override
  String get resultTipTankIce =>
      'Warm shots crack ice — clear a lane, then fill.';

  @override
  String get resultTipTankBlocker =>
      'Time the shot when the blocker slides clear.';

  @override
  String get resultTipNoiseVent =>
      'Ride vents carefully — wild drafts make noise.';

  @override
  String get resultTipBoss =>
      'Keep filling while boss gadgets move — don\'t freeze.';

  @override
  String get profileRail => 'Profile';

  @override
  String get settingsGameplay => 'Gameplay';

  @override
  String get settingsControls => 'Controls';

  @override
  String get settingsAudio => 'Audio';

  @override
  String get settingsDisplay => 'Display';

  @override
  String get settingsAccessibility => 'Accessibility';

  @override
  String get settingsLanguageCat => 'Language';

  @override
  String get settingsDataPrivacy => 'Data & Privacy';

  @override
  String get settingsAbout => 'About';

  @override
  String get profileRecords => 'Records';

  @override
  String get profileAccuracy => 'Accuracy by chapter';

  @override
  String get profileMastery => 'Target Mastery';

  @override
  String get profileStreakHeatmap => 'Daily activity';

  @override
  String get profileAchievements => 'Achievements';

  @override
  String get profilePlayTime => 'Play time';

  @override
  String profilePlayTimeValue(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get profileJoined => 'Joined';

  @override
  String get profileDisplayNameHint => 'Display name';

  @override
  String profileHitsToNext(int n) {
    return '$n to next';
  }

  @override
  String get profileMasteryMax => 'Max rank';

  @override
  String get volumeMaster => 'Master';

  @override
  String get volumeMasterHint => 'Overall volume multiplier';

  @override
  String get volumeMusic => 'Music';

  @override
  String get volumeMusicHint => 'Background music level';

  @override
  String get volumeSfx => 'SFX';

  @override
  String get volumeSfxHint => 'Game and UI sound effects';

  @override
  String get volumeAmbience => 'Ambience';

  @override
  String get volumeAmbienceHint => 'Room tone and ambience';

  @override
  String get exportProgress => 'Export progress';

  @override
  String get exportProgressHint => 'Share a backup JSON of your save';

  @override
  String get importProgress => 'Import progress';

  @override
  String get importProgressHint => 'Load a backup JSON from a file';

  @override
  String get importMergeTitle => 'Import progress';

  @override
  String get importMergeBody =>
      'Merge with your current save, or replace it entirely?';

  @override
  String get importMerge => 'Merge';

  @override
  String get importReplace => 'Replace';

  @override
  String get importFailed => 'Could not read that progress file.';

  @override
  String get importSuccess => 'Progress imported.';

  @override
  String get exportSuccess => 'Progress shared.';

  @override
  String get resetTypeConfirmTitle => 'Reset stats';

  @override
  String get resetTypeConfirmBody =>
      'Type RESET to clear campaign progress. Settings are kept.';

  @override
  String get resetTypeHint => 'Type RESET';

  @override
  String get analyticsConsent => 'Analytics';

  @override
  String get analyticsConsentHint =>
      'Help improve Splash with anonymous usage data';

  @override
  String get cloudBackupTitle => 'Sign in to back up your progress';

  @override
  String get cloudBackupSubtitle => 'Save across reinstalls with Google';

  @override
  String get cloudBackupCta => 'Sign in';

  @override
  String get cloudBackupUnavailable =>
      'Cloud backup isn’t set up on this build.';

  @override
  String get cloudBackupFailed => 'Couldn’t sign in. Try again later.';

  @override
  String get cloudBackupSuccess => 'Progress backed up.';

  @override
  String get cloudBackupSignedIn => 'Cloud backup on';

  @override
  String get cloudBackupSignedInHint =>
      'Your progress syncs when you pause or win';

  @override
  String get cloudBackupLinkGoogle => 'Link Google account';

  @override
  String get cloudBackupSignOut => 'Sign out of backup';

  @override
  String get chooseProgressTitle => 'Choose progress';

  @override
  String get chooseProgressBody =>
      'This device and the cloud have very different saves. Which should we keep?';

  @override
  String chooseProgressLocalSummary(int level, int stars, int coins) {
    return 'This device — stage $level, $stars★, $coins coins';
  }

  @override
  String chooseProgressCloudSummary(int level, int stars, int coins) {
    return 'Cloud — stage $level, $stars★, $coins coins';
  }

  @override
  String get chooseProgressKeepLocal => 'Keep this device';

  @override
  String get chooseProgressTakeCloud => 'Use cloud save';

  @override
  String get leaderboards => 'Leaderboards';

  @override
  String get leaderboardsHint => 'Compare Endless, Blitz, and more';

  @override
  String get forceUpdateTitle => 'Update required';

  @override
  String get forceUpdateBody =>
      'Please install the latest Splash! to keep playing.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyHint => 'How we handle your data';

  @override
  String get supportLink => 'Support';

  @override
  String get supportLinkHint => 'Report bugs and get help';

  @override
  String get aboutLicenses => 'Licenses';

  @override
  String get aboutLicensesHint => 'Open-source licenses';

  @override
  String get aboutCredits => 'Credits';

  @override
  String get aboutCreditsHint => 'People and tools behind Splash';

  @override
  String get aboutCreditsBody =>
      'Splash! by Dr Rank.\nBuilt with Flutter.\nPhysics, paint, and polish by the Splash team.';

  @override
  String aboutBuild(String build) {
    return 'Build $build';
  }

  @override
  String get achievementLocked => 'Locked';

  @override
  String achievementProgress(int current, int goal) {
    return '$current/$goal';
  }

  @override
  String get autoAdvance => 'Auto-advance';

  @override
  String get autoAdvanceHint => 'Jump to the next stage after a clear';

  @override
  String get onboardingSkipAll => 'Skip all';

  @override
  String get onboardingLogoTagline => 'Aim. Flow. Splash!';

  @override
  String get onboardingCardAimTitle => 'Aim';

  @override
  String get onboardingCardAimBody =>
      'Pull, drag, or tap to set your shot angle and power.';

  @override
  String get onboardingCardFlowTitle => 'Flow';

  @override
  String get onboardingCardFlowBody =>
      'Hold FLOW to pour. Ease off to stop. Timing is everything.';

  @override
  String get onboardingCardScoreTitle => 'Score';

  @override
  String get onboardingCardScoreBody =>
      'Hit the gold center for bullseyes, stars, and clean flushes.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Let\'s play';

  @override
  String get onboardingCoachAimTitle => 'Aim your shot';

  @override
  String get onboardingCoachAimBody => 'Move the aim to line up with the bowl.';

  @override
  String get onboardingCoachFlowTitle => 'Start the flow';

  @override
  String get onboardingCoachFlowBody =>
      'Press and hold FLOW to pour into the target.';

  @override
  String get onboardingCoachBullseyeTitle => 'Hit the gold center';

  @override
  String get onboardingCoachBullseyeBody =>
      'Steer into the bright gold bullseye for bonus score.';

  @override
  String get onboardingCoachSuccessTitle => 'Nice flush!';

  @override
  String get onboardingCoachSuccessBody =>
      'Fill the bowl to clear the stage. You\'ve got this.';

  @override
  String get onboardingControlsTitle => 'Pick your aim style';

  @override
  String get onboardingControlsBody =>
      'Try the one that feels natural. You can change this later in Settings.';

  @override
  String get onboardingA11yTitle => 'Make it comfortable';

  @override
  String get onboardingA11yBody =>
      'Quick picks you can tweak anytime in Settings.';

  @override
  String get onboardingA11yLargerHud => 'Larger HUD';

  @override
  String get onboardingA11yLargerHudHint => 'Scale meters and buttons up a bit';

  @override
  String get onboardingA11yHaptics => 'Haptics';

  @override
  String get onboardingA11yHapticsHint => 'Feel soft taps when you score';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get replayTutorial => 'Replay tutorial';

  @override
  String get comboOnFire => 'ON FIRE!';

  @override
  String get comboHeatingUp => 'HEATING UP!';

  @override
  String get comboBlazing => 'BLAZING!';

  @override
  String get comboLegendary => 'LEGENDARY!';

  @override
  String metaLevelLabel(int level) {
    return 'Level $level';
  }

  @override
  String metaXpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String get metaLevelUpTitle => 'Level up!';

  @override
  String metaLevelReached(int level) {
    return 'Level $level';
  }

  @override
  String metaRewardCoins(int coins) {
    return '+$coins coins';
  }

  @override
  String get metaRewardSupply => 'Supply pack';

  @override
  String get metaRewardCosmetic => 'Cosmetic unlock';

  @override
  String get metaNice => 'Nice!';

  @override
  String get metaMissionsTitle => 'Missions';

  @override
  String get metaMissionsSubtitle => 'Daily and weekly goals with coin rewards';

  @override
  String get metaDailyMissions => 'Daily';

  @override
  String get metaWeeklyMissions => 'Weekly';

  @override
  String get metaClaim => 'Claim';

  @override
  String get metaClaimed => 'Claimed';

  @override
  String get metaReroll => 'Reroll';

  @override
  String get metaRerollUsed => 'Already rerolled today';

  @override
  String get metaRerollNeedCoins => 'Need more coins';

  @override
  String metaMissionBullseyes(int count) {
    return 'Land $count bullseyes';
  }

  @override
  String metaMissionClearLowMess(int count) {
    return 'Clear $count stages with ≤20% mess';
  }

  @override
  String metaMissionPlayBlitz(int count) {
    return 'Play Blitz $count time(s)';
  }

  @override
  String metaMissionReachCombo(int count) {
    return 'Reach combo $count';
  }

  @override
  String metaMissionCollectRings(int count) {
    return 'Collect $count coin rings';
  }

  @override
  String metaMissionWinNoSupplies(int count) {
    return 'Win $count stages without supplies';
  }

  @override
  String metaMissionClearStages(int count) {
    return 'Clear $count stages';
  }

  @override
  String metaMissionEarnStars(int count) {
    return 'Earn $count stars';
  }

  @override
  String get metaLoginTitle => 'Daily login';

  @override
  String metaLoginStreak(int count) {
    return 'Streak $count';
  }

  @override
  String metaLoginFreeze(int count) {
    return 'Streak freezes: $count';
  }

  @override
  String get metaClaimLogin => 'Claim today';

  @override
  String metaBuyFreeze(int cost) {
    return 'Buy freeze ($cost)';
  }

  @override
  String get metaSideQuestBank => 'Bank shot';

  @override
  String get metaSideQuestPar => 'Under par time';

  @override
  String get metaSideQuestCombo => 'Combo 12+';

  @override
  String get metaSideQuestLid => 'No lid hits';

  @override
  String get metaSideQuestRings => 'All rings';

  @override
  String get metaSideQuestMess => 'Mess under 10%';

  @override
  String get metaMedalToast => 'Side quest medal!';

  @override
  String get metaNotifTitle => 'Daily reminder';

  @override
  String get metaNotifBody =>
      'Your Splash! streak is waiting — jump in for a quick flush.';

  @override
  String get metaNotifStreakTitle => 'Streak at risk';

  @override
  String get metaNotifStreakBody =>
      'Claim today’s login or play a stage to keep your streak.';

  @override
  String get metaNotifEnable => 'Daily play reminders';

  @override
  String get metaNotifEnableHint => 'Opt-in local reminder at your chosen time';

  @override
  String get metaNotifTime => 'Reminder time';

  @override
  String get metaNotifPermissionDenied => 'Notifications permission was denied';

  @override
  String get level_37_title => 'Matatu Stage';

  @override
  String get level_37_subtitle =>
      'Thread the bounce pad and fill the roadside jerrycan!';

  @override
  String get level_37_hint =>
      'Bank off the bounce pad into the jerrycan mouth.';

  @override
  String get world37 => 'Matatu Stage';

  @override
  String get level_38_title => 'Shamba at Dawn';

  @override
  String get level_38_subtitle =>
      'Drift through the shimmering slow-mo bubble into the maize row.';

  @override
  String get level_38_hint =>
      'Enter the bubble to slow your arc, then tip into the maize.';

  @override
  String get world38 => 'Shamba Dawn';

  @override
  String get level_39_title => 'Nairobi Rooftop';

  @override
  String get level_39_subtitle =>
      'Ride the wind tunnel across the roof into the water tank.';

  @override
  String get level_39_hint =>
      'Aim into the tunnel so it carries you to the tank.';

  @override
  String get world39 => 'Nairobi Roof';

  @override
  String get level_40_title => 'Savannah Acacia';

  @override
  String get level_40_subtitle =>
      'Flip gravity in the violet strip to loft under the acacia canopy.';

  @override
  String get level_40_hint =>
      'Pass through the flip strip to curve upward into the tree.';

  @override
  String get world40 => 'Savannah Acacia';

  @override
  String get level_41_title => 'Jiko Kitchen';

  @override
  String get level_41_subtitle =>
      'Weight the pressure switch to drop the gate, then steam-quench the jiko.';

  @override
  String get level_41_hint =>
      'Soak the floor switch first so the gate drops open.';

  @override
  String get world41 => 'Jiko Kitchen';

  @override
  String get level_42_title => 'Mombasa Dhow';

  @override
  String get level_42_subtitle =>
      'Time the rotating paddle and splash the harbor dhow.';

  @override
  String get level_42_hint => 'Bank off the paddle when it faces the dhow.';

  @override
  String get world42 => 'Mombasa Dhow';

  @override
  String get level_43_title => 'Bounce Primer';

  @override
  String get level_43_subtitle =>
      'Learn the spring pad — energy×1.15 into a classic bowl.';

  @override
  String get level_43_hint => 'Chain both bounce pads into the fountain.';

  @override
  String get world43 => 'Bounce Primer';

  @override
  String get level_44_title => 'Prism Fan';

  @override
  String get level_44_subtitle =>
      'Split once — three beams share one droplet of progress.';

  @override
  String get level_44_hint =>
      'Hit the prism so the middle beam finds the crater.';

  @override
  String get world44 => 'Prism Fan';

  @override
  String get level_45_title => 'Slow Tunnel';

  @override
  String get level_45_subtitle => 'Slow-mo bubble into a fierce wind tunnel.';

  @override
  String get level_45_hint =>
      'Slow down, then let the tunnel shove you into the drain.';

  @override
  String get world45 => 'Slow Tunnel';

  @override
  String get level_46_title => 'Switch & Gate';

  @override
  String get level_46_subtitle =>
      'Open the sealed gate with the pressure plate.';

  @override
  String get level_46_hint =>
      'Fill the switch, then shoot through the open gate.';

  @override
  String get world46 => 'Switch Gate';

  @override
  String get level_47_title => 'Paddle Flip';

  @override
  String get level_47_subtitle => 'Rotating paddle plus a gravity flip strip.';

  @override
  String get level_47_hint =>
      'Bank the paddle, then ride the flip strip into the trough.';

  @override
  String get world47 => 'Paddle Flip';

  @override
  String get level_48_title => 'BOSS: Gadget Gauntlet';

  @override
  String get level_48_subtitle =>
      'Finale — prism, tunnel, paddle, and pad in one wild boss mix!';

  @override
  String get level_48_hint =>
      'BOSS: Survive the gadget chain and crown the trophy!';

  @override
  String get world48 => 'Gadget Boss';

  @override
  String get chapter7 => 'Ch.7 Jambo Journey';

  @override
  String get chapter8 => 'Ch.8 Gadget Gauntlet';

  @override
  String get labAddBouncePad => 'Bounce Pad';

  @override
  String get labAddSplitter => 'Prism';

  @override
  String get labAddSlowMo => 'Slow-Mo';

  @override
  String get labAddWindTunnel => 'Tunnel';

  @override
  String get gaugeJerrycan => 'CAN';

  @override
  String get gaugeMaize => 'MAIZE';

  @override
  String get gaugeWaterTank => 'TANK';

  @override
  String get gaugeAcacia => 'TREE';

  @override
  String get gaugeJiko => 'JIKO';

  @override
  String get gaugeDhow => 'DHOW';

  @override
  String get gauntlet => 'Gauntlet';

  @override
  String get gauntletWeekly => 'Weekly Gauntlet';

  @override
  String get arcadeGauntletRules =>
      '12-round roguelite: 3 lives, pick perks between rounds';

  @override
  String get arcadeWeeklyGauntletRules =>
      'Same seed all week — climb the shared ladder';

  @override
  String get arcadeHowGauntlet =>
      'Clear endless-style rounds. Every 4th is a boss. Between rounds pick a perk. Risky Deal trades a curse for a legendary perk or double coins. One life pool for the whole run.';

  @override
  String get arcadeHowWeeklyGauntlet =>
      'Identical to Gauntlet, but the run seed is fixed to this ISO week so everyone faces the same sequence.';

  @override
  String gauntletHudBadge(int round, int max) {
    return 'Gauntlet $round/$max';
  }

  @override
  String gauntletRound(int round, int max) {
    return 'R$round/$max';
  }

  @override
  String gauntletBossRound(int round, int max) {
    return 'BOSS $round/$max';
  }

  @override
  String get gauntletPickTitle => 'Choose a Perk';

  @override
  String get gauntletPickSubtitle =>
      'Cards reshape the next rounds of your run.';

  @override
  String get gauntletRiskyTitle => 'Risky Deal';

  @override
  String gauntletRiskyDesc(String curse) {
    return 'Accept curse: $curse';
  }

  @override
  String get gauntletRiskyLegendary => 'Curse → Legendary';

  @override
  String get gauntletRiskyDouble => 'Curse → 2× coins';

  @override
  String get gauntletSkipPerk => 'Skip';

  @override
  String get gauntletVictoryTitle => 'Gauntlet Cleared!';

  @override
  String get gauntletDefeatTitle => 'Run Over';

  @override
  String get gauntletDepthLabel => 'Depth';

  @override
  String get gauntletScoreLabel => 'Score';

  @override
  String get gauntletCoinsLabel => 'Coins';

  @override
  String get gauntletBestLabel => 'Best depth';

  @override
  String get gauntletWeeklyBestLabel => 'Weekly best';

  @override
  String get gauntletPerksUsed => 'Perks';

  @override
  String get gauntletRetry => 'New Run';

  @override
  String get perkRarityCommon => 'Common';

  @override
  String get perkRarityRare => 'Rare';

  @override
  String get perkRarityLegendary => 'Legendary';

  @override
  String get perk_wide_bowl_title => 'Wide Bowl';

  @override
  String get perk_wide_bowl_desc => '+12% target width';

  @override
  String get perk_steady_hands_title => 'Steady Hands';

  @override
  String get perk_steady_hands_desc => '−25% aim tremor';

  @override
  String get perk_deep_tank_title => 'Deep Tank';

  @override
  String get perk_deep_tank_desc => '+20% bladder capacity';

  @override
  String get perk_bank_bonus_title => 'Bank Bonus';

  @override
  String get perk_bank_bonus_desc => '+0.5 fill on banked hits';

  @override
  String get perk_second_wind_title => 'Second Wind';

  @override
  String get perk_second_wind_desc => '+1 life for the run';

  @override
  String get perk_lucky_rings_title => 'Lucky Rings';

  @override
  String get perk_lucky_rings_desc => 'Coin rings pay ×2';

  @override
  String get perk_slow_drain_title => 'Slow Drain';

  @override
  String get perk_slow_drain_desc => '−20% patience drain';

  @override
  String get perk_magnet_mouth_title => 'Magnet Mouth';

  @override
  String get perk_magnet_mouth_desc => '+8px catch radius';

  @override
  String get perk_combo_keeper_title => 'Combo Keeper';

  @override
  String get perk_combo_keeper_desc => 'First miss keeps your combo';

  @override
  String get perk_big_spender_title => 'Big Spender';

  @override
  String get perk_big_spender_desc => '×1.2 coins this run';

  @override
  String get perk_ice_breaker_title => 'Ice Breaker';

  @override
  String get perk_ice_breaker_desc => 'Ice HP −50%';

  @override
  String get perk_wind_whisper_title => 'Wind Whisperer';

  @override
  String get perk_wind_whisper_desc => '−25% wind';

  @override
  String get perk_bullseye_boost_title => 'Bullseye Boost';

  @override
  String get perk_bullseye_boost_desc => '+20% bullseye radius';

  @override
  String get perk_last_drop_title => 'Last Drop';

  @override
  String get perk_last_drop_desc => 'One free tank refill';

  @override
  String get perk_fast_fingers_title => 'Fast Fingers';

  @override
  String get perk_fast_fingers_desc => '+10% flow; bladder cost compensated';

  @override
  String get perk_lucky_seven_title => 'Lucky Seven';

  @override
  String get perk_lucky_seven_desc => 'Every 7th droplet counts double';

  @override
  String get curse_gusty_title => 'Gusty';

  @override
  String get curse_gusty_desc => 'Wind +25%';

  @override
  String get curse_leaky_title => 'Leaky Tank';

  @override
  String get curse_leaky_desc => 'Tank −15%';

  @override
  String get curse_skinny_title => 'Skinny Rim';

  @override
  String get curse_skinny_desc => 'Target −10%';

  @override
  String get shopCoinsOffersTitle => 'Coins & Offers';

  @override
  String get shopStarterPack => 'Starter Pack';

  @override
  String get shopRemoveAds => 'Remove Ads';

  @override
  String get shopAdsRemoved => 'Ads removed';

  @override
  String shopCoinPackTitle(int count) {
    return '$count coins';
  }

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get restorePurchasesHint =>
      'Reload Remove Ads / Starter Pack entitlements';

  @override
  String get purchasesRestored => 'Purchases restored';

  @override
  String get purchasePending => 'Purchase pending…';

  @override
  String get umpConsentTitle => 'Ad personalization (UMP)';

  @override
  String get umpConsentUnknownHint =>
      'Consent form placeholder — wire Google UMP next';

  @override
  String umpConsentStatusHint(String status) {
    return 'Status: $status';
  }

  @override
  String get umpConsentSaved => 'Privacy preference saved (placeholder)';

  @override
  String get acceptChallenge => 'Accept challenge';

  @override
  String get recentChallenges => 'Recent challenges';

  @override
  String get raceMyGhost => 'Race my ghost';

  @override
  String get timeAttack => 'Time Attack';

  @override
  String get studioVerifyBeforeShare => 'Verify the level once before sharing.';

  @override
  String studioShareTitle(String emoji, String name) {
    return 'Share $emoji $name';
  }

  @override
  String get studioTestPlay => 'Test play';

  @override
  String get studioVerify => 'Verify';

  @override
  String get studioShare => 'Share';

  @override
  String get studioRename => 'Rename';

  @override
  String get studioNew => 'New';

  @override
  String get studioOpen => 'Open';

  @override
  String get studioSavedToMyLevels => 'Saved to My Levels';

  @override
  String get studioSaveCopy => 'Save copy';

  @override
  String get studioPlay => 'Play';

  @override
  String get studioScene => 'Scene';

  @override
  String get studioTarget => 'Target';

  @override
  String get studioPhysics => 'Physics';

  @override
  String get challengeShort => 'Challenge';

  @override
  String get designGalleryTitle => 'Design Gallery';

  @override
  String get designGalleryHint => 'Debug only';

  @override
  String labCustomCourseTitle(String label) {
    return 'Lab • $label';
  }

  @override
  String get labCustomCourseSubtitle => 'Custom course & physics lab';

  @override
  String get shopPricesLocalHint =>
      'Prices in your local currency. Restore anytime.';

  @override
  String shopOfferTimeLeft(int hours, int minutes) {
    return '${hours}h ${minutes}m left';
  }

  @override
  String shopStarterPackBody(int coins, String price) {
    return '$coins coins · epic hat · supplies · $price';
  }

  @override
  String get shopBuyStarterPack => 'Buy Starter Pack';

  @override
  String shopRemoveAdsBody(String price) {
    return 'No interstitials or banners. Rewarded ads stay optional. $price';
  }

  @override
  String purchaseFailed(String reason) {
    return 'Purchase failed: $reason';
  }

  @override
  String get noChallengesYet =>
      'No challenges yet — clear a stage and tap Challenge.';

  @override
  String bestTimeSec(String time) {
    return 'Best: ${time}s';
  }
}
