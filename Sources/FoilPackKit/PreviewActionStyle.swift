import SwiftUI

public struct PreviewActionStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.horizontal, 28)
            .frame(minWidth: 128, minHeight: 48)
            .background(.white.opacity(configuration.isPressed ? 0.22 : 0.08), in: Capsule())
            .overlay { Capsule().strokeBorder(.white.opacity(0.6)) }
            .contentShape(Capsule())
    }
}
