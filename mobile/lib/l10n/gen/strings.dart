import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'strings_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Strings
/// returned by `Strings.of(context)`.
///
/// Applications need to include `Strings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Strings.localizationsDelegates,
///   supportedLocales: Strings.supportedLocales,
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
/// be consistent with the languages listed in the Strings.supportedLocales
/// property.
abstract class Strings {
  Strings(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Strings of(BuildContext context) {
    return Localizations.of<Strings>(context, Strings)!;
  }

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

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
    Locale('en', 'AU'),
    Locale('en', 'CA'),
    Locale('en', 'GB')
  ];

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'Ok'**
  String get ok;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @gameTitle.
  ///
  /// In en, this message translates to:
  /// **'Tapd'**
  String get gameTitle;

  /// No description provided for @menuMainPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get menuMainPlay;

  /// No description provided for @menuGameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Game Over'**
  String get menuGameOverTitle;

  /// No description provided for @menuGameOverPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get menuGameOverPlayAgain;

  /// No description provided for @menuRemoveAdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get menuRemoveAdsTitle;

  /// No description provided for @menuRemoveAdsNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get menuRemoveAdsNoAds;

  /// No description provided for @menuRemoveAdsGameCoins.
  ///
  /// In en, this message translates to:
  /// **'{bonus} game coins'**
  String menuRemoveAdsGameCoins(String bonus);

  /// No description provided for @menuRemoveAdsDailyReward.
  ///
  /// In en, this message translates to:
  /// **'{bonus} daily reward'**
  String menuRemoveAdsDailyReward(String bonus);

  /// No description provided for @menuRemoveAdsMultiplier.
  ///
  /// In en, this message translates to:
  /// **'{count}x'**
  String menuRemoveAdsMultiplier(int count);

  /// No description provided for @menuRemoveAdsOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase'**
  String get menuRemoveAdsOneTime;

  /// No description provided for @menuRemoveAdsBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get menuRemoveAdsBuy;

  /// No description provided for @menuRemoveAdsError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the purchase. Please check your connection and try again.'**
  String get menuRemoveAdsError;

  /// No description provided for @menuRemoveAdsPurchaseError.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete the purchase. Please check your connection and try again.'**
  String get menuRemoveAdsPurchaseError;

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is waiting for approval. Ads will be removed the next time you open Tapd after it\'s approved.'**
  String get purchasePending;

  /// No description provided for @menuFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get menuFeedback;

  /// No description provided for @menuDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get menuDifficulty;

  /// No description provided for @menuHighScore.
  ///
  /// In en, this message translates to:
  /// **'High Score'**
  String get menuHighScore;

  /// No description provided for @menuGamesInDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Games ({difficulty})'**
  String menuGamesInDifficulty(String difficulty);

  /// No description provided for @menuAllGames.
  ///
  /// In en, this message translates to:
  /// **'All Games'**
  String get menuAllGames;

  /// No description provided for @menuTargets.
  ///
  /// In en, this message translates to:
  /// **'Targets'**
  String get menuTargets;

  /// No description provided for @menuShare.
  ///
  /// In en, this message translates to:
  /// **'Share Score'**
  String get menuShare;

  /// No description provided for @menuShareText.
  ///
  /// In en, this message translates to:
  /// **'I scored {score} on {difficulty} in Tapd! Can you beat me? https://tapd.ca'**
  String menuShareText(int score, String difficulty);

  /// No description provided for @menuBestGap.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Just 1 away from your best!} other{{count} away from your best}}'**
  String menuBestGap(int count);

  /// No description provided for @menuNewBest.
  ///
  /// In en, this message translates to:
  /// **'New best!'**
  String get menuNewBest;

  /// No description provided for @menuTiedBest.
  ///
  /// In en, this message translates to:
  /// **'You tied your best!'**
  String get menuTiedBest;

  /// No description provided for @coinsEarned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+1 coin} other{+{count} coins}}'**
  String coinsEarned(int count);

  /// No description provided for @coinsDoubleWithAd.
  ///
  /// In en, this message translates to:
  /// **'Double It'**
  String get coinsDoubleWithAd;

  /// No description provided for @coinsDoubleMessage.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to double them.'**
  String get coinsDoubleMessage;

  /// No description provided for @coinsDoubled.
  ///
  /// In en, this message translates to:
  /// **'Doubled!'**
  String get coinsDoubled;

  /// No description provided for @coinsAdFreeBonus.
  ///
  /// In en, this message translates to:
  /// **'Ad-free double coins'**
  String get coinsAdFreeBonus;

  /// No description provided for @coinsAdUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No ad is available right now. Please try again later.'**
  String get coinsAdUnavailable;

  /// No description provided for @coinsBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} coins'**
  String coinsBalanceLabel(int count);

  /// No description provided for @dailyRewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Reward · Day {day}'**
  String dailyRewardTitle(int day);

  /// No description provided for @dailyRewardClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get dailyRewardClaim;

  /// No description provided for @dailyRewardClaimWithAd.
  ///
  /// In en, this message translates to:
  /// **'Claim x5'**
  String get dailyRewardClaimWithAd;

  /// No description provided for @dailyRewardClaimed.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow for +{count}'**
  String dailyRewardClaimed(int count);

  /// No description provided for @dailyRewardRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Reward Reminders'**
  String get dailyRewardRemindersTitle;

  /// No description provided for @dailyRewardRemindersDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get dailyRewardRemindersDialogTitle;

  /// No description provided for @dailyRewardRemindersMessage.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder when your next daily reward is ready, so you never lose your streak.'**
  String get dailyRewardRemindersMessage;

  /// No description provided for @dailyRewardRemindersAccept.
  ///
  /// In en, this message translates to:
  /// **'Remind Me'**
  String get dailyRewardRemindersAccept;

  /// No description provided for @dailyRewardRemindersDecline.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get dailyRewardRemindersDecline;

  /// No description provided for @notificationDailyRewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily reward is ready!'**
  String get notificationDailyRewardTitle;

  /// No description provided for @notificationDailyRewardBody.
  ///
  /// In en, this message translates to:
  /// **'Claim +{count} coins and keep your streak going.'**
  String notificationDailyRewardBody(int count);

  /// No description provided for @notificationChannelDailyReward.
  ///
  /// In en, this message translates to:
  /// **'Daily rewards'**
  String get notificationChannelDailyReward;

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock {name}?'**
  String unlockTitle(String name);

  /// No description provided for @unlockPaletteMessage.
  ///
  /// In en, this message translates to:
  /// **'Spend {price} coins to unlock this palette.'**
  String unlockPaletteMessage(int price);

  /// No description provided for @unlockTargetTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Spend {price} coins to unlock these targets.'**
  String unlockTargetTypeMessage(int price);

  /// No description provided for @unlockNotEnoughTitle.
  ///
  /// In en, this message translates to:
  /// **'Not Enough Coins'**
  String get unlockNotEnoughTitle;

  /// No description provided for @unlockNotEnoughMessage.
  ///
  /// In en, this message translates to:
  /// **'You need {count} more coins. Earn coins by playing, and from your daily reward. Harder difficulties earn more!'**
  String unlockNotEnoughMessage(int count);

  /// No description provided for @popupNice.
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get popupNice;

  /// No description provided for @popupGreat.
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get popupGreat;

  /// No description provided for @popupAwesome.
  ///
  /// In en, this message translates to:
  /// **'Awesome!'**
  String get popupAwesome;

  /// No description provided for @popupAmazing.
  ///
  /// In en, this message translates to:
  /// **'Amazing!'**
  String get popupAmazing;

  /// No description provided for @popupUnstoppable.
  ///
  /// In en, this message translates to:
  /// **'Unstoppable!'**
  String get popupUnstoppable;

  /// No description provided for @popupLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary!'**
  String get popupLegendary;

  /// No description provided for @popupNewBest.
  ///
  /// In en, this message translates to:
  /// **'New Best!'**
  String get popupNewBest;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsChooseColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get settingsChooseColorTitle;

  /// No description provided for @settingsChooseColorMessage.
  ///
  /// In en, this message translates to:
  /// **'Selecting a color ensures the same target color is always used in the game. If none is selected, a random color is used. This option is only available in the Very Easy difficulty.'**
  String get settingsChooseColorMessage;

  /// No description provided for @settingsChooseShapeTitle.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get settingsChooseShapeTitle;

  /// No description provided for @settingsChooseJewelTitle.
  ///
  /// In en, this message translates to:
  /// **'Jewel'**
  String get settingsChooseJewelTitle;

  /// No description provided for @settingsChooseJewelMessage.
  ///
  /// In en, this message translates to:
  /// **'Selecting a jewel ensures the same target jewel is always used in the game. If none is selected, a random jewel is used. This option is only available in the Very Easy difficulty.'**
  String get settingsChooseJewelMessage;

  /// No description provided for @settingsChooseFruitTitle.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get settingsChooseFruitTitle;

  /// No description provided for @settingsChooseFruitMessage.
  ///
  /// In en, this message translates to:
  /// **'Selecting a fruit ensures the same target fruit is always used in the game. If none is selected, a random fruit is used. This option is only available in the Very Easy difficulty.'**
  String get settingsChooseFruitMessage;

  /// No description provided for @settingsChooseAnimalTitle.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get settingsChooseAnimalTitle;

  /// No description provided for @settingsChooseAnimalMessage.
  ///
  /// In en, this message translates to:
  /// **'Selecting an animal ensures the same target animal is always used in the game. If none is selected, a random animal is used. This option is only available in the Very Easy difficulty.'**
  String get settingsChooseAnimalMessage;

  /// No description provided for @settingsChooseShapeMessage.
  ///
  /// In en, this message translates to:
  /// **'Selecting a shape ensures the same target shape is always used in the game. If none is selected, a random shape is used. This option is only available in the Very Easy difficulty.'**
  String get settingsChooseShapeMessage;

  /// No description provided for @settingsMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsMusic;

  /// No description provided for @settingsSoundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get settingsSoundEffects;

  /// No description provided for @settingsFps.
  ///
  /// In en, this message translates to:
  /// **'Show FPS'**
  String get settingsFps;

  /// No description provided for @settingsFontLicense.
  ///
  /// In en, this message translates to:
  /// **'Font License'**
  String get settingsFontLicense;

  /// No description provided for @settingsAudioLicense.
  ///
  /// In en, this message translates to:
  /// **'Music by ZapSplat'**
  String get settingsAudioLicense;

  /// No description provided for @settingsSoundEffectLicense.
  ///
  /// In en, this message translates to:
  /// **'Sound effects by Pixabay'**
  String get settingsSoundEffectLicense;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get settingsRestorePurchases;

  /// No description provided for @settingsRestorePurchasesSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your purchase was restored. Ads have been removed.'**
  String get settingsRestorePurchasesSuccess;

  /// No description provided for @settingsRestorePurchasesNone.
  ///
  /// In en, this message translates to:
  /// **'No previous purchases were found.'**
  String get settingsRestorePurchasesNone;

  /// No description provided for @settingsRestorePurchasesError.
  ///
  /// In en, this message translates to:
  /// **'Unable to restore purchases. Please ensure your device is connected to the internet and try again.'**
  String get settingsRestorePurchasesError;

  /// No description provided for @settingsResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Stats'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetMessage.
  ///
  /// In en, this message translates to:
  /// **'Games played and high scores for all difficulties will be reset to 0. This cannot be undone.'**
  String get settingsResetMessage;

  /// No description provided for @developerTitle.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developerTitle;

  /// No description provided for @developerRewardInterval.
  ///
  /// In en, this message translates to:
  /// **'Reward Interval'**
  String get developerRewardInterval;

  /// No description provided for @developerRewardIntervalDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get developerRewardIntervalDaily;

  /// No description provided for @developerRewardIntervalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String developerRewardIntervalMinutes(int minutes);

  /// No description provided for @developerAddCoins.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} Coins'**
  String developerAddCoins(int amount);

  /// No description provided for @developerResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Coins and Unlocks'**
  String get developerResetTitle;

  /// No description provided for @developerResetMessage.
  ///
  /// In en, this message translates to:
  /// **'Coins will be set to 0, and everything bought with them will be locked again.'**
  String get developerResetMessage;

  /// No description provided for @continueOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue?'**
  String get continueOfferTitle;

  /// No description provided for @continueOfferMessage.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to pick up right where you left off.'**
  String get continueOfferMessage;

  /// No description provided for @continueOfferMessageNoAd.
  ///
  /// In en, this message translates to:
  /// **'Pick up right where you left off.'**
  String get continueOfferMessageNoAd;

  /// No description provided for @continueOfferWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch Short Ad'**
  String get continueOfferWatchAd;

  /// No description provided for @continueOfferDecline.
  ///
  /// In en, this message translates to:
  /// **'No Thanks'**
  String get continueOfferDecline;

  /// No description provided for @continueCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Get Ready!'**
  String get continueCountdownTitle;

  /// No description provided for @difficultyVeryEasy.
  ///
  /// In en, this message translates to:
  /// **'Very Easy'**
  String get difficultyVeryEasy;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get difficultyNormal;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get difficultyExpert;

  /// No description provided for @feedbackPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Support'**
  String get feedbackPageTitle;

  /// No description provided for @feedbackPageName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get feedbackPageName;

  /// No description provided for @feedbackPageEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get feedbackPageEmail;

  /// No description provided for @feedbackPageMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get feedbackPageMessage;

  /// No description provided for @feedbackPageRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get feedbackPageRequired;

  /// No description provided for @feedbackPageInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get feedbackPageInvalidEmail;

  /// No description provided for @feedbackPageConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get feedbackPageConfirmationTitle;

  /// No description provided for @feedbackPageConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Message successfully sent. Please allow 1-2 business days for a reply.'**
  String get feedbackPageConfirmationMessage;

  /// No description provided for @feedbackPageRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fix all form errors before sending your feedback.'**
  String get feedbackPageRequiredFields;

  /// No description provided for @feedbackPageErrorSending.
  ///
  /// In en, this message translates to:
  /// **'Error sending feedback. Please try again later, or email %s directly.'**
  String get feedbackPageErrorSending;

  /// No description provided for @newHighScorePageTitle.
  ///
  /// In en, this message translates to:
  /// **'New High Score'**
  String get newHighScorePageTitle;

  /// No description provided for @newHighScorePageOldBest.
  ///
  /// In en, this message translates to:
  /// **'Old best: {score}'**
  String newHighScorePageOldBest(int score);

  /// No description provided for @newHighScorePageShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get newHighScorePageShare;

  /// No description provided for @shareImageChallenge.
  ///
  /// In en, this message translates to:
  /// **'Can you beat me?'**
  String get shareImageChallenge;

  /// No description provided for @instructionsResume.
  ///
  /// In en, this message translates to:
  /// **'Resume Game'**
  String get instructionsResume;

  /// No description provided for @instructionsScore.
  ///
  /// In en, this message translates to:
  /// **'Your score will increase by 1 each time you tap a correct target.'**
  String get instructionsScore;

  /// No description provided for @instructionsCurrentTarget.
  ///
  /// In en, this message translates to:
  /// **'Watch out! The current target will change throughout the game.'**
  String get instructionsCurrentTarget;

  /// No description provided for @instructionsPauseResume.
  ///
  /// In en, this message translates to:
  /// **'You can pause and resume the game at any time.'**
  String get instructionsPauseResume;

  /// No description provided for @instructionsTargets.
  ///
  /// In en, this message translates to:
  /// **'Tap the targets that match the current target as they fall down the screen. Tapping the wrong target, or missing a matching one, ends your run, though you may be offered one chance to continue where you left off.'**
  String get instructionsTargets;

  /// No description provided for @targetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Targets'**
  String get targetsTitle;

  /// No description provided for @targetAppearancePalette.
  ///
  /// In en, this message translates to:
  /// **'Palette'**
  String get targetAppearancePalette;

  /// No description provided for @targetColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Colors'**
  String get targetColorsTitle;

  /// No description provided for @targetAppearanceReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get targetAppearanceReset;

  /// No description provided for @targetAppearanceType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get targetAppearanceType;

  /// No description provided for @targetColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Color {number}'**
  String targetColorTitle(int number);

  /// No description provided for @targetColorsUseDefaults.
  ///
  /// In en, this message translates to:
  /// **'Use Defaults'**
  String get targetColorsUseDefaults;

  /// No description provided for @targetColorsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get targetColorsDone;

  /// No description provided for @targetAppearanceResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Targets?'**
  String get targetAppearanceResetTitle;

  /// No description provided for @targetAppearanceResetMessage.
  ///
  /// In en, this message translates to:
  /// **'Targets go back to the default colors, and your custom colors are erased.'**
  String get targetAppearanceResetMessage;

  /// No description provided for @targetChoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'{choice} {number}'**
  String targetChoiceLabel(String choice, int number);

  /// No description provided for @targetSwatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Swatch {number}'**
  String targetSwatchTitle(int number);

  /// No description provided for @scoreboardPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get scoreboardPause;

  /// No description provided for @scoreboardResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get scoreboardResume;

  /// No description provided for @targetPaletteStandard.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get targetPaletteStandard;

  /// No description provided for @targetPaletteColorBlindFriendly.
  ///
  /// In en, this message translates to:
  /// **'Color-Blind Friendly'**
  String get targetPaletteColorBlindFriendly;

  /// No description provided for @targetPaletteCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get targetPaletteCustom;

  /// No description provided for @targetPaletteNeon.
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get targetPaletteNeon;

  /// No description provided for @targetPaletteOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get targetPaletteOcean;

  /// No description provided for @targetPalettePastel.
  ///
  /// In en, this message translates to:
  /// **'Pastel'**
  String get targetPalettePastel;

  /// No description provided for @targetTypeColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get targetTypeColors;

  /// No description provided for @targetTypeShapes.
  ///
  /// In en, this message translates to:
  /// **'Shapes'**
  String get targetTypeShapes;

  /// No description provided for @targetTypeJewels.
  ///
  /// In en, this message translates to:
  /// **'Jewels'**
  String get targetTypeJewels;

  /// No description provided for @targetTypeFruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get targetTypeFruit;

  /// No description provided for @targetTypeAnimals.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get targetTypeAnimals;
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'en':
      {
        switch (locale.countryCode) {
          case 'AU':
            return StringsEnAu();
          case 'CA':
            return StringsEnCa();
          case 'GB':
            return StringsEnGb();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return StringsEn();
  }

  throw FlutterError(
      'Strings.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
