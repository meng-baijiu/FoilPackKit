import SwiftUI
import FoilPackKit

@main
struct FoilDemo: App {
    @State private var presented = true
    private let art = DemoArt()

    var body: some Scene {
        WindowGroup {
            Button("再开一包") { presented = true }
                .buttonStyle(.borderedProminent)
                .fullScreenCover(isPresented: $presented) {
                    PackStackOpening(pack: art.pack, hand: art.hand, subtitle: "FOIL  /  01")
                }
        }
    }
}

// 示例在设备上绘制包装与卡面，接入时可直接传入资产目录的 Image。
@MainActor
private struct DemoArt {
    let pack: FoilPack
    let hand: FoilHand

    init() {
        let cover = ZStack {
            LinearGradient(colors: [.gray, .black, .gray, .black], startPoint: .topLeading, endPoint: .bottomTrailing)
            Face(symbol: "moon.stars.fill", tint: .cyan, title: "LUNAR")
                .frame(width: 224, height: 300)
            VStack {
                Self.seal
                Spacer()
                Self.seal
            }
        }
        .frame(width: 236, height: 360)
        .padding(.horizontal, 22)
        .padding(.vertical, 20)
        pack = FoilPack(name: "月相", image: Self.render(cover), symbol: "moon.stars.fill")
        func card(_ name: String, _ symbol: String, _ tint: Color, _ finish: FoilCard.Finish) -> FoilCard {
            let face = Face(symbol: symbol, tint: tint, title: name)
                .frame(width: 300, height: 424)
                .clipShape(RoundedRectangle(cornerRadius: 27))
            return FoilCard(name: name, image: Self.render(face), finish: finish)
        }
        hand = FoilHand(card("月光", "moon.stars.fill", .cyan, .laser),
                        card("日出", "sunrise.fill", .orange, .normal),
                        card("星轨", "sparkles", .yellow, .gold),
                        card("极夜", "moon.fill", .indigo, .normal),
                        card("风暴", "cloud.bolt.fill", .purple, .normal))
    }

    private static var seal: some View {
        HStack(spacing: 0) {
            ForEach(0..<59, id: \.self) { _ in
                LinearGradient(colors: [.white, .gray, .black], startPoint: .leading, endPoint: .trailing)
                    .frame(width: 4, height: 25)
            }
        }
    }

    private static func render(_ content: some View) -> Image {
        let renderer = ImageRenderer(content: content)
        renderer.scale = 3
        guard let image = renderer.uiImage else { return Image(systemName: "star") }
        return Image(uiImage: image)
    }
}

private struct Face: View {
    let symbol: String
    let tint: Color
    let title: String

    var body: some View {
        ZStack {
            RadialGradient(colors: [tint.opacity(0.95), .indigo, .black], center: .center, startRadius: 0, endRadius: 185)
            ForEach(0..<14, id: \.self) { i in
                Ellipse().stroke(.white.opacity(0.25), lineWidth: 0.8)
                    .frame(width: 166, height: 228)
                    .rotationEffect(.degrees(Double(i) * 12))
            }
            VStack(spacing: 18) {
                Image(systemName: symbol).font(.system(size: 64))
                Text(title).font(.title2.bold()).tracking(4)
            }.foregroundStyle(.white)
        }.clipped()
    }
}
