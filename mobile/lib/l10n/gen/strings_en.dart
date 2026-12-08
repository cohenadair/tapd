// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get error => 'Error';

  @override
  String get errorNetwork =>
      'No internet connection. Please check your connection and try again.';

  @override
  String get ok => 'Ok';

  @override
  String get none => 'None';

  @override
  String get continueLabel => 'Continue';

  @override
  String get cancel => 'Cancel';

  @override
  String get next => 'Next';

  @override
  String get gameTitle => 'Tapd';

  @override
  String get menuMainPlay => 'Play';

  @override
  String get menuGameOverTitle => 'Game Over';

  @override
  String get menuGameOverPlayAgain => 'Play Again';

  @override
  String get menuRemoveAdsTitle => 'Upgrade';

  @override
  String get menuRemoveAdsNoAds => 'No ads';

  @override
  String menuRemoveAdsGameCoins(String bonus) {
    return '$bonus game coins';
  }

  @override
  String menuRemoveAdsDailyReward(String bonus) {
    return '$bonus daily reward';
  }

  @override
  String menuRemoveAdsMultiplier(int count) {
    return '${count}x';
  }

  @override
  String get menuRemoveAdsOneTime => 'One-time purchase';

  @override
  String get menuRemoveAdsBuy => 'Buy';

  @override
  String get menuRemoveAdsError =>
      'Unable to load the purchase. Please check your connection and try again.';

  @override
  String get menuRemoveAdsPurchaseError =>
      'Unable to complete the purchase. Please check your connection and try again.';

  @override
  String get purchasePending =>
      'Your purchase is waiting for approval. Ads will be removed the next time you open Tapd after it\'s approved.';

  @override
  String get menuFeedback => 'Send Feedback';

  @override
  String get menuDifficulty => 'Difficulty';

  @override
  String get menuHighScore => 'High Score';

  @override
  String menuGamesInDifficulty(String difficulty) {
    return 'Games ($difficulty)';
  }

  @override
  String get menuAllGames => 'All Games';

  @override
  String get menuTargets => 'Targets';

  @override
  String get menuShare => 'Share Score';

  @override
  String menuShareText(int score, String difficulty) {
    return 'I scored $score on $difficulty in Tapd! Can you beat me? https://tapd.ca';
  }

  @override
  String menuBestGap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count away from your best',
      one: 'Just 1 away from your best!',
    );
    return '$_temp0';
  }

  @override
  String get menuNewBest => 'New best!';

  @override
  String get menuTiedBest => 'You tied your best!';

  @override
  String coinsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count coins',
      one: '+1 coin',
    );
    return '$_temp0';
  }

  @override
  String get coinsDoubleWithAd => 'Double It';

  @override
  String get coinsDoubleMessage => 'Watch a short ad to double them.';

  @override
  String get coinsDoubled => 'Doubled!';

  @override
  String get coinsAdFreeBonus => 'Ad-free double coins';

  @override
  String get coinsAdUnavailable =>
      'No ad is available right now. Please try again later.';

  @override
  String coinsBalanceLabel(int count) {
    return '$count coins';
  }

  @override
  String dailyRewardTitle(int day) {
    return 'Daily Reward · Day $day';
  }

  @override
  String get dailyRewardClaim => 'Claim';

  @override
  String get dailyRewardClaimWithAd => 'Claim x5';

  @override
  String dailyRewardClaimed(int count) {
    return 'Come back tomorrow for +$count';
  }

  @override
  String get dailyRewardRemindersTitle => 'Daily Reward Reminders';

  @override
  String get dailyRewardRemindersDialogTitle => 'Reminders';

  @override
  String get dailyRewardRemindersMessage =>
      'Get a reminder when your next daily reward is ready, so you never lose your streak.';

  @override
  String get dailyRewardRemindersAccept => 'Remind Me';

  @override
  String get dailyRewardRemindersDecline => 'Not Now';

  @override
  String get notificationDailyRewardTitle => 'Your daily reward is ready!';

  @override
  String notificationDailyRewardBody(int count) {
    return 'Claim +$count coins and keep your streak going.';
  }

  @override
  String get notificationChannelDailyReward => 'Daily rewards';

  @override
  String unlockTitle(String name) {
    return 'Unlock $name?';
  }

  @override
  String unlockPaletteMessage(int price) {
    return 'Spend $price coins to unlock this palette.';
  }

  @override
  String unlockTargetTypeMessage(int price) {
    return 'Spend $price coins to unlock these targets.';
  }

  @override
  String get unlockNotEnoughTitle => 'Not Enough Coins';

  @override
  String unlockNotEnoughMessage(int count) {
    return 'You need $count more coins. Earn coins by playing, and from your daily reward. Harder difficulties earn more!';
  }

  @override
  String get popupNice => 'Nice!';

  @override
  String get popupGreat => 'Great!';

  @override
  String get popupAwesome => 'Awesome!';

  @override
  String get popupAmazing => 'Amazing!';

  @override
  String get popupUnstoppable => 'Unstoppable!';

  @override
  String get popupLegendary => 'Legendary!';

  @override
  String get popupNewBest => 'New Best!';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsChooseColorTitle => 'Color';

  @override
  String get settingsChooseColorMessage =>
      'Selecting a color ensures the same target color is always used in the game. If none is selected, a random color is used. This option is only available in the Very Easy difficulty.';

  @override
  String get settingsChooseShapeTitle => 'Shape';

  @override
  String get settingsChooseJewelTitle => 'Jewel';

  @override
  String get settingsChooseJewelMessage =>
      'Selecting a jewel ensures the same target jewel is always used in the game. If none is selected, a random jewel is used. This option is only available in the Very Easy difficulty.';

  @override
  String get settingsChooseFruitTitle => 'Fruit';

  @override
  String get settingsChooseFruitMessage =>
      'Selecting a fruit ensures the same target fruit is always used in the game. If none is selected, a random fruit is used. This option is only available in the Very Easy difficulty.';

  @override
  String get settingsChooseAnimalTitle => 'Animal';

  @override
  String get settingsChooseAnimalMessage =>
      'Selecting an animal ensures the same target animal is always used in the game. If none is selected, a random animal is used. This option is only available in the Very Easy difficulty.';

  @override
  String get settingsChooseShapeMessage =>
      'Selecting a shape ensures the same target shape is always used in the game. If none is selected, a random shape is used. This option is only available in the Very Easy difficulty.';

  @override
  String get settingsMusic => 'Music';

  @override
  String get settingsSoundEffects => 'Sound Effects';

  @override
  String get settingsFps => 'Show FPS';

  @override
  String get settingsFontLicense => 'Font License';

  @override
  String get settingsAudioLicense => 'Music by ZapSplat';

  @override
  String get settingsSoundEffectLicense => 'Sound effects by Pixabay';

  @override
  String get settingsPrivacy => 'Privacy Policy';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsRestorePurchases => 'Restore Purchases';

  @override
  String get settingsRestorePurchasesSuccess =>
      'Your purchase was restored. Ads have been removed.';

  @override
  String get settingsRestorePurchasesNone =>
      'No previous purchases were found.';

  @override
  String get settingsRestorePurchasesError =>
      'Unable to restore purchases. Please ensure your device is connected to the internet and try again.';

  @override
  String get settingsResetTitle => 'Reset Stats';

  @override
  String get settingsResetMessage =>
      'Games played and high scores for all difficulties will be reset to 0. This cannot be undone.';

  @override
  String get developerTitle => 'Developer';

  @override
  String get developerRewardInterval => 'Reward Interval';

  @override
  String get developerRewardIntervalDaily => 'Daily';

  @override
  String developerRewardIntervalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String developerAddCoins(int amount) {
    return 'Add $amount Coins';
  }

  @override
  String get developerResetTitle => 'Reset Coins and Unlocks';

  @override
  String get developerResetMessage =>
      'Coins will be set to 0, and everything bought with them will be locked again.';

  @override
  String get continueOfferTitle => 'Continue?';

  @override
  String get continueOfferMessage =>
      'Watch a short ad to pick up right where you left off.';

  @override
  String get continueOfferMessageNoAd => 'Pick up right where you left off.';

  @override
  String get continueOfferWatchAd => 'Watch Short Ad';

  @override
  String get continueOfferDecline => 'No Thanks';

  @override
  String get continueCountdownTitle => 'Get Ready!';

  @override
  String get difficultyVeryEasy => 'Very Easy';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyNormal => 'Normal';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyExpert => 'Expert';

  @override
  String get feedbackPageTitle => 'Email Support';

  @override
  String get feedbackPageName => 'Name';

  @override
  String get feedbackPageEmail => 'Email';

  @override
  String get feedbackPageMessage => 'Message';

  @override
  String get feedbackPageRequired => 'Required';

  @override
  String get feedbackPageInvalidEmail => 'Invalid email format';

  @override
  String get feedbackPageConfirmationTitle => 'Sent';

  @override
  String get feedbackPageConfirmationMessage =>
      'Message successfully sent. Please allow 1-2 business days for a reply.';

  @override
  String get feedbackPageRequiredFields =>
      'Please fix all form errors before sending your feedback.';

  @override
  String get feedbackPageErrorSending =>
      'Error sending feedback. Please try again later, or email %s directly.';

  @override
  String get newHighScorePageTitle => 'New High Score';

  @override
  String newHighScorePageOldBest(int score) {
    return 'Old best: $score';
  }

  @override
  String get newHighScorePageShare => 'Share';

  @override
  String get shareImageChallenge => 'Can you beat me?';

  @override
  String get instructionsResume => 'Resume Game';

  @override
  String get instructionsScore =>
      'Your score will increase by 1 each time you tap a correct target.';

  @override
  String get instructionsCurrentTarget =>
      'Watch out! The current target will change throughout the game.';

  @override
  String get instructionsPauseResume =>
      'You can pause and resume the game at any time.';

  @override
  String get instructionsTargets =>
      'Tap the targets that match the current target as they fall down the screen. Tapping the wrong target, or missing a matching one, ends your run, though you may be offered one chance to continue where you left off.';

  @override
  String get targetsTitle => 'Targets';

  @override
  String get targetAppearancePalette => 'Palette';

  @override
  String get targetColorsTitle => 'Custom Colors';

  @override
  String get targetAppearanceReset => 'Reset';

  @override
  String get targetAppearanceType => 'Type';

  @override
  String targetColorTitle(int number) {
    return 'Color $number';
  }

  @override
  String get targetColorsUseDefaults => 'Use Defaults';

  @override
  String get targetColorsDone => 'Done';

  @override
  String get targetAppearanceResetTitle => 'Reset Targets?';

  @override
  String get targetAppearanceResetMessage =>
      'Targets go back to the default colors, and your custom colors are erased.';

  @override
  String targetChoiceLabel(String choice, int number) {
    return '$choice $number';
  }

  @override
  String targetSwatchTitle(int number) {
    return 'Swatch $number';
  }

  @override
  String get scoreboardPause => 'Pause';

  @override
  String get scoreboardResume => 'Resume';

  @override
  String get targetPaletteStandard => 'Default';

  @override
  String get targetPaletteColorBlindFriendly => 'Color-Blind Friendly';

  @override
  String get targetPaletteCustom => 'Custom';

  @override
  String get targetPaletteNeon => 'Neon';

  @override
  String get targetPaletteOcean => 'Ocean';

  @override
  String get targetPalettePastel => 'Pastel';

  @override
  String get targetTypeColors => 'Colors';

  @override
  String get targetTypeShapes => 'Shapes';

  @override
  String get targetTypeJewels => 'Jewels';

  @override
  String get targetTypeFruit => 'Fruit';

  @override
  String get targetTypeAnimals => 'Animals';
}

/// The translations for English, as used in Australia (`en_AU`).
class StringsEnAu extends StringsEn {
  StringsEnAu() : super('en_AU');

  @override
  String get settingsChooseColorTitle => 'Colour';

  @override
  String get settingsChooseColorMessage =>
      'Selecting a colour ensures the same target colour is always used in the game. If none is selected, a random colour is used. This option is only available in the Very Easy difficulty.';

  @override
  String get targetColorsTitle => 'Custom Colours';

  @override
  String targetColorTitle(int number) {
    return 'Colour $number';
  }

  @override
  String get targetAppearanceResetMessage =>
      'Targets go back to the default colours, and your custom colours are erased.';

  @override
  String get targetPaletteColorBlindFriendly => 'Colour-Blind Friendly';

  @override
  String get targetTypeColors => 'Colours';
}

/// The translations for English, as used in Canada (`en_CA`).
class StringsEnCa extends StringsEn {
  StringsEnCa() : super('en_CA');

  @override
  String get settingsChooseColorTitle => 'Colour';

  @override
  String get settingsChooseColorMessage =>
      'Selecting a colour ensures the same target colour is always used in the game. If none is selected, a random colour is used. This option is only available in the Very Easy difficulty.';

  @override
  String get targetColorsTitle => 'Custom Colours';

  @override
  String targetColorTitle(int number) {
    return 'Colour $number';
  }

  @override
  String get targetAppearanceResetMessage =>
      'Targets go back to the default colours, and your custom colours are erased.';

  @override
  String get targetPaletteColorBlindFriendly => 'Colour-Blind Friendly';

  @override
  String get targetTypeColors => 'Colours';
}

/// The translations for English, as used in the United Kingdom (`en_GB`).
class StringsEnGb extends StringsEn {
  StringsEnGb() : super('en_GB');

  @override
  String get settingsChooseColorTitle => 'Colour';

  @override
  String get settingsChooseColorMessage =>
      'Selecting a colour ensures the same target colour is always used in the game. If none is selected, a random colour is used. This option is only available in the Very Easy difficulty.';

  @override
  String get targetColorsTitle => 'Custom Colours';

  @override
  String targetColorTitle(int number) {
    return 'Colour $number';
  }

  @override
  String get targetAppearanceResetMessage =>
      'Targets go back to the default colours, and your custom colours are erased.';

  @override
  String get targetPaletteColorBlindFriendly => 'Colour-Blind Friendly';

  @override
  String get targetTypeColors => 'Colours';
}
