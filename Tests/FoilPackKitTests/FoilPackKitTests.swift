import XCTest
import SwiftUI
@testable import FoilPackKit

final class FoilPackKitTests: XCTestCase {
    func testHandPreservesOrderAndFinish() {
        let cards = (0..<5).map { FoilCard(name: String($0), image: Image(systemName: "sun.max"), finish: $0 == 2 ? .gold : .normal) }
        let hand = FoilHand(cards[0], cards[1], cards[2], cards[3], cards[4])
        XCTAssertEqual(hand.cards.map(\.name), ["0", "1", "2", "3", "4"])
        XCTAssertEqual(hand.cards[2].finish, .gold)
    }

    @MainActor func testSealPlacementAndFlip() {
        let pack = FoilPack(name: "Demo", image: Image(systemName: "star"), seal: .init(inset: 0.05, top: 0.02, base: 0.1))
        let cover = PackTearView(pack: pack, progress: 0.3)
        XCTAssertEqual(cover.seal.base, 0.1)
        XCTAssertEqual(cover.animatableData.first, 0.3)
        XCTAssertEqual(PackCardFlip.edge, 0.35)
    }
}
