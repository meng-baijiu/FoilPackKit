import SwiftUI
import CoreMotion

public struct PackStackOpening: View {
    let pack: FoilPack
    let hands: [FoilHand]
    let subtitle: String?
    let onFinish: (() -> Void)?
    private var total: Int { hands.count }
    private var cards: [FoilCard] { hands[page - 1].cards }

    public init(pack: FoilPack, hand: FoilHand, remaining: [FoilHand] = [],
                subtitle: String? = nil, onFinish: (() -> Void)? = nil) {
        self.pack = pack
        self.hands = [hand] + remaining
        self.subtitle = subtitle
        self.onFinish = onFinish
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 1
    @State private var index = 0
    @State private var phase = Phase.sealed
    @State private var drift = false
    @State private var angle = 0.0

    private enum Phase { case sealed, rising, waiting, flipping, shown, leaving, summary }
    private var last: Bool { index == cards.count - 1 }
    private var front: Bool { phase == .flipping || phase == .shown || phase == .leaving }
    private var finish: FoilCard.Finish { cards[index].finish }
    private var light: Color {
        switch finish {
        case .laser: Color(red: 0.76, green: 0.27, blue: 1)
        case .gold: .orange
        case .normal: .white
        }
    }

    public var body: some View {
        VStack(spacing: 4) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .accessibilityLabel("关闭")
                Spacer()
                Text("第 \(page) / \(total) 包").monospacedDigit()
                Spacer()
                if phase == .summary {
                    Color.clear.frame(width: 44, height: 44)
                } else {
                    Button { phase = .summary } label: {
                        Text("跳过").frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                    }
                    .accessibilityIdentifier("opening.skip")
                    .disabled(phase == .flipping || phase == .leaving)
                }
            }
            .font(.subheadline)
            .zIndex(1)
            Text(pack.name).font(.system(.title, design: .serif, weight: .semibold)).tracking(3)
            if let subtitle { Text(subtitle).font(.footnote).foregroundStyle(.secondary) }
            GeometryReader { proxy in
                let size = proxy.size
                let width = min(size.width * 0.74, size.height * 0.57, 272)
                ZStack {
                    if phase == .summary {
                        summary(width: min(size.width * 0.29, size.height * 0.30))
                    } else {
                        deck(width: width)
                        if phase == .sealed {
                            PackSeam(pack: pack, light: light) {
                                guard phase == .sealed else { return }
                                withAnimation(reduceMotion ? .easeOut(duration: 0.16) : .easeInOut(duration: 0.56)) {
                                    phase = .rising
                                } completion: {
                                    if phase == .rising { phase = .waiting }
                                }
                            }
                            .id(page)
                            .transition(reduceMotion ? .opacity : .offset(y: size.height))
                        }
                    }
                }
                .frame(width: size.width, height: size.height)
            }
            .clipped()
            controls.frame(minHeight: 106)
        }
        .padding(.horizontal, 16).padding(.bottom, 12)
        .frame(maxWidth: 500)
        .background {
            RadialGradient(colors: [Color(red: 0.21, green: 0.29, blue: 0.45), Color(red: 0.046, green: 0.066, blue: 0.11)],
                           center: .center, startRadius: 20, endRadius: 430)
                .opacity(phase == .sealed ? 0.94 : 0.54)
                .ignoresSafeArea()
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
        .preferredColorScheme(.dark)
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .medium), trigger: phase) { _, new in new == .shown }
        .task(id: phase == .shown && !reduceMotion) {
            guard phase == .shown, !reduceMotion else { return }
            let motion = CMMotionManager()
            guard motion.isDeviceMotionAvailable else { return }
            motion.deviceMotionUpdateInterval = 1.0 / 30
            motion.startDeviceMotionUpdates()
            defer { motion.stopDeviceMotionUpdates(); angle = 0 }
            var initial: Double?
            while !Task.isCancelled {
                if let roll = motion.deviceMotion?.attitude.roll {
                    if initial == nil { initial = roll }
                    angle = max(-1, min(1, (roll - (initial ?? roll)) * 3))
                }
                try? await Task.sleep(for: .milliseconds(33))
            }
        }
    }

    private func deck(width: CGFloat) -> some View {
        ZStack {
            Circle().fill(RadialGradient(colors: [light.opacity(front ? 0.48 : 0.25), .clear],
                                         center: .center, startRadius: 0, endRadius: width * 0.74))
                .frame(width: width * 1.5, height: width * 1.5)
            ForEach(index..<min(index + 3, cards.count), id: \.self) { slot in
                let depth = slot - index
                if depth == 0 {
                    Button(action: advance) {
                        PackCardFlip(pack: pack, card: cards[slot], progress: front ? 1 : 0)
                            .overlay {
                                if phase == .shown {
                                    RoundedRectangle(cornerRadius: width * 0.09)
                                        .fill(.linearGradient(colors: [.clear, .white.opacity(0.19), .clear],
                                            startPoint: UnitPoint(x: 0.08 + angle * 0.8, y: 0),
                                            endPoint: UnitPoint(x: 0.65 + angle * 0.8, y: 0.25)))
                                        .blendMode(.screen)
                                }
                            }
                            .frame(width: width, height: width * 106 / 75)
                            .overlay {
                                if !reduceMotion && finish != .normal {
                                    RevealDust(tint: light, progress: front ? 1 : 0)
                                }
                            }
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(front ? cards[slot].name : "点击翻开第 \(slot + 1) 张")
                    .accessibilityIdentifier("stack.card")
                    .disabled(phase != .waiting && phase != .shown)
                    .rotation3DEffect(.degrees(angle * 7), axis: (0, 1, 0))
                    .rotationEffect(.degrees(phase == .leaving && !reduceMotion ? -12 : 0))
                    .offset(x: phase == .leaving && !reduceMotion ? -width * 1.6 : 0)
                    .opacity(phase == .leaving ? 0 : 1)
                    .zIndex(3)
                } else {
                    PackPreviewCard(pack: pack, card: cards[slot], material: .normal, faceUp: false, sweep: 0)
                        .frame(width: width, height: width * 106 / 75)
                        .brightness(-0.12)
                        .opacity(phase == .flipping ? 0.18 : 1)
                        .animation(.easeInOut(duration: 0.16), value: phase == .flipping)
                        .rotationEffect(.degrees(depth == 1 ? 3 : -3))
                        .offset(y: CGFloat(depth) * 6)
                        .zIndex(Double(2 - depth))
                }
            }
        }
        // 牌叠先藏在袋身后。袋子下移时，裁切边缘同步掠过卡面。
        .scaleEffect(phase == .sealed && !reduceMotion ? 0.72 : 1)
        .animation(reduceMotion ? nil : .spring(duration: 0.55, bounce: 0.23), value: phase == .sealed)
        .offset(y: phase == .sealed && !reduceMotion ? width * 0.08 : 0)
        .mask {
            Rectangle()
                .offset(y: phase == .sealed && !reduceMotion ? -width * 1.5 : 0)
                .animation(.easeIn(duration: 0.32), value: phase == .sealed)
        }
        .opacity(reduceMotion && phase == .sealed ? 0 : 1)
        .allowsHitTesting(phase != .sealed)
        .accessibilityHidden(phase == .sealed)
        .offset(y: drift ? -5 : 0)
        .onChange(of: phase) { _, new in
            if new == .waiting && !reduceMotion {
                withAnimation(.easeInOut(duration: 1.45).repeatForever()) { drift = true }
            } else { withAnimation(.easeOut(duration: 0.12)) { drift = false } }
        }
    }

    private func advance() {
        if phase == .waiting {
            withAnimation(.linear(duration: reduceMotion ? 0.16 : 0.8)) {
                phase = .flipping
            } completion: {
                if phase == .flipping { phase = .shown }
            }
        } else if phase == .shown {
            if last { phase = .summary; return }
            withAnimation(.easeOut(duration: reduceMotion ? 0.14 : 0.32)) {
                phase = .leaving
            } completion: {
                index += 1
                phase = .waiting
            }
        }
    }

    @ViewBuilder private var controls: some View {
        switch phase {
        case .sealed, .rising:
            VStack(spacing: 6) {
                Image(systemName: "hand.draw").font(.title2)
                Text("按住亮点，慢慢向右撕").font(.headline)
                Text("松手暂停，从亮点继续").font(.subheadline).foregroundStyle(.secondary)
            }.opacity(phase == .sealed ? 1 : 0)
        case .summary:
            Button(page == total ? "完成" : "下一包") {
                if page == total { onFinish?(); dismiss() }
                else { index = 0; page += 1; phase = .sealed }
            }
            .buttonStyle(PreviewActionStyle())
            .accessibilityIdentifier(page == total ? "opening.finish" : "opening.next")
        default:
            VStack(spacing: 9) {
                Text(phase == .shown ? "\(cards[index].name) · \(finish.rawValue)" : "轻点卡背揭晓")
                    .font(.title3.bold())
                if phase == .shown {
                    Button(last ? "查看本包" : "下一张", action: advance)
                        .buttonStyle(PreviewActionStyle()).accessibilityIdentifier("stack.next")
                } else {
                    Text("\(index + 1) / \(cards.count)").monospacedDigit().foregroundStyle(.secondary)
                }
            }
            .opacity(phase == .waiting || phase == .shown ? 1 : 0)
        }
    }

    private func summary(width: CGFloat) -> some View {
        VStack(spacing: 16) {
            ForEach([0..<3, 3..<5], id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { slot in
                        PackPreviewCard(pack: pack, card: cards[slot], material: cards[slot].finish, faceUp: true, sweep: 1)
                            .frame(width: width, height: width * 106 / 75)
                            .accessibilityElement().accessibilityLabel(cards[slot].name)
                    }
                }
            }
        }
    }
}
private struct RevealDust: View, Animatable {
    let tint: Color
    nonisolated var progress: Double
    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let t = min(1, max(0, (progress - PackCardFlip.edge) / (1 - PackCardFlip.edge)))
            guard t > 0 && t < 1 else { return }
            context.blendMode = .plusLighter
            context.opacity = sin(t * .pi)
            context.translateBy(x: size.width / 2, y: size.height / 2)
            for i in 0..<46 {
                let a = Double(i) * 2.4
                let radius = 0.30 + (1 - pow(1 - t, 3)) * (0.22 + 0.18 * sin(a * 8))
                let x = cos(a) * radius * size.width
                let y = sin(a) * radius * size.height + 16 * t * t
                let dot = CGRect(x: x, y: y, width: 1.5 + cos(a * 3), height: 3 + sin(a) * 2)
                context.fill(Path(ellipseIn: dot), with: .color(i.isMultiple(of: 3) ? .white : tint))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
