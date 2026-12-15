# FoilPackKit

[English](README.md) · 简体中文

SwiftUI 手撕卡包动效，支持 iOS 17+、Swift 6 和 Swift Package Manager。无第三方依赖。

<a href="https://raw.githubusercontent.com/meng-baijiu/FoilPackKit/main/Docs/Opening.mp4"><img src="Docs/Opening.gif" width="270" alt="月相卡包从手动撕封、断开回弹到五张卡翻面的实录"></a>

[下载完整开包与五张翻卡视频（6.3 MB）](https://raw.githubusercontent.com/meng-baijiu/FoilPackKit/main/Docs/Opening.mp4) · iPhone 模拟器 · 原速 · 无声 MP4

从封口亮点向右慢拉，松手时保留进度。最后一段阻力加大，封条弹飞、袋身回弹，卡背随即弹出。轻点翻面，依次查看五张卡片。支持普通、烫金和镭射卡面。

## 运行示例

用 Xcode 16 或更高版本打开 [FoilDemo.xcodeproj](Example/FoilDemo.xcodeproj)，选择 FoilDemo 和 iPhone 模拟器，按 ⌘R。示例用 SwiftUI 绘制月相卡包和卡片，关闭后可再开一包。参见 [FoilDemo.swift](Example/FoilDemo.swift)。

## 接入

在 Xcode 的 Add Package Dependencies 中选 Add Local，选择包含 Package.swift 的目录，将 FoilPackKit 加到应用目标。远程安装时输入 `https://github.com/meng-baijiu/FoilPackKit.git`，选择 main 分支。将下面的图片名换成应用资产目录中的名称。

```swift
import SwiftUI
import FoilPackKit

struct OpenPackButton: View {
    @State private var showing = false

    var body: some View {
        Button("开包") { showing = true }
            .fullScreenCover(isPresented: $showing) {
                let pack = FoilPack(name: "月相", image: Image("Wrapper"))
                let hand = FoilHand(
                    FoilCard(name: "新月", image: Image("New")),
                    FoilCard(name: "娥眉月", image: Image("Crescent")),
                    FoilCard(name: "上弦月", image: Image("Quarter"), finish: .gold),
                    FoilCard(name: "盈凸月", image: Image("Gibbous")),
                    FoilCard(name: "满月", image: Image("Full"), finish: .laser)
                )
                PackStackOpening(pack: pack, hand: hand)
            }
    }
}
```

每包固定五张，内容和顺序由调用方提供。用 `remaining: [secondHand, thirdHand]` 连开同系列多包。「跳过」进入本包汇总，最后一包点「完成」触发 `onFinish` 并关闭。中途关闭不会触发该回调。组件仅播放动效，抽取、结算和持久化由调用方处理。

## 只使用撕封

```swift
PackSeam(pack: pack, light: .cyan) {
    // 撕封结束后显示自定义内容
}
.frame(height: 420)
```

- 包装建议使用宽高比 7:10 的透明底图。通过 `seal: .init(inset: 0.08, top: 0.05, base: 0.12)` 对齐封条。inset 是左右各自的留白占图宽比例，top 和 base 是封条上沿与撕线距图顶的高度比例。坐标包含透明留白，需满足 0 ≤ inset < 0.5 和 0 ≤ top < base < 1。
- 自行控制进度时可使用 `PackTearView(pack:progress:)` 和 `PackCardFlip(pack:card:progress:)`，进度从 0 到 1。
- 音效随 Swift 包加载。卡面反光使用设备倾斜数据，请在应用 Info.plist 中加入 `NSMotionUsageDescription`，说明用途。触感和倾斜效果建议用真机体验。
- 支持系统「减弱动态效果」。VoiceOver 用户可聚焦封口，向上轻扫分段推进。

## 测试

在 Xcode 打开 Package.swift，选择 FoilPackKit 和 iPhone 模拟器，按 ⌘U。测试覆盖卡片顺序、材质、封条参数和翻面分界点。

## 许可

[MIT](LICENSE) · 使用或分发本项目的副本或实质性部分时，请保留版权和许可声明。
