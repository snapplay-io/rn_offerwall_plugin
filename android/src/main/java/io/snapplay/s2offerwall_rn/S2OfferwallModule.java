package io.snapplay.s2offerwall_rn;

import android.app.Activity;
import android.util.Log;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import com.facebook.react.bridge.Arguments;
import com.facebook.react.bridge.Promise;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactContextBaseJavaModule;
import com.facebook.react.bridge.ReactMethod;
import com.facebook.react.bridge.WritableMap;
import com.facebook.react.modules.core.DeviceEventManagerModule;

import s2.adapi.sdk.offerwall.S2Offerwall;
import s2.adapi.sdk.offerwall.S2RewardedAdRequest;

public class S2OfferwallModule extends ReactContextBaseJavaModule {
    private static final String TAG = "S2OfferwallModule";

    public S2OfferwallModule(@NonNull ReactApplicationContext reactContext) {
        super(reactContext);
        //registerOfferwallListener();
    }

    @NonNull
    @Override
    public String getName() {
        return "S2OfferwallModule";
    }

    // 이벤트 전송
    private void sendEvent(String eventName, WritableMap params) {
        if (getReactApplicationContext().hasActiveCatalystInstance()) {
            getReactApplicationContext()
                    .getJSModule(DeviceEventManagerModule.RCTDeviceEventEmitter.class)
                    .emit(eventName, params);
        }
    }

    // 앱 RV 요청을 JS 로 전달한다.
    // JS 는 네이티브 request 객체를 가질 수 없으므로 requestId 문자열만 넘기고,
    // 결과는 reportRewardedAdResult 호출로 되돌려 받는다.
    private void sendRewardedAdEvent(String eventName, S2RewardedAdRequest request) {
        if (!getReactApplicationContext().hasActiveCatalystInstance()) {
            // JS 쪽이 아직 연결되지 않았다.
            // 이벤트 페이지가 타임아웃까지 기다리지 않도록 즉시 응답한다.
            Log.e(TAG, "no active catalyst instance. reply to rewarded-ad request. " + eventName);
            if ("onRewardedAdShow".equals(eventName)) {
                request.onDismissed();
            }
            else {
                request.onNoAd();
            }
            return;
        }

        WritableMap map = Arguments.createMap();
        map.putString("name", eventName);
        map.putString("requestId", request.getRequestId());
        map.putString("slot", request.getSlot());
        sendEvent(eventName, map);
    }

    private void registerRewardedAdListener() {
        S2Offerwall.setRewardedAdListener(new S2Offerwall.RewardedAdListener() {
            @Override
            public void onRewardedAdRequested(S2RewardedAdRequest request) {
                sendRewardedAdEvent("onRewardedAdRequested", request);
            }

            @Override
            public void onRewardedAdShow(S2RewardedAdRequest request) {
                sendRewardedAdEvent("onRewardedAdShow", request);
            }
        });
    }

    private void registerOfferwallListener() {
        registerRewardedAdListener();

        S2Offerwall.setEventListener(new S2Offerwall.EventListener() {
            @Override
            public void onLoginRequested(String param) {
                WritableMap map = Arguments.createMap();
                map.putString("name", "onLoginRequested");
                map.putString("param", param);
                sendEvent("onLoginRequested", map);
            }

            @Override
            public void onCloseRequested(String param) {
                // 필요시 구현
            }

            @Override
            public void onPermissionRequested(String permission) {
                // 필요시 구현
            }
        });
    }

    @ReactMethod
    public void initSdk(Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity == null) {
            promise.reject("NO_ACTIVITY", "Activity is not attached");
            return;
        }

        registerOfferwallListener();

        S2Offerwall.initSdk(activity, new S2Offerwall.InitializeListener() {
            @Override
            public void onSuccess() {
                WritableMap map = Arguments.createMap();
                map.putString("name", "onInitCompleted");
                map.putBoolean("flag", true);
                sendEvent("onInitCompleted", map);
                promise.resolve(null);
            }

            @Override
            public void onFailure() {
                WritableMap map = Arguments.createMap();
                map.putString("name", "onInitCompleted");
                map.putBoolean("flag", false);
                sendEvent("onInitCompleted", map);
                promise.resolve(null);
            }
        });
    }

    @ReactMethod
    public void showOfferwall(String placementName, Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity == null) {
            promise.reject("NO_ACTIVITY", "Activity is not attached");
            return;
        }
        activity.runOnUiThread(() -> {
            S2Offerwall.startActivity(activity, placementName);
            promise.resolve(null);
        });
    }

    @ReactMethod
    public void setAppId(String appId, Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity != null) {
            S2Offerwall.setAppId(activity, appId);
        }
        promise.resolve(null);
    }

    @ReactMethod
    public void setAppIdForAndroid(String appId, Promise promise) {
        setAppId(appId, promise);
    }

    @ReactMethod
    public void setAppIdForIOS(String appId, Promise promise) {
        // Android에서는 실행 안 함
        promise.resolve(null);
    }

    @ReactMethod
    public void setUserName(String userName, String displayName, Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity != null) {
            S2Offerwall.setUserName(activity, userName, displayName);
        }
        promise.resolve(null);
    }

    @ReactMethod
    public void getUserName(Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity != null) {
            String userName = S2Offerwall.getUserName(activity);
            promise.resolve(userName);
        } else {
            promise.resolve("");
        }
    }

    @ReactMethod
    public void resetUserName(Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity != null) {
            S2Offerwall.resetUserName(activity);
        }
        promise.resolve(null);
    }

    @ReactMethod
    public void presentATTPopup(Promise promise) {
        // Android에서는 구현 없을 경우
        promise.resolve(null);
    }

    @ReactMethod
    public void setConsentDialogRequired(boolean required, Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity != null) {
            S2Offerwall.setConsentDialogRequired(activity, required);
        }
        promise.resolve(null);
    }

    @ReactMethod
    public void setConsentAgreed(boolean agreed, Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity != null) {
            S2Offerwall.setConsentAgreed(activity, agreed);
        }
        promise.resolve(null);
    }

    @ReactMethod
    public void requestMaxPointData(Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity == null) {
            promise.reject("NO_ACTIVITY", "Activity is not attached");
            return;
        }

        new Thread(() -> {
            String data = S2Offerwall.requestMaxPointData(activity);
            promise.resolve(data);
        }).start();
    }

    @ReactMethod
    public void requestOfferwallData(String placementName, boolean isEmbeded, Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity == null) {
            promise.reject("NO_ACTIVITY", "Activity is not attached");
            return;
        }

        new Thread(() -> {
            String data = S2Offerwall.requestOfferwallData(activity, placementName, isEmbeded);
            promise.resolve(data);
        }).start();
    }

    @ReactMethod
    public void openAdItem(double advId, boolean needDetail, String placementFrom, Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity != null) {
            activity.runOnUiThread(() -> {
                S2Offerwall.openAdItem(activity, (long) advId, needDetail, placementFrom);
            });
            promise.resolve(null);
        } 
        else {
            promise.reject("NO_ACTIVITY", "Activity is not attached");
        }
    }

    // 고객센터 화면 (2026.11.19). 결과 코드(0 / 10112 로그인 필요 / 10901 미초기화)를 그대로 JS 로 돌려준다.
    @ReactMethod
    public void openHelpdesk(@Nullable String tab, Promise promise) {
        Activity activity = getCurrentActivity();
        if (activity != null) {
            promise.resolve(S2Offerwall.openHelpdesk(activity, tab));
        }
        else {
            promise.reject("NO_ACTIVITY", "Activity is not attached");
        }
    }

    // 이벤트 RV 광고 제거권 만료시각 (2026.11.30). JS number 는 double 로 온다(epoch millis 는 double 로 정확히 표현됨).
    // SharedPreferences 만 쓰므로 Activity 없이 앱 Context 로 처리한다.
    @ReactMethod
    public void setEventAdFreeUntil(double untilMillis, Promise promise) {
        S2Offerwall.setEventAdFreeUntil(getReactApplicationContext(), (long) untilMillis);
        promise.resolve(null);
    }

    @ReactMethod
    public void getEventAdFreeUntil(Promise promise) {
        promise.resolve((double) S2Offerwall.getEventAdFreeUntil(getReactApplicationContext()));
    }

    @ReactMethod
    public void closeTop(Promise promise) {
        S2Offerwall.closeTop();
        promise.resolve(null);
    }

    @ReactMethod
    public void closeAll(Promise promise) {
        S2Offerwall.closeAll();
        promise.resolve(null);
    }

    @ReactMethod
    public void reportRewardedAdResult(String requestId, String result, Promise promise) {
        S2Offerwall.reportRewardedAdResult(requestId, result);
        promise.resolve(null);
    }

    @ReactMethod
    public void getPlatformVersion(Promise promise) {
        promise.resolve("Android " + android.os.Build.VERSION.RELEASE);
    }
}
