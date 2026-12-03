import CoreGraphics
import Foundation

// MARK: - 箭头几何

/// 一条箭头拆成「杆 + 两条箭头线」，绘制和命中测试共用同一组端点。
nonisolated struct AnnotationArrow: Equatable {
    var start: CGPoint
    var tip: CGPoint
    var headLeft: CGPoint
    var headRight: CGPoint
    var shaftEnd: CGPoint
    var length: CGFloat

    var isEmpty: Bool { length <= 0.001 }
}

// MARK: - 几何

nonisolated enum AnnotationGeometry {
    /// ⇧ 约束的角度步长。
    static let snapStepDegrees: Double = 15
    static let arrowHeadAngleDegrees: Double = 26
    static let minimumArrowHeadLength: CGFloat = 9
    static let maximumArrowHeadLength: CGFloat = 26

    // MARK: 距离

    static func distance(from point: CGPoint, toSegment start: CGPoint, _ end: CGPoint) -> CGFloat {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let lengthSquared = dx * dx + dy * dy
        guard lengthSquared > 0 else {
            return hypot(point.x - start.x, point.y - start.y)
        }
        var t = ((point.x - start.x) * dx + (point.y - start.y) * dy) / lengthSquared
        t = min(max(t, 0), 1)
        return hypot(point.x - (start.x + t * dx), point.y - (start.y + t * dy))
    }

    static func distance(from point: CGPoint, toPolyline points: [CGPoint]) -> CGFloat {
        guard let first = points.first else { return .infinity }
        guard points.count > 1 else { return hypot(point.x - first.x, point.y - first.y) }
        var best = CGFloat.infinity
        for index in 1..<points.count {
            best = min(best, distance(from: point, toSegment: points[index - 1], points[index]))
        }
        return best
    }

    // MARK: 箭头

    /// 箭头头部长度按杆长自适应，短箭头不会变成一个大三角。
    static func arrow(from start: CGPoint, to end: CGPoint) -> AnnotationArrow {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let length = hypot(dx, dy)
        guard length > 0.001 else {
            return AnnotationArrow(start: start, tip: start, headLeft: start, headRight: start, shaftEnd: start, length: 0)
        }
        let angle = atan2(dy, dx)
        let headLength = min(max(length * 0.28, minimumArrowHeadLength), maximumArrowHeadLength)
        let headAngle = CGFloat(arrowHeadAngleDegrees * .pi / 180)
        let tip = end
        let headLeft = CGPoint(
            x: tip.x - headLength * cos(angle - headAngle),
            y: tip.y - headLength * sin(angle - headAngle)
        )
        let headRight = CGPoint(
            x: tip.x - headLength * cos(angle + headAngle),
            y: tip.y - headLength * sin(angle + headAngle)
        )
        // 杆稍微缩进箭头内部，转角处不会露出线头。
        let shaftEnd = CGPoint(
            x: tip.x - headLength * 0.35 * cos(angle),
            y: tip.y - headLength * 0.35 * sin(angle)
        )
        return AnnotationArrow(start: start, tip: tip, headLeft: headLeft, headRight: headRight, shaftEnd: shaftEnd, length: length)
    }

    /// 按住 ⇧ 时把终点吸附到 15° 的整数倍，长度保持不变。
    static func constrainedEnd(
        from start: CGPoint,
        to end: CGPoint,
        snap: Bool,
        stepDegrees: Double = snapStepDegrees
    ) -> CGPoint {
        guard snap, stepDegrees > 0 else { return end }
        let dx = end.x - start.x
        let dy = end.y - start.y
        let length = hypot(dx, dy)
        guard length > 0.001 else { return end }
        let step = CGFloat(stepDegrees * .pi / 180)
        let angle = (atan2(dy, dx) / step).rounded() * step
        return CGPoint(x: start.x + length * cos(angle), y: start.y + length * sin(angle))
    }

    /// 按住 ⇧ 画矩形 / 椭圆时，把终点收成正方形（椭圆即正圆）。
    static func constrainedBoxEnd(from start: CGPoint, to end: CGPoint, snap: Bool) -> CGPoint {
        guard snap else { return end }
        let dx = end.x - start.x
        let dy = end.y - start.y
        let side = max(abs(dx), abs(dy))
        let signX: CGFloat = dx < 0 ? -1 : 1
        let signY: CGFloat = dy < 0 ? -1 : 1
        return CGPoint(x: start.x + side * signX, y: start.y + side * signY)
    }

    // MARK: 矩形 / 椭圆

    /// 起点和终点可以是任意对角，统一归一成非负矩形。
    static func rectangle(from start: CGPoint, to end: CGPoint) -> CGRect {
        CGRect(
            x: min(start.x, end.x),
            y: min(start.y, end.y),
            width: abs(end.x - start.x),
            height: abs(end.y - start.y)
        )
    }

    static func ellipseRect(from start: CGPoint, to end: CGPoint) -> CGRect {
        rectangle(from: start, to: end)
    }

    /// 点到椭圆轮廓的近似距离：把点换算到单位圆坐标系，再乘回短半轴。
    static func isPoint(_ point: CGPoint, nearEllipseIn rect: CGRect, tolerance: CGFloat) -> Bool {
        let expanded = rect.insetBy(dx: -tolerance, dy: -tolerance)
        guard expanded.contains(point) else { return false }
        guard rect.width > 0.5, rect.height > 0.5 else { return true }
        let radiusX = rect.width / 2
        let radiusY = rect.height / 2
        let nx = (point.x - rect.midX) / radiusX
        let ny = (point.y - rect.midY) / radiusY
        let normalized = sqrt(nx * nx + ny * ny)
        return abs(normalized - 1) * min(radiusX, radiusY) <= tolerance
    }

    // MARK: 矩形工具

    /// 把两个任意角点换算成「以左上为原点」的矩形，供 SwiftUI 的 rect 初始化使用。
    static func normalizedRect(from start: CGPoint, to end: CGPoint) -> CGRect {
        rectangle(from: start, to: end)
    }
}

// MARK: - 多屏坐标

/// 两套坐标：全局坐标是「主屏左下角为原点、y 向上」（NSScreen / 鼠标事件），
/// 单屏画布坐标是「该屏左上角为原点、y 向下」（SwiftUI Canvas）。
/// `canvasFrame` 另外给出这块屏在多屏并集画布中的位置，供布局和单测使用。
nonisolated struct AnnotationScreenLayout: Equatable {
    var unionFrame: CGRect

    init(unionFrame: CGRect) {
        self.unionFrame = unionFrame
    }

    /// 单块屏幕的全局 frame → 该屏画布内的局部 frame。
    func canvasFrame(forGlobalFrame frame: CGRect) -> CGRect {
        CGRect(
            x: frame.minX - unionFrame.minX,
            y: unionFrame.maxY - frame.maxY,
            width: frame.width,
            height: frame.height
        )
    }

    /// 画布局部坐标 → 全局坐标（用于把笔画存成跨屏一致的坐标）。
    func globalPoint(fromCanvas point: CGPoint, inGlobalFrame frame: CGRect) -> CGPoint {
        CGPoint(x: point.x + frame.minX, y: frame.maxY - point.y)
    }

    /// 全局坐标 → 某块屏的画布局部坐标。
    func canvasPoint(fromGlobal point: CGPoint, inGlobalFrame frame: CGRect) -> CGPoint {
        CGPoint(x: point.x - frame.minX, y: frame.maxY - point.y)
    }

    /// 点落在哪块屏幕上；跨屏拖动时用来决定把这一段画到哪块画布。
    func screenIndex(containingGlobal point: CGPoint, in frames: [CGRect]) -> Int? {
        frames.firstIndex { frame in
            point.x >= frame.minX && point.x <= frame.maxX &&
                point.y >= frame.minY && point.y <= frame.maxY
        }
    }
}
