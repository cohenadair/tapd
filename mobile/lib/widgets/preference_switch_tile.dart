import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';

import '../managers/audio_manager.dart';
import '../managers/preference_manager.dart';

/// A row with a switch for a preference. Tapping anywhere on the row toggles
/// it.
class PreferenceSwitchTile extends StatelessWidget {
  final String label;

  /// Reads the preference, again whenever any preference changes.
  final bool Function() value;

  final void Function(bool) setValue;

  const PreferenceSwitchTile({
    required this.label,
    required this.value,
    required this.setValue,
  });

  @override
  Widget build(BuildContext context) {
    // The stream only signals changes and has no initial value, which
    // AsyncBuilder would show as loading.
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) => SwitchListTile(
        contentPadding: insetsHorizontalDefault,
        title: Text(label),
        value: value(),
        onChanged: (value) =>
            AudioManager.get.onButtonPressed(() => setValue(value))(),
      ),
    );
  }
}
