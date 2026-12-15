import SwiftUI

struct PackPreviewCard: View {
    let pack: FoilPack
    let card: FoilCard
    let material: FoilCard.Finish
    let faceUp: Bool
    let sweep: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var rim: [Color] {
        switch material {
        case .normal: [.gray, .white, .gray, .white, .gray]
        case .gold: [Color(red: 1, green: 0.64, blue: 0.19), Color(red: 248/255, green: 237/255, blue: 228/255), .white, .orange, Color(red: 248/255, green: 237/255, blue: 228/255), .orange]
        case .laser: [.cyan, .indigo, .pink, .white, .mint, .purple, .cyan]
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let shape = RoundedRectangle(cornerRadius: width * 0.09)
            ZStack {
                TimelineView(.animation(minimumInterval: 1.0 / 15, paused: reduceMotion || material != .laser)) { time in
                    let phase = time.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 9)
                    let angle = Angle.degrees(material == .laser && !reduceMotion ? phase * 40 : 0)
                    let spread = width * (material == .normal ? 0.022 : material == .gold ? 0.065 : 0.085)
                    shape.fill(AngularGradient(colors: rim, center: .center, angle: angle))
                        .padding(-spread * 0.4)
                        .blur(radius: spread)
                        .opacity(material == .normal ? 0.38 : 0.92)
                }
                if faceUp {
                    card.image.resizable().scaledToFit()
                    if material != .normal {
                        shape.fill(LinearGradient(colors: rim, startPoint: .topLeading, endPoint: .bottomTrailing))
                            .opacity(0.09).blendMode(.screen)
                    }
                    if sweep > 0 && sweep < 1 {
                        reflection(in: shape)
                    }
                } else {
                    back(width: width, shape: shape)
                }
                shape.strokeBorder(AngularGradient(colors: rim, center: .center),
                                   lineWidth: width * (material == .normal ? 0.009 : 0.014))
            }
        }
        .aspectRatio(75.0 / 106, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func reflection(in shape: RoundedRectangle) -> some View {
        let band: [Color] = switch material {
        case .normal: [.clear, .white.opacity(0.18), .clear]
        case .gold: [.clear, .orange.opacity(0.32), .white.opacity(0.6), .yellow.opacity(0.19), .clear]
        case .laser: [.clear, .cyan.opacity(0.36), .white.opacity(0.64), .purple.opacity(0.36),
                      .pink.opacity(0.26), .clear, .mint.opacity(0.3), .clear]
        }
        let length = material == .laser ? 0.72 : 0.46
        let x = (1.55 + length) * sweep - length - 0.28
        let light = LinearGradient(colors: band, startPoint: UnitPoint(x: x, y: 0.5),
                                   endPoint: UnitPoint(x: x + length, y: 0.5 + length * 0.24))
        return shape.fill(light).blendMode(.screen)
            .overlay { shape.strokeBorder(light, lineWidth: 5) }
    }

    private func back(width: CGFloat, shape: RoundedRectangle) -> some View {
        let foil = LinearGradient(colors: [Color(red: 0.67, green: 0.45, blue: 0.26),
                                           Color(red: 1, green: 0.91, blue: 0.73),
                                           Color(red: 0.78, green: 0.57, blue: 0.34)],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        return ZStack {
            shape.fill(RadialGradient(colors: [pack.ink, .black], center: .center,
                                      startRadius: width * 0.1, endRadius: width * 1.05))
            ornament.foregroundStyle(foil).clipShape(shape)
            shape.inset(by: width * 0.025).stroke(foil, lineWidth: width * 0.011)
            shape.inset(by: width * 0.052).stroke(foil, lineWidth: width * 0.004)
            Circle().stroke(foil, lineWidth: width * 0.012).frame(width: width * 0.44)
            Circle().stroke(foil, lineWidth: width * 0.004).frame(width: width * 0.49)
            Image(systemName: pack.mark).resizable().scaledToFit()
                .frame(width: width * 0.27, height: width * 0.27)
                .foregroundStyle(foil)
        }
    }

    // 以卡心为原点，四角共用同一组卷纹，图案与未揭晓的卡牌无关。
    private var ornament: some View {
        Canvas { context, size in
            context.translateBy(x: size.width / 2, y: size.height / 2)
            let unit = size.width / 100
            for x in [-unit, unit] {
                for y in [-unit, unit] {
                    var corner = context
                    corner.scaleBy(x: x, y: y)
                    for step in 0..<6 {
                        let d = CGFloat(step) * 3
                        var wave = Path()
                        wave.move(to: CGPoint(x: 0, y: 60 - d))
                        wave.addCurve(to: CGPoint(x: 25, y: 51 - d),
                                      control1: CGPoint(x: 9, y: 41 - d), control2: CGPoint(x: 15, y: 66 - d))
                        wave.addQuadCurve(to: CGPoint(x: 44, y: 58 - d), control: CGPoint(x: 36, y: 39 - d))
                        corner.opacity = 0.75 - Double(step) * 0.08
                        corner.stroke(wave, with: .foreground, lineWidth: step == 0 ? 1.3 : 0.55)
                    }
                    corner.opacity = 0.85
                    var flourish = Path()
                    flourish.move(to: CGPoint(x: 44, y: 0))
                    flourish.addCurve(to: CGPoint(x: 33, y: 28),
                                      control1: CGPoint(x: 25, y: 6), control2: CGPoint(x: 46, y: 23))
                    flourish.addCurve(to: CGPoint(x: 30, y: 21),
                                      control1: CGPoint(x: 21, y: 33), control2: CGPoint(x: 22, y: 18))
                    corner.stroke(flourish, with: .foreground, lineWidth: 0.8)
                    corner.fill(Path(ellipseIn: CGRect(x: 28, y: 19, width: 4, height: 4)), with: .foreground)
                }
            }
        }
    }
}
