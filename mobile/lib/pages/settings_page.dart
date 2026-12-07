import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:adair_flutter_lib/wrappers/url_launcher_wrapper.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/notification_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/pages/developer_page.dart';
import 'package:mobile/utils/alert_utils.dart';
import 'package:mobile/utils/page_utils.dart';
import 'package:mobile/widgets/color_picker.dart';
import 'package:mobile/widgets/preference_switch_tile.dart';
import 'package:mobile/widgets/target_appearance_builder.dart';
import 'package:mobile/wrappers/package_info_wrapper.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../managers/audio_manager.dart';
import '../log.dart';
import '../managers/stats_manager.dart';
import '../widgets/audio_close_button.dart';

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
        child: ListView(
          children: [
            _buildColorSelection(context),
            _buildMusic(context),
            _buildSoundEffects(context),
            _buildDailyRewardReminders(context),
            _buildDataReset(context),
            const Divider(color: Colors.white10),
            _buildFontLicense(context),
            _buildAudioLicense(context),
            _buildSoundEffectLicense(context),
            const Divider(color: Colors.white10),
            _buildPrivacy(context),
            const _RestorePurchasesTile(),
            const _VersionTile(),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSelection(BuildContext context) {
    // Named after the current target type, so it changes with it.
    return TargetAppearanceBuilder(
      builder: (context) {
        var type = PreferenceManager.get.targetType;
        return ListTile(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(type.chooseTitle(context)),
              IconButton(
                icon: const Icon(Icons.info_outline),
                onPressed: AudioManager.get.onButtonPressed(
                  () => showInfoDialog(
                    context,
                    type.chooseTitle(context),
                    type.chooseMessage(context),
                  ),
                ),
              ),
            ],
          ),
          contentPadding: insetsHorizontalDefault,
          // Under the title, where there's room for full size tap areas.
          subtitle: ColorPicker(),
        );
      },
    );
  }

  Widget _buildMusic(BuildContext context) {
    return _buildPreferenceSwitch(
      context,
      label: Strings.of(context).settingsMusic,
      value: () => PreferenceManager.get.isMusicOn,
      setValue: (value) => PreferenceManager.get.isMusicOn = value,
    );
  }

  Widget _buildSoundEffects(BuildContext context) {
    return _buildPreferenceSwitch(
      context,
      label: Strings.of(context).settingsSoundEffects,
      value: () => PreferenceManager.get.isSoundOn,
      setValue: (value) => PreferenceManager.get.isSoundOn = value,
    );
  }

  Widget _buildDailyRewardReminders(BuildContext context) {
    return _buildPreferenceSwitch(
      context,
      label: Strings.of(context).dailyRewardRemindersTitle,
      value: () => PreferenceManager.get.isDailyRewardRemindersOn ?? false,
      setValue: (value) => NotificationManager.get
          .setDailyRewardRemindersOn(value, Strings.of(context)),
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

  Widget _buildPreferenceSwitch(
    BuildContext context, {
    required String label,
    required bool Function() value,
    required void Function(bool) setValue,
  }) {
    return PreferenceSwitchTile(
      label: label,
      value: value,
      setValue: setValue,
    );
  }

  Widget _buildFontLicense(BuildContext context) {
    return ListTile(
      title: Text(Strings.of(context).settingsFontLicense),
      contentPadding: insetsHorizontalDefault,
      trailing: const Icon(Icons.open_in_new),
      onTap: AudioManager.get.onButtonPressed(() => _launch(_urlFontLicense)),
    );
  }

  Widget _buildAudioLicense(BuildContext context) {
    return ListTile(
      title: Text(Strings.of(context).settingsAudioLicense),
      contentPadding: insetsHorizontalDefault,
      trailing: const Icon(Icons.open_in_new),
      onTap: AudioManager.get.onButtonPressed(() => _launch(_urlAudioLicense)),
    );
  }

  Widget _buildSoundEffectLicense(BuildContext context) {
    return ListTile(
      title: Text(Strings.of(context).settingsSoundEffectLicense),
      contentPadding: insetsHorizontalDefault,
      trailing: const Icon(Icons.open_in_new),
      onTap: AudioManager.get
          .onButtonPressed(() => _launch(_urlSoundEffectLicense)),
    );
  }

  Widget _buildPrivacy(BuildContext context) {
    return ListTile(
      title: Text(Strings.of(context).settingsPrivacy),
      contentPadding: insetsHorizontalDefault,
      trailing: const Icon(Icons.open_in_new),
      onTap: AudioManager.get.onButtonPressed(() => _launch(_urlPrivacyPolicy)),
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
      trailing: FutureBuilder<PackageInfo>(
        future: PackageInfoWrapper.get.fromPlatform(),
        builder: (context, snapshot) => Text(
          snapshot.hasData
              ? "${snapshot.data!.version} (${snapshot.data!.buildNumber})"
              : "",
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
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
