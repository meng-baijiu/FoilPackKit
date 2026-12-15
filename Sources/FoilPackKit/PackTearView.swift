import SwiftUI

public struct PackTearView: View, Animatable {
    let pack: FoilPack

    public init(pack: FoilPack, progress: CGFloat = 0) {
        self.pack = pack
        self.progress = progress
    }

    init(pack: FoilPack, progress: CGFloat, light: Color, pulling: Bool, snap: CGFloat) {
        self.init(pack: pack, progress: progress)
        self.light = light
        self.pulling = pulling
        self.snap = snap
    }
    nonisolated var progress: CGFloat
    var light: Color = .orange
    var pulling = false

    nonisolated var snap: CGFloat = 0

    public nonisolated var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(progress, snap) }
        set { progress = newValue.first; snap = newValue.second }
    }

    var seal: FoilPack.Seal { pack.seal }

    public var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let lift = size.height * 0.24
            Canvas { context, _ in
                context.translateBy(x: 0, y: lift)
                let pack = context.resolve(self.pack.image)
                let rect = CGRect(origin: .zero, size: size)
                let p = min(1, max(0, progress))
                guard p > 0 else {
                    printPouch(in: context, pack: pack, rect: rect)
                    return
                }
                let tension = sin(p * .pi) * (pulling ? 1.8 : 0.32)
                let strain = pulling && p < 1 ? max(0, (p - 0.9) * 10) : 0
                let recoil = sin(snap * 3.5 * .pi) * pow(1 - snap, 2)
                context.translateBy(x: size.width * (strain * 0.025 - recoil * 0.045),
                                    y: size.height * (recoil * 0.065 - strain * 0.015))
                context.rotate(by: .degrees(2.7 * recoil - 1.2 * strain))
                let left = seal.inset * size.width
                let tip = left + (size.width - 2 * left) * p
                let seam = size.height * seal.base
                context.translateBy(x: -size.width * 0.009 * tension, y: size.height * 0.006 * tension)
                context.rotate(by: .degrees(-0.65 * tension))
                drawBody(in: context, pack: pack, rect: rect, left: left, tip: tip, seam: seam)
            }
            .frame(width: size.width * 1.65, height: size.height + lift)
            .offset(y: -lift)
        }
        .accessibilityHidden(true)
    }

    private func printPouch(in context: GraphicsContext, pack: GraphicsContext.ResolvedImage,
                            rect: CGRect, stripOnly: Bool = false) {
        // 保留原包装的压纹和反光，中央彩印逐渐过渡到深灰铝箔。
        var foil = context
        foil.addFilter(.saturation(0.04))
        foil.addFilter(.brightness(-0.23))
        foil.draw(pack, in: rect)
        guard !stripOnly else { return }
        var artwork = context
        artwork.clipToLayer { mask in
            let center = CGPoint(x: rect.midX, y: rect.height * 0.49)
            mask.fill(Path(rect), with: .radialGradient(
                Gradient(stops: [.init(color: .white, location: 0),
                                 .init(color: .white.opacity(0.84), location: 0.48),
                                 .init(color: .clear, location: 1)]),
                center: center, startRadius: 0, endRadius: rect.width * 0.49))
        }
        artwork.draw(pack, in: rect)
        let y = rect.height * seal.base
        let left = rect.width * seal.inset
        var guide = Path()
        guide.move(to: CGPoint(x: left, y: y))
        guide.addLine(to: CGPoint(x: rect.width - left, y: y))
        context.stroke(guide, with: .color(.white.opacity(0.64)),
                       style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
    }

    private func drawBody(in context: GraphicsContext, pack: GraphicsContext.ResolvedImage,
                          rect: CGRect, left: CGFloat, tip: CGFloat, seam: CGFloat) {
        let w = rect.width
        let flare = min(1, max(0, (progress - 0.66) / 0.34))
        let gap = min((tip - left) * 0.12, w * (0.012 + 0.038 * flare))
        var edge = Path()
        edge.move(to: CGPoint(x: left, y: seam))
        // 锯齿由原图横坐标决定，拖动时已撕开的部分不会抖动。
        for i in 1...76 {
            let x = left + CGFloat(i) * w / 76
            if x >= tip { break }
            let tooth = sin(CGFloat(i) * 4.2) + sin(CGFloat(i) * 1.77)
            edge.addLine(to: CGPoint(x: x, y: seam + tooth * w * 0.003))
        }
        edge.addLine(to: CGPoint(x: tip, y: seam))
        var body = edge
        body.addLine(to: CGPoint(x: tip, y: 0))
        body.addLine(to: CGPoint(x: w, y: 0))
        body.addLine(to: CGPoint(x: w, y: rect.height))
        body.addLine(to: CGPoint(x: 0, y: rect.height))
        body.addLine(to: CGPoint(x: 0, y: seam))
        body.closeSubpath()
        var bag = context
        bag.clip(to: body)
        printPouch(in: bag, pack: pack, rect: rect)

        let fold = min(tip - left, w - left - tip) * (pulling ? 0.69 : 0.30)
        for i in 0..<5 {
            var wrinkle = Path()
            let x = tip - fold * CGFloat(i - 2) * 0.37
            wrinkle.move(to: CGPoint(x: tip, y: seam))
            wrinkle.addLine(to: CGPoint(x: x, y: seam + fold * (i.isMultiple(of: 2) ? 0.75 : 1.2)))
            wrinkle.addLine(to: CGPoint(x: tip + fold * 0.09, y: seam))
            bag.fill(wrinkle, with: .color(i.isMultiple(of: 2) ? .black.opacity(0.30) : .white.opacity(0.23)))
        }

        var foil = edge
        foil.addQuadCurve(to: CGPoint(x: left, y: seam - gap * 0.42),
                          control: CGPoint(x: (tip + left) / 2, y: seam - gap * 1.5))
        foil.closeSubpath()
        let lining = context
        lining.fill(foil, with: .linearGradient(
            Gradient(colors: [.gray, .white, .gray, .white, .gray, .white, .black]),
            startPoint: CGPoint(x: left, y: seam), endPoint: CGPoint(x: tip, y: seam - gap)))
        // 白色高光跟随撕口，最后三分之一才显露材质色。
        let spark = CGPoint(x: tip, y: seam)
        var glow = context
        glow.blendMode = .plusLighter
        glow.fill(Path(rect), with: .radialGradient(
            Gradient(colors: [.white, .white.opacity(0.42), .clear]),
            center: spark, startRadius: 0, endRadius: w * 0.078))
        if flare > 0 {
            let center = CGPoint(x: left + (tip - left) * 0.6, y: seam)
            glow.opacity = flare
            let field = rect.insetBy(dx: -w * 0.15, dy: -w * 0.3)
            glow.fill(Path(field), with: .radialGradient(
                Gradient(colors: [light.opacity(0.85), light.opacity(0.3), .clear]),
                center: center, startRadius: 0, endRadius: w * 0.46))
            glow.addFilter(.blur(radius: w * 0.045))
            glow.stroke(edge, with: .color(light), lineWidth: gap * 2.8)
        }
        lining.stroke(edge, with: .color(.white), lineWidth: w * (0.004 + flare * 0.008))

        if snap > 0 && snap < 1 {
            burst(in: context, width: w, seam: seam)
        }

        // 共用同一条撕裂线。右端固定在裂口，左端随拉开的长度抬起。
        let release = min(1, snap * 2)
        let flight = 1 - pow(1 - release, 2)
        let angle = min(1, (tip - left) / (w * 0.16)) * (0.14 + 0.11 * flare)
        var strip = context
        strip.translateBy(x: tip + flight * w * 0.79, y: -flight * w * 0.29)
        strip.rotate(by: .degrees(-flight * 19))
        strip.concatenate(CGAffineTransform(a: cos(angle), b: sin(angle), c: 0, d: 1, tx: 0, ty: 0))
        strip.translateBy(x: -tip, y: 0)
        strip.opacity = 1 - release * release
        var flap = edge
        flap.addLine(to: CGPoint(x: tip, y: 0))
        flap.addLine(to: .zero)
        flap.addLine(to: CGPoint(x: 0, y: seam))
        flap.closeSubpath()
        strip.clip(to: flap)
        printPouch(in: strip, pack: pack, rect: rect, stripOnly: true)
        let band = CGRect(x: left, y: seal.top * rect.height, width: tip - left,
                          height: seam - seal.top * rect.height)
        strip.fill(Path(band), with: .linearGradient(
            Gradient(colors: [.clear, .white.opacity(0.24), .black.opacity(0.22), .clear]),
            startPoint: CGPoint(x: left, y: seam), endPoint: CGPoint(x: tip, y: seam)))
        strip.stroke(edge, with: .color(.white.opacity(0.75)), lineWidth: w * 0.006)
    }
    private func burst(in context: GraphicsContext, width: CGFloat, seam: CGFloat) {
        var flash = context
        flash.translateBy(x: width * 0.5, y: seam)
        flash.blendMode = .plusLighter
        let strength = min(1, snap * 11) * pow(1 - snap, 2)
        flash.opacity = strength
        let radius = width * 0.65
        flash.scaleBy(x: 1, y: 0.38 + snap * 0.5)
        flash.fill(Path(CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2)),
                   with: .radialGradient(Gradient(colors: [.white, light, .clear]),
                                         center: .zero, startRadius: 0, endRadius: radius))
        let flight = 1 - pow(1 - snap, 2)
        flash.opacity = 1 - snap * snap
        for i in 0..<25 {
            let seed = CGFloat(i) * 2.4
            let x = width * (CGFloat(i) / 24 - 0.5)
            let y = width * (0.21 * snap * snap - (0.37 + 0.19 * cos(seed)) * flight)
            let tail = CGPoint(x: x * (0.68 + 0.38 * flight), y: y)
            var spark = Path()
            spark.move(to: tail)
            spark.addLine(to: CGPoint(x: tail.x + x * 0.045, y: tail.y - width * 0.06 * (1 - snap)))
            flash.stroke(spark, with: .color(i.isMultiple(of: 3) ? light : .white), lineWidth: 1.4)
        }
    }
}
