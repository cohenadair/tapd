import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/widgets/coin_balance.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers();
    when(managers.coinsManager.balance).thenReturn(120);
  });

  testWidgets("Balance is shown", (tester) async {
    await pumpContext(tester, (_) => const Scaffold(body: CoinBalance()));
    expect(find.text("120"), findsOneWidget);
    expect(find.byType(InkWell).evaluate().single.widget, isA<InkWell>());
    expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
  });

  testWidgets("Tapping calls onTap", (tester) async {
    var tapped = false;
    await pumpContext(
        tester, (_) => Scaffold(body: CoinBalance(onTap: () => tapped = true)));
    await tapAndSettle(tester, find.text("120"));
    expect(tapped, true);
  });

  testWidgets("Balance updates when it changes", (tester) async {
    when(managers.coinsManager.stream).thenAnswer((_) => Stream.value("coins"));
    await pumpContext(tester, (_) => const Scaffold(body: CoinBalance()));
    when(managers.coinsManager.balance).thenReturn(150);
    await tester.pumpAndSettle();
    expect(find.text("150"), findsOneWidget);
  });
}
