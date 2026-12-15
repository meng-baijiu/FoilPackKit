import SwiftUI

public struct PackCardFlip: View, Animatable {
    public static let edge = 0.35
    let pack: FoilPack
    let card: FoilCard

    public init(pack: FoilPack, card: FoilCard, progress: Double) {
        self.pack = pack
        self.card = card
        self.progress = progress
    }

    nonisolated var progress: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    public var body: some View {
        // 前七成绕竖轴翻面，余下时间让高光越过卡边。侧立处换面，正面始终正读。
        let turn = min(1, progress / (2 * Self.edge))
        let faceUp = progress >= Self.edge
        let angle = 90 * (1 - cos(turn * .pi)) - (faceUp ? 180 : 0)
        let sweep = reduceMotion ? 1 : max(0, (progress - 0.42) / 0.58)
        PackPreviewCard(pack: pack, card: card, material: card.finish, faceUp: faceUp, sweep: sweep)
            .rotation3DEffect(.degrees(reduceMotion ? 0 : angle), axis: (0, 1, 0), perspective: 0.46)
            .background {
                if !reduceMotion && abs(angle) > 78 {
                    Capsule()
                        .fill(.linearGradient(colors: [.gray, .white, .gray], startPoint: .top, endPoint: .bottom))
                        .frame(width: 2)
                        .opacity((abs(angle) - 78) / 12)
                }
            }
            .opacity(reduceMotion ? abs(1 - 2 * turn) : 1)
    }
}
