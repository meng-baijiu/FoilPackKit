# FoilPackKit

English · [简体中文](README.zh-CN.md)

An interactive SwiftUI foil pack for iOS. Drag to tear the seal, pause anywhere, then pull through the final bit of resistance to reveal your cards.

SwiftUI 手撕卡包与翻卡动效。慢拉撕封，松手暂停，最后一段绷紧后断开，卡背随袋身回弹浮出。

**iOS 17+ · Swift 6 · Swift Package Manager · [MIT](LICENSE)**

<a href="https://raw.githubusercontent.com/meng-baijiu/FoilPackKit/main/Docs/Opening.mp4"><img src="Docs/Opening.gif" width="270" alt="Drag to tear the lunar pack, release the seal and flip the first card"></a>

[▶ Watch the full five-card reveal](https://raw.githubusercontent.com/meng-baijiu/FoilPackKit/main/Docs/Opening.mp4) · iPhone simulator · real time · silent MP4

## Try the demo

Open [FoilDemo.xcodeproj](Example/FoilDemo.xcodeproj) in Xcode 16 or later. Select FoilDemo and an iPhone simulator, then press ⌘R. Drag the glowing handle slowly to the right. Lift your finger to pause and pick up where you left off. Tap the card back to reveal each card.

The [example](Example/FoilDemo.swift) draws its own lunar artwork in SwiftUI. The built-in controls use Simplified Chinese. The package has no third-party dependencies.

## Install

In Xcode, choose **Add Package Dependencies**, paste the URL below, select the **main** branch and add the FoilPackKit product to your app target. For local development, use **Add Local** and select the folder containing Package.swift.

```text
https://github.com/meng-baijiu/FoilPackKit.git
```

## Open a pack

Replace the image names with your own asset catalog entries. The three finishes are standard, gold foil and holographic.

```swift
import SwiftUI
import FoilPackKit

struct OpenPackButton: View {
    @State private var showing = false

    var body: some View {
        Button("Open pack") { showing = true }
            .fullScreenCover(isPresented: $showing) {
                let pack = FoilPack(name: "Lunar", image: Image("Wrapper"))
                let hand = FoilHand(
                    FoilCard(name: "New moon", image: Image("New")),
                    FoilCard(name: "Waxing crescent", image: Image("Crescent")),
                    FoilCard(name: "First quarter", image: Image("Quarter"), finish: .gold),
                    FoilCard(name: "Waxing gibbous", image: Image("Gibbous")),
                    FoilCard(name: "Full moon", image: Image("Full"), finish: .laser)
                )
                PackStackOpening(pack: pack, hand: hand)
            }
    }
}
```

Each hand holds five cards in the order you supply. Pass `remaining: [secondHand, thirdHand]` to open more packs. Skip jumps to the current hand’s summary. Done on the final hand calls `onFinish` and dismisses the view. Closing early dismisses without calling `onFinish`. Your app controls card selection, rewards and persistence.

## Use the seal on its own

```swift
PackSeam(pack: pack, light: .cyan) {
    // Present your own content once the seal breaks.
}
.frame(height: 420)
```

- Use a 7:10 wrapper image with a transparent background. Align the seal with `seal: .init(inset: 0.08, top: 0.05, base: 0.12)`. The inset is the fraction of image width on each side. Top and base measure the top edge and tear line from the top of the image as fractions of its height. Include transparent padding. Keep 0 ≤ inset < 0.5 and 0 ≤ top < base < 1.
- Drive `PackTearView(pack:progress:)` or `PackCardFlip(pack:card:progress:)` directly with progress from 0 to 1.
- The package bundles two synthesized sound effects. Add `NSMotionUsageDescription` to the host app’s Info.plist to explain how tilt controls reflections. Try tilt and haptics on a device.
- Reduce Motion is supported. With VoiceOver, focus the seal and swipe up to advance in steps.

## Tests

Open Package.swift in Xcode, select FoilPackKit and an iPhone simulator, then press ⌘U. Tests cover card order, finishes, seal geometry and the flip threshold.

## License

[MIT](LICENSE). Keep the copyright and permission notices in copies or substantial portions of the software.
