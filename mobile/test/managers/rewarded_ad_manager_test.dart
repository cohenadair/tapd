import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:mobile/managers/rewarded_ad_manager.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';

void main() {
  late StubbedManagers managers;
  late MockRewardedAd ad;
  late int unavailableCount;

  setUp(() {
    managers = StubbedManagers();
    when(managers.platformWrapper.isDebug).thenReturn(true);
    when(managers.platformWrapper.isAndroid).thenReturn(true);

    ad = MockRewardedAd();
    when(ad.dispose()).thenAnswer((_) => Future.value());
    when(ad.show(onUserEarnedReward: anyNamed("onUserEarnedReward")))
        .thenAnswer((_) => Future.value());
    unavailableCount = 0;
  });

  RewardedAdRequest request() => RewardedAdRequest(
        onClosed: (_) {},
        onUnavailable: () => unavailableCount++,
      );

  VerificationResult verifyLoad() => verify(managers.rewardedAdWrapper.load(
        adUnitId: anyNamed("adUnitId"),
        request: anyNamed("request"),
        rewardedAdLoadCallback: captureAnyNamed("rewardedAdLoadCallback"),
      ));

  RewardedAdLoadCallback loadCallback() =>
      verifyLoad().captured.last as RewardedAdLoadCallback;

  test("Preloading while loading doesn't load again", () {
    RewardedAdManager.get.preload();
    RewardedAdManager.get.preload();
    verifyLoad().called(1);
  });

  test("A loaded ad isn't loaded again", () {
    RewardedAdManager.get.preload();
    loadCallback().onAdLoaded(ad);
    RewardedAdManager.get.preload();
    verifyNever(managers.rewardedAdWrapper.load(
      adUnitId: anyNamed("adUnitId"),
      request: anyNamed("request"),
      rewardedAdLoadCallback: anyNamed("rewardedAdLoadCallback"),
    ));
  });

  test("An expired ad is replaced", () {
    RewardedAdManager.get.preload();
    loadCallback().onAdLoaded(ad);
    when(managers.timeManager.currentTimestamp)
        .thenReturn(const Duration(hours: 1).inMilliseconds);

    RewardedAdManager.get.preload();

    verify(ad.dispose()).called(1);
    verifyLoad().called(1);
  });

  test("A failed load is reported right away, then retried", () {
    RewardedAdManager.get.preload();
    loadCallback().onAdFailedToLoad(LoadAdError(1, "", "", null));

    RewardedAdManager.get.show(request());

    expect(unavailableCount, 1);
    verifyLoad().called(1);
  });

  test("Cancelling another request keeps the waiting one", () {
    RewardedAdManager.get.show(request());
    RewardedAdManager.get.cancel(request());
    loadCallback().onAdLoaded(ad);

    verify(ad.show(onUserEarnedReward: anyNamed("onUserEarnedReward")))
        .called(1);
  });
}
