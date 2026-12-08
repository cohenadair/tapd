import 'dart:async';

import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/daily_reward_manager.dart';
import 'package:mobile/managers/notification_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/utils/alert_utils.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/utils/text_utils.dart';
import 'package:mobile/widgets/reward_card.dart';
import 'package:mobile/widgets/rewarded_ad_button.dart';

/// Offers today's [DailyRewardManager] reward, which players who haven't
/// purchased "Remove Ads" can multiply by watching an ad. Once claimed, it
/// shows tomorrow's reward instead.
///
/// A strip of the streak's days shows which are claimed, so players can see
/// what they'd lose by missing a day.
class DailyRewardCard extends StatefulWidget {
  const DailyRewardCard();

  @override
  State<DailyRewardCard> createState() => _DailyRewardCardState();
}

class _DailyRewardCardState extends State<DailyRewardCard> {
  /// How often the card checks for a new reward while a developer's reward
  /// interval is set, so it appears without leaving the menu.
  static const _intervalRefresh = Duration(seconds: 1);

  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    if (PreferenceManager.get.rewardIntervalMinutes != null) {
      _refreshTimer = Timer.periodic(_intervalRefresh, (_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Both streams only emit on change, so a plain StreamBuilder builds from
    // the current state before the first change.
    return StreamBuilder(
      stream: DailyRewardManager.get.stream,
      builder: (context, _) => StreamBuilder(
        stream: PurchasesManager.get.stream,
        builder: (context, _) => _buildCard(),
      ),
    );
  }

  Widget _buildCard() {
    var manager = DailyRewardManager.get;
    var isAvailable = manager.isAvailable;
    return RewardCard(
      icon: const Icon(Icons.card_giftcard),
      title: TitleMediumBoldText(
          Strings.of(context).dailyRewardTitle(manager.streakDay)),
      subtitle: isAvailable
          ? Strings.of(context)
              .coinsEarned(manager.coinsForStreakDay(manager.streakDay))
          : Strings.of(context).dailyRewardClaimed(
              manager.coinsForStreakDay(manager.nextStreakDay)),
      content: _buildStreak(),
      actions: isAvailable ? _buildActions() : const [],
    );
  }

  Widget _buildStreak() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(DailyRewardManager.maxStreakDay, (i) {
        var day = i + 1;
        return _StreakDay(day: day, state: _streakDayState(day));
      }),
    );
  }

  _StreakDayState _streakDayState(int day) {
    var manager = DailyRewardManager.get;
    if (day > manager.streakDay) {
      return _StreakDayState.upcoming;
    }
    if (day == manager.streakDay && manager.isAvailable) {
      return _StreakDayState.today;
    }
    return _StreakDayState.claimed;
  }

  /// Claiming is the main button, unless multiplying the reward is offered.
  List<Widget> _buildActions() {
    // Claiming plays a fanfare in place of the button's tap.
    void onClaim() => _claim(1);
    var claim = Text(Strings.of(context).dailyRewardClaim);

    if (PurchasesManager.get.hasRemovedAds) {
      return [FilledButton(onPressed: onClaim, child: claim)];
    }

    return [
      TextButton(onPressed: onClaim, child: claim),
      RewardedAdButton(
        label: Strings.of(context).dailyRewardClaimWithAd,
        onRewarded: () => _claim(DailyRewardManager.bonusMultiplier),
      ),
    ];
  }

  void _claim(int multiplier) {
    var coins = DailyRewardManager.get.claim(multiplier: multiplier);
    if (coins <= 0) {
      return;
    }
    AudioManager.get.playReward();
    AnalyticsWrapper.get.logEvent(
      name: "daily_reward_claimed",
      parameters: {
        "streak_day": DailyRewardManager.get.streakDay,
        "multiplier": multiplier,
      },
    );
    _remindOfNextReward();
  }

  /// Reminds the player when tomorrow's reward is ready. The first time a
  /// reward is claimed, asks whether they want to be reminded.
  void _remindOfNextReward() {
    if (!mounted) {
      return;
    }

    var strings = Strings.of(context);
    if (PreferenceManager.get.isDailyRewardRemindersOn != null) {
      NotificationManager.get.updateDailyRewardReminder(strings);
      return;
    }

    showContinueDialog(
      context,
      strings.dailyRewardRemindersDialogTitle,
      strings.dailyRewardRemindersMessage,
      continueLabel: strings.dailyRewardRemindersAccept,
      cancelLabel: strings.dailyRewardRemindersDecline,
      onDismissed: () =>
          NotificationManager.get.setDailyRewardRemindersOn(true, strings),
      onCancelled: () => PreferenceManager.get.isDailyRewardRemindersOn = false,
    );
  }
}

enum _StreakDayState { claimed, today, upcoming }

/// One day of the streak: a check once claimed, outlined if it's today's,
/// otherwise its number. The last day, the biggest reward, shows a gift.
class _StreakDay extends StatelessWidget {
  static const _size = 30.0;
  static const _borderWidth = 2.0;
  static const _upcomingColor = Color(0xFF555555);

  final int day;
  final _StreakDayState state;

  const _StreakDay({
    required this.day,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (state) {
          _StreakDayState.claimed => colorCoin,
          _StreakDayState.today => null,
          _StreakDayState.upcoming => _upcomingColor,
        },
        border: state == _StreakDayState.today
            ? Border.all(color: colorCoin, width: _borderWidth)
            : null,
      ),
      child: _buildLabel(context),
    );
  }

  Widget _buildLabel(BuildContext context) {
    if (state == _StreakDayState.claimed) {
      return const Icon(
        Icons.check,
        size: iconSizeMedium,
        color: colorOnCoin,
      );
    }

    if (day == DailyRewardManager.maxStreakDay) {
      return const Icon(
        Icons.card_giftcard,
        size: iconSizeMedium,
        color: colorCoin,
      );
    }

    // Shrunk to fit the circle with large text.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        day.toString(),
        maxLines: 1,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: state == _StreakDayState.today
                  ? colorCoin
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
