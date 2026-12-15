import AudioToolbox
import SwiftUI

public struct PackSeam: View {
    let pack: FoilPack
    var light: Color = .orange
    let opened: () -> Void

    public init(pack: FoilPack, light: Color = .orange, opened: @escaping () -> Void) {
        self.pack = pack
        self.light = light
        self.opened = opened
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0
    @State private var peak: CGFloat = 0
    @State private var lastMove: Date?
    @State private var allowance: CGFloat = 0
    @State private var sound: SystemSoundID = 0
    @State private var snapSound: SystemSoundID = 0
    @State private var snap: CGFloat = 0
    @GestureState private var dragging = false

    public var body: some View {
        let foil = PackTearView(pack: pack, progress: progress, light: light,
                                pulling: dragging && lastMove != nil && !reduceMotion, snap: snap)
        GeometryReader { proxy in
            let height = min(proxy.size.height * 0.86, proxy.size.width * 1.12, 415)
            let width = height * 0.7
            let length = width * (1 - 2 * foil.seal.inset)
            let tip = width * foil.seal.inset + progress * length
            let seam = height * foil.seal.base
            ZStack {
                foil.shadow(color: .black.opacity(0.8), radius: 16, y: 14)
                if progress < 1 {
                    Image(systemName: "chevron.right.2")
                        .font(.system(size: 11, weight: .black))
                        .foregroundStyle(.black)
                        .frame(width: 24, height: 24)
                        .background(.white, in: Circle())
                        .shadow(color: light, radius: 7)
                        .opacity(dragging && lastMove != nil ? 0 : 1)
                        .position(x: tip, y: seam)
                }
            }
            .frame(width: width, height: height)
            .contentShape(Rectangle())
            .gesture(tear(tip: tip, seam: seam, length: length))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("撕开\(pack.name)封口")
            .accessibilityValue(String(Int(progress * 100)))
            .accessibilityHint("向上轻扫，逐段撕开封口")
            .accessibilityAdjustableAction { direction in
                if direction == .increment { advance(by: 0.125) }
            }
            .accessibilityIdentifier("opening.tear")
            .position(x: proxy.size.width / 2, y: proxy.size.height * 0.54)
        }
        .onChange(of: dragging) { _, active in
            if !active { lastMove = nil; peak = 0; allowance = 0 }
        }
        .onAppear {
            if let url = Bundle.module.url(forResource: "FoilRip", withExtension: "wav") {
                AudioServicesCreateSystemSoundID(url as CFURL, &sound)
            }
            if let url = Bundle.module.url(forResource: "FoilSnap", withExtension: "wav") {
                AudioServicesCreateSystemSoundID(url as CFURL, &snapSound)
            }
        }
        .onDisappear {
            if snapSound != 0 { AudioServicesDisposeSystemSoundID(snapSound); snapSound = 0 }
            if sound != 0 { AudioServicesDisposeSystemSoundID(sound); sound = 0 }
        }
        .onChange(of: Int(progress * 20)) { _, _ in
            let effect = progress == 1 ? snapSound : sound
            if effect != 0 { AudioServicesPlaySystemSound(effect) }
        }
        .sensoryFeedback(.impact(weight: .light, intensity: 0.5), trigger: min(9, Int(progress * 10)))
        .sensoryFeedback(.impact(weight: .heavy), trigger: progress == 1)
        .task(id: progress == 1) {
            guard progress == 1 else { return }
            do {
                try await Task.sleep(for: .milliseconds(reduceMotion ? 120 : 420))
                opened()
            } catch { return }
        }
    }

    private func tear(tip: CGFloat, seam: CGFloat, length: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 4)
            .updating($dragging) { _, state, _ in state = true }
            .onChanged { value in
                guard progress < 1, length > 0 else { return }
                if lastMove == nil {
                    guard abs(value.startLocation.x - tip) <= 32,
                          abs(value.startLocation.y - seam) <= 30 else { return }
                }
                let elapsed = lastMove.map { value.time.timeIntervalSince($0) } ?? 0.04
                lastMove = value.time
                let distance = value.translation.width - peak
                guard distance > 0 else { return }
                peak = value.translation.width
                // 快划超出的距离直接丢弃，停住、回拉和松手都不会补播。
                // 只保留少量未用的慢拉时间，避免系统合并触摸事件时丢失行程。
                allowance = min(0.18, allowance + max(0, elapsed) / 1.45)
                let resistance = 1 + 0.58 * max(0, (progress - 0.9) / 0.1)
                let step = min(distance / (length * resistance), allowance)
                allowance -= step
                advance(by: step)
            }
    }

    private func advance(by amount: CGFloat) {
        guard amount > 0, progress < 1 else { return }
        if progress + amount >= 0.985 {
            progress = 1
            if reduceMotion { snap = 1 }
            else { withAnimation(.linear(duration: 0.40)) { snap = 1 } }
        } else {
            progress += amount
        }
    }
}
