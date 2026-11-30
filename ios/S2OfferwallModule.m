#import <React/RCTBridgeModule.h>
#import <React/RCTEventEmitter.h>
#import <React/RCTLog.h>

#import <s2offerwall/s2offerwall-Swift.h>

// MARK: - Module Interface & Protocols

// S2OfferwallModule 인터페이스 정의 및 RCTBridgeModule, RCTEventEmitter 상속
@interface S2OfferwallModule : RCTEventEmitter <RCTBridgeModule, S2OfferwallEventListener, S2OfferwallInitializeListener, S2RewardedAdListener>

@end

// MARK: - Implementation

@implementation S2OfferwallModule {
    BOOL hasListeners;
}

// 모듈 이름을 JavaScript에 노출합니다.
RCT_EXPORT_MODULE();

// MARK: - RCTEventEmitter Overrides

- (NSArray<NSString *> *)supportedEvents {
    return @[@"onInitCompleted", @"onLoginRequested",
             @"onRewardedAdRequested", @"onRewardedAdShow"];
}

- (void)startObserving {
    hasListeners = YES;
    // 이벤트 리스너가 추가될 때 네이티브 리스너를 설정할 수 있습니다.
    [S2Offerwall setEventListener:self];
    [S2Offerwall setRewardedAdListener:self];
}

- (void)stopObserving {
    hasListeners = NO;
    // 이벤트 리스너가 모두 제거되면 네이티브 리스너를 해제할 수 있습니다.
    [S2Offerwall setEventListener:nil];
    [S2Offerwall setRewardedAdListener:nil];
}

// MARK: - Helper to send events

// Swift 코드의 private func sendEvent(_ name: String, body: [String: Any])를 대체
- (void)sendEvent:(NSString *)name body:(NSDictionary *)body {
    if (hasListeners) {
        [self sendEventWithName:name body:body];
    }
}

// MARK: - React Methods (RCT_EXPORT_METHOD)

// initSdk
RCT_EXPORT_METHOD(initSdk:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
    // Swift 코드의 S2Offerwall.setEventListener(self); 는 startObserving에서 처리됩니다.
    
    // Swift 코드: S2Offerwall.initSdk(self)
    // S2OfferwallInitializeListener 구현을 위해 self를 넘깁니다.
    [S2Offerwall initSdk:self]; 
    resolve(nil);
}

// showOfferwall
RCT_EXPORT_METHOD(showOfferwall:(NSString *)placementName
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)
{
    dispatch_async(dispatch_get_main_queue(), ^{
        // Swift 코드: guard let vc = ...
        UIViewController *rootVC = [UIApplication sharedApplication].delegate.window.rootViewController;

        if (!rootVC) {
            reject(@"NO_VIEWCONTROLLER", @"No root view controller", nil);
            return;
        }
    
        // Swift 코드: S2Offerwall.presentOfferwall(vc, placementName: placementName)
        [S2Offerwall presentOfferwall:rootVC placementName:placementName];
        resolve(nil);
    });
}

// setAppId
RCT_EXPORT_METHOD(setAppId:(NSString *)appId
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)
{
    // Swift 코드: S2Offerwall.setAppId(appId)
    [S2Offerwall setAppId:appId];
    resolve(nil);
}

// setUserName
RCT_EXPORT_METHOD(setUserName:(NSString *)username
                  displayName:(NSString *)displayName
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)
{
    // Swift 코드: S2Offerwall.setUserName(username)
    [S2Offerwall setUserName:username displayName:displayName];
    resolve(nil);
}

// getUserName
RCT_EXPORT_METHOD(getUserName:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
    // Swift 코드: let username = S2Offerwall.getUserName() ?? ""
    NSString *username = [S2Offerwall getUserName];
    resolve(username ?: @""); // nil coalescing
}

// resetUserName
RCT_EXPORT_METHOD(resetUserName:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
    // Swift 코드: S2Offerwall.resetUserName()
    [S2Offerwall resetUserName];
    resolve(nil);
}

RCT_EXPORT_METHOD(setConsentDialogRequired:(BOOL)required 
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)
{
    resolve(nil);
}

RCT_EXPORT_METHOD(presentATTPopup:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
{
    dispatch_async(dispatch_get_main_queue(), ^{
        // Swift 코드: guard let vc = ...
        UIViewController *rootVC = [UIApplication sharedApplication].delegate.window.rootViewController;

        if (!rootVC) {
            reject(@"NO_VIEWCONTROLLER", @"No root view controller", nil);
            return;
        }
    
        [S2Offerwall presentATTPopup:rootVC];
        resolve(nil);
    });
}

// requestMaxPointData
RCT_EXPORT_METHOD(requestMaxPointData:(RCTPromiseResolveBlock)resolve 
                  rejecter:(RCTPromiseRejectBlock)reject)
{
    // Swift 코드: S2Offerwall.requestMaxPointData(...) { data in resolve(data) }
  [S2Offerwall requestMaxPointDataWithCompletion:^(NSString * dataString) {
      // 받은 String 데이터를 Promise의 resolve로 전달합니다.
      resolve(dataString);
  }];

}

// requestOfferwallData
RCT_EXPORT_METHOD(requestOfferwallData:(NSString *)placementName 
                  isEmbeded:(BOOL)isEmbeded 
                  withResolver:(RCTPromiseResolveBlock)resolve 
                  withRejecter:(RCTPromiseRejectBlock)reject)
{
    // Swift 코드: S2Offerwall.requestOfferwallData(...) { data in resolve(data) }
  [S2Offerwall requestOfferwallDataWithPlacementName:placementName isEmbeded:isEmbeded completion:^(NSString * dataString) {
      // 받은 String 데이터를 Promise의 resolve로 전달합니다.
      resolve(dataString);
  }];

}

// openAdItem
RCT_EXPORT_METHOD(openAdItem:(NSInteger)advId
                  needDetail:(BOOL)needDetail
                  placementFrom:(NSString *)placementFrom
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)
{
    dispatch_async(dispatch_get_main_queue(), ^{
        // Swift 코드: guard let vc = ...
        UIViewController *rootVC = [UIApplication sharedApplication].delegate.window.rootViewController;

        if (!rootVC) {
            reject(@"NO_VIEWCONTROLLER", @"No root view controller", nil);
            return;
        }
    
        // Swift 코드: S2Offerwall.openAdItem(...)
        [S2Offerwall openAdItem:rootVC advId:advId needDetail:needDetail placementFrom:placementFrom];
        resolve(nil);
    });
}

// openHelpdesk (2026.11.19)
// 고객센터 화면. 결과 코드(0 / 10112 로그인 필요 / 10901 미초기화)를 그대로 JS 로 돌려준다.
RCT_EXPORT_METHOD(openHelpdesk:(NSString * _Nullable)tab
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)
{
    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *topVC = [UIApplication sharedApplication].delegate.window.rootViewController;

        if (!topVC) {
            reject(@"NO_VIEWCONTROLLER", @"No root view controller", nil);
            return;
        }

        // 이미 다른 화면(오퍼월 등)이 present 되어 있으면 그 위에 띄워야 하므로 최상단까지 따라간다.
        while (topVC.presentedViewController) {
            topVC = topVC.presentedViewController;
        }

        NSInteger ret = [S2Offerwall openHelpdesk:topVC tab:tab];
        resolve(@(ret));
    });
}

// setEventAdFreeUntil (2026.11.30)
// 이벤트 RV 광고 제거권 만료시각 (epoch millis). JS number 는 double 로 온다.
RCT_EXPORT_METHOD(setEventAdFreeUntil:(double)untilMillis
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)
{
    [S2Offerwall setEventAdFreeUntil:(int64_t)untilMillis];
    resolve(nil);
}

// getEventAdFreeUntil (2026.11.30)
RCT_EXPORT_METHOD(getEventAdFreeUntil:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
    resolve(@((double)[S2Offerwall getEventAdFreeUntil]));
}

// closeTop
RCT_EXPORT_METHOD(closeTop:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
    dispatch_async(dispatch_get_main_queue(), ^{
        // Swift 코드: S2Offerwall.closeTop() { resolve(nil) }
        [S2Offerwall closeTopWithCompletion:^(void) {
            resolve(nil);
        }];
    });
}

// closeAll
RCT_EXPORT_METHOD(closeAll:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
    dispatch_async(dispatch_get_main_queue(), ^{
        // Swift 코드: S2Offerwall.closeAll() { resolve(nil) }
        [S2Offerwall closeAllWithCompletion:^{
            resolve(nil);
        }];
    });
}

// getPlatformVersion
RCT_EXPORT_METHOD(getPlatformVersion:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject)
{
    // Swift 코드: "iOS " + UIDevice.current.systemVersion
    NSString *platformVersion = [NSString stringWithFormat:@"iOS %@", [[UIDevice currentDevice] systemVersion]];
    resolve(platformVersion);
}

// MARK: - S2OfferwallEventListener

- (void)onLoginRequested:(NSString * _Nullable)param {
    // Swift 코드: sendEvent("onLoginRequested", body: ...)
    [self sendEvent:@"onLoginRequested" body:@{@"name": @"onLoginRequested", @"param": param ?: @""}];
}

// MARK: - S2OfferwallInitializeListener

- (void)onSuccess {
    // Swift 코드: sendEvent("onInitCompleted", body: ["flag": true])
    [self sendEvent:@"onInitCompleted" body:@{@"name": @"onInitCompleted", @"flag": @YES}];
}

- (void)onFailure {
    // Swift 코드: sendEvent("onInitCompleted", body: ["flag": false])
    [self sendEvent:@"onInitCompleted" body:@{@"name": @"onInitCompleted", @"flag": @NO}];
}


// MARK: - S2RewardedAdListener (앱 RV)

// 앱 RV 요청을 JS 로 전달한다.
// JS 는 네이티브 request 객체를 가질 수 없으므로 requestId 문자열만 넘기고,
// 결과는 reportRewardedAdResult 호출로 되돌려 받는다.
- (void)sendRewardedAdEvent:(NSString *)eventName request:(S2RewardedAdRequest *)request
{
    if (!hasListeners) {
        // JS 쪽 리스너가 아직 없다.
        // 이벤트 페이지가 타임아웃까지 기다리지 않도록 즉시 응답한다.
        RCTLogWarn(@"no listeners. reply to rewarded-ad request. %@", eventName);
        if ([eventName isEqualToString:@"onRewardedAdShow"]) {
            [request onDismissed];
        } else {
            [request onNoAd];
        }
        return;
    }

    [self sendEventWithName:eventName body:@{
        @"name": eventName,
        @"requestId": request.requestId,
        @"slot": request.slot
    }];
}

- (void)onRewardedAdRequested:(S2RewardedAdRequest *)request
{
    [self sendRewardedAdEvent:@"onRewardedAdRequested" request:request];
}

- (void)onRewardedAdShow:(S2RewardedAdRequest *)request
{
    [self sendRewardedAdEvent:@"onRewardedAdShow" request:request];
}

// reportRewardedAdResult
RCT_EXPORT_METHOD(reportRewardedAdResult:(NSString *)requestId
                  result:(NSString *)result
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)
{
    // 생성된 Swift 인터페이스가 두 번째 인자에 라벨이 없어 아래와 같은 형태로 호출한다.
    //   + (void)reportRewardedAdResult:(NSString *)requestId :(NSString *)result;
    [S2Offerwall reportRewardedAdResult:requestId :result];
    resolve(nil);
}

@end
