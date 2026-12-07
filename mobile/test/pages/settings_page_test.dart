import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/pages/developer_page.dart';
import 'package:mobile/pages/settings_page.dart';
import 'package:mobile/target_type.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers();
    when(managers.urlLauncherWrapper.launch(any))
        .thenAnswer((_) => Future.value(true));

    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.normal);
    when(managers.preferenceManager.colorIndex).thenReturn(null);
    when(managers.preferenceManager.isMusicOn).thenReturn(false);
    when(managers.preferenceManager.isSoundOn).thenReturn(false);
    when(managers.preferenceManager.isFpsOn).thenReturn(false);
  });

  // A tall view so every settings row is built.
  Future<void> pumpSettings(WidgetTester tester, {Widget? wrapper}) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(800, 2000);
    await pumpContext(tester, (_) => wrapper ?? SettingsPage());
  }

  // Taps the version row [count] times, [interval] apart.
  Future<void> tapVersion(
    WidgetTester tester,
    int count, {
    Duration interval = const Duration(milliseconds: 100),
  }) async {
    var now = DateTime(2026);
    when(managers.timeManager.currentTimestamp).thenAnswer((_) {
      now = now.add(interval);
      return now.millisecondsSinceEpoch;
    });
    for (var i = 0; i < count; i++) {
      await tester.tap(find.text("Version"));
    }
    await tester.pumpAndSettle();
  }

  testWidgets("Ten quick version taps open the developer menu", (tester) async {
    when(managers.purchasesManager.checkDeveloperAccess())
        .thenAnswer((_) => Future.value(true));
    await pumpSettings(tester);
    await tapVersion(tester, 10);
    expect(find.byType(DeveloperPage), findsOneWidget);
  });

  testWidgets("Developer menu stays closed without access", (tester) async {
    when(managers.purchasesManager.checkDeveloperAccess())
        .thenAnswer((_) => Future.value(false));
    await pumpSettings(tester);
    await tapVersion(tester, 10);
    expect(find.byType(DeveloperPage), findsNothing);
  });

  testWidgets("Nine version taps don't check for access", (tester) async {
    await pumpSettings(tester);
    await tapVersion(tester, 9);
    verifyNever(managers.purchasesManager.checkDeveloperAccess());
  });

  testWidgets("Slow version taps don't check for access", (tester) async {
    await pumpSettings(tester);
    await tapVersion(tester, 10, interval: const Duration(seconds: 2));
    verifyNever(managers.purchasesManager.checkDeveloperAccess());
  });

  testWidgets("Taps during an access check don't start another",
      (tester) async {
    var access = Completer<bool>();
    when(managers.purchasesManager.checkDeveloperAccess())
        .thenAnswer((_) => access.future);
    await pumpSettings(tester);
    await tapVersion(tester, 20);
    verify(managers.purchasesManager.checkDeveloperAccess()).called(1);
    access.complete(false);
  });

  testWidgets("Daily reward reminders switch turns them on", (tester) async {
    when(managers.preferenceManager.isDailyRewardRemindersOn).thenReturn(null);
    await pumpSettings(tester);
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.ancestor(
          of: find.text("Daily Reward Reminders"),
          matching: find.byType(ListTile),
        ),
        matching: find.byType(Switch),
      ),
    );
    verify(managers.notificationManager.setDailyRewardRemindersOn(true, any))
        .called(1);
  });

  testWidgets("Font license link opens license", (tester) async {
    await pumpContext(tester, (_) => SettingsPage());
    await tapAndSettle(tester, find.text("Font License"));

    var result = verify(managers.urlLauncherWrapper.launch(captureAny));
    result.called(1);
    expect(
      (result.captured.first as String).contains("font-license.txt"),
      isTrue,
    );
  });

  testWidgets("Music credit link opens ZapSplat", (tester) async {
    await pumpSettings(tester);
    await tester.ensureVisible(find.text("Music by ZapSplat"));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text("Music by ZapSplat"));

    verify(managers.urlLauncherWrapper.launch("https://www.zapsplat.com"))
        .called(1);
  });

  testWidgets("Sound effect credit link opens Pixabay", (tester) async {
    await pumpSettings(tester);
    await tester.ensureVisible(find.text("Sound effects by Pixabay"));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text("Sound effects by Pixabay"));

    verify(managers.urlLauncherWrapper.launch("https://pixabay.com")).called(1);
  });

  testWidgets("Privacy link opens privacy policy", (tester) async {
    await pumpSettings(tester);
    await tapAndSettle(tester, find.text("Privacy Policy"));

    var result = verify(managers.urlLauncherWrapper.launch(captureAny));
    result.called(1);
    expect((result.captured.first as String).contains("privacy.html"), isTrue);
  });

  testWidgets("Link that fails to load doesn't throw", (tester) async {
    when(managers.urlLauncherWrapper.launch(any)).thenThrow(
      PlatformException(code: "Error", message: "Error while launching"),
    );

    await pumpSettings(tester);
    await tapAndSettle(tester, find.text("Privacy Policy"));

    verify(managers.urlLauncherWrapper.launch(any)).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Color selection info dialog is shown", (tester) async {
    await pumpContext(tester, (_) => SettingsPage());
    await tapAndSettle(tester, find.byIcon(Icons.info_outline));
    expect(find.text("Colour"), findsNWidgets(2)); // Settings + dialog

    // Clear dialog.
    await tapAndSettle(tester, find.text("Ok"));
    expect(find.text("Colour"), findsOneWidget); // Settings
  });

  testWidgets("Shape selection is named for shape targets", (tester) async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.shapes);
    await pumpSettings(tester);
    expect(find.text("Colour"), findsNothing);
    await tapAndSettle(tester, find.byIcon(Icons.info_outline));
    expect(find.text("Shape"), findsNWidgets(2)); // Settings + dialog
    expect(find.textContaining("Selecting a shape ensures"), findsOneWidget);
  });

  testWidgets("Choose setting is renamed when the target type changes",
      (tester) async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);
    await pumpSettings(tester);
    expect(find.text("Colour"), findsOneWidget);

    when(managers.preferenceManager.targetType).thenReturn(TargetType.shapes);
    controller.add(PreferenceManager.keyTargetType);
    await tester.pumpAndSettle();
    expect(find.text("Shape"), findsOneWidget);
    expect(find.text("Colour"), findsNothing);
    await controller.close();
  });

  testWidgets("Stats reset dialog is shown", (tester) async {
    await pumpContext(tester, (_) => SettingsPage());
    await tapAndSettle(tester, find.text("Reset Stats"));
    expect(find.text("Reset"), findsOneWidget);

    // Clear dialog.
    when(managers.statsManager.reset()).thenAnswer((_) {});
    await tapAndSettle(tester, find.text("Reset"));
    expect(find.text("Reset"), findsNothing);
    verify(managers.statsManager.reset()).called(1);
  });

  testWidgets("Restore purchases shows success message", (tester) async {
    when(managers.purchasesManager.restorePurchases())
        .thenAnswer((_) => Future.value(RestorePurchasesResult.success));
    await pumpSettings(tester);
    await tapAndSettle(tester, find.text("Restore Purchases"));

    expect(
      find.text("Your purchase was restored. Ads have been removed."),
      findsOneWidget,
    );
  });

  testWidgets("Restore purchases shows none found message", (tester) async {
    when(managers.purchasesManager.restorePurchases())
        .thenAnswer((_) => Future.value(RestorePurchasesResult.none));
    await pumpSettings(tester);
    await tapAndSettle(tester, find.text("Restore Purchases"));

    expect(find.text("No previous purchases were found."), findsOneWidget);
  });

  testWidgets("Restore purchases shows pending message", (tester) async {
    when(managers.purchasesManager.restorePurchases())
        .thenAnswer((_) => Future.value(RestorePurchasesResult.pending));
    await pumpSettings(tester);
    await tapAndSettle(tester, find.text("Restore Purchases"));

    expect(find.textContaining("waiting for approval"), findsOneWidget);
  });

  testWidgets("Restore purchases shows error message", (tester) async {
    when(managers.purchasesManager.restorePurchases())
        .thenAnswer((_) => Future.value(RestorePurchasesResult.error));
    await pumpSettings(tester);
    await tapAndSettle(tester, find.text("Restore Purchases"));

    expect(find.textContaining("Unable to restore purchases."), findsOneWidget);
  });

  testWidgets("Restore purchases is ignored while restoring", (tester) async {
    final completer = Completer<RestorePurchasesResult>();
    when(managers.purchasesManager.restorePurchases())
        .thenAnswer((_) => completer.future);
    await pumpSettings(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.tap(find.text("Restore Purchases"));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.text("Restore Purchases"));
    await tester.pump();
    verify(managers.purchasesManager.restorePurchases()).called(1);

    completer.complete(RestorePurchasesResult.none);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets("Restore purchases doesn't show dialog if closed",
      (tester) async {
    final completer = Completer<RestorePurchasesResult>();
    when(managers.purchasesManager.restorePurchases())
        .thenAnswer((_) => completer.future);
    await pumpSettings(tester,
        wrapper: DisposableTester(child: SettingsPage()));

    await tester.tap(find.text("Restore Purchases"));
    await tester.pump();

    final state =
        tester.firstState<DisposableTesterState>(find.byType(DisposableTester));
    state.removeChild();
    await tester.pumpAndSettle();

    completer.complete(RestorePurchasesResult.success);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets("Tapping a switch row toggles it", (tester) async {
    await pumpSettings(tester);
    await tapAndSettle(tester, find.text("Music"));
    verify(managers.preferenceManager.isMusicOn = true).called(1);
  });

  testWidgets("Show FPS isn't a player setting", (tester) async {
    await pumpSettings(tester);
    expect(find.text("Show FPS"), findsNothing);
  });
}
