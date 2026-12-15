import SwiftUI

/// 包装原图、压封线与卡背。位置均为包含透明留白的图像比例。
public struct FoilPack {
    public struct Seal {
        let inset: CGFloat
        let top: CGFloat
        let base: CGFloat

        public init(inset: CGFloat, top: CGFloat, base: CGFloat) {
            precondition((0..<0.5).contains(inset) && top >= 0 && top < base && base < 1)
            self.inset = inset
            self.top = top
            self.base = base
        }
    }

    let name: String
    let image: Image
    let seal: Seal
    let ink: Color
    let mark: String

    public init(name: String, image: Image, seal: Seal = .init(inset: 0.08, top: 0.05, base: 0.12),
                ink: Color = .indigo, symbol: String = "sparkles") {
        self.name = name
        self.image = image
        self.seal = seal
        self.ink = ink
        self.mark = symbol
    }
}

public struct FoilCard {
    public enum Finish: String, Sendable {
        case normal = "普通", gold = "烫金", laser = "镭射"
    }

    let name: String
    let image: Image
    let finish: Finish

    public init(name: String, image: Image, finish: Finish = .normal) {
        self.name = name
        self.image = image
        self.finish = finish
    }
}

/// 每包五张。由调用端决定内容与顺序。
public struct FoilHand {
    let cards: [FoilCard]

    public init(_ first: FoilCard, _ second: FoilCard, _ third: FoilCard, _ fourth: FoilCard, _ fifth: FoilCard) {
        cards = [first, second, third, fourth, fifth]
    }
}
