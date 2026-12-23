import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/utils/log.dart';
import 'package:adair_flutter_lib/utils/page.dart';
import 'package:adair_flutter_lib/widgets/app_version.dart';
import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:adair_flutter_lib/wrappers/permission_handler_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/url_launcher_wrapper.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/notification_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/pages/developer_page.dart';
import 'package:mobile/utils/alert_utils.dart';
import 'package:mobile/widgets/preference_switch_tile.dart';

import '../managers/audio_manager.dart';
import '../managers/stats_manager.dart';
import '../widgets/audio_close_button.dart';
import '../widgets/content_column.dart';

class SettingsPage extends StatelessWidget {
  static const _urlFontLicense = "https://tapd.ca/font-license.txt";
  static const _urlAudioLicense = "https://www.zapsplat.com";
  static const _urlSoundEffectLicense = "https://pixabay.com";
  static const _urlPrivacyPolicy = "https://tapd.ca/privacy.html";

  static const _log = Log("SettingsPage");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AudioCloseButton(),
        title: Text(Strings.of(context).settingsTitle),
      ),
      // Only the sides are inset: the list scrolls under the bottom inset, and
      // pads its end above it.
      body: SafeArea(
        bottom: false,
        child: ContentColumn(
          child: ListView(
            children: [
              _buildMusic(context),
              _buildSoundEffects(context),
              _buildFps(context),
              _buildDailyRewardReminders(context),
              _buildDataReset(context),
              const Divider(color: Colors.white10),
              _buildLink(
                  Strings.of(context).settingsFontLicense, _urlFontLicense),
              _buildLink(
                  Strings.of(context).settingsAudioLicense, _urlAudioLicense),
              _buildLink(Strings.of(context).settingsSoundEffectLicense,
                  _urlSoundEffectLicense),
              const Divider(color: Colors.white10),
              _buildLink(
                  Strings.of(context).settingsPrivacy, _urlPrivacyPolicy),
              const _RestorePurchasesTile(),
              const _VersionTile(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMusic(BuildContext context) {
    return PreferenceSwitchTile(
      label: Strings.of(context).settingsMusic,
      value: () => PreferenceManager.get.isMusicOn,
      setValue: (value) => PreferenceManager.get.isMusicOn = value,
    );
  }

  Widget _buildSoundEffects(BuildContext context) {
    return PreferenceSwitchTile(
      label: Strings.of(context).settingsSoundEffects,
      value: () => PreferenceManager.get.isSoundOn,
      setValue: (value) => PreferenceManager.get.isSoundOn = value,
    );
  }

  Widget _buildFps(BuildContext context) {
    return PreferenceSwitchTile(
      label: Strings.of(context).settingsFps,
      value: () => PreferenceManager.get.isFpsOn,
      setValue: (value) => PreferenceManager.get.isFpsOn = value,
    );
  }

  Widget _buildDailyRewardReminders(BuildContext context) {
    return PreferenceSwitchTile(
      label: Strings.of(context).dailyRewardRemindersTitle,
      value: () => PreferenceManager.get.isDailyRewardRemindersOn ?? false,
      setValue: (value) => _setDailyRewardReminders(context, value),
    );
  }

  /// If permission isn't granted, the system won't ask again, so the player
  /// is told why, and sent to the app's settings to turn it on.
  Future<void> _setDailyRewardReminders(BuildContext context, bool isOn) async {
    var strings = Strings.of(context);
    var isGranted =
        await NotificationManager.get.setDailyRewardRemindersOn(isOn, strings);
    if (!isOn || isGranted || !context.mounted) {
      return;
    }

    showContinueDialog(
      context,
      strings.dailyRewardRemindersDialogTitle,
      strings.dailyRewardRemindersDeniedMessage,
      continueLabel: strings.openSettings,
      onDismissed: PermissionHandlerWrapper.get.openSettings,
    );
  }

  Widget _buildDataReset(BuildContext context) {
    return ListTile(
      title: Text(
        Strings.of(context).settingsResetTitle,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
      onTap: () => showContinueDialog(
        context,
        Strings.of(context).settingsResetTitle,
        Strings.of(context).settingsResetMessage,
        continueLabel: Strings.of(context).targetAppearanceReset,
        onDismissed: () => StatsManager.get.reset(),
      ),
    );
  }

  Widget _buildLink(String label, String url) {
    return ListTile(
      title: Text(label),
      contentPadding: insetsHorizontalDefault,
      trailing: const Icon(Icons.open_in_new),
      onTap: AudioManager.get.onButtonPressed(() => _launch(url)),
    );
  }

  /// Opens [url] in the in-app browser. On iOS, a page that fails to load
  /// (e.g. offline) throws, but the browser stays open on its own error
  /// page, where the user can retry, so there's nothing more to show here.
  Future<void> _launch(String url) async {
    try {
      await UrlLauncherWrapper.get.launch(url);
    } on PlatformException catch (e) {
      _log.d("Error launching $url: ${e.message}");
    }
  }
}

class _RestorePurchasesTile extends StatefulWidget {
  const _RestorePurchasesTile();

  @override
  State<_RestorePurchasesTile> createState() => _RestorePurchasesTileState();
}

class _RestorePurchasesTileState extends State<_RestorePurchasesTile> {
  var _isRestoring = false;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(Strings.of(context).settingsRestorePurchases),
      contentPadding: insetsHorizontalDefault,
      trailing: Loading.minimized(isShowing: _isRestoring),
      onTap: _isRestoring ? null : AudioManager.get.onButtonPressed(_restore),
    );
  }

  Future<void> _restore() async {
    if (_isRestoring) {
      return;
    }

    setState(() => _isRestoring = true);

    final result = await PurchasesManager.get.restorePurchases();
    if (!mounted) {
      return;
    }

    setState(() => _isRestoring = false);

    showInfoDialog(
      context,
      Strings.of(context).settingsRestorePurchases,
      _message(result),
    );
  }

  String _message(RestorePurchasesResult result) {
    switch (result) {
      case RestorePurchasesResult.success:
        return Strings.of(context).settingsRestorePurchasesSuccess;
      case RestorePurchasesResult.none:
        return Strings.of(context).settingsRestorePurchasesNone;
      case RestorePurchasesResult.pending:
        return Strings.of(context).purchasePending;
      case RestorePurchasesResult.error:
        return Strings.of(context).settingsRestorePurchasesError;
    }
  }
}

/// Shows the app version. Tapping it [_developerTapCount] times in quick
/// succession opens the developer menu, for users granted access to it.
class _VersionTile extends StatefulWidget {
  const _VersionTile();

  @override
  State<_VersionTile> createState() => _VersionTileState();
}

class _VersionTileState extends State<_VersionTile> {
  static const _developerTapCount = 10;

  /// The longest pause between taps that are counted together.
  static const _maxTapInterval = Duration(seconds: 1);

  var _tapCount = 0;
  var _lastTapTimestamp = 0;
  var _isCheckingAccess = false;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(Strings.of(context).settingsVersion),
      contentPadding: insetsHorizontalDefault,
      trailing: AppVersion(style: Theme.of(context).textTheme.bodyLarge),
      // No sound or haptics, so the taps don't hint at anything hidden.
      enableFeedback: false,
      onTap: _onTap,
    );
  }

  Future<void> _onTap() async {
    var now = TimeManager.get.currentTimestamp;
    var isQuick = now - _lastTapTimestamp <= _maxTapInterval.inMilliseconds;
    _tapCount = isQuick ? _tapCount + 1 : 1;
    _lastTapTimestamp = now;

    if (_tapCount < _developerTapCount || _isCheckingAccess) {
      return;
    }

    _tapCount = 0;
    _isCheckingAccess = true;
    var isDeveloper = await PurchasesManager.get.checkDeveloperAccess();
    _isCheckingAccess = false;

    if (isDeveloper && mounted) {
      push(context, const DeveloperPage());
    }
  }
}
