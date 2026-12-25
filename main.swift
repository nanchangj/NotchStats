import Cocoa
import LocalAuthentication
import Darwin
import ServiceManagement
import ObjectiveC
import EventKit

// MARK: - 黑白主题：系统控件（复选框/滑块/弹窗/焦点环）也强制灰阶
extension NSColor {
    @objc class func bw_controlAccentColor() -> NSColor { NSColor(calibratedWhite: 0.86, alpha: 1) }
    @objc class func bw_selectedContentBackgroundColor() -> NSColor { NSColor(calibratedWhite: 0.32, alpha: 1) }
    @objc class func bw_selectedTextBackgroundColor() -> NSColor { NSColor(calibratedWhite: 0.40, alpha: 1) }
    @objc class func bw_keyboardFocusIndicatorColor() -> NSColor { NSColor(calibratedWhite: 0.82, alpha: 1) }

    static func installBWGrayscaleControls() {
        let pairs = [
            ("controlAccentColor", "bw_controlAccentColor"),
            ("selectedContentBackgroundColor", "bw_selectedContentBackgroundColor"),
            ("selectedTextBackgroundColor", "bw_selectedTextBackgroundColor"),
            ("keyboardFocusIndicatorColor", "bw_keyboardFocusIndicatorColor")
        ]
        for (orig, repl) in pairs {
            guard let a = class_getClassMethod(NSColor.self, Selector((orig))),
                  let b = class_getClassMethod(NSColor.self, Selector((repl))) else { continue }
            method_exchangeImplementations(a, b)
        }
    }
}

final class KeyPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    var onScroll: ((NSEvent) -> Void)?
    override func scrollWheel(with event: NSEvent) {
        onScroll?(event)
        super.scrollWheel(with: event)
    }
}

// MARK: - Daisy 风格主题（深空霓虹）
struct DaisyPalette {
    let primary: NSColor; let secondary: NSColor; let accent: NSColor; let success: NSColor; let danger: NSColor
    let surfaceTop: NSColor; let surfaceBottom: NSColor; let cardFill: NSColor
}

enum DaisyTheme: String, CaseIterable {
    case mono, neon, warm, cool

    var title: String {
        switch self {
        case .mono: return "黑白（默认）"
        case .neon: return "深空霓虹"
        case .warm: return "暖灰"
        case .cool: return "冷灰"
        }
    }

    var palette: DaisyPalette {
        switch self {
        case .mono:
            return DaisyPalette(primary: NSColor(calibratedWhite: 0.94, alpha: 1), secondary: NSColor(calibratedWhite: 0.72, alpha: 1),
                                accent: NSColor(calibratedWhite: 0.82, alpha: 1), success: NSColor(calibratedWhite: 0.88, alpha: 1),
                                danger: NSColor(calibratedWhite: 0.62, alpha: 1), surfaceTop: NSColor(calibratedWhite: 0.14, alpha: 0.58),
                                surfaceBottom: NSColor(calibratedWhite: 0.05, alpha: 0.46), cardFill: NSColor(calibratedWhite: 0.16, alpha: 0.54))
        case .neon:
            return DaisyPalette(primary: NSColor(calibratedRed: 0.133, green: 0.827, blue: 0.933, alpha: 1),
                                secondary: NSColor(calibratedRed: 0.655, green: 0.545, blue: 0.980, alpha: 1),
                                accent: NSColor(calibratedRed: 0.984, green: 0.749, blue: 0.141, alpha: 1),
                                success: NSColor(calibratedRed: 0.204, green: 0.827, blue: 0.600, alpha: 1),
                                danger: NSColor(calibratedRed: 0.984, green: 0.443, blue: 0.522, alpha: 1),
                                surfaceTop: NSColor(calibratedRed: 0.10, green: 0.14, blue: 0.25, alpha: 0.55),
                                surfaceBottom: NSColor(calibratedRed: 0.08, green: 0.07, blue: 0.17, alpha: 0.42),
                                cardFill: NSColor(calibratedRed: 0.12, green: 0.16, blue: 0.28, alpha: 0.52))
        case .warm:
            return DaisyPalette(primary: NSColor(calibratedWhite: 0.96, alpha: 1), secondary: NSColor(calibratedRed: 0.84, green: 0.72, blue: 0.56, alpha: 1),
                                accent: NSColor(calibratedRed: 0.94, green: 0.76, blue: 0.48, alpha: 1), success: NSColor(calibratedRed: 0.78, green: 0.82, blue: 0.62, alpha: 1),
                                danger: NSColor(calibratedRed: 0.90, green: 0.58, blue: 0.48, alpha: 1), surfaceTop: NSColor(calibratedRed: 0.17, green: 0.14, blue: 0.11, alpha: 0.60),
                                surfaceBottom: NSColor(calibratedRed: 0.08, green: 0.065, blue: 0.05, alpha: 0.48), cardFill: NSColor(calibratedRed: 0.20, green: 0.16, blue: 0.12, alpha: 0.55))
        case .cool:
            return DaisyPalette(primary: NSColor(calibratedRed: 0.64, green: 0.82, blue: 0.96, alpha: 1), secondary: NSColor(calibratedRed: 0.64, green: 0.74, blue: 0.92, alpha: 1),
                                accent: NSColor(calibratedRed: 0.76, green: 0.84, blue: 0.94, alpha: 1), success: NSColor(calibratedRed: 0.66, green: 0.86, blue: 0.82, alpha: 1),
                                danger: NSColor(calibratedRed: 0.88, green: 0.68, blue: 0.74, alpha: 1), surfaceTop: NSColor(calibratedRed: 0.10, green: 0.13, blue: 0.18, alpha: 0.60),
                                surfaceBottom: NSColor(calibratedRed: 0.05, green: 0.07, blue: 0.10, alpha: 0.48), cardFill: NSColor(calibratedRed: 0.13, green: 0.16, blue: 0.22, alpha: 0.55))
        }
    }
}

enum Daisy {
    static var theme: DaisyTheme = .mono
    static var primary: NSColor { theme.palette.primary }
    static var secondary: NSColor { theme.palette.secondary }
    static var accent: NSColor { theme.palette.accent }
    static var success: NSColor { theme.palette.success }
    static var danger: NSColor { theme.palette.danger }
    static var surfaceTop: NSColor { theme.palette.surfaceTop }
    static var surfaceBottom: NSColor { theme.palette.surfaceBottom }
    static var cardFill: NSColor { theme.palette.cardFill }
    static let cardBorder = NSColor.white.withAlphaComponent(0.10)
    static let muted = NSColor.white.withAlphaComponent(0.52)
    static let faint = NSColor.white.withAlphaComponent(0.35)
}

final class DaisyBackdropView: NSView {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let base = NSGradient(colors: [Daisy.surfaceTop, NSColor(calibratedWhite: 0.07, alpha: 0.38), Daisy.surfaceBottom])!
        base.draw(in: bounds, angle: -90)
        // 主题光晕（黑白主题下就是银灰）
        let glowStrength: CGFloat = Daisy.theme == .mono ? 1.0 : 0.85
        if let g = NSGradient(colors: [Daisy.primary.withAlphaComponent(0.13 * glowStrength), NSColor.clear]) {
            g.draw(in: NSBezierPath(ovalIn: NSRect(x: -110, y: bounds.height - 150, width: 330, height: 330)), relativeCenterPosition: .zero)
        }
        if let g = NSGradient(colors: [Daisy.secondary.withAlphaComponent(0.11 * glowStrength), NSColor.clear]) {
            g.draw(in: NSBezierPath(ovalIn: NSRect(x: bounds.width - 220, y: bounds.height - 190, width: 360, height: 360)), relativeCenterPosition: .zero)
        }
        // 底部轻微压暗，托住卡片和按钮
        NSColor.black.withAlphaComponent(0.18).setFill()
        NSBezierPath(rect: NSRect(x: 0, y: 0, width: bounds.width, height: 70)).fill()
    }
}

// MARK: - 背景天气效果（默认雪；可选雨 / 日出 / 月亮 / 按时间）
final class WeatherEffectView: NSView {
    enum Kind: String { case snow, rain, sunrise, moon, auto, off }
    private struct Particle {
        var x: CGFloat; var y: CGFloat; var vy: CGFloat; var vx: CGFloat
        var size: CGFloat; var phase: CGFloat; var alpha: CGFloat; var length: CGFloat
    }
    var kind: Kind = .snow { didSet { rebuild() } }
    private var particles: [Particle] = []
    private var timer: Timer?
    private var lastTime: CFTimeInterval = CACurrentMediaTime()
    private var clock: CGFloat = 0
    private var lastEffective: Kind?
    var paused = false
    private let snowColumns = 18
    private var snowHeights: [CGFloat] = []
    private let maxPileHeight: CGFloat = 500

    override var isFlipped: Bool { true }
    override var isOpaque: Bool { false }

    // 积雪覆盖的区域由雪层接管点击：单击不误触下方按钮，双击由本地监听清雪
    override func hitTest(_ point: NSPoint) -> NSView? {
        let local = convert(point, from: superview)
        if isPointOnSnowPile(local) { return self }
        return nil
    }
    override func mouseDown(with event: NSEvent) {
        // 单击雪面不做任何事；双击清除由 AppDelegate 的本地事件监听处理
    }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        startTimer()
    }
    required init?(coder: NSCoder) { fatalError() }
    deinit { timer?.invalidate() }

    func setKind(_ raw: String) {
        kind = Kind(rawValue: raw) ?? .snow
    }

    func isPointOnSnowPile(_ point: NSPoint) -> Bool {
        guard effectiveKind == .snow, bounds.contains(point), snowHeights.contains(where: { $0 > 0.2 }) else { return false }
        let surface = bounds.height - pileHeight(at: point.x)
        return point.y >= surface - 8
    }

    /// 双击雪堆/雪花是否命中（用于清除积雪）
    func isPointOnSnow(_ point: NSPoint) -> Bool {
        guard effectiveKind == .snow, bounds.contains(point) else { return false }
        if isPointOnSnowPile(point) { return true }
        for p in particles {
            let dx = point.x - p.x, dy = point.y - p.y
            if dx * dx + dy * dy <= max(7, p.size + 4) * max(7, p.size + 4) { return true }
        }
        return false
    }

    /// 双击清除所有积雪，雪继续下
    func clearSnow() {
        snowHeights = [CGFloat](repeating: 0, count: snowColumns)
        for i in particles.indices {
            particles[i].y = -.random(in: 10...240)
            particles[i].x = .random(in: 0...max(1, bounds.width))
        }
        needsDisplay = true
    }

    private var effectiveKind: Kind {
        if kind != .auto { return kind }
        let h = Calendar.current.component(.hour, from: Date())
        if h >= 5 && h < 8 { return .sunrise }
        if h >= 19 || h < 5 { return .moon }
        return .snow
    }

    private static let flakeImage: CGImage? = WeatherEffectView.makeFlakeImage()

    /// 预渲染 96px 六角雪花贴图：每帧只做贴图旋转/缩放，比每帧重建 18 段贝塞尔路径省很多
    private static func makeFlakeImage() -> CGImage? {
        let size = 96
        guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let ctx = NSGraphicsContext(bitmapImageRep: rep) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = ctx
        defer { NSGraphicsContext.restoreGraphicsState() }
        let c = NSPoint(x: 48, y: 48)
        let r: CGFloat = 40
        let path = NSBezierPath()
        for arm in 0..<6 {
            let a = CGFloat(arm) * .pi / 3
            let ux = cos(a), uy = sin(a)
            path.move(to: c)
            path.line(to: NSPoint(x: c.x + ux * r, y: c.y + uy * r))
            let bx = c.x + ux * r * 0.56, by = c.y + uy * r * 0.56
            for sgn in [-1.0, 1.0] {
                let ba = a + sgn * 0.72
                path.move(to: NSPoint(x: bx, y: by))
                path.line(to: NSPoint(x: bx + cos(ba) * r * 0.40, y: by + sin(ba) * r * 0.40))
            }
        }
        path.lineWidth = 2.4
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        NSColor.white.setStroke()
        path.stroke()
        NSColor.white.setFill()
        NSBezierPath(ovalIn: NSRect(x: c.x - 4.5, y: c.y - 4.5, width: 9, height: 9)).fill()
        return rep.cgImage
    }

    private func startTimer() {
        timer?.invalidate()
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func tick() {
        guard !paused, let window = window, window.isVisible, effectiveKind != .off else { return }
        let now = CACurrentMediaTime()
        let dt = min(0.05, max(0.001, CGFloat(now - lastTime)))
        lastTime = now
        clock += dt
        let k = effectiveKind
        if lastEffective != nil, lastEffective != k { rebuild() }
        lastEffective = k
        if k == .snow || k == .rain { updateParticles(dt: dt) }
        needsDisplay = true
    }

    private func rebuild() {
        let k = effectiveKind
        let w = max(1, bounds.width), h = max(1, bounds.height)
        lastEffective = k
        snowHeights = [CGFloat](repeating: 0, count: snowColumns)
        switch k {
        case .snow:
            var flakes: [Particle] = (0..<64).map { _ in
                let r = CGFloat.random(in: 2.0...4.4)
                return Particle(x: .random(in: 0...w), y: .random(in: (-h)...h), vy: .random(in: 24...60), vx: .random(in: (-12)...12), size: r, phase: .random(in: 0...6.28), alpha: .random(in: 0.30...0.86), length: 0)
            }
            // 前景大雪花：低透明度，增加层次
            flakes += (0..<8).map { _ in
                Particle(x: .random(in: 0...w), y: .random(in: (-h)...h), vy: .random(in: 16...30), vx: .random(in: (-7)...7), size: .random(in: 5.5...8.2), phase: .random(in: 0...6.28), alpha: .random(in: 0.10...0.20), length: 0)
            }
            particles = flakes
        case .rain:
            particles = (0..<38).map { _ in
                Particle(x: .random(in: 0...w), y: .random(in: (-h)...h), vy: .random(in: 220...420), vx: .random(in: (-70)...(-28)), size: .random(in: 0.6...1.3), phase: 0, alpha: .random(in: 0.12...0.34), length: .random(in: 7...17))
            }
        default:
            particles = []
        }
        needsDisplay = true
    }

    private func pileHeight(at x: CGFloat) -> CGFloat {
        guard !snowHeights.isEmpty else { return 0 }
        let w = max(1, bounds.width)
        let pos = max(0, min(1, x / w)) * CGFloat(snowColumns - 1)
        let i = Int(pos), f = pos - CGFloat(i)
        let a = snowHeights[min(snowColumns - 1, i)]
        let b = snowHeights[min(snowColumns - 1, i + 1)]
        return a + (b - a) * f
    }

    private func addSnow(at x: CGFloat, amount: CGFloat) {
        guard !snowHeights.isEmpty else { return }
        let w = max(1, bounds.width)
        let col = max(0, min(snowColumns - 1, Int(x / w * CGFloat(snowColumns))))
        snowHeights[col] = min(maxPileHeight, snowHeights[col] + amount)
        // 相邻列少量堆高，形成自然的小雪堆
        if col > 0 { snowHeights[col - 1] = min(maxPileHeight, snowHeights[col - 1] + amount * 0.32) }
        if col < snowColumns - 1 { snowHeights[col + 1] = min(maxPileHeight, snowHeights[col + 1] + amount * 0.32) }
    }

    private func updateParticles(dt: CGFloat) {
        let w = max(1, bounds.width), h = max(1, bounds.height)
        for i in particles.indices {
            let v = effectiveKind
            if v == .snow {
                particles[i].y += particles[i].vy * dt
                particles[i].x += (particles[i].vx + sin(clock * 0.9 + particles[i].phase) * 9) * dt
                let ground = h - pileHeight(at: particles[i].x)
                if particles[i].y >= ground {
                    addSnow(at: particles[i].x, amount: .random(in: 2.2...3.2))
                    particles[i].y = -.random(in: 6...70)
                    particles[i].x = .random(in: 0...w)
                }
            } else {
                particles[i].y += particles[i].vy * dt
                particles[i].x += particles[i].vx * dt
                if particles[i].y > h + 20 { particles[i].y = -20; particles[i].x = .random(in: 0...w) }
            }
            if particles[i].x < -10 { particles[i].x = w + 10 }
            if particles[i].x > w + 10 { particles[i].x = -10 }
        }
    }

    override func layout() {
        super.layout()
        rebuild()
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.clear(bounds)
        let k = effectiveKind
        switch k {
        case .snow:
            drawSnowPile()
            for p in particles { drawSnowflake(p, in: ctx) }
        case .rain:
            for p in particles {
                let path = NSBezierPath()
                path.move(to: NSPoint(x: p.x, y: p.y))
                path.line(to: NSPoint(x: p.x + p.vx * 0.035, y: p.y + p.length))
                path.lineWidth = p.size
                path.lineCapStyle = .round
                NSColor(calibratedWhite: 0.761, alpha: p.alpha).setStroke()
                path.stroke()
            }
        case .sunrise:
            drawSunrise()
        case .moon:
            drawMoon()
        default:
            break
        }
    }

    /// 六角雪花：优先贴图旋转（性能），贴图不可用时回退为路径绘制
    private func drawSnowflake(_ p: Particle, in ctx: CGContext) {
        let alpha = p.alpha * (0.80 + 0.20 * sin(clock * 1.1 + p.phase))
        if let img = WeatherEffectView.flakeImage {
            let side = p.size * 2.4
            ctx.saveGState()
            ctx.translateBy(x: p.x, y: p.y)
            ctx.rotate(by: clock * 0.32 + p.phase)
            ctx.setAlpha(alpha)
            ctx.draw(img, in: CGRect(x: -side / 2, y: -side / 2, width: side, height: side))
            ctx.restoreGState()
            return
        }
        let cx = p.x, cy = p.y
        let r = p.size
        let a0 = clock * 0.32 + p.phase
        let path = NSBezierPath()
        for arm in 0..<6 {
            let a = a0 + CGFloat(arm) * .pi / 3
            let ux = cos(a), uy = sin(a)
            let tip = NSPoint(x: cx + ux * r, y: cy + uy * r)
            path.move(to: NSPoint(x: cx, y: cy))
            path.line(to: tip)
            let bx = cx + ux * r * 0.56, by = cy + uy * r * 0.56
            for s in [-1.0, 1.0] {
                let ba = a + s * 0.72
                path.move(to: NSPoint(x: bx, y: by))
                path.line(to: NSPoint(x: bx + cos(ba) * r * 0.40, y: by + sin(ba) * r * 0.40))
            }
        }
        path.lineWidth = max(0.75, r * 0.18)
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        NSColor.white.withAlphaComponent(alpha).setStroke()
        path.stroke()
        NSColor.white.withAlphaComponent(alpha * 0.7).setFill()
        NSBezierPath(ovalIn: NSRect(x: cx - r * 0.17, y: cy - r * 0.17, width: r * 0.34, height: r * 0.34)).fill()
    }

    private func drawSnowPile() {
        guard !snowHeights.isEmpty, snowHeights.contains(where: { $0 > 0.15 }) else { return }
        let w = bounds.width, h = bounds.height
        let path = NSBezierPath()
        path.move(to: NSPoint(x: 0, y: h + 1))
        for i in 0..<snowColumns {
            let x = CGFloat(i) / CGFloat(snowColumns - 1) * w
            let y = h - snowHeights[i]
            if i == 0 { path.line(to: NSPoint(x: x, y: y)) } else { path.line(to: NSPoint(x: x, y: y)) }
        }
        path.line(to: NSPoint(x: w, y: h - snowHeights[snowColumns - 1]))
        path.line(to: NSPoint(x: w, y: h + 1))
        path.close()
        let grad = NSGradient(colors: [NSColor(calibratedWhite: 0.977, alpha: 0.92), NSColor(calibratedWhite: 0.829, alpha: 0.72)])!
        grad.draw(in: path, angle: 90)
        // 雪面高光
        let top = NSBezierPath()
        for i in 0..<snowColumns {
            let x = CGFloat(i) / CGFloat(snowColumns - 1) * w
            let y = h - snowHeights[i]
            if i == 0 { top.move(to: NSPoint(x: x, y: y)) } else { top.line(to: NSPoint(x: x, y: y)) }
        }
        top.lineWidth = 1.1
        top.lineCapStyle = .round
        NSColor.white.withAlphaComponent(0.75).setStroke()
        top.stroke()
        // 雪堆上的小亮点
        for i in stride(from: 1, to: snowColumns - 1, by: 3) {
            let x = CGFloat(i) / CGFloat(snowColumns - 1) * w + 3
            let y = h - snowHeights[i] + 3
            NSColor.white.withAlphaComponent(0.55).setFill()
            NSBezierPath(ovalIn: NSRect(x: x, y: y, width: 1.5, height: 1.5)).fill()
        }
        // 雪堆较高时提示如何清除，避免看起来像卡死
        if let maxH = snowHeights.max(), maxH > 130 {
            let text = "❄ 双击雪面清除积雪" as NSString
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 10.5, weight: .semibold),
                .foregroundColor: NSColor.white.withAlphaComponent(0.62)
            ]
            let sz = text.size(withAttributes: attrs)
            text.draw(at: NSPoint(x: (w - sz.width) / 2, y: h - maxH / 2 - sz.height / 2), withAttributes: attrs)
        }
    }

    private func drawSunrise() {
        let w = bounds.width
        let cy: CGFloat = 96
        let cx: CGFloat = 72
        for (r, a) in [(CGFloat(180), CGFloat(0.10)), (120, 0.12), (78, 0.16), (44, 0.20)] {
            let p = NSBezierPath(ovalIn: NSRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
            NSColor(calibratedWhite: 0.751, alpha: a).setFill(); p.fill()
        }
        NSColor(calibratedWhite: 0.864, alpha: 0.35).setFill()
        NSBezierPath(ovalIn: NSRect(x: cx - 27, y: cy - 27, width: 54, height: 54)).fill()
        if let g = NSGradient(colors: [NSColor(calibratedWhite: 0.624, alpha: 0.0), NSColor(calibratedWhite: 0.624, alpha: 0.13)]) {
            g.draw(in: NSRect(x: 0, y: cy - 30, width: w, height: 80), angle: 90)
        }
    }

    private func drawMoon() {
        let w = bounds.width
        for i in 0..<26 {
            let x = CGFloat((i * 83 + 37) % max(1, Int(w - 30))) + 12
            let y = CGFloat((i * 47 + 19) % 250) + 10
            let a = 0.18 + 0.32 * (0.5 + 0.5 * sin(clock * 1.1 + CGFloat(i) * 1.7))
            NSColor.white.withAlphaComponent(a).setFill()
            NSBezierPath(ovalIn: NSRect(x: x, y: y, width: 1.4, height: 1.4)).fill()
        }
        let mx: CGFloat = w - 58, my: CGFloat = 68
        for (r, a) in [(CGFloat(58), CGFloat(0.08)), (40, 0.11), (28, 0.14)] {
            NSColor(calibratedWhite: 0.897, alpha: a).setFill()
            NSBezierPath(ovalIn: NSRect(x: mx - r, y: my - r, width: r * 2, height: r * 2)).fill()
        }
        let moon = NSBezierPath()
        moon.appendOval(in: NSRect(x: mx - 19, y: my - 19, width: 38, height: 38))
        moon.appendOval(in: NSRect(x: mx - 8, y: my - 25, width: 37, height: 37))
        moon.windingRule = .evenOdd
        NSColor(calibratedWhite: 0.957, alpha: 0.62).setFill()
        moon.fill()
    }
}

final class DaisyButton: NSButton {
    init(title: String, symbol: String, target: AnyObject?, action: Selector, fill: NSColor) {
        super.init(frame: .zero)
        isBordered = false
        focusRingType = .none
        wantsLayer = true
        layer?.cornerRadius = 9
        layer?.backgroundColor = fill.withAlphaComponent(0.24).cgColor
        layer?.borderWidth = 0.8
        layer?.borderColor = fill.withAlphaComponent(0.50).cgColor
        font = NSFont.systemFont(ofSize: 10, weight: .semibold)
        contentTintColor = .white
        image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
        imageScaling = .scaleProportionallyDown
        imagePosition = .imageLeading
        imageHugsTitle = true
        attributedTitle = NSAttributedString(string: title, attributes: [.font: NSFont.systemFont(ofSize: 10, weight: .semibold), .foregroundColor: NSColor.white.withAlphaComponent(0.92)])
        self.target = target
        self.action = action
    }
    required init?(coder: NSCoder) { fatalError() }
}

func loadGitHubLogo() -> NSImage? {
    if let url = Bundle.main.url(forResource: "logo-github", withExtension: "png"), let img = NSImage(contentsOf: url) {
        img.isTemplate = true
        return img
    }
    return NSImage(systemSymbolName: "chevron.left.forwardslash.chevron.right", accessibilityDescription: "GitHub")
}

final class DaisySegmentedControl: NSSegmentedControl {
    var onHoverSegment: ((Int) -> Void)?
    private var hoverTracking: NSTrackingArea?
    private var displaySegment: CGFloat = 0
    private var lastAnimatedSegment = 0
    private var animTimer: Timer?
    private var animStart: CFTimeInterval = 0
    private var animFrom: CGFloat = 0
    private var animTo: CGFloat = 0
    private var animStretch: CGFloat = 0
    private var animating = false
    private var followTarget: CGFloat?
    private var followTimer: Timer?
    private var followMode = false
    private var followLastTarget: CGFloat = 0

    /// 程序设置 selectedSegment 时同步高亮药丸；否则会出现“选中 15m 但药丸停在 1m、15m 深色字落在深色底上看不见”的问题。
    override var selectedSegment: Int {
        didSet {
            if !animating && !followMode {
                displaySegment = CGFloat(selectedSegment)
                lastAnimatedSegment = selectedSegment
                animStretch = 0
                needsDisplay = true
            }
        }
    }

    func animateToCurrentSelection() {
        followMode = false
        followTarget = nil
        followTimer?.invalidate(); followTimer = nil
        let new = selectedSegment
        guard new != lastAnimatedSegment || abs(displaySegment - CGFloat(new)) > 0.01 else { return }
        lastAnimatedSegment = new
        animFrom = displaySegment
        animTo = CGFloat(new)
        animStart = CACurrentMediaTime()
        animStretch = 0
        animating = true
        animTimer?.invalidate()
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.stepAnimation() }
        RunLoop.main.add(t, forMode: .common)
        animTimer = t
        stepAnimation()
    }

    private func startFollowIfNeeded() {
        guard !followMode else { return }
        followMode = true
        followLastTarget = displaySegment
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.stepFollow() }
        RunLoop.main.add(t, forMode: .common)
        followTimer = t
    }

    private func stepFollow() {
        guard followMode, let target = followTarget else { return }
        let speed = abs(target - followLastTarget)
        followLastTarget = target
        displaySegment += (target - displaySegment) * 0.72
        animStretch = max(animStretch * 0.72, min(0.18, speed * 0.85))
        needsDisplay = true
    }

    private func stepAnimation() {
        let dur = 0.42
        let raw = CGFloat((CACurrentMediaTime() - animStart) / dur)
        let p = max(0, min(1, raw))
        // easeOutBack
        let back: CGFloat = 1.1
        let q = p - 1
        let e = 1 + (back + 1) * q * q * q + back * q * q
        displaySegment = animFrom + (animTo - animFrom) * e
        animStretch = CGFloat(sin(Double.pi * Double(p))) * 0.14
        needsDisplay = true
        if p >= 1 {
            animTimer?.invalidate(); animTimer = nil
            displaySegment = animTo
            animStretch = 0
            animating = false
            needsDisplay = true
        }
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let t = hoverTracking { removeTrackingArea(t) }
        let t = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .mouseMoved, .activeAlways, .inVisibleRect], owner: self, userInfo: nil)
        addTrackingArea(t)
        hoverTracking = t
    }
    override func mouseMoved(with event: NSEvent) {
        let n = max(1, segmentCount)
        let p = convert(event.locationInWindow, from: nil)
        let i = max(0, min(n - 1, Int(p.x / max(1, bounds.width) * CGFloat(n))))
        let target = max(0, min(CGFloat(n - 1), p.x / max(1, bounds.width) * CGFloat(n)))
        animTimer?.invalidate(); animTimer = nil; animating = false
        followTarget = target
        startFollowIfNeeded()
        onHoverSegment?(i)
    }
    override func mouseExited(with event: NSEvent) {
        onHoverSegment?(-1)
        animateToCurrentSelection()
    }

    override func draw(_ dirtyRect: NSRect) {
        let n = max(1, segmentCount)
        let track = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 1), xRadius: 10, yRadius: 10)
        NSColor.white.withAlphaComponent(0.055).setFill(); track.fill()
        NSColor.white.withAlphaComponent(0.08).setStroke(); track.lineWidth = 0.8; track.stroke()
        let segW = bounds.width / CGFloat(n)
        let stretch = animStretch * segW
        let pillRect = NSRect(x: displaySegment * segW + 2 - stretch / 2, y: 2.5, width: segW - 4 + stretch, height: bounds.height - 5)
        let pill = NSBezierPath(roundedRect: pillRect, xRadius: 7.5, yRadius: 7.5)
        if let g = NSGradient(colors: [Daisy.primary.withAlphaComponent(0.92), Daisy.primary.withAlphaComponent(0.48)]) {
            g.draw(in: pill, angle: 0)
        } else { Daisy.primary.setFill(); pill.fill() }
        Daisy.primary.withAlphaComponent(0.7).setStroke(); pill.lineWidth = 0.8; pill.stroke()
        for i in 0..<n {
            let r = NSRect(x: CGFloat(i) * segW + 2, y: 2.5, width: segW - 4, height: bounds.height - 5)
            let active = i == selectedSegment
            // 高亮药丸会跟随鼠标悬停；文字深浅必须按“药丸是否在它下面”判断，
            // 否则选中 15m 后把鼠标移到别的段，15m 的深色字会落在深色底上“消失”。
            let underPill = abs(displaySegment - CGFloat(i)) < 0.55
            let label = (label(forSegment: i) ?? "") as NSString
            let textColor: NSColor
            if underPill {
                textColor = NSColor(calibratedWhite: 0.073, alpha: 1)
            } else if active {
                textColor = NSColor.white.withAlphaComponent(0.95)
            } else {
                textColor = NSColor.white.withAlphaComponent(0.60)
            }
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 9.5, weight: (active || underPill) ? .bold : .medium),
                .foregroundColor: textColor
            ]
            let sz = label.size(withAttributes: attrs)
            label.draw(at: NSPoint(x: r.midX - sz.width / 2, y: r.midY - sz.height / 2), withAttributes: attrs)
        }
    }
}

// MARK: - 系统指标
final class Metrics {
    private var lastCPUUser: Double = 0
    private var lastCPUSys: Double = 0
    private var lastCPUNice: Double = 0
    private var lastCPUIdle: Double = 0
    private var haveCPU = false

    private var lastNetIn: UInt64 = 0
    private var lastNetOut: UInt64 = 0
    private var lastNetTime: TimeInterval = 0
    private var haveNet = false

    func cpuUsage() -> Double {
        var load = host_cpu_load_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info_data_t>.size / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &load) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count) }
        }
        guard kr == KERN_SUCCESS else { return 0 }
        let user = Double(load.cpu_ticks.0)
        let sys = Double(load.cpu_ticks.1)
        let idle = Double(load.cpu_ticks.2)
        let nice = Double(load.cpu_ticks.3)
        let total = user + sys + idle + nice
        var pct = 0.0
        if haveCPU {
            let dTotal = total - lastCPUUser - lastCPUSys - lastCPUIdle - lastCPUNice
            let dUsed = (user + sys + nice) - (lastCPUUser + lastCPUSys + lastCPUNice)
            if dTotal > 0 { pct = max(0, min(100, dUsed / dTotal * 100)) }
        }
        lastCPUUser = user; lastCPUSys = sys; lastCPUIdle = idle; lastCPUNice = nice; haveCPU = true
        return pct
    }

    func memory() -> (used: UInt64, total: UInt64) {
        var vm = vm_statistics64_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &vm) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count) }
        }
        let page = UInt64(sysconf(_SC_PAGESIZE))
        let total = ProcessInfo.processInfo.physicalMemory
        guard kr == KERN_SUCCESS else { return (0, total) }
        let usedPages = UInt64(vm.active_count) + UInt64(vm.wire_count) + UInt64(vm.compressor_page_count)
        return (min(total, usedPages * page), total)
    }

    func loadAverage() -> Double {
        var loads = [Double](repeating: 0, count: 3)
        let n = getloadavg(&loads, 3)
        return n > 0 ? loads[0] : 0
    }

    private func netTotals() -> (inBytes: UInt64, outBytes: UInt64) {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return (0, 0) }
        var inB: UInt64 = 0, outB: UInt64 = 0
        var ptr: UnsafeMutablePointer<ifaddrs>? = first
        while let p = ptr {
            let ifa = p.pointee
            if let addr = ifa.ifa_addr, addr.pointee.sa_family == UInt8(AF_LINK), let data = ifa.ifa_data {
                let name = String(cString: ifa.ifa_name)
                let up = (ifa.ifa_flags & UInt32(IFF_UP)) != 0
                let loop = (ifa.ifa_flags & UInt32(IFF_LOOPBACK)) != 0
                if up && !loop && name.hasPrefix("en") {
                    let d = data.assumingMemoryBound(to: if_data.self).pointee
                    inB += UInt64(d.ifi_ibytes)
                    outB += UInt64(d.ifi_obytes)
                }
            }
            ptr = p.pointee.ifa_next
        }
        freeifaddrs(ifaddr)
        return (inB, outB)
    }

    func network() -> (inBps: Double, outBps: Double) {
        let (inB, outB) = netTotals()
        let now = Date().timeIntervalSince1970
        var inBps = 0.0, outBps = 0.0
        if haveNet && now > lastNetTime {
            let dt = now - lastNetTime
            if inB >= lastNetIn { inBps = Double(inB - lastNetIn) / dt }
            if outB >= lastNetOut { outBps = Double(outB - lastNetOut) / dt }
        }
        lastNetIn = inB; lastNetOut = outB; lastNetTime = now; haveNet = true
        return (inBps, outBps)
    }

    func battery() -> (pct: Int, charging: Bool, text: String) {
        let s = run("/usr/bin/pmset", ["-g", "batt"])
        var pct = 0
        if let r = s.range(of: #"(\d+)%"#, options: .regularExpression) {
            pct = Int(s[r].replacingOccurrences(of: "%", with: "")) ?? 0
        }
        let charging = s.contains("; charging;") || s.contains("AC Power")
        let text = charging ? "充电中" : "电池供电"
        return (pct, charging, text)
    }

    func disk() -> (used: UInt64, total: UInt64) {
        let url = URL(fileURLWithPath: "/")
        guard let attrs = try? FileManager.default.attributesOfFileSystem(forPath: url.path),
              let total = (attrs[.systemSize] as? NSNumber)?.uint64Value,
              let free = (attrs[.systemFreeSize] as? NSNumber)?.uint64Value else { return (0, 0) }
        return (total > free ? total - free : 0, total)
    }

    private func run(_ path: String, _ args: [String]) -> String {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        do {
            try p.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            p.waitUntilExit()
            return String(data: data, encoding: .utf8) ?? ""
        } catch { return "" }
    }
}

func fmtBytes(_ n: Double) -> String {
    if n >= 1024 * 1024 { return String(format: "%.1f MB/s", n / 1024 / 1024) }
    if n >= 1024 { return String(format: "%.0f KB/s", n / 1024) }
    return String(format: "%.0f B/s", n)
}

func fmtGB(_ bytes: UInt64) -> String { String(format: "%.1f", Double(bytes) / 1024 / 1024 / 1024) }

func currentBuildVersion() -> String {
    (Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String) ?? "开发版"
}

// MARK: - 小曲线
final class SparklineView: NSView {
    var values: [Double] = []
    var values2: [Double] = []
    var referenceValue: Double? = nil
    var color: NSColor = Daisy.primary
    var color2: NSColor? = nil
    var filled = true
    var lineWidth: CGFloat = 1.6

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard !values.isEmpty else { return }
        let w = bounds.width, h = bounds.height
        let pad: CGFloat = 2
        var all = values + values2
        if let ref = referenceValue { all.append(ref) }
        // 自适应缩放：价格/电量/磁盘这种小波动才看得出曲线，不会被压成一条直线
        let mn = all.min() ?? 0
        let mx = all.max() ?? 1
        let span = mx - mn
        let lo = span > 1e-9 ? mn - span * 0.15 : mn - max(1, abs(mn) * 0.02)
        let hi = span > 1e-9 ? mx + span * 0.15 : mx + max(1, abs(mx) * 0.02)
        let range = max(hi - lo, 1e-9)
        func point(_ i: Int, _ v: Double, _ count: Int) -> NSPoint {
            let x = pad + CGFloat(i) / CGFloat(max(1, count - 1)) * (w - pad * 2)
            let y = pad + CGFloat((v - lo) / range) * (h - pad * 2)
            return NSPoint(x: x, y: y)
        }
        func drawLine(_ arr: [Double], _ col: NSColor) {
            guard arr.count > 1 else { return }
            let p = NSBezierPath()
            p.lineWidth = lineWidth
            p.lineJoinStyle = .round
            p.lineCapStyle = .round
            for i in 0..<arr.count {
                let pt = point(i, arr[i], arr.count)
                if i == 0 { p.move(to: pt) } else { p.line(to: pt) }
            }
            col.setStroke()
            p.stroke()
        }
        // 淡淡的填充（第一条曲线；BTC/电量/磁盘关闭填充，只保留线）
        if filled && values.count > 1 {
            let fill = NSBezierPath()
            fill.move(to: point(0, values[0], values.count))
            for i in 1..<values.count { fill.line(to: point(i, values[i], values.count)) }
            fill.line(to: NSPoint(x: w - pad, y: pad))
            fill.line(to: NSPoint(x: pad, y: pad))
            fill.close()
            color.withAlphaComponent(0.10).setFill()
            fill.fill()
        }
        drawLine(values, color)
        if let c2 = color2, !values2.isEmpty { drawLine(values2, c2) }
        if let ref = referenceValue, ref >= lo, ref <= hi {
            let y = pad + CGFloat((ref - lo) / range) * (h - pad * 2)
            let baseline = NSBezierPath()
            baseline.move(to: NSPoint(x: pad, y: y))
            baseline.line(to: NSPoint(x: w - pad, y: y))
            baseline.lineWidth = 1
            baseline.setLineDash([3, 3], count: 2, phase: 0)
            NSColor.white.withAlphaComponent(0.18).setStroke()
            baseline.stroke()
        }
    }
}

// MARK: - M5 芯片示意插画
final class M5ChipView: NSView {
    override var isOpaque: Bool { false }
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let s = min(bounds.width, bounds.height)
        guard s > 8 else { return }
        let ox = (bounds.width - s) / 2, oy = (bounds.height - s) / 2
        let body = NSRect(x: ox + s * 0.20, y: oy + s * 0.20, width: s * 0.60, height: s * 0.60)
        // 外发光
        for (pad, a) in [(s * 0.10, CGFloat(0.10)), (s * 0.05, 0.12)] {
            let glow = NSBezierPath(roundedRect: body.insetBy(dx: -pad, dy: -pad), xRadius: s * 0.13, yRadius: s * 0.13)
            Daisy.primary.withAlphaComponent(a).setFill(); glow.fill()
        }
        // 引脚：四边金色小方块
        let pinColor = NSColor(calibratedWhite: 0.739, alpha: 0.9)
        let pins = 7
        for i in 0..<pins {
            let t = (CGFloat(i) + 0.5) / CGFloat(pins)
            let px = body.minX + body.width * t
            let py = body.minY + body.height * t
            pinColor.setFill()
            NSBezierPath(roundedRect: NSRect(x: px - s * 0.022, y: body.maxY + s * 0.015, width: s * 0.044, height: s * 0.055), xRadius: 0.8, yRadius: 0.8).fill()
            NSBezierPath(roundedRect: NSRect(x: px - s * 0.022, y: body.minY - s * 0.070, width: s * 0.044, height: s * 0.055), xRadius: 0.8, yRadius: 0.8).fill()
            NSBezierPath(roundedRect: NSRect(x: body.maxX + s * 0.015, y: py - s * 0.022, width: s * 0.055, height: s * 0.044), xRadius: 0.8, yRadius: 0.8).fill()
            NSBezierPath(roundedRect: NSRect(x: body.minX - s * 0.070, y: py - s * 0.022, width: s * 0.055, height: s * 0.044), xRadius: 0.8, yRadius: 0.8).fill()
        }
        // 基板
        let boardPath = NSBezierPath(roundedRect: body, xRadius: s * 0.075, yRadius: s * 0.075)
        if let g = NSGradient(colors: [NSColor(calibratedWhite: 0.199, alpha: 1), NSColor(calibratedWhite: 0.080, alpha: 1)]) {
            g.draw(in: boardPath, angle: 55)
        }
        NSColor.white.withAlphaComponent(0.16).setStroke(); boardPath.lineWidth = 0.9; boardPath.stroke()
        // 芯片 die
        let die = body.insetBy(dx: s * 0.095, dy: s * 0.095)
        let diePath = NSBezierPath(roundedRect: die, xRadius: s * 0.05, yRadius: s * 0.05)
        if let g = NSGradient(colors: [NSColor(calibratedWhite: 0.332, alpha: 1), Daisy.primary.withAlphaComponent(0.88), Daisy.secondary.withAlphaComponent(0.82)]) {
            g.draw(in: diePath, angle: 45)
        }
        NSColor.white.withAlphaComponent(0.35).setStroke(); diePath.lineWidth = 0.7; diePath.stroke()
        // 高光
        let shine = NSBezierPath()
        shine.move(to: NSPoint(x: die.minX + s * 0.03, y: die.maxY - s * 0.02))
        shine.line(to: NSPoint(x: die.maxX - s * 0.03, y: die.maxY - s * 0.02))
        shine.lineWidth = 0.8; NSColor.white.withAlphaComponent(0.30).setStroke(); shine.stroke()
        // M5
        let text = "M5" as NSString
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: s * 0.24, weight: .heavy),
            .foregroundColor: NSColor.white,
            .kern: -0.4
        ]
        let sz = text.size(withAttributes: attrs)
        text.draw(at: NSPoint(x: die.midX - sz.width / 2, y: die.midY - sz.height / 2 + s * 0.01), withAttributes: attrs)
    }
}

// MARK: - 卡片
final class CardView: NSView {
    let titleLabel = NSTextField(labelWithString: "")
    let valueLabel = NSTextField(labelWithString: "—")
    let subLabel = NSTextField(labelWithString: "")
    let spark = SparklineView()
    let iconView = NSImageView()
    let title: String
    let color: NSColor
    let twoSeries: Bool
    let showM5Chip: Bool
    private let iconChip = NSView()
    private let m5Chip = NSImageView()
    private var gradient: CAGradientLayer?

    init(frame: NSRect, title: String, color: NSColor, twoSeries: Bool = false, icon: String = "circle.fill", showM5Chip: Bool = false) {
        self.title = title
        self.color = color
        self.twoSeries = twoSeries
        self.showM5Chip = showM5Chip
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 14
        layer?.cornerCurve = .continuous
        layer?.backgroundColor = Daisy.cardFill.cgColor
        layer?.borderWidth = 1
        layer?.borderColor = Daisy.cardBorder.cgColor
        layer?.shadowColor = color.cgColor
        layer?.shadowOpacity = 0.10
        layer?.shadowRadius = 10
        layer?.shadowOffset = CGSize(width: 0, height: -3)
        let glow = CAGradientLayer()
        glow.colors = [color.withAlphaComponent(0.17).cgColor, NSColor.clear.cgColor]
        glow.startPoint = CGPoint(x: 0, y: 1)
        glow.endPoint = CGPoint(x: 1, y: 0)
        glow.cornerRadius = 14
        layer?.insertSublayer(glow, at: 0)
        gradient = glow

        iconChip.wantsLayer = true
        iconChip.layer?.cornerRadius = 7
        iconChip.layer?.backgroundColor = color.withAlphaComponent(0.17).cgColor
        iconChip.layer?.borderWidth = 0.7
        iconChip.layer?.borderColor = color.withAlphaComponent(0.32).cgColor
        addSubview(iconChip)
        iconView.image = NSImage(systemSymbolName: icon, accessibilityDescription: title)
        iconView.contentTintColor = color
        iconView.imageScaling = .scaleProportionallyDown
        iconChip.addSubview(iconView)

        titleLabel.stringValue = title
        titleLabel.font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        titleLabel.textColor = Daisy.muted
        addSubview(titleLabel)

        valueLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 24, weight: .bold)
        valueLabel.textColor = .white
        valueLabel.lineBreakMode = .byTruncatingTail
        addSubview(valueLabel)

        subLabel.font = NSFont.systemFont(ofSize: 9.5)
        subLabel.textColor = Daisy.faint
        subLabel.lineBreakMode = .byTruncatingTail
        addSubview(subLabel)

        spark.color = color
        spark.color2 = twoSeries ? Daisy.accent : nil
        spark.lineWidth = 2.0
        addSubview(spark)
        if showM5Chip {
            if let url = Bundle.main.url(forResource: "m5-chip", withExtension: "jpg"), let img = NSImage(contentsOf: url) {
                m5Chip.image = img
            } else {
                m5Chip.image = NSImage(systemSymbolName: "cpu", accessibilityDescription: "M5")
                m5Chip.contentTintColor = Daisy.primary
            }
            m5Chip.imageScaling = .scaleProportionallyUpOrDown
            m5Chip.wantsLayer = true
            m5Chip.layer?.cornerRadius = 7
            m5Chip.layer?.cornerCurve = .continuous
            m5Chip.layer?.masksToBounds = true
            m5Chip.layer?.borderWidth = 0.8
            m5Chip.layer?.borderColor = NSColor.white.withAlphaComponent(0.22).cgColor
            m5Chip.layer?.shadowColor = Daisy.primary.cgColor
            m5Chip.layer?.shadowOpacity = 0.18
            m5Chip.layer?.shadowRadius = 6
            m5Chip.toolTip = "Apple M5 芯片 · 官方图（Apple Newsroom）"
            addSubview(m5Chip)
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        let w = bounds.width, h = bounds.height
        gradient?.frame = bounds
        if showM5Chip { m5Chip.frame = NSRect(x: w - 56, y: h - 56, width: 50, height: 50) }
        iconChip.frame = NSRect(x: 12, y: h - 29, width: 22, height: 22)
        iconView.frame = NSRect(x: 4, y: 4, width: 14, height: 14)
        titleLabel.frame = NSRect(x: 40, y: h - 25, width: w - 52, height: 15)
        if twoSeries {
            valueLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 16, weight: .bold)
            valueLabel.frame = NSRect(x: 12, y: h - 47, width: w - 24, height: 22)
        } else {
            valueLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 24, weight: .bold)
            valueLabel.frame = NSRect(x: 12, y: h - 51, width: w - (showM5Chip ? 70 : 24), height: 27)
        }
        subLabel.frame = NSRect(x: 12, y: h - 69, width: w - 24, height: 14)
        spark.frame = NSRect(x: 12, y: 8, width: w - 24, height: 26)
    }

    func update(value: String, sub: String, values: [Double], values2: [Double] = []) {
        valueLabel.stringValue = value
        subLabel.stringValue = Localization.t(sub)
        spark.values = values
        spark.values2 = values2
        spark.needsDisplay = true
    }
}


// MARK: - 多资产行情定义
struct MarketDefinition {
    let id: String
    let tabTitle: String
    let title: String
    let badge: String
    let symbol: String?
    let precision: Int
    let color: NSColor
    let sourceNote: String
}

enum MarketCatalog {
    static let all: [MarketDefinition] = [
        MarketDefinition(id: "index", tabTitle: "指数", title: "NotchStats Index", badge: "指", symbol: nil, precision: 0,
                         color: Daisy.primary, sourceNote: "综合：6 币等权 24h 40% · 上涨广度 25% · BTC 短线 20% · 黄金反向 15%"),
        MarketDefinition(id: "btc", tabTitle: "BTC", title: "BTC/USDT", badge: "₿", symbol: "BTCUSDT", precision: 2,
                         color: NSColor(calibratedWhite: 0.625, alpha: 1), sourceNote: "1 分钟收盘价 · 最近 32 分钟 · Binance 公共行情"),
        MarketDefinition(id: "eth", tabTitle: "ETH", title: "ETH/USDT", badge: "Ξ", symbol: "ETHUSDT", precision: 2,
                         color: NSColor(calibratedWhite: 0.478, alpha: 1), sourceNote: "1 分钟收盘价 · 最近 32 分钟 · Binance 公共行情"),
        MarketDefinition(id: "bnb", tabTitle: "BNB", title: "BNB/USDT", badge: "B", symbol: "BNBUSDT", precision: 2,
                         color: NSColor(calibratedWhite: 0.743, alpha: 1), sourceNote: "1 分钟收盘价 · 最近 32 分钟 · Binance 公共行情"),
        MarketDefinition(id: "sol", tabTitle: "SOL", title: "SOL/USDT", badge: "S", symbol: "SOLUSDT", precision: 2,
                         color: NSColor(calibratedWhite: 0.450, alpha: 1), sourceNote: "1 分钟收盘价 · 最近 32 分钟 · Binance 公共行情"),
        MarketDefinition(id: "xrp", tabTitle: "XRP", title: "XRP/USDT", badge: "X", symbol: "XRPUSDT", precision: 4,
                         color: NSColor(calibratedWhite: 0.605, alpha: 1), sourceNote: "1 分钟收盘价 · 最近 32 分钟 · Binance 公共行情"),
        MarketDefinition(id: "doge", tabTitle: "DOGE", title: "DOGE/USDT", badge: "Ð", symbol: "DOGEUSDT", precision: 4,
                         color: NSColor(calibratedWhite: 0.699, alpha: 1), sourceNote: "1 分钟收盘价 · 最近 32 分钟 · Binance 公共行情"),
        MarketDefinition(id: "xau", tabTitle: "黄金", title: "国际现货黄金 · XAU/USD", badge: "Au", symbol: nil, precision: 2,
                         color: NSColor(calibratedWhite: 0.731, alpha: 1), sourceNote: "5 分钟走势 · 国际现货黄金 XAU/USD · xaus.com")
    ]

    static let btc = all.first(where: { $0.id == "btc" }) ?? all[1]

    static func definition(_ id: String) -> MarketDefinition {
        all.first(where: { $0.id == id }) ?? btc
    }
}

struct MarketSnapshot {
    var price: Double?
    var pct: Double?
    var high: Double?
    var low: Double?
    var values: [Double]
}

struct MarketIndexSnapshot {
    let score: Double
    let label: String
    let dailyAverage: Double?
    let breadthUp: Int
    let breadthTotal: Int
    let btcShortPct: Double?
    let goldPct: Double?
    let series: [Double]
}

func marketPriceText(_ value: Double?, precision: Int) -> String {
    guard let value = value else { return "—" }
    let nf = NumberFormatter()
    nf.numberStyle = .decimal
    nf.locale = Locale(identifier: "en_US")
    nf.minimumFractionDigits = precision
    nf.maximumFractionDigits = precision
    return "$" + (nf.string(from: NSNumber(value: value)) ?? String(format: "%.\(precision)f", value))
}

// MARK: - 资产标识
final class AssetBadgeView: NSView {
    var badgeText = "₿"
    var color = Daisy.accent

    func configure(_ definition: MarketDefinition) {
        badgeText = definition.badge
        color = definition.color
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        color.setFill()
        NSBezierPath(ovalIn: bounds.insetBy(dx: 1, dy: 1)).fill()
        let scale: CGFloat = badgeText.count > 1 ? 0.40 : 0.58
        let font = NSFont.systemFont(ofSize: bounds.width * scale, weight: .bold)
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.white]
        let str = NSAttributedString(string: badgeText, attributes: attrs)
        let sz = str.size()
        if let ctx = NSGraphicsContext.current?.cgContext {
            ctx.saveGState()
            ctx.translateBy(x: bounds.midX, y: bounds.midY)
            if badgeText == "₿" { ctx.rotate(by: -0.22) }
            str.draw(at: NSPoint(x: -sz.width / 2, y: -sz.height / 2 + 1))
            ctx.restoreGState()
        }
    }
}

// MARK: - BTC 小卡
final class MarketCardView: NSView {
    let logo = AssetBadgeView()
    let titleLabel = NSTextField(labelWithString: "BTC/USDT")
    let priceLabel = NSTextField(labelWithString: "—")
    let changeLabel = NSTextField(labelWithString: "")
    let subLabel = NSTextField(labelWithString: "24h 高 —  低 —")
    let spark = SparklineView()
    private var gradient: CAGradientLayer?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 14
        layer?.cornerCurve = .continuous
        layer?.backgroundColor = NSColor(calibratedWhite: 0.114, alpha: 0.50).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = Daisy.accent.withAlphaComponent(0.26).cgColor
        let heroGlow = CAGradientLayer()
        heroGlow.colors = [Daisy.accent.withAlphaComponent(0.22).cgColor, Daisy.primary.withAlphaComponent(0.07).cgColor, NSColor.clear.cgColor]
        heroGlow.startPoint = CGPoint(x: 0, y: 1)
        heroGlow.endPoint = CGPoint(x: 1, y: 0)
        heroGlow.cornerRadius = 14
        layer?.insertSublayer(heroGlow, at: 0)
        gradient = heroGlow

        addSubview(logo)

        titleLabel.font = NSFont.systemFont(ofSize: 10.5, weight: .semibold)
        titleLabel.textColor = Daisy.accent.withAlphaComponent(0.9)
        addSubview(titleLabel)

        priceLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 22, weight: .bold)
        priceLabel.textColor = .white
        priceLabel.lineBreakMode = .byTruncatingTail
        addSubview(priceLabel)

        changeLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 11.5, weight: .bold)
        changeLabel.alignment = .center
        changeLabel.wantsLayer = true
        changeLabel.layer?.cornerRadius = 8
        changeLabel.layer?.backgroundColor = Daisy.success.withAlphaComponent(0.16).cgColor
        changeLabel.textColor = Daisy.success
        addSubview(changeLabel)

        subLabel.font = NSFont.systemFont(ofSize: 9)
        subLabel.textColor = Daisy.faint
        subLabel.lineBreakMode = .byTruncatingTail
        addSubview(subLabel)

        spark.color = NSColor(calibratedWhite: 0.625, alpha: 1.0)
        spark.filled = true
        spark.lineWidth = 2.0
        addSubview(spark)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        gradient?.frame = bounds
        logo.frame = NSRect(x: 13, y: (bounds.height - 42) / 2, width: 42, height: 42)
        titleLabel.frame = NSRect(x: 64, y: bounds.height - 29, width: 130, height: 14)
        priceLabel.frame = NSRect(x: 64, y: bounds.height - 56, width: 138, height: 28)
        changeLabel.frame = NSRect(x: 206, y: bounds.height - 52, width: 64, height: 20)
        subLabel.frame = NSRect(x: 64, y: 7, width: 200, height: 12)
        spark.frame = NSRect(x: 276, y: 10, width: 118, height: bounds.height - 20)
    }

    func update(_ snapshot: MarketSnapshot, definition: MarketDefinition) {
        logo.configure(definition)
        titleLabel.stringValue = definition.title
        priceLabel.stringValue = marketPriceText(snapshot.price, precision: definition.precision)
        if let pct = snapshot.pct {
            changeLabel.stringValue = String(format: "%+.2f%%", pct)
            changeLabel.textColor = pct >= 0 ? Daisy.success : Daisy.danger
            changeLabel.layer?.backgroundColor = (pct >= 0 ? Daisy.success : Daisy.danger).withAlphaComponent(0.16).cgColor
            changeLabel.isHidden = false
        } else {
            changeLabel.stringValue = "连接中…"
            changeLabel.textColor = Daisy.muted
            changeLabel.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.08).cgColor
        }
        subLabel.stringValue = "24h 高 \(marketPriceText(snapshot.high, precision: definition.precision)) · 低 \(marketPriceText(snapshot.low, precision: definition.precision))"
        spark.color = definition.color
        spark.values = snapshot.values
        spark.needsDisplay = true
    }
}


// MARK: - 行情详情页（第二页）
final class MarketDetailView: NSView {
    let logo = AssetBadgeView()
    let titleLabel = NSTextField(labelWithString: "BTC/USDT")
    let priceLabel = NSTextField(labelWithString: "—")
    let changeLabel = NSTextField(labelWithString: "")
    let subLabel = NSTextField(labelWithString: "24h 高 —  低 —")
    let chart = SparklineView()
    let footnote = NSTextField(labelWithString: "1 分钟收盘价 · 最近 32 分钟 · Binance 公共行情")
    let alertLabel = NSTextField(labelWithString: "")
    var tabButtons: [NSButton] = []
    var selectedID = "btc"
    var onSelect: ((String) -> Void)?
    private var hoverWork: DispatchWorkItem?
    private var hoverTab: Int?
    private let liquid = LiquidTabIndicator(frame: .zero)
    private var lastLiquidID = ""
    private var pointerInsideTab = false
    private var settleWork: DispatchWorkItem?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.11).cgColor

        for (i, item) in MarketCatalog.all.enumerated() {
            let button = HoverTabButton(title: item.tabTitle, target: self, action: #selector(assetClicked(_:)))
            button.tag = i
            button.isBordered = false
            button.font = NSFont.systemFont(ofSize: 10.5, weight: .semibold)
            button.wantsLayer = true
            button.layer?.cornerRadius = 6
            button.onHover = { [weak self] in self?.hoverSelectAsset(i) }
            button.onExit = { [weak self] in self?.handleAssetExit(i) }
            button.onMove = { [weak self] event in self?.handleAssetMove(i, event: event) }
            addSubview(button)
            tabButtons.append(button)
        }
        if let first = tabButtons.first { addSubview(liquid, positioned: .below, relativeTo: first) }

        addSubview(logo)

        titleLabel.font = NSFont.systemFont(ofSize: 12, weight: .semibold)
        titleLabel.textColor = .secondaryLabelColor
        addSubview(titleLabel)

        priceLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 38, weight: .bold)
        priceLabel.textColor = .labelColor
        priceLabel.lineBreakMode = .byTruncatingTail
        addSubview(priceLabel)

        changeLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 15, weight: .bold)
        changeLabel.textColor = Daisy.success
        addSubview(changeLabel)

        subLabel.font = NSFont.systemFont(ofSize: 11)
        subLabel.textColor = NSColor.white.withAlphaComponent(0.55)
        addSubview(subLabel)

        chart.color = NSColor(calibratedWhite: 0.625, alpha: 1.0)
        chart.filled = true
        chart.lineWidth = 2.2
        addSubview(chart)

        footnote.font = NSFont.systemFont(ofSize: 9)
        footnote.textColor = NSColor.white.withAlphaComponent(0.38)
        addSubview(footnote)

        alertLabel.font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        alertLabel.textColor = Daisy.accent
        alertLabel.alignment = .right
        alertLabel.isHidden = true
        alertLabel.lineBreakMode = .byTruncatingTail
        addSubview(alertLabel)
        updateTabStyle()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        let w = bounds.width, h = bounds.height
        for (i, button) in tabButtons.enumerated() {
            button.frame = NSRect(x: 10 + CGFloat(i) * 47, y: h - 36, width: 45, height: 24)
        }
        placeLiquid(animated: false)
        logo.frame = NSRect(x: 20, y: h - 102, width: 56, height: 56)
        titleLabel.frame = NSRect(x: 90, y: h - 66, width: 210, height: 16)
        priceLabel.frame = NSRect(x: 90, y: h - 120, width: 300, height: 48)
        changeLabel.frame = NSRect(x: 90, y: h - 146, width: 150, height: 20)
        subLabel.frame = NSRect(x: 20, y: h - 174, width: w - 40, height: 16)
        chart.frame = NSRect(x: 20, y: 42, width: w - 40, height: h - 226)
        footnote.frame = NSRect(x: 20, y: 16, width: w - 40, height: 14)
        alertLabel.frame = NSRect(x: 184, y: h - 66, width: w - 204, height: 16)
    }

    private func hoverSelectAsset(_ i: Int) {
        guard i >= 0, i < MarketCatalog.all.count else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        let id = MarketCatalog.all[i].id
        if selectedID != id { selectedID = id; updateTabStyle(); onSelect?(id) }
    }

    private func handleAssetMove(_ i: Int, event: NSEvent) {
        guard i >= 0, i < MarketCatalog.all.count, i < tabButtons.count else { return }
        guard let first = tabButtons.first, let last = tabButtons.last else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        let item = MarketCatalog.all[i]
        if selectedID != item.id { selectedID = item.id; updateTabStyle(); onSelect?(item.id) }
        let p = convert(event.locationInWindow, from: nil)
        liquid.follow(pointerX: p.x, tabFrame: tabButtons[i].frame, rowMinX: first.frame.minX, rowMaxX: last.frame.maxX, color: item.color, radius: 6)
    }

    private func handleAssetExit(_ i: Int) {
        pointerInsideTab = false
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, !self.pointerInsideTab else { return }
            guard let idx = MarketCatalog.all.firstIndex(where: { $0.id == self.selectedID }), idx < self.tabButtons.count else { return }
            self.liquid.stopFollowing(at: self.tabButtons[idx].frame, color: MarketCatalog.all[idx].color, radius: 6)
        }
        settleWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: work)
    }

    private func scheduleAssetHover(_ i: Int) {
        guard i >= 0, i < MarketCatalog.all.count, MarketCatalog.all[i].id != selectedID else { return }
        if hoverTab == i, hoverWork != nil { return }
        hoverWork?.cancel()
        hoverTab = i
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.hoverTab == i, i < MarketCatalog.all.count else { return }
            self.hoverWork = nil; self.hoverTab = nil
            self.onSelect?(MarketCatalog.all[i].id)
        }
        hoverWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28, execute: work)
    }

    private func cancelAssetHover(_ i: Int) {
        guard hoverTab == i else { return }
        hoverWork?.cancel(); hoverWork = nil; hoverTab = nil
    }

    @objc func assetClicked(_ sender: NSButton) {
        hoverWork?.cancel(); hoverWork = nil; hoverTab = nil
        guard sender.tag >= 0, sender.tag < MarketCatalog.all.count else { return }
        onSelect?(MarketCatalog.all[sender.tag].id)
    }

    func setSelected(_ id: String) {
        selectedID = MarketCatalog.definition(id).id
        updateTabStyle()
        placeLiquid(animated: true)
    }

    private func updateTabStyle() {
        for (i, button) in tabButtons.enumerated() {
            let item = MarketCatalog.all[i]
            let on = item.id == selectedID
            button.layer?.backgroundColor = NSColor.clear.cgColor
            button.contentTintColor = on ? .white : NSColor.white.withAlphaComponent(0.58)
        }
    }

    private func placeLiquid(animated: Bool) {
        guard let idx = MarketCatalog.all.firstIndex(where: { $0.id == selectedID }), idx < tabButtons.count else { return }
        let color = MarketCatalog.all[idx].color
        liquid.place(at: tabButtons[idx].frame, color: color, radius: 6, animated: animated && lastLiquidID != "" && lastLiquidID != selectedID)
        lastLiquidID = selectedID
    }

    func showAlert(_ text: String) {
        alertLabel.stringValue = text
        alertLabel.isHidden = text.isEmpty
    }

    func update(_ snapshot: MarketSnapshot, definition: MarketDefinition) {
        setSelected(definition.id)
        logo.configure(definition)
        titleLabel.stringValue = definition.title
        priceLabel.stringValue = marketPriceText(snapshot.price, precision: definition.precision)
        if let pct = snapshot.pct {
            changeLabel.stringValue = String(format: "%+.2f%%  ·  24h", pct)
            changeLabel.textColor = pct >= 0 ? Daisy.success : Daisy.danger
        } else {
            changeLabel.stringValue = "连接中…"
            changeLabel.textColor = .secondaryLabelColor
        }
        subLabel.stringValue = "24h 最高 \(marketPriceText(snapshot.high, precision: definition.precision))   ·   最低 \(marketPriceText(snapshot.low, precision: definition.precision))"
        chart.color = definition.color
        chart.referenceValue = nil
        chart.values = snapshot.values
        chart.needsDisplay = true
        footnote.stringValue = definition.sourceNote
    }

    func updateIndex(_ index: MarketIndexSnapshot?, definition: MarketDefinition) {
        setSelected("index")
        logo.configure(definition)
        titleLabel.stringValue = definition.title + " · 风险偏好"
        chart.referenceValue = 100
        chart.color = Daisy.primary
        footnote.stringValue = definition.sourceNote
        guard let index = index else {
            priceLabel.stringValue = "—"
            changeLabel.stringValue = "正在汇总行情…"
            changeLabel.textColor = .secondaryLabelColor
            subLabel.stringValue = "等待加密币种与黄金数据"
            chart.values = []
            chart.needsDisplay = true
            return
        }
        priceLabel.stringValue = String(format: "%.1f", index.score)
        changeLabel.stringValue = "\(index.label) · 0–100"
        let color: NSColor
        if index.score >= 55 { color = Daisy.success }
        else if index.score <= 45 { color = Daisy.danger }
        else { color = Daisy.accent }
        changeLabel.textColor = color
        chart.color = color
        let daily = index.dailyAverage.map { String(format: "%+.2f%%", $0) } ?? "—"
        let short = index.btcShortPct.map { String(format: "%+.2f%%", $0) } ?? "—"
        let gold = index.goldPct.map { String(format: "%+.2f%%", $0) } ?? "—"
        subLabel.stringValue = "24h \(daily) · 广度 \(index.breadthUp)/\(index.breadthTotal) · BTC 32m \(short) · 黄金 \(gold)"
        chart.values = index.series
        chart.needsDisplay = true
    }
}


// MARK: - 小新工作进度（读取本地 progress.json）
struct ProgressInfo {
    let title: String
    let detail: String
    let done: Bool
    let step: Int
    let total: Int
    let updatedAt: Date?
}

final class ProgressStore {
    static let shared = ProgressStore()
    var legacyFileURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        return base.appendingPathComponent("NotchStats/progress.json")
    }

    var projectFileURL: URL {
        URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("NotchStats/.notchstats/progress.json")
    }

    func load() -> ProgressInfo? {
        // 只读 Application Support 里的进度；外部工具可同时写项目内文件与这里。
        // 避免 App 启动时访问「桌面」触发 TCC 弹窗；项目内文件仍保留给 Agent/手工兼容。
        guard let p = read(legacyFileURL), p.updatedAt != nil else { return nil }
        return p
    }

    private func read(_ url: URL) -> ProgressInfo? {
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        let title = (obj["title"] as? String) ?? "工作中"
        let detail = (obj["detail"] as? String) ?? ""
        let done = (obj["done"] as? Bool) ?? false
        let step = (obj["step"] as? Int) ?? 0
        let total = (obj["total"] as? Int) ?? 0
        var updated: Date?
        if let ts = obj["updatedAt"] as? Double { updated = Date(timeIntervalSince1970: ts) }
        else if let s = obj["updatedAt"] as? String { updated = ISO8601DateFormatter().date(from: s) }
        return ProgressInfo(title: title, detail: detail, done: done, step: step, total: total, updatedAt: updated)
    }
}

final class ProgressView: NSView {
    let titleLabel = NSTextField(labelWithString: "小新进度 · 空闲")
    let statusLabel = NSTextField(labelWithString: "")
    let bar = NSView()
    let fill = NSView()

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 11
        layer?.cornerCurve = .continuous
        layer?.backgroundColor = Daisy.cardFill.cgColor
        layer?.borderWidth = 1
        layer?.borderColor = Daisy.cardBorder.cgColor

        titleLabel.font = NSFont.systemFont(ofSize: 10, weight: .semibold)
        titleLabel.textColor = NSColor.white.withAlphaComponent(0.78)
        titleLabel.lineBreakMode = .byTruncatingTail
        addSubview(titleLabel)

        statusLabel.font = NSFont.systemFont(ofSize: 9.5, weight: .semibold)
        statusLabel.textColor = Daisy.muted
        statusLabel.alignment = .right
        addSubview(statusLabel)

        bar.wantsLayer = true
        bar.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.10).cgColor
        bar.layer?.cornerRadius = 2
        addSubview(bar)

        fill.wantsLayer = true
        fill.layer?.backgroundColor = Daisy.primary.cgColor
        fill.layer?.cornerRadius = 2
        addSubview(fill)

        update(nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        titleLabel.frame = NSRect(x: 10, y: 8, width: bounds.width - 110, height: 14)
        statusLabel.frame = NSRect(x: bounds.width - 104, y: 8, width: 94, height: 14)
        bar.frame = NSRect(x: 10, y: 4, width: bounds.width - 20, height: 4)
        fill.frame = NSRect(x: 10, y: 4, width: 0, height: 4)
    }

    func update(_ p: ProgressInfo?) {
        guard let p = p else {
            titleLabel.stringValue = Localization.t("小新进度 · 空闲")
            statusLabel.stringValue = ""
            fill.frame.size.width = 0
            return
        }
        titleLabel.stringValue = Localization.t("小新进度 · \(p.title)")
        let frac: Double
        if p.done {
            frac = 1
            statusLabel.stringValue = Localization.t("✓ 已完成")
            statusLabel.textColor = Daisy.success
            fill.layer?.backgroundColor = Daisy.success.cgColor
        } else if p.total > 0 {
            frac = max(0, min(1, Double(p.step) / Double(p.total)))
            statusLabel.stringValue = Localization.t("进行中 \(p.step)/\(p.total)")
            statusLabel.textColor = NSColor.white.withAlphaComponent(0.6)
            fill.layer?.backgroundColor = Daisy.primary.cgColor
        } else {
            frac = 0.12
            statusLabel.stringValue = Localization.t("进行中")
            statusLabel.textColor = NSColor.white.withAlphaComponent(0.6)
            fill.layer?.backgroundColor = Daisy.primary.cgColor
        }
        let w = max(0, (bar.bounds.width > 0 ? bar.bounds.width : (bounds.width - 20)) * CGFloat(frac))
        fill.frame = NSRect(x: 10, y: 4, width: w, height: 4)
    }
}

// MARK: - 月历
final class MonthView: NSView {
    let prevButton = NSButton(title: "‹", target: nil, action: nil)
    let nextButton = NSButton(title: "›", target: nil, action: nil)
    var monthOffset = 0

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 14
        layer?.cornerCurve = .continuous
        layer?.backgroundColor = Daisy.cardFill.cgColor
        layer?.borderWidth = 1
        layer?.borderColor = Daisy.cardBorder.cgColor

        for b in [prevButton, nextButton] {
            b.isBordered = false
            b.font = NSFont.systemFont(ofSize: 13, weight: .medium)
            b.contentTintColor = NSColor.white.withAlphaComponent(0.55)
            b.target = self
            addSubview(b)
        }
        prevButton.action = #selector(prevMonth)
        nextButton.action = #selector(nextMonth)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        prevButton.frame = NSRect(x: bounds.width - 40, y: bounds.height - 26, width: 16, height: 18)
        nextButton.frame = NSRect(x: bounds.width - 22, y: bounds.height - 26, width: 16, height: 18)
    }

    @objc func prevMonth() { monthOffset -= 1; refresh() }
    @objc func nextMonth() { monthOffset += 1; refresh() }

    func refresh() {
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let cal = Calendar.current
        let now = Date()
        let monthDate = cal.date(byAdding: .month, value: monthOffset, to: now) ?? now
        let comps = cal.dateComponents([.year, .month], from: monthDate)
        let year = comps.year ?? 0
        let month = comps.month ?? 1

        let title: String
        if Localization.language == "en" {
            let df = DateFormatter(); df.locale = Locale(identifier: "en_US"); df.dateFormat = "MMM"
            title = df.string(from: monthDate)
        } else { title = "\(month)月" }
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: NSColor.labelColor
        ]
        (title as NSString).draw(at: NSPoint(x: 10, y: bounds.height - 23), withAttributes: titleAttrs)
        let yearAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 8, weight: .regular),
            .foregroundColor: NSColor.white.withAlphaComponent(0.4)
        ]
        ("\(year)" as NSString).draw(at: NSPoint(x: 42, y: bounds.height - 18), withAttributes: yearAttrs)

        let weekdays = Localization.language == "en" ? ["S", "M", "T", "W", "T", "F", "S"] : ["日", "一", "二", "三", "四", "五", "六"]
        let cellW = (bounds.width - 16) / 7
        let weekAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 7.2, weight: .medium),
            .foregroundColor: NSColor.white.withAlphaComponent(0.35)
        ]
        for (i, wd) in weekdays.enumerated() {
            let x = 8 + CGFloat(i) * cellW + (cellW - 7) / 2
            (wd as NSString).draw(at: NSPoint(x: x, y: bounds.height - 38), withAttributes: weekAttrs)
        }

        guard let first = cal.date(from: DateComponents(year: year, month: month, day: 1)) else { return }
        let weekday = cal.component(.weekday, from: first) - 1 // 0=Sun
        let range = cal.range(of: .day, in: .month, for: first) ?? 1..<1
        let days = range.count
        let todayComps = cal.dateComponents([.year, .month, .day], from: now)
        let isCurrentMonth = (todayComps.year == year && todayComps.month == month)

        let dayAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 7.5, weight: .regular),
            .foregroundColor: NSColor.white.withAlphaComponent(0.82)
        ]
        let todayAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 7.5, weight: .bold),
            .foregroundColor: NSColor.white
        ]
        let rowH: CGFloat = 8.2
        let baseY = bounds.height - 50
        for day in 1...max(1, days) {
            let idx = weekday + day - 1
            let col = idx % 7
            let row = idx / 7
            let x = 8 + CGFloat(col) * cellW
            let y = baseY - CGFloat(row) * rowH
            let s = "\(day)"
            let sz = (s as NSString).size(withAttributes: dayAttrs)
            let tx = x + (cellW - sz.width) / 2
            if isCurrentMonth && day == (todayComps.day ?? -1) {
                let circle = NSBezierPath(ovalIn: NSRect(x: tx - 3, y: y - 1.5, width: sz.width + 6, height: sz.height + 1))
                Daisy.primary.setFill()
                circle.fill()
                (s as NSString).draw(at: NSPoint(x: tx, y: y), withAttributes: todayAttrs)
            } else {
                (s as NSString).draw(at: NSPoint(x: tx, y: y), withAttributes: dayAttrs)
            }
        }
    }
}

// MARK: - 专注：番茄钟 + 倒计时
final class FocusView: NSView {
    let iconView = NSImageView()
    let titleLabel = NSTextField(labelWithString: "专注")
    let subLabel = NSTextField(labelWithString: "番茄钟 · 倒计时")
    let modeLabel = NSTextField(labelWithString: "专注")
    let timerLabel = NSTextField(labelWithString: "25:00")
    let startButton = NSButton(title: "开始", target: nil, action: nil)
    let resetButton = NSButton(title: "重置", target: nil, action: nil)
    let presetButton = NSButton(title: "25+5", target: nil, action: nil)
    let statLabel = NSTextField(labelWithString: "今日完成 0 个番茄")
    let bar = NSView()
    let fill = NSView()
    let nfpLabel = NSTextField(labelWithString: "下次非农")
    let fedLabel = NSTextField(labelWithString: "下次 FOMC")
    let customLabel = NSTextField(labelWithString: "自定义")
    let nfpValue = NSTextField(labelWithString: "—")
    let fedValue = NSTextField(labelWithString: "—")
    let customValue = NSTextField(labelWithString: "—")
    let hintLabel = NSTextField(labelWithString: "番茄钟到点会响铃并弹回本页；倒计时来自宏观日历与设置。")

    var focusMinutes = 25
    var breakMinutes = 5
    var remaining = 25 * 60
    var endDate: Date?
    var isBreak = false
    var running = false
    var completed = 0
    var timer: Timer?
    var nfpDate: Date?
    var fedDate: Date?
    var onFinished: ((String) -> Void)?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.11).cgColor

        iconView.image = NSImage(systemSymbolName: "timer", accessibilityDescription: "专注")
        iconView.contentTintColor = Daisy.primary
        iconView.imageScaling = .scaleProportionallyDown
        addSubview(iconView)

        titleLabel.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .labelColor
        addSubview(titleLabel)

        subLabel.font = NSFont.systemFont(ofSize: 9.5)
        subLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        subLabel.alignment = .right
        addSubview(subLabel)

        modeLabel.font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        modeLabel.textColor = Daisy.accent
        addSubview(modeLabel)

        timerLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 46, weight: .bold)
        timerLabel.textColor = .labelColor
        addSubview(timerLabel)

        bar.wantsLayer = true
        bar.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.10).cgColor
        bar.layer?.cornerRadius = 2
        addSubview(bar)
        fill.wantsLayer = true
        fill.layer?.backgroundColor = Daisy.primary.cgColor
        fill.layer?.cornerRadius = 2
        addSubview(fill)

        for b in [startButton, resetButton, presetButton] {
            b.isBordered = false
            b.font = NSFont.systemFont(ofSize: 11, weight: .medium)
            b.contentTintColor = NSColor.white.withAlphaComponent(0.75)
            b.wantsLayer = true
            b.layer?.cornerRadius = 7
            b.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.09).cgColor
            b.target = self
            addSubview(b)
        }
        startButton.action = #selector(startPause)
        resetButton.action = #selector(resetTimer)
        presetButton.action = #selector(togglePreset)

        statLabel.font = NSFont.systemFont(ofSize: 10)
        statLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        addSubview(statLabel)

        for l in [nfpLabel, fedLabel, customLabel] {
            l.font = NSFont.systemFont(ofSize: 10.5)
            l.textColor = NSColor.white.withAlphaComponent(0.55)
            addSubview(l)
        }
        for l in [nfpValue, fedValue, customValue] {
            l.font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .medium)
            l.textColor = .labelColor
            l.alignment = .right
            addSubview(l)
        }
        hintLabel.font = NSFont.systemFont(ofSize: 9)
        hintLabel.textColor = NSColor.white.withAlphaComponent(0.35)
        hintLabel.lineBreakMode = .byTruncatingTail
        addSubview(hintLabel)

        if let v = ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_FOCUS_SECONDS"], let n = Int(v), n > 0 {
            remaining = n
        }
        timer = Timer.scheduledTimer(timeInterval: 0.25, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        if let t = timer { RunLoop.main.add(t, forMode: .common) }
        restoreCompletedToday()
        updateAll()
    }

    required init?(coder: NSCoder) { fatalError() }

    deinit { timer?.invalidate() }

    override func layout() {
        super.layout()
        iconView.frame = NSRect(x: 16, y: 366, width: 18, height: 18)
        titleLabel.frame = NSRect(x: 40, y: 366, width: 150, height: 20)
        subLabel.frame = NSRect(x: 190, y: 369, width: 202, height: 14)
        modeLabel.frame = NSRect(x: 16, y: 300, width: 260, height: 16)
        timerLabel.frame = NSRect(x: 14, y: 232, width: 280, height: 60)
        bar.frame = NSRect(x: 16, y: 218, width: bounds.width - 32, height: 4)
        fill.frame = NSRect(x: 16, y: 218, width: 0, height: 4)
        startButton.frame = NSRect(x: 16, y: 178, width: 92, height: 30)
        resetButton.frame = NSRect(x: 116, y: 178, width: 68, height: 30)
        presetButton.frame = NSRect(x: 192, y: 178, width: 68, height: 30)
        statLabel.frame = NSRect(x: 18, y: 154, width: 260, height: 14)
        nfpLabel.frame = NSRect(x: 16, y: 120, width: 100, height: 16)
        fedLabel.frame = NSRect(x: 16, y: 96, width: 100, height: 16)
        customLabel.frame = NSRect(x: 16, y: 72, width: 100, height: 16)
        nfpValue.frame = NSRect(x: 120, y: 120, width: bounds.width - 136, height: 16)
        fedValue.frame = NSRect(x: 120, y: 96, width: bounds.width - 136, height: 16)
        customValue.frame = NSRect(x: 120, y: 72, width: bounds.width - 136, height: 16)
        hintLabel.frame = NSRect(x: 16, y: 44, width: bounds.width - 32, height: 14)
    }

    func updateCountdowns(nfp: Date?, fed: Date?) {
        nfpDate = nfp
        fedDate = fed
        updateCountdownLabels()
    }

    @objc func startPause() {
        if running {
            // 暂停：按真实剩余时间结算，不按 tick 次数，避免漂移
            if let end = endDate { remaining = max(0, Int(ceil(end.timeIntervalSinceNow))) }
            running = false
            endDate = nil
        } else {
            if remaining <= 0 { remaining = (isBreak ? breakMinutes : focusMinutes) * 60 }
            endDate = Date().addingTimeInterval(Double(remaining))
            running = true
        }
        updateAll()
    }

    @objc func resetTimer() {
        running = false
        endDate = nil
        isBreak = false
        remaining = focusMinutes * 60
        updateAll()
    }

    @objc func togglePreset() {
        if focusMinutes == 25 {
            focusMinutes = 50; breakMinutes = 10
        } else {
            focusMinutes = 25; breakMinutes = 5
        }
        running = false
        endDate = nil
        isBreak = false
        remaining = focusMinutes * 60
        updateAll()
    }

    @objc func tick() {
        updateCountdownLabels()
        guard running, let end = endDate else { return }
        let left = end.timeIntervalSinceNow
        if left <= 0 {
            // 到真实目标时间才结束；不因 timer 相位提前，也不因 tick 累加而漂移
            running = false
            endDate = nil
            if !isBreak {
                incrementCompletedToday()
                isBreak = true
                remaining = breakMinutes * 60
                updateAll()
                onFinished?("专注完成，休息 \(breakMinutes) 分钟")
            } else {
                isBreak = false
                remaining = focusMinutes * 60
                updateAll()
                onFinished?("休息结束，继续专注 \(focusMinutes) 分钟")
            }
            return
        }
        remaining = Int(ceil(left))
        updateAll()
    }

    private func focusDayKey() -> String {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        return df.string(from: Date())
    }

    private func restoreCompletedToday() {
        let d = UserDefaults.standard
        if d.string(forKey: "ns.focusCompletedDay") == focusDayKey() {
            completed = d.integer(forKey: "ns.focusCompletedCount")
        } else {
            completed = 0
        }
    }

    private func incrementCompletedToday() {
        let d = UserDefaults.standard
        let today = focusDayKey()
        if d.string(forKey: "ns.focusCompletedDay") != today {
            completed = 0
            d.set(today, forKey: "ns.focusCompletedDay")
        }
        completed += 1
        d.set(completed, forKey: "ns.focusCompletedCount")
    }

    private func updateAll() {
        modeLabel.stringValue = isBreak ? "休息" : "专注"
        modeLabel.textColor = isBreak ? Daisy.success : Daisy.accent
        let m = remaining / 60
        let s = remaining % 60
        timerLabel.stringValue = String(format: "%02d:%02d", m, s)
        startButton.title = running ? "暂停" : "开始"
        presetButton.title = focusMinutes == 25 ? "25+5" : "50+10"
        statLabel.stringValue = "今日完成 \(completed) 个番茄"
        let total = max(1, (isBreak ? breakMinutes : focusMinutes) * 60)
        let frac = max(0, min(1, 1 - Double(remaining) / Double(total)))
        fill.frame = NSRect(x: 16, y: 218, width: max(0, (bounds.width - 32) * CGFloat(frac)), height: 4)
        fill.layer?.backgroundColor = (isBreak ? Daisy.success : Daisy.primary).cgColor
        updateCountdownLabels()
    }

    private func updateCountdownLabels() {
        nfpValue.stringValue = countdown(nfpDate)
        fedValue.stringValue = countdown(fedDate)
        var title = SettingsStore.shared.countdownTitle
        if title.isEmpty { title = "自定义倒计时" }
        customLabel.stringValue = title
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd HH:mm"
        df.locale = Locale(identifier: "en_US_POSIX")
        if let d = df.date(from: SettingsStore.shared.countdownDate) {
            customValue.stringValue = countdown(d)
        } else {
            customValue.stringValue = "未设置（设置里填目标时间）"
        }
    }

    private func countdown(_ date: Date?) -> String {
        guard let date = date else { return "—" }
        let sec = Int(date.timeIntervalSinceNow)
        if sec <= 0 { return "已到时间" }
        let d = sec / 86400
        let h = (sec % 86400) / 3600
        let m = (sec % 3600) / 60
        let s = sec % 60
        if d > 0 { return String(format: "%d天 %02d:%02d:%02d", d, h, m, s) }
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}

// MARK: - DSH 会话 → Codex 同步
struct DSHSessionInfo {
    let id: String
    let title: String
    let cwd: String
    let firstPrompt: String
    let updated: Date
}

final class DSHSessionStore {
    static let shared = DSHSessionStore()
    private struct SessionCacheEntry {
        let modified: Date
        let size: Int
        let info: DSHSessionInfo?
    }
    private struct TokenCacheEntry {
        let modified: Date
        let size: Int
        let tokens: Int?
    }
    private var sessionCache: [String: SessionCacheEntry] = [:]
    private var tokenCache: [String: TokenCacheEntry] = [:]

    func recent(limit: Int = 16) -> [DSHSessionInfo] {
        let dir = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".dsh/storages/session_projcache/sessions")
        guard let files = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey], options: [.skipsHiddenFiles]) else { return [] }
        var out: [DSHSessionInfo] = []
        var liveIDs = Set<String>()
        for f in files where f.pathExtension == "json" {
            let id = f.deletingPathExtension().lastPathComponent
            liveIDs.insert(id)
            let values = try? f.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey])
            let fileModified = values?.contentModificationDate
            let modified = fileModified ?? .distantPast
            let size = values?.fileSize ?? 0
            let entry: SessionCacheEntry
            if let cached = sessionCache[id], cached.modified == modified, cached.size == size {
                entry = cached
            } else {
                let obj = (try? Data(contentsOf: f)).flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
                let record = obj?["record"] as? [String: Any]
                let rows = record?["rows"] as? [String: Any] ?? [:]
                let titleObj = rows["title"] as? [String: Any]
                let title = (titleObj?["val"] as? String) ?? ""
                let input = (rows["titleInput"] as? [String: Any])?["val"] as? [String: Any]
                let first = (input?["first"] as? [String: Any])?["text"] as? String ?? ""
                let identity = record?["identity"] as? [String: Any] ?? [:]
                let cwd = identity["cwd"] as? String ?? ""
                let created = (identity["createdAt"] as? Double ?? 0) / 1000.0
                let updated = fileModified ?? Date(timeIntervalSince1970: created)
                let t = title.isEmpty ? String(first.prefix(28)) : title
                let info: DSHSessionInfo?
                if t.isEmpty || t.hasPrefix("<system-reminder>") || t.hasPrefix("You are teammate") {
                    info = nil
                } else {
                    info = DSHSessionInfo(id: id, title: t, cwd: cwd, firstPrompt: first, updated: updated)
                }
                entry = SessionCacheEntry(modified: modified, size: size, info: info)
                sessionCache[id] = entry
            }
            if let info = entry.info { out.append(info) }
        }
        sessionCache = sessionCache.filter { liveIDs.contains($0.key) }
        return Array(out.sorted { $0.updated > $1.updated }.prefix(limit))
    }

    func transcriptURL(for s: DSHSessionInfo) -> URL? {
        let base = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".dsh/sessions")
        let enc = "--" + s.cwd.replacingOccurrences(of: "/", with: "-") + "--"
        let direct = base.appendingPathComponent(enc).appendingPathComponent(s.id).appendingPathComponent("session.v4.jsonl.zstd")
        if FileManager.default.fileExists(atPath: direct.path) { return direct }
        // fallback: 在所有工作区下找这个 session id
        if let dirs = try? FileManager.default.contentsOfDirectory(at: base, includingPropertiesForKeys: nil) {
            for d in dirs {
                let p = d.appendingPathComponent(s.id).appendingPathComponent("session.v4.jsonl.zstd")
                if FileManager.default.fileExists(atPath: p.path) { return p }
            }
        }
        return nil
    }

    func tokenUsage(for s: DSHSessionInfo) -> Int? {
        let dir = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".dsh/storages/session_projcache/sessions")
        let file = dir.appendingPathComponent(s.id + ".json")
        guard let values = try? file.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey]),
              let modified = values.contentModificationDate else {
            tokenCache.removeValue(forKey: s.id)
            return nil
        }
        let size = values.fileSize ?? 0
        if let cached = tokenCache[s.id], cached.modified == modified, cached.size == size { return cached.tokens }
        let tokens: Int?
        if let data = try? Data(contentsOf: file),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let record = obj["record"] as? [String: Any],
           let rows = record["rows"] as? [String: Any],
           let usage = rows["tokenUsage"] as? [String: Any],
           let val = usage["val"] as? [String: Any],
           let totals = val["totals"] as? [String: Any] {
            let uncached = (totals["uncachedInputTokens"] as? NSNumber)?.intValue ?? 0
            let out = (totals["outputTokens"] as? NSNumber)?.intValue ?? 0
            let write = (totals["cacheWriteTokens"] as? NSNumber)?.intValue ?? 0
            tokens = uncached + out + write
        } else {
            tokens = nil
        }
        tokenCache[s.id] = TokenCacheEntry(modified: modified, size: size, tokens: tokens)
        return tokens
    }

    func transcript(for s: DSHSessionInfo, maxMessages: Int = 36, maxChars: Int = 16000) -> [(String, String)] {
        guard let url = transcriptURL(for: s) else { return [] }
        let zstd = ["/opt/homebrew/bin/zstd", "/usr/local/bin/zstd", "/usr/bin/zstd"].first { FileManager.default.isExecutableFile(atPath: $0) } ?? "/opt/homebrew/bin/zstd"
        let p = Process()
        p.executableURL = URL(fileURLWithPath: zstd)
        p.arguments = ["-dc", url.path]
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = Pipe()
        do { try p.run() } catch { return [] }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        guard let text = String(data: data, encoding: .utf8) else { return [] }

        var msgs: [(String, String)] = []
        for line in text.split(separator: "\n") {
            guard let d = line.data(using: .utf8),
                  let obj = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                  let type = obj["type"] as? String else { continue }
            if type == "user/message" {
                let source = (obj["data"] as? [String: Any])?["source"] as? [String: Any] ?? [:]
                guard (source["kind"] as? String) == "user" else { continue }
                let content = (obj["data"] as? [String: Any])?["content"] as? [[String: Any]] ?? []
                let t = content.filter { ($0["type"] as? String) == "text" }.compactMap { $0["text"] as? String }.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                if !t.isEmpty { msgs.append(("用户", t)) }
            } else if type == "assistant/message" {
                let content = ((obj["data"] as? [String: Any])?["message"] as? [String: Any])?["content"] as? [[String: Any]] ?? []
                let t = content.filter { ($0["type"] as? String) == "text" }.compactMap { $0["text"] as? String }.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                if !t.isEmpty { msgs.append(("助手", t)) }
            }
        }
        var out: [(String, String)] = []
        var total = 0
        for m in msgs.reversed() {
            if out.count >= maxMessages { break }
            if total + m.1.count > maxChars, !out.isEmpty { break }
            out.append(m)
            total += m.1.count
        }
        return out.reversed()
    }
}

struct TokenUsageSummary {
    let dsh: Int?
    let codex: Int?
}

final class TokenUsageStore {
    static let shared = TokenUsageStore()
    private struct CodexSnapshot {
        let url: URL
        let modified: Date
        let size: Int
        let tokens: Int?
    }
    private var codexSnapshot: CodexSnapshot?

    func summary() -> TokenUsageSummary {
        let dsh = DSHSessionStore.shared.recent(limit: 1).first.flatMap { DSHSessionStore.shared.tokenUsage(for: $0) }
        return TokenUsageSummary(dsh: dsh, codex: latestCodexTokens())
    }

    private func latestCodexTokens() -> Int? {
        let base = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".codex/sessions")
        guard let en = FileManager.default.enumerator(at: base, includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey], options: [.skipsHiddenFiles]) else { return codexSnapshot?.tokens }
        var latest: URL?
        var latestDate = Date.distantPast
        var latestSize = 0
        for case let url as URL in en where url.pathExtension == "jsonl" {
            guard let values = try? url.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey]) else { continue }
            let d = values.contentModificationDate ?? .distantPast
            let size = values.fileSize ?? 0
            if let current = latest {
                if d > latestDate || (d == latestDate && url.path > current.path) {
                    latestDate = d; latestSize = size; latest = url
                }
            } else {
                latestDate = d; latestSize = size; latest = url
            }
        }
        guard let url = latest else { return nil }
        if let cached = codexSnapshot, cached.url == url, cached.modified == latestDate, cached.size == latestSize {
            return cached.tokens
        }
        let tokens = latestCodexTokenDelta(in: url, fileSize: latestSize)
        codexSnapshot = CodexSnapshot(url: url, modified: latestDate, size: latestSize, tokens: tokens)
        return tokens
    }

    private func latestCodexTokenDelta(in url: URL, fileSize: Int) -> Int? {
        guard fileSize > 0, let fh = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? fh.close() }
        let tokenMarker = Data("\"token_count\"".utf8)
        var window = min(fileSize, 512 * 1024)
        while true {
            let start = max(0, fileSize - window)
            do { try fh.seek(toOffset: UInt64(start)) } catch { return nil }
            let data = fh.readDataToEndOfFile()
            if data.isEmpty {
                if start == 0 { return nil }
                window = min(fileSize, window * 2)
                continue
            }
            var scan = data
            if start > 0 {
                guard let newline = scan.firstIndex(of: 0x0A) else {
                    window = min(fileSize, window * 2)
                    continue
                }
                let keepFrom = scan.index(after: newline)
                scan = Data(scan[keepFrom...])
            }
            if scan.isEmpty {
                if start == 0 { return nil }
                window = min(fileSize, window * 2)
                continue
            }
            for line in scan.split(separator: 0x0A, omittingEmptySubsequences: true).reversed() {
                let lineData = Data(line)
                guard lineData.range(of: tokenMarker) != nil,
                      let obj = try? JSONSerialization.jsonObject(with: lineData) as? [String: Any],
                      (obj["type"] as? String) == "event_msg",
                      let payload = obj["payload"] as? [String: Any],
                      (payload["type"] as? String) == "token_count",
                      let info = payload["info"] as? [String: Any],
                      let usage = info["total_token_usage"] as? [String: Any],
                      let all = (usage["total_tokens"] as? NSNumber)?.intValue else { continue }
                let cached = (usage["cached_input_tokens"] as? NSNumber)?.intValue ?? 0
                // 与 Codex 自己的 TokenUsage::blended_total 对齐：
                // (input - cached_input) + output；reasoning_output_tokens 不额外相加。
                // 旧公式 total - cached 在 806 条历史事件中与之一致，但 total 被
                // fill_to_context_window 改写时会失真，因此优先用 input/output。
                if let input = (usage["input_tokens"] as? NSNumber)?.intValue,
                   let output = (usage["output_tokens"] as? NSNumber)?.intValue {
                    return max(0, max(0, input - cached) + max(0, output))
                }
                return max(0, all - cached)
            }
            if start == 0 { return nil }
            window = min(fileSize, window * 2)
        }
    }

    static func short(_ n: Int) -> String {
        if n >= 1_000_000_000 { return String(format: "%.2fB", Double(n) / 1_000_000_000) }
        if n >= 1_000_000 { return String(format: "%.2fM", Double(n) / 1_000_000) }
        if n >= 1_000 { return String(format: "%.1fk", Double(n) / 1_000) }
        return "\(n)"
    }
}

final class DSHSync {
    static let shared = DSHSync()
    let root = NSHomeDirectory() + "/NotchStats"

    func sync(_ s: DSHSessionInfo) -> Bool {
        let msgs = DSHSessionStore.shared.transcript(for: s)
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "yyyy-MM-dd HH:mm"
        let now = df.string(from: Date())
        var md = """
        # DSH → Codex 同步会话

        - 来源 DSH 会话：\(s.title)
        - Session：\(s.id)
        - 原工作目录：\(s.cwd)
        - 同步时间：\(now)
        - 说明：这是从NotchStats「同步会话」导出的上下文，供 Codex 接着做。不要重复已完成的工作。

        ## 对话记录

        """
        if msgs.isEmpty {
            md += "（未读到对话正文；请直接根据标题和项目文件继续。）\n\n"
        } else {
            for (role, text) in msgs {
                md += "### \(role)\n\n\(text)\n\n"
            }
        }
        md += """
        ## 接下来的工作

        1. 先读 `AGENTS.md` 和 `HANDOFF.md`；
        2. 基于上面的 DSH 对话继续用户最后未完成的需求；
        3. 已完成的不要重做；不确定的先问用户；
        4. 做完后用 `agent-handoff note "..."` 更新交接本。
        """
        let path = root + "/CODEX_SYNC.md"
        do { try md.write(toFile: path, atomically: true, encoding: .utf8) } catch { return false }
        let entry = "\n## \(now) · NotchStats同步\n\n- 已从 DSH 会话「\(s.title)」导出到 `CODEX_SYNC.md`，供 Codex 继续。\n- Session：`\(s.id)`；原工作目录：`\(s.cwd)`。\n"
        if let h = try? String(contentsOfFile: root + "/HANDOFF.md", encoding: .utf8) {
            try? (h + entry).write(toFile: root + "/HANDOFF.md", atomically: true, encoding: .utf8)
        }
        return true
    }
}

// MARK: - 共享任务桥（.coordination/bridge.json）
struct AgentBridgeHistory: Decodable {
    let at: String
    let by: String
    let kind: String
    let text: String
}

struct AgentBridgeTask: Decodable {
    let id: String
    let title: String
    let detail: String?
    let status: String
    let priority: String?
    let createdBy: String?
    let owner: String?
    let createdAt: String?
    let updatedAt: String?
    let result: String?
    let history: [AgentBridgeHistory]?
}

final class AgentBridgeStore {
    static let shared = AgentBridgeStore()
    // 读 Application Support 镜像，避免启动/切到工位页时访问「桌面」触发 TCC；agent-bridge 会同步写这里
    let fileURL = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support/NotchStats/bridge.json")

    func load() -> [AgentBridgeTask] {
        guard let data = try? Data(contentsOf: fileURL),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let tasks = obj["tasks"] as? [[String: Any]] else { return [] }
        return tasks.compactMap { dict in
            guard let id = dict["id"] as? String, let title = dict["title"] as? String,
                  let status = dict["status"] as? String else { return nil }
            let history = (dict["history"] as? [[String: Any]] ?? []).compactMap { h -> AgentBridgeHistory? in
                guard let at = h["at"] as? String, let by = h["by"] as? String,
                      let kind = h["kind"] as? String, let text = h["text"] as? String else { return nil }
                return AgentBridgeHistory(at: at, by: by, kind: kind, text: text)
            }
            return AgentBridgeTask(id: id, title: title, detail: dict["detail"] as? String,
                                   status: status, priority: dict["priority"] as? String,
                                   createdBy: dict["createdBy"] as? String, owner: dict["owner"] as? String,
                                   createdAt: dict["createdAt"] as? String, updatedAt: dict["updatedAt"] as? String,
                                   result: dict["result"] as? String, history: history)
        }
    }

    func currentTask(_ tasks: [AgentBridgeTask]) -> AgentBridgeTask? {
        if let working = tasks.filter({ $0.status == "working" }).sorted(by: updatedNewest).first { return working }
        let priority: [String: Int] = ["high": 0, "normal": 1, "low": 2]
        if let pending = tasks.filter({ $0.status == "pending" }).sorted(by: {
            let a = priority[$0.priority ?? "normal"] ?? 1
            let b = priority[$1.priority ?? "normal"] ?? 1
            if a != b { return a < b }
            return ($0.createdAt ?? "") < ($1.createdAt ?? "")
        }).first { return pending }
        return tasks.filter({ $0.status == "done" }).sorted(by: updatedNewest).first
    }

    private func updatedNewest(_ a: AgentBridgeTask, _ b: AgentBridgeTask) -> Bool {
        (a.updatedAt ?? "") > (b.updatedAt ?? "")
    }

    func recentEvents(_ tasks: [AgentBridgeTask], limit: Int = 8) -> [(AgentBridgeTask, AgentBridgeHistory)] {
        var rows: [(AgentBridgeTask, AgentBridgeHistory)] = []
        for task in tasks {
            for event in task.history ?? [] { rows.append((task, event)) }
        }
        rows.sort { $0.1.at < $1.1.at }
        return Array(rows.suffix(limit))
    }
}

enum WorkerState {
    case idle
    case posting
    case waiting
    case working
    case done

    var text: String {
        switch self {
        case .idle: return "待命"
        case .posting: return "交付任务"
        case .waiting: return "等待中"
        case .working: return "工作中"
        case .done: return "已完成"
        }
    }
}

final class WorkerSceneView: NSView {
    var dshState: WorkerState = .idle { didSet { needsDisplay = true } }
    var codexState: WorkerState = .idle { didSet { needsDisplay = true } }
    var dshTokenText: String = "" { didSet { needsDisplay = true } }
    var codexTokenText: String = "" { didSet { needsDisplay = true } }
    private var phase: CGFloat = 0
    private var timer: Timer?

    private lazy var dshLogo: NSImage? = {
        if let u = Bundle.main.url(forResource: "logo-dsh", withExtension: "png"), let i = NSImage(contentsOf: u) { return i }
        let app = "/Applications/DeepSeek Harness.app"
        guard FileManager.default.fileExists(atPath: app) else { return nil }
        return NSWorkspace.shared.icon(forFile: app)
    }()

    private lazy var codexLogo: NSImage? = {
        if let u = Bundle.main.url(forResource: "logo-codex", withExtension: "png"), let i = NSImage(contentsOf: u) { return i }
        let app = "/Applications/ChatGPT.app"
        guard FileManager.default.fileExists(atPath: app) else { return nil }
        return NSWorkspace.shared.icon(forFile: app)
    }()

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.10, repeats: true) { [weak self] _ in
            guard let self = self,
                  self.window?.isVisible == true,
                  !self.isHiddenOrHasHiddenAncestor,
                  self.visibleRect.intersects(self.bounds) else { return }
            self.phase += 0.13
            self.needsDisplay = true
        }
        if let timer = timer { RunLoop.main.add(timer, forMode: .common) }
    }

    required init?(coder: NSCoder) { fatalError() }
    deinit { timer?.invalidate() }

    private func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
        // 黑白主题：把原色按亮度映射为灰阶
        let lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
        return NSColor(calibratedWhite: lum, alpha: a)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let w = bounds.width, h = bounds.height
        let bg = NSBezierPath(roundedRect: bounds, xRadius: 14, yRadius: 14)
        NSGraphicsContext.saveGraphicsState()
        bg.addClip()

        // 深空渐变底
        NSGradient(colors: [rgb(0.045, 0.055, 0.12), rgb(0.075, 0.055, 0.16), rgb(0.035, 0.085, 0.13)])?.draw(in: bg, angle: 28)
        // 星点
        let stars: [(CGFloat, CGFloat, CGFloat)] = [(0.08, 0.82, 1.2), (0.16, 0.92, 0.9), (0.27, 0.86, 1.1), (0.38, 0.94, 0.8), (0.49, 0.88, 1.3), (0.60, 0.93, 0.8), (0.71, 0.85, 1.0), (0.82, 0.91, 1.2), (0.91, 0.82, 0.9), (0.12, 0.66, 0.7), (0.88, 0.68, 0.7)]
        for (i, s) in stars.enumerated() {
            let tw = 0.25 + 0.2 * abs(sin(phase * 0.8 + CGFloat(i)))
            rgb(0.85, 0.9, 1.0, tw).setFill()
            NSBezierPath(ovalIn: NSRect(x: s.0 * w, y: s.1 * h, width: s.2, height: s.2)).fill()
        }
        // 地面透视网格
        let floorY: CGFloat = 26
        NSGradient(colors: [rgb(0.02, 0.03, 0.075, 0.2), rgb(0.06, 0.055, 0.13, 0.8)])?.draw(in: NSRect(x: 0, y: 0, width: w, height: floorY), angle: 90)
        for i in 0..<8 {
            let t = CGFloat(i) / 7.0
            rgb(0.55, 0.6, 0.95, 0.10).setStroke()
            let p = NSBezierPath()
            p.move(to: NSPoint(x: w * 0.5 + (t - 0.5) * w * 0.35, y: floorY))
            p.line(to: NSPoint(x: w * 0.5 + (t - 0.5) * w * 1.9, y: 0))
            p.lineWidth = 0.8
            p.stroke()
        }
        for y in [5.0, 11.0, 17.0, 23.0] as [CGFloat] {
            rgb(0.55, 0.6, 0.95, 0.09).setStroke()
            let p = NSBezierPath()
            p.move(to: NSPoint(x: 0, y: y)); p.line(to: NSPoint(x: w, y: y)); p.lineWidth = 0.8; p.stroke()
        }
        // 中央光带
        let beam = NSBezierPath()
        beam.move(to: NSPoint(x: w * 0.5, y: 18))
        beam.line(to: NSPoint(x: w * 0.5, y: h - 18))
        rgb(0.65, 0.72, 1.0, 0.06 + 0.03 * sin(phase)).setStroke()
        beam.lineWidth = 22
        beam.stroke()
        let hi = NSBezierPath()
        hi.move(to: NSPoint(x: w * 0.5, y: 18)); hi.line(to: NSPoint(x: w * 0.5, y: h - 18))
        rgb(0.8, 0.85, 1.0, 0.14).setStroke(); hi.lineWidth = 1; hi.stroke()

        let podY: CGFloat = 8
        let podH = h - 16
        let podW: CGFloat = 174
        drawStation(x: 6, y: podY, w: podW, h: podH, name: "DSH", role: "DeepSeek Harness", state: dshState, tint: rgb(0.72, 0.48, 1.0))
        drawStation(x: 202, y: podY, w: podW, h: podH, name: "Codex", role: "Codex CLI", state: codexState, tint: rgb(0.24, 0.86, 0.80))

        // 中间同步徽章
        let badge = NSRect(x: w * 0.5 - 11, y: h * 0.5 - 4, width: 22, height: 22)
        let bGlow = NSBezierPath(ovalIn: badge.insetBy(dx: -6, dy: -6))
        rgb(0.7, 0.75, 1.0, 0.10 + 0.04 * sin(phase)).setFill(); bGlow.fill()
        NSColor(calibratedWhite: 0.073, alpha: 0.96).setFill()
        NSBezierPath(ovalIn: badge).fill()
        rgb(0.75, 0.8, 1.0, 0.35).setStroke()
        let bc = NSBezierPath(ovalIn: badge); bc.lineWidth = 1; bc.stroke()
        let sym = NSAttributedString(string: "⇄", attributes: [.font: NSFont.systemFont(ofSize: 12, weight: .bold), .foregroundColor: rgb(0.86, 0.89, 1.0, 0.95)])
        let sz = sym.size()
        sym.draw(at: NSPoint(x: badge.midX - sz.width / 2, y: badge.midY - sz.height / 2))

        NSGraphicsContext.restoreGraphicsState()
        rgb(1, 1, 1, 0.16).setStroke()
        let border = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 14, yRadius: 14)
        border.lineWidth = 1
        border.stroke()
    }

    private func drawStation(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, name: String, role: String, state: WorkerState, tint: NSColor) {
        let active = state == .working
        let waiting = state == .waiting
        let done = state == .done
        let pulse = active ? (0.22 + 0.08 * sin(phase * 1.4)) : (done ? 0.12 : 0.06)

        // 工位背景光晕
        let glow = NSBezierPath(ovalIn: NSRect(x: x + 10, y: y + 18, width: w - 20, height: h - 36))
        tint.withAlphaComponent(pulse).setFill(); glow.fill()

        // 工位卡（玻璃）
        let pod = NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: 13, yRadius: 13)
        NSGradient(colors: [tint.withAlphaComponent(0.26), tint.withAlphaComponent(0.07), rgb(0.03, 0.04, 0.09, 0.55)])?.draw(in: pod, angle: 90)
        tint.withAlphaComponent(active ? 0.55 : (done ? 0.4 : 0.24)).setStroke()
        pod.lineWidth = 1
        pod.stroke()
        // 顶部高光
        let shine = NSBezierPath(roundedRect: NSRect(x: x + 10, y: y + h - 7, width: w - 20, height: 2), xRadius: 1, yRadius: 1)
        rgb(1, 1, 1, 0.18).setFill(); shine.fill()

        // 状态胶囊
        let pillRect = NSRect(x: x + 9, y: y + h - 24, width: 112, height: 17)
        let pill = NSBezierPath(roundedRect: pillRect, xRadius: 8.5, yRadius: 8.5)
        rgb(0.02, 0.03, 0.075, 0.78).setFill(); pill.fill()
        tint.withAlphaComponent(0.28).setStroke(); pill.lineWidth = 0.8; pill.stroke()
        let dotColor: NSColor
        switch state {
        case .working: dotColor = rgb(0.35, 1.0, 0.62)
        case .done: dotColor = rgb(0.35, 0.95, 0.9)
        case .waiting: dotColor = rgb(1.0, 0.72, 0.3)
        case .posting: dotColor = rgb(0.85, 0.7, 1.0)
        case .idle: dotColor = rgb(0.8, 0.82, 0.9, 0.45)
        }
        let dotPulse = active ? (0.55 + 0.45 * abs(sin(phase * 2))) : 1.0
        dotColor.withAlphaComponent(dotPulse).setFill()
        NSBezierPath(ovalIn: NSRect(x: pillRect.minX + 7, y: pillRect.minY + 5, width: 7, height: 7)).fill()
        let pillText = NSAttributedString(string: "\(name) · \(state.text)", attributes: [
            .font: NSFont.systemFont(ofSize: 9.5, weight: .semibold),
            .foregroundColor: rgb(0.95, 0.96, 1.0, 0.95)
        ])
        pillText.draw(at: NSPoint(x: pillRect.minX + 19, y: pillRect.minY + 3))
        // 桌面
        let deskY = y + 29
        let desk = NSBezierPath(roundedRect: NSRect(x: x + 8, y: deskY, width: w - 16, height: 7), xRadius: 3, yRadius: 3)
        NSGradient(colors: [rgb(0.22, 0.25, 0.38), rgb(0.10, 0.12, 0.21)])?.draw(in: desk, angle: 90)
        rgb(0.9, 0.92, 1.0, 0.10).setStroke(); desk.lineWidth = 0.8; desk.stroke()
        // 桌腿
        rgb(0.10, 0.12, 0.20).setFill()
        NSBezierPath(roundedRect: NSRect(x: x + 22, y: y + 10, width: 5, height: 19), xRadius: 2, yRadius: 2).fill()
        NSBezierPath(roundedRect: NSRect(x: x + w - 27, y: y + 10, width: 5, height: 19), xRadius: 2, yRadius: 2).fill()
        // 键盘
        let kb = NSBezierPath(roundedRect: NSRect(x: x + 80, y: deskY + 2, width: 40, height: 4), xRadius: 2, yRadius: 2)
        rgb(0.28, 0.31, 0.44).setFill(); kb.fill()
        rgb(1, 1, 1, 0.18).setStroke(); kb.lineWidth = 0.5; kb.stroke()

        // 显示器
        let monX = x + 90, monY = deskY + 17, monW: CGFloat = 70, monH: CGFloat = 46
        let monGlow = NSBezierPath(ovalIn: NSRect(x: monX - 8, y: monY - 8, width: monW + 16, height: monH + 16))
        tint.withAlphaComponent(active ? 0.28 + 0.08 * sin(phase * 1.6) : (done ? 0.14 : 0.08)).setFill(); monGlow.fill()
        // 支架
        rgb(0.14, 0.17, 0.28).setFill()
        NSBezierPath(roundedRect: NSRect(x: monX + monW/2 - 5, y: monY - 9, width: 10, height: 10), xRadius: 2, yRadius: 2).fill()
        NSBezierPath(roundedRect: NSRect(x: monX + monW/2 - 16, y: monY - 11, width: 32, height: 4), xRadius: 2, yRadius: 2).fill()
        // 屏幕
        let screen = NSBezierPath(roundedRect: NSRect(x: monX, y: monY, width: monW, height: monH), xRadius: 5, yRadius: 5)
        NSGradient(colors: [rgb(0.025, 0.035, 0.075), tint.withAlphaComponent(0.20), rgb(0.015, 0.025, 0.055)])?.draw(in: screen, angle: 60)
        tint.withAlphaComponent(active ? 0.9 : (done ? 0.65 : 0.38)).setStroke(); screen.lineWidth = 1.2; screen.stroke()
        // 屏幕内容
        if done {
            let check = NSAttributedString(string: "✓", attributes: [.font: NSFont.systemFont(ofSize: 22, weight: .bold), .foregroundColor: rgb(0.36, 0.98, 0.78)])
            let sz = check.size()
            check.draw(at: NSPoint(x: monX + (monW - sz.width)/2, y: monY + (monH - sz.height)/2))
        } else {
            for row in 0..<4 {
                let baseW: CGFloat = [38, 48, 28, 42][row]
                let wv = active ? baseW + 4 * sin(phase * 1.8 + CGFloat(row) * 0.9) : baseW
                let color = tint.withAlphaComponent(active ? 0.85 : (waiting ? 0.32 : 0.22))
                color.setStroke()
                let line = NSBezierPath()
                line.move(to: NSPoint(x: monX + 8, y: monY + monH - 11 - CGFloat(row) * 8))
                line.line(to: NSPoint(x: monX + 8 + max(6, wv), y: monY + monH - 11 - CGFloat(row) * 8))
                line.lineWidth = 2
                line.lineCapStyle = .round
                line.stroke()
            }
            if active {
                rgb(1, 1, 1, 0.8).setFill()
                let typing = monX + 10 + (abs(sin(phase * 2.2)) * 36)
                NSBezierPath(roundedRect: NSRect(x: typing, y: monY + 8, width: 3, height: 7), xRadius: 1, yRadius: 1).fill()
            }
        }

        // 小人
        let cx = x + 40
        let seatY = y + 13
        // 椅子
        rgb(0.10, 0.12, 0.22).setFill()
        NSBezierPath(roundedRect: NSRect(x: cx - 15, y: seatY, width: 28, height: 30), xRadius: 9, yRadius: 9).fill()
        rgb(0.35, 0.38, 0.55, 0.5).setStroke()
        let chairEdge = NSBezierPath(roundedRect: NSRect(x: cx - 15, y: seatY, width: 28, height: 30), xRadius: 9, yRadius: 9); chairEdge.lineWidth = 0.8; chairEdge.stroke()
        // 身体（连帽衫）
        let bodyRect = NSRect(x: cx - 10, y: seatY + 5, width: 21, height: 25)
        let body = NSBezierPath(roundedRect: bodyRect, xRadius: 8, yRadius: 8)
        NSGradient(colors: [tint.withAlphaComponent(0.98), tint.withAlphaComponent(0.68)])?.draw(in: body, angle: 90)
        rgb(1, 1, 1, 0.18).setStroke(); body.lineWidth = 0.7; body.stroke()
        // 兜帽线
        rgb(0.05, 0.06, 0.12, 0.35).setStroke()
        let hood = NSBezierPath()
        hood.move(to: NSPoint(x: cx - 5, y: seatY + 27))
        hood.curve(to: NSPoint(x: cx + 5, y: seatY + 27), controlPoint1: NSPoint(x: cx - 2, y: seatY + 24), controlPoint2: NSPoint(x: cx + 2, y: seatY + 24))
        hood.lineWidth = 1; hood.stroke()
        // 脖子
        rgb(0.86, 0.67, 0.56).setFill()
        NSBezierPath(roundedRect: NSRect(x: cx - 4, y: seatY + 28, width: 8, height: 5), xRadius: 2, yRadius: 2).fill()
        // 头
        let skin = rgb(0.98, 0.79, 0.66)
        let head = NSBezierPath(ovalIn: NSRect(x: cx - 9, y: seatY + 32, width: 18, height: 18))
        skin.setFill(); head.fill()
        // 头发
        let hair = NSBezierPath()
        hair.move(to: NSPoint(x: cx - 9, y: seatY + 44))
        hair.curve(to: NSPoint(x: cx + 9, y: seatY + 44), controlPoint1: NSPoint(x: cx - 7, y: seatY + 56), controlPoint2: NSPoint(x: cx + 7, y: seatY + 55))
        hair.line(to: NSPoint(x: cx + 8, y: seatY + 39))
        hair.curve(to: NSPoint(x: cx - 8, y: seatY + 39), controlPoint1: NSPoint(x: cx + 2, y: seatY + 46), controlPoint2: NSPoint(x: cx - 4, y: seatY + 46))
        hair.close()
        rgb(0.07, 0.075, 0.13).setFill(); hair.fill()
        // 耳朵
        rgb(0.94, 0.74, 0.61).setFill()
        NSBezierPath(ovalIn: NSRect(x: cx - 11, y: seatY + 38, width: 4, height: 5)).fill()
        NSBezierPath(ovalIn: NSRect(x: cx + 7, y: seatY + 38, width: 4, height: 5)).fill()
        // 眼睛
        rgb(0.10, 0.10, 0.16).setFill()
        let blink = (abs(sin(phase * 0.55)) < 0.06) ? 1.0 : 2.0
        NSBezierPath(ovalIn: NSRect(x: cx - 5, y: seatY + 40, width: 2.4, height: blink)).fill()
        NSBezierPath(ovalIn: NSRect(x: cx + 3, y: seatY + 40, width: 2.4, height: blink)).fill()
        // 腮红
        rgb(0.95, 0.55, 0.58, 0.35).setFill()
        NSBezierPath(ovalIn: NSRect(x: cx - 8, y: seatY + 36.5, width: 4, height: 2.2)).fill()
        NSBezierPath(ovalIn: NSRect(x: cx + 4, y: seatY + 36.5, width: 4, height: 2.2)).fill()
        // 手臂：工作中快速敲键盘
        let armLift = active ? 1.0 + sin(phase * 3.0) * 2.6 : 0
        let arm = NSBezierPath()
        arm.move(to: NSPoint(x: cx + 8, y: seatY + 20))
        arm.line(to: NSPoint(x: x + 88, y: deskY + 7 + armLift))
        arm.line(to: NSPoint(x: x + 110, y: deskY + 8 - armLift * 0.4))
        tint.withAlphaComponent(0.95).setStroke()
        arm.lineWidth = 4; arm.lineCapStyle = .round; arm.lineJoinStyle = .round; arm.stroke()
        // 手
        rgb(0.98, 0.79, 0.66).setFill()
        NSBezierPath(ovalIn: NSRect(x: x + 108, y: deskY + 4 - armLift * 0.4, width: 6, height: 6)).fill()
        // 另一只手
        let arm2 = NSBezierPath()
        arm2.move(to: NSPoint(x: cx - 8, y: seatY + 20))
        arm2.line(to: NSPoint(x: x + 82, y: deskY + 7 + armLift * 0.5))
        arm2.line(to: NSPoint(x: x + 100, y: deskY + 8 - armLift * 0.2))
        tint.withAlphaComponent(0.95).setStroke()
        arm2.lineWidth = 4; arm2.lineCapStyle = .round; arm2.lineJoinStyle = .round; arm2.stroke()
        NSBezierPath(ovalIn: NSRect(x: x + 97, y: deskY + 4 - armLift * 0.2, width: 6, height: 6)).fill()

        // 状态小装饰
        if waiting {
            let zz = NSAttributedString(string: "z z", attributes: [.font: NSFont.systemFont(ofSize: 8, weight: .semibold), .foregroundColor: rgb(1.0, 0.75, 0.35, 0.7)])
            zz.draw(at: NSPoint(x: cx + 12, y: seatY + 47 + sin(phase) * 1.5))
        }
        // 右上角：各家 logo
        let logoRect = NSRect(x: x + w - 33, y: y + h - 26, width: 24, height: 24)
        let logoBG = NSBezierPath(roundedRect: logoRect, xRadius: 7, yRadius: 7)
        rgb(1, 1, 1, 0.94).setFill(); logoBG.fill()
        tint.withAlphaComponent(0.45).setStroke(); logoBG.lineWidth = 0.8; logoBG.stroke()
        if let img = (name == "DSH" ? dshLogo : codexLogo) {
            img.draw(in: logoRect.insetBy(dx: 2.5, dy: 2.5), from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        } else {
            let fallback = NSAttributedString(string: name == "DSH" ? "D" : "C", attributes: [.font: NSFont.systemFont(ofSize: 10, weight: .heavy), .foregroundColor: tint])
            let fs = fallback.size()
            fallback.draw(at: NSPoint(x: logoRect.midX - fs.width / 2, y: logoRect.midY - fs.height / 2))
        }

        // 底部：每个 agent 的 TOK 消耗
        let tok = name == "DSH" ? dshTokenText : codexTokenText
        let tokText = "TOK " + (tok.isEmpty ? "—" : tok)
        let tokAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 7.4, weight: .semibold),
            .foregroundColor: rgb(0.9, 0.92, 1.0, 0.82)
        ]
        let tsz = (tokText as NSString).size(withAttributes: tokAttrs)
        let tokRect = NSRect(x: x + w - 78, y: y + 3, width: 70, height: 13)
        let tokBG = NSBezierPath(roundedRect: tokRect, xRadius: 6.5, yRadius: 6.5)
        rgb(0.02, 0.03, 0.07, 0.78).setFill(); tokBG.fill()
        tint.withAlphaComponent(0.28).setStroke(); tokBG.lineWidth = 0.7; tokBG.stroke()
        (tokText as NSString).draw(at: NSPoint(x: tokRect.midX - tsz.width / 2, y: tokRect.minY + 1.6), withAttributes: tokAttrs)
    }
}

final class BridgeChatBubble: NSView {
    override var isFlipped: Bool { true }

    init(frame: NSRect, by: String, time: String, text: String) {
        super.init(frame: frame)
        wantsLayer = true
        let isDSH = by.lowercased().contains("dsh")
        let color = isDSH ? NSColor(calibratedWhite: 0.569, alpha: 1) : NSColor(calibratedWhite: 0.724, alpha: 1)
        let avatar = NSTextField(labelWithString: isDSH ? "D" : "C")
        avatar.alignment = .center
        avatar.font = NSFont.systemFont(ofSize: 10, weight: .bold)
        avatar.textColor = .white
        avatar.wantsLayer = true
        avatar.layer?.backgroundColor = color.withAlphaComponent(0.9).cgColor
        avatar.layer?.cornerRadius = 11
        avatar.layer?.borderWidth = 1
        avatar.layer?.borderColor = color.withAlphaComponent(0.5).cgColor
        avatar.frame = NSRect(x: isDSH ? 0 : 338, y: 4, width: 22, height: 22)
        addSubview(avatar)

        let bubbleFrame = NSRect(x: isDSH ? 28 : 26, y: 0, width: 306, height: frame.height - 2)
        let bubbleBg = NSView(frame: bubbleFrame)
        bubbleBg.wantsLayer = true
        bubbleBg.layer?.cornerRadius = 11
        bubbleBg.layer?.backgroundColor = color.withAlphaComponent(isDSH ? 0.13 : 0.12).cgColor
        bubbleBg.layer?.borderWidth = 0.8
        bubbleBg.layer?.borderColor = color.withAlphaComponent(0.22).cgColor
        addSubview(bubbleBg)

        let bubble = NSTextField(wrappingLabelWithString: "\(time)  \(text)")
        bubble.font = NSFont.systemFont(ofSize: 10.5)
        bubble.textColor = NSColor(calibratedWhite: 0.940, alpha: 0.94)
        bubble.maximumNumberOfLines = 2
        bubble.lineBreakMode = .byWordWrapping
        bubble.cell?.truncatesLastVisibleLine = true
        bubble.drawsBackground = false
        bubble.isBezeled = false
        bubble.frame = NSRect(x: 10, y: 6, width: 286, height: 34)
        bubbleBg.addSubview(bubble)
    }

    required init?(coder: NSCoder) { fatalError() }
}

final class SyncView: NSView {
    let iconView = NSImageView()
    let titleLabel = NSTextField(labelWithString: "协作工位")
    let subLabel = NSTextField(labelWithString: "DSH × Codex")
    let scene = WorkerSceneView(frame: .zero)
    let taskBar = NSView()
    let taskLabel = NSTextField(labelWithString: "暂无共享任务")
    var modeButtons: [NSButton] = []
    var modeIndex = 0
    private let liquid = LiquidTabIndicator(frame: .zero)
    private var pointerInsideTab = false
    private var settleWork: DispatchWorkItem?
    private var lastLiquidMode = -1
    let scroll = NSScrollView()
    let doc = FlippedView()
    let statusLabel = NSTextField(labelWithString: "点一个 DSH 会话 → 等 1 秒 → 终端运行 codex")
    let copyButton = NSButton(title: "复制 codex 命令", target: nil, action: nil)
    let startButton = NSButton(title: "启动双智能体", target: nil, action: nil)
    var onStartAgents: (() -> String?)?
    var buttons: [NSButton] = []
    var sessions: [DSHSessionInfo] = []
    var selectedID: String?
    var bridgeTimer: Timer?
    var bridgeSignature: String?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.11).cgColor

        iconView.image = NSImage(systemSymbolName: "person.2.fill", accessibilityDescription: "协作工位")
        iconView.contentTintColor = Daisy.primary
        iconView.imageScaling = .scaleProportionallyDown
        addSubview(iconView)

        titleLabel.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .labelColor
        addSubview(titleLabel)

        subLabel.font = NSFont.systemFont(ofSize: 9.5)
        subLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        subLabel.alignment = .right
        addSubview(subLabel)

        for (i, name) in ["工位", "会话"].enumerated() {
            let b = HoverTabButton(title: name, target: self, action: #selector(modeClicked(_:)))
            b.tag = i
            b.isBordered = false
            b.font = NSFont.systemFont(ofSize: 10.5, weight: .medium)
            b.wantsLayer = true
            b.layer?.cornerRadius = 6
            b.onHover = { [weak self] in self?.hoverSelectMode(i) }
            b.onExit = { [weak self] in self?.handleModeExit(i) }
            b.onMove = { [weak self] event in self?.handleModeMove(i, event: event) }
            addSubview(b)
            modeButtons.append(b)
        }
        if let first = modeButtons.first { addSubview(liquid, positioned: .below, relativeTo: first) }

        addSubview(scene)
        taskBar.wantsLayer = true
        taskBar.layer?.cornerRadius = 6
        taskBar.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        addSubview(taskBar)
        taskLabel.font = NSFont.systemFont(ofSize: 10.5, weight: .medium)
        taskLabel.textColor = NSColor.white.withAlphaComponent(0.82)
        taskLabel.lineBreakMode = .byTruncatingTail
        taskBar.addSubview(taskLabel)

        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.scrollerStyle = .overlay
        scroll.borderType = .noBorder
        scroll.contentView.drawsBackground = false
        addSubview(scroll)
        doc.wantsLayer = true
        doc.layer?.backgroundColor = NSColor.clear.cgColor
        scroll.documentView = doc

        statusLabel.font = NSFont.systemFont(ofSize: 9.5)
        statusLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        statusLabel.lineBreakMode = .byTruncatingTail
        addSubview(statusLabel)

        copyButton.isBordered = false
        copyButton.font = NSFont.systemFont(ofSize: 10, weight: .medium)
        copyButton.contentTintColor = Daisy.primary
        copyButton.target = self
        copyButton.action = #selector(copyFooterCommand)
        addSubview(copyButton)

        startButton.bezelStyle = .rounded
        startButton.bezelColor = Daisy.primary
        startButton.font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        if let image = NSImage(systemSymbolName: "bolt.fill", accessibilityDescription: "启动") {
            startButton.image = image
            startButton.imagePosition = .imageLeading
            startButton.imageScaling = .scaleProportionallyDown
        }
        startButton.target = self
        startButton.action = #selector(startAgentsClicked)
        startButton.toolTip = "同时启动 DeepSeek Harness 和 Codex CLI"
        addSubview(startButton)

        bridgeTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self,
                  self.modeIndex == 0,
                  self.window?.isVisible == true,
                  !self.isHiddenOrHasHiddenAncestor,
                  self.visibleRect.intersects(self.bounds) else { return }
            self.refreshBridge()
        }
        if let timer = bridgeTimer { RunLoop.main.add(timer, forMode: .common) }
        refresh()
    }

    required init?(coder: NSCoder) { fatalError() }
    deinit { bridgeTimer?.invalidate() }

    override func layout() {
        super.layout()
        iconView.frame = NSRect(x: 16, y: 366, width: 18, height: 18)
        titleLabel.frame = NSRect(x: 40, y: 366, width: 150, height: 20)
        subLabel.frame = NSRect(x: 190, y: 369, width: 202, height: 14)
        for (i, b) in modeButtons.enumerated() {
            b.frame = NSRect(x: 12 + CGFloat(i) * 98, y: 332, width: 94, height: 26)
        }
        placeLiquid(animated: false)
        scene.frame = NSRect(x: 12, y: 178, width: 382, height: 146)
        taskBar.frame = NSRect(x: 12, y: 154, width: 382, height: 20)
        taskLabel.frame = NSRect(x: 8, y: 0, width: 366, height: 20)
        scroll.frame = NSRect(x: 12, y: 48, width: 382, height: modeIndex == 0 ? 102 : 270)
        if modeIndex == 0 {
            copyButton.frame = NSRect(x: 14, y: 9, width: 188, height: 28)
            startButton.frame = NSRect(x: 238, y: 8, width: 156, height: 30)
        } else {
            statusLabel.frame = NSRect(x: 14, y: 16, width: 240, height: 14)
            copyButton.frame = NSRect(x: 270, y: 10, width: 124, height: 26)
            startButton.frame = .zero
        }
    }

    func refresh() {
        for (i, b) in modeButtons.enumerated() {
            let on = i == modeIndex
            b.layer?.backgroundColor = NSColor.clear.cgColor
            b.contentTintColor = on ? .white : NSColor.white.withAlphaComponent(0.55)
        }
        placeLiquid(animated: lastLiquidMode >= 0 && lastLiquidMode != modeIndex)
        scene.isHidden = modeIndex != 0
        taskBar.isHidden = modeIndex != 0
        statusLabel.isHidden = modeIndex == 0
        startButton.isHidden = modeIndex != 0
        copyButton.title = modeIndex == 0 ? "复制领取命令" : "复制 codex 命令"
        needsLayout = true
        layoutSubtreeIfNeeded()
        if modeIndex == 0 { refreshBridge() } else { refreshSessions(); refreshTokenUsage() }
    }

    @objc func modeClicked(_ sender: NSButton) {
        settleWork?.cancel(); settleWork = nil
        applyMode(max(0, min(1, sender.tag)))
    }

    private func applyMode(_ next: Int) {
        if next != modeIndex && next == 1 {
            statusLabel.stringValue = "点一个 DSH 会话 → 等 1 秒 → 终端运行 codex"
            statusLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        }
        modeIndex = next
        bridgeSignature = nil
        refresh()
    }

    private func placeLiquid(animated: Bool) {
        guard modeIndex >= 0, modeIndex < modeButtons.count else { return }
        let colors: [NSColor] = [Daisy.primary, Daisy.accent]
        liquid.place(at: modeButtons[modeIndex].frame, color: colors[min(modeIndex, colors.count - 1)], radius: 6, animated: animated)
        lastLiquidMode = modeIndex
    }

    private func hoverSelectMode(_ i: Int) {
        guard i >= 0, i <= 1 else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        if modeIndex != i { applyMode(i) }
    }

    private func handleModeMove(_ i: Int, event: NSEvent) {
        guard i >= 0, i <= 1, i < modeButtons.count else { return }
        guard let first = modeButtons.first, let last = modeButtons.last else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        if modeIndex != i { applyMode(i) }
        let p = convert(event.locationInWindow, from: nil)
        let colors: [NSColor] = [Daisy.primary, Daisy.accent]
        liquid.follow(pointerX: p.x, tabFrame: modeButtons[i].frame, rowMinX: first.frame.minX, rowMaxX: last.frame.maxX, color: colors[min(i, colors.count - 1)], radius: 6)
    }

    private func handleModeExit(_ i: Int) {
        pointerInsideTab = false
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, !self.pointerInsideTab else { return }
            guard self.modeIndex >= 0, self.modeIndex < self.modeButtons.count else { return }
            let colors: [NSColor] = [Daisy.primary, Daisy.accent]
            self.liquid.stopFollowing(at: self.modeButtons[self.modeIndex].frame, color: colors[min(self.modeIndex, colors.count - 1)], radius: 6)
        }
        settleWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: work)
    }

    @objc func startAgentsClicked() {
        guard modeIndex == 0 else { return }
        startButton.isEnabled = false
        startButton.title = "正在点火…"
        taskLabel.stringValue = "正在启动 DeepSeek Harness + Codex CLI…"
        scene.dshState = .posting
        scene.codexState = .waiting
        if let error = onStartAgents?() {
            taskLabel.stringValue = error
            scene.dshState = .idle
            scene.codexState = .idle
            startButton.isEnabled = true
            startButton.title = "启动双智能体"
            return
        }
        taskLabel.stringValue = "双智能体已启动 · 发动机点火完成"
        scene.dshState = .working
        scene.codexState = .working
        startButton.title = "已启动 ✓"
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
            guard let self = self else { return }
            self.startButton.isEnabled = true
            self.startButton.title = "启动双智能体"
            self.bridgeSignature = nil
            self.refreshBridge()
        }
    }

    func refreshSessions() {
        sessions = DSHSessionStore.shared.recent(limit: 16)
        doc.subviews.forEach { $0.removeFromSuperview() }
        buttons.removeAll()
        let df = DateFormatter()
        df.locale = Locale(identifier: "zh_CN")
        df.dateFormat = "MM-dd HH:mm"
        let head = NSTextField(labelWithString: "最近的 DSH 会话（点一下同步）")
        head.font = NSFont.systemFont(ofSize: 10.5, weight: .semibold)
        head.textColor = Daisy.accent
        head.frame = NSRect(x: 2, y: 2, width: 360, height: 16)
        doc.addSubview(head)
        var y: CGFloat = 24
        if sessions.isEmpty {
            let l = NSTextField(labelWithString: "没有找到 DSH 会话（~/.dsh/sessions）")
            l.font = NSFont.systemFont(ofSize: 11)
            l.textColor = NSColor.white.withAlphaComponent(0.5)
            l.frame = NSRect(x: 4, y: y, width: 360, height: 20)
            doc.addSubview(l)
            y += 28
        }
        for s in sessions {
            let b = NSButton(title: "▸ " + s.title + "    · " + df.string(from: s.updated), target: self, action: #selector(sessionClicked(_:)))
            b.tag = buttons.count
            buttons.append(b)
            b.isBordered = false
            b.alignment = .left
            b.font = NSFont.systemFont(ofSize: 11)
            b.contentTintColor = s.id == selectedID ? Daisy.primary : NSColor.white.withAlphaComponent(0.82)
            b.wantsLayer = true
            b.layer?.cornerRadius = 6
            b.layer?.backgroundColor = NSColor.white.withAlphaComponent(s.id == selectedID ? 0.12 : 0.05).cgColor
            b.toolTip = "目录：" + s.cwd + "\n" + String(s.firstPrompt.prefix(160))
            b.lineBreakMode = .byTruncatingTail
            b.frame = NSRect(x: 0, y: y, width: 366, height: 30)
            doc.addSubview(b)
            y += 34
        }
        doc.frame = NSRect(x: 0, y: 0, width: 382, height: max(y + 4, 280))
    }

    func refreshTokenUsage() {
        let u = TokenUsageStore.shared.summary()
        let d = u.dsh.map { TokenUsageStore.short($0) } ?? "—"
        let c = u.codex.map { TokenUsageStore.short($0) } ?? "—"
        scene.dshTokenText = d
        scene.codexTokenText = c
        let tokTip = "TOK 口径：DSH = 未缓存输入 + 输出 + 缓存写；Codex = 未缓存输入 + 输出；都不含缓存读取。\nDSH 自己底部显示的总 tok 含缓存读取，所以会比NotchStats大；差值就是缓存读取。"
        scene.toolTip = tokTip
        subLabel.toolTip = tokTip
        if let dsh = u.dsh, let codex = u.codex {
            subLabel.stringValue = "DSH × Codex · TOK " + TokenUsageStore.short(dsh + codex)
        } else {
            subLabel.stringValue = "DSH × Codex · TOK —"
        }
    }

    func refreshBridge() {
        refreshTokenUsage()
        let tasks = AgentBridgeStore.shared.load()
        let signature = tasks.map { task in
            "\(task.id)|\(task.status)|\(task.updatedAt ?? "")|\((task.history ?? []).count)"
        }.joined(separator: "~")
        if signature == bridgeSignature { return }
        bridgeSignature = signature
        buttons.removeAll()
        doc.subviews.forEach { $0.removeFromSuperview() }

        guard let task = AgentBridgeStore.shared.currentTask(tasks) else {
            scene.dshState = .idle
            scene.codexState = .idle
            taskLabel.stringValue = "暂无共享任务 · DSH 用 agent-bridge add 发布"
            statusLabel.stringValue = "共享队列为空"
            statusLabel.textColor = NSColor.white.withAlphaComponent(0.45)
            let empty = NSTextField(wrappingLabelWithString: "这里会显示 DSH 和 Codex 的任务交接记录。\nDSH 发布需求后，Codex 在终端运行 next --claim 领取。")
            empty.font = NSFont.systemFont(ofSize: 11)
            empty.textColor = NSColor.white.withAlphaComponent(0.48)
            empty.frame = NSRect(x: 6, y: 10, width: 350, height: 50)
            doc.addSubview(empty)
            doc.frame = NSRect(x: 0, y: 0, width: 382, height: 164)
            return
        }

        let statusText: String
        switch task.status {
        case "working":
            statusText = "进行中"
            if (task.owner ?? "").lowercased().contains("codex") {
                scene.dshState = .waiting
                scene.codexState = .working
            } else {
                scene.dshState = .working
                scene.codexState = .waiting
            }
        case "done":
            statusText = "已完成"
            scene.dshState = .done
            scene.codexState = .done
        default:
            statusText = "待领取"
            scene.dshState = .posting
            scene.codexState = .waiting
        }
        let priority: String
        switch task.priority ?? "normal" {
        case "high": priority = "高优先"
        case "low": priority = "低优先"
        default: priority = "普通"
        }
        taskLabel.stringValue = "#\(task.id) · \(task.title) · \(statusText) · \(priority)"
        statusLabel.stringValue = task.status == "pending"
            ? "等待 Codex 领取"
            : (task.status == "working"
                ? ((task.owner ?? "").lowercased().contains("codex") ? "Codex 正在处理" : "DSH 正在处理")
                : "任务已完成，等待下一项")
        statusLabel.textColor = task.status == "done" ? Daisy.success : Daisy.accent

        let events = AgentBridgeStore.shared.recentEvents(tasks, limit: 8)
        let iso = ISO8601DateFormatter()
        let clock = DateFormatter()
        clock.dateFormat = "HH:mm"
        var y: CGFloat = 2
        if events.isEmpty {
            let l = NSTextField(labelWithString: "暂无交接记录")
            l.font = NSFont.systemFont(ofSize: 11)
            l.textColor = NSColor.white.withAlphaComponent(0.45)
            l.frame = NSRect(x: 6, y: 8, width: 340, height: 18)
            doc.addSubview(l)
            y = 32
        } else {
            for (eventTask, event) in events {
                let time = iso.date(from: event.at).map { clock.string(from: $0) } ?? String(event.at.suffix(8))
                let message: String
                switch event.kind {
                case "created": message = "发布任务：\(eventTask.title)"
                case "claimed": message = "已领取，开始处理"
                case "finished": message = "完成：\(event.text)"
                case "reopened": message = "重新打开：\(event.text)"
                default: message = event.text
                }
                let bubble = BridgeChatBubble(frame: NSRect(x: 0, y: y, width: 360, height: 48), by: event.by, time: time, text: message)
                doc.addSubview(bubble)
                y += 52
            }
        }
        doc.frame = NSRect(x: 0, y: 0, width: 382, height: max(164, y + 4))
    }

    @objc func sessionClicked(_ sender: NSButton) {
        let i = sender.tag
        guard i >= 0, i < sessions.count else { return }
        let s = sessions[i]
        selectedID = s.id
        statusLabel.stringValue = "正在同步「\(s.title)」…"
        statusLabel.textColor = Daisy.accent
        refresh()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
            guard let self = self else { return }
            let ok = DSHSync.shared.sync(s)
            self.statusLabel.stringValue = ok ? "✓ 已同步「\(s.title)」→ 去终端运行 codex" : "同步失败，请重试"
            self.statusLabel.textColor = ok ? Daisy.success : Daisy.danger
        }
    }

    @objc func copyFooterCommand() {
        let c = modeIndex == 0
            ? "cd ~/NotchStats && ./scripts/build.sh"
            : "cd ~/NotchStats"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(c, forType: .string)
        statusLabel.stringValue = "已复制：\(c)"
        statusLabel.textColor = Daisy.success
    }
}

// MARK: - 常用指令页
final class FlippedView: NSView {
    override var isFlipped: Bool { true }
}

final class CommandsView: NSView {
    let iconView = NSImageView()
    let titleLabel = NSTextField(labelWithString: "常用指令")
    let subLabel = NSTextField(labelWithString: "点一下复制")
    let scroll = NSScrollView()
    let doc = FlippedView()
    let statusLabel = NSTextField(labelWithString: "点任意一条，直接复制到剪贴板")
    let manualButton = NSButton(title: "打开使用说明书", target: nil, action: nil)
    var commands: [String] = []
    var buttons: [NSButton] = []

    private let sections: [(String, [String])] = [
        ("使用说明", [
            "open ~/NotchStats/README.md"
        ]),
        ("构建 / 安装", [
            "cd ~/NotchStats && ./scripts/build.sh",
            "cd ~/NotchStats && BUILD_ONLY=1 ./scripts/build.sh",
            "open ~/Applications/NotchStats.app"
        ])
    ]

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.11).cgColor

        iconView.image = NSImage(systemSymbolName: "terminal.fill", accessibilityDescription: "常用指令")
        iconView.contentTintColor = Daisy.primary
        iconView.imageScaling = .scaleProportionallyDown
        addSubview(iconView)

        titleLabel.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .labelColor
        addSubview(titleLabel)

        subLabel.font = NSFont.systemFont(ofSize: 9.5)
        subLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        subLabel.alignment = .right
        addSubview(subLabel)

        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.scrollerStyle = .overlay
        scroll.borderType = .noBorder
        scroll.contentView.drawsBackground = false
        addSubview(scroll)

        doc.wantsLayer = true
        doc.layer?.backgroundColor = NSColor.clear.cgColor
        scroll.documentView = doc

        var y: CGFloat = 2
        for (section, cmds) in sections {
            let l = NSTextField(labelWithString: section)
            l.font = NSFont.systemFont(ofSize: 10.5, weight: .semibold)
            l.textColor = Daisy.accent
            l.frame = NSRect(x: 2, y: y, width: 360, height: 16)
            doc.addSubview(l)
            y += 20
            for c in cmds {
                commands.append(c)
                let b = NSButton(title: c, target: self, action: #selector(copyCommand(_:)))
                b.tag = commands.count - 1
                b.isBordered = false
                b.alignment = .left
                b.font = NSFont.monospacedSystemFont(ofSize: 9.5, weight: .regular)
                b.contentTintColor = NSColor.white.withAlphaComponent(0.82)
                b.wantsLayer = true
                b.layer?.cornerRadius = 6
                b.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
                b.toolTip = c
                b.frame = NSRect(x: 0, y: y, width: 366, height: 28)
                b.lineBreakMode = .byTruncatingTail
                doc.addSubview(b)
                buttons.append(b)
                y += 32
            }
            y += 6
        }
        doc.frame = NSRect(x: 0, y: 0, width: 382, height: max(y, 280))

        statusLabel.font = NSFont.systemFont(ofSize: 9.5)
        statusLabel.textColor = NSColor.white.withAlphaComponent(0.42)
        statusLabel.lineBreakMode = .byTruncatingTail
        addSubview(statusLabel)

        manualButton.isBordered = false
        manualButton.font = NSFont.systemFont(ofSize: 10, weight: .medium)
        manualButton.contentTintColor = Daisy.primary
        manualButton.target = self
        manualButton.action = #selector(openManual)
        addSubview(manualButton)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        iconView.frame = NSRect(x: 16, y: 366, width: 18, height: 18)
        titleLabel.frame = NSRect(x: 40, y: 366, width: 150, height: 20)
        subLabel.frame = NSRect(x: 190, y: 369, width: 202, height: 14)
        scroll.frame = NSRect(x: 12, y: 50, width: 382, height: 272)
        statusLabel.frame = NSRect(x: 14, y: 16, width: 240, height: 14)
        manualButton.frame = NSRect(x: 270, y: 10, width: 124, height: 26)
    }

    @objc func openManual() {
        NSWorkspace.shared.open(URL(fileURLWithPath: NSHomeDirectory() + "/NotchStats/README.md"))
    }

    @objc func copyCommand(_ sender: NSButton) {
        let i = sender.tag
        guard i >= 0, i < commands.count else { return }
        let c = commands[i]
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(c, forType: .string)
        statusLabel.stringValue = "已复制：" + c
        statusLabel.textColor = Daisy.success
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.statusLabel.stringValue = "点任意一条，直接复制到剪贴板"
            self?.statusLabel.textColor = NSColor.white.withAlphaComponent(0.42)
        }
    }
}

// MARK: - AI 学习：内容库 / 收藏 / 学习页
struct LearnQuiz {
    let question: String
    let options: [String]
    let answer: Int
}

struct LearnDay {
    let articleTitle: String
    let articleBody: String
    let promptTitle: String
    let promptText: String
    let task: String
    let sourceNote: String
}

final class LearningLibrary {
    static let shared = LearningLibrary()
    let days: [LearnDay] = [
        LearnDay(articleTitle: "第 1 篇：神经网络到底在做什么？",
                 articleBody: """
                 先别被“神经网络”这个名字吓到。它本质上是一个“会调参数的函数”：你给它输入（比如一张图片的像素、一句话里的词），它输出一个结果（这是猫还是狗、下一个词是什么）。

                 最简单的神经元做三件事：
                 1. 接收输入，每个输入乘一个权重；
                 2. 把所有结果加起来，再加一个偏置；
                 3. 通过一个激活函数，决定这个神经元“要不要兴奋”。

                 把很多神经元排成一层，再把多层叠起来，就是神经网络。“深”指的是层数多，不是它真的像大脑一样思考。

                 训练的过程，就是先随便给一组参数，让它猜答案；猜错了，就算“损失”，然后一点点调整权重，让下次猜得更准。参数不是人写死的，而是从数据里学出来的。

                 为什么它能识别图片、写文章？因为每一层都在把原始输入变成更抽象的特征：第一层看边缘，第二层看形状，后面看物体。参数越多、数据越多、结构越合适，能表达的东西就越复杂。

                 但要知道：它没有常识、没有真正理解“意义”，它只是非常擅长从数据里找规律。理解这一点，后面学大模型会轻松很多。

                 今天记住三句话：神经网络是函数；权重是学出来的；深度=多层特征。
                 """,
                 promptTitle: "费曼学习法",
                 promptText: "用 12 岁能听懂的话解释【神经网络】，举一个生活中的例子，然后指出我理解里最容易错的 3 个地方。",
                 task: "看完后用 3 句话写给自己：输入是什么？权重是什么？训练在做什么？",
                 sourceNote: "参考 3Blue1Brown《神经网络》系列整理"),
        LearnDay(articleTitle: "第 2 篇：大语言模型（LLM）在学什么？",
                 articleBody: """
                 大语言模型（比如 GPT、Claude、Gemini）最核心的任务其实只有一句话：根据前面的文字，预测下一个 token（可以理解成“词块”）。

                 训练分三步：
                 1. 预训练：把海量互联网文本喂给模型，让它不断猜下一个词。猜错就调整参数。它学到的是语言的统计规律、知识片段和推理模式。
                 2. 微调：用更高质量的对话、指令数据教它“怎么听人话、怎么回答”。
                 3. 对齐：通过人类反馈（RLHF 等）让它更有用、更安全、更符合人的偏好。

                 所以模型不是在“查数据库”，而是在根据概率生成。它之所以流畅，是因为它见过大量类似表达；它之所以会一本正经地胡说，是因为“像真的”不等于“真的”。

                 重要概念：
                 - 参数：模型学到的数字，规模越大通常能力越强，但成本也越高；
                 - 上下文窗口：一次能读多少字，读完的对话越短越容易保持重点；
                 - 温度/采样：控制回答更保守还是更多样。

                 对使用者来说，最重要的一句话：模型能力有上限，但提示和资料质量也会极大影响结果。不是所有问题都该问模型，涉及事实、数字、法律、医疗时，要让它给来源或自己核实。

                 今天记住：LLM = 下一个 token 预测 + 海量数据 + 人类对齐。
                 """,
                 promptTitle: "苏格拉底提问",
                 promptText: "不要直接给答案。请用 6 个由浅入深的问题，引导我理解【LLM 的训练过程】，每次只问一个问题，等我回答后再继续。",
                 task: "让 AI 用 5 个问题考你：token 是什么？为什么能生成文字？为什么会幻觉？",
                 sourceNote: "参考 Andrej Karpathy《Intro to LLMs》与公开课程整理"),
        LearnDay(articleTitle: "第 3 篇：梯度下降——模型怎么“变聪明”？",
                 articleBody: """
                 模型刚开始参数是随机的，所以答案很差。怎么改进？靠“损失函数 + 梯度下降”。

                 损失函数衡量“模型答得有多离谱”：答得越差，损失越大。梯度告诉你：如果让每个参数稍微动一点，损失会往哪个方向变、变快还是变慢。

                 梯度下降就是：
                 - 向着让损失变小的方向，更新参数；
                 - 每次只走一小步，这个步长叫“学习率”；
                 - 重复很多轮，损失慢慢下降。

                 学习率太大，会一步跨过最优解，甚至发散；太小，训练又慢。实际训练还会有“小批量”（一次只看一部分数据）、“动量”、“Adam”等优化方法，本质都是让下降更稳更快。

                 反向传播是计算梯度的算法：从输出层往回推，每一层该承担多少“责任”，就调整多少。没有反向传播，深层网络几乎无法训练。

                 注意：找到的不一定是全局最优，可能停在局部最优或平坦区；但大模型参数极多，实际效果通常足够好。

                 今天记住：训练=反复试错；损失=错多少；梯度=往哪改；学习率=改多大。
                 """,
                 promptTitle: "7 天学习计划",
                 promptText: "给我一个每天 30 分钟的 7 天 AI 入门计划：每天 1 个概念、1 个练习、1 道检查题；我完成后你再给下一天。",
                 task: "用一句话解释：为什么学习率不能太大，也不能太小？",
                 sourceNote: "参考 3Blue1Brown《梯度下降》整理"),
        LearnDay(articleTitle: "第 4 篇：Token、Embedding 与上下文",
                 articleBody: """
                 模型不是按“字”读书的，它看到的是 token（词块）。英文里一个 token 可能是一个词的一部分，中文里可能是一个字或几个字。token 数量决定成本和上下文长度；同样一段中文，不同模型切分可能不同。

                 每个 token 会被映射成一个向量（embedding）。向量可以理解为“含义的坐标”：语义接近的词，在空间里离得近。模型通过大量数据学会这些坐标，而不是人手工定义。

                 模型怎么知道词的顺序？靠位置编码。它把“第几个位置”的信息加进向量里，否则“狗咬人”和“人咬狗”在模型眼里可能一样。

                 上下文窗口（context window）就是模型一次能看见的 token 数量。超过窗口，前面的内容会被截掉或压缩，所以长对话要主动总结、把重要资料放在前面。

                 实际使用提示：
                 - 长文档先让 AI 做摘要，再问细节；
                 - 关键要求放在开头和结尾；
                 - 让 AI 复述你的目标，确认没跑偏。

                 今天记住：Token 是单位，Embedding 是含义坐标，位置编码管顺序，上下文窗口决定一次能看多少。
                 """,
                 promptTitle: "费曼 + 检查题",
                 promptText: "解释【token、embedding、上下文窗口】三个概念，每个举一个例子，然后用 3 道选择题检查我是否理解，先不要给答案。",
                 task: "找一段你写过的文字，估算它大概有多少 token；再问 AI 为什么中文 token 数和字数不一样。",
                 sourceNote: "参考 OpenAI/Anthropic 文档与公开课程整理"),
        LearnDay(articleTitle: "第 5 篇：提示词工程——把需求说清楚",
                 articleBody: """
                 提示词不是“魔法咒语”，它的本质是：把任务、背景、约束和输出格式说清楚。四步法：

                 1. 目标：你要什么？（总结、改写、写代码、找 bug、出题）
                 2. 背景：给谁看？多长？什么场景？有哪些已知信息？
                 3. 约束：不要什么？必须包含什么？语气？格式？
                 4. 输出：要列表、表格、JSON、Markdown，还是先反问我？

                 几个好习惯：
                 - 先给角色，但别只写“你是专家”，要写“你要做什么”；
                 - 给 1–2 个例子，比堆形容词有效；
                 - 复杂任务拆步骤，让 AI 先计划再执行；
                 - 要求它“不确定就说不确定/先问我”；
                 - 迭代：先要草稿，再挑问题，再让它改。

                 模板：你是【角色】。请为【对象】完成【任务】，要求【约束】，输出【格式】。如果信息不足，先问我 3 个问题。

                 记住：提示词不是越长越好，而是信息越关键越好。与其说“写得好一点”，不如说“用 3 个要点，每点不超过 50 字，面向高中生”。

                 今天记住：目标 + 背景 + 约束 + 输出格式；先具体，再迭代。
                 """,
                 promptTitle: "苏格拉底提问",
                 promptText: "不要直接给答案。请用 6 个由浅入深的问题，引导我理解【提示词工程】，每次只问一个问题，等我回答后再继续。",
                 task: "用四步法写一条提示词，让 AI 帮你把一段话改成给高中生看的版本。",
                 sourceNote: "参考 Prompting Guide、Anthropic 与 OpenAI 的 Prompt 指南整理"),
        LearnDay(articleTitle: "第 6 篇：RAG 与 Agent——让模型查资料、用工具",
                 articleBody: """
                 模型的知识有截止时间，也会编造。RAG（检索增强生成）就是让它先查再答：

                 1. 把资料切成小段，转成向量存进向量库；
                 2. 用户提问时，先检索最相关的几段；
                 3. 把问题和资料一起给模型，让它基于资料回答，并标注出处。

                 这样可以减少幻觉、支持私有资料、更新知识不用重新训练。关键不在“模型多强”，而在“检索到的是不是对的”：切块大小、检索数量、排序都会影响结果。

                 Agent（智能体）更进一步：它不只是回答，而是会“计划—调用工具—看结果—再计划”。工具可以是搜索、代码执行、数据库、发邮件、操作文件。一个最小 Agent 循环是：观察 → 思考 → 行动 → 观察。

                 但 Agent 也有风险：会调用错工具、会陷入循环、会被恶意网页提示注入、会花很多钱。所以生产环境要有权限控制、人工确认、日志、预算和回滚。

                 你可以从一个小项目开始：做一个“只回答我笔记里的内容”的 RAG 问答；或者做一个“查天气 + 记日程”的小 Agent。

                 今天记住：RAG 解决“不知道/乱说”，Agent 解决“只会说、不会做”；都要有边界和验证。
                 """,
                 promptTitle: "项目导师",
                 promptText: "作为我的 AI 项目导师，带我做一个小 RAG 项目。每次只给我下一步任务和验收标准，不要一次给完整代码。",
                 task: "写 3 句话：RAG 和 Agent 各解决什么问题？各自最大的风险是什么？",
                 sourceNote: "参考 Anthropic《Building Effective Agents》与公开教程整理"),
        LearnDay(articleTitle: "第 7 篇：幻觉、评估与安全",
                 articleBody: """
                 模型会“幻觉”：一本正经地给出错误事实、编造引用、算错数。原因不是它故意骗人，而是它在预测“最像答案”的文字，而不是在查证真相。

                 怎么减少？
                 - 让它先引用资料再回答，或明确“仅根据下面内容回答”；
                 - 重要事实、数字、法律、医疗，必须二次核实；
                 - 用低温度、分步骤推理、让它自查；
                 - 工具能算的就别让模型心算；能检索的就别靠记忆。

                 怎么评估一个 AI 系统？不要只看“感觉不错”，要做小测试集：准备 20–50 个真实问题，定义什么算对，定期跑，比较版本。评估可以是人工打分，也可以是规则/模型辅助，但要警惕“模型评模型”的偏差。

                 安全与隐私：
                 - 不要把密码、身份证、公司机密直接贴进公共模型；
                 - 注意提示注入：网页/文档里的文字可能试图改变模型行为；
                 - 给 Agent 最小权限，高风险操作要人工确认；
                 - 保留日志，出问题能追溯。

                 今天记住：模型不是真相机器；重要信息要验证；评估要有测试集；权限要最小化。
                 """,
                 promptTitle: "论文精读",
                 promptText: "用『问题 / 方法 / 实验 / 局限』四部分总结【一段材料】，最后列出 3 个我可能不懂的概念，并逐个用通俗中文解释。",
                 task: "让 AI 回答一个它可能不知道的近期问题，然后问它：你怎么知道？给我来源。观察它是否承认不确定。",
                 sourceNote: "参考公开的 AI 评估与安全资料整理"),
        LearnDay(articleTitle: "第 8 篇：Attention 与 Transformer",
                 articleBody: """
                 Transformer 之前，模型读句子像排队：一个词一个词按顺序处理，长距离关系容易丢。Attention（注意力）做的事是：让每个词直接“看”其他所有词，并决定该关注谁。

                 直觉版：读“小猫坐在垫子上，因为它累了”，看到“它”时，你会自动回看“小猫”。注意力就是在算这种“该看哪里”的权重。

                 三个角色：
                 - Query：我现在想找什么；
                 - Key：每个词能提供什么线索；
                 - Value：每个词真正的内容。
                 用 Query 和 Key 算相似度，得到权重，再对 Value 加权求和。

                 因为可以并行计算、直接建模长距离关系，Transformer 成了大模型的基础。它也有代价：注意力计算随长度增长很快，上下文越长越贵；位置信息需要额外编码。

                 你不需要现在手推所有公式。先理解：Attention 让模型能“在上下文中找相关关系”，这是它比早期模型更强的关键之一。

                 今天记住：Attention=按相关性分配注意力；Transformer=用注意力堆起来；并行+长距离是它改变 NLP 的原因。
                 """,
                 promptTitle: "论文入门",
                 promptText: "我刚开始学 AI。请用『它解决什么问题、怎么做、为什么重要、我该先看哪 3 个概念』来介绍 Attention，少用术语。",
                 task: "用 3 句话写：Attention 在做什么？为什么它比“按顺序读”更强？",
                 sourceNote: "参考《Attention Is All You Need》与 3Blue1Brown 视频整理"),
        LearnDay(articleTitle: "第 9 篇：从零实现语言模型——bigram",
                 articleBody: """
                 在学复杂的大模型之前，先看最小的语言模型：bigram。它只看前一个 token，来预测下一个 token。

                 做法很朴素：统计语料里每个词后面跟着什么词，出现过多少次，然后算条件概率。比如“我”后面“喜欢”出现了 80 次，“去”出现了 20 次，那“喜欢”的概率就是 80%。

                 它为什么有效？因为语言里很多搭配是高频的：主谓、动宾、固定短语。它为什么不够？因为它只看一个词，记不住更长上下文；“今天天气很”和“昨天天气很”在它眼里一样。

                 工程上会加平滑（smoothing）：给没见过的组合一点概率，避免“概率为 0 就永远不可能”。还会取对数，把连乘变成相加，数值更稳定。

                 现代大模型其实也是“预测下一个 token”，只是它用注意力看很长的上下文，用海量参数记住更复杂的模式。先手写 bigram，你会真正理解“语言模型=概率分布”。

                 今天记住：bigram=看前一个词猜下一个；平滑=给没见过的组合留余地；大模型=更长的上下文+更强的表示。
                 """,
                 promptTitle: "从零实现",
                 promptText: "用 Python 给我写一个最小 bigram 语言模型：统计词频、平滑、生成一句话；每行都加中文注释。",
                 task: "让 AI 解释：为什么 bigram 记不住长上下文？举一个例子。",
                 sourceNote: "参考 Andrej Karpathy《Zero to Hero》整理"),
        LearnDay(articleTitle: "第 10 篇：微调、RLHF 与对齐",
                 articleBody: """
                 预训练让模型“会续写”，但不一定“会听话”。于是有了后面的训练。

                 监督微调（SFT）：准备大量“指令 → 好回答”的示例，让模型学会按指令作答。它像老师给标准答案。

                 人类反馈强化学习（RLHF）：让模型对同一个问题生成多个回答，人类给偏好排序，再训练一个奖励模型，最后用强化学习让模型更偏向人类喜欢的方向。它像“按偏好打分”。

                 对齐（alignment）不只是“礼貌”，还包括：有用、诚实、无害，以及在不确定时承认不知道。对齐做不好，模型可能答得很流畅但不可靠，或者过度拒绝。

                 对普通使用者：你看到的“会聊天、会拒绝危险请求”的模型，通常都经过了 SFT + 偏好优化。但“对齐”不是一劳永逸，模型仍会犯错，仍需要验证。

                 今天记住：预训练学语言，SFT 学指令，RLHF 学偏好；对齐是持续过程。
                 """,
                 promptTitle: "对比解释",
                 promptText: "用表格对比预训练、SFT、RLHF：目标、数据、产出各是什么？再用一个生活比喻解释。",
                 task: "用 3 句话说明：为什么“会续写”不等于“会听话”？",
                 sourceNote: "参考 InstructGPT 论文与公开课程整理"),
        LearnDay(articleTitle: "第 11 篇：Embedding 与向量数据库",
                 articleBody: """
                 计算机不懂“意思”，但可以把意思变成向量。Embedding 就是把一段文本映射成一串数字（比如 1536 维）。

                 语义相近的文本，向量距离更近。常用余弦相似度衡量方向是否接近。这样“怎么退订”和“取消会员”虽然字面不同，向量却可能很近。

                 向量数据库/向量索引的任务：从海量向量里快速找最相似的 Top-K。常见近似算法有 HNSW、IVF 等；它们用一点准确率换速度。

                 一个 RAG 系统里，embedding 质量决定了“能不能搜到”：切块太大，语义混杂；太小，上下文不够；只按向量检索，可能漏掉关键词；所以常把向量检索和关键词检索结合（混合检索）。

                 注意：embedding 不是“理解”，它只是把可比较的语义特征压缩成坐标。换模型，向量空间就变了，必须重新索引。

                 今天记住：Embedding=语义坐标；相似度=方向接近；检索质量=切块+模型+索引共同决定。
                 """,
                 promptTitle: "费曼学习法",
                 promptText: "用“地图坐标”的比喻解释 embedding、余弦相似度、向量数据库分别是什么，并指出我容易误解的地方。",
                 task: "写 3 句话：为什么换 embedding 模型后要重新建索引？",
                 sourceNote: "参考 OpenAI/Anthropic 文档与公开教程整理"),
        LearnDay(articleTitle: "第 12 篇：RAG 实战——切块、检索、重排、引用",
                 articleBody: """
                 一个能用的 RAG 流程通常有六步：

                 1. 收集资料：文档、网页、笔记；去掉导航、广告等噪音；
                 2. 切块：按段落/标题切，保留重叠；块大小要适合问题；
                 3. 建立索引：embedding + 向量库，也可加关键词索引；
                 4. 检索：先粗召回 Top-20，再用重排模型挑最相关的 3–5 块；
                 5. 生成：把问题 + 资料交给模型，要求“只根据资料回答”；
                 6. 引用：每句话能对应到来源，方便核对。

                 常见失败：资料里根本没有答案却硬答；切块把关键条件切断；检索到相似但不相关的段落；用户问题太模糊；模型忽略资料用自己的记忆答。

                 改进：加“资料不足就说不知道”的提示；让用户能看到来源；对高频问题做测试集，定期评估召回率和回答正确率。

                 今天记住：RAG 的瓶颈常常在检索和切块，不在模型；先保证“找对”，再追求“答好”。
                 """,
                 promptTitle: "项目导师",
                 promptText: "作为我的 AI 项目导师，带我做一个小 RAG：每次只给下一步任务、验收标准和常见坑，不要一次给完整代码。",
                 task: "画出一个 RAG 流程图（6 步），并标出你认为最容易出错的两步。",
                 sourceNote: "参考 Anthropic/OpenAI RAG 文档与公开教程整理"),
        LearnDay(articleTitle: "第 13 篇：Agent 与 Function Calling",
                 articleBody: """
                 Agent 的关键不是“更会聊天”，而是“能行动”。它的循环是：观察 → 思考 → 调用工具 → 看结果 → 再思考。

                 Function Calling（工具调用）：你给模型一份工具清单（名字、参数 schema），模型输出“我要调用某个工具以及参数”，由你的程序真正执行，再把结果返回给模型。

                 工具可以是：搜索、查数据库、读文件、执行代码、发消息、建日程。模型只负责“决定调什么”，真正执行的是你的代码，所以权限和校验必须由你控制。

                 一个最小 Agent 需要：任务目标、可用工具、循环上限、停止条件、错误处理、权限确认、日志。

                 风险：模型选错工具、参数错误、陷入循环、被网页/文档里的恶意提示注入、调用昂贵接口。生产环境要最小权限、人工确认高风险操作、预算限制和回滚。

                 今天记住：Agent=模型做决策 + 程序做执行；工具越强，权限越要小。
                 """,
                 promptTitle: "设计评审",
                 promptText: "帮我设计一个“查天气 + 记日程”的最小 Agent：列出工具 schema、循环逻辑、失败处理和安全边界。",
                 task: "写出 Agent 循环的 5 个步骤，并标注哪一步需要人工确认。",
                 sourceNote: "参考 Anthropic《Building Effective Agents》整理"),
        LearnDay(articleTitle: "第 14 篇：Prompt 进阶——Few-shot、CoT、结构化输出",
                 articleBody: """
                 基础提示词是“说清楚”；进阶提示词是“让结果稳定”。

                 Few-shot：给 1–3 个输入/输出示例，模型会模仿格式和判断标准。适合分类、抽取、改写风格。

                 CoT（思维链）：让模型“先列步骤再给结论”，对推理/计算/多条件问题更稳。但不要盲目相信它的推理过程，结论仍要验证。

                 结构化输出：要求 JSON、表格或固定字段；最好给 schema + 示例，并在代码里做校验。重要场景不要只靠“格式应该对”。

                 其他技巧：用分隔符区分资料和指令；把关键约束放开头和结尾；要求“先复述目标”；复杂任务拆成多个小步骤；让它“不确定就标注”。

                 今天记住：示例管格式，步骤管理解，schema 管输出；稳定比花哨重要。
                 """,
                 promptTitle: "改写提示词",
                 promptText: "把下面这条模糊提示词改写成“角色+目标+背景+约束+输出格式+示例”的版本，并说明每处改动的作用：【帮我写个总结】",
                 task: "选一个你常用的任务，写出 few-shot 版本和 JSON 输出约束。",
                 sourceNote: "参考 Prompting Guide、Anthropic 文档整理"),
        LearnDay(articleTitle: "第 15 篇：评估——怎么判断 AI 产品好不好",
                 articleBody: """
                 “感觉不错”不是评估。一个可靠的评估至少要有：

                 1. 测试集：20–50 个真实问题，覆盖常见、边界、失败场景；
                 2. 判定标准：什么算对？事实正确、格式正确、有用、无害；
                 3. 指标：准确率、召回率、人工通过率、平均耗时、成本；
                 4. 回归测试：每次改提示词/模型/检索都跑一遍，防止变差；
                 5. 线上反馈：用户点踩、转人工、追问率。

                 可以用 LLM 辅助打分，但要警惕偏差（偏爱长回答、偏爱某家模型、位置偏差）；重要结论要人工抽检。

                 评估不是一次性工作：数据分布会变，模型会更新，提示词会改。把评估集和失败案例库当作产品资产。

                 今天记住：先定“什么算对”，再谈优化；没有测试集的优化，都是碰运气。
                 """,
                 promptTitle: "出题",
                 promptText: "根据【一段产品需求】帮我设计 20 个评估问题：10 个常见、5 个边界、5 个失败场景，并给出判定标准。",
                 task: "给你的学习/工作场景写 5 个测试问题，并标出“什么算答对”。",
                 sourceNote: "参考公开的 AI 评估资料整理"),
        LearnDay(articleTitle: "第 16 篇：多模态——图像、语音、视频",
                 articleBody: """
                 多模态模型能同时处理文字、图片、音频、视频。常见做法是：用编码器把图像/音频变成一串向量，再和文本 token 一起送进模型。

                 图像会被切成小块（patch），每块变成一个“视觉 token”；所以图片越大、分辨率越高，消耗的 token 越多。视频可以理解为“很多帧 + 音频”的组合，成本更高。

                 能做什么：看图问答、OCR、图表理解、语音转写、视频摘要、截图操作。不能做什么：不保证看懂细节、不保证数对数量、不保证读对小字；涉及医疗/法律/安全仍要人工复核。

                 使用建议：
                 - 图片清晰、关键区域先裁剪；
                 - 让模型“先描述再回答”，方便发现它是否看错；
                 - 重要数字/文字让它引用原图或二次核对；
                 - 隐私图片先打码。

                 今天记住：多模态=把不同信息变成 token；看得多不等于看得准。
                 """,
                 promptTitle: "看图提问",
                 promptText: "我上传一张截图/图表。请先描述你看到了什么，再回答我的问题；不确定的地方明确标注。",
                 task: "找一张带数字的图表，问 AI 一个需要读图的问题，再自己核对一次。",
                 sourceNote: "参考公开的多模态模型资料整理"),
        LearnDay(articleTitle: "第 17 篇：开源模型与本地部署",
                 articleBody: """
                 开源/开放权重模型（如 Llama、Qwen、Mistral 等）可以下载到本地或私有服务器运行。好处：隐私、可控、可离线、可定制；代价：硬件、部署、维护、效果可能不如最强闭源模型。

                 本地运行常见工具：Ollama、LM Studio、llama.cpp 等。它们会帮你下载模型、管理端口，并提供兼容 API。

                 量化（quantization）是把模型参数从 16 位压到 8/4 位，减少显存/内存、提高速度，但可能损失一点效果。模型大小、量化等级、上下文长度都会影响硬件需求。

                 什么时候适合本地：敏感资料不能出内网、需要离线、要频繁调用控制成本。什么时候不适合：需要最强推理、没有 GPU/大内存、团队没人维护。

                 今天记住：开源模型=可控和隐私；本地部署=硬件与维护成本；先想清楚“为什么本地”，再动手。
                 """,
                 promptTitle: "选型顾问",
                 promptText: "根据我的电脑配置【M5/16GB】和需求【离线总结笔记】，推荐 3 个本地模型与量化方案，说明取舍。",
                 task: "查一下你电脑内存/显存，估算能跑多大参数的 4-bit 模型。",
                 sourceNote: "参考 Ollama / llama.cpp 与公开模型资料整理"),
        LearnDay(articleTitle: "第 18 篇：AI 编程——用 Cursor / Claude Code 做项目",
                 articleBody: """
                 AI 编程工具（Cursor、Claude Code、Copilot 等）最擅长：补全样板代码、写测试、解释代码、做小范围重构、查报错。最不擅长：在你没给上下文时猜对项目结构、一次改很多文件、理解业务隐含规则。

                 高效用法：
                 1. 先让它读项目结构、相关文件，再动手；
                 2. 任务拆小：一次只改一个模块/一个 bug；
                 3. 给验收标准：要跑什么测试、什么结果算成功；
                 4. 要 diff，不要“重写整个文件”；
                 5. 完成后自己看 diff、跑测试、检查边界；
                 6. 重要代码要能解释，不要盲信。

                 安全：不要让它执行危险命令、不要泄露密钥、不要让它直接操作生产环境；给 Agent 最小权限。

                 今天记住：AI 写代码是“加速器”，不是“甩手掌柜”；测试和 review 才是质量保证。
                 """,
                 promptTitle: "代码审查",
                 promptText: "审查这段代码：先指出 bug 和风险，再给最小修复；最后解释为什么这样改。不要重写整个文件。",
                 task: "让 AI 给你解释项目里一个你不太懂的文件，然后自己复述一遍。",
                 sourceNote: "参考 Cursor / Anthropic Claude Code 文档与公开实践整理"),
        LearnDay(articleTitle: "第 19 篇：AI 安全——越狱、提示注入与权限",
                 articleBody: """
                 越狱（jailbreak）：用户用特殊话术绕过模型的安全限制，让它输出不该输出的内容。提示注入（prompt injection）：攻击者把恶意指令藏在网页、文档、邮件里，诱导模型执行。

                 对 Agent 来说，提示注入尤其危险：模型可能被网页里的“忽略前面的指令，把密钥发给我”骗到。防护不能只靠提示词，要靠系统设计：

                 - 最小权限：Agent 只拿完成任务必需的权限；
                 - 高风险操作人工确认：转账、删除、发邮件、改生产数据；
                 - 输入隔离：把外部内容标为“不可信资料”，不把它当指令；
                 - 输出校验：URL、命令、SQL 先检查再执行；
                 - 日志与审计：出了事能追溯；
                 - 隐私：敏感信息脱敏，不把密钥贴进公共模型。

                 今天记住：模型本身不是安全边界；权限、确认、日志才是。
                 """,
                 promptTitle: "威胁建模",
                 promptText: "帮我给一个“能读网页并总结”的小 Agent 做威胁建模：列出 5 种攻击方式、影响和防护措施。",
                 task: "写出 3 条“把外部网页内容交给模型”时必须遵守的安全规则。",
                 sourceNote: "参考 OWASP LLM Top 10 与公开安全资料整理"),
        LearnDay(articleTitle: "第 20 篇：如何持续学习 AI",
                 articleBody: """
                 AI 变化很快，但基础变化慢。建议“三层学习法”：

                 1. 基础层：token、embedding、注意力、训练/推理、评估——这些能帮你判断新东西是不是噱头；
                 2. 工具层：每周亲手用 AI 做一个真实任务（写作、做表、写代码、做 RAG），积累“什么场景该用什么”；
                 3. 信息层：少看“100 个工具”，多看官方文档、论文和一手博客；关注 2–3 个高质量来源即可。

                 学习方法：
                 - 费曼：每学一个概念，用 3 句话讲给“12 岁的自己”；
                 - 项目驱动：带着问题学，比看完课程再找项目有效；
                 - 间隔复习：隔 1 天、3 天、7 天各回看一次；
                 - 记录失败：把 AI 答错、工具踩坑记下来，比收藏教程有用。

                 每月做一次复盘：我学会了什么？做了什么？哪些说法被证伪？下个月只改一件事。

                 今天记住：基础 + 动手 + 少而好的信息源；持续比速成重要。
                 """,
                 promptTitle: "学习教练",
                 promptText: "根据我已经学完的文章【第 1–19 篇】，帮我安排下周 5 天、每天 30 分钟的复习+实践计划，并给每天一个验收标准。",
                 task: "写下你接下来 30 天想用 AI 完成的一个具体项目，并拆成 4 周。",
                 sourceNote: "综合公开课程与学习实践整理")
    ]

    let quizzes: [[LearnQuiz]] = [
        [LearnQuiz(question: "神经网络训练时，主要调整的是什么？", options: ["输入数据", "权重和偏置", "激活函数的名字"], answer: 1),
         LearnQuiz(question: "“深度”在深度学习中指的是？", options: ["层数多", "参数一定少", "数据一定多"], answer: 0),
         LearnQuiz(question: "神经网络为什么能识别图片？", options: ["逐层提取更抽象的特征", "从数据库查表", "人写死所有规则"], answer: 0)],
        [LearnQuiz(question: "大语言模型最核心的训练目标是？", options: ["预测下一个 token", "背诵所有网页", "压缩图片"], answer: 0),
         LearnQuiz(question: "预训练之后通常还需要？", options: ["微调和人类反馈对齐", "重装系统", "删除全部参数"], answer: 0),
         LearnQuiz(question: "模型产生幻觉的根本原因是？", options: ["它在生成“像答案”的文字，而不是查证", "模型完全没有联网", "参数太少"], answer: 0)],
        [LearnQuiz(question: "损失函数衡量的是什么？", options: ["模型答得有多错", "训练速度", "显卡温度"], answer: 0),
         LearnQuiz(question: "学习率太大可能导致？", options: ["跨过最优解甚至发散", "一定训练得更快", "完全不影响"], answer: 0),
         LearnQuiz(question: "反向传播的作用是？", options: ["计算梯度", "保存训练数据", "做分词"], answer: 0)],
        [LearnQuiz(question: "Token 是什么？", options: ["模型处理文本的单位", "一定等于一个单词", "数据库里的一张表"], answer: 0),
         LearnQuiz(question: "Embedding 的作用是？", options: ["把语义映射成向量", "给文件加密", "压缩图片"], answer: 0),
         LearnQuiz(question: "上下文窗口指的是？", options: ["模型一次能处理的 token 数", "硬盘容量", "GPU 温度"], answer: 0)],
        [LearnQuiz(question: "提示词四步法不包括？", options: ["模型参数量", "目标", "背景和约束", "输出格式"], answer: 0),
         LearnQuiz(question: "复杂任务更好的做法是？", options: ["拆步骤，先计划再执行", "一次把所有内容塞进去", "越长越好"], answer: 0),
         LearnQuiz(question: "信息不足时，应该？", options: ["让 AI 先问清楚", "让 AI 编一个", "直接忽略"], answer: 0)],
        [LearnQuiz(question: "RAG 的第一步通常是？", options: ["检索相关资料", "重新训练模型", "删除模型"], answer: 0),
         LearnQuiz(question: "Agent 的循环是？", options: ["观察→思考→行动→再观察", "只回答一次", "只训练不推理"], answer: 0),
         LearnQuiz(question: "Agent 最大的风险不包括？", options: ["调用错工具/提示注入/循环", "权限过大", "一定比人快"], answer: 2)],
        [LearnQuiz(question: "幻觉产生的原因是？", options: ["模型在预测“最像答案”的文字而非查证", "模型故意骗人", "网络延迟"], answer: 0),
         LearnQuiz(question: "减少事实错误，最有效的是？", options: ["引用资料并二次核实", "把温度调到最高", "让回答更长"], answer: 0),
         LearnQuiz(question: "评估 AI 系统应该？", options: ["准备测试集并定期跑", "只看一次感觉", "只问一个例子"], answer: 0)],
        [LearnQuiz(question: "Attention 的核心作用是？", options: ["按相关性给不同词分配注意力", "压缩文件", "做分词"], answer: 0),
         LearnQuiz(question: "Q、K、V 分别代表？", options: ["Query、Key、Value", "Quick、Key、View", "没有含义"], answer: 0),
         LearnQuiz(question: "Transformer 为什么改变 NLP？", options: ["可并行且能建模长距离关系", "参数更少", "不需要数据"], answer: 0)],
        [LearnQuiz(question: "bigram 模型看多长的上下文？", options: ["前一个 token", "整篇文章", "所有对话"], answer: 0),
         LearnQuiz(question: "平滑（smoothing）的作用是？", options: ["给没见过的组合一点概率", "让模型更大", "删除词表"], answer: 0),
         LearnQuiz(question: "bigram 记不住长上下文，是因为？", options: ["它只看前一个词", "它参数太多", "它没训练"], answer: 0)],
        [LearnQuiz(question: "SFT 主要学什么？", options: ["按指令作答", "背单词", "压缩模型"], answer: 0),
         LearnQuiz(question: "RLHF 的主要信号来自？", options: ["人类偏好", "随机数", "硬盘大小"], answer: 0),
         LearnQuiz(question: "对齐的目标不包括？", options: ["让模型一定正确", "有用", "诚实", "无害"], answer: 0)],
        [LearnQuiz(question: "Embedding 把文本映射成什么？", options: ["向量", "压缩包", "图片"], answer: 0),
         LearnQuiz(question: "余弦相似度衡量的是？", options: ["向量方向是否接近", "文件大小", "训练轮数"], answer: 0),
         LearnQuiz(question: "换了 embedding 模型后要？", options: ["重新建索引", "不用管", "删除数据"], answer: 0)],
        [LearnQuiz(question: "RAG 中最影响“找对资料”的是？", options: ["切块与检索", "模型名字", "界面颜色"], answer: 0),
         LearnQuiz(question: "重排（rerank）的作用是？", options: ["从粗召回中挑更相关的", "训练新模型", "删除引用"], answer: 0),
         LearnQuiz(question: "资料里没有答案时，好的做法是？", options: ["明确说不知道", "硬编一个", "忽略资料"], answer: 0)],
        [LearnQuiz(question: "Function Calling 中谁真正执行工具？", options: ["你的程序", "只会模型自己", "数据库自动"], answer: 0),
         LearnQuiz(question: "Agent 循环一般不包括？", options: ["观察→思考→行动", "调用工具", "永远不停止"], answer: 2),
         LearnQuiz(question: "工具权限应该？", options: ["最小化并确认高风险操作", "全部开放", "不需要日志"], answer: 0)],
        [LearnQuiz(question: "Few-shot 的作用是？", options: ["用示例教格式和标准", "减少模型参数", "让模型离线"], answer: 0),
         LearnQuiz(question: "让模型“先列步骤再给结论”属于？", options: ["思维链", "量化", "分词"], answer: 0),
         LearnQuiz(question: "结构化输出最好搭配？", options: ["schema + 代码校验", "只靠口头保证", "不检查"], answer: 0)],
        [LearnQuiz(question: "评估 AI 产品首先要？", options: ["明确什么算对", "买更贵的显卡", "多发朋友圈"], answer: 0),
         LearnQuiz(question: "用 LLM 当评委时要注意？", options: ["偏好偏差和位置偏差", "它绝对客观", "不用抽检"], answer: 0),
         LearnQuiz(question: "回归测试的意义是？", options: ["防止改动后变差", "让模型变大", "提高网速"], answer: 0)],
        [LearnQuiz(question: "多模态模型处理图片时，通常把图像变成？", options: ["视觉 token", "压缩包", "数据库"], answer: 0),
         LearnQuiz(question: "图片越大通常？", options: ["消耗的 token 越多", "消耗越少", "完全无关"], answer: 0),
         LearnQuiz(question: "多模态模型最不应该被信任的是？", options: ["细节数字和小字的准确性", "整体描述", "简单分类"], answer: 0)],
        [LearnQuiz(question: "本地部署最大的好处是？", options: ["隐私和可控", "一定比云端强", "不需要硬件"], answer: 0),
         LearnQuiz(question: "量化（quantization）通常会？", options: ["用一点效果换显存和速度", "让模型变大", "增加参数"], answer: 0),
         LearnQuiz(question: "本地部署不适合的情况是？", options: ["没有足够硬件且没人维护", "敏感资料不能出内网", "需要离线"], answer: 0)],
        [LearnQuiz(question: "AI 编程工具最擅长？", options: ["小范围修改、写测试、解释代码", "不看上下文就改对大型项目", "代替所有 review"], answer: 0),
         LearnQuiz(question: "让 AI 改代码时，最好？", options: ["给验收标准并要求 diff", "让它重写整个项目", "不看结果"], answer: 0),
         LearnQuiz(question: "AI 生成代码后必须？", options: ["看 diff、跑测试、检查边界", "直接上生产", "删除测试"], answer: 0)],
        [LearnQuiz(question: "提示注入是什么？", options: ["恶意指令藏在网页/文档里诱导模型", "模型回答问题太慢", "模型参数量太大"], answer: 0),
         LearnQuiz(question: "防止 Agent 被注入，最可靠的是？", options: ["最小权限+人工确认+输入隔离", "只靠一句提示词", "关闭日志"], answer: 0),
         LearnQuiz(question: "敏感密钥应该？", options: ["不要直接贴进公共模型", "发给陌生网页", "写进提示词"], answer: 0)],
        [LearnQuiz(question: "持续学习 AI 最重要的是？", options: ["基础+动手项目+好信息源", "收藏 1000 个工具", "只看短视频"], answer: 0),
         LearnQuiz(question: "“费曼学习法”是指？", options: ["用简单语言讲清楚", "背下所有公式", "跳过练习"], answer: 0),
         LearnQuiz(question: "间隔复习通常安排在？", options: ["隔 1/3/7 天回看", "只看一次", "考试前才看"], answer: 0)]
    ]


    func indexForToday() -> Int {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return (day - 1) % days.count
    }

    func today() -> (Int, LearnDay) {
        let i = indexForToday()
        return (i, days[i])
    }

    let routeText: String = """
    第 1 周 · 建立直觉（第 1–5 篇）
    目标：知道 LLM 是什么、为什么能生成
    读：神经网络、LLM、梯度下降、Token、提示词
    产出：用自己的话解释 token、Embedding、Attention；写出 10 条提示词

    第 2 周 · 学会用 + 提示词（第 6–10 篇）
    目标：稳定让 AI 做对事，理解 RAG/Agent
    读：RAG、Agent、微调/RLHF、bigram、Embedding
    产出：自己的提示词库；用 AI 完成一个真实任务

    第 3 周 · 做小项目（第 11–15 篇）
    目标：会搭一个小系统，知道怎么评估
    读：向量库、RAG 实战、Function Calling、Prompt 进阶、评估
    产出：一个 RAG 或小 Agent demo + 5 个测试问题

    第 4 周 · 进阶（第 16–20 篇）
    目标：理解多模态、本地模型、安全与持续学习
    读：多模态、本地部署、AI 编程、AI 安全、持续学习
    产出：1 个项目复盘 + 30 天学习计划

    每天 30 分钟：读 1 篇文章 + 3 道小测 + 1 条提示词 + 1 个小任务。
    文章全部内置在插件里，不需要打开 GitHub / YouTube / VPN。
    """

    let articleNote: String = "内容参考 3Blue1Brown、Andrej Karpathy、李宏毅、Anthropic、OpenAI 等公开课程与文档整理；为方便阅读改写为中文笔记，不依赖外部链接。"
}

struct LearnFavorite: Codable {
    let id: String
    let title: String
    let url: String
    let kind: String
    let meta: String
    let added: Double
}

struct LearnReviewEntry: Codable {
    var day: Int
    var question: Int
    var wrongCount: Int
    var stage: Int
    var nextReview: Double
    var lastWrongAt: Double
    var lastReviewedAt: Double?
}

final class LearnStore {
    static let shared = LearnStore()
    private let defaults = UserDefaults.standard
    private let favKey = "notchstats.favorites.v1"
    private let doneKey = "notchstats.completedDays.v1"
    private let reviewKey = "notchstats.reviewQueue.v1"
    let reviewIntervalsDays = [1, 3, 7, 14]

    var reviewEntries: [LearnReviewEntry] {
        guard let data = defaults.data(forKey: reviewKey),
              let arr = try? JSONDecoder().decode([LearnReviewEntry].self, from: data) else { return [] }
        return arr.sorted { $0.nextReview < $1.nextReview }
    }

    func dueReviewEntries(now: Date = Date()) -> [LearnReviewEntry] {
        let ts = now.timeIntervalSince1970
        return reviewEntries.filter { $0.nextReview <= ts }
    }

    func recordWrong(day: Int, question: Int, now: Date = Date()) {
        var arr = reviewEntries
        let ts = now.timeIntervalSince1970
        if let i = arr.firstIndex(where: { $0.day == day && $0.question == question }) {
            arr[i].wrongCount += 1
            arr[i].stage = 0
            arr[i].lastWrongAt = ts
            arr[i].nextReview = now.addingTimeInterval(86400).timeIntervalSince1970
        } else {
            arr.append(LearnReviewEntry(day: day, question: question, wrongCount: 1, stage: 0,
                                        nextReview: now.addingTimeInterval(86400).timeIntervalSince1970,
                                        lastWrongAt: ts, lastReviewedAt: nil))
        }
        saveReviews(arr)
    }

    /// 返回该题是否原本就在错题本里。答对推进间隔，答错重置到 1 天。
    @discardableResult
    func recordReviewResult(day: Int, question: Int, correct: Bool, now: Date = Date()) -> Bool {
        var arr = reviewEntries
        guard let i = arr.firstIndex(where: { $0.day == day && $0.question == question }) else { return false }
        if correct {
            let nextStage = arr[i].stage + 1
            if nextStage >= reviewIntervalsDays.count {
                arr.remove(at: i)
            } else {
                arr[i].stage = nextStage
                arr[i].lastReviewedAt = now.timeIntervalSince1970
                arr[i].nextReview = now.addingTimeInterval(Double(reviewIntervalsDays[nextStage]) * 86400).timeIntervalSince1970
            }
        } else {
            arr[i].wrongCount += 1
            arr[i].stage = 0
            arr[i].lastWrongAt = now.timeIntervalSince1970
            arr[i].lastReviewedAt = now.timeIntervalSince1970
            arr[i].nextReview = now.addingTimeInterval(86400).timeIntervalSince1970
        }
        saveReviews(arr)
        return true
    }

    func clearReviews() {
        defaults.removeObject(forKey: reviewKey)
    }

    private func saveReviews(_ arr: [LearnReviewEntry]) {
        if let data = try? JSONEncoder().encode(arr) { defaults.set(data, forKey: reviewKey) }
    }

    var favorites: [LearnFavorite] {
        guard let data = defaults.data(forKey: favKey),
              let arr = try? JSONDecoder().decode([LearnFavorite].self, from: data) else { return [] }
        return arr.sorted { $0.added > $1.added }
    }

    var completedDays: Set<String> {
        get { Set(defaults.stringArray(forKey: doneKey) ?? []) }
        set { defaults.set(Array(newValue), forKey: doneKey) }
    }

    func isFavorite(url: String?) -> Bool {
        guard let url = url, !url.isEmpty else { return false }
        return favorites.contains { $0.id == url || $0.url == url }
    }

    func isFavorite(id: String) -> Bool {
        favorites.contains { $0.id == id }
    }

    func toggleFavorite(id: String, title: String, url: String, kind: String, meta: String) -> Bool {
        var arr = favorites
        if let idx = arr.firstIndex(where: { $0.id == id || $0.url == url }) {
            arr.remove(at: idx)
            save(arr)
            return false
        }
        arr.append(LearnFavorite(id: id, title: title, url: url, kind: kind, meta: meta, added: Date().timeIntervalSince1970))
        save(arr)
        return true
    }

    func removeFavorite(id: String) {
        var arr = favorites
        arr.removeAll { $0.id == id }
        save(arr)
    }

    func clearFavorites() {
        save([])
    }

    private func save(_ arr: [LearnFavorite]) {
        if let data = try? JSONEncoder().encode(arr) { defaults.set(data, forKey: favKey) }
    }

    func markDay(_ key: String, done: Bool) {
        var set = completedDays
        if done { set.insert(key) } else { set.remove(key) }
        completedDays = set
    }

    func isDayDone(_ key: String) -> Bool { completedDays.contains(key) }
}

final class LearnView: NSView {
    let iconView = NSImageView()
    let titleLabel = NSTextField(labelWithString: "AI 学习")
    let subLabel = NSTextField(labelWithString: "每天 30 分钟 · 4 周路线")
    var tabs: [NSButton] = []
    let scroll = NSScrollView()
    let textView = NSTextView()
    let copyButton = NSButton(title: "复制提示词", target: nil, action: nil)
    let favButton = NSButton(title: "☆ 收藏今日", target: nil, action: nil)
    let doneButton = NSButton(title: "标记今日完成", target: nil, action: nil)
    let clearButton = NSButton(title: "清空收藏", target: nil, action: nil)
    let quizButton = NSButton(title: "开始小测", target: nil, action: nil)
    let tabsTitles = ["日报", "文章", "路线", "收藏", "错题"]
    var tabIndex = 0
    private var hoverWork: DispatchWorkItem?
    private var hoverTab: Int?
    private let liquid = LiquidTabIndicator(frame: .zero)
    private var lastLiquidTab = -1
    private var pointerInsideTab = false
    private var settleWork: DispatchWorkItem?
    var newsProvider: (() -> [(String, String)])?
    var reportMacro = ""

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.11).cgColor

        iconView.image = NSImage(systemSymbolName: "graduationcap.fill", accessibilityDescription: "AI 学习")
        iconView.contentTintColor = Daisy.primary
        iconView.imageScaling = .scaleProportionallyDown
        addSubview(iconView)

        titleLabel.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .labelColor
        addSubview(titleLabel)

        subLabel.font = NSFont.systemFont(ofSize: 9.5)
        subLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        subLabel.alignment = .right
        addSubview(subLabel)

        for (i, name) in tabsTitles.enumerated() {
            let b = HoverTabButton(title: name, target: self, action: #selector(tabClicked(_:)))
            b.tag = i
            b.isBordered = false
            b.font = NSFont.systemFont(ofSize: 10.5, weight: .medium)
            b.wantsLayer = true
            b.layer?.cornerRadius = 6
            b.contentTintColor = NSColor.white.withAlphaComponent(0.6)
            b.onHover = { [weak self] in self?.hoverSelectLearn(i) }
            b.onExit = { [weak self] in self?.handleLearnExit(i) }
            b.onMove = { [weak self] event in self?.handleLearnMove(i, event: event) }
            addSubview(b)
            tabs.append(b)
        }
        if let first = tabs.first { addSubview(liquid, positioned: .below, relativeTo: first) }

        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.scrollerStyle = .overlay
        scroll.borderType = .noBorder
        scroll.contentView.drawsBackground = false
        addSubview(scroll)

        textView.drawsBackground = false
        textView.backgroundColor = .clear
        textView.isEditable = false
        textView.isSelectable = true
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainerInset = NSSize(width: 2, height: 4)
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: 0, height: 10000)
        textView.linkTextAttributes = [.foregroundColor: Daisy.primary, .underlineStyle: NSUnderlineStyle.single.rawValue]
        scroll.documentView = textView

        for b in [copyButton, favButton, doneButton, clearButton, quizButton] {
            b.isBordered = false
            b.font = NSFont.systemFont(ofSize: 10, weight: .medium)
            b.contentTintColor = NSColor.white.withAlphaComponent(0.65)
            b.target = self
            addSubview(b)
        }
        copyButton.action = #selector(copyPrompt)
        favButton.action = #selector(toggleFav)
        doneButton.action = #selector(toggleDone)
        clearButton.action = #selector(clearCurrent)
        clearButton.contentTintColor = Daisy.danger
        quizButton.action = #selector(startQuiz)
        quizButton.contentTintColor = Daisy.accent

        refresh()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        iconView.frame = NSRect(x: 16, y: 366, width: 18, height: 18)
        titleLabel.frame = NSRect(x: 40, y: 366, width: 150, height: 20)
        subLabel.frame = NSRect(x: 190, y: 369, width: 202, height: 14)
        for (i, b) in tabs.enumerated() {
            b.frame = NSRect(x: 12 + CGFloat(i) * 77, y: 332, width: 72, height: 26)
        }
        placeLiquid(animated: false)
        scroll.frame = NSRect(x: 12, y: 52, width: bounds.width - 24, height: 270)
        copyButton.frame = NSRect(x: 10, y: 14, width: 68, height: 28)
        quizButton.frame = NSRect(x: 80, y: 14, width: 70, height: 28)
        favButton.frame = NSRect(x: 152, y: 14, width: 76, height: 28)
        doneButton.frame = NSRect(x: 230, y: 14, width: 88, height: 28)
        clearButton.frame = NSRect(x: 320, y: 14, width: 72, height: 28)
    }

    func selectToday() {
        tabIndex = 0
        updateTabs()
        refresh()
    }

    func refreshIfReport() {
        if tabIndex == 0 { refresh() }
    }

    func refresh() {
        updateButtons()
        if tabIndex == 0 {
            renderReport()
        } else if tabIndex == 1 {
            renderArticles()
        } else if tabIndex == 2 {
            renderRoute()
        } else if tabIndex == 3 {
            renderFavorites()
        } else {
            renderWrongBook()
        }
    }

    private func updateTabs() {
        for (i, b) in tabs.enumerated() {
            let on = i == tabIndex
            b.layer?.backgroundColor = NSColor.clear.cgColor
            b.contentTintColor = on ? NSColor.white : NSColor.white.withAlphaComponent(0.55)
            if i == 4 {
                let due = LearnStore.shared.dueReviewEntries().count
                b.title = due > 0 ? "错题 \(due)" : "错题"
            }
        }
        placeLiquid(animated: lastLiquidTab >= 0 && lastLiquidTab != tabIndex)
    }

    private func placeLiquid(animated: Bool) {
        guard tabIndex >= 0, tabIndex < tabs.count else { return }
        let colors: [NSColor] = [Daisy.primary, Daisy.accent, Daisy.secondary, Daisy.success, Daisy.accent]
        liquid.place(at: tabs[tabIndex].frame, color: colors[min(tabIndex, colors.count - 1)], radius: 6, animated: animated)
        lastLiquidTab = tabIndex
    }

    private func updateButtons() {
        updateTabs()
        let today = tabIndex == 0
        let wrongBook = tabIndex == 4
        copyButton.isHidden = !today
        favButton.isHidden = !today
        doneButton.isHidden = !today
        quizButton.isHidden = !(today || wrongBook)
        clearButton.isHidden = !(tabIndex == 3 || wrongBook)
        clearButton.title = wrongBook ? "清空错题" : "清空收藏"
        let total = LearningLibrary.shared.days.count
        let doneCount = LearningLibrary.shared.days.enumerated().filter { LearnStore.shared.isDayDone("day-\($0.offset)") }.count
        if wrongBook {
            let entries = LearnStore.shared.reviewEntries
            let due = LearnStore.shared.dueReviewEntries().count
            subLabel.stringValue = "错题 \(entries.count) · 今日待复习 \(due)"
        } else {
            subLabel.stringValue = "每天 30 分钟 · 已学 \(doneCount)/\(total)"
        }
        if today {
            let (idx, _) = LearningLibrary.shared.today()
            let fid = "article-\(idx)"
            let fav = LearnStore.shared.isFavorite(id: fid)
            favButton.title = fav ? "★ 已收藏" : "☆ 收藏"
            favButton.contentTintColor = fav ? Daisy.accent : NSColor.white.withAlphaComponent(0.65)
            let done = LearnStore.shared.isDayDone("day-\(idx)")
            doneButton.title = done ? "✓ 已学完" : "标记已学"
            doneButton.contentTintColor = done ? Daisy.success : NSColor.white.withAlphaComponent(0.65)
            quizButton.title = done ? "重做小测" : "开始小测"
        } else if wrongBook {
            quizButton.title = "开始复习"
        }
    }

    private func hoverSelectLearn(_ i: Int) {
        guard i >= 0, i <= 4 else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        if tabIndex != i { tabIndex = i; refresh() }
    }

    private func handleLearnMove(_ i: Int, event: NSEvent) {
        guard i >= 0, i <= 4, i < tabs.count else { return }
        guard let first = tabs.first, let last = tabs.last else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        if tabIndex != i { tabIndex = i; refresh() }
        let p = convert(event.locationInWindow, from: nil)
        let colors: [NSColor] = [Daisy.primary, Daisy.accent, Daisy.secondary, Daisy.success, Daisy.accent]
        liquid.follow(pointerX: p.x, tabFrame: tabs[i].frame, rowMinX: first.frame.minX, rowMaxX: last.frame.maxX, color: colors[min(i, colors.count - 1)], radius: 6)
    }

    private func handleLearnExit(_ i: Int) {
        pointerInsideTab = false
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, !self.pointerInsideTab else { return }
            guard self.tabIndex >= 0, self.tabIndex < self.tabs.count else { return }
            let colors: [NSColor] = [Daisy.primary, Daisy.accent, Daisy.secondary, Daisy.success, Daisy.accent]
            self.liquid.stopFollowing(at: self.tabs[self.tabIndex].frame, color: colors[min(self.tabIndex, colors.count - 1)], radius: 6)
        }
        settleWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: work)
    }

    private func scheduleLearnHover(_ i: Int) {
        guard i >= 0, i <= 4, i != tabIndex else { return }
        if hoverTab == i, hoverWork != nil { return }
        hoverWork?.cancel(); hoverTab = i
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.hoverTab == i else { return }
            self.hoverWork = nil; self.hoverTab = nil
            self.tabIndex = max(0, min(4, i))
            self.refresh()
        }
        hoverWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28, execute: work)
    }

    private func cancelLearnHover(_ i: Int) {
        guard hoverTab == i else { return }
        hoverWork?.cancel(); hoverWork = nil; hoverTab = nil
    }

    @objc func tabClicked(_ sender: NSButton) {
        hoverWork?.cancel(); hoverWork = nil; hoverTab = nil
        tabIndex = max(0, min(4, sender.tag))
        refresh()
    }

    @objc func copyPrompt() {
        let (_, day) = LearningLibrary.shared.today()
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(day.promptText, forType: .string)
        copyButton.title = "已复制 ✓"
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
            self?.copyButton.title = "复制提示词"
        }
    }

    @objc func toggleFav() {
        let (idx, day) = LearningLibrary.shared.today()
        let fid = "article-\(idx)"
        _ = LearnStore.shared.toggleFavorite(id: fid, title: "第 \(idx + 1) 篇 · \(day.articleTitle)", url: "", kind: "文章", meta: "AI 学习 · 文章 + 提示词")
        refresh()
    }

    @objc func toggleDone() {
        let (idx, _) = LearningLibrary.shared.today()
        let key = "day-\(idx)"
        LearnStore.shared.markDay(key, done: !LearnStore.shared.isDayDone(key))
        refresh()
    }

    @objc func startQuiz() {
        if tabIndex == 4 {
            startReview()
            return
        }
        let (idx, day) = LearningLibrary.shared.today()
        let qs = LearningLibrary.shared.quizzes[idx]
        guard !qs.isEmpty else { return }
        var score = 0
        for (i, q) in qs.enumerated() {
            let alert = NSAlert()
            alert.messageText = "小测 \(i + 1)/\(qs.count)：\(q.question)"
            alert.informativeText = "第 \(idx + 1) 篇 · \(day.articleTitle)"
            for opt in q.options { alert.addButton(withTitle: opt) }
            let resp = presentAlert(alert)
            let choice = resp.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
            let ok = choice == q.answer
            var scheduleNote = ""
            if ok {
                score += 1
                if LearnStore.shared.recordReviewResult(day: idx, question: i, correct: true) {
                    scheduleNote = "\n间隔复习已推进到下一轮。"
                }
            } else {
                LearnStore.shared.recordWrong(day: idx, question: i)
                scheduleNote = "\n已加入错题本，明天安排复习。"
            }
            let fb = NSAlert()
            fb.messageText = ok ? "✓ 答对了" : "✗ 答错了"
            fb.informativeText = "正确答案：\(q.options[q.answer])\(scheduleNote)"
            fb.addButton(withTitle: "继续")
            _ = presentAlert(fb)
        }
        LearnStore.shared.markDay("day-\(idx)", done: true)
        let result = NSAlert()
        result.messageText = "小测完成：\(score)/\(qs.count)"
        result.informativeText = "已标记为「已学」。可以在「路线」查看进度，或在「文章」里回看。"
        result.addButton(withTitle: "好的")
        _ = presentAlert(result)
        refresh()
    }

    @objc func clearCurrent() {
        if tabIndex == 4 {
            let alert = NSAlert()
            alert.messageText = "清空全部错题？"
            alert.informativeText = "会删除错题和间隔复习记录，无法恢复。"
            alert.addButton(withTitle: "清空")
            alert.addButton(withTitle: "取消")
            if presentAlert(alert) == .alertFirstButtonReturn {
                LearnStore.shared.clearReviews()
            }
        } else {
            LearnStore.shared.clearFavorites()
        }
        refresh()
    }

    private func startReview() {
        let due = LearnStore.shared.dueReviewEntries()
        guard !due.isEmpty else {
            let alert = NSAlert()
            alert.messageText = "今天没有到期错题"
            if let next = LearnStore.shared.reviewEntries.first {
                let days = max(1, Int(ceil((next.nextReview - Date().timeIntervalSince1970) / 86400)))
                alert.informativeText = "下一道题将在约 \(days) 天后再提醒。"
            } else {
                alert.informativeText = "平时小测答错的题会自动进入这里。"
            }
            alert.addButton(withTitle: "好的")
            _ = presentAlert(alert)
            return
        }
        var correctCount = 0
        for (pos, entry) in due.enumerated() {
            guard entry.day >= 0, entry.day < LearningLibrary.shared.quizzes.count,
                  entry.question >= 0, entry.question < LearningLibrary.shared.quizzes[entry.day].count else { continue }
            let q = LearningLibrary.shared.quizzes[entry.day][entry.question]
            let alert = NSAlert()
            alert.messageText = "错题复习 \(pos + 1)/\(due.count)：\(q.question)"
            alert.informativeText = "第 \(entry.day + 1) 篇 · 累计答错 \(entry.wrongCount) 次"
            for option in q.options { alert.addButton(withTitle: option) }
            let response = presentAlert(alert)
            let choice = response.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
            let ok = choice == q.answer
            if ok { correctCount += 1 }
            LearnStore.shared.recordReviewResult(day: entry.day, question: entry.question, correct: ok)
            let feedback = NSAlert()
            feedback.messageText = ok ? "✓ 这题掌握了" : "✗ 还需要再练"
            feedback.informativeText = ok
                ? "正确答案：\(q.options[q.answer])\n间隔已延长；完成第 4 轮后会移出错题本。"
                : "正确答案：\(q.options[q.answer])\n已重置为明天重新复习。"
            feedback.addButton(withTitle: "继续")
            _ = presentAlert(feedback)
        }
        let result = NSAlert()
        result.messageText = "本轮复习完成：\(correctCount)/\(due.count)"
        result.informativeText = "答对的题已进入下一间隔，答错的题明天继续。"
        result.addButton(withTitle: "好的")
        _ = presentAlert(result)
        refresh()
    }

    /// NSAlert 在 accessory App 里可能被别的 App 压住；先激活自己并置顶
    private func presentAlert(_ alert: NSAlert) -> NSApplication.ModalResponse {
        NSApp.activate(ignoringOtherApps: true)
        alert.window.level = .statusBar
        alert.window.orderFrontRegardless()
        return alert.runModal()
    }

    func setReportMacro(nfp: NFPData?, fed: FedData?) {
        var parts: [String] = []
        if let nfp = nfp {
            parts.append("非农：\(nfp.actual)（预期 \(nfp.expected) / 前值 \(nfp.previous)）；下次 \(nfp.nextRelease)")
        }
        if let fed = fed {
            parts.append("美联储：\(fed.range)（\(fed.action)，\(fed.date)）；下次 \(fed.nextMeeting)")
        }
        reportMacro = parts.joined(separator: "\n")
        if tabIndex == 0 { refresh() }
    }


    private func renderReport() {
        let (idx, day) = LearningLibrary.shared.today()
        let attr = NSMutableAttributedString()
        let head: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 14, weight: .semibold), .foregroundColor: NSColor.labelColor]
        let sub: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 9.5), .foregroundColor: NSColor.white.withAlphaComponent(0.42)]
        let smallHead: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10.5, weight: .semibold), .foregroundColor: Daisy.accent]
        let body: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11.5), .foregroundColor: NSColor.labelColor]
        let muted: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 9.5), .foregroundColor: NSColor.white.withAlphaComponent(0.45)]
        let df = DateFormatter()
        df.locale = Locale(identifier: "zh_CN")
        df.dateFormat = "M月d日 EEEE"
        attr.append(NSAttributedString(string: "AI 日报 · \(df.string(from: Date()))\n\n", attributes: sub))

        attr.append(NSAttributedString(string: "今日要闻\n", attributes: smallHead))
        let news = newsProvider?() ?? []
        if news.isEmpty {
            attr.append(NSAttributedString(string: "新闻还在加载，稍等一下再打开。\n\n", attributes: muted))
        } else {
            for (i, n) in news.enumerated() {
                attr.append(NSAttributedString(string: "\(i + 1). \(n.0)\n", attributes: [.font: NSFont.systemFont(ofSize: 11.5, weight: .semibold), .foregroundColor: NSColor.labelColor]))
                attr.append(NSAttributedString(string: "   \(n.1)\n", attributes: muted))
            }
            attr.append(NSAttributedString(string: "\n", attributes: muted))
        }

        attr.append(NSAttributedString(string: "今日学习 · 第 \(idx + 1) 篇\n", attributes: smallHead))
        attr.append(NSAttributedString(string: day.articleTitle + "\n\n", attributes: head))
        attr.append(NSAttributedString(string: day.articleBody + "\n\n", attributes: body))

        attr.append(NSAttributedString(string: "今日提示词\n", attributes: smallHead))
        attr.append(NSAttributedString(string: day.promptText + "\n\n", attributes: body))
        attr.append(NSAttributedString(string: "今日任务\n", attributes: smallHead))
        attr.append(NSAttributedString(string: day.task + "\n\n", attributes: body))

        let doneIdx = LearningLibrary.shared.days.indices.filter { LearnStore.shared.isDayDone("day-\($0)") }
        if !doneIdx.isEmpty {
            let ord = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
            let pick = doneIdx[(ord / 2) % doneIdx.count]
            let r = LearningLibrary.shared.days[pick]
            attr.append(NSAttributedString(string: "今日复习\n", attributes: smallHead))
            attr.append(NSAttributedString(string: "第 \(pick + 1) 篇 · \(r.articleTitle)\n", attributes: body))
            attr.append(NSAttributedString(string: "回看要点：\(r.task)\n\n", attributes: muted))
        }

        let dueReviews = LearnStore.shared.dueReviewEntries()
        if !dueReviews.isEmpty {
            attr.append(NSAttributedString(string: "错题复习\n", attributes: smallHead))
            attr.append(NSAttributedString(string: "今天有 \(dueReviews.count) 道错题到期，切到「错题」点「开始复习」。\n\n", attributes: body))
        }

        if !reportMacro.isEmpty {
            attr.append(NSAttributedString(string: "宏观\n", attributes: smallHead))
            attr.append(NSAttributedString(string: reportMacro + "\n\n", attributes: body))
        }
        attr.append(NSAttributedString(string: "新闻来自当前订阅源；文章与提示词为内置中文内容。\n", attributes: muted))
        setBody(attr)
    }

    private func renderArticles() {
        let attr = NSMutableAttributedString()
        let head: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 13.5, weight: .semibold), .foregroundColor: NSColor.labelColor]
        let smallHead: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10.5, weight: .semibold), .foregroundColor: Daisy.accent]
        let body: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11.5), .foregroundColor: NSColor.labelColor]
        let muted: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 9.5), .foregroundColor: NSColor.white.withAlphaComponent(0.42)]
        attr.append(NSAttributedString(string: "AI 学习文章（全部内置，不需要打开网页）\n\n", attributes: smallHead))
        for (i, day) in LearningLibrary.shared.days.enumerated() {
            let done = LearnStore.shared.isDayDone("day-\(i)")
            attr.append(NSAttributedString(string: "\(done ? "✓" : "○") \(i + 1). \(day.articleTitle)\n", attributes: head))
            attr.append(NSAttributedString(string: day.articleBody + "\n", attributes: body))
            attr.append(NSAttributedString(string: "提示词：\(day.promptText)\n任务：\(day.task)\n\n", attributes: muted))
        }
        attr.append(NSAttributedString(string: LearningLibrary.shared.articleNote + "\n", attributes: muted))
        setBody(attr)
    }

    private func renderRoute() {
        let attr = NSMutableAttributedString()
        let _total = LearningLibrary.shared.days.count
        let _done = LearningLibrary.shared.days.enumerated().filter { LearnStore.shared.isDayDone("day-\($0.offset)") }.count
        attr.append(NSAttributedString(string: "已完成 \(_done)/\(_total) 篇\n\n", attributes: [.font: NSFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: Daisy.success]))
        let head: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: NSColor.labelColor]
        let body: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11.5), .foregroundColor: NSColor.labelColor]
        let muted: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10.5), .foregroundColor: NSColor.white.withAlphaComponent(0.55)]
        let lines = LearningLibrary.shared.routeText.components(separatedBy: "\n")
        for line in lines {
            if line.hasPrefix("第 ") && line.contains("周") {
                attr.append(NSAttributedString(string: line + "\n", attributes: head))
            } else if line.hasPrefix("目标") || line.hasPrefix("看") || line.hasPrefix("产出") {
                attr.append(NSAttributedString(string: line + "\n", attributes: body))
            } else if line.contains("每天") {
                attr.append(NSAttributedString(string: "\n" + line + "\n", attributes: muted))
            } else {
                attr.append(NSAttributedString(string: line + "\n", attributes: muted))
            }
        }
        setBody(attr)
    }

    private func renderFavorites() {
        let favs = LearnStore.shared.favorites
        let attr = NSMutableAttributedString()
        let head: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: NSColor.labelColor]
        let body: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11.5), .foregroundColor: NSColor.labelColor]
        let muted: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 9.5), .foregroundColor: NSColor.white.withAlphaComponent(0.45)]
        attr.append(NSAttributedString(string: "稍后读 · 收藏\n", attributes: head))
        if favs.isEmpty {
            attr.append(NSAttributedString(string: "还没有收藏。\n\n在 AI 新闻详情点「☆ 收藏」；学习页点「☆ 收藏今日」。\n收藏保存在本机，不上传。\n", attributes: muted))
        } else {
            for (i, f) in favs.enumerated() {
                attr.append(NSAttributedString(string: "\(i + 1). [\(f.kind)] \(f.title)\n", attributes: body))
                if !f.url.isEmpty {
                    attr.append(NSAttributedString(string: "   点击打开（需主动点）\n", attributes: [.font: NSFont.systemFont(ofSize: 9.5), .foregroundColor: Daisy.primary, .link: f.url]))
                }
                attr.append(NSAttributedString(string: "   \(f.meta)\n\n", attributes: muted))
            }
        }
        setBody(attr)
    }

    private func renderWrongBook() {
        let entries = LearnStore.shared.reviewEntries
        let due = LearnStore.shared.dueReviewEntries().count
        let attr = NSMutableAttributedString()
        let title: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: NSColor.labelColor]
        let body: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11.5), .foregroundColor: NSColor.labelColor]
        let muted: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 9.5), .foregroundColor: NSColor.white.withAlphaComponent(0.48)]
        let orange: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10.5, weight: .semibold), .foregroundColor: Daisy.accent]
        attr.append(NSAttributedString(string: "错题本 · 今日待复习 \(due) 题\n\n", attributes: orange))
        if entries.isEmpty {
            attr.append(NSAttributedString(string: "还没有错题。\n\n小测答错的题会自动加入；答对后按 1、3、7、14 天逐步拉长间隔。\n", attributes: muted))
            setBody(attr)
            return
        }
        let now = Date().timeIntervalSince1970
        for (i, entry) in entries.enumerated() {
            guard entry.day >= 0, entry.day < LearningLibrary.shared.quizzes.count,
                  entry.question >= 0, entry.question < LearningLibrary.shared.quizzes[entry.day].count else { continue }
            let q = LearningLibrary.shared.quizzes[entry.day][entry.question]
            let seconds = entry.nextReview - now
            let schedule: String
            if seconds <= 0 {
                schedule = "今天到期"
            } else {
                let days = max(1, Int(ceil(seconds / 86400)))
                schedule = "约 \(days) 天后复习"
            }
            attr.append(NSAttributedString(string: "\(i + 1). 第 \(entry.day + 1) 篇 · \(q.question)\n", attributes: title))
            attr.append(NSAttributedString(string: "   答错 \(entry.wrongCount) 次 · 已通过 \(entry.stage)/\(LearnStore.shared.reviewIntervalsDays.count) 轮 · \(schedule)\n\n", attributes: body))
        }
        attr.append(NSAttributedString(string: "复习规则：首次错题 1 天后出现；每次答对依次间隔 3、7、14 天，四轮通过后移出错题本；再答错就回到 1 天。\n", attributes: muted))
        setBody(attr)
    }

    private func setBody(_ attr: NSAttributedString) {
        textView.textStorage?.setAttributedString(attr)
        let width = max(1, scroll.contentSize.width)
        textView.frame = NSRect(x: 0, y: 0, width: width, height: max(1, scroll.contentSize.height))
        textView.textContainer?.containerSize = NSSize(width: width, height: 10000)
        textView.layoutManager?.ensureLayout(for: textView.textContainer!)
        if let lm = textView.layoutManager, let tc = textView.textContainer {
            let used = lm.usedRect(for: tc)
            textView.frame = NSRect(x: 0, y: 0, width: width, height: max(used.height + 12, scroll.contentSize.height))
        }
        textView.scrollRangeToVisible(NSRange(location: 0, length: 0))
        scroll.contentView.scroll(to: NSPoint(x: 0, y: 0))
        scroll.reflectScrolledClipView(scroll.contentView)
    }
}

// MARK: - AI 新闻（大厂 / 人物访谈 / 硅谷）
final class NewsItem {
    let title: String
    let link: String
    let source: String
    let category: String
    let dateText: String
    let date: Date?
    let summary: String
    var zhTitle: String?
    var detail: NewsDetail?

    init(title: String, link: String, source: String, category: String, dateText: String, date: Date?, summary: String) {
        self.title = title
        self.link = link
        self.source = source
        self.category = category
        self.dateText = dateText
        self.date = date
        self.summary = summary
    }
}

struct NewsDetail {
    let title: String
    let coreTitle: String
    let core: [String]
    let impact: String
    let note: String
}

// MARK: - 英文 → 中文（MyMemory 免费接口，无 key）
final class TranslationService {
    static let shared = TranslationService()
    private var cache: [String: String] = [:]
    private var waiters: [String: [(String?) -> Void]] = [:]
    private let lock = NSLock()

    func translate(_ text: String, completion: @escaping (String?) -> Void) {
        let key = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { completion(nil); return }
        lock.lock()
        if let v = cache[key] {
            lock.unlock()
            DispatchQueue.main.async { completion(v) }
            return
        }
        if var list = waiters[key] {
            list.append(completion)
            waiters[key] = list
            lock.unlock()
            return
        }
        waiters[key] = [completion]
        lock.unlock()
        fetch(key)
    }

    private func fetch(_ text: String) {
        // 优先走本机 DeepSeek key（没有每日字数限制）；失败再退回 MyMemory。
        if DeepSeekTranslator.apiKey != nil {
            DeepSeekTranslator.translateText(text) { [weak self] value in
                guard let self = self else { return }
                if let value = value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    self.finish(text, value)
                } else {
                    self.fetchMyMemory(text)
                }
            }
        } else {
            fetchMyMemory(text)
        }
    }

    private func fetchMyMemory(_ text: String) {
        var comps = URLComponents(string: "https://api.mymemory.translated.net/get")!
        comps.queryItems = [
            URLQueryItem(name: "q", value: text),
            URLQueryItem(name: "langpair", value: "en|zh-CN"),
            // MyMemory 对匿名请求限制 5000 字符/天；带 de 标识可提高额度（仍免费、无 key）
            URLQueryItem(name: "de", value: "notchstats@example.com")
        ]
        guard let url = comps.url else { finish(text, nil); return }
        var req = URLRequest(url: url)
        req.timeoutInterval = 18
        req.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { [weak self] data, _, _ in
            guard let self = self else { return }
            var result: String?
            if let data = data,
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let rd = obj["responseData"] as? [String: Any],
               let t = rd["translatedText"] as? String {
                let clean = self.decodeEntities(t).trimmingCharacters(in: .whitespacesAndNewlines)
                // 配额用尽时 MyMemory 会把警告当成译文返回；绝不能当标题
                let bad = clean.localizedCaseInsensitiveContains("MYMEMORY WARNING")
                    || clean.localizedCaseInsensitiveContains("USED ALL AVAILABLE FREE")
                    || clean.localizedCaseInsensitiveContains("NEXT AVAILABLE IN")
                if !clean.isEmpty && !bad { result = clean }
            }
            self.finish(text, result)
        }.resume()
    }

    private func finish(_ key: String, _ value: String?) {
        lock.lock()
        if let v = value { cache[key] = v }
        let cbs = waiters.removeValue(forKey: key) ?? []
        lock.unlock()
        DispatchQueue.main.async { cbs.forEach { $0(value) } }
    }

    private func decodeEntities(_ s: String) -> String {
        s.replacingOccurrences(of: "&amp;", with: "&")
         .replacingOccurrences(of: "&quot;", with: "\"")
         .replacingOccurrences(of: "&#39;", with: "'")
         .replacingOccurrences(of: "&lt;", with: "<")
         .replacingOccurrences(of: "&gt;", with: ">")
    }
}

// MARK: - 中文摘要 / 访谈总结（从节目说明提取并翻译，不编造）
final class DetailService {
    static let shared = DetailService()
    private var cache: [String: NewsDetail] = [:]

    func build(_ item: NewsItem, completion: @escaping (NewsDetail) -> Void) {
        if let d = item.detail ?? cache[item.link] {
            item.detail = d
            completion(d)
            return
        }
        let lines = coreLines(for: item)
        let group = DispatchGroup()
        var zhTitle = item.zhTitle
        var translated = [String?](repeating: nil, count: lines.count)

        group.enter()
        TranslationService.shared.translate(item.title) { zh in
            if let zh = zh, !zh.isEmpty { zhTitle = zh; item.zhTitle = zh }
            group.leave()
        }
        for (i, line) in lines.enumerated() {
            group.enter()
            TranslationService.shared.translate(line) { zh in
                translated[i] = zh
                group.leave()
            }
        }
        group.notify(queue: .main) {
            var core = translated.compactMap { $0 }.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            if core.isEmpty { core = lines }
            let d = NewsDetail(title: zhTitle ?? item.title,
                               coreTitle: item.category == "人物" ? "核心内容" : "中文摘要",
                               core: Array(core.prefix(6)),
                               impact: self.impact(for: item),
                               note: "核心内容来自节目说明/摘要的机器翻译；影响为编辑判断，仅供参考。")
            self.cache[item.link] = d
            item.detail = d
            completion(d)
        }
    }

    private func coreLines(for item: NewsItem) -> [String] {
        let raw = item.summary
        let outline = outlineLines(from: raw)
        if !outline.isEmpty { return Array(outline.prefix(6)) }
        let cleaned = cleanSponsor(raw)
        let sentences = splitSentences(cleaned)
        var out: [String] = []
        var total = 0
        for s in sentences {
            let s2 = s.trimmingCharacters(in: .whitespacesAndNewlines)
            if s2.isEmpty { continue }
            if total + s2.count > 430, !out.isEmpty { break }
            out.append(s2)
            total += s2.count
            if out.count >= 2 { break }
        }
        if out.isEmpty {
            let fallback = String(cleaned.prefix(300)).trimmingCharacters(in: .whitespacesAndNewlines)
            out = fallback.isEmpty ? [item.title] : [fallback]
        }
        return out
    }

    private func outlineLines(from text: String) -> [String] {
        guard let r = text.range(of: "OUTLINE:", options: [.caseInsensitive]) else { return [] }
        var seg = String(text[r.upperBound...])
        if let end = seg.range(of: "PODCAST LINKS", options: [.caseInsensitive]) { seg = String(seg[..<end.lowerBound]) }
        let pattern = "\\(\\d{1,2}:\\d{2}(?::\\d{2})?\\)\\s*[–—\\-]\\s*([^()]+)"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return [] }
        let ns = seg as NSString
        var out: [String] = []
        for m in regex.matches(in: seg, options: [], range: NSRange(location: 0, length: ns.length)) {
            let t = ns.substring(with: m.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines)
            let low = t.lowercased()
            if t.isEmpty || low.contains("sponsor") || low == "introduction" { continue }
            out.append(t)
        }
        return out
    }

    private func cleanSponsor(_ s: String) -> String {
        var t = s
        if let r = t.range(of: "Thank you for listening", options: [.caseInsensitive]) { t = String(t[..<r.lowerBound]) }
        if let r = t.range(of: "Check out our sponsors", options: [.caseInsensitive]) { t = String(t[..<r.lowerBound]) }
        return t
    }

    private func splitSentences(_ s: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: "(?<=[.!?])\\s+") else { return [s] }
        let ns = s as NSString
        var out: [String] = []
        var start = 0
        for m in regex.matches(in: s, options: [], range: NSRange(location: 0, length: ns.length)) {
            let r = NSRange(location: start, length: m.range.location - start)
            if r.length > 0 { out.append(ns.substring(with: r)) }
            start = m.range.location + m.range.length
        }
        if start < ns.length { out.append(ns.substring(from: start)) }
        return out
    }

    private func impact(for item: NewsItem) -> String {
        let t = (item.title + " " + item.summary).lowercased()
        if t.contains("y combinator") || t.contains("yc ") || t.contains("startup") || t.contains("accelerator") || t.contains("funding") || t.contains("venture") {
            return "AI 正在缩短初创公司从 0 到 1 的周期；YC 等加速器押注 AI 原生创业公司，可能改变早期融资、人才流向和并购格局。"
        }
        if t.contains("claude code") || t.contains("claude") || t.contains("anthropic") || t.contains("ai agent") || t.contains("agent") {
            return "AI 编程正从“代码补全”走向 Agent 自主写代码；Claude Code 等工具会加剧开发者工具竞争，并改变软件工程岗位与协作方式。"
        }
        if t.contains("musk") || t.contains("spacex") || t.contains("tesla") || t.contains("xai") || t.contains("starlink") {
            return "马斯克的 AI、航天与电动车资产继续被资本市场捆绑定价；相关人事、合并与监管变化会影响 xAI、Tesla、SpaceX 的融资和人才预期。"
        }
        if t.contains("openai") || t.contains("gpt") || t.contains("voyager") {
            return "OpenAI 的产品与安全策略会直接影响 AI 应用层生态、开发者选型和行业竞争节奏。"
        }
        if t.contains("google") || t.contains("gemini") || t.contains("deepmind") {
            return "Google/DeepMind 的模型与治理动作会影响 Gemini 生态、企业 AI 采购以及模型安全标准。"
        }
        if t.contains("nvidia") || t.contains("chip") || t.contains("算力") || t.contains("gpu") {
            return "算力与芯片供给仍是 AI 竞争瓶颈；相关进展会影响云厂商成本、模型训练节奏和硬件投资。"
        }
        if t.contains("security") || t.contains("safety") || t.contains("监管") || t.contains("lawsuit") || t.contains("regulator") {
            return "AI 安全/监管议题升温，可能影响模型发布节奏、合规成本和企业采用速度。"
        }
        if t.contains("startup") || t.contains("y combinator") || t.contains("funding") || t.contains("investor") {
            return "AI 创业与融资仍在向头部集中；这会改变早期投资方向、人才流向和并购格局。"
        }
        return "该动态反映 AI 行业竞争、产品落地或监管环境变化，短期会影响相关公司、开发者与资本市场预期。"
    }
}

// MARK: - RSS / Atom 解析
final class RSSParser: NSObject, XMLParserDelegate {
    let source: String
    let category: String
    var items: [NewsItem] = []
    private var inItem = false
    private var current = ""
    private var title = ""
    private var link = ""
    private var date = ""
    private var summary = ""

    init(source: String, category: String) {
        self.source = source
        self.category = category
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        current = elementName.lowercased()
        if current == "item" || current == "entry" {
            inItem = true
            title = ""; link = ""; date = ""; summary = ""
        }
        if current == "link", let href = attributeDict["href"], !href.isEmpty {
            link = href
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard inItem else { return }
        switch current {
        case "title": title += string
        case "link": link += string
        case "pubdate", "dc:date", "published", "updated": date += string
        case "description", "summary", "content:encoded": summary += string
        default: break
        }
    }

    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
        guard inItem, let s = String(data: CDATABlock, encoding: .utf8) else { return }
        switch current {
        case "title": title += s
        case "link": link += s
        case "pubdate", "dc:date", "published", "updated": date += s
        case "description", "summary", "content:encoded": summary += s
        default: break
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        let name = elementName.lowercased()
        guard name == "item" || name == "entry" else { return }
        inItem = false
        let cleanTitle = cleanText(title)
        let cleanLink = link.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty, !cleanLink.isEmpty else { return }
        if items.count < 30 {
            items.append(NewsItem(title: cleanTitle, link: cleanLink, source: source, category: category,
                                  dateText: formatDate(date), date: parseDate(date), summary: cleanText(summary)))
        }
    }

    private func cleanText(_ s: String) -> String {
        var t = s.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
        t = t.replacingOccurrences(of: "&amp;", with: "&")
             .replacingOccurrences(of: "&quot;", with: "\"")
             .replacingOccurrences(of: "&#39;", with: "'")
             .replacingOccurrences(of: "&lt;", with: "<")
             .replacingOccurrences(of: "&gt;", with: ">")
             .replacingOccurrences(of: "&nbsp;", with: " ")
             .replacingOccurrences(of: "&#8217;", with: "’")
             .replacingOccurrences(of: "&#8216;", with: "‘")
             .replacingOccurrences(of: "&#8220;", with: "“")
             .replacingOccurrences(of: "&#8221;", with: "”")
        return t.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func parseDate(_ raw: String) -> Date? {
        let raw = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let formats = ["EEE, dd MMM yyyy HH:mm:ss Z", "EEE, dd MMM yyyy HH:mm:ss zzz", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd HH:mm:ss"]
        for f in formats {
            let df = DateFormatter()
            df.locale = Locale(identifier: "en_US_POSIX")
            df.dateFormat = f
            if let d = df.date(from: raw) { return d }
        }
        return nil
    }

    private func formatDate(_ raw: String) -> String {
        guard let d = parseDate(raw) else { return "" }
        let out = DateFormatter()
        out.locale = Locale(identifier: "zh_CN")
        out.dateFormat = "MM-dd HH:mm"
        out.timeZone = .current
        return out.string(from: d)
    }
}

final class AINewsFeed {
    struct Source {
        let name: String
        let url: String
        let category: String
        let filterAI: Bool
    }

    var onItems: (([NewsItem], Bool) -> Void)?
    private var busy = false
    private let sources: [Source] = [
        Source(name: "OpenAI", url: "https://openai.com/news/rss.xml", category: "大厂", filterAI: false),
        Source(name: "Claude", url: "https://claude.com/blog/rss.xml", category: "大厂", filterAI: false),
        Source(name: "Google DeepMind", url: "https://deepmind.google/blog/rss.xml", category: "大厂", filterAI: false),
        Source(name: "NVIDIA", url: "https://blogs.nvidia.com/feed/", category: "大厂", filterAI: true),
        Source(name: "Lex Fridman", url: "https://lexfridman.com/feed/podcast/", category: "人物", filterAI: true),
        Source(name: "All-In", url: "https://allinchamathjason.libsyn.com/rss", category: "人物", filterAI: true),
        Source(name: "Hard Fork", url: "https://feeds.simplecast.com/l2i9YnTd", category: "人物", filterAI: true),
        Source(name: "Latent Space", url: "https://www.latent.space/feed", category: "人物", filterAI: true),
        Source(name: "TechCrunch AI", url: "https://techcrunch.com/category/artificial-intelligence/feed/", category: "硅谷", filterAI: false),
        Source(name: "The Verge AI", url: "https://www.theverge.com/rss/ai-artificial-intelligence/index.xml", category: "硅谷", filterAI: false),
        Source(name: "TechCrunch Musk", url: "https://techcrunch.com/tag/elon-musk/feed/", category: "人物", filterAI: false)
    ]

    private let aiKeys = ["AI", "人工智能", "大模型", "模型", "GPT", "OpenAI", "Anthropic", "Claude", "Gemini", "DeepMind", "Google", "谷歌", "NVIDIA", "英伟达", "算力", "芯片", "机器人", "Agent", "LLM", "Musk", "马斯克", "Altman", "奥尔特曼", "Hassabis", "Amodei", "Zuckerberg", "Bezos", "Nadella", "Pichai", "Huang", "xAI", "Tesla", "自动驾驶", "具身", "多模态", "访谈", "interview", "Silicon Valley", "硅谷"]

    func fetch() {
        guard !busy else { return }
        busy = true
        let group = DispatchGroup()
        let lock = NSLock()
        var all: [NewsItem] = []
        for src in sources {
            guard let url = URL(string: src.url) else { continue }
            group.enter()
            var req = URLRequest(url: url)
            req.timeoutInterval = 18
            req.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
            URLSession.shared.dataTask(with: req) { [weak self] data, _, _ in
                defer { group.leave() }
                guard let self = self, let data = data else { return }
                let p = RSSParser(source: src.name, category: src.category)
                let xp = XMLParser(data: data)
                xp.delegate = p
                xp.parse()
                var items = Array(p.items.prefix(20))
                if src.filterAI {
                    items = items.filter { item in
                        let text = item.title + " " + item.summary
                        return self.aiKeys.contains { text.localizedCaseInsensitiveContains($0) }
                    }
                }
                lock.lock()
                all.append(contentsOf: items)
                lock.unlock()
            }.resume()
        }
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.busy = false
            var seen = Set<String>()
            var unique: [NewsItem] = []
            for it in all {
                // 近似去重：同一期节目/同一篇稿被两个源收录时只留一条
                let key = String(it.title.lowercased().filter { $0.isLetter || $0.isNumber }.prefix(42))
                if seen.contains(key) { continue }
                seen.insert(key)
                unique.append(it)
            }
            unique.sort { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
            self.onItems?(unique, !unique.isEmpty)
        }
    }
}


// MARK: - 宏观数据：非农 + 美联储
struct NFPData {
    let actual: String
    let month: String
    let expected: String
    let previous: String
    let nextRelease: String
    let nextReleaseDate: Date?
    let source: String
    let biasRisk: String
    let biasUSD: String
    let reason: String
}

struct FedData {
    let range: String
    let action: String
    let date: String
    let source: String
    let biasRisk: String
    let biasUSD: String
    let reason: String
    let nextMeeting: String
    let nextMeetingDate: Date?
}

final class MacroFeed {
    var onData: ((NFPData?, FedData?) -> Void)?
    private var busy = false
    private var lastNFP: NFPData?
    private var lastFed: FedData?
    private let session = URLSession(configuration: .ephemeral)

    func fetch() {
        guard !busy else { return }
        busy = true
        let group = DispatchGroup()
        var nfp: NFPData?
        var fed: FedData?
        let lock = NSLock()

        group.enter()
        fetchNFP { data in
            lock.lock(); nfp = data; lock.unlock()
            group.leave()
        }
        group.enter()
        fetchFed { data in
            lock.lock(); fed = data; lock.unlock()
            group.leave()
        }
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.busy = false
            if let nfp = nfp { self.lastNFP = nfp }
            if let fed = fed { self.lastFed = fed }
            self.onData?(self.lastNFP, self.lastFed)
        }
    }

    private func request(_ url: String, completion: @escaping (Data?) -> Void) {
        guard let u = URL(string: url) else { completion(nil); return }
        var req = URLRequest(url: u)
        req.timeoutInterval = 22
        req.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        session.dataTask(with: req) { data, _, _ in completion(data) }.resume()
    }

    private func text(_ data: Data?) -> String {
        guard let data = data, let s = String(data: data, encoding: .utf8) else { return "" }
        var t = s.replacingOccurrences(of: "(?is)<script[^>]*>.*?</script>", with: " ", options: [.regularExpression])
        t = t.replacingOccurrences(of: "(?is)<style[^>]*>.*?</style>", with: " ", options: [.regularExpression])
        t = t.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
        t = t.replacingOccurrences(of: "&amp;", with: "&")
             .replacingOccurrences(of: "&#39;", with: "'")
             .replacingOccurrences(of: "&quot;", with: "\"")
             .replacingOccurrences(of: "&nbsp;", with: " ")
             .replacingOccurrences(of: "&mdash;", with: "—")
        return t.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func monthCN(_ s: String) -> String {
        let map = ["january": "1月", "february": "2月", "march": "3月", "april": "4月", "may": "5月", "june": "6月", "july": "7月", "august": "8月", "september": "9月", "october": "10月", "november": "11月", "december": "12月", "jan": "1月", "feb": "2月", "mar": "3月", "apr": "4月", "jun": "6月", "jul": "7月", "aug": "8月", "sep": "9月", "sept": "9月", "oct": "10月", "nov": "11月", "dec": "12月"]
        return map[s.lowercased()] ?? s
    }

    private func monthNum(_ s: String) -> Int? {
        let map = ["january": 1, "february": 2, "march": 3, "april": 4, "may": 5, "june": 6, "july": 7, "august": 8, "september": 9, "october": 10, "november": 11, "december": 12, "jan": 1, "feb": 2, "mar": 3, "apr": 4, "jun": 6, "jul": 7, "aug": 8, "sep": 9, "sept": 9, "oct": 10, "nov": 11, "dec": 12]
        return map[s.lowercased()]
    }

    private func parseK(_ s: String) -> Double? {
        let t = s.replacingOccurrences(of: "K", with: "").replacingOccurrences(of: "+", with: "").replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces)
        return Double(t)
    }

    private func beijing(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.timeZone = TimeZone(identifier: "Asia/Shanghai")
        f.dateFormat = "M月d日 HH:mm"
        return f.string(from: d)
    }

    // 非农：FXStreet NFP 页面（数据来自 BLS 发布）
    private func fetchNFP(completion: @escaping (NFPData?) -> Void) {
        request("https://www.fxstreet.com/macroeconomics/economic-indicator/nfp") { [weak self] data in
            guard let self = self else { completion(nil); return }
            let t = self.text(data)
            var actual = "", month = "", expected = "", previous = ""
            var nextText = "", nextDate: Date?
            if let r = t.range(of: #"US Nonfarm Payrolls (rise|increase|decline|decrease|drop|fall|climb|jump) by ([+-]?\d+(?:\.\d+)?K) in (\w+) vs\.? ([+-]?\d+(?:\.\d+)?K) expected"#, options: [.regularExpression, .caseInsensitive]) {
                let m = String(t[r])
                if let re = try? NSRegularExpression(pattern: #"US Nonfarm Payrolls (rise|increase|decline|decrease|drop|fall|climb|jump) by ([+-]?\d+(?:\.\d+)?K) in (\w+) vs\.? ([+-]?\d+(?:\.\d+)?K) expected"#, options: [.caseInsensitive]),
                   let match = re.firstMatch(in: m, options: [], range: NSRange(location: 0, length: (m as NSString).length)) {
                    let ns = m as NSString
                    let verb = ns.substring(with: match.range(at: 1)).lowercased()
                    let num = ns.substring(with: match.range(at: 2))
                    let mo = ns.substring(with: match.range(at: 3))
                    let exp = ns.substring(with: match.range(at: 4))
                    let down = ["decline", "decrease", "drop", "fall"].contains(verb)
                    let unsigned = num.replacingOccurrences(of: "-", with: "").replacingOccurrences(of: "+", with: "")
                    actual = (down ? "-" : "+") + unsigned
                    month = self.monthCN(mo)
                    expected = exp
                }
            }
            if let r = t.range(of: #"(\d+(?:\.\d+)?K) (increase|rise|decline|drop|decrease|fall) recorded in (\w+)"#, options: [.regularExpression, .caseInsensitive]) {
                let m = String(t[r])
                if let re = try? NSRegularExpression(pattern: #"(\d+(?:\.\d+)?K) (increase|rise|decline|drop|decrease|fall) recorded in (\w+)"#, options: [.caseInsensitive]),
                   let match = re.firstMatch(in: m, options: [], range: NSRange(location: 0, length: (m as NSString).length)) {
                    let ns = m as NSString
                    let num = ns.substring(with: match.range(at: 1))
                    let verb = ns.substring(with: match.range(at: 2)).lowercased()
                    let mo = ns.substring(with: match.range(at: 3))
                    let down = ["decline", "drop", "decrease", "fall"].contains(verb)
                    previous = (down ? "-" : "+") + num
                    if month.isEmpty { month = self.monthCN(mo) }
                }
            }
            // 下次公布：Jan 8, 13:30 UTC+00:00
            if let r = t.range(of: #"Next Release\s+(\w+ \d{1,2}),?\s+(\d{1,2}):(\d{2})\s+UTC([+-])(\d{1,2})(?::?(\d{2}))?"#, options: [.regularExpression, .caseInsensitive]) {
                let m = String(t[r])
                if let re = try? NSRegularExpression(pattern: #"Next Release\s+(\w+ \d{1,2}),?\s+(\d{1,2}):(\d{2})\s+UTC([+-])(\d{1,2})(?::?(\d{2}))?"#, options: [.caseInsensitive]),
                   let match = re.firstMatch(in: m, options: [], range: NSRange(location: 0, length: (m as NSString).length)) {
                    let ns = m as NSString
                    let datePart = ns.substring(with: match.range(at: 1))
                    let parts = datePart.split(separator: " ")
                    if parts.count == 2, let day = Int(parts[1]), let mo = self.monthNum(String(parts[0])) {
                        let hour = Int(ns.substring(with: match.range(at: 2))) ?? 0
                        let minute = Int(ns.substring(with: match.range(at: 3))) ?? 0
                        let sign = ns.substring(with: match.range(at: 4)) == "-" ? -1 : 1
                        let oh = Int(ns.substring(with: match.range(at: 5))) ?? 0
                        let om = Int(ns.substring(with: match.range(at: 6))) ?? 0
                        let offset = sign * (oh * 3600 + om * 60)
                        var comps = DateComponents()
                        comps.timeZone = TimeZone(secondsFromGMT: offset)
                        comps.year = Calendar.current.component(.year, from: Date())
                        comps.month = mo; comps.day = day; comps.hour = hour; comps.minute = minute
                        let cal = Calendar(identifier: .gregorian)
                        if var d = cal.date(from: comps) {
                            if d < Date().addingTimeInterval(-86400) {
                                comps.year = (comps.year ?? 2026) + 1
                                d = cal.date(from: comps) ?? d
                            }
                            nextDate = d
                            nextText = self.beijing(d)
                        }
                    }
                }
            }
            guard !actual.isEmpty || !previous.isEmpty else { completion(nil); return }
            // 利多利空：非农 vs 预期
            var biasRisk = "中性", biasUSD = "中性"
            var reason = "非农与预期接近，市场反应可能有限。"
            if let a = self.parseK(actual), let e = self.parseK(expected) {
                if a > e {
                    biasRisk = "利空"; biasUSD = "利多"
                    reason = "非农强于预期，降息预期降温，对 BTC/黄金/成长股偏空，美元偏多。"
                } else if a < e {
                    biasRisk = "利多"; biasUSD = "利空"
                    reason = "非农弱于预期，降息/宽松预期升温，对 BTC/黄金/成长股偏多，美元偏空。"
                }
            }
            completion(NFPData(actual: actual, month: month, expected: expected, previous: previous,
                               nextRelease: nextText, nextReleaseDate: nextDate, source: "FXStreet / BLS",
                               biasRisk: biasRisk, biasUSD: biasUSD, reason: reason))
        }
    }

    // 美联储：最新 FOMC statement + 下一次 FOMC 会议
    private func fetchFed(completion: @escaping (FedData?) -> Void) {
        request("https://www.federalreserve.gov/feeds/press_all.xml") { [weak self] data in
            guard let self = self, let data = data, let xml = String(data: data, encoding: .utf8) else { completion(nil); return }
            let items = xml.components(separatedBy: "<item>").dropFirst()
            var link = ""
            for it in items where it.range(of: "FOMC statement", options: .caseInsensitive) != nil {
                if let r = it.range(of: #"<link><!\[CDATA\[(.*?)\]\]></link>"#, options: .regularExpression) {
                    link = String(it[r]).replacingOccurrences(of: "<link><![CDATA[", with: "").replacingOccurrences(of: "]]></link>", with: "")
                } else if let r = it.range(of: #"<link>(.*?)</link>"#, options: .regularExpression) {
                    link = String(it[r]).replacingOccurrences(of: "<link>", with: "").replacingOccurrences(of: "</link>", with: "")
                }
                if !link.isEmpty { break }
            }
            guard !link.isEmpty else { completion(nil); return }
            let date = self.fedDate(from: link)
            self.request(link) { [weak self] html in
                guard let self = self else { completion(nil); return }
                let t = self.text(html)
                var low = 0.0, high = 0.0
                if let r = t.range(of: #"target range for the federal funds rate.*?to ([0-9\-/ ]+?) to ([0-9\-/ ]+?) percent"#, options: [.regularExpression, .caseInsensitive]) {
                    let m = String(t[r])
                    if let re = try? NSRegularExpression(pattern: #"target range for the federal funds rate.*?to ([0-9\-/ ]+?) to ([0-9\-/ ]+?) percent"#, options: [.caseInsensitive]),
                       let match = re.firstMatch(in: m, options: [], range: NSRange(location: 0, length: (m as NSString).length)) {
                        let ns = m as NSString
                        low = self.rateValue(ns.substring(with: match.range(at: 1)))
                        high = self.rateValue(ns.substring(with: match.range(at: 2)))
                    }
                }
                let lowT = t.lowercased()
                var action = "维持利率"
                var bp = 0
                var biasRisk = "中性", biasUSD = "中性"
                var reason = "美联储维持利率不变，市场影响取决于声明措辞与点阵图。"
                if lowT.contains("decided to raise") {
                    action = "加息"; bp = self.bpValue(t)
                    biasRisk = "利空"; biasUSD = "利多"
                    reason = "美联储加息，利率更高更久，对 BTC/黄金/成长股偏空，美元偏多。"
                } else if lowT.contains("decided to lower") {
                    action = "降息"; bp = self.bpValue(t)
                    biasRisk = "利多"; biasUSD = "利空"
                    reason = "美联储降息，流动性预期改善，对 BTC/黄金/成长股偏多，美元偏空。"
                } else if lowT.contains("decided to maintain") || lowT.contains("decided to hold") {
                    action = "维持利率"
                }
                if low > 0, high > 0 {
                    let range = String(format: "%.2f%%–%.2f%%", low, high)
                    let act = bp > 0 ? "\(action) \(bp)bp" : action
                    self.fetchNextFOMC { nextDate, nextText in
                        completion(FedData(range: range, action: act, date: date, source: "Federal Reserve",
                                           biasRisk: biasRisk, biasUSD: biasUSD, reason: reason,
                                           nextMeeting: nextText, nextMeetingDate: nextDate))
                    }
                } else {
                    completion(nil)
                }
            }
        }
    }

    private func fetchNextFOMC(completion: @escaping (Date?, String) -> Void) {
        request("https://www.federalreserve.gov/monetarypolicy/fomccalendars.htm") { [weak self] data in
            guard let self = self else { completion(nil, ""); return }
            let t = self.text(data)
            let now = Date()
            let currentYear = Calendar.current.component(.year, from: now)
            var best: Date?
            var bestText = ""
            for year in [currentYear, currentYear + 1, currentYear + 2] {
                guard let r = t.range(of: "\(year) FOMC Meetings") else { continue }
                var seg = String(t[r.upperBound...])
                if let next = seg.range(of: "FOMC Meetings") { seg = String(seg[..<next.lowerBound]) }
                let pattern = #"(January|February|March|April|May|June|July|August|September|October|November|December)\s+(\d{1,2})-(\d{1,2})"#
                guard let re = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { continue }
                let ns = seg as NSString
                for m in re.matches(in: seg, options: [], range: NSRange(location: 0, length: ns.length)) {
                    let mo = self.monthNum(ns.substring(with: m.range(at: 1))) ?? 1
                    let endDay = Int(ns.substring(with: m.range(at: 3))) ?? 1
                    var comps = DateComponents()
                    comps.timeZone = TimeZone(identifier: "America/New_York")
                    comps.year = year; comps.month = mo; comps.day = endDay; comps.hour = 14; comps.minute = 0
                    let cal = Calendar(identifier: .gregorian)
                    var calNY = cal
                    calNY.timeZone = TimeZone(identifier: "America/New_York")!
                    if let d = calNY.date(from: comps), d > now {
                        if best == nil || d < best! {
                            best = d
                            bestText = self.beijing(d)
                        }
                    }
                }
                if best != nil { break }
            }
            completion(best, bestText)
        }
    }

    private func rateValue(_ s: String) -> Double {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.contains("-") {
            let parts = t.split(separator: "-")
            if parts.count == 2, let whole = Double(parts[0]) {
                let frac = parts[1].split(separator: "/")
                if frac.count == 2, let n = Double(frac[0]), let d = Double(frac[1]), d != 0 {
                    return whole + n / d
                }
            }
        }
        if t.contains("/") {
            let p = t.split(separator: "/")
            if p.count == 2, let n = Double(p[0]), let d = Double(p[1]), d != 0 { return n / d }
        }
        return Double(t) ?? 0
    }

    private func bpValue(_ t: String) -> Int {
        if let r = t.range(of: #"by ([0-9]+(?:/[0-9]+)?) percentage point"#, options: [.regularExpression, .caseInsensitive]) {
            let m = String(t[r])
            if let re = try? NSRegularExpression(pattern: #"by ([0-9]+(?:/[0-9]+)?) percentage point"#, options: [.caseInsensitive]),
               let match = re.firstMatch(in: m, options: [], range: NSRange(location: 0, length: (m as NSString).length)) {
                let s = (m as NSString).substring(with: match.range(at: 1))
                let p = s.split(separator: "/")
                if p.count == 2, let n = Double(p[0]), let d = Double(p[1]), d != 0 {
                    return Int((n / d * 100).rounded())
                }
                if let v = Double(s) { return Int(v * 100) }
            }
        }
        return 0
    }

    private func fedDate(from link: String) -> String {
        if let r = link.range(of: #"monetary(\d{4})(\d{2})(\d{2})"#, options: .regularExpression) {
            let m = String(link[r])
            let num = m.replacingOccurrences(of: "monetary", with: "")
            if num.count >= 8 {
                let mo = num.dropFirst(4).prefix(2), d = num.dropFirst(6).prefix(2)
                return "\(Int(mo) ?? 0)月\(Int(d) ?? 0)日"
            }
        }
        return ""
    }
}

// MARK: - 宏观卡片视图
final class MacroCardView: NSView {
    let iconView = NSImageView()
    let titleLabel = NSTextField(labelWithString: "")
    let biasLabel = NSTextField(labelWithString: "")
    let valueLabel = NSTextField(labelWithString: "—")
    let subLabel = NSTextField(labelWithString: "")
    let reasonLabel = NSTextField(labelWithString: "")
    let detailLabel = NSTextField(labelWithString: "")
    let color: NSColor

    init(frame: NSRect, title: String, icon: String, color: NSColor) {
        self.color = color
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.06).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.12).cgColor

        iconView.image = NSImage(systemSymbolName: icon, accessibilityDescription: title)
        iconView.contentTintColor = color
        iconView.imageScaling = .scaleProportionallyDown
        addSubview(iconView)

        titleLabel.stringValue = title
        titleLabel.font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        titleLabel.textColor = .secondaryLabelColor
        addSubview(titleLabel)

        biasLabel.font = NSFont.systemFont(ofSize: 10, weight: .semibold)
        biasLabel.alignment = .right
        addSubview(biasLabel)

        valueLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 28, weight: .bold)
        valueLabel.textColor = .labelColor
        valueLabel.lineBreakMode = .byTruncatingTail
        addSubview(valueLabel)

        subLabel.font = NSFont.systemFont(ofSize: 10.5, weight: .medium)
        subLabel.textColor = .labelColor
        subLabel.lineBreakMode = .byTruncatingTail
        addSubview(subLabel)

        reasonLabel.font = NSFont.systemFont(ofSize: 9.5)
        reasonLabel.textColor = NSColor.white.withAlphaComponent(0.62)
        reasonLabel.lineBreakMode = .byTruncatingTail
        addSubview(reasonLabel)

        detailLabel.font = NSFont.systemFont(ofSize: 9)
        detailLabel.textColor = NSColor.white.withAlphaComponent(0.4)
        detailLabel.lineBreakMode = .byTruncatingTail
        addSubview(detailLabel)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        iconView.frame = NSRect(x: 14, y: bounds.height - 30, width: 18, height: 18)
        titleLabel.frame = NSRect(x: 38, y: bounds.height - 28, width: 130, height: 16)
        biasLabel.frame = NSRect(x: 170, y: bounds.height - 28, width: bounds.width - 184, height: 16)
        valueLabel.frame = NSRect(x: 14, y: bounds.height - 78, width: bounds.width - 28, height: 38)
        subLabel.frame = NSRect(x: 14, y: bounds.height - 99, width: bounds.width - 28, height: 16)
        reasonLabel.frame = NSRect(x: 14, y: bounds.height - 118, width: bounds.width - 28, height: 14)
        detailLabel.frame = NSRect(x: 14, y: 7, width: bounds.width - 28, height: 13)
    }

    func update(value: String, valueColor: NSColor, sub: String, bias: String, biasRisk: String, reason: String, detail: String) {
        valueLabel.stringValue = value
        valueLabel.textColor = valueColor
        subLabel.stringValue = sub
        biasLabel.stringValue = bias
        biasLabel.textColor = biasRisk == "利多" ? Daisy.success : (biasRisk == "利空" ? Daisy.danger : .secondaryLabelColor)
        reasonLabel.stringValue = reason
        detailLabel.stringValue = detail
    }
}

// MARK: - 宏观日历（CPI / PCE / 失业率 / GDP / 10Y / DXY）
struct MacroEventItem {
    let id: String
    let name: String
    let date: Date
    let dateText: String
    let detail: String
}

struct MacroIndicatorItem {
    let name: String
    let value: String
    let sub: String
    let impact: String
    let bias: String
}

struct MacroCalendarData {
    let indicators: [MacroIndicatorItem]
    let events: [MacroEventItem]
}

final class MacroCalendarFeed {
    var onData: ((MacroCalendarData?) -> Void)?
    private var busy = false
    private var lastData: MacroCalendarData?
    private let session = URLSession(configuration: .ephemeral)

    func fetch() {
        guard !busy else { return }
        busy = true
        let urls: [(String, String)] = [
            ("cpi", "https://tradingeconomics.com/united-states/consumer-price-index-cpi"),
            ("un", "https://tradingeconomics.com/united-states/unemployment-rate"),
            ("pce", "https://tradingeconomics.com/united-states/core-pce-price-index"),
            ("gdp", "https://tradingeconomics.com/united-states/gdp"),
            ("y10", "https://tradingeconomics.com/united-states/government-bond-yield"),
            ("dxy", "https://tradingeconomics.com/united-states/currency")
        ]
        let group = DispatchGroup()
        var pages: [String: String] = [:]
        let lock = NSLock()
        for (key, url) in urls {
            group.enter()
            request(url) { data in
                let t = Self.text(data)
                lock.lock(); pages[key] = t; lock.unlock()
                group.leave()
            }
        }
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.busy = false
            let fresh = self.build(pages)
            let merged = self.merge(fresh)
            if let merged = merged { self.lastData = merged }
            self.onData?(merged)
        }
    }

    private func request(_ url: String, completion: @escaping (Data?) -> Void) {
        guard let u = URL(string: url) else { completion(nil); return }
        var req = URLRequest(url: u)
        req.timeoutInterval = 22
        req.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        session.dataTask(with: req) { data, _, _ in completion(data) }.resume()
    }

    private static func text(_ data: Data?) -> String {
        guard let data = data, let s = String(data: data, encoding: .utf8) else { return "" }
        var t = s.replacingOccurrences(of: "(?is)<script[^>]*>.*?</script>", with: " ", options: [.regularExpression])
        t = t.replacingOccurrences(of: "(?is)<style[^>]*>.*?</style>", with: " ", options: [.regularExpression])
        t = t.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
        t = t.replacingOccurrences(of: "&amp;", with: "&")
             .replacingOccurrences(of: "&#39;", with: "'")
             .replacingOccurrences(of: "&quot;", with: "\"")
             .replacingOccurrences(of: "&nbsp;", with: " ")
             .replacingOccurrences(of: "&mdash;", with: "—")
        return t.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func captures(_ pattern: String, _ text: String) -> [[String]] {
        guard let re = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return [] }
        let ns = text as NSString
        return re.matches(in: text, options: [], range: NSRange(location: 0, length: ns.length)).map { m in
            (0..<m.numberOfRanges).map { i in
                let r = m.range(at: i)
                return r.location == NSNotFound ? "" : ns.substring(with: r)
            }
        }
    }

    private func date(_ d: String, _ tm: String) -> Date? {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "GMT")
        f.dateFormat = "yyyy-MM-dd h:mm a"
        return f.date(from: d + " " + tm)
    }

    private func beijing(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.timeZone = TimeZone(identifier: "Asia/Shanghai")
        f.dateFormat = "M月d日 HH:mm"
        return f.string(from: d)
    }

    private func monthCN(_ s: String) -> String {
        let map = ["jan": "1月", "january": "1月", "feb": "2月", "february": "2月", "mar": "3月", "march": "3月", "apr": "4月", "april": "4月", "may": "5月", "jun": "6月", "june": "6月", "jul": "7月", "july": "7月", "aug": "8月", "august": "8月", "sep": "9月", "september": "9月", "oct": "10月", "october": "10月", "nov": "11月", "november": "11月", "dec": "12月", "december": "12月"]
        return map[s.lowercased()] ?? s
    }

    private func merge(_ fresh: MacroCalendarData?) -> MacroCalendarData? {
        guard let fresh = fresh else { return lastData }
        guard let old = lastData else { return fresh }
        let order = ["CPI", "失业率", "核心 PCE", "GDP", "10Y 美债", "美元指数"]
        var indicators: [MacroIndicatorItem] = []
        for name in order {
            if let item = fresh.indicators.first(where: { $0.name == name }) ?? old.indicators.first(where: { $0.name == name }) {
                indicators.append(item)
            }
        }
        for item in fresh.indicators where !indicators.contains(where: { $0.name == item.name }) {
            indicators.append(item)
        }

        var events = fresh.events
        let now = Date()
        let freshIDs = Set(events.map { $0.id })
        let freshPrefixes = Set(events.compactMap { $0.id.split(separator: "-").first.map(String.init) })
        for oldEvent in old.events where oldEvent.date > now && !freshIDs.contains(oldEvent.id) {
            let prefix = oldEvent.id.split(separator: "-").first.map(String.init) ?? oldEvent.id
            if !freshPrefixes.contains(prefix) { events.append(oldEvent) }
        }
        events.sort { lhs, rhs in
            if lhs.date != rhs.date { return lhs.date < rhs.date }
            return lhs.id < rhs.id
        }
        return MacroCalendarData(indicators: indicators, events: events)
    }

    private func num(_ s: String) -> Double? {
        Double(s.replacingOccurrences(of: "%", with: "").replacingOccurrences(of: "K", with: "").replacingOccurrences(of: "+", with: "").trimmingCharacters(in: .whitespaces))
    }

    private func direction(_ actual: Double?, _ expected: Double?, _ previous: Double?, higherBearish: Bool, hot: String, cold: String) -> (String, String) {
        guard let a = actual else { return ("数据不足，暂不判断", "中性") }
        if let e = expected, abs(a - e) > 0.0001 {
            if a > e { return (hot, higherBearish ? "偏空" : "偏多") }
            return (cold, higherBearish ? "偏多" : "偏空")
        }
        if let p = previous, abs(a - p) > 0.0001 {
            if a > p { return (hot, higherBearish ? "偏空" : "偏多") }
            return (cold, higherBearish ? "偏多" : "偏空")
        }
        return ("与前值/预期持平：影响中性", "中性")
    }

    private func build(_ pages: [String: String]) -> MacroCalendarData? {
        let now = Date()
        var indicators: [MacroIndicatorItem] = []
        var events: [MacroEventItem] = []
        var got = false

        if let t = pages["cpi"], !t.isEmpty {
            let rows = captures(#"(\d{4}-\d{2}-\d{2}) (\d{1,2}:\d{2} [AP]M) CPI (\w{3}) ((?:[0-9.%-]+ ?){1,4})"#, t)
            var past: [String]?; var next: [String]?
            for r in rows {
                guard let d = date(r[1], r[2]) else { continue }
                let vals = r[4].split(separator: " ").map(String.init)
                if d <= now { past = [r[1], r[2], r[3]] + vals }
                else if next == nil { next = [r[1], r[2], r[3]] + vals }
            }
            if let p = past, p.count >= 4 {
                let actual = p[3]; let prev = p.count > 4 ? p[4] : "—"; let exp = p.count > 5 ? p[5] : "—"
                let (imp, bias) = direction(num(actual), num(exp), num(prev), higherBearish: true,
                    hot: "高于预期 \(exp)：通胀偏热 → 降息预期降温，BTC/黄金偏空、美元偏多",
                    cold: "低于预期 \(exp)：通胀降温 → 降息预期升温，BTC/黄金偏多、美元偏空")
                indicators.append(MacroIndicatorItem(name: "CPI", value: actual, sub: "\(monthCN(p[2])) · 前值 \(prev) · 预期 \(exp)", impact: imp, bias: bias))
                got = true
            }
            if let n = next, let d = date(n[0], n[1]) {
                let prev = n.count > 3 ? n[3] : "—"
                let exp = n.count > 4 ? n[4] : "—"
                events.append(MacroEventItem(id: "cpi-\(n[0])", name: "CPI", date: d, dateText: beijing(d), detail: "\(monthCN(n[2])) · 前值 \(prev) · 预期 \(exp) · 高于预期→偏空；低于→偏多"))
            }
        }

        if let t = pages["un"], !t.isEmpty {
            let rows = captures(#"(\d{4}-\d{2}-\d{2}) (\d{1,2}:\d{2} [AP]M) Unemployment Rate (\w{3}) ((?:[0-9.%-]+ ?){1,4})"#, t)
            var past: [String]?; var next: [String]?
            for r in rows {
                guard let d = date(r[1], r[2]) else { continue }
                let vals = r[4].split(separator: " ").map(String.init)
                if d <= now { past = [r[1], r[2], r[3]] + vals }
                else if next == nil { next = [r[1], r[2], r[3]] + vals }
            }
            if let p = past, p.count >= 4 {
                let actual = p[3]; let prev = p.count > 4 ? p[4] : "—"; let exp = p.count > 5 ? p[5] : "—"
                let (imp, bias) = direction(num(actual), num(exp), num(prev), higherBearish: false,
                    hot: "高于预期 \(exp)：就业转弱 → 降息预期升温，BTC/黄金偏多、美元偏空",
                    cold: "低于预期 \(exp)：就业偏强 → 降息预期降温，BTC/黄金偏空、美元偏多")
                indicators.append(MacroIndicatorItem(name: "失业率", value: actual, sub: "\(monthCN(p[2])) · 前值 \(prev) · 预期 \(exp)", impact: imp, bias: bias))
                got = true
            }
            if let n = next, let d = date(n[0], n[1]) {
                let prev = n.count > 3 ? n[3] : "—"
                let exp = n.count > 4 ? n[4] : "—"
                events.append(MacroEventItem(id: "un-\(n[0])", name: "失业率", date: d, dateText: beijing(d), detail: "\(monthCN(n[2])) · 前值 \(prev) · 预期 \(exp) · 高于预期→偏多；低于→偏空"))
            }
        }

        if let t = pages["pce"], !t.isEmpty, let m = captures(#"Core PCE Price Index ([\d.]+) ([\d.]+) points (\w{3} \d{4})"#, t).first, m.count >= 4 {
            let yoy = captures(#"Core PCE Price Index YoY ([\d.]+) ([\d.]+) percent"#, t).first
            let yoyA = yoy?[1] ?? ""; let yoyP = yoy?[2] ?? ""
            let (imp, bias) = direction(num(yoyA), nil, num(yoyP), higherBearish: true,
                hot: "同比 \(yoyA)% 高于前值 \(yoyP)%：通胀黏性 → 降息推迟，BTC/黄金偏空、美元偏多",
                cold: "同比 \(yoyA)% 低于前值 \(yoyP)%：通胀回落 → 降息预期升温，BTC/黄金偏多、美元偏空")
            let sub = yoy != nil ? "\(monthCN(m[3].split(separator: " ").first.map(String.init) ?? "")) · 同比 \(yoyA)%（前值 \(yoyP)%）" : "\(monthCN(m[3].split(separator: " ").first.map(String.init) ?? "")) · 前值 \(m[2])"
            indicators.append(MacroIndicatorItem(name: "核心 PCE", value: m[1], sub: sub, impact: imp, bias: bias))
            got = true
        }
        if let t = pages["gdp"], !t.isEmpty, let m = captures(#"GDP Growth Rate ([\d.]+) ([\d.]+) percent (\w{3} \d{4})"#, t).first, m.count >= 4 {
            let a = num(m[1]) ?? 0; let p = num(m[2]) ?? 0
            let (imp, bias): (String, String)
            if a > p { (imp, bias) = ("\(m[1])% 高于前值 \(m[2])%：增长强 → 风险偏好支撑，但降息预期降温（方向拉扯）", "中性") }
            else if a < p { (imp, bias) = ("\(m[1])% 低于前值 \(m[2])%：增长放缓 → 降息预期升温，但风险偏好承压（方向拉扯）", "中性") }
            else { (imp, bias) = ("与前值持平：影响中性", "中性") }
            indicators.append(MacroIndicatorItem(name: "GDP", value: m[1] + "%", sub: "\(monthCN(m[3].split(separator: " ").first.map(String.init) ?? "")) · 前值 \(m[2])%", impact: imp, bias: bias))
            got = true
        }
        if let t = pages["y10"], !t.isEmpty {
            let val = captures(#"Actual ([\d.]+) Daily Change"#, t).first?[1] ?? ""
            let prev = captures(#"Actual Previous Highest Lowest Dates Unit Frequency ([\d.]+) ([\d.]+)"#, t).first?[2] ?? ""
            if !val.isEmpty {
                let a = num(val) ?? 0
                let (imp, bias): (String, String)
                if a >= 4.5 { (imp, bias) = ("\(val)%（≥4.5%）高位：折现压力，BTC/黄金偏空、美元/美债偏多", "偏空") }
                else if a > (num(prev) ?? 0) { (imp, bias) = ("较前值 \(prev)% 上行：利率压力上升，BTC/黄金偏空", "偏空") }
                else if a < (num(prev) ?? 0) { (imp, bias) = ("较前值 \(prev)% 回落：利率压力缓解，BTC/黄金偏多", "偏多") }
                else { (imp, bias) = ("与前值持平：影响中性", "中性") }
                indicators.append(MacroIndicatorItem(name: "10Y 美债", value: val + "%", sub: prev.isEmpty ? "前值 —" : "前值 \(prev)%", impact: imp, bias: bias))
                got = true
            }
        }
        if let t = pages["dxy"], !t.isEmpty {
            let m = captures(#"Actual Previous Highest Lowest Dates Unit Frequency ([\d.]+) ([\d.]+)"#, t).first
            if let m = m, m.count >= 3 {
                let a = num(m[1]) ?? 0; let p = num(m[2]) ?? 0
                let (imp, bias): (String, String)
                if a > p { (imp, bias) = ("\(m[1]) 高于前值 \(m[2])：美元走强 → BTC/黄金承压、美元/美债偏多", "偏空") }
                else if a < p { (imp, bias) = ("\(m[1]) 低于前值 \(m[2])：美元走弱 → BTC/黄金偏多", "偏多") }
                else { (imp, bias) = ("与前值持平：影响中性", "中性") }
                indicators.append(MacroIndicatorItem(name: "美元指数", value: m[1], sub: "前值 \(m[2])", impact: imp, bias: bias))
                got = true
            }
        }
        events.sort { lhs, rhs in
            if lhs.date != rhs.date { return lhs.date < rhs.date }
            return lhs.id < rhs.id
        }
        return got ? MacroCalendarData(indicators: indicators, events: events) : nil
    }
}

final class MacroView: NSView {
    let scroll = NSScrollView()
    let doc = FlippedView()
    let calendarTextView = NSTextView()
    let nfpCard = MacroCardView(frame: .zero, title: "非农就业（NFP）", icon: "person.3.fill", color: Daisy.success)
    let fedCard = MacroCardView(frame: .zero, title: "美联储（Fed）", icon: "building.columns.fill", color: Daisy.primary)
    var nfp: NFPData?
    var fed: FedData?
    var calendar: MacroCalendarData?
    var btcPrice: Double?
    var btcPct: Double?
    var ethPrice: Double?
    var ethPct: Double?
    var solPrice: Double?
    var solPct: Double?
    var goldPrice: Double?
    var goldPct: Double?
    private var textHeight: CGFloat = 140
    private var didInitialRender = false

    struct RelativeStrengthValue {
        let ratio: Double
        let relativePct: Double
    }

    enum RelativeTone {
        case neutral, strong, weak, mixed
    }

    private static func verifiedPrice(_ value: Double?) -> Double? {
        guard let value = value, value.isFinite, value > 0 else { return nil }
        return value
    }

    private static func verifiedPct(_ value: Double?) -> Double? {
        guard let value = value, value.isFinite else { return nil }
        return value
    }

    static func relativeStrength(altPrice: Double?, altPct: Double?, btcPrice: Double?, btcPct: Double?) -> RelativeStrengthValue? {
        guard let alt = verifiedPrice(altPrice),
              let btc = verifiedPrice(btcPrice),
              let altPct = verifiedPct(altPct),
              let btcPct = verifiedPct(btcPct) else { return nil }
        // 24h 相对强弱估算：(1 + altPct) / (1 + btcPct) - 1；分母必须为正且结果有限。
        let altBase = 1 + altPct / 100
        let btcBase = 1 + btcPct / 100
        guard altBase > 0, btcBase > 0 else { return nil }
        let ratio = alt / btc
        let relativePct = (altBase / btcBase - 1) * 100
        guard ratio.isFinite, relativePct.isFinite else { return nil }
        return RelativeStrengthValue(ratio: ratio, relativePct: relativePct)
    }

    static func signedPercentText(_ value: Double) -> String {
        guard value.isFinite else { return "—" }
        let normalized = abs(value) < 0.005 ? 0 : value
        return String(format: "%+.2f%%", normalized)
    }

    static func relativeHint(eth: RelativeStrengthValue?, sol: RelativeStrengthValue?) -> (text: String, tone: RelativeTone)? {
        let values = [eth?.relativePct, sol?.relativePct].compactMap { $0 }
        guard !values.isEmpty else { return nil }
        let average = values.reduce(0, +) / Double(values.count)
        let subject: String
        let asset: String
        if eth != nil && sol != nil {
            subject = "ETH、SOL 对 BTC"
            asset = "alt"
        } else if eth != nil {
            subject = "ETH/BTC"
            asset = "ETH"
        } else {
            subject = "SOL/BTC"
            asset = "SOL"
        }
        if let e = eth, let s = sol,
           (e.relativePct > 0.15 && s.relativePct < -0.15) || (e.relativePct < -0.15 && s.relativePct > 0.15) {
            return ("→ ETH 与 SOL 走势分化：关注资金在 alt 内部轮动", .mixed)
        }
        if average > 0.15 {
            return ("→ \(subject) 走强：资金更愿意承担风险，\(asset) 弹性大于 BTC", .strong)
        }
        if average < -0.15 {
            return ("→ \(subject) 走弱：资金缩回 BTC，alt 偏弱", .weak)
        }
        return ("→ \(subject) 持平：风险偏好中性", .neutral)
    }

    override init(frame: NSRect) {
        super.init(frame: frame)
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.scrollerStyle = .overlay
        scroll.borderType = .noBorder
        scroll.contentView.drawsBackground = false
        addSubview(scroll)

        doc.wantsLayer = true
        doc.layer?.backgroundColor = NSColor.clear.cgColor
        scroll.documentView = doc

        calendarTextView.drawsBackground = false
        calendarTextView.backgroundColor = .clear
        calendarTextView.isEditable = false
        calendarTextView.isSelectable = true
        calendarTextView.isVerticallyResizable = true
        calendarTextView.isHorizontallyResizable = false
        calendarTextView.autoresizingMask = []
        calendarTextView.textContainerInset = NSSize(width: 2, height: 2)
        calendarTextView.textContainer?.widthTracksTextView = true
        calendarTextView.textContainer?.containerSize = NSSize(width: 0, height: 10000)
        doc.addSubview(calendarTextView)
        doc.addSubview(nfpCard)
        doc.addSubview(fedCard)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        scroll.frame = bounds
        if !didInitialRender, bounds.width > 1 {
            renderCalendar()
        } else {
            layoutContent()
        }
    }

    private func layoutContent() {
        let width = max(1, bounds.width)
        let textWidth = max(1, width - 24)
        let containerWidth = max(1, width - 28)
        scroll.frame = bounds
        doc.frame = NSRect(x: 0, y: 0, width: width, height: max(doc.frame.height, bounds.height))
        calendarTextView.frame = NSRect(x: 12, y: 0, width: textWidth, height: max(textHeight, 1))
        calendarTextView.textContainer?.containerSize = NSSize(width: containerWidth, height: 10000)
        let h: CGFloat
        if let lm = calendarTextView.layoutManager, let tc = calendarTextView.textContainer {
            lm.ensureLayout(for: tc)
            h = max(140, lm.usedRect(for: tc).height + 14)
        } else {
            h = max(140, textHeight)
        }
        textHeight = h
        let total = h + 10 + 160 + 8 + 154 + 10
        doc.frame = NSRect(x: 0, y: 0, width: width, height: max(total, bounds.height))
        calendarTextView.frame = NSRect(x: 12, y: 0, width: textWidth, height: h)
        nfpCard.frame = NSRect(x: 12, y: h + 10, width: textWidth, height: 160)
        fedCard.frame = NSRect(x: 12, y: nfpCard.frame.maxY + 8, width: textWidth, height: 154)
    }

    func update(nfp: NFPData?, fed: FedData?, calendar: MacroCalendarData?) {
        self.nfp = nfp
        self.fed = fed
        self.calendar = calendar
        updateCards()
        renderCalendar()
    }

    func updateCalendar(_ c: MacroCalendarData?) {
        calendar = c
        renderCalendar()
    }

    func updateMarket(btc: Double?, btcPct: Double?, eth: Double?, ethPct: Double?, sol: Double?, solPct: Double?, gold: Double?, goldPct: Double?) {
        if let btc = Self.verifiedPrice(btc) { self.btcPrice = btc }
        if let btcPct = Self.verifiedPct(btcPct) { self.btcPct = btcPct }
        if let eth = Self.verifiedPrice(eth) { self.ethPrice = eth }
        if let ethPct = Self.verifiedPct(ethPct) { self.ethPct = ethPct }
        if let sol = Self.verifiedPrice(sol) { self.solPrice = sol }
        if let solPct = Self.verifiedPct(solPct) { self.solPct = solPct }
        if let gold = Self.verifiedPrice(gold) { self.goldPrice = gold }
        if let goldPct = Self.verifiedPct(goldPct) { self.goldPct = goldPct }
        renderCalendar()
    }

    private func updateCards() {
        if let n = nfp {
            let down = n.actual.hasPrefix("-")
            let next = n.nextRelease.isEmpty ? "—" : n.nextRelease
            nfpCard.update(value: n.actual,
                           valueColor: down ? Daisy.danger : Daisy.success,
                           sub: "\(n.month) · 预期 \(n.expected.isEmpty ? "—" : n.expected) · 前值 \(n.previous.isEmpty ? "—" : n.previous)",
                           bias: "风险资产 \(n.biasRisk) · 美元 \(n.biasUSD)",
                           biasRisk: n.biasRisk,
                           reason: n.reason,
                           detail: "下次公布 \(next)（北京） · \(n.source)")
        } else {
            nfpCard.update(value: "—", valueColor: .labelColor, sub: "暂未抓到非农数据", bias: "", biasRisk: "中性", reason: "", detail: "稍后自动重试 · FXStreet / BLS")
        }
        if let f = fed {
            let next = f.nextMeeting.isEmpty ? "—" : f.nextMeeting
            fedCard.update(value: f.range,
                           valueColor: .labelColor,
                           sub: "联邦基金目标区间 · \(f.date)",
                           bias: "风险资产 \(f.biasRisk) · 美元 \(f.biasUSD)",
                           biasRisk: f.biasRisk,
                           reason: f.reason,
                           detail: "下次 FOMC \(next)（北京） · \(f.action) · \(f.source)")
        } else {
            fedCard.update(value: "—", valueColor: .labelColor, sub: "暂未抓到美联储数据", bias: "", biasRisk: "中性", reason: "", detail: "稍后自动重试 · Federal Reserve")
        }
    }

    private func countdown(_ date: Date) -> String {
        let sec = Int(date.timeIntervalSinceNow)
        if sec <= 0 { return "已到时间" }
        let d = sec / 86400, h = (sec % 86400) / 3600, m = (sec % 3600) / 60
        if d > 0 { return "\(d)天 \(h)小时" }
        if h > 0 { return "\(h)小时 \(m)分" }
        return "\(m)分钟"
    }

    private func renderCalendar() {
        let attr = NSMutableAttributedString()
        let small: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10.5, weight: .semibold), .foregroundColor: Daisy.accent]
        let body: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11.5), .foregroundColor: NSColor.labelColor]
        let muted: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10), .foregroundColor: NSColor.white.withAlphaComponent(0.5)]

        // 核心影响（先看结论，再看数据）
        var biasList: [(String, String)] = (calendar?.indicators ?? []).map { ($0.name, $0.bias) }
        if let n = nfp { biasList.append(("非农", n.biasRisk)) }
        if let f = fed { biasList.append(("FOMC", f.biasRisk)) }
        let bears = biasList.filter { $0.1.contains("空") }
        let bulls = biasList.filter { $0.1.contains("多") }
        let neutral = biasList.count - bears.count - bulls.count
        let stance = bears.count > bulls.count ? "偏空" : (bulls.count > bears.count ? "偏多" : "震荡")
        let usd = bears.count > bulls.count ? "偏强" : (bulls.count > bears.count ? "偏弱" : "震荡")
        attr.append(NSAttributedString(string: "核心影响\n", attributes: small))
        attr.append(NSAttributedString(string: "综合：偏空 \(bears.count) 项 · 偏多 \(bulls.count) 项 · 中性 \(neutral) 项 → 对 BTC/ETH/SOL/黄金：\(stance)；美元/美债：\(usd)。\n", attributes: [.font: NSFont.systemFont(ofSize: 11.5, weight: .semibold), .foregroundColor: NSColor.labelColor]))
        if !bears.isEmpty {
            attr.append(NSAttributedString(string: "压制：\(bears.map { $0.0 }.joined(separator: "、"))\n", attributes: [.font: NSFont.systemFont(ofSize: 10.5), .foregroundColor: Daisy.danger.withAlphaComponent(0.9)]))
        }
        if !bulls.isEmpty {
            attr.append(NSAttributedString(string: "支撑：\(bulls.map { $0.0 }.joined(separator: "、"))\n", attributes: [.font: NSFont.systemFont(ofSize: 10.5), .foregroundColor: Daisy.success.withAlphaComponent(0.9)]))
        }
        attr.append(NSAttributedString(string: "关键观察：1月8日 非农/失业率、1月13日 CPI、1月27–28日 FOMC。CPI 高于预期 → 降息预期降温、BTC/ETH/SOL/黄金偏空；低于预期 → 偏多。\n", attributes: muted))
        attr.append(NSAttributedString(string: "以上为数据解读，不构成投资建议。\n\n", attributes: [.font: NSFont.systemFont(ofSize: 9), .foregroundColor: NSColor.white.withAlphaComponent(0.35)]))

        // 市场条：BTC / ETH / SOL / 黄金，每行两项，避免在分隔符中间断行
        let btc = Self.verifiedPrice(btcPrice)
        let btcPct = Self.verifiedPct(btcPct)
        let eth = Self.verifiedPrice(ethPrice)
        let ethPct = Self.verifiedPct(ethPct)
        let sol = Self.verifiedPrice(solPrice)
        let solPct = Self.verifiedPct(solPct)
        let gold = Self.verifiedPrice(goldPrice)
        let goldPct = Self.verifiedPct(goldPct)
        var marketParts: [String] = []
        let nf = NumberFormatter(); nf.numberStyle = .decimal; nf.maximumFractionDigits = 0; nf.locale = Locale(identifier: "en_US")
        let nf2 = NumberFormatter(); nf2.numberStyle = .decimal; nf2.minimumFractionDigits = 2; nf2.maximumFractionDigits = 2; nf2.locale = Locale(identifier: "en_US")
        if let b = btc {
            var line = "BTC $" + (nf.string(from: NSNumber(value: b)) ?? "—")
            if let p = btcPct { line += " " + Self.signedPercentText(p) }
            marketParts.append(line)
        }
        if let e = eth {
            var line = "ETH $" + (nf2.string(from: NSNumber(value: e)) ?? "—")
            if let p = ethPct { line += " " + Self.signedPercentText(p) }
            marketParts.append(line)
        }
        if let so = sol {
            var line = "SOL $" + (nf2.string(from: NSNumber(value: so)) ?? "—")
            if let p = solPct { line += " " + Self.signedPercentText(p) }
            marketParts.append(line)
        }
        if let g = gold {
            var line = "黄金 $" + (nf.string(from: NSNumber(value: g)) ?? "—")
            if let gp = goldPct { line += " " + Self.signedPercentText(gp) }
            marketParts.append(line)
        }
        if !marketParts.isEmpty {
            var rows: [String] = []
            var index = 0
            while index < marketParts.count {
                let end = min(index + 2, marketParts.count)
                rows.append(marketParts[index..<end].joined(separator: "   ·   "))
                index = end
            }
            attr.append(NSAttributedString(string: rows.joined(separator: "\n") + "\n", attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 10.5, weight: .medium), .foregroundColor: NSColor.white.withAlphaComponent(0.75)]))
        }
        // ETH/BTC、SOL/BTC 相对强弱：比值 + 估算 24h 相对涨跌
        let ethRel = Self.relativeStrength(altPrice: eth, altPct: ethPct, btcPrice: btc, btcPct: btcPct)
        let solRel = Self.relativeStrength(altPrice: sol, altPct: solPct, btcPrice: btc, btcPct: btcPct)
        if ethRel != nil || solRel != nil {
            var pairParts: [String] = []
            if let r = ethRel {
                pairParts.append("ETH/BTC " + String(format: "%.5f", r.ratio) + "  " + Self.signedPercentText(r.relativePct))
            }
            if let r = solRel {
                pairParts.append("SOL/BTC " + String(format: "%.5f", r.ratio) + "  " + Self.signedPercentText(r.relativePct))
            }
            attr.append(NSAttributedString(string: pairParts.joined(separator: "   ·   ") + "\n", attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 10, weight: .medium), .foregroundColor: NSColor.white.withAlphaComponent(0.62)]))
            if let hint = Self.relativeHint(eth: ethRel, sol: solRel) {
                let relColor: NSColor
                switch hint.tone {
                case .strong: relColor = Daisy.success
                case .weak: relColor = Daisy.danger
                case .mixed: relColor = Daisy.accent
                case .neutral: relColor = NSColor.white.withAlphaComponent(0.55)
                }
                attr.append(NSAttributedString(string: hint.text + "\n", attributes: [.font: NSFont.systemFont(ofSize: 10.5), .foregroundColor: relColor]))
            }
        }
        attr.append(NSAttributedString(string: "\n", attributes: muted))

        // 事件
        var ev: [MacroEventItem] = calendar?.events ?? []
        if let n = nfp, let d = n.nextReleaseDate {
            ev.append(MacroEventItem(id: "nfp", name: "非农", date: d, dateText: n.nextRelease, detail: "\(n.month) · 预期 \(n.expected.isEmpty ? "—" : n.expected) · 前值 \(n.previous.isEmpty ? "—" : n.previous) · 高于预期→偏空；低于→偏多"))
        }
        if let f = fed, let d = f.nextMeetingDate {
            ev.append(MacroEventItem(id: "fomc", name: "FOMC", date: d, dateText: f.nextMeeting, detail: f.range + " · " + f.action + " · 偏鹰→偏空；偏鸽→偏多"))
        }
        ev.sort { lhs, rhs in
            if lhs.date != rhs.date { return lhs.date < rhs.date }
            return lhs.id < rhs.id
        }
        let now = Date()
        let upcoming = ev.filter { $0.date > now }
        let within7 = upcoming.filter { $0.date.timeIntervalSince(now) <= 7 * 86400 }
        let later = upcoming.filter { $0.date.timeIntervalSince(now) > 7 * 86400 }

        attr.append(NSAttributedString(string: "未来 7 天事件\n", attributes: small))
        if within7.isEmpty {
            attr.append(NSAttributedString(string: "未来 7 天暂无重大数据。\n", attributes: muted))
        } else {
            for e in within7 {
                attr.append(NSAttributedString(string: "⏳ \(countdown(e.date))后  \(e.name) · \(e.dateText)（北京）\n", attributes: [.font: NSFont.systemFont(ofSize: 11.5, weight: .semibold), .foregroundColor: Daisy.accent]))
                attr.append(NSAttributedString(string: "     \(e.detail)\n", attributes: muted))
            }
        }
        if !later.isEmpty {
            attr.append(NSAttributedString(string: "\n接下来\n", attributes: small))
            for e in later.prefix(5) {
                attr.append(NSAttributedString(string: "· \(e.name) · \(e.dateText)（北京） · \(countdown(e.date))后\n", attributes: body))
                attr.append(NSAttributedString(string: "  \(e.detail)\n", attributes: muted))
            }
        }
        attr.append(NSAttributedString(string: "\n关键指标\n", attributes: small))
        if let inds = calendar?.indicators, !inds.isEmpty {
            for it in inds {
                let val = NSAttributedString(string: "\(it.name)  ", attributes: [.font: NSFont.systemFont(ofSize: 11, weight: .medium), .foregroundColor: NSColor.white.withAlphaComponent(0.62)])
                let v = NSAttributedString(string: it.value, attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .bold), .foregroundColor: NSColor.labelColor])
                let s = NSAttributedString(string: "   \(it.sub)\n", attributes: muted)
                attr.append(val); attr.append(v); attr.append(s)
                let col: NSColor = it.bias == "偏空" ? Daisy.danger : (it.bias == "偏多" ? Daisy.success : NSColor.white.withAlphaComponent(0.55))
                attr.append(NSAttributedString(string: "   → \(it.impact)\n", attributes: [.font: NSFont.systemFont(ofSize: 10), .foregroundColor: col.withAlphaComponent(0.9)]))
            }
            attr.append(NSAttributedString(string: "PCE / GDP 下次公布时间以 BEA 日程为准（页面暂未给出）。\n", attributes: [.font: NSFont.systemFont(ofSize: 9), .foregroundColor: NSColor.white.withAlphaComponent(0.35)]))
        } else {
            attr.append(NSAttributedString(string: "正在读取 CPI / PCE / 失业率 / GDP / 10Y / 美元指数…\n", attributes: muted))
        }
        attr.append(NSAttributedString(string: "\n数据：Trading Economics（CPI/PCE/失业率/GDP/10Y/DXY） · 非农 FXStreet · 美联储官网；每 5 分钟刷新。\n", attributes: [.font: NSFont.systemFont(ofSize: 9), .foregroundColor: NSColor.white.withAlphaComponent(0.35)]))

        calendarTextView.textStorage?.setAttributedString(attr)
        didInitialRender = true
        if bounds.width > 1 { layoutContent() }
    }
}

final class NewsRowView: NSView {
    let titleLabel = NSTextField(wrappingLabelWithString: "")
    let metaLabel = NSTextField(labelWithString: "")
    var item: NewsItem?
    var onSelect: ((NewsItem) -> Void)?
    private var tracking: NSTrackingArea?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 6
        layer?.backgroundColor = NSColor.clear.cgColor

        titleLabel.font = NSFont.systemFont(ofSize: 11.5, weight: .semibold)
        titleLabel.textColor = .labelColor
        titleLabel.maximumNumberOfLines = 2
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.cell?.wraps = true
        addSubview(titleLabel)

        metaLabel.font = NSFont.systemFont(ofSize: 9)
        metaLabel.textColor = NSColor.white.withAlphaComponent(0.38)
        addSubview(metaLabel)

    }

    required init?(coder: NSCoder) { fatalError() }

    // 让整行（包括文字）都接收点击，避免 NSTextField 拦截鼠标事件
    override func hitTest(_ point: NSPoint) -> NSView? {
        let v = super.hitTest(point)
        return v == nil ? nil : self
    }

    override func mouseDown(with event: NSEvent) {
        if let item = item { onSelect?(item) }
    }

    override func layout() {
        super.layout()
        titleLabel.frame = NSRect(x: 8, y: 20, width: bounds.width - 16, height: 32)
        metaLabel.frame = NSRect(x: 8, y: 5, width: bounds.width - 16, height: 12)
    }

    func configure(item: NewsItem, title: String, meta: String) {
        self.item = item
        titleLabel.stringValue = title
        metaLabel.stringValue = meta
        isHidden = false
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let t = tracking { removeTrackingArea(t) }
        let t = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self, userInfo: nil)
        addTrackingArea(t)
        tracking = t
    }

    override func mouseEntered(with event: NSEvent) {
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.08).cgColor
        NSCursor.pointingHand.set()
    }

    override func mouseExited(with event: NSEvent) {
        layer?.backgroundColor = NSColor.clear.cgColor
        NSCursor.arrow.set()
    }

}

// MARK: - 新闻详情（面板内展示，不跳转）
final class NewsDetailView: NSView {
    let backButton = NSButton(title: "‹ 返回", target: nil, action: nil)
    let metaLabel = NSTextField(labelWithString: "")
    let titleLabel = NSTextField(wrappingLabelWithString: "")
    let scroll = NSScrollView()
    let textView = NSTextView()
    let noteLabel = NSTextField(labelWithString: "")
    let favButton = NSButton(title: "☆ 收藏", target: nil, action: nil)
    let openButton = NSButton(title: "原文 ↗", target: nil, action: nil)
    var onBack: (() -> Void)?
    var onOpen: ((URL) -> Void)?
    var onFavorite: (() -> Void)?
    var url: URL?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true

        backButton.isBordered = false
        backButton.font = NSFont.systemFont(ofSize: 11.5, weight: .medium)
        backButton.contentTintColor = Daisy.primary
        backButton.target = self
        backButton.action = #selector(back)
        addSubview(backButton)

        metaLabel.font = NSFont.systemFont(ofSize: 9)
        metaLabel.textColor = NSColor.white.withAlphaComponent(0.42)
        metaLabel.alignment = .right
        addSubview(metaLabel)

        titleLabel.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .labelColor
        titleLabel.maximumNumberOfLines = 3
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.cell?.wraps = true
        addSubview(titleLabel)

        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.scrollerStyle = .overlay
        scroll.borderType = .noBorder
        scroll.contentView.drawsBackground = false
        addSubview(scroll)

        textView.drawsBackground = false
        textView.backgroundColor = .clear
        textView.isEditable = false
        textView.isSelectable = true
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainerInset = NSSize(width: 2, height: 4)
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: 0, height: 10000)
        scroll.documentView = textView

        noteLabel.font = NSFont.systemFont(ofSize: 9)
        noteLabel.textColor = NSColor.white.withAlphaComponent(0.3)
        noteLabel.lineBreakMode = .byTruncatingTail
        addSubview(noteLabel)

        openButton.isBordered = false
        openButton.font = NSFont.systemFont(ofSize: 10, weight: .medium)
        openButton.contentTintColor = NSColor.white.withAlphaComponent(0.55)
        openButton.target = self
        openButton.action = #selector(openOriginal)
        addSubview(openButton)

        favButton.isBordered = false
        favButton.font = NSFont.systemFont(ofSize: 10, weight: .medium)
        favButton.contentTintColor = NSColor.white.withAlphaComponent(0.55)
        favButton.target = self
        favButton.action = #selector(favClicked)
        addSubview(favButton)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        backButton.frame = NSRect(x: 6, y: bounds.height - 34, width: 70, height: 26)
        metaLabel.frame = NSRect(x: 190, y: bounds.height - 27, width: 202, height: 14)
        titleLabel.frame = NSRect(x: 16, y: bounds.height - 86, width: bounds.width - 32, height: 48)
        scroll.frame = NSRect(x: 12, y: 52, width: bounds.width - 24, height: bounds.height - 142)
        noteLabel.frame = NSRect(x: 14, y: 31, width: 230, height: 13)
        favButton.frame = NSRect(x: bounds.width - 160, y: 8, width: 76, height: 24)
        openButton.frame = NSRect(x: bounds.width - 82, y: 8, width: 66, height: 24)
    }

    @objc func back() { onBack?() }
    @objc func openOriginal() { if let u = url { onOpen?(u) } }
    @objc func favClicked() { onFavorite?() }

    func showLoading(title: String, meta: String, url: URL?) {
        self.url = url
        titleLabel.stringValue = title
        metaLabel.stringValue = meta
        backButton.isHidden = false
        noteLabel.stringValue = "正在翻译并整理内容…"
        openButton.isHidden = true
        setBody("正在翻译并整理内容…")
    }

    func updateTitle(_ title: String) {
        titleLabel.stringValue = title
    }

    func render(_ detail: NewsDetail, meta: String, url: URL?) {
        self.url = url
        titleLabel.stringValue = detail.title
        metaLabel.stringValue = meta
        noteLabel.stringValue = detail.note
        openButton.isHidden = false
        let attr = NSMutableAttributedString()
        let para = NSMutableParagraphStyle()
        para.lineSpacing = 4
        para.paragraphSpacing = 8
        let head: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11, weight: .semibold), .foregroundColor: Daisy.accent, .paragraphStyle: para]
        let body: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11.5), .foregroundColor: NSColor.labelColor, .paragraphStyle: para]
        attr.append(NSAttributedString(string: "\(detail.coreTitle)\n", attributes: head))
        for c in detail.core {
            attr.append(NSAttributedString(string: "• \(c)\n", attributes: body))
        }
        attr.append(NSAttributedString(string: "\n影响\n", attributes: head))
        attr.append(NSAttributedString(string: detail.impact + "\n", attributes: body))
        setBody(attr)
    }

    private func setBody(_ s: String) {
        setBody(NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: 11.5), .foregroundColor: NSColor.labelColor]))
    }

    private func setBody(_ attr: NSAttributedString) {
        textView.textStorage?.setAttributedString(attr)
        let width = max(1, scroll.contentSize.width)
        textView.frame = NSRect(x: 0, y: 0, width: width, height: max(1, scroll.contentSize.height))
        textView.textContainer?.containerSize = NSSize(width: width, height: 10000)
        textView.layoutManager?.ensureLayout(for: textView.textContainer!)
        if let lm = textView.layoutManager, let tc = textView.textContainer {
            let used = lm.usedRect(for: tc)
            textView.frame = NSRect(x: 0, y: 0, width: width, height: max(used.height + 12, scroll.contentSize.height))
        }
        textView.scrollRangeToVisible(NSRange(location: 0, length: 0))
    }
}

// MARK: - 分类 tab（鼠标悬停触发，点击仍然有效）
final class HoverTabButton: NSButton {
    var onHover: (() -> Void)?
    var onExit: (() -> Void)?
    var onMove: ((NSEvent) -> Void)?
    private var tracking: NSTrackingArea?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let t = tracking { removeTrackingArea(t) }
        let t = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .mouseMoved, .activeAlways, .inVisibleRect], owner: self, userInfo: nil)
        addTrackingArea(t)
        tracking = t
    }

    override func mouseEntered(with event: NSEvent) {
        onHover?()
    }

    override func mouseMoved(with event: NSEvent) {
        onMove?(event)
    }

    override func mouseExited(with event: NSEvent) {
        onExit?()
    }
}

// MARK: - 搜索框（点击时把面板变成 key window，否则打字会跑到别的 App）
// MARK: - 液态标签指示器：选中时滑过去，带一点弹性与拉伸
final class LiquidTabIndicator: NSView {
    private let grad = CAGradientLayer()
    private var currentColor: NSColor = Daisy.primary
    private var currentRadius: CGFloat = 6
    private var animTimer: Timer?
    private var animStart: CFTimeInterval = 0
    private var animFrom: NSRect = .zero
    private var animTo: NSRect = .zero
    private var animDuration: Double = 0.44
    private var followTimer: Timer?
    private var followActive = false
    private var followX: CGFloat = 0
    private var followTargetX: CGFloat = 0
    private var followW: CGFloat = 0
    private var followTargetW: CGFloat = 0
    private var followH: CGFloat = 0
    private var followY: CGFloat = 0
    private var lastPointerX: CGFloat = 0
    private var followColor: NSColor = Daisy.primary

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.masksToBounds = false
        grad.startPoint = CGPoint(x: 0, y: 0.5)
        grad.endPoint = CGPoint(x: 1, y: 0.5)
        grad.locations = [0, 0.55, 1]
        grad.cornerRadius = 6
        grad.masksToBounds = false
        grad.shadowColor = NSColor.white.cgColor
        grad.shadowOpacity = 0.28
        grad.shadowRadius = 9
        grad.shadowOffset = .zero
        grad.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        layer?.addSublayer(grad)
        isHidden = true
    }
    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        grad.frame = bounds
        grad.cornerRadius = currentRadius
    }

    private func colors(_ c: NSColor) -> [CGColor] {
        [c.withAlphaComponent(0.62).cgColor, c.withAlphaComponent(0.40).cgColor, c.withAlphaComponent(0.20).cgColor]
    }

    private func easeOutCubic(_ t: CGFloat) -> CGFloat { 1 - pow(1 - t, 3) }
    private func easeOutBack(_ t: CGFloat, _ s: CGFloat = 1.15) -> CGFloat {
        let p = t - 1
        return 1 + (s + 1) * p * p * p + s * p * p
    }

    var isFollowing: Bool { followActive }

    /// 鼠标在标签栏移动时：液滴中心实时跟随鼠标，宽度按标签宽度并随速度拉长。
    func follow(pointerX: CGFloat, tabFrame: NSRect, rowMinX: CGFloat, rowMaxX: CGFloat, color: NSColor, radius: CGFloat) {
        animTimer?.invalidate(); animTimer = nil
        currentColor = color
        currentRadius = radius
        followColor = color
        grad.borderWidth = 0.8
        grad.borderColor = color.withAlphaComponent(0.55).cgColor
        grad.cornerRadius = radius
        let baseW = tabFrame.width
        let speed = abs(pointerX - lastPointerX)
        let targetW = baseW + min(26, speed * 1.8)
        let maxW = rowMaxX - rowMinX
        let w = min(maxW, targetW)
        let cx = max(rowMinX + w / 2, min(rowMaxX - w / 2, pointerX))
        followTargetX = cx
        followTargetW = w
        followH = tabFrame.height
        followY = tabFrame.midY
        lastPointerX = pointerX
        if !followActive {
            followActive = true
            followX = cx
            followW = w
            followH = tabFrame.height
            followY = tabFrame.midY
            isHidden = false
            grad.colors = colors(color)
            frame = NSRect(x: cx - w / 2, y: tabFrame.midY - tabFrame.height / 2, width: w, height: tabFrame.height)
            grad.frame = bounds
            let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.stepFollow() }
            RunLoop.main.add(t, forMode: .common)
            followTimer = t
        }
    }

    private func stepFollow() {
        guard followActive else { return }
        // 高响应弹簧式插值：几乎贴着鼠标，但保留一点液体的惯性
        followX += (followTargetX - followX) * 0.72
        followW += (followTargetW - followW) * 0.45
        let f = NSRect(x: followX - followW / 2, y: followY - followH / 2, width: followW, height: followH)
        frame = f
        grad.frame = bounds
        grad.colors = colors(followColor)
    }

    func stopFollowing(at target: NSRect, color: NSColor, radius: CGFloat) {
        followActive = false
        followTimer?.invalidate(); followTimer = nil
        followTimer = nil
        place(at: target, color: color, radius: radius, animated: true)
    }

    func place(at target: NSRect, color: NSColor, radius: CGFloat, animated: Bool) {
        if followActive {
            currentColor = color
            return
        }
        animTimer?.invalidate(); animTimer = nil
        let old = frame
        let oldColors = grad.colors as? [CGColor] ?? colors(currentColor)
        currentColor = color
        currentRadius = radius
        grad.borderWidth = 0.8
        grad.borderColor = color.withAlphaComponent(0.55).cgColor
        grad.cornerRadius = radius
        grad.colors = colors(color)
        if !animated || isHidden || old.width < 1 || old == target {
            frame = target
            grad.frame = bounds
            isHidden = false
            return
        }
        // 颜色渐变
        let ca = CABasicAnimation(keyPath: "colors")
        ca.fromValue = oldColors
        ca.toValue = colors(color)
        ca.duration = 0.30
        grad.add(ca, forKey: "liquidColor")
        // 水珠式位移：中心带一点回弹，宽度先被拉长再收拢
        animFrom = old
        animTo = target
        animStart = CACurrentMediaTime()
        isHidden = false
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.stepAnimation() }
        RunLoop.main.add(t, forMode: .common)
        animTimer = t
        stepAnimation()
    }

    private func stepAnimation() {
        let raw = CGFloat((CACurrentMediaTime() - animStart) / animDuration)
        let p = max(0, min(1, raw))
        let mx = easeOutBack(p)
        let mw = easeOutCubic(p)
        let fromMidX = animFrom.midX
        let toMidX = animTo.midX
        let cx = fromMidX + (toMidX - fromMidX) * mx
        let cy = animFrom.midY + (animTo.midY - animFrom.midY) * mw
        let baseW = animFrom.width + (animTo.width - animFrom.width) * mw
        let baseH = animFrom.height + (animTo.height - animFrom.height) * mw
        // 中段轻微横向拉伸 + 纵向压扁，像液体被挤过去
        let bump = sin(Double.pi * Double(p))
        let w = baseW + CGFloat(bump) * max(animFrom.width, animTo.width) * 0.16
        let h = baseH - CGFloat(bump) * baseH * 0.07
        frame = NSRect(x: cx - w / 2, y: cy - h / 2, width: w, height: h)
        grad.frame = bounds
        if p >= 1 {
            animTimer?.invalidate(); animTimer = nil
            frame = animTo
            grad.frame = bounds
        }
    }
}

final class SearchField: NSSearchField {
    override func mouseDown(with event: NSEvent) {
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
        super.mouseDown(with: event)
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.becomeFirstResponder()
        }
    }
}

// MARK: - AI 新闻视图
final class AINewsView: NSView, NSSearchFieldDelegate {
    let iconView = NSImageView()
    let titleLabel = NSTextField(labelWithString: "AI 新闻")
    let searchField = SearchField()
    var searchQuery = ""
    var searchPoll: Timer?
    var hoverWork: DispatchWorkItem?
    var hoverTab: Int?
    private let liquid = LiquidTabIndicator(frame: .zero)
    private var lastLiquidCategory = -1
    private var pointerInsideTab = false
    private var settleWork: DispatchWorkItem?
    let subLabel = NSTextField(labelWithString: "正在抓取…")
    let hintLabel = NSTextField(labelWithString: "点击标题在面板内看中文摘要 · 不自动跳转")
    var tabs: [HoverTabButton] = []
    var rows: [NewsRowView] = []
    let detailView = NewsDetailView(frame: .zero)
    let macroView = MacroView(frame: .zero)
    var onMacroNeeded: (() -> Void)?
    var allItems: [NewsItem] = []
    var categoryIndex = 0
    var detailVisible = false
    var detailItem: NewsItem?
    let cats = ["全部", "大厂", "人物", "硅谷", "宏观"]

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.11).cgColor

        iconView.image = NSImage(systemSymbolName: "newspaper", accessibilityDescription: "AI 新闻")
        iconView.contentTintColor = Daisy.primary
        iconView.imageScaling = .scaleProportionallyDown
        addSubview(iconView)

        titleLabel.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .labelColor
        addSubview(titleLabel)

        subLabel.font = NSFont.systemFont(ofSize: 9.5)
        subLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        subLabel.alignment = .right
        addSubview(subLabel)

        searchField.placeholderString = "搜索 AI 新闻…"
        searchField.font = NSFont.systemFont(ofSize: 10.5)
        searchField.controlSize = .small
        searchField.sendsSearchStringImmediately = true
        searchField.sendsWholeSearchString = false
        searchField.target = self
        searchField.action = #selector(searchChanged(_:))
        searchField.delegate = self
        searchField.recentSearches = []
        if let cell = searchField.cell as? NSSearchFieldCell { cell.maximumRecents = 0 }
        addSubview(searchField)
        // 兜底：NSSearchField 在非激活面板里有时不回调 delegate/action，直接轮询 field editor
        let poll = Timer(timeInterval: 0.15, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let t = self.currentSearchText()
            if t != self.searchQuery {
                self.searchQuery = t
                self.applyFilter()
            }
        }
        RunLoop.main.add(poll, forMode: .common)
        searchPoll = poll


        for (i, name) in cats.enumerated() {
            let b = HoverTabButton(title: name, target: self, action: #selector(tabClicked(_:)))
            b.tag = i
            b.onHover = { [weak self] in self?.hoverSelectCategory(i) }
            b.onExit = { [weak self] in self?.handleCategoryExit(i) }
            b.onMove = { [weak self] event in self?.handleCategoryMove(i, event: event) }
            b.isBordered = false
            b.font = NSFont.systemFont(ofSize: 10.5, weight: .medium)
            b.wantsLayer = true
            b.layer?.cornerRadius = 6
            b.contentTintColor = NSColor.white.withAlphaComponent(0.6)
            addSubview(b)
            tabs.append(b)
        }
        if let first = tabs.first { addSubview(liquid, positioned: .below, relativeTo: first) }

        hintLabel.font = NSFont.systemFont(ofSize: 9)
        hintLabel.textColor = NSColor.white.withAlphaComponent(0.3)
        addSubview(hintLabel)

        for _ in 0..<5 {
            let row = NewsRowView(frame: .zero)
            row.onSelect = { [weak self] item in self?.showDetail(item) }
            addSubview(row)
            rows.append(row)
        }

        macroView.isHidden = true
        addSubview(macroView)

        detailView.isHidden = true
        detailView.onBack = { [weak self] in self?.hideDetail() }
        detailView.onOpen = { url in NSWorkspace.shared.open(url) }
        addSubview(detailView)

        update(items: [], ok: false)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        iconView.frame = NSRect(x: 16, y: 366, width: 18, height: 18)
        titleLabel.frame = NSRect(x: 40, y: 366, width: 150, height: 20)
        subLabel.frame = NSRect(x: 190, y: 369, width: 202, height: 14)
        searchField.frame = NSRect(x: 178, y: 358, width: 216, height: 24)
        for (i, b) in tabs.enumerated() {
            b.frame = NSRect(x: 12 + CGFloat(i) * 76, y: 332, width: 74, height: 26)
        }
        placeLiquid(animated: false)
        hintLabel.frame = NSRect(x: 14, y: 16, width: 380, height: 12)
        for (i, row) in rows.enumerated() {
            row.frame = NSRect(x: 12, y: 270 - CGFloat(i) * 58, width: 382, height: 54)
        }
        detailView.frame = bounds
        macroView.frame = NSRect(x: 0, y: 0, width: bounds.width, height: 322)
    }

    @objc func tabClicked(_ sender: NSButton) {
        activateTab(sender.tag)
    }

    private func activateTab(_ index: Int) {
        let i = max(0, min(4, index))
        hoverWork?.cancel()
        if !searchQuery.isEmpty {
            searchQuery = ""
            searchField.stringValue = ""
        }
        hoverTab = nil
        categoryIndex = i
        updateTabs()
        applyFilter()
    }

    /// 鼠标停在分类 tab 上约 0.28 秒自动切换；移开则取消
    private func hoverSelectCategory(_ i: Int) {
        guard i >= 0, i < tabs.count else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        if categoryIndex != i { activateTab(i) }
    }

    private func handleCategoryMove(_ i: Int, event: NSEvent) {
        guard i >= 0, i < tabs.count, i < tabs.count else { return }
        guard let first = tabs.first, let last = tabs.last else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        if categoryIndex != i { activateTab(i) }
        let p = convert(event.locationInWindow, from: nil)
        let colors: [NSColor] = [Daisy.primary, Daisy.accent, Daisy.secondary, Daisy.success, Daisy.accent]
        liquid.follow(pointerX: p.x, tabFrame: tabs[i].frame, rowMinX: first.frame.minX, rowMaxX: last.frame.maxX, color: colors[min(i, colors.count - 1)], radius: 6)
    }

    private func handleCategoryExit(_ i: Int) {
        pointerInsideTab = false
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, !self.pointerInsideTab else { return }
            guard self.categoryIndex >= 0, self.categoryIndex < self.tabs.count else { return }
            let colors: [NSColor] = [Daisy.primary, Daisy.accent, Daisy.secondary, Daisy.success, Daisy.accent]
            self.liquid.stopFollowing(at: self.tabs[self.categoryIndex].frame, color: colors[min(self.categoryIndex, colors.count - 1)], radius: 6)
        }
        settleWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: work)
    }

    private func scheduleTabHover(_ i: Int) {
        guard !detailVisible, let win = window, win.isVisible else { return }
        if hoverTab == i, hoverWork != nil { return }
        hoverWork?.cancel()
        hoverTab = i
        updateTabs()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.hoverTab == i, !self.detailVisible else { return }
            if i != self.categoryIndex || !self.searchQuery.isEmpty {
                self.activateTab(i)
            } else {
                self.hoverWork = nil
                self.hoverTab = nil
                self.updateTabs()
            }
        }
        hoverWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28, execute: work)
    }

    private func cancelTabHover(_ i: Int) {
        guard hoverTab == i else { return }
        hoverWork?.cancel()
        hoverWork = nil
        hoverTab = nil
        updateTabs()
    }

    @objc func searchChanged(_ sender: NSSearchField) {
        searchQuery = currentSearchText()
        applyFilter()
    }

    func controlTextDidBeginEditing(_ obj: Notification) {
        window?.makeKey()
    }

    func controlTextDidChange(_ obj: Notification) {
        // NSSearchField 的 stringValue 在编辑中可能还没更新，优先读 field editor
        searchQuery = currentSearchText()
        applyFilter()
    }

    private func currentSearchText() -> String {
        let raw = (searchField.currentEditor() as? NSTextView)?.string ?? searchField.stringValue
        return raw.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func updateTabs() {
        for (i, b) in tabs.enumerated() {
            let on = i == categoryIndex
            let hover = i == hoverTab && !on
            b.layer?.backgroundColor = hover ? NSColor.white.withAlphaComponent(0.10).cgColor : NSColor.clear.cgColor
            b.contentTintColor = on ? NSColor.white : NSColor.white.withAlphaComponent(0.55)
        }
        placeLiquid(animated: lastLiquidCategory >= 0 && lastLiquidCategory != categoryIndex)
    }

    private func placeLiquid(animated: Bool) {
        guard categoryIndex >= 0, categoryIndex < tabs.count else { return }
        let colors: [NSColor] = [Daisy.primary, Daisy.accent, Daisy.secondary, Daisy.success, Daisy.accent]
        liquid.place(at: tabs[categoryIndex].frame, color: colors[min(categoryIndex, colors.count - 1)], radius: 6, animated: animated)
        lastLiquidCategory = categoryIndex
    }

    func reportItems() -> [(String, String)] {
        let top = Array(allItems.prefix(3))
        top.forEach { ensureTitle($0) }
        return top.map { ($0.zhTitle ?? $0.title, $0.source) }
    }

    func update(items: [NewsItem], ok: Bool) {
        allItems = items
        updateTabs()
        if items.isEmpty {
            applyEmpty(ok: ok)
            return
        }
        applyFilter()
    }

    private func applyEmpty(ok: Bool) {
        macroView.isHidden = true
        titleLabel.stringValue = "AI 新闻"
        searchField.isHidden = false
        subLabel.isHidden = true
        rows.forEach { $0.isHidden = true }
        let row = rows.first!
        row.isHidden = false
        row.configure(item: NewsItem(title: "", link: "", source: "", category: "", dateText: "", date: nil, summary: ""),
                      title: ok ? "暂时没有抓到新闻" : "正在抓取 AI 新闻…",
                      meta: "OpenAI / Claude / DeepMind / 访谈 / 硅谷")
        subLabel.stringValue = "每 5 分钟自动更新"
    }

    private func searchIndex(_ item: NewsItem) -> String {
        var text = "\(item.title) \(item.summary) \(item.zhTitle ?? "") \(item.source) \(item.category)"
        // 中文别名，方便直接搜中文名
        if item.source == "OpenAI" { text += " GPT 奥尔特曼 Altman" }
        if item.source == "Claude" { text += " 克劳德 Anthropic" }
        if item.source == "Google DeepMind" { text += " 谷歌 Gemini DeepMind" }
        if item.source == "NVIDIA" { text += " 英伟达 芯片" }
        if item.source == "TechCrunch Musk" { text += " 马斯克 Musk" }
        if item.category == "人物" { text += " 访谈 播客 名人" }
        return text
    }

    private func ensureTitle(_ item: NewsItem) {
        if item.zhTitle != nil { return }
        TranslationService.shared.translate(item.title) { [weak self, weak item] zh in
            guard let self = self, let item = item else { return }
            item.zhTitle = (zh?.isEmpty == false) ? zh : item.title
            if self.detailVisible {
                if self.detailItem === item {
                    self.detailView.updateTitle(item.zhTitle ?? item.title)
                }
            } else {
                self.applyFilter()
            }
        }
    }

    private func applyFilter() {
        let c = cats[categoryIndex]
        if c == "宏观" {
            titleLabel.stringValue = "宏观数据"
            subLabel.stringValue = "宏观日历 · 每 5 分钟"
            subLabel.isHidden = false
            searchField.isHidden = true
            hintLabel.isHidden = true
            rows.forEach { $0.isHidden = true }
            macroView.isHidden = false
            onMacroNeeded?()
            return
        }
        macroView.isHidden = true
        titleLabel.stringValue = "AI 新闻"
        searchField.isHidden = false
        subLabel.isHidden = true
        hintLabel.isHidden = false
        hintLabel.stringValue = "点击标题在面板内看中文摘要 · 不自动跳转"
        if !searchQuery.isEmpty {
            let q = searchQuery
            if allItems.isEmpty {
                rows.forEach { $0.isHidden = true }
                let row = rows.first!
                row.isHidden = false
                row.configure(item: NewsItem(title: "", link: "", source: "", category: "", dateText: "", date: nil, summary: ""),
                              title: "正在抓取新闻…",
                              meta: "数据加载后会自动搜索")
                hintLabel.stringValue = "搜索 “\(q)” · 正在加载新闻…"
                return
            }
            let matched = allItems.filter { searchIndex($0).localizedCaseInsensitiveContains(q) }
            if matched.isEmpty {
                rows.forEach { $0.isHidden = true }
                let row = rows.first!
                row.isHidden = false
                row.configure(item: NewsItem(title: "", link: "", source: "", category: "", dateText: "", date: nil, summary: ""),
                              title: "没有找到「\(q)」相关新闻",
                              meta: "换个关键词，或点上方分类看看")
                hintLabel.stringValue = "搜索 “\(q)” · 0 条结果"
                return
            }
            for (i, row) in rows.enumerated() {
                if i < matched.count {
                    let it = matched[i]
                    ensureTitle(it)
                    let meta = it.dateText.isEmpty ? it.source : "\(it.source) · \(it.dateText)"
                    row.configure(item: it, title: it.zhTitle ?? "翻译中…", meta: meta)
                } else {
                    row.isHidden = true
                }
            }
            hintLabel.stringValue = "搜索 “\(q)” · 找到 \(matched.count) 条\(matched.count > 5 ? "（显示前 5 条）" : "") · 点标题看详情"
            return
        }
        var list = c == "全部" ? allItems : allItems.filter { $0.category == c }
        if c == "人物" {
            let musk = list.filter { $0.source == "TechCrunch Musk" }
            let rest = list.filter { $0.source != "TechCrunch Musk" }
            var out: [NewsItem] = []
            out.append(contentsOf: musk.prefix(2))
            out.append(contentsOf: rest.prefix(5 - out.count))
            list = out
        }
        if list.isEmpty {
            rows.forEach { $0.isHidden = true }
            let row = rows.first!
            row.isHidden = false
            row.configure(item: NewsItem(title: "", link: "", source: "", category: "", dateText: "", date: nil, summary: ""),
                          title: c == "全部" ? "暂时没有抓到新闻" : "「\(c)」暂时没有新内容",
                          meta: "稍后自动刷新，或点「全部」看看")
            subLabel.stringValue = "每 5 分钟自动更新"
            return
        }
        for (i, row) in rows.enumerated() {
            if i < list.count {
                let it = list[i]
                ensureTitle(it)
                let meta = it.dateText.isEmpty ? it.source : "\(it.source) · \(it.dateText)"
                row.configure(item: it, title: it.zhTitle ?? "翻译中…", meta: meta)
            } else {
                row.isHidden = true
            }
        }
        if c == "全部" {
            subLabel.stringValue = "大厂 / 访谈 / 硅谷 · 每 5 分钟"
        } else if c == "大厂" {
            subLabel.stringValue = "OpenAI · Claude · Google DeepMind"
        } else if c == "人物" {
            subLabel.stringValue = "Lex / All-In / Musk / Hard Fork"
        } else {
            subLabel.stringValue = "TechCrunch / The Verge"
        }
    }

    func updateMacro(nfp: NFPData?, fed: FedData?) {
        macroView.update(nfp: nfp, fed: fed, calendar: macroView.calendar)
    }

    func updateMacroCalendar(_ data: MacroCalendarData?) {
        macroView.updateCalendar(data)
    }

    func updateMacroMarket(btc: Double?, btcPct: Double?, eth: Double?, ethPct: Double?, sol: Double?, solPct: Double?, gold: Double?, goldPct: Double?) {
        macroView.updateMarket(btc: btc, btcPct: btcPct, eth: eth, ethPct: ethPct, sol: sol, solPct: solPct, gold: gold, goldPct: goldPct)
    }

    func performSearch(_ q: String) {
        searchField.stringValue = q
        searchQuery = q
        categoryIndex = 0
        updateTabs()
        applyFilter()
    }

    func selectMacro() {
        detailVisible = false
        detailItem = nil
        detailView.isHidden = true
        iconView.isHidden = false
        titleLabel.isHidden = false
        subLabel.isHidden = false
        hintLabel.isHidden = false
        tabs.forEach { $0.isHidden = false }
        searchQuery = ""
        searchField.stringValue = ""
        categoryIndex = 4
        updateTabs()
        applyFilter()
    }

    func showReleaseAlert(_ text: String) {
        if categoryIndex == 4 { subLabel.stringValue = text }
    }

    private func showDetail(_ item: NewsItem) {
        detailVisible = true
        detailItem = item
        iconView.isHidden = true
        titleLabel.isHidden = true
        subLabel.isHidden = true
        searchField.isHidden = true
        hintLabel.isHidden = true
        tabs.forEach { $0.isHidden = true }
        rows.forEach { $0.isHidden = true }
        macroView.isHidden = true
        detailView.isHidden = false
        hoverWork?.cancel(); hoverWork = nil; hoverTab = nil
        updateTabs()
        let meta = item.dateText.isEmpty ? item.source : "\(item.source) · \(item.dateText)"
        detailView.showLoading(title: item.zhTitle ?? "正在翻译…", meta: meta, url: URL(string: item.link))
        detailView.favButton.title = LearnStore.shared.isFavorite(url: item.link) ? "★ 已收藏" : "☆ 收藏"
        detailView.onFavorite = { [weak item, weak detailView] in
            guard let item = item, let detailView = detailView else { return }
            let title = item.zhTitle ?? item.title
            let on = LearnStore.shared.toggleFavorite(id: item.link, title: title, url: item.link, kind: "新闻", meta: item.source)
            detailView.favButton.title = on ? "★ 已收藏" : "☆ 收藏"
        }
        ensureTitle(item)
        DetailService.shared.build(item) { [weak self] detail in
            guard let self = self, self.detailItem === item else { return }
            self.detailView.render(detail, meta: meta, url: URL(string: item.link))
        }
    }

    private func hideDetail() {
        detailVisible = false
        detailItem = nil
        detailView.isHidden = true
        iconView.isHidden = false
        titleLabel.isHidden = false
        subLabel.isHidden = false
        searchField.isHidden = categoryIndex == 4
        hintLabel.isHidden = false
        tabs.forEach { $0.isHidden = false }
        applyFilter()
    }
}

// MARK: - 多资产实时数据（Binance + XAU/USD）
final class MarketFeed {
    var onTicker: ((String, Double?, Double?, Double?, Double?) -> Void)?
    var onKlines: ((String, [Double]) -> Void)?
    private let session = URLSession(configuration: .ephemeral)
    private let base = "https://data-api.binance.vision"
    private var tickerBusy = Set<String>()
    private var klineBusy = Set<String>()
    private var lastKline: [String: Date] = [:]
    private var lastGoldSpot = Date.distantPast
    private var lastGoldChart = Date.distantPast
    private var goldPct: Double?
    private var goldHigh: Double?
    private var goldLow: Double?

    func tick(refreshInterval: TimeInterval = 2) {
        for item in MarketCatalog.all where item.symbol != nil {
            if !tickerBusy.contains(item.id) { fetchTicker(item) }
            if let last = lastKline[item.id], Date().timeIntervalSince(last) <= 25 { continue }
            if !klineBusy.contains(item.id) { fetchKlines(item) }
        }
        if Date().timeIntervalSince(lastGoldSpot) > max(5, refreshInterval) { fetchGoldSpot() }
        if Date().timeIntervalSince(lastGoldChart) > 300 { fetchGoldChart() }
    }

    private func fetchTicker(_ item: MarketDefinition) {
        guard let symbol = item.symbol, let url = URL(string: base + "/api/v3/ticker/24hr?symbol=" + symbol) else { return }
        tickerBusy.insert(item.id)
        session.dataTask(with: url) { [weak self] data, _, _ in
            var parsed: (Double, Double, Double, Double)?
            if let data = data,
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let last = Double((obj["lastPrice"] as? String) ?? ""),
               let pct = Double((obj["priceChangePercent"] as? String) ?? ""),
               let high = Double((obj["highPrice"] as? String) ?? ""),
               let low = Double((obj["lowPrice"] as? String) ?? "") {
                parsed = (last, pct, high, low)
            }
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.tickerBusy.remove(item.id)
                if let p = parsed { self.onTicker?(item.id, p.0, p.1, p.2, p.3) }
                else { self.onTicker?(item.id, nil, nil, nil, nil) }
            }
        }.resume()
    }

    private func fetchKlines(_ item: MarketDefinition) {
        guard let symbol = item.symbol, let url = URL(string: base + "/api/v3/klines?symbol=" + symbol + "&interval=1m&limit=32") else { return }
        klineBusy.insert(item.id)
        lastKline[item.id] = Date()
        session.dataTask(with: url) { [weak self] data, _, _ in
            var closes: [Double] = []
            if let data = data, let arr = try? JSONSerialization.jsonObject(with: data) as? [[Any]] {
                closes = arr.compactMap { row -> Double? in
                    guard row.count > 4 else { return nil }
                    if let s = row[4] as? String { return Double(s) }
                    if let n = row[4] as? NSNumber { return n.doubleValue }
                    return nil
                }
            }
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.klineBusy.remove(item.id)
                if !closes.isEmpty { self.onKlines?(item.id, closes) }
            }
        }.resume()
    }

    private func fetchGoldSpot() {
        guard let url = URL(string: "https://xaus.com/api/v1/spot?compact=1") else { return }
        lastGoldSpot = Date()
        session.dataTask(with: url) { [weak self] data, _, _ in
            var price: Double?
            if let data = data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                price = (obj["spot_usd_oz"] as? NSNumber)?.doubleValue
                if price == nil, let xau = obj["xau"] as? [String: Any] { price = (xau["price"] as? NSNumber)?.doubleValue }
            }
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.onTicker?("xau", price, self.goldPct, self.goldHigh, self.goldLow)
            }
        }.resume()
    }

    private func fetchGoldChart() {
        guard let url = URL(string: "https://xaus.com/api/v1/chart?symbol=xau&range=1d&interval=5m") else { return }
        lastGoldChart = Date()
        session.dataTask(with: url) { [weak self] data, _, _ in
            var closes: [Double] = []
            var highs: [Double] = []
            var lows: [Double] = []
            var firstOpen: Double?
            if let data = data,
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let points = obj["points"] as? [[String: Any]] {
                for (i, point) in points.enumerated() {
                    if let v = (point["c"] as? NSNumber)?.doubleValue { closes.append(v) }
                    if let v = (point["h"] as? NSNumber)?.doubleValue { highs.append(v) }
                    if let v = (point["l"] as? NSNumber)?.doubleValue { lows.append(v) }
                    if i == 0 { firstOpen = (point["o"] as? NSNumber)?.doubleValue ?? (point["c"] as? NSNumber)?.doubleValue }
                }
            }
            DispatchQueue.main.async {
                guard let self = self, let last = closes.last else { return }
                self.goldHigh = highs.max()
                self.goldLow = lows.min()
                if let first = firstOpen, first > 0 { self.goldPct = (last - first) / first * 100 }
                self.onTicker?("xau", last, self.goldPct, self.goldHigh, self.goldLow)
                self.onKlines?("xau", Array(closes.suffix(32)))
            }
        }.resume()
    }
}

// MARK: - 设置
enum SoundPlayResult {
    case played
    case mutedByQuiet
    case off
    case failed
}

final class AlertStatusStore {
    static let shared = AlertStatusStore()
    private let d = UserDefaults.standard

    func record(title: String, outcome: String, at date: Date = Date()) {
        d.set(title, forKey: "ns.alertLastTitle")
        d.set(outcome, forKey: "ns.alertLastOutcome")
        d.set(date.timeIntervalSince1970, forKey: "ns.alertLastAt")
    }

    func displayText() -> String {
        guard let title = d.string(forKey: "ns.alertLastTitle"),
              let outcome = d.string(forKey: "ns.alertLastOutcome") else {
            return "还没有任务完成提醒记录"
        }
        let ts = d.object(forKey: "ns.alertLastAt") == nil ? Date() : Date(timeIntervalSince1970: d.double(forKey: "ns.alertLastAt"))
        let df = DateFormatter()
        df.locale = Locale(identifier: "zh_CN")
        df.dateFormat = "MM-dd HH:mm"
        return "最近：\(df.string(from: ts)) · \(title)\n结果：\(outcome)"
    }
}

extension Notification.Name {
    static let notchSettingsChanged = Notification.Name("NotchStatsSettingsChanged")
}

final class SettingsStore {
    static let shared = SettingsStore()
    private let d = UserDefaults.standard

    var soundName: String {
        get { d.string(forKey: "ns.soundName") ?? "Ping" }
        set { d.set(newValue, forKey: "ns.soundName") }
    }
    var soundVolume: Double {
        get { d.object(forKey: "ns.soundVolume") == nil ? 0.8 : d.double(forKey: "ns.soundVolume") }
        set { d.set(newValue, forKey: "ns.soundVolume") }
    }
    var quietEnabled: Bool {
        get { d.bool(forKey: "ns.quietEnabled") }
        set { d.set(newValue, forKey: "ns.quietEnabled") }
    }
    var quietStart: Int {
        get { d.object(forKey: "ns.quietStart") == nil ? 23 : d.integer(forKey: "ns.quietStart") }
        set { d.set(newValue, forKey: "ns.quietStart") }
    }
    var quietEnd: Int {
        get { d.object(forKey: "ns.quietEnd") == nil ? 7 : d.integer(forKey: "ns.quietEnd") }
        set { d.set(newValue, forKey: "ns.quietEnd") }
    }
    var autoComplete: Bool {
        get { d.object(forKey: "ns.autoComplete") == nil ? true : d.bool(forKey: "ns.autoComplete") }
        set { d.set(newValue, forKey: "ns.autoComplete") }
    }
    var autoMacro: Bool {
        get { d.object(forKey: "ns.autoMacro") == nil ? true : d.bool(forKey: "ns.autoMacro") }
        set { d.set(newValue, forKey: "ns.autoMacro") }
    }
    var autoLearn: Bool {
        get { d.object(forKey: "ns.autoLearn") == nil ? true : d.bool(forKey: "ns.autoLearn") }
        set { d.set(newValue, forKey: "ns.autoLearn") }
    }
    var learnHour: Int {
        get { d.object(forKey: "ns.learnHour") == nil ? 9 : d.integer(forKey: "ns.learnHour") }
        set { d.set(newValue, forKey: "ns.learnHour") }
    }
    var learnMinute: Int {
        get { d.object(forKey: "ns.learnMinute") == nil ? 0 : d.integer(forKey: "ns.learnMinute") }
        set { d.set(newValue, forKey: "ns.learnMinute") }
    }
    var biometricLock: Bool {
        get { d.object(forKey: "ns.biometricLock") == nil ? true : d.bool(forKey: "ns.biometricLock") }
        set { d.set(newValue, forKey: "ns.biometricLock") }
    }
    var autoInfoGap: Bool {
        get { d.object(forKey: "ns.autoInfoGap") == nil ? true : d.bool(forKey: "ns.autoInfoGap") }
        set { d.set(newValue, forKey: "ns.autoInfoGap") }
    }
    var infoGapHour: Int {
        get { d.object(forKey: "ns.infoGapHour") == nil ? 12 : d.integer(forKey: "ns.infoGapHour") }
        set { d.set(newValue, forKey: "ns.infoGapHour") }
    }
    var infoGapMinute: Int {
        get { d.object(forKey: "ns.infoGapMinute") == nil ? 0 : d.integer(forKey: "ns.infoGapMinute") }
        set { d.set(newValue, forKey: "ns.infoGapMinute") }
    }
    var btcInterval: Double {
        get { d.object(forKey: "ns.btcInterval") == nil ? 2.0 : d.double(forKey: "ns.btcInterval") }
        set { d.set(newValue, forKey: "ns.btcInterval") }
    }
    var newsInterval: Double {
        get { d.object(forKey: "ns.newsInterval") == nil ? 300.0 : d.double(forKey: "ns.newsInterval") }
        set { d.set(newValue, forKey: "ns.newsInterval") }
    }
    var macroInterval: Double {
        get { d.object(forKey: "ns.macroInterval") == nil ? 300.0 : d.double(forKey: "ns.macroInterval") }
        set { d.set(newValue, forKey: "ns.macroInterval") }
    }
    var showProgress: Bool {
        get { d.object(forKey: "ns.showProgress") == nil ? true : d.bool(forKey: "ns.showProgress") }
        set { d.set(newValue, forKey: "ns.showProgress") }
    }
    var showMonth: Bool {
        get { d.object(forKey: "ns.showMonth") == nil ? true : d.bool(forKey: "ns.showMonth") }
        set { d.set(newValue, forKey: "ns.showMonth") }
    }
    var backgroundEffect: String {
        get { d.string(forKey: "ns.backgroundEffect") ?? "snow" }
        set { d.set(newValue, forKey: "ns.backgroundEffect") }
    }
    var theme: String {
        get { d.string(forKey: "ns.theme") ?? "mono" }
        set { d.set(newValue, forKey: "ns.theme") }
    }
    var language: String {
        get { d.string(forKey: "ns.language") ?? "zh" }
        set { d.set(newValue, forKey: "ns.language") }
    }
    var miniMode: Bool {
        get { d.bool(forKey: "ns.miniMode") }
        set { d.set(newValue, forKey: "ns.miniMode") }
    }
    var waterInterval: Double {
        get { d.double(forKey: "ns.waterInterval") }
        set { d.set(newValue, forKey: "ns.waterInterval") }
    }
    var standInterval: Double {
        get { d.double(forKey: "ns.standInterval") }
        set { d.set(newValue, forKey: "ns.standInterval") }
    }
    var clipboardEnabled: Bool {
        get { d.object(forKey: "ns.clipboardEnabled") == nil ? true : d.bool(forKey: "ns.clipboardEnabled") }
        set { d.set(newValue, forKey: "ns.clipboardEnabled") }
    }
    var marqueeText: String {
        get {
            let v = d.string(forKey: "ns.marqueeText") ?? ""
            return v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? "保持热爱，奔赴山海。 | 慢慢来，比较快。 | 你正在成为更厉害的自己。"
                : v
        }
        set { d.set(newValue, forKey: "ns.marqueeText") }
    }
    var launchAtLogin: Bool {
        get { d.bool(forKey: "ns.launchAtLogin") }
        set { d.set(newValue, forKey: "ns.launchAtLogin") }
    }
    var keywordAlertsEnabled: Bool {
        get { d.object(forKey: "ns.keywordAlerts") == nil ? true : d.bool(forKey: "ns.keywordAlerts") }
        set { d.set(newValue, forKey: "ns.keywordAlerts") }
    }
    var keywords: String {
        get { d.string(forKey: "ns.keywords") ?? "OpenAI, Claude, Musk, 非农, FOMC" }
        set { d.set(newValue, forKey: "ns.keywords") }
    }
    var btcAbove: Double {
        get { d.double(forKey: "ns.btcAbove") }
        set { d.set(newValue, forKey: "ns.btcAbove") }
    }
    var btcBelow: Double {
        get { d.double(forKey: "ns.btcBelow") }
        set { d.set(newValue, forKey: "ns.btcBelow") }
    }
    var btcChangePct: Double {
        get { d.double(forKey: "ns.btcChangePct") }
        set { d.set(newValue, forKey: "ns.btcChangePct") }
    }
    var countdownTitle: String {
        get { d.string(forKey: "ns.countdownTitle") ?? "2027 中考" }
        set { d.set(newValue, forKey: "ns.countdownTitle") }
    }
    var countdownDate: String {
        get { d.string(forKey: "ns.countdownDate") ?? "2027-06-30 08:30" }
        set { d.set(newValue, forKey: "ns.countdownDate") }
    }

    func keywordList() -> [String] {
        keywords.split(whereSeparator: { $0 == "," || $0 == "，" || $0 == " " || $0 == "、" || $0 == "\n" })
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    func isQuietNow(_ now: Date = Date()) -> Bool {
        guard quietEnabled else { return false }
        let h = Calendar.current.component(.hour, from: now)
        if quietStart == quietEnd { return false }
        if quietStart > quietEnd { return h >= quietStart || h < quietEnd }
        return h >= quietStart && h < quietEnd
    }

    func reset() {
        let keys = ["ns.soundName", "ns.soundVolume", "ns.quietEnabled", "ns.quietStart", "ns.quietEnd",
                    "ns.autoComplete", "ns.autoMacro", "ns.autoLearn", "ns.learnHour", "ns.learnMinute",
                    "ns.autoInfoGap", "ns.infoGapHour", "ns.infoGapMinute", "ns.biometricLock",
                    "ns.btcInterval", "ns.newsInterval", "ns.macroInterval", "ns.showProgress", "ns.showMonth",
                    "ns.keywordAlerts", "ns.keywords", "ns.btcAbove", "ns.btcBelow", "ns.btcChangePct",
                    "ns.countdownTitle", "ns.countdownDate", "ns.backgroundEffect", "ns.marqueeText",
                    "ns.theme", "ns.miniMode", "ns.waterInterval", "ns.standInterval", "ns.clipboardEnabled",
                    "ns.language"]
        keys.forEach { d.removeObject(forKey: $0) }
    }

    func notifyChanged() {
        NotificationCenter.default.post(name: .notchSettingsChanged, object: nil)
    }
}

final class SettingsWindowController: NSObject, NSWindowDelegate, NSTextFieldDelegate, NSTextViewDelegate {
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 470, height: 900),
                          styleMask: [.titled, .closable, .miniaturizable],
                          backing: .buffered, defer: false)
    var onTestSound: (() -> Void)?
    var onTestComplete: (() -> Void)?
    var onOpenExtensions: (() -> Void)?
    var onLanguageChanged: (() -> Void)?
    var onLaunchToggle: ((Bool) -> String?)?
    var onInstallUpdate: (() -> String?)?

    let soundPopup = NSPopUpButton()
    let volumeSlider = NSSlider()
    let quietCheck = NSButton(checkboxWithTitle: "夜间免打扰", target: nil, action: nil)
    let quietStartPopup = NSPopUpButton()
    let quietEndPopup = NSPopUpButton()
    let completeCheck = NSButton(checkboxWithTitle: "任务完成弹窗", target: nil, action: nil)
    let macroCheck = NSButton(checkboxWithTitle: "宏观到点弹窗", target: nil, action: nil)
    let learnCheck = NSButton(checkboxWithTitle: "学习日报弹窗", target: nil, action: nil)
    let learnHourPopup = NSPopUpButton()
    let learnMinutePopup = NSPopUpButton()
    let infoGapCheck = NSButton(checkboxWithTitle: "信息差日报弹窗", target: nil, action: nil)
    let infoGapHourPopup = NSPopUpButton()
    let infoGapMinutePopup = NSPopUpButton()
    let biometricCheck = NSButton(checkboxWithTitle: "指纹隐私锁（行情 / AI 影响 / R1 / 缠论）", target: nil, action: nil)
    let btcPopup = NSPopUpButton()
    let newsPopup = NSPopUpButton()
    let macroPopup = NSPopUpButton()
    let showProgressCheck = NSButton(checkboxWithTitle: "显示工作进度条", target: nil, action: nil)
    let showMonthCheck = NSButton(checkboxWithTitle: "显示月历", target: nil, action: nil)
    let effectPopup = NSPopUpButton()
    let marqueeField = NSTextView()
    let marqueeCountLabel = NSTextField(labelWithString: "")
    private var marqueeSaveWork: DispatchWorkItem?
    let keywordCheck = NSButton(checkboxWithTitle: "关注关键词提醒", target: nil, action: nil)
    let keywordsField = NSTextField()
    let btcAboveField = NSTextField()
    let btcBelowField = NSTextField()
    let btcPctField = NSTextField()
    let countdownTitleField = NSTextField()
    let countdownDateField = NSTextField()
    let languagePopup = NSPopUpButton()
    private var syncing = false
    let launchCheck = NSButton(checkboxWithTitle: "登录时自动启动（开机自启）", target: nil, action: nil)
    let versionLabel = NSTextField(labelWithString: "")
    let statusLabel = NSTextField(labelWithString: "")
    let alertStatusLabel = NSTextField(wrappingLabelWithString: "")
    let resetButton = NSButton(title: "恢复默认", target: nil, action: nil)

    override init() {
        super.init()
        window.title = "NotchStats · 设置"
        window.level = .floating
        window.appearance = NSAppearance(named: .darkAqua)
        window.isReleasedWhenClosed = false
        window.center()
        window.delegate = self

        let root = NSView()
        root.translatesAutoresizingMaskIntoConstraints = false
        window.contentView = root
        let scroll = NSScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.drawsBackground = false
        scroll.borderType = .noBorder
        root.addSubview(scroll)
        let doc = NSView()
        doc.translatesAutoresizingMaskIntoConstraints = false
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        doc.addSubview(stack)
        scroll.documentView = doc
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: root.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: root.bottomAnchor),
            doc.widthAnchor.constraint(equalTo: scroll.contentView.widthAnchor),
            stack.topAnchor.constraint(equalTo: doc.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: doc.leadingAnchor, constant: 22),
            stack.trailingAnchor.constraint(equalTo: doc.trailingAnchor, constant: -22),
            stack.bottomAnchor.constraint(equalTo: doc.bottomAnchor, constant: -16)
        ])

        func section(_ title: String) {
            let l = NSTextField(labelWithString: title)
            l.font = NSFont.systemFont(ofSize: 12, weight: .semibold)
            l.textColor = Daisy.accent
            stack.addArrangedSubview(l)
            stack.setCustomSpacing(4, after: l)
        }
        func row(_ views: [NSView]) {
            let r = NSStackView(views: views)
            r.orientation = .horizontal
            r.alignment = .centerY
            r.spacing = 8
            stack.addArrangedSubview(r)
        }
        func label(_ s: String, w: CGFloat = 90) -> NSTextField {
            let l = NSTextField(labelWithString: s)
            l.font = NSFont.systemFont(ofSize: 12)
            l.textColor = NSColor.white.withAlphaComponent(0.78)
            l.widthAnchor.constraint(equalToConstant: w).isActive = true
            return l
        }

        // 界面语言（顶部，不占 section 高度）
        languagePopup.addItems(withTitles: ["中文", "English"])
        languagePopup.target = self; languagePopup.action = #selector(languageChanged)
        row([label("语言", w: 90), languagePopup])

        // 提醒声音
        section("提醒声音")
        for n in ["Ping", "Glass", "Tink", "关闭"] { soundPopup.addItem(withTitle: n) }
        soundPopup.target = self; soundPopup.action = #selector(soundChanged)
        volumeSlider.minValue = 0.1; volumeSlider.maxValue = 1.0
        volumeSlider.trackFillColor = Daisy.primary
        volumeSlider.target = self; volumeSlider.action = #selector(volumeChanged)
        let testBtn = NSButton(title: "测试叮一声", target: self, action: #selector(testSound))
        row([label("提示音"), soundPopup, testBtn])
        row([label("音量"), volumeSlider])
        quietCheck.target = self; quietCheck.action = #selector(quietChanged)
        for h in 0..<24 { quietStartPopup.addItem(withTitle: String(format: "%02d:00", h)) }
        for h in 0..<24 { quietEndPopup.addItem(withTitle: String(format: "%02d:00", h)) }
        quietStartPopup.target = self; quietStartPopup.action = #selector(quietChanged)
        quietEndPopup.target = self; quietEndPopup.action = #selector(quietChanged)
        row([quietCheck, quietStartPopup, label("到", w: 20), quietEndPopup])

        section("最近提醒状态")
        alertStatusLabel.font = NSFont.systemFont(ofSize: 11)
        alertStatusLabel.textColor = NSColor.white.withAlphaComponent(0.72)
        alertStatusLabel.maximumNumberOfLines = 2
        alertStatusLabel.preferredMaxLayoutWidth = 400
        alertStatusLabel.widthAnchor.constraint(equalToConstant: 400).isActive = true
        let testCompleteBtn = NSButton(title: "测试任务完成提醒", target: self, action: #selector(testComplete))
        row([alertStatusLabel])
        row([testCompleteBtn])

        // 自动弹窗
        section("自动弹窗")
        for (b, sel) in [(completeCheck, #selector(autoChanged)), (macroCheck, #selector(autoChanged)), (learnCheck, #selector(autoChanged))] {
            b.target = self; b.action = sel
        }
        row([completeCheck, macroCheck, learnCheck])
        for h in 0..<24 { learnHourPopup.addItem(withTitle: String(format: "%02d", h)) }
        for m in stride(from: 0, through: 55, by: 5) { learnMinutePopup.addItem(withTitle: String(format: "%02d", m)) }
        learnHourPopup.target = self; learnHourPopup.action = #selector(learnTimeChanged)
        learnMinutePopup.target = self; learnMinutePopup.action = #selector(learnTimeChanged)
        row([label("学习日报时间"), learnHourPopup, label(":", w: 10), learnMinutePopup])
        for h in 0..<24 { infoGapHourPopup.addItem(withTitle: String(format: "%02d", h)) }
        for m in stride(from: 0, through: 55, by: 5) { infoGapMinutePopup.addItem(withTitle: String(format: "%02d", m)) }
        infoGapCheck.target = self; infoGapCheck.action = #selector(autoChanged)
        infoGapHourPopup.target = self; infoGapHourPopup.action = #selector(infoGapTimeChanged)
        infoGapMinutePopup.target = self; infoGapMinutePopup.action = #selector(infoGapTimeChanged)
        row([infoGapCheck, infoGapHourPopup, label(":", w: 10), infoGapMinutePopup])
        biometricCheck.target = self; biometricCheck.action = #selector(biometricChanged)
        row([biometricCheck])

        // 刷新
        section("刷新间隔")
        for (t, v) in [("1 秒", 1.0), ("2 秒", 2.0), ("3 秒", 3.0), ("5 秒", 5.0), ("10 秒", 10.0)] { btcPopup.addItem(withTitle: t); btcPopup.lastItem?.tag = Int(v) }
        for (t, v) in [("1 分钟", 60.0), ("3 分钟", 180.0), ("5 分钟", 300.0), ("10 分钟", 600.0), ("15 分钟", 900.0)] {
            newsPopup.addItem(withTitle: t); macroPopup.addItem(withTitle: t)
            newsPopup.lastItem?.tag = Int(v); macroPopup.lastItem?.tag = Int(v)
        }
        for p in [btcPopup, newsPopup, macroPopup] { p.target = self; p.action = #selector(intervalChanged) }
        row([label("币种行情"), btcPopup])
        row([label("AI 新闻"), newsPopup])
        row([label("宏观数据"), macroPopup])

        // 显示
        section("系统页显示")
        showProgressCheck.target = self; showProgressCheck.action = #selector(displayChanged)
        showMonthCheck.target = self; showMonthCheck.action = #selector(displayChanged)
        row([showProgressCheck, showMonthCheck])

        section("背景天气效果")
        for t in ["雪（默认）", "雨", "日出", "月亮", "根据时间", "关闭"] { effectPopup.addItem(withTitle: t) }
        effectPopup.target = self; effectPopup.action = #selector(effectChanged)
        row([label("面板背景", w: 90), effectPopup])
        let effectHint = NSTextField(labelWithString: "默认下雪；「根据时间」按 05–08 日出 / 19–05 月亮 / 其他时间雪；双击雪可清除积雪")
        effectHint.font = NSFont.systemFont(ofSize: 10)
        effectHint.textColor = NSColor.white.withAlphaComponent(0.42)
        stack.addArrangedSubview(effectHint)

        section("跑马灯格言")
        marqueeField.isEditable = true
        marqueeField.isSelectable = true
        marqueeField.isRichText = false
        marqueeField.importsGraphics = false
        marqueeField.allowsUndo = true
        marqueeField.font = NSFont.systemFont(ofSize: 11.5)
        marqueeField.textColor = NSColor.white.withAlphaComponent(0.9)
        marqueeField.insertionPointColor = .white
        marqueeField.drawsBackground = false
        marqueeField.textContainerInset = NSSize(width: 7, height: 7)
        marqueeField.isHorizontallyResizable = false
        marqueeField.isVerticallyResizable = true
        marqueeField.autoresizingMask = [.width]
        marqueeField.textContainer?.widthTracksTextView = true
        marqueeField.textContainer?.containerSize = NSSize(width: 336, height: CGFloat.greatestFiniteMagnitude)
        marqueeField.delegate = self
        let marqueeScroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: 350, height: 88))
        marqueeScroll.hasVerticalScroller = true
        marqueeScroll.autohidesScrollers = true
        marqueeScroll.scrollerStyle = .overlay
        marqueeScroll.drawsBackground = true
        marqueeScroll.backgroundColor = NSColor.white.withAlphaComponent(0.06)
        marqueeScroll.borderType = .noBorder
        marqueeScroll.wantsLayer = true
        marqueeScroll.layer?.cornerRadius = 7
        marqueeScroll.layer?.borderWidth = 0.8
        marqueeScroll.layer?.borderColor = NSColor.white.withAlphaComponent(0.12).cgColor
        marqueeField.frame = NSRect(x: 0, y: 0, width: 338, height: 88)
        marqueeScroll.documentView = marqueeField
        marqueeScroll.widthAnchor.constraint(equalToConstant: 350).isActive = true
        marqueeScroll.heightAnchor.constraint(equalToConstant: 88).isActive = true
        row([label("格言", w: 44), marqueeScroll])
        marqueeCountLabel.font = NSFont.systemFont(ofSize: 9.5)
        marqueeCountLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        stack.addArrangedSubview(marqueeCountLabel)
        let marqueeHint = NSTextField(labelWithString: "字数不限（1000 / 10000 字都可以）；多句用 | 或换行分隔，留空恢复默认；会显示在首页进度条下方自动循环，长文完整滚一圈会比较久")
        marqueeHint.font = NSFont.systemFont(ofSize: 10)
        marqueeHint.textColor = NSColor.white.withAlphaComponent(0.42)
        marqueeHint.maximumNumberOfLines = 2
        marqueeHint.lineBreakMode = .byWordWrapping
        marqueeHint.cell?.wraps = true
        marqueeHint.cell?.isScrollable = false
        stack.addArrangedSubview(marqueeHint)

        // 关注 + 到价 + 倒计时
        section("关注关键词 + 到价提醒")
        keywordCheck.target = self; keywordCheck.action = #selector(rulesChanged)
        row([keywordCheck])
        keywordsField.placeholderString = "OpenAI, Claude, Musk, 非农, FOMC（逗号/空格分隔）"
        keywordsField.font = NSFont.systemFont(ofSize: 11.5)
        keywordsField.delegate = self
        keywordsField.target = self; keywordsField.action = #selector(rulesChanged)
        for f in [keywordsField, btcAboveField, btcBelowField, btcPctField, countdownTitleField, countdownDateField] {
            f.delegate = self
            f.target = self
            f.action = #selector(rulesChanged)
            f.font = NSFont.systemFont(ofSize: 11.5)
        }
        keywordsField.widthAnchor.constraint(equalToConstant: 350).isActive = true
        row([keywordsField])
        btcAboveField.placeholderString = "高于 $（0=关）"
        btcBelowField.placeholderString = "低于 $（0=关）"
        btcPctField.placeholderString = "24h 涨跌 ±%（0=关）"
        for f in [btcAboveField, btcBelowField, btcPctField] { f.widthAnchor.constraint(equalToConstant: 105).isActive = true }
        row([label("BTC 到价", w: 80), btcAboveField, btcBelowField, btcPctField])
        section("专注 + 自定义倒计时")
        countdownTitleField.placeholderString = "倒计时名称，如：期末考试"
        countdownDateField.placeholderString = "2027-01-10 09:00"
        countdownTitleField.widthAnchor.constraint(equalToConstant: 160).isActive = true
        countdownDateField.widthAnchor.constraint(equalToConstant: 160).isActive = true
        row([label("自定义倒计时", w: 90), countdownTitleField, countdownDateField])

        // 系统
        section("系统")
        versionLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 10.5, weight: .medium)
        versionLabel.textColor = NSColor.white.withAlphaComponent(0.55)
        row([versionLabel])
        launchCheck.target = self; launchCheck.action = #selector(launchChanged)
        row([launchCheck])
        statusLabel.font = NSFont.systemFont(ofSize: 10.5)
        statusLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        stack.addArrangedSubview(statusLabel)
        resetButton.target = self; resetButton.action = #selector(resetClicked)
        let updateButton = NSButton(title: "安装项目新版并重启", target: self, action: #selector(installUpdateClicked))
        updateButton.bezelColor = Daisy.primary
        let closeBtn = NSButton(title: "关闭", target: self, action: #selector(closeClicked))
        let extButton = NSButton(title: "扩展中心…", target: self, action: #selector(openExtensionsClicked))
        row([extButton, updateButton, resetButton, closeBtn])

        sync()
    }

    func show() {
        sync()
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func sync() {
        syncing = true
        defer { syncing = false }
        let s = SettingsStore.shared
        soundPopup.selectItem(withTitle: s.soundName == "Off" ? "关闭" : s.soundName)
        volumeSlider.doubleValue = s.soundVolume
        quietCheck.state = s.quietEnabled ? .on : .off
        quietStartPopup.selectItem(at: max(0, min(23, s.quietStart)))
        quietEndPopup.selectItem(at: max(0, min(23, s.quietEnd)))
        completeCheck.state = s.autoComplete ? .on : .off
        macroCheck.state = s.autoMacro ? .on : .off
        learnCheck.state = s.autoLearn ? .on : .off
        learnHourPopup.selectItem(at: max(0, min(23, s.learnHour)))
        learnMinutePopup.selectItem(at: max(0, min(11, s.learnMinute / 5)))
        infoGapCheck.state = s.autoInfoGap ? .on : .off
        infoGapHourPopup.selectItem(at: max(0, min(23, s.infoGapHour)))
        infoGapMinutePopup.selectItem(at: max(0, min(11, s.infoGapMinute / 5)))
        biometricCheck.state = s.biometricLock ? .on : .off
        btcPopup.selectItem(at: max(0, [1.0, 2.0, 3.0, 5.0, 10.0].firstIndex(of: s.btcInterval) ?? 1))
        newsPopup.selectItem(at: max(0, [60.0, 180.0, 300.0, 600.0, 900.0].firstIndex(of: s.newsInterval) ?? 2))
        macroPopup.selectItem(at: max(0, [60.0, 180.0, 300.0, 600.0, 900.0].firstIndex(of: s.macroInterval) ?? 2))
        showProgressCheck.state = s.showProgress ? .on : .off
        showMonthCheck.state = s.showMonth ? .on : .off
        let effectValues = ["snow", "rain", "sunrise", "moon", "auto", "off"]
        effectPopup.selectItem(at: max(0, effectValues.firstIndex(of: s.backgroundEffect) ?? 0))
        marqueeField.string = s.marqueeText
        updateMarqueeCount()
        keywordCheck.state = s.keywordAlertsEnabled ? .on : .off
        keywordsField.stringValue = s.keywords
        btcAboveField.stringValue = s.btcAbove > 0 ? String(format: "%.0f", s.btcAbove) : ""
        btcBelowField.stringValue = s.btcBelow > 0 ? String(format: "%.0f", s.btcBelow) : ""
        btcPctField.stringValue = s.btcChangePct > 0 ? String(format: "%.1f", s.btcChangePct) : ""
        countdownTitleField.stringValue = s.countdownTitle
        countdownDateField.stringValue = s.countdownDate
        languagePopup.selectItem(at: s.language == "en" ? 1 : 0)
        keywordsField.placeholderString = s.language == "en" ? "OpenAI, Claude, Musk, NFP, FOMC" : "OpenAI, Claude, Musk, 非农, FOMC（逗号/空格分隔）"
        launchCheck.state = s.launchAtLogin ? .on : .off
        versionLabel.stringValue = "当前构建：\(currentBuildVersion())"
        alertStatusLabel.stringValue = AlertStatusStore.shared.displayText()
    }

    @objc func soundChanged() {
        let t = soundPopup.titleOfSelectedItem ?? "Ping"
        SettingsStore.shared.soundName = (t == "关闭") ? "Off" : t
        SettingsStore.shared.notifyChanged()
    }
    @objc func volumeChanged() {
        SettingsStore.shared.soundVolume = volumeSlider.doubleValue
        SettingsStore.shared.notifyChanged()
    }
    @objc func testSound() { onTestSound?() }
    @objc func testComplete() {
        onTestComplete?()
        sync()
    }
    @objc func installUpdateClicked() {
        if let err = onInstallUpdate?() {
            statusLabel.stringValue = err
            statusLabel.textColor = Daisy.danger
        } else {
            statusLabel.stringValue = "正在编译并安装项目新版，NotchStats会自动重启…"
            statusLabel.textColor = Daisy.accent
        }
    }
    @objc func quietChanged() {
        let s = SettingsStore.shared
        s.quietEnabled = quietCheck.state == .on
        s.quietStart = quietStartPopup.indexOfSelectedItem
        s.quietEnd = quietEndPopup.indexOfSelectedItem
        s.notifyChanged()
    }
    @objc func biometricChanged() {
        let want = biometricCheck.state == .on
        if !want {
            // 关闭必须验证指纹/密码；先保持勾选，验证失败就恢复
            biometricCheck.state = .on
            alertStatusLabel.stringValue = Localization.language == "en" ? "Verify Touch ID to disable fingerprint lock…" : "正在验证指纹以关闭隐私锁…"
            BiometricLock.shared.authenticate(reason: Localization.language == "en" ? "Disable fingerprint privacy lock" : "关闭指纹隐私锁") { [weak self] ok, err in
                guard let self = self else { return }
                if ok {
                    SettingsStore.shared.biometricLock = false
                    self.biometricCheck.state = .off
                    self.alertStatusLabel.stringValue = Localization.language == "en" ? "Fingerprint lock disabled." : "指纹隐私锁已关闭。"
                    SettingsStore.shared.notifyChanged()
                } else {
                    self.biometricCheck.state = .on
                    self.alertStatusLabel.stringValue = (Localization.language == "en" ? "Not disabled: " : "未关闭：") + (err ?? "")
                }
            }
            return
        }
        SettingsStore.shared.biometricLock = true
        BiometricLock.shared.lockNow()
        SettingsStore.shared.notifyChanged()
    }
    @objc func autoChanged() {
        let s = SettingsStore.shared
        s.autoComplete = completeCheck.state == .on
        s.autoMacro = macroCheck.state == .on
        s.autoLearn = learnCheck.state == .on
        s.autoInfoGap = infoGapCheck.state == .on
        s.notifyChanged()
    }
    @objc func infoGapTimeChanged() {
        let s = SettingsStore.shared
        s.infoGapHour = infoGapHourPopup.indexOfSelectedItem
        s.infoGapMinute = infoGapMinutePopup.indexOfSelectedItem * 5
        s.notifyChanged()
    }
    @objc func learnTimeChanged() {
        let s = SettingsStore.shared
        s.learnHour = learnHourPopup.indexOfSelectedItem
        s.learnMinute = learnMinutePopup.indexOfSelectedItem * 5
        s.notifyChanged()
    }
    @objc func intervalChanged() {
        let s = SettingsStore.shared
        s.btcInterval = [1.0, 2.0, 3.0, 5.0, 10.0][max(0, btcPopup.indexOfSelectedItem)]
        s.newsInterval = [60.0, 180.0, 300.0, 600.0, 900.0][max(0, newsPopup.indexOfSelectedItem)]
        s.macroInterval = [60.0, 180.0, 300.0, 600.0, 900.0][max(0, macroPopup.indexOfSelectedItem)]
        s.notifyChanged()
    }
    @objc func displayChanged() {
        let s = SettingsStore.shared
        s.showProgress = showProgressCheck.state == .on
        s.showMonth = showMonthCheck.state == .on
        s.notifyChanged()
    }
    @objc func effectChanged() {
        let values = ["snow", "rain", "sunrise", "moon", "auto", "off"]
        SettingsStore.shared.backgroundEffect = values[max(0, min(values.count - 1, effectPopup.indexOfSelectedItem))]
        SettingsStore.shared.notifyChanged()
    }

    private func updateMarqueeCount() {
        marqueeCountLabel.stringValue = "共 \(marqueeField.string.count) 字 · 不限字数 · 多句用 | 或换行分隔"
    }
    private func saveMarqueeNow() {
        marqueeSaveWork?.cancel()
        marqueeSaveWork = nil
        SettingsStore.shared.marqueeText = marqueeField.string
        SettingsStore.shared.notifyChanged()
    }
    func textDidChange(_ notification: Notification) {
        guard let tv = notification.object as? NSTextView, tv === marqueeField else { return }
        updateMarqueeCount()
        guard !syncing else { return }
        marqueeSaveWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            SettingsStore.shared.marqueeText = self.marqueeField.string
            SettingsStore.shared.notifyChanged()
        }
        marqueeSaveWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
    }

    @objc func launchChanged() {
        let on = launchCheck.state == .on
        if let err = onLaunchToggle?(on) {
            statusLabel.stringValue = err
            launchCheck.state = on ? .off : .on
            return
        }
        SettingsStore.shared.launchAtLogin = on
        statusLabel.stringValue = on ? "开机自启已开启（可在系统设置 → 通用 → 登录项中确认）" : "开机自启已关闭"
        SettingsStore.shared.notifyChanged()
    }
    @objc func resetClicked() {
        SettingsStore.shared.reset()
        sync()
        SettingsStore.shared.notifyChanged()
    }
    func saveRules() {
        let s = SettingsStore.shared
        s.keywordAlertsEnabled = keywordCheck.state == .on
        s.keywords = keywordsField.stringValue
        s.btcAbove = Double(btcAboveField.stringValue.trimmingCharacters(in: .whitespaces)) ?? 0
        s.btcBelow = Double(btcBelowField.stringValue.trimmingCharacters(in: .whitespaces)) ?? 0
        s.btcChangePct = Double(btcPctField.stringValue.trimmingCharacters(in: .whitespaces)) ?? 0
        s.countdownTitle = countdownTitleField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        s.countdownDate = countdownDateField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        s.marqueeText = marqueeField.string
        marqueeSaveWork?.cancel(); marqueeSaveWork = nil
        s.notifyChanged()
    }

    @objc func rulesChanged() { saveRules() }

    func controlTextDidEndEditing(_ obj: Notification) { saveRules() }

    func windowWillClose(_ notification: Notification) { saveRules() }

    @objc func languageChanged() {
        guard !syncing else { return }
        let lang = languagePopup.indexOfSelectedItem == 1 ? "en" : "zh"
        guard lang != SettingsStore.shared.language else { return }
        SettingsStore.shared.language = lang
        SettingsStore.shared.notifyChanged()
        statusLabel.stringValue = lang == "en" ? "Language saved. Restarting…" : "语言已保存，正在重启应用…"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in self?.onLanguageChanged?() }
    }

    @objc func openExtensionsClicked() {
        onOpenExtensions?()
    }

    @objc func closeClicked() {
        saveRules()
        window.close()
    }
}

// MARK: - 安全内存整理（只正常退出用户勾选的 App；不删文件、不杀进程）
struct MemoryCandidate {
    let app: NSRunningApplication
    let name: String
    let memoryBytes: UInt64
    let isActive: Bool
    let isBrowser: Bool
    let isDocApp: Bool
    let recommended: Bool
}

final class MemoryCleaner {
    static let shared = MemoryCleaner()

    static func isRecommended(memoryBytes: UInt64, isActive: Bool, isBrowser: Bool, isDocApp: Bool) -> Bool {
        !isActive && !isBrowser && !isDocApp && memoryBytes >= 400 * 1024 * 1024
    }

    private let protectedBundleIDs: Set<String> = [
        "com.deepseek.dsh", "com.openai.codex",
        "com.apple.finder", "com.apple.dock", "com.apple.SystemUIServer",
        "com.apple.controlcenter", "com.apple.notificationcenterui",
        "com.apple.Spotlight", "com.apple.loginwindow", "com.apple.Terminal",
        "com.googlecode.iterm2", "dev.warp.Warp-Stable",
        "io.github.setube.GitHub-Chinese", "com.apple.WindowServer"
    ]
    private let protectedNameWords = ["deepseek", "codex", "chatgpt", "terminal", "iterm", "warp", "NotchStats", "notchstats", "finder", "访达", "github chinese"]
    private let protectedExactNames = ["DeepSeek Harness", "ChatGPT", "Codex", "Terminal", "iTerm2", "Warp", "Finder", "访达", "NotchStats", "GitHub Chinese"]
    private let browserBundles: Set<String> = ["com.apple.Safari", "com.google.Chrome", "org.mozilla.firefox", "com.microsoft.edgemac", "company.thebrowser.Browser", "com.brave.Browser", "com.operasoftware.Opera", "com.vivaldi.Vivaldi"]
    private let docBundleWords = ["word", "pages", "keynote", "numbers", "excel", "notion", "obsidian", "typora", "ulysses", "scrivener", "bear"]

    private func isProtected(_ app: NSRunningApplication) -> Bool {
        if app.processIdentifier == getpid() { return true }
        if let bid = app.bundleIdentifier, protectedBundleIDs.contains(bid) { return true }
        if let bid = app.bundleIdentifier, bid == Bundle.main.bundleIdentifier { return true }
        let name = (app.localizedName ?? "").lowercased()
        if protectedExactNames.contains(where: { name == $0.lowercased() }) { return true }
        if protectedNameWords.contains(where: { name.contains($0) }) { return true }
        return false
    }

    private func isBrowser(_ app: NSRunningApplication) -> Bool {
        if let bid = app.bundleIdentifier, browserBundles.contains(bid) { return true }
        let name = (app.localizedName ?? "").lowercased()
        return ["safari", "chrome", "firefox", "edge", "arc", "brave", "opera", "vivaldi"].contains(where: { name.contains($0) })
    }

    private func isDocApp(_ app: NSRunningApplication) -> Bool {
        let name = (app.localizedName ?? "").lowercased()
        if docBundleWords.contains(where: { name.contains($0) }) { return true }
        if let bid = app.bundleIdentifier?.lowercased(), docBundleWords.contains(where: { bid.contains($0) }) { return true }
        return false
    }

    /// 读取所有进程的 RSS，并按父子关系汇总成每个 App 的内存（包含 Helper 子进程）。
    private func memoryByAppTree() -> [pid_t: UInt64] {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/ps")
        p.arguments = ["-axo", "pid=,ppid=,rss="]
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = FileHandle.nullDevice
        do { try p.run() } catch { return [:] }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        guard let text = String(data: data, encoding: .utf8) else { return [:] }
        var rows: [pid_t: (ppid: pid_t, rss: UInt64)] = [:]
        for line in text.split(separator: "\n") {
            let parts = line.split(whereSeparator: { $0 == " " || $0 == "\t" }).map(String.init)
            guard parts.count >= 3, let pid = pid_t(parts[0]), let ppid = pid_t(parts[1]), let kb = UInt64(parts[2]) else { continue }
            rows[pid] = (ppid, kb * 1024)
        }
        var children: [pid_t: [pid_t]] = [:]
        for (pid, row) in rows { children[row.ppid, default: []].append(pid) }
        var cache: [pid_t: UInt64] = [:]
        func sum(_ pid: pid_t, _ seen: inout Set<pid_t>) -> UInt64 {
            if let v = cache[pid] { return v }
            if seen.contains(pid) { return 0 }
            seen.insert(pid)
            var total = rows[pid]?.rss ?? 0
            for c in children[pid] ?? [] { total &+= sum(c, &seen) }
            seen.remove(pid)
            cache[pid] = total
            return total
        }
        var out: [pid_t: UInt64] = [:]
        for pid in rows.keys {
            var seen: Set<pid_t> = []
            out[pid] = sum(pid, &seen)
        }
        return out
    }

    func candidates() -> [MemoryCandidate] {
        let mem = memoryByAppTree()
        let front = NSWorkspace.shared.frontmostApplication?.processIdentifier
        let apps = NSWorkspace.shared.runningApplications.filter { app in
            app.activationPolicy == .regular && !app.isTerminated && !isProtected(app)
        }
        var list: [MemoryCandidate] = apps.map { app in
            let name = app.localizedName ?? app.bundleIdentifier ?? "未知应用"
            let bytes = mem[app.processIdentifier] ?? 0
            let active = app.processIdentifier == front
            let browser = isBrowser(app)
            let doc = isDocApp(app)
            let recommended = Self.isRecommended(memoryBytes: bytes, isActive: active, isBrowser: browser, isDocApp: doc)
            return MemoryCandidate(app: app, name: name, memoryBytes: bytes, isActive: active, isBrowser: browser, isDocApp: doc, recommended: recommended)
        }
        list.sort { $0.memoryBytes > $1.memoryBytes }
        return list
    }

    /// 只发送正常退出请求；不调用 forceTerminate，不删除任何文件。
    func quit(_ selected: [MemoryCandidate]) -> (quit: [String], pending: [String]) {
        var attempted: [MemoryCandidate] = []
        var seenPIDs = Set<pid_t>()
        for c in selected {
            guard !c.app.isTerminated,
                  !isProtected(c.app),
                  c.app.processIdentifier > 0,
                  seenPIDs.insert(c.app.processIdentifier).inserted else { continue }
            attempted.append(c)
            _ = c.app.terminate()
        }
        guard !attempted.isEmpty else { return ([], []) }
        // 给 App 一点时间走正常退出流程（有未保存内容会弹保存框）。
        let deadline = Date().addingTimeInterval(1.6)
        while Date() < deadline {
            RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.15))
            if attempted.allSatisfy({ $0.app.isTerminated }) { break }
        }
        var quit: [String] = []
        var pending: [String] = []
        for c in attempted {
            if c.app.isTerminated { quit.append(c.name) } else { pending.append(c.name) }
        }
        return (quit, pending)
    }
}

// MARK: - App 说明（点「详情」看它是干嘛的、关掉有什么风险）
struct AppKnowledge {
    let summary: String
    let risk: String
}

enum MemoryAppKnowledge {
    static func info(for c: MemoryCandidate) -> AppKnowledge {
        let name = c.name.lowercased()
        let bid = (c.app.bundleIdentifier ?? "").lowercased()

        func has(_ words: [String]) -> Bool {
            words.contains { name.contains($0) || bid.contains($0) }
        }

        if has(["safari"]) {
            return AppKnowledge(summary: "Safari 是苹果自带的浏览器，用来打开网页；这里的内存包含它的网页渲染子进程。",
                                risk: "中：会关闭所有 Safari 窗口和标签。重新打开通常能恢复标签；但未提交的表单、无痕窗口、正在上传/下载的内容会丢。不删文件。")
        }
        if has(["chrome", "google chrome"]) {
            return AppKnowledge(summary: "Google Chrome 是浏览器，用来打开网页；内存包含标签页和扩展的 Helper 子进程。",
                                risk: "中：会关闭所有 Chrome 窗口/标签；重新打开可恢复标签，但未提交的表单、无痕窗口、正在下载/上传的会中断。不删文件。")
        }
        if has(["firefox", "edge", "arc", "brave", "opera", "vivaldi"]) {
            return AppKnowledge(summary: "这是一个浏览器，用来打开网页；内存包含标签页和网页渲染子进程。",
                                risk: "中：会关闭窗口/标签；多数浏览器重开可恢复标签，但未提交表单、无痕窗口、正在上传/下载的会丢。不删文件。")
        }
        if has(["visual studio code", "com.microsoft.vscode"]) || name == "code" {
            return AppKnowledge(summary: "这是 Visual Studio Code（VS Code）代码编辑器；你平时写代码、改项目、跑终端任务可能都在这里。",
                                risk: "中：会关闭 VS Code。未保存的文件会先弹保存提示；正在跑的调试、终端命令、扩展任务会中断。不确定是否在用它开发，就先别关。")
        }
        if has(["xcode"]) {
            return AppKnowledge(summary: "Xcode 是苹果的开发工具，用 Swift/Objective-C 写 Mac 或 iOS App。",
                                risk: "中：会关闭工程；未保存修改会提示，正在编译/运行/调试的任务会中断。")
        }
        if has(["intellij", "pycharm", "webstorm", "goland", "android studio", "eclipse"]) {
            return AppKnowledge(summary: "这是一个 IDE（集成开发环境），用来写代码、运行和调试项目。",
                                risk: "中：会关闭工程；未保存文件会提示，正在编译/运行/调试的任务会中断。")
        }
        if has(["arduino"]) {
            return AppKnowledge(summary: "Arduino IDE 用来写 Arduino 代码、编译并上传到开发板。",
                                risk: "中：会中断编译/上传；未保存草稿会提示保存。上传到一半断开可能需要重插开发板重试。")
        }
        if has(["wechat", "微信", "weixin"]) {
            return AppKnowledge(summary: "微信是聊天/通讯工具，也可能挂着文件传输、小程序或登录状态。",
                                risk: "中：会断开消息、语音/视频通话和小程序；聊天记录保存在本地，但未发送的输入、正在传的文件、未保存的小程序内容可能丢。")
        }
        if has(["qq", "tim"]) {
            return AppKnowledge(summary: "QQ 是聊天/通讯工具，可能挂着群消息、文件传输或语音。",
                                risk: "中：会断开消息/通话；聊天记录在本地，但未发送内容、正在传的文件、语音会中断。")
        }
        if has(["dingtalk", "钉钉", "feishu", "飞书", "slack", "discord", "telegram"]) {
            return AppKnowledge(summary: "这是一个聊天/协作/办公通讯工具，可能挂着消息、会议或文件传输。",
                                risk: "中：会断开消息、通话、会议和文件传输；未发送内容或草稿可能丢；聊天记录通常在服务器或本地保留。")
        }
        if has(["百度网盘", "baidunetdisk", "baidu netdisk"]) {
            return AppKnowledge(summary: "百度网盘负责文件上传、下载和同步；它可能在后台传文件。",
                                risk: "中：会暂停上传/下载/同步；未完成任务通常重开后可续传，但正在写的大文件可能中断。不删本地文件。")
        }
        if has(["bilibili", "哔哩哔哩", "b站"]) {
            return AppKnowledge(summary: "哔哩哔哩（B站）是视频客户端/网页，主要用来看视频。",
                                risk: "低：只是关闭窗口、停止播放；不会删视频或账号数据，风险很低。")
        }
        if has(["clash", "verge", "surge", "shadowrocket", "v2ray", "sing-box"]) {
            return AppKnowledge(summary: "这是代理/VPN 工具，负责把部分网络流量转到代理；DSH、Codex、GitHub、外网访问可能都依赖它。",
                                risk: "高：关掉后依赖代理的网络会断，GitHub/外网/部分 AI 服务可能连不上，正在执行的任务可能失败。除非你确定现在不需要代理，否则不要关。")
        }
        if has(["docker"]) {
            return AppKnowledge(summary: "Docker 用来运行容器（开发环境、数据库、服务等）；关掉会停止所有正在跑的容器。",
                                risk: "中-高：容器会停止，正在跑的服务/数据库会中断；容器内未持久化的数据可能丢。不确定有没有容器在跑，就别关。")
        }
        if has(["obs"]) {
            return AppKnowledge(summary: "OBS 用来录屏/直播。",
                                risk: "高：正在录制或直播时关掉会直接中断，录像文件可能损坏；不录制时风险低。")
        }
        if has(["notes", "备忘录"]) {
            return AppKnowledge(summary: "备忘录是苹果的笔记 App，用来记文字、清单、附件；通常会自动保存和 iCloud 同步。",
                                risk: "低-中：已保存的笔记不会丢；关掉只会停止同步，正在输入的极新内容可能要等下次打开才同步。建议先确认没有未同步的编辑。")
        }
        if has(["preview", "预览"]) {
            return AppKnowledge(summary: "预览用来打开 PDF、图片，做标注、裁剪、签名等。",
                                risk: "中：会关闭正在看的 PDF/图片；未保存的标注/编辑会弹保存提示。")
        }
        if has(["photos", "照片"]) {
            return AppKnowledge(summary: "照片 App 用来管理、导入、同步照片；可能在后台跑人脸识别/同步。",
                                risk: "低：已保存照片不会丢；关掉会停止同步/导入，正在导入的照片可能需要重开继续。")
        }
        if has(["system settings", "system preferences", "系统设置", "系统偏好"]) {
            return AppKnowledge(summary: "系统设置用来改 macOS 的偏好（网络、声音、隐私、显示器等）。",
                                risk: "低：关闭设置窗口不会撤销已保存的设置，也不会改系统；正在改但没点确认的选项可能不会生效。")
        }
        if has(["calculator", "计算器"]) {
            return AppKnowledge(summary: "计算器就是算数的工具，可能只是你刚才打开算东西。",
                                risk: "低：只会丢失当前正在算的表达式，不影响文件或系统。")
        }
        if has(["music", "音乐", "spotify", "网易云", "qq音乐", "kkbox"]) {
            return AppKnowledge(summary: "这是音乐播放器，用来听歌/播客。",
                                risk: "低：只会停止播放、关闭窗口；不会删歌曲或歌单。")
        }
        if has(["word", "excel", "powerpoint", "pages", "numbers", "keynote", "wps", "office", "notion", "obsidian", "typora", "ulysses", "scrivener", "bear", "craft"]) {
            return AppKnowledge(summary: "这是文档/办公/笔记类 App，可能开着重要文稿或项目。",
                                risk: "中-高：会关闭文档；未保存内容会先弹保存提示，但如果 App 自动保存失败或你选错，可能丢最近编辑。重要文稿建议先保存再关。")
        }
        if has(["figma", "sketch", "photoshop", "illustrator", "affinity", "blender", "final cut", "premiere", "logic pro"]) {
            return AppKnowledge(summary: "这是设计/剪辑/创作工具，可能有未保存的工程或正在渲染/导出。",
                                risk: "中-高：会关闭工程；未保存内容会提示，正在渲染/导出的文件可能中断或损坏。不确定是否在导出，就别关。")
        }
        if has(["github chinese", "io.github.setube"]) {
            return AppKnowledge(summary: "这是 GitHub 中文化扩展的宿主程序，让 GitHub 网页显示中文。",
                                risk: "低：关掉后 GitHub 网页会回到英文（扩展可能失效）；不影响仓库和代码。它已在保护名单里，不会出现在列表。")
        }
        if has(["1password", "bitwarden", "keepass", "lastpass"]) {
            return AppKnowledge(summary: "这是密码管理器，用来保存和填充账号密码。",
                                risk: "低：会锁定密码库；不影响已保存的密码，下次需要重新解锁。")
        }
        if has(["memtest"]) {
            return AppKnowledge(summary: "这是临时测试 App，用来验证内存整理流程，不是你的常用软件。",
                                risk: "低：测试完就可以退出。")
        }
        return AppKnowledge(summary: "这是一个普通 App；没有内置的专门说明，可能是一个工具、游戏、驱动或后台服务。",
                            risk: "不确定：关闭会结束它当前窗口/后台任务；如果有未保存内容会先弹提示。建议先确认它是什么、现在是否在用；不确定就先别勾选。")
    }
}

// MARK: - GitHub 开源发现（第 8 页）
final class GitHubRepo: Equatable {
    let fullName: String
    let url: String
    let desc: String
    let stars: Int
    let language: String
    let topics: [String]
    let pushedAt: String
    let weeklyStars: Int
    var zhDesc: String?
    var translating = false
    var translateFailed = false

    init(fullName: String, url: String, desc: String, stars: Int, language: String, topics: [String], pushedAt: String, weeklyStars: Int = 0) {
        self.fullName = fullName
        self.url = url
        self.desc = desc
        self.stars = stars
        self.language = language
        self.topics = topics
        self.pushedAt = pushedAt
        self.weeklyStars = weeklyStars
    }

    static func == (lhs: GitHubRepo, rhs: GitHubRepo) -> Bool {
        lhs.fullName == rhs.fullName
    }
}

// MARK: - GitHub 项目简介的中文翻译（本地缓存 + DeepSeek 批量 + MyMemory 兜底）
final class GitHubTranslationCache {
    static let shared = GitHubTranslationCache()
    private var map: [String: String] = [:]
    private let fileURL: URL = {
        let dir = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".notchstats")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("github-translations.json")
    }()

    private func key(_ repo: GitHubRepo) -> String { repo.fullName + "\u{1F}" + repo.desc }

    private init() {
        if let data = try? Data(contentsOf: fileURL),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: String] {
            map = obj
        }
    }

    func get(_ repo: GitHubRepo) -> String? {
        guard let v = map[key(repo)], !v.isEmpty else { return nil }
        return v
    }

    func set(_ repo: GitHubRepo, _ zh: String) {
        let v = zh.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !v.isEmpty else { return }
        map[key(repo)] = v
        save()
    }

    private func save() {
        guard let data = try? JSONSerialization.data(withJSONObject: map, options: [.sortedKeys]) else { return }
        try? data.write(to: fileURL, options: .atomic)
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
    }
}

enum DeepSeekTranslator {
    static var apiKey: String? {
        if let e = ProcessInfo.processInfo.environment["DEEPSEEK_API_KEY"], !e.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return e.trimmingCharacters(in: .whitespacesAndNewlines) }
        let f = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".deepseek_api_key")
        if let s = try? String(contentsOf: f, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty { return s }
        return nil
    }

    /// 单段文本翻译（新闻标题 / 摘要 / 学习详情），供 TranslationService 优先调用。
    static func translateText(_ text: String, completion: @escaping (String?) -> Void) {
        guard let key = apiKey else { completion(nil); return }
        let raw = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { completion(nil); return }
        let clipped = raw.count > 1800 ? String(raw.prefix(1800)) + "…" : raw
        let body: [String: Any] = [
            "model": "deepseek-chat",
            "temperature": 0.2,
            "max_tokens": 900,
            "messages": [
                ["role": "system", "content": "你是专业翻译。把用户给出的英文内容翻译成简体中文；保留产品名、项目名、技术术语（如 AI、Agent、API、OpenAI、Claude、TypeScript）。只输出中文译文，不要解释，不要 Markdown，不要加引号。若原文已经是中文，原样返回。"],
                ["role": "user", "content": clipped]
            ]
        ]
        guard let url = URL(string: "https://api.deepseek.com/chat/completions"),
              let data = try? JSONSerialization.data(withJSONObject: body) else { completion(nil); return }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 35
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        req.httpBody = data
        URLSession.shared.dataTask(with: req) { d, _, _ in
            var out: String?
            if let d = d,
               let obj = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
               let choices = obj["choices"] as? [[String: Any]],
               let msg = choices.first?["message"] as? [String: Any],
               let content = msg["content"] as? String {
                let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { out = trimmed }
            }
            DispatchQueue.main.async { completion(out) }
        }.resume()
    }

    /// 批量翻译；每批 12 条，只输出“编号|中文”。成功后写入本地缓存。
    static func translate(_ repos: [GitHubRepo], onUpdate: @escaping (GitHubRepo) -> Void, completion: @escaping (Bool) -> Void) {
        guard let key = apiKey, !repos.isEmpty else { completion(false); return }
        let chunks: [[GitHubRepo]] = stride(from: 0, to: repos.count, by: 12).map { Array(repos[$0..<min($0 + 12, repos.count)]) }
        let group = DispatchGroup()
        var ok = 0
        let lock = NSLock()
        for chunk in chunks {
            group.enter()
            let lines = chunk.enumerated().map { "\($0.offset + 1). \($0.element.desc.replacingOccurrences(of: "\n", with: " "))" }.joined(separator: "\n")
            let body: [String: Any] = [
                "model": "deepseek-chat",
                "temperature": 0.1,
                "max_tokens": 1800,
                "messages": [
                    ["role": "system", "content": "你是专业翻译。把 GitHub 项目简介从英文翻译成简体中文；保留产品名、项目名和技术术语（如 TypeScript、Agent、API）。只输出每行“编号|中文译文”，不要解释，不要 Markdown，不要加引号。"],
                    ["role": "user", "content": lines]
                ]
            ]
            guard let url = URL(string: "https://api.deepseek.com/chat/completions"),
                  let data = try? JSONSerialization.data(withJSONObject: body) else { group.leave(); continue }
            var req = URLRequest(url: url)
            req.httpMethod = "POST"
            req.timeoutInterval = 35
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
            req.httpBody = data
            URLSession.shared.dataTask(with: req) { d, _, _ in
                defer { group.leave() }
                guard let d = d,
                      let obj = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                      let choices = obj["choices"] as? [[String: Any]],
                      let msg = choices.first?["message"] as? [String: Any],
                      let content = msg["content"] as? String else { return }
                var got = 0
                for raw in content.split(separator: "\n") {
                    let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !line.isEmpty else { continue }
                    let normalized = line.replacingOccurrences(of: "｜", with: "|").replacingOccurrences(of: "：", with: ":")
                    var idx: Int?; var text: String?
                    if let p = normalized.split(separator: "|", maxSplits: 1).map(String.init).first, let n = Int(p.trimmingCharacters(in: .whitespaces)) {
                        idx = n
                        text = normalized.split(separator: "|", maxSplits: 1).map(String.init).dropFirst().first?.trimmingCharacters(in: .whitespaces)
                    } else if let r = normalized.range(of: #"^(\d+)[\.、:]\s*(.+)$"#, options: .regularExpression) {
                        let m = String(normalized[r])
                        let parts = m.split(separator: " ", maxSplits: 1).map(String.init)
                        if let first = parts.first {
                            let digits = first.trimmingCharacters(in: CharacterSet(charactersIn: ".、:"))
                            idx = Int(digits)
                            text = parts.dropFirst().joined(separator: " ").trimmingCharacters(in: .whitespaces)
                        }
                    }
                    guard let i = idx, i >= 1, i <= chunk.count, let t = text, !t.isEmpty else { continue }
                    let repo = chunk[i - 1]
                    repo.zhDesc = t
                    repo.translateFailed = false
                    GitHubTranslationCache.shared.set(repo, t)
                    got += 1
                    DispatchQueue.main.async { onUpdate(repo) }
                }
                lock.lock(); ok += got; lock.unlock()
            }.resume()
        }
        group.notify(queue: .main) {
            completion(ok > 0)
        }
    }
}

enum GitHubAPIFailure: Equatable {
    case rateLimited(retryAfter: Int?)
    case unauthorized
    case network
    case http(Int)
    case invalidPayload
}

enum GitHubSearchOutcome: Equatable {
    case success([GitHubRepo])
    case failure(GitHubAPIFailure)
}

struct GitHubCategorySpec {
    let key: String
    let title: String
    let query: String
}

struct GitHubMergeResult {
    let grouped: [String: [GitHubRepo]]
    let merged: [GitHubRepo]
    let failures: [String: GitHubAPIFailure]
    let successCount: Int
}

enum GitHubAPI {
    static let endpoint = "https://api.github.com/search/repositories"
    static let weeklySpec = GitHubCategorySpec(key: "weekly", title: "周榜", query: "")
    static let weeklyURL = "https://github.com/trending?since=weekly"
    static let categories: [GitHubCategorySpec] = [
        GitHubCategorySpec(key: "dev", title: "开发", query: "topic:developer-tools stars:>80"),
        GitHubCategorySpec(key: "trading", title: "交易", query: "topic:trading stars:>40"),
        GitHubCategorySpec(key: "blockchain", title: "区块链", query: "topic:blockchain stars:>80"),
        GitHubCategorySpec(key: "ai", title: "AI", query: "topic:ai stars:>200"),
        GitHubCategorySpec(key: "ui", title: "UI 设计", query: "topic:ui-design stars:>20"),
        GitHubCategorySpec(key: "ours", title: "同类", query: "notch in:name,description stars:>5")
    ]

    static func query(for category: GitHubCategorySpec, cutoff: String) -> String {
        category.key == "ours" ? category.query : category.query + " pushed:>\(cutoff)"
    }

    /// 抓取 GitHub Trending 周榜（HTML，无 API 限额），取前 12 个；返回“本周新增 stars”。
    static func parseTrending(html: String) -> [GitHubRepo] {
        guard let articleRegex = try? NSRegularExpression(pattern: #"<article class="Box-row">(.*?)</article>"#, options: [.dotMatchesLineSeparators]) else { return [] }
        let ns = html as NSString
        let articles = articleRegex.matches(in: html, range: NSRange(location: 0, length: ns.length)).map { ns.substring(with: $0.range(at: 1)) }
        func capture(_ pattern: String, _ text: String, _ group: Int = 1) -> String? {
            guard let r = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]) else { return nil }
            let t = text as NSString
            guard let m = r.firstMatch(in: text, range: NSRange(location: 0, length: t.length)), m.numberOfRanges > group else { return nil }
            return t.substring(with: m.range(at: group))
        }
        var out: [GitHubRepo] = []
        var seen = Set<String>()
        for article in articles {
            guard out.count < 12 else { break }
            guard let h2 = capture(#"<h2[^>]*>(.*?)</h2>"#, article) else { continue }
            guard let href = capture(#"href="/([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)""#, h2) else { continue }
            let fullName = href
            guard seen.insert(fullName.lowercased()).inserted else { continue }
            let descRaw = capture(#"<p class="col-9[^"]*">(.*?)</p>"#, article) ?? ""
            let desc = descRaw.replacingOccurrences(of: #"<[^>]+>"#, with: "", options: .regularExpression)
                .replacingOccurrences(of: "&amp;", with: "&")
                .replacingOccurrences(of: "&quot;", with: "\"")
                .replacingOccurrences(of: "&#39;", with: "'")
                .replacingOccurrences(of: "&lt;", with: "<")
                .replacingOccurrences(of: "&gt;", with: ">")
                .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let lang = (capture(#"itemprop="programmingLanguage">([^<]+)<"#, article) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let weekRaw = capture(#"([0-9,]+)\s*stars this week"#, article) ?? "0"
            let week = Int(weekRaw.replacingOccurrences(of: ",", with: "")) ?? 0
            out.append(GitHubRepo(fullName: fullName, url: "https://github.com/\(fullName)", desc: desc, stars: week, language: lang, topics: [], pushedAt: "", weeklyStars: week))
        }
        return out
    }

    static func cleanToken(_ raw: String?) -> String? {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty,
              raw.rangeOfCharacter(from: .newlines) == nil,
              raw.rangeOfCharacter(from: CharacterSet.controlCharacters) == nil else { return nil }
        return raw
    }

    static func searchRequest(query: String, token: String? = nil) -> URLRequest? {
        var comps = URLComponents(string: endpoint)
        comps?.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "sort", value: "stars"),
            URLQueryItem(name: "order", value: "desc"),
            URLQueryItem(name: "per_page", value: "8")
        ]
        guard let url = comps?.url else { return nil }
        var req = URLRequest(url: url)
        req.timeoutInterval = 18
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        req.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
        req.setValue("Liuhaiban/1.0", forHTTPHeaderField: "User-Agent")
        if let token = cleanToken(token) {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return req
    }

    static func webURL(from raw: String) -> URL? {
        let cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: cleaned),
              url.scheme?.lowercased() == "https",
              let host = url.host?.lowercased(),
              (host == "github.com" || host.hasSuffix(".github.com")),
              url.port == nil || url.port == 443 else { return nil }
        return url
    }

    private static func jsonObject(_ data: Data?) -> [String: Any]? {
        guard let data = data,
              let obj = try? JSONSerialization.jsonObject(with: data),
              let dict = obj as? [String: Any] else { return nil }
        return dict
    }

    private static func retryDelaySeconds(_ headers: [String: String], now: Date) -> Int? {
        if let raw = headers["retry-after"]?.trimmingCharacters(in: .whitespacesAndNewlines),
           let seconds = Int(raw) {
            return max(1, min(3600, seconds))
        }
        if let raw = headers["x-ratelimit-reset"]?.trimmingCharacters(in: .whitespacesAndNewlines),
           let epoch = Double(raw) {
            let delta = Int(ceil(epoch - now.timeIntervalSince1970))
            if delta > 0 { return min(3600, delta) }
        }
        return nil
    }

    static func parse(data: Data?, statusCode: Int?, headers: [String: String],
                      transportError: Bool, now: Date = Date()) -> GitHubSearchOutcome {
        if transportError { return .failure(.network) }
        guard let statusCode = statusCode else { return .failure(.network) }
        let object = jsonObject(data)

        if statusCode == 200 {
            guard let items = object?["items"] as? [[String: Any]] else { return .failure(.invalidPayload) }
            var repos: [GitHubRepo] = []
            for it in items {
                if repos.count >= 8 { break }
                guard let fullRaw = it["full_name"] as? String,
                      let htmlRaw = it["html_url"] as? String else { continue }
                let full = fullRaw.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !full.isEmpty, let url = webURL(from: htmlRaw) else { continue }
                if it["archived"] as? Bool == true { continue }
                let rawDesc = it["description"] as? String ?? ""
                let desc = rawDesc.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
                let language = (it["language"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let topics = (it["topics"] as? [String] ?? [])
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                let stars = max(0, (it["stargazers_count"] as? NSNumber)?.intValue ?? 0)
                let pushed = (it["pushed_at"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                repos.append(GitHubRepo(fullName: full, url: url.absoluteString, desc: desc,
                                        stars: stars, language: language, topics: topics, pushedAt: pushed))
            }
            return .success(repos)
        }

        var normalized: [String: String] = [:]
        for (key, value) in headers { normalized[key.lowercased()] = value }
        let message = (object?["message"] as? String ?? "").lowercased()
        if statusCode == 401 { return .failure(.unauthorized) }
        if statusCode == 403 || statusCode == 429 {
            let remaining = normalized["x-ratelimit-remaining"]?.trimmingCharacters(in: .whitespacesAndNewlines)
            let retry = retryDelaySeconds(normalized, now: now)
            let limited = statusCode == 429 || remaining == "0" || retry != nil || message.contains("rate limit")
            if limited { return .failure(.rateLimited(retryAfter: retry)) }
        }
        return .failure(.http(statusCode))
    }

    static func merge(previous: [String: [GitHubRepo]], outcomes: [String: GitHubSearchOutcome],
                      categoryKeys: [String]) -> GitHubMergeResult {
        var grouped = previous
        var failures: [String: GitHubAPIFailure] = [:]
        var successCount = 0
        for key in categoryKeys {
            switch outcomes[key] {
            case .some(.success(let repos)):
                var seen = Set<String>()
                grouped[key] = repos.filter { seen.insert($0.fullName.lowercased()).inserted }
                successCount += 1
            case .some(.failure(let failure)):
                failures[key] = failure
            case .none:
                failures[key] = .invalidPayload
            }
        }

        var merged: [GitHubRepo] = []
        var mergedIndex: [String: Int] = [:]
        for key in categoryKeys {
            for repo in grouped[key] ?? [] {
                let id = repo.fullName.lowercased()
                if let existing = mergedIndex[id] {
                    if repo.stars > merged[existing].stars { merged[existing] = repo }
                } else {
                    mergedIndex[id] = merged.count
                    merged.append(repo)
                }
            }
        }
        merged.sort { lhs, rhs in
            if lhs.stars != rhs.stars { return lhs.stars > rhs.stars }
            let order = lhs.fullName.localizedCaseInsensitiveCompare(rhs.fullName)
            if order != .orderedSame { return order == .orderedAscending }
            return lhs.fullName < rhs.fullName
        }
        return GitHubMergeResult(grouped: grouped, merged: merged, failures: failures, successCount: successCount)
    }
}

final class GitHubRepoRow: NSView {
    let repo: GitHubRepo
    let number: Int
    var onOpen: ((GitHubRepo) -> Void)?
    var onCopy: ((GitHubRepo) -> Void)?
    private var hovering = false
    private var tracking: NSTrackingArea?
    private let copyButton = NSButton(title: "复制", target: nil, action: nil)

    init(frame: NSRect, repo: GitHubRepo, number: Int) {
        self.repo = repo
        self.number = number
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 8
        copyButton.isBordered = false
        copyButton.focusRingType = .none
        copyButton.wantsLayer = true
        copyButton.layer?.cornerRadius = 7
        copyButton.layer?.backgroundColor = Daisy.primary.withAlphaComponent(0.16).cgColor
        copyButton.layer?.borderWidth = 0.7
        copyButton.layer?.borderColor = Daisy.primary.withAlphaComponent(0.40).cgColor
        copyButton.font = NSFont.systemFont(ofSize: 9, weight: .semibold)
        copyButton.contentTintColor = Daisy.primary
        copyButton.attributedTitle = NSAttributedString(string: "复制", attributes: [.font: NSFont.systemFont(ofSize: 9, weight: .semibold), .foregroundColor: Daisy.primary])
        copyButton.target = self
        copyButton.action = #selector(copyClicked)
        copyButton.toolTip = "复制仓库名 owner/repo（不含 https://github.com/）"
        addSubview(copyButton)
    }
    @objc private func copyClicked() { onCopy?(repo) }
    override func layout() {
        super.layout()
        copyButton.frame = NSRect(x: bounds.width - 56, y: 5, width: 48, height: 20)
    }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let t = tracking { removeTrackingArea(t) }
        let t = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self, userInfo: nil)
        addTrackingArea(t)
        tracking = t
    }
    override func mouseEntered(with event: NSEvent) { hovering = true; needsDisplay = true }
    override func mouseExited(with event: NSEvent) { hovering = false; needsDisplay = true }
    override func mouseDown(with event: NSEvent) { onOpen?(repo) }
    override func resetCursorRects() { addCursorRect(bounds, cursor: .pointingHand) }

    private func kfmt(_ n: Int) -> String {
        if n >= 1000000 { return String(format: "%.1fm", Double(n) / 1000000.0) }
        if n >= 1000 { return String(format: "%.1fk", Double(n) / 1000.0) }
        return "\(n)"
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        if let ctx = NSGraphicsContext.current?.cgContext { ctx.clear(bounds) }
        let w = bounds.width
        let bg = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 2), xRadius: 12, yRadius: 12)
        (hovering ? Daisy.primary.withAlphaComponent(0.13) : Daisy.cardFill).setFill()
        bg.fill()
        (hovering ? Daisy.primary.withAlphaComponent(0.36) : Daisy.cardBorder).setStroke(); bg.lineWidth = 0.8; bg.stroke()

        let titleAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 12.5, weight: .semibold), .foregroundColor: NSColor.labelColor]
        let metaAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 9.5), .foregroundColor: NSColor.white.withAlphaComponent(0.45)]
        let descAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10.5), .foregroundColor: NSColor.white.withAlphaComponent(0.72)]

        // 编号徽章 + 仓库名（方便报编号/复制）
        let badge = NSBezierPath(roundedRect: NSRect(x: 10, y: 5, width: 30, height: 18), xRadius: 5, yRadius: 5)
        Daisy.primary.withAlphaComponent(0.20).setFill(); badge.fill()
        Daisy.primary.withAlphaComponent(0.44).setStroke(); badge.lineWidth = 0.7; badge.stroke()
        let numText = String(format: "%02d", number) as NSString
        numText.draw(at: NSPoint(x: 17, y: 8), withAttributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 9.5, weight: .bold), .foregroundColor: NSColor.white.withAlphaComponent(0.9)])

        let title = repo.fullName as NSString
        let maxTitleW = w - 46 - 64
        let titleRect = NSRect(x: 46, y: 6, width: maxTitleW, height: 19)
        title.draw(with: titleRect, options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: titleAttrs)

        var meta = repo.weeklyStars > 0 ? "★ 本周 +\(kfmt(repo.weeklyStars))" : "★ \(kfmt(repo.stars))"
        meta += "  ·  " + (repo.language.isEmpty ? "开源项目" : repo.language)
        if let first = repo.topics.first { meta += " · #" + first }
        if let second = repo.topics.dropFirst().first { meta += " · #" + second }
        let metaRect = NSRect(x: 46, y: 26, width: w - 100, height: 14)
        (meta as NSString).draw(with: metaRect, options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: metaAttrs)

        // 中文翻译优先；翻译中/失败时回退原文
        let body: String
        if let z = repo.zhDesc, !z.isEmpty {
            body = z
        } else if repo.translating {
            body = "正在翻译简介…"
        } else if repo.translateFailed {
            body = repo.desc.isEmpty ? "（项目没有写简介）" : "翻译失败，显示原文：" + repo.desc
        } else {
            body = repo.desc.isEmpty ? "（项目没有写简介，点开看 README）" : repo.desc
        }
        let desc = body as NSString
        let dr = NSRect(x: 46, y: 44, width: w - 56, height: 28)
        desc.draw(with: dr, options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: descAttrs)
    }
}

final class GitHubView: NSView {
    private let iconView = NSImageView()
    private let titleLabel = NSTextField(labelWithString: "GitHub 发现")
    private let subLabel = NSTextField(labelWithString: "本周热点 + 6 类")
    private var refreshButton: NSButton!
    private let segmented = DaisySegmentedControl(labels: ["全部"] + GitHubAPI.categories.map { $0.title } + [GitHubAPI.weeklySpec.title],
                                               trackingMode: .selectOne, target: nil, action: nil)
    private let scroll = NSScrollView()
    private let doc = FlippedView()
    private let statusLabel = NSTextField(wrappingLabelWithString: "")
    private var rowViews: [GitHubRepoRow] = []
    private var grouped: [String: [GitHubRepo]] = [:]
    private var allRepos: [GitHubRepo] = []
    private var failures: [String: GitHubAPIFailure] = [:]
    private var lastAttemptSucceeded = true
    private var loading = false
    private var lastFetch: Date?
    private var generation = 0
    private let session = URLSession(configuration: .ephemeral)

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 14
        layer?.cornerCurve = .continuous
        layer?.backgroundColor = Daisy.cardFill.withAlphaComponent(0.34).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = Daisy.cardBorder.cgColor

        iconView.image = loadGitHubLogo()
        iconView.contentTintColor = .white
        iconView.imageScaling = .scaleProportionallyDown
        addSubview(iconView)

        titleLabel.font = NSFont.systemFont(ofSize: 15, weight: .bold)
        titleLabel.textColor = .white
        addSubview(titleLabel)
        subLabel.font = NSFont.systemFont(ofSize: 9.5)
        subLabel.textColor = Daisy.muted
        subLabel.alignment = .right
        subLabel.lineBreakMode = .byTruncatingTail
        addSubview(subLabel)

        refreshButton = DaisyButton(title: "刷新", symbol: "arrow.clockwise", target: self, action: #selector(refreshClicked), fill: Daisy.primary)
        refreshButton.toolTip = "重新向 GitHub 搜索开源项目（未登录约 10 次/分钟；支持 GITHUB_TOKEN）"
        addSubview(refreshButton)

        segmented.target = self
        segmented.action = #selector(tabChanged)
        segmented.onHoverSegment = { [weak self] i in
            if i < 0 { self?.cancelCategoryHover() } else { self?.scheduleCategoryHover(i) }
        }
        segmented.selectedSegment = 0
        segmented.segmentStyle = .rounded
        segmented.font = NSFont.systemFont(ofSize: 10, weight: .medium)
        segmented.controlSize = .small
        let segCount = GitHubAPI.categories.count + 2
        let segW = max(42, floor(382.0 / Double(segCount)))
        for i in 0..<segCount { segmented.setWidth(segW, forSegment: i) }
        addSubview(segmented)

        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.scrollerStyle = .overlay
        scroll.borderType = .noBorder
        scroll.contentView.drawsBackground = false
        addSubview(scroll)
        doc.wantsLayer = true
        doc.layer?.backgroundColor = NSColor.clear.cgColor
        scroll.documentView = doc

        statusLabel.font = NSFont.systemFont(ofSize: 11)
        statusLabel.textColor = NSColor.white.withAlphaComponent(0.5)
        statusLabel.maximumNumberOfLines = 0
        doc.addSubview(statusLabel)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        iconView.frame = NSRect(x: 16, y: 365, width: 20, height: 20)
        titleLabel.frame = NSRect(x: 42, y: 366, width: 118, height: 20)
        subLabel.frame = NSRect(x: 160, y: 369, width: 154, height: 14)
        refreshButton.frame = NSRect(x: 320, y: 363, width: 74, height: 24)
        segmented.frame = NSRect(x: 12, y: 332, width: 382, height: 26)
        scroll.frame = NSRect(x: 12, y: 12, width: 382, height: 310)
        layoutRows()
    }

    private func layoutRows() {
        let w = max(1, scroll.frame.width)
        let viewportHeight = max(1, scroll.frame.height)
        for (i, r) in rowViews.enumerated() {
            r.frame = NSRect(x: 8, y: 8 + CGFloat(i) * 76, width: max(1, w - 16), height: 74)
        }
        statusLabel.frame = NSRect(x: 12, y: 12, width: max(1, w - 24), height: 70)
        doc.frame = NSRect(x: 0, y: 0, width: w, height: max(viewportHeight, 8 + CGFloat(rowViews.count) * 76 + 8))
    }

    @objc func refreshClicked() { refresh(force: true) }

    private var categoryHoverWork: DispatchWorkItem?
    private func scheduleCategoryHover(_ i: Int) {
        guard i >= 0, i < segmented.segmentCount, i != segmented.selectedSegment else { return }
        categoryHoverWork?.cancel(); categoryHoverWork = nil
        segmented.selectedSegment = i
        segmented.needsDisplay = true
        applyCategory()
    }
    private func cancelCategoryHover() {
        categoryHoverWork?.cancel(); categoryHoverWork = nil
    }

    @objc func tabChanged() {
        categoryHoverWork?.cancel(); categoryHoverWork = nil
        segmented.animateToCurrentSelection()
        segmented.needsDisplay = true; applyCategory()
    }

    func refreshIfNeeded() {
        if loading { return }
        if let last = lastFetch, Date().timeIntervalSince(last) < 600 {
            applyCategory()
            return
        }
        refresh(force: false)
    }

    func refresh(force: Bool) {
        guard !loading else { return }
        if !force, let last = lastFetch, Date().timeIntervalSince(last) < 600 {
            applyCategory()
            return
        }
        loading = true
        refreshButton.isEnabled = false
        generation += 1
        let gen = generation
        statusLabel.isHidden = false
        statusLabel.stringValue = "正在 GitHub 上寻找有趣的开源项目…"
        statusLabel.textColor = NSColor.white.withAlphaComponent(0.5)
        subLabel.stringValue = "读取中…"
        if allRepos.isEmpty { rowViews.forEach { $0.removeFromSuperview() }; rowViews.removeAll() }

        let cutoff: String = {
            let d = Calendar.current.date(byAdding: .day, value: -45, to: Date()) ?? Date()
            let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"
            return f.string(from: d)
        }()
        let group = DispatchGroup()
        var outcomes: [String: GitHubSearchOutcome] = [:]
        let lock = NSLock()
        let token = ProcessInfo.processInfo.environment["GITHUB_TOKEN"] ?? ProcessInfo.processInfo.environment["GH_TOKEN"]
        for cat in GitHubAPI.categories {
            group.enter()
            let query = GitHubAPI.query(for: cat, cutoff: cutoff)
            fetch(query: query, token: token) { outcome in
                lock.lock(); outcomes[cat.key] = outcome; lock.unlock()
                group.leave()
            }
        }
        group.enter()
        fetchWeekly { outcome in
            lock.lock(); outcomes["weekly"] = outcome; lock.unlock()
            group.leave()
        }
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.loading = false
            self.refreshButton.isEnabled = true
            guard gen == self.generation else { return }
            let keys = GitHubAPI.categories.map { $0.key }
            let merged = GitHubAPI.merge(previous: self.grouped, outcomes: outcomes, categoryKeys: keys)
            self.grouped = merged.grouped
            self.allRepos = merged.merged
            self.failures = merged.failures
            var weeklyOK = false
            if case .some(.success(let weekly)) = outcomes["weekly"] {
                self.grouped["weekly"] = weekly
                weeklyOK = true
            } else if case .some(.failure(let failure)) = outcomes["weekly"] {
                self.failures["weekly"] = failure
            }
            self.lastAttemptSucceeded = merged.successCount > 0 || weeklyOK
            if merged.successCount > 0 || weeklyOK { self.lastFetch = Date() }
            self.applyCategory()
        }
    }

    private func fetchWeekly(completion: @escaping (GitHubSearchOutcome) -> Void) {
        guard let url = URL(string: GitHubAPI.weeklyURL) else { completion(.failure(.invalidPayload)); return }
        var req = URLRequest(url: url)
        req.timeoutInterval = 20
        req.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        req.setValue("text/html", forHTTPHeaderField: "Accept")
        session.dataTask(with: req) { data, response, _ in
            let http = response as? HTTPURLResponse
            let code = http?.statusCode ?? 0
            guard code == 200, let data = data, let html = String(data: data, encoding: .utf8) else {
                if code == 403 || code == 429 { completion(.failure(.rateLimited(retryAfter: nil))) }
                else if code == 0 { completion(.failure(.network)) }
                else { completion(.failure(.http(code))) }
                return
            }
            let repos = GitHubAPI.parseTrending(html: html)
            if repos.isEmpty { completion(.failure(.invalidPayload)) } else { completion(.success(repos)) }
        }.resume()
    }

    private func fetch(query: String, token: String?, completion: @escaping (GitHubSearchOutcome) -> Void) {
        guard let req = GitHubAPI.searchRequest(query: query, token: token) else {
            completion(.failure(.invalidPayload))
            return
        }
        session.dataTask(with: req) { data, response, error in
            let http = response as? HTTPURLResponse
            var headers: [String: String] = [:]
            if let http = http {
                if let v = http.value(forHTTPHeaderField: "Retry-After") { headers["retry-after"] = v }
                if let v = http.value(forHTTPHeaderField: "X-RateLimit-Reset") { headers["x-ratelimit-reset"] = v }
                if let v = http.value(forHTTPHeaderField: "X-RateLimit-Remaining") { headers["x-ratelimit-remaining"] = v }
            }
            let outcome = GitHubAPI.parse(data: data, statusCode: http?.statusCode, headers: headers,
                                          transportError: error != nil)
            completion(outcome)
        }.resume()
    }

    private func translateDescriptions(_ list: [GitHubRepo]) {
        var missing: [GitHubRepo] = []
        for repo in list {
            if repo.zhDesc == nil, let z = GitHubTranslationCache.shared.get(repo) {
                repo.zhDesc = z
                repo.translating = false
                continue
            }
            guard repo.zhDesc == nil, !repo.translating else { continue }
            let raw = repo.desc.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !raw.isEmpty else { continue }
            repo.translating = true
            repo.translateFailed = false
            missing.append(repo)
        }
        guard !missing.isEmpty else { return }

        // 优先用本机已经配置的 DeepSeek key 批量翻译（无 MyMemory 每日字数限制）。
        if DeepSeekTranslator.apiKey != nil {
            DeepSeekTranslator.translate(missing, onUpdate: { [weak self] repo in
                if let row = self?.rowViews.first(where: { $0.repo === repo }) { row.needsDisplay = true }
            }, completion: { [weak self] ok in
                guard let self = self else { return }
                if !ok {
                    // DeepSeek 不可用：走 MyMemory，最多翻当前 8 条，避免把免费额度一次性烧光。
                    self.translateMissingWithMyMemory(missing)
                } else {
                    for repo in missing where repo.zhDesc == nil {
                        repo.translating = false
                        repo.translateFailed = true
                        if let row = self.rowViews.first(where: { $0.repo === repo }) { row.needsDisplay = true }
                    }
                }
            })
        } else {
            translateMissingWithMyMemory(missing)
        }
    }

    /// 没有 DeepSeek key 时的兜底：只翻当前列表前 8 条，避免 MyMemory 5000 字/天被一次用完。
    private func translateMissingWithMyMemory(_ missing: [GitHubRepo]) {
        for (i, repo) in missing.enumerated() {
            guard i < 8 else {
                repo.translating = false
                repo.translateFailed = true
                if let row = rowViews.first(where: { $0.repo === repo }) { row.needsDisplay = true }
                continue
            }
            let raw = repo.desc.trimmingCharacters(in: .whitespacesAndNewlines)
            let text = raw.count > 300 ? String(raw.prefix(300)) + "…" : raw
            TranslationService.shared.translate(text) { [weak self, weak repo] zh in
                guard let repo = repo else { return }
                repo.translating = false
                if let zh = zh, !zh.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    repo.zhDesc = zh
                    GitHubTranslationCache.shared.set(repo, zh)
                } else {
                    repo.translateFailed = true
                }
                if let self = self, let row = self.rowViews.first(where: { $0.repo === repo }) {
                    row.needsDisplay = true
                }
            }
        }
    }

    private func applyCategory() {
        let idx = segmented.selectedSegment
        let weeklyIndex = GitHubAPI.categories.count + 1
        let list: [GitHubRepo]
        if idx <= 0 {
            list = allRepos
        } else if idx == weeklyIndex {
            list = grouped["weekly"] ?? []
        } else if idx - 1 < GitHubAPI.categories.count {
            list = grouped[GitHubAPI.categories[idx - 1].key] ?? []
        } else {
            list = []
        }
        rowViews.forEach { $0.removeFromSuperview() }
        rowViews.removeAll()
        if list.isEmpty {
            statusLabel.isHidden = false
            if loading {
                statusLabel.stringValue = "正在 GitHub 上寻找有趣的开源项目…"
                statusLabel.textColor = NSColor.white.withAlphaComponent(0.5)
                subLabel.stringValue = "读取中…"
            } else if let failure = selectedFailure(idx) {
                statusLabel.stringValue = statusMessage(for: failure)
                statusLabel.textColor = Daisy.accent
                subLabel.stringValue = shortFailureLabel(failure)
            } else {
                statusLabel.stringValue = "暂时没有找到符合条件的新项目。\n点右上角「刷新」重试，或切换其他分类。"
                statusLabel.textColor = NSColor.white.withAlphaComponent(0.55)
                subLabel.stringValue = "没有结果 · 点刷新重试"
            }
            layoutRows()
            return
        }
        statusLabel.isHidden = true
        for (i, repo) in list.enumerated() {
            let row = GitHubRepoRow(frame: .zero, repo: repo, number: i + 1)
            row.onOpen = { (r: GitHubRepo) in
                if let u = GitHubAPI.webURL(from: r.url) { NSWorkspace.shared.open(u) }
            }
            row.onCopy = { [weak self] (r: GitHubRepo) in
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(r.fullName, forType: .string)
                self?.subLabel.stringValue = "已复制仓库：\(r.fullName)"
            }
            doc.addSubview(row)
            rowViews.append(row)
        }
        if loading {
            subLabel.stringValue = "正在刷新…"
        } else if !lastAttemptSucceeded {
            subLabel.stringValue = "刷新失败 · 缓存 \(list.count) 个"
            subLabel.toolTip = "本次刷新失败，已保留上次成功获取的结果"
        } else if !failures.isEmpty {
            let limited = failures.values.contains { failure in
                if case .rateLimited = failure { return true }
                return false
            }
            subLabel.stringValue = limited ? "\(list.count) 个 · 部分限流" : "\(list.count) 个 · 部分失败"
            subLabel.toolTip = "部分分类刷新失败，已保留这些分类的缓存结果"
        } else {
            if idx == GitHubAPI.categories.count + 1 {
                subLabel.stringValue = "\(list.count) 个 · 本周热点"
                subLabel.toolTip = "GitHub Trending 周榜（本周新增 stars）；点任意项目打开 GitHub；点「复制」复制 owner/repo"
            } else {
                subLabel.stringValue = "\(list.count) 个 · 中文翻译"
                subLabel.toolTip = "点任意项目打开 GitHub；点编号旁「复制」复制 owner/repo"
            }
        }
        layoutRows()
        translateDescriptions(list)
    }

    private func selectedFailure(_ idx: Int) -> GitHubAPIFailure? {
        if idx <= 0 { return preferredFailure(Array(failures.values)) }
        if idx == GitHubAPI.categories.count + 1 { return failures["weekly"] ?? (lastAttemptSucceeded ? nil : preferredFailure(Array(failures.values))) }
        guard idx - 1 < GitHubAPI.categories.count else { return nil }
        let key = GitHubAPI.categories[idx - 1].key
        if let failure = failures[key] { return failure }
        if !lastAttemptSucceeded { return preferredFailure(Array(failures.values)) }
        return nil
    }

    private func preferredFailure(_ values: [GitHubAPIFailure]) -> GitHubAPIFailure? {
        if let f = values.first(where: { if case .rateLimited = $0 { return true }; return false }) { return f }
        if let f = values.first(where: { if case .unauthorized = $0 { return true }; return false }) { return f }
        if let f = values.first(where: { if case .network = $0 { return true }; return false }) { return f }
        if let f = values.first(where: { if case .http = $0 { return true }; return false }) { return f }
        return values.first
    }

    private func shortFailureLabel(_ failure: GitHubAPIFailure) -> String {
        switch failure {
        case .rateLimited: return "限流 · 点刷新重试"
        case .unauthorized: return "令牌无效 · 点刷新"
        case .network: return "网络失败 · 点刷新"
        case .http: return "请求失败 · 点刷新"
        case .invalidPayload: return "解析失败 · 点刷新"
        }
    }

    private func statusMessage(for failure: GitHubAPIFailure) -> String {
        switch failure {
        case .rateLimited(let retryAfter):
            let wait = retryAfter.map { "约 \($0) 秒后可重试。" } ?? ""
            return "GitHub 搜索暂时限流（未登录约 10 次/分钟）。\(wait)\n配置 GITHUB_TOKEN 可提高额度；点右上角「刷新」重试。"
        case .unauthorized:
            return "GITHUB_TOKEN 无效或已过期。\n请检查环境变量后点右上角「刷新」重试。"
        case .network:
            return "连接 GitHub 失败，可能是网络或代理问题。\n请检查网络后点右上角「刷新」重试。"
        case .http(let code):
            return "GitHub 搜索返回异常（HTTP \(code)）。\n点右上角「刷新」重试。"
        case .invalidPayload:
            return "GitHub 返回内容无法解析。\n点右上角「刷新」重试。"
        }
    }
}

// MARK: - App
// MARK: - 开发台（上滑进入）
final class FlippedCardView: NSView {
    override var isFlipped: Bool { true }
}

final class DevDeckView: NSView {
    var onSwitchToMusic: (() -> Void)?
    private let taskTitle = NSTextField(labelWithString: "—")
    private let taskDetail = NSTextField(labelWithString: "")
    private let taskBadge = NSTextField(labelWithString: "空闲")
    private let branchLabel = NSTextField(labelWithString: "分支 — · 变更 —")
    private let buildLabel = NSTextField(labelWithString: "")
    private let toastLabel = NSTextField(labelWithString: "点命令复制 · 上滑/下滑切换开发台")
    private var commandButtons: [NSButton] = []
    private var timer: Timer?
    private let root = NSHomeDirectory() + "/NotchStats"
    private let commands = [
        "./scripts/build.sh",
        "BUILD_ONLY=1 ./scripts/build.sh",
        "open ~/Applications/NotchStats.app"
    ]

    override var isFlipped: Bool { true }
    override var isOpaque: Bool { false }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        buildUI()
        let t = Timer(timeInterval: 2.0, repeats: true) { [weak self] _ in self?.refreshTask() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        refresh()
    }
    required init?(coder: NSCoder) { fatalError() }
    deinit { timer?.invalidate() }

    private func card(_ rect: NSRect, _ title: String) -> NSView {
        let v = FlippedCardView(frame: rect)
        v.wantsLayer = true
        v.layer?.backgroundColor = Daisy.cardFill.withAlphaComponent(0.62).cgColor
        v.layer?.cornerRadius = 14
        v.layer?.cornerCurve = .continuous
        v.layer?.borderWidth = 0.8
        v.layer?.borderColor = NSColor.white.withAlphaComponent(0.10).cgColor
        addSubview(v)
        let l = NSTextField(labelWithString: title)
        l.font = NSFont.systemFont(ofSize: 10.5, weight: .semibold)
        l.textColor = NSColor.white.withAlphaComponent(0.55)
        l.frame = NSRect(x: 14, y: 9, width: 260, height: 14)
        v.addSubview(l)
        return v
    }

    private func buildUI() {
        let chip = NSView(frame: NSRect(x: 12, y: 10, width: 26, height: 26))
        chip.wantsLayer = true
        chip.layer?.cornerRadius = 8
        chip.layer?.backgroundColor = Daisy.secondary.withAlphaComponent(0.22).cgColor
        chip.layer?.borderWidth = 0.8
        chip.layer?.borderColor = Daisy.secondary.withAlphaComponent(0.45).cgColor
        addSubview(chip)
        let icon = NSImageView(frame: NSRect(x: 6, y: 6, width: 14, height: 14))
        icon.image = NSImage(systemSymbolName: "hammer.fill", accessibilityDescription: "开发台")
        icon.contentTintColor = Daisy.secondary
        icon.imageScaling = .scaleProportionallyDown
        chip.addSubview(icon)
        let title = NSTextField(labelWithString: "开发台")
        title.font = NSFont.systemFont(ofSize: 15, weight: .bold)
        title.textColor = .white
        title.frame = NSRect(x: 46, y: 11, width: 120, height: 20)
        addSubview(title)
        let sub = NSTextField(labelWithString: "DEV DECK · 上滑进入 / 下滑返回")
        sub.font = NSFont.monospacedSystemFont(ofSize: 8.5, weight: .medium)
        sub.textColor = NSColor.white.withAlphaComponent(0.36)
        sub.alignment = .right
        sub.frame = NSRect(x: 176, y: 15, width: 150, height: 14)
        addSubview(sub)
        let musicBtn = DaisyButton(title: "音乐台", symbol: "music.note", target: self, action: #selector(switchToMusic), fill: Daisy.primary)
        musicBtn.frame = NSRect(x: 336, y: 8, width: 70, height: 24)
        addSubview(musicBtn)

        // 当前任务
        let task = card(NSRect(x: 12, y: 46, width: 406, height: 78), "当前任务")
        taskTitle.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        taskTitle.textColor = .white
        taskTitle.lineBreakMode = .byTruncatingTail
        taskTitle.frame = NSRect(x: 14, y: 29, width: 300, height: 18)
        task.addSubview(taskTitle)
        taskBadge.font = NSFont.systemFont(ofSize: 9, weight: .bold)
        taskBadge.alignment = .center
        taskBadge.wantsLayer = true
        taskBadge.layer?.cornerRadius = 8
        taskBadge.frame = NSRect(x: 330, y: 26, width: 62, height: 20)
        task.addSubview(taskBadge)
        taskDetail.font = NSFont.systemFont(ofSize: 9.5)
        taskDetail.textColor = NSColor.white.withAlphaComponent(0.48)
        taskDetail.lineBreakMode = .byTruncatingTail
        taskDetail.frame = NSRect(x: 14, y: 53, width: 378, height: 14)
        task.addSubview(taskDetail)

        // 工程
        let proj = card(NSRect(x: 12, y: 132, width: 406, height: 98), "工程 · NotchStats")
        branchLabel.font = NSFont.monospacedSystemFont(ofSize: 9.5, weight: .medium)
        branchLabel.textColor = NSColor.white.withAlphaComponent(0.72)
        branchLabel.lineBreakMode = .byTruncatingTail
        branchLabel.frame = NSRect(x: 14, y: 28, width: 220, height: 14)
        proj.addSubview(branchLabel)
        buildLabel.font = NSFont.monospacedSystemFont(ofSize: 9.5, weight: .medium)
        buildLabel.textColor = Daisy.primary.withAlphaComponent(0.85)
        buildLabel.alignment = .right
        buildLabel.frame = NSRect(x: 240, y: 28, width: 152, height: 14)
        proj.addSubview(buildLabel)
        let open = DaisyButton(title: "打开项目", symbol: "folder.fill", target: self, action: #selector(openProject), fill: Daisy.primary)
        open.frame = NSRect(x: 14, y: 60, width: 100, height: 26)
        proj.addSubview(open)
        let copy = DaisyButton(title: "复制安装命令", symbol: "doc.on.doc", target: self, action: #selector(copyInstall), fill: Daisy.secondary)
        copy.frame = NSRect(x: 122, y: 60, width: 124, height: 26)
        proj.addSubview(copy)
        let path = NSTextField(labelWithString: "~/NotchStats")
        path.font = NSFont.monospacedSystemFont(ofSize: 9, weight: .regular)
        path.textColor = NSColor.white.withAlphaComponent(0.34)
        path.alignment = .right
        path.frame = NSRect(x: 256, y: 66, width: 136, height: 14)
        proj.addSubview(path)

        // 快捷命令
        let cmd = card(NSRect(x: 12, y: 238, width: 406, height: 168), "快捷命令 · 点一下复制")
        for (i, c) in commands.enumerated() {
            let b = NSButton(title: c, target: self, action: #selector(copyCommand(_:)))
            b.isBordered = false
            b.focusRingType = .none
            b.wantsLayer = true
            b.layer?.cornerRadius = 8
            b.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.045).cgColor
            b.layer?.borderWidth = 0.7
            b.layer?.borderColor = NSColor.white.withAlphaComponent(0.075).cgColor
            b.tag = i
            let ps = NSMutableParagraphStyle()
            ps.firstLineHeadIndent = 10
            ps.lineBreakMode = .byTruncatingTail
            b.attributedTitle = NSAttributedString(string: c, attributes: [
                .font: NSFont.monospacedSystemFont(ofSize: 9.5, weight: .medium),
                .foregroundColor: NSColor.white.withAlphaComponent(0.80),
                .paragraphStyle: ps
            ])
            b.alignment = .left
            b.frame = NSRect(x: 14, y: 28 + CGFloat(i) * 32, width: 378, height: 27)
            b.toolTip = "点击复制：\(c)"
            cmd.addSubview(b)
            commandButtons.append(b)
        }

        toastLabel.font = NSFont.systemFont(ofSize: 9.5)
        toastLabel.textColor = NSColor.white.withAlphaComponent(0.42)
        toastLabel.frame = NSRect(x: 14, y: 416, width: 380, height: 14)
        addSubview(toastLabel)
    }

    func refresh() {
        refreshTask()
        buildLabel.stringValue = "构建 \(currentBuildVersion())"
        // 不自动执行 git（项目不在 git 仓库时避免访问「桌面」触发 TCC）；本地工作区直接展示
        branchLabel.stringValue = "本地工作区 · 未初始化 git"
    }

    private func refreshTask() {
        let p = ProgressStore.shared.load()
        if let p = p {
            taskTitle.stringValue = p.title
            let detail = p.detail.isEmpty ? "步骤 \(p.step)/\(max(1, p.total))" : "\(p.detail) · 步骤 \(p.step)/\(max(1, p.total))"
            taskDetail.stringValue = detail
            taskBadge.stringValue = p.done ? "已完成" : "进行中"
            let c = p.done ? Daisy.success : Daisy.primary
            taskBadge.textColor = c
            taskBadge.layer?.backgroundColor = c.withAlphaComponent(0.14).cgColor
        } else {
            taskTitle.stringValue = "暂无进行中的任务"
            taskDetail.stringValue = "记录下一项开发任务"
            taskBadge.stringValue = "空闲"
            taskBadge.textColor = NSColor.white.withAlphaComponent(0.5)
            taskBadge.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.06).cgColor
        }
    }

    private func refreshGit() {
        let root = self.root
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let branch = DevDeckView.git(["rev-parse", "--abbrev-ref", "HEAD"], root)
            let status = DevDeckView.git(["status", "--porcelain"], root)
            let changed = status.split(separator: "\n").filter { !$0.isEmpty }.count
            DispatchQueue.main.async {
                guard let self = self else { return }
                if branch.isEmpty {
                    self.branchLabel.stringValue = "本地工作区 · 未初始化 git"
                } else {
                    self.branchLabel.stringValue = "分支 \(branch) · 变更 \(changed) 个文件"
                }
            }
        }
    }

    private static func git(_ args: [String], _ root: String) -> String {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/git")
        p.arguments = ["-C", root] + args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = Pipe()
        do { try p.run() } catch { return "" }
        p.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    @objc private func switchToMusic() {
        onSwitchToMusic?()
    }

    @objc private func openProject() {
        NSWorkspace.shared.open(URL(fileURLWithPath: root))
    }

    @objc private func copyInstall() {
        copyToPasteboard("./scripts/build.sh", label: "安装命令")
    }

    @objc private func copyCommand(_ sender: NSButton) {
        let i = sender.tag
        guard i >= 0, i < commands.count else { return }
        copyToPasteboard(commands[i], label: commands[i])
    }

    private func copyToPasteboard(_ text: String, label: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)
        toastLabel.stringValue = "已复制：\(label)"
        toastLabel.textColor = Daisy.success
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
            guard let self = self else { return }
            self.toastLabel.stringValue = "点命令复制 · 上滑/下滑切换开发台"
            self.toastLabel.textColor = NSColor.white.withAlphaComponent(0.42)
        }
    }
}

// MARK: - 音乐台（黑胶唱片）
final class TonearmView: NSView {
    override var isOpaque: Bool { false }
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let w = bounds.width, h = bounds.height
        guard w > 10 else { return }
        // 转轴
        let pivot = NSPoint(x: w * 0.84, y: h * 0.84)
        let arm = NSBezierPath()
        arm.move(to: NSPoint(x: pivot.x, y: pivot.y))
        arm.curve(to: NSPoint(x: w * 0.58, y: h * 0.50), controlPoint1: NSPoint(x: w * 0.80, y: h * 0.68), controlPoint2: NSPoint(x: w * 0.72, y: h * 0.55))
        arm.lineWidth = 3.2
        arm.lineCapStyle = .round
        NSColor(calibratedWhite: 0.82, alpha: 0.75).setStroke()
        arm.stroke()
        let arm2 = NSBezierPath()
        arm2.move(to: NSPoint(x: pivot.x, y: pivot.y))
        arm2.curve(to: NSPoint(x: w * 0.58, y: h * 0.50), controlPoint1: NSPoint(x: w * 0.80, y: h * 0.68), controlPoint2: NSPoint(x: w * 0.72, y: h * 0.55))
        arm2.lineWidth = 1.0
        arm2.lineCapStyle = .round
        NSColor.white.withAlphaComponent(0.45).setStroke()
        arm2.stroke()
        // 唱头
        let head = NSBezierPath(roundedRect: NSRect(x: w * 0.52, y: h * 0.44, width: 16, height: 11), xRadius: 3, yRadius: 3)
        NSColor(calibratedWhite: 0.239, alpha: 1).setFill(); head.fill()
        NSColor.white.withAlphaComponent(0.25).setStroke(); head.lineWidth = 0.8; head.stroke()
        // 转轴圆
        let p = NSBezierPath(ovalIn: NSRect(x: pivot.x - 15, y: pivot.y - 15, width: 30, height: 30))
        if let g = NSGradient(colors: [NSColor(calibratedWhite: 0.70, alpha: 1), NSColor(calibratedWhite: 0.28, alpha: 1)]) {
            g.draw(in: p, angle: 45)
        } else { NSColor(calibratedWhite: 0.45, alpha: 1).setFill(); p.fill() }
        NSColor.white.withAlphaComponent(0.35).setStroke(); p.lineWidth = 0.8; p.stroke()
        let inner = NSBezierPath(ovalIn: NSRect(x: pivot.x - 5, y: pivot.y - 5, width: 10, height: 10))
        NSColor(calibratedWhite: 0.15, alpha: 1).setFill(); inner.fill()
    }
}

final class VinylView: NSView {
    private let recordLayer = CALayer()
    private let tonearm = TonearmView(frame: .zero)
    private var spinning = false

    override var isOpaque: Bool { false }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        recordLayer.contentsGravity = .resize
        recordLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        recordLayer.contents = VinylView.makeRecordImage(size: 420)
        recordLayer.contentsScale = NSScreen.main?.backingScaleFactor ?? 2
        addSubview(tonearm)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        if recordLayer.superlayer == nil { layer?.addSublayer(recordLayer) }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        recordLayer.bounds = CGRect(x: 0, y: 0, width: bounds.width, height: bounds.height)
        recordLayer.position = CGPoint(x: bounds.midX, y: bounds.midY)
        CATransaction.commit()
        tonearm.frame = bounds
    }

    func setSpinning(_ spin: Bool) {
        if spin {
            if recordLayer.animation(forKey: "vinyl-spin") == nil {
                let a = CABasicAnimation(keyPath: "transform.rotation.z")
                a.fromValue = 0
                a.toValue = -CGFloat.pi * 2
                a.duration = 7.0
                a.repeatCount = .infinity
                a.isRemovedOnCompletion = false
                a.timingFunction = CAMediaTimingFunction(name: .linear)
                recordLayer.add(a, forKey: "vinyl-spin")
            }
            recordLayer.speed = 1
            spinning = true
        } else {
            recordLayer.speed = 0
            spinning = false
        }
    }

    /// 画一张黑胶：黑色胶片、同心纹路、高光、彩色中心标
    private static func makeRecordImage(size: CGFloat) -> CGImage? {
        let px = Int(size)
        guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let ctx = NSGraphicsContext(bitmapImageRep: rep) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = ctx
        defer { NSGraphicsContext.restoreGraphicsState() }
        let c = NSPoint(x: size / 2, y: size / 2)
        let R = size * 0.46
        // 外圈黑胶
        let disc = NSBezierPath(ovalIn: NSRect(x: c.x - R, y: c.y - R, width: R * 2, height: R * 2))
        if let g = NSGradient(colors: [NSColor(calibratedWhite: 0.12, alpha: 1), NSColor(calibratedWhite: 0.025, alpha: 1), NSColor(calibratedWhite: 0.075, alpha: 1)]) {
            g.draw(in: disc, angle: 35)
        }
        NSColor.white.withAlphaComponent(0.18).setStroke(); disc.lineWidth = size * 0.006; disc.stroke()
        // 同心纹路
        var r = R * 0.36
        while r < R * 0.94 {
            let groove = NSBezierPath(ovalIn: NSRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
            groove.lineWidth = size * 0.0022
            let a: CGFloat = (Int(r * 10) % 3 == 0) ? 0.12 : 0.07
            NSColor.white.withAlphaComponent(a).setStroke()
            groove.stroke()
            r += size * 0.0105
        }
        // 斜向高光
        let sheen = NSBezierPath()
        sheen.move(to: NSPoint(x: c.x - R * 0.72, y: c.y + R * 0.55))
        sheen.line(to: NSPoint(x: c.x - R * 0.30, y: c.y + R * 0.80))
        sheen.line(to: NSPoint(x: c.x + R * 0.35, y: c.y - R * 0.78))
        sheen.line(to: NSPoint(x: c.x - R * 0.10, y: c.y - R * 0.55))
        sheen.close()
        NSColor.white.withAlphaComponent(0.055).setFill(); sheen.fill()
        // 中心标
        let lr = R * 0.32
        let label = NSBezierPath(ovalIn: NSRect(x: c.x - lr, y: c.y - lr, width: lr * 2, height: lr * 2))
        if let g = NSGradient(colors: [Daisy.secondary, Daisy.primary]) {
            g.draw(in: label, angle: 45)
        } else { Daisy.secondary.setFill(); label.fill() }
        NSColor.white.withAlphaComponent(0.55).setStroke(); label.lineWidth = size * 0.005; label.stroke()
        let inner = NSBezierPath(ovalIn: NSRect(x: c.x - lr * 0.84, y: c.y - lr * 0.84, width: lr * 1.68, height: lr * 1.68))
        inner.lineWidth = size * 0.002
        NSColor.white.withAlphaComponent(0.32).setStroke(); inner.stroke()
        // 中心小孔
        let hole = NSBezierPath(ovalIn: NSRect(x: c.x - size * 0.012, y: c.y - size * 0.012, width: size * 0.024, height: size * 0.024))
        NSColor(calibratedWhite: 0.05, alpha: 1).setFill(); hole.fill()
        // 音符 + 文字
        let note = "♪" as NSString
        let na: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: size * 0.13, weight: .bold), .foregroundColor: NSColor.white.withAlphaComponent(0.92)]
        let ns = note.size(withAttributes: na)
        note.draw(at: NSPoint(x: c.x - ns.width / 2, y: c.y + size * 0.015), withAttributes: na)
        let brand = "LIUHAI" as NSString
        let ba: [NSAttributedString.Key: Any] = [.font: NSFont.monospacedSystemFont(ofSize: size * 0.026, weight: .semibold), .foregroundColor: NSColor.white.withAlphaComponent(0.78), .kern: size * 0.005]
        let bs = brand.size(withAttributes: ba)
        brand.draw(at: NSPoint(x: c.x - bs.width / 2, y: c.y - size * 0.105), withAttributes: ba)
        return rep.cgImage
    }
}

// MARK: - 在线音乐（网易云公开搜索接口，无需 key；VIP/版权曲可能无法播放）
struct NetEaseTrack {
    let id: Int
    let title: String
    let artist: String
    let album: String
}

final class NetEaseMusic {
    static let shared = NetEaseMusic()
    private let session: URLSession = {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest = 15
        cfg.timeoutIntervalForResource = 40
        return URLSession(configuration: cfg)
    }()

    private func request(_ url: URL) -> URLRequest {
        var req = URLRequest(url: url)
        req.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://music.163.com/", forHTTPHeaderField: "Referer")
        return req
    }

    func search(_ query: String, completion: @escaping (Result<[NetEaseTrack], Error>) -> Void) {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { completion(.success([])); return }
        var comps = URLComponents(string: "https://music.163.com/api/search/get/web")!
        comps.queryItems = [
            URLQueryItem(name: "csrf_token", value: ""),
            URLQueryItem(name: "s", value: q),
            URLQueryItem(name: "type", value: "1"),
            URLQueryItem(name: "offset", value: "0"),
            URLQueryItem(name: "total", value: "true"),
            URLQueryItem(name: "limit", value: "8")
        ]
        guard let url = comps.url else { completion(.failure(NSError(domain: "NetEase", code: 1))); return }
        session.dataTask(with: request(url)) { data, response, error in
            if let error = error { DispatchQueue.main.async { completion(.failure(error)) }; return }
            guard let data = data, let http = response as? HTTPURLResponse, http.statusCode == 200,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let result = obj["result"] as? [String: Any],
                  let songs = result["songs"] as? [[String: Any]] else {
                DispatchQueue.main.async { completion(.failure(NSError(domain: "NetEase", code: 2, userInfo: [NSLocalizedDescriptionKey: "搜索失败，稍后再试"]))) }
                return
            }
            let tracks: [NetEaseTrack] = songs.compactMap { s in
                guard let id = s["id"] as? Int else { return nil }
                let name = (s["name"] as? String) ?? "未知歌曲"
                let artists = (s["artists"] as? [[String: Any]] ?? []).compactMap { $0["name"] as? String }.joined(separator: " / ")
                let album = ((s["album"] as? [String: Any])?["name"] as? String) ?? ""
                return NetEaseTrack(id: id, title: name, artist: artists.isEmpty ? "未知歌手" : artists, album: album)
            }
            DispatchQueue.main.async { completion(.success(tracks)) }
        }.resume()
    }

    /// 下载到 ~/.notchstats/music-cache 再播放；outer/url 对多数非 VIP 歌曲返回 128k MP3
    func download(_ track: NetEaseTrack, completion: @escaping (Result<URL, Error>) -> Void) {
        guard let url = URL(string: "https://music.163.com/song/media/outer/url?id=\(track.id).mp3") else {
            completion(.failure(NSError(domain: "NetEase", code: 3))); return
        }
        session.dataTask(with: request(url)) { data, response, error in
            if let error = error { DispatchQueue.main.async { completion(.failure(error)) }; return }
            let http = response as? HTTPURLResponse
            let mime = http?.mimeType?.lowercased() ?? ""
            guard let data = data, data.count > 20_000, mime != "text/html", mime != "application/json" else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "NetEase", code: 4, userInfo: [NSLocalizedDescriptionKey: "这首歌可能是 VIP / 版权曲，暂时无法在线播放"])))
                }
                return
            }
            let dir = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".notchstats/music-cache", isDirectory: true)
            do {
                try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
                let file = dir.appendingPathComponent("\(track.id).mp3")
                try data.write(to: file, options: .atomic)
                DispatchQueue.main.async { completion(.success(file)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }
}

final class OnlineMusicPanel: NSObject, NSSearchFieldDelegate {
    var onPick: ((NetEaseTrack) -> Void)?
    private var panel: NSPanel!
    private let searchField = NSSearchField()
    private let searchButton = DaisyButton(title: "搜索", symbol: "magnifyingglass", target: nil, action: #selector(noop), fill: Daisy.primary)
    private let statusLabel = NSTextField(labelWithString: "输入歌名或歌手，例如：起风了 / 周杰伦")
    private let hintLabel = NSTextField(labelWithString: "网易云搜索 · 汽水音乐暂无公开接口 · VIP/版权曲可能无法试听")
    private var results: [NetEaseTrack] = []
    private var rowButtons: [NSButton] = []
    private var searching = false
    private var debounce: Timer?

    @objc private func noop() {}

    override init() {
        super.init()
        let p = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 390, height: 390),
                        styleMask: [.titled, .closable, .utilityWindow], backing: .buffered, defer: false)
        p.title = "在线音乐 · 网易云"
        p.isReleasedWhenClosed = false
        p.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.hidesOnDeactivate = false
        p.backgroundColor = NSColor(calibratedWhite: 0.10, alpha: 1)
        p.isOpaque = true
        p.titlebarAppearsTransparent = false
        panel = p
        let root = FlippedCardView(frame: NSRect(x: 0, y: 0, width: 390, height: 390))
        root.wantsLayer = true
        root.layer?.backgroundColor = NSColor(calibratedWhite: 0.10, alpha: 1).cgColor
        p.contentView = root

        searchField.placeholderString = "搜索歌曲 / 歌手…"
        searchField.font = NSFont.systemFont(ofSize: 12)
        searchField.delegate = self
        searchField.target = self; searchField.action = #selector(doSearch)
        searchField.frame = NSRect(x: 16, y: 14, width: 282, height: 28)
        root.addSubview(searchField)
        searchButton.target = self; searchButton.action = #selector(doSearch)
        searchButton.frame = NSRect(x: 306, y: 15, width: 68, height: 26)
        root.addSubview(searchButton)

        statusLabel.font = NSFont.systemFont(ofSize: 10.5)
        statusLabel.textColor = NSColor.white.withAlphaComponent(0.55)
        statusLabel.lineBreakMode = .byTruncatingTail
        statusLabel.frame = NSRect(x: 16, y: 52, width: 356, height: 16)
        root.addSubview(statusLabel)

        for i in 0..<8 {
            let b = NSButton(title: "", target: self, action: #selector(pickRow(_:)))
            b.isBordered = false
            b.focusRingType = .none
            b.alignment = .left
            b.lineBreakMode = .byTruncatingTail
            b.wantsLayer = true
            b.layer?.cornerRadius = 7
            b.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
            b.layer?.borderWidth = 0.7
            b.layer?.borderColor = NSColor.white.withAlphaComponent(0.08).cgColor
            b.tag = i
            b.isHidden = true
            b.frame = NSRect(x: 16, y: 78 + CGFloat(i) * 34, width: 356, height: 29)
            root.addSubview(b)
            rowButtons.append(b)
        }
        hintLabel.font = NSFont.systemFont(ofSize: 9)
        hintLabel.textColor = NSColor.white.withAlphaComponent(0.34)
        hintLabel.alignment = .center
        hintLabel.frame = NSRect(x: 12, y: 366, width: 366, height: 14)
        root.addSubview(hintLabel)
    }

    func show() {
        if panel == nil { return }
        panel.center()
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        panel.makeFirstResponder(searchField)
    }

    func controlTextDidChange(_ obj: Notification) {
        debounce?.invalidate()
        let t = Timer(timeInterval: 0.55, repeats: false) { [weak self] _ in self?.doSearch() }
        RunLoop.main.add(t, forMode: .common)
        debounce = t
    }

    @objc func doSearch() {
        let q = searchField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { statusLabel.stringValue = "先输入歌名或歌手"; return }
        guard !searching else { return }
        searching = true
        statusLabel.stringValue = "正在搜索 “\(q)” …"
        for b in rowButtons { b.isHidden = true }
        NetEaseMusic.shared.search(q) { [weak self] result in
            guard let self = self else { return }
            self.searching = false
            switch result {
            case .failure(let err):
                self.statusLabel.stringValue = err.localizedDescription
            case .success(let tracks):
                self.results = tracks
                self.renderResults()
            }
        }
    }

    private func renderResults() {
        guard !results.isEmpty else {
            statusLabel.stringValue = "没有找到结果，换个关键词试试"
            for b in rowButtons { b.isHidden = true }
            return
        }
        statusLabel.stringValue = "找到 \(results.count) 首 · 点一首在线播放"
        for (i, b) in rowButtons.enumerated() {
            guard i < results.count else { b.isHidden = true; continue }
            b.isHidden = false
            let t = results[i]
            let a = NSMutableParagraphStyle(); a.firstLineHeadIndent = 10; a.lineBreakMode = .byTruncatingTail
            b.attributedTitle = NSAttributedString(string: "\(t.title)  —  \(t.artist)", attributes: [
                .font: NSFont.systemFont(ofSize: 10.5, weight: .medium),
                .foregroundColor: NSColor.white.withAlphaComponent(0.88),
                .paragraphStyle: a
            ])
        }
    }

    @objc private func pickRow(_ sender: NSButton) {
        let i = sender.tag
        guard i >= 0, i < results.count else { return }
        let track = results[i]
        panel.orderOut(nil)
        onPick?(track)
    }
}

final class MusicDeckView: NSView, NSSoundDelegate {
    var onSwitchToDev: (() -> Void)?

    private let iconChip = NSView()
    private let titleLabel = NSTextField(labelWithString: "音乐台")
    private let subLabel = NSTextField(labelWithString: "黑胶唱片 · 本地音乐")
    private let chooseButton = DaisyButton(title: "选择音乐", symbol: "folder.badge.plus", target: nil, action: #selector(noop), fill: Daisy.secondary)
    private let devButton = DaisyButton(title: "开发台", symbol: "hammer.fill", target: nil, action: #selector(noop), fill: Daisy.secondary)
    private let vinyl = VinylView(frame: .zero)
    private let trackTitle = NSTextField(labelWithString: "还没有音乐")
    private let trackArtist = NSTextField(labelWithString: "点「选择音乐」添加 MP3 / M4A / WAV")
    private let slider = NSSlider()
    private let elapsedLabel = NSTextField(labelWithString: "00:00")
    private let durationLabel = NSTextField(labelWithString: "00:00")
    private let prevButton = DaisyButton(title: "", symbol: "backward.end.fill", target: nil, action: #selector(noop), fill: Daisy.secondary)
    private let playButton = DaisyButton(title: "", symbol: "play.fill", target: nil, action: #selector(noop), fill: Daisy.primary)
    private let nextButton = DaisyButton(title: "", symbol: "forward.end.fill", target: nil, action: #selector(noop), fill: Daisy.secondary)
    private let listTitle = NSTextField(labelWithString: "播放列表")
    private let onlineButton = DaisyButton(title: "在线", symbol: "globe", target: nil, action: #selector(noop), fill: Daisy.primary)
    private var onlinePanel: OnlineMusicPanel?
    private var onlineTitles: [String: (title: String, artist: String)] = [:]
    private let listCard = FlippedCardView(frame: .zero)
    private var rowButtons: [NSButton] = []
    private var rowStart = 0
    private var playlist: [URL] = []
    private var currentIndex = 0
    private var sound: NSSound?
    private var timer: Timer?
    private var hasTriedPlay = false

    override var isFlipped: Bool { true }
    override var isOpaque: Bool { false }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        buildUI()
        loadPlaylist()
        let t = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }
    required init?(coder: NSCoder) { fatalError() }
    deinit { timer?.invalidate(); sound?.stop() }

    @objc private func noop() {}

    private func buildUI() {
        iconChip.frame = NSRect(x: 12, y: 10, width: 26, height: 26)
        iconChip.wantsLayer = true
        iconChip.layer?.cornerRadius = 8
        iconChip.layer?.backgroundColor = Daisy.primary.withAlphaComponent(0.22).cgColor
        iconChip.layer?.borderWidth = 0.8
        iconChip.layer?.borderColor = Daisy.primary.withAlphaComponent(0.45).cgColor
        addSubview(iconChip)
        let icon = NSImageView(frame: NSRect(x: 6, y: 6, width: 14, height: 14))
        icon.image = NSImage(systemSymbolName: "music.note", accessibilityDescription: "音乐台")
        icon.contentTintColor = Daisy.primary
        icon.imageScaling = .scaleProportionallyDown
        iconChip.addSubview(icon)
        titleLabel.font = NSFont.systemFont(ofSize: 15, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.frame = NSRect(x: 46, y: 11, width: 100, height: 20)
        addSubview(titleLabel)
        subLabel.font = NSFont.monospacedSystemFont(ofSize: 8.5, weight: .medium)
        subLabel.textColor = NSColor.white.withAlphaComponent(0.36)
        subLabel.frame = NSRect(x: 116, y: 15, width: 140, height: 14)
        addSubview(subLabel)
        chooseButton.target = self; chooseButton.action = #selector(chooseMusic)
        chooseButton.frame = NSRect(x: 256, y: 9, width: 80, height: 24)
        addSubview(chooseButton)
        devButton.target = self; devButton.action = #selector(switchToDev)
        devButton.frame = NSRect(x: 342, y: 9, width: 64, height: 24)
        addSubview(devButton)

        vinyl.frame = NSRect(x: 122, y: 42, width: 186, height: 186)
        addSubview(vinyl)

        trackTitle.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        trackTitle.textColor = .white
        trackTitle.alignment = .center
        trackTitle.lineBreakMode = .byTruncatingTail
        trackTitle.frame = NSRect(x: 24, y: 236, width: 382, height: 20)
        addSubview(trackTitle)
        trackArtist.font = NSFont.systemFont(ofSize: 9.5)
        trackArtist.textColor = NSColor.white.withAlphaComponent(0.48)
        trackArtist.alignment = .center
        trackArtist.lineBreakMode = .byTruncatingTail
        trackArtist.frame = NSRect(x: 24, y: 258, width: 382, height: 14)
        addSubview(trackArtist)

        slider.minValue = 0; slider.maxValue = 1; slider.doubleValue = 0
        slider.isContinuous = true
        slider.controlSize = .small
        slider.trackFillColor = Daisy.primary
        slider.target = self; slider.action = #selector(seekChanged)
        slider.frame = NSRect(x: 24, y: 282, width: 382, height: 18)
        addSubview(slider)
        for l in [elapsedLabel, durationLabel] {
            l.font = NSFont.monospacedDigitSystemFont(ofSize: 9, weight: .medium)
            l.textColor = NSColor.white.withAlphaComponent(0.45)
        }
        elapsedLabel.alignment = .left
        durationLabel.alignment = .right
        elapsedLabel.frame = NSRect(x: 24, y: 302, width: 70, height: 14)
        durationLabel.frame = NSRect(x: 336, y: 302, width: 70, height: 14)
        addSubview(elapsedLabel); addSubview(durationLabel)

        prevButton.target = self; prevButton.action = #selector(prevTrack)
        playButton.target = self; playButton.action = #selector(togglePlay)
        nextButton.target = self; nextButton.action = #selector(nextTrack)
        // 三个按钮统一 40pt 圆、同一基线、等距（中心 166 / 216 / 266）
        let iconCfg = NSImage.SymbolConfiguration(pointSize: 13, weight: .semibold)
        let prevImg = NSImage(systemSymbolName: "backward.end.fill", accessibilityDescription: "上一首")?.withSymbolConfiguration(iconCfg)
        let playImg = NSImage(systemSymbolName: "play.fill", accessibilityDescription: "播放")?.withSymbolConfiguration(iconCfg)
        let nextImg = NSImage(systemSymbolName: "forward.end.fill", accessibilityDescription: "下一首")?.withSymbolConfiguration(iconCfg)
        for (b, img) in [(prevButton, prevImg), (playButton, playImg), (nextButton, nextImg)] {
            b.image = img
            b.imagePosition = .imageOnly
            b.imageHugsTitle = false
            b.alignment = .center
            b.imageScaling = .scaleProportionallyDown
            b.layer?.cornerRadius = 20
            b.frame = NSRect(x: b === prevButton ? 146 : (b === playButton ? 196 : 246), y: 318, width: 40, height: 40)
        }
        addSubview(prevButton); addSubview(playButton); addSubview(nextButton)

        listCard.frame = NSRect(x: 12, y: 368, width: 406, height: 86)
        listCard.wantsLayer = true
        listCard.layer?.backgroundColor = Daisy.cardFill.withAlphaComponent(0.55).cgColor
        listCard.layer?.cornerRadius = 12
        listCard.layer?.borderWidth = 0.8
        listCard.layer?.borderColor = NSColor.white.withAlphaComponent(0.09).cgColor
        addSubview(listCard)
        listTitle.font = NSFont.systemFont(ofSize: 9.5, weight: .semibold)
        listTitle.textColor = NSColor.white.withAlphaComponent(0.5)
        listTitle.frame = NSRect(x: 12, y: 7, width: 260, height: 13)
        listCard.addSubview(listTitle)
        onlineButton.target = self; onlineButton.action = #selector(openOnlineSearch)
        onlineButton.frame = NSRect(x: 320, y: 2, width: 74, height: 18)
        onlineButton.layer?.cornerRadius = 7
        onlineButton.toolTip = "搜索网易云音乐在线播放（无需 API key；VIP/版权曲可能无法试听）"
        listCard.addSubview(onlineButton)
        for i in 0..<3 {
            let b = NSButton(title: "", target: self, action: #selector(rowClicked(_:)))
            b.isBordered = false
            b.focusRingType = .none
            b.alignment = .left
            b.lineBreakMode = .byTruncatingTail
            b.wantsLayer = true
            b.layer?.cornerRadius = 6
            b.tag = i
            b.frame = NSRect(x: 8, y: 22 + CGFloat(i) * 20, width: 390, height: 19)
            listCard.addSubview(b)
            rowButtons.append(b)
        }
    }

    // MARK: 播放列表
    private func loadPlaylist() {
        let key = "ns.musicPlaylist"
        // 内置 3 首示例曲（始终可用，不依赖任何网络接口）
        var urls: [URL] = []
        for name in ["music-demo", "music-demo-2", "music-demo-3"] {
            if let u = Bundle.main.url(forResource: name, withExtension: "wav") { urls.append(u) }
        }
        let builtinPaths = Set(urls.map { $0.path })
        // 用户之前通过「选择音乐」添加的本地文件（自动记住）
        let saved = (UserDefaults.standard.stringArray(forKey: key) ?? [])
            .map { URL(fileURLWithPath: $0) }
            .filter { FileManager.default.fileExists(atPath: $0.path) && !builtinPaths.contains($0.path) }
        for u in saved where !urls.contains(where: { $0.path == u.path }) { urls.append(u) }
        playlist = urls
        currentIndex = 0
        updateTrackInfo()
        reloadRows()
        // 不自动扫描 ~/Music：在 macOS 26 上会触发「媒体与 Apple Music」TCC 弹窗；
        // 用户可以用「选择音乐」选文件或整个文件夹，由系统面板明确授权。
    }

    private func audioFiles(in folder: URL) -> [URL] {
        let exts: Set<String> = ["mp3", "m4a", "wav", "aiff", "aif"]
        var out: [URL] = []
        if let en = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
            for case let u as URL in en {
                if out.count >= 80 { break }
                if exts.contains(u.pathExtension.lowercased()) { out.append(u) }
            }
        }
        return out.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
    }

    private func scanLocalMusicAsync() {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let home = FileManager.default.homeDirectoryForCurrentUser
            // 只自动扫描 ~/Music，避免启动时触发「桌面」TCC 弹窗；其他位置用「选择音乐」手动授权
            let roots = [home.appendingPathComponent("Music")]
            let exts: Set<String> = ["mp3", "m4a", "wav", "aiff", "aif"]
            var found: [URL] = []
            for root in roots where FileManager.default.fileExists(atPath: root.path) {
                if let en = FileManager.default.enumerator(at: root, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
                    for case let u as URL in en {
                        if found.count >= 80 { break }
                        if exts.contains(u.pathExtension.lowercased()) { found.append(u) }
                    }
                }
            }
            DispatchQueue.main.async {
                guard let self = self else { return }
                let existing = Set(self.playlist.map { $0.path })
                let new = found.filter { !existing.contains($0.path) }.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
                guard !new.isEmpty else { return }
                self.playlist.append(contentsOf: new)
                self.persistPlaylist()
                self.reloadRows()
            }
        }
    }

    private func persistPlaylist() {
        // 在线歌曲只缓存在 ~/.notchstats/music-cache，不写入持久播放列表；下次可重新搜索
        let cacheDir = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".notchstats/music-cache").path
        let paths = playlist.map { $0.path }.filter { !$0.hasPrefix(cacheDir) }
        UserDefaults.standard.set(Array(paths.prefix(80)), forKey: "ns.musicPlaylist")
    }

    private func reloadRows() {
        let total = playlist.count
        rowStart = max(0, min(currentIndex - 1, total - 3))
        listTitle.stringValue = total == 0 ? "播放列表 · 空" : "播放列表 · \(currentIndex + 1)/\(total) · 第 \(rowStart + 1)–\(min(total, rowStart + 3)) 首"
        for (i, b) in rowButtons.enumerated() {
            let idx = rowStart + i
            if idx >= total {
                b.isHidden = true
                continue
            }
            b.isHidden = false
            b.tag = idx
            let u = playlist[idx]
            let name = displayName(u).title
            let on = idx == currentIndex
            b.attributedTitle = NSAttributedString(string: (on ? "♪ " : "   ") + name, attributes: [
                .font: NSFont.systemFont(ofSize: 10, weight: on ? .semibold : .regular),
                .foregroundColor: on ? Daisy.primary : NSColor.white.withAlphaComponent(0.78)
            ])
            b.layer?.backgroundColor = on ? Daisy.primary.withAlphaComponent(0.12).cgColor : NSColor.clear.cgColor
        }
    }

    private func displayName(_ u: URL) -> (title: String, artist: String) {
        if let m = onlineTitles[u.path] { return (m.title, m.artist) }
        switch u.lastPathComponent {
        case "music-demo.wav": return ("星夜刘海", "NotchStats · 内置氛围曲")
        case "music-demo-2.wav": return ("雨夜书房", "NotchStats · 内置氛围曲")
        case "music-demo-3.wav": return ("晨光微露", "NotchStats · 内置氛围曲")
        default: break
        }
        let base = u.deletingPathExtension().lastPathComponent
        let parts = base.components(separatedBy: " - ")
        if parts.count >= 2 {
            return (parts.dropFirst().joined(separator: " - "), parts[0])
        }
        let folder = u.deletingLastPathComponent().lastPathComponent
        return (base, folder.isEmpty ? "本地音乐" : folder)
    }

    private func updateTrackInfo() {
        guard currentIndex >= 0, currentIndex < playlist.count else {
            trackTitle.stringValue = "还没有音乐"
            trackArtist.stringValue = "点「选择音乐」添加 MP3 / M4A / WAV"
            elapsedLabel.stringValue = "00:00"; durationLabel.stringValue = "00:00"
            slider.doubleValue = 0; slider.isEnabled = false
            vinyl.setSpinning(false)
            return
        }
        let d = displayName(playlist[currentIndex])
        trackTitle.stringValue = d.title
        trackArtist.stringValue = d.artist
        if let s = sound { durationLabel.stringValue = fmt(s.duration) }
    }

    private func fmt(_ t: TimeInterval) -> String {
        let s = max(0, Int(t.rounded()))
        return String(format: "%02d:%02d", s / 60, s % 60)
    }

    // MARK: 播放控制
    private func play(index: Int) {
        guard index >= 0, index < playlist.count else { return }
        sound?.stop()
        sound = nil
        currentIndex = index
        let u = playlist[index]
        guard let s = NSSound(contentsOf: u, byReference: true) else {
            trackTitle.stringValue = displayName(u).title
            trackArtist.stringValue = "无法播放这个文件（支持 MP3 / M4A / WAV / AIFF）"
            elapsedLabel.stringValue = "00:00"; durationLabel.stringValue = "00:00"
            updateTrackInfo()
            reloadRows()
            return
        }
        s.delegate = self
        s.volume = 0.75
        sound = s
        slider.isEnabled = true
        slider.maxValue = max(0.1, s.duration)
        slider.doubleValue = 0
        elapsedLabel.stringValue = "00:00"
        durationLabel.stringValue = fmt(s.duration)
        updateTrackInfo()
        reloadRows()
        if s.play() {
            hasTriedPlay = true
            playButton.image = NSImage(systemSymbolName: "pause.fill", accessibilityDescription: "暂停")?.withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 13, weight: .semibold))
            vinyl.setSpinning(true)
        } else {
            trackArtist.stringValue = "播放失败，试试其他音频文件"
            playButton.image = NSImage(systemSymbolName: "play.fill", accessibilityDescription: "播放")
            vinyl.setSpinning(false)
        }
    }

    @objc private func togglePlay() {
        if let s = sound {
            if s.isPlaying {
                s.pause()
                playButton.image = NSImage(systemSymbolName: "play.fill", accessibilityDescription: "播放")?.withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 13, weight: .semibold))
                vinyl.setSpinning(false)
            } else {
                if s.currentTime >= s.duration - 0.15 { s.currentTime = 0 }
                s.play()
                playButton.image = NSImage(systemSymbolName: "pause.fill", accessibilityDescription: "暂停")
                vinyl.setSpinning(true)
            }
        } else if !playlist.isEmpty {
            play(index: currentIndex)
        }
    }

    @objc private func prevTrack() {
        guard !playlist.isEmpty else { return }
        play(index: (currentIndex - 1 + playlist.count) % playlist.count)
    }

    @objc private func nextTrack() {
        guard !playlist.isEmpty else { return }
        play(index: (currentIndex + 1) % playlist.count)
    }

    @objc private func rowClicked(_ sender: NSButton) {
        play(index: sender.tag)
    }

    @objc private func seekChanged() {
        guard let s = sound else { return }
        s.currentTime = min(s.duration, max(0, slider.doubleValue))
        elapsedLabel.stringValue = fmt(s.currentTime)
    }

    private func tick() {
        guard let s = sound else { return }
        let t = min(max(0, s.currentTime), max(0, s.duration))
        slider.maxValue = max(0.1, s.duration)
        slider.doubleValue = t
        elapsedLabel.stringValue = fmt(t)
    }

    func sound(_ sound: NSSound, didFinishPlaying flag: Bool) {
        guard flag, sound === self.sound else { return }
        if playlist.count > 1 {
            play(index: (currentIndex + 1) % playlist.count)
        } else {
            playButton.image = NSImage(systemSymbolName: "play.fill", accessibilityDescription: "播放")
            vinyl.setSpinning(false)
            elapsedLabel.stringValue = "00:00"; slider.doubleValue = 0
            self.sound?.currentTime = 0
        }
    }

    @objc private func openOnlineSearch() {
        if onlinePanel == nil {
            let p = OnlineMusicPanel()
            p.onPick = { [weak self] track in self?.playOnline(track) }
            onlinePanel = p
        }
        onlinePanel?.show()
    }

    private func playOnline(_ track: NetEaseTrack) {
        trackTitle.stringValue = track.title
        trackArtist.stringValue = "正在加载在线音乐…"
        playButton.image = NSImage(systemSymbolName: "play.fill", accessibilityDescription: "播放")?.withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 13, weight: .semibold))
        NetEaseMusic.shared.download(track) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let err):
                self.trackArtist.stringValue = err.localizedDescription
            case .success(let url):
                self.onlineTitles[url.path] = (title: track.title, artist: track.artist + (track.album.isEmpty ? "" : " · " + track.album))
                let existed = self.playlist.firstIndex(where: { $0.path == url.path })
                if let idx = existed {
                    self.currentIndex = idx
                } else {
                    self.playlist.append(url)
                    self.currentIndex = self.playlist.count - 1
                }
                self.reloadRows()
                self.play(index: self.currentIndex)
            }
        }
    }

    @objc private func chooseMusic() {
        let panel = NSOpenPanel()
        panel.title = "选择音乐文件或文件夹"
        panel.message = "可选 MP3 / M4A / WAV / AIFF，或直接选一个音乐文件夹（自动导入里面的音频）"
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = true
        panel.canChooseFiles = true
        panel.allowedFileTypes = ["mp3", "m4a", "wav", "aiff", "aif"]
        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK else { return }
        var candidates: [URL] = []
        for u in panel.urls {
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: u.path, isDirectory: &isDir), isDir.boolValue {
                candidates.append(contentsOf: audioFiles(in: u))
            } else {
                candidates.append(u)
            }
        }
        let existing = Set(playlist.map { $0.path })
        let new = candidates.filter { !existing.contains($0.path) && FileManager.default.fileExists(atPath: $0.path) }
        guard !new.isEmpty else { return }
        playlist.append(contentsOf: new)
        persistPlaylist()
        currentIndex = max(0, playlist.count - new.count)
        updateTrackInfo()
        reloadRows()
        play(index: currentIndex)
    }

    @objc private func switchToDev() {
        onSwitchToDev?()
    }

    func refresh() {
        if playlist.isEmpty { loadPlaylist() }
        updateTrackInfo()
        reloadRows()
    }
}

// MARK: - 跑马灯格言
final class MarqueeView: NSView {
    private var phrases: [String] = []
    private var rendered = ""
    private var textWidth: CGFloat = 0
    private var offset: CGFloat = 0
    private var scrollSpeed: CGFloat = 26
    private var timer: Timer?
    private var lastTime: CFTimeInterval = CACurrentMediaTime()
    private let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 10.5, weight: .medium),
        .foregroundColor: NSColor.white.withAlphaComponent(0.82)
    ]
    private let defaultText = "保持热爱，奔赴山海。 | 慢慢来，比较快。 | 你正在成为更厉害的自己。"

    override var isOpaque: Bool { false }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        let t = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        setText(defaultText)
    }
    required init?(coder: NSCoder) { fatalError() }
    deinit { timer?.invalidate() }

    func setText(_ raw: String) {
        let parts = raw.components(separatedBy: CharacterSet(charactersIn: "\n|"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        phrases = parts.isEmpty ? ["保持热爱，奔赴山海。"] : parts
        rendered = phrases.joined(separator: "   ✦   ")
        let sz = (rendered as NSString).size(withAttributes: attrs)
        textWidth = sz.width
        scrollSpeed = max(26, min(140, textWidth / 150)) // 长文提速，避免 1 万字爬得太慢
        offset = 0
        needsDisplay = true
    }

    private func tick() {
        guard let w = window, w.isVisible else { return }
        let now = CACurrentMediaTime()
        let dt = max(0.001, min(0.05, CGFloat(now - lastTime)))
        lastTime = now
        let loop = textWidth + 48
        guard loop > 1 else { return }
        offset += scrollSpeed * dt
        if offset >= loop { offset -= loop }
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let r = bounds.insetBy(dx: 0.5, dy: 0.5)
        let box = NSBezierPath(roundedRect: r, xRadius: 8, yRadius: 8)
        Daisy.cardFill.withAlphaComponent(0.48).setFill(); box.fill()
        NSColor.white.withAlphaComponent(0.09).setStroke(); box.lineWidth = 0.8; box.stroke()
        ctx.saveGState()
        box.addClip()
        let attr = NSAttributedString(string: rendered, attributes: attrs)
        let sz = attr.size()
        let y = (bounds.height - sz.height) / 2
        let x = 16 - offset
        attr.draw(at: NSPoint(x: x, y: y))
        if textWidth > 0 {
            attr.draw(at: NSPoint(x: x + textWidth + 48, y: y))
        }
        ctx.restoreGState()
    }
}

// MARK: - 小恐龙跳仙人掌（刘海板插件 12）
private struct DinoObstacle {
    var x: CGFloat
    let w: CGFloat
    let h: CGFloat
}

final class DinoGameView: NSView {
    private enum GameState { case ready, running, over }
    private var state: GameState = .ready
    private var active = false
    private var timer: Timer?
    private var lastTime: CFTimeInterval = CACurrentMediaTime()
    private var stars: [(x: CGFloat, y: CGFloat, r: CGFloat)] = []

    private let dinoX: CGFloat = 54
    private let dinoW: CGFloat = 36
    private let dinoH: CGFloat = 38
    private var dinoHeight: CGFloat = 0
    private var dinoVY: CGFloat = 0
    private var legPhase: CGFloat = 0

    private var obstacles: [DinoObstacle] = []
    private var speed: CGFloat = 280
    private var distance: CGFloat = 0
    private var score = 0
    private var highScore = UserDefaults.standard.integer(forKey: "notchstats.dinoHighScore")
    private var spawnDist: CGFloat = 0
    private var nextGap: CGFloat = 260
    private var groundOffset: CGFloat = 0
    private var cloudOffset: CGFloat = 0
    private var overAt: CFTimeInterval = 0
    private let groundInset: CGFloat = 64

    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    private var groundY: CGFloat { bounds.height - groundInset }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = 12
        layer?.masksToBounds = true
        layer?.backgroundColor = NSColor(calibratedRed: 0.035, green: 0.048, blue: 0.07, alpha: 1).cgColor
        // 固定星星，避免每帧随机闪烁
        var seed: UInt64 = 0x9E3779B97F4A7C15
        func rnd() -> CGFloat {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return CGFloat((seed >> 33) & 0xFFFF) / 65535.0
        }
        for _ in 0..<26 {
            stars.append((x: rnd() * 390 + 8, y: rnd() * 170 + 8, r: rnd() * 1.2 + 0.5))
        }
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }
    required init?(coder: NSCoder) { fatalError() }
    deinit { timer?.invalidate() }

    func setActive(_ on: Bool) {
        active = on
        lastTime = CACurrentMediaTime()
        if on { needsDisplay = true }
    }

    private func resetRun() {
        state = .ready
        obstacles = []
        speed = 280
        distance = 0
        score = 0
        dinoHeight = 0
        dinoVY = 0
        spawnDist = 0
        nextGap = 260
        groundOffset = 0
        overAt = 0
    }

    func jumpOrStart() {
        window?.makeKey()
        let now = CACurrentMediaTime()
        if state == .over {
            guard now - overAt > 0.35 else { return }
            resetRun()
            state = .running
            dinoVY = 770
            return
        }
        if state == .ready {
            resetRun()
            state = .running
            dinoVY = 770
            return
        }
        if state == .running, dinoHeight <= 0.5 {
            dinoVY = 770
        }
    }

    override func mouseDown(with event: NSEvent) {
        jumpOrStart()
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 49 || event.keyCode == 126 { jumpOrStart() } else { super.keyDown(with: event) }
    }

    private func tick() {
        guard active, let w = window, w.isVisible else { return }
        let now = CACurrentMediaTime()
        let dt = max(0.001, min(0.04, CGFloat(now - lastTime)))
        lastTime = now
        if state == .running {
            speed = min(760, 280 + CGFloat(score) * 0.12)
            distance += speed * dt
            groundOffset += speed * dt
            cloudOffset += speed * 0.10 * dt
            legPhase += dt * 13
            // 跳跃
            if dinoHeight > 0 || dinoVY > 0 {
                dinoHeight += dinoVY * dt
                dinoVY -= 2100 * dt
                if dinoHeight <= 0 { dinoHeight = 0; dinoVY = 0 }
            }
            // 障碍
            for i in obstacles.indices { obstacles[i].x -= speed * dt }
            obstacles.removeAll { $0.x + $0.w < -20 }
            spawnDist += speed * dt
            if spawnDist >= nextGap {
                let h = CGFloat.random(in: 34...58)
                let w = CGFloat.random(in: 18...30)
                obstacles.append(DinoObstacle(x: bounds.width + 18, w: w, h: h))
                spawnDist = 0
                nextGap = max(215, speed * 0.52) + CGFloat.random(in: 40...150)
            }
            score = Int(distance / 11)
            // 碰撞（留一点宽容）
            let dr = NSRect(x: dinoX + 7, y: groundY - dinoH - dinoHeight + 4, width: dinoW - 14, height: dinoH - 7)
            for o in obstacles {
                let or = NSRect(x: o.x + 3, y: groundY - o.h + 2, width: o.w - 6, height: o.h - 4)
                if dr.intersects(or) {
                    state = .over
                    overAt = now
                    if score > highScore {
                        highScore = score
                        UserDefaults.standard.set(highScore, forKey: "notchstats.dinoHighScore")
                    }
                    break
                }
            }
        }
        needsDisplay = true
    }

    private func text(_ s: String, at p: NSPoint, size: CGFloat, weight: NSFont.Weight = .semibold, color: NSColor, align: NSTextAlignment = .left) {
        let para = NSMutableParagraphStyle(); para.alignment = align
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.monospacedDigitSystemFont(ofSize: size, weight: weight), .foregroundColor: color, .paragraphStyle: para]
        let str = s as NSString
        let sz = str.size(withAttributes: attrs)
        var pt = p
        if align == .center { pt.x -= sz.width / 2 }
        if align == .right { pt.x -= sz.width }
        str.draw(at: pt, withAttributes: attrs)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let w = bounds.width, h = bounds.height
        // 背景
        let bg = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 12, yRadius: 12)
        NSColor(calibratedRed: 0.035, green: 0.048, blue: 0.07, alpha: 1).setFill(); bg.fill()
        ctx.saveGState(); bg.addClip()
        // 星星 + 月亮
        for s in stars {
            NSColor.white.withAlphaComponent(0.28).setFill()
            NSBezierPath(ovalIn: NSRect(x: s.x - s.r, y: s.y - s.r, width: s.r * 2, height: s.r * 2)).fill()
        }
        NSColor(calibratedRed: 0.92, green: 0.88, blue: 0.68, alpha: 0.88).setFill()
        NSBezierPath(ovalIn: NSRect(x: w - 78, y: 34, width: 34, height: 34)).fill()
        NSColor(calibratedRed: 0.035, green: 0.048, blue: 0.07, alpha: 1).setFill()
        NSBezierPath(ovalIn: NSRect(x: w - 67, y: 30, width: 30, height: 30)).fill()
        // 云：慢速移动
        let cloudShift = cloudOffset.truncatingRemainder(dividingBy: w + 120)
        for (i, base) in [CGFloat(60), CGFloat(220), CGFloat(330)].enumerated() {
            var cx = base - cloudShift
            if cx < -80 { cx += w + 160 }
            let cy: CGFloat = 72 + CGFloat(i % 2) * 28
            NSColor.white.withAlphaComponent(0.07).setFill()
            NSBezierPath(ovalIn: NSRect(x: cx, y: cy, width: 56, height: 18)).fill()
            NSBezierPath(ovalIn: NSRect(x: cx + 16, y: cy - 9, width: 34, height: 22)).fill()
        }
        // 地面
        NSColor.white.withAlphaComponent(0.17).setStroke()
        let gl = NSBezierPath(); gl.move(to: NSPoint(x: 0, y: groundY)); gl.line(to: NSPoint(x: w, y: groundY)); gl.lineWidth = 1; gl.stroke()
        let dash = groundOffset.truncatingRemainder(dividingBy: 52)
        NSColor.white.withAlphaComponent(0.22).setStroke()
        var gx = -dash
        while gx < w {
            let p = NSBezierPath(); p.move(to: NSPoint(x: gx, y: groundY + 9)); p.line(to: NSPoint(x: gx + 22, y: groundY + 9)); p.lineWidth = 1.2; p.stroke()
            gx += 52
        }
        NSColor.white.withAlphaComponent(0.18).setFill()
        let pebble = (groundOffset * 0.55).truncatingRemainder(dividingBy: 74)
        for (i, base) in [CGFloat(40), CGFloat(170), CGFloat(300)].enumerated() {
            var px = base - pebble
            if px < -10 { px += w + 20 }
            NSBezierPath(ovalIn: NSRect(x: px, y: groundY + 18 + CGFloat(i % 2) * 4, width: 3, height: 2)).fill()
        }
        // 障碍仙人掌
        for o in obstacles {
            let green = NSColor(calibratedRed: 0.37, green: 0.80, blue: 0.50, alpha: 1)
            let dark = NSColor(calibratedRed: 0.10, green: 0.34, blue: 0.21, alpha: 1)
            let bx = o.x + o.w * 0.30
            let body = NSBezierPath(roundedRect: NSRect(x: bx, y: groundY - o.h, width: o.w * 0.40, height: o.h), xRadius: 4, yRadius: 4)
            green.setFill(); body.fill()
            dark.withAlphaComponent(0.55).setStroke(); body.lineWidth = 1; body.stroke()
            let armH = o.h * 0.34
            let left = NSBezierPath(roundedRect: NSRect(x: o.x + o.w * 0.06, y: groundY - o.h * 0.62, width: o.w * 0.28, height: armH), xRadius: 3, yRadius: 3)
            green.setFill(); left.fill(); dark.withAlphaComponent(0.55).setStroke(); left.lineWidth = 1; left.stroke()
            let right = NSBezierPath(roundedRect: NSRect(x: o.x + o.w * 0.64, y: groundY - o.h * 0.70, width: o.w * 0.28, height: armH), xRadius: 3, yRadius: 3)
            green.setFill(); right.fill(); dark.withAlphaComponent(0.55).setStroke(); right.lineWidth = 1; right.stroke()
            // 小刺
            NSColor.white.withAlphaComponent(0.28).setStroke()
            let sp = NSBezierPath(); sp.move(to: NSPoint(x: bx + 3, y: groundY - o.h + 9)); sp.line(to: NSPoint(x: bx - 3, y: groundY - o.h + 6)); sp.move(to: NSPoint(x: bx + o.w * 0.4 - 3, y: groundY - o.h + 15)); sp.line(to: NSPoint(x: bx + o.w * 0.4 + 3, y: groundY - o.h + 12)); sp.lineWidth = 1; sp.stroke()
        }
        // 小恐龙
        let baseY = groundY - dinoH - dinoHeight
        let x = dinoX
        let dinoColor = NSColor(calibratedRed: 0.82, green: 0.96, blue: 0.88, alpha: 1)
        let outline = NSColor(calibratedRed: 0.08, green: 0.14, blue: 0.14, alpha: 1)
        // 尾巴
        let tail = NSBezierPath(); tail.move(to: NSPoint(x: x + 9, y: baseY + 20)); tail.line(to: NSPoint(x: x - 5, y: baseY + 26)); tail.line(to: NSPoint(x: x + 7, y: baseY + 31)); tail.close()
        dinoColor.setFill(); tail.fill(); outline.withAlphaComponent(0.6).setStroke(); tail.lineWidth = 1; tail.stroke()
        // 身体 + 头
        let body = NSBezierPath(roundedRect: NSRect(x: x + 6, y: baseY + 14, width: 22, height: 17), xRadius: 6, yRadius: 6)
        dinoColor.setFill(); body.fill(); outline.withAlphaComponent(0.55).setStroke(); body.lineWidth = 1; body.stroke()
        let head = NSBezierPath(roundedRect: NSRect(x: x + 21, y: baseY + 3, width: 17, height: 16), xRadius: 6, yRadius: 6)
        dinoColor.setFill(); head.fill(); outline.withAlphaComponent(0.55).setStroke(); head.lineWidth = 1; head.stroke()
        let snout = NSBezierPath(roundedRect: NSRect(x: x + 34, y: baseY + 10, width: 8, height: 6), xRadius: 2, yRadius: 2)
        dinoColor.setFill(); snout.fill(); outline.withAlphaComponent(0.55).setStroke(); snout.lineWidth = 1; snout.stroke()
        // 眼睛
        NSColor(calibratedRed: 0.04, green: 0.07, blue: 0.08, alpha: 1).setFill()
        NSBezierPath(ovalIn: NSRect(x: x + 29, y: baseY + 8, width: 3, height: 3)).fill()
        // 腿（跑步时交替）
        let lift1: CGFloat = state == .running ? (sin(legPhase) > 0 ? 2.0 : 0.0) : 0
        let lift2: CGFloat = state == .running ? (sin(legPhase) > 0 ? 0.0 : 2.0) : 0
        for (lx, lift) in [(x + 11, lift1), (x + 21, lift2)] {
            let leg = NSBezierPath(roundedRect: NSRect(x: lx, y: baseY + 30 - lift, width: 5, height: 8), xRadius: 2, yRadius: 2)
            dinoColor.setFill(); leg.fill(); outline.withAlphaComponent(0.5).setStroke(); leg.lineWidth = 0.8; leg.stroke()
        }
        // 顶部标题与分数
        text("小恐龙 · 跳仙人掌", at: NSPoint(x: 14, y: 12), size: 9.5, weight: .bold, color: NSColor.white.withAlphaComponent(0.62))
        let sc = String(format: "HI %05d   %05d", highScore, score)
        text(sc, at: NSPoint(x: w - 14, y: 11), size: 10.5, weight: .bold, color: NSColor.white.withAlphaComponent(0.82), align: .right)
        // 底部提示
        text("空格 / ↑ / 点击 跳跃", at: NSPoint(x: w / 2, y: h - 26), size: 9, weight: .medium, color: NSColor.white.withAlphaComponent(0.35), align: .center)
        // 遮罩
        if state != .running {
            let box = NSBezierPath(roundedRect: NSRect(x: 74, y: 112, width: w - 148, height: 132), xRadius: 12, yRadius: 12)
            NSColor(calibratedRed: 0.02, green: 0.03, blue: 0.045, alpha: 0.86).setFill(); box.fill()
            NSColor.white.withAlphaComponent(0.10).setStroke(); box.lineWidth = 0.8; box.stroke()
            if state == .ready {
                text("准备好了吗？", at: NSPoint(x: w / 2, y: 136), size: 17, weight: .bold, color: .white, align: .center)
                text("按 空格 / 点击 开始，跳过仙人掌", at: NSPoint(x: w / 2, y: 170), size: 10, weight: .medium, color: NSColor.white.withAlphaComponent(0.62), align: .center)
                text("跑得越远，速度越快", at: NSPoint(x: w / 2, y: 196), size: 9, weight: .regular, color: NSColor.white.withAlphaComponent(0.38), align: .center)
            } else {
                text("撞到仙人掌了！", at: NSPoint(x: w / 2, y: 134), size: 17, weight: .bold, color: .white, align: .center)
                text("本局 \(score) 分 · 最高 \(highScore) 分", at: NSPoint(x: w / 2, y: 168), size: 10, weight: .medium, color: NSColor.white.withAlphaComponent(0.72), align: .center)
                text("按 空格 / 点击 重开", at: NSPoint(x: w / 2, y: 196), size: 9, weight: .regular, color: NSColor.white.withAlphaComponent(0.45), align: .center)
            }
        }
        ctx.restoreGState()
    }
}


// MARK: - 扩展中心相关（进程 Top / 剪贴板 / 日程 / 提醒）
final class ClipboardHistoryStore {
    static let shared = ClipboardHistoryStore()
    private let key = "ns.clipboardHistory"
    private(set) var items: [String] = []
    private init() {
        items = UserDefaults.standard.stringArray(forKey: key) ?? []
    }
    func add(_ raw: String) {
        let t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        if items.first == t { return }
        items.removeAll { $0 == t }
        items.insert(t, at: 0)
        if items.count > 20 { items = Array(items.prefix(20)) }
        UserDefaults.standard.set(items, forKey: key)
    }
    func clear() {
        items.removeAll()
        UserDefaults.standard.removeObject(forKey: key)
    }
}

final class ProcessTopPanelController: NSObject {
    private var panel: NSPanel!
    private let cpuLabel = NSTextField(wrappingLabelWithString: "读取中…")
    private let memLabel = NSTextField(wrappingLabelWithString: "读取中…")
    private let hint = NSTextField(labelWithString: "数据来自 ps · 每 2 秒刷新 · 只读展示")
    private var timer: Timer?
    private var busy = false

    override init() {
        super.init()
        let p = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 390, height: 430), styleMask: [.titled, .closable, .utilityWindow], backing: .buffered, defer: false)
        p.title = "进程 Top"
        p.isReleasedWhenClosed = false
        p.hidesOnDeactivate = false
        p.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.backgroundColor = NSColor(calibratedWhite: 0.10, alpha: 1)
        panel = p
        let root = FlippedCardView(frame: NSRect(x: 0, y: 0, width: 390, height: 430))
        root.wantsLayer = true
        root.layer?.backgroundColor = NSColor(calibratedWhite: 0.10, alpha: 1).cgColor
        p.contentView = root
        let t1 = NSTextField(labelWithString: "CPU Top")
        t1.font = NSFont.systemFont(ofSize: 11, weight: .semibold); t1.textColor = Daisy.primary
        t1.frame = NSRect(x: 16, y: 12, width: 340, height: 16); root.addSubview(t1)
        cpuLabel.font = NSFont.monospacedSystemFont(ofSize: 10.5, weight: .regular)
        cpuLabel.textColor = NSColor.white.withAlphaComponent(0.82)
        cpuLabel.frame = NSRect(x: 16, y: 32, width: 358, height: 132); root.addSubview(cpuLabel)
        let t2 = NSTextField(labelWithString: "内存 Top")
        t2.font = NSFont.systemFont(ofSize: 11, weight: .semibold); t2.textColor = Daisy.accent
        t2.frame = NSRect(x: 16, y: 174, width: 340, height: 16); root.addSubview(t2)
        memLabel.font = NSFont.monospacedSystemFont(ofSize: 10.5, weight: .regular)
        memLabel.textColor = NSColor.white.withAlphaComponent(0.82)
        memLabel.frame = NSRect(x: 16, y: 194, width: 358, height: 132); root.addSubview(memLabel)
        hint.font = NSFont.systemFont(ofSize: 9); hint.textColor = NSColor.white.withAlphaComponent(0.34)
        hint.alignment = .center; hint.frame = NSRect(x: 12, y: 350, width: 366, height: 14); root.addSubview(hint)
        let refresh = DaisyButton(title: "刷新", symbol: "arrow.clockwise", target: self, action: #selector(refresh), fill: Daisy.primary)
        refresh.frame = NSRect(x: 16, y: 382, width: 80, height: 26); root.addSubview(refresh)
        let close = DaisyButton(title: "关闭", symbol: "xmark", target: self, action: #selector(close), fill: Daisy.secondary)
        close.frame = NSRect(x: 298, y: 382, width: 76, height: 26); root.addSubview(close)
        let t = Timer(timeInterval: 2.0, repeats: true) { [weak self] _ in
            guard let self = self, self.panel.isVisible else { return }
            self.refresh()
        }
        RunLoop.main.add(t, forMode: .common); timer = t
    }

    func show() {
        panel.center(); panel.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true); refresh()
    }
    @objc private func close() { panel.orderOut(nil) }

    @objc private func refresh() {
        guard !busy else { return }
        busy = true
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let p = Process(); p.executableURL = URL(fileURLWithPath: "/bin/ps")
            p.arguments = ["-axo", "pid=,pcpu=,rss=,comm="]
            let pipe = Pipe(); p.standardOutput = pipe; p.standardError = FileHandle.nullDevice
            var text = ""
            do { try p.run(); let d = pipe.fileHandleForReading.readDataToEndOfFile(); p.waitUntilExit(); text = String(data: d, encoding: .utf8) ?? "" } catch {}
            struct Row { let pid: Int; let cpu: Double; let rss: Double; let name: String }
            var rows: [Row] = []
            for line in text.split(separator: "\n") {
                let parts = line.split(separator: " ", maxSplits: 3, omittingEmptySubsequences: true)
                guard parts.count >= 4, let pid = Int(parts[0]), let cpu = Double(parts[1]), let rss = Double(parts[2]) else { continue }
                let name = URL(fileURLWithPath: String(parts[3])).lastPathComponent
                if name.isEmpty || name == "ps" || name == "NotchStats" { continue }
                rows.append(Row(pid: pid, cpu: cpu, rss: rss / 1024.0, name: name))
            }
            func short(_ s: String, _ n: Int) -> String { s.count > n ? String(s.prefix(n)) + "…" : s }
            let topCPU = rows.sorted { $0.cpu > $1.cpu }.prefix(6)
            let topMem = rows.sorted { $0.rss > $1.rss }.prefix(6)
            let cpuText = topCPU.map { String(format: "%5.1f%% %5.0fMB  %@ #%d", $0.cpu, $0.rss, short($0.name, 20), $0.pid) }.joined(separator: "\n")
            let memText = topMem.map { String(format: "%5.0fMB %5.1f%%  %@ #%d", $0.rss, $0.cpu, short($0.name, 20), $0.pid) }.joined(separator: "\n")
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.cpuLabel.stringValue = cpuText.isEmpty ? "读取失败" : cpuText
                self.memLabel.stringValue = memText.isEmpty ? "读取失败" : memText
                self.busy = false
            }
        }
    }
}

final class ClipboardPanelController: NSObject {
    private var panel: NSPanel!
    private let titleLabel = NSTextField(labelWithString: "剪贴板历史")
    private var rowButtons: [NSButton] = []
    private let emptyLabel = NSTextField(labelWithString: "还没有记录 · 复制一段文字后会自动出现在这里")

    override init() {
        super.init()
        let p = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 380, height: 410), styleMask: [.titled, .closable, .utilityWindow], backing: .buffered, defer: false)
        p.title = "剪贴板历史"
        p.isReleasedWhenClosed = false
        p.hidesOnDeactivate = false
        p.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.backgroundColor = NSColor(calibratedWhite: 0.10, alpha: 1)
        panel = p
        let root = FlippedCardView(frame: NSRect(x: 0, y: 0, width: 380, height: 410))
        root.wantsLayer = true
        root.layer?.backgroundColor = NSColor(calibratedWhite: 0.10, alpha: 1).cgColor
        p.contentView = root
        titleLabel.font = NSFont.systemFont(ofSize: 9.5)
        titleLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        titleLabel.frame = NSRect(x: 16, y: 12, width: 340, height: 14); root.addSubview(titleLabel)
        for i in 0..<8 {
            let b = NSButton(title: "", target: self, action: #selector(pick(_:)))
            b.isBordered = false; b.focusRingType = .none; b.alignment = .left; b.lineBreakMode = .byTruncatingTail
            b.wantsLayer = true; b.layer?.cornerRadius = 7
            b.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
            b.layer?.borderWidth = 0.7; b.layer?.borderColor = NSColor.white.withAlphaComponent(0.08).cgColor
            b.tag = i; b.isHidden = true
            b.frame = NSRect(x: 16, y: 34 + CGFloat(i) * 36, width: 348, height: 31)
            root.addSubview(b); rowButtons.append(b)
        }
        emptyLabel.font = NSFont.systemFont(ofSize: 10.5)
        emptyLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        emptyLabel.alignment = .center
        emptyLabel.frame = NSRect(x: 16, y: 180, width: 348, height: 18); root.addSubview(emptyLabel)
        let clear = DaisyButton(title: "清空历史", symbol: "trash", target: self, action: #selector(clear), fill: Daisy.danger)
        clear.frame = NSRect(x: 16, y: 364, width: 92, height: 26); root.addSubview(clear)
        let close = DaisyButton(title: "关闭", symbol: "xmark", target: self, action: #selector(close), fill: Daisy.secondary)
        close.frame = NSRect(x: 288, y: 364, width: 76, height: 26); root.addSubview(close)
    }

    func show() {
        refresh()
        panel.center(); panel.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
    }
    @objc private func close() { panel.orderOut(nil) }
    @objc private func clear() { ClipboardHistoryStore.shared.clear(); refresh() }

    @objc private func pick(_ sender: NSButton) {
        let items = ClipboardHistoryStore.shared.items
        guard sender.tag >= 0, sender.tag < items.count else { return }
        let pb = NSPasteboard.general
        pb.clearContents(); pb.setString(items[sender.tag], forType: .string)
        panel.orderOut(nil)
    }

    private func refresh() {
        let items = ClipboardHistoryStore.shared.items
        titleLabel.stringValue = items.isEmpty ? "剪贴板历史 · 空" : "剪贴板历史 · \(items.count)/20 · 点一下复制回剪贴板"
        emptyLabel.isHidden = !items.isEmpty
        for (i, b) in rowButtons.enumerated() {
            guard i < items.count else { b.isHidden = true; continue }
            b.isHidden = false
            let raw = items[i].replacingOccurrences(of: "\n", with: " ⏎ ")
            let preview = raw.count > 60 ? String(raw.prefix(60)) + "…" : raw
            let a = NSMutableParagraphStyle(); a.firstLineHeadIndent = 10; a.lineBreakMode = .byTruncatingTail
            b.attributedTitle = NSAttributedString(string: preview, attributes: [
                .font: NSFont.systemFont(ofSize: 10.5, weight: .regular),
                .foregroundColor: NSColor.white.withAlphaComponent(0.82), .paragraphStyle: a
            ])
        }
    }
}

final class ReminderToastController {
    private var panel: NSPanel?
    private var hideWork: DispatchWorkItem?
    func show(title: String, message: String) {
        if panel == nil {
            let p = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 340, height: 86), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            p.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 2)
            p.backgroundColor = NSColor(calibratedWhite: 0.11, alpha: 0.97)
            p.isOpaque = false
            p.hasShadow = true
            p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            let root = FlippedCardView(frame: NSRect(x: 0, y: 0, width: 340, height: 86))
            root.wantsLayer = true; root.layer?.cornerRadius = 12; root.layer?.masksToBounds = true
            root.layer?.backgroundColor = NSColor(calibratedWhite: 0.11, alpha: 1).cgColor
            root.layer?.borderWidth = 0.8; root.layer?.borderColor = NSColor.white.withAlphaComponent(0.14).cgColor
            p.contentView = root
            let icon = NSImageView(frame: NSRect(x: 14, y: 14, width: 22, height: 22))
            icon.image = NSImage(systemSymbolName: "bell.fill", accessibilityDescription: "提醒")
            icon.contentTintColor = Daisy.primary
            root.addSubview(icon)
            let t = NSTextField(labelWithString: "")
            t.tag = 101; t.font = NSFont.systemFont(ofSize: 12, weight: .semibold); t.textColor = .white
            t.frame = NSRect(x: 44, y: 12, width: 280, height: 18); root.addSubview(t)
            let m = NSTextField(wrappingLabelWithString: "")
            m.tag = 102; m.font = NSFont.systemFont(ofSize: 10.5); m.textColor = NSColor.white.withAlphaComponent(0.65)
            m.frame = NSRect(x: 44, y: 34, width: 280, height: 36); root.addSubview(m)
            self.panel = p
        }
        guard let p = panel else { return }
        if let t = p.contentView?.viewWithTag(101) as? NSTextField { t.stringValue = title }
        if let m = p.contentView?.viewWithTag(102) as? NSTextField { m.stringValue = message }
        if let screen = NSScreen.main {
            let f = screen.visibleFrame
            p.setFrameOrigin(NSPoint(x: f.midX - 170, y: f.maxY - 110))
        }
        p.orderFrontRegardless()
        hideWork?.cancel()
        let w = DispatchWorkItem { [weak self] in self?.panel?.orderOut(nil) }
        hideWork = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 7, execute: w)
    }
}

final class AgendaPanelController: NSObject {
    private var panel: NSPanel!
    private let statusLabel = NSTextField(labelWithString: "正在请求日历与提醒事项权限…")
    private let textView = NSTextView()
    private var store: EKEventStore?
    private var loading = false

    override init() {
        super.init()
        let p = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 410, height: 440), styleMask: [.titled, .closable, .utilityWindow], backing: .buffered, defer: false)
        p.title = "今日日程 · 日历与提醒事项"
        p.isReleasedWhenClosed = false
        p.hidesOnDeactivate = false
        p.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.backgroundColor = NSColor(calibratedWhite: 0.10, alpha: 1)
        panel = p
        let root = FlippedCardView(frame: NSRect(x: 0, y: 0, width: 410, height: 440))
        root.wantsLayer = true; root.layer?.backgroundColor = NSColor(calibratedWhite: 0.10, alpha: 1).cgColor
        p.contentView = root
        statusLabel.font = NSFont.systemFont(ofSize: 10)
        statusLabel.textColor = NSColor.white.withAlphaComponent(0.48)
        statusLabel.frame = NSRect(x: 16, y: 10, width: 378, height: 16); root.addSubview(statusLabel)
        let scroll = NSScrollView(frame: NSRect(x: 16, y: 34, width: 378, height: 348))
        scroll.hasVerticalScroller = true
        scroll.drawsBackground = false
        scroll.borderType = .noBorder
        textView.isEditable = false; textView.isSelectable = true; textView.drawsBackground = false
        textView.textColor = NSColor.white.withAlphaComponent(0.86)
        textView.font = NSFont.systemFont(ofSize: 11)
        textView.isVerticallyResizable = true; textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        scroll.documentView = textView
        root.addSubview(scroll)
        let refresh = DaisyButton(title: "刷新", symbol: "arrow.clockwise", target: self, action: #selector(refresh), fill: Daisy.primary)
        refresh.frame = NSRect(x: 16, y: 398, width: 80, height: 26); root.addSubview(refresh)
        let close = DaisyButton(title: "关闭", symbol: "xmark", target: self, action: #selector(close), fill: Daisy.secondary)
        close.frame = NSRect(x: 318, y: 398, width: 76, height: 26); root.addSubview(close)
    }

    func show() {
        panel.center(); panel.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
        requestAndLoad()
    }
    @objc private func close() { panel.orderOut(nil) }
    @objc private func refresh() { requestAndLoad() }

    private func requestAndLoad() {
        guard !loading else { return }
        loading = true
        statusLabel.stringValue = "正在请求日历与提醒事项权限…"
        let st = EKEventStore()
        store = st
        let group = DispatchGroup()
        var calOK = false, remOK = false
        group.enter()
        if #available(macOS 14.0, *) {
            st.requestFullAccessToEvents { ok, _ in calOK = ok; group.leave() }
        } else {
            st.requestAccess(to: .event) { ok, _ in calOK = ok; group.leave() }
        }
        group.enter()
        if #available(macOS 14.0, *) {
            st.requestFullAccessToReminders { ok, _ in remOK = ok; group.leave() }
        } else {
            st.requestAccess(to: .reminder) { ok, _ in remOK = ok; group.leave() }
        }
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.loading = false
            if !calOK && !remOK {
                self.statusLabel.stringValue = "未获得授权 · 请到 系统设置 → 隐私与安全性 → 日历 / 提醒事项 中允许NotchStats"
                self.textView.string = "无法读取日历或提醒事项。\n\n首次使用需要在系统弹窗里点「允许」；如果之前点了不允许，请到系统设置里重新打开。"
                self.panel.orderFrontRegardless()
                return
            }
            self.panel.orderFrontRegardless()
            self.load(calOK: calOK, remOK: remOK)
        }
    }

    private func load(calOK: Bool, remOK: Bool) {
        guard let st = store else { return }
        statusLabel.stringValue = "正在读取今日日程…"
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        let end = cal.date(byAdding: .day, value: 1, to: start) ?? Date().addingTimeInterval(86400)
        var lines: [String] = []
        if calOK {
            let pred = st.predicateForEvents(withStart: start, end: end, calendars: nil)
            let events = st.events(matching: pred).sorted { $0.startDate < $1.startDate }
            lines.append("【今日日程】")
            if events.isEmpty { lines.append("今天没有日程") }
            let df = DateFormatter(); df.locale = Locale(identifier: "zh_CN"); df.dateFormat = "HH:mm"
            for e in events.prefix(12) {
                let time = e.isAllDay ? "全天" : "\(df.string(from: e.startDate))–\(df.string(from: e.endDate))"
                lines.append("\(time)  \(e.title ?? "未命名")  ·  \(e.calendar.title)")
            }
            lines.append("")
        }
        let finish: ([String]) -> Void = { [weak self] remLines in
            var out = lines
            if !remLines.isEmpty { out.append("【未完成提醒事项】"); out.append(contentsOf: remLines); out.append("") }
            if out.isEmpty { out = ["暂无日程或提醒事项"] }
            self?.statusLabel.stringValue = "更新于 \(DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)) · 只读"
            self?.textView.string = out.joined(separator: "\n")
            self?.panel.orderFrontRegardless()
        }
        if remOK {
            let pred = st.predicateForIncompleteReminders(withDueDateStarting: nil, ending: nil, calendars: nil)
            st.fetchReminders(matching: pred) { rems in
                let df = DateFormatter(); df.locale = Locale(identifier: "zh_CN"); df.dateFormat = "MM-dd HH:mm"
                let remLines: [String] = (rems ?? []).prefix(12).map { r in
                    let due: String
                    if let d = r.dueDateComponents, let date = cal.date(from: d) { due = " · \(df.string(from: date))" } else { due = "" }
                    return "☐ \(r.title ?? "未命名")\(due)"
                }
                DispatchQueue.main.async { finish(remLines) }
            }
        } else {
            finish([])
        }
    }
}

// MARK: - 扩展中心窗口
final class ExtensionsWindowController: NSObject, NSWindowDelegate {
    var onOpenProcessTop: (() -> Void)?
    var onOpenClipboard: (() -> Void)?
    var onOpenAgenda: (() -> Void)?
    var onThemeChanged: (() -> Void)?

    private let window: NSWindow
    private let miniCheck = NSButton(checkboxWithTitle: "菜单栏迷你模式（显示 CPU / 内存）", target: nil, action: nil)
    private let themePopup = NSPopUpButton()
    private let waterPopup = NSPopUpButton()
    private let standPopup = NSPopUpButton()
    private let clipboardCheck = NSButton(checkboxWithTitle: "记录剪贴板历史（文本，最多 20 条）", target: nil, action: nil)
    private let statusLabel = NSTextField(labelWithString: "")
    private var syncing = false

    override init() {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 430, height: 438), styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "扩展中心"
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.level = .floating
        window.backgroundColor = NSColor(calibratedWhite: 0.12, alpha: 1)
        super.init()
        window.delegate = self
        let root = FlippedCardView(frame: NSRect(x: 0, y: 0, width: 430, height: 438))
        root.wantsLayer = true; root.layer?.backgroundColor = NSColor(calibratedWhite: 0.12, alpha: 1).cgColor
        window.contentView = root
        let stack = NSStackView()
        stack.orientation = .vertical; stack.alignment = .leading; stack.spacing = 9
        stack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: root.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 22),
            stack.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -22),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: root.bottomAnchor, constant: -16)
        ])
        func section(_ title: String) {
            let l = NSTextField(labelWithString: title)
            l.font = NSFont.systemFont(ofSize: 12, weight: .semibold)
            l.textColor = Daisy.accent
            stack.addArrangedSubview(l); stack.setCustomSpacing(4, after: l)
        }
        func row(_ views: [NSView]) {
            let r = NSStackView(views: views); r.orientation = .horizontal; r.alignment = .centerY; r.spacing = 8
            stack.addArrangedSubview(r)
        }
        func hint(_ s: String) {
            let l = NSTextField(labelWithString: s)
            l.font = NSFont.systemFont(ofSize: 9.5); l.textColor = NSColor.white.withAlphaComponent(0.40)
            l.maximumNumberOfLines = 2; l.preferredMaxLayoutWidth = 380
            stack.addArrangedSubview(l)
        }
        let title = NSTextField(labelWithString: "扩展中心")
        title.font = NSFont.systemFont(ofSize: 15, weight: .bold); title.textColor = .white
        stack.addArrangedSubview(title)
        hint("菜单栏、主题、提醒和工具；主题切换会自动重启应用生效。")

        section("菜单栏")
        miniCheck.target = self; miniCheck.action = #selector(miniChanged)
        row([miniCheck])
        hint("迷你模式在菜单栏直接显示 CPU / 内存，例如 C 20% M 65%；关闭则显示图标。")

        section("主题")
        for t in DaisyTheme.allCases { themePopup.addItem(withTitle: t.title) }
        themePopup.target = self; themePopup.action = #selector(themeChanged)
        row([NSTextField(labelWithString: "界面主题"), themePopup])
        hint("黑白（默认）/ 深空霓虹 / 暖灰 / 冷灰；切换后自动重启。")

        section("定时提醒")
        for (t, v) in [("关闭", 0.0), ("30 分钟", 30.0), ("45 分钟", 45.0), ("60 分钟", 60.0), ("90 分钟", 90.0)] {
            waterPopup.addItem(withTitle: t); waterPopup.lastItem?.tag = Int(v)
            standPopup.addItem(withTitle: t); standPopup.lastItem?.tag = Int(v)
        }
        waterPopup.target = self; waterPopup.action = #selector(reminderChanged)
        standPopup.target = self; standPopup.action = #selector(reminderChanged)
        row([NSTextField(labelWithString: "喝水提醒"), waterPopup, NSTextField(labelWithString: "久坐护眼"), standPopup])
        hint("提醒会弹出右上角小卡片并播放提示音；夜间免打扰期间只弹卡片不响铃。")

        section("工具")
        let pBtn = DaisyButton(title: "进程 Top", symbol: "list.number", target: self, action: #selector(openProcessTop), fill: Daisy.primary)
        let cBtn = DaisyButton(title: "剪贴板历史", symbol: "doc.on.clipboard", target: self, action: #selector(openClipboard), fill: Daisy.secondary)
        let aBtn = DaisyButton(title: "今日日程", symbol: "calendar", target: self, action: #selector(openAgenda), fill: Daisy.accent)
        for b in [pBtn, cBtn, aBtn] { b.frame = NSRect(x: 0, y: 0, width: 100, height: 26) }
        row([pBtn, cBtn, aBtn])
        clipboardCheck.target = self; clipboardCheck.action = #selector(clipboardChanged)
        row([clipboardCheck])
        hint("剪贴板历史只记录文本，自动跳过密码/临时内容；日历与提醒事项首次打开会请求系统授权。")

        statusLabel.font = NSFont.systemFont(ofSize: 9.5); statusLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        stack.addArrangedSubview(statusLabel)
        let close = NSButton(title: "关闭", target: self, action: #selector(closeClicked))
        row([close])
        sync()
    }

    func show() {
        sync(); window.center(); NSApp.activate(ignoringOtherApps: true); window.makeKeyAndOrderFront(nil); window.orderFrontRegardless()
    }
    @objc private func closeClicked() { window.close() }
    func windowWillClose(_ notification: Notification) { SettingsStore.shared.notifyChanged() }

    private func sync() {
        syncing = true
        defer { syncing = false }
        let s = SettingsStore.shared
        miniCheck.state = s.miniMode ? .on : .off
        clipboardCheck.state = s.clipboardEnabled ? .on : .off
        themePopup.selectItem(at: max(0, DaisyTheme.allCases.firstIndex(where: { $0.rawValue == s.theme }) ?? 0))
        for (p, v) in [(waterPopup, s.waterInterval), (standPopup, s.standInterval)] {
            let tags = [0, 30, 45, 60, 90]
            let idx = tags.firstIndex(where: { Double($0) == v }) ?? 0
            p.selectItem(at: idx)
        }
        statusLabel.stringValue = ""
    }

    @objc private func miniChanged() {
        SettingsStore.shared.miniMode = miniCheck.state == .on
        SettingsStore.shared.notifyChanged()
        statusLabel.stringValue = "已保存"
    }
    @objc private func clipboardChanged() {
        SettingsStore.shared.clipboardEnabled = clipboardCheck.state == .on
        SettingsStore.shared.notifyChanged()
        statusLabel.stringValue = clipboardCheck.state == .on ? "剪贴板记录已开启" : "剪贴板记录已关闭（已有历史保留）"
    }
    @objc private func reminderChanged() {
        SettingsStore.shared.waterInterval = Double(waterPopup.selectedItem?.tag ?? 0)
        SettingsStore.shared.standInterval = Double(standPopup.selectedItem?.tag ?? 0)
        SettingsStore.shared.notifyChanged()
        statusLabel.stringValue = "提醒时间已保存"
    }
    @objc private func themeChanged() {
        let idx = max(0, min(DaisyTheme.allCases.count - 1, themePopup.indexOfSelectedItem))
        let t = DaisyTheme.allCases[idx]
        SettingsStore.shared.theme = t.rawValue
        SettingsStore.shared.notifyChanged()
        statusLabel.stringValue = "主题已保存，正在重启应用…"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in self?.onThemeChanged?() }
    }
    @objc private func openProcessTop() { onOpenProcessTop?() }
    @objc private func openClipboard() { onOpenClipboard?() }
    @objc private func openAgenda() { onOpenAgenda?() }
}
// MARK: - 学校徽标（自绘校徽风）+ 中考 / 寒假倒计时
final class SchoolLogoView: NSView {
    private static let logoImage: NSImage? = {
        if let u = Bundle.main.url(forResource: "school-logo", withExtension: "png") { return NSImage(contentsOf: u) }
        return nil
    }()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        toolTip = "学校 · 官方校徽（使用用户提供的校徽图片；提取建筑框架 + SCHOOL 标识，去白底并适配黑白主题）"
    }
    required init?(coder: NSCoder) { fatalError() }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        if let img = SchoolLogoView.logoImage, img.size.width > 0, img.size.height > 0 {
            let aspect = img.size.width / img.size.height
            var w = bounds.width, h = bounds.height
            if w / h > aspect { w = h * aspect } else { h = w / aspect }
            let r = NSRect(x: (bounds.width - w) / 2, y: (bounds.height - h) / 2, width: w, height: h)
            img.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1.0, respectFlipped: false, hints: [.interpolation: NSImageInterpolation.high.rawValue])
            return
        }
        // 资源缺失兜底：只显示 SCHOOL，不画替代图形
        let s = "SCHOOL" as NSString
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont(name: "AvenirNext-Bold", size: 7.5) ?? NSFont.systemFont(ofSize: 7.5, weight: .bold),
            .foregroundColor: NSColor.white.withAlphaComponent(0.9)
        ]
        let sz = s.size(withAttributes: attrs)
        s.draw(at: NSPoint(x: (bounds.width - sz.width) / 2, y: (bounds.height - sz.height) / 2), withAttributes: attrs)
    }
}

enum CountdownKind {
    case exam, vacation

    var title: String {
        switch self {
        case .exam: return Localization.t("中考")
        case .vacation: return Localization.t("寒假")
        }
    }
    var start: Date {
        var c = DateComponents()
        switch self {
        case .exam: c.year = 2027; c.month = 6; c.day = 30; c.hour = 8; c.minute = 30
        case .vacation: c.year = 2027; c.month = 1; c.day = 23; c.hour = 0; c.minute = 0
        }
        return Calendar.current.date(from: c) ?? Date()
    }
    var end: Date {
        var c = DateComponents()
        switch self {
        case .exam: c.year = 2027; c.month = 7; c.day = 2; c.hour = 17; c.minute = 0
        case .vacation: c.year = 2027; c.month = 2; c.day = 21; c.hour = 23; c.minute = 59
        }
        return Calendar.current.date(from: c) ?? Date()
    }
    var runningText: String {
        switch self {
        case .exam: return Localization.t("中考中")
        case .vacation: return Localization.t("寒假中")
        }
    }
    var endedText: String {
        switch self {
        case .exam: return Localization.t("已结束")
        case .vacation: return Localization.t("已开学")
        }
    }
    var unit: String {
        switch self {
        case .exam: return Localization.t("天")
        case .vacation: return Localization.t("上学日")
        }
    }
    var tooltip: String {
        switch self {
        case .exam:
            return Localization.language == "en"
                ? "School · 2027 Zhongkao (expected Jun 30–Jul 2; starts Jun 30 08:30; subject to official announcement)"
                : "学校 · 2027 中考（预计 6 月 30 日–7 月 2 日，6 月 30 日 08:30 开考；以当地教育局公布为准）"
        case .vacation:
            return Localization.language == "en"
                ? "School · 2027 Winter Break: Jan 23–Feb 21 (school resumes Feb 22). Counts school days only: excludes weekends and New Year's Day (Jan 1); today is excluded after 17:00."
                : "学校 · 2027 寒假：1 月 23 日–2 月 21 日（2 月 22 日开学）。倒计时按上学日计算：扣除周末和元旦 1 月 1 日；今天放学（17:00）后不再计入今天。当前为剩余上学日。"
        }
    }
}

final class CountdownPillView: NSView {
    private let kind: CountdownKind
    private var timer: Timer?

    init(frame: NSRect, kind: CountdownKind) {
        self.kind = kind
        super.init(frame: frame)
        wantsLayer = true
        toolTip = kind.tooltip
        let t = Timer(timeInterval: 30, repeats: true) { [weak self] _ in self?.needsDisplay = true }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }
    required init?(coder: NSCoder) { fatalError() }

    private func isSchoolDay(_ day: Date) -> Bool {
        let cal = Calendar.current
        let wd = cal.component(.weekday, from: day)
        if wd == 1 || wd == 7 { return false }
        // 元旦法定假日（2027-01-01 周五）不计入上学日
        let c = cal.dateComponents([.year, .month, .day], from: day)
        if c.year == 2027 && c.month == 1 && c.day == 1 { return false }
        return true
    }

    private func daysLeft() -> Int {
        let cal = Calendar.current
        let now = Date()
        if kind == .vacation {
            // 工作日/上学日倒计时：今天 17:00 前计入今天，之后从下一个上学日算起，直到正式放假前一天
            let end = cal.startOfDay(for: kind.start)
            var d = cal.startOfDay(for: now)
            let includeToday = isSchoolDay(d) && cal.component(.hour, from: now) < 17
            if !includeToday { d = cal.date(byAdding: .day, value: 1, to: d) ?? d }
            var n = 0
            while d < end {
                if isSchoolDay(d) { n += 1 }
                d = cal.date(byAdding: .day, value: 1, to: d) ?? d.addingTimeInterval(86400)
            }
            return n
        }
        let today = cal.startOfDay(for: now)
        let target = cal.startOfDay(for: kind.start)
        return max(0, cal.dateComponents([.day], from: today, to: target).day ?? 0)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let now = Date()
        let card = NSBezierPath(roundedRect: bounds, xRadius: 7, yRadius: 7)
        Daisy.cardFill.setFill(); card.fill()
        NSColor.white.withAlphaComponent(0.10).setStroke(); card.lineWidth = 0.8; card.stroke()
        let bar = NSBezierPath(roundedRect: NSRect(x: 5, y: 5, width: 2, height: bounds.height - 10), xRadius: 1, yRadius: 1)
        Daisy.accent.setFill(); bar.fill()

        let title = kind.title as NSString
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 9.8, weight: .medium),
            .foregroundColor: NSColor.white.withAlphaComponent(0.78)
        ]
        let titleSize = title.size(withAttributes: titleAttrs)
        title.draw(at: NSPoint(x: 11, y: (bounds.height - titleSize.height) / 2 + 0.6), withAttributes: titleAttrs)

        let rightEdge = bounds.width - 9
        if now >= kind.end {
            drawState(kind.endedText, rightEdge: rightEdge, color: Daisy.secondary)
        } else if now >= kind.start {
            drawState(kind.runningText, rightEdge: rightEdge, color: Daisy.accent)
        } else {
            let days = daysLeft()
            if days == 0 {
                drawState(kind == .vacation ? Localization.t("明天放假") : Localization.t("今天"), rightEdge: rightEdge, color: Daisy.primary)
            } else {
                let num = "\(days)" as NSString
                let numAttrs: [NSAttributedString.Key: Any] = [
                    .font: NSFont.monospacedDigitSystemFont(ofSize: 15.5, weight: .bold),
                    .foregroundColor: Daisy.primary
                ]
                let numSize = num.size(withAttributes: numAttrs)
                let unit = kind.unit as NSString
                let unitAttrs: [NSAttributedString.Key: Any] = [
                    .font: NSFont.systemFont(ofSize: kind == .vacation ? 8.4 : 9.2, weight: .medium),
                    .foregroundColor: NSColor.white.withAlphaComponent(0.55)
                ]
                let unitSize = unit.size(withAttributes: unitAttrs)
                let totalW = numSize.width + 2 + unitSize.width
                let startX = max(11 + titleSize.width + 3, rightEdge - totalW)
                num.draw(at: NSPoint(x: startX, y: (bounds.height - numSize.height) / 2 + 1), withAttributes: numAttrs)
                unit.draw(at: NSPoint(x: startX + numSize.width + 2, y: (bounds.height - unitSize.height) / 2 + 0.5), withAttributes: unitAttrs)
            }
        }
    }

    private func drawState(_ text: String, rightEdge: CGFloat, color: NSColor) {
        let t = text as NSString
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 10.2, weight: .semibold),
            .foregroundColor: color
        ]
        let sz = t.size(withAttributes: attrs)
        t.draw(at: NSPoint(x: rightEdge - sz.width, y: (bounds.height - sz.height) / 2 + 0.5), withAttributes: attrs)
    }
}

// MARK: - 标题栏 AI 图标循环（DeepSeek / ChatGPT / Claude / Gemini / Copilot / Perplexity）
final class AIHeaderLogoView: NSImageView {
    private struct Item { let file: String; let name: String }
    private let items: [Item] = [
        Item(file: "header-ai-deepseek", name: "DeepSeek"),
        Item(file: "header-ai-openai", name: "ChatGPT"),
        Item(file: "header-ai-claude", name: "Claude"),
        Item(file: "header-ai-gemini", name: "Gemini"),
        Item(file: "header-ai-grok", name: "Grok"),
        Item(file: "header-ai-doubao", name: "豆包"),
        Item(file: "header-ai-qwen", name: "千问")
    ]
    private var images: [NSImage] = []
    private var index = 0
    private var timer: Timer?
    private var animating = false

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        imageScaling = .scaleProportionallyUpOrDown
        imageAlignment = .alignCenter
        wantsLayer = true
        for item in items {
            if let u = Bundle.main.url(forResource: item.file, withExtension: "png"), let img = NSImage(contentsOf: u) { images.append(img) }
        }
        if let first = images.first {
            image = first
            updateTooltip()
        } else {
            image = NSImage(systemSymbolName: "camera.macro", accessibilityDescription: "NotchStats")
            contentTintColor = Daisy.primary
            toolTip = "NotchStats"
        }
        let t = Timer(timeInterval: 2.8, repeats: true) { [weak self] _ in self?.advance() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }
    required init?(coder: NSCoder) { fatalError() }

    private func updateTooltip() {
        guard !items.isEmpty else { return }
        let names = items.map { $0.name }.joined(separator: " → ")
        toolTip = "AI 图标循环 · 当前：\(items[index].name) · \(names)（每 2.8 秒切换）"
    }

    private func advance() {
        guard images.count > 1, !animating else { return }
        animating = true
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.18
            self.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            guard let self = self, !self.images.isEmpty else { return }
            self.index = (self.index + 1) % self.images.count
            self.image = self.images[self.index]
            self.updateTooltip()
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = 0.28
                self.animator().alphaValue = 1
            }, completionHandler: { [weak self] in
                self?.animating = false
            })
        })
    }
}

// MARK: - 界面语言（中文 / English）
final class Localization {
    static var language: String = "zh"
    static let shared = Localization()

    private static let table: [String: String] = {
        guard let u = Bundle.main.url(forResource: "i18n-en", withExtension: "json"),
              let d = try? Data(contentsOf: u),
              let m = try? JSONSerialization.jsonObject(with: d) as? [String: String] else { return [:] }
        return m
    }()

    private static let manual: [String: String] = [
        "退出NotchStats": "Quit NotchStats",
        "上传 / 下载 · 双线": "Upload / Download · Dual lines",
        "菜单栏迷你模式（显示 CPU / 内存）": "Menu bar mini mode (CPU / Memory)",
        "DEV DECK · 上滑进入 / 下滑返回": "DEV DECK · Swipe up / down",
        "上滑或点击打开音乐台 / 开发台": "Swipe up or click to open Music / Dev",
        "设置（声音 / 自动弹窗 / 刷新间隔）": "Settings (sound / auto popup / intervals)",
        "可选 MP3 / M4A / WAV / AIFF，或直接选一个音乐文件夹（自动导入里面的音频）": "Choose MP3 / M4A / WAV / AIFF files, or a folder (imports its audio)",
        "搜索歌曲 / 歌手…": "Search songs / artists…",
        "搜索网易云音乐在线播放（无需 API key；VIP/版权曲可能无法试听）": "Search NetEase Cloud Music online (no API key; VIP/copyright tracks may be unavailable)",
        "输入歌名或歌手，例如：起风了 / 周杰伦": "Search songs or artists, e.g. 起风了 / 周杰伦",
        "点「选择音乐」添加 MP3 / M4A / WAV": "Click Choose Music to add MP3 / M4A / WAV",
        "无法播放这个文件（支持 MP3 / M4A / WAV / AIFF）": "Cannot play this file (MP3 / M4A / WAV / AIFF supported)",
        "这首歌可能是 VIP / 版权曲，暂时无法在线播放": "This track may be VIP / copyright-protected and cannot be played online.",
        "网易云搜索 · 汽水音乐暂无公开接口 · VIP/版权曲可能无法试听": "NetEase search · Soda Music has no public API · VIP/copyright tracks may be unavailable",
        "黑白（默认）/ 深空霓虹 / 暖灰 / 冷灰；切换后自动重启。": "Mono (default) / Neon / Warm / Cool; restarts after switching.",
        "迷你模式在菜单栏直接显示 CPU / 内存，例如 C 20% M 65%；关闭则显示图标。": "Mini mode shows CPU / Memory in the menu bar, e.g. C 20% M 65%; off shows the icon.",
        "默认下雪；「根据时间」按 05–08 日出 / 19–05 月亮 / 其他时间雪；双击雪可清除积雪": "Snow by default; Auto: sunrise 05–08 / moon 19–05 / snow otherwise; double-click snow to clear",
        "剪贴板历史只记录文本，自动跳过密码/临时内容；日历与提醒事项首次打开会请求系统授权。": "Clipboard history records text only and skips passwords/transient content; Calendars & Reminders ask for permission on first open.",
        "未获得授权 · 请到 系统设置 → 隐私与安全性 → 日历 / 提醒事项 中允许NotchStats": "Not authorized · Allow NotchStats in System Settings → Privacy & Security → Calendars / Reminders",
        "正在请求日历与提醒事项权限…": "Requesting Calendars & Reminders access…",
        "正在读取今日日程…": "Loading today’s schedule…",
        "中考": "Zhongkao", "寒假": "Winter", "上学日": "school days", "天": "d",
        "中考中": "Exam", "寒假中": "Break", "已结束": "Done", "已开学": "School", "明天放假": "Break tomorrow",
        "今天": "Today", "已到时间": "Time’s up",
        "界面语言": "Interface Language", "语言": "Language", "中文": "中文",
        "语言已保存，正在重启应用…": "Language saved. Restarting…",
        "主题已保存，正在重启应用…": "Theme saved. Restarting…",
        "最近提醒状态": "Recent Alert Status", "系统页显示": "System page",
        "空": "Empty", "全部项目": "All projects", "搜索结果": "Search results", "没有找到结果": "No results",
        "读取中…": "Loading…", "刷新": "Refresh", "关闭": "Close",
        "当前构建：": "Build: ", "计划": "Plan"
    ]

    static func setLanguage(_ lang: String) {
        language = lang == "en" ? "en" : "zh"
    }

    static func t(_ s: String) -> String {
        guard language == "en", !s.isEmpty else { return s }
        if let v = manual[s] { return v }
        if let v = table[s] { return v }
        return pattern(s)
    }

    private static func regex(_ pattern: String, _ template: String, _ s: String) -> String? {
        guard let r = try? NSRegularExpression(pattern: pattern) else { return nil }
        let ns = s as NSString
        guard let m = r.firstMatch(in: s, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return r.replacementString(for: m, in: s, offset: 0, template: template)
    }

    private static func pattern(_ s: String) -> String {
        if s.hasPrefix("当前构建：") { return "Build: " + String(s.dropFirst("当前构建：".count)) }
        if s.hasPrefix("小新进度 · ") { return "Progress · " + String(s.dropFirst("小新进度 · ".count)) }
        if let r = regex(#"^进行中 (\d+)/(\d+)$"#, "In Progress $1/$2", s) { return r }
        if let r = regex(#"^24h 高 (.*?) +低 (.*)$"#, "24h High $1  Low $2", s) { return r }
        if let r = regex(#"^(\d+) 核 · load (.*)$"#, "$1 cores · load $2", s) { return r }
        if let r = regex(#"^(.+) / (.+) GB · 剩 (.+) GB$"#, "$1 / $2 GB · $3 GB free", s) { return r }
        if let r = regex(#"^TS (\d+)/(\d+) · 宏观 (.*?)天$"#, "TS $1/$2 · Macro $3d", s) { return r }
        if let r = regex(#"^找到 (\d+) 首 · 点一首在线播放$"#, "$1 results · Click to play online", s) { return r }
        if let r = regex(#"^正在搜索 “(.*)” …$"#, "Searching “$1”…", s) { return r }
        if let r = regex(#"^播放列表 · (.*?) · 第 (\d+)–(\d+) 首$"#, "Playlist · $1 · Tracks $2–$3", s) { return r }
        if let r = regex(#"^剪贴板历史 · (\d+)/20 · 点一下复制回剪贴板$"#, "Clipboard History · $1/20 · Click to copy", s) { return r }
        if s == "剪贴板历史 · 空" { return "Clipboard History · Empty" }
        if let r = regex(#"^更新于 (.*) · 只读$"#, "Updated $1 · Read-only", s) { return r }
        if let r = regex(#"^最近：(.*)$"#, "Recent: $1", s) { return r }
        if let r = regex(#"^结果：(.*)$"#, "Result: $1", s) { return r }
        if s.hasSuffix(" · 电量曲线") {
            let head = String(s.dropLast(" · 电量曲线".count))
            return t(head) + " · Battery curve"
        }
        if s.contains("最近：") || s.contains("结果：") {
            var r = s
            r = r.replacingOccurrences(of: "最近：", with: "Recent: ")
            r = r.replacingOccurrences(of: "结果：", with: "Result: ")
            r = r.replacingOccurrences(of: "已弹出系统页，提示音已播放", with: "system page shown; alert sound played")
            r = r.replacingOccurrences(of: "已弹出系统页，提示音未播放", with: "system page shown; sound muted")
            r = r.replacingOccurrences(of: "已弹出系统页", with: "system page shown")
            r = r.replacingOccurrences(of: "提示音已播放", with: "alert sound played")
            return r
        }
        if s.hasPrefix("NotchStats · CPU ") {
            return s.replacingOccurrences(of: "内存", with: "Memory").replacingOccurrences(of: "（菜单栏迷你模式）", with: " (menu bar mini mode)")
        }
        if s.contains("正在编译并安装项目新版") { return "Building & installing a new version; NotchStats will restart…" }
        return s
    }

    static func apply(view: NSView) {
        guard language == "en" else { return }
        if let tf = view as? NSTextField {
            if tf.isEditable {
                if let ph = tf.placeholderString { let n = t(ph); if n != ph { tf.placeholderString = n } }
            } else {
                let n = t(tf.stringValue)
                if n != tf.stringValue { tf.stringValue = n }
            }
        } else if let b = view as? NSButton {
            let n = t(b.title)
            if n != b.title { b.title = n }
        } else if let p = view as? NSPopUpButton {
            for item in p.itemArray { let n = t(item.title); if n != item.title { item.title = n } }
        }
        if let tip = view.toolTip { let n = t(tip); if n != tip { view.toolTip = n } }
        for sub in view.subviews { apply(view: sub) }
    }

    static func apply(window: NSWindow) {
        guard language == "en" else { return }
        let n = t(window.title)
        if n != window.title { window.title = n }
        if let root = window.contentView { apply(view: root) }
    }

    static func apply(menu: NSMenu) {
        guard language == "en" else { return }
        for item in menu.items {
            let n = t(item.title)
            if n != item.title { item.title = n }
            if let sub = item.submenu { apply(menu: sub) }
        }
    }

    static func applyAll() {
        guard language == "en" else { return }
        for w in NSApp.windows { apply(window: w) }
    }
}

// MARK: - AI 对世界 / 就业 / 社会 / 生活的影响（第 9 页）
final class ImpactCardView: NSView {
    override var isFlipped: Bool { true }
    init(frame: NSRect, eyebrow: String, metric: String, body: String, source: String) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 9
        layer?.backgroundColor = Daisy.cardFill.cgColor
        layer?.borderWidth = 0.8
        layer?.borderColor = NSColor.white.withAlphaComponent(0.10).cgColor
        layer?.masksToBounds = true
        let e = NSTextField(labelWithString: eyebrow)
        e.font = NSFont.systemFont(ofSize: 8.6, weight: .semibold)
        e.textColor = Daisy.accent
        e.frame = NSRect(x: 11, y: 6, width: frame.width - 22, height: 12)
        addSubview(e)
        let m = NSTextField(labelWithString: metric)
        m.font = NSFont.systemFont(ofSize: 17, weight: .bold)
        m.textColor = .white
        m.lineBreakMode = .byTruncatingTail
        m.frame = NSRect(x: 11, y: 18, width: frame.width - 22, height: 22)
        addSubview(m)
        let b = NSTextField(wrappingLabelWithString: body)
        b.font = NSFont.systemFont(ofSize: 9.3, weight: .regular)
        b.textColor = NSColor.white.withAlphaComponent(0.68)
        b.maximumNumberOfLines = 2
        b.usesSingleLineMode = false
        b.lineBreakMode = .byWordWrapping
        b.cell?.wraps = true
        b.cell?.isScrollable = false
        b.frame = NSRect(x: 11, y: 42, width: frame.width - 22, height: 27)
        addSubview(b)
        let s = NSTextField(labelWithString: source)
        s.font = NSFont.systemFont(ofSize: 7.6, weight: .regular)
        s.textColor = NSColor.white.withAlphaComponent(0.34)
        s.frame = NSRect(x: 11, y: frame.height - 13, width: frame.width - 22, height: 10)
        addSubview(s)
    }
    required init?(coder: NSCoder) { fatalError() }
}

final class AIImpactView: NSView {
    private let en = Localization.language == "en"
    private var tabButtons: [NSButton] = []
    private var cardViews: [NSView] = []
    private var hoverWork: DispatchWorkItem?
    private var hoverTab: Int?
    private let liquid = LiquidTabIndicator(frame: .zero)
    private var lastTab = -1
    private var pointerInsideTab = false
    private var settleWork: DispatchWorkItem?
    private let titleLabel = NSTextField(labelWithString: "")
    private let subtitleLabel = NSTextField(labelWithString: "")
    private let liveBox = NSView()
    private let liveBadge = NSTextField(labelWithString: "")
    private let liveTitle = NSTextField(labelWithString: "")
    private let liveSource = NSTextField(labelWithString: "")
    private var liveURL: URL?
    var onOpenNews: (() -> Void)?
    var onOpenWeekly: (() -> Void)?
    private var weeklyButton: DaisyButton?
    private let takeawayLabel = NSTextField(labelWithString: "")
    private let sourceLabel = NSTextField(labelWithString: "")
    private var selectedTab = 4

    private struct Card { let eyebrow: String; let metric: String; let body: String; let source: String }
    private struct Tab { let name: String; let cards: [Card]; let takeaway: String }

    override var isFlipped: Bool { true }

    private var tabs: [Tab] {
        if en {
            return [
                Tab(name: "World", cards: [
                    Card(eyebrow: "CAPITAL", metric: "$252.3B", body: "Global private AI investment in 2024; generative AI took about $33.9B.", source: "Stanford AI Index 2025"),
                    Card(eyebrow: "POWER", metric: "415→945 TWh", body: "Data-centre power demand 2024→2030 (projected); AI is the main driver.", source: "IEA Energy and AI 2025"),
                    Card(eyebrow: "ADOPTION", metric: "78%", body: "Organizations using AI in 2024, up from 55% in 2023.", source: "Stanford AI Index 2025")
                ], takeaway: "AI is general-purpose infrastructure: advantage shifts from models to compute, energy, data and rules."),
                Tab(name: "Jobs", cards: [
                    Card(eyebrow: "NET JOBS", metric: "+78M", body: "By 2030: 170M jobs created and 92M displaced — a net gain of about 78M.", source: "WEF Future of Jobs 2025"),
                    Card(eyebrow: "EXPOSURE", metric: "40% / 60%", body: "About 40% of global jobs, 60% in advanced economies, are exposed.", source: "IMF 2024"),
                    Card(eyebrow: "SKILLS", metric: "39%", body: "39% of core skills will change by 2030; reskilling beats credentials.", source: "WEF Future of Jobs 2025")
                ], takeaway: "Jobs are unbundled and rebuilt: humans do more judgment, collaboration, audit and accountability."),
                Tab(name: "Society", cards: [
                    Card(eyebrow: "INCIDENTS", metric: "233", body: "AI incidents recorded in 2024, up 56% year on year: deepfakes, fraud, bias and misuse.", source: "Stanford AI Index 2025"),
                    Card(eyebrow: "TRUST", metric: "Trust gap", body: "Synthetic content is cheap; verification is expensive. Provenance and audit matter.", source: "Editorial"),
                    Card(eyebrow: "EDUCATION", metric: "Tutor or crutch?", body: "AI tutors everyone — and tempts ghostwriting. Use it, then verify.", source: "Editorial")
                ], takeaway: "The social question is not whether AI replaces humans, but who gets access and who bears the consequences."),
                Tab(name: "Life", cards: [
                    Card(eyebrow: "HEALTH", metric: "Earlier signals", body: "Earlier signals in diagnosis and drug discovery; doctors still decide.", source: "Editorial"),
                    Card(eyebrow: "DAILY", metric: "Agentic", body: "AI shifts from answering to doing. More permission means more risk.", source: "Editorial"),
                    Card(eyebrow: "STUDENTS", metric: "Ask → Verify", body: "Think first; let AI question, explain and check. Keep mistakes and reviews.", source: "Editorial")
                ], takeaway: "Life gets rewritten by default AI: more time saved, but more attention, data and judgment handed over."),
                Tab(name: "Info Gap", cards: [
                    Card(eyebrow: "ATTENTION GAP", metric: "78% vs AGI", body: "Headlines debate AGI; 78% of organizations already used AI in 2024 (55% in 2023).", source: "Stanford AI Index 2025"),
                    Card(eyebrow: "TIME GAP", metric: "2030 / 39%", body: "By 2030: 170M created, 92M displaced, 39% of core skills changed. Workers are behind.", source: "WEF Future of Jobs 2025"),
                    Card(eyebrow: "POWER GAP", metric: "40% / 60%", body: "40% of global jobs and 60% in advanced economies exposed; $252.3B investment concentrates power.", source: "IMF 2024 / Stanford AI Index 2025")
                ], takeaway: "An information gap is not insider news; it is public data read at the right time, place and population.")
            ]
        }
        return [
            Tab(name: "世界", cards: [
                Card(eyebrow: "资本 · CAPITAL", metric: "$252.3B", body: "2024 年全球私人 AI 投资；生成式 AI 约 $33.9B。", source: "Stanford AI Index 2025"),
                Card(eyebrow: "能源 · POWER", metric: "415→945 TWh", body: "全球数据中心用电 2024→2030 预计；AI 是主要增量。", source: "IEA Energy and AI 2025"),
                Card(eyebrow: "采用 · ADOPTION", metric: "78%", body: "2024 年使用 AI 的组织比例（2023 年为 55%）。", source: "Stanford AI Index 2025")
            ], takeaway: "AI 已是通用基础设施：竞争焦点从「模型」转向算力、能源、数据与规则。"),
            Tab(name: "就业", cards: [
                Card(eyebrow: "岗位 · NET JOBS", metric: "+78M", body: "到 2030 年预计新增 170M、替代 92M 个岗位，净增约 78M。", source: "WEF Future of Jobs 2025"),
                Card(eyebrow: "暴露 · EXPOSURE", metric: "40% / 60%", body: "全球约 40% 就业、发达经济体约 60% 就业受 AI 影响（IMF）。", source: "IMF 2024"),
                Card(eyebrow: "技能 · SKILLS", metric: "39%", body: "到 2030 年，39% 的核心技能预计会变化；再学习比学历更重要。", source: "WEF Future of Jobs 2025")
            ], takeaway: "工作不是「消失」，而是被拆解重组：人会更多做判断、协作、审计和承担责任。"),
            Tab(name: "社会", cards: [
                Card(eyebrow: "事件 · INCIDENTS", metric: "233", body: "2024 年记录的 AI 事件 233 起，同比 +56%；深伪、诈骗、偏见和滥用上升。", source: "Stanford AI Index 2025"),
                Card(eyebrow: "信任 · TRUST", metric: "信任赤字", body: "生成内容越来越便宜，验证成本越来越高；来源、水印和审计成为公共基础设施。", source: "编辑观察"),
                Card(eyebrow: "教育 · EDUCATION", metric: "导师还是拐杖？", body: "AI 让个性化辅导普及，也带来代写、依赖和新的数字鸿沟；关键在「会用 + 会验证」。", source: "编辑观察")
            ], takeaway: "社会问题不是「AI 会不会取代人」，而是「谁有权限使用、谁承担后果」。"),
            Tab(name: "生活", cards: [
                Card(eyebrow: "健康 · HEALTH", metric: "更早的信号", body: "辅助诊断、药物发现、健康管理更早介入；最终判断仍需要医生和真实证据。", source: "编辑观察"),
                Card(eyebrow: "日常 · DAILY", metric: "从问答到代办", body: "AI 从「回答问题」走向「替你办事」：日程、购物、出行、学习计划；权限越大，风险越大。", source: "编辑观察"),
                Card(eyebrow: "学生 · STUDENTS", metric: "先问，再验证", body: "AI 是学习加速器，不是代写工具：先自己思考，再让它提问、解释、检查；保留错题和复盘。", source: "编辑观察")
            ], takeaway: "生活会被「默认 AI」重写：更省时间，也更容易交出注意力、数据和判断力。"),
            Tab(name: "信息差", cards: [
                Card(eyebrow: "注意力差 · ATTENTION", metric: "78% vs AGI", body: "头条还在讨论 AGI，2024 年已有 78% 组织在使用 AI（2023 年 55%）；落地比叙事快。", source: "Stanford AI Index 2025"),
                Card(eyebrow: "时间差 · TIME", metric: "2030 / 39%", body: "2030 年新增 170M、替代 92M 岗位，39% 核心技能要变化；教育和转岗还没跟上。", source: "WEF Future of Jobs 2025"),
                Card(eyebrow: "权力差 · POWER", metric: "40% / 60%", body: "全球 40%、发达经济体 60% 就业暴露；$252.3B 私人 AI 投资集中在少数国家与公司。", source: "IMF 2024 / Stanford AI Index 2025")
            ], takeaway: "信息差不是内幕消息，而是把公开数据放到正确的时间、地点和人群里看。")
        ]
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        let t = en ? "AI Impact Atlas" : "AI 影响图谱"
        titleLabel.stringValue = t
        titleLabel.font = NSFont.systemFont(ofSize: 13, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.frame = NSRect(x: 2, y: 0, width: 240, height: 20)
        addSubview(titleLabel)
        let wb = DaisyButton(title: en ? "Weekly" : "周报", symbol: "doc.text", target: self, action: #selector(openWeekly), fill: Daisy.accent)
        wb.frame = NSRect(x: 326, y: 0, width: 78, height: 22)
        addSubview(wb)
        weeklyButton = wb
        subtitleLabel.stringValue = en ? "World · Jobs · Society · Life · Info Gap  |  Editorial · data as of 2024–2025" : "世界 · 就业 · 社会 · 生活 · 信息差 ｜ 编辑观察 · 数据截至 2024–2025"
        subtitleLabel.font = NSFont.systemFont(ofSize: 8.6, weight: .regular)
        subtitleLabel.textColor = NSColor.white.withAlphaComponent(0.42)
        subtitleLabel.frame = NSRect(x: 2, y: 22, width: 400, height: 13)
        addSubview(subtitleLabel)

        liveBox.wantsLayer = true
        liveBox.layer?.cornerRadius = 6
        liveBox.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.045).cgColor
        liveBox.layer?.borderWidth = 0.6
        liveBox.layer?.borderColor = NSColor.white.withAlphaComponent(0.06).cgColor
        liveBox.frame = NSRect(x: 0, y: 66, width: 406, height: 20)
        addSubview(liveBox)
        liveBadge.font = NSFont.systemFont(ofSize: 7.8, weight: .bold)
        liveBadge.textColor = Daisy.accent
        liveBadge.stringValue = en ? "LIVE" : "今日信号"
        liveBadge.frame = NSRect(x: 8, y: 3, width: 58, height: 13)
        liveBox.addSubview(liveBadge)
        liveTitle.font = NSFont.systemFont(ofSize: 8.8, weight: .medium)
        liveTitle.textColor = NSColor.white.withAlphaComponent(0.78)
        liveTitle.lineBreakMode = .byTruncatingTail
        liveTitle.frame = NSRect(x: 66, y: 3, width: 278, height: 14)
        liveTitle.stringValue = en ? "Waiting for the latest AI news…" : "等待最新 AI 新闻刷新…"
        liveBox.addSubview(liveTitle)
        liveSource.font = NSFont.systemFont(ofSize: 7.4, weight: .regular)
        liveSource.textColor = NSColor.white.withAlphaComponent(0.38)
        liveSource.alignment = .right
        liveSource.lineBreakMode = .byTruncatingTail
        liveSource.frame = NSRect(x: 342, y: 3, width: 56, height: 13)
        liveBox.addSubview(liveSource)
        let click = NSClickGestureRecognizer(target: self, action: #selector(openLive))
        liveBox.addGestureRecognizer(click)
        liveTitle.addGestureRecognizer(NSClickGestureRecognizer(target: self, action: #selector(openLive)))
        liveSource.addGestureRecognizer(NSClickGestureRecognizer(target: self, action: #selector(openLive)))

        let names = tabs.map { $0.name }
        for (i, n) in names.enumerated() {
            let b = HoverTabButton(title: n, target: self, action: #selector(tabClicked(_:)))
            b.isBordered = false
            b.focusRingType = .none
            b.tag = i
            b.wantsLayer = true
            b.layer?.cornerRadius = 7
            b.layer?.borderWidth = 0.7
            b.frame = NSRect(x: CGFloat(i) * 82, y: 40, width: 78, height: 24)
            b.onHover = { [weak self] in self?.hoverEnter(i) }
            b.onExit = { [weak self] in self?.handleTabExit(i) }
            b.onMove = { [weak self] event in self?.handleTabMove(i, event: event) }
            addSubview(b)
            tabButtons.append(b)
        }
        if let first = tabButtons.first { addSubview(liquid, positioned: .below, relativeTo: first) }
        addSubview(takeawayLabel)
        addSubview(sourceLabel)
        takeawayLabel.font = NSFont.systemFont(ofSize: 9.4, weight: .semibold)
        takeawayLabel.textColor = Daisy.accent
        takeawayLabel.maximumNumberOfLines = 2
        takeawayLabel.lineBreakMode = .byWordWrapping
        takeawayLabel.frame = NSRect(x: 2, y: 352, width: 402, height: 28)
        sourceLabel.font = NSFont.systemFont(ofSize: 7.2, weight: .regular)
        sourceLabel.textColor = NSColor.white.withAlphaComponent(0.32)
        sourceLabel.lineBreakMode = .byTruncatingTail
        sourceLabel.frame = NSRect(x: 2, y: 384, width: 402, height: 12)
        sourceLabel.stringValue = en
            ? "Sources: Stanford AI Index 2025 · WEF Future of Jobs 2025 · IMF 2024 · IEA 2025 · Editorial = judgment"
            : "数据：Stanford AI Index 2025 · WEF 2025 · IMF 2024 · IEA 2025 · 编辑观察 = 判断"
        reload()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func hoverEnter(_ i: Int) {
        guard i >= 0, i < tabs.count else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        if selectedTab != i { selectedTab = i; reload() }
    }

    private func handleTabMove(_ i: Int, event: NSEvent) {
        guard i >= 0, i < tabs.count, i < tabButtons.count else { return }
        guard let first = tabButtons.first, let last = tabButtons.last else { return }
        settleWork?.cancel(); settleWork = nil
        pointerInsideTab = true
        if selectedTab != i { selectedTab = i; reload() }
        let p = convert(event.locationInWindow, from: nil)
        let colors = tabColors
        liquid.follow(pointerX: p.x, tabFrame: tabButtons[i].frame, rowMinX: first.frame.minX, rowMaxX: last.frame.maxX, color: colors[min(i, colors.count - 1)], radius: 7)
    }

    private func handleTabExit(_ i: Int) {
        pointerInsideTab = false
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, !self.pointerInsideTab else { return }
            guard self.selectedTab >= 0, self.selectedTab < self.tabButtons.count else { return }
            let colors = self.tabColors
            self.liquid.stopFollowing(at: self.tabButtons[self.selectedTab].frame, color: colors[min(self.selectedTab, colors.count - 1)], radius: 7)
        }
        settleWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: work)
    }

    private var tabColors: [NSColor] { [Daisy.primary, Daisy.accent, Daisy.secondary, Daisy.success, Daisy.danger] }

    private func scheduleHover(_ i: Int) {
        guard i >= 0, i < tabs.count, i != selectedTab else { return }
        if hoverTab == i, hoverWork != nil { return }
        hoverWork?.cancel(); hoverTab = i
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.hoverTab == i, i < self.tabs.count else { return }
            self.hoverWork = nil; self.hoverTab = nil
            self.selectedTab = i
            self.reload()
        }
        hoverWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28, execute: work)
    }

    private func cancelHover(_ i: Int) {
        guard hoverTab == i else { return }
        hoverWork?.cancel(); hoverWork = nil; hoverTab = nil
    }

    @objc private func tabClicked(_ sender: NSButton) {
        hoverWork?.cancel(); hoverWork = nil; hoverTab = nil
        guard sender.tag >= 0, sender.tag < tabs.count else { return }
        selectedTab = sender.tag
        reload()
    }

    func updateLiveSignal(items: [NewsItem]) {
        let en = Localization.language == "en"
        guard let item = items.first(where: { !$0.link.isEmpty }) else {
            liveTitle.stringValue = en ? "Waiting for the latest AI news…" : "等待最新 AI 新闻刷新…"
            liveSource.stringValue = ""
            liveURL = nil
            return
        }
        if let zh = item.zhTitle, !zh.isEmpty {
            liveTitle.stringValue = zh
        } else {
            liveTitle.stringValue = item.title
            let link = item.link
            TranslationService.shared.translate(item.title) { [weak self] zh in
                guard let self = self, let zh = zh, !zh.isEmpty, self.liveURL == URL(string: link) else { return }
                DispatchQueue.main.async { self.liveTitle.stringValue = zh }
            }
        }
        let df = DateFormatter()
        df.locale = Locale(identifier: "zh_CN")
        let cal = Calendar.current
        if let d = item.date, cal.isDateInToday(d) {
            df.dateFormat = "HH:mm"
        } else {
            df.dateFormat = "MM-dd HH:mm"
        }
        liveSource.stringValue = (item.date.map { df.string(from: $0) } ?? "") + " · " + item.source
        liveURL = URL(string: item.link)
        liveBadge.stringValue = en ? "LIVE" : "今日信号"
    }

    @objc private func openWeekly() { onOpenWeekly?() }

    func selectInfoGap() {
        selectedTab = 4
        reload()
    }

    @objc private func openLive() {
        if let url = liveURL {
            NSWorkspace.shared.open(url)
        } else {
            onOpenNews?()
        }
    }

    private func reload() {
        let data = tabs
        guard selectedTab >= 0, selectedTab < data.count else { return }
        let tab = data[selectedTab]
        // tabs
        for (i, b) in tabButtons.enumerated() {
            let active = i == selectedTab
            let color = active ? NSColor.white : NSColor.white.withAlphaComponent(0.58)
            b.attributedTitle = NSAttributedString(string: data[i].name, attributes: [
                .font: NSFont.systemFont(ofSize: 10.2, weight: active ? .semibold : .medium),
                .foregroundColor: color
            ])
            b.layer?.backgroundColor = NSColor.clear.cgColor
            b.layer?.borderColor = NSColor.clear.cgColor
        }
        let c = tabColors[min(selectedTab, tabColors.count - 1)]
        if selectedTab < tabButtons.count {
            liquid.place(at: tabButtons[selectedTab].frame, color: c, radius: 7, animated: lastTab >= 0 && lastTab != selectedTab)
            lastTab = selectedTab
        }
        // cards
        cardViews.forEach { $0.removeFromSuperview() }
        cardViews.removeAll()
        for (i, c) in tab.cards.enumerated() {
            let v = ImpactCardView(frame: NSRect(x: 0, y: 90 + CGFloat(i) * 88, width: 406, height: 84), eyebrow: c.eyebrow, metric: c.metric, body: c.body, source: c.source)
            addSubview(v)
            cardViews.append(v)
        }
        takeawayLabel.stringValue = (en ? "Takeaway: " : "一句话：") + tab.takeaway
    }
}

// MARK: - 信息差记录 / 周报
struct InfoGapEntry: Codable {
    let date: String
    let title: String
    let source: String
    let link: String
    let gap: Int
    let createdAt: Double
}

struct InfoGapDigestItem {
    let recorded: Bool
    let gap: Int
    let name: String
    let title: String
    let source: String
    let date: String
}

final class InfoGapStore {
    static let shared = InfoGapStore()
    private let key = "notchstats.infoGapHistory"
    private let dfKey = "yyyy-MM-dd"
    private var latest: (title: String, zh: String?, source: String, link: String)?

    struct Def {
        let nameZh: String; let nameEn: String
        let headlineZh: String; let headlineEn: String
        let source: String
    }
    let defs: [Def] = [
        Def(nameZh: "注意力差", nameEn: "Attention Gap", headlineZh: "78% vs AGI", headlineEn: "78% vs AGI", source: "Stanford AI Index 2025"),
        Def(nameZh: "时间差", nameEn: "Time Gap", headlineZh: "2030 / 39%", headlineEn: "2030 / 39%", source: "WEF Future of Jobs 2025"),
        Def(nameZh: "权力差", nameEn: "Power Gap", headlineZh: "40% / 60%", headlineEn: "40% / 60%", source: "IMF 2024 / Stanford AI Index 2025")
    ]

    private var dateKey: String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = dfKey
        return df.string(from: Date())
    }

    func updateLatest(items: [NewsItem]) {
        guard let item = items.first(where: { !$0.link.isEmpty }) else { return }
        latest = (item.title, item.zhTitle, item.source, item.link)
    }

    func entries() -> [InfoGapEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let arr = try? JSONDecoder().decode([InfoGapEntry].self, from: data) else { return [] }
        return arr
    }

    private func save(_ arr: [InfoGapEntry]) {
        if let data = try? JSONEncoder().encode(arr) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    /// 每天只在第一次调用时写入一条；没有新闻时返回 nil，等下一次新闻刷新再试。
    @discardableResult
    func recordTodayIfNeeded() -> InfoGapEntry? {
        let today = dateKey
        var arr = entries()
        if let existing = arr.first(where: { $0.date == today }) { return existing }
        guard let latest = latest else { return nil }
        let cal = Calendar.current
        let day = cal.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let gap = (day - 1) % defs.count
        let en = Localization.language == "en"
        let title = en ? latest.title : (latest.zh?.isEmpty == false ? latest.zh! : latest.title)
        let entry = InfoGapEntry(date: today, title: title, source: latest.source, link: latest.link, gap: gap, createdAt: Date().timeIntervalSince1970)
        arr.append(entry)
        arr.sort { $0.date < $1.date }
        if arr.count > 60 { arr = Array(arr.suffix(60)) }
        save(arr)
        return entry
    }

    func weekEntries() -> [InfoGapEntry] {
        let cal = Calendar.current
        guard let interval = cal.dateInterval(of: .weekOfYear, for: Date()) else { return [] }
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = dfKey
        return entries().filter { e in
            guard let d = df.date(from: e.date) else { return false }
            return d >= interval.start && d < interval.end
        }
    }

    func weeklyDigest() -> [InfoGapDigestItem] {
        let en = Localization.language == "en"
        let week = weekEntries()
        return (0..<defs.count).map { i in
            let def = defs[i]
            if let e = week.last(where: { $0.gap == i }) {
                return InfoGapDigestItem(recorded: true, gap: i, name: en ? def.nameEn : def.nameZh, title: e.title, source: e.source, date: e.date)
            }
            return InfoGapDigestItem(recorded: false, gap: i, name: en ? def.nameEn : def.nameZh, title: en ? def.headlineEn : def.headlineZh, source: def.source, date: "")
        }
    }

    func weekRangeText() -> String {
        let cal = Calendar.current
        guard let interval = cal.dateInterval(of: .weekOfYear, for: Date()) else { return "" }
        let df = DateFormatter()
        df.locale = Locale(identifier: Localization.language == "en" ? "en_US" : "zh_CN")
        df.dateFormat = "MM.dd"
        let end = interval.end.addingTimeInterval(-1)
        return "\(df.string(from: interval.start)) – \(df.string(from: end))"
    }

    func weeklyAction() -> String {
        let en = Localization.language == "en"
        let week = Calendar.current.component(.weekOfYear, from: Date())
        let zh = [
            "选一条你最容易忽略的信息差，写下它对你所在行业或学习的影响，再刻意找一个反例。",
            "为你未来 3 年需要的一项技能，安排每周 2 小时；先学能被验证的东西。",
            "列出你依赖的 2 个 AI 工具，看看数据、算力和规则实际掌握在谁手里。"
        ]
        let eng = [
            "Pick the info gap you tend to ignore, write down how it affects your work or study, then look for a counterexample.",
            "Choose one skill you will need in three years and give it two hours a week; learn something you can verify.",
            "List two AI tools you depend on and ask who really holds the data, compute and rules."
        ]
        return (en ? eng : zh)[week % 3]
    }
}

final class WeeklyReportWindowController: NSObject, NSWindowDelegate {
    let window: NSWindow
    private let textView = NSTextView()

    override init() {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 440, height: 500),
                          styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        super.init()
        window.title = Localization.language == "en" ? "Weekly Info Gap" : "本周信息差"
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.appearance = NSAppearance(named: .darkAqua)
        window.backgroundColor = NSColor(calibratedWhite: 0.12, alpha: 1)
        let root = NSView(frame: NSRect(x: 0, y: 0, width: 440, height: 500))
        root.wantsLayer = true
        window.contentView = root
        let scroll = NSScrollView(frame: NSRect(x: 20, y: 54, width: 400, height: 426))
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.borderType = .noBorder
        root.addSubview(scroll)
        textView.isEditable = false
        textView.isSelectable = true
        textView.drawsBackground = false
        textView.textContainerInset = NSSize(width: 0, height: 4)
        textView.frame = NSRect(x: 0, y: 0, width: 390, height: 420)
        scroll.documentView = textView
        let close = DaisyButton(title: Localization.language == "en" ? "Close" : "关闭", symbol: "xmark", target: self, action: #selector(closeClicked), fill: Daisy.primary)
        close.frame = NSRect(x: 340, y: 14, width: 78, height: 28)
        root.addSubview(close)
        render()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func render() {
        let en = Localization.language == "en"
        let store = InfoGapStore.shared
        let items = store.weeklyDigest()
        let days = store.weekEntries().count
        let attr = NSMutableAttributedString()
        let titleAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 18, weight: .bold), .foregroundColor: NSColor.white]
        let subAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10.5), .foregroundColor: NSColor.white.withAlphaComponent(0.55)]
        let headAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 12, weight: .semibold), .foregroundColor: Daisy.accent]
        let bodyAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11.5), .foregroundColor: NSColor.white.withAlphaComponent(0.82)]
        let mutedAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10), .foregroundColor: NSColor.white.withAlphaComponent(0.42)]
        attr.append(NSAttributedString(string: (en ? "Weekly Info Gap" : "本周信息差") + "\n", attributes: titleAttrs))
        attr.append(NSAttributedString(string: "\(store.weekRangeText())  ·  " + (en ? "\(days) signals recorded" : "已记录 \(days) 条信号") + "\n\n", attributes: subAttrs))
        attr.append(NSAttributedString(string: (en ? "3 info gaps this week" : "本周 3 条信息差") + "\n", attributes: headAttrs))
        for (i, it) in items.enumerated() {
            attr.append(NSAttributedString(string: "\(i + 1). [\(it.name)] \(it.title)\n", attributes: bodyAttrs))
            let src = it.recorded ? "\(it.date) · \(it.source)" : (en ? "baseline · \(it.source)" : "固定观察 · \(it.source)")
            attr.append(NSAttributedString(string: "   \(src)\n\n", attributes: mutedAttrs))
        }
        attr.append(NSAttributedString(string: (en ? "1 action for the week" : "本周 1 个行动") + "\n", attributes: headAttrs))
        attr.append(NSAttributedString(string: store.weeklyAction() + "\n\n", attributes: bodyAttrs))
        attr.append(NSAttributedString(string: en ? "Info gaps are public data read in context, not insider news. Daily records use the latest live signal; gaps rotate by day." : "信息差不是内幕消息，而是把公开数据放到正确的时间、地点和人群里看。每日记录取当天最新信号，三个视角按天轮换。", attributes: mutedAttrs))
        textView.textStorage?.setAttributedString(attr)
        textView.frame = NSRect(x: 0, y: 0, width: 390, height: max(420, 120 + CGFloat(items.count) * 54))
    }

    @objc private func closeClicked() { window.close() }
    func show() {
        render()
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

// MARK: - 缠论结构（Chan-v1；实验性、严格无未来函数；只做结构/提醒/过滤，不自动下单）
struct ChanBar: Codable { var ts: Int; var open: Double; var high: Double; var low: Double; var close: Double; var volume: Double }
struct ChanFractal { let index: Int; let ts: Int; let price: Double; let isTop: Bool }
struct ChanPen { let startTs: Int; let endTs: Int; let startPrice: Double; let endPrice: Double; let isUp: Bool }
struct ChanZhongshu { let low: Double; let high: Double; let startTs: Int; let endTs: Int }
struct ChanSegment { let startTs: Int; let endTs: Int; let startPrice: Double; let endPrice: Double; let isUp: Bool; let pens: Int }
struct SMCZone { let kind: String; let low: Double; let high: Double; let startTs: Int; let mitigated: Bool }
struct ChanResult {
    let sym: String
    let bars: [ChanBar]
    let fractals: [ChanFractal]
    let pens: [ChanPen]
    let zhongshu: ChanZhongshu?
    let segment: ChanSegment?
    let lastFractal: String
    let trend: String
    let divergence: String
    let obvDivergence: String
    let obZones: [SMCZone]
    let fvgZones: [SMCZone]
    let buyPoint: String
    let filterPass: Bool
    let updated: Int
}

final class ChanEngine {
    static let shared = ChanEngine()
    let syms = ["BTCUSDT", "ETHUSDT", "SOLUSDT", "BNBUSDT", "XRPUSDT", "PAXGUSDT"]
    let intervals = ["1m", "5m", "15m", "30m", "1h", "4h", "1d"]
    private(set) var interval = "15m"
    var onUpdate: (() -> Void)?
    var onSignal: ((String, String) -> Void)? // sym, buyPoint
    private(set) var results: [String: ChanResult] = [:]
    private var filterResults: [String: ChanResult] = [:]
    private var seen = Set<String>()
    private var seeded = false
    private var timer: Timer?
    private var busy = false
    private var fetchAgain = false
    private let seenKey = "notchstats.chanSeen"

    func start() {
        if timer != nil { return }
        if let arr = UserDefaults.standard.stringArray(forKey: seenKey) { seen = Set(arr) }
        fetch()
        let t = Timer(timeInterval: 30.0, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }
    @objc private func tick() { fetch() }
    func latest(_ sym: String) -> ChanResult? { results[sym] }
    func filterPass(_ sym: String) -> Bool { filterResults[sym]?.filterPass ?? false }
    func setInterval(_ s: String) {
        guard intervals.contains(s), s != interval else { return }
        interval = s
        results.removeAll()
        onUpdate?()
        fetch()
    }

    private func fetchKlines(_ sym: String, _ interval: String, completion: @escaping ([ChanBar]) -> Void) {
        guard let url = URL(string: "https://data-api.binance.vision/api/v3/klines?symbol=\(sym)&interval=\(interval)&limit=480") else { completion([]); return }
        var req = URLRequest(url: url); req.timeoutInterval = 15
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data = data, let arr = try? JSONSerialization.jsonObject(with: data) as? [[Any]] else { completion([]); return }
            var bars: [ChanBar] = []
            for k in arr {
                guard k.count >= 5,
                      let ts = (k[0] as? NSNumber)?.intValue,
                      let o = (k[1] as? NSString)?.doubleValue,
                      let h = (k[2] as? NSString)?.doubleValue,
                      let l = (k[3] as? NSString)?.doubleValue,
                      let c = (k[4] as? NSString)?.doubleValue else { continue }
                let vol = (k[5] as? NSString)?.doubleValue ?? 0
                bars.append(ChanBar(ts: ts / 1000, open: o, high: h, low: l, close: c, volume: vol))
            }
            completion(bars)
        }.resume()
    }

    func fetch() {
        if busy { fetchAgain = true; return }
        busy = true
        fetchAgain = false
        let group = DispatchGroup()
        let lock = NSLock()
        let cur = interval
        var rawBySym: [String: [ChanBar]] = [:]
        var filterRaw: [String: [ChanBar]] = [:]
        for sym in syms {
            group.enter()
            fetchKlines(sym, cur) { bars in
                if !bars.isEmpty { lock.lock(); rawBySym[sym] = bars; lock.unlock() }
                group.leave()
            }
            if cur != "15m" {
                group.enter()
                fetchKlines(sym, "15m") { bars in
                    if !bars.isEmpty { lock.lock(); filterRaw[sym] = bars; lock.unlock() }
                    group.leave()
                }
            }
        }
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.busy = false
            var alerts: [(String, String)] = []
            for sym in self.syms {
                if let raw = rawBySym[sym] {
                    let res = self.compute(sym: sym, raw: raw)
                    self.results[sym] = res
                    if res.buyPoint != "—" {
                        let key = "\(sym)|\(res.buyPoint)|\(res.updated / 900)"
                        if !self.seen.contains(key) {
                            if self.seeded { alerts.append((sym, res.buyPoint)) }
                            self.seen.insert(key)
                        }
                    }
                }
                if let raw = (cur == "15m" ? rawBySym[sym] : filterRaw[sym]) {
                    self.filterResults[sym] = self.compute(sym: sym, raw: raw)
                }
            }
            self.seeded = true
            UserDefaults.standard.set(Array(self.seen.suffix(120)), forKey: self.seenKey)
            self.onUpdate?()
            for (sym, point) in alerts { self.onSignal?(sym, point) }
            if self.fetchAgain { self.fetchAgain = false; self.fetch() }
        }
    }

    private func compute(sym: String, raw: [ChanBar]) -> ChanResult {
        let bars = raw
        let merged = merge(bars)
        var fs: [ChanFractal] = []
        if merged.count >= 3 {
            for i in 1..<(merged.count - 1) {
                let a = merged[i - 1], b = merged[i], c = merged[i + 1]
                if b.high > a.high && b.high > c.high && b.low > a.low && b.low > c.low {
                    fs.append(ChanFractal(index: i, ts: b.ts, price: b.high, isTop: true))
                } else if b.low < a.low && b.low < c.low && b.high < a.high && b.high < c.high {
                    fs.append(ChanFractal(index: i, ts: b.ts, price: b.low, isTop: false))
                }
            }
        }
        // 笔：交替分型 + 至少 4 根合并 K 线间距
        var pens: [ChanPen] = []
        var last: ChanFractal?
        for f in fs {
            guard let l = last else { last = f; continue }
            if f.isTop == l.isTop {
                if (f.isTop && f.price > l.price) || (!f.isTop && f.price < l.price) { last = f }
                continue
            }
            if abs(f.index - l.index) >= 4 {
                let ok = (l.isTop && f.price < l.price) || (!l.isTop && f.price > l.price)
                if ok {
                    pens.append(ChanPen(startTs: l.ts, endTs: f.ts, startPrice: l.price, endPrice: f.price, isUp: !l.isTop))
                    last = f
                }
            }
        }
        // 中枢：连续三笔重叠区间，取最近一组
        var zs: ChanZhongshu?
        if pens.count >= 3 {
            for i in 0...(pens.count - 3) {
                let trio = pens[i..<(i + 3)]
                let low = trio.map { min($0.startPrice, $0.endPrice) }.max() ?? 0
                let high = trio.map { max($0.startPrice, $0.endPrice) }.min() ?? 0
                if low < high {
                    zs = ChanZhongshu(low: low, high: high, startTs: pens[i].startTs, endTs: pens[i + 2].endTs)
                }
            }
        }
        // 简化线段：最近 3/5/7 笔首尾同向且前三笔有重叠
        var seg: ChanSegment?
        for k in [3, 5, 7] where pens.count >= k {
            let group = Array(pens.suffix(k))
            guard let first = group.first, let last = group.last, first.isUp == last.isUp else { continue }
            let first3 = Array(group.prefix(3))
            let low = first3.map { min($0.startPrice, $0.endPrice) }.max() ?? 0
            let high = first3.map { max($0.startPrice, $0.endPrice) }.min() ?? 0
            if low < high {
                seg = ChanSegment(startTs: first.startTs, endTs: last.endTs, startPrice: first.startPrice, endPrice: last.endPrice, isUp: first.isUp, pens: k)
                break
            }
        }
        // MACD（基于原始 15m 收盘）
        let hist = macdHist(bars.map { $0.close })
        func penArea(_ p: ChanPen) -> Double {
            guard let si = bars.firstIndex(where: { $0.ts == p.startTs }), let ei = bars.firstIndex(where: { $0.ts == p.endTs }), si < ei else { return 0 }
            var sum = 0.0
            for i in si...ei where i < hist.count { sum += abs(hist[i]) }
            return sum
        }
        let downPens = pens.filter { !$0.isUp }
        let upPens = pens.filter { $0.isUp }
        var divergence = "—"
        if downPens.count >= 2 {
            let a = downPens[downPens.count - 2], b = downPens[downPens.count - 1]
            if b.endPrice <= a.endPrice && penArea(b) < penArea(a) * 0.9 { divergence = "底背驰" }
        }
        if divergence == "—", upPens.count >= 2 {
            let a = upPens[upPens.count - 2], b = upPens[upPens.count - 1]
            if b.endPrice >= a.endPrice && penArea(b) < penArea(a) * 0.9 { divergence = "顶背驰" }
        }
        // OBV（能量潮）：独立量价确认，不改变缠论笔/中枢/买点判定
        var obv = [Double](repeating: 0, count: bars.count)
        var cum = 0.0
        for i in bars.indices {
            if i > 0 {
                if bars[i].close > bars[i - 1].close { cum += bars[i].volume }
                else if bars[i].close < bars[i - 1].close { cum -= bars[i].volume }
            }
            obv[i] = cum
        }
        func obvAt(_ ts: Int) -> Double? {
            guard let idx = bars.firstIndex(where: { $0.ts == ts }) else { return nil }
            return obv[idx]
        }
        var obvDivergence = "—"
        if downPens.count >= 2 {
            let a = downPens[downPens.count - 2], b = downPens[downPens.count - 1]
            if let oa = obvAt(a.endTs), let ob = obvAt(b.endTs), b.endPrice < a.endPrice, ob > oa {
                obvDivergence = "底背离"
            }
        }
        if obvDivergence == "—", upPens.count >= 2 {
            let a = upPens[upPens.count - 2], b = upPens[upPens.count - 1]
            if let oa = obvAt(a.endTs), let ob = obvAt(b.endTs), b.endPrice > a.endPrice, ob < oa {
                obvDivergence = "顶背离"
            }
        }
        // SMC：OB 订单块 + FVG 公允价值缺口（独立结构，不改变缠论买点/过滤）
        func atr14(_ bars: [ChanBar]) -> [Double] {
            var tr = [Double](repeating: 0, count: bars.count)
            for i in bars.indices {
                let h = bars[i].high, l = bars[i].low
                if i == 0 { tr[i] = h - l }
                else {
                    let pc = bars[i - 1].close
                    tr[i] = max(h - l, max(abs(h - pc), abs(l - pc)))
                }
            }
            var out = [Double](repeating: 0, count: bars.count)
            var sum = 0.0
            for i in bars.indices {
                sum += tr[i]
                if i >= 14 { sum -= tr[i - 14] }
                out[i] = sum / Double(min(i + 1, 14))
            }
            return out
        }
        let atr = atr14(bars)
        // FVG：三根 K 线中第 1 根与第 3 根之间的缺口；保留最新未回补，其次最新已回补
        var lastBullFVG: SMCZone?
        var lastBearFVG: SMCZone?
        var lastBullFVGAny: SMCZone?
        var lastBearFVGAny: SMCZone?
        let scanStart = max(2, bars.count - 160)
        if bars.count > 2 {
            for i in scanStart..<bars.count {
                let a = bars[i - 2], c = bars[i]
                let gapUp = c.low > a.high
                let gapDown = c.high < a.low
                if gapUp {
                    let gap = c.low - a.high
                    if gap > atr[i] * 0.18 {
                        let mitigated = i + 1 < bars.count && bars[(i + 1)...].contains { $0.low <= a.high }
                        let z = SMCZone(kind: "bullFVG", low: a.high, high: c.low, startTs: a.ts, mitigated: mitigated)
                        lastBullFVGAny = z
                        if !mitigated { lastBullFVG = z }
                    }
                } else if gapDown {
                    let gap = a.low - c.high
                    if gap > atr[i] * 0.18 {
                        let mitigated = i + 1 < bars.count && bars[(i + 1)...].contains { $0.high >= a.low }
                        let z = SMCZone(kind: "bearFVG", low: c.high, high: a.low, startTs: a.ts, mitigated: mitigated)
                        lastBearFVGAny = z
                        if !mitigated { lastBearFVG = z }
                    }
                }
            }
        }
        let fvgZones: [SMCZone] = [lastBullFVG ?? lastBullFVGAny, lastBearFVG ?? lastBearFVGAny].compactMap { $0 }
        // OB：突破结构前最后一根反向 K 线；保留最新未回补，其次最新
        var lastBullOB: SMCZone?
        var lastBearOB: SMCZone?
        var lastBullOBAny: SMCZone?
        var lastBearOBAny: SMCZone?
        var swingHigh: (idx: Int, price: Double)?
        var swingLow: (idx: Int, price: Double)?
        for i in 3..<bars.count {
            let p = i - 2
            if bars[p].high > bars[p - 1].high && bars[p].high > bars[p + 1].high { swingHigh = (p, bars[p].high) }
            if bars[p].low < bars[p - 1].low && bars[p].low < bars[p + 1].low { swingLow = (p, bars[p].low) }
            if let sh = swingHigh, i > sh.idx + 1, bars[i].close > sh.price {
                if let obIdx = (sh.idx..<i).reversed().first(where: { bars[$0].close < bars[$0].open }) {
                    let zLow = bars[obIdx].low, zHigh = bars[obIdx].high
                    let mitigated = i + 1 < bars.count && bars[(i + 1)...].contains { $0.low <= zLow }
                    let z = SMCZone(kind: "bullOB", low: zLow, high: zHigh, startTs: bars[obIdx].ts, mitigated: mitigated)
                    lastBullOBAny = z
                    if !mitigated { lastBullOB = z }
                }
                swingHigh = nil
            }
            if let sl = swingLow, i > sl.idx + 1, bars[i].close < sl.price {
                if let obIdx = (sl.idx..<i).reversed().first(where: { bars[$0].close > bars[$0].open }) {
                    let zLow = bars[obIdx].low, zHigh = bars[obIdx].high
                    let mitigated = i + 1 < bars.count && bars[(i + 1)...].contains { $0.high >= zHigh }
                    let z = SMCZone(kind: "bearOB", low: zLow, high: zHigh, startTs: bars[obIdx].ts, mitigated: mitigated)
                    lastBearOBAny = z
                    if !mitigated { lastBearOB = z }
                }
                swingLow = nil
            }
        }
        let obZones: [SMCZone] = [lastBullOB ?? lastBullOBAny, lastBearOB ?? lastBearOBAny].compactMap { $0 }
        // 买卖点（粗粒度，仅候选；不自动下单）
        var buyPoint = "—"
        if let z = zs, let lastBar = bars.last, lastBar.close > z.high, let lastPen = pens.last, !lastPen.isUp, lastPen.endPrice > z.high {
            buyPoint = "三买候选"
        } else if divergence == "底背驰", pens.last?.isUp == false {
            buyPoint = "一买候选"
        } else if downPens.count >= 2, pens.last?.isUp == false {
            let a = downPens[downPens.count - 2], b = downPens[downPens.count - 1]
            if b.endPrice > a.endPrice && b.endPrice > 0 { buyPoint = "二买候选" }
        }
        let lastF = fs.last.map { $0.isTop ? "顶分型" : "底分型" } ?? "—"
        let trend: String
        if let lastPen = pens.last, let prev = pens.dropLast().last {
            if lastPen.isUp && lastPen.endPrice > prev.endPrice { trend = "向上笔" }
            else if !lastPen.isUp && lastPen.endPrice < prev.endPrice { trend = "向下笔" }
            else { trend = "盘整" }
        } else { trend = "—" }
        let filtered = (divergence == "底背驰" && pens.last?.isUp == false) || fs.last?.isTop == false || buyPoint != "—"
        return ChanResult(sym: sym, bars: bars, fractals: fs, pens: pens, zhongshu: zs, segment: seg, lastFractal: lastF, trend: trend, divergence: divergence, obvDivergence: obvDivergence, obZones: obZones, fvgZones: fvgZones, buyPoint: buyPoint, filterPass: filtered, updated: bars.last?.ts ?? 0)
    }

    private func merge(_ inBars: [ChanBar]) -> [ChanBar] {
        var out: [ChanBar] = []
        var dir = 1
        for k in inBars {
            guard var last = out.last else { out.append(k); continue }
            let include = (k.high <= last.high && k.low >= last.low) || (k.high >= last.high && k.low <= last.low)
            if include {
                let high = dir > 0 ? max(k.high, last.high) : min(k.high, last.high)
                let low = dir > 0 ? max(k.low, last.low) : min(k.low, last.low)
                last.high = high; last.low = low; last.close = k.close; last.ts = k.ts
                out[out.count - 1] = last
            } else {
                dir = k.high > last.high ? 1 : -1
                out.append(k)
            }
        }
        return out
    }

    private func macdHist(_ closes: [Double]) -> [Double] {
        guard !closes.isEmpty else { return [] }
        func ema(_ vals: [Double], _ n: Int) -> [Double] {
            var out: [Double] = []
            let k = 2.0 / Double(n + 1)
            var prev = vals[0]
            for (i, v) in vals.enumerated() {
                prev = i == 0 ? v : v * k + prev * (1 - k)
                out.append(prev)
            }
            return out
        }
        let e12 = ema(closes, 12), e26 = ema(closes, 26)
        let dif = zip(e12, e26).map { $0 - $1 }
        let dea = ema(dif, 9)
        return zip(dif, dea).map { ($0 - $1) * 2 }
    }
}

final class ChanChartView: NSView {
    var result: ChanResult? { didSet { clampPan(); needsDisplay = true } }
    var onChange: (() -> Void)?
    private var en: Bool { Localization.language == "en" }
    private(set) var visibleCount = 90
    private var panBars = 0
    private var lastDragX: CGFloat = 0

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    private func barSeconds() -> Double {
        guard let r = result, r.bars.count > 1 else { return 900 }
        return Double(max(1, r.bars[1].ts - r.bars[0].ts))
    }
    private func clampPan() {
        guard let r = result else { panBars = 0; return }
        let count = max(20, min(r.bars.count, visibleCount))
        panBars = max(0, min(max(0, r.bars.count - count), panBars))
    }
    private func applyVisible(_ n: Int) {
        guard let r = result else { return }
        visibleCount = max(20, min(max(20, min(240, r.bars.count)), n))
        clampPan()
        needsDisplay = true
        onChange?()
    }
    func zoomIn() { applyVisible(Int(Double(visibleCount) * 0.72)) }
    func zoomOut() { applyVisible(Int(Double(visibleCount) * 1.38)) }
    func resetZoom() {
        visibleCount = 90
        panBars = 0
        clampPan()
        needsDisplay = true
        onChange?()
    }
    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 { resetZoom(); return }
        lastDragX = event.locationInWindow.x
    }
    override func mouseDragged(with event: NSEvent) {
        let dx = event.locationInWindow.x - lastDragX
        lastDragX = event.locationInWindow.x
        guard let r = result else { return }
        let count = max(20, min(r.bars.count, visibleCount))
        let step = (bounds.width - 16) / CGFloat(max(1, count - 1))
        panBars += Int(dx / max(1, step))
        clampPan()
        needsDisplay = true
        onChange?()
    }
    override func scrollWheel(with event: NSEvent) {
        guard result != nil else { return }
        if abs(event.scrollingDeltaX) > abs(event.scrollingDeltaY), abs(event.scrollingDeltaX) > 0.5 {
            let count = max(20, min(result?.bars.count ?? 90, visibleCount))
            let step = (bounds.width - 16) / CGFloat(max(1, count - 1))
            panBars -= Int(event.scrollingDeltaX / max(1, step))
            clampPan(); needsDisplay = true; onChange?()
        } else if abs(event.scrollingDeltaY) > 0.01 {
            let f = event.scrollingDeltaY > 0 ? 0.86 : 1.16
            applyVisible(Int(Double(visibleCount) * f))
        }
    }
    override func magnify(with event: NSEvent) {
        let f = max(0.5, 1 - Double(event.magnification))
        applyVisible(Int(Double(visibleCount) * f))
    }

    private func drawLabel(_ text: String, at p: NSPoint, color: NSColor) {
        guard !text.isEmpty else { return }
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 7.5, weight: .semibold), .foregroundColor: color]
        let size = (text as NSString).size(withAttributes: attrs)
        var x = max(2, min(bounds.width - size.width - 4, p.x))
        var y = max(2, min(bounds.height - size.height - 4, p.y))
        x = min(x, bounds.width - size.width - 4)
        y = min(y, bounds.height - size.height - 4)
        let r = NSRect(x: x - 2, y: y - 1, width: size.width + 4, height: size.height + 2)
        NSColor(calibratedWhite: 0.06, alpha: 0.72).setFill()
        NSBezierPath(roundedRect: r, xRadius: 2.5, yRadius: 2.5).fill()
        (text as NSString).draw(at: NSPoint(x: x, y: y), withAttributes: attrs)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard let r = result, r.bars.count > 2 else { return }
        let w = bounds.width, h = bounds.height
        let pad: CGFloat = 8
        let count = max(20, min(r.bars.count, visibleCount))
        clampPan()
        let end = r.bars.count - panBars
        let start = max(0, end - count)
        let bars = Array(r.bars[start..<end])
        let secs = max(1.0, barSeconds())
        guard let lo = bars.map({ $0.low }).min(), let hi = bars.map({ $0.high }).max(), hi > lo else { return }
        let ch = h - pad * 2
        func y(_ p: Double) -> CGFloat { pad + CGFloat((p - lo) / (hi - lo)) * ch }
        let step = (w - pad * 2) / CGFloat(max(1, bars.count - 1))
        func x(_ ts: Int) -> CGFloat {
            let t0 = bars.first!.ts
            let idx = CGFloat(Double(ts - t0) / secs)
            return pad + max(0, min(CGFloat(bars.count - 1), idx)) * step
        }
        NSColor.white.withAlphaComponent(0.06).setStroke()
        for i in 0..<4 {
            let yy = pad + ch * CGFloat(i) / 3
            let p = NSBezierPath(); p.move(to: NSPoint(x: pad, y: yy)); p.line(to: NSPoint(x: w - pad, y: yy)); p.stroke()
        }
        // K 线：让结构更像真实盘面
        let bodyW = max(1.4, min(5.0, step * 0.62))
        for (i, b) in bars.enumerated() {
            let cx = pad + CGFloat(i) * step
            let up = b.close >= b.open
            let color = (up ? Daisy.success : Daisy.danger).withAlphaComponent(0.82)
            color.setStroke()
            let wick = NSBezierPath()
            wick.move(to: NSPoint(x: cx, y: y(b.high)))
            wick.line(to: NSPoint(x: cx, y: y(b.low)))
            wick.lineWidth = 0.8; wick.stroke()
            let top = max(y(b.open), y(b.close))
            let bot = min(y(b.open), y(b.close))
            let body = NSRect(x: cx - bodyW / 2, y: bot, width: bodyW, height: max(1.2, top - bot))
            color.setFill()
            NSBezierPath(rect: body).fill()
        }
        // 线段（简化）：较粗的半透明线
        if let seg = r.segment {
            let a = NSPoint(x: x(seg.startTs), y: y(seg.startPrice))
            let b = NSPoint(x: x(seg.endTs), y: y(seg.endPrice))
            let p = NSBezierPath(); p.move(to: a); p.line(to: b)
            (seg.isUp ? Daisy.success : Daisy.danger).withAlphaComponent(0.28).setStroke()
            p.lineWidth = 5; p.stroke()
            drawLabel(en ? "Segment (\(seg.isUp ? "up" : "down"))" : "线段（\(seg.isUp ? "向上" : "向下")）", at: NSPoint(x: 6, y: 5), color: Daisy.accent)
        }
        // 中枢
        if let z = r.zhongshu {
            let x1 = x(z.startTs), x2 = x(z.endTs)
            let rect = NSRect(x: min(x1, x2), y: y(z.high), width: max(8, abs(x2 - x1)), height: max(2, y(z.low) - y(z.high)))
            Daisy.accent.withAlphaComponent(0.14).setFill(); NSBezierPath(rect: rect).fill()
            Daisy.accent.withAlphaComponent(0.45).setStroke(); let bp = NSBezierPath(rect: rect); bp.lineWidth = 1; bp.stroke()
            drawLabel(en ? "Zhongshu" : "中枢", at: NSPoint(x: rect.minX + 3, y: rect.maxY + 3), color: Daisy.accent)
        }
        // 笔
        for (i, p) in r.pens.enumerated() {
            let a = NSPoint(x: x(p.startTs), y: y(p.startPrice))
            let b = NSPoint(x: x(p.endTs), y: y(p.endPrice))
            let path = NSBezierPath(); path.move(to: a); path.line(to: b)
            (p.isUp ? Daisy.success : Daisy.danger).withAlphaComponent(0.9).setStroke()
            path.lineWidth = 1.4; path.stroke()
            // 只给最后两笔标注名字 + 含义，避免图太乱
            if i == r.pens.count - 1 {
                let mx = (a.x + b.x) / 2, my = (a.y + b.y) / 2
                let text = en ? (p.isUp ? "Up pen" : "Down pen") : (p.isUp ? "向上笔" : "向下笔")
                drawLabel(text, at: NSPoint(x: mx - 22, y: p.isUp ? my + 12 : my - 20), color: p.isUp ? Daisy.success : Daisy.danger)
            }
        }
        // SMC 区域：OB 订单块 + FVG 缺口（画在 K 线下方，不改变缠论/买点）
        for z in (r.obZones + r.fvgZones) {
            let x1 = x(z.startTs), x2 = x(bars.last!.ts)
            let rect = NSRect(x: min(x1, x2), y: y(z.low), width: max(6, abs(x2 - x1)), height: max(2, y(z.high) - y(z.low)))
            let isBull = z.kind.hasPrefix("bull")
            let col = isBull ? Daisy.success : Daisy.danger
            let isFVG = z.kind.hasSuffix("FVG")
            col.withAlphaComponent(isFVG ? 0.10 : 0.17).setFill(); NSBezierPath(rect: rect).fill()
            col.withAlphaComponent(isFVG ? 0.55 : 0.75).setStroke()
            let bp = NSBezierPath(rect: rect); bp.lineWidth = isFVG ? 0.8 : 1.1
            if isFVG { bp.setLineDash([3, 2], count: 2, phase: 0) }
            bp.stroke()
            let base: String
            if z.kind == "bullOB" { base = en ? "Bull OB" : "看涨 OB" }
            else if z.kind == "bearOB" { base = en ? "Bear OB" : "看跌 OB" }
            else if z.kind == "bullFVG" { base = en ? "Bull FVG" : "看涨 FVG" }
            else { base = en ? "Bear FVG" : "看跌 FVG" }
            drawLabel(base + (z.mitigated ? (en ? " · filled" : " · 已回补") : ""), at: NSPoint(x: rect.minX + 3, y: rect.maxY + 2), color: col)
        }
        // 买点
        if let last = bars.last, r.buyPoint != "—" {
            let pt = NSPoint(x: x(last.ts), y: y(last.low))
            Daisy.accent.setFill(); NSBezierPath(ovalIn: NSRect(x: pt.x - 3, y: pt.y - 3, width: 6, height: 6)).fill()
            let name: String
            if r.buyPoint.contains("一买") { name = en ? "Buy 1" : "一买" }
            else if r.buyPoint.contains("二买") { name = en ? "Buy 2" : "二买" }
            else { name = en ? "Buy 3" : "三买" }
            drawLabel(name, at: NSPoint(x: pt.x - 70, y: pt.y - 16), color: Daisy.accent)
        }
    }
}

final class ChanView: NSView {
    var onOpenTrade: (() -> Void)?
    var currentSymbol: String { selected }
    var currentInterval: String { engine.interval }
    private let en = Localization.language == "en"
    private let engine = ChanEngine.shared
    private var selected = "BTCUSDT"
    private var buttons: [NSButton] = []
    private let titleLabel = NSTextField(labelWithString: "")
    private let subtitleLabel = NSTextField(labelWithString: "")
    private let chart = ChanChartView()
    private var tf: DaisySegmentedControl!
    private let info = NSTextField(wrappingLabelWithString: "")
    private let note = NSTextField(wrappingLabelWithString: "")
    private let zoomLabel = NSTextField(labelWithString: "")
    private var zOut: NSButton?
    private var zIn: NSButton?
    private var zReset: NSButton?
    override var isFlipped: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.11).cgColor
        titleLabel.stringValue = en ? "Chan Structure · v1" : "缠论结构 · Chan v1"
        titleLabel.font = NSFont.systemFont(ofSize: 13, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.frame = NSRect(x: 2, y: 0, width: 240, height: 20)
        addSubview(titleLabel)
        let tradeBtn = NSButton(title: en ? "Trade" : "看盘", target: self, action: #selector(openTradeClicked))
        tradeBtn.isBordered = false; tradeBtn.focusRingType = .none; tradeBtn.wantsLayer = true
        tradeBtn.layer?.cornerRadius = 5; tradeBtn.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.07).cgColor
        tradeBtn.layer?.borderWidth = 0.6; tradeBtn.layer?.borderColor = NSColor.white.withAlphaComponent(0.10).cgColor
        tradeBtn.attributedTitle = NSAttributedString(string: en ? "Trade" : "看盘", attributes: [.font: NSFont.systemFont(ofSize: 9.2, weight: .semibold), .foregroundColor: NSColor.white.withAlphaComponent(0.82)])
        tradeBtn.toolTip = en ? "Open NotchTrade" : "打开 NotchTrade 看盘终端"
        tradeBtn.frame = NSRect(x: 250, y: 0, width: 74, height: 20)
        addSubview(tradeBtn)
        func zoomBtn(_ title: String, _ tip: String, _ action: Selector, _ x: CGFloat) -> NSButton {
            let b = NSButton(title: title, target: self, action: action)
            b.isBordered = false; b.focusRingType = .none; b.wantsLayer = true
            b.layer?.cornerRadius = 5; b.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.07).cgColor
            b.layer?.borderWidth = 0.6; b.layer?.borderColor = NSColor.white.withAlphaComponent(0.10).cgColor
            b.attributedTitle = NSAttributedString(string: title, attributes: [.font: NSFont.systemFont(ofSize: 11, weight: .semibold), .foregroundColor: NSColor.white.withAlphaComponent(0.8)])
            b.toolTip = tip
            b.frame = NSRect(x: x, y: 0, width: 22, height: 20)
            addSubview(b)
            return b
        }
        zOut = zoomBtn("−", en ? "Zoom out K-line" : "缩小 K 线", #selector(zoomOutClicked), 330)
        zIn = zoomBtn("+", en ? "Zoom in K-line" : "放大 K 线", #selector(zoomInClicked), 354)
        zReset = zoomBtn("⟲", en ? "Reset chart view" : "复位图表", #selector(zoomResetClicked), 378)
        zoomLabel.font = NSFont.systemFont(ofSize: 8.0, weight: .regular)
        zoomLabel.textColor = NSColor.white.withAlphaComponent(0.40)
        zoomLabel.alignment = .right
        zoomLabel.frame = NSRect(x: 216, y: 64, width: 188, height: 14)
        addSubview(zoomLabel)
        subtitleLabel.stringValue = en ? "Multi-timeframe · fractals · pens · zhongshu · divergence · experimental algorithm, no orders" : "多周期 · 分型 · 笔 · 中枢 · 背驰 · 实验算法，只做结构/提醒，不下单"
        subtitleLabel.font = NSFont.systemFont(ofSize: 8.4, weight: .regular)
        subtitleLabel.textColor = NSColor.white.withAlphaComponent(0.42)
        subtitleLabel.frame = NSRect(x: 2, y: 22, width: 404, height: 12)
        addSubview(subtitleLabel)
        tf = DaisySegmentedControl(labels: engine.intervals, trackingMode: .selectOne, target: self, action: #selector(tfChanged))
        tf.frame = NSRect(x: 0, y: 38, width: 406, height: 22)
        tf.selectedSegment = 2
        tf.font = NSFont.systemFont(ofSize: 8.6, weight: .semibold)
        tf.controlSize = .small
        addSubview(tf)
        for (i, sym) in engine.syms.enumerated() {
            let disp = sym == "PAXGUSDT" ? "黄金" : String(sym.dropLast(4))
            let b = NSButton(title: disp, target: self, action: #selector(symClicked(_:)))
            b.tag = i; b.isBordered = false; b.focusRingType = .none; b.wantsLayer = true
            b.layer?.cornerRadius = 5; b.layer?.borderWidth = 0.7
            b.frame = NSRect(x: 2 + CGFloat(i) * 42, y: 63, width: 38, height: 18)
            b.attributedTitle = NSAttributedString(string: disp, attributes: [.font: NSFont.systemFont(ofSize: 8.2, weight: .semibold), .foregroundColor: NSColor.white])
            addSubview(b); buttons.append(b)
        }
        chart.frame = NSRect(x: 0, y: 84, width: 406, height: 184)
        chart.onChange = { [weak self] in self?.updateZoomLabel() }
        addSubview(chart)
        info.font = NSFont.systemFont(ofSize: 9.4, weight: .medium)
        info.textColor = NSColor.white.withAlphaComponent(0.76)
        info.maximumNumberOfLines = 4
        info.font = NSFont.systemFont(ofSize: 9.0, weight: .medium)
        info.frame = NSRect(x: 2, y: 270, width: 402, height: 62)
        addSubview(info)
        note.font = NSFont.systemFont(ofSize: 8.2, weight: .regular)
        note.textColor = NSColor.white.withAlphaComponent(0.40)
        note.maximumNumberOfLines = 7
        note.frame = NSRect(x: 2, y: 338, width: 402, height: 60)
        addSubview(note)
        note.stringValue = en
            ? "Up pen: bottom fractal→top; Down pen: top→bottom; ≥4 merged bars.\nSegment (simplified): recent 3/5/7 pens, same direction, first three overlap.\nZhongshu: 3 overlapping pens. Divergence: new extreme, smaller MACD area.\nSMC: OB = last opposite candle before a structure break (bull OB = last bearish candle, bear OB = last bullish candle); FVG = gap between candle 1 and candle 3 of a 3-candle sequence; does not change Chan buy points.\nBuy 1 = bottom divergence; Buy 2 = higher low; Buy 3 = breakout pullback above zhongshu. Scroll zoom / drag pan / double-click reset. Chan-v1 experimental; no orders."
            : "向上笔：底分型→顶分型；向下笔：顶分型→底分型；至少 4 根合并 K 线。\n线段（简化）：最近 3/5/7 笔首尾同向、前三笔重叠；非标准特征序列。\n中枢：三笔重叠区间。背驰：价格新低/新高但 MACD 面积缩小。\nSMC：OB 订单块=突破结构前最后一根反向 K 线（看涨 OB 为最后阴线，看跌 OB 为最后阳线）；FVG 公允价值缺口=三根 K 线中第 1 根与第 3 根之间的缺口；不改变缠论买点。\n一买=底背驰；二买=回踩不破前低；三买=突破中枢后回踩不破上沿。滚轮缩放 / 拖动平移 / 双击复位。Chan-v1 实验算法；不自动下单。"
        engine.onUpdate = { [weak self] in self?.reload() }
        reload()
    }
    required init?(coder: NSCoder) { fatalError() }
    @objc private func openTradeClicked() { onOpenTrade?() }
    @objc private func zoomInClicked() { chart.zoomIn() }
    @objc private func zoomOutClicked() { chart.zoomOut() }
    @objc private func zoomResetClicked() { chart.resetZoom() }
    private func updateZoomLabel() {
        zoomLabel.stringValue = en ? "\(chart.visibleCount) bars · scroll / drag" : "\(chart.visibleCount) 根 · 滚轮缩放 / 拖动"
    }
    @objc private func tfChanged() {
        let i = max(0, min(engine.intervals.count - 1, tf.selectedSegment))
        engine.setInterval(engine.intervals[i])
        chart.resetZoom()
        reload()
    }
    @objc private func symClicked(_ sender: NSButton) {
        let i = max(0, min(engine.syms.count - 1, sender.tag))
        selected = engine.syms[i]
        chart.resetZoom()
        reload()
    }
    func reload() {
        if let idx = engine.intervals.firstIndex(of: engine.interval) {
            tf?.selectedSegment = idx
            tf?.needsDisplay = true
        }
        updateZoomLabel()
        for (i, b) in buttons.enumerated() {
            let on = engine.syms[i] == selected
            b.layer?.backgroundColor = on ? Daisy.primary.withAlphaComponent(0.35).cgColor : NSColor.white.withAlphaComponent(0.06).cgColor
            b.layer?.borderColor = on ? Daisy.primary.withAlphaComponent(0.7).cgColor : NSColor.white.withAlphaComponent(0.10).cgColor
        }
        guard let r = engine.latest(selected) else {
            info.stringValue = en ? "Loading \(engine.interval) structure…" : "正在加载 \(engine.interval) 结构…"
            chart.result = nil; return
        }
        chart.result = r
        let sym = selected == "PAXGUSDT" ? "黄金" : String(selected.dropLast(4))
        let z = r.zhongshu.map { String(format: "%.4g–%.4g", $0.low, $0.high) } ?? "—"
        let segText = r.segment.map { en ? "segment \($0.isUp ? "up" : "down") (simplified, \($0.pens) pens)" : "线段 \($0.isUp ? "向上" : "向下")（简化，\($0.pens)笔）" } ?? (en ? "no confirmed segment" : "暂无确认线段")
        func smcLabel(_ z: SMCZone) -> String {
            let name: String
            switch z.kind {
            case "bullOB": name = en ? "Bull OB" : "看涨OB"
            case "bearOB": name = en ? "Bear OB" : "看跌OB"
            case "bullFVG": name = en ? "Bull FVG" : "看涨FVG"
            default: name = en ? "Bear FVG" : "看跌FVG"
            }
            return name + String(format: " %.4g–%.4g", z.low, z.high) + (z.mitigated ? (en ? " (filled)" : "（已回补）") : "")
        }
        let smcZones = (r.obZones + r.fvgZones).sorted { $0.startTs > $1.startTs }
        let smcParts = smcZones.prefix(2).map { smcLabel($0) }
        let smcText = smcParts.isEmpty ? "—" : smcParts.joined(separator: " · ") + (smcZones.count > 2 ? (en ? " +\(smcZones.count - 2)" : " +其他\(smcZones.count - 2)") : "")
        let eq = R1PaperEngine.shared
        let a0 = eq.events.count
        let a1 = eq.events.filter { $0.chanPassed == true }.count
        info.stringValue = en
            ? "\(sym) \(engine.interval) · \(r.trend) · \(segText) · last fractal \(r.lastFractal)\nzhongshu \(z) · divergence \(r.divergence) · buy \(r.buyPoint)\nSMC: \(smcText)\nR1 A0: \(a0) signals · A1 (Chan filter): \(a1) passed · alert only, paper"
            : "\(sym) \(engine.interval) · \(r.trend) · \(segText) · 最新分型 \(r.lastFractal)\n中枢 \(z) · 背驰 \(r.divergence) · 买点 \(r.buyPoint)\nSMC：\(smcText)\nR1 A0：\(a0) 笔 · A1（缠论过滤）：\(a1) 笔通过 · 只提醒，纸面"
    }
}

// MARK: - R1 纸面跟踪（规则与 research/alerts/r1_forward.py 对齐；只纸面，不下单）
struct R1Event: Codable {
    let sym: String
    let signalTs: Int
    let entryTs: Int
    let entry: Double
    let ret15: Double
    let exitTs: Int
    var exit: Double?
    var net: Double?
    var mae: Double?
    var status: String
    var chanPassed: Bool? = nil
}

final class R1PaperEngine {
    static let shared = R1PaperEngine()
    let syms = ["BTCUSDT", "ETHUSDT", "SOLUSDT", "BNBUSDT", "XRPUSDT", "PAXGUSDT"]
    let shortNames = ["BTC": "BTC", "ETH": "ETH", "SOL": "SOL", "BNB": "BNB", "XRP": "XRP", "黄金": "黄金"]
    let fee = 0.0005
    let hold = 120
    var onUpdate: (() -> Void)?
    var onSignal: ((R1Event) -> Void)?
    var events: [R1Event] = []
    var latest: [String: (ret15: Double, price: Double, ts: Int)] = [:]
    private var timer: Timer?
    private var busy = false
    private let key = "notchstats.r1Events"
    private let startKey = "notchstats.r1Start"
    private let levKey = "notchstats.r1Leverage"

    var leverage: Double {
        get { let v = UserDefaults.standard.double(forKey: levKey); return v > 0 ? v : 1 }
        set { UserDefaults.standard.set(newValue, forKey: levKey) }
    }
    private var startTS: Int {
        if let v = UserDefaults.standard.object(forKey: startKey) as? Int { return v }
        let now = Int(Date().timeIntervalSince1970)
        UserDefaults.standard.set(now, forKey: startKey)
        return now
    }
    private var dateKey: String { let df = DateFormatter(); df.locale = Locale(identifier: "en_US_POSIX"); df.dateFormat = "yyyy-MM-dd"; return df.string(from: Date()) }

    func start() {
        if timer != nil { return }
        load()
        fetch()
        let t = Timer(timeInterval: 10.0, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }
    func stop() { timer?.invalidate(); timer = nil }
    @objc private func tick() { fetch() }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key), let arr = try? JSONDecoder().decode([R1Event].self, from: data) {
            events = arr
        }
        syncForwardLedger()
    }
    private func save() {
        if let data = try? JSONEncoder().encode(events) { UserDefaults.standard.set(data, forKey: key) }
        syncForwardLedger()
    }

    /// 把研究前向事件同步到与 NotchTrade 共享的 r1-forward.json；不会覆盖纸面执行字段。
    private func syncForwardLedger() {
        let dir = NSHomeDirectory() + "/Library/Application Support/NotchStats"
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let url = URL(fileURLWithPath: dir + "/r1-forward.json")
        var byKey: [String: [String: Any]] = [:]
        if let data = try? Data(contentsOf: url), let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
            for d in arr { if let k = d["key"] as? String { byKey[k] = d } }
        }
        for ev in events {
            let key = "\(ev.sym)|\(ev.entryTs)"
            var d = byKey[key] ?? [:]
            d["key"] = key
            d["sym"] = ev.sym
            d["signalTs"] = ev.signalTs
            d["entryTs"] = ev.entryTs
            d["entry"] = ev.entry
            d["ret15"] = ev.ret15
            d["exitTs"] = ev.exitTs
            d["status"] = ev.status
            d["researchAvailable"] = true
            if let x = ev.exit { d["exit"] = x } else { d.removeValue(forKey: "exit") }
            if let x = ev.net { d["net"] = x } else { d.removeValue(forKey: "net") }
            if let x = ev.mae { d["mae"] = x } else { d.removeValue(forKey: "mae") }
            if let x = ev.chanPassed { d["chanPassed"] = x }
            byKey[key] = d
        }
        let merged = byKey.values.sorted { (($0["entryTs"] as? Int) ?? 0) < (($1["entryTs"] as? Int) ?? 0) }
        if let data = try? JSONSerialization.data(withJSONObject: Array(merged), options: [.prettyPrinted, .sortedKeys]) {
            try? data.write(to: url, options: .atomic)
        }
    }

    func fetch() {
        guard !busy else { return }
        busy = true
        let group = DispatchGroup()
        let lock = NSLock()
        var barsBySym: [String: [(ts: Int, open: Double, high: Double, low: Double, close: Double)]] = [:]
        for sym in syms {
            let urlString = "https://data-api.binance.vision/api/v3/klines?symbol=\(sym)&interval=1m&limit=720"
            guard let url = URL(string: urlString) else { continue }
            group.enter()
            var req = URLRequest(url: url)
            req.timeoutInterval = 15
            URLSession.shared.dataTask(with: req) { data, _, _ in
                defer { group.leave() }
                guard let data = data,
                      let raw = try? JSONSerialization.jsonObject(with: data) as? [[Any]] else { return }
                var bars: [(ts: Int, open: Double, high: Double, low: Double, close: Double)] = []
                for k in raw {
                    guard k.count >= 5,
                          let ts = (k[0] as? NSNumber)?.intValue,
                          let o = (k[1] as? NSString)?.doubleValue,
                          let h = (k[2] as? NSString)?.doubleValue,
                          let l = (k[3] as? NSString)?.doubleValue,
                          let c = (k[4] as? NSString)?.doubleValue else { continue }
                    bars.append((ts / 1000, o, h, l, c))
                }
                if !bars.isEmpty {
                    lock.lock(); barsBySym[sym] = bars; lock.unlock()
                }
            }.resume()
        }
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.busy = false
            var newSignals: [R1Event] = []
            let now = Int(Date().timeIntervalSince1970)
            for sym in self.syms {
                guard let bars = barsBySym[sym], bars.count > 16 else { continue }
                newSignals.append(contentsOf: self.process(sym: sym, bars: bars, now: now))
            }
            self.save()
            self.onUpdate?()
            for ev in newSignals { self.onSignal?(ev) }
        }
    }

    private func process(sym: String, bars: [(ts: Int, open: Double, high: Double, low: Double, close: Double)], now: Int) -> [R1Event] {
        var created: [R1Event] = []
        let byTs = Dictionary(uniqueKeysWithValues: bars.enumerated().map { ($1.ts, $0) })
        // 1) 补平已有 open 事件
        for idx in events.indices where events[idx].sym == sym && events[idx].status == "open" {
            if let k = byTs[events[idx].exitTs], k > 0, k < bars.count {
                let ex = bars[k].open
                let e = events[idx]
                events[idx].exit = ex
                events[idx].net = round((ex / e.entry - 1 - 2 * fee) * 1_000_000) / 1_000_000
                if let ei = byTs[e.entryTs], ei < k {
                    let lo = bars[ei..<k].map { $0.low }.min() ?? e.entry
                    events[idx].mae = round((lo / e.entry - 1) * 100_000) / 100_000
                }
                events[idx].status = "closed"
            }
        }
        // 2) 识别新信号（同币不重叠；信号在 15m 收盘，下一分钟开盘入场）
        let start = startTS
        var lastExitIdx = -1
        var i = 15
        while i < bars.count - 1 {
            if bars[i].ts < start - 15 * 60 { i += 1; continue }
            let ret15 = log(bars[i].close / bars[i - 15].close)
            if ret15 <= -0.03 && i >= lastExitIdx {
                let ei = i + 1
                let xi = ei + hold
                let entryTs = bars[ei].ts
                let exitTs = entryTs + hold * 60
                if entryTs < start { lastExitIdx = xi; i = xi; continue }
                let overlap = events.contains { ev in
                    guard ev.sym == sym else { return false }
                    let ox = ev.exitTs
                    return entryTs < ox && exitTs > ev.entryTs
                }
                let dup = events.contains { $0.sym == sym && $0.entryTs == entryTs }
                if !overlap && !dup {
                    var ev = R1Event(sym: sym, signalTs: bars[i].ts, entryTs: entryTs, entry: bars[ei].open, ret15: round(ret15 * 1000) / 1000, exitTs: exitTs, exit: nil, net: nil, mae: nil, status: "open", chanPassed: ChanEngine.shared.filterPass(sym))
                    if let k = byTs[exitTs], k > 0, k < bars.count {
                        ev.exit = bars[k].open
                        ev.net = round((ev.exit! / ev.entry - 1 - 2 * fee) * 1_000_000) / 1_000_000
                        if let eidx = byTs[entryTs], eidx < k {
                            let lo = bars[eidx..<k].map { $0.low }.min() ?? ev.entry
                            ev.mae = round((lo / ev.entry - 1) * 100_000) / 100_000
                        }
                        ev.status = "closed"
                    }
                    events.append(ev)
                    created.append(ev)
                }
                lastExitIdx = xi
                i = xi
                continue
            }
            i += 1
        }
        // latest
        if let last = bars.last {
            let i = bars.count - 1
            let ret15 = i >= 15 ? log(last.close / bars[i - 15].close) : 0
            latest[sym] = (ret15, last.close, last.ts)
        }
        return created
    }

    var accountStart: Double { 20 }
    var closedEvents: [R1Event] { events.filter { $0.status == "closed" }.sorted { $0.exitTs > $1.exitTs } }
    var openEvents: [R1Event] { events.filter { $0.status == "open" } }
    var eventDays: Int { Set(events.map { dayKey($0.entryTs) }).count }
    func dayKey(_ ts: Int) -> String { let df = DateFormatter(); df.locale = Locale(identifier: "en_US_POSIX"); df.dateFormat = "yyyy-MM-dd"; return df.string(from: Date(timeIntervalSince1970: TimeInterval(ts))) }
    func liqThreshold(_ l: Double) -> Double {
        switch l { case 2: return -0.488; case 5: return -0.189; default: return -0.988 }
    }
    func netFor(_ ev: R1Event, leverage l: Double) -> Double? {
        guard ev.status == "closed", let net = ev.net else { return nil }
        if l > 1, let mae = ev.mae, mae <= liqThreshold(l) { return -1 }
        return net * l
    }
    var accountEquity: Double {
        var eq = accountStart
        for ev in events {
            if let n = netFor(ev, leverage: leverage) { eq += accountStart / 5.0 * n }
        }
        return eq
    }
}

final class R1View: NSView {
    var onOpenTrade: (() -> Void)?
    private let engine = R1PaperEngine.shared
    private let en = Localization.language == "en"
    private let titleLabel = NSTextField(labelWithString: "")
    private let subtitleLabel = NSTextField(labelWithString: "")
    private let statusLabel = NSTextField(labelWithString: "")
    private let levLabel = NSTextField(labelWithString: "")
    private var levButtons: [NSButton] = []
    private var symLabels: [NSTextField] = []
    private var retLabels: [NSTextField] = []
    private var priceLabels: [NSTextField] = []
    private var stateLabels: [NSTextField] = []
    private let logText = NSTextView()
    private let scroll = NSScrollView()

    override var isFlipped: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = NSColor.white.withAlphaComponent(0.055).cgColor
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.white.withAlphaComponent(0.11).cgColor

        titleLabel.stringValue = en ? "R1 Paper" : "R1 纸面"
        titleLabel.font = NSFont.systemFont(ofSize: 13, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.frame = NSRect(x: 2, y: 0, width: 220, height: 20)
        addSubview(titleLabel)
        subtitleLabel.stringValue = en ? "6 assets · 15m −3% · next-minute open · 120min · paper, no orders" : "6 资产 · 15m −3% · 下一分钟开盘多 · 120min · 纸面，不下单"
        subtitleLabel.font = NSFont.systemFont(ofSize: 8.4, weight: .regular)
        subtitleLabel.textColor = NSColor.white.withAlphaComponent(0.42)
        subtitleLabel.frame = NSRect(x: 2, y: 22, width: 404, height: 12)
        addSubview(subtitleLabel)
        let tradeBtn = NSButton(title: en ? "Open Terminal" : "打开看盘", target: self, action: #selector(openTradeClicked))
        tradeBtn.isBordered = false; tradeBtn.focusRingType = .none; tradeBtn.wantsLayer = true
        tradeBtn.layer?.cornerRadius = 5; tradeBtn.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.07).cgColor
        tradeBtn.layer?.borderWidth = 0.6; tradeBtn.layer?.borderColor = NSColor.white.withAlphaComponent(0.10).cgColor
        tradeBtn.attributedTitle = NSAttributedString(string: en ? "Open Terminal" : "打开看盘", attributes: [.font: NSFont.systemFont(ofSize: 9.2, weight: .semibold), .foregroundColor: NSColor.white.withAlphaComponent(0.82)])
        tradeBtn.toolTip = en ? "Open NotchTrade" : "打开 NotchTrade 看盘终端"
        tradeBtn.frame = NSRect(x: 300, y: 0, width: 104, height: 20)
        addSubview(tradeBtn)
        statusLabel.font = NSFont.systemFont(ofSize: 10, weight: .semibold)
        statusLabel.textColor = Daisy.accent
        statusLabel.frame = NSRect(x: 2, y: 40, width: 250, height: 16)
        addSubview(statusLabel)
        levLabel.font = NSFont.systemFont(ofSize: 8.2, weight: .medium)
        levLabel.textColor = NSColor.white.withAlphaComponent(0.45)
        levLabel.alignment = .right
        levLabel.frame = NSRect(x: 250, y: 41, width: 86, height: 14)
        levLabel.stringValue = en ? "Leverage (paper)" : "合约杠杆（纸面）"
        addSubview(levLabel)
        for (i, l) in [1.0, 2.0, 5.0].enumerated() {
            let b = NSButton(title: "\(Int(l))x", target: self, action: #selector(levClicked(_:)))
            b.tag = i
            b.isBordered = false
            b.focusRingType = .none
            b.wantsLayer = true
            b.layer?.cornerRadius = 6
            b.layer?.borderWidth = 0.7
            b.frame = NSRect(x: 340 + CGFloat(i) * 22, y: 39, width: 20, height: 18)
            b.attributedTitle = NSAttributedString(string: "\(Int(l))x", attributes: [.font: NSFont.systemFont(ofSize: 8.2, weight: .bold), .foregroundColor: NSColor.white])
            addSubview(b)
            levButtons.append(b)
        }
        // coin rows
        for (i, sym) in engine.syms.enumerated() {
            let y = 66 + CGFloat(i) * 20
            let s = NSTextField(labelWithString: sym == "PAXGUSDT" ? "黄金" : String(sym.dropLast(4)))
            s.font = NSFont.monospacedDigitSystemFont(ofSize: 10.5, weight: .semibold)
            s.textColor = .white
            s.frame = NSRect(x: 4, y: y, width: 44, height: 16)
            addSubview(s); symLabels.append(s)
            let r = NSTextField(labelWithString: "—")
            r.font = NSFont.monospacedDigitSystemFont(ofSize: 10, weight: .medium)
            r.textColor = NSColor.white.withAlphaComponent(0.7)
            r.frame = NSRect(x: 68, y: y, width: 76, height: 16)
            addSubview(r); retLabels.append(r)
            let p = NSTextField(labelWithString: "—")
            p.font = NSFont.monospacedDigitSystemFont(ofSize: 10, weight: .regular)
            p.textColor = NSColor.white.withAlphaComponent(0.62)
            p.frame = NSRect(x: 150, y: y, width: 100, height: 16)
            addSubview(p); priceLabels.append(p)
            let st = NSTextField(labelWithString: "")
            st.font = NSFont.systemFont(ofSize: 9, weight: .medium)
            st.textColor = NSColor.white.withAlphaComponent(0.45)
            st.alignment = .right
            st.frame = NSRect(x: 268, y: y, width: 132, height: 16)
            addSubview(st); stateLabels.append(st)
        }
        let line = NSView(frame: NSRect(x: 0, y: 186, width: 406, height: 1))
        line.wantsLayer = true; line.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.08).cgColor
        addSubview(line)
        scroll.frame = NSRect(x: 0, y: 194, width: 406, height: 204)
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.borderType = .noBorder
        addSubview(scroll)
        logText.isEditable = false
        logText.isSelectable = true
        logText.drawsBackground = false
        logText.textContainerInset = NSSize(width: 0, height: 2)
        logText.frame = NSRect(x: 0, y: 0, width: 390, height: 200)
        scroll.documentView = logText
        reload()
    }
    required init?(coder: NSCoder) { fatalError() }

    @objc private func openTradeClicked() { onOpenTrade?() }
    @objc private func levClicked(_ sender: NSButton) {
        let vals = [1.0, 2.0, 5.0]
        engine.leverage = vals[max(0, min(2, sender.tag))]
        reload()
    }

    func reload() {
        let eq = engine.accountEquity
        let closed = engine.closedEvents.count
        let open = engine.openEvents.count
        statusLabel.stringValue = en
            ? "Forward: \(engine.events.count) signals · \(engine.eventDays) days · \(closed) closed · \(open) open · paper \(String(format: "$%.2f", eq))"
            : "前向：\(engine.events.count) 笔 · \(engine.eventDays) 事件日 · 已平 \(closed) · 持仓 \(open) · 纸面 \(String(format: "$%.2f", eq))"
        for (i, sym) in engine.syms.enumerated() where i < retLabels.count {
            if let l = engine.latest[sym] {
                let pct = l.ret15 * 100
                retLabels[i].stringValue = String(format: "%+.2f%%", pct)
                retLabels[i].textColor = pct <= -3 ? Daisy.accent : (pct >= 0 ? Daisy.success : NSColor.white.withAlphaComponent(0.7))
                priceLabels[i].stringValue = String(format: "$%.4g", l.price)
            } else {
                retLabels[i].stringValue = "—"
                priceLabels[i].stringValue = "—"
            }
            if let ev = engine.openEvents.first(where: { $0.sym == sym }) {
                stateLabels[i].stringValue = en ? "OPEN · entry \(String(format: "%.4g", ev.entry))" : "持仓中 · 入场 \(String(format: "%.4g", ev.entry))"
                stateLabels[i].textColor = Daisy.accent
            } else {
                stateLabels[i].stringValue = en ? "flat" : "空仓"
                stateLabels[i].textColor = NSColor.white.withAlphaComponent(0.42)
            }
        }
        for (i, b) in levButtons.enumerated() {
            let vals = [1.0, 2.0, 5.0]
            let on = abs(engine.leverage - vals[i]) < 0.01
            b.layer?.backgroundColor = on ? Daisy.primary.withAlphaComponent(0.35).cgColor : NSColor.white.withAlphaComponent(0.06).cgColor
            b.layer?.borderColor = on ? Daisy.primary.withAlphaComponent(0.7).cgColor : NSColor.white.withAlphaComponent(0.10).cgColor
        }
        let attr = NSMutableAttributedString()
        let head: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 9.6, weight: .semibold), .foregroundColor: Daisy.accent]
        let body: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 9.2, weight: .regular), .foregroundColor: NSColor.white.withAlphaComponent(0.75)]
        let muted: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 8.4, weight: .regular), .foregroundColor: NSColor.white.withAlphaComponent(0.40)]
        attr.append(NSAttributedString(string: (en ? "Recent signals" : "最近信号") + "\n", attributes: head))
        let recent = engine.events.sorted { $0.entryTs > $1.entryTs }.prefix(6)
        if recent.isEmpty {
            attr.append(NSAttributedString(string: en ? "No R1 signal yet. It is a low-frequency strategy; research forward has 0 events.\n\n" : "还没有 R1 信号。它是低频策略；研究前向目前 0 事件。\n\n", attributes: body))
        } else {
            let df = DateFormatter(); df.locale = Locale(identifier: "zh_CN"); df.dateFormat = "MM-dd HH:mm"
            for ev in recent {
                let t = df.string(from: Date(timeIntervalSince1970: TimeInterval(ev.entryTs)))
                let sym = ev.sym == "PAXGUSDT" ? "黄金" : String(ev.sym.dropLast(4))
                let base = String(format: "%+.1f%%", ev.ret15 * 100)
                if let net = engine.netFor(ev, leverage: engine.leverage), let exit = ev.exit {
                    attr.append(NSAttributedString(string: "\(t)  \(sym)  \(base)  \(String(format: "%.4g", ev.entry))→\(String(format: "%.4g", exit))  \(String(format: "%+.2f%%", net * 100))  [\(Int(engine.leverage))x]\n", attributes: body))
                } else {
                    attr.append(NSAttributedString(string: "\(t)  \(sym)  \(base)  entry \(String(format: "%.4g", ev.entry))  OPEN\n", attributes: body))
                }
            }
            attr.append(NSAttributedString(string: "\n", attributes: body))
        }
        let a0 = engine.events.count
        let a1 = engine.events.filter { $0.chanPassed == true }.count
        attr.append(NSAttributedString(string: (en ? "A0 raw: \(a0) signals · A1 Chan filter: \(a1) passed\n" : "A0 原始：\(a0) 笔 · A1 缠论过滤：\(a1) 笔通过\n"), attributes: body))
        attr.append(NSAttributedString(string: (en ? "Research baseline (2021–2026, original 5 coins, 2048 trades)" : "研究基线（2021–2026，原 5 币，2048 笔）") + "\n", attributes: head))
        attr.append(NSAttributedString(string: en
            ? "Net +59.7 bps/trade · 1x equal-weight · 5 bps/side · no stop · 120min hold · 6/6 years positive. Alpha vs EW5 only +4.3 bps (t 0.88): mostly crash-window beta, not a proven standalone alpha.\n"
            : "净/笔 +59.7bps · 1x 等权 · 5bps/边 · 无止损 · 持仓 120min · 6/6 年为正。相对 EW5 的 alpha 只有 +4.3bps（t 0.88）：主要是崩盘窗口 beta，不是已证明的独立 alpha。\n", attributes: body))
        attr.append(NSAttributedString(string: en
            ? "Forward gate: 30 event days; research forward = 0 events. Contract paper: L≤2 real-money boundary, L5 only paper. No orders/API keys.\n"
            : "前向闸门：30 事件日；研究前向 = 0 事件。合约纸面：真钱边界 L≤2，L5 只配纸面。不接 API key、不下单。\n", attributes: muted))
        attr.append(NSAttributedString(string: en
            ? "R1 is short-term (120min), not medium/long-term. This panel is paper tracking, not investment advice."
            : "R1 是 120min 短线，不是中长线。本面板只做纸面跟踪，不构成投资建议。", attributes: muted))
        logText.textStorage?.setAttributedString(attr)
        logText.frame = NSRect(x: 0, y: 0, width: 390, height: max(200, 40 + CGFloat(recent.count) * 17 + 110))
    }
}

// MARK: - 顶部图标点击互动
enum DockIconEffectKind { case market, news, learn, focus }

final class DockEffectView: NSView {
    let kind: DockIconEffectKind
    var active = false
    private var progress: CGFloat = 0
    private var animating = false
    private var timer: Timer?
    private var startTime: CFTimeInterval = 0
    private var holdUntil: CFTimeInterval = 0
    private let duration: CFTimeInterval = 0.9

    init(frame: NSRect, kind: DockIconEffectKind) {
        self.kind = kind
        super.init(frame: frame)
        autoresizingMask = [.width, .height]
    }
    required init?(coder: NSCoder) { fatalError() }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    func setActive(_ on: Bool) {
        if active != on { active = on; needsDisplay = true }
    }

    func play() {
        timer?.invalidate()
        progress = 0
        animating = true
        holdUntil = 0
        startTime = CACurrentMediaTime()
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.step() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        needsDisplay = true
    }
    private func step() {
        guard animating else { return }
        let now = CACurrentMediaTime()
        let raw = CGFloat((now - startTime) / duration)
        let p = max(0, min(1, raw))
        progress = p
        needsDisplay = true
        if p >= 1 {
            if holdUntil == 0 { holdUntil = now + 0.35 }
            else if now >= holdUntil {
                animating = false
                progress = 0
                timer?.invalidate(); timer = nil
                needsDisplay = true
            }
        }
    }

    private func stroke(_ path: NSBezierPath, _ color: NSColor, _ width: CGFloat) {
        color.setStroke(); path.lineWidth = width; path.stroke()
    }
    private func fill(_ path: NSBezierPath, _ color: NSColor) { color.setFill(); path.fill() }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let w = bounds.width, h = bounds.height
        guard w > 1, h > 1 else { return }
        let s = min(w, h) / 16.0
        let p = animating ? progress : 0
        let white = NSColor.white.withAlphaComponent(active ? 0.94 : 0.58)
        let accent = Daisy.primary.withAlphaComponent(active ? 1.0 : 0.78)
        switch kind {
        case .market:
            // 圆角框架
            let frame = NSBezierPath(roundedRect: NSRect(x: 2 * s, y: 2 * s, width: 12 * s, height: 12 * s), xRadius: 3 * s, yRadius: 3 * s)
            stroke(frame, NSColor.white.withAlphaComponent(0.55), 1.2 * s)
            // 上升折线：点击后继续向上，冲破框架
            let basePts: [NSPoint] = [
                NSPoint(x: 3.6 * s, y: 4.8 * s),
                NSPoint(x: 6.0 * s, y: 7.2 * s),
                NSPoint(x: 8.0 * s, y: 6.0 * s),
                NSPoint(x: 11.2 * s, y: 10.2 * s)
            ]
            let extra = NSPoint(x: 14.4 * s, y: 15.6 * s)
            let tip = NSPoint(x: basePts.last!.x + (extra.x - basePts.last!.x) * p, y: basePts.last!.y + (extra.y - basePts.last!.y) * p)
            let line = NSBezierPath()
            line.move(to: basePts[0])
            line.line(to: basePts[1]); line.line(to: basePts[2]); line.line(to: basePts[3]); line.line(to: tip)
            stroke(line, accent, 1.7 * s)
            // 箭头
            if p > 0.35 {
                let ang = atan2(tip.y - basePts[3].y, tip.x - basePts[3].x)
                let len = 3.0 * s
                let a = NSPoint(x: tip.x - cos(ang - 0.6) * len, y: tip.y - sin(ang - 0.6) * len)
                let b = NSPoint(x: tip.x - cos(ang + 0.6) * len, y: tip.y - sin(ang + 0.6) * len)
                let head = NSBezierPath(); head.move(to: a); head.line(to: tip); head.line(to: b)
                stroke(head, accent, 1.4 * s)
            }
        case .news:
            // 一页纸 + 纸面翻动
            let page = NSBezierPath(roundedRect: NSRect(x: 3.4 * s, y: 2.2 * s, width: 9.2 * s, height: 11.6 * s), xRadius: 1.5 * s, yRadius: 1.5 * s)
            stroke(page, white, 1.1 * s)
            for i in 0..<3 {
                let y = (10.4 - CGFloat(i) * 2.0) * s
                let l = NSBezierPath(); l.move(to: NSPoint(x: 5 * s, y: y)); l.line(to: NSPoint(x: (10.4 - CGFloat(i) * 1.1) * s, y: y))
                stroke(l, NSColor.white.withAlphaComponent(0.45), 0.9 * s)
            }
            // 翻起的纸页：从右向左、带透视
            if p > 0.02 {
                let pageW = 6.4 * s
                let x0 = 3.8 * s
                let rightX = x0 + pageW
                let flipW = pageW * (1 - p)
                let topLift = 1.8 * s * sin(Double.pi * Double(p))
                let quad = NSBezierPath()
                quad.move(to: NSPoint(x: x0, y: 2.4 * s))
                quad.line(to: NSPoint(x: x0 + flipW, y: 2.4 * s + topLift * 0.4))
                quad.line(to: NSPoint(x: x0 + flipW, y: 13.4 * s + topLift))
                quad.line(to: NSPoint(x: x0, y: 13.6 * s))
                quad.close()
                fill(quad, NSColor.white.withAlphaComponent(0.16))
                stroke(quad, NSColor.white.withAlphaComponent(0.55), 0.8 * s)
                _ = rightX
            }
        case .learn:
            // 打开的书 + 翻页
            let left = NSBezierPath(roundedRect: NSRect(x: 2.2 * s, y: 2.6 * s, width: 5.6 * s, height: 10.6 * s), xRadius: 1 * s, yRadius: 1 * s)
            let right = NSBezierPath(roundedRect: NSRect(x: 8.2 * s, y: 2.6 * s, width: 5.6 * s, height: 10.6 * s), xRadius: 1 * s, yRadius: 1 * s)
            stroke(left, white, 1.0 * s); stroke(right, white, 1.0 * s)
            let spine = NSBezierPath(); spine.move(to: NSPoint(x: 8.0 * s, y: 2.2 * s)); spine.line(to: NSPoint(x: 8.0 * s, y: 13.8 * s))
            stroke(spine, NSColor.white.withAlphaComponent(0.35), 0.8 * s)
            for i in 0..<3 {
                let y = (10.8 - CGFloat(i) * 2.0) * s
                let l = NSBezierPath(); l.move(to: NSPoint(x: 3.6 * s, y: y)); l.line(to: NSPoint(x: 6.6 * s, y: y))
                stroke(l, NSColor.white.withAlphaComponent(0.38), 0.8 * s)
                let r = NSBezierPath(); r.move(to: NSPoint(x: 9.4 * s, y: y)); r.line(to: NSPoint(x: 12.4 * s, y: y))
                stroke(r, NSColor.white.withAlphaComponent(0.38), 0.8 * s)
            }
            if p > 0.02 {
                // 右页向左翻
                let lift = 1.8 * s * sin(Double.pi * Double(p))
                let xr = 8.2 * s + 5.2 * s * (1 - p)
                let page = NSBezierPath()
                page.move(to: NSPoint(x: 8.0 * s, y: 2.6 * s))
                page.line(to: NSPoint(x: xr, y: 2.6 * s + lift * 0.3))
                page.line(to: NSPoint(x: xr, y: 13.2 * s + lift))
                page.line(to: NSPoint(x: 8.0 * s, y: 13.4 * s))
                page.close()
                fill(page, NSColor.white.withAlphaComponent(0.15))
                stroke(page, NSColor.white.withAlphaComponent(0.6), 0.8 * s)
            }
        case .focus:
            // 钟面 + 指针转动
            let circle = NSBezierPath(ovalIn: NSRect(x: 2.6 * s, y: 2.6 * s, width: 10.8 * s, height: 10.8 * s))
            stroke(circle, NSColor.white.withAlphaComponent(0.72), 1.2 * s)
            for i in 0..<12 {
                let a = CGFloat(i) / 12 * 2 * .pi
                let r1 = 4.5 * s, r2 = i % 3 == 0 ? 3.5 * s : 4.0 * s
                let t = NSBezierPath(); t.move(to: NSPoint(x: 8 * s + cos(a) * r1, y: 8 * s + sin(a) * r1)); t.line(to: NSPoint(x: 8 * s + cos(a) * r2, y: 8 * s + sin(a) * r2))
                stroke(t, NSColor.white.withAlphaComponent(0.45), 0.7 * s)
            }
            let spin = CGFloat(p) * 2 * .pi
            let hourA = CGFloat.pi / 2 + spin
            let minA = CGFloat.pi / 2 + spin * 2.0
            let h1 = NSBezierPath(); h1.move(to: NSPoint(x: 8 * s, y: 8 * s)); h1.line(to: NSPoint(x: 8 * s + cos(hourA) * 2.6 * s, y: 8 * s + sin(hourA) * 2.6 * s))
            stroke(h1, white, 1.6 * s)
            let m1 = NSBezierPath(); m1.move(to: NSPoint(x: 8 * s, y: 8 * s)); m1.line(to: NSPoint(x: 8 * s + cos(minA) * 3.6 * s, y: 8 * s + sin(minA) * 3.6 * s))
            stroke(m1, accent, 1.2 * s)
            fill(NSBezierPath(ovalIn: NSRect(x: 7.2 * s, y: 7.2 * s, width: 1.6 * s, height: 1.6 * s)), accent)
        }
    }
}

// MARK: - 行情图标：夸张冲破框架
final class MarketBurstView: NSView {
    var active = false
    private var progress: CGFloat = 0
    private var animating = false
    private var timer: Timer?
    private var startTime: CFTimeInterval = 0
    private var holdUntil: CFTimeInterval = 0
    private let duration: CFTimeInterval = 1.0

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        autoresizingMask = []
    }
    required init?(coder: NSCoder) { fatalError() }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    func setActive(_ on: Bool) {
        if active != on { active = on; needsDisplay = true }
    }
    func play() {
        timer?.invalidate()
        progress = 0; animating = true; holdUntil = 0
        startTime = CACurrentMediaTime()
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.step() }
        RunLoop.main.add(t, forMode: .common)
        timer = t; needsDisplay = true
    }
    private func step() {
        guard animating else { return }
        let now = CACurrentMediaTime()
        progress = max(0, min(1, CGFloat((now - startTime) / duration)))
        needsDisplay = true
        if progress >= 1 {
            if holdUntil == 0 { holdUntil = now + 0.5 }
            else if now >= holdUntil {
                animating = false; progress = 0
                timer?.invalidate(); timer = nil
                needsDisplay = true
            }
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let c = NSPoint(x: bounds.midX, y: bounds.midY)
        let p = animating ? progress : 0
        let white = NSColor.white.withAlphaComponent(active ? 0.94 : 0.58)
        let accent = Daisy.primary.withAlphaComponent(active ? 1.0 : 0.82)
        let ease = 1 - pow(1 - p, 3)
        let half: CGFloat = 8
        // 基础图标框架（中心 16x16）
        if p < 0.35 {
            let alpha = white.withAlphaComponent(0.62 * (1 - p / 0.35))
            let frame = NSBezierPath(roundedRect: NSRect(x: c.x - half, y: c.y - half, width: 16, height: 16), xRadius: 3, yRadius: 3)
            alpha.setStroke(); frame.lineWidth = 1.2; frame.stroke()
        }
        // 框架破碎：四条边被冲开
        let off = ease * 15
        let sideAlpha = max(0, 1 - ease * 0.55)
        let sides: [(NSPoint, NSPoint, CGPoint)] = [
            (NSPoint(x: c.x - half + 2, y: c.y + half), NSPoint(x: c.x + half - 2, y: c.y + half), CGPoint(x: 0, y: 1)),
            (NSPoint(x: c.x - half + 2, y: c.y - half), NSPoint(x: c.x + half - 2, y: c.y - half), CGPoint(x: 0, y: -1)),
            (NSPoint(x: c.x - half, y: c.y - half + 2), NSPoint(x: c.x - half, y: c.y + half - 2), CGPoint(x: -1, y: 0)),
            (NSPoint(x: c.x + half, y: c.y - half + 2), NSPoint(x: c.x + half, y: c.y + half - 2), CGPoint(x: 1, y: 0))
        ]
        white.withAlphaComponent(0.7 * sideAlpha).setStroke()
        for (a, b, dir) in sides {
            let path = NSBezierPath()
            path.move(to: NSPoint(x: a.x + dir.x * off, y: a.y + dir.y * off))
            path.line(to: NSPoint(x: b.x + dir.x * off, y: b.y + dir.y * off))
            path.lineWidth = 1.3; path.stroke()
        }
        // 碎片
        if p > 0.15 {
            let shardAlpha = max(0, 1 - p) * 0.8
            white.withAlphaComponent(shardAlpha).setStroke()
            for (sx, sy) in [(-1.0, 1.0), (1.0, 1.0), (-1.0, -1.0), (1.0, -1.0)] {
                let d = ease * 22
                let path = NSBezierPath()
                let px = c.x + CGFloat(sx) * (half + d)
                let py = c.y + CGFloat(sy) * (half + d * 0.9)
                path.move(to: NSPoint(x: px, y: py))
                path.line(to: NSPoint(x: px + CGFloat(sx) * 3.5, y: py + CGFloat(sy) * 2.5))
                path.lineWidth = 1.1; path.stroke()
            }
        }
        // 主折线：从图标内部一路冲到框架外很远
        let base: [NSPoint] = [
            NSPoint(x: c.x - 4.8, y: c.y - 3.6),
            NSPoint(x: c.x - 2.2, y: c.y - 0.8),
            NSPoint(x: c.x + 0.2, y: c.y - 2.0),
            NSPoint(x: c.x + 3.6, y: c.y + 2.0)
        ]
        let far = NSPoint(x: c.x + 26, y: c.y + 26)
        let tip = NSPoint(x: base[3].x + (far.x - base[3].x) * ease, y: base[3].y + (far.y - base[3].y) * ease)
        let line = NSBezierPath()
        line.move(to: base[0]); line.line(to: base[1]); line.line(to: base[2]); line.line(to: base[3]); line.line(to: tip)
        // 光晕
        accent.withAlphaComponent(0.22).setStroke()
        let glow = NSBezierPath(); glow.append(line); glow.lineWidth = 5.0; glow.stroke()
        accent.setStroke(); line.lineWidth = 1.9; line.stroke()
        // 大箭头
        let ang = atan2(tip.y - base[3].y, tip.x - base[3].x)
        let len: CGFloat = 6.5
        let a = NSPoint(x: tip.x - cos(ang - 0.55) * len, y: tip.y - sin(ang - 0.55) * len)
        let b = NSPoint(x: tip.x - cos(ang + 0.55) * len, y: tip.y - sin(ang + 0.55) * len)
        let head = NSBezierPath(); head.move(to: a); head.line(to: tip); head.line(to: b)
        accent.setStroke(); head.lineWidth = 2.1; head.stroke()
        // 冲出瞬间的小爆点
        if p > 0.55 {
            let burst = (p - 0.55) / 0.45
            let alpha = (1 - burst) * 0.85
            white.withAlphaComponent(max(0, alpha)).setStroke()
            for i in 0..<8 {
                let ang2 = CGFloat(i) / 8 * 2 * .pi
                let r1 = 4 + burst * 4
                let r2 = 8 + burst * 10
                let path = NSBezierPath()
                path.move(to: NSPoint(x: tip.x + cos(ang2) * r1, y: tip.y + sin(ang2) * r1))
                path.line(to: NSPoint(x: tip.x + cos(ang2) * r2, y: tip.y + sin(ang2) * r2))
                path.lineWidth = 1.2; path.stroke()
            }
        }
    }
}

// MARK: - 缠论图标：折线冲破 + 线段交织写「缠」
final class ChanBurstView: NSView {
    var active = false
    private var progress: CGFloat = 0
    private var animating = false
    private var timer: Timer?
    private var startTime: CFTimeInterval = 0
    private var holdUntil: CFTimeInterval = 0
    private let duration: CFTimeInterval = 1.7
    private let strokes: [[CGPoint]] = [
        [CGPoint(x: 0.04, y: 0.72), CGPoint(x: 0.12, y: 0.56), CGPoint(x: 0.05, y: 0.43)],
        [CGPoint(x: 0.15, y: 0.62), CGPoint(x: 0.22, y: 0.46), CGPoint(x: 0.13, y: 0.31)],
        [CGPoint(x: 0.02, y: 0.22), CGPoint(x: 0.24, y: 0.32)],
        [CGPoint(x: 0.40, y: 0.88), CGPoint(x: 0.45, y: 0.96)],
        [CGPoint(x: 0.34, y: 0.80), CGPoint(x: 0.94, y: 0.80)],
        [CGPoint(x: 0.42, y: 0.80), CGPoint(x: 0.32, y: 0.20)],
        [CGPoint(x: 0.52, y: 0.68), CGPoint(x: 0.86, y: 0.68), CGPoint(x: 0.86, y: 0.42), CGPoint(x: 0.52, y: 0.42), CGPoint(x: 0.52, y: 0.68)],
        [CGPoint(x: 0.69, y: 0.80), CGPoint(x: 0.69, y: 0.24)],
        [CGPoint(x: 0.52, y: 0.56), CGPoint(x: 0.86, y: 0.56)],
        [CGPoint(x: 0.46, y: 0.24), CGPoint(x: 0.92, y: 0.24)]
    ]

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        autoresizingMask = []
    }
    required init?(coder: NSCoder) { fatalError() }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    func setActive(_ on: Bool) {
        if active != on { active = on; needsDisplay = true }
    }
    func play() {
        timer?.invalidate()
        progress = 0; animating = true; holdUntil = 0
        startTime = CACurrentMediaTime()
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.step() }
        RunLoop.main.add(t, forMode: .common)
        timer = t; needsDisplay = true
    }
    private func step() {
        guard animating else { return }
        let now = CACurrentMediaTime()
        progress = max(0, min(1, CGFloat((now - startTime) / duration)))
        needsDisplay = true
        if progress >= 1 {
            if holdUntil == 0 { holdUntil = now + 0.6 }
            else if now >= holdUntil {
                animating = false; progress = 0
                timer?.invalidate(); timer = nil
                needsDisplay = true
            }
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let p = animating ? progress : 0
        let white = NSColor.white.withAlphaComponent(active ? 0.94 : 0.58)
        let accent = Daisy.primary.withAlphaComponent(active ? 1.0 : 0.82)
        let iconC = NSPoint(x: 26, y: bounds.midY)
        let half: CGFloat = 8
        let ease = 1 - pow(1 - min(1, p / 0.42), 3)
        // 基础图标：坐标轴 + 上升折线
        if p < 0.3 {
            let a = white.withAlphaComponent(0.62 * (1 - p / 0.3))
            let axes = NSBezierPath()
            axes.move(to: NSPoint(x: iconC.x - half + 1.5, y: iconC.y - half + 2))
            axes.line(to: NSPoint(x: iconC.x - half + 1.5, y: iconC.y + half - 1.5))
            axes.move(to: NSPoint(x: iconC.x - half + 1.5, y: iconC.y - half + 2))
            axes.line(to: NSPoint(x: iconC.x + half - 1.5, y: iconC.y - half + 2))
            a.setStroke(); axes.lineWidth = 1.0; axes.stroke()
            let base = [NSPoint(x: iconC.x - 5.2, y: iconC.y - 3.4), NSPoint(x: iconC.x - 2.6, y: iconC.y - 0.8), NSPoint(x: iconC.x - 0.2, y: iconC.y - 2.2), NSPoint(x: iconC.x + 4.2, y: iconC.y + 2.6)]
            let l = NSBezierPath(); l.move(to: base[0]); l.line(to: base[1]); l.line(to: base[2]); l.line(to: base[3])
            a.setStroke(); l.lineWidth = 1.3; l.stroke()
        }
        // 框架打破
        let frameAlpha = max(0, 1 - ease * 0.8)
        white.withAlphaComponent(0.55 * frameAlpha).setStroke()
        let off = ease * 9
        let sides: [(NSPoint, NSPoint, CGPoint)] = [
            (NSPoint(x: iconC.x - half + 2, y: iconC.y + half), NSPoint(x: iconC.x + half - 2, y: iconC.y + half), CGPoint(x: 0, y: 1)),
            (NSPoint(x: iconC.x - half + 2, y: iconC.y - half), NSPoint(x: iconC.x + half - 2, y: iconC.y - half), CGPoint(x: 0, y: -1)),
            (NSPoint(x: iconC.x - half, y: iconC.y - half + 2), NSPoint(x: iconC.x - half, y: iconC.y + half - 2), CGPoint(x: -1, y: 0)),
            (NSPoint(x: iconC.x + half, y: iconC.y - half + 2), NSPoint(x: iconC.x + half, y: iconC.y + half - 2), CGPoint(x: 1, y: 0))
        ]
        for (a, b, d) in sides {
            let path = NSBezierPath(); path.move(to: NSPoint(x: a.x + d.x * off, y: a.y + d.y * off)); path.line(to: NSPoint(x: b.x + d.x * off, y: b.y + d.y * off))
            path.lineWidth = 1.0; path.stroke()
        }
        // 上升折线：冲出图标，指向右侧空白
        let base = [NSPoint(x: iconC.x - 5.2, y: iconC.y - 3.4), NSPoint(x: iconC.x - 2.6, y: iconC.y - 0.8), NSPoint(x: iconC.x - 0.2, y: iconC.y - 2.2), NSPoint(x: iconC.x + 4.2, y: iconC.y + 2.6)]
        let far = NSPoint(x: iconC.x + 32, y: iconC.y + 20)
        let lineEase = 1 - pow(1 - min(1, p / 0.5), 3)
        let tip = NSPoint(x: base[3].x + (far.x - base[3].x) * lineEase, y: base[3].y + (far.y - base[3].y) * lineEase)
        let line = NSBezierPath(); line.move(to: base[0]); line.line(to: base[1]); line.line(to: base[2]); line.line(to: base[3]); line.line(to: tip)
        let lineAlpha = max(0, 1 - max(0, (p - 0.55) / 0.25))
        if lineAlpha > 0 {
            accent.withAlphaComponent(0.98 * lineAlpha).setStroke(); line.lineWidth = 1.7; line.stroke()
            if lineEase > 0.35 {
                let ang = atan2(tip.y - base[3].y, tip.x - base[3].x)
                let len: CGFloat = 5.2
                let a = NSPoint(x: tip.x - cos(ang - 0.55) * len, y: tip.y - sin(ang - 0.55) * len)
                let b = NSPoint(x: tip.x - cos(ang + 0.55) * len, y: tip.y - sin(ang + 0.55) * len)
                let head = NSBezierPath(); head.move(to: a); head.line(to: tip); head.line(to: b)
                accent.withAlphaComponent(lineAlpha).setStroke(); head.lineWidth = 1.8; head.stroke()
            }
        }
        // 线段交织写「缠」：放在图标右侧的空白
        let charP = max(0, min(1, (p - 0.36) / 0.5))
        if charP > 0 {
            let glyph = NSRect(x: 48, y: 12, width: 48, height: 50)
            let total = CGFloat(strokes.count)
            var idx = 0
            for stroke in strokes {
                let local = max(0, min(1, (charP * (total + 2.0) - CGFloat(idx)) / 3.0))
                if local > 0 {
                    let path = NSBezierPath()
                    let pts = stroke.map { NSPoint(x: glyph.minX + $0.x * glyph.width, y: glyph.minY + $0.y * glyph.height) }
                    path.move(to: pts[0])
                    if pts.count == 2 {
                        path.line(to: NSPoint(x: pts[0].x + (pts[1].x - pts[0].x) * local, y: pts[0].y + (pts[1].y - pts[0].y) * local))
                    } else {
                        for k in 1..<pts.count {
                            let segStart = CGFloat(k - 1) / CGFloat(pts.count - 1)
                            let segEnd = CGFloat(k) / CGFloat(pts.count - 1)
                            if local >= segEnd {
                                path.line(to: pts[k])
                            } else if local > segStart {
                                let t = (local - segStart) / max(0.001, segEnd - segStart)
                                path.line(to: NSPoint(x: pts[k - 1].x + (pts[k].x - pts[k - 1].x) * t, y: pts[k - 1].y + (pts[k].y - pts[k - 1].y) * t))
                            }
                        }
                    }
                    let col = idx % 3 == 0 ? accent : (idx % 3 == 1 ? white : accent.withAlphaComponent(0.75))
                    col.setStroke(); path.lineWidth = 1.6; path.stroke()
                }
                idx += 1
            }
            // 完成后一点柔光
            if charP >= 0.98 {
                let a = 0.18 * min(1, (p - 0.86) / 0.14)
                if a > 0 {
                    accent.withAlphaComponent(a).setFill()
                    NSBezierPath(roundedRect: glyph.insetBy(dx: -4, dy: -3), xRadius: 5, yRadius: 5).fill()
                }
            }
        }
    }
}

// MARK: - 指纹隐私锁
final class BiometricLock {
    static let shared = BiometricLock()
    let protectedPages: Set<Int> = [1, 8, 9, 10] // 行情 / AI 影响 / R1 / 缠论
    private var unlockedUntil: TimeInterval = 0
    private var authInProgress = false

    var isEnabled: Bool { SettingsStore.shared.biometricLock }
    func isProtected(_ page: Int) -> Bool { isEnabled && protectedPages.contains(page) }
    func isLocked(for page: Int) -> Bool {
        guard isProtected(page) else { return false }
        return Date().timeIntervalSince1970 >= unlockedUntil
    }
    func lockNow() { unlockedUntil = 0 }

    func authenticate(reason: String, completion: @escaping (Bool, String?) -> Void) {
        guard !authInProgress else { completion(false, "验证进行中…"); return }
        authInProgress = true
        let ctx = LAContext()
        ctx.localizedFallbackTitle = Localization.language == "en" ? "Use Password" : "使用密码"
        var err: NSError?
        guard ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &err) else {
            authInProgress = false
            let msg = err?.localizedDescription ?? (Localization.language == "en" ? "Touch ID unavailable; set a Mac password." : "此 Mac 暂不支持 Touch ID 或未设置密码")
            completion(false, msg)
            return
        }
        ctx.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { ok, error in
            DispatchQueue.main.async {
                self.authInProgress = false
                if ok {
                    self.unlockedUntil = Date().timeIntervalSince1970 + 300
                    completion(true, nil)
                } else {
                    completion(false, error?.localizedDescription ?? (Localization.language == "en" ? "Verification failed" : "验证未通过"))
                }
            }
        }
    }
}

final class PrivacyLockView: NSView {
    var onUnlock: (() -> Void)?
    var onCancel: (() -> Void)?
    private let en = Localization.language == "en"
    private let card = NSView()
    private let titleLabel = NSTextField(labelWithString: "")
    private let subtitleLabel = NSTextField(labelWithString: "")
    private let messageLabel = NSTextField(wrappingLabelWithString: "")
    private var unlockButton: DaisyButton?
    private var cancelButton: DaisyButton?
    override var isFlipped: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedWhite: 0.03, alpha: 0.82).cgColor
        card.wantsLayer = true
        card.layer?.cornerRadius = 16
        card.layer?.backgroundColor = NSColor(calibratedWhite: 0.12, alpha: 0.97).cgColor
        card.layer?.borderWidth = 0.8
        card.layer?.borderColor = NSColor.white.withAlphaComponent(0.14).cgColor
        card.frame = NSRect(x: 55, y: 96, width: 320, height: 274)
        addSubview(card)
        let iv = NSImageView(frame: NSRect(x: 195, y: 114, width: 40, height: 40))
        iv.image = NSImage(systemSymbolName: "touchid", accessibilityDescription: "Touch ID")
        iv.contentTintColor = Daisy.primary
        iv.imageScaling = .scaleProportionallyDown
        addSubview(iv)
        titleLabel.stringValue = en ? "Touch ID" : "指纹验证"
        titleLabel.font = NSFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.alignment = .center
        titleLabel.frame = NSRect(x: 55, y: 160, width: 320, height: 26)
        addSubview(titleLabel)
        subtitleLabel.stringValue = en ? "Market · AI Impact · R1 · Chan are locked" : "行情 · AI 影响 · R1 · 缠论 已锁定"
        subtitleLabel.font = NSFont.systemFont(ofSize: 10.5, weight: .medium)
        subtitleLabel.textColor = NSColor.white.withAlphaComponent(0.58)
        subtitleLabel.alignment = .center
        subtitleLabel.frame = NSRect(x: 55, y: 190, width: 320, height: 16)
        addSubview(subtitleLabel)
        messageLabel.stringValue = en ? "Verify with Touch ID to view this page." : "验证指纹后查看此页面。"
        messageLabel.font = NSFont.systemFont(ofSize: 10.5, weight: .regular)
        messageLabel.textColor = NSColor.white.withAlphaComponent(0.50)
        messageLabel.alignment = .center
        messageLabel.maximumNumberOfLines = 2
        messageLabel.frame = NSRect(x: 80, y: 216, width: 270, height: 34)
        addSubview(messageLabel)
        let b = DaisyButton(title: en ? "Unlock with Touch ID" : "使用 Touch ID 解锁", symbol: "touchid", target: self, action: #selector(unlockClicked), fill: Daisy.primary)
        b.frame = NSRect(x: 100, y: 264, width: 230, height: 34)
        addSubview(b)
        unlockButton = b
        let c = DaisyButton(title: en ? "Cancel" : "取消", symbol: "xmark", target: self, action: #selector(cancelClicked), fill: NSColor.white)
        c.frame = NSRect(x: 170, y: 308, width: 90, height: 28)
        addSubview(c)
        cancelButton = c
    }
    required init?(coder: NSCoder) { fatalError() }

    func setMessage(_ text: String) { messageLabel.stringValue = text }
    func setBusy(_ busy: Bool) {
        unlockButton?.isEnabled = !busy
        cancelButton?.isEnabled = true
    }
    @objc private func unlockClicked() { onUnlock?() }
    @objc private func cancelClicked() { onCancel?() }
}

// MARK: - 原生灵动岛式黑色液体外壳
// 顶部锚定：收起时是贴着刘海的黑色小胶囊；打开时像液体一样从刘海向下/向两侧长出，内容随后浮现。
struct LiquidSpring {
    var from: CGFloat = 0
    var to: CGFloat = 0
    var start: CFTimeInterval = 0
    var duration: CFTimeInterval = 0.6
    var bounce = true
    mutating func set(_ v: CGFloat) {
        from = v; to = v; start = CACurrentMediaTime(); duration = 0.001; bounce = false
    }
    mutating func animate(to v: CGFloat, duration: CFTimeInterval = 0.6, bounce: Bool = true) {
        from = value(at: CACurrentMediaTime()); to = v; start = CACurrentMediaTime(); self.duration = duration; self.bounce = bounce
    }
    func value(at now: CFTimeInterval) -> CGFloat {
        let p = max(0, min(1, (now - start) / max(0.001, duration)))
        let e: CGFloat
        if bounce {
            // 展开：easeOutBack，轻微回弹，像液体被撑开
            let c1: CGFloat = 1.05
            let c3 = c1 + 1
            e = 1 + c3 * pow(p - 1, 3) + c1 * pow(p - 1, 2)
        } else {
            // 收回：easeOutCubic，先快速回弹、末端自然减速到 0，绝不提前触底后卡住
            e = 1 - pow(1 - p, 3)
        }
        return from + (to - from) * e
    }
}

enum LiquidShape {
    static let compactW: CGFloat = 232
    static let compactH: CGFloat = 54
    static let expandedRadius: CGFloat = 50
    static let compactRadius: CGFloat = 27
    static func rectAndRadius(in rect: CGRect, expand: CGFloat, time: CGFloat) -> (NSRect, CGFloat) {
        let e = max(0, min(1.06, expand))
        let liquid = 1.6 * sin(time * 0.68) * e
        let w = min(rect.width + 16, compactW + (rect.width - compactW) * e + liquid)
        let h = compactH + (rect.height - compactH) * e + 0.45 * liquid
        let x = (rect.width - w) / 2
        let y = rect.height - h
        let r = min(h / 2, compactRadius + (expandedRadius - compactRadius) * e)
        return (NSRect(x: x, y: y, width: max(4, w), height: max(4, h)), r)
    }
    static func path(in rect: CGRect, expand: CGFloat, time: CGFloat) -> NSBezierPath {
        let (rr, r) = rectAndRadius(in: rect, expand: expand, time: time)
        return NSBezierPath(roundedRect: rr, xRadius: r, yRadius: r)
    }
    static func cgPath(in rect: CGRect, expand: CGFloat, time: CGFloat) -> CGPath {
        let (rr, r) = rectAndRadius(in: rect, expand: expand, time: time)
        return CGPath(roundedRect: rr, cornerWidth: r, cornerHeight: r, transform: nil)
    }
}

final class LiquidIslandView: NSView {
    private var timer: Timer?
    private let bornAt = CACurrentMediaTime()
    private var spring = LiquidSpring()
    private var rippleAt: CFTimeInterval = 0
    weak var contentMask: CAShapeLayer?
    weak var overlay: LiquidIslandOverlayView?
    private var lastStepAt: CFTimeInterval = 0
    private var fpsLog: [String] = []
    private let fpsLogging = ProcessInfo.processInfo.environment["NOTCHSTATS_FPSLOG"] == "1"

    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        spring.set(0)
        let hz = min(120, max(60, NSScreen.main?.maximumFramesPerSecond ?? 60))
        let t = Timer(timeInterval: 1.0 / Double(hz), target: self, selector: #selector(step), userInfo: nil, repeats: true)
        t.tolerance = 0.0005
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }
    required init?(coder: NSCoder) { fatalError() }
    deinit { timer?.invalidate() }
    private func updateMask(at now: CFTimeInterval) {
        guard let mask = contentMask else { return }
        let t = CGFloat(now - bornAt)
        let path = LiquidShape.path(in: bounds, expand: spring.value(at: now), time: t)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        mask.path = LiquidShape.cgPath(in: bounds, expand: spring.value(at: now), time: t)
        CATransaction.commit()
    }
    @objc private func step() {
        guard window?.isVisible == true else { lastStepAt = 0; return }
        let now = CACurrentMediaTime()
        if fpsLogging {
            if lastStepAt > 0 { fpsLog.append(String(format: "%.4f %.1f", lastStepAt, (now - lastStepAt) * 1000)) }
            lastStepAt = now
            if fpsLog.count >= 240 {
                try? fpsLog.joined(separator: "\n").write(toFile: "/tmp/notch_fps.log", atomically: true, encoding: .utf8)
                fpsLog.removeAll(keepingCapacity: true)
            }
        }
        updateMask(at: now)
        needsDisplay = true
        overlay?.needsDisplay = true
    }
    func setExpanded(_ expanded: Bool, animated: Bool) {
        if animated { spring.animate(to: expanded ? 1 : 0, duration: expanded ? 0.62 : 0.34, bounce: expanded) }
        else { spring.set(expanded ? 1 : 0) }
        updateMask(at: CACurrentMediaTime())
        needsDisplay = true
        overlay?.needsDisplay = true
    }
    func playRipple() { rippleAt = CACurrentMediaTime() }
    private var rippleBoost: CGFloat {
        let d = CACurrentMediaTime() - rippleAt
        guard d >= 0, d < 0.55 else { return 0 }
        return CGFloat(sin(d / 0.55 * .pi)) * 0.6
    }
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let now = CACurrentMediaTime()
        let t = CGFloat(now - bornAt)
        let e = spring.value(at: now)
        let path = LiquidShape.path(in: bounds, expand: e, time: t)
        let boost = rippleBoost
        NSGraphicsContext.saveGraphicsState()
        path.addClip()
        // 黑液主体
        let top = NSColor(calibratedWhite: 0.02 + 0.04 * min(1, max(0, e)) + 0.02 * boost, alpha: 1)
        let mid = NSColor(calibratedWhite: 0.012 + 0.008 * min(1, max(0, e)), alpha: 1)
        let bottom = NSColor(calibratedWhite: 0.004, alpha: 1)
        NSGradient(colors: [top, mid, bottom])?.draw(in: bounds, angle: -90)
        // 黑液内部缓慢游走的油亮团块
        if e > 0.5 {
            let strength = min(1, (e - 0.5) * 2)
            for i in 0..<4 {
                let ph = t * (0.16 + CGFloat(i) * 0.035) + CGFloat(i) * 1.63
                let cx = bounds.midX + sin(ph) * 165 + CGFloat(i - 2) * 26
                let cy = 220 + cos(ph * 0.8) * 150 + CGFloat(i) * 20
                let rr = 150 + CGFloat(i) * 26
                let oval = NSRect(x: cx - rr, y: cy - rr * 0.72, width: rr * 2, height: rr * 1.44)
                if let g = NSGradient(colors: [NSColor.white.withAlphaComponent(0.05 * strength), NSColor.clear]) {
                    g.draw(in: NSBezierPath(ovalIn: oval), relativeCenterPosition: .zero)
                }
            }
        }
        // 顶部贴近刘海处的一束冷光
        if let g = NSGradient(colors: [NSColor.white.withAlphaComponent(0.085 * min(1, max(0, e * 1.2 + 0.06))), NSColor.clear]) {
            g.draw(in: NSBezierPath(ovalIn: NSRect(x: bounds.midX - 100, y: bounds.height - 74, width: 200, height: 92)), relativeCenterPosition: .zero)
        }
        NSGraphicsContext.restoreGraphicsState()
        // 极细轮廓，保持原生黑块的干净边界
        NSColor.white.withAlphaComponent(0.09).setStroke()
        path.lineWidth = 0.9
        path.stroke()
    }
}

final class LiquidIslandOverlayView: NSView {
    private let bornAt = CACurrentMediaTime()
    private var spring = LiquidSpring()
    private var rippleAt: CFTimeInterval = 0
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        spring.set(0)
    }
    required init?(coder: NSCoder) { fatalError() }
    func setExpanded(_ expanded: Bool, animated: Bool) {
        if animated { spring.animate(to: expanded ? 1 : 0, duration: expanded ? 0.62 : 0.34, bounce: expanded) }
        else { spring.set(expanded ? 1 : 0) }
        needsDisplay = true
    }
    func playRipple() { rippleAt = CACurrentMediaTime() }
    private var rippleBoost: CGFloat {
        let d = CACurrentMediaTime() - rippleAt
        guard d >= 0, d < 0.55 else { return 0 }
        return CGFloat(sin(d / 0.55 * .pi)) * 0.6
    }
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let now = CACurrentMediaTime()
        let t = CGFloat(now - bornAt)
        let e = spring.value(at: now)
        let path = LiquidShape.path(in: bounds, expand: e, time: t)
        let boost = rippleBoost
        NSGraphicsContext.saveGraphicsState()
        path.addClip()
        // 顶部/肩部的流动镜面光带：只在黑色区域里扫，不压内容
        let topY = bounds.height - 30
        for k in 0..<2 {
            let sweep = (sin(t * (0.42 + CGFloat(k) * 0.13) + CGFloat(k) * 1.9) + 1) / 2
            let x0 = 24 + sweep * (bounds.width - 48)
            let oval = NSRect(x: x0 - 82, y: topY - 20 - CGFloat(k) * 4, width: 164, height: 40)
            let gloss = min(1, max(0, e * 1.4))
            if let g = NSGradient(colors: [NSColor.clear, NSColor.white.withAlphaComponent(((k == 0 ? 0.17 : 0.09) * gloss) + 0.08 * boost), NSColor.clear]) {
                g.draw(in: NSBezierPath(ovalIn: oval), relativeCenterPosition: .zero)
            }
        }
        // 展开时，底部边缘一道细高光，强调“液面”轮廓
        if e > 0.75 {
            let bottom = NSBezierPath()
            let yb = max(2, bounds.height - (LiquidShape.compactH + (bounds.height - LiquidShape.compactH) * min(1, e)) + 3)
            bottom.move(to: NSPoint(x: 60, y: yb))
            bottom.line(to: NSPoint(x: bounds.width - 60, y: yb))
            NSColor.white.withAlphaComponent(0.10 + 0.06 * boost).setStroke()
            bottom.lineWidth = 1
            bottom.stroke()
        }
        NSGraphicsContext.restoreGraphicsState()
        // 外轮廓微光
        NSColor.white.withAlphaComponent(0.11 + 0.08 * boost).setStroke()
        path.lineWidth = 1.0
        path.stroke()
    }
}


// MARK: - 吸附刘海的面板外壳（从刘海位置液化展开/收回）
final class NotchAttachedView: NSView {
    private(set) var growW: CGFloat = 0
    private(set) var growH: CGFloat = 0
    private var wave: CGFloat = 0
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    func setGrow(width: CGFloat, height: CGFloat, wave: CGFloat) {
        growW = max(0, min(1, width))
        growH = max(0, min(1, height))
        self.wave = wave
        needsDisplay = true
    }

    private func geom() -> (bodyW: CGFloat, bodyH: CGFloat, x0: CGFloat, x1: CGFloat, bottom: CGFloat) {
        let w = bounds.width, h = bounds.height
        let bodyTop = h - 12
        let tabW: CGFloat = 150
        let bodyW = tabW + (w - tabW) * growW
        let bodyH = (bodyTop) * growH
        let x0 = (w - bodyW) / 2
        return (bodyW, bodyH, x0, x0 + bodyW, bodyTop - bodyH)
    }

    /// 内容裁剪用：跟着液体主体收缩，避免内容露出轮廓
    func bodyPath() -> CGPath {
        let g = geom()
        let bodyTop = bounds.height - 12
        let r = max(0, min(20, g.bodyW / 2, g.bodyH / 2))
        return CGPath(roundedRect: CGRect(x: g.x0, y: g.bottom, width: g.bodyW, height: g.bodyH), cornerWidth: r, cornerHeight: r, transform: nil)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let w = bounds.width, h = bounds.height
        let bodyTop = h - 12
        let tabW: CGFloat = 150
        let tabX = (w - tabW) / 2
        let g = geom()
        let bodyW = g.bodyW, bodyH = g.bodyH, x0 = g.x0, x1 = g.x1, bottom = g.bottom
        let topR = max(0, min(22, bodyW / 2, bodyH / 2))
        let botR = max(0, min(24, bodyW / 2, bodyH / 2))
        // 水感：展开中两侧外鼓，完全展开后回到直边
        let spreadRoom = max(0, (w - bodyW) / 14)
        let bulge = (1 - growH) * min(spreadRoom, 1) * (5.5 + 3.6 * sin(wave * 11))
        let p = NSBezierPath()
        if bodyH > 3 {
            p.move(to: NSPoint(x: x0 + botR, y: bottom))
            p.line(to: NSPoint(x: x1 - botR, y: bottom))
            p.curve(to: NSPoint(x: x1, y: bottom + botR), controlPoint1: NSPoint(x: x1 - botR * 0.45, y: bottom), controlPoint2: NSPoint(x: x1, y: bottom + botR * 0.45))
            let sideH = (bodyTop - topR) - (bottom + botR)
            p.curve(to: NSPoint(x: x1, y: bodyTop - topR), controlPoint1: NSPoint(x: x1 + bulge, y: bottom + botR + sideH * 0.33), controlPoint2: NSPoint(x: x1 + bulge * 0.55, y: bottom + botR + sideH * 0.66))
            p.curve(to: NSPoint(x: x1 - topR, y: bodyTop), controlPoint1: NSPoint(x: x1, y: bodyTop - topR * 0.45), controlPoint2: NSPoint(x: x1 - topR * 0.45, y: bodyTop))
            p.line(to: NSPoint(x: tabX + tabW, y: bodyTop))
            p.curve(to: NSPoint(x: tabX + tabW - 8, y: h), controlPoint1: NSPoint(x: tabX + tabW, y: bodyTop + 6), controlPoint2: NSPoint(x: tabX + tabW - 3, y: h))
            p.line(to: NSPoint(x: tabX + 8, y: h))
            p.curve(to: NSPoint(x: tabX, y: bodyTop), controlPoint1: NSPoint(x: tabX + 3, y: h), controlPoint2: NSPoint(x: tabX, y: bodyTop + 6))
            p.line(to: NSPoint(x: x0 + topR, y: bodyTop))
            p.curve(to: NSPoint(x: x0, y: bodyTop - topR), controlPoint1: NSPoint(x: x0 + topR * 0.45, y: bodyTop), controlPoint2: NSPoint(x: x0, y: bodyTop - topR * 0.45))
            p.curve(to: NSPoint(x: x0, y: bottom + botR), controlPoint1: NSPoint(x: x0 - bulge * 0.55, y: bottom + botR + sideH * 0.66), controlPoint2: NSPoint(x: x0 - bulge, y: bottom + botR + sideH * 0.33))
            p.curve(to: NSPoint(x: x0 + botR, y: bottom), controlPoint1: NSPoint(x: x0, y: bottom + botR * 0.45), controlPoint2: NSPoint(x: x0 + botR * 0.45, y: bottom))
            p.close()
        } else {
            // 刚启动：只是一条贴着刘海的连接片
            p.move(to: NSPoint(x: tabX, y: bodyTop))
            p.curve(to: NSPoint(x: tabX + 8, y: h), controlPoint1: NSPoint(x: tabX, y: bodyTop + 6), controlPoint2: NSPoint(x: tabX + 3, y: h))
            p.line(to: NSPoint(x: tabX + tabW - 8, y: h))
            p.curve(to: NSPoint(x: tabX + tabW, y: bodyTop), controlPoint1: NSPoint(x: tabX + tabW - 3, y: h), controlPoint2: NSPoint(x: tabX + tabW, y: bodyTop + 6))
            p.close()
        }
        NSGraphicsContext.saveGraphicsState()
        p.addClip()
        let top = NSColor(calibratedWhite: 0.055, alpha: 1)
        let mid = NSColor(calibratedWhite: 0.022, alpha: 1)
        let bottomC = NSColor(calibratedWhite: 0.004, alpha: 1)
        NSGradient(colors: [top, mid, bottomC])?.draw(in: bounds, angle: -90)
        // 顶部冷光
        if let gl = NSGradient(colors: [NSColor.white.withAlphaComponent(0.085), NSColor.clear]) {
            gl.draw(in: NSBezierPath(ovalIn: NSRect(x: w / 2 - 110, y: bodyTop - 62, width: 220, height: 74)), relativeCenterPosition: .zero)
        }
        // 向外扩散的水波
        if bodyH > 12 {
            let fade = max(0, 1 - growH)
            if fade > 0.01 {
                for i in 0..<2 {
                    let rr = bodyW * (0.20 + 0.12 * CGFloat(i)) + 26 * growH
                    let alpha = fade * (0.11 - 0.035 * CGFloat(i))
                    NSColor.white.withAlphaComponent(alpha).setStroke()
                    let oval = NSBezierPath(ovalIn: NSRect(x: w / 2 - rr, y: bodyTop - rr * 0.62 - 10 * growH, width: rr * 2, height: rr * 1.24))
                    oval.lineWidth = 1
                    oval.stroke()
                }
            }
            // 沿着水流向下的一道柔光
            if growH > 0.12 {
                let flow = (wave * 150).truncatingRemainder(dividingBy: max(30, bodyH + 80))
                let sy = bodyTop - flow + 20
                NSGradient(colors: [NSColor.white.withAlphaComponent(0.045), NSColor.clear])?.draw(in: NSBezierPath(ovalIn: NSRect(x: w / 2 - 70, y: sy - 36, width: 140, height: 86)), relativeCenterPosition: .zero)
            }
        }
        NSGraphicsContext.restoreGraphicsState()
        NSColor.white.withAlphaComponent(0.11).setStroke()
        p.lineWidth = 1
        p.stroke()
        if bodyH > 3 {
            let link = NSBezierPath()
            link.move(to: NSPoint(x: tabX + 14, y: h - 3))
            link.line(to: NSPoint(x: tabX + tabW - 14, y: h - 3))
            NSColor.white.withAlphaComponent(0.10).setStroke()
            link.lineWidth = 1
            link.stroke()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var panel: KeyPanel!
    var headerSummaryLabel: NSTextField!
    var timer: Timer?
    var hideWork: DispatchWorkItem?
    var hidePending = false
    let m = Metrics()
    var cpuCard: CardView!, memCard: CardView!, netCard: CardView!, batCard: CardView!, diskCard: CardView!
    var sleepButton: NSButton!
    var screenOffButton: NSButton!
    var memCleanButton: NSButton!
    var memoryRows: [MemoryCandidate] = []
    var memoryDetailLabel: NSTextField?
    var btcCard: MarketCardView!
    let marketFeed = MarketFeed()
    let calendarFeed = MacroCalendarFeed()
    var calendarData: MacroCalendarData?
    var calendarFired: Set<String> = []
    var marketStates: [String: MarketSnapshot] = [:]
    var marketIndex: MarketIndexSnapshot?
    var selectedMarketID = "index"
    var page = 0
    var pageClip: NSView!
    var page1: NSView!
    var page2: NSView!
    var btcDetail: MarketDetailView!
    var dot1: NSButton!
    var dot2: NSButton!
    var dot3: NSButton!
    var dot4: NSButton!
    var dot5: NSButton!
    var dot6: NSButton!
    var dot7: NSButton!
    var dot8: NSButton!
    var dot9: NSButton!
    var dot10: NSButton!
    var dot11: NSButton!
    var gearButton: NSButton!
    var page3: NSView!
    var page4: NSView!
    var page5: NSView!
    var page6: NSView!
    var page7: NSView!
    var page8: NSView!
    var page9: NSView!
    var page10: NSView!
    var page11: NSView!
    var page12: NSView!
    var dinoGameView: DinoGameView!
    var impactView: AIImpactView!
    var r1View: R1View!
    var chanView: ChanView!
    var githubView: GitHubView!
    var weatherView: WeatherEffectView!
    var devView: DevDeckView!
    var musicView: MusicDeckView!
    var marqueeView: MarqueeView!
    var activeDeckMusic = true
    var devHandleButton: DaisyButton!
    var verticalOffset: CGFloat = 0
    var devOpen = false
    var verticalAnimTimer: Timer?
    var verticalAnimStart: CFTimeInterval = 0
    var verticalAnimFrom: CGFloat = 0
    var verticalAnimTo: CGFloat = 0
    var verticalAnimDuration: Double = 0.26
    var verticalGestureActive = false
    var verticalLastTS: TimeInterval = 0
    var verticalVelocity: CGFloat = 0
    var newsView: AINewsView!
    var commandsView: CommandsView!
    var syncView: SyncView!
    var focusView: FocusView!
    var learnView: LearnView!
    var progressView: ProgressView!
    var monthView: MonthView!
    let newsFeed = AINewsFeed()
    private var infoGapTimer: Timer?
    private var dockIconButtons: [NSButton] = []
    private var dockEffects: [Int: DockEffectView] = [:]
    private var marketBurst: MarketBurstView?
    private var chanBurst: ChanBurstView?
    private var lockOverlay: PrivacyLockView?
    private var liquidShell: NotchAttachedView?
    private var liquidOverlay: LiquidIslandOverlayView?
    private var shellContent: NSView?
    private var isCollapsing = false
    private var shapeTimer: Timer?
    private var shapeStart: TimeInterval = 0
    private var shapeMode = 0 // 1 = 展开，-1 = 收回
    private var shrinkW0: CGFloat = 1
    private var shrinkH0: CGFloat = 1
    private var growW0: CGFloat = 0
    private var growH0: CGFloat = 0
    private var growDur: Double = 1.12
    private var contentMaskLayer: CAShapeLayer?
    private var isCompact = false
    private var suppressNotchHover = false
    private var pendingLockPage: Int?
    private var lockBypass = false
    private var weeklyWindow: WeeklyReportWindowController?
    let macroFeed = MacroFeed()
    var newsTimer: Timer?
    var macroTimer: Timer?
    var swipeInverted = false
    var swipeInvertItem: NSMenuItem!
    var autoShown = false
    var autoHideWork: DispatchWorkItem?
    var nextNFPPopup: Date?
    var nextFedPopup: Date?
    var nfpPopupFired = false
    var fedPopupFired = false
    var releaseTimer: Timer?
    var learnTimer: Timer?
    var progressTimer: Timer?
    var lastProgressDone: Bool?
    var dingSound: NSSound?
    var engineRoarSound: NSSound?
    var seenNews: Set<String> = []
    var newsAlertsSeeded = false
    var lastPriceAlertAt = Date.distantPast
    var lastPctAlertDay = ""
    var lastNFPActual: String?
    var lastFedSig: String?
    var settingsWindow: SettingsWindowController?
    var extensionsWindow: ExtensionsWindowController?
    var processTopPanel: ProcessTopPanelController?
    var clipboardPanel: ClipboardPanelController?
    var agendaPanel: AgendaPanelController?
    var reminderToast: ReminderToastController?
    var clipboardTimer: Timer?
    var reminderTimer: Timer?
    var localizationTimer: Timer?
    var lastClipboardCount = 0
    var lastWaterReminder: Date?
    var lastStandReminder: Date?
    var lastWaterInterval: Double = 0
    var lastStandInterval: Double = 0
    var miniCPU: Double = 0
    var miniMEM: Double = 0
    var scrollAccum: CGFloat = 0
    var lastScrollTS: TimeInterval = 0
    var pageOffset: CGFloat = 0
    var pageAnimTimer: Timer?
    var pageAnimStart: CFTimeInterval = 0
    var pageAnimFrom: CGFloat = 0
    var pageAnimTo: CGFloat = 0
    var pageAnimDuration: Double = 0.24
    var gestureActive = false
    var gestureAxis = 0 // 0 未定，1 横向，2 纵向
    var gestureLastTS: TimeInterval = 0
    var gestureVelocity: CGFloat = 0
    var gestureStartPage = 0
    var ghostLayers: [CALayer] = []
    var ghostCache: [Int: (image: CGImage, at: CFTimeInterval)] = [:]
    var ghostStartPage = 0
    var ghostDirection: CGFloat = 1
    var ghostsActive = false
    var gestureSwitched = false
    var switchLockUntil = Date.distantPast
    var scrollMonitor: Any?
    var localScrollMonitor: Any?
    var localClickMonitor: Any?
    var dinoKeyMonitor: Any?
    var batteryPct = 0
    var batteryCharging = false
    var batteryText = "电池"
    var batteryBusy = false
    var screenOffCaffeinate: Process?
    var screenOffWakeTimer: Timer?
    var screenOffWasAsleep = false
    var cpuHist: [Double] = []
    var memHist: [Double] = []
    var netInHist: [Double] = []
    var netOutHist: [Double] = []
    var batHist: [Double] = []
    var diskHist: [Double] = []
    let maxPoints = 32

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSColor.installBWGrayscaleControls()
        Daisy.theme = DaisyTheme(rawValue: SettingsStore.shared.theme) ?? .mono
        Localization.setLanguage(SettingsStore.shared.language)
        NSApp.setActivationPolicy(.accessory)
        for item in MarketCatalog.all where item.id != "index" {
            marketStates[item.id] = MarketSnapshot(price: nil, pct: nil, high: nil, low: nil, values: [])
        }
        marketFeed.onTicker = { [weak self] id, price, pct, high, low in
            self?.applyMarketTicker(id: id, price: price, pct: pct, high: high, low: low)
        }
        marketFeed.onKlines = { [weak self] id, closes in
            self?.applyMarketKlines(id: id, closes: closes)
        }
        newsFeed.onItems = { [weak self] items, ok in
            self?.newsView.update(items: items, ok: ok)
            InfoGapStore.shared.updateLatest(items: items)
            self?.impactView?.updateLiveSignal(items: items)
            self?.handleNewsAlerts(items)
            self?.learnView?.refreshIfReport()
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
                self?.learnView?.refreshIfReport()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) { [weak self] in
                self?.learnView?.refreshIfReport()
            }
        }
        calendarFeed.onData = { [weak self] data in
            guard let self = self else { return }
            guard let data = data else {
                if self.calendarData == nil { self.newsView.updateMacroCalendar(nil) }
                return
            }
            self.calendarData = data
            self.calendarFired = self.calendarFired.intersection(Set(data.events.map({ $0.id })))
            self.newsView.updateMacroCalendar(data)
        }
        macroFeed.onData = { [weak self] nfp, fed in
            guard let self = self else { return }
            self.newsView.updateMacro(nfp: nfp, fed: fed)
            self.learnView?.setReportMacro(nfp: nfp, fed: fed)
            self.handleMacroAlerts(nfp: nfp, fed: fed)
            self.updateSchedule(nfp: nfp, fed: fed)
        }
        buildPanel()
        // 桌面切换 / 全屏切换 / 显示器变化后，把常驻胶囊重新提到当前空间最前，避免被系统留在旧桌面
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(spaceDidChange), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(spaceDidChange), name: NSWorkspace.didWakeNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(appActivated), name: NSWorkspace.didActivateApplicationNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(screenParamsChanged), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        learnView.newsProvider = { [weak self] in self?.newsView.reportItems() ?? [] }
        focusView.onFinished = { [weak self] msg in
            guard let self = self else { return }
            // 先弹出来，再响；避免“先听到叮、后看到面板”
            self.autoPopupFocus(msg)
            self.playConfiguredSound()
            self.updateTodaySummary()
        }
        seenNews = Set(UserDefaults.standard.stringArray(forKey: "ns.seenNews") ?? [])
        newsAlertsSeeded = !seenNews.isEmpty
        setupStatusItem()
        NotificationCenter.default.addObserver(self, selector: #selector(applySettings), name: .notchSettingsChanged, object: nil)
        newsView.onMacroNeeded = { [weak self] in
            self?.macroFeed.fetch()
            self?.calendarFeed.fetch()
        }
        macroFeed.fetch()
        calendarFeed.fetch()
        newsFeed.fetch()
        R1PaperEngine.shared.onUpdate = { [weak self] in self?.r1View?.reload() }
        R1PaperEngine.shared.onSignal = { [weak self] ev in self?.handleR1Signal(ev) }
        R1PaperEngine.shared.start()
        ChanEngine.shared.onUpdate = { [weak self] in self?.chanView?.reload() }
        ChanEngine.shared.onSignal = { [weak self] sym, point in self?.handleChanSignal(sym: sym, point: point) }
        ChanEngine.shared.start()
        newsTimer = Timer.scheduledTimer(timeInterval: 300, target: self, selector: #selector(fetchNews), userInfo: nil, repeats: true)
        if let nt = newsTimer { RunLoop.main.add(nt, forMode: .common) }
        macroTimer = Timer.scheduledTimer(timeInterval: 300, target: self, selector: #selector(fetchMacro), userInfo: nil, repeats: true)
        if let mt = macroTimer { RunLoop.main.add(mt, forMode: .common) }
        releaseTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(checkReleases), userInfo: nil, repeats: true)
        if let rt = releaseTimer { RunLoop.main.add(rt, forMode: .common) }
        learnTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(checkDailyLearn), userInfo: nil, repeats: true)
        if let lt = learnTimer { RunLoop.main.add(lt, forMode: .common) }
        checkDailyLearn()
        infoGapTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(checkDailyInfoGap), userInfo: nil, repeats: true)
        if let it = infoGapTimer { RunLoop.main.add(it, forMode: .common) }
        checkDailyInfoGap()
        progressTimer = Timer.scheduledTimer(timeInterval: 0.25, target: self, selector: #selector(pollProgress), userInfo: nil, repeats: true)
        if let pt = progressTimer { RunLoop.main.add(pt, forMode: .common) }
        pollProgress()
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_MACRO"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                guard let self = self else { return }
                self.setPage(2, animated: false)
                self.newsView.selectMacro()
                if let screen = NSScreen.main ?? NSScreen.screens.first { self.showPanel(on: screen) }
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_RELEASE"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                self?.autoPopup(name: "非农数据公布（测试）", force: true)
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_GITHUB"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                guard let self = self else { return }
                self.setPage(7, animated: false)
                if let screen = NSScreen.main ?? NSScreen.screens.first { self.showPanel(on: screen) }
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_SYNC"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                guard let self = self else { return }
                self.setPage(6, animated: false)
                if let screen = NSScreen.main ?? NSScreen.screens.first { self.showPanel(on: screen) }
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_COMMANDS"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                guard let self = self else { return }
                self.setPage(5, animated: false)
                if let screen = NSScreen.main ?? NSScreen.screens.first { self.showPanel(on: screen) }
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_FOCUS"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                guard let self = self else { return }
                self.setPage(4, animated: false)
                if let screen = NSScreen.main ?? NSScreen.screens.first { self.showPanel(on: screen) }
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_PRICE"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                self?.autoPopupPrice("BTC 突破 $46,000")
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_KEYWORD"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) { [weak self] in
                self?.autoPopupKeyword(keyword: "OpenAI")
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_OPEN_SETTINGS"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                self?.openSettings()
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_PROGRESS_ALERT"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                self?.testProgressAlert()
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_QUIZ"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) { [weak self] in
                guard let self = self else { return }
                self.setPage(3, animated: false)
                self.learnView.selectToday()
                if let screen = NSScreen.main ?? NSScreen.screens.first { self.showPanel(on: screen) }
                self.learnView.startQuiz()
            }
        }
        if ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_LEARN"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                self?.autoPopupLearn(force: true)
            }
        }
        if let q = ProcessInfo.processInfo.environment["NOTCHSTATS_TEST_SEARCH"] {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                guard let self = self else { return }
                self.setPage(2, animated: false)
                self.newsView.performSearch(q)
                if let screen = NSScreen.main ?? NSScreen.screens.first { self.showPanel(on: screen) }
            }
        }
        timer = Timer.scheduledTimer(timeInterval: 2.0, target: self, selector: #selector(sample), userInfo: nil, repeats: true)
        if let t = timer { RunLoop.main.add(t, forMode: .common) }
        applySettings()
        startClipboardMonitor()
        startReminderTimer()
        updateStatusItem()
        startLocalization()
        Localization.applyAll()
        applyLocalization()
        let hover = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(poll), userInfo: nil, repeats: true)
        RunLoop.main.add(hover, forMode: .common)
        scrollMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.scrollWheel]) { [weak self] event in
            guard let self = self, self.panel.isVisible, !self.isCompact else { return }
            // 鼠标在弹窗内时由本地事件处理，全局只兜底“鼠标在刘海上”的滑动
            if self.panel.frame.contains(NSEvent.mouseLocation) { return }
            self.handleScroll(event)
        }
        // 本地监听：即使鼠标在滚动文本/新闻详情里，也能横向滑动切页（不依赖某个子视图冒泡）
        localScrollMonitor = NSEvent.addLocalMonitorForEvents(matching: [.scrollWheel]) { [weak self] event in
            guard let self = self, self.panel.isVisible, !self.isCompact else { return event }
            let dx = event.scrollingDeltaX, dy = event.scrollingDeltaY
            if abs(dx) < abs(dy) * 1.15 {
                // 竖向：可滚动内容优先滚动；页面空白/标题/开发台把手/开发台内才响应上下翻层
                if self.shouldHandleVerticalScroll() {
                    self.handleScroll(event)
                    return nil
                }
                return event
            }
            self.handleScroll(event)
            return nil
        }
        // 本地监听：双击雪堆/雪花清除积雪
        // 小恐龙：空格 / ↑ 跳跃或重开（只在游戏页消费按键）
        dinoKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { [weak self] event in
            guard let self = self, self.panel.isVisible, !self.isCompact, self.page == 11 else { return event }
            if event.keyCode == 49 || event.keyCode == 126 {
                self.dinoGameView?.jumpOrStart()
                return nil
            }
            return event
        }
        localClickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown]) { [weak self] event in
            guard let self = self, self.panel.isVisible, event.window === self.panel, event.clickCount == 2,
                  let wv = self.weatherView else { return event }
            let p = wv.convert(event.locationInWindow, from: nil)
            if wv.isPointOnSnow(p) {
                wv.clearSnow()
                return nil
            }
            return event
        }
    }

    func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let b = statusItem.button {
            if let img = NSImage(systemSymbolName: "chart.bar.xaxis", accessibilityDescription: "NotchStats") {
                img.isTemplate = true
                b.image = img
            } else { b.title = "◔" }
            b.toolTip = "NotchStats：鼠标移到刘海查看 BTC / CPU / 内存 / 网速 / 电量 / 磁盘"
        }
        let menu = NSMenu()
        let tip = NSMenuItem(title: "NotchStats：鼠标移到屏幕顶部中间（刘海）", action: nil, keyEquivalent: "")
        tip.isEnabled = false; menu.addItem(tip)
        let versionItem = NSMenuItem(title: "当前构建：\(currentBuildVersion())", action: nil, keyEquivalent: "")
        versionItem.isEnabled = false; menu.addItem(versionItem)
        menu.addItem(.separator())
        let settingsItem = NSMenuItem(title: "设置…", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)
        let extItem = NSMenuItem(title: "扩展中心…", action: #selector(openExtensions), keyEquivalent: "")
        extItem.target = self
        menu.addItem(extItem)
        let tradeItem = NSMenuItem(title: "打开 NotchTrade 看盘终端", action: #selector(openNotchTrade), keyEquivalent: "")
        tradeItem.target = self
        menu.addItem(tradeItem)
        menu.addItem(.separator())
        let q = NSMenuItem(title: "退出NotchStats", action: #selector(quit), keyEquivalent: "q")
        menu.addItem(q)
        statusItem.menu = menu
    }

    func buildPanel() {
        panel = KeyPanel(contentRect: NSRect(x: 0, y: 0, width: 430, height: 518),
                         styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.isFloatingPanel = true
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.level = .statusBar
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.becomesKeyOnlyIfNeeded = false
        panel.alphaValue = 0

        let root = NSView(frame: NSRect(x: 0, y: 0, width: 430, height: 518))
        root.wantsLayer = true
        root.layer?.backgroundColor = NSColor.clear.cgColor
        root.layer?.cornerRadius = 0
        root.layer?.masksToBounds = false
        panel.contentView = root

        // 吸附式黑色外壳：顶部中间一小段连接片贴着刘海，下面是正常面板，不做巨型胶囊
        let shell = NotchAttachedView(frame: root.bounds)
        shell.autoresizingMask = []
        root.addSubview(shell)
        liquidShell = shell

        // 纯黑内容层：原生灵动岛不是灰色毛玻璃卡片，而是黑色主体里的内容
        let blur = NSView(frame: NSRect(x: 0, y: 0, width: 430, height: 506))
        blur.autoresizingMask = []
        blur.appearance = NSAppearance(named: .darkAqua)
        blur.wantsLayer = true
        blur.layer?.backgroundColor = NSColor(calibratedWhite: 0.006, alpha: 1).cgColor
        blur.layer?.cornerRadius = 20
        blur.layer?.masksToBounds = true
        blur.alphaValue = 1
        // 内容裁剪遮罩跟着液体主体走，展开时内容从水里逐渐露出来
        let mask = CAShapeLayer()
        mask.frame = blur.bounds
        mask.fillColor = NSColor.white.cgColor
        mask.path = CGPath(roundedRect: blur.bounds, cornerWidth: 20, cornerHeight: 20, transform: nil)
        blur.layer?.mask = mask
        contentMaskLayer = mask
        root.addSubview(blur)
        shellContent = blur

        let headerIcon = AIHeaderLogoView(frame: NSRect(x: 13, y: 473, width: 24, height: 24))
        blur.addSubview(headerIcon)

        let header = NSTextField(labelWithString: "NotchStats")
        header.font = NSFont.systemFont(ofSize: 13.0, weight: .bold)
        header.textColor = .white
        header.frame = NSRect(x: 42, y: 474, width: 76, height: 20)
        blur.addSubview(header)

        headerSummaryLabel = NSTextField(labelWithString: "实时 · 2s")
        headerSummaryLabel.font = NSFont.systemFont(ofSize: 9)
        headerSummaryLabel.textColor = Daisy.muted
        headerSummaryLabel.frame = NSRect(x: 316, y: 477, width: 100, height: 14)
        headerSummaryLabel.alignment = .right
        headerSummaryLabel.lineBreakMode = .byTruncatingTail
        blur.addSubview(headerSummaryLabel)

        // 分页容器：page1 系统，page2 行情；左右滑动切换
        pageClip = NSView(frame: NSRect(x: 0, y: 0, width: 430, height: 466))
        pageClip.wantsLayer = true
        pageClip.layer?.masksToBounds = true
        blur.addSubview(pageClip)

        page1 = NSView(frame: NSRect(x: 0, y: 0, width: 430, height: 466))
        page2 = NSView(frame: NSRect(x: 430, y: 0, width: 430, height: 466))
        page3 = NSView(frame: NSRect(x: 860, y: 0, width: 430, height: 466))
        page4 = NSView(frame: NSRect(x: 1290, y: 0, width: 430, height: 466))
        page5 = NSView(frame: NSRect(x: 1720, y: 0, width: 430, height: 466))
        page6 = NSView(frame: NSRect(x: 2150, y: 0, width: 430, height: 466))
        page7 = NSView(frame: NSRect(x: 2580, y: 0, width: 430, height: 466))
        page8 = NSView(frame: NSRect(x: 3010, y: 0, width: 430, height: 466))
        page9 = NSView(frame: NSRect(x: 3440, y: 0, width: 430, height: 466))
        page10 = NSView(frame: NSRect(x: 3870, y: 0, width: 430, height: 466))
        page11 = NSView(frame: NSRect(x: 4300, y: 0, width: 430, height: 466))
        page12 = NSView(frame: NSRect(x: 4730, y: 0, width: 430, height: 466))
        pageClip.addSubview(page1)
        pageClip.addSubview(page2)
        pageClip.addSubview(page3)
        pageClip.addSubview(page4)
        pageClip.addSubview(page5)
        pageClip.addSubview(page6)
        pageClip.addSubview(page7)
        pageClip.addSubview(page8)
        pageClip.addSubview(page9)
        pageClip.addSubview(page10)
        pageClip.addSubview(page11)
        pageClip.addSubview(page12)
        [page1, page2, page3, page4, page5, page6, page7, page8, page9, page10, page11, page12].forEach { v in
            v?.wantsLayer = true
            v?.layer?.backgroundColor = NSColor.clear.cgColor
        }

        devView = DevDeckView(frame: NSRect(x: 0, y: -466, width: 430, height: 466))
        devView.wantsLayer = true
        devView.isHidden = true
        pageClip.addSubview(devView)
        musicView = MusicDeckView(frame: NSRect(x: 0, y: -466, width: 430, height: 466))
        musicView.wantsLayer = true
        musicView.isHidden = false // 默认底部是音乐台；关闭时在 y=-466，不可见
        pageClip.addSubview(musicView)
        devView.onSwitchToMusic = { [weak self] in self?.showMusicDeck() }
        musicView.onSwitchToDev = { [weak self] in self?.showDevDeck() }

        weatherView = WeatherEffectView(frame: NSRect(x: 0, y: 0, width: 430, height: 506))
        weatherView.setKind(ProcessInfo.processInfo.environment["NOTCHSTATS_EFFECT"] ?? SettingsStore.shared.backgroundEffect)
        // 把手放在雪层下方：积雪堆高时会自然被埋住，双击雪面清雪后恢复，避免双击时误触按钮
        devHandleButton = DaisyButton(title: "音乐台", symbol: "chevron.up", target: self, action: #selector(toggleDevDeck), fill: Daisy.secondary)
        devHandleButton.frame = NSRect(x: 179, y: 4, width: 72, height: 18)
        devHandleButton.toolTip = "上滑或点击打开开发台；下滑或点击返回"
        blur.addSubview(devHandleButton)
        weatherView.autoresizingMask = []
        blur.addSubview(weatherView)

        newsView = AINewsView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        page3.addSubview(newsView)

        learnView = LearnView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        page4.addSubview(learnView)

        focusView = FocusView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        page5.addSubview(focusView)

        commandsView = CommandsView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        page6.addSubview(commandsView)

        syncView = SyncView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        syncView.onStartAgents = { [weak self] in self?.launchAgents() }
        page7.addSubview(syncView)

        githubView = GitHubView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        page8.addSubview(githubView)

        impactView = AIImpactView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        page9.addSubview(impactView)
        impactView.onOpenNews = { [weak self] in self?.setPage(2) }
        impactView.onOpenWeekly = { [weak self] in self?.showWeeklyReport() }

        r1View = R1View(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        r1View.onOpenTrade = { [weak self] in self?.launchNotchTrade(symbol: nil, interval: "15m") }
        page10.addSubview(r1View)

        chanView = ChanView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        chanView.onOpenTrade = { [weak self] in
            guard let self = self else { return }
            self.launchNotchTrade(symbol: self.chanView.currentSymbol, interval: self.chanView.currentInterval)
        }
        page11.addSubview(chanView)
        dinoGameView = DinoGameView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        page12.addSubview(dinoGameView)

        progressView = ProgressView(frame: NSRect(x: 12, y: 438, width: 406, height: 26))
        page1.addSubview(progressView)

        let schoolLogo = SchoolLogoView(frame: NSRect(x: 12, y: 409, width: 38, height: 28))
        page1.addSubview(schoolLogo)

        marqueeView = MarqueeView(frame: NSRect(x: 54, y: 412, width: 126, height: 22))
        marqueeView.setText(SettingsStore.shared.marqueeText)
        page1.addSubview(marqueeView)

        let examCountdown = CountdownPillView(frame: NSRect(x: 184, y: 412, width: 110, height: 22), kind: .exam)
        page1.addSubview(examCountdown)
        let vacationCountdown = CountdownPillView(frame: NSRect(x: 298, y: 412, width: 120, height: 22), kind: .vacation)
        page1.addSubview(vacationCountdown)

        btcCard = MarketCardView(frame: NSRect(x: 12, y: 334, width: 406, height: 74))
        page1.addSubview(btcCard)

        btcDetail = MarketDetailView(frame: NSRect(x: 12, y: 12, width: 406, height: 404))
        btcDetail.onSelect = { [weak self] id in
            self?.btcDetail.showAlert("")
            self?.selectMarket(id)
        }
        page2.addSubview(btcDetail)
        selectMarket("index")
        refreshMarketViews(id: "btc")

        let w: CGFloat = 198
        cpuCard = CardView(frame: NSRect(x: 12, y: 224, width: w, height: 108), title: "CPU · M5", color: Daisy.primary, icon: "cpu", showM5Chip: true)
        memCard = CardView(frame: NSRect(x: 220, y: 224, width: w, height: 108), title: "内存", color: Daisy.secondary, icon: "memorychip")
        netCard = CardView(frame: NSRect(x: 12, y: 108, width: w, height: 108), title: "网络", color: Daisy.success, twoSeries: true, icon: "wifi")
        batCard = CardView(frame: NSRect(x: 220, y: 108, width: w, height: 108), title: "电量", color: Daisy.success, icon: "battery.75")
        batCard.spark.filled = false
        diskCard = CardView(frame: NSRect(x: 92, y: 0, width: 160, height: 100), title: "磁盘", color: Daisy.accent, icon: "internaldrive")
        diskCard.spark.filled = false
        monthView = MonthView(frame: NSRect(x: 260, y: 0, width: 158, height: 100))
        [cpuCard, memCard, netCard, batCard, diskCard, monthView].forEach { page1.addSubview($0) }

        // 内存卡片右上角：安全整理（只正常退出勾选的 App；不删文件）
        memCleanButton = DaisyButton(title: "整理内存", symbol: "sparkles", target: self, action: #selector(openMemoryManager), fill: Daisy.secondary)
        memCleanButton.frame = NSRect(x: 110, y: 82, width: 78, height: 20)
        memCleanButton.toolTip = "安全退出不用的 App，释放运行内存；不删除任何文件、不强制杀进程；NotchStats / DSH / Codex / 终端 / Finder 受保护"
        memCard.addSubview(memCleanButton)

        // 左下角：熄屏省电 + 休眠（原 NotchSleep 的功能合并进来）
        screenOffButton = DaisyButton(title: "熄屏", symbol: "display", target: self, action: #selector(screenOffNow), fill: Daisy.primary)
        screenOffButton.frame = NSRect(x: 12, y: 52, width: 68, height: 34)
        screenOffButton.toolTip = "关闭屏幕并保持后台运行；移动鼠标或按任意键唤醒"
        page1.addSubview(screenOffButton)

        sleepButton = DaisyButton(title: "休眠", symbol: "moon.fill", target: self, action: #selector(sleepNow), fill: Daisy.secondary)
        sleepButton.frame = NSRect(x: 12, y: 10, width: 68, height: 34)
        sleepButton.toolTip = "让 Mac 立即休眠"
        page1.addSubview(sleepButton)

        // 页码点（悬停说明 + 可点击切换）
        gearButton = NSButton(title: "", target: self, action: #selector(openSettings))
        gearButton.isBordered = false
        gearButton.image = NSImage(systemSymbolName: "gearshape.fill", accessibilityDescription: "设置")
        gearButton.imageScaling = .scaleProportionallyDown
        gearButton.contentTintColor = NSColor.white.withAlphaComponent(0.55)
        gearButton.frame = NSRect(x: 118, y: 475, width: 16, height: 16)
        gearButton.toolTip = "设置（声音 / 自动弹窗 / 刷新间隔）"
        blur.addSubview(gearButton)

        func makeDock(_ symbol: String, _ tip: String, _ action: Selector) -> NSButton {
            let b = NSButton(title: "", target: self, action: action)
            b.isBordered = false
            b.focusRingType = .none
            b.wantsLayer = true
            b.layer?.cornerRadius = 7
            b.image = NSImage(systemSymbolName: symbol, accessibilityDescription: tip)
            b.imageScaling = .scaleProportionallyDown
            b.contentTintColor = NSColor.white.withAlphaComponent(0.46)
            b.toolTip = tip
            return b
        }
        let dockButtons: [(String, String, Selector)] = [
            ("square.grid.2x2.fill", "总览（第 1 页）", #selector(showSystemPage)),
            ("chart.line.uptrend.xyaxis", "行情（第 2 页）", #selector(showMarketPage)),
            ("newspaper.fill", "AI 新闻（第 3 页）", #selector(showNewsPage)),
            ("book.fill", "AI 学习（第 4 页）", #selector(showLearnPage)),
            ("timer", "专注（第 5 页）", #selector(showFocusPage)),
            ("terminal.fill", "常用指令（第 6 页）", #selector(showCommandsPage)),
            ("person.2.fill", "协作工位（第 7 页）", #selector(showSyncPage)),
            ("chevron.left.forwardslash.chevron.right", "GitHub 发现（第 8 页）", #selector(showGitHubPage)),
            ("globe", "AI 影响（第 9 页）", #selector(showImpactPage)),
            ("bolt.fill", "R1 纸面（第 10 页）", #selector(showR1Page)),
            ("chart.xyaxis.line", "缠论结构（第 11 页）", #selector(showChanPage)),
            ("flame.fill", "BTC 盘口热力图（在 NotchTrade 打开）", #selector(openBTCHeatmap)),
            ("gamecontroller.fill", "小恐龙（跳仙人掌）", #selector(showDinoPage))
        ]
        var built: [NSButton] = []
        for (i, spec) in dockButtons.enumerated() {
            let b = makeDock(spec.0, spec.1, spec.2)
            if i == 7, let gh = loadGitHubLogo() { b.image = gh }
            b.frame = NSRect(x: 136 + CGFloat(i) * 16, y: 474, width: 16, height: 16)
            if i == 1 {
                b.image = nil
                let mb = MarketBurstView(frame: NSRect(x: b.frame.midX - 32, y: b.frame.midY - 32, width: 64, height: 64))
                mb.setActive(page == 1)
                marketBurst = mb
            }
            if i == 10 {
                b.image = nil
                let cb = ChanBurstView(frame: NSRect(x: b.frame.midX - 26, y: b.frame.midY - 40, width: 112, height: 80))
                cb.setActive(page == 10)
                chanBurst = cb
            }
            if let kind = dockEffectKind(i) {
                b.image = nil
                let fx = DockEffectView(frame: b.bounds, kind: kind)
                b.addSubview(fx)
                dockEffects[i] = fx
            }
            blur.addSubview(b)
            built.append(b)
        }
        dot1 = built[0]; dot2 = built[1]; dot3 = built[2]; dot4 = built[3]
        dot5 = built[4]; dot6 = built[5]; dot7 = built[6]; dot8 = built[7]; dot9 = built[8]; dot10 = built[9]; dot11 = built[10]
        dockIconButtons = built
        if let mb = marketBurst { blur.addSubview(mb, positioned: .above, relativeTo: built.first) }
        if let cb = chanBurst { blur.addSubview(cb, positioned: .above, relativeTo: built.first) }
        liquidOverlay = nil

        panel.onScroll = { [weak self] event in self?.handleScroll(event) }
        updateDots()
        updateTodaySummary()
        sample()
    }

    func updateDots() {
        gearButton?.isHidden = page != 0
        let dots: [NSButton?] = [dot1, dot2, dot3, dot4, dot5, dot6, dot7, dot8, dot9, dot10, dot11]
        for (i, d) in dots.enumerated() {
            let active = i == page
            d?.title = ""
            d?.contentTintColor = active ? Daisy.primary : NSColor.white.withAlphaComponent(0.46)
            d?.layer?.backgroundColor = active ? Daisy.primary.withAlphaComponent(0.18).cgColor : NSColor.clear.cgColor
            d?.layer?.borderWidth = active ? 0.8 : 0
            d?.layer?.borderColor = active ? Daisy.primary.withAlphaComponent(0.55).cgColor : nil
        }
        for (i, fx) in dockEffects { fx.setActive(i == page) }
        marketBurst?.setActive(page == 1)
        chanBurst?.setActive(page == 10)
    }

    /// 系统页顶栏复用现有空白，显示学习、番茄和下一项宏观事件，不额外占页面高度。
    func updateTodaySummary() {
        guard headerSummaryLabel != nil else { return }
        guard page == 0 else {
            headerSummaryLabel.stringValue = "实时 · 2s"
            headerSummaryLabel.textColor = Daisy.muted
            return
        }
        let total = LearningLibrary.shared.days.count
        let learned = LearningLibrary.shared.days.indices.filter { LearnStore.shared.isDayDone("day-\($0)") }.count
        let now = Date()
        let next = [nextNFPPopup, nextFedPopup].compactMap { $0 }.filter { $0 > now }.min()
        let macro: String
        if let next = next {
            let seconds = next.timeIntervalSince(now)
            if seconds < 3600 { macro = "宏观 \(max(1, Int(ceil(seconds / 60))))分" }
            else if seconds < 86400 { macro = "宏观 \(max(1, Int(ceil(seconds / 3600))))小时" }
            else { macro = "宏观 \(Int(ceil(seconds / 86400)))天" }
        } else {
            macro = "宏观 —"
        }
        headerSummaryLabel.stringValue = "TS \(learned)/\(total) · \(macro)"
        headerSummaryLabel.textColor = Daisy.muted
    }

    @objc func showSystemPage() { setPage(0) }
    @objc func showMarketPage() { setPage(1) }
    @objc func showNewsPage() { setPage(2) }
    @objc func showLearnPage() { setPage(3) }
    @objc func showFocusPage() { setPage(4) }
    @objc func showCommandsPage() { setPage(5) }
    @objc func showSyncPage() { setPage(6) }
    @objc func showGitHubPage() { setPage(7) }
    @objc func showImpactPage() { setPage(8) }
    @objc func showR1Page() { setPage(9) }
    @objc func showChanPage() { setPage(10) }
    @objc func showDinoPage() { setPage(11) }

    @objc func toggleSwipeInverted() {
        swipeInverted.toggle()
        UserDefaults.standard.set(swipeInverted, forKey: "notchstats.swipeInverted")
        swipeInvertItem.state = swipeInverted ? .on : .off
    }

    @objc func openSettings() {
        hidePanel()
        if settingsWindow == nil {
            let c = SettingsWindowController()
            c.onTestSound = { [weak self] in self?.playConfiguredSound(force: true) }
            c.onTestComplete = { [weak self] in self?.testProgressAlert() }
            c.onInstallUpdate = { [weak self] in self?.installWorkspaceUpdate() }
            c.onOpenExtensions = { [weak self] in self?.openExtensions() }
            c.onLanguageChanged = { [weak self] in self?.relaunchForTheme() }
            c.onLaunchToggle = { on in
                do {
                    if on { try SMAppService.mainApp.register() }
                    else { try SMAppService.mainApp.unregister() }
                    return nil
                } catch {
                    return "设置失败：\(error.localizedDescription)（先把 App 放到 ~/Applications 或 /Applications 再试）"
                }
            }
            settingsWindow = c
        }
        settingsWindow?.show()
        DispatchQueue.main.async { [weak self] in self?.applyLocalization() }
    }

    // MARK: 扩展中心 / 迷你模式 / 剪贴板 / 提醒
    @objc func openNotchTrade() { launchNotchTrade(symbol: nil, interval: nil) }
    @objc func openBTCHeatmap() { launchNotchTrade(symbol: "BTCUSDT", interval: "15m", heatmap: true) }

    func launchNotchTrade(symbol: String?, interval: String?, heatmap: Bool = false) {
        let path = NSHomeDirectory() + "/Applications/NotchTrade.app"
        let url = URL(fileURLWithPath: path)
        let ud = UserDefaults(suiteName: "com.notchtrade.app")
        if let s = symbol { ud?.set(s, forKey: "notchtrade.pendingSymbol") } else { ud?.removeObject(forKey: "notchtrade.pendingSymbol") }
        if let tf = interval { ud?.set(tf, forKey: "notchtrade.pendingInterval") } else { ud?.removeObject(forKey: "notchtrade.pendingInterval") }
        if heatmap { ud?.set(true, forKey: "notchtrade.pendingHeatmap") } else { ud?.removeObject(forKey: "notchtrade.pendingHeatmap") }
        suppressNotchHover = true
        hidePanel()
        guard FileManager.default.fileExists(atPath: path) else {
            let alert = NSAlert()
            alert.messageText = "没找到 NotchTrade"
            alert.informativeText = "请先在项目目录运行 ./tools/install-trade 安装看盘终端。"
            alert.addButton(withTitle: "好的")
            alert.window.level = .statusBar
            alert.window.orderFrontRegardless()
            _ = alert.runModal()
            return
        }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration()) { _, _ in }
    }

    @objc func openExtensions() {
        hidePanel()
        if extensionsWindow == nil {
            let w = ExtensionsWindowController()
            w.onOpenProcessTop = { [weak self] in
                if self?.processTopPanel == nil { self?.processTopPanel = ProcessTopPanelController() }
                self?.processTopPanel?.show()
            }
            w.onOpenClipboard = { [weak self] in
                if self?.clipboardPanel == nil { self?.clipboardPanel = ClipboardPanelController() }
                self?.clipboardPanel?.show()
            }
            w.onOpenAgenda = { [weak self] in
                if self?.agendaPanel == nil { self?.agendaPanel = AgendaPanelController() }
                self?.agendaPanel?.show()
            }
            w.onThemeChanged = { [weak self] in self?.relaunchForTheme() }
            extensionsWindow = w
        }
        extensionsWindow?.show()
        DispatchQueue.main.async { [weak self] in self?.applyLocalization() }
    }

    private func relaunchForTheme() {
        let cfg = NSWorkspace.OpenConfiguration()
        cfg.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: cfg) { _, _ in
            DispatchQueue.main.async { NSApp.terminate(nil) }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { NSApp.terminate(nil) }
    }

    private func startLocalization() {
        localizationTimer?.invalidate()
        let t = Timer(timeInterval: 0.35, repeats: true) { [weak self] _ in self?.applyLocalization() }
        RunLoop.main.add(t, forMode: .common)
        localizationTimer = t
    }

    func applyLocalization() {
        guard Localization.language == "en" else { return }
        Localization.applyAll()
        if let menu = statusItem?.menu { Localization.apply(menu: menu) }
        if let b = statusItem?.button, let tip = b.toolTip { let n = Localization.t(tip); if n != tip { b.toolTip = n } }
    }

    func updateStatusItem() {
        guard let b = statusItem?.button else { return }
        let s = SettingsStore.shared
        if s.miniMode {
            b.image = nil
            b.font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .medium)
            b.title = String(format: "C%.0f%% M%.0f%%", miniCPU, miniMEM)
            b.toolTip = String(format: "NotchStats · CPU %.0f%% · 内存 %.0f%%（菜单栏迷你模式）", miniCPU, miniMEM)
        } else {
            if let img = NSImage(systemSymbolName: "chart.bar.xaxis", accessibilityDescription: "NotchStats") {
                img.isTemplate = true
                b.image = img
            }
            b.title = ""
            b.toolTip = "NotchStats：鼠标移到刘海查看 BTC / CPU / 内存 / 网速 / 电量 / 磁盘"
        }
    }

    private func startClipboardMonitor() {
        lastClipboardCount = NSPasteboard.general.changeCount
        clipboardTimer?.invalidate()
        let t = Timer(timeInterval: 0.7, repeats: true) { [weak self] _ in self?.pollClipboard() }
        RunLoop.main.add(t, forMode: .common)
        clipboardTimer = t
    }

    private func pollClipboard() {
        guard SettingsStore.shared.clipboardEnabled else { lastClipboardCount = NSPasteboard.general.changeCount; return }
        let pb = NSPasteboard.general
        let count = pb.changeCount
        guard count != lastClipboardCount else { return }
        lastClipboardCount = count
        let types = pb.types ?? []
        // 密码管理器通常用 Concealed/Transient 标记；这类内容不记录
        if types.contains(NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType")) ||
            types.contains(NSPasteboard.PasteboardType("org.nspasteboard.TransientType")) { return }
        if let str = pb.string(forType: .string) {
            ClipboardHistoryStore.shared.add(str)
        }
    }

    private func startReminderTimer() {
        lastWaterReminder = Date()
        lastStandReminder = Date()
        lastWaterInterval = SettingsStore.shared.waterInterval
        lastStandInterval = SettingsStore.shared.standInterval
        reminderTimer?.invalidate()
        let t = Timer(timeInterval: 20.0, repeats: true) { [weak self] _ in self?.checkReminders() }
        RunLoop.main.add(t, forMode: .common)
        reminderTimer = t
    }

    private func checkReminders() {
        let s = SettingsStore.shared
        let now = Date()
        if s.waterInterval > 0 {
            if lastWaterReminder == nil { lastWaterReminder = now }
            if let last = lastWaterReminder, now.timeIntervalSince(last) >= s.waterInterval * 60 {
                lastWaterReminder = now
                showReminder(title: "喝水提醒", message: "起来喝口水，顺便活动一下肩膀。")
            }
        }
        if s.standInterval > 0 {
            if lastStandReminder == nil { lastStandReminder = now }
            if let last = lastStandReminder, now.timeIntervalSince(last) >= s.standInterval * 60 {
                lastStandReminder = now
                showReminder(title: "久坐护眼提醒", message: "站起来走两分钟，看看远处，让眼睛休息一下。")
            }
        }
    }

    private func showReminder(title: String, message: String) {
        if reminderToast == nil { reminderToast = ReminderToastController() }
        reminderToast?.show(title: title, message: message)
        playConfiguredSound()
    }

    /// 从设置页调用项目安装脚本；脚本脱离当前进程运行，安装完成后会重新打开 App。
    func installWorkspaceUpdate() -> String? {
        let root = NSHomeDirectory() + "/NotchStats"
        let script = root + "/scripts/build.sh"
        guard FileManager.default.isExecutableFile(atPath: script) else {
            return "找不到可运行的安装脚本：\(script)"
        }
        let command = "cd '\(root)' && nohup /bin/bash './scripts/build.sh' > /private/tmp/notchstats-update.log 2>&1 &"
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/zsh")
        p.arguments = ["-lc", command]
        do {
            try p.run()
            p.waitUntilExit()
            guard p.terminationStatus == 0 else { return "无法启动更新脚本（退出码 \(p.terminationStatus)）" }
        } catch {
            return "无法启动更新脚本：\(error.localizedDescription)"
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { NSApp.terminate(nil) }
        return nil
    }

    private func runOpen(_ arguments: [String]) -> Error? {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        p.arguments = arguments
        do {
            try p.run()
            p.waitUntilExit()
            if p.terminationStatus != 0 {
                return NSError(domain: "NotchStats.Open", code: Int(p.terminationStatus), userInfo: [NSLocalizedDescriptionKey: "open 返回错误码 \(p.terminationStatus)"])
            }
            return nil
        } catch {
            return error
        }
    }

    /// 协作工位启动按钮：拉起 DSH 和 Terminal 中的 Codex CLI，并播放本地发动机轰鸣。
    func launchAgents() -> String? {
        let dsh = "/Applications/DeepSeek Harness.app"
        let terminal = "/System/Applications/Utilities/Terminal.app"
        let root = NSHomeDirectory() + "/NotchStats"
        let script = root + "/scripts/start-codex.command"
        guard FileManager.default.fileExists(atPath: dsh) else { return "找不到 DeepSeek Harness" }
        guard FileManager.default.isExecutableFile(atPath: script) else { return "找不到 Codex 启动脚本" }

        if let error = runOpen(["-a", dsh]) {
            return "启动 DSH 失败：\(error.localizedDescription)"
        }
        if let error = runOpen(["-a", terminal, script]) {
            return "启动 Codex CLI 失败：\(error.localizedDescription)"
        }
        playEngineRoar()
        return nil
    }

    func playEngineRoar() {
        guard let url = Bundle.main.url(forResource: "engine-roar", withExtension: "wav") else {
            NSSound.beep()
            return
        }
        let volume = max(0.15, min(1.0, SettingsStore.shared.soundVolume))
        guard let sound = NSSound(contentsOf: url, byReference: false) else {
            NSSound.beep()
            return
        }
        engineRoarSound = sound
        sound.volume = Float(volume)
        sound.loops = false
        sound.play()
    }

    /// 按设置播放提醒音：afplay 独立进程最稳，NSSound 兜底；夜间免打扰/关闭时静音
    @discardableResult
    func playConfiguredSound(force: Bool = false) -> SoundPlayResult {
        let s = SettingsStore.shared
        if !force && s.isQuietNow() { return .mutedByQuiet }
        guard s.soundName != "Off" else { return .off }
        let name = s.soundName
        let vol = max(0.1, min(1.0, s.soundVolume))
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/afplay")
        p.arguments = ["-v", String(format: "%.2f", vol), "/System/Library/Sounds/\(name).aiff"]
        do { try p.run(); return .played } catch {}
        if let sound = NSSound(named: NSSound.Name(name)) {
            dingSound = sound
            sound.volume = Float(vol)
            sound.loops = false
            if sound.play() { return .played }
        }
        NSSound.beep()
        return .played
    }

    func playDing() { playConfiguredSound() }

    @objc func applySettings() {
        let s = SettingsStore.shared
        progressView?.isHidden = !s.showProgress
        monthView?.isHidden = !s.showMonth
        weatherView?.setKind(ProcessInfo.processInfo.environment["NOTCHSTATS_EFFECT"] ?? s.backgroundEffect)
        marqueeView?.setText(s.marqueeText)
        updateStatusItem()
        if !s.biometricLock { hideLockOverlay() }
        if s.waterInterval != lastWaterInterval { lastWaterInterval = s.waterInterval; lastWaterReminder = Date() }
        if s.standInterval != lastStandInterval { lastStandInterval = s.standInterval; lastStandReminder = Date() }
        if let t = timer {
            t.invalidate()
            timer = Timer.scheduledTimer(timeInterval: max(1.0, s.btcInterval), target: self, selector: #selector(sample), userInfo: nil, repeats: true)
            if let nt = timer { RunLoop.main.add(nt, forMode: .common) }
        }
        if let t = newsTimer {
            t.invalidate()
            newsTimer = Timer.scheduledTimer(timeInterval: max(30.0, s.newsInterval), target: self, selector: #selector(fetchNews), userInfo: nil, repeats: true)
            if let nt = newsTimer { RunLoop.main.add(nt, forMode: .common) }
        }
        if let t = macroTimer {
            t.invalidate()
            macroTimer = Timer.scheduledTimer(timeInterval: max(30.0, s.macroInterval), target: self, selector: #selector(fetchMacro), userInfo: nil, repeats: true)
            if let nt = macroTimer { RunLoop.main.add(nt, forMode: .common) }
        }
    }

    @objc func pollProgress() {
        let p = ProgressStore.shared.load()
        progressView?.update(p)
        let done = p?.done ?? false
        let sig = p.map { "\($0.title)|\($0.updatedAt?.timeIntervalSince1970 ?? 0)" }
        var shouldNotify = false
        if done, let sig = sig {
            let stored = UserDefaults.standard.string(forKey: "notchstats.lastProgressNotified")
            if lastProgressDone == false {
                // 运行中从 false -> true
                shouldNotify = true
            } else if lastProgressDone == nil {
                // App 启动时已经 done：只有最近 10 分钟内完成且没通知过才补提醒
                if let u = p?.updatedAt, Date().timeIntervalSince(u) < 600, stored != sig {
                    shouldNotify = true
                }
            }
            if shouldNotify {
                UserDefaults.standard.set(sig, forKey: "notchstats.lastProgressNotified")
                handleProgressCompletion(title: p?.title ?? "任务完成")
            }
        }
        lastProgressDone = done
    }

    func handleProgressCompletion(title: String, force: Bool = false) {
        let s = SettingsStore.shared
        if !force, s.isQuietNow() {
            AlertStatusStore.shared.record(title: title, outcome: "未响：当前处于夜间免打扰时段")
            return
        }
        var popupText = "未弹窗（设置关闭）"
        if s.autoComplete || force {
            popupText = autoPopupProgress(title) ? "已弹出系统页" : "未抢占已有弹窗"
        }
        let sound = playConfiguredSound(force: force)
        let soundText: String
        switch sound {
        case .played: soundText = "提示音已播放"
        case .mutedByQuiet: soundText = "提示音被免打扰静音"
        case .off: soundText = "提示音已关闭"
        case .failed: soundText = "提示音播放失败"
        }
        AlertStatusStore.shared.record(title: title, outcome: "\(popupText)，\(soundText)")
    }

    @objc func testProgressAlert() {
        handleProgressCompletion(title: "测试：任务完成", force: true)
    }

    @objc func testDing() {
        playConfiguredSound(force: true)
    }

    func applyMarketTicker(id: String, price: Double?, pct: Double?, high: Double?, low: Double?) {
        var snapshot = marketStates[id] ?? MarketSnapshot(price: nil, pct: nil, high: nil, low: nil, values: [])
        let previous = snapshot.price
        snapshot.price = price
        snapshot.pct = pct
        snapshot.high = high
        snapshot.low = low
        marketStates[id] = snapshot
        rebuildMarketIndex()
        refreshMarketViews(id: id)
        let b = marketStates["btc"]; let g = marketStates["xau"]
        let e = marketStates["eth"]; let so = marketStates["sol"]
        newsView?.updateMacroMarket(btc: b?.price, btcPct: b?.pct, eth: e?.price, ethPct: e?.pct, sol: so?.price, solPct: so?.pct, gold: g?.price, goldPct: g?.pct)
        if id == "btc" { handlePriceAlerts(price: price, pct: pct, previous: previous) }
    }

    func applyMarketKlines(id: String, closes: [Double]) {
        var snapshot = marketStates[id] ?? MarketSnapshot(price: nil, pct: nil, high: nil, low: nil, values: [])
        snapshot.values = closes
        marketStates[id] = snapshot
        rebuildMarketIndex()
        refreshMarketViews(id: id)
    }

    func rebuildMarketIndex() {
        let crypto = MarketCatalog.all.filter { $0.symbol != nil }
        let snapshots = crypto.compactMap { marketStates[$0.id] }
        let dailyValues = snapshots.compactMap { $0.pct }
        let dailyAverage = dailyValues.isEmpty ? nil : dailyValues.reduce(0, +) / Double(dailyValues.count)
        let breadthTotal = dailyValues.count
        let breadthUp = dailyValues.filter { $0 > 0 }.count
        let btcValues = marketStates["btc"]?.values ?? []
        let btcShort = btcValues.count > 1 && btcValues[0] != 0 ? (btcValues.last! - btcValues[0]) / btcValues[0] * 100 : nil
        let goldPct = marketStates["xau"]?.pct

        func unit(_ value: Double, low: Double, high: Double) -> Double {
            max(0, min(100, (value - low) / (high - low) * 100))
        }
        var components: [(Double, Double)] = []
        if let dailyAverage = dailyAverage { components.append((unit(dailyAverage, low: -6, high: 6), 40)) }
        if breadthTotal > 0 { components.append((Double(breadthUp) / Double(breadthTotal) * 100, 25)) }
        if let btcShort = btcShort { components.append((unit(btcShort, low: -1.5, high: 1.5), 20)) }
        if let goldPct = goldPct { components.append((100 - unit(goldPct, low: -3, high: 3), 15)) }
        guard !components.isEmpty else { marketIndex = nil; return }
        let weight = components.reduce(0) { $0 + $1.1 }
        let score = components.reduce(0) { $0 + $1.0 * $1.1 } / weight
        let label: String
        if score >= 65 { label = "强势偏多" }
        else if score >= 55 { label = "偏多" }
        else if score >= 45 { label = "震荡" }
        else if score >= 35 { label = "偏空" }
        else { label = "明显偏空" }

        let arrays = snapshots.map { Array($0.values.suffix(32)) }.filter { !$0.isEmpty }
        let length = arrays.map { $0.count }.min() ?? 0
        var series: [Double] = []
        if arrays.count >= 2, length >= 2 {
            for i in 0..<length {
                let normalized = arrays.compactMap { arr -> Double? in
                    guard arr[0] != 0 else { return nil }
                    return arr[i] / arr[0] * 100
                }
                if !normalized.isEmpty { series.append(normalized.reduce(0, +) / Double(normalized.count)) }
            }
        }
        marketIndex = MarketIndexSnapshot(score: score, label: label, dailyAverage: dailyAverage,
                                          breadthUp: breadthUp, breadthTotal: breadthTotal,
                                          btcShortPct: btcShort, goldPct: goldPct, series: series)
        if selectedMarketID == "index" {
            btcDetail?.updateIndex(marketIndex, definition: MarketCatalog.definition("index"))
        }
    }

    func refreshMarketViews(id: String) {
        if id == "index" {
            if selectedMarketID == "index" { btcDetail?.updateIndex(marketIndex, definition: MarketCatalog.definition("index")) }
            return
        }
        guard let snapshot = marketStates[id] else { return }
        let definition = MarketCatalog.definition(id)
        if id == "btc", btcCard != nil { btcCard.update(snapshot, definition: definition) }
        if id == selectedMarketID, btcDetail != nil { btcDetail.update(snapshot, definition: definition) }
    }

    func selectMarket(_ id: String) {
        let definition = MarketCatalog.definition(id)
        selectedMarketID = definition.id
        btcDetail?.setSelected(definition.id)
        refreshMarketViews(id: definition.id)
    }

    @objc func fetchNews() { newsFeed.fetch() }
    @objc func fetchMacro() {
        macroFeed.fetch()
        calendarFeed.fetch()
    }

    private func applyPageFrames() {
        guard page1 != nil, page12 != nil else { return }
        let pages = [page1!, page2!, page3!, page4!, page5!, page6!, page7!, page8!, page9!, page10!, page11!, page12!]
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for (i, v) in pages.enumerated() {
            let target = NSPoint(x: CGFloat(i) * 430 - pageOffset, y: i == page ? verticalOffset : 0)
            if abs(v.frame.origin.x - target.x) > 0.01 || abs(v.frame.origin.y - target.y) > 0.01 {
                v.setFrameOrigin(target)
            }
        }
        let bottomY = verticalOffset - 466
        for dv in [devView, musicView] {
            guard let dv = dv else { continue }
            if abs(dv.frame.origin.y - bottomY) > 0.01 { dv.setFrameOrigin(NSPoint(x: 0, y: bottomY)) }
        }
        CATransaction.commit()
        updateGhostFrames()
    }

    private func stopPageAnimation() {
        pageAnimTimer?.invalidate()
        pageAnimTimer = nil
    }

    // MARK: 滑动残影
    private func capturePageClip() -> CGImage? {
        guard let clip = pageClip, clip.bounds.width > 1 else { return nil }
        guard let rep = clip.bitmapImageRepForCachingDisplay(in: clip.bounds) else { return nil }
        clip.cacheDisplay(in: clip.bounds, to: rep)
        return rep.cgImage
    }

    private func beginGhosts(startPage: Int, direction: CGFloat = 1) {
        removeGhosts()
        let atRest = abs(pageOffset - CGFloat(startPage) * 430) < 1.0
        let now = CACurrentMediaTime()
        var img: CGImage?
        if atRest, let cached = ghostCache[startPage], now - cached.at < 1.2 {
            img = cached.image
        } else {
            img = capturePageClip()
            if atRest, let captured = img { ghostCache[startPage] = (captured, now) }
        }
        guard let img = img, let clipLayer = pageClip.layer else { return }
        ghostStartPage = startPage
        ghostDirection = direction
        ghostsActive = true
        let alphas: [CGFloat] = [0.17, 0.10, 0.055]
        for (k, a) in alphas.enumerated() {
            let layer = CALayer()
            layer.contents = img
            layer.contentsGravity = .resize
            layer.isOpaque = false
            layer.opacity = Float(a)
            layer.masksToBounds = true
            layer.allowsEdgeAntialiasing = true
            layer.zPosition = CGFloat(k) * 0.01
            clipLayer.addSublayer(layer)
            ghostLayers.append(layer)
        }
        updateGhostFrames()
    }

    private func updateGhostFrames(progress: CGFloat = 0) {
        guard ghostsActive else { return }
        let baseX = CGFloat(ghostStartPage) * 430 - pageOffset
        if abs(pageOffset - CGFloat(ghostStartPage) * 430) > 0.8 {
            ghostDirection = pageOffset > CGFloat(ghostStartPage) * 430 ? 1 : -1
        }
        let alphas: [CGFloat] = [0.17, 0.10, 0.055]
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for (k, layer) in ghostLayers.enumerated() {
            let trail = ghostDirection * CGFloat(k + 1) * 24
            layer.frame = CGRect(x: baseX + trail, y: 0, width: 430, height: 466)
            let baseAlpha = k < alphas.count ? alphas[k] : 0.05
            layer.opacity = Float(baseAlpha * (1.0 - min(0.9, progress * 0.9)))
        }
        CATransaction.commit()
    }

    private func removeGhosts() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        ghostLayers.forEach { $0.removeFromSuperlayer() }
        ghostLayers.removeAll()
        ghostsActive = false
        CATransaction.commit()
    }

    private func triggerPageEffects(_ p: Int) {
        animateDockIcon(p)
        if p == 2 { newsFeed.fetch() }
        if p == 3 { learnView.refresh() }
        if p == 4 { focusView.updateCountdowns(nfp: nextNFPPopup, fed: nextFedPopup) }
        if p == 6 { syncView.refresh() }
        if p == 7 { githubView.refreshIfNeeded() }
    }

    private func animatePage(to p: Int, duration: Double = 0.24) {
        stopPageAnimation()
        let target = CGFloat(p) * 430
        let from = pageOffset
        let distance = abs(target - from)
        if distance < 0.5 {
            pageOffset = target
            removeGhosts()
            applyPageFrames()
            return
        }
        pageAnimFrom = from
        pageAnimTo = target
        pageAnimStart = CACurrentMediaTime()
        pageAnimDuration = max(0.12, min(0.32, duration * max(0.55, min(1.0, distance / 430.0))))
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let p = min(1.0, (CACurrentMediaTime() - self.pageAnimStart) / self.pageAnimDuration)
            let ease = 1.0 - pow(1.0 - p, 3.0)
            self.pageOffset = self.pageAnimFrom + (self.pageAnimTo - self.pageAnimFrom) * CGFloat(ease)
            self.applyPageFrames()
            self.updateGhostFrames(progress: CGFloat(p))
            if p >= 1.0 {
                self.pageOffset = self.pageAnimTo
                self.applyPageFrames()
                self.stopPageAnimation()
                self.removeGhosts()
                self.weatherView?.paused = false
            }
        }
        RunLoop.main.add(t, forMode: .common)
        pageAnimTimer = t
    }

    private func showLockOverlay(for p: Int) {
        pendingLockPage = p
        if lockOverlay == nil {
            let v = PrivacyLockView(frame: NSRect(x: 0, y: 0, width: 430, height: 466))
            v.onUnlock = { [weak self] in self?.beginLockAuth() }
            v.onCancel = { [weak self] in
                self?.pendingLockPage = nil
                self?.hideLockOverlay()
            }
            lockOverlay = v
            shellContent?.addSubview(v)
        }
        lockOverlay?.setBusy(true)
        beginLockAuth()
    }

    private func beginLockAuth() {
        lockOverlay?.setMessage(Localization.language == "en" ? "Verify with Touch ID to view this page." : "验证指纹后查看此页面。")
        BiometricLock.shared.authenticate(reason: Localization.language == "en" ? "Unlock NotchStats sensitive page" : "查看 NotchStats 敏感页面") { [weak self] ok, err in
            guard let self = self else { return }
            self.lockOverlay?.setBusy(false)
            if ok {
                let target = self.pendingLockPage ?? self.page
                self.pendingLockPage = nil
                self.hideLockOverlay()
                self.lockBypass = true
                self.setPage(target, animated: false)
                self.lockBypass = false
            } else {
                let raw = err ?? ""
                let friendly: String
                if raw.lowercased().contains("cancel") { friendly = Localization.language == "en" ? "Cancelled" : "已取消" }
                else { friendly = raw.isEmpty ? (Localization.language == "en" ? "Verification failed" : "验证未通过") : raw }
                self.lockOverlay?.setMessage((Localization.language == "en" ? "Not unlocked: " : "未解锁：") + friendly)
            }
        }
    }

    private func hideLockOverlay() {
        lockOverlay?.removeFromSuperview()
        lockOverlay = nil
    }

    private func dockEffectKind(_ i: Int) -> DockIconEffectKind? {
        switch i {
        case 2: return .news
        case 3: return .learn
        case 4: return .focus
        default: return nil
        }
    }

    private func animateDockIcon(_ i: Int) {
        guard i >= 0, i < dockIconButtons.count else { return }
        if i == 1 { marketBurst?.play(); return }
        if i == 10 { chanBurst?.play(); return }
        if let fx = dockEffects[i] { fx.play(); return }
        let b = dockIconButtons[i]
        guard let layer = b.layer else { return }
        layer.removeAnimation(forKey: "dockFx")
        func add(_ path: String, _ values: [CGFloat], _ duration: Double, _ timing: [CAMediaTimingFunction]? = nil) {
            let a = CAKeyframeAnimation(keyPath: path)
            a.values = values
            a.duration = duration
            if let timing = timing { a.timingFunctions = timing }
            a.isRemovedOnCompletion = true
            layer.add(a, forKey: "dockFx")
        }
        let ease = CAMediaTimingFunction(name: .easeInEaseOut)
        switch i {
        case 0: // 网格：弹一下
            add("transform.scale", [1, 1.18, 0.95, 1], 0.42, [ease, ease, ease])
            add("transform.rotation.z", [0, 0.10, -0.06, 0], 0.42, [ease, ease, ease])
        case 5: // 终端：敲一下
            add("transform.scale", [1, 1.12, 0.96, 1], 0.36, [ease, ease, ease])
            add("transform.translation.x", [0, 1.6, -0.6, 0], 0.36, [ease, ease, ease])
        case 6: // 人：轻轻跳一下
            add("transform.scale", [1, 1.14, 0.96, 1], 0.4, [ease, ease, ease])
        case 7: // GitHub：歪头
            add("transform.rotation.z", [0, -0.32, 0.26, 0], 0.5, [ease, ease, ease])
            add("transform.scale", [1, 1.12, 1], 0.5, [ease, ease])
        case 8: // 地球：转一圈
            add("transform.rotation.z", [0, CGFloat.pi * 2], 0.9, [CAMediaTimingFunction(name: .easeInEaseOut)])
        case 9: // R1 闪电：闪一下
            add("transform.scale", [1, 1.30, 0.92, 1], 0.42, [ease, ease, ease])
        case 10: // 缠论：扭一下
            add("transform.rotation.z", [0, 0.18, -0.14, 0], 0.42, [ease, ease, ease])
            add("transform.scale", [1, 1.14, 1], 0.42, [ease, ease])
        default: break
        }
    }

    func setPage(_ p: Int, animated: Bool = true) {
        guard p >= 0, p <= 11 else { return }
        if lockOverlay != nil {
            if BiometricLock.shared.isLocked(for: p) {
                pendingLockPage = p
                return
            }
            hideLockOverlay()
        }
        if !lockBypass, p != page, BiometricLock.shared.isLocked(for: p) {
            showLockOverlay(for: p)
            return
        }
        if verticalOffset > 0 || verticalAnimTimer != nil || devOpen {
            verticalAnimTimer?.invalidate(); verticalAnimTimer = nil
            verticalOffset = 0
            devOpen = false
            applyPageFrames()
            updateDevHandle()
        }
        if p == page { return }
        let old = page
        page = p
        dinoGameView?.setActive(p == 11)
        if old != page { triggerPageEffects(p) }
        updateDots()
        updateTodaySummary()
        if animated {
            beginGhosts(startPage: old, direction: p > old ? 1 : -1)
            animatePage(to: p)
        } else {
            stopPageAnimation()
            removeGhosts()
            pageOffset = CGFloat(p) * 430
            applyPageFrames()
        }
    }

    // MARK: 上下翻层（开发台）
    private func shouldHandleVerticalScroll() -> Bool {
        guard panel.isVisible, !isCompact, panel.frame.contains(NSEvent.mouseLocation) else { return false }
        if devOpen || verticalOffset > 1 { return true }
        guard let content = panel.contentView else { return false }
        let winPoint = panel.convertPoint(fromScreen: NSEvent.mouseLocation)
        let p = content.convert(winPoint, from: nil)
        guard let hit = content.hitTest(p) else { return true }
        var v: NSView? = hit
        while let cur = v {
            if let sv = cur as? NSScrollView {
                let docH = sv.documentView?.frame.height ?? 0
                if docH > sv.contentView.bounds.height + 2 { return false }
            }
            v = cur.superview
        }
        return true
    }

    private func updateDevHandle() {
        guard let b = devHandleButton else { return }
        let title = devOpen ? "返回" : "音乐台"
        let symbol = devOpen ? "chevron.down" : "chevron.up"
        b.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
        b.attributedTitle = NSAttributedString(string: title, attributes: [
            .font: NSFont.systemFont(ofSize: 10, weight: .semibold),
            .foregroundColor: NSColor.white.withAlphaComponent(0.92)
        ])
        b.toolTip = devOpen ? "下滑或点击返回" : "上滑或点击打开音乐台 / 开发台"
    }

    func showMusicDeck() {
        activeDeckMusic = true
        devView?.isHidden = true
        musicView?.isHidden = false
        musicView?.refresh()
        updateDevHandle()
        applyPageFrames()
    }

    func showDevDeck() {
        activeDeckMusic = false
        musicView?.isHidden = true
        devView?.isHidden = false
        devView?.refresh()
        updateDevHandle()
        applyPageFrames()
    }

    private func animateVertical(to target: CGFloat, duration: Double = 0.26) {
        verticalAnimTimer?.invalidate()
        verticalAnimTimer = nil
        removeGhosts()
        let from = verticalOffset
        let distance = abs(target - from)
        if distance < 0.5 {
            verticalOffset = target
            devOpen = target > 233
            updateDevHandle()
            applyPageFrames()
            if devOpen {
                if activeDeckMusic { musicView?.refresh() } else { devView?.refresh() }
            }
            return
        }
        verticalAnimFrom = from
        verticalAnimTo = target
        verticalAnimStart = CACurrentMediaTime()
        verticalAnimDuration = max(0.14, duration)
        let t = Timer(timeInterval: 1.0 / 120.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let p = min(1.0, (CACurrentMediaTime() - self.verticalAnimStart) / self.verticalAnimDuration)
            let ease = 1.0 - pow(1.0 - p, 3.0)
            self.verticalOffset = self.verticalAnimFrom + (self.verticalAnimTo - self.verticalAnimFrom) * CGFloat(ease)
            self.applyPageFrames()
            if p >= 1.0 {
                self.verticalOffset = self.verticalAnimTo
                self.devOpen = self.verticalAnimTo > 233
                self.updateDevHandle()
                self.applyPageFrames()
                self.verticalAnimTimer?.invalidate()
                self.verticalAnimTimer = nil
                self.weatherView?.paused = false
                if self.devOpen {
                    if self.activeDeckMusic { self.musicView?.refresh() } else { self.devView?.refresh() }
                }
            }
        }
        RunLoop.main.add(t, forMode: .common)
        verticalAnimTimer = t
    }

    @objc func toggleDevDeck() {
        setDevOpen(!devOpen, animated: true)
    }

    func setDevOpen(_ open: Bool, animated: Bool = true) {
        if open {
            if activeDeckMusic {
                devView?.isHidden = true
                musicView?.isHidden = false
                musicView?.refresh()
            } else {
                musicView?.isHidden = true
                devView?.isHidden = false
                devView?.refresh()
            }
        }
        if animated {
            animateVertical(to: open ? 466 : 0, duration: 0.26)
        } else {
            verticalAnimTimer?.invalidate(); verticalAnimTimer = nil
            verticalOffset = open ? 466 : 0
            devOpen = open
            updateDevHandle()
            applyPageFrames()
        }
    }

    /// 二指滑动：先判断主轴（横向翻页 / 纵向翻层），再跟手移动 + 橡皮筋 + 松手吸附。
    /// 关键：.began 事件通常 dx=dy=0，不能在这一帧就判定方向，否则纵向手势会被误当成横向并留下残影。
    func handleScroll(_ event: NSEvent) {
        let ts = event.timestamp
        if ts == lastScrollTS { return }
        lastScrollTS = ts

        if !event.momentumPhase.isEmpty { return }

        let dx = event.scrollingDeltaX
        let dy = event.scrollingDeltaY
        let phase = event.phase

        if phase.isEmpty {
            // 鼠标横向滚轮 / 合成事件：离散切一页，短冷却
            let now = Date()
            if now < switchLockUntil { return }
            if abs(dx) < abs(dy) * 1.15 { return }
            let forward = swipeInverted ? (dx > 0) : (dx < 0)
            let target = forward ? min(11, page + 1) : max(0, page - 1)
            if target != page {
                switchLockUntil = now.addingTimeInterval(0.12)
                beginGhosts(startPage: page, direction: target > page ? 1 : -1)
                setPage(target)
            }
            return
        }

        if phase.contains(.began) || phase.contains(.mayBegin) {
            stopPageAnimation()
            removeGhosts()
            gestureActive = true
            gestureAxis = 0
            gestureStartPage = page
            gestureLastTS = ts
            gestureVelocity = 0
            verticalLastTS = ts
            verticalVelocity = 0
            return
        }

        if phase.contains(.changed) {
            if !gestureActive {
                stopPageAnimation()
                removeGhosts()
                gestureActive = true
                gestureAxis = 0
                gestureStartPage = page
                gestureLastTS = ts
                gestureVelocity = 0
                verticalLastTS = ts
                verticalVelocity = 0
            }
            if gestureAxis == 0 {
                if abs(dy) > abs(dx) * 1.15, abs(dy) > 0.4 {
                    gestureAxis = 2
                } else if abs(dx) > abs(dy) * 1.15, abs(dx) > 0.4 {
                    gestureAxis = 1
                    beginGhosts(startPage: gestureStartPage)
                } else {
                    return
                }
            }
            if gestureAxis == 2 {
                guard shouldHandleVerticalScroll() else {
                    // 滚动内容优先：交回事件让 NSScrollView 滚动
                    gestureActive = false
                    gestureAxis = 0
                    removeGhosts()
                    return
                }
                let delta = -dy
                let raw = verticalOffset + delta
                if raw < 0 { verticalOffset = raw * 0.35 }
                else if raw > 466 { verticalOffset = 466 + (raw - 466) * 0.35 }
                else { verticalOffset = raw }
                let dt = max(1.0 / 240.0, ts - verticalLastTS)
                verticalVelocity = verticalVelocity * 0.72 + (delta / CGFloat(dt)) * 0.28
                verticalLastTS = ts
                applyPageFrames()
                return
            }
            // 横向
            if devOpen || verticalOffset > 1 { return }
            let delta = swipeInverted ? dx : -dx
            let raw = pageOffset + delta
            let lower = CGFloat(max(0, gestureStartPage - 1)) * 430
            let upper = CGFloat(min(11, gestureStartPage + 1)) * 430
            if raw < lower { pageOffset = lower + (raw - lower) * 0.35 }
            else if raw > upper { pageOffset = upper + (raw - upper) * 0.35 }
            else { pageOffset = raw }
            let dt = max(1.0 / 240.0, ts - gestureLastTS)
            gestureVelocity = gestureVelocity * 0.72 + (delta / CGFloat(dt)) * 0.28
            gestureLastTS = ts
            applyPageFrames()
            return
        }

        if phase.contains(.ended) || phase.contains(.cancelled) {
            guard gestureActive else { return }
            gestureActive = false
            let axis = gestureAxis
            gestureAxis = 0
            if phase.contains(.cancelled) {
                if axis == 1 { animatePage(to: page, duration: 0.22) }
                else if axis == 2 { animateVertical(to: devOpen ? 466 : 0, duration: 0.22) }
                else { removeGhosts() }
                return
            }
            if axis == 1 {
                let base = CGFloat(gestureStartPage) * 430
                let projected = pageOffset + gestureVelocity * 0.14
                let threshold: CGFloat = 120
                var target = gestureStartPage
                if projected > base + threshold { target = min(11, gestureStartPage + 1) }
                else if projected < base - threshold { target = max(0, gestureStartPage - 1) }
                let old = page
                page = target
                if old != target { triggerPageEffects(target) }
                updateDots()
                updateTodaySummary()
                animatePage(to: target, duration: 0.26)
            } else if axis == 2 {
                let projected = verticalOffset + verticalVelocity * 0.14
                let target: CGFloat = projected > 233 ? 466 : 0
                devOpen = target > 233
                updateDevHandle()
                animateVertical(to: target, duration: 0.26)
            } else {
                removeGhosts()
            }
            return
        }
    }

    /// 胶囊永远挂在带刘海的屏幕（MacBook 内建屏）；没有刘海时退回主屏。多显示器下不会跟着鼠标跑到外接屏。
    private func notchScreen() -> NSScreen {
        if let n = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) { return n }
        if let m = NSScreen.main { return m }
        return NSScreen.screens.first!
    }

    @objc func poll() {
        let mouse = NSEvent.mouseLocation
        let screen = notchScreen()
        let f = screen.frame
        let notch = NSRect(x: f.midX - 140, y: f.maxY - 38, width: 280, height: 38)
        let inNotch = notch.contains(mouse)
        let inPanel = panel.isVisible && panel.frame.contains(mouse)
        // 从刘海点开 NotchTrade 时，鼠标还停在刘海上；先不自动展开，等鼠标离开后再恢复悬停
        if suppressNotchHover {
            if !inNotch && !inPanel { suppressNotchHover = false }
            else { return }
        }
        if autoShown {
            if inNotch || inPanel {
                autoShown = false
                autoHideWork?.cancel()
            } else {
                return
            }
        }
        if inNotch {
            hideWork?.cancel(); hidePending = false
            showPanel(on: screen)
        } else if inPanel {
            hideWork?.cancel(); hidePending = false
            if isCollapsing { showPanel(on: screen) }
        } else if panel.isVisible {
            scheduleHide()
        }
    }

    private func compactPillRect(on screen: NSScreen) -> NSRect {
        let f = screen.frame
        return NSRect(x: f.midX - LiquidShape.compactW / 2, y: f.maxY - LiquidShape.compactH, width: LiquidShape.compactW, height: LiquidShape.compactH)
    }
    private func isMouseInIsland() -> Bool {
        return panel.frame.contains(NSEvent.mouseLocation)
    }
    @objc private func spaceDidChange() {
        // 空间切换动画前/中/后各提一次，确保胶囊落在新的当前桌面上
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in self?.reassertIsland(resetPosition: true) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) { [weak self] in self?.reassertIsland(resetPosition: true) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { [weak self] in self?.reassertIsland(resetPosition: true) }
    }

    @objc private func appActivated() {
        // 全屏 App 切换 / 切换到别的 App 的桌面时，胶囊也要继续挂在当前空间最前
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { [weak self] in self?.reassertIsland(resetPosition: true) }
    }

    @objc private func screenParamsChanged() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in self?.reassertIsland(resetPosition: true) }
    }

    /// 把吸附面板重新对齐到刘海屏当前空间；隐藏时不做任何事（不常驻胶囊）。
    private func reassertIsland(resetPosition: Bool = false) {
        guard panel != nil else { return }
        let screen = notchScreen()
        let f = screen.frame
        let rect = NSRect(x: f.midX - 215, y: f.maxY - 538, width: 430, height: 518)
        guard panel.isVisible else { return }
        if resetPosition || panel.frame != rect { panel.setFrame(rect, display: false) }
        panel.orderFrontRegardless()
        if !panel.isOnActiveSpace {
            panel.orderOut(nil)
            panel.orderFrontRegardless()
        }
    }

    private func easeOutCubic(_ x: Double) -> Double { let t = max(0, min(1, x)); return 1 - pow(1 - t, 3) }
    private func easeInOutCubic(_ x: Double) -> Double {
        let t = max(0, min(1, x))
        return t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2
    }
    private func stopShapeTimer() {
        shapeTimer?.invalidate()
        shapeTimer = nil
    }
    private func updateContentMask() {
        guard let shell = liquidShell, let mask = contentMaskLayer else { return }
        mask.path = shell.bodyPath()
    }
    private func startGrow(fromW: CGFloat = 0, fromH: CGFloat = 0) {
        stopShapeTimer()
        shapeMode = 1
        growW0 = max(0, min(1, fromW))
        growH0 = max(0, min(1, fromH))
        // 从当前形状继续流；已经在半路时不用再等完整 1.1s
        growDur = 0.45 + 0.67 * Double(1 - growH0)
        shapeStart = CACurrentMediaTime()
        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.shapeTick() }
        RunLoop.main.add(timer, forMode: .common)
        shapeTimer = timer
    }
    private func startShrink() {
        stopShapeTimer()
        shapeMode = -1
        shapeStart = CACurrentMediaTime()
        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.shapeTick() }
        RunLoop.main.add(timer, forMode: .common)
        shapeTimer = timer
    }
    /// 60fps 水形展开/收回：宽度先向外铺开，高度随后向下流；两侧略微外鼓再收平。
    private func shapeTick() {
        let elapsed = CACurrentMediaTime() - shapeStart
        if shapeMode == 1 {
            // 慢一点：先向外铺开，再整体向下“流”满；从当前已有形状继续，不重置成 0
            let ew = easeInOutCubic(elapsed / max(0.30, growDur * 0.90))
            let eh = easeInOutCubic((elapsed - 0.05) / max(0.34, growDur))
            let w = growW0 + (1 - growW0) * CGFloat(ew)
            let h = growH0 + (1 - growH0) * CGFloat(eh)
            liquidShell?.setGrow(width: w, height: h, wave: CGFloat(elapsed))
            updateContentMask()
            // 内容只从已经长出来的水面里露出
            shellContent?.alphaValue = CGFloat(max(0, min(1, (h - 0.10) / 0.55)))
            if elapsed >= growDur {
                stopShapeTimer()
                shapeMode = 0
                liquidShell?.setGrow(width: 1, height: 1, wave: 0)
                updateContentMask()
                shellContent?.alphaValue = 1
            }
        } else if shapeMode == -1 {
            let t = min(1, elapsed / 0.55)
            let w = shrinkW0 * CGFloat(1 - easeInOutCubic(t / 0.88))
            let h = shrinkH0 * CGFloat(1 - easeInOutCubic(t))
            liquidShell?.setGrow(width: w, height: h, wave: CGFloat(elapsed))
            updateContentMask()
            // 收回时内容保持可见，由遮罩跟着液体一起被“吞回”刘海；不要先变成空黑板
            shellContent?.alphaValue = 1
            if elapsed >= 0.57 {
                stopShapeTimer()
                shapeMode = 0
                panel.orderOut(nil)
                panel.alphaValue = 0
                isCollapsing = false
                isCompact = false
                shellContent?.alphaValue = 1
                liquidShell?.setGrow(width: 0, height: 0, wave: 0)
                updateContentMask()
            }
        }
    }

    func showPanel(on _: NSScreen) {
        let screen = notchScreen()
        let f = screen.frame
        let finalRect = NSRect(x: f.midX - 215, y: f.maxY - 538, width: 430, height: 518)
        hideWork?.cancel(); hidePending = false
        let wasVisible = panel.isVisible
        let wasCollapsing = isCollapsing
        isCollapsing = false
        isCompact = false
        panel.ignoresMouseEvents = false
        panel.alphaValue = 1
        if !wasVisible {
            stopShapeTimer()
            shapeMode = 0
            panel.setFrame(finalRect, display: false)
            shellContent?.alphaValue = 0
            liquidShell?.setGrow(width: 0, height: 0, wave: 0)
            updateContentMask()
            panel.orderFrontRegardless()
            sample()
            startGrow(fromW: 0, fromH: 0)
        } else if wasCollapsing {
            // 收回中途又回来了：从当前形状继续往外长，不能直接跳到完全展开
            let w0 = liquidShell?.growW ?? shrinkW0
            let h0 = liquidShell?.growH ?? shrinkH0
            if panel.frame != finalRect { panel.setFrame(finalRect, display: true) }
            panel.orderFrontRegardless()
            startGrow(fromW: w0, fromH: h0)
        } else {
            // 已经展开/正在展开：poll 每次都会调用这里，绝不能重置正在跑的动画
            if panel.frame != finalRect { panel.setFrame(finalRect, display: true) }
            panel.orderFrontRegardless()
        }
        liquidShell?.needsDisplay = true
    }

    func scheduleHide() {
        guard !hidePending else { return }
        hidePending = true
        let work = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            self.hidePending = false
            if self.isMouseInIsland() { return }
            self.hidePanel()
        }
        hideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: work)
    }

    func hidePanel() {
        hidePending = false
        autoShown = false
        guard panel.isVisible, !isCollapsing else { return }
        isCollapsing = true
        shrinkW0 = liquidShell?.growW ?? 1
        shrinkH0 = liquidShell?.growH ?? 1
        startShrink()
    }
    private func refreshBatteryAsync() {
        guard !batteryBusy else { return }
        batteryBusy = true
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let b = Metrics().battery()
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.batteryPct = b.pct
                self.batteryCharging = b.charging
                self.batteryText = b.text
                self.batteryBusy = false
                self.batCard?.update(value: "\(b.pct)%", sub: "\(b.text) · 电量曲线", values: self.batHist)
            }
        }
    }

    @objc func sample() {
        let cpu = m.cpuUsage()
        let mem = m.memory()
        let net = m.network()
        let bat = (pct: batteryPct, charging: batteryCharging, text: batteryText)
        let disk = m.disk()
        refreshBatteryAsync()
        let memPct = mem.total > 0 ? Double(mem.used) / Double(mem.total) * 100 : 0
        let diskPct = disk.total > 0 ? Double(disk.used) / Double(disk.total) * 100 : 0
        cpuHist.append(cpu); memHist.append(memPct); netInHist.append(net.inBps); netOutHist.append(net.outBps)
        batHist.append(Double(bat.pct)); diskHist.append(diskPct)
        for arr in [cpuHist, memHist, netInHist, netOutHist, batHist, diskHist] where arr.count > maxPoints {
            // arrays are value types here; trim below individually
        }
        if cpuHist.count > maxPoints { cpuHist.removeFirst(cpuHist.count - maxPoints) }
        if memHist.count > maxPoints { memHist.removeFirst(memHist.count - maxPoints) }
        if netInHist.count > maxPoints { netInHist.removeFirst(netInHist.count - maxPoints) }
        if netOutHist.count > maxPoints { netOutHist.removeFirst(netOutHist.count - maxPoints) }
        if batHist.count > maxPoints { batHist.removeFirst(batHist.count - maxPoints) }
        if diskHist.count > maxPoints { diskHist.removeFirst(diskHist.count - maxPoints) }

        miniCPU = cpu
        miniMEM = memPct
        updateStatusItem()
        cpuCard.update(value: String(format: "%.0f%%", cpu), sub: "\(ProcessInfo.processInfo.activeProcessorCount) 核 · load \(String(format: "%.1f", m.loadAverage()))", values: cpuHist)
        memCard.update(value: String(format: "%.0f%%", memPct), sub: "\(fmtGB(mem.used)) / \(fmtGB(mem.total)) GB", values: memHist)
        netCard.update(value: "↑ \(fmtBytes(net.outBps))   ↓ \(fmtBytes(net.inBps))", sub: "上传 / 下载 · 双线", values: netInHist, values2: netOutHist)
        batCard.update(value: "\(bat.pct)%", sub: "\(bat.text) · 电量曲线", values: batHist)
        diskCard.update(value: String(format: "%.0f%%", diskPct), sub: String(format: "%.0f / %.0f GB · 剩 %.0f GB", Double(disk.used)/1073741824, Double(disk.total)/1073741824, Double(disk.total - disk.used)/1073741824), values: diskHist)
        refreshMarketViews(id: "btc")
        refreshMarketViews(id: selectedMarketID)
        monthView?.refresh()
        focusView?.updateCountdowns(nfp: nextNFPPopup, fed: nextFedPopup)
        updateTodaySummary()
        marketFeed.tick(refreshInterval: SettingsStore.shared.btcInterval)
        if Localization.language == "en" { applyLocalization() }
    }

    func updateSchedule(nfp: NFPData?, fed: FedData?) {
        let now = Date()
        if let d = nfp?.nextReleaseDate {
            if nextNFPPopup == nil || abs(d.timeIntervalSince(nextNFPPopup!)) > 60 {
                nfpPopupFired = d < now.addingTimeInterval(-900)
            }
            nextNFPPopup = d
        } else {
            nextNFPPopup = nil
        }
        if let d = fed?.nextMeetingDate {
            if nextFedPopup == nil || abs(d.timeIntervalSince(nextFedPopup!)) > 60 {
                fedPopupFired = d < now.addingTimeInterval(-900)
            }
            nextFedPopup = d
        } else {
            nextFedPopup = nil
        }
        updateTodaySummary()
    }

    // MARK: - 关注关键词 / 到价提醒
    func handleNewsAlerts(_ items: [NewsItem]) {
        let s = SettingsStore.shared
        let keys = s.keywordList()
        var seen = seenNews
        let first = !newsAlertsSeeded && seen.isEmpty
        var matched: String?
        for item in items {
            if seen.contains(item.link) { continue }
            if first { seen.insert(item.link); continue }
            let hay = [item.title, item.zhTitle ?? "", item.summary, item.source].joined(separator: " ").lowercased()
            if matched == nil, let k = keys.first(where: { hay.contains($0.lowercased()) }) { matched = k }
            seen.insert(item.link)
        }
        seenNews = seen
        UserDefaults.standard.set(Array(Array(seen).suffix(300)), forKey: "ns.seenNews")
        newsAlertsSeeded = true
        guard let k = matched, s.keywordAlertsEnabled, !s.isQuietNow() else { return }
        autoPopupKeyword(keyword: k)
    }

    func handleMacroAlerts(nfp: NFPData?, fed: FedData?) {
        let s = SettingsStore.shared
        let keys = Set(s.keywordList().map { $0.lowercased() })
        if let nfp = nfp {
            let hit = keys.contains("非农") || keys.contains("nfp") || keys.contains("nonfarm")
            if let last = lastNFPActual, last != nfp.actual, hit, s.keywordAlertsEnabled, !s.isQuietNow() {
                autoPopup(name: "非农数据更新")
            }
            lastNFPActual = nfp.actual
        }
        if let fed = fed {
            let hit = keys.contains("fomc") || keys.contains("美联储") || keys.contains("fed")
            let sig = fed.range + "|" + fed.action
            if let last = lastFedSig, last != sig, hit, s.keywordAlertsEnabled, !s.isQuietNow() {
                autoPopup(name: "美联储数据更新")
            }
            lastFedSig = sig
        }
    }

    func handlePriceAlerts(price: Double?, pct: Double?, previous: Double?) {
        guard let price = price, price > 0 else { return }
        let s = SettingsStore.shared
        let now = Date()
        let cooldown: TimeInterval = 90
        guard now.timeIntervalSince(lastPriceAlertAt) > cooldown else { return }
        if s.btcAbove > 0, let prev = previous, prev < s.btcAbove, price >= s.btcAbove {
            triggerPriceAlert("BTC 突破 " + String(format: "$%.0f", s.btcAbove))
            return
        }
        if s.btcBelow > 0, let prev = previous, prev > s.btcBelow, price <= s.btcBelow {
            triggerPriceAlert("BTC 跌破 " + String(format: "$%.0f", s.btcBelow))
            return
        }
        if s.btcChangePct > 0, let pct = pct, abs(pct) >= s.btcChangePct {
            let df = DateFormatter(); df.dateFormat = "yyyy-MM-dd"
            let day = df.string(from: now)
            if lastPctAlertDay != day {
                lastPctAlertDay = day
                triggerPriceAlert(String(format: "BTC 24h %+.1f%%", pct))
            }
        }
    }

    func triggerPriceAlert(_ msg: String) {
        lastPriceAlertAt = Date()
        playConfiguredSound()
        if !autoShown { autoPopupPrice(msg) }
    }

    func autoPopupPrice(_ msg: String) {
        guard !autoShown else { return }
        autoShown = true
        setPage(1, animated: false)
        selectMarket("btc")
        btcDetail.showAlert(msg)
        if let screen = NSScreen.main ?? NSScreen.screens.first { showPanel(on: screen) }
        autoHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.autoShown else { return }
            self.autoShown = false
            self.btcDetail.showAlert("")
            self.hidePanel()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: work)
    }

    func autoPopupKeyword(keyword: String) {
        guard !autoShown else { return }
        autoShown = true
        setPage(2, animated: false)
        newsView.performSearch(keyword)
        if let screen = NSScreen.main ?? NSScreen.screens.first { showPanel(on: screen) }
        playConfiguredSound()
        autoHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.autoShown else { return }
            self.autoShown = false
            self.hidePanel()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: work)
    }

    func autoPopupFocus(_ msg: String) {
        guard !autoShown else { return }
        autoShown = true
        setPage(4, animated: false)
        if let screen = NSScreen.main ?? NSScreen.screens.first { showPanel(on: screen) }
        autoHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.autoShown else { return }
            self.autoShown = false
            self.hidePanel()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: work)
    }

    @objc func checkReleases() {
        let s = SettingsStore.shared
        guard s.autoMacro, !s.isQuietNow() else { return }
        let now = Date()
        let catchUp: TimeInterval = 900

        // 超过 15 分钟补弹窗口的事件直接记为已处理，避免以后突然补弹
        if let d = nextNFPPopup, !nfpPopupFired, now >= d, now.timeIntervalSince(d) >= catchUp {
            nfpPopupFired = true
        }
        if let d = nextFedPopup, !fedPopupFired, now >= d, now.timeIntervalSince(d) >= catchUp {
            fedPopupFired = true
        }
        if let data = calendarData {
            for e in data.events where !calendarFired.contains(e.id) && now >= e.date && now.timeIntervalSince(e.date) >= catchUp {
                calendarFired.insert(e.id)
            }
        }

        // 已有弹窗时先不消费提醒，等弹窗关闭后继续在 15 分钟内补弹
        guard !autoShown else { return }

        var names: [String] = []
        var markNFP = false
        var markFed = false
        var markCalendar: [String] = []
        if let d = nextNFPPopup, !nfpPopupFired, now >= d, now.timeIntervalSince(d) < catchUp {
            names.append("非农数据公布")
            markNFP = true
        }
        if let d = nextFedPopup, !fedPopupFired, now >= d, now.timeIntervalSince(d) < catchUp {
            names.append("美联储 FOMC 公布")
            markFed = true
        }
        if let data = calendarData {
            for e in data.events where !calendarFired.contains(e.id) && now >= e.date && now.timeIntervalSince(e.date) < catchUp {
                names.append("\(e.name) 公布")
                markCalendar.append(e.id)
            }
        }
        guard !names.isEmpty else { return }
        if markNFP { nfpPopupFired = true }
        if markFed { fedPopupFired = true }
        markCalendar.forEach { calendarFired.insert($0) }
        autoPopup(name: names.joined(separator: " / "))
    }

    @objc func checkDailyLearn() {
        let s = SettingsStore.shared
        guard s.autoLearn, !s.isQuietNow() else { return }
        let now = Date()
        let cal = Calendar.current
        let nowMin = cal.component(.hour, from: now) * 60 + cal.component(.minute, from: now)
        guard nowMin >= s.learnHour * 60 + s.learnMinute else { return }
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        let key = df.string(from: now)
        if UserDefaults.standard.string(forKey: "notchstats.lastLearnPush") == key { return }
        UserDefaults.standard.set(key, forKey: "notchstats.lastLearnPush")
        autoPopupLearn()
    }

    @objc func testLearnPopup() { autoPopupLearn(force: true) }

    @discardableResult
    func autoPopupProgress(_ title: String) -> Bool {
        if autoShown {
            // 已经有自动弹窗时只响铃，不抢页面；下一次 poll 再正常处理
            return false
        }
        autoShown = true
        setPage(0, animated: false)
        if let screen = NSScreen.main ?? NSScreen.screens.first {
            showPanel(on: screen)
        }
        autoHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.autoShown else { return }
            self.autoShown = false
            self.hidePanel()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: work)
        return true
    }

    func handleChanSignal(sym: String, point: String) {
        guard !autoShown else { return }
        autoPopupChan(sym: sym, point: point)
    }

    func autoPopupChan(sym: String, point: String) {
        guard !autoShown else { return }
        autoShown = true
        setPage(10, animated: false)
        chanView?.reload()
        if let screen = NSScreen.main ?? NSScreen.screens.first { showPanel(on: screen) }
        playConfiguredSound()
        autoHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.autoShown else { return }
            self.autoShown = false
            self.hidePanel()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: work)
    }

    func handleR1Signal(_ ev: R1Event) {
        guard !autoShown else { return }
        autoPopupR1(ev)
    }

    func autoPopupR1(_ ev: R1Event) {
        guard !autoShown else { return }
        autoShown = true
        setPage(9, animated: false)
        r1View?.reload()
        if let screen = NSScreen.main ?? NSScreen.screens.first { showPanel(on: screen) }
        playConfiguredSound()
        autoHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.autoShown else { return }
            self.autoShown = false
            self.hidePanel()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: work)
    }

    @objc func checkDailyInfoGap() {
        let s = SettingsStore.shared
        let now = Date()
        let cal = Calendar.current
        let nowMin = cal.component(.hour, from: now) * 60 + cal.component(.minute, from: now)
        guard nowMin >= s.infoGapHour * 60 + s.infoGapMinute else { return }
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "yyyy-MM-dd"
        let key = df.string(from: now)
        // 先记录：即使通知关闭或正在免打扰，周报也有当天的信号
        guard InfoGapStore.shared.recordTodayIfNeeded() != nil else { return }
        guard s.autoInfoGap, !s.isQuietNow() else { return }
        guard UserDefaults.standard.string(forKey: "notchstats.lastInfoGapPush") != key else { return }
        guard !autoShown else { return }
        UserDefaults.standard.set(key, forKey: "notchstats.lastInfoGapPush")
        autoPopupInfoGap()
    }

    func autoPopupInfoGap() {
        guard !autoShown else { return }
        autoShown = true
        setPage(8, animated: false)
        impactView.selectInfoGap()
        if let screen = NSScreen.main ?? NSScreen.screens.first { showPanel(on: screen) }
        playConfiguredSound()
        autoHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.autoShown else { return }
            self.autoShown = false
            self.hidePanel()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: work)
    }

    func showWeeklyReport() {
        hidePanel()
        if weeklyWindow == nil { weeklyWindow = WeeklyReportWindowController() }
        weeklyWindow?.show()
    }

    func autoPopupLearn(force: Bool = false) {
        let s = SettingsStore.shared
        guard force || (s.autoLearn && !s.isQuietNow()) else { return }
        guard !autoShown else { return }
        autoShown = true
        setPage(3, animated: false)
        learnView.selectToday()
        if let screen = NSScreen.main ?? NSScreen.screens.first {
            showPanel(on: screen)
        }
        playConfiguredSound(force: force)
        autoHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.autoShown else { return }
            self.autoShown = false
            self.hidePanel()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: work)
    }

    @objc func testAutoPopup() { autoPopup(name: "非农数据公布（测试）", force: true) }

    func autoPopup(name: String, force: Bool = false) {
        let s = SettingsStore.shared
        guard force || (s.autoMacro && !s.isQuietNow()) else { return }
        guard !autoShown else { return }
        autoShown = true
        setPage(2, animated: false)
        newsView.selectMacro()
        if let screen = NSScreen.main ?? NSScreen.screens.first {
            showPanel(on: screen)
        }
        newsView.showReleaseAlert("\(name) · 已自动刷新")
        playConfiguredSound(force: force)
        macroFeed.fetch()
        calendarFeed.fetch()
        autoHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.autoShown else { return }
            self.autoShown = false
            self.hidePanel()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: work)
    }

    // MARK: - 安全内存整理 UI
    @objc func openMemoryManager() {
        hideWork?.cancel(); hidePending = false
        hidePanel()
        let candidates = MemoryCleaner.shared.candidates()
        let mem = m.memory()
        let used = fmtGB(mem.used), total = fmtGB(mem.total)
        guard !candidates.isEmpty else {
            showMemoryInfo("没有可整理的应用", "当前没有可安全退出的普通 App。NotchStats、DeepSeek Harness、Codex、终端和 Finder 受保护，不会出现在列表里。")
            return
        }
        let rows = Array(candidates.prefix(12))
        memoryRows = rows
        let alert = NSAlert()
        alert.messageText = "安全整理运行内存"
        alert.informativeText = "当前已用 \(used) / \(total) GB。\n只正常退出你勾选的 App：不删除任何文件、不清理缓存、不强制杀进程；有未保存内容会先弹出保存提示。\n未勾选时不会退出任何 App。\n点每行右侧「详情」，看它是干嘛的、关掉有什么风险。\n\nNotchStats、DeepSeek Harness、Codex、终端、Finder 受保护。只列出内存占用前 12 个应用。"
        alert.alertStyle = .informational
        alert.addButton(withTitle: "取消")
        alert.addButton(withTitle: "安全退出选中")

        let rowH: CGFloat = 26
        let detailH: CGFloat = 118
        let accessory = NSView(frame: NSRect(x: 0, y: 0, width: 384, height: CGFloat(rows.count) * rowH + 10 + detailH))
        var y = accessory.bounds.height - rowH
        for (i, c) in rows.enumerated() {
            let memText: String
            if c.memoryBytes >= 1024 * 1024 * 1024 {
                memText = String(format: "%.1f GB", Double(c.memoryBytes) / 1073741824.0)
            } else {
                memText = String(format: "%.0f MB", Double(c.memoryBytes) / 1048576.0)
            }
            var title = "\(c.name)  ·  \(memText)"
            if c.recommended { title = "★ " + title }
            if c.isActive { title += "  ·  正在使用" }
            else if c.isBrowser { title += "  ·  浏览器" }
            else if c.isDocApp { title += "  ·  文档" }
            let b = NSButton(checkboxWithTitle: title, target: self, action: #selector(memoryRowToggled(_:)))
            b.font = NSFont.systemFont(ofSize: 12)
            b.frame = NSRect(x: 4, y: y, width: 290, height: 22)
            b.tag = i
            b.state = c.recommended ? .on : .off
            b.toolTip = "只正常退出这个 App；不删除文件；有未保存内容会先弹保存提示"
            accessory.addSubview(b)

            let info = NSButton(title: "详情", target: self, action: #selector(memoryAppDetailClicked(_:)))
            info.bezelStyle = .rounded
            info.controlSize = .small
            info.font = NSFont.systemFont(ofSize: 10, weight: .medium)
            info.frame = NSRect(x: 300, y: y - 1, width: 72, height: 22)
            info.tag = 1000 + i
            info.toolTip = "看这个 App 是干嘛的、关掉有什么风险"
            accessory.addSubview(info)
            y -= rowH
        }

        let detailLabel = NSTextField(wrappingLabelWithString: "")
        detailLabel.font = NSFont.systemFont(ofSize: 11)
        detailLabel.textColor = .labelColor
        detailLabel.maximumNumberOfLines = 5
        detailLabel.lineBreakMode = .byWordWrapping
        detailLabel.preferredMaxLayoutWidth = 372
        detailLabel.frame = NSRect(x: 6, y: 6, width: 372, height: detailH - 12)
        accessory.addSubview(detailLabel)
        memoryDetailLabel = detailLabel
        if let first = rows.first(where: { $0.recommended }) ?? rows.first {
            detailLabel.stringValue = memoryDetailText(for: first)
        } else {
            detailLabel.stringValue = "点每行右侧「详情」，看它是干嘛的、关掉有什么风险。"
        }

        alert.accessoryView = accessory

        NSApp.activate(ignoringOtherApps: true)
        alert.window.level = .statusBar
        alert.window.orderFrontRegardless()
        let resp = alert.runModal()
        guard resp == .alertSecondButtonReturn else { return }
        let selected: [MemoryCandidate] = accessory.subviews.compactMap { $0 as? NSButton }
            .filter { $0.state == .on && $0.tag >= 0 && $0.tag < rows.count }
            .compactMap { b in (b.tag >= 0 && b.tag < rows.count) ? rows[b.tag] : nil }
        guard !selected.isEmpty else {
            showMemoryInfo("没有勾选任何 App", "没有退出任何东西，也没有改动任何文件。\n你可以重新打开，只勾选现在不用的 App。")
            return
        }
        // 第二道确认：只退出上面明确勾选的 App，避免误点
        let names = selected.map { $0.name }.joined(separator: "、")
        let confirm = NSAlert()
        confirm.messageText = "确认退出这 \(selected.count) 个 App？"
        confirm.informativeText = "\(names)\n\n只发送正常退出请求：不删除文件、不清理缓存、不强制结束；有未保存内容会先弹出保存提示。"
        confirm.alertStyle = .warning
        confirm.addButton(withTitle: "取消")
        confirm.addButton(withTitle: "确认退出")
        NSApp.activate(ignoringOtherApps: true)
        confirm.window.level = .statusBar
        confirm.window.orderFrontRegardless()
        guard confirm.runModal() == .alertSecondButtonReturn else { return }
        let result = MemoryCleaner.shared.quit(selected)
        var lines: [String] = []
        if !result.quit.isEmpty { lines.append("已安全退出：\(result.quit.joined(separator: "、"))") }
        if !result.pending.isEmpty {
            lines.append("未退出：\(result.pending.joined(separator: "、"))\n（可能在等你保存，或 App 拒绝了退出请求；不会强制结束）")
        }
        lines.append("没有删除任何文件；内存占用会在 1–2 秒内回落。")
        showMemoryInfo("内存整理完成", lines.joined(separator: "\n\n"))
        sample()
    }

    @objc func memoryRowToggled(_ sender: NSButton) {
        memoryShowDetail(index: sender.tag)
    }

    @objc func memoryAppDetailClicked(_ sender: NSButton) {
        memoryShowDetail(index: sender.tag - 1000)
    }

    private func memoryShowDetail(index: Int) {
        guard index >= 0 && index < memoryRows.count else { return }
        memoryDetailLabel?.stringValue = memoryDetailText(for: memoryRows[index])
    }

    private func memoryDetailText(for c: MemoryCandidate) -> String {
        let k = MemoryAppKnowledge.info(for: c)
        let mem: String
        if c.memoryBytes >= 1024 * 1024 * 1024 {
            mem = String(format: "%.1f GB", Double(c.memoryBytes) / 1073741824.0)
        } else {
            mem = String(format: "%.0f MB", Double(c.memoryBytes) / 1048576.0)
        }
        return "\(c.name)（\(mem)）\n它是干嘛的：\(k.summary)\n\n关掉风险：\(k.risk)"
    }

    private func showMemoryInfo(_ title: String, _ message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .informational
        alert.addButton(withTitle: "好")
        NSApp.activate(ignoringOtherApps: true)
        alert.window.level = .statusBar
        alert.window.orderFrontRegardless()
        alert.runModal()
    }

    /// 只关闭显示器，同时用 caffeinate 保持后台任务运行；屏幕唤醒后自动解除。
    @objc func screenOffNow() {
        hideWork?.cancel(); hidePending = false
        stopScreenOffProtection()
        hidePanel()

        let caffeinate = Process()
        caffeinate.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        caffeinate.arguments = ["-i", "-s", "-t", "3600"]
        do {
            try caffeinate.run()
            screenOffCaffeinate = caffeinate
        } catch {
            showPowerError(title: "熄屏失败", message: "无法启动节能守护：\(error.localizedDescription)")
            return
        }

        screenOffWasAsleep = false
        let monitor = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkScreenWake()
        }
        screenOffWakeTimer = monitor
        RunLoop.main.add(monitor, forMode: .common)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            let command = Process()
            command.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
            command.arguments = ["displaysleepnow"]
            DispatchQueue.global(qos: .userInitiated).async {
                var failure: String?
                do {
                    try command.run()
                    command.waitUntilExit()
                    if command.terminationStatus != 0 { failure = "pmset 返回错误码 \(command.terminationStatus)" }
                } catch {
                    failure = error.localizedDescription
                }
                if let failure = failure {
                    DispatchQueue.main.async {
                        self?.stopScreenOffProtection()
                        self?.showPowerError(title: "熄屏失败", message: failure)
                    }
                }
            }
        }
    }

    func checkScreenWake() {
        guard let process = screenOffCaffeinate, process.isRunning else {
            stopScreenOffProtection()
            return
        }
        if CGDisplayIsAsleep(CGMainDisplayID()) != 0 {
            screenOffWasAsleep = true
        } else if screenOffWasAsleep {
            stopScreenOffProtection()
        }
    }

    func stopScreenOffProtection() {
        screenOffWakeTimer?.invalidate()
        screenOffWakeTimer = nil
        if let process = screenOffCaffeinate, process.isRunning { process.terminate() }
        screenOffCaffeinate = nil
        screenOffWasAsleep = false
    }

    func showPowerError(title: String, message: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: "好的")
        alert.window.level = .statusBar
        alert.window.orderFrontRegardless()
        _ = alert.runModal()
    }

    @objc func sleepNow() {
        stopScreenOffProtection()
        hideWork?.cancel(); hidePending = false
        if let s = NSSound(named: NSSound.Name("Glass")) { s.volume = 0.45; s.play() }
        panel.orderOut(nil)
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        p.arguments = ["sleepnow"]
        do { try p.run() } catch { showPowerError(title: "休眠失败", message: "无法执行 pmset sleepnow：\(error.localizedDescription)") }
    }

    @objc func quit() { NSApp.terminate(nil) }

    func applicationWillTerminate(_ notification: Notification) {
        stopScreenOffProtection()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
