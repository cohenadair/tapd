import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/widgets/rewarded_ad_button.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;
  late MockRewardedAd ad;
  late int rewardCount;

  setUp(() {
    managers = StubbedManagers();
    when(managers.platformWrapper.isDebug).thenReturn(true);
    when(managers.platformWrapper.isAndroid).thenReturn(true);

    ad = MockRewardedAd();
    when(ad.dispose()).thenAnswer((_) => Future.value());
    when(ad.show(onUserEarnedReward: anyNamed("onUserEarnedReward")))
        .thenAnswer((_) => Future.value());

    rewardCount = 0;
  });

  Future<void> pumpButton(WidgetTester tester) async {
    await pumpContext(
      tester,
      (_) => Scaffold(
        body: RewardedAdButton(
          label: "Watch",
          onRewarded: () => rewardCount++,
        ),
      ),
    );
  }

  RewardedAdLoadCallback loadCallback() {
    return verify(managers.rewardedAdWrapper.load(
      adUnitId: anyNamed("adUnitId"),
      request: anyNamed("request"),
      rewardedAdLoadCallback: captureAnyNamed("rewardedAdLoadCallback"),
    )).captured.last as RewardedAdLoadCallback;
  }

  FullScreenContentCallback<RewardedAd> contentCallback() {
    return verify(ad.fullScreenContentCallback = captureAny).captured.first
        as FullScreenContentCallback<RewardedAd>;
  }

  void earnReward() {
    var onReward = verify(ad.show(
      onUserEarnedReward: captureAnyNamed("onUserEarnedReward"),
    )).captured.first as OnUserEarnedRewardCallback;
    onReward(ad, RewardItem(1, "coins"));
  }

  testWidgets("Ad is preloaded", (tester) async {
    await pumpButton(tester);
    loadCallback();
  });

  testWidgets("Loaded ad is shown when pressed", (tester) async {
    await pumpButton(tester);
    loadCallback().onAdLoaded(ad);
    await tester.tap(find.text("Watch"));
    await tester.pump();

    verify(ad.show(onUserEarnedReward: anyNamed("onUserEarnedReward")))
        .called(1);
    verify(managers.audioManager.pauseMusic()).called(1);
  });

  testWidgets("Ad is shown once loaded if pressed early", (tester) async {
    await pumpButton(tester);
    await tester.tap(find.text("Watch"));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    loadCallback().onAdLoaded(ad);
    verify(ad.show(onUserEarnedReward: anyNamed("onUserEarnedReward")))
        .called(1);
  });

  testWidgets("Reward is given after the ad is closed", (tester) async {
    await pumpButton(tester);
    loadCallback().onAdLoaded(ad);
    await tester.tap(find.text("Watch"));
    await tester.pump();

    earnReward();
    expect(rewardCount, 0);
    contentCallback().onAdDismissedFullScreenContent!(ad);
    await tester.pump();

    expect(rewardCount, 1);
    verify(managers.audioManager.resumeMusic()).called(1);
  });

  testWidgets("No reward if the ad is closed early", (tester) async {
    await pumpButton(tester);
    loadCallback().onAdLoaded(ad);
    await tester.tap(find.text("Watch"));
    await tester.pump();

    contentCallback().onAdDismissedFullScreenContent!(ad);
    await tester.pump();

    expect(rewardCount, 0);
  });

  testWidgets("Error is shown if the ad fails to load", (tester) async {
    await pumpButton(tester);
    loadCallback().onAdFailedToLoad(LoadAdError(1, "", "", null));
    await tester.tap(find.text("Watch"));
    await tester.pump();

    expect(
      find.text("No ad is available right now. Please try again later."),
      findsOneWidget,
    );
  });

  testWidgets("Error is shown if the ad fails while waiting", (tester) async {
    await pumpButton(tester);
    await tester.tap(find.text("Watch"));
    await tester.pump();
    loadCallback().onAdFailedToLoad(LoadAdError(1, "", "", null));
    await tester.pump();

    expect(
      find.text("No ad is available right now. Please try again later."),
      findsOneWidget,
    );
  });

  testWidgets("Error is shown if the ad fails to show", (tester) async {
    await pumpButton(tester);
    loadCallback().onAdLoaded(ad);
    await tester.tap(find.text("Watch"));
    await tester.pump();

    contentCallback().onAdFailedToShowFullScreenContent!(
        ad, AdError(1, "", ""));
    await tester.pump();

    expect(rewardCount, 0);
    expect(
      find.text("No ad is available right now. Please try again later."),
      findsOneWidget,
    );
  });

  testWidgets("Ad loaded after the button is removed isn't shown",
      (tester) async {
    await pumpButton(tester);
    await tester.tap(find.text("Watch"));
    await tester.pump();
    var callback = loadCallback();
    await pumpContext(tester, (_) => const SizedBox());

    callback.onAdLoaded(ad);
    verifyNever(ad.show(onUserEarnedReward: anyNamed("onUserEarnedReward")));
    verifyNever(ad.dispose());
  });

  testWidgets("Music resumes and an ad loads if one fails to show",
      (tester) async {
    await pumpButton(tester);
    loadCallback().onAdLoaded(ad);
    await tester.tap(find.text("Watch"));
    await tester.pump();

    contentCallback().onAdFailedToShowFullScreenContent!(
        ad, AdError(1, "", ""));
    await tester.pump();

    verify(managers.audioManager.resumeMusic()).called(1);
    loadCallback();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets("Only the last button pressed waits for an ad", (tester) async {
    await pumpContext(
      tester,
      (_) => Scaffold(
        body: Column(
          children: [
            RewardedAdButton(label: "One", onRewarded: () {}),
            RewardedAdButton(label: "Two", onRewarded: () {}),
          ],
        ),
      ),
    );
    await tester.tap(find.text("One"));
    await tester.tap(find.text("Two"));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
