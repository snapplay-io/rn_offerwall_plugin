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

설정 후 `pod repo update && pod install` 을 실행하고, `ios/Podfile.lock` 에서
`s2offerwall (1.0.44)` 로 설치됐는지 확인해 주세요.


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

