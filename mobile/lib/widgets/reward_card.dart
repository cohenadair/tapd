import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/widgets/coin_card.dart';

/// The card used for coin rewards, with [icon] beside [title] and
/// [subtitle] (if not null), then [content] and [actions] below them.
class RewardCard extends StatelessWidget {
  /// Buttons are shorter than their tap targets, which adds this much space
  /// below them.
  static const _tapTargetInset = 4.0;

  final Widget icon;
  final Widget title;
  final String? subtitle;

  /// Shown between the header and [actions], if not null.
  final Widget? content;

  final List<Widget> actions;

  const RewardCard({
    required this.icon,
    required this.title,
    this.subtitle,
    this.content,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return CoinCard(
      padding: insetsDefault.copyWith(
        // So the space below the buttons matches the sides.
        bottom:
            actions.isEmpty ? paddingDefault : paddingDefault - _tapTargetInset,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          _buildContent(),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        CoinCardIcon(icon),
        const SizedBox(width: paddingDefault),
        Expanded(child: _buildText(context)),
      ],
    );
  }

  Widget _buildText(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title,
        _buildSubtitle(context),
      ],
    );
  }

  Widget _buildSubtitle(BuildContext context) {
    var subtitle = this.subtitle;
    if (subtitle == null) {
      return const SizedBox();
    }

    return Text(
      subtitle,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }

  Widget _buildContent() {
    var content = this.content;
    if (content == null) {
      return const SizedBox();
    }

    return Padding(
      padding: insetsTopDefault,
      child: content,
    );
  }

  Widget _buildActions() {
    if (actions.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding: insetsTopDefault,
      child: TextButtonTheme(
        data: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: colorPrimaryOnCard),
        ),
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: paddingSmall,
          runSpacing: paddingSmall,
          children: actions,
        ),
      ),
    );
  }
}
