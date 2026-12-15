# react-native-s2offerwall

React native plugin for S2Offerwall

## Installation


```sh
npm install react-native-s2offerwall
```

### iOS 설정 (v1.0.44 이상) — 필수

iOS 네이티브 SDK 는 v1.0.44 부터 별도 스펙 저장소에서 배포됩니다.
앱의 `ios/Podfile` 상단에 아래 두 줄을 추가해 주세요.

```ruby
source 'https://cdn.cocoapods.org/'
source 'https://github.com/snapplay-io/ios_offerwall_sdk.git'
```

`cdn.cocoapods.org` 를 함께 적어야 다른 라이브러리들이 정상적으로 해석됩니다.
추가하지 않으면 `pod install` 이 아래 오류로 실패합니다.

```
[!] CocoaPods could not find compatible versions for pod "s2offerwall":
      s2offerwall_rn (1.0.44) depends on s2offerwall (~> 1.0.44)
```

설정 후 `ios/` 에서 아래 두 명령을 실행해 주세요.

```sh
pod repo update         # 스펙 저장소에서 1.0.44 인식
pod update s2offerwall  # 설치까지 완료됨 (pod install 불필요)
```

`pod install` 은 기존 `Podfile.lock` 에 고정된 버전을 그대로 유지하므로
이전 버전이 설치되어 있던 경우 아래 오류로 실패합니다. 반드시 `pod update` 를 사용해 주세요.

```
[!] CocoaPods could not find compatible versions for pod "s2offerwall":
  In snapshot (Podfile.lock):
    s2offerwall (= 1.0.43, ~> 1.0.43)
```

`pod update` 는 **pod 이름을 반드시 함께** 적어 주세요. 이름 없이 실행하면
프로젝트의 모든 라이브러리가 최신 버전으로 갱신됩니다.

완료 후 `ios/Podfile.lock` 에서 `s2offerwall (1.0.44)` 로 설치됐는지 확인해 주세요.


## Usage


```js
import { multiply } from 'react-native-s2offerwall';

// ...

const result = multiply(3, 7);
```


## Contributing

- [Development workflow](CONTRIBUTING.md#development-workflow)
- [Sending a pull request](CONTRIBUTING.md#sending-a-pull-request)
- [Code of conduct](CODE_OF_CONDUCT.md)

## License

MIT

---

Made with [create-react-native-library](https://github.com/callstack/react-native-builder-bob)

