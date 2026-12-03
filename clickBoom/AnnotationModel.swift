import CoreGraphics
import Foundation

// MARK: - 工具与线宽

/// 屏幕标注的五种工具。纯值类型，绘制、快捷键和单元测试共用同一份定义。
nonisolated enum AnnotationTool: String, CaseIterable, Identifiable, Equatable {
    case pen
    case arrow
    case rectangle
    case ellipse
    case text
    case number

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pen: return "画笔"
        case .arrow: return "箭头"
        case .rectangle: return "矩形"
        case .ellipse: return "椭圆"
        case .text: return "文字"
        case .number: return "编号"
        }
    }

    var symbolName: String {
        switch self {
        case .pen: return "pencil.tip"
        case .arrow: return "arrow.up.right"
        case .rectangle: return "rectangle"
        case .ellipse: return "circle"
        case .text: return "textformat"
        case .number: return "number.circle.fill"
        }
    }

    /// 单键快捷键，不占用 ⌘ / ⌃ / ⌥，避免和绘图时的组合键冲突。
    var shortcutCharacter: Character {
        switch self {
        case .pen: return "p"
        case .arrow: return "a"
        case .rectangle: return "r"
        case .ellipse: return "o"
        case .text: return "t"
        case .number: return "n"
        }
    }

    /// 文字工具点一下就落笔；其余工具需要拖动。
    var isTapTool: Bool { self == .text || self == .number }
}

/// 线宽三档。数值直接是绘制用的点（pt），不用再乘缩放。
nonisolated enum AnnotationLineWidth: Double, CaseIterable, Identifiable, Equatable {
    case thin = 2
    case medium = 4
    case thick = 7

    var id: Double { rawValue }

    var title: String {
        switch self {
        case .thin: return "细"
        case .medium: return "中"
        case .thick: return "粗"
        }
    }
}

/// 文字标注的字号规则：线宽越粗，字越大，保证远看也能读。
nonisolated enum AnnotationTextMetrics {
    static func fontSize(forLineWidth lineWidth: Double) -> CGFloat {
        CGFloat(14 + lineWidth * 1.6)
    }

    static func lineHeight(forLineWidth lineWidth: Double) -> CGFloat {
        fontSize(forLineWidth: lineWidth) * 1.25
    }

    /// 没有排版引擎时的宽度估算：按字符数 × 字号 × 0.62。
    /// 只用于命中测试与撤销边界，不参与真实排版。
    static func estimatedWidth(text: String, lineWidth: Double) -> CGFloat {
        let fontSize = fontSize(forLineWidth: lineWidth)
        let widest = text
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { CGFloat($0.count) * fontSize * 0.62 }
            .max() ?? 0
        return max(widest, fontSize)
    }

    static func estimatedHeight(text: String, lineWidth: Double) -> CGFloat {
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false).count
        return lineHeight(forLineWidth: lineWidth) * CGFloat(max(lines, 1))
    }
}

// MARK: - 颜色

/// 标注调色板：当前点击效果色 + 6 个常用色。
nonisolated enum AnnotationPalette {
    static let commonColors = ["#FF453A", "#FF9F0A", "#FFD60A", "#32D74B", "#0A84FF", "#BF5AF2"]

    /// 第一项固定是当前点击效果色；重复的常用色不再重复出现。
    static func colors(currentEffectHex: String) -> [String] {
        let effect = normalized(currentEffectHex)
        var result = [effect]
        for color in commonColors where !result.contains(color) {
            result.append(color)
        }
        return result
    }

    /// 把任意十六进制颜色归一成 `#RRGGBB`；无法识别时回退到白色。
    static func normalized(_ hex: String) -> String {
        let trimmed = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        let body = trimmed.hasPrefix("#") ? String(trimmed.dropFirst()) : trimmed
        guard body.count == 6, body.allSatisfy(\.isHexDigit) else { return "#FFFFFF" }
        return "#" + body.uppercased()
    }
}

// MARK: - 笔画

/// 一条标注。画笔存整条采样轨迹；箭头 / 矩形 / 椭圆只存起点和终点；文字存一个锚点。
nonisolated struct AnnotationStroke: Identifiable, Equatable {
    var id: UUID
    var tool: AnnotationTool
    var points: [CGPoint]
    var colorHex: String
    var lineWidth: Double
    var text: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        tool: AnnotationTool,
        points: [CGPoint],
        colorHex: String,
        lineWidth: Double,
        text: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.tool = tool
        self.points = points
        self.colorHex = AnnotationPalette.normalized(colorHex)
        self.lineWidth = lineWidth
        self.text = text
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
    }

    /// 少于两个点的形状、空文字都算无效，提交时直接丢弃。
    var isValid: Bool {
        switch tool {
        case .pen:
            return points.count >= 2
        case .arrow, .rectangle, .ellipse:
            return points.count >= 2
        case .text:
            return points.first != nil && !(text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .number:
            return points.first != nil && (Int(text ?? "") ?? 0) > 0
        }
    }

    /// 文字标注的占位矩形；其他工具返回轨迹包围盒。
    var bounds: CGRect {
        switch tool {
        case .text:
            guard let anchor = points.first else { return .zero }
            let text = text ?? ""
            let height = AnnotationTextMetrics.estimatedHeight(text: text, lineWidth: lineWidth)
            // 全局坐标 y 向上，文字从锚点向下排，所以包围盒要从锚点往下量。
            return CGRect(
                x: anchor.x,
                y: anchor.y - height,
                width: AnnotationTextMetrics.estimatedWidth(text: text, lineWidth: lineWidth),
                height: height
            )
        case .number:
            guard let anchor = points.first else { return .zero }
            return CGRect(x: anchor.x - 14, y: anchor.y - 14, width: 28, height: 28)
        case .rectangle:
            guard points.count >= 2 else { return .zero }
            return AnnotationGeometry.rectangle(from: points[0], to: points[1])
        case .ellipse:
            guard points.count >= 2 else { return .zero }
            return AnnotationGeometry.ellipseRect(from: points[0], to: points[1])
        case .arrow, .pen:
            guard let first = points.first else { return .zero }
            var box = CGRect(origin: first, size: .zero)
            for point in points.dropFirst() {
                box = box.union(CGRect(origin: point, size: .zero))
            }
            return box
        }
    }

    /// 命中测试：线宽越粗、容差越大越好点中。
    func hitTest(_ point: CGPoint, tolerance: CGFloat = 6) -> Bool {
        let extra = CGFloat(lineWidth) / 2 + tolerance
        switch tool {
        case .pen:
            guard let first = points.first else { return false }
            guard points.count > 1 else {
                return hypot(first.x - point.x, first.y - point.y) <= extra
            }
            return AnnotationGeometry.distance(from: point, toPolyline: points) <= extra
        case .arrow:
            guard points.count >= 2 else { return false }
            let arrow = AnnotationGeometry.arrow(from: points[0], to: points[1])
            let distance = min(
                AnnotationGeometry.distance(from: point, toSegment: arrow.start, arrow.shaftEnd),
                AnnotationGeometry.distance(from: point, toSegment: arrow.tip, arrow.headLeft),
                AnnotationGeometry.distance(from: point, toSegment: arrow.tip, arrow.headRight)
            )
            return distance <= extra
        case .rectangle:
            guard points.count >= 2 else { return false }
            let rect = AnnotationGeometry.rectangle(from: points[0], to: points[1])
            let outer = rect.insetBy(dx: -extra, dy: -extra)
            guard outer.contains(point) else { return false }
            let inner = rect.insetBy(dx: extra * 2, dy: extra * 2)
            return inner.isNull || inner.isEmpty || !inner.contains(point)
        case .ellipse:
            guard points.count >= 2 else { return false }
            let rect = AnnotationGeometry.ellipseRect(from: points[0], to: points[1])
            return AnnotationGeometry.isPoint(point, nearEllipseIn: rect, tolerance: extra)
        case .text:
            return bounds.insetBy(dx: -tolerance, dy: -tolerance).contains(point)
        case .number:
            guard let anchor = points.first else { return false }
            return hypot(anchor.x - point.x, anchor.y - point.y) <= 14 + tolerance
        }
    }
}

// MARK: - 采样

/// 画笔采样：1/120 秒一次、相邻点距离至少 2pt，避免高刷新率鼠标灌进几万个点。
nonisolated struct AnnotationSampler: Equatable {
    var minimumInterval: TimeInterval = 1.0 / 120.0
    var minimumDistance: CGFloat = 2

    private(set) var lastPoint: CGPoint?
    private(set) var lastTime: TimeInterval?

    mutating func reset() {
        lastPoint = nil
        lastTime = nil
    }

    /// 返回是否接受这个点；被拒的点只说明离上一个采样点太近或太密。
    @discardableResult
    mutating func append(_ point: CGPoint, at time: TimeInterval, force: Bool = false) -> Bool {
        guard let lastPoint, let lastTime else {
            self.lastPoint = point
            self.lastTime = time
            return true
        }
        let distance = hypot(point.x - lastPoint.x, point.y - lastPoint.y)
        if force {
            guard distance >= 0.5 else { return false }
        } else {
            guard distance >= minimumDistance else { return false }
            guard time - lastTime >= minimumInterval else { return false }
        }
        self.lastPoint = point
        self.lastTime = time
        return true
    }
}

// MARK: - 自动擦除

/// 自动擦除计时：最后一笔结束后保持 N 秒，再用固定时长淡出。
nonisolated struct AnnotationAutoErase: Equatable {
    static let defaultSeconds: TimeInterval = 3
    static let allowedSeconds: ClosedRange<Double> = 1...10
    static let fadeDuration: TimeInterval = 0.45

    var isEnabled: Bool
    var seconds: TimeInterval

    init(isEnabled: Bool = true, seconds: TimeInterval = AnnotationAutoErase.defaultSeconds) {
        self.isEnabled = isEnabled
        self.seconds = Self.clamped(seconds)
    }

    static func clamped(_ seconds: Double) -> TimeInterval {
        min(max(seconds, allowedSeconds.lowerBound), allowedSeconds.upperBound)
    }

    /// 最后一笔之后经过的时间 → 当前整体透明度。
    func opacity(lastChange: Date, now: Date) -> Double {
        guard isEnabled else { return 1 }
        let elapsed = now.timeIntervalSince(lastChange)
        guard elapsed > seconds else { return 1 }
        let progress = (elapsed - seconds) / Self.fadeDuration
        if progress >= 1 { return 0 }
        return 1 - progress
    }

    /// 淡出完成，可以从模型里真正删掉。
    func isExpired(lastChange: Date, now: Date) -> Bool {
        guard isEnabled else { return false }
        return now.timeIntervalSince(lastChange) >= seconds + Self.fadeDuration
    }
}

// MARK: - 文档

/// 一次标注会话里的全部笔画。纯逻辑，不依赖窗口和 SwiftUI。
nonisolated struct AnnotationDocument: Equatable {
    static let maximumStrokes = 200
    static let maximumPointsPerStroke = 4096

    private(set) var strokes: [AnnotationStroke] = []

    var isEmpty: Bool { strokes.isEmpty }
    var count: Int { strokes.count }
    var nextNumber: Int {
        (strokes.filter { $0.tool == .number }.compactMap { Int($0.text ?? "") }.max() ?? 0) + 1
    }

    /// 最近一次改动时间，自动擦除从这里开始计时。
    var lastChange: Date? {
        strokes.map(\.updatedAt).max()
    }

    mutating func add(_ stroke: AnnotationStroke) {
        guard stroke.isValid else { return }
        guard stroke.points.count <= Self.maximumPointsPerStroke else { return }
        strokes.append(stroke)
        if strokes.count > Self.maximumStrokes {
            strokes.removeFirst(strokes.count - Self.maximumStrokes)
        }
    }

    @discardableResult
    mutating func undo() -> AnnotationStroke? {
        strokes.popLast()
    }

    mutating func clear() {
        strokes.removeAll()
    }

    @discardableResult
    mutating func remove(id: UUID) -> Bool {
        guard let index = strokes.firstIndex(where: { $0.id == id }) else { return false }
        strokes.remove(at: index)
        return true
    }

    /// 命中最上层的笔画（后画的在上）。
    func hitTest(_ point: CGPoint, tolerance: CGFloat = 6) -> AnnotationStroke? {
        strokes.reversed().first { $0.hitTest(point, tolerance: tolerance) }
    }
}
